-- 后续表现跟踪表
CREATE TABLE IF NOT EXISTS performance_tracking (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    record_id BIGINT NOT NULL COMMENT '涨停记录ID',
    tracking_date DATE NOT NULL COMMENT '跟踪日期',
    next_day_open_change DECIMAL(8,3) COMMENT '次日开盘涨幅(%)',
    next_day_close_change DECIMAL(8,3) COMMENT '次日收盘涨幅(%)',
    max_continuous_days TINYINT COMMENT '最大连板天数',
    highest_gain DECIMAL(8,3) COMMENT '最高涨幅(%)',
    drawdown DECIMAL(8,3) COMMENT '最大回撤(%)',
    is_success TINYINT(1) COMMENT '是否成功(根据策略定义)',
    notes TEXT COMMENT '表现备注',
    created_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    INDEX idx_record_id (record_id),
    INDEX idx_tracking_date (tracking_date),
    INDEX idx_success (is_success),
    UNIQUE KEY uk_record_tracking (record_id, tracking_date),
    FOREIGN KEY (record_id) REFERENCES limit_up_records(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='后续表现跟踪表';

-- 添加表注释
ALTER TABLE performance_tracking COMMENT = '后续表现跟踪表：跟踪涨停股票的后续表现';