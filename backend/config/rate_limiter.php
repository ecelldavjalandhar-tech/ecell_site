<?php
// E-Cell DAV Jalandhar - Rate Limiting Helper
// Uses a file-backed store. For production, replace with Redis or database-backed throttling.

class RateLimiter {
    private static $storeFile;
    private static $store = [];

    public static function init(string $tmpDir): void {
        self::$storeFile = rtrim($tmpDir, '/\\') . '/ecell_rate_limits.json';
        @touch(self::$storeFile);
        $content = @file_get_contents(self::$storeFile);
        if ($content !== false) {
            self::$store = json_decode($content, true) ?: [];
        }
        self::prune();
    }

    /**
     * Check if a client key is allowed within the time window.
     *
     * @param string $key         Unique client identifier (e.g. IP:endpoint)
     * @param int    $maxRequests Max requests allowed in the window
     * @param int    $windowSec   Time window in seconds
     * @return bool  true = allowed, false = rate limited
     */
    public static function check(string $key, int $maxRequests, int $windowSec): bool {
        $now = time();
        $record = self::$store[$key] ?? ['count' => 0, 'window_start' => $now];

        // Reset counter if the window has expired
        if ($now - $record['window_start'] >= $windowSec) {
            $record = ['count' => 0, 'window_start' => $now];
        }

        if ($record['count'] >= $maxRequests) {
            return false;
        }

        $record['count']++;
        self::$store[$key] = $record;
        self::persist();
        return true;
    }

    private static function prune(): void {
        $now = time();
        $maxAge = 300; // prune entries older than 5 minutes
        foreach (self::$store as $key => $record) {
            if ($now - $record['window_start'] >= $maxAge) {
                unset(self::$store[$key]);
            }
        }
        self::persist();
    }

    private static function persist(): void {
        if (self::$storeFile) {
            @file_put_contents(self::$storeFile, json_encode(self::$store));
        }
    }

    /** Build a client identifier from the request IP and endpoint path */
    public static function clientKey(): string {
        $forwarded = $_SERVER['HTTP_X_FORWARDED_FOR'] ?? $_SERVER['REMOTE_ADDR'] ?? 'unknown';
        $ip = trim(explode(',', $forwarded)[0]);
        $endpoint = parse_url($_SERVER['REQUEST_URI'] ?? '/', PHP_URL_PATH) ?? '/';
        return $ip . '|' . strtolower($endpoint);
    }
}

RateLimiter::init(sys_get_temp_dir());

function rateLimit(string $key, int $maxRequests, int $windowSec): void {
    if (!RateLimiter::check($key, $maxRequests, $windowSec)) {
        http_response_code(429);
        header('Retry-After: ' . $windowSec);
        header('Content-Type: application/json; charset=UTF-8');
        echo json_encode([
            'success' => false,
            'message' => 'Too many requests. Please try again later.',
            'retry_after' => $windowSec,
            'timestamp' => date('c')
        ]);
        exit();
    }
}
