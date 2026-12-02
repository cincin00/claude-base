#!/usr/bin/env bash
# 모든 앱에 같은 작업을 실행합니다.
#   ./scripts/each-app.sh check     전체 검사 (포맷 확인, 린트, 타입, 테스트)
#   ./scripts/each-app.sh install   의존성 설치
#
# 동작: apps/*/ 폴더마다, scripts/lang/*.sh 어댑터 중 그 폴더의 표식 파일
#       (예: package.json, pyproject.toml)에 맞는 어댑터를 찾아 실행합니다.
#       한 앱에 언어가 둘이면(예: Python 백엔드 + TS 관리 화면) 둘 다 실행합니다.
#
# 실행 위치: 앱 폴더에 Dockerfile 이 있으면 "Docker 앱"입니다. 이때는 어댑터의
#       LANG_DOCKER_INSTALL / LANG_DOCKER_CHECK 명령을 compose 서비스(= 앱 폴더 이름)
#       안에서 실행합니다. Docker 가 꺼져 있으면 그 앱은 "건너뜀"으로 표시합니다.

set -u
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
. "$ROOT/scripts/lib.sh"

action="${1:-check}"
case "$action" in
  check|install) ;;
  *) echo "사용법: $0 check|install" >&2; exit 64 ;;
esac

# 종료 코드 규칙: 0 통과, 100 이 어댑터는 이 앱과 무관, 101 건너뜀(도구 없음), 그 밖은 실패
run_in_docker() { # $1 compose 서비스 이름, $2 컨테이너 안에서 실행할 명령
  if ! have docker; then echo "  (docker 가 설치되어 있지 않아 건너뜀)"; return 101; fi
  if ! docker info >/dev/null 2>&1; then echo "  (Docker 가 켜져 있지 않아 건너뜀)"; return 101; fi
  if [ ! -f "$ROOT/compose.yaml" ]; then echo "  ✗ compose.yaml 이 없습니다"; return 1; fi
  docker compose -f "$ROOT/compose.yaml" run --rm --no-deps "$1" sh -lc "$2"
}

failed=""
skipped=""
ran=0
for app in "$ROOT"/apps/*/; do
  [ -d "$app" ] || continue
  app="${app%/}"
  for adapter in "$ROOT"/scripts/lang/*.sh; do
    case "$(basename "$adapter")" in _*) continue ;; esac
    (
      . "$adapter"
      has_marker "$app" "$LANG_MARKERS" || exit 100
      if [ -f "$app/Dockerfile" ]; then
        if [ "$action" = install ]; then cmd="${LANG_DOCKER_INSTALL-}"; else cmd="${LANG_DOCKER_CHECK-}"; fi
        if [ -n "$cmd" ]; then
          echo "▶ [$LANG_NAME · docker] ${app#$ROOT/} : $action"
          run_in_docker "$(basename "$app")" "$cmd"
          exit $?
        fi
      fi
      echo "▶ [$LANG_NAME] ${app#$ROOT/} : $action"
      "lang_$action" "$app"
    )
    rc=$?
    [ $rc -eq 100 ] && continue
    ran=$((ran + 1))
    label="${app#$ROOT/}($(basename "$adapter" .sh))"
    if [ $rc -eq 101 ]; then skipped="$skipped $label"
    elif [ $rc -ne 0 ]; then failed="$failed $label"
    fi
  done
done

if [ $ran -eq 0 ]; then
  echo "실행할 앱이 없습니다 (apps/ 아래에 언어 표식 파일이 있는 폴더가 없음)."
  exit 0
fi
[ -n "$skipped" ] && echo "△ 건너뜀 (실행되지 않았으니 통과로 보지 마세요):$skipped"
if [ -n "$failed" ]; then
  echo "✗ 실패:$failed"
  exit 1
fi
echo "✓ 실패 없음 ($ran 건 중 건너뜀 $(echo $skipped | wc -w | tr -d ' ') 건)"
