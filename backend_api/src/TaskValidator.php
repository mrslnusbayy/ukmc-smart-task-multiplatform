<?php
declare(strict_types=1);

final class TaskValidator
{
    public static function validate(array $fields, bool $create = false): array
    {
        if ($create) {
            $fields += ['title' => null, 'note' => null, 'priority' => 'Medium', 'deadline' => null];
        }
        if (!$fields || ($create && array_key_exists('done', $fields))) {
            throw new InvalidArgumentException('Field tugas tidak valid.');
        }
        foreach ($fields as $key => $value) {
            $fields[$key] = match ($key) {
                'title' => self::title($value),
                'note' => self::note($value),
                'priority' => self::priority($value),
                'deadline' => self::deadline($value),
                'done' => self::done($value),
                default => throw new InvalidArgumentException('Field tidak dikenal.'),
            };
        }
        return $fields;
    }

    private static function title(mixed $v): string
    {
        if (!is_string($v) || !preg_match('/\S/u', $v) || !preg_match('/^.{1,255}$/usD', trim($v))) {
            throw new InvalidArgumentException('Judul wajib diisi, maksimal 255 karakter.');
        }
        return trim($v);
    }

    private static function note(mixed $v): ?string
    {
        if ($v !== null && (!is_string($v) || strlen($v) > 65535)) {
            throw new InvalidArgumentException('Catatan tidak valid.');
        }
        return $v;
    }

    private static function priority(mixed $v): string
    {
        if (!in_array($v, ['Low', 'Medium', 'High'], true)) {
            throw new InvalidArgumentException('Prioritas tidak valid.');
        }
        return $v;
    }

    private static function deadline(mixed $v): string
    {
        if (!is_string($v) || !preg_match('/^([1-9][0-9]{3})-([0-9]{2})-([0-9]{2})$/D', $v, $m)
            || !checkdate((int)$m[2], (int)$m[3], (int)$m[1])) {
            throw new InvalidArgumentException('Tanggal harus valid dalam format YYYY-MM-DD.');
        }
        return $v;
    }

    private static function done(mixed $v): int
    {
        return match ($v) {
            true, 1, '1' => 1,
            false, 0, '0' => 0,
            default => throw new InvalidArgumentException('Status tidak valid.'),
        };
    }
}
