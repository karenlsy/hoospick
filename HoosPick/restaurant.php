<?php
require_once __DIR__ . '/config/db.php';
require_once __DIR__ . '/includes/session.php';
require_once __DIR__ . '/queries/eatery_queries.php';

$eateryId = (int) ($_GET['eatery_ID'] ?? $_GET['id'] ?? 0);
$pageTitle = 'HooEats - Restaurant';
$eatery = null;
$topRecommended = [];
$reviews = [];
$dbError = null;

$reviewFilters = [
    'q'          => trim($_GET['q'] ?? ''),
    'min_rating' => trim($_GET['min_rating'] ?? ''),
    'sort'       => trim($_GET['sort'] ?? ''),
];

try {
    $db = getDB();
    if ($eateryId > 0) {
        $eatery = getEateryById($db, $eateryId);
        $topRecommended = getTopRecommendedItems($db, $eateryId);
        $reviews = getReviewsForEatery($db, $eateryId, $reviewFilters);
    }
} catch (RuntimeException $e) {
    $dbError = $e->getMessage();
}

require_once __DIR__ . '/includes/header.php';
?>

<?php if ($dbError): ?>
    <p><?= htmlspecialchars($dbError) ?></p>
<?php endif; ?>

<!-- TODO: replace with restaurant details UI -->
<h1><?= htmlspecialchars($eatery['name'] ?? 'Restaurant Details') ?></h1>
<?php if (!$eatery): ?>
    <p>Eatery details placeholder (eatery_ID=<?= $eateryId ?>).</p>
<?php endif; ?>

<section>
    <h2>Top Recommended Items</h2>
    <?php if (empty($topRecommended)): ?>
        <p>Top 3 recommended items go here.</p>
    <?php else: ?>
        <ul>
            <?php foreach ($topRecommended as $item): ?>
                <li><?= htmlspecialchars($item['item_name']) ?></li>
            <?php endforeach; ?>
        </ul>
    <?php endif; ?>
</section>

<section>
    <h2>Your Review</h2>
    <?php if (!isLoggedIn()): ?>
        <p><a href="auth.php">Sign in</a> to post, edit, or delete a review.</p>
    <?php endif; ?>

    <form action="actions/review_create.php" method="post">
        <input type="hidden" name="eatery_ID" value="<?= $eateryId ?>">
        <label>Rating (1-5): <input type="number" name="rating" min="1" max="5" required></label><br>
        <label>Comments: <textarea name="comments" rows="3"></textarea></label><br>
        <label>Recommend item ID (optional): <input type="number" name="menu_item_ID" min="1"></label><br>
        <label>
            <input type="hidden" name="anonymity" value="0">
            <input type="checkbox" name="anonymity" value="1"> Anonymous
        </label><br>
        <button type="submit">Submit Review</button>
    </form>

    <br>

    <!-- TODO: only show edit/delete if current user already reviewed this eatery -->
    <form action="actions/review_update.php" method="post">
        <input type="hidden" name="eatery_ID" value="<?= $eateryId ?>">
        <label>Edit Rating (1-5): <input type="number" name="rating" min="1" max="5" required></label><br>
        <label>Edit Comments: <textarea name="comments" rows="3"></textarea></label><br>
        <label>Recommend item ID (optional): <input type="number" name="menu_item_ID" min="1"></label><br>
        <label>
            <input type="hidden" name="anonymity" value="0">
            <input type="checkbox" name="anonymity" value="1"> Anonymous
        </label><br>
        <button type="submit">Update Review</button>
    </form>

    <form action="actions/review_delete.php" method="post" style="margin-top: 8px;">
        <input type="hidden" name="eatery_ID" value="<?= $eateryId ?>">
        <button type="submit">Delete Review</button>
    </form>
</section>

<section>
    <h2>Reviews</h2>
    <?php if (empty($reviews)): ?>
        <p>No reviews loaded yet.</p>
    <?php else: ?>
        <ul>
            <?php foreach ($reviews as $r): ?>
                <li>
                    <strong><?= !empty($r['anonymity']) ? 'Anonymous' : htmlspecialchars($r['reviewer']) ?></strong>
                    (<?= htmlspecialchars((string) $r['rating']) ?>/5):
                    <?= htmlspecialchars($r['comments'] ?? '') ?>
                </li>
            <?php endforeach; ?>
        </ul>
    <?php endif; ?>
</section>

<?php require_once __DIR__ . '/includes/footer.php'; ?>
