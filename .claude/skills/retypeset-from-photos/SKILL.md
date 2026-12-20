---
name: retypeset-from-photos
description: Turn phone photos of printed book pages (black text, possibly with red rubrics) into a cleaned scan PDF small enough for e-mail, a hand-corrected OCR transcription, and a Typst retypeset that keeps the original layout page for page and line for line. Use when the user has photos of printed pages and wants them cleaned up, OCR'd, transcribed or retypeset.
---

# Retypeset printed pages from photos

This is how `sacramentarion/` was made. Five phone photos of pp. 81–85 of a Dutch service book became `lectorwijding-scan.pdf`, `lectorwijding.txt` and `lectorwijding.typ`. The tools are in `sacramentarion/`: their comments are in Dutch, and `--help` lists their options. To do the same for another book, give them that book's photos and measurements.

The work started from this request, in Claude Code (December 2026):

> Can you please pre-process the photos in photos/ for easy OCR? Then run tesseract on them, and hand-correct the results please (there is some faint red print that could be hard to read). Afterwards, please typeset the text in a typst document, keeping the layout of the original. Also save the pre-processed photos as a separate PDF, optimized so that the file size isn't too large and I can send it as an email attachment.

Afterwards the user measured two things in the book: the page (126 × 181 mm) and the line length (92 mm). The steps below are what that session learned, in order.

## What you need

- Python 3 with numpy, scipy and Pillow.
- `tesseract` with the English model, which the layout analysis uses, and the model for the book's language. `tessdata_best` reads best: install it through the package manager (MacPorts `tesseract-nld`, Debian `tesseract-ocr-nld`), or put the `.traineddata` file in a folder and pass that with `--tessdata`.
- `img2pdf` and `typst`.
- A font close to the print whose licence allows passing it on, in a `fonts/` folder next to the `.typ` file. The Lectorwijding uses TeX Gyre Schola, a Century Schoolbook.

## 1. Ask the user first

- **The photos:** one per page, sorted by name in page order (camera timestamps do this), with the whole type area sharp and in view. Neighbouring pages, a spiral or fingers at the edges do no harm. If the book is still under copyright, keep the photos out of a public repository.
- **The number of the first page.**
- **Two measurements with a ruler in the book:** the page (width × height) and the length of a full line of justified text. Ask for these; don't estimate them. The photos rarely show a whole page, and the scale estimated from them in the session was 3% off.
- If possible, the distance from the top edge to the running head and from the last line to the bottom edge. Otherwise estimate these, and say that you did.
- **The book's language, and what to do with handwritten additions.** Usually they are left out, and the transcription's header says so.

Make a new folder for each book, next to `sacramentarion/`.

## 2. Preprocess

```
python3 sacramentarion/voorbewerking.py PHOTOS --eerste 81 --regellengte 92 \
    --pdf BOOK/name-scan.pdf --ocr nld --histogram
```

For each photo the script:
1. straightens it: Tesseract finds the lines, and the margins of the type area with the first and last baselines become a rectangle;
2. evens out the light;
3. decides for each letter whether it is red or black;
4. re-inks both colours.

In `PHOTOS/voorbewerkt/` it writes:
- `pNN-ocr.png`: grey, at true size, the input for Tesseract;
- `pNN-kleur.png`: 16 colours at 300 dpi;
- `pNN-ocr.txt` and `ocr.txt`: the raw OCR.

The PDF is at true size, about 170 KB a page, and the same photos always give the same file. Five pages take half a minute.

Check three things:
- **The margin fit:** the log line `kantlijnen: links a, rechts b van n regels` means the left margin was fitted through a of n lines and the right one through b. If either number is small, look closely at that page. Text without a straight margin on one side (verse, centred titles) gives a bad fit.
- **The colour histogram:** it shows the colour measure of the ink, with `|` at the red/black threshold. Red falls around 0.3–0.5 and black around 0.8–1.1. The threshold must lie in the empty gap between them; if it doesn't, move it with `--kleurdrempel`. A book without red needs nothing here.
- **Every `pNN-kleur.png`, by eye:** the lines must be straight, red and black assigned correctly, no strokes lost and no dirt left. Look at full-size crops, not only at the whole page.

## 3. Correct the OCR

Write a diplomatic transcription, `name.txt`: line for line as printed, with line-end hyphens kept, red print in `{ }`, misprints kept and marked `[sic]`, and a header that says what was left out. Correct it against the images page by page and line by line, using zoomed crops. A whole page at screen size is too small to check punctuation.

- **Faint or damaged print:** this is often the red. Check it against the original photo, not only the cleaned image, because the cleaning can lose strokes or keep dirt. Stretch the contrast of the crop. That is how the session restored the semicolon in "Hand. 6; 1-7);" and read a damaged rubric.
- **Print or handwriting:** decide on the original photo, because the cleaning turns pencil black. In a contrast-stretched crop, printed ink turns fully black or red, while pencil stays grey and shiny and handwriting is uneven. Ask the user when in doubt.
- **Common OCR errors:** `,` for `.` or `;`, `rn` for `m`, lost accents (`vóór`), dashes, asterisks, and anything in red.
- **What stays uncertain:** keep a list and give it to the user.

## 4. Measure the layout

```
python3 sacramentarion/regels.py PHOTOS/voorbewerkt/p*-ocr.png
```

For each line it prints, in mm:
- where the baseline is;
- how far it is from the previous baseline, also counted in lines;
- where the text starts and ends, from the left margin.

From this you get:
- the line pitch;
- the white between blocks, which is usually a whole or half number of lines: express it that way;
- indents and tab stops;
- the gap from the running head to the first line.

A line that Tesseract can't read with confidence is missing from the list. An odd gap therefore means a look at the image.

Choose the font size so that the lowercase letters are as tall as in the print. Then check the widths: set the lines unjustified and measure them. None may be wider than the line length; in the session the widest came to 96% of it.

The outer margin can only be measured on a photo that shows the page edge. The inner margin is then the page width minus the line length minus the outer margin.

## 5. Typeset

Start from the top of `sacramentarion/lectorwijding.typ`: it imports `stijl.typ` and passes the book's measurements to `opmaak(...)`. Then write one `#bladzijde(nr)[...]` per page, holding the text exactly as transcribed.

- **Line ends:** end each printed line with ` \`, which breaks the line there and still justifies it. The last line of a paragraph has no ` \`. If a page ends in the middle of a paragraph, end its last line with `#door`, which justifies that line too.
- **The building blocks:**
  - `#rubriek[...]`: red and indented;
  - `#troparion[...]`: wider line spacing;
  - `#kopje[...]`: a heading at the tab;
  - `#wie[B.]`: a red label at the start of the line, with the text from the tab;
  - `#wit(2)`: puts the next baseline two lines below the previous one (1.5 also works);
  - `#rechts[...]`: set against the right margin, as in `– Amen. –`.

  Define anything else the book needs (a table, ornaments) in its own file. The Lectorwijding has a table and an asterism.
- **Typst markup:**
  - escape `*` as `\*`, and `_`, `#`, `$` and `@` likewise;
  - a line that starts with `-`, `+`, `=`, or a number with a full stop, becomes a list or a heading: escape its first character;
  - use en dashes `–` where the print has dashes.
- **Misprints:** the `.typ` may correct misprints that the `.txt` keeps; list them in its header.
- **Chant marks:** if someone has pencilled pitch marks over sung texts (strokes up or down, underlines for held syllables), set them with the macros in `sacramentarion/toontekens.typ`, as in the troparia of `lectorwijding.typ`. That file explains how they fit lines without height. Read them per line from full-size crops of the straightened, uncleaned photo, and place each mark on the syllable whose vowel it stands over.

Build with `typst compile --font-path fonts name.typ`.

## 6. Compare

Render the pages (`typst compile --font-path fonts name.typ "out-{p}.png" --ppi 200`) and put each one next to its `pNN-kleur.png`. Every line must end on the same word as in the print and every page on the same line, and the gaps between blocks must match.

Measure where the ink of the render begins and ends: the text width must equal the line length. End-of-line hyphens and dashes may stick out a fraction of a millimetre; Typst does that on purpose. If many lines are too tight or too loose, change the font size or the tracking. If only one is, check its transcription.

## In this repository

1. Commit the sources.
2. Add the book to `bouw.sh`, its PDF to the whitelist in `.gitignore`, and a row to the README table.
3. Build with `./bouw.sh`, which dates each PDF by the last commit of its sources.
4. Commit the PDF.

Ask before pushing.
