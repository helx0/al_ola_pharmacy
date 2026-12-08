#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
command -v flutter >/dev/null || { echo 'Install the stable Flutter SDK and add flutter to PATH.'; exit 1; }
flutter create --platforms=android,ios --project-name al_ola_pharmacy --org com.alola .
python3 tools/configure_platforms.py
flutter pub get
flutter analyze --no-fatal-infos --no-fatal-warnings
flutter test
printf '\nRun flutter run, or flutter build apk --debug after selecting an Android SDK.\n'
