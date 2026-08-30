#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck source=../lib/docker_cleanup.sh
source "${repo_root}/lib/docker_cleanup.sh"

fail=0

assert_eq() {
  local expected="$1"
  local actual="$2"
  local label="$3"
  if [[ "$expected" != "$actual" ]]; then
    printf 'FAIL: %s\n' "$label" >&2
    printf 'expected: %q\n' "$expected" >&2
    printf 'actual:   %q\n' "$actual" >&2
    fail=1
  fi
}

tmpdir="$(mktemp -d)"
trap 'rm -rf "$tmpdir"' EXIT

cat > "${tmpdir}/prune.yml" <<'YAML'
version: 1
confirm: false
max_items: 2
YAML

load_config "${tmpdir}/prune.yml"
assert_eq "false" "$CONFIG_CONFIRM" "confirm is parsed"
assert_eq "2" "$CONFIG_MAX_ITEMS" "max_items is parsed"

assert_eq "0" "$(count_lines "")" "empty input has zero lines"
assert_eq "3" "$(count_lines $'a\nb\nc')" "three identifiers are counted"

assert_eq $'a\nb' "$(select_ids $'a\nb\nc')" "max_items limits identifiers"
CONFIG_MAX_ITEMS=1
assert_eq "a" "$(select_ids $'a\nb')" "lower limit is honoured"

assert_eq "container a" "$(print_ids "container" "a")" "identifier is labelled"

if [[ "$fail" -ne 0 ]]; then
  exit 1
fi
printf 'all checks passed\n'
