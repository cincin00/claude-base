# contracts

앱끼리 주고받는 API 의 **기준 문서**입니다. 언어가 여러 개일 때 특히 중요합니다.

- HTTP API: OpenAPI (`<이름>.yaml`)
- 이벤트·메시지: JSON Schema 또는 AsyncAPI
- 내부 고성능 통신이 필요하면: Protocol Buffers (`.proto`)

## 규칙
1. 계약을 먼저 고치고, 그다음 서버와 클라이언트 코드를 맞춥니다.
2. 클라이언트 코드는 가능하면 계약에서 생성합니다 (예: TS 는 openapi-typescript, Python 은 datamodel-code-generator).
3. 호환되지 않는 변경(필드 삭제, 타입 변경)은 ADR 을 남깁니다.
