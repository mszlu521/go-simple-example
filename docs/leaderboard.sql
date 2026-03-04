-- 排行榜数据表
-- 用于存储日榜、周榜、总榜的排名数据

CREATE TABLE IF NOT EXISTS `leaderboards` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `user_id` bigint unsigned NOT NULL COMMENT '用户ID',
  `rank_type` varchar(20) NOT NULL COMMENT '榜单类型: daily(日榜), weekly(周榜), total(总榜)',
  `rank_date` varchar(20) NOT NULL COMMENT '榜单日期标识: 日榜-2024-01-01, 周榜-2024-W01, 总榜-all',
  `score` int NOT NULL DEFAULT '0' COMMENT '排行榜积分',
  `checkin_count` int NOT NULL DEFAULT '0' COMMENT '打卡次数',
  `streak_days` int NOT NULL DEFAULT '0' COMMENT '连续打卡天数',
  `rank` int NOT NULL DEFAULT '0' COMMENT '排名(可定时更新)',
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  PRIMARY KEY (`id`),
  UNIQUE KEY `idx_user_type_date` (`user_id`, `rank_type`, `rank_date`) USING BTREE COMMENT '用户+类型+日期唯一索引',
  KEY `idx_rank_type_date_score` (`rank_type`, `rank_date`, `score`) USING BTREE COMMENT '榜单查询索引',
  KEY `idx_updated_at` (`updated_at`) USING BTREE COMMENT '更新时间索引'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='排行榜表';

-- 初始化说明：
-- 1. 日榜数据每天自动创建，rank_date格式为 'YYYY-MM-DD'
-- 2. 周榜数据每周自动创建，rank_date格式为 'YYYY-WNN' (如 2024-W01)
-- 3. 总榜数据rank_date固定为 'all'

-- 查询示例：
-- 获取今日榜单前100名
-- SELECT l.*, u.nick_name, u.avatar_url, ud.level 
-- FROM leaderboards l
-- LEFT JOIN users u ON u.id = l.user_id
-- LEFT JOIN user_data ud ON ud.user_id = l.user_id
-- WHERE l.rank_type = 'daily' AND l.rank_date = '2024-01-01'
-- ORDER BY l.score DESC
-- LIMIT 100;

-- 获取用户当前排名
-- SELECT COUNT(*) + 1 as rank 
-- FROM leaderboards 
-- WHERE rank_type = 'daily' 
--   AND rank_date = '2024-01-01' 
--   AND score > (SELECT score FROM leaderboards WHERE user_id = ? AND rank_type = 'daily' AND rank_date = '2024-01-01');

-- 清理过期数据（保留最近30天日榜，最近12周周榜）
-- DELETE FROM leaderboards 
-- WHERE (rank_type = 'daily' AND rank_date < DATE_FORMAT(DATE_SUB(NOW(), INTERVAL 30 DAY), '%Y-%m-%d'))
--    OR (rank_type = 'weekly' AND rank_date < CONCAT(YEAR(DATE_SUB(NOW(), INTERVAL 12 WEEK)), '-W', LPAD(WEEK(DATE_SUB(NOW(), INTERVAL 12 WEEK)), 2, '0')));
