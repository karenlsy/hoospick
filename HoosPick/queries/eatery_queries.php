<?php
// Read, search, filter, sort, and aggregation queries for eateries & reviews

function getEateries(PDO $db, array $filters = []): array {
    // TODO: paste eatery search/filter/sort + avg rating/review count query here
    return [];
}

function getEateryById(PDO $db, int $eateryId): ?array {
    // TODO: paste single eatery detail query here
    return null;
}

function getTopThreeEateries(PDO $db): array {
    // TODO: top 3 leaderboard query (>10 ratings)
    return [];
}

function getReviewsForEatery(PDO $db, int $eateryId, array $filters = []): array {
    // TODO: reviews query for a specific eatery
    return [];
}

function getTopRecommendedItems(PDO $db, int $eateryId): array {
    // TODO: top recommended menu items query for an eatery
    return [];
}
