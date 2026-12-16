<?php
declare(strict_types=1);

if (PHP_SAPI !== 'cli') {
    http_response_code(404);
    exit;
}

// Execute the real router in an isolated process without any database settings.
function checkAccess(array $env, array $server, int $status): void
{
    $script = <<<'PHP'
    $_SERVER = json_decode(stream_get_contents(STDIN), true);
    register_shutdown_function(function () { exit(http_response_code() === EXPECTED ? 0 : 1); });
    require 'router.php';
    PHP;
    $process = proc_open([PHP_BINARY, '-r', str_replace('EXPECTED', (string)$status, $script)],
        [['pipe', 'r'], ['pipe', 'w'], ['pipe', 'w']], $pipes, dirname(__DIR__), $env);
    fwrite($pipes[0], json_encode($server));
    fclose($pipes[0]);
    $output = stream_get_contents($pipes[1]) . stream_get_contents($pipes[2]);
    fclose($pipes[1]);
    fclose($pipes[2]);
    verify(proc_close($process) === 0 && !str_contains($output, $server['HTTP_AUTHORIZATION'] ?? 'Bearer '),
        "HTTP $status");
}

$sample = bin2hex(random_bytes(32));
$settings = ['TASKS_MAINTENANCE' => '0', 'TASKS_ACCESS_CODE_SHA256' => hash('sha256', $sample),
    'CORS_ALLOWED_ORIGINS' => 'https://client.invalid'];
$patch = ['REQUEST_METHOD' => 'PATCH', 'REQUEST_URI' => '/tasks.php'];
$authorized = ['HTTP_AUTHORIZATION' => 'Bearer ' . $sample] + $patch;
checkAccess([], $authorized, 503);
checkAccess(['TASKS_MAINTENANCE' => '1'] + $settings, $authorized, 503);
checkAccess(['TASKS_MAINTENANCE' => '0'], $authorized, 503);
checkAccess(['TASKS_ACCESS_CODE_SHA256' => 'bad'] + $settings, $authorized, 503);
checkAccess($settings, $patch, 401);
checkAccess($settings, ['HTTP_AUTHORIZATION' => 'Bearer invalid'] + $patch, 401);
checkAccess($settings, ['HTTP_AUTHORIZATION' => 'Basic ' . $sample] + $patch, 401);
// Authorized requests reach ID validation without connecting to MySQL.
checkAccess($settings, $authorized, 422);
$preflight = ['REQUEST_METHOD' => 'OPTIONS', 'HTTP_ORIGIN' => 'https://client.invalid',
    'HTTP_ACCESS_CONTROL_REQUEST_METHOD' => 'PATCH',
    'HTTP_ACCESS_CONTROL_REQUEST_HEADERS' => 'Authorization, Content-Type'] + $patch;
checkAccess($settings, $preflight, 204);
checkAccess($settings, ['HTTP_ORIGIN' => 'https://client.invalid.evil'] + $preflight, 403);
checkAccess($settings, ['HTTP_ACCESS_CONTROL_REQUEST_HEADERS' => 'X-Unsafe'] + $preflight, 403);
checkAccess([], ['REQUEST_URI' => '/health.php', 'REQUEST_METHOD' => 'GET'], 200);
