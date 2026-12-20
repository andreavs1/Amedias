
<?php

require_once __DIR__ . '/app.php';

function database(): PDO
{
    static $connection = null;

    if ($connection instanceof PDO) {
        return $connection;
    }

    $host = env('DB_HOST', '127.0.0.1');
    $port = env('DB_PORT', '3306');
    $name = env('DB_DATABASE', 'amedias');
    $charset = env('DB_CHARSET', 'utf8mb4');

    $dsn = "mysql:host={$host};port={$port};dbname={$name};charset={$charset}";

    try {
        $connection = new PDO(
            $dsn,
            (string) env('DB_USERNAME', 'root'),
            (string) env('DB_PASSWORD', ''),
            [
                PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
                PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
                PDO::ATTR_EMULATE_PREPARES => false,
            ]
        );

        return $connection;

    } catch (PDOException $exception) {
        error_log($exception->getMessage());

        if (APP_DEBUG) {
            throw $exception;
        }

        throw new RuntimeException(
            'No se pudo establecer la conexión con la base de datos.'
        );
    }
}
?>