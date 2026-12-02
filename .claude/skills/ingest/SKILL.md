---
name: ingest
description: inbox/ 의 원본 자료(PDF, HWP/HWPX, Word, Excel, PPT, 이미지, 음성, 영상)를 토큰을 아끼는 형태(마크다운, 줄인 이미지, 글로 받아쓴 음성)로 바꿔 context/ 에 저장한다. 사용자가 자료를 주거나 inbox 의 파일을 읽으라고 할 때 원본을 직접 읽지 말고 이것을 쓴다.
argument-hint: "[파일 또는 폴더 경로, 생략하면 inbox 전체]"
allowed-tools: Bash(python3 "${CLAUDE_SKILL_DIR}/scripts/ingest.py" *), Bash(uv run *)
---

# /ingest $ARGUMENTS

원본 파일을 **직접 읽지 않습니다.** 변환 스크립트를 실행하고, 결과 마크다운만 읽습니다.
(스크립트 자체는 실행만 되고 컨텍스트에 올라가지 않으므로 토큰이 거의 들지 않습니다.)

## 실행
```bash
python3 "${CLAUDE_SKILL_DIR}/scripts/ingest.py" $ARGUMENTS
```
- 인자가 없으면 `inbox/` 전체를 변환합니다. 이미 변환된 파일(결과가 원본보다 새것)은 건너뜁니다.
- 결과: `context/<원본 이름>.md` (이미지·영상 프레임은 `context/media/<원본 이름>/`)
- 필요한 라이브러리가 없으면 스크립트가 설치 명령을 알려줍니다. uv 가 있으면 아래처럼 한 번에 실행할 수 있습니다.
  ```bash
  uv run --with pymupdf4llm --with "markitdown[all]" --with pillow --with pandas --with openpyxl \
    python "${CLAUDE_SKILL_DIR}/scripts/ingest.py" $ARGUMENTS
  ```
  음성·영상 받아쓰기가 필요하면 `--with faster-whisper` 를 추가합니다 (ffmpeg 필요).

## 형식별 처리 (스크립트가 자동 선택)
| 원본 | 처리 |
|---|---|
| PDF | pymupdf4llm 로 마크다운 (표가 깨지면 `--pdf docling` 옵션) |
| HWP, HWPX | `npx -y kordoc` 로 마크다운 (Node.js 필요) |
| DOCX, PPTX | markitdown |
| XLSX, XLS, CSV | 시트마다 크기·열 목록·앞 20행만 마크다운 표로. 전체 값은 `context/media/<이름>/<시트>.csv` 로 저장 |
| 이미지 | 긴 변 1568px, 한 장 1568토큰(28×28픽셀=1토큰) 안으로 줄여 저장. 글자가 작은 화면 캡처는 `--max-tokens 4784` 까지 올릴 수 있음 |
| 음성 | faster-whisper 로 시간 표시가 붙은 글로 받아쓰기 |
| 영상 | ffmpeg 로 장면이 바뀌는 프레임만 추출(줄인 크기) + 음성 받아쓰기 |
| MD, TXT | 그대로 복사 |

## 변환 후
1. 만들어진 파일 목록과 각 크기(대략적인 분량)를 보여줍니다.
2. **사용자가 요청한 파일만** 읽습니다. 엑셀은 요약 md 를 먼저 보고, 값이 더 필요하면 csv 를 pandas 로 조회합니다 (csv 전체를 읽지 않음).
3. 이미지는 필요한 것만 열어 봅니다.
