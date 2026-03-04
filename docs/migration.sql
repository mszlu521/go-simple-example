-- 数据同步优化 - 添加唯一约束
-- 执行此迁移前请备份数据

-- 1. 清理可能存在的重复数据（保留最新的一条）
-- Tasks 表
DELETE t1 FROM tasks t1
INNER JOIN tasks t2 
WHERE t1.id < t2.id 
AND t1.user_id = t2.user_id 
AND t1.task_id = t2.task_id;

-- WeeklyPlans 表  
DELETE t1 FROM weekly_plans t1
INNER JOIN weekly_plans t2 
WHERE t1.id < t2.id 
AND t1.user_id = t2.user_id 
AND t1.plan_id = t2.plan_id;

-- Rewards 表
DELETE t1 FROM rewards t1
INNER JOIN rewards t2 
WHERE t1.id < t2.id 
AND t1.user_id = t2.user_id 
AND t1.reward_id = t2.reward_id;

-- Achievements 表
DELETE t1 FROM achievements t1
INNER JOIN achievements t2 
WHERE t1.id < t2.id 
AND t1.user_id = t2.user_id 
AND t1.achievement_id = t2.achievement_id;

-- 2. 添加唯一约束
ALTER TABLE `tasks` ADD UNIQUE KEY `uk_user_task` (`user_id`, `task_id`);
ALTER TABLE `weekly_plans` ADD UNIQUE KEY `uk_user_plan` (`user_id`, `plan_id`);
ALTER TABLE `rewards` ADD UNIQUE KEY `uk_user_reward` (`user_id`, `reward_id`);
ALTER TABLE `achievements` ADD UNIQUE KEY `uk_user_achievement` (`user_id`, `achievement_id`);

-- 3. 添加复合索引优化查询
ALTER TABLE `tasks` ADD KEY `idx_user_updated` (`user_id`, `updated_at`);
ALTER TABLE `weekly_plans` ADD KEY `idx_user_updated` (`user_id`, `updated_at`);
