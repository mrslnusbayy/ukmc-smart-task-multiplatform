<?php
declare(strict_types=1);

function taskJson(array $row): array
{
    $row['id'] = (int)$row['id'];
    $row['done'] = (bool)$row['done'];
    $row['note'] ??= '';
    foreach (['created_at', 'updated_at'] as $key) {
        $row[$key] = str_replace(' ', 'T', $row[$key]) . 'Z';
    }
    return $row;
}
