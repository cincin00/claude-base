---
paths:
  - "**/*.py"
  - "**/*.pyi"
---
# Python 규칙

> Python 파일을 다룰 때만 읽힙니다. 포맷과 기본 린트는 Ruff 가 처리합니다.

- 패키지와 가상환경은 uv 로 관리합니다 (`uv add`, `uv run`). `pip install` 을 직접 쓰지 않습니다.
- 공개 함수에는 타입 힌트를 붙입니다.
- 설정값은 환경변수에서 한곳(예: `settings.py`)에서만 읽습니다.
- 경로는 `pathlib.Path` 를 씁니다.
- 테스트는 pytest, 파일 이름은 `tests/test_<대상>.py`.
