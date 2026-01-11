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

$csrf = (string)($_POST['csrf_token'] ?? '');
if (!$csrf || !hash_equals($_SESSION['csrf_token'], $csrf)) {
    http_response_code(403);
    die('CSRF token invalid.');
}

$orderId   = (int)($_POST['order_id'] ?? 0);
$paymentId = (int)($_POST['payment_id'] ?? 0);

if ($orderId <= 0 || $paymentId <= 0) {
    die('Invalid request.');
}

$pdo->beginTransaction();

try {
    // Ensure payment record matches order.
    $stmt = $pdo->prepare("SELECT id, order_id, status FROM payments WHERE id = ? AND order_id = ? LIMIT 1");
    $stmt->execute([$paymentId, $orderId]);
    $pay = $stmt->fetch(PDO::FETCH_ASSOC);
    if (!$pay) {
        throw new Exception('Payment not found.');
    }

    $stmt = $pdo->prepare("
        UPDATE payments
        SET status = 'paid', transaction_id = ?
        WHERE id = ?
        LIMIT 1
    ");
    $stmt->execute([
        'TXN-' . time(),
        $paymentId
    ]);

    $stmt = $pdo->prepare("
        UPDATE orders
        SET status = 'completed'
        WHERE id = ?
        LIMIT 1
    ");
    $stmt->execute([$orderId]);

    $pdo->commit();

    header("Location: client_orders.php?paid=1");
    exit;
} catch (Exception $e) {
    $pdo->rollBack();
    http_response_code(500);
    die('Payment update failed.');
}
?>
