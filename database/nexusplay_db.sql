-- ============================================================================
-- NexusPlay Gaming Center - Single Importable MySQL 8.0 Database File
-- Includes full schema (matching Prisma schema) + initial seed data
-- Hardware: 2x PS5 + 4x PS4
--
-- How to import:
--   CLI:       mysql -u root -p < database/nexusplay_db.sql
--   Workbench: Server -> Data Import -> Import from Self-Contained File
--   phpMyAdmin: Import -> Choose nexusplay_db.sql -> Go
-- ============================================================================

CREATE DATABASE IF NOT EXISTS `nexusplay_db`
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE `nexusplay_db`;

SET FOREIGN_KEY_CHECKS = 0;

DROP TABLE IF EXISTS `notifications`;
DROP TABLE IF EXISTS `gaming_sessions`;
DROP TABLE IF EXISTS `consoles`;
DROP TABLE IF EXISTS `system_settings`;
DROP TABLE IF EXISTS `customers`;
DROP TABLE IF EXISTS `staff_users`;

SET FOREIGN_KEY_CHECKS = 1;

-- ----------------------------------------------------------------------------
-- 1. Staff Users (Admin & Attendant)
-- ----------------------------------------------------------------------------
CREATE TABLE `staff_users` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `username` VARCHAR(60) NOT NULL,
  `name` VARCHAR(120) NOT NULL,
  `role` ENUM('ADMIN', 'ATTENDANT') NOT NULL DEFAULT 'ATTENDANT',
  `password_hash` VARCHAR(255) NOT NULL,
  `created_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  PRIMARY KEY (`id`),
  UNIQUE KEY `staff_users_username_key` (`username`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- 2. Customers (Personal Login + Unique QR Pass)
-- ----------------------------------------------------------------------------
CREATE TABLE `customers` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `customer_code` VARCHAR(32) NOT NULL,
  `name` VARCHAR(120) NOT NULL,
  `phone` VARCHAR(32) NOT NULL,
  `password_hash` VARCHAR(255) NOT NULL,
  `qr_token` VARCHAR(64) NOT NULL,
  `created_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  PRIMARY KEY (`id`),
  UNIQUE KEY `customers_customer_code_key` (`customer_code`),
  UNIQUE KEY `customers_phone_key` (`phone`),
  UNIQUE KEY `customers_qr_token_key` (`qr_token`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- 3. System Settings (PS5/PS4 Hourly Rates & 5-Min Warning Threshold)
-- ----------------------------------------------------------------------------
CREATE TABLE `system_settings` (
  `key` VARCHAR(64) NOT NULL,
  `value` VARCHAR(255) NOT NULL,
  `updated_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
  PRIMARY KEY (`key`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- 4. Gaming Consoles (2x PS5 + 4x PS4)
-- ----------------------------------------------------------------------------
CREATE TABLE `consoles` (
  `id` VARCHAR(32) NOT NULL,
  `name` VARCHAR(100) NOT NULL,
  `type` ENUM('PS5', 'PS4') NOT NULL,
  `status` ENUM('AVAILABLE', 'OCCUPIED', 'MAINTENANCE') NOT NULL DEFAULT 'AVAILABLE',
  `hourly_rate` INT NOT NULL,
  `created_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- 5. Gaming Sessions (Check-In Time, Console, Duration, 5-Min Alarm State)
-- ----------------------------------------------------------------------------
CREATE TABLE `gaming_sessions` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `session_code` VARCHAR(32) NOT NULL,
  `customer_id` INT NOT NULL,
  `console_id` VARCHAR(32) NOT NULL,
  `attendant_id` INT NULL,
  `check_in_time` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `end_time` DATETIME(3) NOT NULL,
  `actual_end_time` DATETIME(3) NULL,
  `duration_mins` DOUBLE NOT NULL,
  `hourly_rate` INT NOT NULL,
  `total_price` INT NOT NULL,
  `status` ENUM('ACTIVE', 'COMPLETED', 'CANCELLED') NOT NULL DEFAULT 'ACTIVE',
  `warned_5_min` BOOLEAN NOT NULL DEFAULT FALSE,
  `alarm_acknowledged` BOOLEAN NOT NULL DEFAULT FALSE,
  `created_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  PRIMARY KEY (`id`),
  UNIQUE KEY `gaming_sessions_session_code_key` (`session_code`),
  KEY `gaming_sessions_status_end_time_idx` (`status`, `end_time`),
  KEY `gaming_sessions_customer_id_idx` (`customer_id`),
  KEY `gaming_sessions_console_id_idx` (`console_id`),
  CONSTRAINT `gaming_sessions_customer_id_fkey` FOREIGN KEY (`customer_id`) REFERENCES `customers` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `gaming_sessions_console_id_fkey` FOREIGN KEY (`console_id`) REFERENCES `consoles` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `gaming_sessions_attendant_id_fkey` FOREIGN KEY (`attendant_id`) REFERENCES `staff_users` (`id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- 6. Notifications (Dual-End Alerts: Attendant Counter + Customer Portal)
-- ----------------------------------------------------------------------------
CREATE TABLE `notifications` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `session_id` INT NOT NULL,
  `customer_id` INT NOT NULL,
  `target` ENUM('BOTH', 'ATTENDANT', 'CUSTOMER') NOT NULL DEFAULT 'BOTH',
  `type` VARCHAR(48) NOT NULL,
  `title` VARCHAR(160) NOT NULL,
  `message` TEXT NOT NULL,
  `is_read_attendant` BOOLEAN NOT NULL DEFAULT FALSE,
  `is_read_customer` BOOLEAN NOT NULL DEFAULT FALSE,
  `created_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  PRIMARY KEY (`id`),
  KEY `notifications_customer_id_created_at_idx` (`customer_id`, `created_at`),
  KEY `notifications_created_at_idx` (`created_at`),
  CONSTRAINT `notifications_session_id_fkey` FOREIGN KEY (`session_id`) REFERENCES `gaming_sessions` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `notifications_customer_id_fkey` FOREIGN KEY (`customer_id`) REFERENCES `customers` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
-- SEED DATA
-- Default Passwords (bcrypt):
--   admin     -> admin123
--   attendant -> attendant123
--   customers -> player123
-- ============================================================================

INSERT INTO `staff_users` (`username`, `name`, `role`, `password_hash`) VALUES
  ('admin', 'Lounge Owner (Admin)', 'ADMIN', '$2a$10$QKS1sUjkoFy8LpksKIaXsOIk86UztYS7wRhkSW5r3LP0Wn1XRgwPq'),
  ('attendant', 'Counter Attendant', 'ATTENDANT', '$2a$10$OyvJehVXh27wYXfEDU3OF.HDHoQJ2eTrrbpxZ7HFpk/rkEn0uyTA6');

INSERT INTO `system_settings` (`key`, `value`) VALUES
  ('PS5_HOURLY_RATE', '150'),
  ('PS4_HOURLY_RATE', '100'),
  ('WARNING_MINUTES', '5');

INSERT INTO `consoles` (`id`, `name`, `type`, `status`, `hourly_rate`) VALUES
  ('PS5-01', 'PS5 Station 01', 'PS5', 'AVAILABLE', 150),
  ('PS5-02', 'PS5 Station 02', 'PS5', 'AVAILABLE', 150),
  ('PS4-01', 'PS4 Station 01', 'PS4', 'AVAILABLE', 100),
  ('PS4-02', 'PS4 Station 02', 'PS4', 'AVAILABLE', 100),
  ('PS4-03', 'PS4 Station 03', 'PS4', 'AVAILABLE', 100),
  ('PS4-04', 'PS4 Station 04', 'PS4', 'AVAILABLE', 100);

INSERT INTO `customers` (`customer_code`, `name`, `phone`, `password_hash`, `qr_token`) VALUES
  ('CUST-1001', 'Aarav Sharma', '9876543210', '$2a$10$4Xro0hy7H4Aqb1rv5ukE8ur.vm21BUtsN7fQB0AdfQ.gaNlhr5jva', 'qr_token_aarav_1001'),
  ('CUST-1002', 'Diya Nair', '9840123456', '$2a$10$4Xro0hy7H4Aqb1rv5ukE8ur.vm21BUtsN7fQB0AdfQ.gaNlhr5jva', 'qr_token_diya_1002'),
  ('CUST-1003', 'Vikram Menon', '9940055667', '$2a$10$4Xro0hy7H4Aqb1rv5ukE8ur.vm21BUtsN7fQB0AdfQ.gaNlhr5jva', 'qr_token_vikram_1003'),
  ('CUST-1004', 'Karthik Raj', '9790988776', '$2a$10$4Xro0hy7H4Aqb1rv5ukE8ur.vm21BUtsN7fQB0AdfQ.gaNlhr5jva', 'qr_token_karthik_1004');

INSERT INTO `gaming_sessions` (
  `session_code`, `customer_id`, `console_id`, `attendant_id`,
  `check_in_time`, `end_time`, `actual_end_time`,
  `duration_mins`, `hourly_rate`, `total_price`,
  `status`, `warned_5_min`, `alarm_acknowledged`
) VALUES (
  'SES-90001', 1, 'PS5-01', 2,
  DATE_SUB(NOW(3), INTERVAL 2 HOUR), DATE_SUB(NOW(3), INTERVAL 1 HOUR), DATE_SUB(NOW(3), INTERVAL 1 HOUR),
  60, 150, 150,
  'COMPLETED', TRUE, TRUE
);
