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
$email = strtolower(trim($data['email'] ?? ''));
$displayname = trim($data['displayname'] ?? '');
$firstName = trim($data['first_name'] ?? '');
$lastName = trim($data['last_name'] ?? '');

if (
    !preg_match('/^[a-zA-Z0-9_]{1,50}$/', $username) ||
    strlen($password) < 8 ||
    strlen($password) > 72 ||
    !$displayname ||
    !$firstName ||
    !$lastName
) {
    http_response_code(400);
    echo json_encode([
        'error' => 'Please complete all fields. Password must be 8–72 bytes.'
    ]);
    exit;
}

if (!preg_match('/^([a-z0-9]{1,20})@virginia\.edu$/', $email, $matches)) {
    http_response_code(400);
    echo json_encode([
        'error' => 'Please enter a valid UVA email.'
    ]);
    exit;
}

$computingID = $matches[1];

try {
    $pdo->beginTransaction();

    $stmt = $pdo->prepare(
        "INSERT INTO Account
        (username, password, displayname,
         first_name, last_name, computing_ID)
        VALUES (?, ?, ?, ?, ?, ?)"
    );

    $stmt->execute([
        $username,
        password_hash($password, PASSWORD_DEFAULT),
        $displayname,
        $firstName,
        $lastName,
        $computingID
    ]);

    $stmt = $pdo->prepare(
        "INSERT INTO UVAEmails
        (computing_ID, UVA_email)
        VALUES (?, ?)"
    );

    $stmt->execute([$computingID, $email]);

    $pdo->commit();

    session_regenerate_id(true);
    $_SESSION['username'] = $username;

    echo json_encode([
        'success' => true,
        'user' => [
            'username' => $username,
            'displayname' => $displayname,
            'email' => $email,
            'phone' => '',
            'managed' => []
        ]
    ]);

} catch (Throwable $e) {
    if ($pdo->inTransaction()) {
        $pdo->rollBack();
    }

    error_log($e->getMessage());

    $duplicate = $e instanceof PDOException
        && $e->getCode() === '23000';

    http_response_code($duplicate ? 409 : 500);

    echo json_encode([
        'error' => $duplicate
            ? 'Username or UVA email already exists.'
            : 'Registration failed.'
    ]);
}
