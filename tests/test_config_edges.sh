#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck source=../lib/docker_cleanup.sh
source "${repo_root}/lib/docker_cleanup.sh"

tmpdir="$(mktemp -d)"
trap 'rm -rf "$tmpdir"' EXIT

cat > "${tmpdir}/edge.yml" <<'YAML'
# comment line
version: 1

confirm: "false"
max_items: 3
YAML

load_config "${tmpdir}/edge.yml"

if [[ "$CONFIG_CONFIRM" != "false" ]]; then
  printf 'quoted confirm was not parsed\n' >&2
  exit 1
fi

if [[ "$CONFIG_MAX_ITEMS" != "3" ]]; then
  printf 'max_items was not parsed\n' >&2
  exit 1
fi

if [[ "$(count_lines "")" != "0" ]]; then
  printf 'empty count should be zero\n' >&2
  exit 1
fi

printf 'edge checks passed\n'
