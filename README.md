# allflow

CampusTodo 的 Flutter 客户端项目。

## 常用检查命令

```bash
flutter analyze
dart run tool/l10n_audit.dart
flutter test
```

## 本地化要求

- 用户可见文案统一来自 `lib/l10n/*.arb`
- 禁止在页面层新增硬编码英文 UI 文案
- 禁止直接展示 `AuthException.message`、`error.toString()` 等原始异常
- 日期时间统一通过 `intl` 按 `zh_CN` 输出

## 参考文档

- `docs/development_manual_v2.md`
