# {{프로젝트 이름}}

> AI 도구(Claude Code, Codex 등)가 세션마다 읽는 **공통 안내서**입니다. **200줄 이하**로 유지하세요.
> Claude Code 는 `CLAUDE.md` 가 이 파일을 불러와 읽습니다. 규칙은 이 파일 한 곳에만 씁니다.
> 자세한 내용은 아래 "더 볼 곳"의 파일에 두고, 여기에는 매번 알아야 할 것만 적습니다.
> `{{ }}` 자리표시가 남아 있다면 `/bootstrap` 을 먼저 실행하세요.

## 한 줄 목표
{{이 프로젝트가 누구의 어떤 문제를 푸는지 한 줄로}}

## 구성 요소
| 앱 (apps/) | 언어 | 실행 방식 | 역할 | 실행 |
|---|---|---|---|---|
| {{web}} | {{typescript}} | {{mise 또는 Docker}} | {{화면}} | {{`cd apps/web && pnpm dev`}} |

- 앱끼리 주고받는 API 형식은 `contracts/` 가 기준입니다. 코드보다 계약 파일을 먼저 고칩니다.
- 앱마다 `apps/<이름>/CLAUDE.md` 가 있으면 그 폴더 작업 시 추가로 읽힙니다.
- 실행 방식이 Docker 인 앱은 `compose.yaml` 로 실행하고, 서비스 이름은 앱 폴더 이름과 같습니다.

## 환경과 버전
- 언어 실행기 버전은 `mise.toml` 이 기준이고, 실제로 받은 버전은 `mise.lock` 에 기록됩니다. 둘 다 Git 에 올립니다.
- 버전을 임의로 바꾸지 않습니다. 올릴 때는 `/upgrade` (같은 버전을 쓰는 파일을 한꺼번에 맞춥니다).
- `latest` 를 쓰지 않습니다.
- 비밀 값은 `.env` 에만 둡니다 (Git 에 올리지 않음). 필요한 이름은 `.env.example` 에 적습니다.

## 자주 쓰는 명령
- 전체 검사(포맷 확인·린트·타입·테스트): `./scripts/each-app.sh check`
- 의존성 설치: `./scripts/each-app.sh install`
- 내 컴퓨터 점검: `./scripts/check-machine.sh`
- 커밋 전 검사와 메시지 규칙 켜기 (복사한 뒤 한 번): `git config core.hooksPath .githooks`

## 작업 원칙
- 여러 파일을 바꾸는 작업은 계획부터 세우고 확인받은 뒤 진행합니다.
- 작게 나눠 진행하고, 한 단계마다 `./scripts/each-app.sh check` 로 확인합니다.
- "완료"라고 말하기 전에 검사를 실제로 돌리고 결과를 보여줍니다. 건너뜀으로 표시된 검사는 통과로 말하지 않습니다.
- 되돌리기 어려운 결정(언어, DB, 인증 방식, 외부 서비스)은 `docs/decisions/` 에 결정 기록으로 남깁니다.
- 커밋 메시지 첫 줄은 `<종류>: <요약>` (종류: feat, fix, refactor, docs, test, chore, style, perf, build, ci, revert).

## 폴더 지도
- `apps/` 실제 코드 (앱 하나 = 폴더 하나, 언어는 앱마다 다를 수 있음)
- `compose.yaml`, `compose/` Docker 앱과 서비스(DB 등) 설정 (필요할 때 생김)
- `contracts/` 앱 사이 API 계약 (OpenAPI 등)
- `context/` 자료를 변환한 마크다운. 필요한 파일만 불러옵니다.
- `inbox/` 원본 자료 (git 제외, 직접 읽지 말고 변환해서 `context/` 로)
- `docs/decisions/` 결정 기록, `docs/screens/` 화면 흐름 명세, `docs/generated/` 도구가 만든 그림(손대지 않음)
- `scripts/lang/` 언어별 도구 연결 파일, `templates/` 스킬이 쓰는 기준표와 Docker 틀

## 더 볼 곳 (필요할 때만 읽기)
- 전체 구조: `docs/architecture.md`
- 지난 결정: `docs/decisions/`
- 기술 조합 기준표: `templates/stacks.md`
