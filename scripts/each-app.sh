#!/usr/bin/env bash
# 모든 앱에 같은 작업을 실행합니다.
#   ./scripts/each-app.sh check     전체 검사 (포맷 확인, 린트, 타입, 테스트)
#   ./scripts/each-app.sh install   의존성 설치
#
# 동작: apps/*/ 폴더마다, scripts/lang/*.sh 어댑터 중 그 폴더의 표식 파일
#       (예: package.json, pyproject.toml)에 맞는 어댑터를 찾아 실행합니다.
#       한 앱에 언어가 둘이면(예: Python 백엔드 + TS 관리 화면) 둘 다 실행합니다.

set -u
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
. "$ROOT/scripts/lib.sh"

action="${1:-check}"
case "$action" in
  check|install) ;;
  *) echo "사용법: $0 check|install" >&2; exit 64 ;;
esac

failed=""
ran=0
for app in "$ROOT"/apps/*/; do
  [ -d "$app" ] || continue
  app="${app%/}"
  for adapter in "$ROOT"/scripts/lang/*.sh; do
    case "$(basename "$adapter")" in _*) continue ;; esac
    (
      . "$adapter"
      has_marker "$app" "$LANG_MARKERS" || exit 100
      echo "▶ [$LANG_NAME] ${app#$ROOT/} : $action"
      "lang_$action" "$app"
    )
    rc=$?
    [ $rc -eq 100 ] && continue
    ran=$((ran + 1))
    [ $rc -ne 0 ] && failed="$failed ${app#$ROOT/}($(basename "$adapter" .sh))"
  done
done

if [ $ran -eq 0 ]; then
  echo "실행할 앱이 없습니다 (apps/ 아래에 언어 표식 파일이 있는 폴더가 없음)."
  exit 0
fi
if [ -n "$failed" ]; then
  echo "✗ 실패:$failed"
  exit 1
fi
echo "✓ 모두 통과 ($ran 건)"
