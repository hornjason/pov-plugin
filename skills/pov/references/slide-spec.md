---
doc-type: reference
status: active
owner: jason
updated: 2026-12-02
---

# Slide spec

Sizes, colours and rules for decks built from `templates/deck.html.tmpl`.
Derived from the decks that produced the format. The template already
implements all of this; read it when composing a slide the layouts do not
cover, or when a slide will not fit.

## Pipeline

```
deck HTML ─► one PNG per slide (headless Chrome, 3x) ─► PPTX (full-bleed images)
         └─► PDF, one page per slide (headless Chrome print)
```

1. **The HTML is the source of truth.** Every content or style change is made
   there and re-rendered. Never edit the PNGs, the PDF or the PPTX.
2. **PNGs** are 5760 x 3240: a 1920 x 1080 viewport at device scale factor 3.
3. **The PPTX** is 16:9 (13.333" x 7.5"), one full-bleed PNG per slide.
4. **Google Slides:** upload the PPTX to Drive and open it with Google Slides,
   or convert on upload. To keep a link someone already has, update the
   existing file in place rather than creating a new one.

**Why 3x:** Google Slides re-compresses images on PPTX import. Starting at 3x
keeps body text sharp after compression; 2x blurs it.

## Font size minimums

CSS `px` in the 1920 x 1080 viewport; about 1:1 with PowerPoint points.

| Element | Minimum px | Notes |
|---|---|---|
| Title slide h1 | 72-80 | Red Hat Display 900 |
| Slide h1 | 56-60 | Red Hat Display 900 |
| Card / section title | 27-32 | Red Hat Display 700 |
| Body text, bullets | 24-26 | Red Hat Text 400-500 |
| Card descriptions | 22-24 | `#f0f0f0`, line-height 1.4-1.5 |
| Subtitles | 26-28 | `#c0c2c5` |
| Labels, tags, kickers | 18-20 | uppercase, letter-spacing 1.2-2px |
| Source citations | 18 | italic gray, the absolute minimum |
| Slide number, brand strip, banner | 18 | |

**Nothing below 18px.** If it is not worth reading at 18px, remove it from the
slide.

## Colour

Red Hat brand, as the template defines it:

```
--rh-red #EE0000   --rh-black #151515   --rh-gray-900 #1a1a1a
--rh-gray-500 #c0c2c5   --rh-gray-300 #f0f0f0   --rh-white #ffffff
--rh-teal #009596   --rh-purple #5e40be   --rh-green #3e8635   --rh-amber #f5a623
```

- Backgrounds alternate between `#1a1a1a` (`.slide`) and `#151515` (`.slide.alt`).
- The title slide uses the red-black gradient.
- **Party colours** (`--party-a`, `--party-b`) live in the template's second
  `<style id="parties">` block. Set them to the other parties' brand colours.
  They colour the brand strip, badges, kickers, party cards, steps and chips.

### Product chips

| Product | Class | Colour |
|---|---|---|
| OpenShift | `.chip-openshift` | blue |
| OpenShift AI | `.chip-openshift-ai` | teal |
| Ansible Automation Platform | `.chip-aap` | orange |
| Lightspeed | `.chip-lightspeed` | purple |
| Red Hat AI | `.chip-rhai` | red |
| RHEL | `.chip-rhel` | green |
| Other parties' products | `.chip-a`, `.chip-b` | party colour |

## Layout rules

- Content width 1500-1600px of 1920 (the `.wrap`). Narrower looks like it is
  floating once it is in Google Slides.
- Card padding at least 32px.
- Keep at least 60px between the content and the top edge (the brand strip
  lives there) and 52px at the bottom (slide number and banner). The overflow
  check reports a slide that breaks either as `data-tight`.
- One idea per slide. A slide that needs a second callout to make its point
  usually wants to be two slides.

## Quality check before a deck is ready

- [ ] Every slide looked at, as a rendered PNG, not a sample.
- [ ] No overflow and no tight slides in the overflow check.
- [ ] Nothing below 18px; body text 24px or more.
- [ ] PNGs are 5760 x 3240.
- [ ] Brand strip and slide numbers visible, not dominant; numbers run 1..N.
- [ ] Internal deck: classification line on the title and `RED HAT INTERNAL`
      on every slide. External deck: neither.
