<?php
declare(strict_types=1);
require __DIR__ . '/src/http.php';
$method = cors('GET, POST, PATCH, DELETE, OPTIONS');
require __DIR__ . '/src/access.php';
requireTaskAccess();
require __DIR__ . '/config.php';
require __DIR__ . '/src/TaskValidator.php';
require __DIR__ . '/src/task.php';

if ($method === 'PATCH' || $method === 'DELETE') {
    $id = $_GET['id'] ?? null;
    if (!is_string($id) || !preg_match('/^[1-9][0-9]{0,9}$/D', $id) || $id > 4294967295) {
        respond(422, 'ID tidak valid.');
    }
}
if ($method === 'POST' || $method === 'PATCH') {
    try {
        $body = json_decode(file_get_contents('php://input'), false, 512, JSON_THROW_ON_ERROR);
        if (!is_object($body)) {
            respond(422, 'Gunakan objek JSON.');
        }
        $fields = TaskValidator::validate((array)$body, $method === 'POST');
    } catch (JsonException) {
        respond(400, 'JSON tidak valid.');
    } catch (InvalidArgumentException $e) {
        respond(422, $e->getMessage());
    }
}

$db = database() ?? throw new RuntimeException();
$select = 'SELECT id, title, note, done, priority, deadline, created_at, updated_at FROM tasks';
if ($method === 'GET') {
    respond(200, 'Daftar tugas.', array_map('taskJson', $db->query("$select ORDER BY id DESC")->fetchAll()));
}
if ($method === 'DELETE') {
    $stmt = $db->prepare('DELETE FROM tasks WHERE id = ?');
    $stmt->execute([$id]);
    if (!$stmt->rowCount()) {
        respond(404, 'Tugas tidak ditemukan.');
    }
    respond(200, 'Tugas dihapus.', ['id' => (int)$id]);
}

$db->beginTransaction();
if ($method === 'POST') {
    $stmt = $db->prepare('INSERT INTO tasks (title, note, priority, deadline, done)
                          VALUES (:title, :note, :priority, :deadline, 0)');
    $stmt->execute($fields);
    $id = $db->lastInsertId();
} else {
    // Only column names accepted by TaskValidator reach this statement.
    $set = implode(', ', array_map(fn($key) => "$key = ?", array_keys($fields)));
    $stmt = $db->prepare("UPDATE tasks SET $set WHERE id = ?");
    $stmt->execute([...array_values($fields), $id]);
}
$stmt = $db->prepare("$select WHERE id = ?");
$stmt->execute([$id]);
$row = $stmt->fetch();
if (!$row) {
    $db->rollBack();
    respond(404, 'Tugas tidak ditemukan.');
}
$db->commit();
respond($method === 'POST' ? 201 : 200, 'Tugas disimpan.', taskJson($row));
