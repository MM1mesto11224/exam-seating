#!/usr/bin/env bash
set -e
flutter create . --org com.mesto --project-name exam_seating --platforms=android,windows,linux,macos
cp signing/upload-keystore.jks android/app/
cp signing/key.properties android/key.properties
python3 tools/setup_android_signing.py
flutter pub get
flutter test
flutter build apk --release
case "$(uname)" in
  Linux)  flutter build linux --release ;;
  Darwin) flutter build macos --release ;;
esac
echo "ملف أندرويد: build/app/outputs/flutter-apk/app-release.apk"
