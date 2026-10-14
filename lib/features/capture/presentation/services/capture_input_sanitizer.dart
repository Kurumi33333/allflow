import 'package:characters/characters.dart';
import 'package:flutter/services.dart';

final RegExp captureInputDisallowedPattern = RegExp(
  r'[\x00-\x08\x0B\x0C\x0E-\x1F\x7F-\x9F\uFFF9-\uFFFD]',
);

String sanitizeCaptureInput(String input) {
  return input.replaceAll(captureInputDisallowedPattern, '').trim();
}

String boundCaptureInput(
  String input, {
  required int maxLength,
  void Function()? onTooLong,
}) {
  final sanitized = sanitizeCaptureInput(input);
  final characters = sanitized.characters;
  if (characters.length <= maxLength) return sanitized;
  onTooLong?.call();
  return characters.take(maxLength).toString();
}

TextInputFormatter captureInputSanitizingFormatter() {
  return FilteringTextInputFormatter.deny(captureInputDisallowedPattern);
}
