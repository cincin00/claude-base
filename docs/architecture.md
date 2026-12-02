# 전체 구조

> `/bootstrap` 이 초안을 채웁니다. 구성 요소가 바뀌면 함께 고칩니다.
> 모듈 사이 의존 관계 그림은 도구가 `docs/generated/` 에 만듭니다(손으로 그리지 않음).

## 구성 요소 지도

```mermaid
flowchart LR
  user([사용자]) --> web["apps/web<br/>{{언어}}"]
  web -->|"contracts/{{api}}.yaml"| api["apps/api<br/>{{언어}}"]
  api --> db[({{DB}})]
```

## 구성 요소별 책임
| 앱 | 책임 | 하지 않는 일 |
|---|---|---|
| {{web}} | {{화면, 입력 검증}} | {{비즈니스 규칙 판단}} |

## 데이터 흐름의 기준
- 앱 사이 통신 형식: `contracts/`
- 화면별 상세 흐름: `docs/screens/`
- 결정 이유: `docs/decisions/`
