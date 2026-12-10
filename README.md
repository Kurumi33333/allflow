# ALLFLOW

面向个人和小组的任务管理应用，以收集箱、日历和共享空间组织截止事项。

## 功能

- **任务捕获：** 支持手动录入、文字、图片 OCR 与语音转录；Android 可接收其他应用分享的文字、链接和图片。
- **草稿确认：** 解析结果先保存为可编辑草稿，用户核对标题和期限后再创建任务。
- **计划与提醒：** 通过收集箱和日历安排任务，支持额外提醒和每日摘要。
- **小组协作：** 通过邀请码加入空间，管理成员及共享任务；同步层将本地变更推送至 Supabase 并拉取远端更新。

## 界面预览

[在线演示](https://allflow.theoryu.me/app/) · 无需登录

<img src="docs/readme/inbox-demo.jpg" alt="ALLFLOW 网页演示的任务收集箱" width="340">

Flutter 网页演示实际截图，使用示例任务，不连接线上账户。

## 技术栈

Flutter、Dart、Riverpod、Drift／SQLite；Supabase Auth、Postgres 和 Edge Functions；Android OCR 使用 ML Kit，设备语音转录使用 sherpa_onnx。

## 快速开始

从仓库根目录运行。Android 已验证；本地需 Flutter 3.41+（Dart 3.10.3 以上且低于 4.0）、Android SDK 和设备或模拟器。

```bash
flutter doctor
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run --dart-define=ALLFLOW_PREVIEW=true
```

预览模式使用[示例数据](lib/dev/preview_seed.dart)和内存数据库，跳过登录和云同步，不调用模型。要使用完整功能，请在[客户端配置](lib/core/config/supabase_config.dart)指向自己的 Supabase，应用[数据库迁移](supabase/migrations)并部署所需的 [Edge Functions](supabase/functions)；AI 解析密钥只配置在函数端。

## 项目结构与检查

- [任务捕获](lib/features/capture) · [共享空间](lib/features/spaces) · [本地数据库](lib/data/local) · [同步引擎](lib/data/sync)
- 静态检查和测试：`flutter analyze`、`flutter test`。
- 设备端集成用例：[integration_test/](integration_test)，执行 `flutter test integration_test`。
