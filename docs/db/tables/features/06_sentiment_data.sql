-- 舆情数据采集表
CREATE TABLE IF NOT EXISTS sentiment_data (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    stock_code VARCHAR(10) NOT NULL COMMENT '股票代码',
    collect_time DATETIME NOT NULL COMMENT '采集时间',
    platform VARCHAR(50) NOT NULL COMMENT '平台(抖音/知乎/B站/财联社等)',
    content_type VARCHAR(20) COMMENT '内容类型(文章/视频/评论/转发)',
    content_title VARCHAR(500) COMMENT '内容标题',
    content_text TEXT COMMENT '内容正文',
    sentiment_score DECIMAL(5,3) COMMENT '情感评分(-1到1，负值负面，正值正面)',
    sentiment_level TINYINT COMMENT '情感等级(1:负面,2:中性,3:正面)',
    relevance_score DECIMAL(5,3) COMMENT '相关性评分(0-1)',
    hot_degree DECIMAL(8,3) COMMENT '热度值(浏览量/点赞数/评论数等)',
    url VARCHAR(500) COMMENT '原文链接',
    author_info VARCHAR(200) COMMENT '作者信息',
    tags TEXT COMMENT '标签(JSON格式)',
    created_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    INDEX idx_stock_code (stock_code),
    INDEX idx_collect_time (collect_time),
    INDEX idx_platform (platform),
    INDEX idx_sentiment (sentiment_score),
    INDEX idx_relevance (relevance_score),
    INDEX idx_hot_degree (hot_degree),
    FOREIGN KEY (stock_code) REFERENCES stock_basic_info(stock_code) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='舆情数据采集表';

-- 添加表注释
ALTER TABLE sentiment_data COMMENT = '舆情数据采集表：存储从各平台采集的舆情数据';