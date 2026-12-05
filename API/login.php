<?php
require_once __DIR__ . '/db.php';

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
    strlen($password) < 8 ||
    strlen($password) > 72 ||
) {
    http_response_code(400);
    echo json_encode([
        'error' => 'Please complete all fields.'
    ]);
    exit;
}

try {
    $pdo->beginTransaction();

    $stmt = $pdo->prepare(
        "SELECT * FROM Account
        WHERE username = ?"
    );

    $stmt->execute([$username]);
    $account = $stmt->fetch();
    password_verify($password, $account['password'])
    if (!$account || !password_verify($password, $account['password'])) {
        http_response_code(401);

        echo json_encode([
            'error' => 'Incorrect username or password.'
        ]);

        exit;
    }
      
    session_regenerate_id(true);
    $_SESSION['username'] = $username;

    echo json_encode([
        'success' => true,
        'user' => [
            'username' => $account['username'],
            'displayname' => $account['displayname'],
            'email' => $account['UVA_email'] ?? '',
            'phone' => '',
            'managed' => []
        ]
    ]);

} catch (Throwable $e) {
    if ($pdo->inTransaction()) {
        $pdo->rollBack();
    }

    error_log($e->getMessage());

    http_response_code(500);

    echo json_encode([
        'error' => 'Sign-in failed.'
    ]);
}
