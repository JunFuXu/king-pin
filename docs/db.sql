-- 股票涨停分析数据库表结构
-- 创建数据库
CREATE DATABASE IF NOT EXISTS stock_limit_up_analysis DEFAULT CHARSET utf8mb4 COLLATE utf8mb4_unicode_ci;

USE stock_limit_up_analysis;

-- 1. 股票基本信息表
CREATE TABLE stock_basic_info (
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

-- 2. 涨停记录表
CREATE TABLE limit_up_records (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    trade_date DATE NOT NULL COMMENT '交易日期',
    stock_code VARCHAR(10) NOT NULL COMMENT '股票代码',
    limit_up_type TINYINT NOT NULL COMMENT '涨停类型(1:首板,2:连板,3:反包板)',
    consecutive_days TINYINT DEFAULT 1 COMMENT '连板天数',
    open_price DECIMAL(10,3) COMMENT '开盘价',
    close_price DECIMAL(10,3) COMMENT '收盘价(涨停价)',
    limit_up_price DECIMAL(10,3) COMMENT '涨停价格',
    turnover_rate DECIMAL(8,3) COMMENT '换手率(%)',
    volume_ratio DECIMAL(8,3) COMMENT '量比',
    amount DECIMAL(15,2) COMMENT '成交额(万元)',
    is_opened TINYINT(1) DEFAULT 0 COMMENT '是否开板(0:未开,1:开板)',
    open_times TINYINT DEFAULT 0 COMMENT '开板次数',
    created_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    INDEX idx_trade_date (trade_date),
    INDEX idx_stock_code (stock_code),
    INDEX idx_type_date (limit_up_type, trade_date),
    INDEX idx_consecutive_days (consecutive_days),
    UNIQUE KEY uk_stock_date (stock_code, trade_date),
    FOREIGN KEY (stock_code) REFERENCES stock_basic_info(stock_code) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='涨停记录表';

-- 3. 原因类型字典表
CREATE TABLE reason_type_dict (
    reason_type VARCHAR(20) PRIMARY KEY COMMENT '原因类型代码',
    reason_name VARCHAR(50) NOT NULL COMMENT '原因类型名称',
    category VARCHAR(20) COMMENT '分类(政策/行业/公司/技术)',
    description TEXT COMMENT '类型说明',
    is_active TINYINT(1) DEFAULT 1 COMMENT '是否启用',
    sort_order INT DEFAULT 0 COMMENT '排序',
    created_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    INDEX idx_category (category),
    INDEX idx_is_active (is_active)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='原因类型字典表';

-- 4. 涨停原因表
CREATE TABLE limit_up_reasons (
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

-- 5. 后续表现跟踪表
CREATE TABLE performance_tracking (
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

-- 预置常见涨停原因类型数据
INSERT INTO reason_type_dict (reason_type, reason_name, category, description, sort_order) VALUES 
('policy', '政策利好', 'policy', '国家或地方政策支持', 1),
('industry_policy', '行业政策', 'policy', '特定行业政策利好', 2),
('regional_policy', '区域政策', 'policy', '区域发展规划政策', 3),
('industry', '行业利好', 'industry', '行业整体利好', 4),
('industry_cycle', '行业周期', 'industry', '行业景气度提升', 5),
('supply_demand', '供需变化', 'industry', '供需关系改善', 6),
('company_news', '公司公告', 'company', '公司发布重大公告', 7),
('performance', '业绩预增', 'company', '业绩大幅预增', 8),
('contract', '重大合同', 'company', '签订重大合同', 9),
('tech_breakthrough', '技术突破', 'company', '技术研发突破', 10),
('restructuring', '资产重组', 'company', '并购重组', 11),
('concept', '概念炒作', 'concept', '热点概念', 12),
('hot_concept', '热门概念', 'concept', '市场热门概念', 13),
('new_concept', '新概念', 'concept', '新兴概念题材', 14),
('technical', '技术突破', 'technical', '技术面突破', 15),
('breakthrough', '价格突破', 'technical', '关键技术位突破', 16),
('fund', '机构买入', 'capital', '机构大额买入', 17),
('hot_money', '游资炒作', 'capital', '知名游资参与', 18),
('north_money', '北向资金', 'capital', '北向资金流入', 19),
('news', '消息刺激', 'news', '媒体报道刺激', 20),
('rumor', '市场传闻', 'news', '市场传闻影响', 21),
('other', '其他原因', 'other', '其他未分类原因', 99);

-- 创建视图：涨停综合分析视图
CREATE VIEW limit_up_analysis_view AS
SELECT 
    lur.trade_date,
    lur.stock_code,
    sbi.stock_name,
    sbi.industry,
    sbi.market_type,
    lur.limit_up_type,
    lur.consecutive_days,
    lur.turnover_rate,
    lur.volume_ratio,
    lur.amount,
    lur.is_opened,
    lur.open_times,
    GROUP_CONCAT(DISTINCT lurr.reason_type) as reason_types,
    GROUP_CONCAT(DISTINCT rtd.reason_name) as reason_names,
    COUNT(DISTINCT lurr.id) as reason_count
FROM limit_up_records lur
LEFT JOIN stock_basic_info sbi ON lur.stock_code = sbi.stock_code
LEFT JOIN limit_up_reasons lurr ON lur.id = lurr.record_id
LEFT JOIN reason_type_dict rtd ON lurr.reason_type = rtd.reason_type
GROUP BY lur.id, lur.trade_date, lur.stock_code, sbi.stock_name, sbi.industry, 
         sbi.market_type, lur.limit_up_type, lur.consecutive_days, 
         lur.turnover_rate, lur.volume_ratio, lur.amount, lur.is_opened, lur.open_times;

-- 创建视图：连板股票跟踪视图
CREATE VIEW continuous_limit_up_view AS
SELECT 
    stock_code,
    stock_name,
    MIN(trade_date) as start_date,
    MAX(trade_date) as end_date,
    COUNT(*) as continuous_days,
    GROUP_CONCAT(trade_date ORDER BY trade_date) as date_sequence
FROM limit_up_records lur
JOIN stock_basic_info sbi ON lur.stock_code = sbi.stock_code
GROUP BY stock_code, stock_name, 
         DATE_SUB(trade_date, INTERVAL (ROW_NUMBER() OVER (PARTITION BY stock_code ORDER BY trade_date)) DAY)
HAVING COUNT(*) >= 2
ORDER BY continuous_days DESC, start_date DESC;

-- 创建存储过程：添加涨停记录
DELIMITER //
CREATE PROCEDURE sp_add_limit_up_record(
    IN p_trade_date DATE,
    IN p_stock_code VARCHAR(10),
    IN p_stock_name VARCHAR(50),
    IN p_limit_up_type TINYINT,
    IN p_open_price DECIMAL(10,3),
    IN p_close_price DECIMAL(10,3),
    IN p_turnover_rate DECIMAL(8,3),
    IN p_volume_ratio DECIMAL(8,3),
    IN p_amount DECIMAL(15,2),
    IN p_is_opened TINYINT(1),
    IN p_open_times TINYINT
)
BEGIN
    DECLARE v_stock_exists INT DEFAULT 0;
    DECLARE v_consecutive_days TINYINT DEFAULT 1;
    
    -- 检查股票是否存在，不存在则插入
    SELECT COUNT(*) INTO v_stock_exists FROM stock_basic_info WHERE stock_code = p_stock_code;
    IF v_stock_exists = 0 THEN
        INSERT INTO stock_basic_info (stock_code, stock_name) VALUES (p_stock_code, p_stock_name);
    END IF;
    
    -- 计算连板天数
    SELECT COALESCE(MAX(consecutive_days), 0) + 1 INTO v_consecutive_days 
    FROM limit_up_records 
    WHERE stock_code = p_stock_code 
    AND trade_date = DATE_SUB(p_trade_date, INTERVAL 1 DAY);
    
    -- 插入涨停记录
    INSERT INTO limit_up_records (
        trade_date, stock_code, limit_up_type, consecutive_days,
        open_price, close_price, turnover_rate, volume_ratio, amount,
        is_opened, open_times
    ) VALUES (
        p_trade_date, p_stock_code, p_limit_up_type, v_consecutive_days,
        p_open_price, p_close_price, p_turnover_rate, p_volume_ratio, p_amount,
        p_is_opened, p_open_times
    );
END//
DELIMITER ;

-- 创建事件：每日数据清理（保留2年数据）
DELIMITER //
CREATE EVENT IF NOT EXISTS event_daily_data_cleanup
ON SCHEDULE EVERY 1 DAY
STARTS CURRENT_TIMESTAMP
DO
BEGIN
    -- 删除2年前的涨停记录
    DELETE FROM limit_up_records WHERE trade_date < DATE_SUB(CURDATE(), INTERVAL 2 YEAR);
    
    -- 删除2年前的表现跟踪记录
    DELETE FROM performance_tracking WHERE tracking_date < DATE_SUB(CURDATE(), INTERVAL 2 YEAR);
END//
DELIMITER ;

-- 设置事件调度器开启
SET GLOBAL event_scheduler = ON;

-- 6. 舆情数据采集表
CREATE TABLE sentiment_data (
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

-- 7. 新闻数据分析表
CREATE TABLE news_analysis (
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

-- 8. 技术面特征表
CREATE TABLE technical_features (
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

-- 9. 资金面特征表
CREATE TABLE capital_features (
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

-- 10. 情绪面特征表
CREATE TABLE sentiment_features (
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

-- 11. 多因子评分表
CREATE TABLE multi_factor_scores (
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

-- 12. 决策信号表
CREATE TABLE decision_signals (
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

-- 13. 交易执行记录表
CREATE TABLE trade_execution (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    signal_id BIGINT NOT NULL COMMENT '信号ID',
    stock_code VARCHAR(10) NOT NULL COMMENT '股票代码',
    trade_date DATE NOT NULL COMMENT '交易日期',
    order_time DATETIME NOT NULL COMMENT '下单时间',
    order_price DECIMAL(10,3) COMMENT '下单价格',
    order_quantity INT COMMENT '下单数量',
    order_type TINYINT COMMENT '订单类型(1:限价,2:市价)',
    order_status TINYINT COMMENT '订单状态(1:待成交,2:部分成交,3:完全成交,4:已撤单)',
    filled_quantity INT COMMENT '成交数量',
    filled_price DECIMAL(10,3) COMMENT '成交价格',
    fill_time DATETIME COMMENT '成交时间',
    slippage DECIMAL(8,3) COMMENT '滑点',
    cancel_reason VARCHAR(200) COMMENT '撤单原因',
    created_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    INDEX idx_signal_id (signal_id),
    INDEX idx_stock_date (stock_code, trade_date),
    INDEX idx_order_status (order_status),
    FOREIGN KEY (signal_id) REFERENCES decision_signals(id) ON DELETE CASCADE,
    FOREIGN KEY (stock_code) REFERENCES stock_basic_info(stock_code) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='交易执行记录表';

-- 创建视图：舆情热度分析视图
CREATE VIEW sentiment_heat_analysis_view AS
SELECT 
    stock_code,
    DATE(collect_time) as analysis_date,
    COUNT(*) as sentiment_count,
    AVG(sentiment_score) as avg_sentiment,
    SUM(hot_degree) as total_heat,
    COUNT(DISTINCT platform) as platform_count,
    COUNT(CASE WHEN sentiment_level = 3 THEN 1 END) as positive_count,
    COUNT(CASE WHEN sentiment_level = 1 THEN 1 END) as negative_count
FROM sentiment_data
GROUP BY stock_code, DATE(collect_time);

-- 创建视图：新闻影响分析视图
CREATE VIEW news_impact_analysis_view AS
SELECT 
    stock_code,
    DATE(news_time) as news_date,
    COUNT(*) as news_count,
    AVG(impact_level) as avg_impact,
    AVG(confidence_score) as avg_confidence,
    COUNT(CASE WHEN sentiment_orientation = 3 THEN 1 END) as positive_news,
    COUNT(CASE WHEN sentiment_orientation = 1 THEN 1 END) as negative_news
FROM news_analysis
GROUP BY stock_code, DATE(news_time);

-- 创建视图：多因子综合评分视图
CREATE VIEW multi_factor_analysis_view AS
SELECT 
    mfs.trade_date,
    mfs.stock_code,
    sbi.stock_name,
    mfs.technical_score,
    mfs.capital_score,
    mfs.sentiment_score,
    mfs.news_score,
    mfs.composite_score,
    CASE 
        WHEN mfs.composite_score > 0.8 THEN '强烈买入'
        WHEN mfs.composite_score > 0.6 THEN '建议买入'
        WHEN mfs.composite_score > 0.4 THEN '谨慎观望'
        ELSE '放弃交易'
    END as signal_description,
    mfs.risk_control_passed
FROM multi_factor_scores mfs
LEFT JOIN stock_basic_info sbi ON mfs.stock_code = sbi.stock_code;

-- 创建存储过程：生成多因子评分
DELIMITER //
CREATE PROCEDURE sp_generate_multi_factor_score(
    IN p_stock_code VARCHAR(10),
    IN p_trade_date DATE
)
BEGIN
    DECLARE v_technical_score DECIMAL(8,3);
    DECLARE v_capital_score DECIMAL(8,3);
    DECLARE v_sentiment_score DECIMAL(8,3);
    DECLARE v_news_score DECIMAL(8,3);
    DECLARE v_composite_score DECIMAL(8,3);
    
    -- 获取技术面得分
    SELECT technical_score INTO v_technical_score 
    FROM technical_features 
    WHERE stock_code = p_stock_code AND trade_date = p_trade_date;
    
    -- 获取资金面得分
    SELECT capital_score INTO v_capital_score 
    FROM capital_features 
    WHERE stock_code = p_stock_code AND trade_date = p_trade_date;
    
    -- 获取情绪面得分
    SELECT sentiment_score INTO v_sentiment_score 
    FROM sentiment_features 
    WHERE stock_code = p_stock_code AND trade_date = p_trade_date;
    
    -- 获取新闻面得分（基于当日新闻）
    SELECT AVG(impact_level * confidence_score) * 0.2 INTO v_news_score 
    FROM news_analysis 
    WHERE stock_code = p_stock_code AND DATE(news_time) = p_trade_date;
    
    -- 计算综合评分
    SET v_composite_score = 
        COALESCE(v_technical_score, 0) * 0.3 +
        COALESCE(v_capital_score, 0) * 0.4 +
        COALESCE(v_sentiment_score, 0) * 0.2 +
        COALESCE(v_news_score, 0) * 0.1;
    
    -- 插入或更新多因子评分表
    INSERT INTO multi_factor_scores (
        stock_code, trade_date, technical_score, capital_score, 
        sentiment_score, news_score, composite_score
    ) VALUES (
        p_stock_code, p_trade_date, v_technical_score, v_capital_score,
        v_sentiment_score, v_news_score, v_composite_score
    ) ON DUPLICATE KEY UPDATE
        technical_score = VALUES(technical_score),
        capital_score = VALUES(capital_score),
        sentiment_score = VALUES(sentiment_score),
        news_score = VALUES(news_score),
        composite_score = VALUES(composite_score);
END//
DELIMITER ;

-- 创建用户权限（根据实际需要调整）
CREATE USER IF NOT EXISTS 'stock_analysis'@'%' IDENTIFIED BY 'StockAnalysis123!';
GRANT SELECT, INSERT, UPDATE, DELETE ON stock_limit_up_analysis.* TO 'stock_analysis'@'%';
FLUSH PRIVILEGES;

-- 表结构说明注释
ALTER TABLE stock_basic_info COMMENT = '股票基本信息表：存储股票的基本信息';
ALTER TABLE limit_up_records COMMENT = '涨停记录表：记录每日涨停股票的具体数据';
ALTER TABLE reason_type_dict COMMENT = '原因类型字典表：涨停原因分类字典';
ALTER TABLE limit_up_reasons COMMENT = '涨停原因表：记录每个涨停的具体原因';
ALTER TABLE performance_tracking COMMENT = '后续表现跟踪表：跟踪涨停股票的后续表现';
ALTER TABLE sentiment_data COMMENT = '舆情数据采集表：存储从各平台采集的舆情数据';
ALTER TABLE news_analysis COMMENT = '新闻数据分析表：存储新闻数据及AI分析结果';
ALTER TABLE technical_features COMMENT = '技术面特征表：存储技术面相关的特征数据';
ALTER TABLE capital_features COMMENT = '资金面特征表：存储资金面相关的特征数据';
ALTER TABLE sentiment_features COMMENT = '情绪面特征表：存储情绪面相关的特征数据';
ALTER TABLE multi_factor_scores COMMENT = '多因子评分表：存储多因子综合评分结果';
ALTER TABLE decision_signals COMMENT = '决策信号表：存储生成的交易决策信号';
ALTER TABLE trade_execution COMMENT = '交易执行记录表：存储交易执行的具体记录';

-- 完成提示
SELECT '股票涨停分析数据库表结构创建完成！' as message;