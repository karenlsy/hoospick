<?php
require_once __DIR__ . '/db.php';

header('Content-Type: application/json; charset=utf-8');

try {
    // retrieve all reviews
    $sql = "SELECT eatery_ID,
                   CASE WHEN anonymity = 1
                        THEN 'Anonymous'
                        ELSE reviewer
                   END AS reviewer,
                   rating, comments, anonymity, date
            FROM Review
            ORDER BY date DESC";

    $reviews = $pdo->query($sql)->fetchAll();

    //retrieve recommended menu items
    $sql = "SELECT r.eatery_ID,
                   CASE WHEN v.anonymity = 1
                        THEN 'Anonymous'
                        ELSE r.reviewer
                   END AS reviewer,
                   r.reviewer AS review_key,
                   m.item_name
            FROM RecommendedItem r
            JOIN MenuItem m
                ON r.eatery_ID = m.eatery_ID
                AND r.menu_item_ID = m.menu_item_ID
            JOIN Review v
                ON r.eatery_ID = v.eatery_ID
                AND r.reviewer = v.reviewer
            WHERE v.anonymity = 0";

    $items = $pdo->query($sql)->fetchAll();

    $itemsByReview = [];

    foreach ($items as $item) {
        $key = $item['eatery_ID'] . ':' . $item['reviewer'];
        $itemsByReview[$key][] = $item['item_name'];
    }

    foreach ($reviews as &$review) {
        $key = $review['eatery_ID'] . ':' . $review['reviewer'];

        $review['eatery_ID'] = (int)$review['eatery_ID'];
        $review['rating'] = (int)$review['rating'];
        $review['anonymity'] = (bool)$review['anonymity'];

        $review['items'] = $itemsByReview[$key] ?? [];
    }

    unset($review);

    echo json_encode($reviews, JSON_THROW_ON_ERROR);

} catch (Throwable $e) {
    http_response_code(500);
    error_log($e->getMessage());

    echo json_encode([
        'error' => 'Unable to retrieve reviews.'
    ]);
}
