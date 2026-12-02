#!/usr/bin/env bash
# PHP 어댑터 — Docker 앱 기본
# PHP 는 확장 모듈이 실행기에 붙어서 컴퓨터마다 달라지기 쉬우므로, 기본 실행 환경은 Docker 입니다
# (templates/stacks.md 참고). 그래서 저장할 때 도는 훅은 아무것도 하지 않고,
# 검사와 설치는 each-app.sh 가 컨테이너 안에서 실행합니다.
#   apps/<앱>/Dockerfile 과 compose.yaml 의 서비스 이름(= 앱 폴더 이름)이 필요합니다.

LANG_NAME="php"
LANG_EXTS="php"
LANG_MARKERS="composer.json"

# 컨테이너 안에서 실행되는 명령 (작업 폴더는 앱 폴더)
LANG_DOCKER_INSTALL="composer install --no-interaction"
LANG_DOCKER_CHECK='composer validate --no-check-publish --quiet && find . -name "*.php" -not -path "./vendor/*" -print0 | xargs -0 -n1 php -l >/dev/null && { [ ! -x vendor/bin/pint ] || vendor/bin/pint --test; } && { [ ! -x vendor/bin/phpunit ] || vendor/bin/phpunit; }'

# 컴퓨터에 PHP 를 직접 깔았다면(Docker 를 쓰지 않는 앱) 문법 검사만 합니다.
lang_format() { return 0; }

lang_lint() {
  have php || return 0
  local out rc
  out="$(php -l "$1" 2>&1)"; rc=$?
  [ $rc -eq 0 ] && return 0
  printf '%s\n' "$out" | head -n 60
  return $rc
}

lang_install() {
  (cd "$1" && have composer && composer install --no-interaction) || true
}

lang_check() {
  (cd "$1" || exit 0
   have php || { echo "  (php 없음, 건너뜀 — Docker 앱이면 Dockerfile 을 확인하세요)"; exit 0; }
   find . -name "*.php" -not -path "./vendor/*" -print0 | xargs -0 -n1 php -l >/dev/null)
}
