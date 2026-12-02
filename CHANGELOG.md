# claude-base 변경 기록

복사본 프로젝트는 `.base-version` 과 이 파일을 비교해 필요한 변경만 가져갑니다 (`/sync-base`).
릴리스마다 `v0.2.0` 같은 git 태그를 붙입니다.

## 0.2.0 — 2026-12-02
### 새로 생김
- **선택형 환경 설정**: `/bootstrap` 이 목적 → 언어 조합 → 실행 방식(mise/Docker) → 서비스 → 버전 순서로 묻고 파일을 만듦.
  기준표는 `templates/stacks.md` (미리 정한 조합, 언어별 실행 방식, 버전 정하는 법). `latest` 는 쓰지 않음
- **Docker 앱 지원**: PHP, C 틀(`templates/docker/`), `compose.yaml` + `compose/` 구조, `each-app.sh` 가 Docker 앱은 컨테이너 안에서 검사.
  Docker 가 꺼져 있으면 "건너뜀"으로 표시 (통과로 세지 않음). PHP 어댑터 추가
- **버전 고정**: `mise.toml` 이 기준, `mise.lock` 에 실제 받은 버전 기록 (`lockfile = true`)
- 스킬: `/upgrade`, `/sync-base`, `/add-service`(MySQL·PostgreSQL·Redis), `/check-machine`, `/study-note`
- `scripts/check-machine.sh` (컴퓨터 점검), `.env.example`
- **AGENTS.md**: 공통 안내서를 `AGENTS.md` 로 옮기고, `CLAUDE.md` 는 `@AGENTS.md` 로 불러온 뒤 Claude 전용 내용만 적음
- **git 훅** (`.githooks/`): 커밋 전 검사 + 비밀 파일 차단, 커밋 메시지 형식 검사
- `docs/setup/windows.md` (WSL2 권장)

### 고침 (0.1.1 분량)
- Python: `requirements.txt` 는 전역이 아니라 앱의 `.venv` 에 설치
- Python: Ruff 를 `.venv` → uvx → 전역 순서로 찾음
- GitHub Actions: `checkout@v7`, `mise-action@v5` (Node 20 경고 해소)

### 바뀜 (복사본에 반영할 때 주의)
- 프로젝트 안내서의 본문이 `CLAUDE.md` 에서 `AGENTS.md` 로 이동. 이미 `/bootstrap` 을 마친 프로젝트는 `CLAUDE.md` 를 그대로 두는 편이 안전함
- `.base-version` 이 두 줄(버전, source)로 바뀜
- `scripts/each-app.sh` 의 마지막 출력 문구 변경, 종료 코드 규칙에 "건너뜀(101)" 추가

## 0.1.0 — 2026-12-02
- 첫 버전
- CLAUDE.md 템플릿, 공통·문서·TS·Python 규칙
- 언어 어댑터 구조(scripts/lang), 포맷·린트 훅, each-app.sh(check/install)
- 스킬: bootstrap, add-language, new-app, ingest, adr, doc-screen, recall
- 서브에이전트: test-runner
- docs 뼈대(architecture, decisions, screens, generated), contracts, CI
