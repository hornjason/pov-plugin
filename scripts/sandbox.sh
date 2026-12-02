#!/usr/bin/env bash
# A fresh sandbox, every run, that gets what a colleague with no dashboard gets.
#
#   scripts/sandbox.sh                                   # this checkout, fictional notes
#   scripts/sandbox.sh --material ~/accounts/acme/ --customer "Acme Corp"
#   scripts/sandbox.sh --source hornjason/pov-plugin     # what GitHub serves today
#   scripts/sandbox.sh --format deck                     # closing-the-loop decks
#
# Each run:
#   1. makes a new temporary folder, with an empty Claude Code config inside it
#      (none of your plugins, settings, memory or skills);
#   2. installs the plugin from the marketplace, the way a colleague would;
#   3. points the skill at an address no dashboard answers on;
#   4. copies the material you name into the run, and runs one POV headless;
#   5. checks what came out, and exits non-zero if any check fails.
#
# It uses whatever model access your shell already has. It is a development
# tool: the plugin never runs it, and installing the plugin does not run it.
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SOURCE="$REPO_ROOT"
CUSTOMER="Northwind Logistics"
INTENT=""
INSTALL_ONLY=0
FORMAT="one-pager"
MATERIAL=()

usage() {
  cat <<'USAGE'
Usage: scripts/sandbox.sh [options]

  --source <path|owner/repo>  marketplace to install from (default: this checkout)
  --material <path>           a file or folder of account material; repeatable
                              (default: test/fixtures/standalone/northwind-notes.md)
  --customer <name>           the account (default: Northwind Logistics)
  --intent <text>             what the POV should argue, if the material does not say
  --format <one-pager|deck>   which POV format to build (default: one-pager)
  --install-only              install and check the install, but do not run a POV
  -h, --help                  this text
USAGE
}

while [ $# -gt 0 ]; do
  case "$1" in
    --source) SOURCE="$2"; shift 2 ;;
    --material) MATERIAL+=("$2"); shift 2 ;;
    --customer) CUSTOMER="$2"; shift 2 ;;
    --intent) INTENT="$2"; shift 2 ;;
    --format) FORMAT="$2"; shift 2 ;;
    --install-only) INSTALL_ONLY=1; shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "unknown option: $1" >&2; usage >&2; exit 2 ;;
  esac
done
case "$FORMAT" in one-pager|deck) ;; *) echo "REFUSED: --format must be one-pager or deck" >&2; exit 2 ;; esac
if [ ${#MATERIAL[@]} -eq 0 ]; then
  MATERIAL=("$REPO_ROOT/test/fixtures/standalone/northwind-notes.md")
fi

command -v claude >/dev/null || { echo "REFUSED: no claude command on PATH" >&2; exit 2; }
for m in "${MATERIAL[@]}"; do
  [ -e "$m" ] || { echo "REFUSED: material not found: $m" >&2; exit 2; }
done

# ── 1. A new folder and an empty config ─────────────────────────────────────
SANDBOX="$(mktemp -d "${TMPDIR:-/tmp}/pov-sandbox.XXXXXX")"
SANDBOX="$(cd "$SANDBOX" && pwd -P)"
WORK="$SANDBOX/work"
mkdir -p "$WORK/material" "$SANDBOX/config"

# Claude Code reads CLAUDE.md from every folder above the working directory.
# One above the sandbox would carry your instructions into a run that is meant
# to have none, so that is a refusal, not a warning.
d="$WORK"
while [ "$d" != "/" ]; do
  d="$(dirname "$d")"
  if [ -f "$d/CLAUDE.md" ] || [ -f "$d/.claude/CLAUDE.md" ]; then
    echo "REFUSED: $d holds a CLAUDE.md, so the sandbox would not start clean. Set TMPDIR elsewhere." >&2
    exit 2
  fi
done

export CLAUDE_CONFIG_DIR="$SANDBOX/config"
# Drop the variables that tie a process to a running Claude Code session, so a
# sandbox started from inside one behaves like a fresh terminal. Model access
# variables are left exactly as you have them.
for v in $(env | cut -d= -f1 | grep -E '^(CLAUDECODE|CLAUDE_PID|CLAUDE_JOB_DIR|CLAUDE_CODE_(SESSION|CHILD|MESSAGING|ENTRYPOINT|AGENT|EXECPATH)[A-Z_]*)$' || true); do
  unset "$v"
done

# ── 3. No dashboard ─────────────────────────────────────────────────────────
# The skill uses POV_DASHBOARD_URL as given and probes nothing else, so an
# address nothing listens on means no dashboard, even on a machine running one.
export POV_DASHBOARD_URL="http://127.0.0.1:9"
if curl -s -m 2 -o /dev/null "$POV_DASHBOARD_URL/api/accounts"; then
  echo "REFUSED: something answered on $POV_DASHBOARD_URL, so this would not be a no-dashboard run" >&2
  exit 2
fi

echo "sandbox:  $SANDBOX"
echo "source:   $SOURCE"
echo "customer: $CUSTOMER"
echo "format:   $FORMAT"

RESULTS=()
FAILED=0
check() { # check <name> <ok:0|1> <detail>
  if [ "$2" = 0 ]; then RESULTS+=("PASS  $1  $3"); else RESULTS+=("FAIL  $1  $3"); FAILED=1; fi
}
report() {
  echo
  printf '%s\n' "${RESULTS[@]}"
  echo
  echo "Everything from this run is in: $SANDBOX"
  [ "$FAILED" = 0 ] && echo "RESULT: PASS" || echo "RESULT: FAIL"
  exit "$FAILED"
}

# ── 2. Install, the way a colleague does ────────────────────────────────────
# Plugins that ship inside Claude Code itself (`name@builtin`) are part of what
# every colleague gets, so they are the baseline, not a leak.
installed() { grep -oE '[A-Za-z0-9._-]+@[A-Za-z0-9._-]+' | grep -v '@builtin$' || true; }
before="$(claude plugin list 2>&1 || true)"
if [ -n "$(echo "$before" | installed)" ]; then
  check "empty config" 1 "plugins were already installed before the run"
else
  check "empty config" 0 "no plugins before install"
fi
(cd "$WORK" && claude plugin marketplace add "$SOURCE" && claude plugin install pov@pov-marketplace) \
  >"$SANDBOX/install.log" 2>&1 || true
after="$(claude plugin list 2>&1 || true)"
echo "$after" >>"$SANDBOX/install.log"
if echo "$after" | grep -q 'pov@pov-marketplace'; then
  check "install" 0 "pov@pov-marketplace installed into the empty config"
else
  check "install" 1 "not installed; see $SANDBOX/install.log"
  report
fi
others="$(echo "$after" | installed | grep -v '^pov@pov-marketplace$' || true)"
if [ -z "$others" ]; then
  check "only this plugin" 0 "nothing else installed"
else
  check "only this plugin" 1 "also installed: $(echo $others)"
fi

[ "$INSTALL_ONLY" = 1 ] && report

# ── 4. Material in, one POV out ─────────────────────────────────────────────
for m in "${MATERIAL[@]}"; do cp -R "$m" "$WORK/material/"; done

if [ "$FORMAT" = deck ]; then
  PROMPT="Build a closing-the-loop deck POV, internal and external, for $CUSTOMER using the account material in ./material/."
else
  PROMPT="Run a POV for $CUSTOMER using the account material in ./material/."
fi
[ -n "$INTENT" ] && PROMPT="$PROMPT The point of view to argue: $INTENT."
PROMPT="$PROMPT This run is unattended: do not ask questions. Where something is missing, make the most reasonable assumption, record it in the report, and continue."

echo "running:  claude -p (this takes several minutes; log: $SANDBOX/run.log)"
(cd "$WORK" && claude -p "$PROMPT" \
  --permission-mode acceptEdits \
  --allowedTools Bash Read Write Edit Glob Grep WebSearch WebFetch Agent Task Skill \
  >"$SANDBOX/run.log" 2>&1) || check "run" 1 "claude exited non-zero; see $SANDBOX/run.log"

# ── 5. What came out ────────────────────────────────────────────────────────
OUT=""
for d in "$WORK"/pov-out/*/; do [ -d "$d" ] && OUT="${d%/}" && break; done
if [ -z "$OUT" ]; then
  check "output folder" 1 "no pov-out/<customer>/ folder was written"
  report
fi
check "output folder" 0 "${OUT#$WORK/}"

style() { perl -0777 -ne 's/<!--.*?-->//gs; print $1 if /(<style.*?<\/style>)/s' "$1"; }
unfilled() { perl -0777 -pe 's/<!--.*?-->//gs' "$1" | grep -o '{{[A-Z_]*}}' | sort -u | tr '\n' ' ' || true; }
pdf_pages() { perl -0777 -ne 'print scalar(() = /\/Type\s*\/Page(?![sA-Za-z])/g)' "$1"; }

# ── 5a. Deck format ─────────────────────────────────────────────────────────
if [ "$FORMAT" = deck ]; then
  DECK="$OUT/deck"
  if [ ! -d "$DECK" ]; then
    check "deck folder" 1 "no deck/ folder in ${OUT#$WORK/}"
    report
  fi
  DTEMPLATE="$SOURCE/templates/deck.html.tmpl"
  [ -f "$DTEMPLATE" ] || DTEMPLATE="$(find "$CLAUDE_CONFIG_DIR" -path '*pov*' -name deck.html.tmpl 2>/dev/null | head -1)"
  has_pptx=0; python3 -c 'import pptx' 2>/dev/null && has_pptx=1
  for D in internal external; do
    H="$DECK/deck-$D.html"
    if [ ! -f "$H" ]; then check "$D deck" 1 "deck-$D.html missing"; continue; fi
    n="$(grep -oE 'class="slide[^"]*" id="s[0-9]+"' "$H" | wc -l | tr -d ' ')"
    [ "$n" -ge 6 ] && check "$D slides" 0 "$n slides" || check "$D slides" 1 "only $n slides"
    if [ -n "$DTEMPLATE" ] && [ -n "$(style "$DTEMPLATE")" ] && [ "$(style "$H")" = "$(style "$DTEMPLATE")" ]; then
      check "$D template" 0 "stylesheet byte-identical to the shipped deck template"
    else
      check "$D template" 1 "stylesheet differs from the shipped deck template (or no template found)"
    fi
    left="$(unfilled "$H")"
    [ -z "$left" ] && check "$D placeholders" 0 "every placeholder filled" || check "$D placeholders" 1 "unfilled: $left"
    pngs="$(ls "$DECK/$D-slides/"*.png 2>/dev/null | wc -l | tr -d ' ')"
    first="$(ls "$DECK/$D-slides/"*.png 2>/dev/null | head -1)"
    dims="$( [ -n "$first" ] && file "$first" | grep -oE '[0-9]+ x [0-9]+' | head -1 )"
    if [ "$pngs" = "$n" ] && [ "$dims" = "5760 x 3240" ]; then
      check "$D PNGs" 0 "$pngs PNGs at $dims"
    else
      check "$D PNGs" 1 "$pngs PNGs for $n slides, first is ${dims:-unreadable}"
    fi
    if [ -f "$DECK/deck-$D.pdf" ]; then
      pages="$(pdf_pages "$DECK/deck-$D.pdf")"
      [ "$pages" = "$n" ] && check "$D PDF" 0 "$pages pages, one per slide" || check "$D PDF" 1 "$pages pages for $n slides"
    else
      check "$D PDF" 1 "deck-$D.pdf missing"
    fi
    if [ "$has_pptx" = 1 ]; then
      ps="$(python3 -c 'import sys; from pptx import Presentation; print(len(Presentation(sys.argv[1]).slides))' "$DECK/deck-$D.pptx" 2>/dev/null || echo missing)"
      [ "$ps" = "$n" ] && check "$D PPTX" 0 "$ps slides" || check "$D PPTX" 1 "deck-$D.pptx: $ps (expected $n)"
    else
      check "$D PPTX" 0 "skipped: python-pptx is not installed here"
    fi
  done
  if [ -f "$DECK/deck-internal.html" ]; then
    ni="$(grep -oE 'class="slide[^"]*" id="s[0-9]+"' "$DECK/deck-internal.html" | wc -l | tr -d ' ')"
    nc="$(grep -o 'class="conf"' "$DECK/deck-internal.html" | wc -l | tr -d ' ')"
    [ "$nc" -ge $((ni - 1)) ] && check "internal banner" 0 "$nc of $ni slides marked internal" || check "internal banner" 1 "only $nc of $ni slides marked internal"
  fi
  if [ -f "$DECK/deck-external.html" ]; then
    ne="$(perl -0777 -pe 's/<!--.*?-->//gs' "$DECK/deck-external.html" | grep -ciE 'class="(conf|classification)"|RED HAT INTERNAL' || true)"
    [ "$ne" = 0 ] && check "external clean" 0 "no internal banner or classification" || check "external clean" 1 "$ne internal markings in the external deck"
  fi
  for f in CLAIMS-LEDGER.md NARRATIVE.md; do
    [ -s "$DECK/$f" ] && check "${f%.md}" 0 "$f written" || check "${f%.md}" 1 "$f missing or empty"
  done
  R="$DECK/deck-report.md"
  if [ -f "$R" ]; then
    grep -qi 'format: deck' "$R" && check "report" 0 "deck-report.md says Format: deck" || check "report" 1 "deck-report.md does not say 'Format: deck'"
    grep -qi 'mode: standalone' "$R" && check "mode stated" 0 "says standalone" || check "mode stated" 1 "does not say 'Mode: standalone'"
  else
    check "report" 1 "deck-report.md missing"
  fi
  report
fi

# ── 5b. One-pager format ────────────────────────────────────────────────────

# The template the installed plugin carries: in the checkout for a folder
# source, in the plugin cache for a git one.
TEMPLATE="$SOURCE/templates/one-pager.html.tmpl"
[ -f "$TEMPLATE" ] || TEMPLATE="$(find "$CLAUDE_CONFIG_DIR" -path '*pov*' -name one-pager.html.tmpl 2>/dev/null | head -1)"

HTML="$OUT/one-pager.html"
if [ ! -f "$HTML" ]; then
  check "html" 1 "one-pager.html missing"
else
  style() { perl -0777 -ne 's/<!--.*?-->//gs; print $1 if /(<style.*?<\/style>)/s' "$1"; }
  if [ -n "$TEMPLATE" ] && [ -n "$(style "$TEMPLATE")" ] && [ "$(style "$HTML")" = "$(style "$TEMPLATE")" ]; then
    check "template" 0 "stylesheet byte-identical to the shipped template"
  else
    check "template" 1 "stylesheet differs from the shipped template (or no template found)"
  fi
  # Outside comments only: the template's own instructions say
  # "Replace every {{PLACEHOLDER}}", and a filled page keeps that comment.
  left="$(perl -0777 -pe 's/<!--.*?-->//gs' "$HTML" | grep -o '{{[A-Z_]*}}' | sort -u | tr '\n' ' ' || true)"
  if [ -n "$left" ]; then
    check "placeholders" 1 "unfilled: $left"
  else
    check "placeholders" 0 "every placeholder filled"
  fi
fi

PDF="$OUT/one-pager.pdf"
if [ -f "$PDF" ]; then
  pages="$(perl -0777 -ne 'print scalar(() = /\/Type\s*\/Page(?![sA-Za-z])/g)' "$PDF")"
  [ "$pages" = 1 ] && check "one page" 0 "PDF has 1 page" || check "one page" 1 "PDF has $pages pages"
else
  check "one page" 1 "one-pager.pdf missing"
fi

n_email=0; bad_email=""
for f in "$OUT"/emails/*.txt; do
  [ -f "$f" ] || continue
  n_email=$((n_email + 1))
  head -1 "$f" | grep -q '^Subject:' || bad_email="$bad_email $(basename "$f")"
done
if [ "$n_email" -gt 0 ] && [ -z "$bad_email" ]; then
  check "emails" 0 "$n_email email file(s), each opening with a Subject line"
else
  check "emails" 1 "$n_email email file(s); without a Subject line:${bad_email:- none}"
fi

n_research="$(find "$OUT/research" -type f 2>/dev/null | wc -l | tr -d ' ')"
[ "$n_research" -gt 0 ] && check "research" 0 "$n_research file(s) in research/" || check "research" 1 "research/ is empty or missing"

REPORT="$OUT/score-report.md"
if [ -f "$REPORT" ]; then
  grep -qi 'mode: standalone' "$REPORT" && check "mode stated" 0 "score report says standalone" \
    || check "mode stated" 1 "score report does not say 'Mode: standalone'"
  grep -qi 'not comparable' "$REPORT" && check "not comparable" 0 "says it is not comparable to a dashboard score" \
    || check "not comparable" 1 "missing the not-comparable statement"
  grep -qi 'unmeasured' "$REPORT" && check "unmeasured" 0 "names unmeasured criteria" \
    || check "unmeasured" 1 "names no unmeasured criteria"
else
  check "score report" 1 "score-report.md missing"
fi

report
