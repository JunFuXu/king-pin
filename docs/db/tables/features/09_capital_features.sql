-- 资金面特征表
CREATE TABLE IF NOT EXISTS capital_features (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    stock_code VARCHAR(10) NOT NULL COMMENT '股票代码',
    trade_date DATE NOT NULL COMMENT '交易日期',
    auction_capital_undertaking DECIMAL(8,3) COMMENT '集合竞价资金承接',
    large_order_net_inflow DECIMAL(15,2) COMMENT '大单净流入(万元)',
    institution_movement TINYINT COMMENT '机构动向(1:买入,2:卖出,3:观望)',
    hot_money_participation TINYINT COMMENT '游资参与度(1-5)',
    northbound_capital_flow DECIMAL(15,2) COMMENT '北向资金流向(万元)',
    capital_score DECIMAL(8,3) COMMENT '资金面综合评分',
    created_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    INDEX idx_stock_date (stock_code, trade_date),
    INDEX idx_capital_score (capital_score),
    UNIQUE KEY uk_stock_date (stock_code, trade_date),
    FOREIGN KEY (stock_code) REFERENCES stock_basic_info(stock_code) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='资金面特征表';

-- 添加表注释
ALTER TABLE capital_features COMMENT = '资金面特征表：存储资金面相关的特征数据';