-- 新闻影响分析视图
CREATE OR REPLACE VIEW news_impact_analysis_view AS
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