<?php
header('Content-Type: text/html; charset=utf-8');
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

function categoryHasOrders(PDO $pdo, int $categoryId): bool {
    if (!tableExists($pdo, 'order_items')) {
        return false;
    }
    $stmt = $pdo->prepare("SELECT 1 FROM order_items oi JOIN products p ON p.id = oi.product_id WHERE p.category_id = ? LIMIT 1");
    $stmt->execute([$categoryId]);
    return (bool)$stmt->fetchColumn();
}

// إضافة تصنيف
if ($_SERVER['REQUEST_METHOD'] == 'POST' && isset($_POST['add_cat'])) {
    $name = trim($_POST['name']);
    if(!empty($name)) {
        $stmt = $pdo->prepare("INSERT INTO categories (name) VALUES (?)");
        $stmt->execute([$name]);
        header("Location: manage_categories.php?success=1"); exit;
    }
}

// Delete category
if (isset($_GET['delete'])) {
    $id = (int)$_GET['delete'];
    if ($id > 0) {
        try {
            if (categoryHasOrders($pdo, $id)) {
                header("Location: manage_categories.php?error=has_orders");
                exit;
            }

            $imageCol = '';
            if (columnExists($pdo, 'products', 'image')) {
                $imageCol = 'image';
            } elseif (columnExists($pdo, 'products', 'image_url')) {
                $imageCol = 'image_url';
            }

            $images = [];
            if ($imageCol !== '') {
                $stmt = $pdo->prepare("SELECT `$imageCol` FROM products WHERE category_id = ?");
                $stmt->execute([$id]);
                $images = $stmt->fetchAll(PDO::FETCH_COLUMN);
            }

            $pdo->prepare("DELETE FROM products WHERE category_id = ?")->execute([$id]);
            $pdo->prepare("DELETE FROM categories WHERE id=?")->execute([$id]);

            foreach ($images as $img) {
                if ($img) {
                    $path = 'uploads/' . $img;
                    if (file_exists($path)) {
                        @unlink($path);
                    }
                }
            }

            header("Location: manage_categories.php?success=deleted"); exit;
        } catch (PDOException $e) {
            error_log("delete_category failed: " . $e->getMessage());
            header("Location: manage_categories.php?error=delete_failed");
            exit;
        }
    }
}

$cats = $pdo->query("SELECT * FROM categories ORDER BY id DESC")->fetchAll();
?>
<!DOCTYPE html>
<html lang="ar" dir="rtl">
<head>
    <meta charset="UTF-8">
    <title>إدارة التصنيفات</title>
    <link rel="stylesheet" href="admin-ui.php?v=5">
</head>
<body>
    <?php include 'sidebar.php'; ?>

    <div class="main-content">
        <header class="top-bar">
            <div class="user-info">إدارة التصنيفات</div>
            <a href="logout.php" class="logout-link">خروج</a>
        </header>

        <main class="content-wrapper">
            <?php if (isset($_GET['success'])): ?>
                <div class="alert-success">
                    <?php
                        if ($_GET['success'] === 'deleted') {
                            echo 'Category deleted.';
                        } else {
                            echo 'Category added.';
                        }
                    ?>
                </div>
            <?php endif; ?>
            <?php if (isset($_GET['error'])): ?>
                <div class="alert-danger">
                    <?php
                        if ($_GET['error'] === 'has_orders') {
                            echo 'Cannot delete category with ordered products.';
                        } else {
                            echo 'Failed to delete category.';
                        }
                    ?>
                </div>
            <?php endif; ?>
            <div class="form-card">
                <h2><i class="fas fa-tags"></i> إضافة تصنيف جديد</h2>
                <form method="POST" style="display:flex; gap:10px;">
                    <input type="text" name="name" placeholder="اسم التصنيف (مثال: دجاج، حلويات...)" required style="flex:1;">
                    <button type="submit" name="add_cat" class="btn btn-primary">إضافة</button>
                </form>
            </div>

            <div class="grid-3-col" style="margin-top:20px;">
                <?php foreach($cats as $cat): ?>
                <div class="card" style="display:flex; justify-content:space-between; align-items:center;">
                    <h3 style="margin:0;"><?php echo htmlspecialchars($cat['name']); ?></h3>
                    <a href="manage_categories.php?delete=<?php echo $cat['id']; ?>" class="btn-delete" onclick="return confirm('حذف هذا التصنيف؟ سيتم حذف جميع المنتجات بداخله!');"><i class="fas fa-trash"></i></a>
                </div>
                <?php endforeach; ?>
            </div>
        </main>
    </div>
</body>
</html>





