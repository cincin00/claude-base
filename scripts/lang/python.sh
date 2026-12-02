#!/usr/bin/env bash
# Python 어댑터
# 포맷·린트: Ruff (설치돼 있으면 ruff, 없으면 uvx ruff 로 자동 실행)
# 테스트: pytest (uv 프로젝트면 uv run pytest)

LANG_NAME="python"
LANG_EXTS="py pyi"
LANG_MARKERS="pyproject.toml requirements.txt setup.py"

_ruff() {
  if have ruff; then ruff "$@"
  elif have uvx; then uvx -q ruff "$@"
  else return 0
  fi
}

lang_format() {
  _ruff format -q "$1"
  return 0
}

lang_lint() {
  local out rc
  out="$(_ruff check --fix -q "$1" 2>&1)"; rc=$?
  [ $rc -eq 0 ] && return 0
  printf '%s\n' "$out" | head -n 60
  return $rc
}

lang_install() {
  (
    cd "$1" || exit 0
    if [ -f uv.lock ] || { [ -f pyproject.toml ] && have uv; }; then uv sync
    elif [ -f requirements.txt ]; then python3 -m pip install -r requirements.txt
    fi
  )
}

lang_check() {
  (
    cd "$1" || exit 0
    rc=0
    _ruff check . || rc=1
    _ruff format --check . || rc=1
    if [ -d tests ] || ls test_*.py >/dev/null 2>&1; then
      if [ -f pyproject.toml ] && have uv; then uv run pytest -q; t=$?
      elif have pytest; then pytest -q; t=$?
      else echo "  (pytest 없음, 테스트 건너뜀)"; t=0
      fi
      # 5 = 수집된 테스트 없음 → 실패로 보지 않음
      [ $t -ne 0 ] && [ $t -ne 5 ] && rc=1
    fi
    exit $rc
  )
}
