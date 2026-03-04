# 数据同步方案优化建议

## 当前方案问题

| 问题 | 原因 | 影响 |
|------|------|------|
| 数据重复 | 缺少唯一约束 + 逐条查询判断 | 数据库重复记录 |
| 同步超时 | 全量数据 + 逐条插入 + 同步阻塞 | 超时失败 |
| 效率低 | N次数据库往返 + 大量数据传输 | 用户体验差 |

## 推荐方案：增量同步 + 批量操作

### 1. 数据库层：添加唯一约束

```sql
-- tasks 表添加唯一约束
ALTER TABLE `tasks` ADD UNIQUE KEY `uk_user_task` (`user_id`, `task_id`);

-- weekly_plans 表添加唯一约束
ALTER TABLE `weekly_plans` ADD UNIQUE KEY `uk_user_plan` (`user_id`, `plan_id`);

-- rewards 表添加唯一约束
ALTER TABLE `rewards` ADD UNIQUE KEY `uk_user_reward` (`user_id`, `reward_id`);

-- achievements 表添加唯一约束
ALTER TABLE `achievements` ADD UNIQUE KEY `uk_user_achievement` (`user_id`, `achievement_id`);
```

### 2. 后端层：批量 Upsert

使用 MySQL `INSERT ... ON DUPLICATE KEY UPDATE` 或 GORM 的 `Clauses(clause.OnConflict{UpdateAll: true})`

```go
// 批量保存任务，一条 SQL
db.Clauses(clause.OnConflict{
    Columns:   []clause.Column{{Name: "user_id"}, {Name: "task_id"}},
    UpdateAll: true,
}).Create(&tasks)
```

### 3. 增量同步方案

只同步**变更的数据**，而不是全量：

```
请求: {
    "lastSyncAt": 1700000000000,  // 上次同步时间戳
    "dataVersion": 5,              // 本地数据版本
    "changes": {
        "tasks": [{...}],          // 只传修改过的任务
        "userData": {...}          // 只传修改过的用户数据
    }
}

响应: {
    "serverTime": 1700001000000,
    "dataVersion": 6,
    "changes": {
        // 只返回服务器更新的数据
    }
}
```

### 4. 异步保存

```go
// 接收请求后立即返回成功
// 后台异步保存数据到数据库
go func() {
    saveDataToDB(userID, req)
}()
```

## 快速修复方案（立即生效）

如果不想大改，可以先做以下优化：

1. **添加数据库唯一约束**（立即阻止重复数据）
2. **使用事务批量保存**（减少往返次数）
3. **优化查询逻辑**（先查所有，内存中匹配）

## 实现建议

考虑到小程序数据量不大（单个用户数据 < 1MB），推荐采用：

**方案A - 简单优化版（推荐）**
- 添加唯一约束
- 批量 Upsert 代替逐条保存
- 保持全量同步，但优化保存逻辑

**方案B - 完整优化版**
- 增量同步
- 分片上传（大任务列表分批次）
- 后台异步保存

建议先实施方案A，如果仍有问题再实施方案B。
