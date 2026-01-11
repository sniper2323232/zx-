## إصلاح مشكلة الإشعارات - ملخص التغييرات

### المشكلة الأصلية
الإشعارات لا تظهر على صفحات العميل ومركز التسوق لأن هناك عدم توافق بين:
1. كيفية **إدراج** الإشعارات من أماكن مختلفة (بعضها يستخدم `client_id`, بعضها `user_id`, بعضها `role`)
2. كيفية **قراءة** الإشعارات في `check_notif.php` (يتوقع عمود `client_id` أو `NULL`)

### الحل المطبق
تم إنشاء **مكتبة موحدة للإشعارات** `notif_lib.php` توفر:

#### 1. دوال رئيسية:
- **`insertNotificationFlexible($pdo, $data)`**: تكتشف أعمدة الجدول وتدرج البيانات توافقياً
- **`notifyClient($pdo, $clientId, $title, $message, $link, $type)`**: إدراج إشعار لعميل معين
- **`notifyRoleFallback($pdo, $role, $title, $message, $link)`**: إدراج إشعار حسب الدور

#### 2. دوال مساعدة:
- `notif_table_exists($pdo)`: التحقق من وجود جدول
- `notif_get_columns($pdo)`: جلب قائمة الأعمدة

### الملفات المحدثة

#### ✅ تم التحديث:
1. **handle_driver_action.php** - السائق ينبه العميل (`notify_near`, `pickup`, `deliver`)
2. **preparer_dashboard.php** - التحضيرات تُدرج إشعارات للأدوار
3. **chef_receive_order.php** - الشيف يدرج إشعارات عند تحضير الطلب

#### ✅ الملفات المقروءة (لا تحتاج تحديث - متوافقة):
- `chef_menu_orders.php` - لديها `insertNotificationFlexible` و `notifyOrderPrepared`
- `client_notif.js` - تقرأ من `check_notif.php`
- `client_dashboard.php` - تقرأ من `check_notif.php`
- `check_notif.php` - يقرأ من جدول notifications مع `client_id`
- `mark_notif_seen.php` - يحفظ حالة القراءة

### ملفات الاختبار المضافة
- **test_notif_insert.php**: اختبار إدراج إشعار
- **test_notif_check.php**: اختبار جلب الإشعارات

### مثال الاستخدام

```php
require_once 'db_connect.php';
require_once 'notif_lib.php';

// إدراج إشعار لعميل
notifyClient($pdo, 123, 'عنوان', 'الرسالة', 'link.php', 'type');

// إدراج إشعار لدور
notifyRoleFallback($pdo, 'driver', 'عنوان', 'الرسالة للسائقين', 'link.php');
```

### الخطوات التالية (للتحقق)
1. شغّل: `http://yoursite/test_notif_insert.php?client_id=1`
2. شغّل: `http://yoursite/test_notif_check.php?user_id=1`
3. تحقق من واجهات العميل إذا بدأت الإشعارات تظهر
