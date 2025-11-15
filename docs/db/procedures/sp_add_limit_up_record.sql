-- 存储过程：添加涨停记录
DELIMITER //
CREATE PROCEDURE IF NOT EXISTS sp_add_limit_up_record(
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