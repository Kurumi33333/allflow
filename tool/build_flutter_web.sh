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
# The current Flutter stable SDK updates bundled constraints and cannot exactly
# consume the mobile lockfile. Force compatible old Drift + sqlite3 only in this
# ephemeral CI checkout, without changing Android/iOS dependency resolution.
cat >> pubspec.yaml <<'EOF'

dependency_overrides:
  drift: 2.29.0
  drift_dev: 2.29.0
  sqlite3: 2.9.4
EOF
flutter pub get
# Match the WASM artifact to the resolved sqlite3 package, not the latest release.
SQLITE_VERSION=$(awk '/^  sqlite3:$/ {in_package=1; next} in_package && /version:/ {gsub(/"/, "", $2); print $2; exit}' pubspec.lock)
if [ -z "$SQLITE_VERSION" ]; then
  echo "Cannot determine sqlite3 version" >&2
  exit 1
fi
curl --fail --location --retry 3 --silent --show-error \
  "https://github.com/simolus3/sqlite3.dart/releases/download/sqlite3-${SQLITE_VERSION}/sqlite3.wasm" \
  --output web/sqlite3.wasm
test "$(wc -c < web/sqlite3.wasm)" -gt 100000 || {
  echo "sqlite3.wasm download is empty" >&2
  exit 1
}
flutter build web --release --dart-define=ALLFLOW_PREVIEW=true -t lib/main.dart
# Web preview uses the disabled speech adapter, not the native ONNX runtime.
# Exclude >25 MiB speech model from Cloudflare Pages static assets.
rm -rf build/web/assets/assets/speech

