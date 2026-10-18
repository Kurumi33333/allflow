import 'package:allflow/core/theme/app_shapes.dart';
import 'package:allflow/data/local/app_database.dart';
import 'package:allflow/dev/preview_seed.dart';
import 'package:allflow/dev/preview_database_native.dart' if (dart.library.js_interop) 'package:allflow/dev/preview_database_web.dart';
import 'package:flutter/material.dart';

/// 前端预览模式：跳过登录与云同步，使用内存数据库和假数据。
///
/// 仅用于界面调试与截图，启动方式：
/// `flutter run --dart-define=ALLFLOW_PREVIEW=true`
const bool kPreviewMode = bool.fromEnvironment('ALLFLOW_PREVIEW');

Future<AppDatabase> openPreviewDatabase() async {
  final db = await createPreviewDatabase();
  await seedPreviewData(db, DateTime.now());
  return db;
}

/// 在桌面上模拟 iPhone 17 Pro 的安全区、状态栏和 Home 指示条，
/// 让预览截图接近真机观感。
class PreviewDeviceFrame extends StatelessWidget {
  const PreviewDeviceFrame({super.key, required this.child});

  static const _safeArea = EdgeInsets.only(top: 62, bottom: 34);

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final foreground = Theme.of(context).brightness == Brightness.dark
        ? Colors.white
        : Colors.black;
    return MediaQuery(
      data: media.copyWith(
        padding: _safeArea,
        viewPadding: _safeArea,
      ),
      child: Stack(
        children: [
          Positioned.fill(child: child),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: _safeArea.top,
            child: IgnorePointer(child: _StatusBar(color: foreground)),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 8,
            child: IgnorePointer(
              child: Center(
                child: Container(
                  width: 140,
                  height: 5,
                  decoration: BoxDecoration(
                    color: foreground,
                    borderRadius: AppShapes.smoothBorderRadius(3),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusBar extends StatelessWidget {
  const _StatusBar({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(48, 20, 32, 0),
      child: Row(
        children: [
          Text(
            '9:41',
            style: TextStyle(
              color: color,
              fontSize: 17,
              fontWeight: FontWeight.w600,
              decoration: TextDecoration.none,
            ),
          ),
          const Spacer(),
          for (final height in const [4.0, 6.0, 8.0, 10.0])
            Container(
              width: 3,
              height: height,
              margin: const EdgeInsets.only(left: 2),
              decoration: BoxDecoration(
                color: color,
                borderRadius: AppShapes.smoothBorderRadius(1),
              ),
            ),
          const SizedBox(width: 8),
          Container(
            width: 25,
            height: 12,
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              border: Border.all(color: color.withValues(alpha: 0.4)),
              borderRadius: AppShapes.smoothBorderRadius(4),
            ),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: color,
                borderRadius: AppShapes.smoothBorderRadius(2),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
