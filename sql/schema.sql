-- Core state table per SKU
CREATE TABLE IF NOT EXISTS inventory_state (
  id BIGINT PRIMARY KEY AUTO_INCREMENT,
  sku VARCHAR(128) NOT NULL,
  shopify_qty INT NOT NULL DEFAULT 0,
  woocommerce_qty INT NOT NULL DEFAULT 0,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  UNIQUE KEY uniq_sku (sku)
);

-- Change log per sync event
CREATE TABLE IF NOT EXISTS sync_logs (
  id BIGINT PRIMARY KEY AUTO_INCREMENT,
  direction ENUM('S2W','W2S') NOT NULL,
  sku VARCHAR(128) NOT NULL,
  from_qty INT,
  to_qty INT,
  source_event JSON,
  status ENUM('OK','ERROR','RETRIED') DEFAULT 'OK',
  error TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Rollback queue (D)
CREATE TABLE IF NOT EXISTS rollback_queue (
  id BIGINT PRIMARY KEY AUTO_INCREMENT,
  log_id BIGINT NOT NULL,
  sku VARCHAR(128) NOT NULL,
  revert_to_qty INT NOT NULL,
  direction ENUM('S2W','W2S') NOT NULL,
  processed TINYINT(1) DEFAULT 0,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Dead-letter queue (G)
CREATE TABLE IF NOT EXISTS dlq (
  id BIGINT PRIMARY KEY AUTO_INCREMENT,
  payload JSON,
  reason TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  retried TINYINT(1) DEFAULT 0
);
