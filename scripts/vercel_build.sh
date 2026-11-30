#!/usr/bin/env bash
set -euo pipefail

# Provision pinned Flutter SDK on Vercel build container (no global Flutter assumed)
FLUTTER_VERSION="3.44.1"
FLUTTER_DIR="/tmp/flutter-${FLUTTER_VERSION}"

if [ ! -d "${FLUTTER_DIR}" ]; then
  git clone --depth 1 --branch "${FLUTTER_VERSION}" https://github.com/flutter/flutter.git "${FLUTTER_DIR}"
fi

export PATH="${FLUTTER_DIR}/bin:${PATH}"

flutter --version
flutter config --enable-web --no-analytics
flutter pub get

DART_DEFINES=()
if [ -n "${SUPABASE_URL:-}" ]; then
  DART_DEFINES+=("--dart-define=SUPABASE_URL=${SUPABASE_URL}")
fi
if [ -n "${SUPABASE_ANON_KEY:-}" ]; then
  DART_DEFINES+=("--dart-define=SUPABASE_ANON_KEY=${SUPABASE_ANON_KEY}")
fi
if [ -n "${APP_ENV:-}" ]; then
  DART_DEFINES+=("--dart-define=APP_ENV=${APP_ENV}")
fi

flutter build web --release "${DART_DEFINES[@]}"
