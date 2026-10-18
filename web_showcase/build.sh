#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"
SDK="$ROOT/.flutter-sdk"
if [ ! -x "$SDK/bin/flutter" ]; then
  git clone --depth 1 --branch stable --single-branch https://github.com/flutter/flutter.git "$SDK"
fi
export PATH="$SDK/bin:$PATH"
export CI=true
cd "$ROOT"
flutter config --enable-web
flutter create . --platforms=web --project-name allflow_showcase --no-pub
flutter pub get
flutter build web --release -t lib/main.dart
