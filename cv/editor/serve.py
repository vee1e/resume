#!/usr/bin/env python3
import argparse
from collections import OrderedDict
from concurrent.futures import ThreadPoolExecutor
import gzip
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
import json
import math
import os
from pathlib import Path
import re
import shutil
import subprocess
from tempfile import TemporaryDirectory
import threading
from xml.etree import ElementTree

EDITOR = Path(__file__).resolve().parent
SOURCE = EDITOR.parent / "Lakshit_Verma_CV.typ"
FONTS = Path(os.environ.get("FONT_PATH", EDITOR.parent.parent / "fonts-cm")).resolve()
CONTROLS = {
    "open-source-above": ("Above Open Source", 32),
    "open-source-below": ("Below Open Source", 32),
    "section-above": ("Above other headings", 32),
    "section-below": ("Below other headings", 32),
    "education-gap": ("Extra space before Education", 32),
    "certification-gap": ("Extra space before Certifications", 32),
    "project-gap": ("Between projects", 32),
    "role-gap": ("Before experience entries", 32),
    "bullet-gap": ("Before bullets", 24),
    "achievement-gap": ("Between achievements and certificates", 24),
    "page-margin": ("Top and bottom page margins", 48),
}

PATTERNS = {
    key: re.compile(rf"(?m)^(  {key}: )(\d+(?:\.\d+)?)pt,$")
    for key in CONTROLS
}
HEADINGS = {
    "SKILLS", "TECHNICAL EXPERIENCE", "ACHIEVEMENTS", "PROJECTS",
    "OPEN SOURCE", "EDUCATION", "CERTIFICATIONS",
}
ENTRIES = {
    "Supplicant": "project-gap",
    "Undergraduate Researcher": "role-gap",
    "- Cut a full audit": "bullet-gap",
    "- Maintainer of shrunk-db/shrunk": "bullet-gap",
    "- 1st Place, ISEA-ISAP": "achievement-gap",
    "- C++ For C Programmers": "achievement-gap",
}

CACHE_MAX = 64
_cache_lock = threading.Lock()
_render_cache = OrderedDict()
_pdf_cache = OrderedDict()
_source_cache = {"mtime": None, "text": None}
_executor = ThreadPoolExecutor(max_workers=4)


def read_source():
    mtime = SOURCE.stat().st_mtime_ns
    if _source_cache["mtime"] != mtime:
        _source_cache["text"] = SOURCE.read_text()
        _source_cache["mtime"] = mtime
    return _source_cache["text"], mtime


def apply_values(values):
    source, mtime = read_source()
    if not isinstance(values, dict) or values.keys() - CONTROLS.keys():
        raise ValueError("Unknown spacing control.")
    normalized = []
    for key in sorted(values.keys()):
        value = values[key]
        if type(value) not in (float, int) or not 0 <= value <= CONTROLS[key][1] or not math.isfinite(value):
            raise ValueError(f"Invalid spacing value for {key}.")
        source, count = PATTERNS[key].subn(lambda m: f"{m[1]}{value:g}pt,", source)
        if count != 1:
            raise ValueError(f"Expected one source setting for {key}.")
        normalized.append((key, float(value)))
    return source, (mtime, tuple(normalized))


def _lru_get(cache, key):
    with _cache_lock:
        val = cache.get(key)
        if val is not None:
            cache.move_to_end(key)
        return val


def _lru_put(cache, key, value):
    with _cache_lock:
        cache[key] = value
        cache.move_to_end(key)
        while len(cache) > CACHE_MAX:
            cache.popitem(last=False)


# The handles follow the rendered text even when a spacing change moves it to another page.
def page_handles(pdf):
    result = subprocess.run(
        ["pdftotext", "-bbox-layout", str(pdf), "-"],
        check=True, capture_output=True, timeout=15,
    )
    pages = []
    for page in ElementTree.fromstring(result.stdout).findall(".//{*}page"):
        height = float(page.attrib["height"])
        rows = sorted(
            (float(line.attrib["yMin"]), float(line.attrib["yMax"]),
             " ".join(word.text or "" for word in line.findall("{*}word")))
            for line in page.findall(".//{*}line")
        )
        handles = []

        def add(key, y, side, anchor):
            handles.append({
                "key": key, "y": max(0.005, min(y / height, 0.99)),
                "side": side, "anchor": anchor,
            })

        if rows:
            add("page-margin", rows[0][0], "right", "page")
        for index, (top, bottom, label) in enumerate(rows):
            previous = max((end for start, end, _ in rows[:index] if start < top - 8), default=0)
            above = (min(previous, top) + top) / 2
            if label in HEADINGS:
                next_top = next((start for start, _, _ in rows[index + 1:] if start > top + 8), bottom + 6)
                below = (min(bottom, next_top) + next_top) / 2
                above_key = {
                    "OPEN SOURCE": "open-source-above",
                    "EDUCATION": "education-gap",
                    "CERTIFICATIONS": "certification-gap",
                }.get(label, "section-above")
                below_key = "open-source-below" if label == "OPEN SOURCE" else "section-below"
                add(above_key, above, "left", label)
                add(below_key, below, "right", label)
            for prefix, key in ENTRIES.items():
                if label.startswith(prefix):
                    add(key, above, "left", prefix)
        pages.append(handles)
    return pages


def _compile_pdf_and_handles(draft, pdf):
    subprocess.run(
        ["typst", "compile", "--ignore-system-fonts", "--font-path", str(FONTS), str(draft), str(pdf)],
        check=True, capture_output=True, timeout=15,
    )
    handles = page_handles(pdf)
    pdf_bytes = pdf.read_bytes()
    return handles, pdf_bytes


def _compile_svgs(draft, work):
    subprocess.run(
        ["typst", "compile", "--ignore-system-fonts", "--font-path", str(FONTS), "--format", "svg",
         str(draft), str(work / "page-{p}.svg")],
        check=True, capture_output=True, timeout=15,
    )
    return [
        page.read_text(encoding="utf-8")
        for page in sorted(work.glob("page-*.svg"), key=lambda p: int(p.stem.split("-")[-1]))
    ]


def render(values):
    source, cache_key = apply_values(values)
    cached = _lru_get(_render_cache, cache_key)
    if cached is not None:
        return cached

    with TemporaryDirectory(prefix="cv-editor-") as directory:
        work = Path(directory)
        draft = work / SOURCE.name
        draft.write_text(source)
        pdf = work / "cv.pdf"

        # Compile crisp SVG previews in parallel with PDF + handle extraction (skips slow pdftoppm entirely).
        svg_future = _executor.submit(_compile_svgs, draft, work)
        pdf_future = _executor.submit(_compile_pdf_and_handles, draft, pdf)

        pages = svg_future.result()
        handles, pdf_bytes = pdf_future.result()

        payload = {
            "format": "svg",
            "pages": pages,
            "handles": handles,
            "source": source,
        }
        raw_json = json.dumps(payload, separators=(",", ":")).encode()
        gz_json = gzip.compress(raw_json, compresslevel=1)
        entry = (raw_json, gz_json)
        _lru_put(_render_cache, cache_key, entry)
        _lru_put(_pdf_cache, cache_key, pdf_bytes)
        return entry


def render_pdf(values):
    source, cache_key = apply_values(values)
    cached = _lru_get(_pdf_cache, cache_key)
    if cached is not None:
        return cached

    with TemporaryDirectory(prefix="cv-editor-pdf-") as directory:
        work = Path(directory)
        draft = work / SOURCE.name
        draft.write_text(source)
        pdf = work / "cv.pdf"
        subprocess.run(
            ["typst", "compile", "--ignore-system-fonts", "--font-path", str(FONTS), str(draft), str(pdf)],
            check=True, capture_output=True, timeout=15,
        )
        pdf_bytes = pdf.read_bytes()
        _lru_put(_pdf_cache, cache_key, pdf_bytes)
        return pdf_bytes


class EditorHandler(BaseHTTPRequestHandler):
    def log_message(self, format, *args):
        pass

    def send_body(self, status, media_type, data, encoding=None):
        self.send_response(status)
        self.send_header("Content-Type", media_type)
        if encoding:
            self.send_header("Content-Encoding", encoding)
        self.send_header("Content-Length", str(len(data)))
        self.send_header("Cache-Control", "no-store")
        self.end_headers()
        try:
            self.wfile.write(data)
        except (BrokenPipeError, ConnectionResetError):
            pass

    def send_json(self, status, data):
        self.send_body(status, "application/json", json.dumps(data, separators=(",", ":")).encode())

    def do_GET(self):
        if self.path == "/":
            self.send_body(200, "text/html; charset=utf-8", (EDITOR / "index.html").read_bytes())
        elif self.path == "/controls":
            source, _ = read_source()
            self.send_json(200, [
                {"key": key, "label": label, "max": maximum, "value": float(PATTERNS[key].search(source)[2])}
                for key, (label, maximum) in CONTROLS.items()
            ])
        else:
            self.send_error(404)

    def do_POST(self):
        if self.path not in ("/render", "/pdf"):
            self.send_error(404)
            return
        if self.headers.get_content_type() != "application/json":
            self.send_error(415)
            return
        try:
            length = int(self.headers.get("Content-Length", "0"))
            if not 0 < length <= 4096:
                raise ValueError("Invalid request size.")
            values = json.loads(self.rfile.read(length))
            if self.path == "/pdf":
                pdf_bytes = render_pdf(values)
                self.send_body(200, "application/pdf", pdf_bytes)
                return
            raw_json, gz_json = render(values)
        except ValueError as error:
            self.send_json(400, {"error": str(error)})
        except subprocess.CalledProcessError as error:
            self.send_json(500, {"error": error.stderr.decode(errors="replace").strip() or "Rendering failed."})
        except subprocess.TimeoutExpired:
            self.send_json(504, {"error": "Rendering timed out."})
        else:
            accepts_gzip = "gzip" in (self.headers.get("Accept-Encoding") or "")
            if accepts_gzip:
                self.send_body(200, "application/json", gz_json, encoding="gzip")
            else:
                self.send_body(200, "application/json", raw_json)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description="Preview CV spacing on this computer.")
    parser.add_argument("--port", type=int, default=8766)
    args = parser.parse_args()
    for dependency in ("typst", "pdftotext"):
        if not shutil.which(dependency):
            parser.exit(1, f"Missing {dependency}. On macOS, run: brew install typst poppler\n")
    with ThreadingHTTPServer(("127.0.0.1", args.port), EditorHandler) as server:
        print(f"CV spacing editor: http://127.0.0.1:{server.server_port}", flush=True)
        try:
            server.serve_forever()
        except KeyboardInterrupt:
            pass
