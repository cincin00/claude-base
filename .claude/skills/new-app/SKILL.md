---
name: new-app
description: apps/ 아래에 새 앱(구성 요소) 하나를 만든다. 언어별 초기 구조, 앱 전용 CLAUDE.md, 루트 CLAUDE.md 구성 요소 표, 필요하면 contracts 계약 파일까지 맞춘다.
disable-model-invocation: true
argument-hint: "<앱 이름> <언어>"
---

# /new-app $ARGUMENTS

## 1. 준비 확인
- 그 언어의 어댑터 `scripts/lang/<언어>.sh` 가 없으면 먼저 `/add-language` 절차를 진행합니다.
- 앱 이름은 소문자와 하이픈만 씁니다 (예: `web`, `api`, `worker`, `admin-web`).

## 2. 초기 구조 만들기
- 그 언어의 **공식 생성 도구**를 우선 씁니다. 실행 전에 명령을 보여주고 확인받습니다.
  예) TS 화면: `npm create vite@latest apps/<이름> -- --template react-ts`
      Python API: `uv init --app apps/<이름>` 후 `uv add fastapi uvicorn`
      Go: `go mod init <모듈>` (apps/<이름> 안에서)
- 포매터·린터를 앱의 개발 의존성으로 설치합니다 (예: `npm i -D @biomejs/biome`, `uv add --dev ruff pytest`).
- 테스트 하나를 일단 통과하게 만들어 둡니다 (빈 테스트라도).

## 3. 앱 전용 CLAUDE.md (30줄 이하)
`apps/<이름>/CLAUDE.md` 를 만듭니다. 이 파일은 Claude 가 이 폴더에서 작업할 때만 추가로 읽힙니다.
담을 것:
- 이 앱의 책임과 "하지 않는 일"
- 실행·테스트 명령
- 폴더 구조 요약 (5줄 이내)
- 다른 앱과의 관계와 계약 파일 위치

## 4. 연결
- 루트 `CLAUDE.md` 의 구성 요소 표에 한 줄 추가합니다.
- `docs/architecture.md` 그림에 노드를 추가합니다.
- 다른 앱과 통신하면 `contracts/<이름>.yaml` 을 만들거나 기존 계약을 고칩니다.

## 5. 확인
`./scripts/each-app.sh check` 를 실행해 새 앱이 인식되고 통과하는지 보여줍니다.
