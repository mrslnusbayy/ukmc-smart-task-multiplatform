<?php
declare(strict_types=1);

function hasMysql(): bool
{
    return class_exists(PDO::class) && in_array('mysql', PDO::getAvailableDrivers(), true);
}

function database(?Closure $connect = null): ?PDO
{
    $values = array_map('getenv', ['DB_HOST', 'DB_PORT', 'DB_NAME', 'DB_USERNAME', 'DB_PASSWORD']);
    if ($values === array_fill(0, 5, false)) {
        return null;
    }
    [$host, $port, $name, $user, $password] = $values;
    if (in_array(false, $values, true) || in_array('', $values, true)
        || str_contains($host . $name, ';') || !preg_match('/^[1-9][0-9]{0,4}$/D', $port)
        || (int)$port > 65535) {
        throw new RuntimeException();
    }
    $connect ??= static fn($dsn, $username, $secret, $options) =>
        new PDO($dsn, $username, $secret, $options);
    try {
        $db = $connect("mysql:host=$host;port=$port;dbname=$name;charset=utf8mb4", $user, $password, [
            PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
            PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
            PDO::ATTR_EMULATE_PREPARES => false,
            // Request TLS through mysqlnd even without a CA file.
            PDO::MYSQL_ATTR_SSL_CIPHER => 'DEFAULT',
            PDO::MYSQL_ATTR_SSL_VERIFY_SERVER_CERT => false,
        ]);
        $cipher = $db->query("SHOW SESSION STATUS LIKE 'Ssl_cipher'")->fetchColumn(1);
        if (!is_string($cipher) || trim($cipher) === '') {
            throw new RuntimeException();
        }
        $db->exec("SET time_zone = '+00:00'");
        return $db;
    } catch (Throwable) {
        error_log('Koneksi database atau pemeriksaan TLS gagal.');
        throw new RuntimeException('Database tidak tersedia.');
    }
}
