<?php
declare(strict_types=1);

function requireTaskAccess(): void
{
    if (getenv('TASKS_MAINTENANCE') !== '0') {
        respond(503, 'Layanan tugas dalam pemeliharaan.');
    }
    $digest = getenv('TASKS_ACCESS_CODE_SHA256');
    if (!is_string($digest) || !preg_match('/^[a-f0-9]{64}$/D', $digest)
        || hash_equals(hash('sha256', ''), $digest)) {
        respond(503, 'Layanan tugas belum tersedia.');
    }
    $authorization = $_SERVER['HTTP_AUTHORIZATION'] ?? '';
    if (!preg_match('/^Bearer[ ]+([A-Za-z0-9._~+\/-]+=*)$/iD', $authorization, $matches)
        || !hash_equals($digest, hash('sha256', $matches[1]))) {
        header('WWW-Authenticate: Bearer');
        respond(401, 'Kode akses tidak valid.');
    }
}
