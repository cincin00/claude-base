#!/usr/bin/env bash
# TypeScript / JavaScript 어댑터
# 우선순위: Biome → (없으면) Prettier + ESLint
# 도구는 앱 폴더(또는 상위 폴더)의 node_modules/.bin 에 설치된 것만 씁니다.
#   설치 예: cd apps/web && npm i -D @biomejs/biome && npx biome init

LANG_NAME="typescript"
LANG_EXTS="ts tsx js jsx mjs cjs"
LANG_MARKERS="package.json"

# 파일($2) 위치에서 위로 올라가며 로컬 도구($1) 경로를 찾음
_ts_bin() {
  local d
  d="$(find_up "node_modules/.bin/$1" "$2")" || return 1
  printf '%s' "$d/node_modules/.bin/$1"
}

lang_format() {
  local bin
  if bin="$(_ts_bin biome "$1")"; then
    "$bin" format --write "$1"
  elif bin="$(_ts_bin prettier "$1")"; then
    "$bin" --write "$1"
  fi
  return 0
}

lang_lint() {
  local bin out rc
  if bin="$(_ts_bin biome "$1")"; then
    out="$("$bin" lint "$1" 2>&1)"; rc=$?
  elif bin="$(_ts_bin eslint "$1")"; then
    out="$("$bin" "$1" 2>&1)"; rc=$?
  else
    return 0
  fi
  [ $rc -eq 0 ] && return 0
  printf '%s\n' "$out" | head -n 60
  return $rc
}

lang_install() {
  (
    cd "$1" || exit 0
    if [ -f pnpm-lock.yaml ] && have pnpm; then pnpm install --frozen-lockfile
    elif [ -f yarn.lock ] && have yarn; then yarn install --frozen-lockfile
    elif [ -f bun.lockb ] || [ -f bun.lock ]; then have bun && bun install --frozen-lockfile
    elif [ -f package-lock.json ]; then npm ci
    elif have npm; then npm install
    fi
  )
}

lang_check() {
  (
    cd "$1" || exit 0
    have npm || { echo "  (npm 없음, 건너뜀)"; exit 0; }
    rc=0
    if [ -x node_modules/.bin/biome ]; then
      node_modules/.bin/biome check . || rc=1
    else
      [ -x node_modules/.bin/prettier ] && { node_modules/.bin/prettier --check . || rc=1; }
      [ -x node_modules/.bin/eslint ] && { node_modules/.bin/eslint . || rc=1; }
    fi
    if [ -f tsconfig.json ] && [ -x node_modules/.bin/tsc ]; then
      node_modules/.bin/tsc --noEmit || rc=1
    fi
    npm run -s test --if-present || rc=1
    exit $rc
  )
}
