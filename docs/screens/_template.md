# 화면: {{화면 이름}} (`{{/route}}`)

- 마지막 확인: {{YYYY-MM-DD}} · 확인한 커밋: `{{short-sha}}`
- 진입 컴포넌트: `{{apps/web/src/pages/...}}`

## 이 화면이 하는 일
{{사용자가 이 화면에서 할 수 있는 일 2~4줄}}

## 사용자 동작별 흐름

### {{동작 1: 예) 로그인 버튼 클릭}}

```mermaid
sequenceDiagram
  actor U as 사용자
  participant C as LoginForm<br/>(apps/web/src/.../LoginForm.tsx)
  participant H as useLogin<br/>(apps/web/src/.../useLogin.ts)
  participant A as POST /auth/login<br/>(apps/api/.../auth.py)
  participant D as users 테이블
  U->>C: 이메일·비밀번호 입력 후 클릭
  C->>H: submit(values)
  H->>A: 요청 (contracts/api.yaml#/paths/~1auth~1login)
  A->>D: 사용자 조회
  D-->>A: 결과
  A-->>H: 200 토큰 / 401
  H-->>C: 성공 시 이동, 실패 시 오류 표시
```

| 단계 | 근거 파일:줄 | 비고 |
|---|---|---|
| submit | `{{경로:줄}}` | |

## 상태와 데이터
| 이름 | 종류 (화면 상태/서버 상태/URL) | 어디서 바뀌나 |
|---|---|---|

## 확인 필요
- {{코드에서 확인하지 못한 연결은 여기에 적고 그림에는 넣지 않음}}
