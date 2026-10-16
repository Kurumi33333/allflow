import 'dart:io';

import 'package:image/image.dart' as image;

Future<void> main() async {
  final process = await Process.start(
    Platform.resolvedExecutable,
    const [
      'run',
      'flutter_launcher_icons',
      '-f',
      'flutter_launcher_icons.yaml',
    ],
    mode: ProcessStartMode.inheritStdio,
  );
  final exitCode = await process.exitCode;
  if (exitCode != 0) {
    exit(exitCode);
  }

  final xcodeProject = File('ios/Runner.xcodeproj/project.pbxproj');
  if (await xcodeProject.exists()) {
    final before = await xcodeProject.readAsString();
    // flutter_launcher_icons 0.14.4 replaces this unrelated boolean setting
    // with the icon-set name while updating the Xcode project.
    final after = before.replaceAllMapped(
      RegExp(
        r'^([ \t]*ASSETCATALOG_COMPILER_GENERATE_SWIFT_ASSET_SYMBOL_EXTENSIONS[ \t]*=[ \t]*)AppIcon([ \t]*;[ \t]*\r?)$',
        multiLine: true,
      ),
      (match) => '${match[1]}YES${match[2]}',
    );
    if (after != before) {
      await xcodeProject.writeAsString(after);
    }
  }

  final sourcePath = 'assets/icon/app_icon.png';
  final sourceBytes = await File(sourcePath).readAsBytes();
  final sourceImage = image.decodeImage(sourceBytes);
  if (sourceImage == null) {
    throw StateError('Could not decode $sourcePath');
  }

  final launchIcons = <String, int>{
    'android/app/src/main/res/drawable-mdpi/launch_icon.png': 288,
    'android/app/src/main/res/drawable-hdpi/launch_icon.png': 432,
    'android/app/src/main/res/drawable-xhdpi/launch_icon.png': 576,
    'android/app/src/main/res/drawable-xxhdpi/launch_icon.png': 864,
    'android/app/src/main/res/drawable-xxxhdpi/launch_icon.png': 1152,
    'ios/Runner/Assets.xcassets/LaunchImage.imageset/LaunchImage.png': 168,
    'ios/Runner/Assets.xcassets/LaunchImage.imageset/LaunchImage@2x.png': 336,
    'ios/Runner/Assets.xcassets/LaunchImage.imageset/LaunchImage@3x.png': 504,
  };
  for (final entry in launchIcons.entries) {
    final resized = image.copyResize(
      sourceImage,
      width: entry.value,
      height: entry.value,
      interpolation: image.Interpolation.cubic,
    );
    await File(entry.key).writeAsBytes(image.encodePng(resized));
  }
  await File('android/app/src/main/res/drawable-nodpi/splash_icon.png')
      .writeAsBytes(sourceBytes);
}
