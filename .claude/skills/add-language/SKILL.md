---
name: add-language
description: 프로젝트에 새 프로그래밍 언어를 추가한다. 실행 방식(mise 또는 Docker) 선택, 버전 확정, 언어 어댑터(scripts/lang), 경로별 규칙(.claude/rules/lang), mise.toml, 문서를 한 번에 맞춘다. 새 언어로 앱을 만들기 전에 쓴다.
disable-model-invocation: true
argument-hint: "<언어 이름, 예: go>"
---

# /add-language $ARGUMENTS

새 언어를 쓸 수 있게 프로젝트를 설정합니다. 언어 하나 = **어댑터 1개 + 규칙 파일 1개 + (mise 언어면) 버전 한 줄**입니다.
앱 폴더와 Dockerfile 은 `/new-app` 이 만듭니다. 기준표는 `templates/stacks.md` 입니다.

## 1. 이미 있는지 확인
- `scripts/lang/<언어>.sh` 가 있으면 "이미 추가됨"으로 알리고, 규칙 파일과 `mise.toml` 줄이 빠졌는지만 확인합니다.

## 2. 실행 방식 정하기 (확인받기)
- `stacks.md` 2번에 있는 언어면 그 열의 실행 방식을 추천합니다.
- 없는 언어면 "컴퓨터의 시스템 라이브러리나 확장 모듈에 기대는가?" 를 사용자에게 묻고 정합니다.
  `stacks.md` 2번 표에 한 줄을 추가하고, 목록에 없는 조합이므로 `/adr` 로 이유를 남깁니다.

## 3. 도구 고르기 (표로 보여주고 확인받기)
그 언어의 **표준이거나 가장 널리 쓰이는** 도구를 고릅니다.

| 역할 | 도구 | 설치 방법 |
|---|---|---|
| 포매터 | | |
| 린터 | | |
| 테스트 | | |
| 버전 관리 | mise 의 런타임 이름 (Docker 앱이면 공식 이미지 이름) | |
| 의존 관계 그림(선택) | | |

예) Go: gofmt / golangci-lint / go test · Rust: rustfmt / clippy / cargo test

## 4. 버전 확정 (확인받기)
`stacks.md` 5번 방법으로 오늘의 안정 버전을 확인해 표로 보여주고 사용자가 확정합니다. `latest` 는 쓰지 않습니다.
- **mise 언어**: `mise.toml` 의 `[tools]` 에 숫자로 적고 `mise install` → `mise lock`.
- **Docker 언어**: 이 단계에서는 버전만 정해 두고, 실제로 `Dockerfile` 에 적는 것은 `/new-app` 입니다.

## 5. 어댑터 만들기
- `scripts/lang/_template.sh` 를 복사해 `scripts/lang/<언어>.sh` 로 만듭니다.
- `LANG_NAME`, `LANG_EXTS`(확장자), `LANG_MARKERS`(앱 폴더 표식 파일)와 함수 4개를 채웁니다.
- **Docker 언어**면 `LANG_DOCKER_INSTALL`, `LANG_DOCKER_CHECK` 도 채웁니다 (`scripts/lang/php.sh` 참고).
  이 값은 컨테이너 안에서 실행되고, 저장할 때 도는 훅은 컴퓨터에 도구가 없으면 아무것도 하지 않아도 됩니다.
- 지켜야 할 것:
  - 도구가 없으면 아무것도 하지 않고 0 을 반환 (`have <도구> || return 0`)
  - `lang_lint` 는 오류가 있을 때만 0 이 아닌 값 + 오류 내용 출력 (`head -n 60` 으로 줄이기)
  - 전역에 설치된 도구보다 **프로젝트 안의 도구**(`.venv`, `node_modules`)를 먼저 씁니다
  - macOS 기본 bash 3.2 에서도 돌게 작성 (연관 배열, `${var,,}`, `mapfile` 등 bash 4 문법 금지)
- `chmod +x` 를 합니다.

## 6. 규칙 파일 만들기
- `.claude/rules/lang/<언어>.md`, 맨 위에 `paths:` 로 확장자 지정 (그 파일을 다룰 때만 로드됨).
- **도구가 잡지 못하는 것만** 5~10줄로 적습니다. 포맷 규칙은 쓰지 않습니다.

## 7. 나머지 맞추기
- `docs/generated/README.md` 표에 의존 관계 그림 도구를 추가합니다 (있다면).
- `.gitignore` 에 그 언어의 산출물 폴더를 추가합니다 (예: `target/`, `bin/`). `mise.lock` 은 올립니다.

## 8. 확인
1. 작업 폴더(scratchpad)에 일부러 포맷이 틀린 예제 파일을 만들고 훅을 직접 실행합니다.
   `echo '{"tool_input":{"file_path":"<예제 파일 절대경로>"}}' | CLAUDE_PROJECT_DIR="$PWD" .claude/hooks/format.sh; echo $?`
   - 포맷이 고쳐지고, 린트 오류가 있으면 종료 코드 2 가 나와야 합니다. (Docker 언어는 훅이 아무것도 안 해도 정상)
2. 도구가 설치되지 않은 상태면, 설치 명령을 사용자에게 알려줍니다 (직접 설치하지 않음).
3. 바꾼 파일 목록을 보여줍니다.
