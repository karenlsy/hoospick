<?php
// POST fields: username, password
// Set $_SESSION['username'], $_SESSION['displayname'], $_SESSION['is_owner'] on success

require_once __DIR__ . '/../config/db.php';
require_once __DIR__ . '/../includes/session.php';

// TODO: check Account password with password_verify() and set session vars

$back = $_SERVER['HTTP_REFERER'] ?? '../auth.php';
header('Location: ' . $back);
exit;
