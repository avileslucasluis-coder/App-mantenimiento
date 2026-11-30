#!/usr/bin/env bash
set -euo pipefail

: "${API_URL:?Configura API_URL con la URL HTTPS de la API}"
if [[ "$API_URL" != https://* ]]; then
  echo "API_URL debe usar HTTPS para el despliegue web." >&2
  exit 1
fi

FLUTTER_VERSION=3.44.4
FLUTTER_DIR="${RENDER_SRC_ROOT:-$PWD}/.render-flutter"
if [[ ! -x "$FLUTTER_DIR/bin/flutter" ]]; then
  git clone --depth 1 --branch "$FLUTTER_VERSION" https://github.com/flutter/flutter.git "$FLUTTER_DIR"
fi
export PATH="$FLUTTER_DIR/bin:$PATH"
flutter config --no-analytics
flutter pub get
flutter build web --release --dart-define="API_URL=$API_URL"
