-- 多因子综合评分视图
CREATE OR REPLACE VIEW multi_factor_analysis_view AS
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