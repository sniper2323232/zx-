-- phpMyAdmin SQL Dump
-- version 5.2.2
-- https://www.phpmyadmin.net/
--
-- مضيف: 127.0.0.1:3306
-- وقت الجيل: 04 يناير 2026 الساعة 19:20
-- إصدار الخادم: 11.8.3-MariaDB-log
-- نسخة PHP: 7.2.34

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- قاعدة بيانات: `u132225456_chef`
--

-- --------------------------------------------------------

--
-- بنية الجدول `announcements`
--

CREATE TABLE `announcements` (
  `id` int(11) NOT NULL,
  `title` varchar(255) NOT NULL,
  `description` text DEFAULT NULL,
  `image_url` varchar(255) DEFAULT NULL,
  `type` enum('banner','offer') NOT NULL DEFAULT 'offer',
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- إرجاع أو استيراد بيانات الجدول `announcements`
--

INSERT INTO `announcements` (`id`, `title`, `description`, `image_url`, `type`, `is_active`, `created_at`) VALUES
(1, 'خصم 20% على الحلويات', 'اطلب أي حلى إضافي واحصل على خصم فوري!', NULL, 'offer', 1, '2025-11-18 16:57:22'),
(2, 'جرب أطباقنا الجديدة', 'تمت إضافة أصناف جديدة من المطبخ الإيطالي.', NULL, 'banner', 1, '2025-11-18 16:57:22');

-- --------------------------------------------------------

--
-- بنية الجدول `branches`
--

CREATE TABLE `branches` (
  `id` int(11) NOT NULL,
  `name` varchar(150) NOT NULL COMMENT 'اسم الفرع',
  `address` text NOT NULL COMMENT 'العنوان كتابة',
  `Maps_link` varchar(500) DEFAULT NULL COMMENT 'رابط جوجل ماب',
  `phone_number` varchar(20) DEFAULT NULL,
  `working_hours` varchar(255) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `google_maps_link` varchar(500) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- إرجاع أو استيراد بيانات الجدول `branches`
--

INSERT INTO `branches` (`id`, `name`, `address`, `Maps_link`, `phone_number`, `working_hours`, `created_at`, `google_maps_link`) VALUES
(1, 'كاربي-حي الشفاء', 'حي الشفاء', NULL, '0573744100', '11ص إلى 12:30ص', '2025-11-19 17:45:12', 'https://share.google/7d9CjkGdxo1hDXbmL');

-- --------------------------------------------------------

--
-- بنية الجدول `categories`
--

CREATE TABLE `categories` (
  `id` int(11) NOT NULL,
  `name` varchar(100) NOT NULL,
  `image_url` varchar(255) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- إرجاع أو استيراد بيانات الجدول `categories`
--

INSERT INTO `categories` (`id`, `name`, `image_url`, `created_at`) VALUES
(1, 'وجبات الدجاج', NULL, '2025-11-23 15:33:35'),
(2, 'وجبات اللحم', NULL, '2025-11-23 15:33:35'),
(3, 'مأكولات بحرية', NULL, '2025-11-23 15:33:35'),
(4, 'سلطات ومقبلات', NULL, '2025-11-23 15:33:35');

-- --------------------------------------------------------

--
-- بنية الجدول `client_category_limits`
--

CREATE TABLE `client_category_limits` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `category_id` int(11) NOT NULL,
  `allowed_count` int(11) NOT NULL DEFAULT 0,
  `created_at` timestamp NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;

--
-- إرجاع أو استيراد بيانات الجدول `client_category_limits`
--

INSERT INTO `client_category_limits` (`id`, `user_id`, `category_id`, `allowed_count`, `created_at`) VALUES
(4, 26, 4, 60, '2026-01-03 23:44:01'),
(9, 19, 4, 50, '2026-01-04 16:04:05');

-- --------------------------------------------------------

--
-- بنية الجدول `client_category_usage`
--

CREATE TABLE `client_category_usage` (
  `id` int(11) NOT NULL,
  `subscription_id` int(11) NOT NULL,
  `category_id` int(11) NOT NULL,
  `used_count` int(11) DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;

-- --------------------------------------------------------

--
-- بنية الجدول `client_details`
--

CREATE TABLE `client_details` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `phone_number` varchar(20) NOT NULL,
  `invoice_id` varchar(50) DEFAULT NULL,
  `subscription_end_date` date DEFAULT NULL,
  `grace_period_days_override` int(11) DEFAULT NULL,
  `Maps_link` varchar(500) DEFAULT NULL,
  `address_text` text DEFAULT NULL COMMENT 'العنوان كتابة',
  `package_id` int(11) DEFAULT NULL,
  `meal_package` int(1) NOT NULL DEFAULT 1 COMMENT '1=وجبة واحدة, 2=وجبتين, 3=ثلاث وجبات',
  `total_meals_allowed` int(11) DEFAULT NULL,
  `daily_limit` int(11) DEFAULT NULL,
  `subscription_days` int(11) DEFAULT NULL,
  `notes` text DEFAULT NULL,
  `google_maps_link` varchar(500) DEFAULT NULL,
  `can_edit_plan` tinyint(1) NOT NULL DEFAULT 1 COMMENT '1=نعم, 0=لا (يغلق بعد يوم الخميس)',
  `pause_count` int(1) NOT NULL DEFAULT 0 COMMENT 'عدد مرات الإيقاف المستهلكة',
  `last_pause_date` date DEFAULT NULL COMMENT 'تاريخ آخر عملية تجميد',
  `subscription_start_date` date DEFAULT NULL,
  `duration_days_override` int(11) DEFAULT NULL,
  `freeze_balance` int(11) DEFAULT 10,
  `subscription_status` varchar(30) NOT NULL DEFAULT 'none',
  `options_visible_override` int(11) DEFAULT NULL,
  `options_selectable_override` int(11) DEFAULT NULL,
  `order_no` varchar(40) DEFAULT NULL,
  `meals_per_day_extra` int(11) NOT NULL DEFAULT 0,
  `meals_credit_extra` int(11) NOT NULL DEFAULT 0,
  `options_per_day_override` int(11) DEFAULT NULL,
  `option_pick_mode` enum('daily','off','flexible','none') NOT NULL DEFAULT 'daily'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- إرجاع أو استيراد بيانات الجدول `client_details`
--

INSERT INTO `client_details` (`id`, `user_id`, `phone_number`, `invoice_id`, `subscription_end_date`, `grace_period_days_override`, `Maps_link`, `address_text`, `package_id`, `meal_package`, `total_meals_allowed`, `daily_limit`, `subscription_days`, `notes`, `google_maps_link`, `can_edit_plan`, `pause_count`, `last_pause_date`, `subscription_start_date`, `duration_days_override`, `freeze_balance`, `subscription_status`, `options_visible_override`, `options_selectable_override`, `order_no`, `meals_per_day_extra`, `meals_credit_extra`, `options_per_day_override`, `option_pick_mode`) VALUES
(1, 2, '0500780737', '321', '2026-02-27', NULL, 'https://share.google/7d9CjkGdxo1hDXbmL', 'المحفل', 24, 1, NULL, NULL, NULL, NULL, 'https://share.google/7d9CjkGdxo1hDXbmL', 1, 0, NULL, NULL, NULL, 10, 'none', NULL, NULL, NULL, 0, 0, NULL, 'daily'),
(2, 16, '0500780737', '1254', '2026-02-19', NULL, 'https://share.google/7d9CjkGdxo1hDXbmL', 'حي المطار', 24, 2, NULL, NULL, NULL, NULL, 'https://share.google/7d9CjkGdxo1hDXbmL', 1, 0, NULL, NULL, NULL, 10, 'none', NULL, NULL, NULL, 0, 0, NULL, 'daily'),
(3, 19, '0500780737', '1254', '2026-01-01', NULL, 'https://share.google/7d9CjkGdxo1hDXbmL', 'حي الشفاء', 24, 2, NULL, NULL, NULL, NULL, 'https://share.google/7d9CjkGdxo1hDXbmL', 1, 0, NULL, '2025-12-25', NULL, 10, 'none', 0, 0, 'SUB-19-20260104155711', 0, 0, 0, 'daily'),
(4, 25, '0500780737', '', '2026-02-11', NULL, '', 'حي النزهه', 24, 1, NULL, NULL, NULL, NULL, 'https://share.google/7d9CjkGdxo1hDXbmL', 1, 0, NULL, '2025-12-31', NULL, 10, 'none', NULL, NULL, NULL, 0, 0, NULL, 'daily'),
(5, 26, '0500780737', '', '2026-01-31', NULL, '', 'المطار', 24, 1, NULL, NULL, NULL, NULL, 'https://share.google/7d9CjkGdxo1hDXbmL', 1, 0, NULL, NULL, NULL, 10, 'none', 0, 0, 'SUB-26-20260103234146', 0, 0, 0, 'daily');

-- --------------------------------------------------------

--
-- بنية الجدول `client_meal_category_limits`
--

CREATE TABLE `client_meal_category_limits` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `category_id` int(11) NOT NULL,
  `allowed_count` int(11) NOT NULL DEFAULT 0,
  `created_at` timestamp NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;

-- --------------------------------------------------------

--
-- بنية الجدول `client_option_category_limits`
--

CREATE TABLE `client_option_category_limits` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `option_category_id` int(11) NOT NULL,
  `allowed_count` int(11) NOT NULL DEFAULT 0,
  `is_enabled` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;

--
-- إرجاع أو استيراد بيانات الجدول `client_option_category_limits`
--

INSERT INTO `client_option_category_limits` (`id`, `user_id`, `option_category_id`, `allowed_count`, `is_enabled`, `created_at`) VALUES
(5, 26, 1, 0, 1, '2026-01-03 23:44:01'),
(10, 19, 1, 0, 1, '2026-01-04 16:04:05');

-- --------------------------------------------------------

--
-- بنية الجدول `client_option_category_visibility`
--

CREATE TABLE `client_option_category_visibility` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `option_category_id` int(11) NOT NULL,
  `is_enabled` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;

--
-- إرجاع أو استيراد بيانات الجدول `client_option_category_visibility`
--

INSERT INTO `client_option_category_visibility` (`id`, `user_id`, `option_category_id`, `is_enabled`, `created_at`) VALUES
(5, 26, 1, 1, '2026-01-03 23:44:01'),
(10, 19, 1, 0, '2026-01-04 16:04:05');

-- --------------------------------------------------------

--
-- بنية الجدول `client_pauses`
--

CREATE TABLE `client_pauses` (
  `id` int(11) NOT NULL,
  `client_id` int(11) NOT NULL,
  `start_date` date NOT NULL,
  `end_date` date NOT NULL,
  `created_at` timestamp NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- بنية الجدول `daily_selections`
--

CREATE TABLE `daily_selections` (
  `id` int(11) NOT NULL,
  `client_id` int(11) NOT NULL,
  `delivery_date` date NOT NULL,
  `meal_id` int(11) NOT NULL,
  `category_id` int(11) NOT NULL,
  `selected_weight` varchar(50) DEFAULT NULL,
  `selected_option` varchar(255) DEFAULT NULL,
  `receive_type` varchar(20) DEFAULT 'delivery',
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `branch_name` varchar(255) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;

--
-- إرجاع أو استيراد بيانات الجدول `daily_selections`
--

INSERT INTO `daily_selections` (`id`, `client_id`, `delivery_date`, `meal_id`, `category_id`, `selected_weight`, `selected_option`, `receive_type`, `created_at`, `branch_name`) VALUES
(53, 2, '2025-12-31', 8, 4, '150', 'كاربي  حلو حلو  [150g]', 'delivery', '2025-12-28 17:39:08', NULL),
(55, 19, '2025-12-29', 8, 4, '150', '', 'delivery', '2025-12-28 17:44:11', NULL),
(63, 19, '2025-12-28', 8, 4, '150', 'طماطم  [150g]', 'delivery', '2025-12-28 18:30:27', NULL),
(64, 19, '2025-12-28', 11, 4, '150', 'رز ابيض [150g]', 'delivery', '2025-12-28 18:30:40', NULL),
(76, 19, '2025-12-30', 8, 4, '150', 'كاربي  حلو حلو  [150g]', 'delivery', '2025-12-28 19:43:25', NULL),
(79, 19, '2025-12-29', 1, 2, '150', '', 'pickup', '2025-12-29 07:55:12', NULL),
(80, 19, '2025-12-30', 11, 4, '150', 'رز ابيض [150g]', 'delivery', '2025-12-29 08:11:26', NULL),
(81, 19, '2025-12-30', 1, 2, '150', 'رز ابيض [150g]', 'delivery', '2025-12-29 08:11:37', NULL),
(97, 2, '2026-01-03', 4, 2, '150.00', 'كاربي  حلو حلو ', 'delivery', '2025-12-29 18:26:24', 'كاربي-حي الشفاء'),
(110, 2, '2025-12-30', 8, 4, '150.00', 'رز ابيض', 'delivery', '2025-12-29 18:59:19', 'كاربي-حي الشفاء'),
(111, 2, '2025-12-30', 11, 4, '150.00', 'طماطم ', 'delivery', '2025-12-29 18:59:23', 'كاربي-حي الشفاء'),
(117, 19, '2025-12-31', 11, 4, '150.00', 'كاربي  حلو حلو ', 'delivery', '2025-12-30 17:06:59', ''),
(123, 19, '2026-01-02', 8, 4, '150', 'بدون إضافات', 'delivery', '2025-12-31 17:08:28', ''),
(124, 19, '2026-01-02', 11, 4, '150', 'كاربي  حلو حلو [1piece]', 'delivery', '2025-12-31 17:08:35', ''),
(126, 25, '2026-01-03', 8, 4, '150', 'كاربي  حلو حلو [1piece]', 'delivery', '2025-12-31 17:20:52', ''),
(128, 19, '2026-01-03', 8, 4, '150', 'بدون إضافات', 'delivery', '2025-12-31 18:07:18', ''),
(129, 19, '2026-01-03', 12, 4, '150', 'بدون إضافات', 'delivery', '2025-12-31 18:07:24', ''),
(131, 19, '2026-01-04', 12, 4, '150', 'كاربي  حلو حلو [1pc]', 'delivery', '2025-12-31 18:43:12', ''),
(133, 19, '2026-01-01', 1, 2, '150', 'كاربي  حلو حلو [1pc]', 'delivery', '2025-12-31 19:00:20', ''),
(134, 19, '2026-01-04', 8, 4, '150', 'كاربي  حلو حلو [1pc]', 'pickup', '2026-01-02 14:25:52', 'كاربي-حي الشفاء');

-- --------------------------------------------------------

--
-- بنية الجدول `delivery_log`
--

CREATE TABLE `delivery_log` (
  `id` int(11) NOT NULL,
  `client_id` int(11) NOT NULL,
  `meal_id` int(11) NOT NULL,
  `delivery_date` date NOT NULL,
  `category` enum('fator','ghada','asha') NOT NULL,
  `status` enum('pending','prepared','out_for_delivery','delivered','cancelled') NOT NULL DEFAULT 'pending',
  `driver_id` int(11) DEFAULT NULL,
  `delivered_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- إرجاع أو استيراد بيانات الجدول `delivery_log`
--

INSERT INTO `delivery_log` (`id`, `client_id`, `meal_id`, `delivery_date`, `category`, `status`, `driver_id`, `delivered_at`) VALUES
(1, 2, 2, '2025-11-14', 'ghada', 'delivered', 18, '2025-11-15 17:36:32'),
(2, 2, 3, '2025-11-15', 'ghada', 'delivered', 18, '2025-11-15 17:36:32'),
(3, 16, 2, '2025-11-15', 'ghada', 'out_for_delivery', 18, NULL),
(4, 16, 3, '2025-11-15', 'ghada', 'out_for_delivery', 18, NULL),
(5, 19, 2, '2025-11-15', 'ghada', 'out_for_delivery', 18, NULL),
(6, 16, 2, '2025-11-16', 'ghada', 'prepared', NULL, NULL),
(7, 16, 3, '2025-11-16', 'ghada', 'prepared', NULL, NULL),
(8, 2, 2, '2025-11-16', 'ghada', 'pending', NULL, NULL),
(9, 2, 3, '2025-11-16', 'ghada', 'pending', NULL, NULL),
(10, 19, 2, '2025-11-16', 'ghada', 'pending', NULL, NULL),
(11, 16, 2, '2025-11-17', 'ghada', 'pending', NULL, NULL),
(12, 16, 3, '2025-11-17', 'ghada', 'pending', NULL, NULL),
(13, 2, 2, '2025-11-17', 'ghada', 'pending', NULL, NULL),
(14, 2, 3, '2025-11-17', 'ghada', 'pending', NULL, NULL),
(15, 19, 2, '2025-11-17', 'ghada', 'pending', NULL, NULL),
(16, 16, 2, '2025-11-18', 'ghada', 'out_for_delivery', 18, NULL),
(17, 16, 3, '2025-11-18', 'ghada', 'out_for_delivery', 18, NULL),
(18, 2, 3, '2025-11-18', 'ghada', 'out_for_delivery', 18, NULL),
(19, 19, 2, '2025-11-18', 'ghada', 'pending', NULL, NULL),
(20, 16, 2, '2025-11-19', 'ghada', 'prepared', NULL, NULL),
(21, 2, 2, '2025-11-19', 'ghada', 'prepared', NULL, NULL),
(22, 19, 2, '2025-11-19', 'ghada', 'prepared', NULL, NULL),
(23, 16, 2, '2025-11-20', 'ghada', 'prepared', NULL, NULL),
(24, 16, 3, '2025-11-20', 'ghada', 'pending', NULL, NULL),
(25, 2, 2, '2025-11-20', 'ghada', 'pending', NULL, NULL),
(26, 19, 2, '2025-11-20', 'ghada', 'pending', NULL, NULL),
(27, 19, 3, '2025-11-20', 'ghada', 'pending', NULL, NULL),
(28, 16, 2, '2025-11-30', 'ghada', 'prepared', NULL, NULL),
(29, 19, 3, '2025-11-30', 'ghada', 'prepared', NULL, NULL),
(30, 19, 3, '2025-11-30', 'fator', 'prepared', NULL, NULL),
(31, 19, 2, '2025-11-30', 'asha', 'prepared', NULL, NULL),
(32, 16, 3, '2025-12-01', 'ghada', 'prepared', NULL, NULL),
(33, 19, 3, '2025-12-01', 'ghada', 'prepared', NULL, NULL),
(34, 19, 2, '2025-12-01', 'asha', 'prepared', NULL, NULL),
(35, 19, 3, '2025-12-08', 'ghada', 'pending', NULL, NULL),
(36, 19, 2, '2025-12-08', 'fator', 'pending', NULL, NULL),
(37, 19, 3, '2025-12-08', 'asha', 'pending', NULL, NULL),
(38, 2, 1, '2025-12-10', 'fator', 'prepared', NULL, NULL),
(39, 19, 2, '2025-12-10', 'fator', 'prepared', NULL, NULL),
(40, 19, 1, '2025-12-13', 'ghada', 'pending', NULL, NULL),
(41, 2, 8, '2025-12-13', 'ghada', 'pending', NULL, NULL),
(42, 16, 1, '2025-12-13', 'ghada', 'pending', NULL, NULL),
(43, 16, 4, '2025-12-13', 'ghada', 'pending', NULL, NULL),
(44, 25, 1, '2025-12-13', 'ghada', 'pending', NULL, NULL),
(45, 26, 2, '2025-12-13', 'ghada', 'pending', NULL, NULL),
(46, 2, 1, '2025-12-14', 'ghada', 'pending', NULL, NULL),
(47, 16, 1, '2025-12-14', 'ghada', 'pending', NULL, NULL),
(48, 16, 3, '2025-12-14', 'ghada', 'pending', NULL, NULL),
(49, 19, 1, '2025-12-14', 'ghada', 'pending', NULL, NULL),
(50, 2, 2, '2025-12-15', 'ghada', 'pending', NULL, NULL),
(51, 16, 2, '2025-12-15', 'ghada', 'pending', NULL, NULL),
(52, 16, 3, '2025-12-15', 'ghada', 'pending', NULL, NULL),
(53, 19, 9, '2025-12-15', 'ghada', 'pending', NULL, NULL),
(54, 2, 2, '2025-12-16', 'ghada', 'pending', NULL, NULL),
(55, 16, 1, '2025-12-16', 'ghada', 'pending', NULL, NULL),
(56, 16, 3, '2025-12-16', 'ghada', 'pending', NULL, NULL),
(57, 19, 2, '2025-12-16', 'ghada', 'pending', NULL, NULL),
(58, 2, 3, '2025-12-17', 'ghada', 'pending', NULL, NULL),
(59, 19, 3, '2025-12-17', 'ghada', 'pending', NULL, NULL),
(60, 25, 1, '2025-12-17', 'ghada', 'pending', NULL, NULL),
(61, 19, 1, '2025-12-21', 'ghada', 'pending', NULL, NULL),
(62, 16, 2, '2025-12-21', 'ghada', 'pending', NULL, NULL),
(63, 16, 3, '2025-12-21', 'ghada', 'pending', NULL, NULL),
(64, 25, 3, '2025-12-21', 'ghada', 'pending', NULL, NULL),
(65, 2, 4, '2025-12-21', 'ghada', 'pending', NULL, NULL),
(66, 16, 1, '2025-12-22', 'ghada', 'pending', NULL, NULL),
(67, 16, 4, '2025-12-22', 'ghada', 'pending', NULL, NULL),
(68, 19, 3, '2025-12-22', 'ghada', 'pending', NULL, NULL),
(69, 25, 3, '2025-12-22', 'ghada', 'pending', NULL, NULL),
(70, 19, 8, '2025-12-25', '', 'prepared', NULL, NULL),
(71, 25, 8, '2025-12-25', '', 'prepared', NULL, NULL),
(72, 19, 4, '2025-12-26', '', 'prepared', NULL, NULL),
(73, 19, 8, '2025-12-26', '', 'pending', NULL, NULL),
(74, 2, 11, '2025-12-26', '', 'pending', NULL, NULL),
(75, 25, 13, '2025-12-26', '', 'pending', NULL, NULL),
(76, 25, 13, '2025-12-27', '', 'pending', NULL, NULL),
(77, 19, 1, '2025-12-27', '', 'pending', NULL, NULL),
(78, 19, 12, '2025-12-27', '', 'pending', NULL, NULL),
(79, 16, 1, '2025-12-28', '', 'prepared', NULL, NULL),
(80, 2, 8, '2025-12-28', '', 'pending', NULL, NULL),
(81, 19, 8, '2025-12-28', '', 'pending', NULL, NULL),
(82, 19, 8, '2025-12-29', '', 'prepared', NULL, NULL),
(83, 19, 1, '2025-12-29', '', 'prepared', NULL, NULL),
(84, 19, 11, '2025-12-31', '', 'pending', NULL, NULL),
(85, 2, 8, '2025-12-31', '', 'pending', NULL, NULL),
(86, 19, 1, '2026-01-01', '', 'pending', NULL, NULL),
(87, 19, 8, '2026-01-02', '', 'prepared', NULL, NULL),
(88, 19, 11, '2026-01-02', '', 'prepared', NULL, NULL);

-- --------------------------------------------------------

--
-- بنية الجدول `global_options`
--

CREATE TABLE `global_options` (
  `id` int(11) NOT NULL,
  `name` varchar(255) NOT NULL,
  `category_id` int(11) DEFAULT NULL,
  `calories` int(11) DEFAULT 0,
  `weight` decimal(10,2) DEFAULT 0.00,
  `unit` varchar(50) DEFAULT 'gram',
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `pricing_config` text DEFAULT NULL COMMENT 'JSON rules for tiered pricing',
  `protein` int(11) DEFAULT 0,
  `carbs` int(11) DEFAULT 0,
  `fat` int(11) DEFAULT 0,
  `extra_fields` text DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;

--
-- إرجاع أو استيراد بيانات الجدول `global_options`
--

INSERT INTO `global_options` (`id`, `name`, `category_id`, `calories`, `weight`, `unit`, `is_active`, `pricing_config`, `protein`, `carbs`, `fat`, `extra_fields`) VALUES
(5, 'طماطم ', NULL, 0, 200.00, 'gram', 0, '{\"type\":\"tiered\",\"tiers\":[{\"threshold\":60,\"price\":3,\"qty\":80000000,\"unit\":\"gram\"},{\"threshold\":150,\"price\":20,\"qty\":100000,\"unit\":\"gram\"},{\"threshold\":200,\"price\":30,\"qty\":10000,\"unit\":\"gram\"}]}', 0, 0, 0, NULL),
(6, 'كاربي  حلو حلو', 1, 0, 150.00, 'piece', 1, '{\"tiers\":[{\"threshold\":60,\"price\":3,\"serving\":2,\"auto_serving\":false,\"nutrition\":{\"calories\":12,\"protein\":332,\"carbs\":32,\"fat\":32}},{\"threshold\":150,\"price\":20,\"serving\":3,\"auto_serving\":false,\"nutrition\":{\"calories\":8,\"protein\":9,\"carbs\":99,\"fat\":93}},{\"threshold\":200,\"price\":25,\"serving\":1,\"auto_serving\":false,\"nutrition\":{\"calories\":65,\"protein\":56,\"carbs\":78,\"fat\":77}}]}', 0, 0, 0, NULL),
(7, 'رز ابيض', NULL, 0, 0.00, 'gram', 0, '{\"type\":\"tiered\",\"tiers\":[{\"threshold\":60,\"price\":2,\"qty\":10000,\"unit\":\"gram\"},{\"threshold\":150,\"price\":7,\"qty\":0,\"unit\":\"gram\"},{\"threshold\":200,\"price\":9,\"qty\":1000000,\"unit\":\"gram\"}]}', 0, 0, 0, NULL),
(8, 'مشروب', NULL, 0, 0.00, 'ml', 0, '{\"type\":\"tiered\",\"tiers\":[{\"threshold\":150,\"price\":5,\"qty\":200000000,\"unit\":\"ml\"},{\"threshold\":200,\"price\":6,\"qty\":2000000,\"unit\":\"ml\"}]}', 0, 0, 0, NULL),
(9, 'مشروب طاقه', NULL, 0, 0.00, 'ml', 0, '{\"tiers\":[{\"threshold\":150,\"serving\":120,\"price\":2,\"qty\":100000},{\"threshold\":200,\"serving\":200,\"price\":3,\"qty\":10000}]}', 0, 0, 0, NULL);

-- --------------------------------------------------------

--
-- بنية الجدول `individual_orders`
--

CREATE TABLE `individual_orders` (
  `id` int(11) NOT NULL,
  `order_type` enum('delivery','pickup') NOT NULL DEFAULT 'delivery',
  `branch_id` int(11) DEFAULT NULL,
  `user_id` int(11) DEFAULT NULL COMMENT 'رقم المستخدم المسجل',
  `customer_name` varchar(100) NOT NULL,
  `customer_phone` varchar(20) NOT NULL,
  `address_text` text NOT NULL,
  `Maps_link` varchar(500) DEFAULT NULL,
  `total_price` decimal(10,2) NOT NULL DEFAULT 0.00,
  `status` enum('pending','prepared','out_for_delivery','delivered','cancelled') NOT NULL DEFAULT 'pending',
  `payment_status` enum('unpaid','paid','refunded') NOT NULL DEFAULT 'unpaid',
  `order_date` date NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `driver_id` int(11) DEFAULT NULL,
  `delivered_at` datetime DEFAULT NULL,
  `payment_method` enum('cod','tabby','tamara') NOT NULL DEFAULT 'cod' COMMENT 'cod=دفع عند الاستلام',
  `google_maps_link` varchar(500) DEFAULT NULL,
  `address` text DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- إرجاع أو استيراد بيانات الجدول `individual_orders`
--

INSERT INTO `individual_orders` (`id`, `order_type`, `branch_id`, `user_id`, `customer_name`, `customer_phone`, `address_text`, `Maps_link`, `total_price`, `status`, `payment_status`, `order_date`, `created_at`, `driver_id`, `delivered_at`, `payment_method`, `google_maps_link`, `address`) VALUES
(1, 'delivery', NULL, NULL, 'مشاري التميمي', '0562011609', 'شارع ابي بكر الصديق', 'https://share.google/7d9CjkGdxo1hDXbmL', 120.00, 'prepared', 'unpaid', '2025-11-18', '2025-11-18 19:01:08', NULL, NULL, 'cod', 'https://share.google/7d9CjkGdxo1hDXbmL', NULL),
(2, 'pickup', 1, 16, 'مشاري التميمي', '0562011609', 'استلام من الفرع', NULL, 120.00, 'prepared', 'unpaid', '2025-11-19', '2025-11-19 18:02:29', NULL, NULL, 'cod', NULL, NULL),
(3, 'pickup', 1, 16, 'مشاري التميمي', '0562011609', 'استلام من الفرع', NULL, 120.00, 'prepared', 'unpaid', '2025-11-19', '2025-11-19 18:24:56', NULL, NULL, 'cod', NULL, NULL),
(4, 'pickup', 1, 16, 'Ahmed Suleiman', '0500780737', 'استلام من الفرع', NULL, 120.00, 'prepared', 'unpaid', '2025-11-20', '2025-11-20 17:39:11', NULL, NULL, 'cod', NULL, NULL),
(5, 'pickup', 1, 16, 'Ahmed Suleiman', '0500780737', 'استلام من الفرع', NULL, 120.00, 'prepared', 'unpaid', '2025-11-20', '2025-11-20 18:01:24', NULL, NULL, 'cod', NULL, NULL),
(13, 'delivery', NULL, 25, 'احمد', '0500780737', 'حي النزهه', '', 20.00, 'prepared', 'unpaid', '2025-12-13', '2025-12-13 22:11:18', NULL, NULL, 'cod', NULL, NULL),
(14, 'delivery', NULL, 25, 'احمد', '0500780737', 'حي النزهه', '', 20.00, 'prepared', 'unpaid', '2025-12-13', '2025-12-13 22:17:47', NULL, NULL, 'cod', NULL, NULL),
(15, 'delivery', NULL, 25, 'احمد', '0500780737', 'حي النزهه', '', 22.00, 'prepared', 'unpaid', '2025-12-13', '2025-12-13 22:35:58', NULL, NULL, 'cod', NULL, NULL),
(16, 'pickup', NULL, 25, 'احمد', '', 'استلام من الفرع (ID: )', '', 20.00, 'prepared', 'unpaid', '2025-12-13', '2025-12-13 22:38:31', NULL, NULL, 'cod', NULL, NULL),
(17, 'pickup', NULL, 1, 'Ahmed Suleiman', '0500780737', 'استلام من الفرع', '', 20.00, 'prepared', 'unpaid', '2025-12-13', '2025-12-13 22:53:28', NULL, NULL, 'cod', NULL, NULL),
(18, 'delivery', NULL, NULL, 'كاربي الشفاء', '0562011609', '', NULL, 20.00, 'prepared', 'unpaid', '0000-00-00', '2025-12-21 19:24:37', NULL, NULL, '', NULL, 'استلام من الفرع: كاربي-حي الشفاء'),
(19, 'delivery', NULL, NULL, 'كاربي -حي الشفا', '0562011609', '', NULL, 32.00, 'prepared', 'unpaid', '0000-00-00', '2025-12-21 19:26:57', NULL, NULL, '', NULL, 'استلام من الفرع: كاربي-حي الشفاء'),
(20, 'delivery', NULL, NULL, 'accountant sniper', '0562011609', '', NULL, 22.00, 'out_for_delivery', 'unpaid', '0000-00-00', '2025-12-23 17:20:21', NULL, NULL, '', NULL, 'استلام من الفرع: كاربي-حي الشفاء'),
(21, 'delivery', NULL, NULL, 'Ahmed Suleiman', '0500780737', '', NULL, 42.00, 'out_for_delivery', 'unpaid', '0000-00-00', '2025-12-23 22:43:47', NULL, NULL, '', NULL, 'موقع: https://www.google.com/maps?q=25.8524292,43.482408 \n تفاصيل: '),
(22, 'delivery', NULL, NULL, 'Ahmed Suleiman', '0500780737', '', NULL, 42.00, 'out_for_delivery', 'unpaid', '0000-00-00', '2025-12-23 22:47:54', NULL, NULL, '', NULL, 'موقع: https://www.google.com/maps?q=25.8524233,43.4824242 \n تفاصيل: '),
(23, 'delivery', NULL, NULL, 'احمد', '0562011609', '', NULL, 60.00, 'prepared', 'unpaid', '0000-00-00', '2025-12-24 08:29:07', NULL, NULL, '', NULL, 'استلام من فرع: الفرع الرئيسي - الرياض'),
(24, 'delivery', NULL, NULL, 'اح', '0562011609', '', NULL, 29.00, 'pending', 'unpaid', '0000-00-00', '2025-12-24 08:43:17', NULL, NULL, '', NULL, 'استلام من فرع: الفرع الرئيسي - الرياض'),
(25, 'delivery', NULL, NULL, 'كاربي -حي الشفا', '0562011609', '', NULL, 49.00, 'pending', 'unpaid', '0000-00-00', '2025-12-24 15:48:54', NULL, NULL, '', NULL, 'استلام من فرع: الفرع الرئيسي - الرياض'),
(26, 'delivery', NULL, NULL, 'snipergames games', '0562011609', '', NULL, 85.00, 'pending', 'unpaid', '0000-00-00', '2025-12-24 16:51:45', NULL, NULL, '', NULL, 'موقع: https://www.google.com/maps?q=25.8768896,43.4929664 \n تفاصيل: '),
(27, 'delivery', NULL, NULL, 'سمك ط', '0562011609', '', NULL, 30.00, 'pending', 'unpaid', '0000-00-00', '2025-12-24 17:07:44', NULL, NULL, '', NULL, 'استلام من فرع: الفرع الرئيسي - الرياض');

-- --------------------------------------------------------

--
-- بنية الجدول `individual_order_items`
--

CREATE TABLE `individual_order_items` (
  `id` int(11) NOT NULL,
  `order_id` int(11) NOT NULL,
  `meal_id` int(11) NOT NULL,
  `product_size_id` int(11) DEFAULT NULL,
  `quantity` int(11) NOT NULL DEFAULT 1,
  `price` decimal(10,2) NOT NULL DEFAULT 0.00,
  `selected_weight` varchar(50) DEFAULT NULL,
  `options_json` text DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- إرجاع أو استيراد بيانات الجدول `individual_order_items`
--

INSERT INTO `individual_order_items` (`id`, `order_id`, `meal_id`, `product_size_id`, `quantity`, `price`, `selected_weight`, `options_json`) VALUES
(1, 13, 8, NULL, 1, 20.00, NULL, '[{\"name\":\"ارز\",\"price\":\"0.00\",\"quantity\":\"\"}]'),
(2, 14, 8, NULL, 1, 20.00, NULL, '[{\"name\":\"ارز\",\"price\":\"0.00\",\"quantity\":\"\"}]'),
(3, 15, 4, NULL, 1, 22.00, NULL, NULL),
(4, 16, 8, NULL, 1, 20.00, NULL, '[{\"name\":\"ارز\",\"price\":\"0.00\",\"quantity\":\"\"}]'),
(5, 17, 8, NULL, 1, 20.00, NULL, '[{\"name\":\"ارز\",\"price\":\"0.00\",\"quantity\":\"\"}]'),
(6, 18, 11, NULL, 1, 20.00, NULL, NULL),
(7, 19, 4, NULL, 1, 32.00, NULL, '[{\"name\":\"بطاطس\",\"price\":5,\"global_id\":1,\"quantity\":1000,\"qty\":2}]'),
(8, 20, 10, NULL, 1, 22.00, NULL, '[{\"name\":\"بطاطس\",\"price\":2,\"global_id\":\"\",\"quantity\":100}]'),
(9, 21, 14, NULL, 1, 42.00, NULL, '{\"size_id\":\"22\",\"size_name\":\"150\",\"options\":[{\"id\":\"5\",\"name\":\"طماطم \",\"price\":20,\"qty\":1}]}'),
(10, 22, 14, NULL, 1, 42.00, NULL, '{\"size_id\":\"22\",\"size_name\":\"150\",\"options\":[{\"id\":\"5\",\"name\":\"طماطم \",\"price\":20}]}'),
(11, 23, 14, NULL, 1, 60.00, NULL, '{\"size_id\":\"23\",\"size_name\":\"200\",\"options\":[{\"id\":\"5\",\"name\":\"طماطم \",\"price\":30}]}'),
(12, 24, 13, NULL, 1, 29.00, NULL, '{\"size_id\":\"26\",\"size_name\":\"150\",\"options\":[{\"id\":\"7\",\"name\":\"رز ابيض\",\"price\":7}]}'),
(13, 25, 14, NULL, 1, 49.00, '150', '[{\"id\":\"7\",\"name\":\"رز ابيض\",\"price\":7},{\"id\":\"5\",\"name\":\"طماطم \",\"price\":20}]'),
(14, 26, 13, NULL, 1, 85.00, '200', '[{\"id\":\"5\",\"name\":\"طماطم \",\"price\":30},{\"id\":\"6\",\"name\":\"كاربي  حلو حلو \",\"price\":25}]'),
(15, 27, 9, NULL, 1, 30.00, '200', NULL);

-- --------------------------------------------------------

--
-- بنية الجدول `marketing_campaigns`
--

CREATE TABLE `marketing_campaigns` (
  `id` int(11) NOT NULL,
  `title` varchar(255) NOT NULL,
  `message` text NOT NULL,
  `image` varchar(255) DEFAULT NULL,
  `action_link` varchar(255) DEFAULT NULL,
  `target_group` enum('all','active','expired') DEFAULT 'all',
  `sound_type` enum('default','sale','alert') DEFAULT 'default',
  `is_active` tinyint(1) DEFAULT 0,
  `created_at` timestamp NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;

--
-- إرجاع أو استيراد بيانات الجدول `marketing_campaigns`
--

INSERT INTO `marketing_campaigns` (`id`, `title`, `message`, `image`, `action_link`, `target_group`, `sound_type`, `is_active`, `created_at`) VALUES
(1, 'الجمعة ', 'الجمعة', 'mkt_1766865679_لاصق  مكتبة العاب1.png', '', 'all', 'default', 0, '2025-12-27 20:01:19'),
(2, 'هلا', 'هلا وغلا', 'mkt_1766876031_Gemini_Generated_Image_n70cq1n70cq1n70c.png', 'https://carby.najd-almotatorh.com/client_browse_packages.php', 'all', 'default', 0, '2025-12-27 22:53:51'),
(3, 'تجربه', 'كارب', 'mkt_1767230472_لقطة شاشة 2025-10-13 222035.png', '', 'all', 'default', 1, '2026-01-01 01:21:12');

-- --------------------------------------------------------

--
-- بنية الجدول `meals`
--

CREATE TABLE `meals` (
  `id` int(11) NOT NULL,
  `name` varchar(150) NOT NULL,
  `description` text DEFAULT NULL,
  `image_url` varchar(255) DEFAULT NULL,
  `category` enum('fator','ghada','asha') NOT NULL,
  `protein_type` enum('dajaj','lahm','samak') NOT NULL DEFAULT 'dajaj',
  `protein_weight` enum('150','200') NOT NULL DEFAULT '150',
  `price_150` decimal(10,2) DEFAULT NULL,
  `price_200` decimal(10,2) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- إرجاع أو استيراد بيانات الجدول `meals`
--

INSERT INTO `meals` (`id`, `name`, `description`, `image_url`, `category`, `protein_type`, `protein_weight`, `price_150`, `price_200`) VALUES
(1, 'دجاج بالارز', 'ي', 'uploads/meals/1763886897_Gemini_Generated_Image_equu1vequu1vequu.png', 'fator', 'dajaj', '150', 1123.00, 215.00);

-- --------------------------------------------------------

--
-- بنية الجدول `meal_addons`
--

CREATE TABLE `meal_addons` (
  `id` int(11) NOT NULL,
  `product_id` int(11) NOT NULL,
  `name` varchar(255) NOT NULL,
  `weight` int(11) NOT NULL DEFAULT 0,
  `calories` int(11) DEFAULT 0,
  `protein` float DEFAULT 0,
  `carbs` float DEFAULT 0,
  `fats` float DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- بنية الجدول `notifications`
--

CREATE TABLE `notifications` (
  `id` int(11) NOT NULL,
  `client_id` int(11) NOT NULL,
  `title` varchar(190) DEFAULT NULL,
  `message` varchar(255) NOT NULL,
  `image` varchar(255) DEFAULT NULL,
  `link` varchar(255) DEFAULT NULL,
  `type` enum('admin','subscription','menu','driver') NOT NULL DEFAULT 'admin',
  `related_order_id` int(11) DEFAULT NULL,
  `related_log_id` int(11) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `is_read` tinyint(1) NOT NULL DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- بنية الجدول `option_categories`
--

CREATE TABLE `option_categories` (
  `id` int(11) NOT NULL,
  `name` varchar(255) NOT NULL,
  `sort_order` int(11) NOT NULL DEFAULT 0,
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;

--
-- إرجاع أو استيراد بيانات الجدول `option_categories`
--

INSERT INTO `option_categories` (`id`, `name`, `sort_order`, `is_active`, `created_at`) VALUES
(1, 'كارب', 1, 1, '2025-12-30 18:36:15');

-- --------------------------------------------------------

--
-- بنية الجدول `orders`
--

CREATE TABLE `orders` (
  `id` int(11) NOT NULL,
  `customer_name` varchar(100) DEFAULT 'زبون محلي',
  `status` enum('pending','cooking','completed','cancelled') DEFAULT 'pending',
  `total_price` decimal(10,2) DEFAULT 0.00,
  `created_at` timestamp NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;

--
-- إرجاع أو استيراد بيانات الجدول `orders`
--

INSERT INTO `orders` (`id`, `customer_name`, `status`, `total_price`, `created_at`) VALUES
(1, 'طاولة 5', 'completed', 0.00, '2025-12-08 22:50:15'),
(8, 'كاربي -حي الشفا', 'pending', 20.00, '2025-12-20 18:37:07');

-- --------------------------------------------------------

--
-- بنية الجدول `order_items`
--

CREATE TABLE `order_items` (
  `id` int(11) NOT NULL,
  `order_id` int(11) NOT NULL,
  `product_id` int(11) NOT NULL,
  `quantity` int(11) DEFAULT 1,
  `options_json` text DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;

--
-- إرجاع أو استيراد بيانات الجدول `order_items`
--

INSERT INTO `order_items` (`id`, `order_id`, `product_id`, `quantity`, `options_json`) VALUES
(1, 1, 1, 1, '[{\"name\":\"أرز أبيض\", \"quantity\":\"200 جرام\", \"price\":0}, {\"name\":\"صوص حار\", \"quantity\":\"50 مل\", \"price\":2}]'),
(2, 8, 9, 1, '[]');

-- --------------------------------------------------------

--
-- بنية الجدول `packages`
--

CREATE TABLE `packages` (
  `id` int(11) NOT NULL,
  `name` varchar(255) NOT NULL,
  `description` text DEFAULT NULL,
  `price` decimal(10,2) NOT NULL,
  `total_meals_allowed` int(11) DEFAULT 0,
  `image_url` varchar(255) DEFAULT NULL,
  `meals_per_day` int(1) NOT NULL COMMENT '1, 2, or 3',
  `protein_type` enum('dajaj','dajaj_lahm','dajaj_lahm_samak') NOT NULL,
  `protein_weight` enum('150','200') NOT NULL,
  `allowed_weight` decimal(10,2) NOT NULL DEFAULT 150.00 COMMENT 'الوزن المسموح به بالجرام',
  `allowed_categories` varchar(255) NOT NULL COMMENT 'IDs التصنيفات المسموحة (مثال: 1,3,5)',
  `duration_days` int(11) NOT NULL DEFAULT 30 COMMENT 'مدة الاشتراك بالأيام',
  `off_days` varchar(255) DEFAULT NULL COMMENT 'أيام التوقف (مثال: Friday,Saturday)',
  `is_active` tinyint(4) DEFAULT 1,
  `fixed_weight_label` varchar(50) DEFAULT NULL COMMENT 'تسمية الوزن الثابت للباقة',
  `options_visible_count` int(11) NOT NULL DEFAULT 6,
  `options_selectable_count` int(11) NOT NULL DEFAULT 1,
  `options_per_day` int(11) NOT NULL DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- إرجاع أو استيراد بيانات الجدول `packages`
--

INSERT INTO `packages` (`id`, `name`, `description`, `price`, `total_meals_allowed`, `image_url`, `meals_per_day`, `protein_type`, `protein_weight`, `allowed_weight`, `allowed_categories`, `duration_days`, `off_days`, `is_active`, `fixed_weight_label`, `options_visible_count`, `options_selectable_count`, `options_per_day`) VALUES
(24, 'باقة التوفير (أسبوع)', 'تجربة لمدة أسبوع وجبة واحدة يومياً.', 120.00, 0, 'uploads/packages/1766603430_694c3aa6c6e1f.jpg', 2, 'dajaj', '150', 150.00, '1,2,3,4', 7, '', 1, '150g', 6, 1, 0);

-- --------------------------------------------------------

--
-- بنية الجدول `package_category_limits`
--

CREATE TABLE `package_category_limits` (
  `id` int(11) NOT NULL,
  `package_id` int(11) NOT NULL,
  `category_id` int(11) NOT NULL,
  `allowed_count` int(11) NOT NULL DEFAULT 0 COMMENT 'عدد الوجبات المسموحة من هذا التصنيف'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- إرجاع أو استيراد بيانات الجدول `package_category_limits`
--

INSERT INTO `package_category_limits` (`id`, `package_id`, `category_id`, `allowed_count`) VALUES
(17, 24, 4, 80),
(18, 24, 2, 30);

-- --------------------------------------------------------

--
-- بنية الجدول `package_option_category_limits`
--

CREATE TABLE `package_option_category_limits` (
  `id` int(11) NOT NULL,
  `package_id` int(11) NOT NULL,
  `option_category_id` int(11) NOT NULL,
  `allowed_count` int(11) NOT NULL DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;

-- --------------------------------------------------------

--
-- بنية الجدول `payment_events`
--

CREATE TABLE `payment_events` (
  `id` bigint(20) NOT NULL,
  `gateway_code` varchar(60) NOT NULL,
  `env` enum('test','live') NOT NULL DEFAULT 'test',
  `txn_id` bigint(20) DEFAULT NULL,
  `event_type` varchar(80) NOT NULL,
  `headers` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`headers`)),
  `payload` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`payload`)),
  `created_at` timestamp NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;

--
-- إرجاع أو استيراد بيانات الجدول `payment_events`
--

INSERT INTO `payment_events` (`id`, `gateway_code`, `env`, `txn_id`, `event_type`, `headers`, `payload`, `created_at`) VALUES
(1, 'paytabs', 'test', NULL, 'webhook', '{\"accept\":\"text\\/html,application\\/xhtml+xml,application\\/xml;q=0.9,image\\/avif,image\\/webp,image\\/apng,*\\/*;q=0.8,application\\/signed-exchange;v=b3;q=0.7\",\"accept-encoding\":\"br\",\"accept-language\":\"ar,en-US;q=0.9,en;q=0.8,sa;q=0.7\",\"cookie\":\"_ga=GA1.2.1681897131.1763220365; _scid=l0kJsw74LeRITKxmweKQr6VexTZ8s3PU; _scid_r=l0kJsw74LeRITKxmweKQr6VexTZ8s3PU; _ScCbts=%5B%5D; _gid=GA1.2.1813278427.1767285559; _ga_9Q6H0QETRF=GS2.2.s1767285893$o8$g0$t1767285893$j60$l0$h0; PHPSESSID=svgi8fod9qv6575lnvftrfp18v\",\"host\":\"carby.najd-almotatorh.com\",\"user-agent\":\"Mozilla\\/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit\\/537.36 (KHTML, like Gecko) Chrome\\/143.0.0.0 Safari\\/537.36\",\"x-forwarded-for\":\"77.232.122.195\",\"x-forwarded-proto\":\"https\",\"x-real-ip\":\"77.232.122.195\",\"x-real-port\":\"15727\",\"x-forwarded-port\":\"443\",\"x-port\":\"443\",\"x-lscache\":\"1\",\"sec-ch-ua\":\"\\\"Google Chrome\\\";v=\\\"143\\\", \\\"Chromium\\\";v=\\\"143\\\", \\\"Not A(Brand\\\";v=\\\"24\\\"\",\"sec-ch-ua-mobile\":\"?0\",\"sec-ch-ua-platform\":\"\\\"Windows\\\"\",\"upgrade-insecure-requests\":\"1\",\"sec-fetch-site\":\"cross-site\",\"sec-fetch-mode\":\"navigate\",\"sec-fetch-user\":\"?1\",\"sec-fetch-dest\":\"document\",\"priority\":\"u=0, i\"}', '{\"raw\":\"\"}', '2026-01-01 22:25:09');

-- --------------------------------------------------------

--
-- بنية الجدول `payment_fulfillments`
--

CREATE TABLE `payment_fulfillments` (
  `id` bigint(20) NOT NULL,
  `txn_id` bigint(20) NOT NULL,
  `order_type` varchar(40) NOT NULL,
  `order_id` bigint(20) NOT NULL,
  `applied_at` timestamp NULL DEFAULT current_timestamp(),
  `note` varchar(255) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;

-- --------------------------------------------------------

--
-- بنية الجدول `payment_gateways`
--

CREATE TABLE `payment_gateways` (
  `id` int(11) NOT NULL,
  `code` varchar(50) NOT NULL,
  `name_ar` varchar(120) NOT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT 0,
  `sort_order` int(11) NOT NULL DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;

--
-- إرجاع أو استيراد بيانات الجدول `payment_gateways`
--

INSERT INTO `payment_gateways` (`id`, `code`, `name_ar`, `is_active`, `sort_order`) VALUES
(1, 'moyasar', 'موياسر (Moyasar)', 0, 10),
(2, 'paytabs', 'باي تابس (PayTabs)', 0, 20),
(3, 'hyperpay', 'هايبر باي (HyperPay)', 0, 30);

-- --------------------------------------------------------

--
-- بنية الجدول `payment_gateway_settings`
--

CREATE TABLE `payment_gateway_settings` (
  `id` int(11) NOT NULL,
  `gateway_code` varchar(50) NOT NULL,
  `env` enum('test','live') NOT NULL DEFAULT 'test',
  `setting_key` varchar(80) NOT NULL,
  `setting_value` text NOT NULL,
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;

-- --------------------------------------------------------

--
-- بنية الجدول `payment_methods`
--

CREATE TABLE `payment_methods` (
  `id` int(11) NOT NULL,
  `code` varchar(50) NOT NULL COMMENT 'cod, tabby, tamara',
  `name_ar` varchar(100) NOT NULL,
  `description` text DEFAULT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT 0,
  `api_key` varchar(255) DEFAULT NULL COMMENT 'مفتاح الربط (لـ Tabby/Tamara)',
  `sort_order` int(11) DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- إرجاع أو استيراد بيانات الجدول `payment_methods`
--

INSERT INTO `payment_methods` (`id`, `code`, `name_ar`, `description`, `is_active`, `api_key`, `sort_order`) VALUES
(1, 'cod', 'الدفع عند الاستلام', 'يتم التحصيل من العميل عند التوصيل', 1, NULL, 0),
(2, 'tabby', 'تقسيط تابي', 'تقسيم المبلغ على 4 دفعات (يتطلب حساب تاجر)', 0, '', 0),
(3, 'tamara', 'تقسيط تمارا', 'تقسيم المبلغ على 3 دفعات (يتطلب حساب تاجر)', 0, NULL, 0);

-- --------------------------------------------------------

--
-- بنية الجدول `payment_transactions`
--

CREATE TABLE `payment_transactions` (
  `id` bigint(20) NOT NULL,
  `order_type` varchar(40) NOT NULL,
  `order_id` bigint(20) NOT NULL,
  `user_id` bigint(20) NOT NULL,
  `gateway_code` varchar(60) NOT NULL,
  `env` enum('test','live') NOT NULL DEFAULT 'test',
  `amount` decimal(12,2) NOT NULL,
  `currency` varchar(10) NOT NULL DEFAULT 'SAR',
  `status` enum('created','pending','paid','failed','canceled','refunded') NOT NULL DEFAULT 'created',
  `provider_ref` varchar(190) DEFAULT NULL,
  `provider_payload` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`provider_payload`)),
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;

-- --------------------------------------------------------

--
-- بنية الجدول `plan_days`
--

CREATE TABLE `plan_days` (
  `id` int(11) NOT NULL,
  `client_id` int(11) NOT NULL,
  `week_start_date` date NOT NULL,
  `day_name` varchar(20) NOT NULL,
  `created_at` timestamp NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;

--
-- إرجاع أو استيراد بيانات الجدول `plan_days`
--

INSERT INTO `plan_days` (`id`, `client_id`, `week_start_date`, `day_name`, `created_at`) VALUES
(1, 19, '2025-12-06', 'Tuesday', '2025-12-09 18:10:24'),
(2, 19, '2025-12-06', 'Wednesday', '2025-12-09 18:10:29'),
(3, 19, '2025-12-06', 'Thursday', '2025-12-09 18:10:39'),
(4, 19, '2025-12-06', 'Friday', '2025-12-09 18:10:48'),
(5, 2, '2025-12-06', 'Wednesday', '2025-12-10 08:10:16'),
(6, 2, '2025-12-06', 'Thursday', '2025-12-10 08:10:16'),
(7, 2, '2025-12-06', 'Friday', '2025-12-10 08:10:16'),
(8, 19, '2025-12-13', 'Saturday', '2025-12-13 17:53:24'),
(9, 19, '2025-12-13', 'Sunday', '2025-12-13 17:53:24'),
(10, 19, '2025-12-13', 'Monday', '2025-12-13 17:53:24'),
(11, 19, '2025-12-13', 'Tuesday', '2025-12-13 17:53:24'),
(12, 19, '2025-12-13', 'Wednesday', '2025-12-13 17:53:24'),
(13, 19, '2025-12-13', 'Thursday', '2025-12-13 17:53:24'),
(14, 19, '2025-12-13', 'Friday', '2025-12-13 17:53:24'),
(15, 2, '2025-12-13', 'Saturday', '2025-12-13 18:16:19'),
(16, 2, '2025-12-13', 'Sunday', '2025-12-13 18:16:19'),
(17, 2, '2025-12-13', 'Monday', '2025-12-13 18:16:19'),
(18, 2, '2025-12-13', 'Tuesday', '2025-12-13 18:16:19'),
(19, 2, '2025-12-13', 'Wednesday', '2025-12-13 18:16:19'),
(20, 2, '2025-12-13', 'Thursday', '2025-12-13 18:16:19'),
(21, 2, '2025-12-13', 'Friday', '2025-12-13 18:16:19'),
(22, 16, '2025-12-13', 'Saturday', '2025-12-13 18:18:23'),
(23, 16, '2025-12-13', 'Sunday', '2025-12-13 18:18:23'),
(24, 16, '2025-12-13', 'Monday', '2025-12-13 18:18:23'),
(25, 16, '2025-12-13', 'Tuesday', '2025-12-13 18:24:55'),
(26, 25, '2025-12-13', 'Saturday', '2025-12-13 18:26:53'),
(27, 26, '2025-12-13', 'Saturday', '2025-12-13 18:30:51'),
(28, 25, '2025-12-13', 'Wednesday', '2025-12-17 22:14:23'),
(29, 25, '2025-12-13', 'Thursday', '2025-12-17 22:14:31'),
(30, 25, '2025-12-13', 'Friday', '2025-12-17 22:14:40'),
(31, 19, '2025-12-20', 'Sunday', '2025-12-21 19:20:24'),
(32, 16, '2025-12-20', 'Sunday', '2025-12-21 19:37:18'),
(33, 16, '2025-12-20', 'Monday', '2025-12-21 19:37:18'),
(34, 25, '2025-12-20', 'Sunday', '2025-12-21 19:38:46'),
(35, 25, '2025-12-20', 'Monday', '2025-12-21 19:38:56'),
(36, 2, '2025-12-20', 'Sunday', '2025-12-21 19:52:10'),
(37, 19, '2025-12-20', 'Monday', '2025-12-22 08:35:20');

-- --------------------------------------------------------

--
-- بنية الجدول `plan_day_items`
--

CREATE TABLE `plan_day_items` (
  `id` int(11) NOT NULL,
  `plan_day_id` int(11) NOT NULL,
  `meal_id` int(11) NOT NULL,
  `options_json` text DEFAULT NULL,
  `category` enum('fator','ghada','asha') NOT NULL COMMENT 'نوع الوجبة (فطور، غداء، عشاء)'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;

--
-- إرجاع أو استيراد بيانات الجدول `plan_day_items`
--

INSERT INTO `plan_day_items` (`id`, `plan_day_id`, `meal_id`, `options_json`, `category`) VALUES
(11, 1, 1, NULL, 'fator'),
(24, 5, 1, '[{\"name\":\"اتلا\",\"price\":\"1.00\",\"quantity\":null}]', 'fator'),
(25, 6, 4, NULL, 'fator'),
(26, 7, 8, '[{\"name\":\"ارز\",\"price\":\"0.00\",\"quantity\":\"150\"}]', 'fator'),
(29, 8, 1, '[{\"name\":\"اتلا\",\"price\":\"1.00\",\"quantity\":null}]', 'fator'),
(30, 9, 1, '[{\"name\":\"اتلا\",\"price\":\"1.00\",\"quantity\":null}]', 'fator'),
(43, 15, 8, '[{\"name\":\"ارز\",\"price\":\"0.00\",\"quantity\":null}]', 'fator'),
(44, 16, 1, '[{\"name\":\"اتلا\",\"price\":\"1.00\",\"quantity\":null}]', 'fator'),
(54, 22, 1, '[{\"name\":\"اتلا\",\"price\":\"1.00\",\"quantity\":null}]', 'fator'),
(55, 22, 4, NULL, 'fator'),
(58, 23, 1, '[{\"name\":\"اتلا\",\"price\":\"1.00\",\"quantity\":null}]', 'fator'),
(62, 25, 1, '[{\"name\":\"اتلا\",\"price\":\"1.00\",\"quantity\":null}]', 'fator'),
(65, 26, 1, '[{\"name\":\"اتلا\",\"price\":\"1.00\",\"quantity\":null}]', 'fator'),
(68, 10, 9, NULL, 'fator'),
(73, 20, 1, '[{\"name\":\"بطاطس\",\"price\":\"2.00\",\"quantity\":\"1000\"}]', 'fator'),
(74, 21, 1, NULL, 'fator'),
(79, 28, 1, '[{\"name\":\"حلو \",\"price\":\"2.00\",\"quantity\":\"1000\"}]', 'fator'),
(81, 30, 4, '[{\"name\":\"طماطم \",\"price\":\"5.00\",\"quantity\":\"1000\"}]', 'fator'),
(83, 31, 1, '[{\"name\":\"بطاطس\",\"price\":\"2.00\",\"quantity\":\"1000\"}]', 'fator'),
(86, 33, 1, '[{\"name\":\"حلو \",\"price\":\"2.00\",\"quantity\":\"1000\"}]', 'fator'),
(87, 33, 4, '[{\"name\":\"بطاطس\",\"price\":\"5.00\",\"quantity\":\"1000\"}]', 'fator'),
(92, 36, 4, '[{\"name\":\"بطاطس\",\"price\":\"5.00\",\"quantity\":\"1000\"}]', 'fator');

-- --------------------------------------------------------

--
-- بنية الجدول `prep_items`
--

CREATE TABLE `prep_items` (
  `id` int(11) NOT NULL,
  `day` date NOT NULL,
  `label` varchar(255) NOT NULL,
  `qty` int(11) NOT NULL DEFAULT 1,
  `grams` float NOT NULL DEFAULT 0,
  `status` enum('pending','in_progress','done') NOT NULL DEFAULT 'pending',
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;

-- --------------------------------------------------------

--
-- بنية الجدول `products`
--

CREATE TABLE `products` (
  `id` int(11) NOT NULL,
  `category_id` int(11) NOT NULL,
  `name` varchar(200) NOT NULL,
  `description` text DEFAULT NULL,
  `barcode` varchar(50) DEFAULT NULL,
  `price` decimal(10,2) NOT NULL,
  `offer_price` decimal(10,2) DEFAULT NULL,
  `offer_end_date` datetime DEFAULT NULL,
  `weight` decimal(10,2) NOT NULL,
  `weight_unit` enum('gram','kg','ml','liter','piece') NOT NULL DEFAULT 'gram',
  `stock_qty` int(11) DEFAULT 100,
  `is_active` tinyint(1) DEFAULT 1,
  `image_url` varchar(255) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `calories` int(11) DEFAULT 0 COMMENT 'السعرات الحرارية',
  `protein` decimal(5,2) DEFAULT 0.00 COMMENT 'البروتين (جم)',
  `carbs` decimal(5,2) DEFAULT 0.00 COMMENT 'الكارب (جم)',
  `fats` decimal(5,2) DEFAULT 0.00 COMMENT 'الدهون (جم)',
  `show_nutrition` tinyint(1) NOT NULL DEFAULT 1 COMMENT '1=إظهار، 0=إخفاء',
  `fat` varchar(50) DEFAULT NULL,
  `image` varchar(255) DEFAULT NULL,
  `unit_type` varchar(20) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- إرجاع أو استيراد بيانات الجدول `products`
--

INSERT INTO `products` (`id`, `category_id`, `name`, `description`, `barcode`, `price`, `offer_price`, `offer_end_date`, `weight`, `weight_unit`, `stock_qty`, `is_active`, `image_url`, `created_at`, `calories`, `protein`, `carbs`, `fats`, `show_nutrition`, `fat`, `image`, `unit_type`) VALUES
(1, 2, 'دجاج بالسمنة', 'دجاج ورز', '369', 22.00, NULL, NULL, 150.00, 'gram', 100, 1, 'uploads/products/1763925334_69235d5663720.avif', '2025-11-23 16:41:21', 3, 78.00, 85.00, 99.00, 1, '0', 'meal_694d54b748b1f.png', NULL),
(4, 2, 'سلطه', 'دجاج + ليمون+رز ابض', '', 22.00, NULL, NULL, 200.00, 'gram', 10, 1, 'uploads/products/1763916250_692339da08136.jpg', '2025-11-23 19:15:42', 100, 250.00, 369.00, 0.00, 1, '0', 'prod_69371876c33dc_1765218422.png', NULL),
(8, 4, 'Ahmed Suleiman (نسخة)', 'ثصب', '', 20.00, NULL, NULL, 150.00, 'gram', 100, 1, NULL, '2025-12-08 19:31:34', 36, 1.00, 1.00, 0.00, 1, '1', 'prod_693dab91cd85e_1765649297.png', NULL),
(9, 3, 'دجاج مشوي', '', '2365', 20.00, NULL, NULL, 200.00, 'gram', 100, 1, NULL, '2025-12-14 20:00:03', 6, 0.00, 0.00, 0.00, 1, '0', 'meal_694d8ca744212.png', NULL),
(11, 4, 'Ahmed Suleiman (نسخة) (نسخة)', 'ثصب', '', 20.00, NULL, NULL, 150.00, 'gram', -1, 1, NULL, '2025-12-20 18:45:42', 70, 1.00, 1.00, 0.00, 1, '1', 'prod_693dab91cd85e_1765649297.png', NULL),
(12, 4, 'كاربي -حي الشفا (نسخة)', '221', '36', 32.00, NULL, NULL, 150.00, 'gram', 100, 1, NULL, '2025-12-20 18:45:42', 1, 1.00, 1.00, 0.00, 1, '0', 'meal_694d8c9cda22c.jpg', NULL),
(13, 4, 'سلطه (نسخة)', 'دجاج + ليمون+رز ابض', '', 22.00, NULL, NULL, 150.00, 'gram', -1, 1, NULL, '2025-12-20 18:45:42', 12, 250.00, 369.00, 0.00, 1, '0', 'prod_69371876c33dc_1765218422.png', NULL),
(14, 1, 'سمك طبيخ', '', '', 22.00, NULL, NULL, 150.00, 'gram', 100, 1, NULL, '2025-12-22 15:29:30', 7, 0.00, 0.00, 0.00, 1, NULL, 'meal_694963da7b4a0.jpg', NULL);

-- --------------------------------------------------------

--
-- بنية الجدول `product_categories`
--

CREATE TABLE `product_categories` (
  `product_id` int(11) NOT NULL,
  `category_id` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- إرجاع أو استيراد بيانات الجدول `product_categories`
--

INSERT INTO `product_categories` (`product_id`, `category_id`) VALUES
(1, 1),
(4, 1);

-- --------------------------------------------------------

--
-- بنية الجدول `product_options`
--

CREATE TABLE `product_options` (
  `id` int(11) NOT NULL,
  `product_id` int(11) NOT NULL,
  `name` varchar(255) NOT NULL,
  `quantity` varchar(50) DEFAULT NULL,
  `sku` varchar(50) DEFAULT NULL,
  `price` decimal(10,2) DEFAULT 0.00,
  `custom_fields` text DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `global_option_id` int(11) DEFAULT NULL,
  `price_override` decimal(10,2) DEFAULT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `sort_order` int(11) NOT NULL DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;

--
-- إرجاع أو استيراد بيانات الجدول `product_options`
--

INSERT INTO `product_options` (`id`, `product_id`, `name`, `quantity`, `sku`, `price`, `custom_fields`, `created_at`, `global_option_id`, `price_override`, `is_active`, `sort_order`) VALUES
(143, 4, '', '1', NULL, NULL, NULL, '2025-12-25 15:13:45', 7, NULL, 1, 0),
(144, 4, '', '1000', NULL, 5.00, NULL, '2025-12-25 15:13:45', 5, NULL, 1, 0),
(145, 4, '', '1', NULL, NULL, NULL, '2025-12-25 15:13:45', 6, NULL, 1, 0),
(200, 11, '', '1', NULL, 2.00, NULL, '2025-12-30 22:14:54', 6, 2.00, 1, 0),
(202, 1, '', '1', NULL, 3.00, NULL, '2025-12-30 22:31:06', 6, 3.00, 1, 0),
(203, 8, '', '1', NULL, NULL, NULL, '2025-12-30 22:33:19', 6, NULL, 1, 0),
(204, 9, '', '1', NULL, NULL, NULL, '2025-12-30 22:33:48', 6, NULL, 1, 0),
(206, 12, '', '1', NULL, 5.00, NULL, '2025-12-30 22:34:12', 6, 5.00, 1, 0),
(208, 13, '', '1', NULL, 5.00, NULL, '2025-12-30 22:34:41', 6, 5.00, 1, 0),
(209, 14, '', '1', NULL, NULL, NULL, '2025-12-30 22:35:14', 6, NULL, 1, 0);

-- --------------------------------------------------------

--
-- بنية الجدول `product_sizes`
--

CREATE TABLE `product_sizes` (
  `id` int(11) NOT NULL,
  `product_id` int(11) NOT NULL,
  `size_name` varchar(50) DEFAULT NULL COMMENT 'مثال: صغير، وسط، أو يترك فارغاً',
  `weight` decimal(10,2) NOT NULL DEFAULT 0.00 COMMENT 'الوزن (150، 200..)',
  `unit` enum('gram','kg','ml','liter','piece') NOT NULL DEFAULT 'gram',
  `price` decimal(10,2) NOT NULL DEFAULT 0.00 COMMENT 'السعر لهذا الوزن',
  `calories` int(11) DEFAULT 0,
  `protein` decimal(5,2) DEFAULT 0.00,
  `carbs` decimal(5,2) DEFAULT 0.00,
  `fats` decimal(5,2) DEFAULT 0.00,
  `is_active` tinyint(1) NOT NULL DEFAULT 1
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- إرجاع أو استيراد بيانات الجدول `product_sizes`
--

INSERT INTO `product_sizes` (`id`, `product_id`, `size_name`, `weight`, `unit`, `price`, `calories`, `protein`, `carbs`, `fats`, `is_active`) VALUES
(55, 4, '150', 200.00, 'gram', 22.00, 100, 250.00, 369.00, 0.00, 1),
(56, 4, '200', 200.00, 'gram', 30.00, 0, 0.00, 0.00, 0.00, 1),
(94, 11, '150', 150.00, 'gram', 20.00, 70, 1.00, 1.00, 10.00, 1),
(95, 11, '200', 200.00, 'gram', 30.00, 80, 150.00, 30.00, 7.00, 1),
(98, 1, '150', 150.00, 'gram', 22.00, 3, 5.00, 6.00, 9.00, 1),
(99, 1, '200', 200.00, 'gram', 30.00, 0, 0.00, 0.00, 0.00, 1),
(100, 8, '150', 150.00, 'gram', 20.00, 36, 1.00, 1.00, 3.00, 1),
(101, 9, '150', 200.00, 'gram', 20.00, 6, 8.00, 9.00, 6.00, 1),
(102, 9, '200', 200.00, 'gram', 30.00, 0, 0.00, 0.00, 0.00, 1),
(105, 12, '150', 150.00, 'gram', 32.00, 1, 1.00, 1.00, 6.00, 1),
(106, 12, '200', 200.00, 'gram', 30.00, 0, 0.00, 0.00, 0.00, 1),
(109, 13, '150', 150.00, 'gram', 22.00, 12, 7.00, 9.00, 9.00, 1),
(110, 13, '200', 200.00, 'gram', 30.00, 0, 0.00, 0.00, 0.00, 1),
(111, 14, '150', 150.00, 'gram', 22.00, 7, 6.00, 3.00, 21.00, 1),
(112, 14, '200', 200.00, 'gram', 30.00, 0, 0.00, 0.00, 0.00, 1),
(113, 14, '60', 60.00, 'gram', 10.00, 0, 0.00, 0.00, 0.00, 1);

-- --------------------------------------------------------

--
-- بنية الجدول `settings`
--

CREATE TABLE `settings` (
  `setting_key` varchar(50) NOT NULL,
  `setting_value` text DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;

--
-- إرجاع أو استيراد بيانات الجدول `settings`
--

INSERT INTO `settings` (`setting_key`, `setting_value`) VALUES
('bank_transfer_enabled', '0'),
('online_provider', 'Tabby'),
('online_public_key', '54896220'),
('online_test_mode', '1');

-- --------------------------------------------------------

--
-- بنية الجدول `subscription_adjustments`
--

CREATE TABLE `subscription_adjustments` (
  `id` int(11) NOT NULL,
  `client_id` int(11) NOT NULL,
  `admin_id` int(11) DEFAULT NULL,
  `action` varchar(40) NOT NULL,
  `before_value` text DEFAULT NULL,
  `after_value` text DEFAULT NULL,
  `reason` varchar(255) DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;

-- --------------------------------------------------------

--
-- بنية الجدول `subscription_pauses`
--

CREATE TABLE `subscription_pauses` (
  `id` int(11) NOT NULL,
  `client_id` int(11) NOT NULL,
  `start_date` date NOT NULL,
  `end_date` date NOT NULL,
  `reason` varchar(255) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- بنية الجدول `subscription_transactions`
--

CREATE TABLE `subscription_transactions` (
  `id` int(11) NOT NULL,
  `client_id` int(11) NOT NULL,
  `package_id` int(11) NOT NULL,
  `transaction_type` varchar(40) NOT NULL,
  `amount` decimal(10,2) NOT NULL DEFAULT 0.00,
  `payment_method` varchar(30) NOT NULL,
  `status` varchar(20) NOT NULL DEFAULT 'pending',
  `gateway_code` varchar(50) DEFAULT NULL,
  `env` varchar(10) DEFAULT NULL,
  `reference_id` varchar(120) DEFAULT NULL,
  `notes` text DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;

-- --------------------------------------------------------

--
-- بنية الجدول `system_settings`
--

CREATE TABLE `system_settings` (
  `setting_key` varchar(50) NOT NULL,
  `setting_value` text DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- إرجاع أو استيراد بيانات الجدول `system_settings`
--

INSERT INTO `system_settings` (`setting_key`, `setting_value`) VALUES
('account_name', 'sniper games'),
('active_weekdays', ''),
('admin_dark_mode', '0'),
('app_base_url', ''),
('bank_name', 'الراجحي'),
('bank_transfer_enabled', '1'),
('daily_cutoff_time', '12:00'),
('dashboard_ad_img', 'dashboard_ad_img_1766864537.png'),
('dashboard_ad_text', 'استمتع بوجباتك الصحية يومياً!'),
('iban', '15112+6512+62+62+63'),
('marketing_notif_img', 'marketing_notif_img_1766864651.png'),
('marketing_notif_msg', 'استمتع بوجباتك الصحية يومياً!'),
('menu_enabled', '1'),
('notif_active', '1'),
('payment_env', 'test'),
('payment_webhook_ip_allowlist', ''),
('payment_webhook_token', '52176bf258333b59abaafc2f2eda75ad26a233e96f71dbae'),
('splash_screen_img', 'splash_screen_img_1766864470.png'),
('stc_pay_number', ''),
('subscription_pending_expire_minutes', '60'),
('whatsapp_number', '966500000000');

-- --------------------------------------------------------

--
-- بنية الجدول `users`
--

CREATE TABLE `users` (
  `id` int(11) NOT NULL,
  `name` varchar(100) NOT NULL,
  `email` varchar(100) NOT NULL,
  `password_hash` varchar(255) NOT NULL,
  `role` enum('admin','client','chef','driver','preparer') NOT NULL,
  `created_at` timestamp NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- إرجاع أو استيراد بيانات الجدول `users`
--

INSERT INTO `users` (`id`, `name`, `email`, `password_hash`, `role`, `created_at`) VALUES
(1, 'سيف ستور', 'support@sniper-games.com.sa', '$2y$10$Kd4uMwjGa.qTdCC6KLcQlOjJC0G/AKeWDjI2DQ94afa1A4byw6fBO', 'admin', '2025-11-12 01:18:18'),
(2, 'Ahmed Suleiman', 'seaf4411@gmail.com', '$2y$10$RLvHukfSiiMewUz6qrpFOuhsteK3JeU84zVjer4ripfF5bE2RACl.', 'client', '2025-11-12 01:35:43'),
(16, 'Ahmed Suleiman', 'pport@sniper-games.com.sa', '$2y$10$JSPrjAAXUswaSiNrgYpZrutbd/qu4iQc1qujtCQnyO7nATi3uZTK6', 'client', '2025-11-12 18:51:52'),
(17, 'مصطفي', 'f4411@gmail.com', '$2y$10$Ix/Y/ExziTB/hNRidS6JFu1H2m4HpsDM0k7BXIVUDSckXRXgVShoK', 'chef', '2025-11-13 14:23:05'),
(18, 'عبد الله شبيب', 'port@sniper-games.com.sa', '$2y$10$Iem4yBV7UTkQQPqturUHx.z/NHEXOp2b0Hrgxh6Vn7UetmRpeeIy.', 'driver', '2025-11-13 14:23:33'),
(19, 'snipergames games', '4411@gmail.com', '$2y$10$OcfAjKQCqkXsmkzCYML/AeKDZnztvKRiJ6ELUea81a.hg1lkDkEd2', 'client', '2025-11-13 17:31:30'),
(20, 'games', 'ss002200@gmail.com', '$2y$10$wElcZ9AIsEmY8FVAyVTBUesiJV1fVNKqkaoj9dDqEJIR/6Mt6wTJS', 'preparer', '2025-11-15 22:35:33'),
(21, 'Ahmed', 'ort@sniper-games.com.sa', '$2y$10$HMA./TlVmUU990qq6Om6ieSMCliRv8F9jrA39ohJoCHMEwz/yPY9u', 'preparer', '2025-11-15 23:24:02'),
(24, 'Ahmed', 'upport@sniper-games.com.sa', '$2y$10$hOkLVlwP9nUqbe33ckM.p.f5MZaHFTe6Wf7kylgWPd6CPH1fq7D0y', 'preparer', '2025-11-15 23:28:34'),
(25, 'احمد', 't@sniper-games.com.sa', '$2y$10$RMvi8M3C6VaBDg4OR702A.On8Qn7ZQwXKPAu803mXm8ecbKj7PPG6', 'client', '2025-12-13 18:26:27'),
(26, 'gaimes', 'ort@sniper.com.sa', '$2y$10$TPvjkFQ42gMo3SiVI5yDyetIjhPV07BwcIGpgsm/qbc0MsT63pKOa', 'client', '2025-12-13 18:30:00');

-- --------------------------------------------------------

--
-- بنية الجدول `user_notification_state`
--

CREATE TABLE `user_notification_state` (
  `user_id` int(11) NOT NULL,
  `last_seen_id` int(11) NOT NULL DEFAULT 0,
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;

--
-- Indexes for dumped tables
--

--
-- فهارس للجدول `announcements`
--
ALTER TABLE `announcements`
  ADD PRIMARY KEY (`id`);

--
-- فهارس للجدول `branches`
--
ALTER TABLE `branches`
  ADD PRIMARY KEY (`id`);

--
-- فهارس للجدول `categories`
--
ALTER TABLE `categories`
  ADD PRIMARY KEY (`id`);

--
-- فهارس للجدول `client_category_limits`
--
ALTER TABLE `client_category_limits`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_client_cat` (`user_id`,`category_id`),
  ADD KEY `idx_user` (`user_id`),
  ADD KEY `idx_cat` (`category_id`);

--
-- فهارس للجدول `client_category_usage`
--
ALTER TABLE `client_category_usage`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `sub_cat_unique` (`subscription_id`,`category_id`);

--
-- فهارس للجدول `client_details`
--
ALTER TABLE `client_details`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `user_id` (`user_id`),
  ADD KEY `package_id` (`package_id`);

--
-- فهارس للجدول `client_meal_category_limits`
--
ALTER TABLE `client_meal_category_limits`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_client_mealcat` (`user_id`,`category_id`),
  ADD KEY `idx_user` (`user_id`),
  ADD KEY `idx_cat` (`category_id`);

--
-- فهارس للجدول `client_option_category_limits`
--
ALTER TABLE `client_option_category_limits`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uniq_user_cat` (`user_id`,`option_category_id`),
  ADD KEY `idx_user` (`user_id`),
  ADD KEY `idx_cat` (`option_category_id`);

--
-- فهارس للجدول `client_option_category_visibility`
--
ALTER TABLE `client_option_category_visibility`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_client_optcat_vis` (`user_id`,`option_category_id`),
  ADD KEY `idx_user` (`user_id`),
  ADD KEY `idx_optcat` (`option_category_id`);

--
-- فهارس للجدول `client_pauses`
--
ALTER TABLE `client_pauses`
  ADD PRIMARY KEY (`id`);

--
-- فهارس للجدول `daily_selections`
--
ALTER TABLE `daily_selections`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `unique_selection` (`client_id`,`delivery_date`,`meal_id`),
  ADD UNIQUE KEY `uniq_client_day_meal` (`client_id`,`delivery_date`,`meal_id`),
  ADD KEY `idx_daily_client_date` (`client_id`,`delivery_date`),
  ADD KEY `idx_daily_client_cat` (`client_id`,`category_id`);

--
-- فهارس للجدول `delivery_log`
--
ALTER TABLE `delivery_log`
  ADD PRIMARY KEY (`id`),
  ADD KEY `client_id` (`client_id`),
  ADD KEY `meal_id` (`meal_id`),
  ADD KEY `delivery_date` (`delivery_date`);

--
-- فهارس للجدول `global_options`
--
ALTER TABLE `global_options`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_global_options_category` (`category_id`);

--
-- فهارس للجدول `individual_orders`
--
ALTER TABLE `individual_orders`
  ADD PRIMARY KEY (`id`),
  ADD KEY `driver_id` (`driver_id`),
  ADD KEY `fk_order_branch` (`branch_id`);

--
-- فهارس للجدول `individual_order_items`
--
ALTER TABLE `individual_order_items`
  ADD PRIMARY KEY (`id`),
  ADD KEY `order_id` (`order_id`);

--
-- فهارس للجدول `marketing_campaigns`
--
ALTER TABLE `marketing_campaigns`
  ADD PRIMARY KEY (`id`);

--
-- فهارس للجدول `meals`
--
ALTER TABLE `meals`
  ADD PRIMARY KEY (`id`);

--
-- فهارس للجدول `meal_addons`
--
ALTER TABLE `meal_addons`
  ADD PRIMARY KEY (`id`),
  ADD KEY `product_id` (`product_id`);

--
-- فهارس للجدول `notifications`
--
ALTER TABLE `notifications`
  ADD PRIMARY KEY (`id`),
  ADD KEY `client_id` (`client_id`),
  ADD KEY `idx_notif_client_id` (`client_id`,`id`);

--
-- فهارس للجدول `option_categories`
--
ALTER TABLE `option_categories`
  ADD PRIMARY KEY (`id`);

--
-- فهارس للجدول `orders`
--
ALTER TABLE `orders`
  ADD PRIMARY KEY (`id`);

--
-- فهارس للجدول `order_items`
--
ALTER TABLE `order_items`
  ADD PRIMARY KEY (`id`),
  ADD KEY `order_id` (`order_id`),
  ADD KEY `product_id` (`product_id`);

--
-- فهارس للجدول `packages`
--
ALTER TABLE `packages`
  ADD PRIMARY KEY (`id`);

--
-- فهارس للجدول `package_category_limits`
--
ALTER TABLE `package_category_limits`
  ADD PRIMARY KEY (`id`),
  ADD KEY `package_id` (`package_id`),
  ADD KEY `category_id` (`category_id`);

--
-- فهارس للجدول `package_option_category_limits`
--
ALTER TABLE `package_option_category_limits`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_pkg_optcat` (`package_id`,`option_category_id`),
  ADD KEY `package_id` (`package_id`),
  ADD KEY `option_category_id` (`option_category_id`);

--
-- فهارس للجدول `payment_events`
--
ALTER TABLE `payment_events`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_txn` (`txn_id`),
  ADD KEY `idx_gateway` (`gateway_code`,`env`);

--
-- فهارس للجدول `payment_fulfillments`
--
ALTER TABLE `payment_fulfillments`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `txn_id` (`txn_id`);

--
-- فهارس للجدول `payment_gateways`
--
ALTER TABLE `payment_gateways`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `code` (`code`);

--
-- فهارس للجدول `payment_gateway_settings`
--
ALTER TABLE `payment_gateway_settings`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_gateway_env_key` (`gateway_code`,`env`,`setting_key`);

--
-- فهارس للجدول `payment_methods`
--
ALTER TABLE `payment_methods`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `code` (`code`);

--
-- فهارس للجدول `payment_transactions`
--
ALTER TABLE `payment_transactions`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_order` (`order_type`,`order_id`),
  ADD KEY `idx_user` (`user_id`),
  ADD KEY `idx_status` (`status`),
  ADD KEY `idx_provider_ref` (`provider_ref`);

--
-- فهارس للجدول `plan_days`
--
ALTER TABLE `plan_days`
  ADD PRIMARY KEY (`id`),
  ADD KEY `client_id` (`client_id`);

--
-- فهارس للجدول `plan_day_items`
--
ALTER TABLE `plan_day_items`
  ADD PRIMARY KEY (`id`),
  ADD KEY `plan_day_id` (`plan_day_id`),
  ADD KEY `meal_id` (`meal_id`);

--
-- فهارس للجدول `prep_items`
--
ALTER TABLE `prep_items`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_day_status` (`day`,`status`);

--
-- فهارس للجدول `products`
--
ALTER TABLE `products`
  ADD PRIMARY KEY (`id`),
  ADD KEY `category_id` (`category_id`);

--
-- فهارس للجدول `product_categories`
--
ALTER TABLE `product_categories`
  ADD PRIMARY KEY (`product_id`,`category_id`),
  ADD KEY `fk_pc_cat` (`category_id`);

--
-- فهارس للجدول `product_options`
--
ALTER TABLE `product_options`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_product_options_product` (`product_id`),
  ADD KEY `idx_product_options_global` (`global_option_id`);

--
-- فهارس للجدول `product_sizes`
--
ALTER TABLE `product_sizes`
  ADD PRIMARY KEY (`id`),
  ADD KEY `fk_size_product` (`product_id`);

--
-- فهارس للجدول `settings`
--
ALTER TABLE `settings`
  ADD PRIMARY KEY (`setting_key`);

--
-- فهارس للجدول `subscription_adjustments`
--
ALTER TABLE `subscription_adjustments`
  ADD PRIMARY KEY (`id`);

--
-- فهارس للجدول `subscription_pauses`
--
ALTER TABLE `subscription_pauses`
  ADD PRIMARY KEY (`id`),
  ADD KEY `client_id` (`client_id`);

--
-- فهارس للجدول `subscription_transactions`
--
ALTER TABLE `subscription_transactions`
  ADD PRIMARY KEY (`id`);

--
-- فهارس للجدول `system_settings`
--
ALTER TABLE `system_settings`
  ADD PRIMARY KEY (`setting_key`);

--
-- فهارس للجدول `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `email` (`email`);

--
-- فهارس للجدول `user_notification_state`
--
ALTER TABLE `user_notification_state`
  ADD PRIMARY KEY (`user_id`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `announcements`
--
ALTER TABLE `announcements`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT for table `branches`
--
ALTER TABLE `branches`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `categories`
--
ALTER TABLE `categories`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT for table `client_category_limits`
--
ALTER TABLE `client_category_limits`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=10;

--
-- AUTO_INCREMENT for table `client_category_usage`
--
ALTER TABLE `client_category_usage`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `client_details`
--
ALTER TABLE `client_details`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=37;

--
-- AUTO_INCREMENT for table `client_meal_category_limits`
--
ALTER TABLE `client_meal_category_limits`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `client_option_category_limits`
--
ALTER TABLE `client_option_category_limits`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=11;

--
-- AUTO_INCREMENT for table `client_option_category_visibility`
--
ALTER TABLE `client_option_category_visibility`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=11;

--
-- AUTO_INCREMENT for table `client_pauses`
--
ALTER TABLE `client_pauses`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7;

--
-- AUTO_INCREMENT for table `daily_selections`
--
ALTER TABLE `daily_selections`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=135;

--
-- AUTO_INCREMENT for table `delivery_log`
--
ALTER TABLE `delivery_log`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=89;

--
-- AUTO_INCREMENT for table `global_options`
--
ALTER TABLE `global_options`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=10;

--
-- AUTO_INCREMENT for table `individual_orders`
--
ALTER TABLE `individual_orders`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=28;

--
-- AUTO_INCREMENT for table `individual_order_items`
--
ALTER TABLE `individual_order_items`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=16;

--
-- AUTO_INCREMENT for table `marketing_campaigns`
--
ALTER TABLE `marketing_campaigns`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT for table `meals`
--
ALTER TABLE `meals`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `meal_addons`
--
ALTER TABLE `meal_addons`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `notifications`
--
ALTER TABLE `notifications`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT for table `option_categories`
--
ALTER TABLE `option_categories`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `orders`
--
ALTER TABLE `orders`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=9;

--
-- AUTO_INCREMENT for table `order_items`
--
ALTER TABLE `order_items`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT for table `packages`
--
ALTER TABLE `packages`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=25;

--
-- AUTO_INCREMENT for table `package_category_limits`
--
ALTER TABLE `package_category_limits`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=19;

--
-- AUTO_INCREMENT for table `package_option_category_limits`
--
ALTER TABLE `package_option_category_limits`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `payment_events`
--
ALTER TABLE `payment_events`
  MODIFY `id` bigint(20) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `payment_fulfillments`
--
ALTER TABLE `payment_fulfillments`
  MODIFY `id` bigint(20) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `payment_gateways`
--
ALTER TABLE `payment_gateways`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT for table `payment_gateway_settings`
--
ALTER TABLE `payment_gateway_settings`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `payment_methods`
--
ALTER TABLE `payment_methods`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT for table `payment_transactions`
--
ALTER TABLE `payment_transactions`
  MODIFY `id` bigint(20) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `plan_days`
--
ALTER TABLE `plan_days`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=38;

--
-- AUTO_INCREMENT for table `plan_day_items`
--
ALTER TABLE `plan_day_items`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=95;

--
-- AUTO_INCREMENT for table `prep_items`
--
ALTER TABLE `prep_items`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `products`
--
ALTER TABLE `products`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=15;

--
-- AUTO_INCREMENT for table `product_options`
--
ALTER TABLE `product_options`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=210;

--
-- AUTO_INCREMENT for table `product_sizes`
--
ALTER TABLE `product_sizes`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=114;

--
-- AUTO_INCREMENT for table `subscription_adjustments`
--
ALTER TABLE `subscription_adjustments`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `subscription_pauses`
--
ALTER TABLE `subscription_pauses`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `subscription_transactions`
--
ALTER TABLE `subscription_transactions`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `users`
--
ALTER TABLE `users`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=27;

--
-- القيود المفروضة على الجداول الملقاة
--

--
-- قيود الجداول `client_details`
--
ALTER TABLE `client_details`
  ADD CONSTRAINT `client_details_ibfk_1` FOREIGN KEY (`package_id`) REFERENCES `packages` (`id`) ON DELETE SET NULL,
  ADD CONSTRAINT `fk_details_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- قيود الجداول `delivery_log`
--
ALTER TABLE `delivery_log`
  ADD CONSTRAINT `fk_log_client` FOREIGN KEY (`client_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- قيود الجداول `individual_orders`
--
ALTER TABLE `individual_orders`
  ADD CONSTRAINT `fk_order_branch` FOREIGN KEY (`branch_id`) REFERENCES `branches` (`id`) ON DELETE SET NULL;

--
-- قيود الجداول `meal_addons`
--
ALTER TABLE `meal_addons`
  ADD CONSTRAINT `meal_addons_ibfk_1` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE;

--
-- قيود الجداول `notifications`
--
ALTER TABLE `notifications`
  ADD CONSTRAINT `fk_notif_client` FOREIGN KEY (`client_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- قيود الجداول `order_items`
--
ALTER TABLE `order_items`
  ADD CONSTRAINT `order_items_ibfk_1` FOREIGN KEY (`order_id`) REFERENCES `orders` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `order_items_ibfk_2` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`);

--
-- قيود الجداول `payment_gateway_settings`
--
ALTER TABLE `payment_gateway_settings`
  ADD CONSTRAINT `fk_gateway_code` FOREIGN KEY (`gateway_code`) REFERENCES `payment_gateways` (`code`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- قيود الجداول `plan_days`
--
ALTER TABLE `plan_days`
  ADD CONSTRAINT `plan_days_ibfk_1` FOREIGN KEY (`client_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- قيود الجداول `plan_day_items`
--
ALTER TABLE `plan_day_items`
  ADD CONSTRAINT `plan_day_items_ibfk_1` FOREIGN KEY (`plan_day_id`) REFERENCES `plan_days` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `plan_day_items_ibfk_2` FOREIGN KEY (`meal_id`) REFERENCES `products` (`id`) ON DELETE CASCADE;

--
-- قيود الجداول `products`
--
ALTER TABLE `products`
  ADD CONSTRAINT `fk_prod_cat` FOREIGN KEY (`category_id`) REFERENCES `categories` (`id`) ON DELETE CASCADE;

--
-- قيود الجداول `product_categories`
--
ALTER TABLE `product_categories`
  ADD CONSTRAINT `fk_pc_cat` FOREIGN KEY (`category_id`) REFERENCES `categories` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `fk_pc_prod` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE;

--
-- قيود الجداول `product_options`
--
ALTER TABLE `product_options`
  ADD CONSTRAINT `product_options_ibfk_1` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE;

--
-- قيود الجداول `product_sizes`
--
ALTER TABLE `product_sizes`
  ADD CONSTRAINT `fk_size_product` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE;

--
-- قيود الجداول `subscription_pauses`
--
ALTER TABLE `subscription_pauses`
  ADD CONSTRAINT `fk_pause_client` FOREIGN KEY (`client_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
