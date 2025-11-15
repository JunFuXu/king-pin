-- 情绪面特征表
CREATE TABLE IF NOT EXISTS sentiment_features (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    stock_code VARCHAR(10) NOT NULL COMMENT '股票代码',
    trade_date DATE NOT NULL COMMENT '交易日期',
    sentiment_heat_score DECIMAL(8,3) COMMENT '舆情热度评分',
    news_impact_score DECIMAL(8,3) COMMENT '新闻影响力度',
    market_attention_change DECIMAL(8,3) COMMENT '市场关注度变化',
    search_volume_index DECIMAL(8,3) COMMENT '搜索量指数',
    discussion_heat DECIMAL(8,3) COMMENT '讨论热度',
    sentiment_score DECIMAL(8,3) COMMENT '情绪面综合评分',
    created_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    INDEX idx_stock_date (stock_code, trade_date),
    INDEX idx_sentiment_score (sentiment_score),
    UNIQUE KEY uk_stock_date (stock_code, trade_date),
    FOREIGN KEY (stock_code) REFERENCES stock_basic_info(stock_code) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='情绪面特征表';

-- 添加表注释
ALTER TABLE sentiment_features COMMENT = '情绪面特征表：存储情绪面相关的特征数据';