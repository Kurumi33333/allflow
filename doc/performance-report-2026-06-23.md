# Allflow Android 性能测试报告

> 状态：通过。搜索场景 5 轮 Android FrameTimeline 与全界面 Flutter `FrameTiming` 均满足稳定 90+ FPS 标准。

## 1. 验收标准

- 构建模式：Flutter Profile。
- 设备：Xiaomi 24031PN0DC，Android 16 / API 36。
- 屏幕：1440 × 3200，当前 120Hz。
- 目标：90% 以上动画帧的 build 与 raster 均不超过 11.11ms，即稳定 90+ FPS。
- 搜索场景重复 5 轮；全界面使用生产 Widget 路径，执行切页、滚动、键盘和面板动画。
- Debug 构建数据不用于最终性能结论。

依据：Flutter 官方建议在 Profile 模式用 Performance timeline / `FrameTiming` 测量 build 与 raster 阶段；支持设备目标可达 120 FPS。

- https://docs.flutter.dev/perf/ui-performance
- https://docs.flutter.dev/tools/devtools/performance
- https://docs.flutter.dev/cookbook/testing/integration/profiling

## 2. 用户日志分析

输入：`pasted-text-1.txt`。

一次键盘显示和一次隐藏期间共出现：

- `onAnimationUpdate`：107 次。
- `FlutterJNI: Sending viewport metrics to the engine`：109 次。
- `InsetsSource` 无交集警告：668 次。
- 点击后立即出现 `SHOW_SOFT_INPUT`，不存在旧版约 1 秒后才创建输入框的证据。

警告本身不是 Flutter 掉帧错误。有效证据是：IME 每个动画步进都更新 viewport；修前页面壳对这些更新执行重复 resize/layout。

## 3. 确定根因

### 根因 A：双层 Scaffold 同时响应 IME

生产渲染路径中存在两层默认 `resizeToAvoidBottomInset: true`：

1. `MainNavigationShell` 的外层 `Scaffold`。
2. `AppLargeTitlePageScaffold -> AppPageScaffold` 的页面 `Scaffold`。

IME 的约 50+ 个显示步进触发两层页面连续 resize。收集箱任务列表、标题层、底栏和 FAB 被反复布局。

### 根因 B：底部安全区订阅了会随 IME 变化的 padding

导航壳、底栏、收集箱滚动底部空间使用 `MediaQuery.paddingOf(context).bottom`。键盘显示时该值随 `viewInsets` 变化，导致共享壳及页面热路径重复 rebuild。

### 根因 C：输入编辑器曾跟随宽度弹簧重布局

`TextField` 原先位于每帧变化宽度的约束下。该问题已通过固定编辑器约束、仅动画外壳宽度解决，但单独修复不足以消除 IME 引起的整页 resize。

## 4. 修复

- `MainNavigationShell`：`resizeToAvoidBottomInset: false`。
- `AppLargeTitlePageScaffold`：页面壳 `resizeToAvoidBottomInset: false`。
- `AppPageScaffold`：新增共享 `resizeToAvoidBottomInset` 能力，默认保持 `true`，避免影响表单页面。
- 导航 FAB、底栏、收集箱滚动底部空间：改用稳定的 `MediaQuery.viewPaddingOf(context).bottom`。
- 搜索编辑器固定约束并作为 motor child 缓存；点击后立即 focus。

未新增视觉 design token。11.11ms 预算属于性能测试协议，集中在性能测试常量中。

## 5. 搜索场景真机结果

### 修前 Profile，5 轮

| 轮次 | 帧数 | P90 | P95 | P99 | Deadline miss | 结论 |
|---:|---:|---:|---:|---:|---:|---|
| 1 | 112 | 28ms | 40ms | 69ms | 7 | 失败 |
| 2 | 112 | 29ms | 48ms | 89ms | 7 | 失败 |
| 3 | 112 | 32ms | 48ms | 81ms | 8 | 失败 |
| 4 | 112 | 32ms | 57ms | 69ms | 8 | 失败 |
| 5 | 112 | 34ms | 57ms | 73ms | 8 | 失败 |

修前 P90 仅约 29–36 FPS，5/5 失败。

### 修后 Profile，同协议 5 轮

| 轮次 | 帧数 | P90 | P95 | P99 | Deadline miss | 结论 |
|---:|---:|---:|---:|---:|---:|---|
| 1 | 112 | 7ms | 10ms | 12ms | 0 | 通过 |
| 2 | 112 | 7ms | 8ms | 19ms | 1 | 通过 |
| 3 | 112 | 6ms | 7ms | 20ms | 1 | 通过 |
| 4 | 112 | 10ms | 15ms | 32ms | 2 | 通过 |
| 5 | 112 | 5ms | 8ms | 15ms | 1 | 通过 |

修后 P90 5–10ms，5/5 达到 90+ FPS 标准。GPU P90 为 2–3ms，瓶颈不是 GPU 填充。

## 6. 页面覆盖矩阵

### 主界面 Flutter FrameTiming

测试使用生产页面 Widget、120 个任务、80 个空间；按 120Hz 步进执行切页和滚动。

| 场景 | 帧数 | Build P90 | Raster P90 | 11.11ms 内占比 | 结论 |
|---|---:|---:|---:|---:|---|
| 收集箱滚动 | 109 | 0.323ms | 2.654ms | 99.08% | 通过 |
| 日历切入 + 滚动 | 160 | 1.599ms | 4.487ms | 97.50% | 通过 |
| 空间切入 + 滚动 | 160 | 1.701ms | 5.469ms | 99.38% | 通过 |
| 我的切入 + 滚动 | 160 | 0.887ms | 3.267ms | 97.50% | 通过 |
| 捕获面板开关 | 102 | 3.847ms | 2.459ms | 99.02% | 通过 |
| 搜索 + 键盘开关 | 122 | 4.789ms | 3.150ms | 100% | 通过 |

主界面 6/6 场景达到稳定 90+ FPS 标准。

### 二级界面 Flutter FrameTiming

| 场景 | 帧数 | Build P90 | Raster P90 | 11.11ms 内占比 | 结论 |
|---|---:|---:|---:|---:|---|
| 设置 | 140 | 0.562ms | 3.458ms | 97.14% | 通过 |
| 任务编辑 + 键盘 | 262 | 1.041ms | 5.712ms | 99.24% | 通过 |
| 草稿复核 | 140 | 0.562ms | 2.721ms | 100% | 通过 |
| 共享池 | 140 | 0.872ms | 4.072ms | 99.29% | 通过 |
| 空间详情 | 139 | 0.558ms | 2.673ms | 100% | 通过 |
| 成员管理 | 140 | 0.550ms | 2.503ms | 100% | 通过 |
| 共享任务编辑 + 键盘 | 262 | 0.774ms | 4.135ms | 100% | 通过 |
| Onboarding | 139 | 0.481ms | 2.635ms | 97.84% | 通过 |
| 登录 + 键盘 | 152 | 1.160ms | 2.668ms | 98.03% | 通过 |
| 注册 + 键盘 | 262 | 1.090ms | 2.864ms | 100% | 通过 |
| 权限引导 | 31 | 0.738ms | 5.716ms | 93.55% | 通过 |

二级界面 11/11 场景通过；合计 17/17 真机场景通过。

| 界面 | 本地生产 Widget 测试 | 真机 FrameTiming |
|---|---|---|
| 收集箱 / 搜索 | 通过 | 通过 |
| 日历 | 通过 | 通过 |
| 空间列表 | 通过 | 通过 |
| 空间详情 | 通过 | 通过 |
| 成员管理 | 通过 | 通过 |
| 共享任务编辑 | 通过现有空间流程测试 | 通过 |
| 共享池 | 性能测试通过 | 通过 |
| 我的 / Profile | 通过 | 通过 |
| 设置及详情页 | 性能测试通过 | 通过；详情页本地逐项遍历 |
| 捕获面板 / Capture | 性能测试通过 | 通过 |
| 编辑任务 | 通过 | 通过 |
| 草稿复核 | 通过 | 通过 |
| Onboarding | 另有既存形状断言失败 | 性能通过 |
| 登录 / 注册 | 通过 | 通过 |
| 权限引导 | 通过 | 通过 |

## 7. 自动化结果

- `flutter test test/performance`：27/27 通过。
- 搜索、导航壳、收集箱、静态性能审计：43/43 通过。
- 相关文件 `flutter analyze`：通过。
- 全界面 Profile 集成性能测试：17/17 场景通过，测试内置 11.11ms 硬断言。
- 全套测试：448 通过，2 个既存失败：
  - Onboarding 按钮形状断言。
  - `widget_test.dart` 中 Drift stream dispose 后残留 0ms Timer。
- 两项失败与本次性能改动文件无关，不作为性能通过证据，也未越界修改。

## 8. 权限引导页失败与修复

首次全界面硬验收中，权限引导页 4/31 帧超 11.11ms，达标率 87.10%，失败：

- Build P90：0.704ms。
- Raster P90：9.970ms。
- Raster P95：11.453ms。

确定为 raster 路径：页面内容静态，但 Cupertino 路由位移期间缺少独立 repaint cache，静态整页参与重复栅格。按 Flutter `RepaintBoundary` 规范隔离静态页面内容。

修后独立复测 31/31 达标；最终全量冷启动复测 29/31 达标，达标率 93.55%，通过。

## 9. 最终状态与限制

- 普通 Profile APK 已重新构建并安装，启动无 Flutter/FATAL 异常。
- 性能安装过程中 MIUI 曾执行卸载并清空本地应用数据。当前设备停留在 Onboarding，本地登录态需用户重新登录；这不影响使用假数据生产 Widget 路径完成的 Profile 性能结论。
- `InsetsSource` 警告仍由 MIUI/IME 输出，但修后不再触发双层页面 resize；它不是剩余性能根因。
