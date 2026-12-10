# ALLFLOW · 把群聊里的截止日期收进日历

「明晚八点交实验报告」可能是一句话、一张群聊截图，也可能是一段语音。ALLFLOW 把这些输入整理成可编辑的任务草稿：先检查标题和截止时间，再决定放入个人收集箱还是共享空间。

[打开浏览器演示](https://allflow.theoryu.me/app/) · 无需登录，使用示例任务

<img src="docs/readme/inbox-demo.jpg" alt="ALLFLOW Flutter 网页演示：有分类和期限的任务收集箱" width="340">

*收集箱运行截图：演示数据覆盖逾期、今日、待完成与多个任务分类。*

## 跟着一条任务看产品

1. **从别处收进来。** Android 可以从系统分享菜单接收文字、链接或图片。图片经 OCR 还原成文字；语音由本地识别组件转录，也可以直接手动填写。
2. **把草稿变成待办。** 核对解析结果再保存，收集箱和日历读取同一份任务数据；提前提醒与每日摘要可独立设置。
3. **和小组一起做。** 通过邀请码加入空间，发布共享任务，处理成员申请。UI 优先读取本地 Drift/SQLite；[同步层](lib/data/sync)负责把待同步操作推到 Supabase，再拉取远端更改。

## 本地预览

安装 Flutter，准备好 Android 设备或模拟器后，在仓库根目录运行：

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run --dart-define=ALLFLOW_PREVIEW=true
```

预览会跳过登录和云同步，加载[演示数据](lib/dev/preview_seed.dart)中的逾期、今日、已完成与共享任务。它使用内存数据库，不需要连接线上 Supabase。

## 代码怎么读

| 关注点 | 对应实现 |
| --- | --- |
| 从 OCR、语音、文字进入草稿 | [捕获入口](lib/features/capture) · [任务编辑与确认](lib/features/tasks) |
| 本地优先与协作 | [本地数据库](lib/data/local) · [协作空间](lib/features/spaces) · [数据库迁移](supabase/migrations) |
| 登录与 AI 解析 | [云端配置](lib/core/config/supabase_config.dart) · [Edge Functions](supabase/functions) |
| App 的页面状态与样式 | Flutter + Riverpod · [主题与动效](lib/core/theme) |

Android 是项目已验证的平台。要接入自己的云端环境，再配置 Supabase、应用对应迁移及所需 Edge Functions；模型密钥放在函数环境，不放进 App。预览模式不演示真实云同步或模型调用。

**开发检查：** `flutter analyze`、`flutter test`；设备端流程使用 `flutter test integration_test`。任务交付与共享责任的验收场景见 [integration_test](integration_test)。
