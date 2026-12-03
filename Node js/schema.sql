-- ============================================================
-- PharmaWave — Complete Database Schema for TiDB Cloud Starter
-- MySQL 8.0-compatible SQL
--
-- HOW TO IMPORT:
--   1. Open TiDB Cloud Console → SQL Editor
--   2. Select your cluster and database
--   3. Paste this entire file and run it
--
-- This script is SAFE to run on a fresh empty database.
-- It uses CREATE TABLE IF NOT EXISTS — will NOT overwrite existing data.
-- ============================================================

-- Create the database if it does not exist
CREATE DATABASE IF NOT EXISTS `pharmawave`
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE `pharmawave`;

-- ============================================================
-- TABLE: users
-- ============================================================
CREATE TABLE IF NOT EXISTS `users` (
    `id`                   INT AUTO_INCREMENT PRIMARY KEY,
    `username`             VARCHAR(255) NOT NULL,
    `password`             VARCHAR(255) NOT NULL,
    `email`                VARCHAR(255),
    `contact`              VARCHAR(255),
    `full_name`            VARCHAR(255),
    `profile_pic`          LONGTEXT,
    `membership_id`        VARCHAR(64)   DEFAULT NULL,
    `created_at`           TIMESTAMP     NULL DEFAULT CURRENT_TIMESTAMP,
    `role`                 VARCHAR(50)   DEFAULT 'user',
    `vehicle_type`         VARCHAR(50),
    `vehicle_number`       VARCHAR(100),
    `availability`         VARCHAR(50)   DEFAULT 'Online',
    `reset_token`          VARCHAR(255),
    `reset_token_expires_at` DATETIME    NULL,
    `email_notifications`  BOOLEAN       DEFAULT TRUE,
    `sms_alerts`           BOOLEAN       DEFAULT TRUE,
    `cart_data`            LONGTEXT,
    UNIQUE KEY `uq_username` (`username`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================================
-- TABLE: products
-- ============================================================
CREATE TABLE IF NOT EXISTS `products` (
    `id`                   INT AUTO_INCREMENT PRIMARY KEY,
    `name`                 VARCHAR(255) NOT NULL,
    `category`             VARCHAR(255),
    `price`                DECIMAL(10, 2) NOT NULL,
    `image_url`            VARCHAR(500),
    `description`          TEXT,
    `stock`                INT           DEFAULT 100,
    `mfg_date`             DATE,
    `expiry_date`          DATE,
    `prescription_required` BOOLEAN      DEFAULT FALSE,
    `manufacturer`         VARCHAR(255),
    `discount`             DECIMAL(10, 2) DEFAULT 0.00,
    `min_stock`            INT           DEFAULT 10,
    `is_active`            BOOLEAN       DEFAULT TRUE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================================
-- TABLE: pharmacies
-- ============================================================
CREATE TABLE IF NOT EXISTS `pharmacies` (
    `id`         INT AUTO_INCREMENT PRIMARY KEY,
    `name`       VARCHAR(255) NOT NULL,
    `location`   VARCHAR(255) NOT NULL,
    `contact`    VARCHAR(255) NOT NULL,
    `status`     VARCHAR(50)  DEFAULT 'Active',
    `joined_at`  TIMESTAMP    DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================================
-- TABLE: addresses
-- ============================================================
CREATE TABLE IF NOT EXISTS `addresses` (
    `id`           INT AUTO_INCREMENT PRIMARY KEY,
    `user_id`      INT NOT NULL,
    `full_name`    VARCHAR(255) NOT NULL,
    `mobile`       VARCHAR(20)  NOT NULL,
    `house_number` VARCHAR(100),
    `street`       VARCHAR(255),
    `city`         VARCHAR(120),
    `state`        VARCHAR(120),
    `pincode`      VARCHAR(20),
    `landmark`     VARCHAR(255),
    `title`        VARCHAR(100) NOT NULL DEFAULT 'Home',
    `label`        VARCHAR(50),
    `full_address` TEXT         NOT NULL,
    `latitude`     DECIMAL(10, 8),
    `longitude`    DECIMAL(11, 8),
    `is_default`   BOOLEAN      DEFAULT FALSE,
    `created_at`   TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
    `updated_at`   TIMESTAMP    DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (`user_id`) REFERENCES `users`(`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================================
-- TABLE: orders
-- ============================================================
CREATE TABLE IF NOT EXISTS `orders` (
    `id`               INT AUTO_INCREMENT PRIMARY KEY,
    `user_id`          INT,
    `order_number`     VARCHAR(50)   UNIQUE,
    `total_amount`     DECIMAL(10, 2) NOT NULL,
    `subtotal`         DECIMAL(10, 2) DEFAULT 0.00,
    `delivery_charge`  DECIMAL(10, 2) DEFAULT 0.00,
    `status`           VARCHAR(50)   DEFAULT 'Pending',
    `payment_method`   VARCHAR(50)   DEFAULT 'COD',
    `payment_status`   VARCHAR(50)   DEFAULT 'Pending',
    `address_id`       INT,
    `prescription_id`  INT,
    `agent_id`         INT,
    `schedule`         VARCHAR(50)   DEFAULT 'ASAP',
    `delivery_rating`  INT           DEFAULT NULL,
    `lat`              DECIMAL(10, 8),
    `lng`              DECIMAL(11, 8),
    `created_at`       TIMESTAMP     DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (`user_id`)    REFERENCES `users`(`id`),
    FOREIGN KEY (`address_id`) REFERENCES `addresses`(`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================================
-- TABLE: order_items
-- ============================================================
CREATE TABLE IF NOT EXISTS `order_items` (
    `id`         INT AUTO_INCREMENT PRIMARY KEY,
    `order_id`   INT,
    `product_id` INT,
    `quantity`   INT            NOT NULL,
    `price`      DECIMAL(10, 2) NOT NULL,
    FOREIGN KEY (`order_id`)   REFERENCES `orders`(`id`),
    FOREIGN KEY (`product_id`) REFERENCES `products`(`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================================
-- TABLE: prescriptions
-- ============================================================
CREATE TABLE IF NOT EXISTS `prescriptions` (
    `id`          INT AUTO_INCREMENT PRIMARY KEY,
    `user_id`     INT           NOT NULL,
    `file_name`   VARCHAR(255),
    `mime_type`   VARCHAR(100),
    `file_size`   INT           DEFAULT 0,
    `image_data`  LONGTEXT      NOT NULL,
    `status`      VARCHAR(50)   DEFAULT 'Pending Review',
    `uploaded_at` TIMESTAMP     DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (`user_id`) REFERENCES `users`(`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================================
-- TABLE: payments
-- ============================================================
CREATE TABLE IF NOT EXISTS `payments` (
    `id`                    INT AUTO_INCREMENT PRIMARY KEY,
    `user_id`               INT           NOT NULL,
    `order_id`              INT           NOT NULL,
    `amount`                DECIMAL(10, 2) NOT NULL,
    `payment_method`        VARCHAR(50)   NOT NULL,
    `payment_status`        VARCHAR(50)   DEFAULT 'Pending',
    `transaction_reference` VARCHAR(255),
    `created_at`            TIMESTAMP     DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (`user_id`)  REFERENCES `users`(`id`),
    FOREIGN KEY (`order_id`) REFERENCES `orders`(`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================================
-- TABLE: user_cards
-- ============================================================
CREATE TABLE IF NOT EXISTS `user_cards` (
    `id`          INT AUTO_INCREMENT PRIMARY KEY,
    `user_id`     INT NOT NULL,
    `card_title`  VARCHAR(100),
    `card_number` VARCHAR(20),
    `expiry`      VARCHAR(10),
    FOREIGN KEY (`user_id`) REFERENCES `users`(`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================================
-- TABLE: consultations
-- ============================================================
CREATE TABLE IF NOT EXISTS `consultations` (
    `id`          INT AUTO_INCREMENT PRIMARY KEY,
    `user_id`     INT NOT NULL,
    `doctor_name` VARCHAR(255),
    `subject`     VARCHAR(255),
    `date`        DATE,
    `time`        TIME,
    `status`      VARCHAR(50) DEFAULT 'Booked',
    FOREIGN KEY (`user_id`) REFERENCES `users`(`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================================
-- VERIFY: Show all created tables
-- ============================================================
SHOW TABLES;
