<?php
header("Cache-Control: no-cache, no-store, must-revalidate");
header('Content-Type: application/json; charset=utf-8');

if (session_status() === PHP_SESSION_NONE) session_start();
if (!isset($_SESSION['user_id'])) { echo json_encode(null); exit; }

require_once 'db_connect.php';
require_once __DIR__ . '/notif_lib.php';
$user_id = (int)$_SESSION['user_id'];

$cols = notif_get_columns($pdo);
$userCol = null;
foreach (['user_id', 'client_id', 'customer_id', 'uid'] as $col) {
  if (in_array($col, $cols, true)) { $userCol = $col; break; }
}
if (!$userCol) {
  if (function_exists('notif_log')) notif_log('check_notif: no user id column found');
  echo json_encode(null);
  exit;
}

function fix_mojibake($s) {
  if (!is_string($s) || $s === '') return $s;

  if (preg_match('/[\x{00D8}\x{00D9}]/u', $s)) {
    $try = @iconv('UTF-8', 'ISO-8859-1//IGNORE', $s);
    if ($try !== false && $try !== '') return $try;
  }

  $letters = @preg_match_all('/\p{L}/u', $s, $m1);
  if ($letters) {
    $bad = @preg_match_all('/[\x{0637}\x{0638}]/u', $s, $m2);
    if ($bad && ($bad / $letters) > 0.25) {
      $try = @iconv('UTF-8', 'Windows-1256//IGNORE', $s);
      if ($try !== false && $try !== '') return $try;
    }
  }

  return $s;
}

$last_seen = 0;
try {
  $stmt = $pdo->prepare("SELECT last_seen_id FROM user_notification_state WHERE user_id=? LIMIT 1");
  $stmt->execute([$user_id]);
  $last_seen = (int)($stmt->fetchColumn() ?: 0);
} catch (Exception $e) {
  $last_seen = 0;
}

// If notifications were cleared and IDs restarted, last_seen might stay higher
// than any existing row, causing the query to return nothing. Reset when needed.
$max_id = 0;
try {
  $stmt = $pdo->prepare("
    SELECT MAX(id) FROM notifications
    WHERE ($userCol = ? OR $userCol IS NULL OR $userCol = 0)
  ");
  $stmt->execute([$user_id]);
  $max_id = (int)($stmt->fetchColumn() ?: 0);
} catch (Exception $e) {
  $max_id = 0;
}

if ($max_id > 0 && $last_seen >= $max_id) {
  $last_seen = 0;
  try {
    $stmt = $pdo->prepare("
      INSERT INTO user_notification_state (user_id, last_seen_id)
      VALUES (?, 0)
      ON DUPLICATE KEY UPDATE last_seen_id = VALUES(last_seen_id)
    ");
    $stmt->execute([$user_id]);
  } catch (Exception $e) {
    // Ignore DB errors here so the response keeps working
  }
}

// محاولة أولى: البحث بـ client_id (الأولوية)
try {
  $stmt = $pdo->prepare("
    SELECT id, title, message, image, link
    FROM notifications
    WHERE $userCol = ? AND id > ?
    ORDER BY id ASC
    LIMIT 1
  ");
  $stmt->execute([$user_id, $last_seen]);
  $n = $stmt->fetch(PDO::FETCH_ASSOC);
} catch (Exception $e) {
  $n = null;
}

// إذا لم نجد بـ client_id، لا نبحث عن NULL (لأنه قد يسبب مشاكل)
if (!$n) {
  // البحث في جميع الإشعارات (إذا كانت للجميع)
  try {
    $stmt = $pdo->prepare("
      SELECT id, title, message, image, link
      FROM notifications
      WHERE ($userCol IS NULL OR $userCol = 0)
        AND id > ?
      ORDER BY id ASC
      LIMIT 1
    ");
    $stmt->execute([$last_seen]);
    $n = $stmt->fetch(PDO::FETCH_ASSOC);
  } catch (Exception $e) {
    $n = null;
  }
}

if (!$n) { echo json_encode(null); exit; }

$img = null;
if (!empty($n['image'])) {
  $img = $n['image'];
  if (strpos($img, 'http://') !== 0 && strpos($img, 'https://') !== 0 && strpos($img, '/') !== 0 && strpos($img, 'uploads/') !== 0) {
    $img = 'uploads/' . $img;
  }
}

$defaultTitle = json_decode('"\\u0625\\u0634\\u0639\\u0627\\u0631"');

$title = !empty($n['title']) ? fix_mojibake($n['title']) : $defaultTitle;
$msg   = !empty($n['message']) ? fix_mojibake($n['message']) : '';

echo json_encode([
  'id'    => (int)$n['id'],
  'title' => $title,
  'msg'   => $msg,
  'img'   => $img,
  'link'  => !empty($n['link']) ? $n['link'] : null
]);
?>
