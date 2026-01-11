<?php
header("Cache-Control: no-cache, no-store, must-revalidate");
header('Content-Type: text/html; charset=utf-8');

if (session_status() === PHP_SESSION_NONE) session_start();
if (!isset($_SESSION['user_id'])) { header("Location: login.php"); exit; }

require_once 'db_connect.php';
require_once 'PaymentConfig.php';

$tx_id = isset($_GET['tx_id']) ? (int)$_GET['tx_id'] : 0;
$t = $_GET['t'] ?? '';

if ($tx_id <= 0) { http_response_code(400); die("Invalid transaction"); }
if (empty($_SESSION['sub_pay_tokens'][$tx_id]) || !hash_equals($_SESSION['sub_pay_tokens'][$tx_id], (string)$t)) {
    http_response_code(403);
    die("Invalid token");
}

// Verify transaction belongs to user
$stmt = $pdo->prepare("SELECT id, client_id, amount, status FROM subscription_transactions WHERE id=? LIMIT 1");
$stmt->execute([$tx_id]);
$tx = $stmt->fetch(PDO::FETCH_ASSOC);
if (!$tx) { http_response_code(404); die("Transaction not found"); }
if ((int)$tx['client_id'] !== (int)$_SESSION['user_id']) {
    http_response_code(403);
    die("Forbidden");
}

if (empty($_SESSION['csrf_token'])) {
    $_SESSION['csrf_token'] = bin2hex(random_bytes(32));
}
$csrf = $_SESSION['csrf_token'];
?>
<!doctype html>
<html lang="ar" dir="rtl">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>جاري تحويل الدفع</title>
  <style>
    body{font-family:Tajawal,Arial;display:flex;align-items:center;justify-content:center;min-height:100vh;margin:0;background:#f7f8ff;color:#111827}
    .card{background:#fff;padding:24px;border-radius:18px;border:1px solid #e5e7eb;box-shadow:0 10px 30px rgba(0,0,0,.06);text-align:center;max-width:420px}
    .spinner{width:44px;height:44px;border:4px solid #e5e7eb;border-top-color:#6c5ce7;border-radius:50%;animation:spin 1s linear infinite;margin:12px auto}
    @keyframes spin{to{transform:rotate(360deg)}}
  </style>
</head>
<body>
  <div class="card">
    <div class="spinner"></div>
    <div>جارٍ تحويلك لبوابة الدفع...</div>
  </div>

  <form id="payForm" method="POST" action="payment_start.php">
    <input type="hidden" name="order_type" value="subscription_transaction">
    <input type="hidden" name="order_id" value="<?php echo (int)$tx_id; ?>">
    <input type="hidden" name="csrf_token" value="<?php echo htmlspecialchars($csrf, ENT_QUOTES, 'UTF-8'); ?>">
  </form>
  <script>
    document.getElementById('payForm').submit();
  </script>
</body>
</html>
