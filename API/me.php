<?php
require_once __DIR__ . '/db.php';
require_once __DIR__ . '/auth_helper.php';

header('Content-Type: application/json; charset=utf-8');
header('Cache-Control: no-store');
session_start();

if (empty($_SESSION['username'])) {
    echo json_encode(['user' => null]);
    exit;
}

try {
    $user = getUserPayload($pdo, $_SESSION['username']);
    echo json_encode(['user' => $user]);
} catch (Throwable $e) {
    error_log($e->getMessage());
    http_response_code(500);
    echo json_encode(['user' => null, 'error' => 'Failed to load session.']);
}
