#!/usr/bin/env bash
set -euo pipefail

# Skrip build Flutter Web untuk Vercel:
# Membaca koneksi Supabase secara otomatis dari Vercel Environment Variables,
# file env.json, atau file .env tanpa mencetak kredensial ke build/console log.

if command -v flutter >/dev/null 2>&1; then
  FLUTTER_BIN="flutter"
else
  if [ ! -d "$PWD/.flutter_sdk" ]; then
    git clone https://github.com/flutter/flutter.git -b stable --depth 1 "$PWD/.flutter_sdk"
  fi
  FLUTTER_BIN="$PWD/.flutter_sdk/bin/flutter"
fi

"$FLUTTER_BIN" config --enable-web >/dev/null
"$FLUTTER_BIN" pub get

RESOLVED_URL="${SUPABASE_URL:-${NEXT_PUBLIC_SUPABASE_URL:-${VITE_SUPABASE_URL:-}}}"
RESOLVED_KEY="${SUPABASE_PUBLISHABLE_KEY:-${SUPABASE_ANON_KEY:-${NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY:-${NEXT_PUBLIC_SUPABASE_ANON_KEY:-${VITE_SUPABASE_ANON_KEY:-}}}}}"
RESOLVED_MOCK="${USE_MOCK_DATA:-false}"

DART_DEFINES=()

if [ -n "$RESOLVED_URL" ] && [ -n "$RESOLVED_KEY" ]; then
  DART_DEFINES+=(
    "--dart-define=SUPABASE_URL=$RESOLVED_URL"
    "--dart-define=SUPABASE_PUBLISHABLE_KEY=$RESOLVED_KEY"
    "--dart-define=USE_MOCK_DATA=$RESOLVED_MOCK"
  )
elif [ -f "env.json" ]; then
  DART_DEFINES+=("--dart-define-from-file=env.json")
elif [ -f ".env" ]; then
  DART_DEFINES+=("--dart-define-from-file=.env")
fi

"$FLUTTER_BIN" build web --release "${DART_DEFINES[@]}"

# Bersihkan file simbol debug yang tidak dipakai di produksi
rm -rf build/web/canvaskit/*.symbols build/web/canvaskit/chromium/*.symbols \
  build/web/canvaskit/skwasm* build/web/canvaskit/wimp* build/web/canvaskit/webparagraph || true
