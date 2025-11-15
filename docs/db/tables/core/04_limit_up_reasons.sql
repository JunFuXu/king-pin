-- 涨停原因表
CREATE TABLE IF NOT EXISTS limit_up_reasons (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    record_id BIGINT NOT NULL COMMENT '涨停记录ID',
    reason_type VARCHAR(20) NOT NULL COMMENT '原因类型',
    reason_subtype VARCHAR(50) COMMENT '原因子类型',
    reason_description TEXT COMMENT '原因详细描述',
    confidence_level TINYINT COMMENT '置信度(1-5)',
    source_info VARCHAR(200) COMMENT '信息来源',
    is_main_reason TINYINT(1) DEFAULT 1 COMMENT '是否主要原因',
    created_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    INDEX idx_record_id (record_id),
    INDEX idx_reason_type (reason_type),
    INDEX idx_main_reason (is_main_reason),
    FOREIGN KEY (record_id) REFERENCES limit_up_records(id) ON DELETE CASCADE,
    FOREIGN KEY (reason_type) REFERENCES reason_type_dict(reason_type) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='涨停原因表';

-- 添加表注释
ALTER TABLE limit_up_reasons COMMENT = '涨停原因表：记录每个涨停的具体原因';