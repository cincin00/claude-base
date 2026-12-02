# 기술 조합 목록 (/bootstrap, /add-language, /new-app, /add-service 가 읽는 기준표)

> 이 파일은 **추천 기준**입니다. 버전 숫자는 일부러 적지 않습니다 (적어 두면 금방 낡습니다).
> 버전은 그때그때 확인해서 사용자와 정하고, `mise.toml` / `Dockerfile` 에 숫자로 적습니다.
> 목록에 없는 조합도 쓸 수 있습니다. 그때는 이유를 ADR 로 남깁니다 (`/adr`).

## 1. 실행 방식을 고르는 기준

| 질문 | 예 → | 아니오 → |
|---|---|---|
| 그 언어가 컴퓨터의 **시스템 라이브러리나 확장 모듈**에 기대나? | **Docker** | **mise** |

- mise: 언어 실행기 버전을 프로젝트 폴더에서 고정. 라이브러리는 `.venv`, `node_modules` 같은 앱 폴더 안에 설치.
- Docker: 운영체제 + 실행기 + 확장 + 시스템 라이브러리를 이미지로 묶어 고정.
- 한 프로젝트 안에서 섞어도 됩니다 (예: PHP 앱만 Docker, TypeScript 앱은 mise).
- DB, Redis 같은 서비스는 앱이 mise 든 Docker 든 **compose 로 띄웁니다** (`/add-service`).

## 2. 언어별 기준

| 언어 | 실행 방식 | mise 도구 이름 | 패키지 매니저 | 앱 만들기 (예) | 버전을 적는 곳 |
|---|---|---|---|---|---|
| Python | mise | `python`, `uv` | uv | `uv init --app apps/<이름>` | `mise.toml`, `.python-version`(uv python pin) |
| TypeScript | mise | `node`, `pnpm` | pnpm | `pnpm create vite apps/<이름> --template react-ts` | `mise.toml`, `package.json` 의 `engines`·`packageManager` |
| Go | mise | `go` | go modules | `go mod init` (apps/<이름> 안에서) | `mise.toml`, `go.mod` |
| PHP | **Docker** | - | Composer | 컨테이너 안에서 `composer init` | `Dockerfile` 의 `FROM` 줄 |
| C / C++ | **Docker** | - | make / cmake | `Makefile` 부터 | `Dockerfile` 의 `FROM` 줄 |

- TypeScript 는 따로 설치하는 언어가 아니라 Node 위에서 `typescript` **패키지**를 개발 의존성으로 넣습니다.
- 앱마다 같은 도구의 다른 버전이 필요하면 `apps/<앱>/mise.toml` 을 따로 둡니다 (기본은 루트 하나).

### PHP 확장 모듈 (Docker 앱을 만들 때 체크 목록으로 보여 주기)

`templates/docker/php/Dockerfile` 이 `install-php-extensions` 도구를 씁니다. 이 도구가 확장에 필요한
시스템 라이브러리까지 알아서 설치합니다. 선택지는 아래를 보여 주고, 직접 입력도 받습니다.

| 확장 | 용도 |
|---|---|
| `pdo_mysql` | MySQL 접속 |
| `pdo_pgsql` | PostgreSQL 접속 |
| `gd` | 이미지 처리 |
| `intl` | 다국어, 날짜·숫자 형식 |
| `zip` | 압축 파일 |
| `redis` | Redis 접속 |
| `bcmath`, `mbstring` | 정밀 계산, 멀티바이트 문자 (한글 처리에 자주 필요) |

## 3. 미리 정한 조합 (시작할 때 고르는 선택지)

| 이름 | 앱 구성 | 실행 방식 | 서비스 후보 |
|---|---|---|---|
| 화면 + API | `web`(TypeScript) + `api`(Python) | 둘 다 mise | PostgreSQL |
| TypeScript 한 가지로 | `web`(TypeScript) + `api`(TypeScript) | 둘 다 mise | PostgreSQL |
| 데이터·AI 중심 | `app`(Python) | mise | PostgreSQL, Redis |
| PHP 웹 | `web`(PHP) | **Docker** | MySQL, Redis |
| C 프로그램 | `app`(C) | **Docker** | 없음 |
| 직접 구성 | 사용자가 정함 | 위 1번 기준으로 추천 | 사용자가 정함 |

## 4. 서비스 목록 (/add-service)

| 서비스 | 틀 파일 | 비밀 값 (`.env`) | 앱에서 접속하는 주소 |
|---|---|---|---|
| MySQL | `templates/docker/services/mysql.yaml` | `MYSQL_ROOT_PASSWORD` | 호스트 `mysql`, 포트 3306 |
| PostgreSQL | `templates/docker/services/postgres.yaml` | `POSTGRES_PASSWORD` | 호스트 `postgres`, 포트 5432 |
| Redis | `templates/docker/services/redis.yaml` | 없음 | 호스트 `redis`, 포트 6379 |

- 컨테이너끼리는 서비스 이름이 주소입니다. 내 컴퓨터에서 직접 접속할 때는 `127.0.0.1` 과 `.env` 의 `*_PORT` 를 씁니다.
- 포트는 내 컴퓨터의 `127.0.0.1` 에만 엽니다 (같은 네트워크의 다른 기기에서 접속 불가).

## 5. 버전을 정하는 방법 (모든 스킬 공통)

1. **그날의 안정 버전을 확인합니다.** `latest` 는 쓰지 않습니다.
   - mise 도구: `mise ls-remote <도구>` 로 목록을 보고, 공식 사이트의 지원 상태를 확인
     (예: Node 는 짝수 번호의 LTS 중 현재 지원 중인 것).
   - Docker 이미지: 공식 이미지 페이지(Docker Hub)에서 태그와 지원 상태 확인.
2. 표로 보여 주고 사용자가 확정합니다.

   | 도구 | 추천 | 이유 | 다른 후보 |
   |---|---|---|---|

3. 적는 모양:
   - 기본은 **주 버전 또는 주.부 버전** (`node = "22"`, `python = "3.12"`, `FROM php:8.3-cli`). 수정판은 자동 반영.
   - 배포 서버와 수정판까지 같아야 하면 `22.11.0` 처럼 전체를 적습니다.
   - 어느 쪽이든 `mise.lock` 이 실제로 받은 버전을 기록합니다 (`mise.toml` 의 `lockfile = true`). Git 에 올립니다.
4. 같은 버전을 쓰는 다른 파일(`.python-version`, `engines`, `Dockerfile`, CI)도 같은 값으로 맞춥니다.
   버전을 바꿀 때는 `/upgrade` 가 한꺼번에 처리합니다.
