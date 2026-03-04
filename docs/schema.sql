-- 小学生打卡自律小程序 - 数据库Schema
-- 数据库: clock
-- 字符集: utf8mb4

CREATE DATABASE IF NOT EXISTS `clock` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

USE `clock`;

-- 用户表
CREATE TABLE IF NOT EXISTS `users` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    `open_id` VARCHAR(100) NOT NULL COMMENT '微信OpenID',
    `union_id` VARCHAR(100) DEFAULT NULL COMMENT '微信UnionID',
    `nick_name` VARCHAR(100) DEFAULT NULL COMMENT '用户昵称',
    `avatar_url` VARCHAR(500) DEFAULT NULL COMMENT '头像URL',
    `is_vip` TINYINT(1) NOT NULL DEFAULT 0 COMMENT '是否VIP',
    `vip_expire_at` DATETIME DEFAULT NULL COMMENT 'VIP过期时间',
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    `deleted_at` DATETIME DEFAULT NULL,
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_open_id` (`open_id`),
    KEY `idx_deleted_at` (`deleted_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='用户表';

-- 用户数据表
CREATE TABLE IF NOT EXISTS `user_data` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    `user_id` BIGINT UNSIGNED NOT NULL COMMENT '用户ID',
    `points` INT NOT NULL DEFAULT 0 COMMENT '积分',
    `stars` INT NOT NULL DEFAULT 0 COMMENT '星星',
    `level` INT NOT NULL DEFAULT 1 COMMENT '等级',
    `level_name` VARCHAR(50) NOT NULL DEFAULT '打卡新手' COMMENT '等级名称',
    `total_checkins` INT NOT NULL DEFAULT 0 COMMENT '总打卡次数',
    `streak_days` INT NOT NULL DEFAULT 0 COMMENT '连续打卡天数',
    `unlocked_achievements` TEXT COMMENT '已解锁成就ID JSON数组',
    `redeemed_rewards` TEXT COMMENT '已兑换奖励 JSON数组',
    `tag_checkins` TEXT COMMENT '标签打卡统计 JSON对象',
    `early_checkins` TEXT COMMENT '早起打卡统计 JSON对象',
    `perfect_streak` INT NOT NULL DEFAULT 0 COMMENT '连续完美打卡天数',
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_user_id` (`user_id`),
    KEY `idx_user_id` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='用户数据表';

-- 每日任务表
CREATE TABLE IF NOT EXISTS `tasks` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    `user_id` BIGINT UNSIGNED NOT NULL COMMENT '用户ID',
    `task_id` VARCHAR(50) NOT NULL COMMENT '前端任务ID',
    `name` VARCHAR(100) NOT NULL COMMENT '任务名称',
    `icon` VARCHAR(20) NOT NULL DEFAULT '📋' COMMENT '图标',
    `color` VARCHAR(20) NOT NULL DEFAULT '#FF6B6B' COMMENT '颜色',
    `target_days` INT NOT NULL DEFAULT 21 COMMENT '目标天数',
    `completed_dates` TEXT COMMENT '已完成日期 JSON数组 ["2024-01-01", ...]',
    `create_time` BIGINT NOT NULL COMMENT '创建时间戳',
    `type` VARCHAR(20) NOT NULL DEFAULT 'daily' COMMENT '任务类型: daily/weekly',
    `sort` INT NOT NULL DEFAULT 0 COMMENT '排序',
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `idx_user_id` (`user_id`),
    KEY `idx_user_task` (`user_id`, `task_id`),
    KEY `idx_sort` (`sort`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='每日任务表';

-- 每周计划表
CREATE TABLE IF NOT EXISTS `weekly_plans` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    `user_id` BIGINT UNSIGNED NOT NULL COMMENT '用户ID',
    `plan_id` VARCHAR(50) NOT NULL COMMENT '计划ID: w0_1, w1_2等',
    `day_of_week` TINYINT NOT NULL COMMENT '星期几 0-6',
    `name` VARCHAR(100) NOT NULL COMMENT '计划名称',
    `icon` VARCHAR(20) NOT NULL DEFAULT '📋' COMMENT '图标',
    `color` VARCHAR(20) NOT NULL DEFAULT '#FF6B6B' COMMENT '颜色',
    `enable_time` TINYINT(1) NOT NULL DEFAULT 0 COMMENT '是否启用时间',
    `start_time` VARCHAR(10) DEFAULT NULL COMMENT '开始时间',
    `duration` INT DEFAULT 30 COMMENT '持续时间(分钟)',
    `sort` INT NOT NULL DEFAULT 0 COMMENT '排序',
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `idx_user_id` (`user_id`),
    KEY `idx_user_plan` (`user_id`, `plan_id`),
    KEY `idx_day_sort` (`day_of_week`, `sort`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='每周计划表';

-- 每周打卡记录表
CREATE TABLE IF NOT EXISTS `weekly_checkins` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    `user_id` BIGINT UNSIGNED NOT NULL COMMENT '用户ID',
    `plan_id` VARCHAR(50) NOT NULL COMMENT '计划ID',
    `dates` TEXT COMMENT '打卡日期 JSON数组 ["2024-01-01", ...]',
    `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_user_plan` (`user_id`, `plan_id`),
    KEY `idx_user_id` (`user_id`),
    KEY `idx_plan_id` (`plan_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='每周打卡记录表';

-- 宠物数据表
CREATE TABLE IF NOT EXISTS `pet_data` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    `user_id` BIGINT UNSIGNED NOT NULL COMMENT '用户ID',
    `name` VARCHAR(50) NOT NULL DEFAULT '小打卡' COMMENT '宠物名称',
    `stage` INT NOT NULL DEFAULT 1 COMMENT '当前阶段 1-7',
    `growth_days` INT NOT NULL DEFAULT 0 COMMENT '累计活跃打卡天数',
    `bond_value` INT NOT NULL DEFAULT 0 COMMENT '羁绊值',
    `bond_level` VARCHAR(20) NOT NULL DEFAULT 'stranger' COMMENT '羁绊等级',
    `personality` VARCHAR(20) NOT NULL DEFAULT 'curious' COMMENT '性格类型',
    `create_time` BIGINT NOT NULL COMMENT '创建时间戳',
    `last_visit` BIGINT NOT NULL COMMENT '最后访问时间戳',
    `last_checkin` BIGINT DEFAULT NULL COMMENT '最后打卡时间戳',
    `daily_interactions` TEXT COMMENT '每日互动 JSON对象',
    `last_interaction_date` VARCHAR(20) DEFAULT NULL COMMENT '最后互动日期',
    `unlocked` TEXT COMMENT '解锁内容 JSON对象',
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_user_id` (`user_id`),
    KEY `idx_user_id` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='宠物数据表';

-- 宠物收集表
CREATE TABLE IF NOT EXISTS `pet_collections` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    `user_id` BIGINT UNSIGNED NOT NULL COMMENT '用户ID',
    `fragments` TEXT COMMENT '碎片 JSON数组',
    `treasures` TEXT COMMENT '宝藏 JSON数组',
    `memories` TEXT COMMENT '回忆 JSON数组',
    `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_user_id` (`user_id`),
    KEY `idx_user_id` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='宠物收集表';

-- 宠物故事表
CREATE TABLE IF NOT EXISTS `pet_stories` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    `user_id` BIGINT UNSIGNED NOT NULL COMMENT '用户ID',
    `stories` TEXT COMMENT '故事 JSON数组',
    `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_user_id` (`user_id`),
    KEY `idx_user_id` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='宠物故事表';

-- 宠物里程碑表
CREATE TABLE IF NOT EXISTS `pet_milestones` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    `user_id` BIGINT UNSIGNED NOT NULL COMMENT '用户ID',
    `reached` TEXT COMMENT '已达成里程碑 JSON数组',
    `claimed` TEXT COMMENT '已领取里程碑 JSON数组',
    `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_user_id` (`user_id`),
    KEY `idx_user_id` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='宠物里程碑表';

-- 奖励配置表
CREATE TABLE IF NOT EXISTS `rewards` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    `user_id` BIGINT UNSIGNED NOT NULL COMMENT '用户ID',
    `reward_id` VARCHAR(50) NOT NULL COMMENT '奖励ID: r1, vr1等',
    `name` VARCHAR(100) NOT NULL COMMENT '奖励名称',
    `icon` VARCHAR(20) NOT NULL DEFAULT '🎁' COMMENT '图标',
    `cost` INT NOT NULL DEFAULT 0 COMMENT '所需星星',
    `desc` VARCHAR(200) DEFAULT NULL COMMENT '描述',
    `vip_only` TINYINT(1) NOT NULL DEFAULT 0 COMMENT '是否VIP专属',
    `sort` INT NOT NULL DEFAULT 0 COMMENT '排序',
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `idx_user_id` (`user_id`),
    KEY `idx_user_reward` (`user_id`, `reward_id`),
    KEY `idx_sort` (`sort`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='奖励配置表';

-- 成就配置表
CREATE TABLE IF NOT EXISTS `achievements` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    `user_id` BIGINT UNSIGNED NOT NULL COMMENT '用户ID',
    `achievement_id` VARCHAR(50) NOT NULL COMMENT '成就ID: streak_3, total_10等',
    `name` VARCHAR(100) NOT NULL COMMENT '成就名称',
    `desc` VARCHAR(200) NOT NULL COMMENT '成就描述',
    `icon` VARCHAR(20) NOT NULL DEFAULT '🏆' COMMENT '图标',
    `condition` TEXT COMMENT '解锁条件 JSON对象',
    `reward` TEXT COMMENT '奖励 JSON对象',
    `vip_only` TINYINT(1) NOT NULL DEFAULT 0 COMMENT '是否VIP专属',
    `sort` INT NOT NULL DEFAULT 0 COMMENT '排序',
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `idx_user_id` (`user_id`),
    KEY `idx_user_achievement` (`user_id`, `achievement_id`),
    KEY `idx_sort` (`sort`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='成就配置表';

-- 数据同步记录表
CREATE TABLE IF NOT EXISTS `sync_records` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    `user_id` BIGINT UNSIGNED NOT NULL COMMENT '用户ID',
    `device_id` VARCHAR(100) NOT NULL COMMENT '设备ID',
    `last_sync_at` BIGINT NOT NULL COMMENT '最后同步时间戳',
    `data_version` INT NOT NULL DEFAULT 0 COMMENT '数据版本号',
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_user_device` (`user_id`, `device_id`),
    KEY `idx_user_id` (`user_id`),
    KEY `idx_device_id` (`device_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='数据同步记录表';

-- VIP订单表
CREATE TABLE IF NOT EXISTS `vip_orders` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    `user_id` BIGINT UNSIGNED NOT NULL COMMENT '用户ID',
    `order_id` VARCHAR(100) NOT NULL COMMENT '订单号',
    `amount` INT NOT NULL COMMENT '支付金额，单位分',
    `months` INT NOT NULL DEFAULT 12 COMMENT '购买月数',
    `pay_method` VARCHAR(20) NOT NULL DEFAULT 'wxpay' COMMENT '支付方式: wxpay-微信支付',
    `status` TINYINT NOT NULL DEFAULT 0 COMMENT '状态: 0-待支付, 1-支付成功, 2-支付失败, 3-已关闭',
    `pay_time` DATETIME DEFAULT NULL COMMENT '支付时间',
    `expire_at` DATETIME NOT NULL COMMENT 'VIP过期时间',
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_order_id` (`order_id`),
    KEY `idx_user_id` (`user_id`),
    KEY `idx_status` (`status`),
    KEY `idx_created_at` (`created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='VIP订单表';

-- 添加外键约束（可选）
-- ALTER TABLE `user_data` ADD CONSTRAINT `fk_user_data_user` FOREIGN KEY (`user_id`) REFERENCES `users`(`id`) ON DELETE CASCADE;
-- ALTER TABLE `tasks` ADD CONSTRAINT `fk_tasks_user` FOREIGN KEY (`user_id`) REFERENCES `users`(`id`) ON DELETE CASCADE;
-- ALTER TABLE `weekly_plans` ADD CONSTRAINT `fk_weekly_plans_user` FOREIGN KEY (`user_id`) REFERENCES `users`(`id`) ON DELETE CASCADE;
-- ALTER TABLE `weekly_checkins` ADD CONSTRAINT `fk_weekly_checkins_user` FOREIGN KEY (`user_id`) REFERENCES `users`(`id`) ON DELETE CASCADE;
-- ALTER TABLE `pet_data` ADD CONSTRAINT `fk_pet_data_user` FOREIGN KEY (`user_id`) REFERENCES `users`(`id`) ON DELETE CASCADE;
-- ALTER TABLE `pet_collections` ADD CONSTRAINT `fk_pet_collections_user` FOREIGN KEY (`user_id`) REFERENCES `users`(`id`) ON DELETE CASCADE;
-- ALTER TABLE `pet_stories` ADD CONSTRAINT `fk_pet_stories_user` FOREIGN KEY (`user_id`) REFERENCES `users`(`id`) ON DELETE CASCADE;
-- ALTER TABLE `pet_milestones` ADD CONSTRAINT `fk_pet_milestones_user` FOREIGN KEY (`user_id`) REFERENCES `users`(`id`) ON DELETE CASCADE;
-- ALTER TABLE `rewards` ADD CONSTRAINT `fk_rewards_user` FOREIGN KEY (`user_id`) REFERENCES `users`(`id`) ON DELETE CASCADE;
-- ALTER TABLE `achievements` ADD CONSTRAINT `fk_achievements_user` FOREIGN KEY (`user_id`) REFERENCES `users`(`id`) ON DELETE CASCADE;
-- ALTER TABLE `sync_records` ADD CONSTRAINT `fk_sync_records_user` FOREIGN KEY (`user_id`) REFERENCES `users`(`id`) ON DELETE CASCADE;
