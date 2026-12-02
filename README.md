# claude-base

Claude Code 로 새 프로젝트를 시작할 때 복사해서 쓰는 **기반 템플릿**입니다.
주제가 정해지면 이 폴더를 복사하고, 복사본에서 `/bootstrap` 을 실행하면 **선택지에 답하는 것만으로** 환경이 갖춰집니다.
언어는 정해 두지 않습니다. 앱(기능 묶음)마다 맞는 언어를 고르고, 필요할 때 `/add-language` 로 늘립니다.

---

## 1. 새 프로젝트 만들기

```bash
./setup/new-project.sh ../my-new-project   # 복사 (.git, 개인 설정, 원본 자료 제외) + git init + 훅 켜기
code ../my-new-project                     # VS Code 로 열기
# Claude Code 에서:
/bootstrap                                 # 목적 → 언어 조합 → 실행 방식 → 서비스 → 버전 순서로 정하고 파일 만들기
```

GitHub 를 쓴다면 이 저장소를 **Template repository** 로 설정하고 "Use this template" 으로 만들어도 됩니다.
이 경우 `/bootstrap` 이 git 훅을 켜 줍니다.

### /bootstrap 이 묻는 것

| 순서 | 묻는 것 | 답하는 방식 |
|---|---|---|
| 1 | 컴퓨터 점검 | 자동 (`scripts/check-machine.sh`) |
| 2 | 프로젝트 목적과 핵심 기능 | 자유 입력 |
| 3 | 언어 조합 | 미리 정한 조합 중 선택 (또는 직접 구성 → 이유를 ADR 로 기록) |
| 4 | 실행 방식 | **자동 추천** (PHP·C 등은 Docker, 나머지는 mise) → 확인 |
| 5 | 필요한 서비스 | 체크 선택 (MySQL / PostgreSQL / Redis / 없음) |
| 6 | 버전 | Claude 가 그날의 안정 버전을 확인해 제안 → 확정 (`latest` 는 쓰지 않음) |

## 2. 처음 한 번만: 내 컴퓨터 설정

`./scripts/check-machine.sh` 가 빠진 것을 알려 줍니다. 설치는 직접 합니다 (컴퓨터 전체에 영향을 주는 일).

| 도구 | 용도 | 설치 예 (macOS) |
|---|---|---|
| git, gh | 버전 관리, GitHub | `brew install git gh` |
| Claude Code CLI | `claude` 명령 (VS Code 확장만으로는 생기지 않음) | `curl -fsSL https://claude.ai/install.sh \| bash` |
| **mise** | 언어 실행기 버전을 프로젝트별로 고정 (Python, Node, uv, pnpm 등을 대신 받아 줌) | `brew install mise` |
| Docker (선택) | PHP, C 같은 Docker 앱과 DB 서비스 | Docker Desktop 또는 OrbStack |
| jq (선택) | 훅 스크립트의 JSON 읽기 (없으면 python3 로 대신함) | `brew install jq` |
| ffmpeg (선택) | 영상 처리 | `brew install ffmpeg` |

Windows 는 [`docs/setup/windows.md`](docs/setup/windows.md) 를 보세요 (WSL2 권장).

**대화 기록 보관 기간 늘리기** (기본 30일): `setup/user-settings.example.json` 의 내용을
`~/.claude/settings.json` 에 합칩니다. 이 설정은 프로젝트가 아니라 내 컴퓨터 전체에 적용됩니다.
30일이면 충분하면 하지 않아도 됩니다 (`/recall` 이 최근 30일 대화만 찾음).

**추천 플러그인** (사용자 범위로 한 번 설치하면 모든 프로젝트에서 쓰임):
```text
/plugin install superpowers@claude-plugins-official      # 설계→계획→구현→검증 흐름
/plugin install frontend-design@claude-plugins-official  # 화면 작업이 있을 때
```
플러그인은 켜져 있기만 해도 목록이 컨텍스트를 차지하니 **꼭 필요한 것만** 켭니다.

## 3. 환경이 어떻게 나뉘나 (세 층)

| 층 | 무엇 | 누가 | 어디에 기록 |
|---|---|---|---|
| ① 컴퓨터 | git, mise, Docker, Claude Code | 사람이 한 번 설치 | (기록 없음, `check-machine` 으로 점검) |
| ② 프로젝트 | 언어 버전, Dockerfile, compose | Claude 가 쓰고 사람이 확정 | `mise.toml`, `mise.lock`, `Dockerfile`, `compose.yaml` |
| ③ 앱 | `.venv`, `node_modules`, 이미지 | Claude 가 설치·빌드 | Git 에 올리지 않음 (다시 만들 수 있음) |

- **버전은 프로젝트마다 따로 정하고, 정한 뒤에는 그 프로젝트 안에서 고정**합니다. 템플릿에는 언어 버전이 없습니다.
- 올릴 때는 `/upgrade`. 같은 버전이 적힌 여러 파일을 한꺼번에 맞춥니다.

## 4. 무엇이 들어 있나

```text
claude-base/
├── AGENTS.md                 [지시·항상 로드] 공통 안내서(Claude Code, Codex 등). 자리표시({{ }})를 /bootstrap 이 채움. 200줄 이하
├── CLAUDE.md                 [지시·항상 로드] @AGENTS.md 로 위 파일을 불러오고, Claude Code 전용 내용만 적음
├── .env.example              비밀 값의 "이름"만 적은 틀 (실제 값은 .env, Git 에 안 올라감)
├── .claude/
│   ├── settings.json         [강제] .env·비밀키 읽기 금지 + 파일 수정 후 포맷·린트 훅 등록
│   ├── hooks/format.sh       [강제] 수정된 파일의 언어를 보고 포맷 → 린트. 오류는 Claude 에게 되돌려 고치게 함
│   ├── rules/                [지시] general(항상), docs(문서 작업 시), lang/*(그 언어 파일 작업 시)
│   ├── skills/               [확장·부를 때만 로드]
│   │   ├── bootstrap/        /bootstrap      새 프로젝트 초기 설정 (선택형)
│   │   ├── add-language/     /add-language   언어 추가 (어댑터 + 규칙 + 버전)
│   │   ├── new-app/          /new-app        apps/ 에 앱 하나 추가 (mise 앱 또는 Docker 앱)
│   │   ├── add-service/      /add-service    MySQL·PostgreSQL·Redis 추가 (compose + .env.example)
│   │   ├── upgrade/          /upgrade        버전 올리기 (흩어진 같은 버전을 한꺼번에)
│   │   ├── sync-base/        /sync-base      템플릿 새 버전의 변경을 골라서 가져오기
│   │   ├── check-machine/    /check-machine  내 컴퓨터 점검
│   │   ├── study-note/       /study-note     대화에서 배운 내용을 공부 노트로 정리
│   │   ├── ingest/           /ingest         PDF·HWP·엑셀·이미지·음성·영상 → context/
│   │   ├── adr/              /adr            결정 기록 남기기
│   │   ├── doc-screen/       /doc-screen     화면별 흐름 명세(Mermaid), 별도 컨텍스트에서 실행
│   │   └── recall/           /recall         지난 대화 검색
│   └── agents/test-runner.md [확장·별도 컨텍스트] 검사를 돌리고 실패만 요약 (저렴한 모델)
├── .githooks/                [강제] pre-commit(커밋 전 검사, 비밀 파일 차단), commit-msg(메시지 형식)
├── scripts/
│   ├── lib.sh, each-app.sh   공용 함수, apps/* 전체에 check·install 실행 (Docker 앱은 컨테이너 안에서)
│   ├── check-machine.sh      컴퓨터 점검
│   └── lang/                 언어 어댑터: python, typescript, php + _template.sh
├── templates/
│   ├── stacks.md             기술 조합 기준표 (언어별 실행 방식, 미리 정한 조합, 서비스, 버전 정하는 법)
│   └── docker/               Dockerfile(PHP, C), compose 틀, 서비스 틀(MySQL, PostgreSQL, Redis)
├── apps/                     실제 코드. 앱 하나 = 폴더 하나
├── compose.yaml, compose/    (Docker 가 필요해지면 생김) 서비스와 Docker 앱 설정
├── contracts/                앱 사이 API 계약
├── docs/                     architecture, decisions(ADR), screens, generated, setup(windows)
├── inbox/, context/          원본 자료(git 제외), 변환 결과
├── mise.toml, mise.lock      언어 버전 고정과 실제 받은 버전 기록
├── .github/workflows/check.yml  푸시·PR 마다 전체 검사 (마지막 관문)
├── .base-version             이 템플릿의 버전과 원본 주소 (/sync-base 가 사용)
└── setup/                    새 프로젝트 생성 스크립트, 사용자 설정 예시
```

## 5. 여러 언어를 다루는 방식: 언어 어댑터

훅과 전체 검사는 언어를 직접 알지 못하고, `scripts/lang/<언어>.sh` 어댑터만 봅니다.

```text
파일 수정 → format.sh → 확장자로 어댑터 선택 → lang_format → lang_lint (오류면 Claude 에게 반환)
each-app.sh check → apps/* 마다 표식 파일(package.json, pyproject.toml, composer.json …)로 어댑터 선택
                    → 앱 폴더에 Dockerfile 이 있으면 컨테이너 안에서, 없으면 내 컴퓨터에서 실행
```

**새 언어 추가 = 어댑터 1개 + 규칙 파일 1개**이고, 다른 스크립트는 고치지 않습니다.
도구가 설치되지 않은 언어는 조용히 건너뛰므로, 어댑터를 미리 넣어 둬도 손해가 없습니다.
Docker 앱의 검사는 Docker 가 꺼져 있으면 **"건너뜀"으로 표시**되고 통과로 세지 않습니다.

## 6. 검사가 도는 때 (세 겹)

| 언제 | 무엇 | 막는 힘 |
|---|---|---|
| Claude 가 파일을 고칠 때 | 훅이 포맷·린트 | 오류를 Claude 에게 돌려줌 |
| `git commit` 할 때 | `.githooks/pre-commit`: 비밀 파일 차단 + 전체 검사, `commit-msg`: 메시지 형식 | 커밋을 막음 (`--no-verify` 로 건너뛸 수 있음) |
| GitHub 에 올릴 때 | Actions 의 `check.yml` | 건너뛴 것까지 다시 검사 |

## 7. 템플릿을 개선했을 때

복사 방식의 약점은 템플릿을 고쳐도 이미 만든 프로젝트에 자동으로 들어가지 않는다는 것입니다.

- **템플릿 쪽**: 고치면 `CHANGELOG.md` 에 적고 `.base-version` 을 올린 뒤 **`v0.2.0` 같은 태그**를 붙입니다
  (`git tag v0.2.0 && git push --tags`). 태그가 있어야 `/sync-base` 가 버전 사이를 비교할 수 있습니다.
- **프로젝트 쪽**: `/sync-base` 를 실행하면 스킬·규칙·스크립트·훅 같은 **템플릿이 관리하는 파일**만 골라서 가져옵니다.
  `AGENTS.md`, `docs/`, `mise.toml`, `apps/` 처럼 프로젝트가 채운 파일은 건드리지 않습니다.
- 프로젝트가 3개 이상 쌓이면: 공통인 스킬·에이전트·훅을 개인 **플러그인 마켓플레이스**(GitHub 저장소 하나)로 옮기는 것을 권합니다.

## 8. 직접 실행해 보는 명령

```bash
./scripts/check-machine.sh             # 내 컴퓨터 점검
./scripts/each-app.sh install          # 모든 앱 의존성 설치
./scripts/each-app.sh check            # 모든 앱 검사
git config core.hooksPath .githooks    # 커밋 전 검사 켜기 (mise run setup 도 같은 일)
python3 .claude/skills/ingest/scripts/ingest.py inbox/   # 자료 변환
python3 .claude/skills/recall/scripts/recall.py 인증     # 지난 대화 검색
# 훅을 손으로 시험하기
echo '{"tool_input":{"file_path":"apps/api/main.py"}}' | CLAUDE_PROJECT_DIR="$PWD" .claude/hooks/format.sh; echo $?
```
