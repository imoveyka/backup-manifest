#!/usr/bin/env bash
# Self-contained checks for bin/manifest.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BIN="$ROOT/bin/manifest"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

failures=0

check() {
  local label="$1" expected="$2" actual="$3"
  if [ "$expected" = "$actual" ]; then
    printf 'ok   %s\n' "$label"
  else
    printf 'fail %s (expected %s, got %s)\n' "$label" "$expected" "$actual" >&2
    failures=$((failures + 1))
  fi
}

seed_home() {
  local home="$1"
  mkdir -p "$home/docs" "$home/.cache"
  printf 'notes\n' > "$home/docs/notes.txt"
  printf 'export CSV=1\n' > "$home/docs/exports.csv"
  printf 'junk\n' > "$home/.cache/blob.bin"
  printf 'scratch\n' > "$home/scratch.tmp"
}

HOME_DIR="$WORK/home"
seed_home "$HOME_DIR"

cat > "$WORK/manifest.toml" <<'EOF'
algorithm = "sha256"
exclude = [".cache", "*.tmp"]
EOF

"$BIN" generate --root "$HOME_DIR" --config "$WORK/manifest.toml" --manifest "$WORK/one.sha256" > "$WORK/generate.log"
entries="$(wc -l < "$WORK/one.sha256" | tr -d ' ')"
check "tracks only included files" "2" "$entries"
check "summary mentions entries" "1" "$(grep -c 'generated 2 entries' "$WORK/generate.log")"

"$BIN" verify --root "$HOME_DIR" --manifest "$WORK/one.sha256" > "$WORK/verify.log" 2>&1
check "clean verify exits zero" "0" "$?"
check "clean verify counts both" "1" "$(grep -c 'verified 2 ok' "$WORK/verify.log")"

printf 'tampered\n' >> "$HOME_DIR/docs/notes.txt"
set +e
"$BIN" verify --root "$HOME_DIR" --manifest "$WORK/one.sha256" > "$WORK/drift.log" 2>&1
status=$?
set -e
check "drift exits one" "1" "$status"
check "drift names the file" "1" "$(grep -c 'changed docs/notes.txt' "$WORK/drift.log")"

rm "$HOME_DIR/docs/exports.csv"
set +e
"$BIN" verify --root "$HOME_DIR" --manifest "$WORK/one.sha256" > "$WORK/missing.log" 2>&1
status=$?
set -e
check "missing file fails verify" "1" "$status"
check "missing file is named" "1" "$(grep -c 'missing docs/exports.csv' "$WORK/missing.log")"

json="$("$BIN" verify --root "$HOME_DIR" --manifest "$WORK/one.sha256" --format json 2>/dev/null || true)"
check "json summary shape" "1" "$(printf '%s' "$json" | grep -c '"event":"verify"')"

if [ "$failures" -ne 0 ]; then
  printf '%s check(s) failed\n' "$failures" >&2
  exit 1
fi
printf 'all checks passed\n'
