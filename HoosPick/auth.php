<?php
require_once __DIR__ . '/config/db.php';
require_once __DIR__ . '/includes/session.php';

$pageTitle = 'HooEats - Sign In / Sign Up';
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

<h1>Sign In / Create Account</h1>

<section>
    <h2>Sign In</h2>
    <form action="actions/auth_login.php" method="post">
        <label>Username: <input type="text" name="username" required></label><br>
        <label>Password: <input type="password" name="password" required></label><br>
        <button type="submit">Sign In</button>
    </form>
</section>

<section>
    <h2>Create Account</h2>
    <form action="actions/auth_register.php" method="post">
        <label>Username: <input type="text" name="username" required></label><br>
        <label>Password: <input type="password" name="password" required></label><br>
        <label>Display Name: <input type="text" name="displayname" required></label><br>
        <label>First Name: <input type="text" name="first_name" required></label><br>
        <label>Middle Name: <input type="text" name="middle_name"></label><br>
        <label>Last Name: <input type="text" name="last_name" required></label><br>
        <label>Computing ID: <input type="text" name="computing_ID"></label><br>
        <label>UVA Email: <input type="email" name="UVA_email"></label><br>
        <label>Phone Number: <input type="text" name="phone_number"></label><br>
        <label>Business Email (owners): <input type="email" name="business_email"></label><br>
        <button type="submit">Create Account</button>
    </form>
</section>

<?php require_once __DIR__ . '/includes/footer.php'; ?>
