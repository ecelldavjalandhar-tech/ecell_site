<?php
// E-Cell DAV Jalandhar - CORS & HTTP Helper

function initCors() {
    // Build the allowed-origins list from FRONTEND_URL env (comma-separated) plus dev defaults.
    $envOrigins = trim(getenv('FRONTEND_URL') ?: '');
    $allowedOrigins = [
        'http://localhost:5173',
        'http://localhost:3000',
        'http://127.0.0.1:5173',
        'http://localhost',
    ];
    if ($envOrigins !== '') {
        foreach (explode(',', $envOrigins) as $origin) {
            $origin = trim($origin);
            if ($origin !== '') $allowedOrigins[] = $origin;
        }
    }

    $origin = $_SERVER['HTTP_ORIGIN'] ?? '*';

    // When credentials are used, the origin MUST be an explicit allowed origin (never '*').
    $allowedOrigin = in_array($origin, $allowedOrigins) ? $origin : '*';

    if ($allowedOrigin !== '*') {
        header("Access-Control-Allow-Origin: $allowedOrigin");
    } else {
        // No matching origin; still send headers but with '*' (credentials won't work for cross-origin)
        header('Access-Control-Allow-Origin: *');
    }

    // Only send credentials header when origin is explicitly allowed
    if ($allowedOrigin !== '*') {
        header('Access-Control-Allow-Credentials: true');
    }

    header('Access-Control-Allow-Methods: GET, POST, PUT, DELETE, OPTIONS, PATCH');
    header('Access-Control-Allow-Headers: Content-Type, Authorization, X-Requested-With, X-Auth-Token');
    header('Content-Type: application/json; charset=UTF-8');

    // Handle preflight OPTIONS request
    if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
        http_response_code(200);
        exit();
    }
}

function sendJsonResponse($success, $message = '', $data = null, $statusCode = 200) {
    http_response_code($statusCode);
    echo json_encode([
        'success' => $success,
        'message' => $message,
        'data' => $data,
        'timestamp' => date('c')
    ], JSON_UNESCAPED_SLASHES | JSON_UNESCAPED_UNICODE);
    exit();
}

function getJsonInput() {
    $raw = file_get_contents('php://input');
    return json_decode($raw, true) ?? [];
}
