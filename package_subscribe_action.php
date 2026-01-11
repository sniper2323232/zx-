<?php
header("Cache-Control: no-cache, no-store, must-revalidate");
header('Content-Type: application/json; charset=utf-8');

require_once 'db_connect.php';
require_once 'PaymentConfig.php';

if (session_status() === PHP_SESSION_NONE) session_start();

function json_out(array $payload, int $code = 200): void {
    http_response_code($code);
    echo json_encode($payload, JSON_UNESCAPED_UNICODE);
    exit;
}

$client_id = isset($_SESSION['user_id']) ? (int)$_SESSION['user_id'] : 0;
if ($client_id <= 0) {
    json_out(['status' => 'error', 'message' => 'يلزم تسجيل الدخول.'], 401);
}

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    json_out(['status' => 'error', 'message' => 'Method Not Allowed'], 405);
}

if (empty($_SESSION['csrf_token'])) {
    $_SESSION['csrf_token'] = bin2hex(random_bytes(32));
}
$csrf = $_POST['csrf_token'] ?? '';
if (!$csrf || !hash_equals($_SESSION['csrf_token'], $csrf)) {
    json_out(['status' => 'error', 'message' => 'CSRF token invalid'], 403);
}

$package_id = isset($_POST['package_id']) ? (int)$_POST['package_id'] : 0;
$payment_method = strtolower(trim((string)($_POST['payment_method'] ?? '')));
if ($package_id <= 0) {
    json_out(['status' => 'error', 'message' => 'باقة غير صالحة.'], 400);
}
if (!in_array($payment_method, ['online', 'bank', 'cash'], true)) {
    json_out(['status' => 'error', 'message' => 'طريقة دفع غير صحيحة.'], 400);
}

// Check current subscription status
$stmtS = $pdo->prepare("SELECT subscription_status FROM client_details WHERE user_id=? LIMIT 1");
$stmtS->execute([$client_id]);
$st = (string)$stmtS->fetchColumn();
if (in_array($st, ['active','paused','pending_payment'], true)) {
    json_out(['status' => 'error', 'message' => 'لديك اشتراك قائم بالفعل.'], 409);
}

// Prevent duplicate pending transactions
$stmtP = $pdo->prepare("SELECT id FROM subscription_transactions WHERE client_id=? AND status IN ('pending','paid','active') ORDER BY id DESC LIMIT 1");
$stmtP->execute([$client_id]);
if ($stmtP->fetchColumn()) {
    json_out(['status' => 'error', 'message' => 'لديك طلب اشتراك قيد المعالجة.'], 409);
}

// Load package
$stmt = $pdo->prepare("SELECT id, name, price, duration_days FROM packages WHERE id=? AND is_active=1 LIMIT 1");
$stmt->execute([$package_id]);
$pkg = $stmt->fetch(PDO::FETCH_ASSOC);
if (!$pkg) {
    json_out(['status' => 'error', 'message' => 'الباقة غير متاحة حالياً.'], 404);
}

// Ensure client_details row exists
$stmt_check = $pdo->prepare("SELECT id FROM client_details WHERE user_id=? LIMIT 1");
$stmt_check->execute([$client_id]);
if (!$stmt_check->fetchColumn()) {
    $pdo->prepare("INSERT INTO client_details (user_id) VALUES (?)")->execute([$client_id]);
}

// Create subscription transaction
$gateway = '';
$env = '';
if ($payment_method === 'online') {
    $gateway = pg_getActiveGatewayCode();
    $env = ps_getPaymentEnv();
    if ($gateway === '') {
        json_out(['status' => 'error', 'message' => 'بوابة الدفع غير مفعلة حالياً.'], 400);
    }
}

$pdo->beginTransaction();
try {
    $stmtT = $pdo->prepare("
        INSERT INTO subscription_transactions
        (client_id, package_id, transaction_type, amount, payment_method, status, gateway_code, env, notes)
        VALUES (?, ?, ?, ?, ?, 'pending', ?, ?, ?)
    ");
    $stmtT->execute([
        $client_id,
        (int)$pkg['id'],
        'subscription',
        (float)$pkg['price'],
        $payment_method,
        $gateway ?: null,
        $env ?: null,
        'created_from_client'
    ]);
    $tx_id = (int)$pdo->lastInsertId();

    // Mark client as pending payment to block duplicate subscriptions
    $pdo->prepare("
        UPDATE client_details
        SET package_id = ?, subscription_status = 'pending_payment',
            subscription_start_date = NULL, subscription_end_date = NULL
        WHERE user_id = ?
    ")->execute([(int)$pkg['id'], $client_id]);

    $pdo->commit();
} catch (Exception $e) {
    $pdo->rollBack();
    json_out(['status' => 'error', 'message' => 'تعذر إنشاء عملية الاشتراك.'], 500);
}

// Online payment -> start payment flow
if ($payment_method === 'online') {
    $token = bin2hex(random_bytes(16));
    $_SESSION['sub_pay_tokens'][$tx_id] = $token;
    $payUrl = "package_payment_start.php?tx_id={$tx_id}&t={$token}";
    json_out(['status' => 'success', 'payment_url' => $payUrl]);
}

// Bank/Cash -> pending payment, no online redirect
json_out([
    'status' => 'success',
    'message' => 'تم تسجيل طلب الاشتراك. سيتم تفعيل الاشتراك بعد تأكيد الدفع.'
]);
