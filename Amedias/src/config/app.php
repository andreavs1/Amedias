
<?php


require_once __DIR__ . '/env.php';

define('APP_NAME', env('APP_NAME', 'Amedias'));
define('APP_ENV', env('APP_ENV', 'production'));

define('APP_DEBUG', filter_var(
    env('APP_DEBUG', false),
    FILTER_VALIDATE_BOOLEAN
));

define('APP_URL', rtrim((string) env('APP_URL', ''), '/'));

define('ROOT_PATH', dirname(__DIR__, 2));
define('ASSETS_URL', APP_URL . '/assets');
?>