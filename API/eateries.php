<?php
require_once __DIR__ . '/db.php';

header('Content-Type: application/json; charset=utf-8');

try {
    // top 3 leaderboard query (>10 reviews per proposal, fallback >0 if db doesn't have 10+ yet)
    if (!empty($_GET['leaderboard'])) {
        $lbSql = "SELECT e.*, e.phone_number AS phone,
                         AVG(r.rating) AS avg_rating,
                         COUNT(r.reviewer) AS review_count
                  FROM Eatery e
                  JOIN Review r ON e.eatery_ID = r.eatery_ID
                  GROUP BY e.eatery_ID
                  HAVING COUNT(r.reviewer) > 10
                  ORDER BY avg_rating DESC, review_count DESC, e.name ASC
                  LIMIT 3";
        $eateries = $pdo->query($lbSql)->fetchAll();

        if (empty($eateries)) {
            $lbFallback = "SELECT e.*, e.phone_number AS phone,
                                  AVG(r.rating) AS avg_rating,
                                  COUNT(r.reviewer) AS review_count
                           FROM Eatery e
                           JOIN Review r ON e.eatery_ID = r.eatery_ID
                           GROUP BY e.eatery_ID
                           HAVING COUNT(r.reviewer) > 0
                           ORDER BY avg_rating DESC, review_count DESC, e.name ASC
                           LIMIT 3";
            $eateries = $pdo->query($lbFallback)->fetchAll();
        }
    } else {
        // Get user input
        $search = trim($_GET['search'] ?? '');
        $cuisine = $_GET['cuisine'] ?? 'All';
        $price = (isset($_GET['price']) && $_GET['price'] !== '') ? (int)$_GET['price'] : 4;
        if ($price < 1 || $price > 4) {
            $price = 4;
        }
        $distance = $_GET['distance'] ?? '';
        $minrating = (float)($_GET['minrating'] ?? 0);
        $way = $_GET['way'] ?? 'Any';
        $sort = $_GET['sort'] ?? 'rating';

        // sortings
        $sortOptions = [
            'rating' => 'avg_rating DESC, review_count DESC, e.name ASC',
            'ratingAsc' => 'avg_rating IS NULL, avg_rating ASC, e.name ASC',
            'distance' => 'e.distance_from_rotunda ASC, e.name ASC',
            'distanceDesc' => 'e.distance_from_rotunda DESC, e.name ASC',
            'price' => 'e.price_level ASC, e.name ASC',
            'priceDesc' => 'e.price_level DESC, e.name ASC',
            'name' => 'e.name ASC'
        ];

        $orderBy = $sortOptions[$sort] ?? 'avg_rating DESC, review_count DESC, e.name ASC';

        // get restaurants and calculate average ratings
        $sql = "SELECT e.*, e.phone_number AS phone,
                       AVG(r.rating) AS avg_rating,
                       COUNT(r.reviewer) AS review_count
                FROM Eatery e
                LEFT JOIN Review r
                    ON e.eatery_ID = r.eatery_ID
                WHERE (
                    e.name LIKE ?
                    OR e.type_of_cuisine LIKE ?
                    OR e.street_address LIKE ?
                    OR e.hours_of_operation LIKE ?
                )
                AND e.price_level <= ?";

        $keyword = '%' . $search . '%';
        $params = [$keyword, $keyword, $keyword, $keyword, $price];

        // filter by cuisine
        if ($cuisine !== 'All') {
            $sql .= " AND e.type_of_cuisine = ?";
            $params[] = $cuisine;
        }

        // filter by distance
        if ($distance !== '') {
            $sql .= " AND e.distance_from_rotunda <= ?";
            $params[] = (float)$distance;
        }

        // filter by ordering method
        if ($way !== 'Any') {
            $sql .= " AND e.eatery_ID IN (
                SELECT eatery_ID
                FROM EateryWaysToOrder
                WHERE way_to_order = ?)";
            $params[] = $way;
        }
        // Group by restaurant
        $sql .= " GROUP BY e.eatery_ID";

        // filter by minimum average rating
        if ($minrating > 0) {
            $sql .= " HAVING AVG(r.rating) >= ?";
            $params[] = $minrating;
        }
        // Sort results
        $sql .= " ORDER BY " . $orderBy;

        $stmt = $pdo->prepare($sql);
        $stmt->execute($params);
        $eateries = $stmt->fetchAll();
    }

    // Get ordering options
    $sql = "SELECT eatery_ID, way_to_order
            FROM EateryWaysToOrder";

    $ways = $pdo->query($sql)->fetchAll();
    $waysByEatery = [];

    foreach ($ways as $row) {
        $waysByEatery[$row['eatery_ID']][] =
            $row['way_to_order'];
    }

    // Get menu items and best sellers
    $sql = "SELECT m.eatery_ID,
                   m.menu_item_ID,
                   m.item_name AS name,
                   m.price,
                   m.description,
                   CASE
                       WHEN b.menu_item_ID IS NOT NULL THEN 1
                       ELSE 0
                   END AS best
            FROM MenuItem m
            LEFT JOIN EateryBestSellers b
                ON m.eatery_ID = b.eatery_ID
                AND m.menu_item_ID = b.menu_item_ID";

    $menu = $pdo->query($sql)->fetchAll();
    $menuByEatery = [];

    foreach ($menu as $row) {
        $row['menu_item_ID'] = (int)$row['menu_item_ID'];
        $row['price'] = (float)$row['price'];
        $row['best'] = (bool)$row['best'];

        $menuByEatery[$row['eatery_ID']][] = $row;
    }

    // combine restaurant information
    foreach ($eateries as &$eatery) {
        $id = (int)$eatery['eatery_ID'];

        $eatery['eatery_ID'] = $id;
        $eatery['price_level'] = (int)$eatery['price_level'];

        $eatery['distance_from_rotunda'] =
            (float)$eatery['distance_from_rotunda'];

        $eatery['avg_rating'] =
            $eatery['avg_rating'] !== null
                ? (float)$eatery['avg_rating']
                : null;

        $eatery['review_count'] = (int)$eatery['review_count'];

        $eatery['ways'] = $waysByEatery[$id] ?? [];
        $eatery['menu'] = $menuByEatery[$id] ?? [];
    }

    unset($eatery);

    // Return results
    echo json_encode($eateries, JSON_THROW_ON_ERROR);

} catch (Throwable $e) {
    http_response_code(500);
    error_log($e->getMessage());

    echo json_encode([
        'error' => 'Unable to retrieve eateries.'
    ]);
}
