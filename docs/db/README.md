# 股票涨停分析数据库结构

## 📁 文件结构说明

### 1. 主文件
- `main.sql` - 主入口文件，包含数据库创建和所有表结构
- `deploy.sh` - 数据库部署脚本

### 2. 表定义文件
- `tables/core/` - 核心表结构
  - `01_stock_basic.sql` - 股票基本信息表
  - `02_limit_up_records.sql` - 涨停记录表
  - `03_reason_types.sql` - 原因类型字典表
  - `04_limit_up_reasons.sql` - 涨停原因表
  - `05_performance_tracking.sql` - 表现跟踪表

- `tables/features/` - 特征数据表
  - `06_sentiment_data.sql` - 舆情数据采集表
  - `07_news_analysis.sql` - 新闻数据分析表
  - `08_technical_features.sql` - 技术面特征表
  - `09_capital_features.sql` - 资金面特征表
  - `10_sentiment_features.sql` - 情绪面特征表

- `tables/decision/` - 决策系统表
  - `11_multi_factor_scores.sql` - 多因子评分表
  - `12_decision_signals.sql` - 决策信号表
  - `13_trade_execution.sql` - 交易执行记录表

### 3. 视图文件
- `views/` - 分析视图
  - `views_limit_up_analysis.sql` - 涨停分析视图
  - `views_continuous_limit_up.sql` - 连板跟踪视图
  - `views_sentiment_heat.sql` - 舆情热度视图
  - `views_news_impact.sql` - 新闻影响视图
  - `views_multi_factor.sql` - 多因子分析视图

### 4. 存储过程和函数
- `procedures/` - 存储过程
  - `sp_add_limit_up_record.sql` - 添加涨停记录
  - `sp_generate_multi_factor_score.sql` - 生成多因子评分

### 5. 事件和权限
- `events/` - 定时事件
  - `event_daily_data_cleanup.sql` - 每日数据清理

- `permissions/` - 权限管理
  - `user_permissions.sql` - 用户权限设置

## 🚀 部署指南

### 1. 快速部署
```bash
# 运行部署脚本
./deploy.sh
```

### 2. 分步部署
```bash
# 1. 创建数据库
mysql -u root -p < main.sql

# 2. 执行表结构
mysql -u root -p stock_limit_up_analysis < tables/core/*.sql
mysql -u root -p stock_limit_up_analysis < tables/features/*.sql
mysql -u root -p stock_limit_up_analysis < tables/decision/*.sql

# 3. 创建视图
mysql -u root -p stock_limit_up_analysis < views/*.sql

# 4. 创建存储过程
mysql -u root -p stock_limit_up_analysis < procedures/*.sql

# 5. 设置事件和权限
mysql -u root -p stock_limit_up_analysis < events/*.sql
mysql -u root -p stock_limit_up_analysis < permissions/*.sql
```

## 🔧 数据库配置

### 性能优化建议
```sql
-- 设置适当的缓冲区大小
SET GLOBAL innodb_buffer_pool_size = 2G;
SET GLOBAL innodb_log_file_size = 256M;

-- 启用查询缓存（可选）
SET GLOBAL query_cache_size = 128M;
```

### 监控指标
- 数据量：预计每年增长约500GB
- 并发连接：支持50-100个并发连接
- 查询性能：关键查询响应时间<1秒

## 📊 数据生命周期

### 数据保留策略
- 行情数据：保留2年
- 舆情数据：保留1年  
- 新闻数据：保留6个月
- 交易记录：永久保存

### 自动清理
- 每日凌晨自动清理过期数据
- 保留核心业务数据的完整性