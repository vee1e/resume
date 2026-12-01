# CV/Resume

Resume source in Typst and the compiled PDF for **https://lverma.com/resume**.

Inspired (shamelessly copied) from https://github.com/sohomdatta1/cv.

## Preferred public URL

**Canonical:** `https://lverma.com/resume`

The main site (`vercel.json`) rewrites `/resume` directly to the compiled PDF served by GitHub Pages (`gh-pages`).

Also published via GitHub Pages at `https://vee1e.github.io/resume/`.

## Files

| Path | Role |
|------|------|
| `Lakshit_Verma_Resume.typ` | Resume content source |
| `fonts-cm/` | Computer Modern fonts converted from TeX to OpenType, with AFM kerning |
| `build.sh` | Build script |
| `docs/` | Static GitHub Pages files (`index.html`, `robots.txt`, `sitemap.xml`, `.nojekyll`) |

## Build notes

1. Build locally with `./build.sh`.
2. GitHub Actions (`.github/workflows/compile-resume.yml`) compiles `Lakshit_Verma_Resume.pdf` on push and force-pushes an orphan commit to `gh-pages`.
