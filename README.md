# ALLFLOW

个人和小组任务管理应用，支持从文字、截图或语音录入任务，并通过收集箱、日历、提醒和共享空间管理截止事项。

[在线演示](https://allflow.theoryu.me/app/) · 无需登录

<img src="docs/readme/inbox-demo.jpg" alt="ALLFLOW 收集箱：按逾期、今日和待完成组织任务" width="340">

*Flutter 网页演示的运行截图，使用示例任务。*

## 从捕获到协作

- Android 可从系统分享菜单接收文字、链接和图片；图片通过 ML Kit OCR 转为文字，设备端语音通过 sherpa_onnx 转录。
- 解析结果是可编辑草稿。用户确认标题、截止时间后，才保存为待办。
- 任务支持日历、额外提醒和每日摘要；协作空间支持邀请码、共享任务与成员管理。

## 快速开始

安卓本地预览需要 Flutter 3.41+（锁文件要求 Dart ≥3.10.3 且 <4）、Android SDK 与设备或模拟器。

```bash
flutter doctor
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter devices
flutter run --dart-define=ALLFLOW_PREVIEW=true
```

若连接多个设备，在最后一条命令加 `-d <设备ID>`。本地预览用内存数据库和[示例任务](lib/dev/preview_seed.dart)。应用启动仍初始化 Supabase SDK，但预览流程不使用真实账户、远端同步或模型服务。网页演示不使用设备端语音识别组件。

## 数据与云端配置

Flutter / Riverpod 为客户端，Drift / SQLite 存储本地任务，[同步队列](lib/data/sync/sync_queue.dart)记录待推送操作，[同步引擎](lib/data/sync/sync_engine.dart)负责推拉。接入真实账户和协作时，使用自己的 Supabase 实例，在[客户端配置](lib/core/config/supabase_config.dart)填项目 URL 和公开客户端密钥，应用[数据库迁移](supabase/migrations)，再按需部署 [Edge Functions](supabase/functions)。后台模型凭据只放函数端。

## 开发检查

`flutter analyze` 和 `flutter test` 用于静态检查与单测；[integration_test/](integration_test) 包含设备端交付、共享任务和主题验收用例。
