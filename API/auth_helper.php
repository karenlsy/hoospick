<?php
// shared helper so login.php, register.php, and me.php return the same user shape for app.js

function getUserPayload(PDO $pdo, string $username): ?array {
    $stmt = $pdo->prepare(
        "SELECT a.username, a.displayname, a.computing_ID, a.business_email, u.UVA_email
         FROM Account a
         LEFT JOIN UVAEmails u ON a.computing_ID = u.computing_ID
         WHERE a.username = ?"
    );
    $stmt->execute([$username]);
    $account = $stmt->fetch();

    if (!$account) {
        return null;
    }

    $phoneStmt = $pdo->prepare(
        "SELECT phone_number FROM AccountPhone WHERE username = ? LIMIT 1"
    );
    $phoneStmt->execute([$username]);
    $phone = $phoneStmt->fetchColumn();

    $managesStmt = $pdo->prepare(
        "SELECT eatery_ID FROM Manages WHERE username = ? ORDER BY eatery_ID ASC"
    );
    $managesStmt->execute([$username]);
    $managed = array_map('intval', array_column($managesStmt->fetchAll(), 'eatery_ID'));

    $email = $account['UVA_email'] ?: ($account['business_email'] ?? '');

    return [
        'username' => $account['username'],
        'displayname' => $account['displayname'],
        'email' => $email,
        'phone' => $phone ? (string) $phone : '',
        'is_owner' => !empty($account['business_email']) || !empty($managed),
        'managed' => $managed,
    ];
}
