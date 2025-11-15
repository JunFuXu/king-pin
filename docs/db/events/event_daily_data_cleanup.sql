-- 事件：每日数据清理（保留2年数据）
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
    
    -- 删除1年前的舆情数据
    DELETE FROM sentiment_data WHERE collect_time < DATE_SUB(CURDATE(), INTERVAL 1 YEAR);
    
    -- 删除6个月前的新闻数据
    DELETE FROM news_analysis WHERE news_time < DATE_SUB(CURDATE(), INTERVAL 6 MONTH);
END//
DELIMITER ;