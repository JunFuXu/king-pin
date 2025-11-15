-- 舆情热度分析视图
CREATE OR REPLACE VIEW sentiment_heat_analysis_view AS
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