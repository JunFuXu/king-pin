-- 多因子评分表
CREATE TABLE IF NOT EXISTS multi_factor_scores (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    stock_code VARCHAR(10) NOT NULL COMMENT '股票代码',
    trade_date DATE NOT NULL COMMENT '交易日期',
    technical_weight DECIMAL(5,3) DEFAULT 0.3 COMMENT '技术面权重',
    capital_weight DECIMAL(5,3) DEFAULT 0.4 COMMENT '资金面权重',
    sentiment_weight DECIMAL(5,3) DEFAULT 0.2 COMMENT '情绪面权重',
    news_weight DECIMAL(5,3) DEFAULT 0.1 COMMENT '新闻面权重',
    technical_score DECIMAL(8,3) COMMENT '技术面得分',
    capital_score DECIMAL(8,3) COMMENT '资金面得分',
    sentiment_score DECIMAL(8,3) COMMENT '情绪面得分',
    news_score DECIMAL(8,3) COMMENT '新闻面得分',
    composite_score DECIMAL(8,3) COMMENT '综合评分',
    signal_type TINYINT COMMENT '信号类型(1:买入,2:观望,3:放弃)',
    risk_control_passed TINYINT(1) DEFAULT 0 COMMENT '风控是否通过',
    created_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    INDEX idx_stock_date (stock_code, trade_date),
    INDEX idx_composite_score (composite_score),
    INDEX idx_signal_type (signal_type),
    INDEX idx_risk_control (risk_control_passed),
    UNIQUE KEY uk_stock_date (stock_code, trade_date),
    FOREIGN KEY (stock_code) REFERENCES stock_basic_info(stock_code) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='多因子评分表';

-- 添加表注释
ALTER TABLE multi_factor_scores COMMENT = '多因子评分表：存储多因子综合评分结果';