-- ============================================================
-- Database Schema for JoinMeBig Application
-- CodeIgniter 3.x Application
-- Generated: 2024-12-09
-- ============================================================

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
SET AUTOCOMMIT = 0;
START TRANSACTION;
SET time_zone = "+00:00";

-- ============================================================
-- Core Tables
-- ============================================================

-- Table: register (User Management)
CREATE TABLE `register` (
  `id` int(11) UNSIGNED NOT NULL AUTO_INCREMENT,
  `user_id` varchar(255) DEFAULT NULL,
  `name` varchar(255) NOT NULL,
  `email_id` varchar(255) NOT NULL,
  `mobile_no` varchar(50) DEFAULT NULL,
  `password` varchar(255) NOT NULL,
  `image` varchar(255) DEFAULT NULL,
  `role_id` int(11) DEFAULT 2 COMMENT '1=Admin, 2=User',
  `status` tinyint(1) DEFAULT 1 COMMENT '0=Inactive, 1=Active',
  `verified_email` tinyint(1) DEFAULT 0,
  `verified_mobile` tinyint(1) DEFAULT 0,
  `token_code` varchar(255) DEFAULT NULL,
  `time_zone` varchar(100) DEFAULT NULL,
  `purchase_id` int(11) UNSIGNED DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `email_id` (`email_id`),
  KEY `idx_token_code` (`token_code`),
  KEY `idx_status` (`status`),
  KEY `idx_purchase_id` (`purchase_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Table: admin (Admin Users - Legacy)
CREATE TABLE `admin` (
  `id` int(11) UNSIGNED NOT NULL AUTO_INCREMENT,
  `email_id` varchar(255) NOT NULL,
  `password` varchar(255) NOT NULL,
  `name` varchar(255) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Table: subscription (Subscription Plans)
CREATE TABLE `subscription` (
  `id` int(11) UNSIGNED NOT NULL AUTO_INCREMENT,
  `name` varchar(255) NOT NULL,
  `details` text DEFAULT NULL,
  `price` decimal(10,2) NOT NULL DEFAULT 0.00,
  `amount` decimal(10,2) NOT NULL DEFAULT 0.00,
  `valid_for` int(11) NOT NULL DEFAULT 30 COMMENT 'Duration in days',
  `max_meeting` int(11) DEFAULT NULL COMMENT 'Maximum meetings allowed',
  `max_participants` int(11) DEFAULT NULL COMMENT 'Maximum participants per meeting',
  `is_active` tinyint(1) DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Table: purchase (Payment Transactions)
CREATE TABLE `purchase` (
  `id` int(11) UNSIGNED NOT NULL AUTO_INCREMENT,
  `purchase` varchar(255) DEFAULT NULL,
  `purchase_id` varchar(255) DEFAULT NULL,
  `user_id` int(11) UNSIGNED DEFAULT NULL,
  `register_id` int(11) UNSIGNED DEFAULT NULL,
  `sub_id` int(11) UNSIGNED NOT NULL,
  `subscription_id` int(11) UNSIGNED DEFAULT NULL,
  `amount` decimal(10,2) NOT NULL DEFAULT 0.00,
  `payment_status` tinyint(1) DEFAULT 0 COMMENT '0=Pending, 1=Completed, 2=Failed',
  `payment_date` date DEFAULT NULL,
  `expiry_date` date DEFAULT NULL,
  `txn_id` varchar(255) DEFAULT NULL,
  `tx_id` varchar(255) DEFAULT NULL,
  `pay_by` varchar(50) DEFAULT NULL COMMENT 'stripe, paypal',
  `is_active` tinyint(1) DEFAULT 0,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_user_id` (`user_id`),
  KEY `idx_register_id` (`register_id`),
  KEY `idx_sub_id` (`sub_id`),
  KEY `idx_payment_status` (`payment_status`),
  KEY `idx_is_active` (`is_active`),
  KEY `idx_expiry_date` (`expiry_date`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- Content Management Tables
-- ============================================================

-- Table: category (Main Categories)
CREATE TABLE `category` (
  `id` int(11) UNSIGNED NOT NULL AUTO_INCREMENT,
  `name` varchar(255) NOT NULL,
  `image` varchar(255) DEFAULT NULL,
  `status` tinyint(1) DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Table: sub_category (Sub Categories)
CREATE TABLE `sub_category` (
  `id` int(11) UNSIGNED NOT NULL AUTO_INCREMENT,
  `category_id` int(11) UNSIGNED NOT NULL,
  `name` varchar(255) NOT NULL,
  `status` tinyint(1) DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_category_id` (`category_id`),
  KEY `idx_status` (`status`),
  CONSTRAINT `fk_sub_category_category` FOREIGN KEY (`category_id`) REFERENCES `category` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Table: video (Video Content)
CREATE TABLE `video` (
  `id` int(11) UNSIGNED NOT NULL AUTO_INCREMENT,
  `video_id` varchar(255) DEFAULT NULL,
  `title` varchar(255) NOT NULL,
  `details` text DEFAULT NULL,
  `category_id` int(11) UNSIGNED DEFAULT NULL,
  `sub_category_id` int(11) UNSIGNED DEFAULT NULL,
  `video` varchar(255) NOT NULL,
  `image` varchar(255) DEFAULT NULL COMMENT 'Thumbnail',
  `status` tinyint(1) DEFAULT 1,
  `created_by` int(11) UNSIGNED DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_category_id` (`category_id`),
  KEY `idx_sub_category_id` (`sub_category_id`),
  KEY `idx_created_by` (`created_by`),
  KEY `idx_status` (`status`),
  CONSTRAINT `fk_video_category` FOREIGN KEY (`category_id`) REFERENCES `category` (`id`) ON DELETE SET NULL,
  CONSTRAINT `fk_video_sub_category` FOREIGN KEY (`sub_category_id`) REFERENCES `sub_category` (`id`) ON DELETE SET NULL,
  CONSTRAINT `fk_video_creator` FOREIGN KEY (`created_by`) REFERENCES `register` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Table: news (News Articles)
CREATE TABLE `news` (
  `id` int(11) UNSIGNED NOT NULL AUTO_INCREMENT,
  `news_id` varchar(255) DEFAULT NULL,
  `title` varchar(255) NOT NULL,
  `details` text DEFAULT NULL,
  `category_id` int(11) UNSIGNED DEFAULT NULL,
  `sub_category_id` int(11) UNSIGNED DEFAULT NULL,
  `image` varchar(255) DEFAULT NULL,
  `status` tinyint(1) DEFAULT 1,
  `created_by` int(11) UNSIGNED DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_category_id` (`category_id`),
  KEY `idx_sub_category_id` (`sub_category_id`),
  KEY `idx_created_by` (`created_by`),
  KEY `idx_status` (`status`),
  CONSTRAINT `fk_news_category` FOREIGN KEY (`category_id`) REFERENCES `category` (`id`) ON DELETE SET NULL,
  CONSTRAINT `fk_news_sub_category` FOREIGN KEY (`sub_category_id`) REFERENCES `sub_category` (`id`) ON DELETE SET NULL,
  CONSTRAINT `fk_news_creator` FOREIGN KEY (`created_by`) REFERENCES `register` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Table: post (General Posts - if different from news/video)
CREATE TABLE `post` (
  `id` int(11) UNSIGNED NOT NULL AUTO_INCREMENT,
  `title` varchar(255) NOT NULL,
  `content` text DEFAULT NULL,
  `category_id` int(11) UNSIGNED DEFAULT NULL,
  `status` tinyint(1) DEFAULT 1,
  `created_by` int(11) UNSIGNED DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_category_id` (`category_id`),
  KEY `idx_created_by` (`created_by`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- Meeting Management Tables
-- ============================================================

-- Table: meeting_schedule (Meeting Information)
CREATE TABLE `meeting_schedule` (
  `id` int(11) UNSIGNED NOT NULL AUTO_INCREMENT,
  `meeting_id` varchar(255) NOT NULL,
  `title` varchar(255) NOT NULL,
  `meeting_start_date` datetime NOT NULL,
  `meeting_end_date` datetime DEFAULT NULL,
  `starting_time` time DEFAULT NULL,
  `ending_time` time DEFAULT NULL,
  `password` varchar(255) DEFAULT NULL,
  `agenda` text DEFAULT NULL,
  `takeaway` text DEFAULT NULL,
  `takeaways` text DEFAULT NULL,
  `created_by` int(11) UNSIGNED NOT NULL,
  `status` varchar(50) DEFAULT 'pending' COMMENT 'pending, active, completed, cancelled',
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `meeting_id` (`meeting_id`),
  KEY `idx_created_by` (`created_by`),
  KEY `idx_status` (`status`),
  KEY `idx_meeting_start_date` (`meeting_start_date`),
  CONSTRAINT `fk_meeting_creator` FOREIGN KEY (`created_by`) REFERENCES `register` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Table: meeting_schedule_details (Meeting Participants)
CREATE TABLE `meeting_schedule_details` (
  `id` int(11) UNSIGNED NOT NULL AUTO_INCREMENT,
  `schedule_id` int(11) UNSIGNED NOT NULL,
  `participate_id` int(11) UNSIGNED NOT NULL,
  `meeting_status` varchar(50) DEFAULT 'pending' COMMENT 'pending, accepted, rejected',
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_schedule_id` (`schedule_id`),
  KEY `idx_participate_id` (`participate_id`),
  KEY `idx_meeting_status` (`meeting_status`),
  CONSTRAINT `fk_meeting_details_schedule` FOREIGN KEY (`schedule_id`) REFERENCES `meeting_schedule` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_meeting_details_participant` FOREIGN KEY (`participate_id`) REFERENCES `register` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Table: meeting_history (Meeting Notes and History)
CREATE TABLE `meeting_history` (
  `id` int(11) UNSIGNED NOT NULL AUTO_INCREMENT,
  `meeting_id` varchar(255) NOT NULL,
  `user_id` int(11) UNSIGNED NOT NULL,
  `agenda` text DEFAULT NULL,
  `takeaway` text DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_meeting_id` (`meeting_id`),
  KEY `idx_user_id` (`user_id`),
  CONSTRAINT `fk_meeting_history_user` FOREIGN KEY (`user_id`) REFERENCES `register` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- Personal Management Tables
-- ============================================================

-- Table: appointment (User Appointments)
CREATE TABLE `appointment` (
  `id` int(11) UNSIGNED NOT NULL AUTO_INCREMENT,
  `user_id` int(11) UNSIGNED NOT NULL,
  `title` varchar(255) NOT NULL,
  `date` date NOT NULL,
  `start_time` time DEFAULT NULL,
  `end_time` time DEFAULT NULL,
  `location` varchar(255) DEFAULT NULL,
  `whom_meet` varchar(255) DEFAULT NULL,
  `note` text DEFAULT NULL,
  `status` tinyint(1) DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_user_id` (`user_id`),
  KEY `idx_date` (`date`),
  CONSTRAINT `fk_appointment_user` FOREIGN KEY (`user_id`) REFERENCES `register` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Table: reminder (User Reminders)
CREATE TABLE `reminder` (
  `id` int(11) UNSIGNED NOT NULL AUTO_INCREMENT,
  `user_id` int(11) UNSIGNED NOT NULL,
  `title` varchar(255) NOT NULL,
  `type` varchar(50) DEFAULT NULL COMMENT 'email, sms, notification',
  `start_date` date DEFAULT NULL,
  `end_date` date DEFAULT NULL,
  `note` text DEFAULT NULL,
  `status` tinyint(1) DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_user_id` (`user_id`),
  KEY `idx_start_date` (`start_date`),
  CONSTRAINT `fk_reminder_user` FOREIGN KEY (`user_id`) REFERENCES `register` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Table: occasion (Special Occasions)
CREATE TABLE `occasion` (
  `id` int(11) UNSIGNED NOT NULL AUTO_INCREMENT,
  `user_id` int(11) UNSIGNED NOT NULL,
  `name` varchar(255) NOT NULL,
  `occasion_type` varchar(50) DEFAULT NULL COMMENT 'birthday, anniversary, holiday, etc.',
  `start_date` date DEFAULT NULL,
  `end_date` date DEFAULT NULL,
  `relation` varchar(100) DEFAULT NULL,
  `note` text DEFAULT NULL,
  `status` tinyint(1) DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_user_id` (`user_id`),
  KEY `idx_start_date` (`start_date`),
  CONSTRAINT `fk_occasion_user` FOREIGN KEY (`user_id`) REFERENCES `register` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Table: todo_category (Todo Categories)
CREATE TABLE `todo_category` (
  `id` int(11) UNSIGNED NOT NULL AUTO_INCREMENT,
  `name` varchar(255) NOT NULL,
  `user_id` int(11) UNSIGNED DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Table: todo_list (Todo Lists)
CREATE TABLE `todo_list` (
  `id` int(11) UNSIGNED NOT NULL AUTO_INCREMENT,
  `name` varchar(255) NOT NULL,
  `user_id` int(11) UNSIGNED DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Table: todo (Todo Items)
CREATE TABLE `todo` (
  `id` int(11) UNSIGNED NOT NULL AUTO_INCREMENT,
  `user_id` int(11) UNSIGNED NOT NULL,
  `title` varchar(255) NOT NULL,
  `location` varchar(255) DEFAULT NULL,
  `place_visit` varchar(255) DEFAULT NULL,
  `date` date DEFAULT NULL,
  `start_time` time DEFAULT NULL,
  `category_id` int(11) UNSIGNED DEFAULT NULL,
  `list` varchar(255) DEFAULT NULL,
  `note` text DEFAULT NULL,
  `status` tinyint(1) DEFAULT 0 COMMENT '0=Pending, 1=Completed',
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_user_id` (`user_id`),
  KEY `idx_category_id` (`category_id`),
  KEY `idx_date` (`date`),
  CONSTRAINT `fk_todo_user` FOREIGN KEY (`user_id`) REFERENCES `register` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_todo_category` FOREIGN KEY (`category_id`) REFERENCES `todo_category` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Table: documents (Document Management)
CREATE TABLE `documents` (
  `id` int(11) UNSIGNED NOT NULL AUTO_INCREMENT,
  `user_id` int(11) UNSIGNED NOT NULL,
  `name` varchar(255) NOT NULL,
  `doc_no` varchar(100) DEFAULT NULL,
  `issue_date` date DEFAULT NULL,
  `expiry_date` date DEFAULT NULL,
  `issued_by` varchar(255) DEFAULT NULL,
  `country_issue` varchar(100) DEFAULT NULL,
  `file` varchar(255) DEFAULT NULL,
  `status` tinyint(1) DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_user_id` (`user_id`),
  KEY `idx_expiry_date` (`expiry_date`),
  CONSTRAINT `fk_documents_user` FOREIGN KEY (`user_id`) REFERENCES `register` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- Gallery Tables
-- ============================================================

-- Table: gallery_category (Gallery Categories)
CREATE TABLE `gallery_category` (
  `id` int(11) UNSIGNED NOT NULL AUTO_INCREMENT,
  `user_id` int(11) UNSIGNED DEFAULT NULL,
  `name` varchar(255) NOT NULL,
  `details` text DEFAULT NULL,
  `cover_image` varchar(255) DEFAULT NULL,
  `status` tinyint(1) DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Table: gallery (Gallery Images)
CREATE TABLE `gallery` (
  `id` int(11) UNSIGNED NOT NULL AUTO_INCREMENT,
  `user_id` int(11) UNSIGNED NOT NULL,
  `category_id` int(11) UNSIGNED DEFAULT NULL,
  `title` varchar(255) DEFAULT NULL,
  `image` varchar(255) NOT NULL,
  `status` tinyint(1) DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_user_id` (`user_id`),
  KEY `idx_category_id` (`category_id`),
  CONSTRAINT `fk_gallery_user` FOREIGN KEY (`user_id`) REFERENCES `register` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_gallery_category` FOREIGN KEY (`category_id`) REFERENCES `gallery_category` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- File Sharing Tables
-- ============================================================

-- Table: file_share (Shared Files)
CREATE TABLE `file_share` (
  `id` int(11) UNSIGNED NOT NULL AUTO_INCREMENT,
  `file_id` varchar(255) DEFAULT NULL,
  `user_id` int(11) UNSIGNED NOT NULL,
  `title` varchar(255) NOT NULL,
  `details` text DEFAULT NULL,
  `image` varchar(255) DEFAULT NULL COMMENT 'File path/name',
  `share_by` varchar(255) DEFAULT NULL,
  `status` tinyint(1) DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_user_id` (`user_id`),
  CONSTRAINT `fk_file_share_user` FOREIGN KEY (`user_id`) REFERENCES `register` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- Company Details Table
-- ============================================================

-- Table: company_details (Company/Site Settings)
CREATE TABLE `company_details` (
  `id` int(11) UNSIGNED NOT NULL AUTO_INCREMENT,
  `company_name` varchar(255) DEFAULT 'Joinme',
  `email` varchar(255) DEFAULT NULL,
  `mobile` varchar(50) DEFAULT NULL,
  `address` text DEFAULT NULL,
  `logo` varchar(255) DEFAULT NULL,
  `fav_icon` varchar(255) DEFAULT NULL,
  `website` varchar(255) DEFAULT NULL,
  `smtp_host` varchar(255) DEFAULT NULL,
  `smtp_port` int(11) DEFAULT 465,
  `smtp_user` varchar(255) DEFAULT NULL,
  `smtp_pass` varchar(255) DEFAULT NULL,
  `facebook_url` varchar(255) DEFAULT NULL,
  `twitter_url` varchar(255) DEFAULT NULL,
  `linkedin_url` varchar(255) DEFAULT NULL,
  `instagram_url` varchar(255) DEFAULT NULL,
  `about_us` text DEFAULT NULL,
  `terms_conditions` text DEFAULT NULL,
  `privacy_policy` text DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Insert default company details
INSERT INTO `company_details` (`company_name`, `email`, `mobile`, `logo`, `fav_icon`, `website`, `smtp_host`, `smtp_port`, `smtp_user`, `smtp_pass`) VALUES
('Joinme', 'joinmeimage@gmail.com', '(414) 973-9021', 'uploads/logo.png', 'uploads/logo.png', 'https://admin.joinme.co.in', 'ssl://smtp.gmail.com', 465, 'noreplayjoinme@gmail.com', 'Qqaazzxxssww@123');

-- ============================================================
-- Newsletter Subscription Table
-- ============================================================

-- Table: news_subscription (Newsletter Subscriptions)
CREATE TABLE `news_subscription` (
  `id` int(11) UNSIGNED NOT NULL AUTO_INCREMENT,
  `email_id` varchar(255) NOT NULL,
  `status` tinyint(1) DEFAULT 1 COMMENT '1=Active, 0=Unsubscribed',
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `email_id` (`email_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- Features Tables
-- ============================================================

-- Table: features_master (Master Features)
CREATE TABLE `features_master` (
  `id` int(11) UNSIGNED NOT NULL AUTO_INCREMENT,
  `master_id` varchar(255) DEFAULT NULL,
  `name` varchar(255) NOT NULL,
  `slug_name` varchar(255) DEFAULT NULL,
  `is_active` tinyint(1) DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `slug_name` (`slug_name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Table: features (Feature Details)
CREATE TABLE `features` (
  `id` int(11) UNSIGNED NOT NULL AUTO_INCREMENT,
  `master_id` int(11) UNSIGNED DEFAULT NULL,
  `title` varchar(255) NOT NULL,
  `details` text DEFAULT NULL,
  `item_number` int(11) DEFAULT NULL,
  `is_active` tinyint(1) DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_master_id` (`master_id`),
  CONSTRAINT `fk_features_master` FOREIGN KEY (`master_id`) REFERENCES `features_master` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- Migration Tracking Table (CodeIgniter)
-- ============================================================

CREATE TABLE `migrations` (
  `version` bigint(20) NOT NULL,
  PRIMARY KEY (`version`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- Optional: Sample Data Seeds
-- ============================================================

-- Default Admin User (Password: admin123 - Change this!)
-- Note: Password is encoded using the custom security_helper.php encode() function
-- You'll need to generate the proper encoded password or set it via the application
INSERT INTO `register` (`user_id`, `name`, `email_id`, `password`, `role_id`, `status`, `verified_email`) VALUES
('ADMIN001', 'System Administrator', 'admin@joinme.com', 'CHANGE_THIS_PASSWORD', 1, 1, 1);

-- Sample Subscription Plans
INSERT INTO `subscription` (`name`, `details`, `price`, `amount`, `valid_for`, `max_meeting`, `max_participants`, `is_active`) VALUES
('Free Plan', 'Basic features with limited meetings', 0.00, 0.00, 30, 5, 10, 1),
('Basic Plan', 'Standard features for small teams', 9.99, 9.99, 30, 50, 25, 1),
('Premium Plan', 'Advanced features for growing teams', 19.99, 19.99, 30, 200, 50, 1),
('Enterprise Plan', 'Full features with unlimited meetings', 49.99, 49.99, 30, 999, 100, 1);

-- Sample Categories
INSERT INTO `category` (`name`, `status`) VALUES
('Technology', 1),
('Business', 1),
('Education', 1),
('Health & Wellness', 1),
('Entertainment', 1);

-- Sample Todo Categories
INSERT INTO `todo_category` (`name`) VALUES
('Work'),
('Personal'),
('Shopping'),
('Health'),
('Family');

-- Sample Todo Lists
INSERT INTO `todo_list` (`name`) VALUES
('Daily Tasks'),
('Weekly Goals'),
('Monthly Objectives'),
('Project Tasks');

COMMIT;

-- ============================================================
-- Post-Import Instructions
-- ============================================================
--
-- 1. Update the admin password in the 'register' table
--    The password needs to be encoded using the security_helper.php encode() function
--
-- 2. Update base_url in application/config/config.php
--
-- 3. Update database credentials in application/config/database.php
--
-- 4. Update BigBlueButton credentials if using video conferencing
--
-- 5. Configure email settings in application/config/email.php
--
-- 6. Set proper file permissions:
--    chmod 777 uploads/
--    chmod 777 application/logs/
--
-- 7. For production:
--    - Remove or secure sample data
--    - Change all default passwords
--    - Set ENVIRONMENT to 'production' in index.php
--    - Disable migration_enabled in application/config/migration.php
--
-- ============================================================
