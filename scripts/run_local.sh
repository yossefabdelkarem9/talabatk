#!/usr/bin/env bash
set -euo pipefail

root_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

if ! command -v node >/dev/null 2>&1 || ! command -v npx >/dev/null 2>&1; then
  echo "Node.js and npm/npx are required. Install the project-supported Node.js version first." >&2
  exit 1
fi

if ! command -v java >/dev/null 2>&1; then
  echo "Java is required by the Firebase Firestore Emulator." >&2
  exit 1
fi

if [[ -n "${FLUTTER_BIN:-}" ]]; then
  flutter_bin="$FLUTTER_BIN"
elif command -v flutter >/dev/null 2>&1; then
  flutter_bin="$(command -v flutter)"
elif [[ -x "$HOME/flutter/bin/flutter" ]]; then
  flutter_bin="$HOME/flutter/bin/flutter"
else
  echo "Flutter was not found. Add it to PATH or set FLUTTER_BIN to its executable." >&2
  exit 1
fi

if [[ ! -x "$flutter_bin" ]]; then
  echo "Flutter executable is not executable: $flutter_bin" >&2
  exit 1
fi

app_dir="$root_dir/apps/talabatak_customer"
cd "$app_dir"
"$flutter_bin" pub get

for port in 9099 8080 9199; do
  if curl --silent --show-error --connect-timeout 1 \
    "http://127.0.0.1:$port/" -o /dev/null 2>/dev/null; then
    echo "Port $port is already in use. Stop the existing emulator before starting another." >&2
    exit 1
  fi
done

cd "$root_dir"
npx --yes firebase-tools emulators:start \
  --only auth,firestore,storage \
  --project demo-talabatak &
emulator_pid=$!

cleanup() {
  if kill -0 "$emulator_pid" 2>/dev/null; then
    kill "$emulator_pid" 2>/dev/null || true
    wait "$emulator_pid" 2>/dev/null || true
  fi
}
trap cleanup EXIT INT TERM

emulators_ready=false
for _ in $(seq 1 180); do
  if ! kill -0 "$emulator_pid" 2>/dev/null; then
    wait "$emulator_pid"
    echo "Firebase emulators stopped before they became ready." >&2
    exit 1
  fi

  ready=true
  for port in 9099 8080 9199; do
    if ! curl --silent --show-error --connect-timeout 1 \
      "http://127.0.0.1:$port/" -o /dev/null 2>/dev/null; then
      ready=false
      break
    fi
  done
  if [[ "$ready" == true ]]; then
    emulators_ready=true
    break
  fi
  sleep 1
done

if [[ "$emulators_ready" != true ]]; then
  echo "Timed out waiting for Firebase emulators. Check the Firebase CLI output above." >&2
  exit 1
fi

echo "Firebase emulators are ready. Starting the customer app at http://127.0.0.1:5173"
cd "$app_dir"
exec "$flutter_bin" run \
  -d web-server \
  --web-hostname 127.0.0.1 \
  --web-port 5173 \
  --target lib/main.dart
