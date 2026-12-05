<?php
require_once __DIR__ . '/db.php';
require_once __DIR__ . '/auth_helper.php';

header('Content-Type: application/json');
session_start();

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    http_response_code(405);
    exit;
}

$data = json_decode(file_get_contents('php://input'), true);

$username = strtolower(trim($data['username'] ?? ''));
$password = $data['password'] ?? '';

if (
    !preg_match('/^[a-zA-Z0-9_]{1,50}$/', $username) ||
    $password === '' ||
    strlen($password) > 72
) {
    http_response_code(400);
    echo json_encode([
        'error' => 'Please complete all fields.'
    ]);
    exit;
}

try {
    $stmt = $pdo->prepare(
        "SELECT * FROM Account
        WHERE username = ?"
    );

    $stmt->execute([$username]);
    $account = $stmt->fetch();
    if (!$account || !password_verify($password, $account['password'])) {
        http_response_code(401);

        echo json_encode([
            'error' => 'Incorrect username or password.'
        ]);

        exit;
    }

    $user = getUserPayload($pdo, $account['username']);

    session_regenerate_id(true);
    $_SESSION['username'] = $account['username'];
    $_SESSION['displayname'] = $account['displayname'];
    $_SESSION['is_owner'] = $user['is_owner'] ?? false;

    echo json_encode([
        'success' => true,
        'user' => $user,
    ]);

} catch (Throwable $e) {
    error_log($e->getMessage());

    http_response_code(500);

    echo json_encode([
        'error' => 'Sign-in failed.'
    ]);
}
