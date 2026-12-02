@AGENTS.md

# Claude Code 전용

> 공통 안내는 위 `AGENTS.md` 에 있습니다. 여기에는 Claude Code 에만 해당하는 것만 적습니다.

## 쓸 수 있는 명령 (스킬)
- 처음 한 번: `/bootstrap`  ·  언어 추가: `/add-language`  ·  앱 추가: `/new-app`  ·  서비스 추가: `/add-service`
- 버전 올리기: `/upgrade`  ·  템플릿 새 버전 반영: `/sync-base`  ·  컴퓨터 점검: `/check-machine`
- 결정 기록: `/adr`  ·  화면 흐름 문서: `/doc-screen`  ·  자료 변환: `/ingest`  ·  지난 대화 검색: `/recall`
- 공부 노트 정리: `/study-note`

## Claude 가 지킬 것
- `inbox/` 의 원본을 직접 읽지 않고 `/ingest` 로 변환한 `context/` 를 읽습니다.
- 파일을 고치면 훅이 포맷·린트를 돌립니다. 린트 오류가 보고되면 그 자리에서 고칩니다 (Docker 앱은 훅이 아니라 `check` 에서 검사됨).
- `.env` 는 읽을 수 없습니다. 값이 필요하면 이름만 `.env.example` 에 적고 사용자에게 `.env` 를 채워 달라고 합니다.

## Compact instructions
대화를 압축할 때는 결정사항, 바꾼 파일 목록, 실패한 시도와 그 이유, 남은 할 일을 반드시 남깁니다.
