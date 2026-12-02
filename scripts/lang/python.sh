#!/usr/bin/env bash
# Python 어댑터
# 포맷·린트: Ruff. 찾는 순서는 ① 앱의 .venv ② uvx(임시 환경) ③ 컴퓨터 전역 ruff
#   (전역보다 프로젝트 안의 도구를 먼저 써서 컴퓨터 설정에 기대지 않게 합니다)
# 테스트: pytest (uv 프로젝트면 uv run pytest, 아니면 .venv 의 pytest)

LANG_NAME="python"
LANG_EXTS="py pyi"
LANG_MARKERS="pyproject.toml requirements.txt setup.py"

# 사용법: _ruff <기준 경로(파일 또는 폴더)> <ruff 인자...>
_ruff() {
  local base="$1" root
  shift
  if root="$(find_up .venv/bin/ruff "$base")"; then "$root/.venv/bin/ruff" "$@"
  elif have uvx; then uvx -q ruff "$@"
  elif have ruff; then ruff "$@"
  else return 0
  fi
}

lang_format() {
  _ruff "$1" format -q "$1"
  return 0
}

lang_lint() {
  local out rc
  out="$(_ruff "$1" check --fix -q "$1" 2>&1)"; rc=$?
  [ $rc -eq 0 ] && return 0
  printf '%s\n' "$out" | head -n 60
  return $rc
}

lang_install() {
  (
    cd "$1" || exit 0
    if [ -f uv.lock ] || { [ -f pyproject.toml ] && have uv; }; then
      uv sync
    elif [ -f requirements.txt ]; then
      # 전역 Python 에 설치하지 않고 앱 안의 .venv 에만 설치
      if have uv; then
        [ -d .venv ] || uv venv -q
        uv pip install -q -r requirements.txt
      else
        [ -d .venv ] || python3 -m venv .venv
        .venv/bin/python -m pip install -q -r requirements.txt
      fi
    fi
  )
}

lang_check() {
  (
    cd "$1" || exit 0
    rc=0
    _ruff . check . || rc=1
    _ruff . format --check . || rc=1
    if [ -d tests ] || ls test_*.py >/dev/null 2>&1; then
      if [ -f pyproject.toml ] && have uv; then uv run pytest -q; t=$?
      elif [ -x .venv/bin/pytest ]; then .venv/bin/pytest -q; t=$?
      elif have pytest; then pytest -q; t=$?
      else echo "  (pytest 없음, 테스트 건너뜀)"; t=0
      fi
      # 5 = 수집된 테스트 없음 → 실패로 보지 않음
      [ $t -ne 0 ] && [ $t -ne 5 ] && rc=1
    fi
    exit $rc
  )
}
