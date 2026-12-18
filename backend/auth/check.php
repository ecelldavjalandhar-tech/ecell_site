<?php
// E-Cell DAV Jalandhar - Token Verification Endpoint
// Returns the current admin user if the token is valid, or 401 if invalid/expired.
require_once __DIR__ . '/../config/cors.php';
require_once __DIR__ . '/../config/jwt_helper.php';

initCors();

$token = AuthToken::getBearerToken();
if (!$token) {
    sendJsonResponse(false, 'Unauthorized: Missing token', null, 401);
}

$decoded = AuthToken::verify($token);
if (!$decoded) {
    sendJsonResponse(false, 'Unauthorized: Invalid or expired token', null, 401);
}

sendJsonResponse(true, 'Token is valid', [
    'user' => [
        'id' => $decoded['id'],
        'username' => $decoded['username'],
        'email' => $decoded['email'] ?? '',
        'full_name' => $decoded['full_name'],
        'role' => $decoded['role']
    ]
]);
