-- 股票基本信息表
CREATE TABLE IF NOT EXISTS stock_basic_info (
    stock_code VARCHAR(10) PRIMARY KEY COMMENT '股票代码',
    stock_name VARCHAR(50) NOT NULL COMMENT '股票名称',
    market_type VARCHAR(10) COMMENT '市场类型(SH/SZ/BJ)',
    industry VARCHAR(50) COMMENT '所属行业',
    concept_tags TEXT COMMENT '概念标签(JSON格式)',
    total_market_cap DECIMAL(15,2) COMMENT '总市值(亿元)',
    circulation_market_cap DECIMAL(15,2) COMMENT '流通市值(亿元)',
    listing_date DATE COMMENT '上市日期',
    created_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    INDEX idx_market_type (market_type),
    INDEX idx_industry (industry),
    INDEX idx_listing_date (listing_date)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='股票基本信息表';

-- 添加表注释
ALTER TABLE stock_basic_info COMMENT = '股票基本信息表：存储股票的基本信息';

-- 插入示例数据（可选）
INSERT IGNORE INTO stock_basic_info (stock_code, stock_name, market_type, industry) VALUES 
('000001', '平安银行', 'SZ', '银行'),
('600036', '招商银行', 'SH', '银行'),
('000858', '五粮液', 'SZ', '食品饮料'),
('600519', '贵州茅台', 'SH', '食品饮料');