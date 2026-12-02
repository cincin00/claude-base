# claude-base

Claude Code 로 새 프로젝트를 시작할 때 복사해서 쓰는 **기반 템플릿**입니다.
주제가 정해지면 이 폴더를 복사하고, 복사본에서 `/bootstrap` 을 실행하면 주제에 맞게 채워집니다.
언어는 정해 두지 않습니다. 앱(기능 묶음)마다 맞는 언어를 고르고, 필요할 때 `/add-language` 로 늘립니다.

---

## 1. 새 프로젝트 만들기

```bash
./setup/new-project.sh ../my-new-project   # 복사 (.git, 개인 설정, 원본 자료 제외) + git init
code ../my-new-project                     # VS Code 로 열기
# Claude Code 에서:
/bootstrap                                 # 주제·구성 요소·언어 정하고 CLAUDE.md 채우기
```

GitHub 를 쓴다면 이 저장소를 **Template repository** 로 설정하고 "Use this template" 으로 만들어도 됩니다.

## 2. 처음 한 번만: 내 컴퓨터 설정

| 도구 | 용도 | 설치 예 (macOS) |
|---|---|---|
| Claude Code CLI | `claude` 명령 (VS Code 확장만으로는 생기지 않음) | `curl -fsSL https://claude.ai/install.sh \| bash` |
| jq | 훅 스크립트의 JSON 읽기 (없으면 python3 로 대신함) | `brew install jq` |
| mise (선택) | 언어 런타임 버전 고정 | `brew install mise` |
| uv | Python 실행·패키지, ruff 자동 실행 | `brew install uv` |
| Node.js | TS/JS, HWP 변환(kordoc) | `mise use -g node@22` |
| ffmpeg (선택) | 영상 처리 | `brew install ffmpeg` |

**대화 기록 보관 기간 늘리기** (기본 30일): `setup/user-settings.example.json` 의 내용을
`~/.claude/settings.json` 에 합칩니다. 이 설정은 프로젝트가 아니라 내 컴퓨터 전체에 적용됩니다.

**추천 플러그인** (사용자 범위로 한 번 설치하면 모든 프로젝트에서 쓰임):
```text
/plugin install superpowers@claude-plugins-official      # 설계→계획→구현→검증 흐름
/plugin install frontend-design@claude-plugins-official  # 화면 작업이 있을 때
```
언어별 LSP 플러그인은 `/plugin` 의 Discover 탭에서 그 언어를 쓰기 시작할 때 설치합니다.
플러그인은 켜져 있기만 해도 목록이 컨텍스트를 차지하니 **꼭 필요한 것만** 켭니다.

## 3. 무엇이 들어 있나

```text
claude-base/
├── CLAUDE.md                 [지시·항상 로드] 프로젝트 안내서. 자리표시({{ }})를 /bootstrap 이 채움. 200줄 이하 유지
├── .claude/
│   ├── settings.json         [강제] .env·비밀키 읽기 금지 + 파일 수정 후 포맷·린트 훅 등록
│   ├── hooks/format.sh       [강제] 수정된 파일의 언어를 보고 포맷 → 린트. 오류는 Claude 에게 되돌려 고치게 함
│   ├── rules/
│   │   ├── general.md        [지시·항상 로드] 언어와 무관한 판단 규칙
│   │   ├── docs.md           [지시·docs/, contracts/ 작업 시만] 문서 규칙 (그림은 근거 있는 것만)
│   │   └── lang/*.md         [지시·해당 언어 파일 작업 시만] 언어별 규칙 (typescript, python 기본 포함)
│   ├── skills/               [확장·부를 때만 로드]
│   │   ├── bootstrap/        /bootstrap      새 프로젝트 초기 설정
│   │   ├── add-language/     /add-language   언어 추가 (어댑터 + 규칙 + 도구 버전)
│   │   ├── new-app/          /new-app        apps/ 에 앱 하나 추가
│   │   ├── ingest/           /ingest         PDF·HWP·엑셀·이미지·음성·영상 → context/ (변환 스크립트 포함)
│   │   ├── adr/              /adr            결정 기록 남기기
│   │   ├── doc-screen/       /doc-screen     화면별 흐름 명세(Mermaid) 쓰기 — 별도 컨텍스트에서 실행
│   │   └── recall/           /recall         지난 대화 검색 (검색 스크립트 포함)
│   └── agents/test-runner.md [확장·별도 컨텍스트] 검사를 돌리고 실패만 요약 (저렴한 모델)
├── scripts/
│   ├── lib.sh                스크립트 공용 함수
│   ├── each-app.sh           apps/* 전체에 check 또는 install 실행
│   └── lang/                 언어 어댑터: 언어별 포맷·린트·검사 도구 연결 (_template.sh 로 새 언어 추가)
├── apps/                     실제 코드. 앱 하나 = 폴더 하나, 언어는 앱마다 다를 수 있음
├── contracts/                앱 사이 API 계약 (여러 언어가 섞일 때의 기준)
├── docs/
│   ├── architecture.md       전체 구조
│   ├── decisions/            ADR (0000 은 형식, 0001 은 이 템플릿 사용 기록)
│   ├── screens/              화면별 흐름 명세 (_template.md 형식)
│   └── generated/            도구가 만든 그림 (손대지 않음)
├── inbox/                    원본 자료 (git 제외)
├── context/                  /ingest 결과 마크다운
├── mise.toml                 런타임 버전 + install/check 작업
├── .github/workflows/check.yml  푸시·PR 마다 전체 검사 (마지막 관문)
├── .base-version             이 템플릿의 버전 (복사본이 어느 버전에서 왔는지 추적)
└── setup/                    새 프로젝트 생성 스크립트, 사용자 설정 예시
```

## 4. 여러 언어를 다루는 방식: 언어 어댑터

훅과 전체 검사는 언어를 직접 알지 못하고, `scripts/lang/<언어>.sh` 어댑터만 봅니다.

```text
파일 수정 → format.sh → 확장자로 어댑터 선택 → lang_format → lang_lint (오류면 Claude 에게 반환)
each-app.sh check → apps/* 마다 표식 파일(package.json, pyproject.toml …)로 어댑터 선택 → lang_check
```

그래서 **새 언어 추가 = 어댑터 1개 + 규칙 파일 1개**이고, 다른 스크립트는 고치지 않습니다.
`/add-language go` 처럼 부르면 Claude 가 `_template.sh` 를 기준으로 만들어 줍니다.
도구가 설치되지 않은 언어는 조용히 건너뛰므로, 어댑터를 미리 넣어 둬도 손해가 없습니다.

## 5. 템플릿을 개선했을 때 (복사본으로 옮기기)

복사 방식의 약점은 **템플릿을 고쳐도 이미 만든 프로젝트에는 자동으로 들어가지 않는다는 것**입니다.

- 지금(0.x): 템플릿을 고치면 `CHANGELOG.md` 에 적고 `.base-version` 을 올립니다.
  복사본에서는 `.base-version` 을 비교해 필요한 변경만 가져옵니다
  (Claude 에게 "claude-base CHANGELOG 0.1.0 이후 변경을 이 프로젝트에 반영해줘" 라고 요청).
- 프로젝트가 3개 이상 쌓이면: 모든 프로젝트에 공통인 **스킬·에이전트·훅**(ingest, recall, adr, test-runner)을
  개인 **플러그인 마켓플레이스**(GitHub 저장소 하나)로 옮기는 것을 권합니다.
  그러면 `/plugin marketplace update` 한 번으로 모든 프로젝트가 같은 최신 버전을 씁니다.
  프로젝트마다 달라지는 것(CLAUDE.md, rules, apps 구조)만 템플릿에 남깁니다.

## 6. 직접 실행해 보는 명령

```bash
./scripts/each-app.sh install          # 모든 앱 의존성 설치
./scripts/each-app.sh check            # 모든 앱 검사
python3 .claude/skills/ingest/scripts/ingest.py inbox/   # 자료 변환
python3 .claude/skills/recall/scripts/recall.py 인증     # 지난 대화 검색
# 훅을 손으로 시험하기
echo '{"tool_input":{"file_path":"apps/api/main.py"}}' | CLAUDE_PROJECT_DIR="$PWD" .claude/hooks/format.sh; echo $?
```
