<?php
$path = parse_url($_SERVER['REQUEST_URI'], PHP_URL_PATH);
if (in_array($path, ['/tasks.php', '/health.php'], true)) {
    require __DIR__ . $path;
} else {
    http_response_code(404);
}
