<?php
// POST fields: eatery_ID, name, phone_number, hours_of_operation, price_level, type_of_cuisine, distance_from_rotunda, street_address, city_address, zip_address

require_once __DIR__ . '/../config/db.php';
require_once __DIR__ . '/../includes/session.php';

// TODO: check isOwner() and Manages table, then update Eatery

$back = $_SERVER['HTTP_REFERER'] ?? '../owner_dashboard.php';
header('Location: ' . $back);
exit;
