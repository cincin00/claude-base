# Windows 에서 쓰기

> 이 템플릿의 스크립트(`scripts/`, `.githooks/`, `.claude/hooks/`)는 **bash** 로 쓰여 있습니다.
> Windows 에서는 아래 두 방법 중 하나로 bash 환경을 쓰면 그대로 동작합니다.
> **저는 Windows 에서 직접 돌려 보지 못했습니다.** 처음 쓸 때 막히는 곳이 있으면 알려 주세요.

## 방법 비교

| | A. WSL2 (추천) | B. Git Bash |
|---|---|---|
| 정체 | Windows 안에 리눅스를 설치 | Git 설치 때 같이 오는 bash |
| 스크립트 호환 | 리눅스와 같음 | 대부분 되지만 경로·도구 차이로 막히는 일이 있음 |
| Docker | Docker Desktop 의 WSL2 연동으로 같이 씀 | Docker Desktop 사용 가능 |
| mise 와 도구 설치 | 리눅스 방식 그대로 | Windows 용 설치가 따로 필요 |
| 추천 상황 | 개발을 꾸준히 할 때 | 잠깐 확인만 할 때 |

## A. WSL2 로 시작하기

1. PowerShell(관리자)에서 `wsl --install` → 재부팅 → 우분투 사용자 이름과 비밀번호 만들기.
2. **프로젝트는 WSL 안의 폴더**(예: `~/workspace`)에 둡니다. `C:\` 아래(`/mnt/c/...`)에 두면 느리고 파일 변경 감지가 불안정합니다.
3. WSL 터미널에서 도구를 설치합니다 (`./scripts/check-machine.sh` 가 빠진 것을 알려 줍니다).
   - git: `sudo apt install git`
   - mise: `curl https://mise.run | sh` 후 안내에 따라 셸에 연결
   - Claude Code: `curl -fsSL https://claude.ai/install.sh | bash`
4. VS Code 에서는 **WSL 확장**을 설치하고, WSL 터미널에서 프로젝트 폴더에서 `code .` 로 엽니다.
5. Docker 가 필요하면 Docker Desktop 을 설치하고 설정에서 WSL2 연동을 켭니다.
6. 처음 한 번: `git config core.hooksPath .githooks`

## B. Git Bash 로 쓰기
- Git for Windows 를 설치하면 Git Bash 가 같이 깔립니다. 이 안에서 `./scripts/each-app.sh check` 를 실행합니다.
- 줄바꿈: 이 템플릿은 `.gitattributes` 로 스크립트를 LF 로 고정해 두었습니다. 그래도 `^M` 오류가 나면
  `git config core.autocrlf false` 후 다시 받으세요.
- `rsync` 가 없으면 `setup/new-project.sh` 가 `cp` 로 대신합니다.
- 심볼릭 링크는 관리자 권한이 필요하므로 이 템플릿은 쓰지 않습니다 (`CLAUDE.md` 가 `AGENTS.md` 를 `@` 로 불러옴).

## 알려진 한계
- 저장할 때 도는 훅은 bash 가 있어야 합니다. PowerShell 만으로는 동작하지 않습니다.
- Docker 앱의 파일 변경은 `C:\` 아래 폴더에서 느릴 수 있습니다 (A 방법을 권하는 이유).
