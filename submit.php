<?php
declare(strict_types=1);
header('Content-Type: application/json; charset=utf-8');
header('Access-Control-Allow-Origin: *');

// Только POST
if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    http_response_code(405);
    exit('{"ok":false,"error":"method"}');
}

// Honeypot — защита от ботов
if (!empty($_POST['hp'])) {
    echo json_encode(['ok' => true]);
    exit;
}

// Санитизация входных данных
$name    = trim($_POST['name'] ?? '');
$phone   = preg_replace('/[^\d+]/', '', $_POST['phone'] ?? '');
$sid     = filter_var($_POST['service_id'] ?? 0, FILTER_VALIDATE_INT,
            ['options' => ['min_range' => 1, 'max_range' => 5]]);
$comment = trim($_POST['comment'] ?? '');

// Валидация
if (mb_strlen($name) < 2 || mb_strlen($name) > 120) {
    http_response_code(422); exit('{"ok":false,"error":"name"}');
}
if (!preg_match('/^\+?\d{10,15}$/', $phone)) {
    http_response_code(422); exit('{"ok":false,"error":"phone"}');
}
if (!$sid) {
    http_response_code(422); exit('{"ok":false,"error":"service"}');
}

// Подключение к БД (PDO)
try {
    $pdo = new PDO(
        'mysql:host=localhost;dbname=klimaty_tm;charset=utf8mb4',
        'app_user', 'STRONG_PASS',
        [PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION]
    );
} catch (PDOException $e) {
    http_response_code(500);
    exit('{"ok":false,"error":"db"}');
}

// Подготовленный запрос — защита от SQL-инъекций
$stmt = $pdo->prepare('
    INSERT INTO requests (service_id, client_name, client_phone, comment)
    VALUES (:sid, :name, :phone, :comment)
');
$stmt->execute([
    ':sid'     => $sid,
    ':name'    => $name,
    ':phone'   => $phone,
    ':comment' => $comment,
]);

echo json_encode([
    'ok'         => true,
    'request_id' => (int)$pdo->lastInsertId(),
]);