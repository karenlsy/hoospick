<?php
// POST fields: username, password, displayname, first_name, middle_name, last_name, computing_ID, UVA_email, phone_number, business_email

require_once __DIR__ . '/../config/db.php';
require_once __DIR__ . '/../includes/session.php';

// TODO: validate inputs, hash password, insert into Account / UVAEmails / AccountPhone, log user in

$back = $_SERVER['HTTP_REFERER'] ?? '../auth.php';
header('Location: ' . $back);
exit;
