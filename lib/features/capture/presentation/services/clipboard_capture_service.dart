import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Offers freshly copied text as a task without reading the clipboard on
/// every resume: Android 12+ shows a "pasted" toast for each clip read, so
/// the clip itself is only read once its description shows a new,
/// non-sensitive text clip.
class ClipboardCaptureService {
  const ClipboardCaptureService(this._prefs);

  static const channel = MethodChannel('allflow/clipboard');
  static const seenStampKey = 'capture_clipboard_seen_stamp';

  final SharedPreferences _prefs;

  /// Text copied since the last check, or null when nothing new is there.
  Future<String?> takeNewText() async {
    if (defaultTargetPlatform != TargetPlatform.android) return null;
    final info = await _clipInfo();
    if (info == null || info.timestamp <= 0) return null;
    if (info.timestamp <= (_prefs.getInt(seenStampKey) ?? 0)) return null;
    await _prefs.setInt(seenStampKey, info.timestamp);
    if (!info.hasText || info.sensitive) return null;
    return _readText();
  }

  /// Reads the clipboard right away for an explicit user request and marks
  /// the clip as seen so it is not offered again on the next resume.
  Future<String?> readText() async {
    final info = await _clipInfo();
    if (info != null && info.timestamp > 0) {
      await _prefs.setInt(seenStampKey, info.timestamp);
    }
    if (info?.sensitive ?? false) return null;
    return _readText();
  }

  Future<String?> _readText() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text?.trim();
    return text == null || text.isEmpty ? null : text;
  }

  Future<_ClipInfo?> _clipInfo() async {
    try {
      final raw = await channel.invokeMapMethod<String, dynamic>('clipInfo');
      if (raw == null) return null;
      return _ClipInfo(
        hasText: raw['hasText'] == true,
        timestamp: (raw['timestamp'] as num?)?.toInt() ?? 0,
        sensitive: raw['sensitive'] == true,
      );
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }
}

class _ClipInfo {
  const _ClipInfo({
    required this.hasText,
    required this.timestamp,
    required this.sensitive,
  });

  final bool hasText;
  final int timestamp;
  final bool sensitive;
}
