---
name: upgrade
description: 프로젝트가 쓰는 언어·도구·이미지의 버전을 사용자가 정한 새 버전으로 올린다. mise.toml, mise.lock, .python-version, package.json, Dockerfile, CI 에 흩어진 같은 버전을 한꺼번에 맞추고 검사까지 돌린다. 버전을 올려 달라고 할 때만 쓴다.
disable-model-invocation: true
argument-hint: "<도구> <새 버전, 예: node 24>"
---

# /upgrade $ARGUMENTS

**버전은 사용자가 정할 때만 바뀝니다.** 이 스킬은 올려 달라는 요청을 안전하게 처리하는 절차입니다.
기준표와 버전 확인 방법은 `templates/stacks.md` 5번입니다.

## 1. 대상 파악
- 인자가 없거나 새 버전이 없으면 `mise.toml` 의 현재 버전을 표로 보여주고, 올릴 도구와 목표를 묻습니다.
  (목표 후보는 `mise ls-remote <도구>` 또는 공식 이미지 태그로 확인하고, 지원이 끝난 버전은 추천하지 않습니다.)
- 새 버전이 **주 버전 점프**(예: 22 → 24)면 라이브러리와 코드가 깨질 수 있다고 알립니다.
  릴리스 노트의 호환성 변경 요약을 찾아 3줄 이내로 보여줍니다.

## 2. 바꿀 곳 찾기 (바꾸기 전에 목록을 보여주고 확인받기)
이 도구의 현재 버전이 적힌 곳을 모두 찾습니다.

| 도구 | 확인할 곳 |
|---|---|
| 모든 mise 도구 | `mise.toml`, `apps/*/mise.toml`, `mise.lock` |
| Python | `apps/*/.python-version`, `apps/*/pyproject.toml` 의 `requires-python` |
| Node / pnpm | `apps/*/package.json` 의 `engines`, `packageManager`, `.node-version`, `.nvmrc` |
| Docker 이미지 (PHP, gcc, DB 등) | `apps/*/Dockerfile` 의 `FROM`, `compose/*.yaml` 의 `image:` |
| CI | `.github/workflows/*.yml` 안의 버전 직접 지정 |
| 문서 | `AGENTS.md`, `README.md`, `docs/` 에서 버전 숫자가 적힌 줄 |

`grep -rn` 으로 찾고, 찾은 줄을 "파일: 줄 → 바뀔 값" 표로 보여줍니다.

## 3. 바꾸고 맞추기
1. 위 표의 파일을 고칩니다.
2. mise 도구: `mise install` → `mise lock` (실제 받은 버전이 `mise.lock` 에 기록됨).
   `mise` 명령이 다르게 동작하면 `mise lock --help` 로 확인합니다.
3. 라이브러리 다시 맞추기: Python `uv sync` (필요하면 `uv lock --upgrade`는 **묻고 나서**), Node `pnpm install`, PHP `composer update --lock` 은 묻고 나서.
4. Docker: `docker compose build <앱>` (Dockerfile 이 바뀐 앱만).

## 4. 검사
`./scripts/each-app.sh install` 후 `./scripts/each-app.sh check` 를 실행하고 결과를 그대로 보여줍니다.

- **통과**: 바뀐 파일 목록과 함께 알립니다. 결정 기록이 필요한 변화(주 버전 점프)면 `/adr` 를 권합니다.
- **실패**: 실패 내용을 요약하고, 아래 중 고르게 합니다. 사용자 허락 없이 되돌리거나 계속 고치지 않습니다.
  1. 실패를 같이 고친다 (원인별로 하나씩)
  2. 이 업그레이드를 취소한다 (`git restore` 로 3단계에서 바꾼 파일만 되돌리는 명령을 보여주고, 허락받고 실행)
  3. 보류하고 지금 상태로 둔다

## 5. 마무리
- 커밋은 사용자가 요청할 때만 합니다. 메시지 예: `chore: node 22 → 24 업그레이드`.
