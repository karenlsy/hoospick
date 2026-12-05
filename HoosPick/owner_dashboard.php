<?php
require_once __DIR__ . '/config/db.php';
require_once __DIR__ . '/includes/session.php';

$pageTitle = 'HooEats - Owner Dashboard';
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

<h1>Owner Dashboard</h1>

<?php if (!isOwner()): ?>
    <p>Sign in with an owner account on <a href="auth.php">auth.php</a> to manage eateries.</p>
<?php endif; ?>

<section>
    <h2>Managed Eateries</h2>
    <!-- TODO: query Manages JOIN Eatery for currentUsername() -->
    <p>Managed eateries go here.</p>
</section>

<section>
    <h2>Update Eatery Info</h2>
    <form action="actions/owner_eatery_update.php" method="post">
        <label>Eatery ID: <input type="number" name="eatery_ID" required></label><br>
        <label>Name: <input type="text" name="name" required></label><br>
        <label>Phone: <input type="text" name="phone_number"></label><br>
        <label>Hours: <input type="text" name="hours_of_operation" required></label><br>
        <label>Price Level: <input type="text" name="price_level" required></label><br>
        <label>Cuisine: <input type="text" name="type_of_cuisine" required></label><br>
        <label>Distance from Rotunda: <input type="number" step="0.01" name="distance_from_rotunda" required></label><br>
        <label>Street: <input type="text" name="street_address" required></label><br>
        <label>City: <input type="text" name="city_address" required></label><br>
        <label>ZIP: <input type="text" name="zip_address" required></label><br>
        <button type="submit">Update Eatery</button>
    </form>
</section>

<section>
    <h2>Menu Items</h2>
    <form action="actions/owner_menu_action.php" method="post">
        <label>Action:
            <select name="action_type" required>
                <option value="create">Add</option>
                <option value="update">Update</option>
                <option value="delete">Delete</option>
            </select>
        </label><br>
        <label>Eatery ID: <input type="number" name="eatery_ID" required></label><br>
        <label>Menu Item ID: <input type="number" name="menu_item_ID"></label><br>
        <label>Item Name: <input type="text" name="item_name"></label><br>
        <label>Price: <input type="number" step="0.01" min="0" name="price"></label><br>
        <label>Description: <textarea name="description" rows="2"></textarea></label><br>
        <button type="submit">Save Menu Item</button>
    </form>
</section>

<?php require_once __DIR__ . '/includes/footer.php'; ?>
