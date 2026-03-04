-- ============================================
-- 测试数据清理脚本
-- 用于清空所有业务数据，保留用户登录信息
-- 警告：生产环境请勿执行！
-- ============================================

USE `clock`;

-- 禁用外键检查（如果有外键约束的话）
SET FOREIGN_KEY_CHECKS = 0;

-- 清空业务数据表（按依赖顺序）
-- 先清空子表，再清空父表

-- 1. 数据同步记录
TRUNCATE TABLE `sync_records`;

-- 2. 每周打卡记录
TRUNCATE TABLE `weekly_checkins`;

-- 3. 每周计划
TRUNCATE TABLE `weekly_plans`;

-- 4. 每日任务
TRUNCATE TABLE `tasks`;

-- 5. 成就配置
TRUNCATE TABLE `achievements`;

-- 6. 奖励配置
TRUNCATE TABLE `rewards`;

-- 7. 宠物里程碑
TRUNCATE TABLE `pet_milestones`;

-- 8. 宠物故事
TRUNCATE TABLE `pet_stories`;

-- 9. 宠物收集
TRUNCATE TABLE `pet_collections`;

-- 10. 宠物数据
TRUNCATE TABLE `pet_data`;

-- 11. 用户数据
TRUNCATE TABLE `user_data`;

-- 12. VIP 订单（可选：如需保留订单记录请注释掉）
-- TRUNCATE TABLE `vip_orders`;

-- 启用外键检查
SET FOREIGN_KEY_CHECKS = 1;

-- ============================================
-- 可选：完全重置（包括用户登录信息）
-- 如需完全清空所有数据，取消下面注释
-- ============================================
-- TRUNCATE TABLE `users`;

SELECT '所有业务数据已清空' AS result;

-- 查看剩余数据（users表）
SELECT CONCAT('users表剩余记录数: ', COUNT(*)) AS info FROM `users`;
