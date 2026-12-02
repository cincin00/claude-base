#!/usr/bin/env python3
"""이 프로젝트의 지난 Claude Code 대화(~/.claude/projects/<프로젝트>/*.jsonl)를 검색한다.

사용법: python3 recall.py 검색어 [검색어2 ...] [--days 30] [--max 15] [--width 160]
표준 라이브러리만 사용. 기록 형식이 바뀌어도 죽지 않도록 방어적으로 읽는다.
"""
from __future__ import annotations

import argparse
import datetime as dt
import json
import os
import re
import sys
from pathlib import Path


def project_dir_name(path: Path) -> str:
    # Claude Code 는 작업 폴더 경로의 영문·숫자 외 문자를 '-' 로 바꿔 폴더 이름으로 씀
    return re.sub(r"[^A-Za-z0-9]", "-", str(path))


def candidate_dirs(root: Path) -> list[Path]:
    base = Path(os.environ.get("CLAUDE_CONFIG_DIR", Path.home() / ".claude")) / "projects"
    if not base.is_dir():
        return []
    exact = base / project_dir_name(root)
    if exact.is_dir():
        return [exact]
    # Windows 등 이름 규칙이 다를 때: 폴더 이름 끝부분으로 추정
    tail = project_dir_name(root).strip("-").split("-")[-1].lower()
    return [d for d in base.iterdir() if d.is_dir() and d.name.lower().rstrip("-").endswith(tail)]


def texts(content) -> list[str]:
    if isinstance(content, str):
        return [content]
    out = []
    if isinstance(content, list):
        for b in content:
            if isinstance(b, dict) and b.get("type") == "text" and isinstance(b.get("text"), str):
                out.append(b["text"])
    return out


def snippet(text: str, terms: list[str], width: int) -> str:
    low = text.lower()
    i = min((low.find(t) for t in terms if t in low), default=0)
    start = max(0, i - width // 3)
    s = text[start:start + width].replace("\n", " ")
    return ("…" if start else "") + s + ("…" if start + width < len(text) else "")


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("terms", nargs="+")
    ap.add_argument("--days", type=int, default=0, help="최근 N일만 (0=전체)")
    ap.add_argument("--max", type=int, default=15)
    ap.add_argument("--width", type=int, default=160)
    a = ap.parse_args()

    root = Path(os.environ.get("CLAUDE_PROJECT_DIR", Path.cwd())).resolve()
    dirs = candidate_dirs(root)
    if not dirs:
        print(f"이 프로젝트의 대화 기록 폴더를 찾지 못했습니다 (기준 경로: {root}).")
        return 1

    terms = [t.lower() for t in a.terms]
    since = dt.datetime.now(dt.timezone.utc) - dt.timedelta(days=a.days) if a.days else None
    hits = []
    for d in dirs:
        for f in d.glob("*.jsonl"):  # 하위 subagents/ 폴더는 제외
            try:
                lines = f.read_text(encoding="utf-8", errors="replace").splitlines()
            except OSError:
                continue
            for line in lines:
                try:
                    e = json.loads(line)
                except json.JSONDecodeError:
                    continue
                if e.get("type") not in ("user", "assistant") or e.get("isMeta"):
                    continue
                msg = e.get("message") or {}
                ts = e.get("timestamp", "")
                if since and ts:
                    try:
                        if dt.datetime.fromisoformat(ts.replace("Z", "+00:00")) < since:
                            continue
                    except ValueError:
                        pass
                for t in texts(msg.get("content")):
                    low = t.lower()
                    if all(term in low for term in terms):
                        hits.append((ts, e.get("sessionId", f.stem), e["type"], snippet(t, terms, a.width)))

    if not hits:
        print("일치하는 대화가 없습니다.")
        return 0
    hits.sort(key=lambda h: h[0], reverse=True)
    who = {"user": "사용자", "assistant": "Claude"}
    print(f"{len(hits)}건 중 최근 {min(len(hits), a.max)}건\n")
    for ts, sid, role, snip in hits[: a.max]:
        print(f"- {ts[:16].replace('T', ' ')} · 세션 {sid[:8]} · {who.get(role, role)}\n  {snip}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
