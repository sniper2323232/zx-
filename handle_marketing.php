<?php
require_once 'auth_admin.php';
require_once 'db_connect.php';

$upload_dir = __DIR__ . '/uploads/';
if (!is_dir($upload_dir)) {
    mkdir($upload_dir, 0755, true);
    chmod($upload_dir, 0755);
}

function safeText($v) {
    return trim((string)$v);
}

function uploadImage($field, $prefix = 'img') {
    global $upload_dir;

    if (!isset($_FILES[$field]) || $_FILES[$field]['error'] !== UPLOAD_ERR_OK) {
        return '';
    }

    $tmp  = $_FILES[$field]['tmp_name'];
    $name = $_FILES[$field]['name'];

    $ext = strtolower(pathinfo($name, PATHINFO_EXTENSION));
    $allowed = ['jpg', 'jpeg', 'png', 'webp', 'gif'];
    if (!in_array($ext, $allowed)) {
        return '';
    }

    $newName = $prefix . '_' . time() . '_' . bin2hex(random_bytes(4)) . '.' . $ext;
    $dest = $upload_dir . $newName;

    if (move_uploaded_file($tmp, $dest)) {
        return $newName;
    }

    return '';
}

function deleteImageFile($imageName) {
    if (!$imageName) return;
    $path = __DIR__ . '/uploads/' . $imageName;
    if (is_file($path)) {
        @unlink($path);
    }
}

// ----------------------------------------------------
// 1) حفظ إعلان لوحة العميل
// ----------------------------------------------------
if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_POST['save_dashboard_ad'])) {

    $ad_text = safeText($_POST['dashboard_ad_text'] ?? '');

    try {
        $pdo->beginTransaction();

        $sql = "INSERT INTO system_settings (setting_key, setting_value)
                VALUES (?, ?)
                ON DUPLICATE KEY UPDATE setting_value = VALUES(setting_value)";
        $stmt = $pdo->prepare($sql);
        $stmt->execute(['dashboard_ad_text', $ad_text]);

        $ad_img = uploadImage('dashboard_ad_img', 'dashboard_ad');
        if ($ad_img !== '') {
            $stmt->execute(['dashboard_ad_img', $ad_img]);
        }

        $pdo->commit();
        header("Location: marketing_center.php?ad_saved=1");
        exit;

    } catch (Exception $e) {
        if ($pdo->inTransaction()) $pdo->rollBack();
        die("خطأ أثناء الحفظ: " . $e->getMessage());
    }
}

// ----------------------------------------------------
// 2) إضافة حملة جديدة
// ----------------------------------------------------
if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_POST['add_campaign'])) {

    $title  = safeText($_POST['title'] ?? '');
    $msg    = safeText($_POST['message'] ?? '');
    $target = safeText($_POST['target_group'] ?? 'all');
    $link   = safeText($_POST['action_link'] ?? '');

    if ($title === '' || $msg === '') {
        header("Location: marketing_center.php?error=missing");
        exit;
    }

    $allowedTargets = ['all', 'active', 'expired'];
    if (!in_array($target, $allowedTargets)) {
        $target = 'all';
    }

    $image = uploadImage('campaign_img', 'mkt');

    try {
        $pdo->beginTransaction();

        $pdo->query("UPDATE marketing_campaigns SET is_active = 0");

        $stmt = $pdo->prepare("INSERT INTO marketing_campaigns
            (title, message, image, action_link, target_group, is_active, created_at)
            VALUES (?, ?, ?, ?, ?, 1, NOW())
        ");
        $stmt->execute([$title, $msg, $image, $link, $target]);

        $pdo->commit();

        header("Location: marketing_center.php?success=1");
        exit;

    } catch (Exception $e) {
        if ($pdo->inTransaction()) $pdo->rollBack();
        die("خطأ أثناء الحفظ: " . $e->getMessage());
    }
}

// ----------------------------------------------------
// 3) تحديث حملة
// ----------------------------------------------------
if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_POST['update_campaign'])) {
    $id = (int)($_POST['campaign_id'] ?? 0);
    if ($id <= 0) {
        header("Location: marketing_center.php");
        exit;
    }

    $title  = safeText($_POST['title'] ?? '');
    $msg    = safeText($_POST['message'] ?? '');
    $target = safeText($_POST['target_group'] ?? 'all');
    $link   = safeText($_POST['action_link'] ?? '');

    if ($title === '' || $msg === '') {
        header("Location: marketing_center.php?edit={$id}&error=missing");
        exit;
    }

    $allowedTargets = ['all', 'active', 'expired'];
    if (!in_array($target, $allowedTargets)) {
        $target = 'all';
    }

    try {
        $stmt = $pdo->prepare("SELECT image FROM marketing_campaigns WHERE id = ?");
        $stmt->execute([$id]);
        $existing = $stmt->fetch();
        if (!$existing) {
            header("Location: marketing_center.php");
            exit;
        }

        $image = $existing['image'] ?? '';
        $newImage = uploadImage('campaign_img', 'mkt');
        if ($newImage !== '') {
            if (!empty($image)) {
                deleteImageFile($image);
            }
            $image = $newImage;
        }

        $stmt = $pdo->prepare("UPDATE marketing_campaigns
            SET title = ?, message = ?, image = ?, action_link = ?, target_group = ?
            WHERE id = ?
        ");
        $stmt->execute([$title, $msg, $image, $link, $target, $id]);

        header("Location: marketing_center.php?updated=1");
        exit;

    } catch (Exception $e) {
        die("خطأ أثناء التحديث: " . $e->getMessage());
    }
}

// ----------------------------------------------------
// 4) تفعيل/إيقاف حملة
// ----------------------------------------------------
if (isset($_GET['toggle'])) {
    $id = (int)$_GET['toggle'];
    if ($id > 0) {
        try {
            $stmt = $pdo->prepare("UPDATE marketing_campaigns SET is_active = NOT is_active WHERE id = ?");
            $stmt->execute([$id]);
        } catch (Exception $e) {
            // تجاهل الخطأ لعدم تعطيل الواجهة
        }
    }
    header("Location: marketing_center.php");
    exit;
}

// ----------------------------------------------------
// 5) حذف حملة
// ----------------------------------------------------
if (isset($_GET['delete'])) {
    $id = (int)$_GET['delete'];
    if ($id > 0) {
        try {
            $stmt = $pdo->prepare("SELECT image FROM marketing_campaigns WHERE id = ?");
            $stmt->execute([$id]);
            $row = $stmt->fetch();
            if ($row && !empty($row['image'])) {
                deleteImageFile($row['image']);
            }

            $stmt = $pdo->prepare("DELETE FROM marketing_campaigns WHERE id = ?");
            $stmt->execute([$id]);
        } catch (Exception $e) {
            // تجاهل الخطأ لعدم تعطيل الواجهة
        }
    }
    header("Location: marketing_center.php?deleted=1");
    exit;
}

header("Location: marketing_center.php");
exit;
