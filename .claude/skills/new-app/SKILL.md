---
name: new-app
description: apps/ 아래에 새 앱(구성 요소) 하나를 만든다. 언어별 초기 구조, 버전 고정, 앱 전용 CLAUDE.md, AGENTS.md 구성 요소 표, Docker 앱이면 Dockerfile과 compose 서비스, 필요하면 contracts 계약 파일까지 맞춘다.
disable-model-invocation: true
argument-hint: "<앱 이름> <언어>"
---

# /new-app $ARGUMENTS

## 1. 준비 확인
- 그 언어의 어댑터 `scripts/lang/<언어>.sh` 가 없으면 먼저 `/add-language` 절차를 진행합니다.
- 앱 이름은 소문자와 하이픈만 씁니다 (예: `web`, `api`, `worker`, `admin-web`). **Docker 앱은 이 이름이 compose 서비스 이름이 됩니다.**
- 실행 방식(mise 또는 Docker)과 확정된 버전을 `mise.toml`, `docs/decisions/` 에서 확인합니다. 없으면 먼저 정합니다 (`templates/stacks.md` 기준).

## 2A. mise 앱 — 초기 구조 만들기
- 그 언어의 **공식 생성 도구**를 우선 씁니다. 실행 전에 명령을 보여주고 확인받습니다.
  예) TS 화면: `pnpm create vite apps/<이름> --template react-ts`
      Python API: `uv init --app apps/<이름>` 후 `uv add fastapi uvicorn`
      Go: `go mod init <모듈>` (apps/<이름> 안에서)
- 포매터·린터를 앱의 개발 의존성으로 설치합니다 (예: `pnpm add -D @biomejs/biome`, `uv add --dev ruff pytest`).
- **버전을 같은 값으로 맞춥니다** (기준은 `mise.toml`):
  - Python: `cd apps/<이름> && uv python pin <mise.toml 의 python 버전>`
  - TypeScript: `package.json` 에 `"engines": {"node": ">=<주 버전>"}` 와 `"packageManager": "pnpm@<설치된 버전>"`
- 테스트 하나를 일단 통과하게 만들어 둡니다 (빈 테스트라도).

## 2B. Docker 앱 — 이미지 틀 만들기
1. 앱 폴더 `apps/<이름>/` 을 만들고, `templates/docker/<언어>/Dockerfile` 을 복사해 `{{ }}` 를 채웁니다.
   - PHP: 버전(`stacks.md` 5번으로 확인), 확장 모듈은 **체크 선택** (`stacks.md` 의 PHP 확장 표 + 직접 입력)
   - C/C++: gcc 버전, 필요한 시스템 라이브러리
   - 틀이 없는 언어는 공식 이미지(`FROM <언어>:<버전>`)로 같은 모양의 Dockerfile 을 직접 만들고 사용자에게 확인받습니다.
2. `templates/docker/dockerignore` 를 `apps/<이름>/.dockerignore` 로 복사합니다.
3. 프로젝트 루트에 `compose.yaml` 이 없으면 `templates/docker/compose.yaml` 로 만듭니다.
4. `templates/docker/app.compose.yaml` 을 `compose/<이름>.yaml` 로 복사해 `{{APP}}`, `{{PORT}}`, `{{COMMAND}}` 를 채우고,
   `compose.yaml` 의 `include:` 에 아래 두 줄을 추가합니다 (포트가 기본값이면 사용자에게 한 번 확인).
   ```yaml
     - path: compose/<이름>.yaml
       project_directory: .
   ```
5. **만들어 보기** (Docker 가 켜져 있을 때): `docker compose build <이름>` 후
   확인 명령을 컨테이너에서 실행합니다. PHP 는 `docker compose run --rm --no-deps <이름> php -m` 에 고른 확장이 모두 있는지 봅니다.
   - Docker 가 꺼져 있으면 "만들어 보기는 건너뜀" 이라고 분명히 말하고, 켠 뒤 다시 할 명령을 알려줍니다.
6. 언어의 패키지 파일을 만듭니다 (PHP: `docker compose run --rm --no-deps <이름> composer init`).
7. 사용자에게 알려줄 것: **코드를 고쳐도 다시 빌드하지 않아도 됩니다** (폴더가 연결되어 있음).
   Dockerfile 을 바꿨을 때만 `docker compose build <이름>`.

## 3. 앱 전용 CLAUDE.md (30줄 이하)
`apps/<이름>/CLAUDE.md` 를 만듭니다. 이 파일은 Claude 가 이 폴더에서 작업할 때만 추가로 읽힙니다.
담을 것:
- 이 앱의 책임과 "하지 않는 일"
- 실행·테스트 명령 (Docker 앱은 `docker compose run --rm <이름> ...` 형태)
- 폴더 구조 요약 (5줄 이내)
- 다른 앱과의 관계와 계약 파일 위치, 쓰는 서비스(DB 등)의 접속 주소

## 4. 연결
- 루트 `AGENTS.md` 의 구성 요소 표에 한 줄 추가합니다 (실행 방식 열 포함).
- `docs/architecture.md` 그림에 노드를 추가합니다.
- 다른 앱과 통신하면 `contracts/<이름>.yaml` 을 만들거나 기존 계약을 고칩니다.

## 5. 확인
`./scripts/each-app.sh check` 를 실행해 새 앱이 인식되고 통과하는지 보여줍니다. 건너뜀(△)이면 통과로 말하지 않습니다.
