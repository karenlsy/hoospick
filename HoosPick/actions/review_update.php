<?php
// POST fields: eatery_ID, rating, comments, anonymity, menu_item_ID (optional)

require_once __DIR__ . '/../config/db.php';
require_once __DIR__ . '/../includes/session.php';

// TODO: check isLoggedIn(), update Review where eatery_ID = ? and reviewer = currentUsername()

$back = $_SERVER['HTTP_REFERER'] ?? '../directory.php';
header('Location: ' . $back);
exit;
