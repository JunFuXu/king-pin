-- 新闻数据分析表
CREATE TABLE IF NOT EXISTS news_analysis (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    stock_code VARCHAR(10) NOT NULL COMMENT '股票代码',
    news_time DATETIME NOT NULL COMMENT '新闻发布时间',
    news_source VARCHAR(100) COMMENT '新闻来源',
    news_title VARCHAR(500) NOT NULL COMMENT '新闻标题',
    news_content TEXT COMMENT '新闻内容',
    ai_analysis TEXT COMMENT 'AI深度分析结果',
    impact_level TINYINT COMMENT '影响程度(1-5，5最高)',
    sentiment_orientation TINYINT COMMENT '情感倾向(1:负面,2:中性,3:正面)',
    confidence_score DECIMAL(5,3) COMMENT '置信度(0-1)',
    investment_logic TEXT COMMENT '投资逻辑提炼',
    key_points TEXT COMMENT '关键要点(JSON格式)',
    related_stocks TEXT COMMENT '相关股票(JSON格式)',
    url VARCHAR(500) COMMENT '原文链接',
    created_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    INDEX idx_stock_code (stock_code),
    INDEX idx_news_time (news_time),
    INDEX idx_impact (impact_level),
    INDEX idx_sentiment (sentiment_orientation),
    INDEX idx_confidence (confidence_score),
    FOREIGN KEY (stock_code) REFERENCES stock_basic_info(stock_code) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='新闻数据分析表';

-- 添加表注释
ALTER TABLE news_analysis COMMENT = '新闻数据分析表：存储新闻数据及AI分析结果';