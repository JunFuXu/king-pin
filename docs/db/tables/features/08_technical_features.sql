-- 技术面特征表
CREATE TABLE IF NOT EXISTS technical_features (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    stock_code VARCHAR(10) NOT NULL COMMENT '股票代码',
    trade_date DATE NOT NULL COMMENT '交易日期',
    consecutive_days TINYINT COMMENT '连板天数',
    historical_character DECIMAL(8,3) COMMENT '历史股性评分',
    price_volume_relation DECIMAL(8,3) COMMENT '量价关系评分',
    turnover_rate_rank DECIMAL(8,3) COMMENT '换手率排名',
    sector_position DECIMAL(8,3) COMMENT '板块地位评分',
    leader_identification DECIMAL(8,3) COMMENT '龙头辨识度',
    technical_score DECIMAL(8,3) COMMENT '技术面综合评分',
    created_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    INDEX idx_stock_date (stock_code, trade_date),
    INDEX idx_consecutive (consecutive_days),
    INDEX idx_technical_score (technical_score),
    UNIQUE KEY uk_stock_date (stock_code, trade_date),
    FOREIGN KEY (stock_code) REFERENCES stock_basic_info(stock_code) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='技术面特征表';

-- 添加表注释
ALTER TABLE technical_features COMMENT = '技术面特征表：存储技术面相关的特征数据';