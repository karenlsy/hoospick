<?php
// Session setup and helpers
// Session keys we agreed on: $_SESSION['username'], $_SESSION['displayname'], $_SESSION['is_owner']

if (session_status() === PHP_SESSION_NONE) {
    session_start();
}

function isLoggedIn(): bool {
    return !empty($_SESSION['username']);
}

function currentUsername(): ?string {
    return isLoggedIn() ? $_SESSION['username'] : null;
}

function currentDisplayName(): ?string {
    if (!isLoggedIn()) {
        return null;
    }
    return !empty($_SESSION['displayname']) ? $_SESSION['displayname'] : $_SESSION['username'];
}

function isOwner(): bool {
    return isLoggedIn() && !empty($_SESSION['is_owner']);
}
