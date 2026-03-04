# 测试环境使用指南

## 测试前准备

### 1. 重置测试环境（推荐）

```bash
# 方式一：使用一键重置脚本（推荐）
cd clock-go/docs
chmod +x reset-test-env.sh
./reset-test-env.sh

# 方式二：手动执行
mysql -u root -p clock < clear-test-data.sql
mysql -u root -p clock < migration.sql
```

### 2. 重启后端服务

```bash
cd clock-go/app
go run main.go
```

## 测试场景

### 场景1：新用户首次登录 + 数据同步

1. **清理数据**
   ```bash
   ./reset-test-env.sh
   ```

2. **小程序端操作**
   - 在个人中心点击"微信登录"
   - 登录成功后点击"云同步数据"
   
3. **验证**
   - 数据库应有：1条 user_data、3条 tasks、14条 weekly_plans 等
   - 同步不超时
   - 数据不重复

### 场景2：重复同步（验证去重）

1. **前提**：已完成场景1

2. **小程序端操作**
   - 再次点击"云同步数据"

3. **验证**
   - 数据库数据条数不变
   - 没有重复记录
   - 更新时间为最新

### 场景3：更换设备恢复数据

1. **前提**：场景1已同步数据

2. **小程序端操作**
   - 在另一设备登录同一账号
   - 点击"导入云端数据"

3. **验证**
   - 数据完整恢复
   - 无重复数据

### 场景4：非VIP用户限制

1. **前提**：普通用户（非VIP）

2. **验证**
   - 点击"云同步数据"应提示"VIP专属功能"
   - 无法导入数据

## 常见问题排查

### 问题1：同步超时

**原因**：数据量大或网络慢

**解决**：
- 确保已执行 `migration.sql`（批量 Upsert 优化）
- 减少单次同步的数据量

### 问题2：数据重复

**原因**：未添加唯一约束

**解决**：
```sql
-- 检查是否有重复数据
SELECT user_id, task_id, COUNT(*) as cnt 
FROM tasks 
GROUP BY user_id, task_id 
HAVING cnt > 1;

-- 如有重复，清理后重新添加约束
./reset-test-env.sh
```

### 问题3：同步后数据不一致

**排查**：
```sql
-- 查看同步记录
SELECT * FROM sync_records ORDER BY updated_at DESC LIMIT 5;

-- 查看用户数据
SELECT * FROM user_data WHERE user_id = ?;

-- 查看任务数量
SELECT COUNT(*) FROM tasks WHERE user_id = ?;
```

## 文件说明

| 文件 | 用途 |
|------|------|
| `clear-test-data.sql` | 清空所有业务数据（保留用户登录） |
| `migration.sql` | 添加唯一约束 + 清理重复数据 |
| `reset-test-env.sh` | 一键重置脚本 |
| `sync-optimization.md` | 优化方案文档 |

## 测试检查清单

- [ ] 数据库迁移已执行
- [ ] 后端服务已重启
- [ ] 新用户登录正常
- [ ] 数据同步不超时
- [ ] 同步后数据不重复
- [ ] 更换设备可恢复数据
- [ ] 非VIP用户被正确限制
