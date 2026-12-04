# CV/Resume

Resume and CV source in Typst, plus the compiled PDFs for **https://lverma.com/resume** and **https://lverma.com/cv**.

Inspired (shamelessly copied) from https://github.com/sohomdatta1/cv.

## Preferred public URLs

**Resume:** `https://lverma.com/resume`
**CV:** `https://lverma.com/cv`

The main site (`vercel.json`) rewrites both paths directly to the compiled PDFs served by GitHub Pages (`gh-pages`).

Also published via GitHub Pages at `https://vee1e.github.io/resume/` and `https://vee1e.github.io/resume/cv/`.

## Files

| Path | Role |
|------|------|
| `Lakshit_Verma_Resume.typ` | Resume content source |
| `cv/Lakshit_Verma_CV.typ` | CV content source |
| `fonts-cm/` | Computer Modern fonts converted from TeX to OpenType, with AFM kerning |
| `build.sh` | Resume build script |
| `cv/build.sh` | CV build script, shares `fonts-cm/` |
| `docs/` | Static GitHub Pages files (`index.html`, `robots.txt`, `sitemap.xml`, `.nojekyll`) |
| `docs/cv/` | CV redirect page on GitHub Pages |

## Build notes

1. Build locally with `./build.sh` and `./cv/build.sh`.
2. GitHub Actions (`.github/workflows/compile-resume.yml`) compiles both PDFs on push and force-pushes an orphan commit to `gh-pages`. Both live in one workflow because each run replaces the whole `gh-pages` tree, so separate workflows would overwrite each other.

## Adjust CV spacing

Run `python3 cv/editor/serve.py` and open <http://127.0.0.1:8766>. The editor
requires Python 3, Typst, and Poppler (`brew install typst poppler` on macOS).

Drag a grip beside the PDF page to adjust that gap. You can also click a grip
and use the arrow keys. The PDF and Typst downloads use the current settings. To adopt those settings in the
repository, replace `cv/Lakshit_Verma_CV.typ` with the downloaded Typst file.
