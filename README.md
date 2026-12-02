# Well Connected Digital Media Literacy

Junior Cycle short-course first edition. Source: modular PreTeXt; author: Ronan Downes.

## Scope

14 teaching chapters with original examples, supported and independent practice, feedback, key words, and links for every official outcome code. Mapping identifies teaching locations; learner mastery requires further evidence and revisiting.

## Build

Use Python 3.12 and install `requirements.txt`. From this repository root:

```text
python scripts/prepare_cover.py
pretext build web
pretext build print
```

After reviewing the printed edition, copy `output/print/well-connected-digital-media-literacy.pdf` to `downloads/well-connected-digital-media-literacy.pdf`. Then run:

```text
python scripts/build_site.py
```

The site is assembled in `output/site`, with the landing page at its root and the native PreTeXt book under `book/`. The build script checks local publication links. The GitHub Pages workflow rebuilds HTML and uses the separately verified PDF committed under `downloads/`; it does not depend on a hosted TeX installation.

## Official documents

- [2025 specification](https://www.curriculumonline.ie/getmedia/df078897-75b0-4909-9261-d80db89d627f/NCCA-JC-Short-Course-Digital-Media-Literacy-EN-2025.pdf)
- [2025 assessment guidelines](https://www.curriculumonline.ie/getmedia/0e662b5b-7f2f-4fc6-8964-f7d274c3d0d3/DML_AssessmentGuidelines_2025_EN.pdf)
- [Curriculum Online course page](https://www.curriculumonline.ie/junior-cycle/short-courses/digital-media-literacy/)

For course version and the course map, see `source/learning-outcomes/learning-outcomes.ptx`.

## Teaching and accessibility

Follow [AUTHORING.md](AUTHORING.md) when developing lessons. Use short instructions, visible scaffolds, accurate diagrams and evidence of independent learning.

## Windows PowerShell

From PowerShell 7, run `& .\scripts\build.ps1 -Install -Target all` at the repository root. Use `-Target web` for HTML only. The script displays the build report, saves it under `output/build-reports` and copies it with `Set-Clipboard`. Review the rebuilt PDF before publishing.
