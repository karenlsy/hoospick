<?php
require_once __DIR__ . '/config/db.php';
require_once __DIR__ . '/includes/session.php';
require_once __DIR__ . '/queries/eatery_queries.php';

$pageTitle = 'HooEats - Directory';
$eateries = [];
$dbError = null;

$filters = [
    'q'            => trim($_GET['q'] ?? ''),
    'cuisine'      => trim($_GET['cuisine'] ?? ''),
    'price_level'  => trim($_GET['price_level'] ?? ''),
    'max_distance' => trim($_GET['max_distance'] ?? ''),
    'way_to_order' => trim($_GET['way_to_order'] ?? ''),
    'min_rating'   => trim($_GET['min_rating'] ?? ''),
    'sort'         => trim($_GET['sort'] ?? ''),
];

try {
    $db = getDB();
    $eateries = getEateries($db, $filters);
} catch (RuntimeException $e) {
    $dbError = $e->getMessage();
}

require_once __DIR__ . '/includes/header.php';
?>

<?php if ($dbError): ?>
    <p><?= htmlspecialchars($dbError) ?></p>
<?php endif; ?>

<h1>Restaurant Directory</h1>

<!-- TODO: swap in existing search/filter/sort UI + eatery cards -->
<form action="directory.php" method="get">
    <input type="text" name="q" value="<?= htmlspecialchars($filters['q']) ?>" placeholder="Search...">
    <input type="text" name="cuisine" value="<?= htmlspecialchars($filters['cuisine']) ?>" placeholder="Cuisine">
    <select name="price_level">
        <option value="">Price</option>
        <option value="$" <?= $filters['price_level'] === '$' ? 'selected' : '' ?>>$</option>
        <option value="$$" <?= $filters['price_level'] === '$$' ? 'selected' : '' ?>>$$</option>
        <option value="$$$" <?= $filters['price_level'] === '$$$' ? 'selected' : '' ?>>$$$</option>
    </select>
    <input type="number" step="0.1" min="0" name="max_distance" value="<?= htmlspecialchars($filters['max_distance']) ?>" placeholder="Max dist (mi)">
    <input type="text" name="way_to_order" value="<?= htmlspecialchars($filters['way_to_order']) ?>" placeholder="Way to order">
    <input type="number" step="0.5" min="1" max="5" name="min_rating" value="<?= htmlspecialchars($filters['min_rating']) ?>" placeholder="Min rating">
    <select name="sort">
        <option value="">Sort</option>
        <option value="rating_desc" <?= $filters['sort'] === 'rating_desc' ? 'selected' : '' ?>>Rating high-low</option>
        <option value="rating_asc" <?= $filters['sort'] === 'rating_asc' ? 'selected' : '' ?>>Rating low-high</option>
        <option value="distance_asc" <?= $filters['sort'] === 'distance_asc' ? 'selected' : '' ?>>Nearest</option>
        <option value="price_asc" <?= $filters['sort'] === 'price_asc' ? 'selected' : '' ?>>Price low-high</option>
    </select>
    <button type="submit">Go</button>
</form>

<section>
    <?php if (empty($eateries)): ?>
        <p>No eateries loaded yet (implement getEateries() in queries/eatery_queries.php).</p>
    <?php else: ?>
        <ul>
            <?php foreach ($eateries as $e): ?>
                <li>
                    <a href="restaurant.php?eatery_ID=<?= (int) $e['eatery_ID'] ?>">
                        <?= htmlspecialchars($e['name']) ?>
                    </a>
                </li>
            <?php endforeach; ?>
        </ul>
    <?php endif; ?>
</section>

<?php require_once __DIR__ . '/includes/footer.php'; ?>
