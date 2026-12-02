#!/usr/bin/env bash
# 내 컴퓨터가 이 템플릿을 쓸 준비가 됐는지 점검합니다 (설치는 하지 않고, 빠진 것의 설치 방법만 안내).
#   ./scripts/check-machine.sh
# 종료 코드: 0 필수 항목 모두 있음, 1 필수 항목이 빠짐
# macOS 기본 bash(3.2)에서도 돕니다.

have() { command -v "$1" >/dev/null 2>&1; }
os="$(uname -s)"
case "$os" in
  Darwin) pm="brew install" ;;
  Linux)  pm="sudo apt install" ;;
  *)      pm="" ;;
esac
miss_req=0

# 항목: 이름 | 필수 여부(필수/선택) | 확인 결과 | 설치 안내
row() { printf '%-14s %-4s %-3s %s\n' "$1" "$2" "$3" "$4"; }
ver() { "$@" 2>&1 | head -n 1; }

echo "점검 결과 ( ✓ 있음   ✗ 없음   · 없어도 됨 )"
echo "------------------------------------------------------------"

# git
if have git; then row git 필수 "✓" "$(ver git --version)"
else row git 필수 "✗" "${pm:+$pm git}"; miss_req=1; fi

# gh
if have gh; then
  if gh auth status >/dev/null 2>&1; then row gh 선택 "✓" "$(ver gh --version) · 로그인됨"
  else row gh 선택 "✓" "설치됨 · 로그인 안 됨 → gh auth login"; fi
else row gh 선택 "·" "${pm:+$pm gh} (GitHub 에 올릴 때만 필요)"; fi

# Claude Code
if have claude; then row claude 필수 "✓" "$(ver claude --version)"
else row claude 필수 "✗" "curl -fsSL https://claude.ai/install.sh | bash"; miss_req=1; fi

# mise
if have mise; then row mise 필수 "✓" "$(ver mise --version)"
else
  if [ "$os" = Darwin ]; then row mise 필수 "✗" "brew install mise"; else row mise 필수 "✗" "curl https://mise.run | sh"; fi
  miss_req=1
fi

# Docker (Docker 앱을 쓸 때만 필수)
if have docker; then
  if docker info >/dev/null 2>&1; then row docker 선택 "✓" "$(ver docker --version) · 켜져 있음"
  else row docker 선택 "✓" "설치됨 · 꺼져 있음 (Docker 앱 실행 필요)"; fi
else row docker 선택 "·" "PHP, C 등 Docker 앱을 쓸 때만 필요. macOS 는 Docker Desktop 또는 OrbStack"; fi

# jq
if have jq; then row jq 선택 "✓" "$(ver jq --version)"
else row jq 선택 "·" "없으면 python3 로 대신함 (${pm:+$pm jq})"; fi

# bash 버전
bv="${BASH_VERSION%%(*}"
row bash 선택 "✓" "$bv"

echo "------------------------------------------------------------"
echo "이 프로젝트 설정"
# 프로젝트 폴더 안에서 실행했을 때만 보여 줌
if git rev-parse --show-toplevel >/dev/null 2>&1; then
  hp="$(git config --get core.hooksPath 2>/dev/null)"
  if [ "$hp" = ".githooks" ]; then row "git 훅" 권장 "✓" "켜져 있음 (커밋 전 검사, 메시지 규칙)"
  else row "git 훅" 권장 "✗" "git config core.hooksPath .githooks   (또는 mise run setup)"; fi
fi
cs="$HOME/.claude/settings.json"
if [ -f "$cs" ]; then
  d="$(grep -o '"cleanupPeriodDays"[^,}]*' "$cs" 2>/dev/null | head -n 1)"
  row "대화 기록" 참고 "·" "${d:-cleanupPeriodDays 미설정 → 기본값(30일) 적용}"
else
  row "대화 기록" 참고 "·" "~/.claude/settings.json 없음 → 기본값(30일) 적용"
fi

echo "------------------------------------------------------------"
if [ $miss_req -eq 0 ]; then echo "필수 항목은 모두 있습니다."; else echo "✗ 필수 항목이 빠져 있습니다. 위 설치 안내를 따라 설치한 뒤 다시 실행하세요."; fi
exit $miss_req
