#!/usr/bin/env bash
# ─────────────────────────────────────────────────────────────
# PostToolUse 훅 (.claude/settings.json 에 등록됨)
# Claude 가 파일을 쓰거나(Write) 고친(Edit) 직후 자동으로 실행됩니다.
#
#  1) 훅 입력 JSON 에서 수정된 파일 경로를 꺼냄
#  2) 확장자에 맞는 언어 어댑터(scripts/lang/*.sh)를 찾음
#  3) 포맷 → 린트 순서로 실행
#  4) 린트 오류가 있으면 종료 코드 2 + 오류 내용을 stderr 로 보냄
#     → Claude 가 그 내용을 보고 바로 고칩니다.
#
# 도구가 없거나 맞는 어댑터가 없으면 조용히 0 으로 끝납니다 (작업을 막지 않음).
# ─────────────────────────────────────────────────────────────
set -u
ROOT="${CLAUDE_PROJECT_DIR:-$(pwd)}"
. "$ROOT/scripts/lib.sh" 2>/dev/null || exit 0

input="$(cat)"
file="$(json_get "$input" tool_input.file_path)"
[ -n "$file" ] || exit 0
case "$file" in /*) ;; *) file="$ROOT/$file" ;; esac
[ -f "$file" ] || exit 0

ext="$(ext_of "$file")"
[ -n "$ext" ] || exit 0

for adapter in "$ROOT"/scripts/lang/*.sh; do
  [ -f "$adapter" ] || continue
  case "$(basename "$adapter")" in _*) continue ;; esac
  out="$(
    . "$adapter"
    in_list "$ext" "$LANG_EXTS" || exit 100
    lang_format "$file" >/dev/null 2>&1
    lang_lint "$file" 2>&1
  )"
  rc=$?
  [ $rc -eq 100 ] && continue
  if [ $rc -ne 0 ]; then
    printf '린트 오류가 있습니다 (%s). 아래 내용을 보고 고쳐 주세요:\n%s\n' "${file#$ROOT/}" "$out" >&2
    exit 2
  fi
  exit 0
done
exit 0
