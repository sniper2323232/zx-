<?php
require_once 'auth_admin.php';
require_once 'db_connect.php';

// ----------------------------------------------------
// 1) إعداد إعلان لوحة العميل من system_settings
// ----------------------------------------------------
$settings = [];
try {
    $settings = $pdo->query("SELECT setting_key, setting_value FROM system_settings")
        ->fetchAll(PDO::FETCH_KEY_PAIR);
} catch (Exception $e) {
    $settings = [];
}

$ad_text = $settings['dashboard_ad_text'] ?? 'نص الإعلان الرئيسي يظهر هنا';
$ad_img  = $settings['dashboard_ad_img'] ?? '';

// ----------------------------------------------------
// 2) الحملات التسويقية
// ----------------------------------------------------
$campaigns = $pdo->query("SELECT * FROM marketing_campaigns ORDER BY created_at DESC")
    ->fetchAll();

$totalCampaigns = count($campaigns);
$activeCampaigns = 0;
$inactiveCampaigns = 0;
foreach ($campaigns as $camp) {
    if (!empty($camp['is_active'])) {
        $activeCampaigns++;
    } else {
        $inactiveCampaigns++;
    }
}

$editCampaign = null;
if (isset($_GET['edit'])) {
    $editId = (int)$_GET['edit'];
    if ($editId > 0) {
        $stmt = $pdo->prepare("SELECT * FROM marketing_campaigns WHERE id = ?");
        $stmt->execute([$editId]);
        $editCampaign = $stmt->fetch();
        if (!$editCampaign) {
            $editCampaign = null;
        }
    }
}
?>
<!DOCTYPE html>
<html lang="ar" dir="rtl">
<head>
    <meta charset="UTF-8">
    <title>مركز التسويق</title>
    <link rel="stylesheet" href="admin-ui.php?v=6">
</head>
<body>
<?php include 'sidebar.php'; ?>
<div class="main-content">
    <header class="top-bar">
        <div class="page-title"><i class="fas fa-bullhorn"></i> مركز التسويق</div>
        <div class="header-actions">
            <span class="chip"><i class="fas fa-bolt"></i> قوالب سريعة</span>
            <span class="chip"><i class="fas fa-chart-line"></i> متابعة الأداء</span>
        </div>
    </header>

    <main class="content-wrapper">
        <?php if (isset($_GET['ad_saved'])): ?>
            <div class="success-box">تم حفظ إعلان لوحة العميل بنجاح.</div>
        <?php endif; ?>

        <?php if (isset($_GET['success'])): ?>
            <div class="success-box">تم إضافة الحملة التسويقية بنجاح.</div>
        <?php endif; ?>

        <?php if (isset($_GET['updated'])): ?>
            <div class="success-box">تم تحديث الحملة بنجاح.</div>
        <?php endif; ?>

        <?php if (isset($_GET['deleted'])): ?>
            <div class="success-box">تم حذف الحملة بنجاح.</div>
        <?php endif; ?>

        <div class="pageHead">
            <div class="titleBox">
                <h1>إدارة الحملات التسويقية</h1>
                <p>لوحة واحدة لإعلانات العميل، حملات موجهة، وقوالب نصية جاهزة.</p>
            </div>
        </div>

        <div class="statsRow">
            <div class="statCard">
                <div class="statIcon"><i class="fas fa-layer-group"></i></div>
                <div class="statInfo">
                    <b><?php echo (int)$totalCampaigns; ?></b>
                    <small>إجمالي الحملات</small>
                </div>
            </div>
            <div class="statCard">
                <div class="statIcon"><i class="fas fa-bolt"></i></div>
                <div class="statInfo">
                    <b><?php echo (int)$activeCampaigns; ?></b>
                    <small>حملات فعّالة</small>
                </div>
            </div>
            <div class="statCard">
                <div class="statIcon"><i class="fas fa-ban"></i></div>
                <div class="statInfo">
                    <b><?php echo (int)$inactiveCampaigns; ?></b>
                    <small>حملات متوقفة</small>
                </div>
            </div>
        </div>

        <div class="card">
            <div class="section-title"><i class="fas fa-ad"></i> إعلان لوحة العميل</div>
            <div class="split">
                <form action="handle_marketing.php" method="POST" enctype="multipart/form-data">
                    <div class="form-grid">
                        <div>
                            <label>نص الإعلان</label>
                            <input type="text" name="dashboard_ad_text" class="form-control"
                                   value="<?php echo htmlspecialchars($ad_text); ?>"
                                   placeholder="اكتب رسالة مختصرة جذابة">
                        </div>
                        <div>
                            <label>صورة الإعلان</label>
                            <input type="file" name="dashboard_ad_img" class="form-control" accept="image/*">
                        </div>
                    </div>
                    <div class="hint-box">
                        يظهر هذا الإعلان داخل صفحة العميل في `client_dashboard.php`.
                    </div>
                    <button type="submit" name="save_dashboard_ad" class="btn" style="margin-top:15px; width:100%;">
                        حفظ إعلان لوحة العميل
                    </button>
                </form>
                <div class="preview-card">
                    <b>معاينة الإعلان</b>
                    <p id="adPreviewText" style="margin:8px 0 12px 0; color: var(--text-soft);">
                        <?php echo htmlspecialchars($ad_text); ?>
                    </p>
                    <div class="logo-preview" id="adPreviewImage">
                        <?php if ($ad_img): ?>
                            <img src="uploads/<?php echo htmlspecialchars($ad_img); ?>" alt="Ad">
                        <?php else: ?>
                            <span>لا توجد صورة مرفوعة</span>
                        <?php endif; ?>
                    </div>
                </div>
            </div>
        </div>

        <div class="card" id="editCampaign">
            <div class="section-title">
                <i class="fas fa-paper-plane"></i>
                <?php if ($editCampaign): ?>
                    تعديل حملة تسويقية
                <?php else: ?>
                    إنشاء حملة تسويقية
                <?php endif; ?>
            </div>
            <div class="split">
                <form action="handle_marketing.php" method="POST" enctype="multipart/form-data">
                    <?php if ($editCampaign): ?>
                        <input type="hidden" name="campaign_id" value="<?php echo (int)$editCampaign['id']; ?>">
                    <?php endif; ?>
                    <div class="form-grid">
                        <div>
                            <label>عنوان الحملة</label>
                            <input type="text" name="title" required class="form-control"
                                   value="<?php echo htmlspecialchars($editCampaign['title'] ?? ''); ?>"
                                   placeholder="مثال: عودة العملاء النشطين">
                        </div>
                        <div>
                            <label>الفئة المستهدفة</label>
                            <select name="target_group" class="form-control">
                                <?php $tg = $editCampaign['target_group'] ?? 'all'; ?>
                                <option value="all" <?php echo $tg === 'all' ? 'selected' : ''; ?>>كل العملاء</option>
                                <option value="active" <?php echo $tg === 'active' ? 'selected' : ''; ?>>العملاء النشطون</option>
                                <option value="expired" <?php echo $tg === 'expired' ? 'selected' : ''; ?>>اشتراكات منتهية</option>
                            </select>
                        </div>
                        <div style="grid-column: span 2;">
                            <label>نص الرسالة</label>
                            <textarea id="campaignMessage" name="message" required class="form-control" rows="3"
                                      placeholder="اكتب نصًا موجزًا مع دعوة واضحة للتفاعل"><?php echo htmlspecialchars($editCampaign['message'] ?? ''); ?></textarea>
                        </div>
                        <div>
                            <label>صورة الحملة</label>
                            <input type="file" name="campaign_img" class="form-control" accept="image/*" id="campaignImage">
                        </div>
                        <div>
                            <label>رابط الدعوة (CTA)</label>
                            <input type="text" name="action_link" class="form-control"
                                   value="<?php echo htmlspecialchars($editCampaign['action_link'] ?? ''); ?>"
                                   placeholder="https://example.com">
                        </div>
                        <div>
                            <label>قناة الإرسال (اختياري)</label>
                            <select name="channel" class="form-control">
                                <option value="">— اختيار قناة —</option>
                                <option value="app">داخل التطبيق</option>
                                <option value="whatsapp">واتساب</option>
                                <option value="sms">رسائل SMS</option>
                                <option value="email">البريد الإلكتروني</option>
                            </select>
                        </div>
                        <div>
                            <label>جدولة الإرسال (اختياري)</label>
                            <input type="datetime-local" name="schedule_at" class="form-control">
                        </div>
                    </div>

                    <div class="rowMini" style="margin-top:12px;">
                        <button type="button" class="chip template-btn" data-template="رجعنا لك عرض حصري اليوم فقط 🎁">عرض حصري</button>
                        <button type="button" class="chip template-btn" data-template="خصم خاص على الباقات الأسبوعية لمدة 48 ساعة">خصم 48 ساعة</button>
                        <button type="button" class="chip template-btn" data-template="جدد اشتراكك الآن واحصل على وجبة مجانية">تجديد + وجبة</button>
                        <button type="button" class="chip template-btn" data-template="باقة العائلة الجديدة وصلت! اكتشف التفاصيل الآن">باقة جديدة</button>
                    </div>

                    <?php if ($editCampaign): ?>
                        <button type="submit" name="update_campaign" class="btn" style="margin-top:15px; width:100%;">
                            تحديث الحملة
                        </button>
                        <a href="marketing_center.php" class="btn-outline" style="margin-top:10px; width:100%; display:inline-flex; justify-content:center;">إلغاء التعديل</a>
                    <?php else: ?>
                        <button type="submit" name="add_campaign" class="btn" style="margin-top:15px; width:100%;">
                            إضافة الحملة
                        </button>
                    <?php endif; ?>
                </form>

                <div class="preview-card">
                    <b>معاينة الرسالة</b>
                    <p id="campaignPreviewText" style="margin:8px 0 12px 0; color: var(--text-soft);">
                        <?php echo $editCampaign ? htmlspecialchars($editCampaign['message']) : 'النص سيظهر هنا عند الكتابة.'; ?>
                    </p>
                    <div class="logo-preview" id="campaignPreviewImage">
                        <?php if (!empty($editCampaign['image'])): ?>
                            <img src="uploads/<?php echo htmlspecialchars($editCampaign['image']); ?>" alt="Campaign">
                        <?php else: ?>
                            <span>لا توجد صورة مرفوعة</span>
                        <?php endif; ?>
                    </div>
                    <div class="hint-box">
                        نص قصير + دعوة واضحة (CTA) يعطي أفضل معدل تفاعل.
                    </div>
                </div>
            </div>
        </div>

        <div class="card">
            <div class="section-title"><i class="fas fa-lightbulb"></i> اقتراحات وتحسينات</div>
            <div class="grid g3">
                <div class="stat-mini"><i class="fas fa-route"></i> <div><b>قسّم الرسائل</b><br><small>خصّص النص حسب مدة الاشتراك.</small></div></div>
                <div class="stat-mini"><i class="fas fa-gift"></i> <div><b>حافز واضح</b><br><small>أضف حوافز مثل يوم مجاني.</small></div></div>
                <div class="stat-mini"><i class="fas fa-clock"></i> <div><b>أفضل توقيت</b><br><small>جرب الإرسال بين 4-7 مساءً.</small></div></div>
                <div class="stat-mini"><i class="fas fa-image"></i> <div><b>صورة موحدة</b><br><small>استخدم ألوان الهوية في الصور.</small></div></div>
                <div class="stat-mini"><i class="fas fa-link"></i> <div><b>CTA قصير</b><br><small>رابط مباشر إلى صفحة الاشتراك.</small></div></div>
                <div class="stat-mini"><i class="fas fa-chart-line"></i> <div><b>قياس الأداء</b><br><small>تابع الحملات الفعّالة أسبوعيًا.</small></div></div>
            </div>
        </div>

        <div class="card">
            <div class="section-title"><i class="fas fa-list"></i> قائمة الحملات</div>
            <div class="campaign-grid">
                <?php foreach ($campaigns as $c): ?>
                    <div class="campaign-card">
                        <div style="display:flex; justify-content:space-between; align-items:center; gap:10px;">
                            <span class="status-badge <?php echo $c['is_active'] ? 'active' : 'inactive'; ?>">
                                <?php echo $c['is_active'] ? 'فعّالة' : 'متوقفة'; ?>
                            </span>
                            <div class="rowMini">
                                <a href="marketing_center.php?edit=<?php echo (int)$c['id']; ?>#editCampaign" class="chip">
                                    تعديل
                                </a>
                                <a href="handle_marketing.php?toggle=<?php echo (int)$c['id']; ?>" class="chip">
                                    <?php echo $c['is_active'] ? 'إيقاف' : 'تفعيل'; ?>
                                </a>
                                <a href="handle_marketing.php?delete=<?php echo (int)$c['id']; ?>" class="chip" onclick="return confirm('هل أنت متأكد من حذف الحملة؟');">
                                    حذف
                                </a>
                            </div>
                        </div>

                        <h4 style="margin:12px 0 8px 0;"><?php echo htmlspecialchars($c['title']); ?></h4>
                        <p style="font-size:0.9rem; color: var(--text-soft); margin:0;">
                            <?php echo nl2br(htmlspecialchars($c['message'])); ?>
                        </p>

                        <?php if (!empty($c['action_link'])): ?>
                            <div style="margin-top:10px; font-weight:900;">
                                <i class="fas fa-link"></i>
                                <a href="<?php echo htmlspecialchars($c['action_link']); ?>" target="_blank" style="text-decoration:none;">
                                    رابط الدعوة
                                </a>
                            </div>
                        <?php endif; ?>

                        <?php if (!empty($c['image'])): ?>
                            <img src="uploads/<?php echo htmlspecialchars($c['image']); ?>"
                                 style="width:100%; height:140px; object-fit:cover; border-radius:12px; margin-top:12px;">
                        <?php endif; ?>
                    </div>
                <?php endforeach; ?>
            </div>
        </div>
    </main>
</div>

<script>
(function () {
    var adInput = document.querySelector('[name="dashboard_ad_text"]');
    var adPreviewText = document.getElementById('adPreviewText');
    var adImageInput = document.querySelector('[name="dashboard_ad_img"]');
    var adPreviewImage = document.getElementById('adPreviewImage');

    if (adInput && adPreviewText) {
        adInput.addEventListener('input', function () {
            adPreviewText.textContent = adInput.value || 'نص الإعلان الرئيسي يظهر هنا';
        });
    }

    if (adImageInput && adPreviewImage) {
        adImageInput.addEventListener('change', function () {
            var file = adImageInput.files && adImageInput.files[0];
            if (!file) return;
            var reader = new FileReader();
            reader.onload = function (e) {
                adPreviewImage.innerHTML = '<img src="' + e.target.result + '" alt="Ad">';
            };
            reader.readAsDataURL(file);
        });
    }

    var campaignMsg = document.getElementById('campaignMessage');
    var campaignPreview = document.getElementById('campaignPreviewText');
    var campaignImageInput = document.getElementById('campaignImage');
    var campaignPreviewImage = document.getElementById('campaignPreviewImage');

    if (campaignMsg && campaignPreview) {
        campaignMsg.addEventListener('input', function () {
            campaignPreview.textContent = campaignMsg.value || 'النص سيظهر هنا عند الكتابة.';
        });
    }

    if (campaignImageInput && campaignPreviewImage) {
        campaignImageInput.addEventListener('change', function () {
            var file = campaignImageInput.files && campaignImageInput.files[0];
            if (!file) return;
            var reader = new FileReader();
            reader.onload = function (e) {
                campaignPreviewImage.innerHTML = '<img src="' + e.target.result + '" alt="Campaign">';
            };
            reader.readAsDataURL(file);
        });
    }

    document.querySelectorAll('.template-btn').forEach(function (btn) {
        btn.addEventListener('click', function () {
            if (!campaignMsg) return;
            campaignMsg.value = btn.getAttribute('data-template') || '';
            campaignMsg.dispatchEvent(new Event('input'));
        });
    });
})();
</script>
</body>
</html>
