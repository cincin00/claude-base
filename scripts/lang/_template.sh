#!/usr/bin/env bash
# ─────────────────────────────────────────────────────────────
# 언어 어댑터 템플릿. 새 언어는 이 파일을 복사해 <언어>.sh 로 만듭니다.
# (/add-language 스킬이 이 작업을 대신합니다)
#
# 어댑터 = "이 언어의 파일을 어떤 도구로 포맷·검사하는가"를 적은 연결 파일.
# 훅(.claude/hooks/format.sh)과 전체 검사(scripts/each-app.sh)가 이 파일만 보고 동작하므로,
# 언어를 추가할 때 다른 스크립트는 고칠 필요가 없습니다.
#
# 규칙
#  - 도구가 설치되어 있지 않으면 아무것도 하지 않고 0 을 반환합니다 (작업을 막지 않음).
#  - lang_lint 는 오류가 있을 때만 0 이 아닌 값을 반환하고, 오류 내용을 출력합니다.
#    (훅이 이 출력을 Claude 에게 보여줘서 스스로 고치게 합니다)
#  - 파일 이름이 _ 로 시작하면 무시됩니다 (이 템플릿처럼).
# ─────────────────────────────────────────────────────────────

LANG_NAME="example"
LANG_EXTS="ex exs"                 # 이 언어 파일 확장자 (소문자, 공백 구분)
LANG_MARKERS="mix.exs"             # 앱 폴더에 이 파일이 있으면 이 언어 앱으로 판단

# (선택) Docker 앱용. 앱 폴더에 Dockerfile 이 있으면 each-app.sh 가 위 lang_install/lang_check 대신
# 아래 명령을 compose 서비스 안에서 실행합니다. Docker 로 돌리는 언어(PHP, C 등)만 채웁니다.
# LANG_DOCKER_INSTALL="mix deps.get"
# LANG_DOCKER_CHECK="mix format --check-formatted && mix test"

# 파일 하나 포맷 (훅에서 호출)
lang_format() {
  have mix || return 0
  mix format "$1"
}

# 파일 하나 린트. 오류가 있으면 출력하고 0 이 아닌 값 반환 (훅에서 호출)
lang_lint() {
  return 0
}

# 앱 폴더 하나의 의존성 설치 (each-app.sh install)
lang_install() {
  (cd "$1" && have mix && mix deps.get) || true
}

# 앱 폴더 하나 전체 검사: 포맷 확인 + 린트 + 테스트 (each-app.sh check)
lang_check() {
  (cd "$1" && have mix || exit 0
   mix format --check-formatted && mix test)
}
