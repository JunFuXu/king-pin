-- 用户权限设置
-- 创建应用程序用户
CREATE USER IF NOT EXISTS 'stock_analysis'@'%' IDENTIFIED BY 'StockAnalysis123!';

-- 授予数据库权限
GRANT SELECT, INSERT, UPDATE, DELETE ON stock_limit_up_analysis.* TO 'stock_analysis'@'%';

-- 创建只读用户（用于数据分析）
CREATE USER IF NOT EXISTS 'stock_readonly'@'%' IDENTIFIED BY 'ReadOnly123!';
GRANT SELECT ON stock_limit_up_analysis.* TO 'stock_readonly'@'%';

-- 刷新权限
FLUSH PRIVILEGES;

-- 显示用户权限
SELECT 
    user, 
    host, 
    db, 
    command 
FROM mysql.user 
WHERE user LIKE 'stock_%';