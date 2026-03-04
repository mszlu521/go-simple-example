-- 问题反馈表
CREATE TABLE IF NOT EXISTS `feedback` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    `user_id` BIGINT UNSIGNED NOT NULL COMMENT '用户ID',
    `type` VARCHAR(20) NOT NULL DEFAULT 'bug' COMMENT '反馈类型: bug(功能异常), feature(功能建议), other(其他)',
    `content` TEXT NOT NULL COMMENT '反馈内容',
    `contact` VARCHAR(100) DEFAULT NULL COMMENT '联系方式(选填)',
    `images` TEXT COMMENT '截图URLs(JSON数组)',
    `status` TINYINT NOT NULL DEFAULT 0 COMMENT '状态: 0-待处理, 1-处理中, 2-已解决, 3-已忽略',
    `reply` TEXT COMMENT '回复内容',
    `device_info` VARCHAR(500) DEFAULT NULL COMMENT '设备信息',
    `app_version` VARCHAR(20) DEFAULT NULL COMMENT '小程序版本',
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `idx_user_id` (`user_id`),
    KEY `idx_status` (`status`),
    KEY `idx_type` (`type`),
    KEY `idx_created_at` (`created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='问题反馈表';
