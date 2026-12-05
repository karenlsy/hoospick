<?php
require_once __DIR__ . '/config/db.php';
require_once __DIR__ . '/includes/session.php';
require_once __DIR__ . '/queries/eatery_queries.php';

$pageTitle = 'HooEats - Home';
$topThree = [];
$dbError = null;

try {
    $db = getDB();
    $topThree = getTopThreeEateries($db);
} catch (RuntimeException $e) {
    $dbError = $e->getMessage();
}

require_once __DIR__ . '/includes/header.php';
?>

<?php if ($dbError): ?>
    <p><?= htmlspecialchars($dbError) ?></p>
<?php endif; ?>

<h1>HooEats</h1>
<p>Find and review restaurants and cafes around UVA.</p>
<p><a href="directory.php">Browse eateries</a></p>

<!-- TODO: replace with real leaderboard UI -->
<section>
    <h2>Top 3 Leaderboard</h2>
    <?php if (empty($topThree)): ?>
        <p>Top 3 highest rated eateries (&gt;10 reviews) go here.</p>
    <?php else: ?>
        <ol>
            <?php foreach ($topThree as $e): ?>
                <li>
                    <a href="restaurant.php?eatery_ID=<?= (int) $e['eatery_ID'] ?>">
                        <?= htmlspecialchars($e['name']) ?>
                    </a>
                </li>
            <?php endforeach; ?>
        </ol>
    <?php endif; ?>
</section>

<?php require_once __DIR__ . '/includes/footer.php'; ?>
