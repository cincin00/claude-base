# docs/generated

도구가 만든 결과물만 둡니다. **손으로 고치지 않습니다.** 다시 만들 때는 생성 명령을 돌립니다.

| 파일 | 만드는 도구 | 명령 |
|---|---|---|
| `deps-<앱>.mmd` | dependency-cruiser (TS/JS) | `npx depcruise apps/<앱>/src --output-type mermaid > docs/generated/deps-<앱>.mmd` |
| `deps-<앱>.svg` | pydeps (Python) | `uvx pydeps apps/<앱>/<패키지> --noshow -o docs/generated/deps-<앱>.svg` |

언어를 추가하면 `/add-language` 가 이 표에 해당 언어의 도구를 추가합니다.
