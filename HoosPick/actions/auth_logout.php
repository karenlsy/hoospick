<?php
// POST logout

require_once __DIR__ . '/../config/db.php';
require_once __DIR__ . '/../includes/session.php';

// TODO: clear $_SESSION and destroy session

$back = $_SERVER['HTTP_REFERER'] ?? '../index.php';
header('Location: ' . $back);
exit;
