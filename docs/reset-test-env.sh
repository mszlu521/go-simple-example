#!/bin/bash
# ============================================
# 测试环境重置脚本
# 一键清空数据并重新应用迁移
# ============================================

# 数据库配置
DB_HOST="localhost"
DB_PORT="3306"
DB_USER="root"
DB_PASS=""  # 如果有密码请修改
DB_NAME="clock"

# 脚本所在目录
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "=========================================="
echo "  测试环境数据重置工具"
echo "=========================================="
echo ""

# 检查 MySQL 是否可用
if ! command -v mysql &> /dev/null; then
    echo "错误：未找到 mysql 命令，请确保 MySQL 客户端已安装"
    exit 1
fi

# 确认操作
echo "警告：此操作将清空 ${DB_NAME} 数据库中的所有业务数据！"
echo "保留：用户登录信息（users表）"
echo ""
read -p "确定要继续吗？(yes/no): " confirm

if [ "$confirm" != "yes" ]; then
    echo "操作已取消"
    exit 0
fi

echo ""
echo "正在执行数据清理..."

# 构建连接字符串
if [ -z "$DB_PASS" ]; then
    MYSQL_CMD="mysql -h ${DB_HOST} -P ${DB_PORT} -u ${DB_USER}"
else
    MYSQL_CMD="mysql -h ${DB_HOST} -P ${DB_PORT} -u ${DB_USER} -p${DB_PASS}"
fi

# 1. 清空测试数据
echo "[1/2] 清空业务数据..."
${MYSQL_CMD} ${DB_NAME} < "${SCRIPT_DIR}/clear-test-data.sql"

if [ $? -ne 0 ]; then
    echo "错误：清空数据失败"
    exit 1
fi

echo "✓ 数据清空完成"
echo ""

# 2. 应用迁移（添加唯一约束）
echo "[2/2] 应用数据库迁移（唯一约束）..."
${MYSQL_CMD} ${DB_NAME} < "${SCRIPT_DIR}/migration.sql"

if [ $? -ne 0 ]; then
    echo "错误：应用迁移失败"
    exit 1
fi

echo "✓ 迁移应用完成"
echo ""

echo "=========================================="
echo "  测试环境重置完成！"
echo "=========================================="
echo ""
echo "接下来："
echo "1. 确保后端服务已重启（加载最新代码）"
echo "2. 在小程序中测试登录和数据同步功能"
echo ""

# 显示当前数据状态
echo "当前数据库状态："
${MYSQL_CMD} ${DB_NAME} -e "
SELECT 'users' as table_name, COUNT(*) as count FROM users
UNION ALL
SELECT 'user_data', COUNT(*) FROM user_data
UNION ALL
SELECT 'tasks', COUNT(*) FROM tasks
UNION ALL
SELECT 'weekly_plans', COUNT(*) FROM weekly_plans
UNION ALL
SELECT 'rewards', COUNT(*) FROM rewards
UNION ALL
SELECT 'achievements', COUNT(*) FROM achievements;
"
