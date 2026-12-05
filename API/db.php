<?php

$instance = getenv('INSTANCE_CONNECTION_NAME');
$dbname = getenv('DB_NAME');
$user = getenv('DB_USER');
$password = getenv('DB_PASSWORD');

// fallback to local config/env.php or DB_HOST if not running on Cloud Run
$localEnvFile = __DIR__ . '/../config/env.php';
$localEnv = file_exists($localEnvFile) ? require $localEnvFile : [];

if (!$dbname && !empty($localEnv['DB_NAME'])) {
    $dbname = $localEnv['DB_NAME'];
}
if (!$user && !empty($localEnv['DB_USER'])) {
    $user = $localEnv['DB_USER'];
}
if (($password === false || $password === '') && isset($localEnv['DB_PASS'])) {
    $password = $localEnv['DB_PASS'];
}

if ($instance) {
    $dsn = "mysql:unix_socket=/cloudsql/$instance;dbname=$dbname;charset=utf8mb4";
} else {
    $host = getenv('DB_HOST') ?: ($localEnv['DB_HOST'] ?? '127.0.0.1');
    $port = getenv('DB_PORT') ?: ($localEnv['DB_PORT'] ?? '3306');
    $dsn = "mysql:host=$host;port=$port;dbname=$dbname;charset=utf8mb4";
}

try {
    $pdo = new PDO(
        $dsn,
        $user,
        $password,
        [
            PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
            PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
            PDO::ATTR_EMULATE_PREPARES => false
        ]
    );
} catch (PDOException $e) {
    http_response_code(500);
    error_log($e->getMessage());
    exit("Database connection failed.");
}
