<?php
require_once __DIR__ . '/db.php';
require_once __DIR__ . '/auth_helper.php';

header('Content-Type: application/json; charset=utf-8');
header('Cache-Control: no-store');
session_start();

function fail($message, $status = 400) {
    http_response_code($status);
    echo json_encode(['error' => $message]);
    exit;
}

function runQuery($pdo, $sql, $params = []) {
    $stmt = $pdo->prepare($sql);
    $stmt->execute($params);
    return $stmt;
}

function positiveID($value) {
    if (!is_int($value) || $value <= 0) {
        throw new InvalidArgumentException('Invalid ID.');
    }
    return $value;
}

function textField($data, $key, $max, $required = true) {
    $value = $data[$key] ?? '';
    if (!is_string($value)) throw new InvalidArgumentException('Invalid ' . $key);
    $value = trim($value);
    if (($required && $value === '') || strlen($value) > $max) {
        throw new InvalidArgumentException('Invalid ' . $key);
    }
    return $value;
}

if (empty($_SESSION['username'])) fail('Please sign in first.', 401);
$username = $_SESSION['username'];
$lock = false;

try {
    $account = getUserPayload($pdo, $username);
    if (!$account || !$account['is_owner']) fail('Owner account required.', 403);

    // Retrieve restaurants managed by the signed-in owner.
    if ($_SERVER['REQUEST_METHOD'] === 'GET') {
        $rows = runQuery($pdo, "SELECT e.* FROM Eatery e
            JOIN Manages m ON e.eatery_ID = m.eatery_ID
            WHERE m.username = ? ORDER BY e.name", [$username])->fetchAll();
        foreach ($rows as &$row) {
            $id = (int)$row['eatery_ID'];
            $row['eatery_ID'] = $id;
            $row['price_level'] = (int)$row['price_level'];
            $row['distance_from_rotunda'] = (float)$row['distance_from_rotunda'];
            $row['phone'] = $row['phone_number'];
            $row['ways'] = runQuery($pdo, 'SELECT way_to_order FROM EateryWaysToOrder WHERE eatery_ID = ?', [$id])->fetchAll(PDO::FETCH_COLUMN);
            $row['menu'] = runQuery($pdo, "SELECT m.menu_item_ID, m.item_name AS name, m.price, m.description,
                CASE WHEN b.menu_item_ID IS NULL THEN 0 ELSE 1 END AS best
                FROM MenuItem m LEFT JOIN EateryBestSellers b
                ON m.eatery_ID = b.eatery_ID AND m.menu_item_ID = b.menu_item_ID
                WHERE m.eatery_ID = ? ORDER BY m.menu_item_ID", [$id])->fetchAll();
            foreach ($row['menu'] as &$item) {
                $item['menu_item_ID'] = (int)$item['menu_item_ID'];
                $item['price'] = (float)$item['price'];
                $item['best'] = (bool)$item['best'];
            }
            unset($item);
        }
        unset($row);
        echo json_encode($rows);
        exit;
    }

    if ($_SERVER['REQUEST_METHOD'] !== 'POST') fail('Method not allowed.', 405);
    if (strtolower(trim(explode(';', $_SERVER['CONTENT_TYPE'] ?? '')[0])) !== 'application/json') fail('JSON required.', 415);
    $data = json_decode(file_get_contents('php://input'), true);
    if (!is_array($data)) fail('Invalid JSON.');
    $action = $data['action'] ?? '';
    if (!in_array($action, ['create_eatery', 'update_eatery', 'save_menu_item', 'delete_menu_item'], true)) fail('Invalid action.');

    // The schema uses manually assigned IDs. Serialize ID allocation and owner writes.
    $lock = (int)runQuery($pdo, "SELECT GET_LOCK('hooeats_owner_write', 10)")->fetchColumn() === 1;
    if (!$lock) fail('Please try again.', 503);
    $pdo->beginTransaction();

    if ($action !== 'create_eatery') {
        $id = positiveID($data['eatery_ID'] ?? null);
        $owned = runQuery($pdo, 'SELECT eatery_ID FROM Manages WHERE username = ? AND eatery_ID = ? FOR UPDATE', [$username, $id])->fetchColumn();
        if (!$owned) throw new DomainException('You do not manage this restaurant.');
    }

    if ($action === 'create_eatery' || $action === 'update_eatery') {
        $name = textField($data, 'name', 100);
        $phone = textField($data, 'phone_number', 20, false);
        $hours = textField($data, 'hours_of_operation', 255);
        $cuisine = textField($data, 'type_of_cuisine', 100);
        $street = textField($data, 'street_address', 255);
        $city = textField($data, 'city_address', 100);
        $zip = textField($data, 'zip_address', 10);
        $price = $data['price_level'] ?? null;
        $distance = $data['distance_from_rotunda'] ?? null;
        $ways = $data['ways'] ?? [];
        if (!is_int($price) || $price < 1 || $price > 4 || !is_numeric($distance) || $distance < 0 || $distance > 9999.99 || !is_array($ways)) {
            throw new InvalidArgumentException('Invalid price, distance or ordering methods.');
        }
        foreach ($ways as $way) {
            if (!in_array($way, ['Dine-in', 'Pickup', 'Delivery'], true)) throw new InvalidArgumentException('Invalid ordering method.');
        }
        $values = [$name, $phone === '' ? null : $phone, $hours, $price, $cuisine, $distance, $street, $city, $zip];
        if ($action === 'create_eatery') {
            $id = (int)$pdo->query('SELECT COALESCE(MAX(eatery_ID), 0) + 1 FROM Eatery')->fetchColumn();
            runQuery($pdo, 'INSERT INTO Eatery (eatery_ID, name, phone_number, hours_of_operation, price_level, type_of_cuisine, distance_from_rotunda, street_address, city_address, zip_address) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)', array_merge([$id], $values));
            runQuery($pdo, 'INSERT INTO Manages (username, eatery_ID) VALUES (?, ?)', [$username, $id]);
        } else {
            runQuery($pdo, 'UPDATE Eatery SET name = ?, phone_number = ?, hours_of_operation = ?, price_level = ?, type_of_cuisine = ?, distance_from_rotunda = ?, street_address = ?, city_address = ?, zip_address = ? WHERE eatery_ID = ?', array_merge($values, [$id]));
        }
        runQuery($pdo, 'DELETE FROM EateryWaysToOrder WHERE eatery_ID = ?', [$id]);
        foreach (array_unique($ways) as $way) {
            runQuery($pdo, 'INSERT INTO EateryWaysToOrder (eatery_ID, way_to_order) VALUES (?, ?)', [$id, $way]);
        }
    } elseif ($action === 'save_menu_item') {
        $name = textField($data, 'name', 100);
        $description = textField($data, 'description', 6000, false);
        $price = $data['price'] ?? null;
        if (!is_numeric($price) || $price < 0 || $price > 99999999.99) throw new InvalidArgumentException('Invalid menu price.');
        if (isset($data['menu_item_ID'])) {
            $itemID = positiveID($data['menu_item_ID']);
            if (!runQuery($pdo, 'SELECT menu_item_ID FROM MenuItem WHERE eatery_ID = ? AND menu_item_ID = ?', [$id, $itemID])->fetchColumn()) throw new InvalidArgumentException('Menu item not found.');
            runQuery($pdo, 'UPDATE MenuItem SET item_name = ?, price = ?, description = ? WHERE eatery_ID = ? AND menu_item_ID = ?', [$name, $price, $description, $id, $itemID]);
        } else {
            $itemID = (int)runQuery($pdo, 'SELECT COALESCE(MAX(menu_item_ID), 0) + 1 FROM MenuItem WHERE eatery_ID = ?', [$id])->fetchColumn();
            runQuery($pdo, 'INSERT INTO MenuItem (eatery_ID, menu_item_ID, item_name, price, description) VALUES (?, ?, ?, ?, ?)', [$id, $itemID, $name, $price, $description]);
        }
        runQuery($pdo, 'DELETE FROM EateryBestSellers WHERE eatery_ID = ? AND menu_item_ID = ?', [$id, $itemID]);
        if (($data['best'] ?? false) === true) runQuery($pdo, 'INSERT INTO EateryBestSellers (eatery_ID, menu_item_ID) VALUES (?, ?)', [$id, $itemID]);
    } else {
        $itemID = positiveID($data['menu_item_ID'] ?? null);
        // Preserve review recommendations instead of silently deleting customer data.
        if (runQuery($pdo, 'SELECT 1 FROM RecommendedItem WHERE eatery_ID = ? AND menu_item_ID = ? LIMIT 1', [$id, $itemID])->fetchColumn()) throw new InvalidArgumentException('Cannot delete a menu item recommended in a review.');
        runQuery($pdo, 'DELETE FROM EateryBestSellers WHERE eatery_ID = ? AND menu_item_ID = ?', [$id, $itemID]);
        runQuery($pdo, 'DELETE FROM MenuItem WHERE eatery_ID = ? AND menu_item_ID = ?', [$id, $itemID]);
    }
    $pdo->commit();
    echo json_encode(['success' => true, 'eatery_ID' => $id, 'menu_item_ID' => $itemID ?? null]);
} catch (Throwable $e) {
    if ($pdo->inTransaction()) $pdo->rollBack();
    if ($e instanceof DomainException) {
        http_response_code(403);
        echo json_encode(['error' => $e->getMessage()]);
    } elseif ($e instanceof InvalidArgumentException) {
        http_response_code(400);
        echo json_encode(['error' => $e->getMessage()]);
    } else {
        error_log($e->getMessage());
        http_response_code(500);
        echo json_encode(['error' => 'Owner operation could not be saved.']);
    }
} finally {
    if ($lock) runQuery($pdo, "SELECT RELEASE_LOCK('hooeats_owner_write')");
}
