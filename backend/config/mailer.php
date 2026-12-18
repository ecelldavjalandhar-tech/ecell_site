<?php
// E-Cell DAV Jalandhar - Email notification helper
// Uses PHP's built-in mail() (available on most cPanel hosts).
// Configure SMTP in cPanel > Email > MX/Email Routing for delivery.
require_once __DIR__ . '/env_loader.php';

function sendMailNotification(string $to, string $subject, string $body, string $from = null): bool {
    if (empty($to) || empty($subject) || empty($body)) return false;
    $from = $from ?: (getenv('NOTIFICATION_FROM_EMAIL') ?: getenv('SMTP_FROM') ?: 'noreply@davjalandhar.ac.in');
    $fromName = getenv('NOTIFICATION_FROM_NAME') ?: 'E-Cell DAV Jalandhar';
    $headers = sprintf(
        "From: %s <%s>\r\nReply-To: %s\r\nContent-Type: text/plain; charset=UTF-8\r\nX-Mailer: E-Cell DAV\r\n",
        $fromName, $from, $from
    );
    return @mail($to, $subject, $body, $headers);
}
