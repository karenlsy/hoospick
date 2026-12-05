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

$accountType = $data['account_type'] ?? 'customer';
$username = strtolower(trim($data['username'] ?? ''));
$password = $data['password'] ?? '';
$email = strtolower(trim($data['email'] ?? ''));
$displayname = trim($data['displayname'] ?? '');
$firstName = trim($data['first_name'] ?? '');
$middleName = trim($data['middle_name'] ?? '');
$lastName = trim($data['last_name'] ?? '');
$computingIdInput = strtolower(trim($data['computing_id'] ?? ''));
$phone = trim($data['phone'] ?? '');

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
        'error' => 'Please complete all fields. Password must be 8-72 bytes.'
    ]);
    exit;
}

if ($accountType === 'owner') {
    if (!filter_var($email, FILTER_VALIDATE_EMAIL)) {
        http_response_code(400);
        echo json_encode([
            'error' => 'Please enter a valid business email.'
        ]);
        exit;
    }
    $computingID = null;
    $businessEmail = $email;
} else {
    if (!preg_match('/^([a-z0-9]{1,20})@virginia\.edu$/', $email, $matches)) {
        http_response_code(400);
        echo json_encode([
            'error' => 'Please enter a valid UVA email.'
        ]);
        exit;
    }
    $computingID = $computingIdInput !== '' ? $computingIdInput : $matches[1];
    if (!preg_match('/^[a-z0-9]{1,20}$/', $computingID)) {
        http_response_code(400);
        echo json_encode([
            'error' => 'Please enter a valid computing ID.'
        ]);
        exit;
    }
    $businessEmail = null;
}

try {
    $pdo->beginTransaction();

    $stmt = $pdo->prepare(
        "INSERT INTO Account
        (username, password, displayname,
         first_name, middle_name, last_name, computing_ID, business_email)
        VALUES (?, ?, ?, ?, ?, ?, ?, ?)"
    );

    $stmt->execute([
        $username,
        password_hash($password, PASSWORD_DEFAULT),
        $displayname,
        $firstName,
        $middleName !== '' ? $middleName : null,
        $lastName,
        $computingID,
        $businessEmail
    ]);

    if ($accountType !== 'owner') {
        $stmt = $pdo->prepare(
            "INSERT INTO UVAEmails
            (computing_ID, UVA_email)
            VALUES (?, ?)"
        );
        $stmt->execute([$computingID, $email]);
    }

    if ($phone !== '') {
        $phoneStmt = $pdo->prepare(
            "INSERT INTO AccountPhone (username, phone_number) VALUES (?, ?)"
        );
        $phoneStmt->execute([$username, substr($phone, 0, 20)]);
    }

    $pdo->commit();

    $user = getUserPayload($pdo, $username);

    session_regenerate_id(true);
    $_SESSION['username'] = $username;
    $_SESSION['displayname'] = $displayname;
    $_SESSION['is_owner'] = ($accountType === 'owner');

    echo json_encode([
        'success' => true,
        'user' => $user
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
            ? 'Username, computing ID, or email already exists.'
            : 'Registration failed.'
    ]);
}
