<?php
declare(strict_types=1);

ini_set('display_errors', '0');
header('Content-Type: application/json; charset=utf-8');
header('Cache-Control: no-store');
header('Vary: Origin');

function respond(int $status, string $message, mixed $data = null): never
{
    $json = json_encode(['success' => $status < 400, 'message' => $message, 'data' => $data], JSON_THROW_ON_ERROR);
    http_response_code($status);
    echo $json;
    exit;
}

set_exception_handler(static function (Throwable $error): void {
    respond(500, 'Kesalahan server.');
});

function cors(string $methods): string
{
    $origin = $_SERVER['HTTP_ORIGIN'] ?? null;
    if ($origin !== null) {
        $allowed = array_map('trim', explode(',', (string)getenv('CORS_ALLOWED_ORIGINS')));
        if (in_array($origin, ['', '*', 'null'], true) || !in_array($origin, $allowed, true)) {
            respond(403, 'Origin ditolak.');
        }
        header("Access-Control-Allow-Origin: $origin");
    }
    $method = $_SERVER['REQUEST_METHOD'];
    if ($method === 'OPTIONS') {
        $requested = $_SERVER['HTTP_ACCESS_CONTROL_REQUEST_METHOD'] ?? 'OPTIONS';
        $headers = strtolower($_SERVER['HTTP_ACCESS_CONTROL_REQUEST_HEADERS'] ?? '');
        if (!in_array($requested, explode(', ', $methods), true)
            || array_diff(array_map('trim', explode(',', $headers)), ['', 'content-type', 'authorization'])) {
            respond(403, 'Preflight ditolak.');
        }
        header("Access-Control-Allow-Methods: $methods");
        header('Access-Control-Allow-Headers: Content-Type, Authorization');
        http_response_code(204);
        exit;
    }
    if (!in_array($method, explode(', ', $methods), true)) {
        header("Allow: $methods");
        respond(405, 'Metode tidak didukung.');
    }
    return $method;
}
