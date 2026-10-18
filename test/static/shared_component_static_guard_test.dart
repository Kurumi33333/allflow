import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  group('shared component static guard', () {
    test('business widgets do not instantiate raw Material buttons', () {
      final hits = _dartFilesUnder('lib')
          .where((file) => !_isSharedActionPrimitive(file))
          .expand((file) => _matches(
                file,
                RegExp(
                  r'\b(ElevatedButton|TextButton|OutlinedButton|IconButton|'
                  r'FloatingActionButton|RawMaterialButton)\s*\(',
                ),
              ))
          .toList();

      expect(hits, isEmpty);
    });

    test('business widgets do not hand-roll tap surfaces', () {
      final allowed = {
        _path('lib/shared/widgets/actions/app_pressable_surface.dart'),
        _path('lib/shared/widgets/actions/app_vertical_drag_handle.dart'),
        _path('lib/shared/widgets/app_bottom_sheet_scaffold.dart'),
        _path('lib/shared/widgets/app_modal_bottom_panel.dart'),
      };
      final hits = _dartFilesUnder('lib')
          .where((file) => !allowed.contains(_path(file.path)))
          .expand((file) => _matches(
                file,
                RegExp(r'\b(GestureDetector|InkWell|InkResponse)\s*\('),
              ))
          .toList();

      expect(hits, isEmpty);
    });

    test('icons stay behind AppIcons and use Solar bold mappings', () {
      final directFlutterIcons = _dartFilesUnder('lib')
          .expand((file) => _matches(
                file,
                RegExp(r'\bIcons\.'),
                allowedLine: (line) =>
                    line.contains('plus = Icons.add_rounded'),
              ))
          .toList();
      final directSolarIcons = _dartFilesUnder('lib')
          .where((file) =>
              _path(file.path) != _path('lib/core/theme/app_icons.dart'))
          .expand((file) => _matches(file, RegExp(r'\bSolarIcons')))
          .toList();
      final appIcons = File('lib/core/theme/app_icons.dart').readAsStringSync();

      expect(directFlutterIcons, isEmpty);
      expect(directSolarIcons, isEmpty);
      expect(appIcons, contains('SolarIconsBold.addCircle'));
      expect(appIcons,
          contains('static final IconData plus = Icons.add_rounded;'));
      expect(_iconsOutsideAllowedPlus(appIcons), isEmpty);
    });

    test('space task providers stay reactive to local database changes', () {
      final spacesProvider = File(
        'lib/features/spaces/presentation/providers/spaces_provider.dart',
      ).readAsStringSync();
      final sharedTasksProvider = File(
        'lib/features/spaces/presentation/providers/shared_tasks_provider.dart',
      ).readAsStringSync();

      expect(spacesProvider, contains('repo.watchAll(userId: userId)'));
      expect(spacesProvider, isNot(contains('repo.getAll(')));
      expect(
        sharedTasksProvider,
        contains('repo.watchVisible(userId: _currentUserId())'),
      );
      expect(sharedTasksProvider, isNot(contains('repo.getVisible(')));
    });
  });
}

Iterable<File> _dartFilesUnder(String root) {
  return Directory(root)
      .listSync(recursive: true)
      .whereType<File>()
      .where((file) => file.path.endsWith('.dart'));
}

Iterable<String> _matches(
  File file,
  RegExp pattern, {
  bool Function(String line)? allowedLine,
}) sync* {
  final lines = file.readAsLinesSync();
  for (var index = 0; index < lines.length; index++) {
    if (allowedLine?.call(lines[index]) ?? false) {
      continue;
    }
    if (pattern.hasMatch(lines[index])) {
      yield '${file.path}:${index + 1}';
    }
  }
}

bool _isSharedActionPrimitive(File file) {
  return _path(file.path).startsWith(_path('lib/shared/widgets/actions/'));
}

String _path(String path) => path.replaceAll('\\', '/');

Iterable<String> _iconsOutsideAllowedPlus(String source) sync* {
  final lines = source.split('\n');
  for (var index = 0; index < lines.length; index++) {
    final line = lines[index];
    if (line.contains('Icons.') && !line.contains('plus = Icons.add_rounded')) {
      yield 'lib/core/theme/app_icons.dart:${index + 1}';
    }
  }
}
