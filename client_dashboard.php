<?php
header("Cache-Control: no-cache, no-store, must-revalidate");
header('Content-Type: text/html; charset=utf-8');
if (session_status() === PHP_SESSION_NONE) session_start();
if (!isset($_SESSION['user_id'])) { header('Location: login.php'); exit; }

require_once 'db_connect.php';

function ar($u) {
    return json_decode('"' . $u . '"');
}

function fix_mojibake($s) {
    if (!is_string($s) || $s === '') return $s;

    // Common mojibake pattern: "أکآ§أ™â€‍..." when UTF-8 bytes were read as Latin-1
    if (preg_match('/[\\x{00D8}\\x{00D9}]/u', $s)) {
        $try = @iconv('UTF-8', 'ISO-8859-1//IGNORE', $s);
        if ($try !== false && $try !== '') return $try;
    }

    // Common mojibake pattern: lots of "ط·"/"ط¸" when UTF-8 bytes were read as Windows-1256
    $letters = @preg_match_all('/\\p{L}/u', $s, $m1);
    if ($letters) {
        $bad = @preg_match_all('/[\\x{0637}\\x{0638}]/u', $s, $m2);
        if ($bad && ($bad / $letters) > 0.25) {
            $try = @iconv('UTF-8', 'Windows-1256//IGNORE', $s);
            if ($try !== false && $try !== '') return $try;
        }
    }

    return $s;
}

$client_id   = (int)$_SESSION['user_id'];
$client_name = explode(' ', $_SESSION['name'] ?? ar('\\u0632\\u0627\\u0626\\u0631'))[0];
$today       = date('Y-m-d');
$hour        = (int)date('H');

$greeting = ($hour < 12) ? ar('\\u0635\\u0628\\u0627\\u062d \\u0627\\u0644\\u062e\\u064a\\u0631') : ar('\\u0645\\u0633\\u0627\\u0621 \\u0627\\u0644\\u062e\\u064a\\u0631');

$settings = [];
try {
    $settings = $pdo->query("SELECT setting_key, setting_value FROM system_settings")->fetchAll(PDO::FETCH_KEY_PAIR);
} catch (Exception $e) {
    $settings = [];
}

$sub_info = [
    'name' => ar('\\u0628\\u062f\\u0648\\u0646 \\u0628\\u0627\\u0642\\u0629'),
    'days' => 0,
    'percent' => 0,
    'status' => 'inactive',
    'label' => ar('\\u063a\\u064a\\u0631 \\u0646\\u0634\\u0637'),
    'end_date' => null,
    'grace_end_date' => null,
    'target_label' => ar('\\u0644\\u0645 \\u064a\\u062a\\u0645 \\u062a\\u0641\\u0639\\u064a\\u0644 \\u0627\\u0634\\u062a\\u0631\\u0627\\u0643 \\u0628\\u0639\\u062f'),
];

try {
    $graceDays = 30;
    if (!empty($settings['grace_period_days']) && is_numeric($settings['grace_period_days'])) {
        $graceDays = max(0, (int)$settings['grace_period_days']);
    }

    $stmt = $pdo->prepare("SELECT cd.subscription_start_date, cd.subscription_end_date, p.name, p.duration_days FROM client_details cd LEFT JOIN packages p ON cd.package_id = p.id WHERE cd.user_id = ? LIMIT 1");
    $stmt->execute([$client_id]);
    $sub = $stmt->fetch(PDO::FETCH_ASSOC);

    if ($sub && !empty($sub['subscription_start_date'])) {
        $now = new DateTime();
        $start = new DateTime($sub['subscription_start_date']);
        if (!empty($sub['subscription_end_date'])) {
            $end = new DateTime($sub['subscription_end_date']);
        } else {
            $dur = !empty($sub['duration_days']) && is_numeric($sub['duration_days']) ? (int)$sub['duration_days'] : 30;
            $end = (clone $start)->modify("+{$dur} days");
        }
        $graceEnd = (clone $end)->modify("+{$graceDays} days");

        $sub_info['name'] = $sub['name'] ?: $sub_info['name'];
        $sub_info['end_date'] = $end->format('Y-m-d');
        $sub_info['grace_end_date'] = $graceEnd->format('Y-m-d');

        if ($now <= $end) {
            $sub_info['status'] = 'active';
            $sub_info['label']  = ar('\\u0646\\u0634\\u0637');
            $sub_info['target_label'] = ar('\\u0645\\u062a\\u0628\\u0642\\u064a \\u0641\\u064a \\u0628\\u0627\\u0642\\u062a\\u0643 \\u062d\\u062a\\u0649 \\u0646\\u0647\\u0627\\u064a\\u0629 \\u0627\\u0644\\u0627\\u0634\\u062a\\u0631\\u0627\\u0643');
            $total  = max(1, (int)$start->diff($end)->days);
            $remain = max(0, (int)$now->diff($end)->days);
            $sub_info['days']    = $remain;
            $sub_info['percent'] = (int)max(0, min(100, round(($remain / $total) * 100)));
        } elseif ($now <= $graceEnd) {
            $sub_info['status'] = 'grace';
            $sub_info['label']  = ar('\\u0633\\u0645\\u0627\\u062d');
            $sub_info['target_label'] = ar('\\u0645\\u062a\\u0628\\u0642\\u064a \\u0641\\u064a \\u0641\\u062a\\u0631\\u0629 \\u0627\\u0644\\u0633\\u0645\\u0627\\u062d');
            $totalGrace  = max(1, (int)$end->diff($graceEnd)->days);
            $remainGrace = max(0, (int)$now->diff($graceEnd)->days);
            $sub_info['days']    = $remainGrace;
            $sub_info['percent'] = (int)max(0, min(100, round(($remainGrace / $totalGrace) * 100)));
        } else {
            $sub_info['status']  = 'expired';
            $sub_info['label']   = ar('\\u0645\\u0646\\u062a\\u0647\\u064a');
            $sub_info['target_label'] = ar('\\u0627\\u0644\\u0627\\u0634\\u062a\\u0631\\u0627\\u0643 \\u0645\\u0646\\u062a\\u0647\\u064a');
            $sub_info['days']    = 0;
            $sub_info['percent'] = 0;
        }
    }
} catch (Exception $e) {}

$statusColor = 'var(--warning)';
if ($sub_info['status'] === 'active') $statusColor = 'var(--success)';
elseif ($sub_info['status'] === 'grace') $statusColor = 'var(--warning)';
elseif ($sub_info['status'] === 'expired') $statusColor = 'var(--danger)';

$meal = null;
try {
    $today_meal = $pdo->prepare("SELECT p.name, p.image_url FROM delivery_log dl JOIN products p ON dl.meal_id = p.id WHERE dl.client_id = ? AND dl.delivery_date = ? LIMIT 1");
    $today_meal->execute([$client_id, $today]);
    $meal = $today_meal->fetch(PDO::FETCH_ASSOC);
} catch (Exception $e) { $meal = null; }

$top_packages = [];
try {
    $top_packages = $pdo->query("SELECT * FROM packages WHERE is_active=1 ORDER BY price ASC LIMIT 3")->fetchAll(PDO::FETCH_ASSOC);
} catch (Exception $e) { $top_packages = []; }

$splashImg = 'uploads/' . ($settings['splash_screen_img'] ?? 'logo.png');
$bannerImg = 'uploads/' . ($settings['dashboard_ad_img'] ?? 'logo.png');
$adText = $settings['dashboard_ad_text'] ?? ar('\\u0627\\u0633\\u062a\\u0645\\u062a\\u0639 \\u0628\\u0648\\u062c\\u0628\\u0627\\u062a\\u0643 \\u0627\\u0644\\u0635\\u062d\\u064a\\u0629 \\u064a\\u0648\\u0645\\u064a\\u0627\\u064b!');
?>
<!DOCTYPE html>
<html lang="ar" dir="rtl">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no">
  <title><?php echo ar('\\u0644\\u0648\\u062d\\u0629 \\u0627\\u0644\\u0639\\u0645\\u064a\\u0644'); ?></title>
  <link rel="manifest" href="manifest.json">
  <meta name="theme-color" content="#6c5ce7">
  <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
  <link href="https://fonts.googleapis.com/css2?family=Tajawal:wght@400;500;700;800;900&display=swap" rel="stylesheet">
  <style>
    :root{--primary:#6c5ce7;--primary2:#8e44ad;--bg:#f7f8ff;--surface:#ffffff;--text:#1f2937;--text2:#6b7280;--border:rgba(17,24,39,.08);--shadow:0 14px 40px rgba(17,24,39,0.08);--shadow2:0 10px 25px rgba(17,24,39,0.06);--danger:#ff7675;--success:#22c55e;--warning:#f59e0b}
    body[data-theme="dark"]{--bg:#0b1220;--surface:#111b2f;--text:#f8fafc;--text2:#94a3b8;--border:rgba(255,255,255,.08);--shadow:0 18px 55px rgba(0,0,0,0.45);--shadow2:0 14px 35px rgba(0,0,0,0.35)}
    *{box-sizing:border-box;-webkit-tap-highlight-color:transparent}
    body{margin:0;font-family:'Tajawal',sans-serif;background:var(--bg);color:var(--text);padding-bottom:105px}
    a{text-decoration:none}
    .container{max-width:720px;margin:0 auto}
    .header-top{padding:22px 18px 14px;display:flex;justify-content:space-between;align-items:center;position:sticky;top:0;z-index:900;background:var(--bg);background:color-mix(in srgb,var(--bg) 92%,transparent);backdrop-filter:blur(14px);border-bottom:1px solid var(--border)}
    .user-profile{display:flex;align-items:center;gap:12px}
    .avatar{width:52px;height:52px;border-radius:18px;background:linear-gradient(135deg,var(--primary),var(--primary2));display:flex;align-items:center;justify-content:center;color:#fff;font-size:1.35rem;box-shadow:0 14px 30px rgba(108,92,231,.25)}
    .header-actions{display:flex;gap:10px}
    .action-btn{width:46px;height:46px;border-radius:14px;background:var(--surface);display:flex;align-items:center;justify-content:center;font-size:1.12rem;color:var(--text);box-shadow:var(--shadow2);cursor:pointer;border:1px solid var(--border);position:relative}
    .notif-dot{position:absolute;top:9px;right:9px;width:11px;height:11px;background:var(--danger);border-radius:50%;border:2px solid var(--surface);display:none}
    .card{background:var(--surface);border:1px solid var(--border);border-radius:30px;box-shadow:var(--shadow);margin:16px 18px;padding:22px;position:relative;overflow:hidden}
    .row{display:flex;gap:14px;align-items:center}
    .grow{flex:1}
    .muted{color:var(--text2);font-weight:700}
    .pill{display:inline-flex;align-items:center;gap:6px;padding:6px 10px;border-radius:999px;border:1px solid var(--border);background:rgba(0,0,0,.03);font-weight:900;font-size:.75rem;color:var(--text2)}
    body[data-theme="dark"] .pill{background:rgba(255,255,255,.06)}
    .progress{width:86px;height:86px;position:relative;flex:0 0 auto}
    .progress svg{transform:rotate(-90deg);width:86px;height:86px}
    .progress .bg{fill:none;stroke:rgba(0,0,0,.12);stroke-width:4}
    body[data-theme="dark"] .progress .bg{stroke:rgba(255,255,255,.18)}
    .progress .bar{fill:none;stroke:var(--primary);stroke-width:4;stroke-linecap:round;transition:1s}
    .progress .center{position:absolute;inset:0;display:flex;flex-direction:column;align-items:center;justify-content:center}
    .banner{margin:0 18px 18px;border-radius:30px;overflow:hidden;border:1px solid var(--border);box-shadow:0 22px 60px rgba(108,92,231,.16);position:relative}
    .banner img{width:100%;height:205px;object-fit:cover;display:block}
    .banner .overlay{position:absolute;inset:0;background:linear-gradient(90deg,rgba(0,0,0,.66),rgba(0,0,0,.14))}
    .banner .content{position:absolute;inset:0;padding:26px 22px;color:#fff;display:flex;flex-direction:column;justify-content:center}
    .banner .cta{border:none;padding:10px 18px;border-radius:999px;background:rgba(255,255,255,.92);color:var(--primary);font-weight:900;font-size:.82rem;width:fit-content}
    .section{padding:0 18px 16px}
    .section-head{display:flex;justify-content:space-between;align-items:center;margin-bottom:12px}
    .section-title{margin:0;font-weight:900;font-size:1.05rem}
    .section-link{color:var(--primary);font-weight:900;font-size:.85rem}
    .meal{display:flex;gap:14px;align-items:center}
    .meal img{width:82px;height:82px;border-radius:18px;object-fit:cover;border:1px solid var(--border);background:#00000010}
    .scroll{display:flex;overflow-x:auto;gap:12px;padding:8px 0 6px;scrollbar-width:none}
    .scroll::-webkit-scrollbar{display:none}
    .pkg{min-width:170px;background:linear-gradient(135deg,color-mix(in srgb,var(--surface) 85%,var(--primary) 15%),var(--surface));border:1px solid var(--border);padding:18px;border-radius:26px;text-align:center;box-shadow:var(--shadow2)}
    .pkg b{display:block;font-weight:900;margin-bottom:10px}
    .pkg .price{display:block;color:var(--primary);font-weight:900;font-size:1.22rem}
    .pkg button{border:none;background:linear-gradient(135deg,var(--primary),var(--primary2));color:#fff;width:100%;padding:11px 12px;border-radius:16px;margin-top:14px;font-size:.78rem;font-weight:900}
    #notifOverlay{position:fixed;inset:0;background:rgba(0,0,0,.42);z-index:9000;display:none}
    #notifPanel{position:fixed;top:86px;left:14px;right:14px;background:var(--surface);border:1px solid var(--border);border-radius:22px;max-height:420px;overflow:auto;z-index:9001;box-shadow:0 20px 60px rgba(0,0,0,.22);display:none;padding:14px}
    .notif-head{display:flex;align-items:center;justify-content:space-between;padding:6px 6px 12px;border-bottom:1px solid var(--border);margin-bottom:10px}
    .notif-item{display:flex;gap:12px;padding:12px;border-radius:16px;border:1px solid var(--border);margin-bottom:10px;background:var(--surface);background:color-mix(in srgb,var(--surface) 92%,transparent)}
    .notif-item img{width:46px;height:46px;border-radius:14px;object-fit:cover;flex-shrink:0}
    .notif-item .t{font-weight:900;font-size:.92rem;margin-bottom:2px}
    .notif-item .m{font-size:.82rem;color:var(--text2);line-height:1.4}
    #popupNotif{position:fixed;top:-170px;left:14px;right:14px;background:var(--surface);border:1px solid var(--border);border-radius:22px;padding:14px;box-shadow:0 24px 70px rgba(0,0,0,.18);z-index:10001;display:flex;align-items:center;gap:12px;transition:.55s cubic-bezier(0.68,-0.55,0.265,1.55)}
    .xbtn{width:38px;height:38px;border-radius:14px;display:flex;align-items:center;justify-content:center;background:color-mix(in srgb,var(--surface) 80%,#000 20%);color:var(--text2);border:1px solid var(--border)}
    .notif-img-large{width:62px;height:62px;border-radius:16px;object-fit:cover;flex-shrink:0}
  </style>
</head><body data-theme="light">
  <div id="splash" style="position:fixed;inset:0;background:#fff;z-index:10000;display:flex;justify-content:center;align-items:center;">
    <img src="<?php echo htmlspecialchars($splashImg); ?>" alt="Splash" style="width:100%;height:100%;object-fit:cover;">
  </div>

  <div id="notifOverlay" onclick="toggleNotifs()"></div>
  <div id="notifPanel">
    <div class="notif-head">
      <div>
        <div class="notif-title"><?php echo ar('\\u0627\\u0644\\u0625\\u0634\\u0639\\u0627\\u0631\\u0627\\u062a'); ?></div>
        <div class="notif-sub"><?php echo ar('\\u0622\\u062e\\u0631 \\u0627\\u0644\\u062a\\u062d\\u062f\\u064a\\u062b\\u0627\\u062a \\u0648\\u0627\\u0644\\u0639\\u0631\\u0648\\u0636'); ?></div>
      </div>
      <button class="action-btn" style="width:42px;height:42px;border-radius:14px;" onclick="toggleNotifs()"><i class="fas fa-times"></i></button>
    </div>
    <div id="notifList">
      <div style="text-align:center; color: var(--text2); padding: 18px;" data-empty="1"><?php echo ar('\\u0644\\u0627 \\u062a\\u0648\\u062c\\u062f \\u0625\\u0634\\u0639\\u0627\\u0631\\u0627\\u062a \\u062d\\u0627\\u0644\\u064a\\u0627\\u064b'); ?></div>
    </div>
  </div>

  <div id="popupNotif" onclick="handleNotifClick()">
    <img id="popupImg" src="" class="notif-img-large" alt="" style="display:none;">
    <div style="flex:1;">
      <b id="popupTitle" style="display:block; font-size:0.95rem; color:var(--primary); font-weight:900;"><?php echo ar('\\u0625\\u0634\\u0639\\u0627\\u0631'); ?></b>
      <span id="popupBody" style="font-size:0.85rem; color:var(--text2); font-weight:800;"></span>
    </div>
    <div class="xbtn" onclick="closePopup(event)"><i class="fas fa-times"></i></div>
  </div>

  <audio id="notifSound" src="assets/notification.mp3" preload="auto"></audio>

  <div class="header-top">
    <div class="user-profile">
      <div class="avatar"><i class="fas fa-user-astronaut"></i></div>
      <div>
        <span class="muted" style="font-size:.85rem;"><?php echo htmlspecialchars($greeting); ?></span>
        <div style="font-size:1.12rem;font-weight:900;line-height:1.2;"><?php echo htmlspecialchars($client_name); ?></div>
      </div>
    </div>
    <div class="header-actions">
      <button class="action-btn" onclick="toggleTheme()" aria-label="Theme"><i id="themeIcon" class="fas fa-moon"></i></button>
      <button class="action-btn" onclick="toggleNotifs()" aria-label="Notifications"><i class="fas fa-bell"></i><span id="redDot" class="notif-dot"></span></button>
    </div>
  </div>

  <div class="container">
    <div class="card">
      <div class="row">
        <div class="progress">
          <svg>
            <circle class="bg" cx="43" cy="43" r="38"></circle>
            <circle class="bar" cx="43" cy="43" r="38" style="stroke-dasharray: <?php echo (int)round($sub_info['percent'] * 2.38); ?>, 238;"></circle>
          </svg>
          <div class="center">
            <div style="font-size:1.05rem;font-weight:900;"><?php echo (int)$sub_info['days']; ?></div>
            <div style="font-size:.6rem;color:var(--text2);font-weight:900;"><?php echo ar('\\u064a\\u0648\\u0645'); ?></div>
          </div>
        </div>

        <div class="grow">
          <div style="font-weight:900;font-size:1.03rem;"><?php echo htmlspecialchars(fix_mojibake($sub_info['name'])); ?></div>
          <div class="muted" style="font-size:.82rem;"><?php echo htmlspecialchars($sub_info['target_label']); ?></div>
          <div class="pill" style="margin-top:10px;">
            <i class="fas fa-circle" style="font-size:.55rem;color:<?php echo $statusColor; ?>"></i>
            <?php echo htmlspecialchars($sub_info['label']); ?>
            <span style="opacity:.6">|</span>
            <?php echo (int)$sub_info['percent']; ?>%
          </div>
          <?php if (!empty($sub_info['end_date'])): ?>
            <div class="muted" style="margin-top:8px;font-size:.78rem;">
              <?php if ($sub_info['status'] === 'grace'): ?>
                <?php echo ar('\\u0646\\u0647\\u0627\\u064a\\u0629 \\u0627\\u0644\\u0627\\u0634\\u062a\\u0631\\u0627\\u0643'); ?>: <b><?php echo htmlspecialchars($sub_info['end_date']); ?></b>
                | <?php echo ar('\\u0646\\u0647\\u0627\\u064a\\u0629 \\u0627\\u0644\\u0633\\u0645\\u0627\\u062d'); ?>: <b><?php echo htmlspecialchars($sub_info['grace_end_date']); ?></b>
              <?php else: ?>
                <?php echo ar('\\u0646\\u0647\\u0627\\u064a\\u0629 \\u0627\\u0644\\u0627\\u0634\\u062a\\u0631\\u0627\\u0643'); ?>: <b><?php echo htmlspecialchars($sub_info['end_date']); ?></b>
              <?php endif; ?>
            </div>
          <?php endif; ?>
        </div>

        <a href="client_package.php" class="action-btn" style="text-decoration:none;"><i class="fas fa-arrow-left"></i></a>
      </div>
    </div>    <div class="banner">
      <img src="<?php echo htmlspecialchars($bannerImg); ?>" alt="banner" loading="lazy">
      <div class="overlay"></div>
      <div class="content">
        <span class="pill" style="border-color:rgba(255,255,255,.25);background:rgba(255,255,255,.15);color:#fff;"><?php echo ar('\\u0627\\u0644\\u0639\\u0631\\u0636'); ?></span>
        <h1 style="margin:12px 0 10px;font-weight:900;font-size:1.32rem;line-height:1.22;"><?php echo htmlspecialchars(fix_mojibake($adText)); ?></h1>
        <button class="cta" type="button"><?php echo ar('\\u0627\\u0634\\u062a\\u0631\\u0643 \\u0627\\u0644\\u0622\\u0646'); ?></button>
      </div>
    </div>

    <div class="section">
      <div class="section-head">
        <h3 class="section-title"><?php echo ar('\\u0648\\u062c\\u0628\\u0629 \\u0627\\u0644\\u064a\\u0648\\u0645'); ?></h3>
        <a class="section-link" href="client_select_meals.php"><?php echo ar('\\u062a\\u0635\\u0641\\u062d'); ?></a>
      </div>

      <?php if ($meal): ?>
        <?php $mealImg = 'uploads/' . (!empty($meal['image_url']) ? $meal['image_url'] : 'logo.png'); ?>
        <div class="card" style="margin:0;border-radius:24px;">
          <div class="meal">
            <img src="<?php echo htmlspecialchars($mealImg); ?>" alt="meal" loading="lazy">
            <div class="grow">
              <div style="font-weight:900;font-size:1rem;"><?php echo htmlspecialchars(fix_mojibake($meal['name'])); ?></div>
              <div class="muted" style="margin-top:6px;font-size:.8rem;font-weight:800;display:flex;gap:8px;flex-wrap:wrap;">
                <span class="pill"><i class="fas fa-clock"></i> <?php echo ar('\\u0648\\u0642\\u062a \\u0627\\u0644\\u0627\\u0633\\u062a\\u0644\\u0627\\u0645'); ?></span>
                <span class="pill"><i class="fas fa-shield-alt"></i> <?php echo ar('\\u0637\\u0627\\u0632\\u062c \\u0648\\u0622\\u0645\\u0646'); ?></span>
              </div>
            </div>
          </div>
        </div>
      <?php else: ?>
        <div class="card" style="margin:0;border-style:dashed;border-radius:24px;text-align:center;">
          <span class="muted"><?php echo ar('\\u0644\\u0627 \\u062a\\u0648\\u062c\\u062f \\u0648\\u062c\\u0628\\u0629 \\u0644\\u0644\\u064a\\u0648\\u0645'); ?></span>
        </div>
      <?php endif; ?>
    </div>

    <div class="section">
      <h3 style="margin:0 0 12px;font-weight:900;"><?php echo ar('\\u0623\\u0641\\u0636\\u0644 \\u0627\\u0644\\u0628\\u0627\\u0642\\u0627\\u062a'); ?></h3>
      <div class="scroll">
        <?php foreach($top_packages as $pkg): ?>
          <div class="pkg">
            <b><?php echo htmlspecialchars(fix_mojibake($pkg['name'] ?? '')); ?></b>
            <span class="price"><?php echo htmlspecialchars($pkg['price'] ?? '0'); ?> <?php echo ar('\\u0631.\\u0633'); ?></span>
            <button type="button" onclick="window.location.href='client_browse_packages.php'">
              <?php echo ar('\\u0627\\u0633\\u062a\\u0639\\u0631\\u0636 \\u0627\\u0644\\u0628\\u0627\\u0642\\u0627\\u062a'); ?>
            </button>
          </div>
        <?php endforeach; ?>
      </div>
    </div>
  </div>

  <?php include 'client_footer_nav.php'; ?>  <script>
    function applyThemeFromStorage(){
      const t = localStorage.getItem('theme');
      document.body.setAttribute('data-theme', t === 'dark' ? 'dark' : 'light');
      const icon = document.getElementById('themeIcon');
      if(icon){ icon.className = (document.body.getAttribute('data-theme') === 'dark') ? 'fas fa-sun' : 'fas fa-moon'; }
    }

    function toggleTheme(){
      const isDark = document.body.getAttribute('data-theme') === 'dark';
      document.body.setAttribute('data-theme', isDark ? 'light' : 'dark');
      localStorage.setItem('theme', isDark ? 'light' : 'dark');
      applyThemeFromStorage();
    }

    applyThemeFromStorage();

    (function(){
      const splash = document.getElementById('splash');
      const KEY = 'splash_shown_session_v1';
      if (!splash) return;
      if (sessionStorage.getItem(KEY) === '1') { splash.style.display = 'none'; return; }
      window.addEventListener('load', () => {
        setTimeout(() => {
          splash.style.opacity = '0';
          sessionStorage.setItem(KEY, '1');
          setTimeout(() => { splash.style.display = 'none'; }, 650);
        }, 900);
      });
    })();

    function closePopup(e){ if(e) e.stopPropagation(); const p=document.getElementById('popupNotif'); if(p) p.style.top='-170px'; }
    function handleNotifClick(){ if (window.__notifLink) window.location.href = window.__notifLink; }

    function toggleNotifs(){
      const panel = document.getElementById('notifPanel');
      const overlay = document.getElementById('notifOverlay');
      const redDot = document.getElementById('redDot');
      const open = (panel.style.display === 'block');
      if (open) { panel.style.display = 'none'; overlay.style.display = 'none'; return; }
      panel.style.display = 'block';
      overlay.style.display = 'block';
      if (redDot) redDot.style.display = 'none';
      if ('Notification' in window && Notification.permission === 'default') {
        Notification.requestPermission().catch(()=>{});
      }
    }

    let __audioCtx = null;
    function beep(){
      try{
        const Ctx = window.AudioContext || window.webkitAudioContext;
        if(!Ctx) return;
        if(!__audioCtx) __audioCtx = new Ctx();
        if(__audioCtx.state === 'suspended') __audioCtx.resume().catch(()=>{});
        const osc = __audioCtx.createOscillator();
        const gain = __audioCtx.createGain();
        osc.type = 'sine';
        osc.frequency.value = 880;
        gain.gain.value = 0.0001;
        osc.connect(gain);
        gain.connect(__audioCtx.destination);
        const now = __audioCtx.currentTime;
        gain.gain.setValueAtTime(0.0001, now);
        gain.gain.exponentialRampToValueAtTime(0.12, now + 0.02);
        gain.gain.exponentialRampToValueAtTime(0.0001, now + 0.28);
        osc.start(now);
        osc.stop(now + 0.30);
      }catch(e){}
    }

    function playNotifSound(){
      const el = document.getElementById('notifSound');
      if (el && el.play) {
        try { el.currentTime = 0; } catch(e){}
        el.play().catch(()=>beep());
        return;
      }
      beep();
    }

    function pushToNotifList(data){
      const list = document.getElementById('notifList');
      if(!list) return;
      const empty = list.querySelector('[data-empty="1"]');
      if (empty) empty.remove();
      const item = document.createElement('div');
      item.className = 'notif-item';
      item.innerHTML = `
        ${data.img ? `<img src="${data.img}">` : `<div style="width:46px;height:46px;border-radius:14px;display:flex;align-items:center;justify-content:center;background:rgba(108,92,231,.12);color:var(--primary);border:1px solid var(--border)"><i class="fas fa-bullhorn"></i></div>`}
        <div>
          <div class="t">${(data.title||'\u0625\u0634\u0639\u0627\u0631')}</div>
          <div class="m">${(data.msg||'')}</div>
        </div>
      `;
      list.prepend(item);
    }

    function showInAppPopup(data){
      const popup = document.getElementById('popupNotif');
      const imgEl = document.getElementById('popupImg');
      document.getElementById('popupTitle').innerText = data.title || '\u0625\u0634\u0639\u0627\u0631';
      document.getElementById('popupBody').innerText = data.msg || '';
      if (data.img) { imgEl.src = data.img; imgEl.style.display = 'block'; } else { imgEl.style.display = 'none'; }
      const rd = document.getElementById('redDot');
      if (rd) rd.style.display = 'block';
      popup.style.top = '18px';
      playNotifSound();
      if ('vibrate' in navigator) navigator.vibrate([120, 80, 120]);
      setTimeout(() => closePopup(), 12000);
    }

    function markNotifSeen(id){
      if(!id) return;
      fetch('mark_notif_seen.php', {
        method: 'POST',
        headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
        body: 'id=' + encodeURIComponent(id)
      }).catch(()=>{});
    }

    function showSystem(data){
      if (!('Notification' in window)) return;
      if (Notification.permission !== 'granted') return;

      const title = data.title || '\u0625\u0634\u0639\u0627\u0631 \u062c\u062f\u064a\u062f';
      const options = {
        body: data.msg || '',
        icon: data.img || 'icon.png',
        badge: data.img || 'icon.png',
        data: { url: data.link || 'client_dashboard.php' }
      };

      if ('serviceWorker' in navigator) {
        navigator.serviceWorker.ready.then(reg => reg.showNotification(title, options)).catch(()=>{});
      } else {
        try { new Notification(title, options); } catch(e) {}
      }
    }

    function checkNotifs(){
      fetch('check_notif.php', { cache:'no-store' })
        .then(r => r.json())
        .then(data => {
          if(!data || !data.id) return;
          const newId = parseInt(data.id, 10);
          if(!newId) return;
          const last = parseInt(localStorage.getItem('client_last_notif_id') || '0', 10);
          if (newId === last) return;
          localStorage.setItem('client_last_notif_id', String(newId));
          localStorage.setItem('client_last_notif_link', data.link || '');
          window.__notifLink = data.link || '';
          markNotifSeen(newId);
          pushToNotifList(data);
          showInAppPopup(data);
          showSystem(data);
        })
        .catch(()=>{});
    }

    checkNotifs();
    setInterval(checkNotifs, 15000);

    if ('serviceWorker' in navigator) {
      navigator.serviceWorker.register('sw.js').catch(() => {});
    }

    // fallback: don't get stuck on splash if load handler is blocked
    setTimeout(() => {
      const splash = document.getElementById('splash');
      if (splash && splash.style.display !== 'none') splash.style.display = 'none';
    }, 6000);
  </script>
</body>
</html>
