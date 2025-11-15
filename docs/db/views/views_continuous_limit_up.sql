-- 连板股票跟踪视图
CREATE OR REPLACE VIEW continuous_limit_up_view AS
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