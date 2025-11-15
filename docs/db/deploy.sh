#!/bin/bash

# 股票涨停分析数据库部署脚本
# 用法: ./deploy.sh [数据库用户名] [数据库密码]

echo "🚀 开始部署股票涨停分析数据库..."

# 设置默认数据库用户名和密码
DB_USER=${1:-root}
DB_PASS=${2:-}

# 检查MySQL是否运行
if ! pgrep mysql > /dev/null; then
    echo "❌ MySQL服务未启动，请先启动MySQL服务"
    exit 1
fi

# 检查数据库连接
echo "🔍 检查数据库连接..."
if mysql -u "$DB_USER" ${DB_PASS:+-p$DB_PASS} -e "SELECT 1" > /dev/null 2>&1; then
    echo "✅ 数据库连接正常"
else
    echo "❌ 数据库连接失败，请检查用户名和密码"
    exit 1
fi

# 备份现有数据库（如果存在）
echo "📦 备份现有数据库..."
if mysql -u "$DB_USER" ${DB_PASS:+-p$DB_PASS} -e "SHOW DATABASES LIKE 'stock_limit_up_analysis'" | grep -q "stock_limit_up_analysis"; then
    BACKUP_FILE="backup_stock_limit_up_analysis_$(date +%Y%m%d_%H%M%S).sql"
    mysqldump -u "$DB_USER" ${DB_PASS:+-p$DB_PASS} stock_limit_up_analysis > "$BACKUP_FILE"
    echo "✅ 数据库已备份到: $BACKUP_FILE"
fi

# 删除现有数据库
echo "🗑️ 清理现有数据库..."
mysql -u "$DB_USER" ${DB_PASS:+-p$DB_PASS} -e "DROP DATABASE IF EXISTS stock_limit_up_analysis"

# 创建新数据库
echo "📚 创建数据库结构..."
mysql -u "$DB_USER" ${DB_PASS:+-p$DB_PASS} < main.sql

# 检查部署结果
echo "🔍 验证部署结果..."
mysql -u "$DB_USER" ${DB_PASS:+-p$DB_PASS} stock_limit_up_analysis -e "
    SELECT 
        COUNT(*) as total_tables,
        (SELECT COUNT(*) FROM INFORMATION_SCHEMA.VIEWS WHERE TABLE_SCHEMA = 'stock_limit_up_analysis') as total_views,
        (SELECT COUNT(*) FROM INFORMATION_SCHEMA.ROUTINES WHERE ROUTINE_SCHEMA = 'stock_limit_up_analysis') as total_routines
    FROM INFORMATION_SCHEMA.TABLES 
    WHERE TABLE_SCHEMA = 'stock_limit_up_analysis' 
    AND TABLE_TYPE = 'BASE TABLE';
"

echo ""
echo "🎉 数据库部署完成！"
echo "📊 数据库信息:"
echo "   名称: stock_limit_up_analysis"
echo "   用户: stock_analysis / stock_readonly"
echo "   时间: $(date)"

echo ""
echo "📖 使用说明:"
echo "   1. 连接数据库: mysql -u stock_analysis -p stock_limit_up_analysis"
echo "   2. 查看表结构: DESC 表名;"
echo "   3. 查询数据: SELECT * FROM 表名 LIMIT 5;"
echo ""
echo "🔧 后续操作:"
echo "   - 配置数据采集程序连接此数据库"
echo "   - 设置定时任务更新数据"
echo "   - 配置监控和告警"