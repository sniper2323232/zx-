<?php
require_once __DIR__ . '/auth.php';
requireRole(['client']);
require_once __DIR__ . '/db_connect.php';
require_once __DIR__ . '/PaymentConfig.php';

$manualEnabled = ps_getSystemSetting('manual_payment_enabled', '0') === '1';
if (!$manualEnabled) {
    http_response_code(403);
    die('Manual payments are disabled.');
}

if (empty($_SESSION['csrf_token'])) {
    $_SESSION['csrf_token'] = bin2hex(random_bytes(32));
}

$orderId = (int)($_GET['order_id'] ?? 0);
if ($orderId <= 0) {
    die('Invalid order.');
}

// NOTE: orders table has no user_id in schema; keep check minimal.
$stmt = $pdo->prepare("SELECT * FROM orders WHERE id = ? LIMIT 1");
$stmt->execute([$orderId]);
$order = $stmt->fetch(PDO::FETCH_ASSOC);

if (!$order || ($order['status'] ?? '') !== 'pending_payment') {
    die('Order not eligible for payment.');
}

// Create a local payment record (manual flow only).
$stmt = $pdo->prepare("
    INSERT INTO payments (order_id, method, amount)
    VALUES (?, 'online', ?)
");
$stmt->execute([$orderId, $order['total'] ?? 0]);
$paymentId = (int)$pdo->lastInsertId();
?>
<!DOCTYPE html>
<html lang="ar" dir="rtl">
<head>
    <meta charset="UTF-8">
    <title>Manual Payment</title>
    <style>
        body { font-family: Arial, sans-serif; background:#f4f6f9; text-align:center; padding:50px; }
        .box { background:white; padding:30px; border-radius:10px; max-width:400px; margin:auto; }
        button { padding:15px 30px; font-size:18px; background:#27ae60; color:white; border:none; border-radius:8px; cursor:pointer; }
    </style>
</head>
<body>

<div class="box">
    <h2>Manual Payment</h2>
    <p>Order: <strong>#<?= $orderId ?></strong></p>
    <p>Amount: <strong><?= number_format((float)($order['total'] ?? 0), 2) ?></strong></p>

    <form method="POST" action="payment_success.php">
        <input type="hidden" name="order_id" value="<?= $orderId ?>">
        <input type="hidden" name="payment_id" value="<?= $paymentId ?>">
        <input type="hidden" name="csrf_token" value="<?= htmlspecialchars($_SESSION['csrf_token'], ENT_QUOTES, 'UTF-8') ?>">
        <button type="submit">Confirm Payment</button>
    </form>
</div>

</body>
</html>
