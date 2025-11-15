-- 决策信号表
CREATE TABLE IF NOT EXISTS decision_signals (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    stock_code VARCHAR(10) NOT NULL COMMENT '股票代码',
    trade_date DATE NOT NULL COMMENT '交易日期',
    signal_time TIME NOT NULL COMMENT '信号生成时间',
    signal_type TINYINT NOT NULL COMMENT '信号类型(1:买入,2:观望,3:放弃)',
    signal_strength DECIMAL(8,3) COMMENT '信号强度',
    recommended_position DECIMAL(8,3) COMMENT '建议仓位比例',
    price_range_low DECIMAL(10,3) COMMENT '价格区间下限',
    price_range_high DECIMAL(10,3) COMMENT '价格区间上限',
    reason_description TEXT COMMENT '信号原因描述',
    risk_assessment TINYINT COMMENT '风险评估(1-5，5最高)',
    is_executed TINYINT(1) DEFAULT 0 COMMENT '是否已执行',
    execution_time DATETIME COMMENT '执行时间',
    created_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    INDEX idx_stock_date (stock_code, trade_date),
    INDEX idx_signal_time (signal_time),
    INDEX idx_signal_type (signal_type),
    INDEX idx_is_executed (is_executed),
    FOREIGN KEY (stock_code) REFERENCES stock_basic_info(stock_code) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='决策信号表';

-- 添加表注释
ALTER TABLE decision_signals COMMENT = '决策信号表：存储生成的交易决策信号';