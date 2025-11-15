-- 涨停综合分析视图
CREATE OR REPLACE VIEW limit_up_analysis_view AS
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