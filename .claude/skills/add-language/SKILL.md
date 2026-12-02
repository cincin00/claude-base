---
name: add-language
description: 프로젝트에 새 프로그래밍 언어를 추가한다. 언어 어댑터(scripts/lang), 경로별 규칙(.claude/rules/lang), 도구 버전(mise.toml), 문서를 한 번에 맞춘다. 새 언어로 앱을 만들기 전에 쓴다.
disable-model-invocation: true
argument-hint: "<언어 이름, 예: go>"
---

# /add-language $ARGUMENTS

새 언어를 쓸 수 있게 프로젝트를 설정합니다. 언어 하나 = **어댑터 1개 + 규칙 파일 1개**가 기본입니다.

## 1. 이미 있는지 확인
- `scripts/lang/<언어>.sh` 가 있으면 "이미 추가됨"으로 알리고, 규칙 파일만 빠졌는지 확인합니다.

## 2. 도구 고르기 (사용자 확인 받기)
그 언어의 **표준이거나 가장 널리 쓰이는** 도구를 고릅니다. 표로 보여주고 확인받습니다.

| 역할 | 도구 | 설치 방법 |
|---|---|---|
| 포매터 | | |
| 린터 | | |
| 테스트 | | |
| 버전 관리 | mise 의 런타임 이름 | |
| 의존 관계 그림(선택) | | |

예) Go: gofmt / golangci-lint / go test · Rust: rustfmt / clippy / cargo test · Java: google-java-format 또는 Spotless / Checkstyle / Gradle test

## 3. 어댑터 만들기
- `scripts/lang/_template.sh` 를 복사해 `scripts/lang/<언어>.sh` 로 만듭니다.
- `LANG_NAME`, `LANG_EXTS`(확장자), `LANG_MARKERS`(앱 폴더 표식 파일)와 함수 4개를 채웁니다.
- 지켜야 할 것:
  - 도구가 없으면 아무것도 하지 않고 0 을 반환 (`have <도구> || return 0`)
  - `lang_lint` 는 오류가 있을 때만 0 이 아닌 값 + 오류 내용 출력 (`head -n 60` 으로 줄이기)
  - macOS 기본 bash 3.2 에서도 돌게 작성 (연관 배열, `${var,,}` 등 bash 4 문법 금지)
- `chmod +x` 를 합니다.

## 4. 규칙 파일 만들기
- `.claude/rules/lang/<언어>.md`, 맨 위에 `paths:` 로 확장자 지정 (그 파일을 다룰 때만 로드됨).
- **도구가 잡지 못하는 것만** 5~10줄로 적습니다. 포맷 규칙은 쓰지 않습니다.

## 5. 나머지 맞추기
- `mise.toml` 의 `[tools]` 에 런타임을 추가합니다 (버전은 현재 안정 버전, 사용자 확인).
- `docs/generated/README.md` 표에 의존 관계 그림 도구를 추가합니다 (있다면).
- `.gitignore` 에 그 언어의 산출물 폴더를 추가합니다 (예: `target/`, `bin/`).

## 6. 확인
1. 작업 폴더(scratchpad)에 일부러 포맷이 틀린 예제 파일을 만들고 훅을 직접 실행합니다.
   `echo '{"tool_input":{"file_path":"<예제 파일 절대경로>"}}' | CLAUDE_PROJECT_DIR="$PWD" .claude/hooks/format.sh; echo $?`
   - 포맷이 고쳐지고, 린트 오류가 있으면 종료 코드 2 가 나와야 합니다.
2. 도구가 설치되지 않은 상태면, 설치 명령을 사용자에게 알려줍니다 (직접 설치하지 않음).
3. 바꾼 파일 목록을 보여줍니다.
