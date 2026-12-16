<?php
declare(strict_types=1);
if (PHP_SAPI !== 'cli') {
    http_response_code(404);
    exit;
}
require __DIR__ . '/../config.php';

verify(hasMysql() && extension_loaded('pdo_mysql') && extension_loaded('mysqlnd'), 'PDO MySQL + mysqlnd');
verify(defined('PDO::MYSQL_ATTR_SSL_VERIFY_SERVER_CERT') && defined('PDO::MYSQL_ATTR_SSL_CIPHER'), 'TLS options');

// Changes are confined to this CLI test process. No real connection is opened.
$settings = ['DB_HOST' => 'db.invalid', 'DB_PORT' => '4567', 'DB_NAME' => 'test',
    'DB_USERNAME' => 'test-user', 'DB_PASSWORD' => 'test-marker'];
foreach ($settings as $key => $_) {
    putenv($key);
}
verify(database() === null, 'unconfigured');
foreach ($settings as $key => $value) {
    putenv("$key=$value");
}

final class TestSession extends PDO
{
    public array $queries = [];
    public function __construct(private mixed $cipher) {}

    public function query(string $query, ?int $fetchMode = null, mixed ...$args): PDOStatement|false
    {
        $this->queries[] = $query;
        return new class($this->cipher) extends PDOStatement {
            public function __construct(private mixed $cipher) {}
            public function fetchColumn(int $column = 0): mixed
            {
                return $column === 1 ? $this->cipher : 'Ssl_cipher';
            }
        };
    }

    public function exec(string $statement): int|false
    {
        $this->queries[] = $statement;
        return 0;
    }
}

$probe = "SHOW SESSION STATUS LIKE 'Ssl_cipher'";
$connect = function ($dsn, $user, $password, $options) use (&$attempts, &$session, &$received) {
    ++$attempts;
    $received = $options;
    if (!$session) {
        throw new PDOException("$dsn $user $password");
    }
    return $session;
};
$attempts = 0;
$session = new TestSession('TLS_AES_256_GCM_SHA384');
verify(database($connect) === $session && $session->queries === [$probe, "SET time_zone = '+00:00'"], 'encrypted session');
verify($received[PDO::MYSQL_ATTR_SSL_VERIFY_SERVER_CERT] === false
    && $received[PDO::MYSQL_ATTR_SSL_CIPHER] === 'DEFAULT', 'constructor TLS options');

foreach (['', '  ', false, null] as $cipher) {
    $attempts = 0;
    $session = $cipher === null ? null : new TestSession($cipher);
    try {
        database($connect);
        throw new LogicException('Unsafe connection accepted');
    } catch (RuntimeException $error) {
        verify($error->getMessage() === 'Database tidak tersedia.' && !$error->getPrevious(), 'sanitized error');
        verify($attempts === 1 && (!$session || $session->queries === [$probe]), 'no fallback or application SQL');
    }
}
