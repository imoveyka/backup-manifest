#!/usr/bin/env bash
# File discovery and digest helpers.

is_excluded() {
  local rel="$1" pattern
  for pattern in "${MANIFEST_EXCLUDES[@]}"; do
    case "$rel" in
      $pattern|*/$pattern|$pattern/*|*/$pattern/*) return 0 ;;
    esac
  done
  return 1
}

collect_files() {
  local root="$1" path rel
  while IFS= read -r path; do
    rel="${path#"$root"/}"
    if is_excluded "$rel"; then
      continue
    fi
    printf '%s\n' "$rel"
  done < <(find "$root" -type f | LC_ALL=C sort)
}

digest_cmd() {
  local tool="$1" flag="$2" file="$3" out
  if command -v "$tool" >/dev/null 2>&1; then
    out="$("$tool" "$file")"
  elif command -v shasum >/dev/null 2>&1; then
    # shellcheck disable=SC2086
    out="$(shasum $flag "$file")"
  else
    printf 'no hashing tool found for %s\n' "$tool" >&2
    return 2
  fi
  printf '%s\n' "${out%% *}"
}

hash_file() {
  local file="$1"
  case "$MANIFEST_ALGO" in
    sha256) digest_cmd sha256sum "-a 256" "$file" ;;
    sha1) digest_cmd sha1sum "-a 1" "$file" ;;
    *)
      printf 'unsupported algorithm: %s\n' "$MANIFEST_ALGO" >&2
      return 2
      ;;
  esac
}
