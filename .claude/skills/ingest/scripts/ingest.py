#!/usr/bin/env python3
"""원본 자료를 토큰을 아끼는 형태로 바꿔 context/ 에 저장한다.

사용법:
  python3 ingest.py                 # inbox/ 전체
  python3 ingest.py inbox/보고서.pdf  # 파일 하나
  python3 ingest.py --force         # 이미 변환된 것도 다시
옵션: --max-edge 1568  --max-tokens 1568  --pdf pymupdf|docling|markitdown  --out context

표준 라이브러리만으로 실행되며, 형식별 라이브러리는 필요할 때만 불러온다.
라이브러리가 없으면 설치 방법을 알려주고 그 파일은 건너뛴다.
"""
from __future__ import annotations

import argparse
import csv
import datetime as dt
import os
import shutil
import subprocess
import sys
from pathlib import Path

PDF = {".pdf"}
HWP = {".hwp", ".hwpx"}
OFFICE = {".docx", ".pptx", ".doc", ".ppt"}
SHEET = {".xlsx", ".xls", ".xlsm", ".csv"}
IMAGE = {".png", ".jpg", ".jpeg", ".webp", ".gif", ".bmp"}
AUDIO = {".mp3", ".wav", ".m4a", ".ogg", ".flac", ".aac"}
VIDEO = {".mp4", ".mov", ".webm", ".mkv", ".avi"}
TEXT = {".md", ".txt"}


class Missing(Exception):
    """필요한 도구가 없을 때"""


ROOT = Path.cwd()


def rel(p: Path) -> str:
    """마크다운에 적을 경로: 프로젝트 기준 상대 경로"""
    try:
        return p.resolve().relative_to(ROOT.resolve()).as_posix()
    except ValueError:
        return p.as_posix()


def project_root() -> Path:
    env = os.environ.get("CLAUDE_PROJECT_DIR")
    if env:
        return Path(env)
    here = Path.cwd()
    for p in [here, *here.parents]:
        if (p / ".claude").is_dir() or (p / ".git").exists():
            return p
    return here


def need(module: str, pip_name: str | None = None):
    try:
        return __import__(module)
    except ImportError as e:
        raise Missing(f"'{pip_name or module}' 가 필요합니다 → uv run --with {pip_name or module} ... 또는 pip install {pip_name or module}") from e


def header(src: Path, root: Path, kind: str) -> str:
    try:
        rel = src.relative_to(root)
    except ValueError:
        rel = src
    return f"<!-- 원본: {rel} · 형식: {kind} · 변환: {dt.date.today().isoformat()} -->\n\n"


# ── 형식별 변환 ────────────────────────────────────────────────

def conv_pdf(src: Path, engine: str) -> str:
    if engine == "docling":
        need("docling")
        from docling.document_converter import DocumentConverter
        return DocumentConverter().convert(str(src)).document.export_to_markdown()
    if engine == "markitdown":
        return conv_office(src)
    need("pymupdf4llm")
    import pymupdf4llm
    return pymupdf4llm.to_markdown(str(src))


def conv_hwp(src: Path, tmp: Path) -> str:
    if not shutil.which("npx"):
        raise Missing("HWP 변환에는 Node.js(npx)가 필요합니다 → https://nodejs.org 또는 mise use node@22")
    out = tmp / (src.stem + ".kordoc.md")
    r = subprocess.run(["npx", "-y", "kordoc", str(src), "-o", str(out)], capture_output=True, text=True)
    if r.returncode != 0 or not out.exists():
        raise RuntimeError(f"kordoc 실패: {r.stderr.strip()[:500]}")
    text = out.read_text(encoding="utf-8")
    out.unlink(missing_ok=True)
    return text


def conv_office(src: Path) -> str:
    need("markitdown", "markitdown[all]")
    from markitdown import MarkItDown
    return MarkItDown().convert(str(src)).text_content


def conv_sheet(src: Path, media: Path) -> str:
    pd = need("pandas")
    if src.suffix.lower() == ".csv":
        sheets = {"csv": pd.read_csv(src)}
    else:
        need("openpyxl")
        sheets = pd.read_excel(src, sheet_name=None)
    media.mkdir(parents=True, exist_ok=True)
    parts = []
    for name, df in sheets.items():
        safe = "".join(c if c.isalnum() or c in "-_" else "_" for c in str(name)) or "sheet"
        csv_path = media / f"{safe}.csv"
        df.to_csv(csv_path, index=False, quoting=csv.QUOTE_MINIMAL)
        cols = ", ".join(f"`{c}`({t})" for c, t in zip(df.columns, df.dtypes.astype(str)))
        try:
            preview = df.head(20).to_markdown(index=False)
        except ImportError:  # tabulate 가 없으면 CSV 형태로
            preview = "```csv\n" + df.head(20).to_csv(index=False) + "```"
        parts.append(
            f"## 시트: {name}\n\n- 크기: {len(df)}행 × {len(df.columns)}열\n- 열: {cols}\n"
            f"- 전체 값: `{rel(csv_path)}` (필요한 부분만 pandas 로 조회)\n\n### 앞 20행\n\n{preview}\n"
        )
    return "\n".join(parts)


def fit_size(w: int, h: int, max_edge: int, max_tokens: int) -> tuple[int, int]:
    """긴 변 한도와 토큰 한도를 둘 다 지키는 가장 큰 크기 (비율 유지, 키우지 않음)"""
    scale = min(1.0, max_edge / max(w, h))
    nw, nh = max(1, int(w * scale)), max(1, int(h * scale))
    while visual_tokens(nw, nh) > max_tokens and nw > 28 and nh > 28:
        scale *= 0.98
        nw, nh = max(1, int(w * scale)), max(1, int(h * scale))
    return nw, nh


def resize_image(src: Path, dst: Path, max_edge: int, max_tokens: int) -> tuple[int, int, int, int]:
    need("PIL", "pillow")
    from PIL import Image, ImageOps
    with Image.open(src) as im:
        im = ImageOps.exif_transpose(im)
        w0, h0 = im.size
        size = fit_size(w0, h0, max_edge, max_tokens)
        if size != (w0, h0):
            im = im.resize(size, Image.LANCZOS)
        dst.parent.mkdir(parents=True, exist_ok=True)
        if dst.suffix.lower() in {".jpg", ".jpeg"} and im.mode not in ("RGB", "L"):
            im = im.convert("RGB")
        im.save(dst)
        return w0, h0, *im.size


def visual_tokens(w: int, h: int) -> int:
    # 28×28 픽셀 한 칸 = 토큰 1개 (Claude 비전 문서 기준, 근삿값)
    return -(-w // 28) * -(-h // 28)


def conv_image(src: Path, media: Path, max_edge: int, max_tokens: int) -> str:
    ext = src.suffix.lower()
    dst = media / (src.stem + (".png" if ext in {".gif", ".bmp"} else ext))
    w0, h0, w, h = resize_image(src, dst, max_edge, max_tokens)
    return (f"![{src.name}]({rel(dst)})\n\n- 원본 {w0}×{h0} → 저장 {w}×{h} "
            f"(약 {visual_tokens(w, h)} 토큰, 원본 그대로면 약 {visual_tokens(w0, h0)} 토큰)\n")


def transcribe(audio: Path) -> str:
    need("faster_whisper", "faster-whisper")
    from faster_whisper import WhisperModel
    model_name = os.environ.get("INGEST_WHISPER_MODEL", "small")
    model = WhisperModel(model_name, device="auto", compute_type="auto")
    segments, info = model.transcribe(str(audio), vad_filter=True)
    lines = [f"- 언어: {info.language} · 길이: {info.duration:.0f}초 · 모델: {model_name}\n"]
    for s in segments:
        m, sec = divmod(int(s.start), 60)
        lines.append(f"[{m:02d}:{sec:02d}] {s.text.strip()}")
    return "\n".join(lines) + "\n"


def conv_video(src: Path, media: Path, max_edge: int) -> str:
    if not shutil.which("ffmpeg"):
        raise Missing("영상 처리에는 ffmpeg 가 필요합니다 → brew install ffmpeg 또는 mise use ffmpeg")
    media.mkdir(parents=True, exist_ok=True)
    scale = f"scale='if(gt(iw,ih),min({max_edge},iw),-2)':'if(gt(iw,ih),-2,min({max_edge},ih))'"
    subprocess.run(
        ["ffmpeg", "-loglevel", "error", "-y", "-i", str(src),
         "-vf", f"select='eq(n,0)+gt(scene,0.3)',{scale}", "-vsync", "vfr", "-frames:v", "60",
         str(media / "frame_%03d.jpg")],
        check=True,
    )
    frames = sorted(media.glob("frame_*.jpg"))
    out = [f"## 장면 프레임 ({len(frames)}장, 장면이 바뀔 때만 추출)\n"]
    out += [f"- {rel(f)}" for f in frames]
    wav = media / "audio.wav"
    r = subprocess.run(["ffmpeg", "-loglevel", "error", "-y", "-i", str(src), "-vn", "-ac", "1", "-ar", "16000", str(wav)])
    if r.returncode == 0 and wav.exists() and wav.stat().st_size > 1000:
        try:
            out.append("\n## 음성 받아쓰기\n\n" + transcribe(wav))
        except Missing as e:
            out.append(f"\n## 음성 받아쓰기\n\n(건너뜀: {e})\n")
        finally:
            wav.unlink(missing_ok=True)
    return "\n".join(out) + "\n"


# ── 실행 ───────────────────────────────────────────────────────

def convert(src: Path, root: Path, out_dir: Path, args) -> Path | None:
    ext = src.suffix.lower()
    media = out_dir / "media" / src.stem
    dst = out_dir / f"{src.stem}.md"
    if not args.force and dst.exists() and dst.stat().st_mtime >= src.stat().st_mtime:
        print(f"· 건너뜀(이미 변환됨): {src.name}")
        return None
    if ext in PDF:
        kind, body = "PDF", conv_pdf(src, args.pdf)
    elif ext in HWP:
        kind, body = "HWP", conv_hwp(src, out_dir)
    elif ext in OFFICE:
        kind, body = "Office", conv_office(src)
    elif ext in SHEET:
        kind, body = "표", conv_sheet(src, media)
    elif ext in IMAGE:
        kind, body = "이미지", conv_image(src, media, args.max_edge, args.max_tokens)
    elif ext in AUDIO:
        kind, body = "음성", transcribe(src)
    elif ext in VIDEO:
        kind, body = "영상", conv_video(src, media, args.max_edge)
    elif ext in TEXT:
        kind, body = "텍스트", src.read_text(encoding="utf-8", errors="replace")
    else:
        print(f"· 지원하지 않는 형식: {src.name}")
        return None
    dst.write_text(header(src, root, kind) + body, encoding="utf-8")
    return dst


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("paths", nargs="*")
    ap.add_argument("--out", default="context")
    ap.add_argument("--max-edge", type=int, default=1568, help="이미지 긴 변 최대 픽셀")
    ap.add_argument("--max-tokens", type=int, default=1568,
                    help="이미지 한 장 최대 토큰 (28×28 픽셀 = 1토큰). 세밀한 화면 캡처는 4784 까지 올려도 됨")
    ap.add_argument("--pdf", choices=["pymupdf", "docling", "markitdown"], default="pymupdf")
    ap.add_argument("--force", action="store_true")
    args = ap.parse_args()

    global ROOT
    root = ROOT = project_root()
    out_dir = (root / args.out).resolve()
    out_dir.mkdir(parents=True, exist_ok=True)
    targets = [Path(p) for p in args.paths] or [root / "inbox"]

    files: list[Path] = []
    for t in targets:
        t = t if t.is_absolute() else (Path.cwd() / t)
        if t.is_dir():
            files += sorted(p for p in t.rglob("*") if p.is_file() and not p.name.startswith("."))
        elif t.is_file():
            files.append(t)
        else:
            print(f"· 없음: {t}")

    made, failed = [], []
    for f in files:
        try:
            d = convert(f, root, out_dir, args)
            if d:
                made.append(d)
                print(f"✓ {f.name} → {rel(d)} ({d.stat().st_size:,} bytes)")
        except Missing as e:
            failed.append(f.name)
            print(f"✗ {f.name}: {e}")
        except Exception as e:  # 한 파일 실패가 전체를 멈추지 않게
            failed.append(f.name)
            print(f"✗ {f.name}: {type(e).__name__}: {e}")

    print(f"\n완료: {len(made)}개 변환, {len(failed)}개 실패")
    return 1 if failed and not made else 0


if __name__ == "__main__":
    sys.exit(main())
