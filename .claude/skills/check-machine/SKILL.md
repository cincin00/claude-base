---
name: check-machine
description: 내 컴퓨터가 이 템플릿을 쓸 준비가 됐는지 점검한다 (git, gh, Claude Code, mise, Docker, jq, git 훅). 빠진 것은 설치 방법만 안내한다. 새 컴퓨터에서 시작할 때나 환경 문제가 의심될 때 쓴다.
allowed-tools: Bash(./scripts/check-machine.sh)
---

# /check-machine

1. `./scripts/check-machine.sh` 를 실행하고 결과를 그대로 표로 보여줍니다.
2. `✗` 인 필수 항목은 **설치 명령만 안내**하고 직접 설치하지 않습니다 (컴퓨터 전체에 영향을 주는 일은 사람이 합니다).
3. Windows 면 `docs/setup/windows.md` 를 안내합니다.
4. 사용자가 해결한 뒤 다시 실행해 달라고 하면 처음부터 다시 점검합니다.
