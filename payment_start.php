<?php
// payment_start.php - Unified Payment Entry Point (Client)
// ==============================================================================
// INPUT (POST):
//  - order_type
//  - order_id
//  - currency (optional)
//  - csrf_token
//  - payment_token (optional, for guest orders)
// ==============================================================================

header("Cache-Control: no-cache, no-store, must-revalidate");
header('Content-Type: text/html; charset=utf-8');

ini_set('display_errors', 0);
error_reporting(E_ALL);

if (session_status() === PHP_SESSION_NONE) session_start();
if (!isset($_SESSION['user_id'])) { header("Location: login.php"); exit; }

require_once 'db_connect.php';
require_once 'PaymentEngine.php';

// Support legacy GET flow: payment_start.php?order_id=...&t=...
if ($_SERVER['REQUEST_METHOD'] === 'GET' && isset($_GET['order_id'], $_GET['t'])) {
    $orderId = (int)$_GET['order_id'];
    $token = (string)$_GET['t'];

    $sessionTokens = $_SESSION['payment_tokens'] ?? [];
    if ($orderId <= 0 || empty($sessionTokens[$orderId]) || !hash_equals($sessionTokens[$orderId], $token)) {
        http_response_code(403);
        die('Invalid token.');
    }

    if (empty($_SESSION['csrf_token'])) {
        $_SESSION['csrf_token'] = bin2hex(random_bytes(32));
    }

    // Auto-post to the secure POST handler.
    echo '<!doctype html><html><head><meta charset="utf-8"><title>Redirecting...</title></head><body>';
    echo '<form id="p" method="POST" action="payment_start.php">';
    echo '<input type="hidden" name="order_type" value="individual_order">';
    echo '<input type="hidden" name="order_id" value="'.(int)$orderId.'">';
    echo '<input type="hidden" name="payment_token" value="'.htmlspecialchars($token, ENT_QUOTES, 'UTF-8').'">';
    echo '<input type="hidden" name="csrf_token" value="'.htmlspecialchars($_SESSION['csrf_token'], ENT_QUOTES, 'UTF-8').'">';
    echo '</form><script>document.getElementById("p").submit();</script></body></html>';
    exit;
}

/* =============================================================================
   CSRF
============================================================================= */
if (empty($_SESSION['csrf_token'])) {
    $_SESSION['csrf_token'] = bin2hex(random_bytes(32));
}
function csrf_check_or_die(): void {
    if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
        http_response_code(405);
        die("Method Not Allowed");
    }
    $token = $_POST['csrf_token'] ?? '';
    if (!$token || !hash_equals($_SESSION['csrf_token'], $token)) {
        http_response_code(403);
        die("CSRF token invalid");
    }
}

/* =============================================================================
   Helpers
============================================================================= */
function post_str(string $k, string $d=''): string {
    return isset($_POST[$k]) ? trim((string)$_POST[$k]) : $d;
}
function post_int(string $k, int $d=0): int {
    return isset($_POST[$k]) ? (int)$_POST[$k] : $d;
}
function safe_order_type(string $s): string {
    $s = strtolower(trim($s));
    $s = preg_replace('/[^a-z0-9_]+/i','', $s);
    return (string)$s;
}
function redirect_result(int $txnId, string $status='failed', string $msg=''): void {
    $base = ps_getAppBaseUrl();
    $url = $base . "/client_payment_result.php?txn=" . $txnId . "&status=" . urlencode($status);
    if ($msg !== '') $url .= "&msg=" . urlencode($msg);
    header("Location: ".$url);
    exit;
}

function resolve_order_payment(string $orderType, int $orderId, int $userId, string $paymentToken): array {
    global $pdo;

    if ($orderType === 'individual_order' || $orderType === 'individual_orders') {
        $st = $pdo->prepare("SELECT id, user_id, total_price, payment_status, payment_method FROM individual_orders WHERE id=? LIMIT 1");
        $st->execute([$orderId]);
        $row = $st->fetch(PDO::FETCH_ASSOC);
        if (!$row) return ['ok'=>false, 'error'=>'ORDER_NOT_FOUND'];

        $owner = $row['user_id'] ?? null;
        if ($owner !== null && (int)$owner !== $userId) {
            return ['ok'=>false, 'error'=>'FORBIDDEN'];
        }
        if ($owner === null) {
            $tokens = $_SESSION['payment_tokens'] ?? [];
            if ($paymentToken === '' || empty($tokens[$orderId]) || !hash_equals($tokens[$orderId], $paymentToken)) {
                return ['ok'=>false, 'error'=>'INVALID_TOKEN'];
            }
        }

        if (($row['payment_method'] ?? '') === 'cod') {
            return ['ok'=>false, 'error'=>'PAYMENT_METHOD_NOT_ONLINE'];
        }
        if (($row['payment_status'] ?? '') === 'paid') {
            return ['ok'=>false, 'error'=>'ALREADY_PAID'];
        }

        return [
            'ok' => true,
            'amount' => (float)$row['total_price'],
            'currency' => 'SAR',
            'order_type' => 'individual_order',
            'order_id' => (int)$row['id'],
        ];
    }

    if ($orderType === 'subscription_transaction' || $orderType === 'subscription_transactions') {
        $st = $pdo->prepare("SELECT id, client_id, amount, status FROM subscription_transactions WHERE id=? LIMIT 1");
        $st->execute([$orderId]);
        $row = $st->fetch(PDO::FETCH_ASSOC);
        if (!$row) return ['ok'=>false, 'error'=>'TXN_NOT_FOUND'];
        if ((int)$row['client_id'] !== $userId) return ['ok'=>false, 'error'=>'FORBIDDEN'];

        $status = strtolower((string)($row['status'] ?? ''));
        if (in_array($status, ['paid','completed'], true)) {
            return ['ok'=>false, 'error'=>'ALREADY_PAID'];
        }

        return [
            'ok' => true,
            'amount' => (float)$row['amount'],
            'currency' => 'SAR',
            'order_type' => 'subscription_transaction',
            'order_id' => (int)$row['id'],
        ];
    }

    return ['ok'=>false, 'error'=>'UNSUPPORTED_ORDER_TYPE'];
}

/* =============================================================================
   Start
============================================================================= */
csrf_check_or_die();

$userId = (int)$_SESSION['user_id'];
$orderType = safe_order_type(post_str('order_type', ''));
$orderId   = post_int('order_id', 0);
$paymentToken = post_str('payment_token', '');
$currency  = strtoupper(post_str('currency', 'SAR'));

if ($orderType === '' || $orderId <= 0) {
    http_response_code(400);
    die("Invalid payment request");
}

$resolved = resolve_order_payment($orderType, $orderId, $userId, $paymentToken);
if (empty($resolved['ok'])) {
    http_response_code(403);
    die($resolved['error'] ?? 'Forbidden');
}

$amount = (float)$resolved['amount'];
if ($amount <= 0) {
    http_response_code(400);
    die("Invalid payment amount");
}

if (!preg_match('/^[A-Z]{3,5}$/', $currency)) {
    $currency = 'SAR';
}

/* =============================================================================
   Create TXN + Start Gateway
============================================================================= */
$txnId = 0;

try {
    $txnId = PaymentEngine::createTxn($resolved['order_type'], (int)$resolved['order_id'], $userId, $amount, $currency);

    $customer = [
        'name'  => (string)($_SESSION['name'] ?? ('User '.$userId)),
        'email' => (string)($_SESSION['email'] ?? ''),
        'phone' => (string)($_SESSION['phone'] ?? ''),
        'city'  => (string)($_SESSION['city'] ?? 'Riyadh'),
        'country' => 'SA',
        'street1' => (string)($_SESSION['address'] ?? 'N/A'),
        'zip' => (string)($_SESSION['zip'] ?? '00000'),
        'state' => (string)($_SESSION['state'] ?? 'Riyadh'),
    ];

    $res = PaymentEngine::startPayment($txnId, $customer);

    if (empty($res['ok']) || empty($res['redirect_url'])) {
        PaymentEngine::setTxnStatus($txnId, 'failed', null, $res);
        redirect_result($txnId, 'failed', $res['error'] ?? 'PAYMENT_INIT_FAILED');
    }

    header("Location: ".$res['redirect_url']);
    exit;
} catch (Exception $e) {
    if ($txnId > 0) {
        try {
            PaymentEngine::setTxnStatus($txnId, 'failed', null, [
                'ok' => false,
                'error' => 'EXCEPTION',
                'message' => $e->getMessage(),
            ]);
        } catch (Exception $e2) {
            // ignore
        }
        redirect_result($txnId, 'failed', 'EXCEPTION');
    }

    http_response_code(500);
    die("Payment error");
}
?>
