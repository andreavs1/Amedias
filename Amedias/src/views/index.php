
<?php

require_once dirname(__DIR__) . '/config/app.php';
require_once dirname(__DIR__) . '/config/session.php';

if (!isset($_SESSION['user_id'])) {
    header('Location: ' . APP_URL . '/src/views/auth/login.php');
    exit;
}

require __DIR__ . '/_layouts/layout.php';
?>