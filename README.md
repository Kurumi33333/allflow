# allflow

allflow 的 Flutter 客户端项目。

## 常用检查命令

```bash
flutter analyze
dart run tool/l10n_audit.dart
flutter test
```

## Supabase

- 远端任务软删依赖 RPC：`public.soft_delete_task(p_task_id uuid, p_deleted_at timestamptz)`
- 对应 SQL：`supabase/migrations/20260609_0016_task_soft_delete_rpc.sql`
- 如果日志出现 `PGRST202`，说明远端函数未部署或 schema cache 尚未刷新。
- 当前本地/远端 migration 历史可能不完全一致；新增单个函数时优先用 `npx supabase db query --linked --file <sql>`，不要盲目 `db push` 重放旧 migration。
- 如果日志出现 `42501`，优先检查 RLS/RPC，不要判断为普通同步延迟。

## 本地化要求

- 用户可见文案统一来自 `lib/l10n/*.arb`
- 禁止在页面层新增硬编码英文 UI 文案
- 禁止直接展示 `AuthException.message`、`error.toString()` 等原始异常
- 日期时间统一通过 `intl` 按 `zh_CN` 输出

## 参考文档

- `docs/development_manual_v2.md`
