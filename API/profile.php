<?php
require_once __DIR__ . '/db.php';
require_once __DIR__ . '/auth_helper.php';

header('Content-Type: application/json; charset=utf-8');
header('Cache-Control: no-store');
session_start();

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    http_response_code(405);
    exit;
}

if (empty($_SESSION['username'])) {
    http_response_code(401);
    echo json_encode(['error' => 'Please sign in first.']);
    exit;
}

if (strtolower(trim(explode(';', $_SERVER['CONTENT_TYPE'] ?? '')[0])) !== 'application/json') {
    http_response_code(415);
    echo json_encode(['error' => 'JSON request required.']);
    exit;
}

$data = json_decode(file_get_contents('php://input'), true);
$username = $_SESSION['username'];
$displayname = $data['displayname'] ?? null;
$phone = $data['phone'] ?? null;

if (!is_string($displayname) || !is_string($phone)) {
    http_response_code(400);
    echo json_encode(['error' => 'Invalid profile information.']);
    exit;
}

$displayname = trim($displayname);
$phone = trim($phone);

if ($displayname === '' || strlen($displayname) > 100 || strlen($phone) > 20) {
    http_response_code(400);
    echo json_encode(['error' => 'Enter a display name (up to 100 bytes) and an optional phone number (up to 20 bytes).']);
    exit;
}

try {
    $pdo->beginTransaction();

    $stmt = $pdo->prepare(
        "UPDATE Account SET displayname = ?
        WHERE username = ?"
    );
    $stmt->execute([$displayname, $username]);

    // get the phone currently displayed in the profile
    $account = getUserPayload($pdo, $username);
    if (!$account) {
        $pdo->rollBack();
        http_response_code(401);
        echo json_encode(['error' => 'Please sign in again.']);
        exit;
    }
    $oldPhone = $account['phone'];

    if ($oldPhone !== $phone) {
        // replace only the displayed phone, keeping any other saved numbers
        if ($oldPhone !== '') {
            $stmt = $pdo->prepare(
                "DELETE FROM AccountPhone
                WHERE username = ? AND phone_number = ?"
            );
            $stmt->execute([$username, $oldPhone]);
        }

        if ($phone !== '') {
            $stmt = $pdo->prepare(
                "INSERT INTO AccountPhone (username, phone_number)
                VALUES (?, ?)
                ON DUPLICATE KEY UPDATE phone_number = phone_number"
            );
            $stmt->execute([$username, $phone]);
        }
    }

    $user = getUserPayload($pdo, $username);
    $pdo->commit();
    $_SESSION['displayname'] = $displayname;

    echo json_encode([
        'success' => true,
        'user' => $user
    ]);
} catch (Throwable $e) {
    if ($pdo->inTransaction()) {
        $pdo->rollBack();
    }
    error_log($e->getMessage());
    http_response_code(500);
    echo json_encode(['error' => 'Profile could not be saved.']);
}
