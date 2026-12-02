---
name: recall
description: 이 프로젝트의 지난 Claude Code 대화 기록에서 검색어가 나온 부분을 찾아 짧게 보여준다. "전에 어떻게 했지", "지난번에 정한 거" 처럼 과거 대화를 참고해야 할 때 쓴다.
argument-hint: "<검색어> [--days 30] [--max 15]"
allowed-tools: Bash(python3 "${CLAUDE_SKILL_DIR}/scripts/recall.py" *)
---

# /recall $ARGUMENTS

대화 기록 파일(`~/.claude/projects/<이 프로젝트>/*.jsonl`)을 **통째로 읽지 않습니다.** 검색 스크립트로 필요한 조각만 꺼냅니다.

```bash
python3 "${CLAUDE_SKILL_DIR}/scripts/recall.py" $ARGUMENTS
```

- 여러 단어는 모두 포함된 메시지만 찾습니다 (AND).
- 결과는 날짜, 세션 ID, 말한 사람(사용자/Claude), 앞뒤 일부 문장입니다.
- 결과를 보고 답하되, 기록에 없는 내용은 추측하지 않습니다.
- 그 대화를 이어가고 싶으면 사용자에게 `claude --resume <세션 ID>` 를 안내합니다.
- 기록은 기본 30일 뒤 삭제됩니다. 더 오래 보관하려면 `~/.claude/settings.json` 의 `cleanupPeriodDays` 를 늘립니다.
- 중요한 결정은 대화 기록 대신 `/adr` 로 `docs/decisions/` 에 남기는 것이 더 확실합니다.
