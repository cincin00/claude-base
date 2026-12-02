---
name: sync-base
description: claude-base 템플릿이 새 버전이 되었을 때, 이 프로젝트에 필요한 변경만 골라 가져온다. 스킬, 규칙, 스크립트, 훅 같은 "템플릿이 관리하는 파일"만 가져오고 프로젝트가 채운 파일은 건드리지 않는다. 템플릿을 업데이트해 달라고 할 때만 쓴다.
disable-model-invocation: true
argument-hint: "[템플릿 저장소 주소 또는 경로]"
---

# /sync-base $ARGUMENTS

복사로 만든 프로젝트는 템플릿과 연결이 끊어져 있습니다. 이 스킬은 템플릿의 새 변경을 **골라서** 가져옵니다.
원칙: **프로젝트가 채운 파일은 절대 덮어쓰지 않습니다.** 가져오기 전에 파일마다 보여주고 확인받습니다.

## 1. 준비
1. `.base-version` 에서 현재 버전(예: `claude-base 0.2.0`)과 `source:` 줄(저장소 주소)을 읽습니다.
2. 작업 폴더에 커밋하지 않은 변경이 있으면 알리고 먼저 커밋하거나 보관(stash)하게 합니다.
3. 템플릿 저장소 주소: 인자 → `.base-version` 의 `source:` → `git remote get-url base` 순서로 찾고, 없으면 사용자에게 묻습니다.
4. `base` 라는 이름의 git remote 가 없으면 **추가해도 되는지 묻고** `git remote add base <주소>` 를 합니다.
5. `git fetch base --tags` (태그는 `v0.2.0` 같은 모양, 템플릿 저장소가 릴리스마다 붙입니다).

## 2. 변경 목록 만들기
- 현재 버전 태그와 새 버전 사이: `git diff --name-status v<현재> <새 태그 또는 base/main>`
  (두 쪽 모두 템플릿 저장소의 기록이라 비교가 됩니다. 태그가 없으면 `CHANGELOG.md` 의 내용으로 대신하고 그렇다고 알립니다.)
- `CHANGELOG.md` 의 그 구간을 3~5줄로 요약해 먼저 보여줍니다.

## 3. 파일 분류
| 분류 | 파일 | 처리 |
|---|---|---|
| **템플릿 관리** | `.claude/skills/**`, `.claude/rules/general.md`, `.claude/rules/docs.md`, `.claude/hooks/**`, `.claude/agents/**`, `scripts/**`, `.githooks/**`, `templates/**`, `.github/workflows/check.yml`, `.editorconfig`, `.gitattributes`, `setup/**` | 가져오기 후보 |
| **프로젝트가 채움** | `AGENTS.md`, `CLAUDE.md`, `docs/**`, `contracts/**`, `mise.toml`, `mise.lock`, `compose.yaml`, `compose/**`, `.env*`, `apps/**`, `.gitignore`, `.claude/rules/lang/**`, `.claude/settings.json`, `README.md` | **건드리지 않음**. 바뀐 내용만 알려 주고, 반영할지는 사용자가 정함 |
| 삭제된 파일 | 위 분류를 따름 | 삭제할지 물음 |

## 4. 가져오기 (파일마다)
1. 이 프로젝트에서 그 파일을 **고쳤는지** 확인합니다: `git diff v<현재> HEAD -- <파일>` 은 쓸 수 없으니(기록이 이어져 있지 않음),
   `git show v<현재>:<파일>` 과 지금 파일을 비교합니다.
   - 같다 → 새 버전으로 바꿔도 안전. 변경 내용을 요약해서 보여줍니다.
   - 다르다 → **직접 고친 파일**입니다. 두 변경(내 수정, 템플릿 수정)을 나란히 보여주고 합치는 방법을 묻습니다. 임의로 덮어쓰지 않습니다.
2. 확인받은 파일만 `git checkout base/main -- <파일>` (또는 새 태그) 로 가져옵니다. 실행 권한이 필요한 파일은 `chmod +x`.
3. 훅·스크립트가 바뀌었으면 `bash -n` 으로 문법을 확인합니다.

## 5. 마무리
- `.base-version` 의 버전을 새 버전으로 고칩니다 (가져오지 않기로 한 변경이 있으면 그 목록을 `CHANGELOG` 메모나 최종 보고에 남깁니다).
- `./scripts/each-app.sh check` 를 실행해 결과를 보여줍니다.
- 커밋은 사용자가 요청할 때만 합니다. 메시지 예: `chore: claude-base 0.3.0 반영`.
