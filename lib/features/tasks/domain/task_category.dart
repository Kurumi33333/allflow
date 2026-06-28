import 'dart:convert';

import 'package:crypto/crypto.dart';

class TaskCategory {
  const TaskCategory({
    required this.key,
    required this.name,
  });

  final String key;
  final String name;

  String courseIdForUser(String userId) {
    final digest = sha1
        .convert(utf8.encode('allflow.task-category.v1:$userId:$key'))
        .bytes
        .take(16)
        .toList(growable: false);
    digest[6] = (digest[6] & 0x0f) | 0x50;
    digest[8] = (digest[8] & 0x3f) | 0x80;
    return _formatUuid(digest);
  }

  static String _formatUuid(List<int> bytes) {
    String hexByte(int byte) => byte.toRadixString(16).padLeft(2, '0');
    final hex = bytes.map(hexByte).join();
    return '${hex.substring(0, 8)}-'
        '${hex.substring(8, 12)}-'
        '${hex.substring(12, 16)}-'
        '${hex.substring(16, 20)}-'
        '${hex.substring(20, 32)}';
  }
}
