-- 存储过程：生成多因子评分
DELIMITER //
CREATE PROCEDURE IF NOT EXISTS sp_generate_multi_factor_score(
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