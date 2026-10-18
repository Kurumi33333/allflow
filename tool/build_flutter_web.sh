#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SDK="$ROOT/.flutter-web-sdk"
if [ ! -x "$SDK/bin/flutter" ]; then
  git clone --depth 1 --branch stable --single-branch https://github.com/flutter/flutter.git "$SDK"
fi
export PATH="$SDK/bin:$PATH"
export CI=true
cd "$ROOT"
flutter config --enable-web
echo "Building original ALLFLOW Flutter app with preview data"
flutter pub get
flutter build web --release --dart-define=ALLFLOW_PREVIEW=true -t lib/main.dart
