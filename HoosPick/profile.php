<?php
require_once __DIR__ . '/config/db.php';
require_once __DIR__ . '/includes/session.php';

$pageTitle = 'HooEats - Profile';
$dbError = null;

try {
    $db = getDB();
} catch (RuntimeException $e) {
    $dbError = $e->getMessage();
}

require_once __DIR__ . '/includes/header.php';
?>

<?php if ($dbError): ?>
    <p><?= htmlspecialchars($dbError) ?></p>
<?php endif; ?>

<h1>Profile</h1>

<?php if (!isLoggedIn()): ?>
    <p>Not signed in. <a href="auth.php">Sign in here</a>.</p>
<?php else: ?>
    <p>Username: <?= htmlspecialchars(currentUsername()) ?></p>
    <p>Display name: <?= htmlspecialchars(currentDisplayName()) ?></p>
    <p>Role: <?= isOwner() ? 'Owner' : 'Customer' ?></p>

    <h2>My Reviews</h2>
    <!-- TODO: load returning user's reviews from Review + Eatery -->
    <p>Past reviews will show up here.</p>
<?php endif; ?>

<?php require_once __DIR__ . '/includes/footer.php'; ?>
