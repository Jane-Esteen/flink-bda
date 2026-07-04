CREATE TABLE IF NOT EXISTS ads_minute_gmv (
  window_start DATETIME(3) NOT NULL,
  window_end DATETIME(3) NOT NULL,
  paid_order_count BIGINT NOT NULL,
  gmv DECIMAL(18, 2) NOT NULL,
  PRIMARY KEY (window_start, window_end)
);

CREATE TABLE IF NOT EXISTS ads_user_pay_amount (
  user_id VARCHAR(64) NOT NULL,
  paid_order_count BIGINT NOT NULL,
  paid_amount DECIMAL(18, 2) NOT NULL,
  updated_at DATETIME(3) NOT NULL,
  PRIMARY KEY (user_id)
);
