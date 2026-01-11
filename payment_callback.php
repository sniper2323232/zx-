<?php
require_once 'db_connect.php';
require_once 'PaymentConfig.php';

header('Content-Type: application/json; charset=utf-8');

// Read raw payload (optional, kept for compatibility).
$data = file_get_contents('php://input');

// Require callback token (reuse webhook token setting).
$tokenRequired = ps_getSystemSetting('payment_webhook_token', '');
if ($tokenRequired === '') {
    http_response_code(500);
    echo json_encode(['status' => 'error', 'message' => 'Callback token not configured']);
    exit;
}

$reqToken = $_GET['token'] ?? ($_POST['token'] ?? ($_SERVER['HTTP_X_CALLBACK_TOKEN'] ?? ''));
if (!$reqToken || !hash_equals($tokenRequired, (string)$reqToken)) {
    http_response_code(403);
    echo json_encode(['status' => 'error', 'message' => 'Forbidden']);
    exit;
}

// Input (support GET/POST).
$order_id = (int)($_GET['order_id'] ?? ($_POST['order_id'] ?? 0));
$payment_status = strtolower(trim((string)($_GET['status'] ?? ($_POST['status'] ?? 'failed'))));

if ($order_id > 0 && $payment_status === 'paid') {
    // Verify order eligibility.
    $stmt = $pdo->prepare("SELECT id, payment_status, payment_method FROM individual_orders WHERE id = ? LIMIT 1");
    $stmt->execute([$order_id]);
    $ord = $stmt->fetch(PDO::FETCH_ASSOC);

    if (!$ord) {
        http_response_code(404);
        echo json_encode(['status' => 'error', 'message' => 'Order not found']);
        exit;
    }

    if (($ord['payment_method'] ?? '') === 'cod') {
        http_response_code(409);
        echo json_encode(['status' => 'error', 'message' => 'Order is COD']);
        exit;
    }

    if (($ord['payment_status'] ?? '') === 'paid') {
        echo json_encode(['status' => 'success', 'message' => 'Already paid']);
        exit;
    }

    try {
        $sql = "UPDATE individual_orders SET payment_status = 'paid', status = 'pending' WHERE id = ?";
        $stmt = $pdo->prepare($sql);
        $stmt->execute([$order_id]);

        echo json_encode(['status' => 'success', 'message' => 'Order updated.']);
    } catch (Exception $e) {
        http_response_code(500);
        echo json_encode(['status' => 'error', 'message' => 'Database error']);
    }
} else {
    http_response_code(400);
    echo json_encode(['status' => 'failure', 'message' => 'Invalid or failed payment status.']);
}
?>
