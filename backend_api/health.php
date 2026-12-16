<?php
declare(strict_types=1);
require __DIR__ . '/src/http.php';
cors('GET, OPTIONS');
require __DIR__ . '/config.php';

$status = ['api' => 'ok', 'php' => PHP_VERSION, 'pdo_mysql' => hasMysql(), 'database' => 'not_checked'];
if (!$status['pdo_mysql']) {
    respond(503, 'Driver pdo_mysql tidak tersedia.', $status);
}
try {
    $db = database();
    if ($db) {
        $db->query('SELECT 1')->fetchColumn();
    }
    $status['database'] = $db ? 'connected' : 'not_configured';
} catch (Throwable) {
    $status['database'] = 'unavailable';
    respond(503, 'Database tidak tersedia.', $status);
}
respond(200, 'API aktif.', $status);
