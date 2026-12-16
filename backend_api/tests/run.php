<?php
declare(strict_types=1);
if (PHP_SAPI !== 'cli') {
    http_response_code(404);
    exit;
}
require __DIR__ . '/../src/TaskValidator.php';
require __DIR__ . '/../src/task.php';

$count = 0;
function verify(bool $ok, string $label): void
{
    global $count;
    if (!$ok) {
        throw new RuntimeException($label);
    }
    ++$count;
}

foreach ([
    'title' => [' Belajar '], 'note' => [null, 'isi'],
    'priority' => ['Low', 'Medium', 'High'], 'deadline' => ['2024-02-29'],
    'done' => [true, false, 0, 1, '0', '1']
] as $field => $values) {
    foreach ($values as $value) {
        $expected = $field === 'done' ? (int)$value : ($field === 'title' ? trim($value) : $value);
        verify(TaskValidator::validate([$field => $value]) === [$field => $expected], $field);
    }
}
foreach ([
    'title' => ['', " \t\n", str_repeat('a', 256)], 'priority' => ['high', null],
    'deadline' => ['2024-2-01', '2023-02-29', '2025-04-31'], 'done' => ['true', 2],
    'note' => [42, str_repeat('x', 65536)], 'id' => [1]
] as $field => $values) {
    foreach ($values as $value) {
        try {
            TaskValidator::validate([$field => $value]);
            verify(false, $field);
        } catch (InvalidArgumentException) {
            verify(true, $field);
        }
    }
}
$input = ['title' => 'A', 'deadline' => '2026-12-17'];
verify(TaskValidator::validate($input, true) === $input + ['note' => null, 'priority' => 'Medium'], 'defaults');
$stamp = '2026-12-16 10:00:00';
$row = taskJson($input + ['priority' => 'Low', 'note' => null, 'id' => '7', 'done' => '0',
    'created_at' => $stamp, 'updated_at' => $stamp]);
verify($row['id'] === 7 && $row['done'] === false && $row['note'] === ''
    && $row['created_at'] === '2026-12-16T10:00:00Z' && count($row) === 8, 'TaskItem');
require __DIR__ . "/database.php";
require __DIR__ . "/access.php";
echo "$count PASS\n";
