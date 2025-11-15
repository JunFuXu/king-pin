-- 涨停记录表
CREATE TABLE IF NOT EXISTS limit_up_records (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    trade_date DATE NOT NULL COMMENT '交易日期',
    stock_code VARCHAR(10) NOT NULL COMMENT '股票代码',
    limit_up_type TINYINT NOT NULL COMMENT '涨停类型(1:首板,2:连板,3:反包板)',
    consecutive_days TINYINT DEFAULT 1 COMMENT '连板天数',
    open_price DECIMAL(10,3) COMMENT '开盘价',
    close_price DECIMAL(10,3) COMMENT '收盘价(涨停价)',
    limit_up_price DECIMAL(10,3) COMMENT '涨停价格',
    turnover_rate DECIMAL(8,3) COMMENT '换手率(%)',
    volume_ratio DECIMAL(8,3) COMMENT '量比',
    amount DECIMAL(15,2) COMMENT '成交额(万元)',
    is_opened TINYINT(1) DEFAULT 0 COMMENT '是否开板(0:未开,1:开板)',
    open_times TINYINT DEFAULT 0 COMMENT '开板次数',
    created_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    INDEX idx_trade_date (trade_date),
    INDEX idx_stock_code (stock_code),
    INDEX idx_type_date (limit_up_type, trade_date),
    INDEX idx_consecutive_days (consecutive_days),
    UNIQUE KEY uk_stock_date (stock_code, trade_date),
    FOREIGN KEY (stock_code) REFERENCES stock_basic_info(stock_code) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='涨停记录表';

-- 添加表注释
ALTER TABLE limit_up_records COMMENT = '涨停记录表：记录每日涨停股票的具体数据';