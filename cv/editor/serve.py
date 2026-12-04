#!/usr/bin/env python3
import argparse
import base64
from http.server import BaseHTTPRequestHandler, HTTPServer
import json
import math
import os
from pathlib import Path
import re
import shutil
import subprocess
from tempfile import TemporaryDirectory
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


def spacing_pattern(key):
    return rf"(?m)^(  {key}: )(\d+(?:\.\d+)?)pt,$"


# The handles follow the rendered text even when a spacing change moves it to another page.
def page_handles(pdf):
    result = subprocess.run(
        ["pdftotext", "-bbox-layout", str(pdf), "-"],
        check=True, capture_output=True, timeout=15,
    )
    headings = {"SKILLS", "TECHNICAL EXPERIENCE", "ACHIEVEMENTS", "PROJECTS",
                "OPEN SOURCE", "EDUCATION", "CERTIFICATIONS"}
    entries = {
        "Supplicant": "project-gap",
        "Undergraduate Researcher": "role-gap",
        "- Cut a full audit": "bullet-gap",
        "- Maintainer of shrunk-db/shrunk": "bullet-gap",
        "- 1st Place, ISEA-ISAP": "achievement-gap",
        "- C++ For C Programmers": "achievement-gap",
    }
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
            if label in headings:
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
            for prefix, key in entries.items():
                if label.startswith(prefix):
                    add(key, above, "left", prefix)
        pages.append(handles)
    return pages


def render(values):
    source = SOURCE.read_text()
    if not isinstance(values, dict) or values.keys() - CONTROLS.keys():
        raise ValueError("Unknown spacing control.")
    for key, value in values.items():
        if type(value) not in (float, int) or not 0 <= value <= CONTROLS[key][1] or not math.isfinite(value):
            raise ValueError(f"Invalid spacing value for {key}.")
        source, count = re.subn(spacing_pattern(key), lambda m: f"{m[1]}{value:g}pt,", source)
        if count != 1:
            raise ValueError(f"Expected one source setting for {key}.")

    with TemporaryDirectory(prefix="cv-editor-") as directory:
        work = Path(directory)
        draft = work / SOURCE.name
        draft.write_text(source)
        pdf = work / "cv.pdf"
        subprocess.run(
            ["typst", "compile", "--font-path", str(FONTS), str(draft), str(pdf)],
            check=True, capture_output=True, timeout=15,
        )
        subprocess.run(
            ["pdftoppm", "-png", "-scale-to", "1440", str(pdf), str(work / "page")],
            check=True, capture_output=True, timeout=15,
        )
        return {
            "pages": [
                base64.b64encode(page.read_bytes()).decode("ascii")
                for page in sorted(work.glob("page-*.png"), key=lambda p: int(p.stem.split("-")[-1]))
            ],
            "handles": page_handles(pdf),
            "pdf": base64.b64encode(pdf.read_bytes()).decode("ascii"),
            "source": source,
        }


class EditorHandler(BaseHTTPRequestHandler):
    def send_body(self, status, media_type, data):
        self.send_response(status)
        self.send_header("Content-Type", media_type)
        self.send_header("Content-Length", str(len(data)))
        self.send_header("Cache-Control", "no-store")
        self.end_headers()
        try:
            self.wfile.write(data)
        except (BrokenPipeError, ConnectionResetError):
            pass

    def send_json(self, status, data):
        self.send_body(status, "application/json", json.dumps(data).encode())

    def do_GET(self):
        if self.path == "/":
            self.send_body(200, "text/html; charset=utf-8", (EDITOR / "index.html").read_bytes())
        elif self.path == "/controls":
            source = SOURCE.read_text()
            self.send_json(200, [
                {"key": key, "label": label, "max": maximum, "value": float(re.search(spacing_pattern(key), source)[2])}
                for key, (label, maximum) in CONTROLS.items()
            ])
        else:
            self.send_error(404)

    def do_POST(self):
        if self.path != "/render":
            self.send_error(404)
            return
        if self.headers.get_content_type() != "application/json":
            self.send_error(415)
            return
        try:
            length = int(self.headers.get("Content-Length", "0"))
            if not 0 < length <= 4096:
                raise ValueError("Invalid request size.")
            result = render(json.loads(self.rfile.read(length)))
        except ValueError as error:
            self.send_json(400, {"error": str(error)})
        except subprocess.CalledProcessError as error:
            self.send_json(500, {"error": error.stderr.decode(errors="replace").strip() or "Rendering failed."})
        except subprocess.TimeoutExpired:
            self.send_json(504, {"error": "Rendering timed out."})
        else:
            self.send_json(200, result)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description="Preview CV spacing on this computer.")
    parser.add_argument("--port", type=int, default=8766)
    args = parser.parse_args()
    for dependency in ("typst", "pdftoppm", "pdftotext"):
        if not shutil.which(dependency):
            parser.exit(1, f"Missing {dependency}. On macOS, run: brew install typst poppler\n")
    with HTTPServer(("127.0.0.1", args.port), EditorHandler) as server:
        print(f"CV spacing editor: http://127.0.0.1:{server.server_port}", flush=True)
        try:
            server.serve_forever()
        except KeyboardInterrupt:
            pass
