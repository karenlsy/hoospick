<?php
$pageTitle = $pageTitle ?? 'HooEats';
?>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><?= htmlspecialchars($pageTitle) ?></title>
    <link rel="stylesheet" href="assets/css/style.css">
</head>
<body>
    <!-- TODO: swap in final navbar html -->
    <header>
        <nav>
            <a href="index.php"><strong>HooEats</strong></a> |
            <a href="index.php">Home</a>
            <a href="directory.php">Directory</a>
            <a href="profile.php">Profile</a>
            <a href="owner_dashboard.php">Owner Dashboard</a>
            <a href="auth.php">Sign In / Sign Up</a>
            <?php if (isLoggedIn()): ?>
                <span> | Logged in as <?= htmlspecialchars(currentDisplayName()) ?></span>
                <form action="actions/auth_logout.php" method="post" style="display:inline;">
                    <button type="submit">Log Out</button>
                </form>
            <?php endif; ?>
        </nav>
    </header>
    <hr>
    <main>
