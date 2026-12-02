---
doc-type: reference
status: active
owner: jason
updated: 2026-12-02
---

# Long-form POV: the procedure

SKILL.md routes here when the user asks for a deck. Read
`closing-the-loop.md` (the method) and `slide-spec.md` (sizes and colours)
in this folder before step D2. Decision record:
`${CLAUDE_PLUGIN_ROOT}/docs/adr/ADR-002-closing-the-loop-decks.md`.

The output is two decks on one spine, an internal one and an external one,
each as HTML, one PNG per slide, a PDF, and a PowerPoint file, plus the claims
ledger and the narrative they are built from.

## D1. Get the facts

- **Dashboard answered** (SKILL.md step 1): run steps 2 and 3 for the context.
  Then come back here. Do not send decks to `/pov/score` or `/pov/publish`;
  those grade and publish the one-pager and emails, not decks.
- **No dashboard:** run standalone steps S1 and S2 (read the material, build
  the foundational intelligence). The same rule holds: the user's material is
  required, and research alone is a refusal.

Begin the output with the mode line, as standalone mode does, plus
`Format: deck`.

## D2. Write the claims ledger

`CLAIMS-LEDGER.md`, before any slide, in the format `closing-the-loop.md`
gives: every assertion the decks will make, its status (✅ ⚠️ ❌ 🚧), its tier,
its verbatim source and URL or file, and **internal-only** on every claim that
comes from the account team's own systems or material marked internal.

## D3. Write the narrative

`NARRATIVE.md`, the twelve sections in `closing-the-loop.md`. The through-line
in one bold sentence comes first. "What was cut from the external deck, and
why" comes last, and it is written before the external deck, not after.

## D4. Build the two decks from the template

Start from `${CLAUDE_PLUGIN_ROOT}/templates/deck.html.tmpl` (or
`.pov/deck.html.tmpl` in the working directory, or `POV_DECK_TEMPLATE_PATH`,
in the same precedence as the one-pager's template). Write
`deck-internal.html` and `deck-external.html`:

- Copy everything up to `</head>` verbatim. Change only the two colour values
  in `<style id="parties">`.
- Compose the slides from the template's layouts, following the spine in
  `closing-the-loop.md`. About ten slides each. Delete unused layouts.
- Ids `s1` to `sN` in order, and slide numbers `1 / N` to `N / N`.
- **Internal:** keep the classification line on the title slide and the
  `RED HAT INTERNAL` banner on every slide. Unverified claims appear as
  questions.
- **External:** remove the classification line and every banner. Only ✅
  claims that are not internal-only. The same loop, with the evidence of the
  gap taken out; not a redacted copy of the internal deck.
- Keep the `<script>` at the end of the template.

## D5. Render

Find Chrome as SKILL.md step 6 does, then from the `deck/` folder, for each
deck (`internal`, `external`):

```bash
D=internal   # then: D=external
N=$(grep -oE 'class="slide[^"]*" id="s[0-9]+"' deck-$D.html | wc -l | tr -d ' ')
# Overflow: the template's script marks slides that do not fit.
"$CHROME" --headless --virtual-time-budget=8000 --dump-dom "file://$PWD/deck-$D.html" > dom-$D.html 2>/dev/null
grep -c 'data-checked="true"' dom-$D.html            # must be 1, or the check did not run
grep -oE 'id="s[0-9]+"[^>]*data-(overflow|tight)="[^"]*"' dom-$D.html   # must print nothing
# One PNG per slide, 5760 x 3240
mkdir -p $D-slides
for i in $(seq 1 $N); do
  "$CHROME" --headless --hide-scrollbars --window-size=1920,1080 --force-device-scale-factor=3 \
    --virtual-time-budget=8000 --screenshot="$D-slides/slide_$(printf %02d $i).png" "file://$PWD/deck-$D.html#s$i" >/dev/null 2>&1
done
# PDF, one page per slide
"$CHROME" --headless --no-pdf-header-footer --virtual-time-budget=8000 --print-to-pdf=deck-$D.pdf "file://$PWD/deck-$D.html" >/dev/null 2>&1
perl -0777 -ne 'print scalar(() = /\/Type\s*\/Page(?![sA-Za-z])/g), "\n"' deck-$D.pdf   # must equal N
```

**Believe the files, not Chrome's exit status**, as in step 6.

Then the PowerPoint file, if `python-pptx` is installed
(`python3 -c 'import pptx'`). If it is not, say so, give the user
`python3 -m pip install --user python-pptx`, and skip this step. **Do not
install packages yourself.**

```bash
python3 - "$D" <<'PY'
import glob, sys
from pptx import Presentation
from pptx.util import Inches, Emu
from pptx.dml.color import RGBColor
d = sys.argv[1]
prs = Presentation()
prs.slide_width, prs.slide_height = Inches(13.333), Inches(7.5)
for png in sorted(glob.glob(f"{d}-slides/slide_*.png")):
    s = prs.slides.add_slide(prs.slide_layouts[6])
    s.background.fill.solid(); s.background.fill.fore_color.rgb = RGBColor(0x15, 0x15, 0x15)
    s.shapes.add_picture(png, Emu(0), Emu(0), prs.slide_width, prs.slide_height)
prs.save(f"deck-{d}.pptx")
print(f"deck-{d}.pptx: {len(prs.slides)} slides")
PY
```

**Look at every PNG.** Not a sample. Fix anything clipped, crowded or
unreadable in the HTML and re-render.

## D6. Check

**MACHINE**, recorded verbatim in the report:

```bash
style() { perl -0777 -ne 's/<!--.*?-->//gs; print $1 if /(<style.*?<\/style>)/s' "$1"; }
T="${CLAUDE_PLUGIN_ROOT}/templates/deck.html.tmpl"
for D in internal external; do
  [ "$(style deck-$D.html)" = "$(style "$T")" ] && echo "$D: stylesheet identical" || echo "$D: STYLESHEET CHANGED"
  perl -0777 -pe 's/<!--.*?-->//gs' deck-$D.html | grep -o '{{[A-Z_]*}}' | sort -u   # must print nothing
  grep -oE '<div class="slide-number">[^<]*' deck-$D.html | sed 's/.*>//' | tr '\n' ' '; echo
  ls $D-slides/*.png | wc -l
done
grep -c 'class="conf"' deck-internal.html                                    # N - 1 (every slide but the title)
grep -ciE 'class="(conf|classification)"|RED HAT INTERNAL' deck-external.html  # must be 0
```

**JUDGMENT goes to a separate reviewer**, as in standalone step S5. Give it
only: the two deck HTML files, the PNG folders, `CLAIMS-LEDGER.md`, the
user's material, and `closing-the-loop.md`. Not the narrative, your notes or
this conversation. Ask it for a verdict and evidence on each of:

1. Every statement in the external deck is ✅ in the ledger. List each one
   that is not.
2. No internal-only claim appears in the external deck.
3. Every unverified claim in the internal deck is phrased as a question.
4. The thesis is a gap in the account's own published position, and their
   own words are quoted.
5. The ask is one step inside a process they already run.
6. The next step is a test that produces one number, with what it measures,
   what each side supplies, and what each outcome means.
7. The external deck argues the same loop as the internal one, not a
   different pitch.
8. No unverified superlative ("almost nobody", "no competitor has").

Stop after three reviewer passes, as in S5, and hand what still fails to a
human with the exact change.

## D7. Write the files and report

All in `pov-out/<customer-slug>/deck/`:

| Path | What |
|---|---|
| `CLAIMS-LEDGER.md` | D2 |
| `NARRATIVE.md` | D3 |
| `deck-internal.html`, `deck-external.html` | the decks, the source of truth |
| `internal-slides/`, `external-slides/` | 5760 x 3240 PNGs |
| `deck-internal.pdf`, `deck-external.pdf` | one page per slide |
| `deck-internal.pptx`, `deck-external.pptx` | when python-pptx is installed |
| `deck-report.md` | the report |

`deck-report.md`, and the same summary in your reply:

1. The mode line and `Format: deck`. In standalone mode, the not-comparable
   sentence from S6.
2. Each MACHINE check, output verbatim, pass or fail.
3. The reviewer's verdicts, verbatim.
4. What was cut from the external deck, from the narrative.
5. Gaps and open questions for the account team.
6. Where the files are, and how to get the PPTX into Google Slides: upload it
   to Drive and open it with Google Slides. To keep a link someone already
   has, update that file in place instead of uploading a new one.

Nothing leaves the machine. Do not send anything.
