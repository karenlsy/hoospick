<?php
require_once __DIR__ . '/db.php';
require_once __DIR__ . '/auth_helper.php';

header('Content-Type: application/json; charset=utf-8');
session_start();
header('Cache-Control: no-store');

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    if (!isset($_SESSION['username'])) {
        http_response_code(401);
        echo json_encode([
            'error' => 'Please sign in first.'
        ]);
    exit;
    }    

$data = json_decode(file_get_contents('php://input'), true);
if (!is_array($data)) {
    http_response_code(400);
    echo json_encode(['error' => 'Invalid JSON request.']);
    exit;
}
$reviewer = $_SESSION['username'];
$eateryID = $data['eatery_ID'] ?? null;
if (($data['action'] ?? '') === 'delete') {
    if (!is_int($eateryID) || $eateryID <= 0) {
        http_response_code(400);
        echo json_encode(['error' => 'Invalid eatery ID.']);
        exit;
    }

    if (strtolower(trim(explode(';', $_SERVER['CONTENT_TYPE'] ?? '')[0])) !== 'application/json') {
        http_response_code(415);
        echo json_encode(['error' => 'JSON request required.']);
        exit;
    }

    try {
        $pdo->beginTransaction();
        $stmt = $pdo->prepare(
            "DELETE FROM RecommendedItem
            WHERE eatery_ID = ? AND reviewer = ?"
        );
        $stmt->execute([$eateryID, $reviewer]);

        $stmt = $pdo->prepare(
            "DELETE FROM Writes
            WHERE eatery_ID = ? AND reviewer = ?"
        );
        $stmt->execute([$eateryID, $reviewer]);

        $stmt = $pdo->prepare(
            "DELETE FROM Review
            WHERE eatery_ID = ? AND reviewer = ?"
        );
        $stmt->execute([$eateryID, $reviewer]);

        $pdo->commit();
        echo json_encode(['success' => true]);
    } catch (Throwable $e) {
        if ($pdo->inTransaction()) {
            $pdo->rollBack();
        }
        error_log($e->getMessage());
        http_response_code(500);
        echo json_encode(['error' => 'Review could not be deleted.']);
    }
    exit;
}
$rating = $data['rating'] ?? null;
$comments = $data['comments'] ?? '';
$anonymity = !empty($data['anonymity']) ? 1 : 0;
$items = $data['items'] ?? [];

if (
    !is_int($eateryID) ||
    $eateryID <= 0 ||
    !is_int($rating) ||
    $rating < 1 ||
    $rating > 5 ||
    !is_string($comments) ||
    strlen($comments) > 6000 ||
    !is_array($items)
) 
{
    http_response_code(400);
    echo json_encode([
    'error' => 'invalid review info.']);
    exit;
    }

try {

    $pdo->beginTransaction();
    // Only customer accounts can write reviews
    $account = getUserPayload($pdo, $reviewer);
    if (!$account || $account['is_owner']) {
        $pdo->rollBack();

        http_response_code(403);
        echo json_encode([
            'error' => 'Only customer accounts can write reviews.'
        ]);
        exit;
    }
    $stmt = $pdo->prepare(
            "INSERT INTO Review
            (eatery_ID, reviewer, rating, comments, anonymity, date)
            VALUES (?, ?, ?, ?, ?, CURDATE())
            ON DUPLICATE KEY UPDATE
            rating = ?,
            comments = ?,
            anonymity = ?,
            date = CURDATE()"
    );
    $stmt->execute([
            $eateryID,
            $reviewer,
            $rating,
            $comments,
            $anonymity,
            $rating,
            $comments,
            $anonymity
    ]);

    // update Writes table
    $stmt = $pdo->prepare(
            "INSERT INTO Writes
            (username, eatery_ID, reviewer)
            VALUES (?, ?, ?)
            ON DUPLICATE KEY UPDATE username = username"
    );
    $stmt->execute([
            $reviewer,
            $eateryID,
            $reviewer
    ]);

    // update RecommendedItem table
    // remove old items recommended by user
    $stmt = $pdo->prepare(
            "DELETE FROM RecommendedItem
            WHERE eatery_ID = ? AND reviewer = ?"
    );
    $stmt->execute([
            $eateryID,
            $reviewer
    ]);
    // add new items recommended by user
    $findItem = $pdo->prepare(
            "SELECT menu_item_ID
            FROM MenuItem
            WHERE eatery_ID = ? AND item_name = ?"
    );
    $insertItem = $pdo->prepare(
            "INSERT INTO RecommendedItem
            (eatery_ID, reviewer, menu_item_ID)
            VALUES (?, ?, ?)"
    );
    foreach (array_unique($items) as $item) {
        $findItem->execute([
                $eateryID,
                $item
        ]);
        $matches = $findItem->fetchAll();
        if (count($matches) !== 1) {
            throw new RuntimeException('menu item not found or multiple items share same ID');
        }
        $insertItem->execute([
                $eateryID,
                $reviewer,
                $matches[0]['menu_item_ID']
        ]);
    }

    $pdo->commit();
    echo json_encode([
            'success' => true
    ]);
}
    catch (Throwable $e) {
        if ($pdo->inTransaction()) {
            $pdo->rollBack();
        }
        error_log($e->getMessage());
        http_response_code(500);

        echo json_encode([
            'error' => 'review update was not saved'
        ]);
    };
    exit;
}
    
try {   
    
    $reviewer = $_SESSION['username'] ?? '';
    
    // retrieve all reviews
    
    // stored Cloud SQL procedure GetAllEateryReviews:
        // DELIMITER //
        // CREATE PROCEDURE GetAllEateryReviews (
            // IN current_reviewer VARCHAR(50)
            // CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci
        // )
        // BEGIN
            // SELECT eatery_ID,
                // CASE WHEN anonymity = 1 AND reviewer <> current_reviewer
                    // THEN 'Anonymous'
                    // ELSE reviewer
                // END AS reviewer,
                // reviewer AS review_key,
                // rating, comments, anonymity, date
            // FROM Review
            // ORDER BY date DESC;
        // END //
        // DELIMITER ;
    $sql = "CALL GetAllEateryReviews(?)";

    $stmt = $pdo->prepare($sql);
    $stmt->execute([$reviewer]);
    $reviews = $stmt->fetchAll();
    $stmt->closeCursor();

    //retrieve recommended menu items
    $sql = "SELECT r.eatery_ID,
                   CASE WHEN v.anonymity = 1 AND r.reviewer <> ?
                        THEN 'Anonymous'
                        ELSE r.reviewer
                   END AS reviewer,
                   r.reviewer AS review_key,
                   m.item_name
            FROM RecommendedItem r
            JOIN MenuItem m
                ON r.eatery_ID = m.eatery_ID
                AND r.menu_item_ID = m.menu_item_ID
            JOIN Review v
                ON r.eatery_ID = v.eatery_ID
                AND r.reviewer = v.reviewer";

    $stmt = $pdo->prepare($sql);
    $stmt->execute([$reviewer]);
    $items = $stmt->fetchAll();

    $itemsByReview = [];

    foreach ($items as $item) {
        $key = $item['eatery_ID'] . ':' . $item['review_key'];
        $itemsByReview[$key][] = $item['item_name'];
    }

    foreach ($reviews as &$review) {
        $key = $review['eatery_ID'] . ':' . $review['review_key'];

        $review['eatery_ID'] = (int)$review['eatery_ID'];
        $review['rating'] = (int)$review['rating'];
        $review['anonymity'] = (bool)$review['anonymity'];

        $review['items'] = $itemsByReview[$key] ?? [];

        unset($review['review_key']);
    }

    unset($review);

    echo json_encode($reviews, JSON_THROW_ON_ERROR);

} catch (Throwable $e) {
    http_response_code(500);
    error_log($e->getMessage());

    echo json_encode([
        'error' => 'Unable to retrieve reviews.'
    ]);
}
