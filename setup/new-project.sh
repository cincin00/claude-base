#!/usr/bin/env bash
# 기반 템플릿을 복사해 새 프로젝트를 만듭니다.
#   사용법: ./setup/new-project.sh ../my-new-project
#
# 복사하지 않는 것: .git(새로 시작), 개인 설정, inbox 원본, 설치된 의존성
# 복사 후: 새 폴더를 VS Code 로 열고 Claude Code 에서 /bootstrap 실행
# (GitHub 의 "Use this template" 으로 만들었다면 이 스크립트 대신 /bootstrap 이 훅을 켭니다)

set -eu
SRC="$(cd "$(dirname "$0")/.." && pwd)"
DEST="${1:-}"
[ -n "$DEST" ] || { echo "사용법: $0 <새 프로젝트 경로>" >&2; exit 64; }
[ -e "$DEST" ] && { echo "이미 있는 경로입니다: $DEST" >&2; exit 1; }

mkdir -p "$DEST"
if command -v rsync >/dev/null 2>&1; then
  rsync -a \
    --exclude '.git/' \
    --exclude 'CLAUDE.local.md' \
    --exclude '.claude/settings.local.json' \
    --exclude '/inbox/*' \
    --exclude '/context/*' \
    --exclude 'node_modules/' \
    --exclude '.venv/' \
    --exclude '__pycache__/' \
    "$SRC/" "$DEST/"
else
  # rsync 가 없으면(예: Windows Git Bash) cp 후 정리
  cp -R "$SRC/." "$DEST/"
  rm -rf "$DEST/.git" "$DEST/CLAUDE.local.md" "$DEST/.claude/settings.local.json"
  find "$DEST/inbox" "$DEST/context" -mindepth 1 -delete 2>/dev/null || true
  find "$DEST" -type d \( -name node_modules -o -name .venv -o -name __pycache__ \) -prune -exec rm -rf {} + 2>/dev/null || true
fi
mkdir -p "$DEST/inbox" "$DEST/context"
touch "$DEST/inbox/.gitkeep" "$DEST/context/.gitkeep"
chmod +x "$DEST"/scripts/*.sh "$DEST"/scripts/lang/*.sh "$DEST"/.claude/hooks/*.sh "$DEST"/.githooks/* "$DEST"/setup/*.sh 2>/dev/null || true

cd "$DEST"
git init -q 2>/dev/null || true
# 커밋 전 검사와 커밋 메시지 규칙 켜기 (git 설정은 복사되지 않으므로 새 프로젝트마다 한 번 필요)
git config core.hooksPath .githooks 2>/dev/null || true
echo "✓ 새 프로젝트를 만들었습니다: $(pwd)"
echo "  다음: 이 폴더를 VS Code 로 열고, Claude Code 에서 /bootstrap 을 실행하세요."
