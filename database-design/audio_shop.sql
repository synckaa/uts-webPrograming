-- ============================================================
-- audio_shop.sql
-- Skema + data contoh untuk prototipe SoundHub
-- Target: MySQL 8.x / MariaDB 10.4+
-- Cara pakai: phpMyAdmin > tab Import, atau mysql -u root -p < audio_shop.sql
-- PERHATIAN: database audio_shop yang sudah ada akan DIHAPUS lalu dibuat ulang.
-- ============================================================

DROP DATABASE IF EXISTS audio_shop;
CREATE DATABASE audio_shop CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE audio_shop;

SET NAMES utf8mb4;

-- ------------------------------------------------------------
-- 1. SKEMA
-- ------------------------------------------------------------

CREATE TABLE categories (
  id         BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  name       VARCHAR(100) NOT NULL UNIQUE,
  slug       VARCHAR(120) NOT NULL UNIQUE,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE brands (
  id         BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  name       VARCHAR(100) NOT NULL UNIQUE,
  slug       VARCHAR(120) NOT NULL UNIQUE,
  logo_url   VARCHAR(255) NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE products (
  id          BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  category_id BIGINT UNSIGNED NOT NULL,
  brand_id    BIGINT UNSIGNED NOT NULL,
  title       VARCHAR(200) NOT NULL,
  slug        VARCHAR(220) NOT NULL UNIQUE,
  description TEXT NULL,
  image_url   VARCHAR(255) NOT NULL,
  sold_count  INT UNSIGNED NOT NULL DEFAULT 0,
  is_active   TINYINT(1) NOT NULL DEFAULT 1,
  created_at  TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at  TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT fk_products_category FOREIGN KEY (category_id) REFERENCES categories(id),
  CONSTRAINT fk_products_brand    FOREIGN KEY (brand_id)    REFERENCES brands(id),
  INDEX idx_products_trending (is_active, sold_count, created_at),
  INDEX idx_products_title (title)
) ENGINE=InnoDB;

CREATE TABLE product_variants (
  id         BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  product_id BIGINT UNSIGNED NOT NULL,
  name       VARCHAR(100) NOT NULL,
  sku        VARCHAR(50) NOT NULL UNIQUE,
  price      DECIMAL(12,2) NOT NULL,
  stock      INT UNSIGNED NOT NULL DEFAULT 0,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT fk_variants_product FOREIGN KEY (product_id)
    REFERENCES products(id) ON DELETE CASCADE,
  UNIQUE KEY uq_variant_product_name (product_id, name),
  CONSTRAINT chk_variant_price CHECK (price >= 0)
) ENGINE=InnoDB;

CREATE TABLE users (
  id            BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  name          VARCHAR(100) NOT NULL,
  email         VARCHAR(150) NOT NULL UNIQUE,
  password_hash VARCHAR(255) NOT NULL,
  created_at    TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at    TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE carts (
  id         BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  user_id    BIGINT UNSIGNED NOT NULL UNIQUE,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT fk_carts_user FOREIGN KEY (user_id)
    REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE cart_items (
  id         BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  cart_id    BIGINT UNSIGNED NOT NULL,
  variant_id BIGINT UNSIGNED NOT NULL,
  qty        INT UNSIGNED NOT NULL DEFAULT 1,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY uq_cart_variant (cart_id, variant_id),
  CONSTRAINT fk_items_cart FOREIGN KEY (cart_id)
    REFERENCES carts(id) ON DELETE CASCADE,
  CONSTRAINT fk_items_variant FOREIGN KEY (variant_id)
    REFERENCES product_variants(id),
  CONSTRAINT chk_cart_qty CHECK (qty >= 1)
) ENGINE=InnoDB;

CREATE TABLE transactions (
  id               BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  invoice_no       VARCHAR(30) NOT NULL UNIQUE,
  user_id          BIGINT UNSIGNED NOT NULL,
  total_amount     DECIMAL(12,2) NOT NULL,
  status           ENUM('pending','paid','shipped','completed','cancelled')
                   NOT NULL DEFAULT 'pending',
  payment_method   VARCHAR(50) NOT NULL,
  shipping_address TEXT NOT NULL,
  created_at       TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at       TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT fk_transactions_user FOREIGN KEY (user_id) REFERENCES users(id),
  INDEX idx_transactions_user (user_id, created_at),
  CONSTRAINT chk_transaction_total CHECK (total_amount >= 0)
) ENGINE=InnoDB;

CREATE TABLE transaction_items (
  id             BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  transaction_id BIGINT UNSIGNED NOT NULL,
  variant_id     BIGINT UNSIGNED NOT NULL,
  product_title  VARCHAR(200) NOT NULL,
  variant_name   VARCHAR(100) NOT NULL,
  price          DECIMAL(12,2) NOT NULL,
  qty            INT UNSIGNED NOT NULL,
  subtotal       DECIMAL(12,2) NOT NULL,
  CONSTRAINT fk_transaction_items_transaction FOREIGN KEY (transaction_id)
    REFERENCES transactions(id) ON DELETE CASCADE,
  CONSTRAINT fk_transaction_items_variant FOREIGN KEY (variant_id)
    REFERENCES product_variants(id),
  CONSTRAINT chk_transaction_item_qty CHECK (qty >= 1),
  CONSTRAINT chk_transaction_item_price CHECK (price >= 0),
  CONSTRAINT chk_transaction_item_subtotal CHECK (subtotal >= 0)
) ENGINE=InnoDB;

