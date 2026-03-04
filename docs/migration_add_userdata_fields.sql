-- user_data 表字段添加迁移
-- 添加 pet_exp 和 pending_rewards 字段

ALTER TABLE `user_data`
ADD COLUMN `pet_exp` INT NOT NULL DEFAULT 0 COMMENT '宠物经验值' AFTER `perfect_streak`,
ADD COLUMN `pending_rewards` TEXT COMMENT '延迟奖励 JSON对象，按日期存储' AFTER `pet_exp`;

-- 添加索引
ALTER TABLE `user_data` ADD KEY `idx_points` (`points`);
ALTER TABLE `user_data` ADD KEY `idx_stars` (`stars`);
