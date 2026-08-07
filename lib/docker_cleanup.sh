# shellcheck shell=bash

CONFIG_CONFIRM="true"
CONFIG_MAX_ITEMS="50"

trim() {
  printf '%s' "$1" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//'
}

load_config() {
  local file="$1"
  local line key value
  while IFS= read -r line || [[ -n "$line" ]]; do
    line="${line%%#*}"
    line="$(trim "$line")"
    [[ -z "$line" ]] && continue
    [[ "$line" != *:* ]] && continue
    key="$(trim "${line%%:*}")"
    value="$(trim "${line#*:}")"
    value="$(printf '%s' "$value" | sed 's/^"//;s/"$//')"
    case "$key" in
      confirm) CONFIG_CONFIRM="$value" ;;
      max_items) CONFIG_MAX_ITEMS="$value" ;;
    esac
  done < "$file"
}

count_lines() {
  local value="$1"
  if [[ -z "$value" ]]; then
    printf '0\n'
    return 0
  fi
  printf '%s\n' "$value" | wc -l | tr -d ' '
}

select_ids() {
  local ids="$1"
  local limit="${CONFIG_MAX_ITEMS:-50}"
  local count=0
  local id
  [[ -z "$ids" ]] && return 0
  while IFS= read -r id; do
    [[ -z "$id" ]] && continue
    printf '%s\n' "$id"
    count=$((count + 1))
    if (( count >= limit )); then
      break
    fi
  done <<< "$ids"
}

print_ids() {
  local kind="$1"
  local ids="$2"
  local id
  [[ -z "$ids" ]] && return 0
  while IFS= read -r id; do
    [[ -n "$id" ]] && printf '%s %s\n' "$kind" "$id"
  done <<< "$ids"
}

list_stopped_containers() {
  docker ps --filter "status=exited" --filter "status=created" --format '{{.ID}}' 2>/dev/null || true
}

list_dangling_images() {
  docker images --filter "dangling=true" --format '{{.ID}}' 2>/dev/null || true
}

remove_containers() {
  local ids="$1"
  local id
  [[ -z "$ids" ]] && return 0
  while IFS= read -r id; do
    [[ -z "$id" ]] && continue
    docker rm "$id" >/dev/null
  done <<< "$ids"
}

remove_images() {
  local ids="$1"
  local id
  [[ -z "$ids" ]] && return 0
  while IFS= read -r id; do
    [[ -z "$id" ]] && continue
    docker rmi "$id" >/dev/null
  done <<< "$ids"
}
