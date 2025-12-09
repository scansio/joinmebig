-- ============================================================
-- Quick Database Update Script
-- Run this if you already imported the old migration.sql
-- ============================================================

-- Update subscription table
ALTER TABLE `subscription`
  ADD COLUMN `price` decimal(10,2) NOT NULL DEFAULT 0.00 AFTER `details`,
  ADD COLUMN `valid_for` int(11) NOT NULL DEFAULT 30 COMMENT 'Duration in days' AFTER `amount`,
  ADD COLUMN `max_meeting` int(11) DEFAULT NULL COMMENT 'Maximum meetings allowed' AFTER `valid_for`,
  ADD COLUMN `max_participants` int(11) DEFAULT NULL COMMENT 'Maximum participants per meeting' AFTER `max_meeting`;

-- Update existing subscription data with valid_for values
UPDATE `subscription` SET `valid_for` = 30, `price` = `amount` WHERE `valid_for` = 0 OR `valid_for` IS NULL;

-- Update register table
ALTER TABLE `register`
  ADD COLUMN `time_zone` varchar(100) DEFAULT NULL AFTER `token_code`,
  ADD COLUMN `purchase_id` int(11) UNSIGNED DEFAULT NULL AFTER `time_zone`,
  ADD INDEX `idx_purchase_id` (`purchase_id`);

-- Update purchase table
ALTER TABLE `purchase`
  ADD COLUMN `purchase` varchar(255) DEFAULT NULL AFTER `id`,
  ADD COLUMN `register_id` int(11) UNSIGNED DEFAULT NULL AFTER `user_id`,
  ADD COLUMN `sub_id` int(11) UNSIGNED NOT NULL DEFAULT 1 AFTER `register_id`,
  ADD COLUMN `expiry_date` date DEFAULT NULL AFTER `payment_date`,
  ADD COLUMN `is_active` tinyint(1) DEFAULT 0 AFTER `pay_by`,
  ADD INDEX `idx_register_id` (`register_id`),
  ADD INDEX `idx_sub_id` (`sub_id`),
  ADD INDEX `idx_is_active` (`is_active`),
  ADD INDEX `idx_expiry_date` (`expiry_date`);

-- Copy user_id to register_id if not set
UPDATE `purchase` SET `register_id` = `user_id` WHERE `register_id` IS NULL;
UPDATE `purchase` SET `sub_id` = `subscription_id` WHERE `sub_id` = 1 AND `subscription_id` IS NOT NULL;

-- Create news_subscription table if not exists
CREATE TABLE IF NOT EXISTS `news_subscription` (
  `id` int(11) UNSIGNED NOT NULL AUTO_INCREMENT,
  `email_id` varchar(255) NOT NULL,
  `status` tinyint(1) DEFAULT 1 COMMENT '1=Active, 0=Unsubscribed',
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `email_id` (`email_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Update existing subscription plans with proper values
UPDATE `subscription`
SET
  `max_meeting` = CASE
    WHEN `id` = 1 THEN 5
    WHEN `id` = 2 THEN 50
    WHEN `id` = 3 THEN 200
    WHEN `id` = 4 THEN 999
    ELSE NULL
  END,
  `max_participants` = CASE
    WHEN `id` = 1 THEN 10
    WHEN `id` = 2 THEN 25
    WHEN `id` = 3 THEN 50
    WHEN `id` = 4 THEN 100
    ELSE NULL
  END
WHERE `id` <= 4;

-- Done!
SELECT 'Database updated successfully!' as message;
