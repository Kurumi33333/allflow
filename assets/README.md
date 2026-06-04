# Animation Assets

## 目录结构

- `rive/` — Rive `.riv` 文件（交互式状态机、矢量、文件小）
- `lottie/` — Lottie `.json` 文件（After Effects 导出、纯播放）

## 命名规范

`<场景>_<动作>.{riv|json}`，全小写下划线。

例：
- `task_complete.json` — 任务完成打勾
- `empty_inbox.json` — 收件箱空状态
- `loader_pulse.riv` — 加载脉冲

## 加入新动画

1. 文件丢到对应子目录
2. `pubspec.yaml` 已注册整个目录，无需逐个声明
3. 代码引用：
   ```dart
   Lottie.asset('assets/lottie/task_complete.json')
   RiveAnimation.asset('assets/rive/loader_pulse.riv')
   ```

## 选型建议

| 需求 | 用什么 |
|------|--------|
| UI 微动效（按压、入场、缩放） | `motor` |
| 一次性反馈动画（成功/失败/打勾） | Lottie |
| 空状态插画 | Lottie |
| 引导页 / Onboarding | Lottie 或 Rive |
| 交互式动画（hover/tap 改状态） | Rive |
| 复杂角色动画 | Rive |
