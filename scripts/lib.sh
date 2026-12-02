#!/usr/bin/env bash
# 여러 스크립트가 같이 쓰는 작은 함수 모음.
# macOS 기본 bash(3.2)에서도 돌도록 bash 4 전용 문법은 쓰지 않습니다.

# 명령이 설치되어 있는지
have() { command -v "$1" >/dev/null 2>&1; }

# JSON 문자열($1)에서 점으로 이어진 경로($2, 예: tool_input.file_path)의 값을 꺼냄.
# jq 가 있으면 jq, 없으면 python3 를 씀. 둘 다 없으면 빈 값.
json_get() {
  if have jq; then
    printf '%s' "$1" | jq -r ".$2 // empty" 2>/dev/null
  elif have python3; then
    printf '%s' "$1" | python3 -c '
import sys, json
try:
    d = json.load(sys.stdin)
except Exception:
    sys.exit(0)
for k in sys.argv[1].split("."):
    d = d.get(k) if isinstance(d, dict) else None
print(d if isinstance(d, str) else "")
' "$2"
  fi
}

# 시작 경로($2)에서 위로 올라가며 표식($1, 예: package.json 또는 node_modules/.bin/biome)이
# 있는 폴더를 찾아 출력. 못 찾으면 1 을 반환.
find_up() {
  local dir
  if [ -d "$2" ]; then dir="$(cd "$2" 2>/dev/null && pwd)"; else dir="$(cd "$(dirname "$2")" 2>/dev/null && pwd)"; fi
  [ -n "$dir" ] || return 1
  while [ "$dir" != "/" ] && [ -n "$dir" ]; do
    if [ -e "$dir/$1" ]; then printf '%s\n' "$dir"; return 0; fi
    dir="$(dirname "$dir")"
  done
  return 1
}

# 파일 확장자를 소문자로 출력 (없으면 빈 값)
ext_of() {
  local b; b="$(basename "$1")"
  case "$b" in
    *.*) printf '%s' "${b##*.}" | tr '[:upper:]' '[:lower:]' ;;
  esac
}

# 단어($1)가 공백으로 구분된 목록($2)에 있는지
in_list() {
  local w
  for w in $2; do [ "$w" = "$1" ] && return 0; done
  return 1
}

# 폴더($1)에 표식 파일 목록($2) 중 하나라도 있는지
has_marker() {
  local m
  for m in $2; do [ -e "$1/$m" ] && return 0; done
  return 1
}
