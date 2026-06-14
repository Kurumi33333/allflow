import 'package:flutter/services.dart';

final RegExp captureInputDisallowedPattern = RegExp(
  r'[\x00-\x08\x0B\x0C\x0E-\x1F\x7F-\x9F\uFFF9-\uFFFD]',
);

String sanitizeCaptureInput(String input) {
  return input.replaceAll(captureInputDisallowedPattern, '').trim();
}

TextInputFormatter captureInputSanitizingFormatter() {
  return FilteringTextInputFormatter.deny(captureInputDisallowedPattern);
}
