-- 股票涨停分析数据库主入口文件
-- 创建数据库和初始化基础表结构

-- 创建数据库
CREATE DATABASE IF NOT EXISTS stock_limit_up_analysis DEFAULT CHARSET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- 使用数据库
USE stock_limit_up_analysis;

-- 设置全局参数
SET GLOBAL event_scheduler = ON;

-- 导入表结构
-- 核心表
SOURCE ./tables/core/01_stock_basic.sql;
SOURCE ./tables/core/02_limit_up_records.sql;
SOURCE ./tables/core/03_reason_types.sql;
SOURCE ./tables/core/04_limit_up_reasons.sql;
SOURCE ./tables/core/05_performance_tracking.sql;

-- 特征数据表
SOURCE ./tables/features/06_sentiment_data.sql;
SOURCE ./tables/features/07_news_analysis.sql;
SOURCE ./tables/features/08_technical_features.sql;
SOURCE ./tables/features/09_capital_features.sql;
SOURCE ./tables/features/10_sentiment_features.sql;

-- 决策系统表
SOURCE ./tables/decision/11_multi_factor_scores.sql;
SOURCE ./tables/decision/12_decision_signals.sql;
SOURCE ./tables/decision/13_trade_execution.sql;

-- 导入视图
SOURCE ./views/views_limit_up_analysis.sql;
SOURCE ./views/views_continuous_limit_up.sql;
SOURCE ./views/views_sentiment_heat.sql;
SOURCE ./views/views_news_impact.sql;
SOURCE ./views/views_multi_factor.sql;

-- 导入存储过程
SOURCE ./procedures/sp_add_limit_up_record.sql;
SOURCE ./procedures/sp_generate_multi_factor_score.sql;

-- 导入事件
SOURCE ./events/event_daily_data_cleanup.sql;

-- 导入权限
SOURCE ./permissions/user_permissions.sql;

-- 完成提示
SELECT '股票涨停分析数据库结构创建完成！' as message;
SELECT '数据库名称: stock_limit_up_analysis' as info;
SELECT '创建时间: ' as time, NOW() as current_time;

-- 显示表数量统计
SELECT 
    COUNT(*) as total_tables,
    (SELECT COUNT(*) FROM INFORMATION_SCHEMA.VIEWS WHERE TABLE_SCHEMA = 'stock_limit_up_analysis') as total_views,
    (SELECT COUNT(*) FROM INFORMATION_SCHEMA.ROUTINES WHERE ROUTINE_SCHEMA = 'stock_limit_up_analysis') as total_routines
FROM INFORMATION_SCHEMA.TABLES 
WHERE TABLE_SCHEMA = 'stock_limit_up_analysis' 
AND TABLE_TYPE = 'BASE TABLE';