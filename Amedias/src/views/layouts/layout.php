
<?php

if (!isset($_SESSION['user_id'])) {
    header('Location: ' . APP_URL . '/src/views/auth/login.php');
    exit;
}
?>

<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title><?= htmlspecialchars(APP_NAME) ?></title>

    <link rel="stylesheet" href="<?= ASSETS_URL ?>/css/style.css">
</head>

<body>

    <header>
        <h1>Amedias</h1>

        <nav>
            <a href="<?= APP_URL ?>/src/views/index.php">Inicio</a>

            <a href="<?= APP_URL ?>/src/controllers/auth/logout.php">
                Cerrar sesión
            </a>
        </nav>
    </header>

    <main>
        <?php require __DIR__ . '/../dashboard/index.php'; ?>
    </main>

    <script src="<?= ASSETS_URL ?>/js/app.js"></script>

</body>
</html>
