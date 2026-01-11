<?php
// ملف: delete_product.php

// 1. الاتصال والحماية
require_once 'auth_admin.php'; 
require_once 'db_connect.php'; 

function tableExists(PDO $pdo, string $table): bool {
    $stmt = $pdo->prepare("SHOW TABLES LIKE ?");
    $stmt->execute([$table]);
    return (bool)$stmt->fetchColumn();
}

function columnExists(PDO $pdo, string $table, string $column): bool {
    $stmt = $pdo->prepare("SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = ? AND COLUMN_NAME = ? LIMIT 1");
    $stmt->execute([$table, $column]);
    return (bool)$stmt->fetchColumn();
}

function productHasOrders(PDO $pdo, int $productId): bool {
    if (!tableExists($pdo, 'order_items')) {
        return false;
    }
    $stmt = $pdo->prepare("SELECT 1 FROM order_items WHERE product_id = ? LIMIT 1");
    $stmt->execute([$productId]);
    return (bool)$stmt->fetchColumn();
}

function archiveProduct(PDO $pdo, int $productId): bool {
    if (!columnExists($pdo, 'products', 'is_active')) {
        return false;
    }
    $stmt = $pdo->prepare("UPDATE products SET is_active = 0 WHERE id = ?");
    return $stmt->execute([$productId]);
}

// التحقق من وجود المعرف ID
if (isset($_GET['id']) && is_numeric($_GET['id'])) {
    
    $product_id = (int)$_GET['id'];

    try {
        // خطوة 1: جلب اسم الصورة لحذفها من السيرفر
        $imageCol = '';
        if (columnExists($pdo, 'products', 'image')) {
            $imageCol = 'image';
        } elseif (columnExists($pdo, 'products', 'image_url')) {
            $imageCol = 'image_url';
        }

        $sql = $imageCol !== '' ? "SELECT `$imageCol` AS image FROM products WHERE id = ?" : "SELECT id FROM products WHERE id = ?";
        $stmt = $pdo->prepare($sql);
        $stmt->execute([$product_id]);
        $product = $stmt->fetch();

        if ($product) {
            if (productHasOrders($pdo, $product_id)) {
                if (archiveProduct($pdo, $product_id)) {
                    header("Location: manage_products.php?status=archived");
                    exit;
                }
                header("Location: manage_products.php?status=error");
                exit;
            }
            // حذف الصورة إذا كانت موجودة
            if ($imageCol !== '' && !empty($product['image'])) {
                $image_path = 'uploads/' . $product['image'];
                if (file_exists($image_path)) {
                    unlink($image_path); // حذف الملف الفعلي
                }
            }

            // خطوة 2: حذف السجل من قاعدة البيانات
            // ملاحظة: سيتم حذف الخيارات (Options) تلقائياً بفضل خاصية CASCADE في قاعدة البيانات
            $delete_stmt = $pdo->prepare("DELETE FROM products WHERE id = ?");
            $delete_stmt->execute([$product_id]);

            // العودة لصفحة الإدارة مع رسالة نجاح
            header("Location: manage_products.php?status=deleted");
            exit;
        } else {
            // المنتج غير موجود أصلاً
            header("Location: manage_products.php?status=error");
            exit;
        }

    } catch (PDOException $e) {
        if ($e->getCode() === '23000' && archiveProduct($pdo, $product_id)) {
            header("Location: manage_products.php?status=archived");
            exit;
        }
        error_log("delete_product failed: " . $e->getMessage());
        header("Location: manage_products.php?status=error");
        exit;
    }

} else {
    // إذا لم يتم تمرير ID
    header("Location: manage_products.php");
    exit;
}
?>
