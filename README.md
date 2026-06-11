# allflow

面向学生和协作小组的任务管理 App。核心目标是把分散在文字、截图、语音、群聊里的截止事项快速整理成可执行任务，并通过提醒、日历、协作空间和同步机制降低遗漏成本。

## 功能概览

- **任务收集箱**：集中查看未完成任务、已完成任务和共享任务。
- **智能捕获**：支持快速文本、图片 OCR、语音、手动录入，并可通过 AI 解析生成待确认草稿。
- **日历视图**：按月/日期查看任务密度和任务列表。
- **默认提醒**：系统保留兜底提醒，可配置额外提前提醒。
- **每日摘要**：可开启每日摘要并设置摘要时间。
- **空间协作**：创建团队/小组空间，通过邀请码加入，发布共享任务，支持成员管理和申请审核。
- **同步链路**：本地 Drift/SQLite 优先，使用 Supabase 同步任务、空间、成员和共享任务。
- **多端基础**：Flutter 项目结构包含 Android、iOS、Web、macOS、Windows、Linux 目录。

## 技术栈

- Flutter / Dart
- Riverpod 状态管理
- Drift + SQLite 本地数据库
- Supabase Auth、Postgres、Edge Functions
- Supabase Edge Function `ai-parse` 调用 AI 服务
- `flutter_local_notifications` 本地通知
- `speech_to_text` 语音识别
- Google ML Kit OCR
- `motor` 动效
- `solar_icons` 图标
- Lottie / Rive 动画资源

## 目录结构

```text
lib/
  core/                 # 主题、路由、配置、mappers、providers
  data/
    local/              # Drift tables/DAOs/database
    remote/             # Supabase clients
    sync/               # 同步队列、引擎、运行状态
  features/
    auth/               # 登录、注册、引导
    capture/            # 文本/语音/图片/手动捕获
    calendar/           # 日历视图
    home/               # 收集箱
    notifications/      # 提醒仓储
    onboarding/         # 权限引导
    profile/            # 个人页
    settings/           # 设置页
    spaces/             # 空间、成员、共享任务
    tasks/              # 任务编辑、草稿确认
  l10n/                 # 中英文文案
  models/               # 领域模型
  services/             # AI、通知、语音、空间服务
  shared/               # 共享 UI、导航、交互组件
supabase/
  migrations/           # 云端数据库迁移
  functions/            # Edge Functions
test/
  unit/                 # 纯逻辑测试
  widget/               # Widget 测试
  static/               # 静态守卫测试
  performance/          # 性能预算测试
integration_test/       # 集成测试
tool/                   # 辅助脚本
docs/                   # 产品/开发文档
```

## 环境要求

- Flutter SDK，Dart SDK 跟随 Flutter
- Android Studio 或 Xcode，按目标平台安装
- Node.js / npm，用于 Supabase CLI 的 `npx supabase`
- Supabase CLI
- 可选：本地 Supabase Docker 环境

检查环境：

```bash
flutter doctor
dart --version
npx supabase --version
```

## 快速启动

安装依赖：

```bash
flutter pub get
```

生成 Drift / Flutter 相关代码：

```bash
dart run build_runner build --delete-conflicting-outputs
```

运行 App：

```bash
flutter run
```

指定平台：

```bash
flutter run -d android
flutter run -d ios
flutter run -d chrome
flutter run -d windows
```

## Supabase

App 初始化读取 `lib/core/config/supabase_config.dart` 中的 Supabase 配置。

常用命令：

```bash
npx supabase start
npx supabase db reset
npx supabase migration list
npx supabase db push
```

部署或本地运行 AI 解析函数：

```bash
npx supabase functions serve ai-parse
npx supabase functions deploy ai-parse
```

AI Edge Function 使用以下环境变量：

```text
DEEPSEEK_API_KEY
AI_BASE_URL
AI_MODEL
```

快速测试 AI 解析：

```bash
python tool/test_ai_parse.py --text "明天晚上八点交实验报告"
```

## 常用开发命令

格式化：

```bash
dart format lib test integration_test
```

静态分析：

```bash
flutter analyze
```

运行全部测试：

```bash
flutter test
```

运行目标测试：

```bash
flutter test test/widget/settings_page_test.dart
flutter test test/unit/sync_engine_test.dart
flutter test test/static/space_member_management_rls_test.dart
```

性能相关测试：

```bash
flutter test test/performance
```

集成测试：

```bash
flutter test integration_test
```

## 开发约定

- 可复用点击控件必须优先使用共享 action 组件：`AppButton`、`AppIconButton`、`AppActionRow`、`AppChip`、`AppSegmentedControl`。
- 图标统一走 `solar_icons`，入口为 `lib/core/theme/app_icons.dart`。
- 动效优先使用 `motor` 和 `AppMotion` token。
- 页面结构优先复用 `AppPageScaffold`、`AppGlassAppBar`、`AppPageLayoutTokens`。
- 魔法数字应优先沉淀为语义 token，尤其是间距、半径、动效和尺寸。
- 嵌套 `ListView` / `GridView` 必须关闭 primary 滚动，并设置 `shrinkWrap`、`NeverScrollableScrollPhysics`、`EdgeInsets.zero`。
- 修 bug 先补聚焦测试，再改中心组件或真实链路。

## 本地数据与同步

- 本地数据由 Drift/SQLite 管理。
- `sync_operations` 记录待同步操作。
- `SyncEngine` 负责 push / pull。
- Supabase 远端表包括 tasks、spaces、space_members、shared_tasks、receipts、update events 等。
- UI 层优先监听本地数据库，远端同步只负责更新本地事实源。

## 文档

- 产品与开发手册：[docs/development_manual_v2.md](docs/development_manual_v2.md)
- 性能基线：[docs/performance-baseline.md](docs/performance-baseline.md)
- 代理开发规则：[AGENTS.md](AGENTS.md)

## 注意事项

- `pubspec.yaml` 当前描述仍是 Nowa 默认文案，可后续改为正式项目描述。
- Supabase 迁移历史如果远端和本地不一致，先执行 `npx supabase migration list` 核对，不要直接 repair。
- AI 解析结果只进入草稿确认流程，不应绕过用户确认直接写入正式任务。
