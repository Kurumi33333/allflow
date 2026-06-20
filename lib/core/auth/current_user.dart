import 'package:supabase_flutter/supabase_flutter.dart';

/// 本地兜底用户 id。未登录或 Supabase 未初始化时使用。
const String localUserId = 'local_user';

/// 返回当前登录用户 id,未登录或读取失败时回退到 [localUserId]。
///
/// 全库统一入口,替代各处重复的 try/catch 实现。
String currentUserIdOrLocal() {
  try {
    return Supabase.instance.client.auth.currentUser?.id ?? localUserId;
  } catch (_) {
    return localUserId;
  }
}

String publisherNameFrom(String displayName) {
  final name = displayName.trim();
  return name.isEmpty ? currentUserIdOrLocal() : name;
}
