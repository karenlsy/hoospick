<?php
// POST fields: action_type (create/update/delete), eatery_ID, menu_item_ID, item_name, price, description

require_once __DIR__ . '/../config/db.php';
require_once __DIR__ . '/../includes/session.php';

// TODO: check isOwner() and Manages table, then insert/update/delete MenuItem

$back = $_SERVER['HTTP_REFERER'] ?? '../owner_dashboard.php';
header('Location: ' . $back);
exit;
