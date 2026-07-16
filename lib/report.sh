#!/usr/bin/env bash
# Summary emitters for text, json, and csv output.

report_generate() {
  local format="$1" count="$2" manifest="$3"
  case "$format" in
    text) printf 'generated %s entries -> %s\n' "$count" "$manifest" ;;
    json) printf '{"event":"generate","entries":%s,"manifest":"%s"}\n' "$count" "$manifest" ;;
    csv) printf 'event,entries,manifest\ngenerate,%s,%s\n' "$count" "$manifest" ;;
    *)
      printf 'unknown format: %s\n' "$format" >&2
      return 2
      ;;
  esac
}

report_verify() {
  local format="$1" ok="$2" drift="$3" missing="$4"
  case "$format" in
    text) printf 'verified %s ok, %s changed, %s missing\n' "$ok" "$drift" "$missing" ;;
    json) printf '{"event":"verify","ok":%s,"changed":%s,"missing":%s}\n' "$ok" "$drift" "$missing" ;;
    csv) printf 'event,ok,changed,missing\nverify,%s,%s,%s\n' "$ok" "$drift" "$missing" ;;
    *)
      printf 'unknown format: %s\n' "$format" >&2
      return 2
      ;;
  esac
}
