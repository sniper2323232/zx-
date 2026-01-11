<?php
require_once 'auth_chef.php'; 
require_once 'db_connect.php';
require_once __DIR__ . '/notif_lib.php'; 

if (!isset($_GET['type']) || !isset($_GET['id'])) {
    header("Location: chef_dashboard.php");
    exit;
}

$type = $_GET['type'];
$id = (int)$_GET['id'];

try {
    if ($type == 'subscription') {
        // تحديث جدول الاشتراكات
        $sql = "UPDATE delivery_log SET status = 'prepared' WHERE id = ?";
        $stmt = $pdo->prepare($sql);
        $stmt->execute([$id]);
        
    } elseif ($type == 'menu') {
        // تحديث جدول المنيو
        // ملاحظة: في المنيو، الحالة تكون في جدول individual_orders (الرأس)
        // لكننا استلمنا ID العنصر (individual_order_items)
        // لذا سنجلب رقم الطلب الرئيسي ونحدثه
        
        // 1. جلب رقم الطلب الرئيسي
        $stmt_get_order = $pdo->prepare("SELECT order_id FROM individual_order_items WHERE id = ?");
        $stmt_get_order->execute([$id]);
        $order_id = $stmt_get_order->fetchColumn();
        
        if ($order_id) {
            // 2. تحديث حالة الطلب الرئيسي
            $sql = "UPDATE individual_orders SET status = 'prepared' WHERE id = ?";
            $stmt = $pdo->prepare($sql);
            $stmt->execute([$order_id]);
            
            // (اختياري: إرسال إشعار للعميل بأن الطلب قيد التحضير)
            // fetch user_id and insert notification via flexible library
            try {
                $stmt_user = $pdo->prepare("SELECT user_id FROM individual_orders WHERE id = ? LIMIT 1");
                $stmt_user->execute([$order_id]);
                $userId = $stmt_user->fetchColumn();
                if ($userId) {
                    notifyClient($pdo, (int)$userId, '', 'الشيف يقوم بتحضير طلبك الآن 👨‍🍳');
                }
            } catch (Exception $e) {
                // خطأ في الإشعار - تجاهل صامت
            }
        }
    }
    
    header("Location: chef_dashboard.php?success=received");
    exit;

} catch (PDOException $e) {
    die("حدث خطأ: " . $e->getMessage());
}
?>