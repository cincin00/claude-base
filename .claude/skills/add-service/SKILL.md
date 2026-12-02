---
name: add-service
description: 프로젝트에 MySQL, PostgreSQL, Redis 같은 서비스를 Docker compose 로 추가한다. compose 파일, .env.example 항목, 접속 정보를 한 번에 맞춘다. 개발 중에 DB나 캐시가 필요해졌을 때 쓴다.
disable-model-invocation: true
argument-hint: "<mysql | postgres | redis ...>"
---

# /add-service $ARGUMENTS

기준표는 `templates/stacks.md` 4번, 틀은 `templates/docker/services/` 입니다.

## 1. 확인
- 인자가 없으면 서비스를 **체크 선택**으로 묻습니다 (MySQL / PostgreSQL / Redis / 직접 입력).
- 이미 `compose/<서비스>.yaml` 이 있으면 "이미 추가됨" 이라고 알리고 멈춥니다.
- `./scripts/check-machine.sh` 의 docker 줄을 확인합니다. 없으면 설치 안내만 하고, 파일 만들기는 이어서 해도 되는지 묻습니다.
- 틀이 없는 서비스(MongoDB 등)는 공식 이미지로 같은 모양(헬스체크, 127.0.0.1 포트, 이름 있는 볼륨, 비밀 값은 `${VAR:?메시지}`)의 파일을 만들고 사용자에게 확인받습니다.

## 2. 버전 확정
공식 이미지 페이지에서 지원 중인 안정 버전을 확인해 표로 보여주고 확정받습니다 (`latest` 금지, `templates/stacks.md` 5번).

## 3. 파일 만들기
1. 프로젝트 루트에 `compose.yaml` 이 없으면 `templates/docker/compose.yaml` 로 만듭니다.
2. `templates/docker/services/<서비스>.yaml` 을 `compose/<서비스>.yaml` 로 복사하고 `{{VERSION}}` 을 채웁니다.
3. `compose.yaml` 의 `include:` 에 아래 두 줄을 추가합니다.
   ```yaml
     - path: compose/<서비스>.yaml
       project_directory: .
   ```
4. `templates/docker/services/<서비스>.env` 의 내용을 `.env.example` 끝에 추가합니다 (값이 필요한 항목은 **빈 값**으로).
5. 이 서비스를 쓰는 앱의 `apps/<앱>/CLAUDE.md` 에 접속 주소를 적습니다:
   컨테이너 안에서는 서비스 이름(예: `mysql:3306`), 내 컴퓨터에서는 `127.0.0.1:<.env 의 *_PORT>`.
6. 앱 코드에 접속 설정이 필요하면 환경변수에서 읽게 합니다 (값을 코드에 쓰지 않음).

## 4. 확인
- `.env` 를 읽거나 만들지 않습니다. 사용자에게 `cp .env.example .env` 후 비밀번호 등 빈 값을 채워 달라고 안내합니다.
- `docker compose config -q` 로 파일 문법을 확인합니다 (`.env` 값이 없으면 "적어 주세요" 오류가 나는 것이 정상이고, 그 사실을 설명).
- 실제로 띄우는 `docker compose up -d <서비스>` 는 **묻고 나서** 실행합니다 (`.env` 를 채운 뒤).
- 데이터베이스 변경 이력(마이그레이션) 도구는 앱 언어에 맞는 것을 쓰기로 하고, 정했다면 `/adr` 로 기록합니다.

## 5. 정리
바꾼 파일 목록을 보여주고, 데이터가 이름 있는 볼륨에 저장된다는 점(`docker compose down` 은 데이터를 지우지 않고 `-v` 를 붙이면 지움)을 한 줄로 알려줍니다.
