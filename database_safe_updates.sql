-- =====================================================
-- تحديثات قاعدة البيانات الآمنة (Safe Database Updates)
-- =====================================================
-- هذا الملف يحتوي على تحديثات آمنة تتجنب أخطاء "الأعمدة متوفرة من قبل"
-- استخدم هذا الكود في phpMyAdmin أو أي أداة SQL
-- =====================================================

-- التحقق من وجود الأعمدة قبل الإضافة
-- =====================================================

-- 1. إضافة عمود duration_days_override (إن لم يكن موجوداً)
SET @col_exists = (
    SELECT COUNT(*) 
    FROM information_schema.COLUMNS 
    WHERE TABLE_SCHEMA = DATABASE() 
    AND TABLE_NAME = 'client_details' 
    AND COLUMN_NAME = 'duration_days_override'
);

SET @sql = IF(@col_exists = 0,
    'ALTER TABLE client_details ADD COLUMN duration_days_override INT NULL DEFAULT NULL AFTER subscription_start_date',
    'SELECT "Column duration_days_override already exists" AS message'
);

PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

-- 2. إضافة عمود subscription_end_date (إن لم يكن موجوداً)
SET @col_exists = (
    SELECT COUNT(*) 
    FROM information_schema.COLUMNS 
    WHERE TABLE_SCHEMA = DATABASE() 
    AND TABLE_NAME = 'client_details' 
    AND COLUMN_NAME = 'subscription_end_date'
);

SET @sql = IF(@col_exists = 0,
    'ALTER TABLE client_details ADD COLUMN subscription_end_date DATE NULL DEFAULT NULL AFTER duration_days_override',
    'SELECT "Column subscription_end_date already exists" AS message'
);

PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

-- 3. إضافة عمود grace_period_days_override (إن لم يكن موجوداً)
SET @col_exists = (
    SELECT COUNT(*) 
    FROM information_schema.COLUMNS 
    WHERE TABLE_SCHEMA = DATABASE() 
    AND TABLE_NAME = 'client_details' 
    AND COLUMN_NAME = 'grace_period_days_override'
);

SET @sql = IF(@col_exists = 0,
    'ALTER TABLE client_details ADD COLUMN grace_period_days_override INT NULL DEFAULT NULL AFTER order_no',
    'SELECT "Column grace_period_days_override already exists" AS message'
);

PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

-- 4. إضافة عمود meals_credit_extra (إن لم يكن موجوداً)
SET @col_exists = (
    SELECT COUNT(*) 
    FROM information_schema.COLUMNS 
    WHERE TABLE_SCHEMA = DATABASE() 
    AND TABLE_NAME = 'client_details' 
    AND COLUMN_NAME = 'meals_credit_extra'
);

SET @sql = IF(@col_exists = 0,
    'ALTER TABLE client_details ADD COLUMN meals_credit_extra INT NOT NULL DEFAULT 0 AFTER meals_per_day_extra',
    'SELECT "Column meals_credit_extra already exists" AS message'
);

PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

-- =====================================================
-- إنشاء الجداول (إن لم تكن موجودة)
-- =====================================================

-- جدول client_category_limits
CREATE TABLE IF NOT EXISTS client_category_limits (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    category_id INT NOT NULL,
    allowed_count INT NOT NULL DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uq_client_cat (user_id, category_id),
    KEY idx_user (user_id),
    KEY idx_cat (category_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- جدول client_option_category_limits
CREATE TABLE IF NOT EXISTS client_option_category_limits (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    option_category_id INT NOT NULL,
    allowed_count INT NOT NULL DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uq_client_optcat (user_id, option_category_id),
    KEY idx_user (user_id),
    KEY idx_optcat (option_category_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- جدول client_option_category_visibility
CREATE TABLE IF NOT EXISTS client_option_category_visibility (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    option_category_id INT NOT NULL,
    is_enabled TINYINT(1) NOT NULL DEFAULT 1,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uq_client_optcat_vis (user_id, option_category_id),
    KEY idx_user (user_id),
    KEY idx_optcat (option_category_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =====================================================
-- طريقة بديلة: استخدام Stored Procedure
-- =====================================================

DELIMITER $$

DROP PROCEDURE IF EXISTS safe_add_column $$

CREATE PROCEDURE safe_add_column(
    IN table_name VARCHAR(255),
    IN column_name VARCHAR(255),
    IN column_definition TEXT,
    IN after_column VARCHAR(255)
)
BEGIN
    DECLARE column_exists INT DEFAULT 0;
    
    SELECT COUNT(*) INTO column_exists
    FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE()
    AND TABLE_NAME = table_name
    AND COLUMN_NAME = column_name;
    
    IF column_exists = 0 THEN
        SET @sql = CONCAT('ALTER TABLE ', table_name, ' ADD COLUMN ', column_name, ' ', column_definition);
        IF after_column IS NOT NULL AND after_column != '' THEN
            SET @sql = CONCAT(@sql, ' AFTER ', after_column);
        END IF;
        
        PREPARE stmt FROM @sql;
        EXECUTE stmt;
        DEALLOCATE PREPARE stmt;
        
        SELECT CONCAT('Column ', column_name, ' added successfully') AS result;
    ELSE
        SELECT CONCAT('Column ', column_name, ' already exists') AS result;
    END IF;
END$$

DELIMITER ;

-- استخدام الـ Procedure:
-- CALL safe_add_column('client_details', 'duration_days_override', 'INT NULL DEFAULT NULL', 'subscription_start_date');
-- CALL safe_add_column('client_details', 'subscription_end_date', 'DATE NULL DEFAULT NULL', 'duration_days_override');
-- CALL safe_add_column('client_details', 'grace_period_days_override', 'INT NULL DEFAULT NULL', 'order_no');
-- CALL safe_add_column('client_details', 'meals_credit_extra', 'INT NOT NULL DEFAULT 0', 'meals_per_day_extra');

-- =====================================================
-- ملاحظات:
-- =====================================================
-- 1. الطريقة الأولى (SET @sql): تعمل مباشرة في phpMyAdmin
-- 2. الطريقة الثانية (Stored Procedure): أكثر احترافية ويمكن استخدامها عدة مرات
-- 3. كلتا الطريقتين تتحقق من وجود العمود قبل الإضافة
-- 4. إذا كان العمود موجوداً، لن تحدث أي أخطاء
-- =====================================================


