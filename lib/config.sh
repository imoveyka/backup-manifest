#!/usr/bin/env bash
# Configuration loading for backup manifest runs.

MANIFEST_ROOT="${HOME}"
MANIFEST_ALGO="sha256"
MANIFEST_EXCLUDES=()

trim() {
  local value="$1"
  value="${value#"${value%%[![:space:]]*}"}"
  value="${value%"${value##*[![:space:]]}"}"
  printf '%s' "$value"
}

split_list() {
  local raw="$1" item
  raw="${raw#[}"
  raw="${raw%]}"
  local IFS=','
  for item in $raw; do
    item="$(trim "$item")"
    item="${item%\"}"
    item="${item#\"}"
    [ -n "$item" ] && printf '%s\n' "$item"
  done
}

load_config() {
  local file="$1" line key value item
  if [ ! -f "$file" ]; then
    printf 'config not found: %s\n' "$file" >&2
    return 1
  fi
  while IFS= read -r line || [ -n "$line" ]; do
    line="$(trim "${line%%#*}")"
    [ -z "$line" ] && continue
    key="$(trim "${line%%=*}")"
    value="$(trim "${line#*=}")"
    case "$key" in
      root)
        value="${value%\"}"
        value="${value#\"}"
        MANIFEST_ROOT="$value"
        ;;
      algorithm)
        value="${value%\"}"
        value="${value#\"}"
        MANIFEST_ALGO="$value"
        ;;
      exclude)
        while IFS= read -r item; do
          MANIFEST_EXCLUDES+=("$item")
        done < <(split_list "$value")
        ;;
      *)
        printf 'unknown config key: %s\n' "$key" >&2
        return 1
        ;;
    esac
  done < "$file"
}
