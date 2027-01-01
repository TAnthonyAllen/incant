#!/bin/sh
export INCANT_NOVIEW=1   # SEQ 686: show never opens a viewer from a script of Clod's
#  FORMS POP -- the drawing surface.  Run from the Groups directory:
#      sh genLadder/formsPop.sh
#
#  WHY THIS EXISTS, and it is not tidiness. dsFill/dsFillJ were fixtures with NO
#  HARNESS -- forms was the only arc without a pop.sh. Nothing regression-checked
#  `displayFill` when the next drawing command landed, which is the difference
#  between adding a command and adding one WITHOUT SILENTLY BREAKING THE LAST
#  ONE. Every later command adds its rows here; that is the deal.
#
#  ⚠ ASSERTS PIXELS, NOT EXIT STATUS. A drawing POP that checks exit 0 checks
#  that nothing crashed, which is not the same as anything being drawn. Every
#  row below compares an RGBA quadruple read back out of the bitmap.
#
#  ⚠ AND EVERY ZERO-EXPECTING ROW HAS A NON-ZERO SIBLING. `r0 g0 b0 a0` is what
#  an undrawn bitmap gives, so a before-row alone distinguishes nothing; it earns
#  its place only against the after-row beside it.
#
#  ⚠ $? IS TAKEN DIRECTLY, NEVER THROUGH A PIPE -- ${PIPESTATUS[0]} is silently
#  empty in zsh and reports every run as passing.
#
#  ⚠ EVERY HELPER THIS FILE CALLS IS DEFINED IN THIS FILE, and the foot
#  certifies ITSELF: a run that records zero green checks FAILS, because a
#  vanished helper set cannot satisfy it. Third instance of copy-the-idiom-lose-
#  the-helper in this tree; the structural answer is a harness that checks its
#  own pulse.

B=${INCANT:-$HOME/bin/incant}

#  ip <name> -- resolve a fixture NAME to its path, so the incant/ layout can change
#  without touching a single row label. Falls back to incant/<name> so an unknown name
#  still produces the old error rather than an empty path.
ip () {
    for _d in incant incant/pop incant/pop/jit incant/fixits; do
        [ -f "$_d/$1" ] && { printf '%s\n' "$_d/$1"; return; }
    done
    #  missingFixtureLoud (joined the seal 2026-11-07): a name that resolves nowhere FAILS BY NAME, as pop.sh's does
    printf '  FAIL  fixture MISSING: %s -- not in incant, incant/pop, incant/pop/jit, incant/fixits\n' "$1" >&2
    mkdir -p "$T" && : > "$T/.missingFixture.$1"
    printf '%s\n' "incant/$1"
}

T=${TMPDIR:-/tmp}/formspop.$$
mkdir -p "$T"
fail=0
green=0

check () {                      # check <name> <expected-exit> <actual-exit>
    if [ "$2" = "$3" ]; then echo "  ok    $1"; green=$((green+1))
    else echo "  FAIL  $1 (exit $3)"; fail=1; fi
}
sentinel () {                   # sentinel <name> <file> <text>
    if grep -qF "$3" "$2"; then echo "  ok    $1"; green=$((green+1))
    else echo "  FAIL  $1 -- THE RUN TRUNCATED. A statement stopped parsing and"
         echo "        every statement after it was silently dropped, at exit 0."; fail=1; fi
}
#  pixel <name> <file> <occurrence> <node> <expected "r# g# b# a#">
#  Reads the Nth pixelAt line for that node and compares the whole quadruple.
pixel () {
    _got=$(grep -F "=== pixelAt $4 " "$2" | sed -n "$3p" | sed 's/.*= //; s/ ===.*//')
    if [ -z "$_got" ]; then
        echo "  FAIL  $1 -- NO pixelAt line $3 for $4 at all (the read never ran)"; fail=1
    elif [ "$_got" = "$5" ]; then echo "  ok    $1 ($_got)"; green=$((green+1))
    else echo "  FAIL  $1 -- got [$_got] want [$5]"; fail=1; fi
}
#  _ofeq / fdRow -- pop.sh's two row helpers, carried with the drawing rows that moved here (2026-11-07). fdRow pins today's
#  value beside the intended one: green when they agree, "born red" while today still reads the pinned value.
_ofeq () { if [ "$2" = "$3" ]; then echo "  ok    $1 = [$3]"; green=$((green+1)); else echo "  FAIL  $1 -- got [$2] want [$3]"; fail=1; fi; }
#  ⚑ THE EXIT-4 RE-PIN, SEQ 875 (Tony's rulings of 2026-12-11 10:28 to 10:31; his order of 2026-12-12 15:23): a run that reaches its end with a
#  refusal anywhere in it exits 4 (3 abandoned, 2 could not open, 0 clean). ONE RULE re-pinned the 15 rows here that pinned exit 0 on a run
#  that refuses on purpose: the 0 became 4, nothing else. The rule and its count for the fleet are in genLadder/pop.sh, at its _xw.
#  _xw <id> <ids...>: where one row line serves several fixtures, those whose run refuses on purpose are named in the row: 4 for them, 0 for the rest.
#  ⚑ THE KANT-REFUSAL RE-PIN, SEQ 926 (Tony's ruling of 2026-12-20 16:21: every refusal exits 4 and reads the same; stroke 1, the refusals written
#  in kant). utilities' fifty "<action>: REFUSING <field> -- <why>" lines read REFUSED <field> -- <why> (<action>), so kantsDoor hears them and
#  the run exits 4. ONE RULE re-pinned the rows here: a pinned exit 0 on a run with a kant-written refusal became 4, and a pinned refusal text
#  took the new pattern; nothing else. _krx names the fixtures whose run now refuses, for the rows one line serves several fixtures with.
#  ⚑ THE ENGINE-REFUSAL RE-PIN, SEQ 927 (the same ruling, stroke 2: the engine's own lines, the drawing floor in GroupDraw.twk and the window host in
#  guiHost.mm). Every "<action>: REFUSING <field> -- <why>" line there goes through one say, refusedSay, and reads REFUSED <field> -- <why> (<action>),
#  noted as refuse() notes, so the run exits 4; a line that refuses a value and draws on counts. THE SAME ONE RULE re-pinned the rows here: a pinned
#  exit 0 on a run with an engine refusal became 4 (dsFill, textT, textTopT, pictureKeptT and its control, imageT, roundedT, opacityT, windowDrawT,
#  windowResizeT, windowOwnerT), and a pinned text took the pattern, its action last: "^X: REFUSING f -- why" reads "^REFUSED f -- why.* (X)$".
#  Three lines put the field first where they did not: f's align=v, f's valign=v and f's fit=v read "f -- its align=v ..."; windowEdit's
#  "form field -- why" reads "field -- in form why".
_krx="cardsT clickT formNestT lookT looksByNameT pourEmptyT pourMembersT pourWriteT reframeT rowRecordT runLookT showPathsT styleScopeT tabClickT textT textTopT windowEditT windowOkT windowPopupT"
_xw () { _xwi="$1"; shift; for _xwj in "$@"; do if [ "$_xwi" = "$_xwj" ]; then echo 4; return; fi; done; echo 0; }
fdRow () {
    if [ "$2" = "$4" ]; then echo "  ok    $1 = [$2]"; green=$((green+1))
    elif [ "$2" = "$3" ]; then echo "  FAIL  $1 born red (SEQ 345): today [$2], intended [$4]"; fail=1
    else echo "  FAIL  $1 MOVED: reads [$2], pinned today [$3], intended [$4]"; fail=1; fi
}
hasmark () {                    # hasmark <name> <file> <text>
    if grep -qF "$3" "$2"; then echo "  ok    $1"; green=$((green+1))
    else echo "  FAIL  $1 -- marker '$3' absent"; fail=1; fi
}

POPCAP=${POPCAP:-90}
_cap () {
    _p=$!
    { ( sleep "$POPCAP"; kill -9 $_p 2>/dev/null ) >/dev/null 2>&1 & } 2>/dev/null
    _w=$!
    wait $_p; _ec=$?
    { kill $_w 2>/dev/null; wait $_w 2>/dev/null; } 2>/dev/null
    if [ $_ec = 137 ]; then
        echo "  FAIL  $1 TIMED OUT after ${POPCAP}s -- KILLED, not failed. Its"
        echo "        capture is TRUNCATED, so every row below would name the"
        echo "        wrong thing. Fix the hang first."
        fail=1; return 124
    fi
    return $_ec
}
run2 () { $B "$(ip "$1")" > "$2" 2> "$3" & _cap "$1"; }

#  RULE H1 -- a harness echoes the binary it is testing, FIRST. A stale binary
#  does not fail as a diff, it hangs.
echo "  bin   $B"
if [ -e "$B" ]; then
    echo "  bin   $(wc -c < "$B" | tr -d ' ') bytes  $(date -r "$B" '+%b %e %H:%M')"
else echo "  FAIL  binary $B DOES NOT EXIST"; fail=1; fi
echo ""

echo "-- displayFill, INTERPRETED (dsFill)."
run2 dsFill "$T/f.o" "$T/f.e"
check    "dsFill runs" 4 $?
sentinel "dsFill sentinel (no truncation)" "$T/f.o" "DSFILL SENTINEL"
pixel "before the fill -- an undrawn bitmap"   "$T/f.o" 1 dsCanvas "r0 g0 b0 a0"
pixel "after the fill -- red through the style" "$T/f.o" 2 dsCanvas "r255 g0 b0 a255"

echo "-- SEAM 3 IS A NAMED-COMPONENT READ (SG). The H7 control."
#  A style carrying strokeColor and NO fillColor. If seam 3 read the style's own
#  text -- the degenerate slot this replaced -- or took whatever component it
#  found, this would fill anyway and the conversion would be asserted by nothing.
pixel   "no fill -> nothing drawn" "$T/f.o" 1 dsNoFill "r0 g0 b0 a0"
#  RE-PINNED 2026-11-14 (SEQ 657, F-156): the wording, with the floor's style read gone
hasmark "no fill -> REFUSES BY NAME" "$T/f.e" \
        "REFUSED dsNoFill -- it names no fill (displayFill)"

echo "-- displayFill, JITTED (dsFillJ). Compiled once, fired twice."
run2 dsFillJ "$T/j.o" "$T/j.e"
check    "dsFillJ runs" 0 $?
sentinel "dsFillJ sentinel (no truncation)" "$T/j.o" "DSFILLJ SENTINEL"
#  ROUTING FIRST (bear-trap #25): testing() routes by isCoded, and an interpreted
#  run consumes it -- after which testing() silently falls to jitRunIfTest, the
#  control-flow smoke test, and measures THE WRONG ENGINE at exit 0.
hasmark "entered jitRunAction, not jitRunIfTest" "$T/j.o" \
        "=== jitRunAction: entering on djFill ==="
pixel "before any fill"                        "$T/j.o" 1 djCanvas "r0 g0 b0 a0"
pixel "fire 1 -- compiled, fill from djStyle"  "$T/j.o" 2 djCanvas "r255 g0 b0 a255"
#  ⚠ THE PROOF. Under jitting the interpreter runs the body FOR REAL at emit
#  time, so a correct pixel after one fire proves nothing -- the emit-time pass
#  could have painted it. Fire 2 recompiles NOTHING and the STYLE NODE was
#  swapped after emission. If the pixel tracks it, the fill ran from compiled
#  code. The two fires want DIFFERENT ANSWERS, not merely different inputs.
pixel "fire 2 -- NO recompile, fill rewritten" "$T/j.o" 3 djCanvas "r0 g128 b128 a255"
#  H4: presence-with-value. Asserting "no degrade message appeared" would go
#  green the day the message is deleted.
#  RED SINCE 2026-10-19, KNOWN REGRESSION, docs/fixIts.md F-149: SEQ 384's jitOpEmits admits only jitTrace among
#  commands, so displayFill's own emitter is never reached and the call runs at run time (degrade count 1).
hasmark "degrade count 0 (nothing fell through to emit-time)" "$T/j.o" \
        "jitDegrade count = 0"
hasmark "exactly one compile across both fires" "$T/j.o" "jitCompile count = 1"

echo ""
echo "-- the page: step 1 toward the first PDF (moved from pop.sh, 2026-11-07, Tony: drawing rows live here)."
#  ⚑ fillPageT -- step 1 toward the first PDF (Tony, 2026-11-07, SEQ ___ R1): the top field opens one context; fill draws into it at
#  page coordinates for the top and every child; the y flip is set once, on the top context. PINNED BEFORE THE BUILD, born red.
#  FP-5 and FP-6 are a pair on one field: with the flip removed they swap. The refusal count sits beside the child pixels.
_fpF=$(ip fillPageT)
perl -e 'alarm 20; exec @ARGV' "$B" "$_fpF" > "$T/fp.o" 2> "$T/fp.e"; _fpx=$?
_fpp () { grep -h '^=== pixelAt '"$1"' ' "$T/fp.o" "$T/fp.e" 2>/dev/null | sed 's/.*= \(r[0-9]* g[0-9]* b[0-9]* a[0-9]*\) ===.*/\1/' | tr '\n' '/'; }
_ofeq "fillPageT exit / sentinel" "$_fpx $(grep -c '^FILLPAGE SENTINEL' "$T/fp.e")" "0 1"
fdRow "fillPageT FP-1 firstLight at (300,450) paints wall at its own top-left, page (5,5)" "$(_fpp firstLight)" "r0 g0 b0 a0/" "r247 g232 b170 a255/"
fdRow "fillPageT FP-2 a child, words, paints white inside its frame, page (5,100)" "$(_fpp words)" "" "r255 g255 b255 a255/"
fdRow "fillPageT FP-3 just above words, page (5,29), reads wall: the child's fill stays inside" "$(_fpp heading)" "" "r247 g232 b170 a255/"
#  RE-AIM SEQ 684 (Tony's settled forms, 2026-11-17): firstLight is 500x600 with inside 60%, so words ends at y=204 (was 164),
#  bar spans y 205..239 (was 165..199) and ok x 440..499 (was 340..399). Rows below that read firstLight's frames are re-aimed by
#  those offsets; the question each asks and its intended value are unchanged unless the row says so.
fdRow "fillPageT FP-4 just below words, page (5,206), reads wall" "$(_fpp bar)" "" "r247 g232 b170 a255/"
fdRow "fillPageT FP-5 the flip: the band at the top of the form paints the top of the bitmap, page (5,2)" "$(_fpp fpBand)" "" "r175 g211 b120 a255/"
fdRow "fillPageT FP-6 the flip's pair: the bottom of the form reads wall, page (5,97)" "$(_fpp fpRest)" "" "r247 g232 b170 a255/"
#  FP-7 (SEQ ___ R0 rider 2): the display is handed down as a property (+<), so the form's definition is unchanged: a child's list length before and after makeDisplay.
_fpl () { grep "^FP LEN $1 " "$T/fp.e" | sed "s/^FP LEN $1 *//" | xargs; }
#  RE-PIN (SEQ 584, an unregistered mover caught at the certificate): R2 gives words align=justify, one more attribute, so its list
#  length is 7, not 6; the row's question -- unchanged across makeDisplay -- still reads equal both sides (7 7).
fdRow "fillPageT FP-7 the handed-down display is a property: words and bar keep their list length across makeDisplay" "$(_fpl words) / $(_fpl bar)" "6 7 / 7 8" "7 7 / 7 7"
fdRow "fillPageT a child takes the top's context: no child refuses no display" "$(grep -c 'REFUSED .* no display' "$T/fp.e")" "2" "0"

echo "-- the draw walk: step 2 toward the first PDF."
#  ⚑ drawWalkT -- step 2 toward the first PDF (Tony, 2026-11-07): utilities' drawWalk, parent before child, fills each field
#  that names a fill and skips the rest. PINNED BEFORE THE BUILD, born red. DW-4 is the depth row; the refusal count is paired with DW-2 and DW-4.
_dwF=$(ip drawWalkT)
perl -e 'alarm 20; exec @ARGV' "$B" "$_dwF" > "$T/dw.o" 2> "$T/dw.e"; _dwx=$?
#  _dwp the FIRST read of a field (DW-1 to DW-4); _dwpr reads N to M of the same field (DW-5, DW-6 read edges after them)
_dwp () { grep -h '^=== pixelAt '"$1"' ' "$T/dw.o" "$T/dw.e" 2>/dev/null | head -1 | sed 's/.*= \(r[0-9]* g[0-9]* b[0-9]* a[0-9]*\) ===.*/\1/' | tr '\n' '/'; }
_dwpr () { grep -h '^=== pixelAt '"$1"' ' "$T/dw.o" "$T/dw.e" 2>/dev/null | sed -n "$2,$3p" | sed 's/.*= \(r[0-9]* g[0-9]* b[0-9]* a[0-9]*\) ===.*/\1/' | tr '\n' '/'; }
_ofeq "drawWalkT exit / sentinel" "$_dwx $(grep -c '^DRAWWALK SENTINEL' "$T/dw.e")" "0 1"
#  RE-PIN (SEQ ___ R1, 2026-11-08): "today" was "" because drawWalkT registered neither makeDisplay nor pixelAt, so no pixel was read at all;
#  with both in incant/setup the display opens and reads empty until drawWalk exists. Intended values unchanged.
#  RE-AIM (SEQ 582, forms step 5, 2026-11-09): text now draws in heading and ok, over (5,15) and (360,180). These rows ask about FILL, so the point
#  moves off the text, to (300,15) and (390,190), where the same fill shows; pinned values unchanged.
fdRow "drawWalkT DW-1 heading has no fill: the top's wall shows, page (450,15)" "$(_dwp heading)" "r0 g0 b0 a0/" "r247 g232 b170 a255/"
fdRow "drawWalkT DW-2 words, depth 1, white, page (5,100)" "$(_dwp words)" "r0 g0 b0 a0/" "r255 g255 b255 a255/"
fdRow "drawWalkT DW-3 space, depth 2, no fill: wall, page (100,220)" "$(_dwp space)" "r0 g0 b0 a0/" "r247 g232 b170 a255/"
fdRow "drawWalkT DW-4 ok, depth 2, lightGreen, page (490,230)" "$(_dwp ok)" "r0 g0 b0 a0/" "r175 g211 b120 a255/"
#  forms step 2 R2 (2026-11-08): the right way up, each side of an edge; a flipped child lands 5 points off and fails a pair
#  BORDERS REGISTERED (forms step 3, before the build): DW-5 and DW-6 move with the border by design -- (5,29) is heading's bottom row,
#  (399,199) and (341,165) lie on ok's edges. Width sits inside the frame (Tony), so nothing outside a field's frame is painted.
#  SEQ 583 (heading 43, colour in firstLight), REGISTERED BEFORE THE FORM CHANGE: DW-5, DW-8, DW-9 (both), PD-3, PD-4 re-aimed to heading's new
#  bottom edge y=42 (they keep asking about heading's border and words' top); DW-6, DW-7, PD-2 move as ok's border turns red (strokeColor:=red).
fdRow "drawWalkT DW-5 words' edges (5,42) (5,44) (5,204) (5,206): heading's bottomBorder, white, white, wall" "$(_dwpr words 2 5)" "r255 g255 b255 a255/r255 g255 b255 a255/r255 g255 b255 a255/r247 g232 b170 a255/" "r0 g0 b0 a255/r255 g255 b255 a255/r255 g255 b255 a255/r247 g232 b170 a255/"
fdRow "drawWalkT DW-6 ok's edges (439,230) (441,230) (499,239) (441,205) (441,204); (499,239) and (441,205) are ok's border, red" "$(_dwpr ok 2 6)" "r247 g232 b170 a255/r175 g211 b120 a255/r0 g0 b0 a255/r0 g0 b0 a255/r255 g255 b255 a255/" "r247 g232 b170 a255/r175 g211 b120 a255/r239 g43 b45 a255/r239 g43 b45 a255/r255 g255 b255 a255/"
_dwcnt () { grep -h '^=== pixelAt '"$1"' ' "$T/dw.o" "$T/dw.e" 2>/dev/null | sed -n "$2,$3p" | grep -c "$4"; }
fdRow "drawWalkT DW-7 ok's plain border, inside / outside: left (440,220) (439,220), top (460,205) (460,204), right (499,220) (498,220), bottom (460,239) (460,238); inside red" "$(_dwpr ok 7 14)" "r0 g0 b0 a255/r247 g232 b170 a255/r0 g0 b0 a255/r255 g255 b255 a255/r0 g0 b0 a255/r175 g211 b120 a255/r0 g0 b0 a255/r175 g211 b120 a255/" "r239 g43 b45 a255/r247 g232 b170 a255/r239 g43 b45 a255/r255 g255 b255 a255/r239 g43 b45 a255/r175 g211 b120 a255/r239 g43 b45 a255/r175 g211 b120 a255/"
fdRow "drawWalkT DW-8 heading's bottomBorder: inside (5,42) black, outside (5,43) white" "$(_dwpr heading 2 3)" "r255 g255 b255 a255/r255 g255 b255 a255/" "r0 g0 b0 a255/r255 g255 b255 a255/"
#  DW-9 RE-AIMED SEQ 684 though it stayed green: its right column and its rows stopped at x=399, inside a heading 500 wide, so the
#  row no longer read heading's right side. Now x 0..499 and x=499: 500 + 42 + 42 = 584 pixels, then 500 on the bottom row.
fdRow "drawWalkT DW-9 heading's other three sides unpainted: pixels not wall / pixels read (top row, left and right columns y 0..41)" "$(_dwcnt heading 4 587 'r247 g232 b170 a255' | awk '{print 584-$1}')/$(grep -h '^=== pixelAt heading ' "$T/dw.o" | sed -n '4,587p' | wc -l | tr -d ' ')" "26/584" "0/584"
fdRow "drawWalkT DW-9 heading's bottom row painted: black pixels / pixels read (y=42, x 0..499)" "$(_dwcnt heading 588 1087 'r0 g0 b0 a255')/$(grep -h '^=== pixelAt heading ' "$T/dw.o" | sed -n '588,1087p' | wc -l | tr -d ' ')" "27/500" "500/500"
fdRow "drawWalkT DW-10 width 3, own strokeColor=blue: left (0..3,10), top (10,0..3) -- three painted, the fourth not" "$(_dwpr dwThick 1 8)" "r255 g255 b255 a255/r255 g255 b255 a255/r255 g255 b255 a255/r255 g255 b255 a255/r255 g255 b255 a255/r255 g255 b255 a255/r255 g255 b255 a255/r255 g255 b255 a255/" "r0 g81 b186 a255/r0 g81 b186 a255/r0 g81 b186 a255/r255 g255 b255 a255/r0 g81 b186 a255/r0 g81 b186 a255/r0 g81 b186 a255/r255 g255 b255 a255/"
fdRow "drawWalkT DW-11 colour from the style (dwSt strokeColor red): (0,5) painted, (1,5) not" "$(_dwpr dwStyled 1 2)" "r255 g255 b255 a255/r255 g255 b255 a255/" "r239 g43 b45 a255/r255 g255 b255 a255/"
_ofeq "drawWalkT DW-12 x past the width refuses by name, and no pixel line for it (ok's reads stay 14)" "$(grep -c '^pixelAt: ok (500,220) OUT OF RANGE' "$T/dw.e") $(grep -h '^=== pixelAt ok ' "$T/dw.o" | wc -l | tr -d ' ')" "1 14"
fdRow "drawWalkT a field with no fill is skipped, not refused: refusals during the walk, beside words' pixel (anti-vacuity)" "$(sed -n '/^DW walk begins/,/^DW walk ends/p' "$T/dw.e" | grep -c 'REFUS') $(_dwp words)" "0 r0 g0 b0 a0/" "0 r255 g255 b255 a255/"

echo "-- the text: forms step 5."
#  ⚑ textT -- forms step 5 (Tony, 2026-11-09, SEQ 582): drawSpans draws a field's own string in its frame, wrapped at word
#  boundaries, not indented, a line that does not fit not drawn, a too-wide word clipped at the frame; font and color resolved
#  in kant (own, style, enclosing field; color falls back to black). REGISTERED ON TRUNK BEFORE THE BUILD: each row pinned at
#  today's value (no text is drawn), the intended beside it. Pixels are read BY COORDINATE (the first read of each point).
_txF=$(ip textT)
perl -e 'alarm 30; exec @ARGV' "$B" "$_txF" > "$T/tx.o" 2> "$T/tx.e"; _txx=$?
#  _txs <file> <tag> <x0> <x1> <y0> <y1> <background "rN gN bN aN"> <count|minx|maxx>: pixels in the box (inclusive) that are not the background
_txs () {
    awk -v tag="$2" -v x0="$3" -v x1="$4" -v y0="$5" -v y1="$6" -v bg="$7" -v mode="$8" '
        $1 == "===" && $2 == "pixelAt" && $3 == tag {
            split($4, c, /[(,)]/); x = c[2] + 0; y = c[3] + 0; k = x "," y
            if (k in seen) next; seen[k] = 1
            if (x < x0 || x > x1 || y < y0 || y > y1) next
            if ($6 " " $7 " " $8 " " $9 == bg) next
            n++; if (mn == "" || x < mn) mn = x; if (mx == "" || x > mx) mx = x }
        END { if (mode == "count") print n + 0; else if (mode == "minx") print (mn == "" ? "none" : mn); else print (mx == "" ? "none" : mx) }' "$1"
}
_txWall="r247 g232 b170 a255"; _txWhite="r255 g255 b255 a255"; _txGreen="r175 g211 b120 a255"; _txBlue="r206 g255 b255 a255"
_txInk () { [ "$1" -gt 0 ] && echo ink || echo none; }
_txClean () { [ "$1" -eq 0 ] && echo clean || echo "ink $1"; }
#  _txHue <file> <tag> <box> <background>: the darkest non-background pixel's strongest channel (r g b), k when its channels are within 40 (grey or black)
_txHue () {
    awk -v tag="$2" -v x0="$3" -v x1="$4" -v y0="$5" -v y1="$6" -v bg="$7" '
        $1 == "===" && $2 == "pixelAt" && $3 == tag {
            split($4, c, /[(,)]/); x = c[2] + 0; y = c[3] + 0; k = x "," y
            if (k in seen) next; seen[k] = 1
            if (x < x0 || x > x1 || y < y0 || y > y1) next
            if ($6 " " $7 " " $8 " " $9 == bg) next
            r = substr($6, 2) + 0; g = substr($7, 2) + 0; b = substr($8, 2) + 0
            if (best == "" || r + g + b < best) { best = r + g + b; R = r; G = g; B = b } }
        END { if (best == "") { print "none"; exit }
              mx = R; if (G > mx) mx = G; if (B > mx) mx = B; mn = R; if (G < mn) mn = G; if (B < mn) mn = B
              if (mx - mn < 40) print "k"; else if (mx == R) print "r"; else if (mx == G) print "g"; else print "b" }' "$1"
}
#  _txFlush <minx line 1> <minx line 2>: both within 2 of each other and at most 7 (the 4-point inset plus a glyph's bearing)
_txFlush () { if [ "$1" = none ] || [ "$2" = none ]; then echo none
    elif [ $(( $1 > $2 ? $1 - $2 : $2 - $1 )) -le 2 ] && [ "$1" -le 7 ] && [ "$2" -le 7 ]; then echo flush; else echo "indent $1 $2"; fi; }
#  _txOrient <top count> <bottom count>: the T of This is upright when its bar (top rows) outweighs its stem (bottom rows)
_txOrient () { if [ "$1" -eq 0 ] && [ "$2" -eq 0 ]; then echo none; elif [ "$1" -gt "$2" ]; then echo upright; elif [ "$1" -lt "$2" ]; then echo flipped; else echo level; fi; }
#  _txClasses <file> <tag>: the six firstLight classes -- heading, words line 1, words line 2, no indent, orientation, ok
_txClasses () {
    echo "$(_txInk $(_txs "$1" "$2" 4 495 18 18 "$_txWall" count)) $(_txInk $(_txs "$1" "$2" 4 203 55 55 "$_txWhite" count)) $(_txInk $(_txs "$1" "$2" 4 203 70 70 "$_txWhite" count)) $(_txFlush $(_txs "$1" "$2" 0 29 49 58 "$_txWhite" minx) $(_txs "$1" "$2" 0 29 64 73 "$_txWhite" minx)) $(_txOrient $(_txs "$1" "$2" 3 12 49 51 "$_txWhite" count) $(_txs "$1" "$2" 3 12 55 57 "$_txWhite" count)) $(_txInk $(_txs "$1" "$2" 442 497 220 220 "$_txGreen" count))"
}
#  _txTrace <tag> <field>: a field of drawSpans's line for that field (font / color / lines / next)
_txTrace () { grep -h "^=== drawSpans $1 " "$T/tx.o" "$T/tx.e" 2>/dev/null | head -1 | sed "s/^=== drawSpans $1 //; s/ ===\$//" | awk -v want="$2" '
    { for (i = 1; i <= NF; i++) { if ($i == "font") f = $(i+1) " " $(i+2) " " $(i+3); if ($i == "color") c = $(i+1) " " $(i+2) " " $(i+3)
      if ($i == "lines") l = $(i+1); if ($i == "next") nx = $(i+1) } }
    END { if (want == "font") print f; else if (want == "color") print c; else if (want == "lines") print l " " nx }'; }
_ofeq "textT exit / sentinel" "$_txx $(grep -c '^TEXTT SENTINEL' "$T/tx.e")" "4 1"
fdRow "textT TX-1 heading's text inks its line: y=18, x 4..495, not wall" "$(_txInk $(_txs "$T/tx.o" firstLight 4 495 18 18 "$_txWall" count))" "none" "ink"
fdRow "textT TX-2 words' first line inks: y=55, x 4..203, not white" "$(_txInk $(_txs "$T/tx.o" firstLight 4 203 55 55 "$_txWhite" count))" "ink" "ink"
fdRow "textT TX-3 WRAP: words' second line inks: y=70, x 4..203" "$(_txInk $(_txs "$T/tx.o" firstLight 4 203 70 70 "$_txWhite" count))" "ink" "ink"
fdRow "textT TX-4 WRAP, no indent: first ink of line 1 (y 49..58) and line 2 (y 64..73) at the same x, within 2, at most 7" "$(_txFlush $(_txs "$T/tx.o" firstLight 0 29 49 58 "$_txWhite" minx) $(_txs "$T/tx.o" firstLight 0 29 64 73 "$_txWhite" minx))" "flush" "flush"
fdRow "textT TX-5 ORIENTATION: the T of This, bar rows y 49..51 outweigh stem rows y 55..57, x 3..12" "$(_txOrient $(_txs "$T/tx.o" firstLight 3 12 49 51 "$_txWhite" count) $(_txs "$T/tx.o" firstLight 3 12 55 57 "$_txWhite" count))" "flipped" "upright"
#  RE-AIM (SEQ 605, step 5b): ok is centred top to bottom, so its letters sit about 6 lower. TX-6, TX-K3 and the ok point of _txClasses ask
#  about ink and colour, not position, so their row moves from y=176 to y=180, inside the letters at the top and at the centre alike; pinned
#  values unchanged. firstPdfT reads y=180 from its PD-9 band.
fdRow "textT TX-6 ok's text inks: y=220, x 442..497, not lightGreen" "$(_txInk $(_txs "$T/tx.o" firstLight 442 497 220 220 "$_txGreen" count))" "none" "ink"
fdRow "textT TX-7 tOver's second line inks: y=37, x 14..125" "$(_txInk $(_txs "$T/tx.o" tForm 14 125 37 37 "$_txBlue" count))" "none" "ink"
fdRow "textT TX-8 a line that does not fit is not drawn: below tOver's second line, y 46..49, x 14..125, clean (pair: TX-7)" "$(_txClean $(_txs "$T/tx.o" tForm 14 125 46 49 "$_txBlue" count))" "clean" "clean"
fdRow "textT TX-9 SPACE-CLIP: tOver's second line ends inside the inset, last ink x at most 125 (y 31..44, x 100..129)" "$(_m=$(_txs "$T/tx.o" tForm 100 129 31 44 "$_txBlue" maxx); [ "$_m" = none ] && echo none || { [ "$_m" -le 125 ] && echo inside || echo "past $_m"; })" "none" "inside"
fdRow "textT TX-10 a too-wide word runs to its frame's edge: tLong y 66..75, x 66..69 inked" "$(_txInk $(_txs "$T/tx.o" tForm 66 69 66 75 "$_txBlue" count))" "none" "ink"
fdRow "textT TX-11 and is clipped there: past tLong's edge, y 62..89, x 70..79, clean (pair: TX-10)" "$(_txClean $(_txs "$T/tx.o" tForm 70 79 62 89 "$_txWhite" count))" "clean" "clean"
fdRow "textT TX-F1 words' font, inherited from firstLight (font:=normalFont): family size bold" "$(_txTrace words font)" "" "Palatino 14 0"
fdRow "textT TX-F2 heading's font, its own (font:=titleFont)" "$(_txTrace heading font)" "" "Palatino 24 1"
fdRow "textT TX-C0 tPlain names no color, nor does anything above it: black (SEQ 583, moved from words)" "$(_txTrace tPlain color)" "r0 g0 b0" "r0 g0 b0"
fdRow "textT TX-F0 tPlain names no font, nor does anything above it: Helvetica 12 (R1)" "$(_txTrace tPlain font)" "Helvetica 12 0" "Helvetica 12 0"
fdRow "textT TX-C1 words inherits firstLight's color:=blue" "$(_txTrace words color)" "r0 g0 b0" "r0 g81 b186"
fdRow "textT TX-C4 heading's own color:=green wins over firstLight's blue" "$(_txTrace heading color)" "r0 g0 b0" "r0 g158 b15"
fdRow "textT TX-K1 heading's ink is green: its darkest ink pixel's strongest channel (y=18, x 4..495)" "$(_txHue "$T/tx.o" firstLight 4 495 18 18 "$_txWall")" "none" "g"
fdRow "textT TX-K2 words' ink is blue, inherited (y=55, x 4..203)" "$(_txHue "$T/tx.o" firstLight 4 203 55 55 "$_txWhite")" "k" "b"
fdRow "textT TX-K3 ok's ink is blue, inherited through bar (y=220, x 442..497)" "$(_txHue "$T/tx.o" firstLight 442 497 220 220 "$_txGreen")" "k" "b"
fdRow "textT TX-C2 tOver's own color:=blue (pair: TX-C1)" "$(_txTrace tOver color)" "" "r0 g81 b186"
fdRow "textT TX-C3 tLong inherits tForm's color:=red" "$(_txTrace tLong color)" "" "r239 g43 b45"
fdRow "textT TX-ST tStyled takes font and color from its style tsStyle (titleFont, green)" "$(_txTrace tStyled font) $(_txTrace tStyled color)" " " "Palatino 24 1 r0 g158 b15"
fdRow "textT TX-L tOver: 2 lines drawn, the next character a space; tLong: 1 line, the word ran on (next end)" "$(_txTrace tOver lines) / $(_txTrace tLong lines)" "  /  " "2 space / 1 end"
#  RE-PIN (SEQ 584): textT gained tRight, tKid, tKidL, tBad for step 5a, so the call list grows by those four; nothing else changed.
#  RE-PIN (SEQ 605): textT gained tVTop's six children for step 5b, so the call list grows by those six; nothing else changed.
#  RE-PINNED 2026-11-13 (G2 stroke 1b): firstLight holds the descriptions form, so its two text fields are drawn after ok.
fdRow "textT TX-N drawSpans calls: heading words ok (and the held form's describeHead describeHelp), then tOver tLong tStyled tRight, tCenterTop's three, tVTop's six, then tPlain (no call for a field with no text)" "$(grep -h '^=== drawSpans ' "$T/tx.o" | awk '{print $3}' | xargs)" "heading words ok tOver tLong tStyled tRight tKid tKidL tBad tVKid tVBot tVSty tVBad tVTwo tVOwn tPlain" "heading words ok describeHead describeHelp tOver tLong tStyled tRight tKid tKidL tBad tVKid tVBot tVSty tVBad tVTwo tVOwn tPlain"
fdRow "textT TX-W a text that does not fit warns naming its field: tOver and tLong, nothing else" "$(grep -h '^drawSpans: WARNING ' "$T/tx.e" | awk '{print $3}' | xargs)" "heading tOver tLong" "tOver tLong"
#  ⚑ STEP 5a, ALIGNMENT (Tony, 2026-11-09, SEQ 584). REGISTERED ON TRUNK BEFORE THE BUILD: each row pinned at today's value (everything
#  draws left), the intended beside it. TOLERANCES: centred = the ink's distances to the frame's two edges differ by at most 2 px; at the
#  edge = the last ink within 2 px of the frame edge less the 4-point inset; left = the first ink at most 6 px inside the frame edge.
#  _txCentre <file> <tag> <box x0 x1 y0 y1> <bg> <frame left> <frame right>
_txCentre () { _l=$(_txs "$1" "$2" $3 $4 $5 $6 "$7" minx); _r=$(_txs "$1" "$2" $3 $4 $5 $6 "$7" maxx)
    if [ "$_l" = none ]; then echo none; return; fi
    _dl=$(( _l - $8 )); _dr=$(( $9 - _r )); _d=$(( _dl > _dr ? _dl - _dr : _dr - _dl ))
    [ $_d -le 2 ] && echo centred || echo "off $_dl $_dr"; }
#  _txEdge <file> <tag> <box> <bg> <edge less inset>: the last ink within 2 px of it
_txEdge () { _r=$(_txs "$1" "$2" $3 $4 $5 $6 "$7" maxx); if [ "$_r" = none ]; then echo none; elif [ $_r -ge $(( $8 - 2 )) ] && [ $_r -le $8 ]; then echo edge; else echo short; fi; }
#  _txLeft <file> <tag> <box> <bg> <frame left>: the first ink at most 6 px in
_txLeft () { _l=$(_txs "$1" "$2" $3 $4 $5 $6 "$7" minx); if [ "$_l" = none ]; then echo none; elif [ $_l -le $(( $8 + 6 )) ]; then echo left; else echo "in $(( _l - $8 ))"; fi; }
#  _alClasses <file> <tag>: heading centred, words line 1, line 2, paragraph 2's line (justify, SEQ 684: edge short short -- at 500 wide
#  paragraph 1 is two lines, so line 2 is its last and stops short)
_alClasses () { echo "$(_txCentre "$1" "$2" 0 499 10 28 "$_txWall" 0 499) $(_txEdge "$1" "$2" 400 499 49 60 "$_txWhite" 495) $(_txEdge "$1" "$2" 400 499 64 75 "$_txWhite" 495) $(_txEdge "$1" "$2" 0 499 93 108 "$_txWhite" 495)"; }
fdRow "textT AL-1 CENTER: heading's ink centred in its frame (x 0..499, y 10..28)" "$(_txCentre "$T/tx.o" firstLight 0 499 10 28 "$_txWall" 0 499)" "off 4 282" "centred"
#  AL-2, TX-6, VA-1 RE-AIMED SEQ 684 though they stayed green: their boxes (x 342..397) now lie on words' white, which is not ok's
#  lightGreen background, so a full-width box of "ink" read as centred. Moved to ok's frame, x 440..499, y 205..239.
fdRow "textT AL-2 CENTER: ok's ink centred in its frame (x 440..499; scanned 442..497, y 208..236)" "$(_txCentre "$T/tx.o" firstLight 442 497 208 236 "$_txGreen" 440 499)" "off 4 34" "centred"
#  AL-3 RE-AIMED SEQ 684, AND ITS EXPECTED SHAPE MOVES WITH THE WIDTH: at 500 wide paragraph 1 wraps in two lines, not three, so the
#  justified line is line 1 only; line 2 is the paragraph's last and stops short, as does paragraph 2's one line. Edge 495 = 500 - 4 - 1.
fdRow "textT AL-3 JUSTIFY: words' line 1 ends at x 495 (496 less a pixel); line 2, paragraph 1's last, does not; nor paragraph 2's line" "$(_txEdge "$T/tx.o" firstLight 400 499 49 60 "$_txWhite" 495) $(_txEdge "$T/tx.o" firstLight 400 499 64 75 "$_txWhite" 495) $(_txEdge "$T/tx.o" firstLight 0 499 93 108 "$_txWhite" 495)" "short short short" "edge short short"
fdRow "textT AL-4 RIGHT: tRight's last ink at its frame edge less the inset, x 185 (190 - 4, less a pixel)" "$(_txEdge "$T/tx.o" tForm 140 189 64 85 "$_txBlue" 185)" "short" "edge"
fdRow "textT AL-5 LEFT: tOver, no align, draws as before -- first ink within 6 of x 10" "$(_txLeft "$T/tx.o" tForm 10 40 15 28 "$_txBlue" 10)" "left" "left"
fdRow "textT AL-6 INHERIT: tKid (no align) centred under tCenterTop; tKidL (style align=left) left; tBad (align=leftl) left" "$(_txCentre "$T/tx.o" tCenterTop 0 119 5 26 "$_txWhite" 0 119) $(_txLeft "$T/tx.o" tCenterTop 0 119 35 56 "$_txWhite" 0) $(_txLeft "$T/tx.o" tCenterTop 0 119 65 86 "$_txWhite" 0)" "off 4 99 left left" "centred left left"
fdRow "textT AL-7 REFUSAL: tBad's align=leftl refused by name, drawn left" "$(grep -c "^REFUSED tBad -- its align=leftl .* (drawSpans)$" "$T/tx.e")" "0" "1"
#  AL-8's reader takes the word after align whether or not the typesetting suffix follows it (words carries one since 2026-11-12: paragraphs 2 of 2 runs 1)
fdRow "textT AL-8 the alignment each field drew with: heading words ok tRight tKid tKidL tBad" "$(for _f in heading words ok tRight tKid tKidL tBad; do grep -h "^=== drawSpans $_f " "$T/tx.o" | head -1 | sed -n 's/.* align \([a-z]*\)\( paragraphs .*\)\{0,1\} ===$/\1/p'; done | xargs)" "" "center justify center right center left left"
#  "no refusal" counts every refusal but AL-7's, which is expected (SEQ 584): the row's question is unchanged
_ofeq "textT no refusal" "$(grep 'REFUS' "$T/tx.e" | grep -vc "align=leftl\|valign=middle")" "0"
#  ⚑ STEP 5b, VERTICAL ALIGNMENT (Tony, 2026-11-10, SEQ 605). REGISTERED ON TRUNK BEFORE THE BUILD: each row pinned at today's value
#  (everything draws at the top), the intended beside it. TOLERANCES, as align's turned on their side: centred = the ink's distances to
#  the frame's top and bottom differ by at most 2 px; at the bottom = the last ink within 2 px of the frame's bottom less the 4-point
#  inset; top = the first ink at most 6 px inside the frame's top. The words carry an ascender and a descender (Edgy) so the ink spans
#  the line; OK has neither and its capitals still centre within the tolerance.
#  _tys <file> <tag> <x0> <x1> <y0> <y1> <background> <miny|maxy>: the first or last row holding a pixel that is not the background
_tys () {
    awk -v tag="$2" -v x0="$3" -v x1="$4" -v y0="$5" -v y1="$6" -v bg="$7" -v mode="$8" '
        $1 == "===" && $2 == "pixelAt" && $3 == tag {
            split($4, c, /[(,)]/); x = c[2] + 0; y = c[3] + 0; k = x "," y
            if (k in seen) next; seen[k] = 1
            if (x < x0 || x > x1 || y < y0 || y > y1) next
            if ($6 " " $7 " " $8 " " $9 == bg) next
            if (mn == "" || y < mn) mn = y; if (mx == "" || y > mx) mx = y }
        END { if (mode == "miny") print (mn == "" ? "none" : mn); else print (mx == "" ? "none" : mx) }' "$1"
}
#  _tyCentre <file> <tag> <box x0 x1 y0 y1> <bg> <frame top> <frame bottom>
_tyCentre () { _t=$(_tys "$1" "$2" $3 $4 $5 $6 "$7" miny); _b=$(_tys "$1" "$2" $3 $4 $5 $6 "$7" maxy)
    if [ "$_t" = none ]; then echo none; return; fi
    _dt=$(( _t - $8 )); _db=$(( $9 - _b )); _d=$(( _dt > _db ? _dt - _db : _db - _dt ))
    [ $_d -le 2 ] && echo centred || echo "off $_dt $_db"; }
#  _tyBottom <file> <tag> <box> <bg> <frame bottom less inset>: the last ink within 2 px of it
_tyBottom () { _b=$(_tys "$1" "$2" $3 $4 $5 $6 "$7" maxy); if [ "$_b" = none ]; then echo none; elif [ $_b -ge $(( $8 - 2 )) ] && [ $_b -le $(( $8 + 2 )) ]; then echo bottom; else echo "short $_b"; fi; }
#  _tyTop <file> <tag> <box> <bg> <frame top>: the first ink at most 6 px down
_tyTop () { _t=$(_tys "$1" "$2" $3 $4 $5 $6 "$7" miny); if [ "$_t" = none ]; then echo none; elif [ $_t -le $(( $8 + 6 )) ]; then echo top; else echo "down $(( _t - $8 ))"; fi; }
_vaOf () { grep -h "^=== drawSpans $1 " "$T/tx.o" | head -1 | sed -n 's/.* valign \([a-z]*\) align [a-z]* ===$/\1/p'; }
fdRow "textT VA-1 CENTER: ok's ink centred top to bottom in its frame (y 205..239; scanned inside the border, 207..237, x 442..497)" "$(_tyCentre "$T/tx.o" firstLight 442 497 207 237 "$_txGreen" 205 239)" "off 5 18" "centred"
fdRow "textT VA-2 CENTER: tVOwn (its own valign=center) centred in its frame (y 60..119)" "$(_tyCentre "$T/tx.o" tVTop 0 59 60 119 "$_txWhite" 60 119)" "off 4 43" "centred"
fdRow "textT VA-3 BOTTOM: tVBot's last ink at its frame's bottom less the inset (y 55); tVTwo's three lines end at y 115, the first starts below the middle" "$(_tyBottom "$T/tx.o" tVTop 60 119 0 59 "$_txWhite" 55) $(_tyBottom "$T/tx.o" tVTop 240 299 0 119 "$_txWhite" 115) $([ "$(_tys "$T/tx.o" tVTop 240 299 0 119 "$_txWhite" miny)" -ge 60 ] && echo low || echo high)" "short 16 short 40 high" "bottom bottom low"
fdRow "textT VA-4 INHERIT: tVKid (no valign) centred under tVTop's valign=center; tVSty (style valign=top) at the top" "$(_tyCentre "$T/tx.o" tVTop 0 59 0 59 "$_txWhite" 0 59) $(_tyTop "$T/tx.o" tVTop 120 179 0 59 "$_txWhite" 0)" "off 4 43 top" "centred top"
fdRow "textT VA-5 REFUSAL: tVBad's valign=middle refused by name, drawn at the top (not the inherited centre)" "$(grep -c "^REFUSED tVBad -- its valign=middle .* (drawSpans)$" "$T/tx.e") $(_tyTop "$T/tx.o" tVTop 180 239 0 59 "$_txWhite" 0)" "0 top" "1 top"
fdRow "textT VA-6 the valign each field drew with: heading ok tVKid tVBot tVSty tVBad tVTwo tVOwn" "$(for _f in heading ok tVKid tVBot tVSty tVBad tVTwo tVOwn; do _vaOf $_f; done | xargs)" "" "top center center bottom top top bottom center"
#  ⚑ textTopT (SEQ 583): a top's text slot holds its display (the pointer / text union), so a top's own text is not drawable; drawSpans
#  read the context's bytes as text and threw (exit 134). Pinned: refused by name, exit 0.
_ttF=$(ip textTopT)
perl -e 'alarm 20; exec @ARGV' "$B" "$_ttF" > "$T/tt.o" 2> "$T/tt.e"; _ttx=$?
fdRow "textTopT a top with its own text: exit / sentinel" "$_ttx $(grep -c '^TEXTTOPT SENTINEL' "$T/tt.e")" "134 0" "4 1"
fdRow "textTopT ... refused by name, its text slot holds the display" "$(grep -c '^REFUSED ttTop -- a top keeps its display in its text slot.* (drawSpans)$' "$T/tt.e")" "0" "1"

echo "-- the first PDF: step 4."
#  ⚑ firstPdfT -- forms step 4 (Tony, 2026-11-08): openPDF / drawWalk / closePDF, then readPDF draws page 1 into a bitmap
#  for pixelAt. REGISTERED ON TRUNK BEFORE THE BUILD: each row pinned at today's value, the intended beside it. The file is
#  deleted first, so a stale one cannot pass. H7 (the walk skipped): the file rows hold, the page reads blank.
_pdF=$(ip firstPdfT)
_pdO=/tmp/incantTest.pdf
rm -f "$_pdO"
perl -e 'alarm 20; exec @ARGV' "$B" "$_pdF" > "$T/pd.o" 2> "$T/pd.e"; _pdx=$?
_pdp () { grep -h '^=== pixelAt pdfRead ' "$T/pd.o" "$T/pd.e" 2>/dev/null | sed -n "$1,$2p" | sed 's/.*= \(r[0-9]* g[0-9]* b[0-9]* a[0-9]*\) ===.*/\1/' | tr '\n' '/'; }
_ofeq "firstPdfT exit / sentinel" "$_pdx $(grep -c '^FIRSTPDF SENTINEL' "$T/pd.e")" "0 1"
fdRow "firstPdfT the file exists and begins %PDF" "$([ -s "$_pdO" ] && head -c 4 "$_pdO" || echo none)" "none" "%PDF"
#  RE-PINNED 2026-11-13 (G2 stroke 1b): firstLight is 400x400, its lower half holding the descriptions form.
#  RE-PINNED SEQ 684: firstLight is 500x600 (Tony's settled edit); PD-1, PD-2, PD-4 re-aimed by the same offsets as drawWalkT.
fdRow "firstPdfT readPDF: one page, firstLight's frame (500 x 600 points)" "$(grep '^=== readPDF pdfRead' "$T/pd.o" "$T/pd.e" 2>/dev/null | sed 's/.*pdfRead //; s/ ===.*//')" "" "pages 1 size 500x600"
#  RE-AIM (SEQ 582, forms step 5, 2026-11-09): text now draws in heading and ok, over (5,15) and (360,180). These rows ask about FILL, so the point
#  moves off the text, to (300,15) and (390,190), where the same fill shows; pinned values unchanged.
fdRow "firstPdfT PD-1 read back: heading (450,15) wall, words (5,100) white, space (100,220) wall, ok (490,230) lightGreen" "$(_pdp 1 4)" "" "r247 g232 b170 a255/r255 g255 b255 a255/r247 g232 b170 a255/r175 g211 b120 a255/"
fdRow "firstPdfT PD-2 read back: ok's border left (440,220) red / (439,220) wall, top (460,205) red / (460,204) white" "$(_pdp 5 8)" "r0 g0 b0 a255/r247 g232 b170 a255/r0 g0 b0 a255/r255 g255 b255 a255/" "r239 g43 b45 a255/r247 g232 b170 a255/r239 g43 b45 a255/r255 g255 b255 a255/"
fdRow "firstPdfT PD-3 read back: heading's bottom line (5,42) black, (5,43) white" "$(_pdp 9 10)" "r255 g255 b255 a255/r255 g255 b255 a255/" "r0 g0 b0 a255/r255 g255 b255 a255/"
fdRow "firstPdfT PD-4 read back, the right way up: (5,44) white, (5,206) wall" "$(_pdp 11 12)" "r255 g255 b255 a255/r247 g232 b170 a255/" "r255 g255 b255 a255/r247 g232 b170 a255/"
#  PD-5 RE-PINNED (SEQ 583): its words scans moved 13 down with heading, so today (heading 30) the shifted scans read line 2 and words's edge;
#  intended unchanged.
#  PD-5 (forms step 5, SEQ 582): the text read back at textT's firstLight points, classified as textT's bitmap is; the PDF agrees with the bitmap.
fdRow "firstPdfT PD-5 the text read back: heading, words line 1, line 2, no indent, orientation, ok" "$(_txClasses "$T/pd.o" pdfRead)" "none ink ink flush flipped ink" "ink ink ink flush upright ink"
_ofeq "firstPdfT PD-6 the PDF agrees with the bitmap on the same points (textT's classes)" "$(_txClasses "$T/pd.o" pdfRead)" "$(_txClasses "$T/tx.o" firstLight)"
#  PD-7 / PD-8 (step 5a, SEQ 584): heading centred and words justified, read back from the PDF at textT's AL points; the PDF agrees with the bitmap.
fdRow "firstPdfT PD-7 the read-back: heading centred, words line 1 at the edge, line 2 and paragraph 2's line short (SEQ 684, as AL-3)" "$(_alClasses "$T/pd.o" pdfRead)" "off 4 282 short short short" "centred edge short short"
_ofeq "firstPdfT PD-8 the PDF agrees with the bitmap on the centre and justify points" "$(_alClasses "$T/pd.o" pdfRead)" "$(_alClasses "$T/tx.o" firstLight)"
#  PD-9 / PD-10 (step 5b, SEQ 605): ok centred top to bottom, read back from the PDF inside ok's border; the PDF agrees with the bitmap.
fdRow "firstPdfT PD-9 the read-back: ok's ink centred top to bottom in its frame" "$(_tyCentre "$T/pd.o" pdfRead 442 497 207 237 "$_txGreen" 205 239)" "off 5 18" "centred"
_ofeq "firstPdfT PD-10 the PDF agrees with the bitmap on ok's first and last ink rows, within 1" "$(_p=$(( $(_tys "$T/pd.o" pdfRead 442 497 207 237 "$_txGreen" miny) - $(_tys "$T/tx.o" firstLight 442 497 207 237 "$_txGreen" miny) )); _q=$(( $(_tys "$T/pd.o" pdfRead 442 497 207 237 "$_txGreen" maxy) - $(_tys "$T/tx.o" firstLight 442 497 207 237 "$_txGreen" maxy) )); [ ${_p#-} -le 1 ] && [ ${_q#-} -le 1 ] && echo agree || echo "differ $_p $_q")" "agree"

echo "-- the descriptions form: forms step 8, baby steps."
#  ⚑ descT -- the descriptions form (Tony, 2026-11-10, SEQ 607): IncantForms/Windows/descriptions is a whole incantation, so the run file is
#  the form up to its stop() joined to the driver incant/pop/descT. REGISTERED BEFORE THE FORM CHANGE: each row pinned at the old form's
#  value, the intended beside it. Pixels are page coordinates.
_deF=$(ip descT)
#  2026-11-13 (G2 stroke 1a): the form is definitions only and named descriptions, so descT includes it and is run as it stands (the join is gone).
perl -e 'alarm 30; exec @ARGV' "$B" "$_deF" > "$T/de.o" 2> "$T/de.e"; _dex=$?
_dep () { grep -h "^=== pixelAt descriptions ($1) " "$T/de.o" | head -1 | sed 's/.*= \(r[0-9]* g[0-9]* b[0-9]* a[0-9]*\) ===.*/\1/'; }
#  _deFr <field>: the field's frame from the definition printed after setFrame, as "WxH at X,Y"
_deFr () { grep -h "^[[:space:]]*$1=" "$T/de.o" | tail -1 | awk '{ for (i = 1; i <= NF; i++) { split($i, kv, "="); gsub(/;/, "", kv[2]); if (kv[1] == "width") w = kv[2]; if (kv[1] == "height") h = kv[2]; if (kv[1] == "x") x = kv[2]; if (kv[1] == "y") y = kv[2] } } END { print w "x" h " at " x "," y }'; }
_det () { grep -h "^=== drawSpans $1 " "$T/de.o" | head -1 | sed "s/^=== drawSpans $1 //; s/ lines .* next [a-z]*//; s/ ===\$//"; }
_ofeq "descT exit / sentinel" "$_dex $(grep -c '^DESCT SENTINEL' "$T/de.e")" "0 1"
#  RE-PINNED SEQ 684 (Tony's settled edit: describeHelp height=20%): describeHelp is 120 high, y 480..599, so second (and saber and
#  trees beside each other in it) is 430 high, not 275. DE-4's describeHelp-top point and DE-10's moved with it, (100,325) -> (100,480).
fdRow "descT DE-1 ACROSS: saber and trees side by side, each half of second (flex is gone, across is written)" "$(_deFr saber) / $(_deFr trees)" "500x138 at 500,250 / 500x137 at 500,388" "250x430 at 500,250 / 250x430 at 750,250"
fdRow "descT DE-2 the heading's text: titleFont, white, centred both ways (font:= color:= align valign)" "$(_det describeHead)" "font Helvetica 12 0 color r0 g0 b0 valign top align left" "font Palatino 24 1 color r255 g255 b255 valign center align center"
#  RE-AIM (SEQ 609): saber's and trees' points sit under their images once images draw, so DE-3 keeps the two fills nothing covers; pinned at
#  the values those two points read already. The image fields' points are DE-9's.
fdRow "descT DE-3 FILLS (fill:=): first lightGreen (10,10), describeHelp lightGreen (100,550)" "$(_dep 10,10)/$(_dep 100,550)" "r175 g211 b120 a255/r175 g211 b120 a255" "r175 g211 b120 a255/r175 g211 b120 a255"
fdRow "descT DE-4 BORDERS (bordered -> border): saber's left (0,300), trees' left (250,300), describeHelp's top (100,480), black" "$(_dep 0,300)/$(_dep 250,300)/$(_dep 100,480)" "r0 g0 b0 a0/r0 g0 b0 a0/r0 g0 b0 a0" "r0 g0 b0 a255/r0 g0 b0 a255/r0 g0 b0 a255"
fdRow "descT DE-5 no refusal and no colour error (the form includes styles itself)" "$(grep -c 'REFUS\|ERROR' "$T/de.e")" "11" "0"
#  DE-6 MEASURED, NOT CHOSEN: with dESCRIPTIONs on the search list during the form's define (R1), the form's saber IS the registry's saber, so
#  the registry entry's text becomes the form field's text. R2 reads the same way (an image field's text is its description).
#  CURED 2026-11-13 (Tony's fix): the captions are defined on their own in FORMs before the search line, and the form names them with no text.
#  The current registry is searched first (GroupControl locate), so the form's saber is the caption and the registry's saber keeps its long text.
_ofeq "descT DE-12 THE FORM'S saber and describeHead read their captions (the laid-out definition), while DE-6 has the registry's long text" "$(grep -h '^[[:space:]]*saber=' "$T/de.o" | head -1 | sed 's/^[[:space:]]*//; s/ image=.*//') / $(grep -h '^[[:space:]]*describeHead=' "$T/de.o" | head -1 | sed 's/^[[:space:]]*//; s/ font=.*//')" "saber=Saber from Fate Stay Night / describeHead=Using Descriptions"
_ofeq "descT DE-6 the registry's saber after the form's define keeps its long text (it read the form's caption until 2026-11-13)" "$(sed -n 's/^DED saber \[ \(.*\) \]/\1/p' "$T/de.e" | cut -c1-26)" "Fate Stay Night is a favor"
#  ⚑ SEQ 608 (R2, R6): describeHelp shows its describe attribute's text; an image field's text is its description and is not drawn; the
#  describe action moved from tester to incant/utilities. REGISTERED BEFORE THE BUILD.
fdRow "descT DE-7 DESCRIBE: describeHelp draws its describe attribute's 61 characters, not its own text" "$(grep -h '^=== drawSpans describeHelp ' "$T/de.o" | head -1 | sed -n 's/.* drawn \([0-9]* of [0-9]*\) .*/\1/p')" "179 of 179" "61 of 61"
fdRow "descT DE-8 IMAGE TEXT: drawSpans is called for describeHead and describeHelp, never for saber or trees (twice since 2026-11-13: the bitmap, then the PDF)" "$(grep -h '^=== drawSpans ' "$T/de.o" | awk '{print $3}' | xargs)" "describeHead saber trees describeHelp" "describeHead describeHelp describeHead describeHelp"
#  The describe action's six lines. Until 2026-11-12 this row ran Tony's tester; he parked its describe driver below stop() that day, so the
#  driver lives in incant/pop/describeT, verbatim (retired by mapping: one assertion, same md5, same count).
perl -e 'alarm 30; exec @ARGV' "$B" "$(ip describeT)" > "$T/tsd.o" 2> "$T/tsd.e"; _tsx=$?
_ofeq "describeT exit / sentinel" "$_tsx $(grep -c '^DESCRIBET SENTINEL' "$T/tsd.e")" "0 1"
_ofeq "describeT: describe's six lines (was tester's, across the move to utilities, R6), md5" "$(grep 'initial description\|mock ' "$T/tsd.o" | md5 -q) $(grep -c 'initial description\|mock ' "$T/tsd.o")" "556d248688d4ae5418d9c134712a5f6a 6"
#  ⚑ SEQ 609: the form's two images draw (the files are Tony's own pictures, named by absolute path, so the row pins that each drew with
#  fit fill and that its point is no longer the field's paleGray; the pixel values are imageT's business).
#  RE-PINNED 2026-11-13 (stroke 1a): descT draws the form twice, the bitmap and then the PDF, so displayImage runs for each image twice.
fdRow "descT DE-9 IMAGES: displayImage drew saber and trees, fit fill; their points (100,300) (350,300) are not paleGray" "$(grep -h '^=== displayImage ' "$T/de.o" | awk '{print $3, $8, $9}' | xargs) / $([ "$(_dep 100,300)" != "r241 g241 b241 a255" ] && echo image || echo fill) $([ "$(_dep 350,300)" != "r241 g241 b241 a255" ] && echo image || echo fill)" " / fill fill" "saber fit fill trees fit fill saber fit fill trees fit fill / image image"
#  ⚑ G2 stroke 1a (Tony, 2026-11-13): descriptions drawn to a PDF on its own, layout only. The same points read back from the page.
_depp () { grep -h "^=== pixelAt pdfRead ($1) " "$T/de.o" | head -1 | sed 's/.*= \(r[0-9]* g[0-9]* b[0-9]* a[0-9]*\) ===.*/\1/'; }
_ofeq "descT DE-10 THE PDF: one page written, 500x600; its fills and borders agree with the bitmap (first, describeHelp; saber's left, trees' left, describeHelp's top)" "$(grep -h '^=== readPDF pdfRead' "$T/de.o" | sed 's/^=== readPDF pdfRead //; s/ ===$//' | xargs) / $(_depp 10,10) $(_depp 100,550) $(_depp 0,300) $(_depp 250,300) $(_depp 100,480)" "pages 1 size 500x600 / $(_dep 10,10) $(_dep 100,550) $(_dep 0,300) $(_dep 250,300) $(_dep 100,480)"
_ofeq "descT DE-11 THE IMAGES IN THE PDF: saber's and trees' points (100,300) (350,300) are not the field's paleGray" "$([ -n "$(_depp 100,300)" ] && [ "$(_depp 100,300)" != "r241 g241 b241 a255" ] && echo image || echo fill) $([ -n "$(_depp 350,300)" ] && [ "$(_depp 350,300)" != "r241 g241 b241 a255" ] && echo image || echo fill)" "image image"

echo "-- a form inside a field: G2 stroke 1b (formNestT)."
#  ⚑ formNestT -- a form inside a field (Tony, 2026-11-13): a field written form:=other is the frame for that form. Pages are read back from the PDF.
#  Controls: NF-3's two fields holding one form (one shared copy could be in only one place); NF-4's page still drawn beside its refusal.
_nfF=$(ip formNestT)
perl -e 'alarm 60; exec @ARGV' "$B" "$_nfF" > "$T/nf.o" 2> "$T/nf.e"; _nfx=$?
_nfp () { awk -v want="$1" '/^NF PAGE/{b=$3} /pixelAt pdfRead/ && b==want { s=$0; sub(/.*= /,"",s); sub(/ ===.*/,"",s); printf "%s%s", sep, s; sep=" / " }' "$T/nf.o"; }
_nff () { awk -v want="$1" '/^NF PAGE/{b=$3} /descriptions closable/ && b==want { for (i = 1; i <= NF; i++) { split($i, kv, "="); if (kv[1]=="x") x=kv[2]; if (kv[1]=="y") y=kv[2]; if (kv[1]=="width") w=kv[2]; if (kv[1]=="height") h=kv[2] } printf "%s%sx%s at %s,%s", sep, w, h, x, y; sep=" / " }' "$T/nf.o"; }
_ofeq "formNestT exit / sentinel" "$_nfx $(grep -c '^NESTT SENTINEL' "$T/nf.e")" "4 1"
_ofeq "formNestT NF-1 the held form takes its field's frame (400x320 at 0,40, between a 40-point head and foot); on the page its lightGreen heading field (10,50), the foot's white (10,380)" "$(_nff outer) / $(_nfp outer)" "400x320 at 0,40 / r175 g211 b120 a255 / r255 g255 b255 a255"
_ofeq "formNestT NF-2 a second run reads as the first" "$(_nff outer2)" "$(_nff outer)"
_ofeq "formNestT NF-3 TWO FIELDS, ONE FORM: each holds its own copy, 200 wide at x 0 and x 200, and both draw (10,10) (210,10)" "$(_nff two) / $(_nfp two)" "200x300 at 0,0 / 200x300 at 200,0 / r175 g211 b120 a255 / r175 g211 b120 a255"
_ofeq "formNestT NF-4 A FORM THAT HOLDS ITSELF is refused by name, once; its page is still drawn (wall at (10,10)); no form is left on the list of forms being laid out" "$(grep -c '^REFUSED placeReq -- the form npSelf holds itself' "$T/nf.e") / $(_nfp self) / $(sed -n 's/^NF chain left \([0-9]*\).*/\1/p' "$T/nf.e")" "1 / r247 g232 b170 a255 / 0"
_ofeq "formNestT NF-5 firstLight holds descriptions in its lower half: heading's wall (450,15), the held form's lightGreen heading field (10,250), ok's green (490,230) (re-aimed SEQ 684)" "$(_nfp light)" "r247 g232 b170 a255 / r175 g211 b120 a255 / r175 g211 b120 a255"

echo "-- the swap: G2 stroke 2 (swapT)."
#  ⚑ swapT -- the swap (Tony, 2026-11-13): firstLight's inside names insideForm, a field of its own holding the form to show; one write to it tells
#  its listener, which redraws, and a different form appears in the field. Controls: the swapped page beside the before page at the same point;
#  heading and ok unmoved on every page.
_swF=$(ip swapT)
perl -e 'alarm 60; exec @ARGV' "$B" "$_swF" > "$T/sw.o" 2> "$T/sw.e"; _swx=$?
_swp () { awk -v want="$1" '/^SW PAGE/{b=$3} /pixelAt pdfRead/ && b==want { s=$0; sub(/.*= /,"",s); sub(/ ===.*/,"",s); printf "%s%s", sep, s; sep=" / " }' "$T/sw.o"; }
_swt () { awk -v want="$1" '/^SW PAGE/{b=$3} /^=== drawSpans/ && b==want { printf "%s%s", sep, $3; sep=" " }' "$T/sw.o"; }
_swr () { grep "^$1" "$T/sw.e" | sed 's/.*: //' | xargs; }
_ofeq "swapT exit / sentinel" "$_swx $(grep -c '^SWAPT SENTINEL' "$T/sw.e")" "0 1"
_ofeq "swapT SW-1 before: no listener run; heading's wall, the descriptions form's lightGreen (200,580), ok's green; its two text fields drawn" "$(_swr SW-1) / $(_swp before) / $(_swt before)" "runs 0 / r247 g232 b170 a255 / r175 g211 b120 a255 / r175 g211 b120 a255 / heading words ok describeHead describeHelp"
_ofeq "swapT SW-2 ONE WRITE SWAPS: one listener run; (200,580) is the other form's red and its text is drawn, descriptions' is not; heading and ok as before" "$(_swr SW-2) / $(_swp swapped) / $(_swt swapped)" "runs 1 / r247 g232 b170 a255 / r239 g43 b45 a255 / r175 g211 b120 a255 / heading words ok swOtherText"
_ofeq "swapT SW-3 written back: a second run, and the page and text calls are SW-1's by value" "$(_swr SW-3) / $(_swp back) / $(_swt back)" "runs 2 / $(_swp before) / $(_swt before)"
_ofeq "swapT SW-4 the definition is not written by a swap: firstLight's inside still names insideForm" "$(awk '/^SW PAGE/{b=$3} b=="definition" && /inside form=/ {print $2}' "$T/sw.o")" "form=insideForm"

echo "-- the mock click: G2 stroke 3, goal G1 (clickT)."
#  ⚑ clickT -- the mock click (Tony, 2026-11-13): click(request) names a form and a field, selects the field, fires its own action and then its
#  attribute actions left to right. firstLight's ok holds onClick:=okClick, which writes insideForm; insideForm's listener redraws.
#  Controls: CK-4 a field with no action (selected, nothing fired, no run); CK-6's plain attribute between two that hold actions.
_ckF=$(ip clickT)
perl -e 'alarm 60; exec @ARGV' "$B" "$_ckF" > "$T/ck.o" 2> "$T/ck.e"; _ckx=$?
_ckp () { awk -v want="$1" '/^CK PAGE/{b=$3} /pixelAt pdfRead/ && b==want { s=$0; sub(/.*= /,"",s); sub(/ ===.*/,"",s); printf "%s%s", sep, s; sep=" / " }' "$T/ck.o"; }
_ckt () { awk -v want="$1" '/^CK PAGE/{b=$3} /^=== drawSpans/ && b==want { printf "%s%s", sep, $3; sep=" " }' "$T/ck.o"; }
_ckc () { awk -v want="$1" '/^CK PAGE/{b=$3} /^=== click/ && b==want { s=$0; sub(/^=== click /,"",s); sub(/ ===.*/,"",s); printf "%s%s", sep, s; sep=" / " }' "$T/ck.o"; }
_ckr () { grep "^$1 " "$T/ck.e" | sed "s/^$1 //" | xargs; }
_ofeq "clickT exit / sentinel" "$_ckx $(grep -c '^CLICKT SENTINEL' "$T/ck.e")" "4 1"
_ofeq "clickT CK-1 before: no listener run; (200,580) is the descriptions form's lightGreen" "$(_ckr CK-1 | cut -d' ' -f1-2) / $(_ckp before)" "runs 0 / r247 g232 b170 a255 / r175 g211 b120 a255 / r175 g211 b120 a255"
#  CK-2 / CK-3 RE-PINNED 2026-11-22 (SEQ 750; Tony: defaultLook gets selectFill:=lightBlue): the clicked field, ok, is the selection, so every layout after the
#  click fills it with the look's selectFill -- lightBlue (r206 g255 b255) where it read its own lightGreen. Nothing else on either page moved; CK-3 compared the
#  whole page with CK-1's by value and now names ok's point as the one that differs, because ok stays selected after the second click.
#  CK-2 / CK-3 RE-PINNED AGAIN 2026-11-23 (SEQ 757; Tony: selection is an OUTLINE, not a fill): ok, selected, keeps its own lightGreen in the middle, where these
#  rows read it -- the value they held before SEQ 750. The outline itself is pinned by windowClickT's WS rows and windowOutlineT. CK-3 is CK-1's page by value again.
_ofeq "clickT CK-2 THE CLICK: ok selected, its onClick fired okClick, one listener run; (200,580) is the note form's white and its text is drawn; heading unmoved; ok, selected, keeps its own lightGreen inside its outline" "$(_ckr CK-2 | cut -d' ' -f1-4) / $(_ckc clicked) / $(_ckp clicked) / $(_ckt clicked)" "runs 1 selected ok / firstLight ok selected / firstLight ok fired onClick okClick / r247 g232 b170 a255 / r255 g255 b255 a255 / r175 g211 b120 a255 / heading words ok okNoteText"
_ofeq "clickT CK-3 a second click brings descriptions back: two runs; the page and text calls are CK-1's by value (ok, still selected, reads its own fill at its middle)" "$(_ckr CK-3 | cut -d' ' -f1-2) / $(_ckp again) / $(_ckt again)" "runs 2 / $(_ckp before) / $(_ckt before)"
_ofeq "clickT CK-4 a field with no action: heading is selected, nothing fired, no listener run" "$(_ckr CK-4 | cut -d' ' -f1-4) / $(_ckc heading)" "runs 2 selected heading / firstLight heading selected"
_ofeq "clickT CK-5 a name the form lacks and a request with no field name: each refused by name; no click line, no run, the selection as it was" "$(grep -c '^REFUSED ckNoField -- the form firstLight has no field named nosuch' "$T/ck.e") $(grep -c '^REFUSED ckNoName -- its request needs form:=theForm and field=theName' "$T/ck.e") / [$(_ckc refused)] / $(_ckr CK-5 | cut -d' ' -f1-4)" "1 1 / [] / runs 2 selected heading"
_ofeq "clickT CK-6 ORDER: the field's own action, then its attribute actions left to right (a plain attribute between them fires nothing): 123" "$(_ckr CK-6 | sed 's/.*order //') / $(_ckc order)" "123 / ckBoth ckOwn selected / ckBoth ckOwn fired its own action / ckBoth ckOwn fired first ckFirst / ckBoth ckOwn fired second ckSecond"

echo "-- the viewer: show opens what it wrote (viewerT, SEQ 686)."
#  ⚑ viewerT -- the show dispatch, stroke 1 (Clay, 2026-11-17): show opens its output path's PDF in the system's default viewer
#  (open -g) when viewer (pROPERTIEs) is 1 and the shell's INCANT_NOVIEW is not set; never another path. This script exports
#  INCANT_NOVIEW=1 (1d). The fixture never writes output.pdf (it points showPath at test.pdf). viewer on is checked by Tony's eye.
#  H7 (SEQ 686, on the committed file, open -g respelled true so nothing pops up): without the INCANT_NOVIEW test VT-2 reads
#  "opened"; with open respelled false, VT-2 says "could not open ... the PDF is written" (the errant line, not a refusal).
_vtF=$(ip viewerT)
perl -e 'alarm 60; exec @ARGV' "$B" "$_vtF" > "$T/vt.o" 2> "$T/vt.e"; _vtx=$?
_vtb () { awk -v want="$1" '/^VT-/{b=$1} /^VT END/{b=""} b==want && /=== show (viewer off|opened)/{ sub(/^=== show /,""); sub(/ ===.*/,""); printf "%s;", $0 }' "$T/vt.o"; printf '%s' "$(grep -c "could not open" "$T/vt.e")"; }
_ofeq "viewerT exit / sentinel" "$_vtx $(grep -c '^VIEWERT SENTINEL' "$T/vt.e")" "0 1"
_ofeq "viewerT VT-1 viewer = 0: viewer off, no open attempted (viewer lines / could-not-open lines)" "$(_vtb VT-1)" "viewer off;0"
_ofeq "viewerT VT-2 viewer = 1 but INCANT_NOVIEW set: viewer off, no open attempted" "$(_vtb VT-2)" "viewer off;0"
_ofeq "viewerT VT-3 a form with its own path, not the output path: no viewer line at all" "$(_vtb VT-3)" "0"
_ofeq "viewerT output.pdf untouched by the fleet: three shows, every one to test.pdf" "$(grep -c '^=== show .* to /tmp/incantTest.pdf ===' "$T/vt.o") $(grep -c 'output.pdf' "$T/vt.o")" "3 0"

echo "-- show speed: the kept picture and the environment read with no shell (pictureKeptT, envSetT, SEQ 851)."
#  ⚑ pictureKeptT -- Topics/forms plan 11: displayImage keeps a decoded picture by path and reads the file again when its number,
#  size or change time differs. The pictures are built HERE, at run time (no picture goes into the repo): A is bands.png, B is A
#  flipped left to right; the fixture copies B over the file, removes it and puts A back, between draws. INCANT_PICTURE_SAID makes
#  each read of the file say so on stderr. The control run, INCANT_PICTURE_NOT_KEPT, keeps nothing: two reads a draw, same colours.
#  H7 (SEQ 851, committed file, fixture alone, undone from git with an md5 check): with the stamp compare taken out (the kept
#  picture always used) PK-3 reads 0 and draws red blue red blue, the OLD picture.
cp IncantForms/Images/bands.png /tmp/incantPicA.png; sips -f horizontal /tmp/incantPicA.png --out /tmp/incantPicB.png > /dev/null 2>&1
cp /tmp/incantPicA.png /tmp/incantPicture.png
_pkCol () { sed 's/.*= r\([0-9]*\) g\([0-9]*\) b\([0-9]*\) a.*/\1,\2,\3/' | awk -F, '{ if ($1 > 200 && $2 > 200 && $3 > 200) print "white"; else if ($1 > 200 && $2 < 80) print "red"; else if ($3 > 200 && $1 < 80) print "blue"; else if ($2 > 120 && $1 < 80 && $3 < 80) print "green"; else print "other" }' | xargs; }
_pkb () { echo "$(awk -v want="$2" '/^PK/{b=$1} b==want && /from its file ===/' "$T/$1.e" | grep -c .) $(awk -v want="$2" '/^PK/{b=$1} b==want && /cannot read an image from/' "$T/$1.e" | grep -c .) $(awk -v want="$2" '/^PK/{b=$1} b==want && /^=== pixelAt /' "$T/$1.o" | _pkCol)"; }
INCANT_PICTURE_SAID=1 perl -e 'alarm 30; exec @ARGV' "$B" "$(ip pictureKeptT)" > "$T/pk.o" 2> "$T/pk.e"; _pkx=$?
_ofeq "pictureKeptT exit / sentinel / picture B differs from A" "$_pkx $(grep -c '^PICTUREKEPT SENTINEL' "$T/pk.e") $(cmp -s /tmp/incantPicA.png /tmp/incantPicB.png && echo same || echo differs)" "4 1 differs"
_ofeq "pictureKeptT PK-1 the first draw reads the file once for two fields (reads / refusals / the four points)" "$(_pkb pk PK-1)" "1 0 red blue red blue"
_ofeq "pictureKeptT PK-2 a second draw, the file untouched: nothing read, the same picture" "$(_pkb pk PK-2)" "0 0 red blue red blue"
_ofeq "pictureKeptT PK-3 THE FILE CHANGED between two draws: read again, once, and the new picture drawn" "$(_pkb pk PK-3)" "1 0 blue red blue red"
_ofeq "pictureKeptT PK-4 the file gone: both fields refused by name, nothing kept is drawn" "$(_pkb pk PK-4)" "2 2 white white white white"
_ofeq "pictureKeptT PK-5 the file back: read again, once" "$(_pkb pk PK-5)" "1 0 red blue red blue"
cp /tmp/incantPicA.png /tmp/incantPicture.png
INCANT_PICTURE_NOT_KEPT=1 INCANT_PICTURE_SAID=1 perl -e 'alarm 30; exec @ARGV' "$B" "$(ip pictureKeptT)" > "$T/pkn.o" 2> "$T/pkn.e"; _pknx=$?
_ofeq "pictureKeptT the control, nothing kept: exit / two reads at each of PK-1 2 3 5 / the same colours as the kept run" "$_pknx $(_pkb pkn PK-1 | cut -c1) $(_pkb pkn PK-2 | cut -c1) $(_pkb pkn PK-3 | cut -c1) $(_pkb pkn PK-5 | cut -c1) $(grep '^=== pixelAt ' "$T/pkn.o" | _pkCol | md5 -q)" "4 2 2 2 2 $(grep '^=== pixelAt ' "$T/pk.o" | _pkCol | md5 -q)"
rm -f /tmp/incantPicA.png /tmp/incantPicB.png /tmp/incantPicture.png
#  ⚑ envSetT -- Topics/forms plan 12: envSet(name) answers what the shell's [ -n "$NAME" ] did, with no shell. showForm and popup ask
#  it for INCANT_NOVIEW. SET: viewerT VT-2 above (viewer off). NOT SET: viewerUnsetT, run with INCANT_NOVIEW taken out of the
#  environment and a stand-in `open` first on the PATH, which writes its arguments to a file and opens nothing: VU-2 then says opened.
#  (windows is 0 in it: with nothing set a window form opens a real window and waits, which the fleet never drives.)
_esF=$(ip envSetT)
env -u ES_UNSET ES_SET=yes ES_EMPTY= perl -e 'alarm 30; exec @ARGV' "$B" "$_esF" > "$T/es.o" 2> "$T/es.e"; _esx=$?
_ofeq "envSetT exit / sentinel / a set name, an empty one, one not set, and the shell's own three answers" "$_esx $(grep -c '^ENVSET SENTINEL' "$T/es.e") $(grep '^ES ' "$T/es.o" | xargs)" "0 1 ES set 1 1 ES empty 0 0 ES unset 0 0"
mkdir -p "$T/fakebin"; printf '#!/bin/sh\necho "$@" >> "%s"\n' "$T/fakeopen.log" > "$T/fakebin/open"; chmod +x "$T/fakebin/open"
env -u INCANT_NOVIEW PATH="$T/fakebin:$PATH" perl -e 'alarm 60; exec @ARGV' "$B" "$(ip viewerUnsetT)" > "$T/vu.o" 2> "$T/vu.e"; _vux=$?
_vub () { awk -v want="$1" '/^VU-/{b=$1} /^VU END/{b=""} b==want && /=== show (viewer off|opened)/{ sub(/^=== show /,""); sub(/ ===.*/,""); printf "%s;", $0 }' "$T/vu.o"; }
_ofeq "viewerUnsetT INCANT_NOVIEW NOT SET: exit / sentinel / VU-1 viewer = 0 still off / VU-2 opened / what the stand-in open was handed" "$_vux $(grep -c '^VIEWERUNSET SENTINEL' "$T/vu.e") $(_vub VU-1) $(_vub VU-2) $(cat "$T/fakeopen.log" 2>/dev/null | xargs)" "0 1 viewer off; opened /tmp/incantTest.pdf; -g /tmp/incantTest.pdf"

echo "-- the stash: show finds a form by name (stashT, showBootT; SEQ 688)."
#  ⚑ stashT -- the stash dispatch (Tony, 2026-11-17): sTASh, a registry of its own loaded at Start() from incant/stash, which
#  genLadder/stash.sh generates from the hand-kept list incant/stashList. Reached only by qualified name. ST-1 is the 2b guard.
#  H7 (SEQ 688, committed file): incant/stash's entries written into fILEs instead -> ST-1 reads bare firstLight 1 (red).
_stF=$(ip stashT)
perl -e 'alarm 60; exec @ARGV' "$B" "$_stF" > "$T/st.o" 2> "$T/st.e"; _stx=$?
_ofeq "stashT exit / sentinel" "$_stx $(grep -c '^STASHT SENTINEL' "$T/st.e")" "4 1"
_ofeq "stashT ST-1 THE 2b GUARD: after Start(), the bare names read nothing and the stash entries read their File" "$(grep '^ST-1 ' "$T/st.e" | sed 's/ *$//')" "ST-1 bare firstLight 0 bare descriptions 0 sTASh[firstLight] 1 sTASh[descriptions] 1"
_ofeq "stashT ST-2 a file on disk not on the list: refused not in the stash, nothing loaded (refusals / deferred lines before ST-4)" "$(grep -c '^REFUSED show simple -- not in the stash' "$T/st.e") $(awk '/^=== show .* deferred/{n++} END{print n+0}' "$T/st.o")" "1 1"
_ofeq "stashT ST-3 no file and no entry: refused the same way" "$(grep -c '^REFUSED show zzNoSuchForm -- not in the stash' "$T/st.e")" "1"
#  re-pinned SEQ 723 (looks by name): firstLight gained looks:=firstLightLooks, one attribute, so its list length is 13 where it was 12.
_ofeq "stashT ST-4 through the stash: drawn to test.pdf; the form in FORMs, the bare name the form, the entry File + text as fILEs' is" "$(grep -c '^=== show firstLight to /tmp/incantTest.pdf ===' "$T/st.o") / $(grep '^ST-4 FORMs' "$T/st.e" | sed 's/ *$//')" "1 / ST-4 FORMs[firstLight] 13 bare firstLight 13 sTASh[firstLight] 2 fILEs[utilities] 2 FORMs[simple] 0"
#  ⚑ showBootT -- show(firstLight) after Start(); alone writes output.pdf, which is Tony's: set aside here and put back.
#  H7 (SEQ 688, committed file): showFinish calling showForm by its bare name -> SB-1 has no draw line (the name binds when the
#  body is first built, with the search list of that moment, and Utilities is not on it).
_sbF=$(ip showBootT)
_sbOut=IncantForms/PDF/output.pdf
rm -f "$T/sb.keep"; [ -f "$_sbOut" ] && mv "$_sbOut" "$T/sb.keep"
perl -e 'alarm 60; exec @ARGV' "$B" "$_sbF" > "$T/sb.o" 2> "$T/sb.e"; _sbx=$?
_sbNew=0; [ -s "$_sbOut" ] && _sbNew=1
rm -f "$_sbOut"; [ -f "$T/sb.keep" ] && mv "$T/sb.keep" "$_sbOut"
_ofeq "showBootT exit / sentinel" "$_sbx $(grep -c '^SHOWBOOTT SENTINEL' "$T/sb.e")" "0 1"
_ofeq "showBootT SB-1 deferred, then drawn to output.pdf by the continuation" "$(grep '^=== show firstLight' "$T/sb.o" | sed 's/ *$//' | tr '\n' '|')" "=== show firstLight deferred: what it needs loads after this statement, then it draws ===|=== show firstLight to IncantForms/PDF/output.pdf ===|"
_ofeq "showBootT SB-2 a new output.pdf was written (Tony's put back)" "$_sbNew" "1"

echo "-- the tabs form, respelled as tabForm: definitions only, placeholders only (tabFormT; SEQ 700)."
#  ⚑ tabFormT -- tabs stroke 1 (Clay's dispatch, Tony's rulings of 2026-11-18): tabForm draws today's picture under defaultLook,
#  every colour and font a placeholder (tabFill tabFont cardOneFill cardTwoFill cardThreeFill, IncantForms/Controls/styles).
#  The tabs are labelled by their value; cards, tabs= and selectFill are not read yet (strokes 2-4, docs/tabsRecon.md).
#  H7 (SEQ 700, committed file, measured): tabFill out of defaultLook -> TF-3 reads the tab and the help white (r255 g255 b255).
_tfF=$(ip tabFormT)
rm -f /tmp/incantTest.pdf
perl -e 'alarm 60; exec @ARGV' "$B" "$_tfF" > "$T/tf.o" 2> "$T/tf.e"; _tfx=$?
_tfp () { awk '/^TF-4 /{exit} {print}' "$T/tf.o" | grep -A1 "^TF-AT $1 *$" | grep 'pixelAt' | sed 's/.*= //; s/ ===.*//'; }
_tf4 () { awk '/^TF-4 /{on=1} on' "$T/tf.o" | grep -A1 "^TF-AT $1 *$" | grep 'pixelAt' | sed 's/.*= //; s/ ===.*//'; }
_ofeq "tabFormT exit / sentinel / no refusal" "$_tfx $(grep -c '^TABFORMT SENTINEL' "$T/tf.e") $(grep -c '^REFUSED\|^REMOVED' "$T/tf.e")" "0 1 0"
_ofeq "tabFormT TF-1 drawn by show to test.pdf (twice, TF-4 the second); the tabs labelled by their value, in tabFont (headerFont)" "$(grep -c '^=== show tabForm to /tmp/incantTest.pdf ===' "$T/tf.o") / $(awk '/^TF-4 /{exit} $2=="drawSpans" && $3 ~ /^tab/ {printf "%s %s %s %s %s;", $3, $5, $6, $15, $17}' "$T/tf.o")" "2 / tabOne Palatino 14 3 3;tabTwo Palatino 14 3 3;tabThree Palatino 14 5 5;"
#  RE-PINNED SEQ 701 (tabs stroke 2): only the selected card is drawn, in the cards field's whole box; nothing selected is the
#  first tab, so TF-2 draws firstCard alone and TF-3's three card pixels all read cardOneFill.
_ofeq "tabFormT TF-2 the heading in headingFont (titleFont); nothing selected, so only the first card is drawn" "$(awk '/^TF-4 /{exit} $2=="drawSpans" && ($3=="heading" || $3 ~ /Card$/) {printf "%s %s %s;", $3, $5, $6}' "$T/tf.o")" "heading Palatino 24;firstCard Helvetica 12;"
#  RE-PINNED SEQ 703 (tabs stroke 3): the selected tab takes its selectFill, so TF-3's tab One reads cardOneFill; tab Three tabFill.
_ofeq "tabFormT TF-3 one pixel a region: intro pageFill, tab One (selected) cardOneFill, tab Three tabFill, the cards box all cardOneFill, help tabFill" "$(_tfp tfIntro) | $(_tfp tfTabOne) | $(_tfp tfTabThree) | $(_tfp tfCardOne) | $(_tfp tfCardTwo) | $(_tfp tfCardThree) | $(_tfp tfHelp)" "r255 g255 b255 a255 | r0 g158 b15 a255 | r175 g211 b120 a255 | r0 g158 b15 a255 | r0 g158 b15 a255 | r0 g158 b15 a255 | r175 g211 b120 a255"
_ofeq "tabFormT TF-4 tabSelected := tabThree by hand: only thirdCard drawn, and it fills the box (top and bottom pixels cardThreeFill)" "$(awk '/^TF-4 /{on=1} on && $2=="drawSpans" && $3 ~ /Card$/ {printf "%s;", $3}' "$T/tf.o") $(_tf4 tfCardOne) | $(_tf4 tfCardThree)" "thirdCard; r239 g43 b45 a255 | r239 g43 b45 a255"

#  ⚑ TF-5 -- tabs stroke 3 (Clay's dispatch, 2026-11-18): the selected tab is filled with what its selectFill holds, on the copy.
#  H7 (SEQ 703, committed file, cardsPick's rebind of the tab's fill taken out by hand): both tabs read tabFill on both pages.
_ofeq "tabFormT TF-5 the selected tab takes its card's colour, the others tabFill, and the first page's colour does not stay: page 1 One / Three, page 2 One / Three" "$(_tfp tfTabOne) $(_tfp tfTabThree) | $(_tf4 tfTabOne) $(_tf4 tfTabThree)" "r0 g158 b15 a255 r175 g211 b120 a255 | r175 g211 b120 a255 r239 g43 b45 a255"

echo "-- cards: one card shown, picked by the selected tab (cardsT; SEQ 701)."
#  ⚑ cardsT -- tabs stroke 2 (Tony's rulings, 2026-11-18): setFrame's cardsPick, on the laid-out copy. A cards field shows one member;
#  the bar's tabs:= holds a field outside the form that holds the selected tab (0: the first tab); the tab's card:= names the card.
#  H7 (SEQ 701, committed file, cardsPick's call taken out of setFrame by hand): every run draws both cards of each cards field.
_ctF=$(ip cardsT)
rm -f /tmp/incantTest.pdf
perl -e 'alarm 60; exec @ARGV' "$B" "$_ctF" > "$T/ct.o" 2> "$T/ct.e"; _ctx=$?
_ctr () { awk -v r="$1" '/^CT RUN/{n=$3} n==r && $2=="drawSpans" && $3 ~ /^ct(One|Two|X|Y)$/ {printf "%s ", $3}' "$T/ct.o"; }
_ofeq "cardsT exit / sentinel / no list errors" "$_ctx $(grep -c '^CARDST SENTINEL' "$T/ct.e") $(grep -c 'nextGroup: ERROR' "$T/ct.e")" "4 1 0"
_ofeq "cardsT CT-1 nothing selected (ctSel 0): the bar's first tab's card, and a cards field no tab points into shows its first" "$(_ctr 1)" "ctOne ctX "
_ofeq "cardsT CT-2 ctSel := ctB: ctB's card" "$(_ctr 2)" "ctTwo ctX "
_ofeq "cardsT CT-3 a tab with no card: refused naming it, the first shown" "$(grep -c '^REFUSED ctC -- the tab names no card' "$T/ct.e") $(_ctr 3)" "1 ctOne ctX "
_ofeq "cardsT CT-4 a card in no cards field: refused naming the tab and the card, the first shown" "$(grep -c '^REFUSED ctD -- the tab.s card ctStray is in no cards field' "$T/ct.e") $(_ctr 4)" "1 ctOne ctX "
_ofeq "cardsT CT-5 a selection that is no tab of the bar: refused naming it, the first shown" "$(grep -c '^REFUSED ctLone -- the tab bar ctBar has no tab by that name' "$T/ct.e") $(_ctr 5)" "1 ctOne ctX "
_ofeq "cardsT CT-6 the definition is never written: its ctTwo is not hidden after five layouts" "$(grep '^CT-6 ' "$T/ct.e" | sed 's/ *$//')" "CT-6 the definition's ctTwo isHidden 0"

echo "-- the tab click: selectTab and clickShow (tabClickT; SEQ 737)."
#  ⚑ tabClickT -- tabs stroke 4 (docs/tabsRecon.md): each tab's onClick:=tabClick (the form's own action) calls utilities' selectTab, which writes
#  the field the bar's tabs:= names (tabSelected, outside the form) to hold the clicked tab; clickShow(request) is click, then showForm.
#  H7 (SEQ 737, committed file, fixture alone): selectTab's write taken out -> tabSelected none after every click, every page TK-0's (TK-1..3 red);
#  clickShow's showForm taken out -> tabSelected moves, one draw in all, every page TK-0's (TK-1, TK-2, TK-4 red).
#  Pixels: tab One, Two, Three at y=62, the cards box top and low. green r0 g158 b15, blue r0 g81 b186, red r239 g43 b45, tabFill r175 g211 b120.
_tkF=$(ip tabClickT)
rm -f /tmp/incantTest.pdf
perl -e 'alarm 60; exec @ARGV' "$B" "$_tkF" > "$T/tk.o" 2> "$T/tk.e"; _tkx=$?
_tkp () { awk -v p="$1" '/^TK-PAGE/{on=($2==p)} on && /pixelAt/ {s=$0; sub(/.* = /,"",s); sub(/ a255 ===.*/,"",s); printf "%s%s", sep, s; sep=" | "}' "$T/tk.o"; }
_tks () { grep "^$1 tabSelected" "$T/tk.e" | sed 's/ *$//; s/.*tabSelected //'; }
_tkG="r0 g158 b15"; _tkB="r0 g81 b186"; _tkR="r239 g43 b45"; _tkF0="r175 g211 b120"
_ofeq "tabClickT exit / sentinel / no refusal at define" "$_tkx $(grep -c '^TABCLICKT SENTINEL' "$T/tk.e") $(grep -c '^REFUSED\|^REMOVED' "$T/tk.e")" "4 1 2"
_ofeq "tabClickT TK-0 show alone: nothing selected, tab One and the box green" "$(_tks TK-0) / $(_tkp TK-0)" "none / $_tkG | $_tkF0 | $_tkF0 | $_tkG | $_tkG"
_ofeq "tabClickT TK-1 clickShow tabThree: one call fires tabClick, selectTab, and draws; tab Three and the whole box red, tab One tabFill" "$(grep -c '^=== click tabForm tabThree fired onClick tabClick' "$T/tk.o") $(grep -c '^=== selectTab tabThree ===' "$T/tk.o") $(_tks TK-1) / $(_tkp TK-1)" "1 1 tabThree / $_tkF0 | $_tkF0 | $_tkR | $_tkR | $_tkR"
_ofeq "tabClickT TK-2 tabTwo: blue" "$(_tks TK-2) / $(_tkp TK-2)" "tabTwo / $_tkF0 | $_tkB | $_tkF0 | $_tkB | $_tkB"
_ofeq "tabClickT TK-3 tabOne: green again" "$(_tks TK-3) / $(_tkp TK-3)" "tabOne / $_tkG | $_tkF0 | $_tkF0 | $_tkG | $_tkG"
_ofeq "tabClickT TK-4 a name the form lacks: click refuses by name, clickShow draws nothing; four draws of tabForm in all; selection kept" "$(grep -c '^REFUSED tkNoSuch -- the form tabForm has no field named nosuch' "$T/tk.e") $(grep -c '^clickShow: nothing drawn for tkNoSuch -- the click refused' "$T/tk.e") $(grep -c '^=== show tabForm to /tmp/incantTest.pdf ===' "$T/tk.o") $(_tks TK-4)" "1 1 4 tabOne"
_ofeq "tabClickT TK-5 selectTab under a parent with no tabs:= refuses naming the field and the parent; tabSelected unchanged" "$(grep -c '^REFUSED tkOrphan -- its parent tkNotBar is no tab bar (tabs:=)' "$T/tk.e") $(_tks TK-5)" "1 tabOne"
_ofeq "tabClickT TK-6 the definition is never written: its thirdCard is not hidden after the clicks" "$(grep '^TK-6 ' "$T/tk.e" | sed 's/ *$//')" "TK-6 the definition's thirdCard isHidden 0"

echo "-- pour: data poured into a form (pourT; SEQ 741)."
#  ⚑ pourT -- pour:=, each, color:=contrast (Tony's first draft, 2026-11-22; Clay's dispatch). A down="*" pour:=aRegistry field's one template row
#  is copied once a member on the laid-out copy and each copy is marked with its member (pourPlan, pourRepeat); under a copy each stands for
#  the member ({each}, {each.taG}, fill:=each, {aRegistry.each}); color:=contrast is black or white from the field's own fill, black at 17.9% or more.
#  H7 (SEQ 741, committed file, fixture alone, each undone from git with an md5 check): pour's count out -> 31 rows, what fits; the mark out ->
#  14 rows with no member (no white swatch, 14 third cells, 68 refusals); the threshold out -> every swatch white and ptLight white.
_ptF=$(ip pourT)
rm -f /tmp/incantTest.pdf
perl -e 'alarm 60; exec @ARGV' "$B" "$_ptF" > "$T/pt.o" 2> "$T/pt.e"; _ptx=$?
_ptr () { awk -v r="$1" '/^PT RUN/{on=($3==r)} on' "$T/pt.o"; }
_ptc () { _ptr "$1" | awk -v f="$2" '$2=="drawSpans" && $3==f {c=$9" "$10" "$11; n[c]++} END{for (k in n) printf "%s x%d;", k, n[k]}' | tr ';' '\n' | sort | tr '\n' ';'; }
_ptp () { _ptr ptColors | grep -A1 "^PT-AT $1 *$" | grep pixelAt | sed 's/.*= //; s/ a255 ===.*//'; }
_ofeq "pourT exit / sentinel" "$_ptx $(grep -c '^POURT SENTINEL' "$T/pt.e")" "4 1"
#  RE-PINNED 2026-11-23 (SEQ 758): cOLOr gained one entry, midBlue (IncantForms/Controls/styles; Tony: the default selection colour, r0 g120 b215), so every row
#  that pours cOLOr reads 15 where it read 14: pourT PT-1..3 (PT-3's last three points moved down one row, 24 points, in the fixture), colorListT CL-2, CL-3, CL-5
#  (the page 28 taller: one row and one gap), pourDeriveT PD-1, PD-2. midBlue's swatch text is black by the contrast rule. Nothing else in these rows moved.
_ofeq "pourT PT-1 cOLOr poured: 15 rows whatever fits, names in cOLOr's order by their length (black blue darkBrown ... wall white)" "$(_ptr ptColors | awk '$2=="drawSpans" && $3=="ptName" {printf "%s ", $15}')" "5 4 9 10 4 5 9 10 7 8 11 3 10 4 5 "
_ofeq "pourT PT-2 the swatch text is the value (7 characters, 15 times) and its colour is contrast's: white on 3 (black, blue, darkBrown), black on 12" "$(_ptr ptColors | awk '$2=="drawSpans" && $3=="ptSwatch" && $15==7' | wc -l | tr -d ' ') / $(_ptc ptColors ptSwatch)" "15 / r0 g0 b0 x12;r255 g255 b255 x3;"
_ofeq "pourT PT-3 the swatch pixels are the members' colours: rows 1, 2, 14, 15; below row 15 is the page" "$(_ptp ptBlack) | $(_ptp ptBlue) | $(_ptp ptWall) | $(_ptp ptWhite) | $(_ptp ptPastEnd)" "r0 g0 b0 | r0 g81 b186 | r247 g232 b170 | r255 g255 b255 | r255 g255 b255"
_ofeq "pourT PT-4 a member with no entry in the qualified registry shows NOTHING: two third cells drawn (black 11, wall 13 characters), no warning, no tag" "$(_ptr ptColors | awk '$2=="drawSpans" && $3=="ptWhat" {printf "%s ", $15}')/ $(grep -c 'ptWhat.*no such entry\|ptWhat.*left as written' "$T/pt.e")" "11 13 / 0"
_ofeq "pourT PT-5 a registry of three in room for two: three rows; black fill white text, wall and red (#ef2b2d, 20.9%) black text" "$(_ptr ptThree | awk '$2=="drawSpans" && $3=="ptCell3" {printf "%s %s;", $15, $9}')" "5 r255;4 r0;5 r0;"
_ofeq "pourT PT-6 contrast with no pour: a blue fill white, a literal #ffffff black, no fill the text colour in effect (red)" "$(_ptr ptPlain | awk '$2=="drawSpans" {printf "%s %s %s %s;", $3, $9, $10, $11}')" "ptDark r255 g255 b255;ptLight r0 g0 b0;ptBare r239 g43 b45;"
#  PT-7 RE-PINNED (SEQ 905): an empty registry is no refusal now; it draws no row and says nothing (Tony, 2026-12-16), so its two numbers are 0 and 0.
_ofeq "pourT PT-7 refused by name: pour on a plain down; an empty registry says nothing and draws no row; each outside a poured field, a fill and two inserts" "$(grep -c '^REFUSED ptBadRows -- it names pour and is not down=' "$T/pt.e") $(grep -c '^REFUSED ptEmptyRows -- its pour registry PourEmpty has no members' "$T/pt.e") $(_ptr ptBadEmpty | grep -c drawSpans | tr -d ' ') $(grep -c '^REFUSED ptLoose -- its fill names each outside a poured field' "$T/pt.e") $(grep -c '^REFUSED ptLoose.* -- its text names each outside a poured field' "$T/pt.e")" "1 0 0 1 2"
_ofeq "pourT PT-8 a registry not on the search list is refused at define, as any := is" "$(grep -c '^REFUSED NoSuchRegistry -- a := in a define names a field' "$T/pt.e")" "1"
_ofeq "pourT PT-9 the definition is never written: one row, no each" "$(grep '^PT-9 ' "$T/pt.e" | sed 's/ *$//')" "PT-9 the definition's ptRows holds 1 row; its each attribute: 0"

#  ⚑ colorListT -- IncantForms/Windows/colorList (Tony's and Clay's form; SEQ 741), shown through the stash: tester's final shape,
#  Start(); show(colorList); with showPath pointed at test.pdf. These pin the form and that loading it leaves cOLOr alone.
#  H7 (SEQ 741, on a copy of the form with its two search lines out, the fixture pointed at it): CL-4 reads black [the darkest; ...] and
#  CL-3's swatches lose their fills (14 displayFill refusals).
#  SEQ 744: the form's two search lines are OUT (a definition found in another registry gets its own entry now), and CL-4 holds without
#  them; its H7 moves to the engine (pop.sh, registryHomeT).
#  RE-PINNED SEQ 742 (pour stage 2): colorList is the derived form now -- no template row, so the cells are pour's own (pourName, pourShow,
#  pourWhat), its descriptions are in dESCRIPTIONs, and CL-5 is new: height=fit, the page 452 high.
_clF=${CL_FILE:-$(ip colorListT)}
rm -f /tmp/incantTest.pdf
perl -e 'alarm 60; exec @ARGV' "$B" "$_clF" > "$T/cl.o" 2> "$T/cl.e"; _clx=$?
_ofeq "colorListT exit / sentinel / no refusal" "$_clx $(grep -c '^COLORLISTT SENTINEL' "$T/cl.e") $(grep -c 'REFUS\|^REMOVED' "$T/cl.e")" "0 1 0"
#  SEQ 745: tester's shape prints nothing on stderr but this fixture's own two lines (the 16 compare warnings a run are cured at their source).
_ofeq "colorListT CL-0 stderr holds this fixture's CL-4 line and its sentinel and nothing else" "$(grep -c . "$T/cl.e") $(grep -c '^CL-4 \|^COLORLISTT SENTINEL' "$T/cl.e")" "2 2"
_ofeq "colorListT CL-1 found in the stash (deferred), drawn to test.pdf" "$(grep -c '^=== show colorList deferred' "$T/cl.o") $(grep -c '^=== show colorList to /tmp/incantTest.pdf ===' "$T/cl.o")" "1 1"
_ofeq "colorListT CL-2 15 rows, the names in cOLOr's order (by length: black blue darkBrown ... wall white)" "$(awk '$2=="drawSpans" && $3=="pourName"{printf "%s ", $15}' "$T/cl.o")" "5 4 9 10 4 5 9 10 7 8 11 3 10 4 5 "
_ofeq "colorListT CL-3 15 swatches printing their value, white text on 3 and black on 12; 14 descriptions (midBlue has none)" "$(awk '$2=="drawSpans"{n[$3]++; if($3=="pourShow"){c[$9]++; if($15==7)v++}} END{print n["pourShow"], v, c["r255"], c["r0"], n["pourWhat"]}' "$T/cl.o")" "15 15 3 12 14"
_ofeq "colorListT CL-4 loading the form leaves cOLOr as it was; black's description is words, not a colour (its wording is the form's to change)" "$(grep '^CL-4 ' "$T/cl.e" | sed 's/ its description.*//') / $(grep '^CL-4 ' "$T/cl.e" | grep -c 'its description \[ [a-zA-Z]')" "CL-4 cOLOr black [ #000000 ] white [ #ffffff ] / 1"
_ofeq "colorListT CL-5 height=fit: the page is as tall as its rows need, 40 + 15 x 24 + 14 x 4 + 2 x 12" "$(grep '^=== readPDF' "$T/cl.o" | sed 's/.*size //; s/ ===.*//')" "490x480"

echo "-- pour stage 2: rows derived from what is poured; margin, gap, height=fit (pourDeriveT; SEQ 742)."
#  ⚑ pourDeriveT -- Tony ruled D1-D6, 2026-11-22 (Clay's dispatch), and with the build: kind by value; descriptions from dESCRIPTIONs by the
#  entry's name, no attribute. A down="*" pour:= field with no row has one built a member (pourPlan).
#  H7 (SEQ 742, committed file, fixture alone, each undone from git with an md5 check): the derive out -> no rows, the top 116 high; kind by
#  value out -> every show is plain text (no white, one font sample); margin out -> the title at x=- 490 wide; gap out -> rows 24 apart;
#  the fit sum out -> the top 792.
_pdF=$(ip pourDeriveT)
rm -f /tmp/incantTest.pdf
perl -e 'alarm 90; exec @ARGV' "$B" "$_pdF" > "$T/pd.o" 2> "$T/pd.e"; _pdx=$?
_pdr () { awk -v r="$1" '/^PD RUN/{on=($3==r)} on' "$T/pd.o"; }
_pdn () { _pdr "$1" | awk -v f="$2" '$2=="drawSpans" && $3==f{n++} END{print n+0}'; }
_ofeq "pourDeriveT exit / sentinel / no refusal" "$_pdx $(grep -c '^POURDERIVET SENTINEL' "$T/pd.e") $(grep -c 'REFUS\|^REMOVED' "$T/pd.e")" "0 1 0"
_ofeq "pourDeriveT PD-1 cOLOr derived: 15 names, 15 swatches printing their value (white text 3, black 12), 2 descriptions (black, wall)" "$(_pdn pdColors pourName) $(_pdr pdColors | awk '$2=="drawSpans" && $3=="pourShow"{c[$9]++; if($15==7)v++} END{print v, c["r255"], c["r0"]}') $(_pdr pdColors | awk '$2=="drawSpans" && $3=="pourWhat"{printf "%s ", $15}')" "15 15 3 12 11 13 "
_ofeq "pourDeriveT PD-2 margin, gap, fit by frame: title 12 in and 466 wide; rows 1 and 2 at y 52 and 80 (24 + 4); the top 480 high" "$(_pdr pdColors | grep 'pdTitle x=' | xargs) / $(_pdr pdColors | grep 'pourRow x=' | head -2 | awk '{printf "%s ", $3}')/ $(_pdr pdColors | grep '^pdColors x=' | awk '{print $5}')" "pdTitle x=12 y=12 w=466 h=40 / y=52 y=80 / h=480"
_ofeq "pourDeriveT PD-3 fONTs: seven samples, each in its own font; a row as tall as its sample needs" "$(_pdr pdFonts | awk '$2=="drawSpans" && $3=="pourShow"{printf "%s %s %s|", $5,$6,$7}') / $(_pdr pdFonts | grep 'pourRow x=' | awk '{printf "%s ", $5}')" ".AppleSystemUIFont 18 0|Copperplate 12 0|Courier New 24|Helvetica 10 0|Palatino 14 1|Palatino 14 0|Palatino 24 1| / h=30 h=24 h=36 h=24 h=26 h=26 h=36 "
#  PD-4 RE-PINNED 2026-11-22 (SEQ 750): 16 rows -> 17. sTYLEs gained one entry, the placeholder selectFill (IncantForms/Controls/styles), and the form pours one row per entry.
_ofeq "pourDeriveT PD-4 sTYLEs: 17 rows; emphasis's sample is red (the style applied, one r239); accent, a placeholder, is defaultLook's red swatch (black text)" "$(_pdn pdStyles pourName) $(_pdr pdStyles | awk '$2=="drawSpans" && $3=="pourShow" && $9=="r239"{n++} END{print n+0}') $(_pdr pdStyles | awk '$2=="drawSpans" && $3=="pourShow"{print $9; exit}')" "17 1 r0"
_ofeq "pourDeriveT PD-5 the same pour under a look of its own (accent blue, pageFill black): accent's swatch reads white text; one more white than by day" "$(_pdr pdStylesNight | awk '$2=="drawSpans" && $3=="pourShow"{print $9; exit}') $(_pdr pdStyles | awk '$2=="drawSpans" && $3=="pourShow" && $9=="r255"{n++} END{print n+0}') $(_pdr pdStylesNight | awk '$2=="drawSpans" && $3=="pourShow" && $9=="r255"{n++} END{print n+0}')" "r255 2 4"
_ofeq "pourDeriveT PD-6 mixed things: a # value a swatch (white on blue), plain words their own text (10 characters), no value nothing" "$(_pdr pdMixed | awk '$2=="drawSpans"{printf "%s:%s:%s ", $3,$9,$15}')" "pourName:r0:5 pourName:r0:7 pourShow:r255:7 pourName:r0:5 pourShow:r0:10 "
_ofeq "pourDeriveT PD-7 cOMMANDs: no command fired or read (no show text); capped at 792, the names of the 33 rows that fit are drawn and no row is left unframed" "$(_pdn pdCmds pourShow) $(_pdr pdCmds | grep '^pdCmds x=' | awk '{print $5}') $(_pdn pdCmds pourName) $(_pdr pdCmds | grep -c 'pourRow x=- y=- w=- h=24')" "0 h=792 33 0"
_ofeq "pourDeriveT PD-8 height=fit with a member of no height: the cap, said by name" "$(grep -c '^setFrame: pdOpen names height=fit and 1 of its members name no height of their own; it takes the cap, 792' "$T/pd.e") $(_pdr pdOpen | grep '^pdOpen x=' | awk '{print $5}')" "1 h=792"
_ofeq "pourDeriveT PD-9 the definition is never written: no rows on it, pour still there" "$(grep '^PD-9 ' "$T/pd.e" | sed 's/ *$//')" "PD-9 the definition's pdRows holds 0 rows; pour still on it: 1"
#  ⚑ describedTwice -- a name described in two places is named, never silently overwritten (Tony, 2026-11-22): genLadder/describedTwice.sh.
mkdir -p "$T/dt"; printf 'register(dESCRIPTIONs);\ndefine\n    black="one";\n    ;\nbail();\n' > "$T/dt/a"; printf 'register(dESCRIPTIONs);\ndefine\n    black="two";\n    white="w";\n    ;\nregister(FORMs);\ndefine\n    black="not a description";\n    ;\n' > "$T/dt/b"
_dtOut=$(bash genLadder/describedTwice.sh 2>&1); _dtx=$?
_dtBad=$(bash genLadder/describedTwice.sh "$T/dt" 2>&1); _dtbx=$?
_ofeq "describedTwice the form files: none described twice (exit / line)" "$_dtx $(echo "$_dtOut" | sed 's/^ *//; s/: [0-9]* descriptions/: N descriptions/')" "0 ok    describedTwice: N descriptions, none described twice"
_ofeq "describedTwice control, two files describing black (a third black under FORMs is not a description): named once, white not named (exit / named / lines)" "$_dtbx $(echo "$_dtBad" | grep -c 'DESCRIBED TWICE black -- .*dt/a:3 .*dt/b:3') $(echo "$_dtBad" | wc -l | tr -d ' ')" "1 1 1"

echo "-- the IBkant skeleton: the kant wiki as a kant form (ibkantT)."
#  ⚑ ibkantT -- IBkant's skeleton (Tony, 2026-11-13): one window, three page forms held in one field, a contents column whose clicks write the
#  holding field, and page bodies poured by name from IncantForms/IBkant/text. IB-5's expected counts are computed here from the text file.
_ibF=$(ip ibkantT)
perl -e 'alarm 60; exec @ARGV' "$B" "$_ibF" > "$T/ib.o" 2> "$T/ib.e"; _ibx=$?
_ibt () { awk -v want="$1" '/^IB PAGE/{b=$3} /^=== drawSpans/ && b==want { printf "%s%s", sep, $3; sep=" " }' "$T/ib.o"; }
_ibc () { awk -v want="$1" '/^IB PAGE/{b=$3} /^=== click/ && b==want { s=$0; sub(/^=== click /,"",s); sub(/ ===.*/,"",s); printf "%s%s", sep, s; sep=" / " }' "$T/ib.o"; }
_ibb () { awk -v want="$1" -v f="$2" '/^IB PAGE/{b=$3} /^=== drawSpans/ && b==want && $3==f { s=$0; sub(/.* drawn /,"drawn ",s); sub(/ next .* paragraphs/," paragraphs",s); sub(/ runs.*/,"",s); print s }' "$T/ib.o"; }
#  _ibn <page>: the characters that page's passage should draw, counted from the text file itself: marks taken out, each paragraph's white space
#  runs made one space, the paragraphs' lengths added. RE-PINNED 2026-11-13 (gap 1): a page is ONE passage holding its own paragraphs and runs.
_ibn () { perl -0777 -e '$n=shift; $_=<>; /^    \Q$n\E=\((.*?)#\);/ms or do { print "nopassage"; exit }; $t=$1; $t=~s/\{[A-Za-z0-9]+:\s*//g; $t=~s/\}//g; $c=0; for (split /\n\s*\n/, $t){ s/\s+/ /g; s/^ | $//g; $c+=length } print $c' "$1" IncantForms/IBkant/text; }
_ibu () { awk -v want="$1" -v f="$2" '/^IB PAGE/{b=$3} /^=== drawSpans/ && b==want && $3==f { s=$0; sub(/.* runs /,"runs ",s); sub(/ ===.*/,"",s); print s }' "$T/ib.o"; }
_ibr () { grep "^$1 " "$T/ib.e" | sed "s/^$1 //" | xargs; }
_ofeq "ibkantT exit / sentinel" "$_ibx $(grep -c '^IBKANTT SENTINEL' "$T/ib.e")" "0 1"
_ofeq "ibkantT IB-1 the first page is Welcome: title, the three contents entries, then the page's head and body; no listener run" "$(_ibr IB-1) / $(_ibt first)" "runs 0 / ibTitle toWelcome toFields toForms ibWelcomeHead ibWelcomeBody"
_ofeq "ibkantT IB-2 a click on toFields: selected, onClick fired showFields, one run, and the page is Fields" "$(_ibr IB-2) / $(_ibc fields) / $(_ibt fields)" "runs 1 selected toFields / IBkant toFields selected / IBkant toFields fired onClick showFields / ibTitle toWelcome toFields toForms ibFieldsHead ibFieldsBody"
_ofeq "ibkantT IB-3 a click on toForms: two runs, the page is Forms" "$(_ibr IB-3) / $(_ibt forms)" "runs 2 selected toForms / ibTitle toWelcome toFields toForms ibFormsHead ibFormsBody"
_ofeq "ibkantT IB-4 a click on toWelcome: three runs, and the body reads as on the first page" "$(_ibr IB-4) / $(_ibb welcome ibWelcomeBody)" "runs 3 selected toWelcome / $(_ibb first ibWelcomeBody)"
_ofeq "ibkantT IB-5 THE WORDS COME FROM THE TEXT FILE: each body draws all of its ONE passage (length counted from the file, marks out), in the passage's own two paragraphs; nothing left as written" "$(_ibb first ibWelcomeBody) / $(_ibb fields ibFieldsBody) / $(_ibb forms ibFormsBody) / $(grep -c 'left as written' "$T/ib.e")" "drawn $(_ibn welcome) of $(_ibn welcome) paragraphs 2 of 2 / drawn $(_ibn fields) of $(_ibn fields) paragraphs 2 of 2 / drawn $(_ibn forms) of $(_ibn forms) paragraphs 2 of 2 / 0"
_ofeq "ibkantT IB-6 (gap 1) THE PASSAGE'S OWN RUNS: welcome 1, fields 2, forms 1; and the counts above are numbers, not a missing passage" "$(_ibu first ibWelcomeBody) / $(_ibu fields ibFieldsBody) / $(_ibu forms ibFormsBody) / $(_ibn welcome) $(_ibn fields) $(_ibn forms)" "runs 1 / runs 2 / runs 1 / 438 460 416"

echo ""
#  ⚑ ibStashT -- IBkant shown through the stash (Tony's ruling, 2026-12-01, on SEQ 817): tester's shape, Start(); show(IBkant);
#  with showPath pointed at test.pdf. Before IBkant joined incant/stashList the same lines gave "REFUSED show IBkant -- not in the stash".
#  H7 (measured 2026-12-01, a scratch dir whose incant/stash lacks the IBkant line): IS-1 reads 0 0 and IS-2 holds the refusal.
_isF=$(ip ibStashT)
rm -f /tmp/incantTest.pdf
perl -e 'alarm 60; exec @ARGV' "$B" "$_isF" > "$T/is.o" 2> "$T/is.e"; _isx=$?
_ofeq "ibStashT exit / sentinel" "$_isx $(grep -c '^IBSTASHT SENTINEL' "$T/is.e")" "0 1"
_ofeq "ibStashT IS-1 found in the stash (deferred), drawn to test.pdf" "$(grep -c '^=== show IBkant deferred' "$T/is.o") $(grep -c '^=== show IBkant to /tmp/incantTest.pdf ===' "$T/is.o")" "1 1"
_ofeq "ibStashT IS-2 stderr holds this fixture's sentinel and nothing else: no refusal, no warning" "$(grep -c . "$T/is.e") $(grep -c '^IBSTASHT SENTINEL' "$T/is.e")" "1 1"
_ofeq "ibStashT IS-3 the first page is Welcome: title, the three contents entries, the page's head and body, all of each drawn" "$(awk '$2=="drawSpans"{printf "%s%s %s/%s", sep, $3, $15, $17; sep=" "}' "$T/is.o")" "ibTitle 6/6 toWelcome 7/7 toFields 6/6 toForms 5/5 ibWelcomeHead 9/9 ibWelcomeBody 438/438"
echo "-- a passage carries its own paragraphs and runs: IBkant gap 1 (passageT)."
#  ⚑ passageT -- IBkant gap 1 (Tony, 2026-11-13): an insert's text is read as text, by typeset's own grammar. Its blank lines split paragraphs and its
#  marks open and close runs. BORN RED, read on the tree before the build: PG-1 "drawn 27 of 27" (one paragraph), PG-2 "drawn 33 of 33" (the marks
#  printed), PG-4 18, PG-7 17, PG-8 31 / 23, PG-9 32 in 2 paragraphs, PG-6's warning 0. PG-3's and PG-5's counts read the same before and after; PG-5 is
#  the guard on a wrong build (a passage's brace closing the holder's run reads 10). H7 is in the seal.
_pgF=$(ip passageT)
perl -e 'alarm 60; exec @ARGV' "$B" "$_pgF" > "$T/pg.o" 2> "$T/pg.e"; _pgx=$?
_pgl () { grep -h "^=== drawSpans $1 " "$T/pg.o" | sed 's/.* drawn /drawn /; s/ next end//; s/ valign.*align [a-z]*//; s/ ===//' | xargs; }
_ofeq "passageT exit / sentinel / nothing clipped" "$_pgx $(grep -c '^PASSAGE SENTINEL' "$T/pg.e") $(grep -c 'does not fit' "$T/pg.e")" "0 1 0"
_ofeq "passageT PG-1 a passage's blank line splits paragraphs: 15 and 11 characters, two paragraphs" "$(_pgl pgTwo)" "drawn 26 of 26 paragraphs 2 of 2 runs 0"
_ofeq "passageT PG-2 a passage's run is a run: 21 characters (the marks take no room), one run" "$(_pgl pgRun)" "drawn 21 of 21 paragraphs 1 of 1 runs 1"
_ofeq "passageT PG-3 a run open at the insert ends at the passage's paragraph break; its closing brace is then text: 17 and 14" "$(_pgl pgHost)" "drawn 31 of 31 paragraphs 2 of 2 runs 1"
_ofeq "passageT PG-4 a run the passage leaves open ends with the passage: a b c d, one run; and a closing brace after it is text, 10 characters (9 if the run were still open; H7 2026-11-13)" "$(_pgl pgOpen) / $(_pgl pgEnded)" "drawn 7 of 7 paragraphs 1 of 1 runs 1 / drawn 10 of 10 paragraphs 1 of 1 runs 1"
_ofeq "passageT PG-5 a passage's closing brace never closes the holder's run: it is text, 11 characters" "$(_pgl pgBrace)" "drawn 11 of 11 paragraphs 1 of 1 runs 1"
_ofeq "passageT PG-6 an insert inside a passage is left as written (17, not the 16 of alpha beta) and warned by name, once" "$(_pgl pgNest) / $(grep -c '^drawSpans: WARNING pgNest -- inserted text holds an insert of its own; left as written' "$T/pg.e") $(grep -c 'holds an insert of its own' "$T/pg.e")" "drawn 17 of 17 / 1 1"
_ofeq "passageT PG-7 a form field's text is read the same way ({name}): m n o with one run; the control, a plain passage, is unchanged at 14" "$(_pgl pgField) / $(_pgl pgPlain)" "drawn 5 of 5 paragraphs 1 of 1 runs 1 / drawn 14 of 14"
_ofeq "passageT PG-8 text around a passage joins its first and last paragraphs (17 and 13); a (...#) literal's real blank line splits (13 and 9; its single line end breaks a line, so pgLit is 90 high since 2026-12-02 to hold its four lines)" "$(_pgl pgGap) / $(_pgl pgLit)" "drawn 30 of 30 paragraphs 2 of 2 runs 0 / drawn 22 of 22 paragraphs 2 of 2 runs 0"
_ofeq "passageT PG-9 the insert's own blank line still ends the paragraph after it: three paragraphs" "$(_pgl pgAfter)" "drawn 31 of 31 paragraphs 3 of 3 runs 0"

echo "-- the first image: forms step 8."
#  ⚑ imageT -- displayImage (Tony, 2026-11-10, SEQ 609): one argument, fit fill (cover, centred, cropped), refusals by name. The test image is
#  IncantForms/Images/bands.png, 40 x 20: 5 white rows, then green red blue green bands 10 wide. REGISTERED BEFORE THE BUILD.
_imF=$(ip imageT)
perl -e 'alarm 30; exec @ARGV' "$B" "$_imF" > "$T/im.o" 2> "$T/im.e"; _imx=$?
_imp () { for _pt in "$@"; do grep -h "^=== pixelAt imTop ($_pt) " "$T/im.o" | head -1 | sed 's/.*= r\([0-9]*\) g\([0-9]*\) b\([0-9]*\) a.*/\1,\2,\3/' | awk -F, '{ if ($1 > 200 && $2 > 200 && $3 > 200) print "white"; else if ($1 > 200 && $2 < 80) print "red"; else if ($3 > 200 && $1 < 80) print "blue"; else if ($2 > 120 && $1 < 80 && $3 < 80) print "green"; else if ($1 < 40 && $2 < 40 && $3 < 40) print "black"; else print "other" }'; done | xargs; }
fdRow "imageT exit / sentinel" "$_imx $(grep -c '^IMAGET SENTINEL' "$T/im.e")" "0 1" "4 1"
fdRow "imageT IM-1 FILL: imSquare shows the image's middle -- red (30,60), blue (90,60), and no green at its edges (12,60) (107,60)" "$(_imp 30,60 90,60 12,60 107,60)" "white white white white" "red blue red blue"
fdRow "imageT IM-2 UPRIGHT: the image's white rows at the top (60,20), colour at the bottom (30,100)" "$(_imp 60,20 30,100)" "white white" "white red"
fdRow "imageT IM-3 CLIPPED at the frame: (5,60) and (60,112) read the top's white" "$(_imp 5,60 60,112)" "white white" "white white"
fdRow "imageT IM-4 a wide frame crops top and bottom: green red blue green at y=22; the border drawn over the image (170,10)" "$(_imp 125,22 155,22 185,22 215,22 170,10)" "white white white white black" "green red blue green black"
fdRow "imageT IM-5 the trace: imSquare 40x20 drawn 200x100 at -40,10; imWide drawn 100x50 at 120,-2.5" "$(grep -h '^=== displayImage ' "$T/im.o" | sed 's/^=== displayImage //; s/ file [^ ]*//; s/ ===$//' | tr '\n' ';')" "" "imSquare pixels 40x20 fit fill drawn 200x100 at -40,10;imWide pixels 40x20 fit fill drawn 100x50 at 120,-2.5;"
fdRow "imageT IM-6 REFUSALS by name: an unreadable file, an unknown fit, no display (count of each), and imMissing's own fill still drawn" "$(grep -c '^REFUSED imMissing -- cannot read an image from.* (displayImage)$' "$T/im.e") $(grep -c "^REFUSED imSquare -- its fit=stretch .* (displayImage)$" "$T/im.e") $(grep -c '^REFUSED imNoShow -- no display.* (displayImage)$' "$T/im.e") $(grep -h '^=== pixelAt imTop (280,60) ' "$T/im.o" | head -1 | sed 's/.*= \(r[0-9]* g[0-9]* b[0-9]*\) .*/\1/')" "0 0 0 r241 g241 b241" "1 1 1 r241 g241 b241"
fdRow "imageT IM-7 an image field's text is not drawn: drawSpans calls" "$(grep -c '^=== drawSpans ' "$T/im.o")" "0" "0"

#  ⚑ roundedT -- forms step 9 (Tony, 2026-11-11, SEQ 621 R2): rounded on displayFillRT and displayBorder. rounded is the corner radius in
#  points, on a field or its style; a bare rounded takes defaultStyle's (5). A pixel on a curve is anti-aliased, so every pixel is read
#  as a CLASS (H3: an exact value there would move with the rasteriser, not with the answer). Each white corner sits beside a painted
#  pixel of the same field. H7 (run 2026-11-11): the fixture with every rounded removed reads RD-1 "red red red red" -- the corner fills.
echo ""
echo "-- rounded (roundedT)."
_rdF=$(ip roundedT)
perl -e 'alarm 20; exec @ARGV' "$B" "$_rdF" > "$T/rd.o" 2> "$T/rd.e"; _rdx=$?
#  _rdc <node> <from> <to>: the classes of that node's pixelAt lines from..to, in order
_rdc () { grep -h "^=== pixelAt $1 " "$T/rd.o" | sed -n "$2,$3p" | sed 's/.*= r\([0-9]*\) g\([0-9]*\) b\([0-9]*\) a\([0-9]*\) ===.*/\1 \2 \3 \4/' | awk '
    { c = "other"
      if ($4 == 0) c = "clear"
      else if ($1 >= 250 && $2 >= 250 && $3 >= 250) c = "white"
      else if ($1 >= 200 && $2 <= 80 && $3 <= 80) c = "red"
      else if ($1 <= 40 && $2 <= 110 && $3 >= 150) c = "blue"
      else if ($1 == 175 && $2 == 211 && $3 == 120) c = "green"
      else if ($1 == 0 && $2 == 158 && $3 == 15) c = "green2"
      else if ($1 == 0 && $2 == 0 && $3 == 0) c = "black"
      else if ($1 <= 40 && $2 <= 40 && $3 <= 40) c = "dark"
      else if ($1 == $2 && $2 == $3 && $1 >= 150) c = "shade"
      printf "%s%s", (NR > 1 ? " " : ""), c } END { print "" }'; }
#  RE-PIN (SEQ 968, 2027-01-01; Tony, 08:43: "rounded should work like border, just a rounded border"): a field that names rounded and no border is
#  now stroked one point wide, so three rows' EDGE pixels are the line: RD-1's edge middle (20,0) red -> black; RD-6's (10,0), where the circle touches
#  the edge, red -> dark (a blend of the line and white; the class dark, r g b all at most 40, is new with this re-pin and no other row's pixel falls
#  in it); RD-8's (0,140) clear -> black (simple itself is rounded, so that is simple's own line down its left edge) and (2,142) green -> other (on
#  fourth's arc, a blend of the line and lightGreen). No other row in either fleet moved.
_ofeq "roundedT exit / sentinel" "$_rdx $(grep -c '^ROUNDED SENTINEL' "$T/rd.e")" "4 1"
_ofeq "roundedT RD-1 bare rounded, the default radius 5: corner (0,0), then (2,2), edge middle (20,0) is the line, centre (20,10)" "$(_rdc rdPlain 1 4)" "white red black red"
_ofeq "roundedT RD-2 rounded=10.0: (2,22) white where radius 5 paints, (3,23) red, the four corners white" "$(_rdc rdPlain 5 10)" "white red white white white white"
_ofeq "roundedT RD-3 a plain border on a rounded field follows the corner: (0,0), edge (20,0), inside (20,2), on the arc (3,3), inside it (6,6)" "$(_rdc rdEdge 1 5)" "white blue green blue green"
_ofeq "roundedT RD-4 rounded from the style (rounded=8): (0,0), (1,1), (4,4), centre (20,10)" "$(_rdc rdMore 1 4)" "white white blue blue"
_ofeq "roundedT RD-5 no rounded stays square: corner (0,20)" "$(_rdc rdMore 5 5)" "red"
_ofeq "roundedT RD-6 a radius past half the side draws at half: (0,0), (2,2), centre (10,10), edge middle (10,0) where the line touches" "$(_rdc rdBigTop 1 4)" "white white red dark"
_ofeq "roundedT RD-7 a value that is not a number refuses by name (count) and draws square: corner (0,0)" "$(grep -c "^REFUSED rdBad -- rounded's value is not a radius.* (roundedOf)$" "$T/rd.e") $(_rdc rdBadTop 1 1)" "1 red"
#  RE-PIN (SEQ 622 R0, R1, 2026-11-11): simple's width=50% and its second text field restored, so the points moved: was "wrap (100,135), two (220,70)"
#  reading "clear green green white red". three is 50% of 400, so its leftBorder sits at x=200: that pixel is the percent row.
_ofeq "roundedT RD-8 the simple form as a PDF, read back: simple's own line at fourth's corner (0,140), fourth's arc (2,142), its centre (200,170), wrap (98,70), two (150,70), three's leftBorder at 50% (200,70), three (300,70)" "$(_rdc pdfRead 1 7)" "black other green white red black white"
_ofeq "roundedT RD-8 the PDF is one page, simple's frame" "$(grep -h '^=== readPDF pdfRead' "$T/rd.o" | sed 's/.*pdfRead //; s/ ===.*//')" "pages 1 size 400x200"
#  ⚑ RD-9 to RD-13 -- ROUNDED IS A BORDER (Clay's GO 2 of 2027-01-01 15:40; Tony's ruling of 08:43; SEQ 968, assigned by Clod; branch rounded-border).
#  Two seats: displayBorder (GroupDraw.twk) strokes a field that names rounded and no border one point wide, and drawBorder (utilities) calls it for
#  such a field. border=N beside rounded is the width, as before (RD-3). displayBorder asks the radius QUIETLY (roundedAsk), so RD-7's refusal is still
#  said once, by the fill. AS READ, NOT RULED: a border written 0 beside rounded draws no line; rounded=0 is square and draws none (RD-12).
#  H7 (trunk's binary and utilities, 2027-01-01): RD-9, RD-10 and RD-13 go red (no line: the edge reads the fill, or white); RD-11 and RD-12 are the
#  controls and read the same there.
_ofeq "roundedT RD-9 rounded alone draws the line, one point wide, in strokeColor: corner (0,0), edge middle (20,0), just inside (20,1), on the arc (3,3), inside it (6,6)" "$(_rdc rdLineTop 1 5)" "white blue green blue green"
_ofeq "roundedT RD-10 rounded on a field with no fill draws the line alone, black: corner (0,0), edge middle (20,0), left edge (0,20), centre (20,20)" "$(_rdc rdOpenTop 1 4)" "white black black white"
_ofeq "roundedT RD-11 border rounded, both written, reads as rounded alone: corner (0,0), edge middle (20,0), just inside (20,1)" "$(_rdc rdBothTop 1 3)" "white blue green"
_ofeq "roundedT RD-12 as read: a border written 0 beside rounded draws no line (20,0); rounded=0 is square with no line, corner (0,20) and edge (20,39)" "$(_rdc rdZeroTop 1 3)" "red red red"
_ofeq "roundedT RD-13 rounded from a style draws the line too: edge middle (20,0), centre (20,20)" "$(_rdc rdStyleTop 1 2)" "black blue"

#  ⚑ shadowT -- shadow, a field attribute (Tony, 2026-11-11, SEQ 622 R3): one part of the field is drawn with a shadow -- its fill, else its
#  border, else its text -- 2 right, 2 down, blur 3, black at 30%. A shaded pixel is a CLASS (an even grey, not white): its exact value is the
#  rasteriser's. SH-2 is the control beside SH-1: the same box with no shadow reads white at the same three points.
echo ""
echo "-- shadow (shadowT)."
_shF=$(ip shadowT)
perl -e 'alarm 30; exec @ARGV' "$B" "$_shF" > "$T/sh.o" 2> "$T/sh.e"; _shx=$?
_shc () { grep -h "^=== pixelAt $1 " "$T/sh.o" | sed -n "$2,$3p" | sed 's/.*= r\([0-9]*\) g\([0-9]*\) b\([0-9]*\) a\([0-9]*\) ===.*/\1 \2 \3 \4/' | awk '
    { c = "other"
      if ($4 == 0) c = "clear"
      else if ($1 >= 250 && $2 >= 250 && $3 >= 250) c = "white"
      else if ($1 >= 200 && $2 <= 80 && $3 <= 80) c = "red"
      else if ($1 == 0 && $2 == 0 && $3 == 0) c = "black"
      else if ($1 == 247 && $2 == 232 && $3 == 170) c = "wall"
      else if ($1 == $2 && $2 == $3 && $1 >= 150) c = "shade"
      else if ($1 < 247 && $1 >= 200 && $2 < 232 && $2 >= 190 && $3 <= 170 && $3 >= 130) c = "shadedWall"
      printf "%s%s", (NR > 1 ? " " : ""), c } END { print "" }'; }
_shn () { grep -h "^=== pixelAt $1 " "$T/sh.o" | grep -vc 'r255 g255 b255 a255'; }
_ofeq "shadowT exit / sentinel" "$_shx $(grep -c '^SHADOW SENTINEL' "$T/sh.e")" "0 1"
_ofeq "shadowT SH-1 a fill's shadow falls right and down: inside (20,20), below right (41,41), right (42,25), below (25,42), then above left (7,7), left (7,25), above (25,7)" "$(_shc shBoxTop 1 7)" "red shade shade shade white white white"
_ofeq "shadowT SH-2 the same box with no shadow: (41,41) (42,25) (25,42)" "$(_shc shPlainTop 1 3)" "white white white"
_ofeq "shadowT SH-3 a border with no fill carries the shadow: the line (10,25), outside right (42,25), inside the left line (13,25), outside left (7,25)" "$(_shc shLineTop 1 4)" "black shade shade white"
_ofeq "shadowT SH-4 text with no fill and no border carries the shadow: more non-white pixels than the same word with none (4800 read of each)" "$([ "$(_shn shWordTop)" -gt "$(_shn shBareTop)" ] && [ "$(_shn shBareTop)" -gt 0 ] && echo more || echo "not more: $(_shn shWordTop) $(_shn shBareTop)") $(grep -hc '^=== pixelAt shWordTop ' "$T/sh.o") $(grep -hc '^=== pixelAt shBareTop ' "$T/sh.o")" "more 4800 4800"
_ofeq "shadowT SH-6 a shadow does not reach a child (SEQ 623 R1): the parent's shadow (42,25), the child (20,20), then beside the child (26,26) (27,20) the parent's own red, exact" "$(_shc shKidTop 1 1) $(grep -h '^=== pixelAt shKidTop ' "$T/sh.o" | sed -n '2,4p' | sed 's/.*= \(r[0-9]* g[0-9]* b[0-9]* a[0-9]*\) ===.*/\1/' | tr '\n' '/')" "shade r0 g81 b186 a255/r239 g43 b45 a255/r239 g43 b45 a255/"
_ofeq "shadowT SH-5 shForm as a PDF, read back: the card (60,100), its shadow on the wall (142,162), the ring's border (180,115), the wall (20,100)" "$(_shc pdfRead 1 4)" "white shadedWall black wall"

#  ⚑ styleScopeT -- the style ruling (Tony, 2026-11-11, SEQ 622 R2): the style applies as the leftmost attribute; an attribute after it applies to
#  the field only and does not reach its children. SS-1 to SS-3 hold today. SS-4 pins what does NOT: text's font, colour and align still come
#  from the enclosing field's own attributes (drawText's climb). Pinned as it reads, to be re-pinned when ruled; firstLight relies on it.
echo ""
echo "-- style scope (styleScopeT)."
_ssF=$(ip styleScopeT)
perl -e 'alarm 20; exec @ARGV' "$B" "$_ssF" > "$T/ss.o" 2> "$T/ss.e"; _ssx=$?
_ssc () { grep -h "^=== pixelAt $1 " "$T/ss.o" | sed -n "$2,$3p" | sed 's/.*= \(r[0-9]* g[0-9]* b[0-9]* a[0-9]*\) ===.*/\1/' | sed -e 's/r239 g43 b45 a255/red/' -e 's/r0 g81 b186 a255/blue/' -e 's/r0 g158 b15 a255/green/' -e 's/r0 g0 b0 a255/black/' -e 's/r255 g255 b255 a255/white/' | tr '\n' ' ' | sed 's/ $//'; }
_ofeq "styleScopeT exit / sentinel" "$_ssx $(grep -c '^STYLESCOPE SENTINEL' "$T/ss.e")" "4 1"
_ofeq "styleScopeT SS-1 a field's fill, border and rounded do not reach its child: the kid's edges (30,10) (10,30) show the parent's fill" "$(_ssc ssA 1 2)" "red red"
_ofeq "styleScopeT SS-2 a field's style does not reach its child: the leaf's border (11,30), its square corner (10,10), its inside (30,30)" "$(_ssc ssB 1 3)" "black black blue"
_ofeq "styleScopeT SS-3 an attribute after the style overrides it on that field: fill (30,30), border (1,30), square corner (0,0)" "$(_ssc ssC 1 3)" "red green green"
_sst () { grep -h "^=== drawSpans $1 " "$T/ss.o" | sed 's/.*font \(.*\) color \(r[0-9]* g[0-9]* b[0-9]*\) .*valign \([a-z]*\) align \([a-z]*\) ===/\1 \2 \3 \4/'; }
#  SEQ 623 R0 (Tony, 2026-11-11): text properties inherit, box properties do not, whether set as an attribute or in a style. SS-4 is therefore AS RULED
#  (its label was "TODAY, not as ruled" at seal 452; the value is unchanged). SS-5 and SS-7: a held style's (style:=) text properties reach the children.
#  SS-6 (SEQ 624 R0, 2026-11-11): style="name" is RETIRED; style:= is the only spelling. The quoted form is refused by name and the field has no
#  style: no fill, and nothing for its children. The row that pinned the old gap (the quoted style filled its field, blue) went with the ruling.
_ofeq "styleScopeT SS-5 a held style's font, color, valign and align reach a child two levels down; its fillColor paints the field itself (1,1)" "$(_sst ssDkid) $(_ssc ssD 1 1)" "Palatino 24 1 r0 g158 b15 bottom center blue"
_ofeq "styleScopeT SS-6 a quoted style name is refused by name (at least once) and gives the field no style: its child's text is the default, its own (1,1) unpainted" "$([ "$(grep -c '^REFUSED ssE -- its style is not held; write style:=name' "$T/ss.e")" -gt 0 ] && echo refused || echo silent) $(_sst ssEkid) $(grep -h '^=== pixelAt ssE ' "$T/ss.o" | sed 's/.*= //; s/ ===.*//')" "refused Helvetica 12 0 r0 g0 b0 top left r0 g0 b0 a0"
_ofeq "styleScopeT SS-7 a child's own color wins over the inherited style's; the style's font, valign and align still arrive" "$(_sst ssFkid)" "Palatino 24 1 r239 g43 b45 bottom center"
_ofeq "styleScopeT SS-4 text properties inherit (SEQ 623 R0): the kid's text takes the parent's own font, color and align" "$(grep -h '^=== drawSpans ssKid ' "$T/ss.o" | sed 's/.*font \(.*\) color \(r[0-9]* g[0-9]* b[0-9]*\) .*align \([a-z]*\) ===/\1 \2 \3/')" "Palatino 24 1 r0 g158 b15 center"

#  ⚑ opacityT -- opacity, a box property (Tony, 2026-11-11, SEQ 623): a number 0..1 on a field or its style; the field's own fill, border and text
#  are drawn at it (CGContextSetAlpha inside each floor method's saved state); it does not reach a child. Black at 0.5 on white is r127, exact
#  arithmetic, so the bitmap rows pin values. The PDF row compares its four points with each other, not with numbers (the read-back is rasterised).
echo ""
echo "-- opacity (opacityT)."
_opF=$(ip opacityT)
perl -e 'alarm 30; exec @ARGV' "$B" "$_opF" > "$T/op.o" 2> "$T/op.e"; _opx=$?
_opp () { grep -h "^=== pixelAt $1 " "$T/op.o" | sed -n "$2,$3p" | sed 's/.*= \(r[0-9]* g[0-9]* b[0-9]* a[0-9]*\) ===.*/\1/' | sed -e 's/r127 g127 b127 a255/grey/' -e 's/r0 g0 b0 a255/black/' -e 's/r255 g255 b255 a255/white/' -e 's/r0 g81 b186 a255/blue/' -e 's/r127 g168 b220 a255/halfBlue/' | tr '\n' ' ' | sed 's/ $//'; }
_opd () { grep -h "^=== pixelAt $1 " "$T/op.o" | sed 's/.*= r\([0-9]*\) .*/\1/' | sort -n | head -1; }
_ofeq "opacityT exit / sentinel" "$_opx $(grep -c '^OPACITY SENTINEL' "$T/op.e")" "4 1"
_ofeq "opacityT OP-1 a fill at 0.5 (15,15), the same fill with none (45,15), a border at 0.5 (1,45), a fill at 0 (45,45)" "$(_opp opA 1 4)" "grey black grey white"
_ofeq "opacityT OP-2 opacity does not reach a child: the parent at 0.5 (45,45); its child with none of its own (20,20)" "$(_opp opB 1 2)" "grey black"
_ofeq "opacityT OP-3 opacity from the style (15,15); the field's own opacity=1 over the style's (45,15); opacity=3 refused by name (count) and drawn opaque (15,45)" "$(_opp opC 1 3) $(grep -c "^REFUSED opBad -- opacity's value is not a number from 0 to 1.* (opacityOf)$" "$T/op.e")" "halfBlue blue black 1"
_ofeq "opacityT OP-4 text at 0.5: the darkest pixel on row y=18 is r127 where the same text with none reaches r0 (120 read of each)" "$(_opd opWordTop) $(_opd opBareTop) $(grep -hc '^=== pixelAt opWordTop ' "$T/op.o") $(grep -hc '^=== pixelAt opBareTop ' "$T/op.o")" "127 0 120 120"
#  OP-6 (SEQ 625 C1, 2026-11-11): opacity=0 must draw CLEAR, not read as absent and draw opaque. The floor asks whether the attribute exists
#  (get), never whether its value is true, so a 0 is a value. The fourth pixel is the control: the same fill with no opacity is black.
_ofeq "opacityT OP-6 opacity=0 is fully clear: a fill (15,15), from a style (45,15), a border (1,45); the same fill with none (45,45)" "$(_opp opZ 1 4)" "white white white black"
_ofeq "opacityT OP-6 text at opacity=0 leaves no ink: the darkest pixel on row y=18 (120 read), beside the plain word's r0" "$(_opd opZwordTop) $(grep -hc '^=== pixelAt opZwordTop ' "$T/op.o") $(_opd opBareTop)" "255 120 0"
_ofeq "opacityT OP-5 opForm as a PDF, read back: red alone, blue alone, their overlap and the wall are four different colours; red alone is not full red; the wall is the wall" "$(grep -h '^=== pixelAt pdfRead ' "$T/op.o" | sed 's/.*= //; s/ ===.*//' | sort -u | wc -l | tr -d ' ') $(grep -h '^=== pixelAt pdfRead ' "$T/op.o" | sed -n 1p | grep -c 'r239 g43 b45') $(grep -h '^=== pixelAt pdfRead ' "$T/op.o" | sed -n 4p | sed 's/.*= //; s/ ===.*//')" "4 0 r247 g232 b170 a255"

#  ⚑ italicT -- italic, a text property (Tony, 2026-11-11, SEQ 624 W1): bare italic on a field or in its held style draws the font's italic face
#  (by trait); it inherits as font and color do; italic=off turns it off below. The trace line ends " italic" only when the face DRAWN has the
#  trait, so a row reads the font that was used, not the request. IT-1 also compares the pixels of the slanted and the upright word.
echo ""
echo "-- italic (italicT)."
_itF=$(ip italicT)
perl -e 'alarm 60; exec @ARGV' "$B" "$_itF" > "$T/it.o" 2> "$T/it.e"; _itx=$?
_itt () { for _n in "$@"; do _l=$(grep -h "^=== drawSpans $_n " "$T/it.o"); case "$_l" in "") printf 'missing ';; *" italic ===") printf 'italic ';; *) printf 'upright ';; esac; done | sed 's/ $//'; }
_itp () { grep -h "^=== pixelAt $1 " "$T/it.o" | sed 's/.*= //'; }
_ofeq "italicT exit / sentinel" "$_itx $(grep -c '^ITALIC SENTINEL' "$T/it.e")" "0 1"
_ofeq "italicT IT-1 a field's own italic, beside the same text with none: the faces drawn" "$(_itt itOwn itPlain)" "italic upright"
_itp itOwnTop > "$T/it.a"; _itp itPlainTop > "$T/it.b"
_ofeq "italicT IT-1 the two words do not paint the same pixels (4800 read of each; some differ, and each has ink)" "$(wc -l < "$T/it.a" | tr -d ' ') $(wc -l < "$T/it.b" | tr -d ' ') $([ "$(paste "$T/it.a" "$T/it.b" | awk -F'\t' '$1 != $2' | wc -l)" -gt 0 ] && echo differ || echo same) $([ "$(grep -vc 'r255 g255 b255' "$T/it.a")" -gt 0 ] && [ "$(grep -vc 'r255 g255 b255' "$T/it.b")" -gt 0 ] && echo ink || echo blank)" "4800 4800 differ ink"
_ofeq "italicT IT-2 italic inherits from an enclosing field's attribute, two levels down; IT-3 from a held style" "$(_itt itKid itStKid)" "italic italic"
_ofeq "italicT IT-4 a child's italic=off turns it off under an italic parent" "$(_itt itOff)" "upright"
_ofeq "italicT IT-5 a font with no italic face warns by name (count) and draws upright" "$(grep -c '^drawSpans: WARNING itNone -- its font has no italic face; drawn upright' "$T/it.e") $(_itt itNone)" "1 upright"
_ofeq "italicT IT-6 itForm as a PDF: one page, and the faces of its heading, upright line, italic line and the italic field's child" "$(grep -h '^=== readPDF pdfRead' "$T/it.o" | sed 's/.*pdfRead //; s/ ===.*//') $(_itt itHead itUp itSl itIn)" "pages 1 size 300x150 upright upright italic italic"

#  ⚑ resizeT -- forms step 6, stroke 2 (SEQ 626 W2, 2026-11-11): the first resize, as a plain call. redrawForm(request) lays the form out afresh
#  through setFrame and writes the PDF; frame:= in the request is the resize. The form is Windows/simple, whose three is width=50%: its leftBorder
#  sits at x=200 of 400 and at x=300 of 600. RZ-3 reads the declared size again after the resize: a rerun must read like a fresh run.
echo ""
echo "-- the mock resize (resizeT)."
_rzF=$(ip resizeT)
perl -e 'alarm 60; exec @ARGV' "$B" "$_rzF" > "$T/rz.o" 2> "$T/rz.e"; _rzx=$?
_rzp () { grep -h '^=== pixelAt pdfRead ' "$T/rz.o" | sed -n "$1,$2p" | sed 's/.*= \(r[0-9]* g[0-9]* b[0-9]* a[0-9]*\) ===.*/\1/' | sed -e 's/r255 g255 b255 a255/white/' -e 's/r239 g43 b45 a255/red/' -e 's/r0 g0 b0 a255/black/' -e 's/r175 g211 b120 a255/green/' | tr '\n' ' ' | sed 's/ $//'; }
_ofeq "resizeT exit / sentinel" "$_rzx $(grep -c '^RESIZE SENTINEL' "$T/rz.e")" "0 1"
#  RE-AIMED 2026-11-21 (G3 item 2, stroke 3b, SEQ 729; the include dropped at the buy, SEQ 730): resizeT included the cheat (IncantForms/WorkingOn/cheat) and resizes through formFrames
#  (redrawWindow) instead of a request's frame:=. Every value below is unchanged; RZ-2 and RZ-3 are re-worded for what they now claim.
#  The cheat row is a guard: a run where no cheat copy fired measured utilities, not the cheat. It retires at the buy (3c), with the include.
#  RETIRED AT THE BUY (3c, SEQ 730): "resizeT the cheat was reached" -- a guard for the cheat include, which is gone; nothing to map.
_ofeq "resizeT RZ-1 as declared, 400x200: wrap (98,70), two (150,70), three's leftBorder at 50% (200,70), three (300,70), fourth (200,170)" "$(grep -h '^=== readPDF pdfRead' "$T/rz.o" | sed -n 1p | sed 's/.*size //; s/ ===//') $(_rzp 1 5)" "400x200 white red black white green"
_ofeq "resizeT RZ-2 resized to 600x300 through the store (redrawWindow): the page follows, and the percent: wrap (148,100), two (225,100), three's leftBorder (300,100), three (450,100), fourth (300,270); (200,100), the old border, is two's red" "$(grep -h '^=== readPDF pdfRead' "$T/rz.o" | sed -n 2p | sed 's/.*size //; s/ ===//') $(_rzp 6 11)" "600x300 white red black white green red"
_ofeq "resizeT RZ-3 a plain redraw after the resize: the resize read and cleared its entry, so the run reads exactly as the first" "$(grep -h '^=== readPDF pdfRead' "$T/rz.o" | sed -n 3p | sed 's/.*size //; s/ ===//') $(_rzp 12 16)" "400x200 white red black white green"
_ofeq "resizeT RZ-4 the text re-flows in the wider frame: characters of one drawn at 400, at 600, at 400 again, at 600" "$(grep -h '^=== drawSpans one ' "$T/rz.o" | sed 's/.*drawn \([0-9]*\) of.*/\1/' | tr '\n' ' ' | sed 's/ $//')" "181 266 181 266"
_ofeq "resizeT RZ-5 the definition after two resizes: simple still declares 400x200, and its deepest field (stuff, three levels down) holds no frame" "$(sed -n '/^simple x=300/,/fourth/p' "$T/rz.o" | head -1 | xargs) / $(sed -n '/^simple x=300/,/fourth/p' "$T/rz.o" | grep 'stuff' | xargs)" "simple x=300 y=450 width=400 height=200 down rounded / stuff text=one;"

#  ⚑ resizeListenT -- RETIRED BY MAPPING at the G3 buy (3c, SEQ 730; Tony ruled 2026-11-21, 12:20, R4): layoutFrame and its listener are gone,
#  replaced by redrawWindow and keepFrame (formFrames). The fixture is in incant/attic. Its assertions and their homes:
#    exit / sentinel                                   -> each successor's own exit / sentinel row
#    RL-1 writing parts of a field notifies nobody     -> pop.sh notifyT NT-2 (an attach fires nothing)
#    RL-2 a resize to 600x300, the page and five points -> resizeT RZ-2 (the same points, through the store)
#    RL-3 back to 400x200, reading as the first run    -> resizeT RZ-3
#    RL-4 the text re-flows; simple still declares 400  -> resizeT RZ-4 and RZ-5
#    (the whole-write listener fact)                   -> pop.sh listenT LN-6

#  ⚑ resizeLightT -- forms step 6, stroke 4's last piece (Tony, 2026-11-12; since G3 3b-3c the resize is redrawWindow, not layoutFrame): Layout wrote layoutFrame as ONE WHOLE WRITE (layoutFrame = a field holding
#  x y width height), on firstLight: PDF before, resize, PDF after. A resize must read like a fresh run, so RG-3 lays the same frame out by a plain call
#  and is compared with RG-2 by value. Control (measured 2026-11-12, before GroupItem.setContent kept and told the listeners on a whole-list write):
#  the one write fired nothing (runs 0) and removed layoutFrame's listener list.
echo ""
echo "-- firstLight resized through formFrames (resizeLightT)."
_rgF=$(ip resizeLightT)
perl -e 'alarm 60; exec @ARGV' "$B" "$_rgF" > "$T/rg.o" 2> "$T/rg.e"; _rgx=$?
_rgc () { sed -e 's/r255 g255 b255 a255/white/g' -e 's/r247 g232 b170 a255/wall/g' -e 's/r175 g211 b120 a255/green/g'; }
#  one block per PDF read: the page size, its points, and the words field's line count drawn just before it
_rgb () { awk -v n="$1" '/drawSpans words /{w=$0} /readPDF pdfRead/{k++; if(k==n){sub(/.*size /,""); sub(/ ===.*/,""); printf "%s ", $0; sub(/.*lines /,"",w); sub(/ drawn.*/,"",w); printf "lines %s ", w}} /pixelAt pdfRead/ && k==n {sub(/.*= /,""); sub(/ ===.*/,""); printf "%s ", $0}' "$T/rg.o" | _rgc | xargs; }
_ofeq "resizeLightT exit / sentinel" "$_rgx $(grep -c '^RESIZELIGHT SENTINEL' "$T/rg.e")" "0 1"
#  RE-AIMED 2026-11-21 (G3 item 2, stroke 3b, SEQ 729; the include dropped at the buy, SEQ 730): the resize no longer arrives by listening to layoutFrame. resizeLightT included the cheat and
#  resizes through formFrames (redrawWindow); RG-2 and RG-4 read the window's width and height where they read a listener's run count. Pages,
#  points and line counts are unchanged. The cheat row is a guard and retires at the buy (3c), with the include.
#  RETIRED AT THE BUY (3c, SEQ 730): "resizeLightT the cheat was reached" -- a guard for the cheat include, which is gone; nothing to map.
#  RG-1 / RG-2 RE-PINNED 2026-11-12 (the typesetting slice): words holds a second paragraph of one line, so it draws 4 lines at 400 wide and 3 at 600, where it drew 3 and 2
#  RG-2 RE-PINNED SEQ 685 (stroke 0): the big frame is 1200x600, so words re-flows again, 3 lines at 500 to 2 at 1200; the big points
#  are heading (900,15) and ok (1190,230). Its comment below, "the re-flow RG-2 showed is gone", held only from 684 to 685.
#  RG-1 / RG-2 / RG-4 / RG-5 RE-PINNED SEQ 684 (Tony's settled edit: firstLight declared 500x600, inside 60%): the small frame is the
#  declared 500x600. Both sizes are 600 high, so only x moves: words draws 3 lines at 500 and at 600 (the re-flow RG-2 showed is gone
#  with the narrower step), and where ok was at 500, (490,230), reads space's wall at 600. The resize still shows in the page size
#  and in ok: green at (590,230) on the big page, wall at (490,230).
_ofeq "resizeLightT RG-1 before, as declared: 500x600, words in 3 lines; heading wall, words white, space wall, ok green" "$(_rgb 1)" "500x600 lines 3 wall white wall green"
_ofeq "resizeLightT RG-2 the resize through the store: the window at 1200x600; the page 1200x600, words re-flows to 2 lines; the four fields at their new places; where ok was is space's wall" "$(grep '^RG-2' "$T/rg.e" | sed 's/.*: //' | xargs) / $(_rgb 2)" "width 1200 height 600 / 1200x600 lines 2 wall white wall green wall"
_ofeq "resizeLightT RG-3 the store's page = the same frame named in a request (frame:=), by value" "$(_rgb 3)" "$(_rgb 2)"
_ofeq "resizeLightT RG-4 resized back through the store: the window at 500x600; the page = RG-1's, by value" "$(grep '^RG-4' "$T/rg.e" | sed 's/.*: //' | xargs) / $(_rgb 4)" "width 500 height 600 / $(_rgb 1)"
_ofeq "resizeLightT RG-5 four pages were read, and firstLight still declares 500x600" "$(grep -c 'readPDF pdfRead' "$T/rg.o") / $(grep '^firstLight x=300' "$T/rg.o" | head -1 | cut -d' ' -f1-5)" "4 / firstLight x=300 y=450 width=500 height=600"

#  ⚑ windowGcT -- windows stroke 0 (SEQ 747, 2026-11-22), F-153: an open window does not hide our globals from the collector. resizeLightT's two
#  resizes run under an open OFFSCREEN window (windowOffscreen: never shown, no run loop) at GCSTRESS=1000, with one compiled action alive across
#  them. windowRootProbe is the witness: a block held only by a global of ours, beside a known-bad end (hidden pointer: COLLECTED) and a known-good
#  end (uncollectable cell: kept). CONTROL, run here on every pass: WINDOW_CLEAR_ROOTS=1 drops every static root at the open (the state F-153
#  described) and the probe reads COLLECTED. Measured 2026-11-22: under that control the relayout rows below still read right, so they say a window
#  run survives and only the probe rows say the globals are scanned. No window appears and no focus is taken.
echo ""
echo "-- a relayout under an open offscreen window, collections forced (windowGcT)."
_wgF=$(ip windowGcT)
GCSTRESS=1000 perl -e 'alarm 120; exec @ARGV' "$B" "$_wgF" > "$T/wg.o" 2> "$T/wg.e"; _wgx=$?
#  one probe line as four words: the two global sets and the good end exactly; the bad end as "some" (fewer than 8 kept) or "all". The collector is
#  conservative: a stray stack word can keep a block nothing holds, so an unheld set reads "fewer than 8", never a pinned count; a held set reads 8, always.
_wgp () { grep '^=== rootProbe' "$1" | sed -n "$2p" | awk '{gsub(/;/,""); bad=($21 < 8) ? "collected" : "ALL-KEPT"; print "no_dls " $4 " bss " $13 " data " $17 " bad-end " bad " good-end " $(NF-1)}'; }
_wgc () { grep '^=== rootProbe' "$1" | sed -n "$2p" | awk '{gsub(/;/,""); print "no_dls " $4 " globals " (($13 < 8 && $17 < 8) ? "COLLECTED" : "kept")}'; }
_ofeq "windowGcT exit / sentinel / window opened, not shown" "$_wgx $(grep -c '^WINDOWGC SENTINEL' "$T/wg.e") $(grep -c '^=== windowOffscreen: a window 500 x 600, not shown' "$T/wg.e")" "0 1 1"
_ofeq "windowGcT WG-1 before any window: of 8 blocks each, globals of ours keep all 8; the hidden end is collected, the uncollectable end keeps 8" "$(_wgp "$T/wg.e" 1)" "no_dls 0 bss 8 data 8 bad-end collected good-end 8"
_ofeq "windowGcT WG-2 UNDER THE OPEN WINDOW (no_dls 1) blocks held only by globals of ours are still kept, 8 of 8" "$(_wgp "$T/wg.e" 2)" "no_dls 1 bss 8 data 8 bad-end collected good-end 8"
_ofeq "windowGcT WG-3 / WG-4 compiled code fired under the window, and again after two relayouts: 3 then 6" "$(sed -n 's/^WG-[34] .*wgN \[ \([0-9]*\) \].*/\1/p' "$T/wg.e" | xargs)" "3 6"
grep 'readPDF pdfRead\|pixelAt pdfRead' "$T/rg.o" > "$T/wg.want"; grep 'readPDF pdfRead\|pixelAt pdfRead' "$T/wg.o" > "$T/wg.got"
_ofeq "windowGcT the four pages and their points under the window = resizeLightT's own, by value (22 lines, no refusal)" "$(cmp -s "$T/wg.want" "$T/wg.got" && echo same || echo differ) $(wc -l < "$T/wg.got" | xargs) $(grep -c 'REFUS' "$T/wg.e")" "same 22 0"
_ofeq "windowGcT WG-5 after the relayouts and one more collection: still 8 of 8" "$(_wgp "$T/wg.e" 3)" "no_dls 1 bss 8 data 8 bad-end collected good-end 8"
WINDOW_CLEAR_ROOTS=1 GCSTRESS=1000 perl -e 'alarm 120; exec @ARGV' "$B" "$_wgF" > "$T/wgc.o" 2> "$T/wgc.e"
_ofeq "windowGcT CONTROL, every static root dropped at the open: the probe reads the globals' blocks COLLECTED (before the window, kept)" "$(_wgc "$T/wgc.e" 1) / $(_wgc "$T/wgc.e" 2)" "no_dls 0 globals kept / no_dls 1 globals COLLECTED"

#  ⚑ windowDrawT -- windows stroke 1 (SEQ 748, 2026-11-22): the window draws the form. Layout.drawRect is the third opener beside makeDisplay and openPDF
#  (windowDrawForm, guiHost.mm): AppKit's context in the top's pointer slot, the floor's three transforms, kant's drawWalk. readWindow has AppKit draw the
#  view into a bitmap with nothing shown. THE CLAIM IS EQUALITY WITH THE PLAIN BITMAP, pixel for pixel; the PDF differs from both alike (its own rasterising).
#  Control (H7, 2026-11-22, one build): windowDrawForm's origin translate removed -> WD-3 reads differing > 0 and WD-4's red point moves. Run at GCSTRESS=1000.
echo ""
echo "-- the window draws the form, read offscreen (windowDrawT)."
_wdF=$(ip windowDrawT)
GCSTRESS=1000 perl -e 'alarm 120; exec @ARGV' "$B" "$_wdF" > "$T/wd.o" 2> "$T/wd.e"; _wdx=$?
_wdpts () { grep "^=== pixelAt $1 " "$T/wd.o" | sed -n "$2" | sed 's/.*= //; s/ ===//' | _rgc | xargs; }
_wddiff () { grep "^=== displayDiff $1 " "$T/wd.o" | sed 's/^=== displayDiff [A-Za-z]* //; s/ ===$//'; }
_ofeq "windowDrawT exit / sentinel" "$_wdx $(grep -c '^WINDOWDRAW SENTINEL' "$T/wd.e")" "4 1"
_ofeq "windowDrawT WD-1 the PDF's four points: heading wall, words white, space wall, ok green" "$(_wdpts pdfRead 1,4p)" "wall white wall green"
_ofeq "windowDrawT WD-2 THE WINDOW'S four points = the PDF's, by value; the view is the form's size" "$(_wdpts wdRead 1,4p) / $(grep -c '^=== readWindow wdRead title \[incant\] size 500x600' "$T/wd.o")" "$(_wdpts pdfRead 1,4p) / 2"
_ofeq "windowDrawT WD-3 THE WINDOW'S BITMAP = THE PLAIN BITMAP'S, every pixel: 0 of 300000 differ, and the page is not blank" "$(_wddiff wdSame | sed 's/unlike the first.s corner \([0-9]*\)/inked \1/' | awk '{print $2, $4, ($6 > 1000 ? "inked" : "BLANK"), "differing", $8}' | tr -d ';,')" "500x600 300000 inked differing 0"
_ofeq "windowDrawT WD-3 the PDF differs from the window exactly as it differs from the plain bitmap (the PDF's own rasterising)" "$(_wddiff wdDiff)" "$(_wddiff wdPdfBit)"
_ofeq "windowDrawT WD-4 TITLE: a form naming title= titles its window; the second window is its form's size" "$(grep '^=== readWindow wdTitledRead' "$T/wd.o" | sed 's/^=== readWindow wdTitledRead //; s/ ===$//')" "title [A titled form] size 120x80"
_ofeq "windowDrawT WD-4 two windows, each draws its own form: red at (60,40) in the titled one, firstLight's wall at (450,15)" "$(grep '^=== pixelAt wdTitledRead (60,40)' "$T/wd.o" | sed 's/.*= //; s/ ===//') / $(_wdpts wdRead 5p)" "r239 g43 b45 a255 / wall"
_ofeq "windowDrawT WD-5 / WD-6 refused by name, once each: a form no window holds; a field with no frame" "$(grep -c '^REFUSED wdTitledRead -- needs form:= a top field that a window holds.* (readWindow)$' "$T/wd.e") $(grep -c '^REFUSED wdBare -- frame is 0x0.* (windowOffscreen)$' "$T/wd.e")" "1 1"

#  ⚑ windowClickT -- windows stroke 2 (SEQ 749, 2026-11-22): a click from a point (W2) and selection shown with selectFill (W3). The window turns a
#  point into the field under it on the laid-out copy (guiHost.mm windowClickAt: blockContaining) and hands kant the field: utilities' clickField selects
#  it and fires, climbing the copy's parents until a level fires. setFrame's selectionPick fills the selected field, matched by name, with its own
#  selectFill, else the look's; none anywhere, drawn as it was. windowClick sends a real mouse-up event to the view's mouseUp. Run at GCSTRESS=1000.
#  Controls (H7, 2026-11-22): selectionPick's call removed from setFrame -> WS-1, WS-2, WS-3 and WS-5 red; the form's origin not added in
#  windowClickAt -> the WS hits name other fields; clickField's climb cut to one level -> WS-1 fires nothing.
echo ""
echo "-- a click from a point, bubbling, and selectFill (windowClickT)."
_wcF=$(ip windowClickT)
GCSTRESS=1000 perl -e 'alarm 120; exec @ARGV' "$B" "$_wcF" > "$T/wc.o" 2> "$T/wc.e"; _wcx=$?
_wccol () { sed -e 's/r255 g255 b255 a255/white/g' -e 's/r239 g43 b45 a255/red/g' -e 's/r0 g158 b15 a255/green/g' -e 's/r0 g81 b186 a255/blue/g' -e 's/r247 g232 b170 a255/wall/g' -e 's/r175 g211 b120 a255/tabFill/g'; }
_wcp () { awk -v t="$1 $2" '$0 ~ "^"t"$" || $0 ~ "^"t" *$" {on=1; next} /^W[CS]-PAGE/ {on=0} on && /^=== pixelAt/ {sub(/.*= /,""); sub(/ ===.*/,""); printf "%s | ", $0}' "$T/wc.o" | _wccol | sed 's/ | $//'; }
_wcb () { awk -v t="$1" '/^W[CS]-PAGE/ {on = ($2 == t)} on && /^=== (windowClick|click|selectTab) |^WC-SAY/' "$T/wc.o" | sed 's/^=== //; s/ *=== *$//; s/ *$//' | tr '\n' ';' | sed 's/;$//'; }
_ofeq "windowClickT exit / sentinel / no refusal" "$_wcx $(grep -c '^WINDOWCLICK SENTINEL' "$T/wc.e") $(grep -c 'REFUS\|REMOVED' "$T/wc.e")" "0 1 0"
_ofeq "windowClickT WC-0 tabForm in a window, nothing selected: tab One and the card green" "$(_wcp WC-PAGE WC-0)" "green | tabFill | tabFill | green | green"
_ofeq "windowClickT WC-1 A POINT INSIDE TAB THREE: the hit is tabThree, selected, its onClick fired, selectTab ran" "$(_wcb WC-0)" "windowClick tabForm at (300,62): tabThree;click tabForm tabThree selected;click tabForm tabThree fired onClick tabClick;selectTab tabThree"
_ofeq "windowClickT WC-1 redrawn in the window: tab Three and the whole card red, tab One tabFill (tabClickT's TK-1, from a point)" "$(_wcp WC-PAGE WC-1)" "tabFill | tabFill | red | red | red"
_ofeq "windowClickT WC-2 a point in the card: the shown card is hit, not a hidden one; nothing fires on the way up, said with the count of fields tried" "$(_wcb WC-1)" "windowClick tabForm at (300,260): thirdCard;click tabForm thirdCard selected;click tabForm thirdCard fired nothing, on the way up through 4 fields"
_ofeq "windowClickT WC-3 a point outside the form: no field, nothing fired, said so; no click line follows" "$(_wcb WC-2)" "windowClick tabForm at (500,500): no field, nothing fired"
#  WS-0 .. WS-5 RE-AIMED 2026-11-23 (SEQ 757; Tony: selection is an OUTLINE, not a fill). Each page now reads six points: the three fields' middles, then a
#  point on each one's left edge (x 1). A selected field's middle keeps its own fill and its edge reads the selection colour. Before, the middle read the colour.
_ofeq "windowClickT WS-0 the second form as declared: inner red, plain the page's white, lower green; the edges the same" "$(_wcp WS-PAGE WS-0)" "red | white | green | red | white | green"
#  WS-1 RE-PINNED 2026-11-23 (SEQ 764; Tony: an only-room field is not selectable): wcInner has a fill and nothing else, so it is only room; the selection
#  climbs to wcOuter, its parent, selectable by its onClick. The click line names wcOuter and the outline is wcOuter's, round both its members: wcInner's red
#  fill is drawn over it, so wcInner's edge reads red again; wcPlain names no fill, so the outline shows at its edge, blue. Until SEQ 764 wcInner itself was
#  selected and its own edge was blue. WS-2 and WS-4 click wcPlain, also only room: they read as before, but because wcOuter is outlined, not wcPlain.
_ofeq "windowClickT WS-1 BUBBLING: a point in wcInner (only room, no action) selects and fires its parent wcOuter, handed THE CELL THAT WAS HIT, wcInner (re-pinned 2026-11-25, popups stroke 5: a click hands its action the cell that was hit, not the level that fired -- Tony, 2026-11-24; it read wcOuter)" "$(_wcb WS-0)" "windowClick wcForm at (100,25): wcInner;click wcForm wcOuter selected;click wcForm wcOuter fired onClick wcSay;WC-SAY handed wcInner"
_ofeq "windowClickT WS-1 SELECTION: wcOuter, the selected field, is outlined in the look's selectFill, blue; wcInner keeps its red; lower as it was" "$(_wcp WS-PAGE WS-1)" "red | white | green | red | blue | green"
_ofeq "windowClickT WS-2 a point in wcPlain, only room: wcOuter is selected again; plain's middle still the page's white, the outline showing at its edge, blue; inner's edge red" "$(_wcp WS-PAGE WS-2)" "red | white | green | red | blue | green"
_ofeq "windowClickT WS-3 a field naming ITS OWN selectFill wins over the look's: lower's edge wall, not blue, its middle still green; nothing fires on the way up" "$(_wcp WS-PAGE WS-3) / $(_wcb WS-2 | sed 's/.*;//')" "red | white | green | red | white | wall / click wcForm wcLower fired nothing, on the way up through 3 fields"
#  WS-4 RE-AIMED 2026-11-22 (SEQ 750): it asked "a look with no selectFill: drawn as it was". defaultLook holds one now (lightBlue), and defaultLook is the second
#  place every layout looks, so with styles loaded no layout is without one. The row now pins the fallback: a request naming no look shows defaultLook's lightBlue.
#  The none-anywhere arm of selectionPick is still there (a run without styles' defaultLook) and has no row; said in the seal.
_ofeq "windowClickT WS-4 a request naming NO look: the selected field is outlined in defaultLook's selectFill, midBlue since 2026-11-23 (the request's look's was blue)" "$(_wcp WS-PAGE WS-4 | sed 's/r0 g120 b215 a255/midBlue/')" "red | white | green | red | midBlue | green"
_ofeq "windowClickT WS-5 the mock click by name still selects, does not climb, and shows the same way: inner's edge blue" "$(_wcb WS-4 | sed 's/^[^;]*;[^;]*;[^;]*;[^;]*;//') / $(_wcp WS-PAGE WS-5)" "click wcForm wcInner selected / red | white | green | blue | white | green"

#  ⚑ clickKeysT -- the keys held at mouse-up reach the click's action (Tony's ask, 2026-12-19, forms GO 1; Chati's testClickList in small). The window sets
#  Utilities' shiftKeyed, controlKeyed and commandKeyed for the click and puts them back after (guiHost.mm windowClickAt); windowClick takes shift, control,
#  command as bare words on its request and puts them on the mouse-up event it makes, so mouseUp's own road is the one tested. Ten clicks on the list's five
#  headings: plain sorts ascending, shift descending; an eleventh starts with the three holding 7 8 9. Run at GCSTRESS=1000.
#  Control (H7), a standing row: the same file with WINDOW_CLICK_NOKEYS=1 (the keys not handed on) -- every action sees 0 0 0 and every click sorts ascending.
echo ""
echo "-- the keys held at mouse-up (clickKeysT)."
_kkF=$(ip clickKeysT)
GCSTRESS=1000 perl -e 'alarm 120; exec @ARGV' "$B" "$_kkF" > "$T/kk.o" 2> "$T/kk.e"; _kkx=$?
_ofeq "clickKeysT exit / sentinel / no refusal / thirteen clicks, each on a heading and each firing ckHeading" "$_kkx $(grep -c '^CLICKKEYS SENTINEL' "$T/kk.e") $(grep -c 'REFUS' "$T/kk.e" "$T/kk.o" | cut -d: -f2 | xargs) $(grep -c '^=== windowClick listExample at .*: columnLabel' "$T/kk.o") $(grep -c '^=== click listExample listHead fired onClick ckHeading' "$T/kk.o")" "0 1 0 0 13 13"
_ofeq "clickKeysT THE KEYS, BY NAME: each click's column, then shift control command as its action saw them (the tenth click is plain again, after one with all three; the last two are done in the loop)" "$(awk '/^ORDER/{printf "%s %s%s%s; ", $2,$3,$4,$5}' "$T/kk.o" | sed 's/; $//')" "Name 000; Name 100; Artist 010; Artist 110; Genre 001; Genre 101; Plays 000; Plays 100; Skips 111; Skips 000; Artist 010; Genre 000; Genre 100"
_ofeq "clickKeysT THE ORDER: a plain click sorts ascending, shift descending (each column's four records, by Name)" "$(awk '/^ORDER/{if (n++) printf "; "; printf "%s:", $2} /^TRACK/{printf " %s", $2}' "$T/kk.o")" "Name: Alpha Bravo Charlie Delta; Name: Delta Charlie Bravo Alpha; Artist: Delta Charlie Alpha Bravo; Artist: Bravo Alpha Charlie Delta; Genre: Bravo Charlie Delta Alpha; Genre: Alpha Delta Charlie Bravo; Plays: Alpha Bravo Delta Charlie; Plays: Charlie Delta Bravo Alpha; Skips: Delta Charlie Alpha Bravo; Skips: Bravo Alpha Charlie Delta; Artist: Delta Charlie Alpha Bravo; Genre: Bravo Charlie Delta Alpha; Genre: Alpha Delta Charlie Bravo"
_ofeq "clickKeysT PUT BACK AFTER: the three read 0 0 0 after each of the ten clicks; the eleventh began with 7 8 9, its action saw 0 1 0, and they read 7 8 9 again" "$(awk '/^AFTER/{printf "%s%s%s ", $2,$3,$4}' "$T/kk.o" | xargs)" "000 000 000 000 000 000 000 000 000 000 789"
_ofeq "clickKeysT IN THE LOOP, after the script's end, where a physical click runs (GO 1b): the show was deferred; two clicks by point, plain then shift, each fires and sorts; the window closes and the loop ends" "$(grep -c '^=== show listExample deferred' "$T/kk.o") / $(awk '/^=== window loop: started/ {on=1} on && /^=== (window|click listExample listHead)|^ORDER/' "$T/kk.o" | sed 's/^=== //; s/ *=== *$//; s/ *$//; s/ kept .*//' | tr '\n' ';' | sed 's/;$//')" "1 / window loop: started, 1 open, 0 shown, 3;windowClick listExample at (560,28): columnLabel;click listExample listHead fired onClick ckHeading;ORDER Genre 0 0 0;windowClick listExample at (560,28): columnLabel;click listExample listHead fired onClick ckHeading;ORDER Genre 1 0 0;window closed: listExample;window loop: ended, 0 open"
WINDOW_CLICK_NOKEYS=1 GCSTRESS=1000 perl -e 'alarm 120; exec @ARGV' "$B" "$_kkF" > "$T/kn.o" 2> "$T/kn.e"; _knx=$?
_ofeq "clickKeysT CONTROL, the keys not handed on (WINDOW_CLICK_NOKEYS=1): exit / sentinel; every action sees what the three held (0 0 0, then 7 8 9) and no click sorts descending but the last three, on 7" "$_knx $(grep -c '^CLICKKEYS SENTINEL' "$T/kn.e") / $(awk '/^ORDER/{printf "%s%s%s ", $3,$4,$5}' "$T/kn.o" | xargs) / $(awk '/^ORDER/{if (n++) printf "; "; printf "%s:", $2} /^TRACK/{printf " %s", $2}' "$T/kn.o")" "0 1 / 000 000 000 000 000 000 000 000 000 000 789 789 789 / Name: Alpha Bravo Charlie Delta; Name: Alpha Bravo Charlie Delta; Artist: Delta Charlie Alpha Bravo; Artist: Delta Charlie Alpha Bravo; Genre: Bravo Charlie Delta Alpha; Genre: Bravo Charlie Delta Alpha; Plays: Alpha Bravo Delta Charlie; Plays: Alpha Bravo Delta Charlie; Skips: Bravo Alpha Charlie Delta; Skips: Bravo Alpha Charlie Delta; Artist: Bravo Alpha Charlie Delta; Genre: Alpha Delta Charlie Bravo; Genre: Alpha Delta Charlie Bravo"
#  RE-PINNED 2026-12-24 (forms (b) stroke 2, Clay's GO 3): the row read "sorted 20 0" -- after a sort nothing was outlined, because listRecords built new display
#  rows at every sort and the clicked row's record was gone. The list form now pours the records themselves, so the outline goes with its record: plPin starts
#  from the Name order, clicks cell 11 (row 3, Charlie by Beck), and after the sort by Artist the one outlined cell is cell 6, row 2's first, Charlie again.
_ofeq "clickKeysT THE PLAYLIST AND THE SELECTION (setFrame stroke 3a; the playlist test as first written): a cell of row 3 is outlined after its click and at the next layout, and after a sort by Artist THE OUTLINE IS STILL ON ITS RECORD, now in row 2: the list form pours the records themselves (cells / outlined / which cell: fresh, clicked, again, sorted)" "$(grep '^PLAYLIST' "$T/kk.o" | awk '{printf "%s %s %s %s|", $2, $4, $6, $8}')" "fresh 20 0 0|clicked 20 1 11|again 20 1 11|sorted 20 1 6|"

#  ⚑ pourMembersT -- a pour pours MEMBERS, and the reader makes a record's cells members (Tony's rulings of 2026-12-20, 15:25, 15:33, 15:35; Clay's GO 1 of
#  15:37; SEQ 924). runDelimit's keepCell adds each cell to its record with +/ where it wrote +%; pourOpen follows ONE holder to its source and refuses a
#  second by name. Data: genLadder/pourMembersData.txt (outside incant/, so the corpus loop does not run it). Chati's cases ride on a copy: the frozen
#  sortRecords clickKeysT holds, and the list form as it stands.
#  H7 (SEQ 924, on the committed files, restored from git): keepCell back to +% -- PM-1 reads members 0 attributes 1, PM-2 reads 3 rows 0 cells;
#  the holder follow out of pourOpen -- PM-6 reads 0 rows 0 cells and 0 labels.
echo ""
echo "-- a pour pours members; the reader's cells are members (pourMembersT)."
_pmF=$(ip pourMembersT)
perl -e 'alarm 60; exec @ARGV' "$B" "$_pmF" > "$T/pm.o" 2> "$T/pm.e"; _pmx=$?
_pmr () { grep "^PM $1 " "$T/pm.o" | sed "s/^PM $1 //; s/ *$//"; }
_ofeq "pourMembersT exit / sentinel / refusals said (one, PM-7's)" "$_pmx $(grep -c '^POURMEMBERS SENTINEL' "$T/pm.e") $(grep -c 'REFUS' "$T/pm.e")" "4 1 1"
_ofeq "pourMembersT PM-1 the reader makes a record's cells MEMBERS, named by their columns: the first record has members, no attributes, three cells" "$(_pmr READER)" "first record: members 1 attributes 0 cells 3"
_ofeq "pourMembersT PM-2 the reader's records poured directly: 3 rows, 9 cells (three wanted columns; one cell is empty and one a zero, and each is still a cell)" "$(_pmr pmDirect)" "rows 3 cells 9 labels 0"
_ofeq "pourMembersT PM-3 PINNED AS READ, by the ruling (a pour works on members only): records that hold their cells as ATTRIBUTES pour their rows with no cells, and nothing is said; on the silent ones' list, not judged" "$(_pmr pmByAttr) / $(grep -c 'pmByAttr\|pmAttr' "$T/pm.e")" "rows 2 cells 0 labels 0 / 0"
_ofeq "pourMembersT PM-4 a record with members AND an attribute pours its members (2 each), not the attribute" "$(_pmr pmByBoth)" "rows 2 cells 4 labels 0"
_ofeq "pourMembersT PM-5 a record with no members and no data draws its row with no cells, quietly: zero is an answer" "$(_pmr pmByBare) / $(grep -c 'pmByBare\|pmBare' "$T/pm.e")" "rows 2 cells 0 labels 0 / 0"
_ofeq "pourMembersT PM-6 ONE HOLDER IS FOLLOWED: the body pours a field pointed at the records, the header a field pointed at the column list; both pour" "$(_pmr pmHeld)" "rows 3 cells 9 labels 3"
_ofeq "pourMembersT PM-7 a holder that leads to another holder REFUSES BY NAME, naming both, and nothing is poured (the template row stays as written, as for a pour that holds no registry)" "$(_pmr pmTwice) / $(grep -c '^REFUSED pmBody -- its pour follows pmSecond to pmShown and that is a holder too; a pour follows one holder to its source' "$T/pm.e")" "rows 1 cells 0 labels 0 / 1"
_ofeq "pourMembersT PM-8 runQuery finds a member cell (a term finds its child by tag, attribute or member alike): Cher 1, a name not there 0" "$(_pmr 'QUERY pmAsk') / $(_pmr 'QUERY pmAskNone')" "finds 1 / finds 0"
_ofeq "pourMembersT PM-9 CHATI'S CASES ON A COPY: sortRecords sorts the member-cell records by Artist (Abba, Beck, Cher) and the list form shows them; a click on the second heading names its column; the source still holds its 3 records" "$(grep '^PM TRACK' "$T/pm.o" | awk '{printf "%s ", $3}' | xargs) / $(_pmr CLICK) / $(grep -c '^=== click listExample listHead fired onClick pmHeading' "$T/pm.o") / $(_pmr 'SOURCE AFTER')" "Delta Charlie Alpha / names Artist / 1 / records 3"

#  ⚑ listPourT -- the list form pours the records themselves (forms (b) stroke 2; Clay's GO 3 of 2026-12-24; docs/pourRecordsRecon.md's homes). listStuff,
#  listNames, listCell and listRecords are gone from IncantForms/Windows/list: the rows pour listSource, the headings pour listFormats, each a holder the driver
#  points, and a zero becomes its column's zero text where a poured value becomes text (tsZeroText, called from typeset's {each}; the row says formats:=).
#  The rows read drawSpans' lines: one per cell that draws text, by the characters drawn, and every text in the fixture has a length of its own.
#  H7 (on the committed files, restored from git, md5 checked): tsZeroText's call out of typeset's {each} -- LP-2's row two reads 8 1 1 1.
echo ""
echo "-- the list form pours the records; the zero text (listPourT)."
_lpF=$(ip listPourT)
perl -e 'alarm 60; exec @ARGV' "$B" "$_lpF" > "$T/lp.o" 2> "$T/lp.e"; _lpx=$?
_lpp () { awk -v w="$1" '/^LP PASS/{on=($3==w)} on && /^=== drawSpans/{printf "%s%s ", substr($3,1,1), $17}' "$T/lp.o" | xargs; }
_ofeq "listPourT exit (4: LP-5's refusals) / sentinel / refusals said (three, LP-5's)" "$_lpx $(grep -c '^LISTPOURT SENTINEL' "$T/lp.e") $(grep -c 'REFUS' "$T/lp.e")" "4 1 3"
_ofeq "listPourT LP-1 THE HEADINGS are the column list's names, in its order (Name Plays Skips Year: 4 5 5 4 characters)" "$(_lpp zero | cut -d' ' -f1-4)" "c4 c5 c5 c4"
_ofeq "listPourT LP-2 THE ZERO TEXT: the count 0 draws as its column's zip (3) and the text 0 as its column's none (4); a zero in a column with no zero text draws as 0 (1); 12, 55555 and 666666 pass through (row one / two / three)" "$(_lpp zero | cut -d' ' -f5-)" "r7 r1 r8 r3 r4 r1 r9 r2 r5 r6"
_ofeq "listPourT LP-3 AN EMPTY CELL STAYS EMPTY: row one's Plays and Skips draw nothing in zero-text columns (two cells of twelve have no line: ten drawn)" "$(_lpp zero | cut -d' ' -f5- | wc -w | xargs) / $(_lpp zero | cut -d' ' -f5-6)" "10 / r7 r1"
_ofeq "listPourT LP-4 THE SIBLING: the same records under a column list with no zero= draw every zero as 0 (row two 8 1 1 1)" "$(_lpp plain)" "c4 c5 c5 c4 r7 r1 r8 r1 r1 r1 r9 r2 r5 r6"
_ofeq "listPourT LP-5 PINNED AS READ: a row whose formats names a field that holds nothing is refused by name, once a row (setFrame takes it for a look's placeholder), and its zeros draw as 0" "$(_lpp nowhere) / $(grep -c '^REFUSED lpRow -- its formats names the placeholder lpNowhere and no look holds it' "$T/lp.e")" "l7 l1 l8 l1 l1 l1 l9 l2 l5 l6 / 3"
_ofeq "listPourT LP-6 THE SOURCE IS UNCHANGED AFTER A SHOW: before, after the first show and at the end it holds 3 records and 4 columns, row two still holds 0 0 0 and row one's Plays no data" "$(grep '^LP SOURCE' "$T/lp.o" | sed 's/^LP SOURCE //; s/ *$//' | cut -d' ' -f2- | sort -u | wc -l | xargs) / $(grep -c '^LP SOURCE' "$T/lp.o") / $(grep '^LP SOURCE after' "$T/lp.o" | sed 's/^LP SOURCE after //; s/ *$//')" "1 / 3 / records 3 columns 4 row two holds 0 0 0 row one Plays data 0"

#  ⚑ rowRecordT -- setFrame stroke 3a (SEQ 917, 2026-12-19; ruling 3 of 2026-12-16, docs/setFrameInstanceRecon.md 6e): a poured row is known by its record.
#  Selection keeps the record of the clicked field's row and finds its row at the next layout by `is`; the return address holds the record; pourWrite and
#  the popup's each find the entry by the record. The wanted values are worked out by hand in the fixture's foot. H7 (the two record compares out, back to
#  the first row and the first entry): S-2, S-4, W-2, P-2 go red; recorded in the commit.
echo "-- a poured row is known by its record (rowRecordT)."
_rrF=$(ip rowRecordT)
GCSTRESS=1000 perl -e 'alarm 120; exec @ARGV' "$B" "$_rrF" > "$T/rr.o" 2> "$T/rr.e"; _rrx=$?
_rrb() { awk -v p="RR-PAGE $1 " '$0 == p {f=1; next} /^RR-PAGE /{f=0} f' "$2"; }
_rrS() { _rrb "$1" "$T/rr.o" | grep '^RR ' | awk '{printf "%s %s|", $3, $NF}'; }
_rrW() { _rrb "$1" "$T/rr.o" | grep '^RR ' | sed 's/^RR [^ ]* //; s/ *$//' | tr '\n' '|'; }
_ofeq "rowRecordT exit / sentinel / refusals: W-2's one and P-2's one, no other" "$_rrx $(grep -c '^ROWRECORD SENTINEL' "$T/rr.e") $(cat "$T/rr.o" "$T/rr.e" | grep -c 'REFUS')" "4 1 2"
_ofeq "rowRecordT S-1 B AND C PRINT ALIKE, A CLICK ON C FINDS C: the third row's cell is outlined, the second's is not (record outlined, in the order poured)" "$(_rrS S-0)$(_rrS S-1)" "recA 0|recB 0|recC 0|recD 0|recA 0|recB 0|recC 2|recD 0|"
_ofeq "rowRecordT S-2 THE OUTLINE GOES WITH THE RECORD, NOT THE PLACE: the first record moved to the end, C is now the second row and still the outlined one (the third row is D)" "$(_rrS S-2)" "recB 0|recC 2|recD 0|recA 0|"
_ofeq "rowRecordT S-3 THE RECORD GONE: nothing outlined, and not a word on stderr / S-4 put back, at the end: outlined again there / S-5 a click on the first row moves the selection" "$(_rrS S-3)/ $(_rrb S-3 "$T/rr.e" | grep -c .) / $(_rrS S-4)/ $(_rrS S-5)" "recB 0|recD 0|recA 0|/ 0 / recB 0|recD 0|recA 0|recC 2|/ recB 2|recD 0|recA 0|recC 0|"
_ofeq "rowRecordT A-1 THE RETURN ADDRESS HANDS BACK THE RECORD: a cell (its entry), the row itself (read-only, its entry), a field in no poured row (none), a cell of a poured plain field" "$(_rrW A-1)" "kind write entry rtC has record 1 [ three ]|kind readOnly entry rtB has record 1 [ two ]|kind none entry none has record 0 [ none ]|kind write entry recD has record 1 [ Delta ]|"
_ofeq "rowRecordT W-1 a write through a cell goes to its record / W-2 THE ENTRY TAKEN OUT AND ONE OF THE SAME NAME PUT IN since the layout: refused, the new entry is not written (by name it would be)" "$(_rrW W-1)/ $(_rrW W-2)/ $(_rrb W-2 "$T/rr.e" | grep -c '^REFUSED rtA -- a write to it in RrThree and that record is not there now')" "rtA [ one ]|rtB [ two ]|rtC [ WRITTEN ]|/ rtA [ remade ]|rtB [ two ]|rtC [ WRITTEN ]|/ 1"
_ofeq "rowRecordT P-1 a popup opened on the third row: its each is that record, and OK writes it / P-2 opened on the second, whose entry is then taken out and remade: the popup's each is that record, then none; OK is refused and the new entry keeps its text" "$(_rrW P-1)/ $(_rrW P-2)/ $(_rrb P-2 "$T/rr.e" | grep -c '^REFUSED rtB -- a write to it in RrThree and that record is not there now')" "the popup's each [ WRITTEN ]|rtA [ remade ]|rtB [ two ]|rtC [ NEW ]|/ the popup's each [ two ]|the popup's each [ none ]|rtA [ remade ]|rtB [ remade ]|rtC [ NEW ]|/ 1"

#  ⚑ windowResizeT -- windows stroke 3 (SEQ 750, 2026-11-22): resize and close. A window opened with a request keeps it; a resize, a click and a close each go
#  back through kant with the window's frame now (guiHost.mm windowRelay / windowClosed -> utilities windowLay / keepFrame): the frame into formFrames, the layout
#  from there, as redrawWindow does, with no PDF. windowResize resizes the window and calls the view's own viewDidEndLiveResize; windowClose closes it as its
#  button does. Compared BY VALUE with resizeLightT's own pages from this run. Run at GCSTRESS=1000.
#  Controls (H7, 2026-11-22, one build each): windowRelay made to do nothing -> big, click and small red; windowClosed's keepFrame removed -> close and reopen red.
echo ""
echo "-- a window resized, clicked, closed and reopened (windowResizeT)."
_wrF=$(ip windowResizeT)
GCSTRESS=1000 perl -e 'alarm 120; exec @ARGV' "$B" "$_wrF" > "$T/wr.o" 2> "$T/wr.e"; _wrx=$?
_wrp () { awk -v t="$1" '/^WR-PAGE/ {on = ($2 == t)} on && /^=== readWindow/ {sub(/.*size /,""); sub(/ ===.*/,""); printf "%s ", $0} on && /^=== pixelAt/ {sub(/.*= /,""); sub(/ ===.*/,""); printf "%s ", $0}' "$T/wr.o" | sed 's/r206 g255 b255 a255/lightBlue/g' | _rgc | xargs; }
_wrl () { awk -v t="$1" '/^WR-PAGE/ {on = ($2 == t)} on && /^=== (window |windowClick|click )|^WR-STORE/' "$T/wr.o" | sed 's/^=== //; s/ *=== *$//; s/ *$//' | tr '\n' ';' | sed 's/;$//'; }
_rgpts () { _rgb "$1" | awk '{printf "%s", $1; for (i = 4; i <= NF; i++) printf " %s", $i; print ""}'; }
_ofeq "windowResizeT exit / sentinel" "$_wrx $(grep -c '^WINDOWRESIZE SENTINEL' "$T/wr.e")" "4 1"
_ofeq "windowResizeT open: a window opened with a REQUEST lays the form out itself; the page = resizeLightT's RG-1 by value" "$(_wrp open)" "$(_rgpts 1)"
_ofeq "windowResizeT big: A RESIZE to 1200x600 -- the frame it reports, and the page = resizeLightT's RG-2 by value (the mock resize, same size)" "$(_wrl big | sed 's/;.*//') / $(_wrp big)" "window resized: firstLight now 1200x600 at (300,450) / $(_rgpts 2)"
_ofeq "windowResizeT big: the store's entry was read and cleared by the layout, as redrawWindow leaves it" "$(_wrl big | sed 's/.*;//')" "WR-STORE after-resize entry 0"
#  click / small RE-PINNED 2026-11-23 (SEQ 757; selection is an OUTLINE): ok's middle reads its own green, selected or not. The click row still shows the window laid
#  out again by itself: its last point is the lower panel, wall once okClick has swapped the held form (it is not wall before the click).
_ofeq "windowResizeT click: at the big size the window LAYS OUT AGAIN BY ITSELF after a click -- still 1200x600, the held form swapped; ok, selected, keeps its green inside" "$(_wrl click) / $(_wrp click)" "windowClick firstLight at (1190,230): ok;click firstLight ok selected;click firstLight ok fired onClick okClick / 1200x600 wall white wall green wall"
_ofeq "windowResizeT small: resized back, the page is 500x600 with resizeLightT's small points, ok still selected (its middle its own green)" "$(_wrp small)" "500x600 wall white wall green"
_ofeq "windowResizeT close: A CLOSE keeps the window's frame for its form (keepFrame alone), and the window is forgotten: reading it refuses by name" "$(_wrl close | sed 's/^[^;]*;//') / $(grep -c '^REFUSED wrRead -- needs form:= a top field that a window holds.* (readWindow)$' "$T/wr.e")" "window closed: firstLight kept 1200x600 at (300,450);WR-STORE after-close entry 1 / 1"
_ofeq "windowResizeT reopen: THE REOPENED WINDOW READS THE KEPT FRAME -- 1200x600, where the form declares 500x600 -- and the entry is cleared" "$(_wrp reopen) / $(_wrl reopen)" "1200x600 / WR-STORE after-reopen entry 0"
_ofeq "windowResizeT errant: a resize and a close for a form no window shows are refused by name; firstLight still declares 500x600" "$(grep -c '^REFUSED wrNoWindow -- needs form:= a form a window shows.* (windowResize)$' "$T/wr.e") $(grep -c '^REFUSED wrNoWindow -- needs form:= a form a window shows.* (windowClose)$' "$T/wr.e") / $(grep '^firstLight x=300' "$T/wr.o" | head -1 | cut -d' ' -f1-5)" "1 1 / firstLight x=300 y=450 width=500 height=600"

#  ⚑ windowLoopT -- windows stroke 4 (SEQ 751, 2026-11-22): the loop (W1), the display's size, show deciding. openWindow returns at once; where a script ends
#  (stop's exit, main's foot) windowsRun runs the event loop while a window is shown. For the fleet, a windowClick / windowResize / windowClose whose request
#  carries `later` is kept and done INSIDE the loop, and kept requests start it: the real loop runs with nothing on the screen. show opens a window for a form
#  written window when windows is switched on (incant/setup; 2 = made, not shown), else its PDF. displaySize is the display less menu bar and dock; its
#  values are the machine's, so the rows compare and never pin them. Run at GCSTRESS=1000.
#  Controls (H7, 2026-11-22): windowsRun made to return at once (one build) -> the loop rows red, the kept click and closes never done; windowLay's
#  cap line removed -> WL-TALL reads 792. The show rows carry their own: the same show at windows 0 goes to the PDF.
echo ""
echo "-- two windows, the loop, the display's size, show deciding (windowLoopT)."
_wlF=$(ip windowLoopT)
INCANT_NOVIEW=1 GCSTRESS=1000 perl -e 'alarm 120; exec @ARGV' "$B" "$_wlF" > "$T/wl.o" 2> "$T/wl.e"; _wlx=$?
_wls () { grep "^WL-SIZE $1 " "$T/wl.o" | awk '{print (($4 > 0 && $6 > 0) ? "sized" : "0x0"), "fitCap", $8}'; }
_wlblock () { awk -v a="$1" -v b="$2" '$0 ~ a {on=1; next} b != "" && $0 ~ b {on=0} on && /^===/ && !/drawSpans|show viewer off/' "$T/wl.o" | sed 's/^=== //; s/ *=== *$//; s/ *$//' | tr '\n' ';' | sed 's/;$//'; }
_ofeq "windowLoopT exit / sentinel / nothing refused" "$_wlx $(grep -c '^WINDOWLOOP SENTINEL' "$T/wl.e") $(grep -c 'REFUS' "$T/wl.e")" "0 1 0"
_ofeq "windowLoopT WL-SIZE before any window: the display's size is not yet published; fitCap is a page" "$(_wls before)" "0x0 fitCap 792"
_ofeq "windowLoopT WL-TWO two windows open at once, each drawn: tabForm's card green under its title, wlSmall red under its own" "$(_wlblock '^WL-TWO' '^WL-SIZE')" "readWindow wlReadTab title [Using Tabs] size 360x400;pixelAt wlReadTab (300,260) = r0 g158 b15 a255;readWindow wlReadSmall title [Second] size 120x80;pixelAt wlReadSmall (60,40) = r239 g43 b45 a255"
_ofeq "windowLoopT WL-SIZE after: displaySize is published (both parts more than 0) and fitCap is put back" "$(_wls after)" "sized fitCap 792"
_wlTall=$(grep '^=== readWindow wlReadTall' "$T/wl.o" | sed 's/.*size 200x//; s/ ===.*//'); _wlHigh=$(grep '^WL-SIZE tall ' "$T/wl.o" | awk '{print $6}')
_ofeq "windowLoopT WL-TALL a height=fit form needing 6000: IN A WINDOW it is capped at the display's usable height, not at a page's 792; fitCap put back" "$([ -n "$_wlTall" ] && [ "$_wlTall" = "$_wlHigh" ] && echo same || echo "differ $_wlTall $_wlHigh") $([ "${_wlTall:-792}" != 792 ] && echo not-792 || echo IS-792) $(_wls tall)" "same not-792 sized fitCap 792"
_ofeq "windowLoopT WL-SHOW SHOW DECIDES: windows 0, a form written window goes to its PDF; windows 2, the same show makes a window and no PDF; a form not written window still goes to its PDF" "$(_wlblock '^WL-SHOW' '^WL-LAST')" "show tkLoose to /tmp/incantTest.pdf;show tkLoose in a window, not shown;readWindow wlReadLoose title [incant] size 100x100;show wlSmall to /tmp/incantTest.pdf"
_ofeq "windowLoopT WL-LAST the script's last line printed, and before the loop started: every opening returned at once" "$(grep -n '^WL-LAST\|^=== window loop: started' "$T/wl.o" | sed 's/^[0-9]*://; s/ the script.*//; s/,.*//' | tr '\n' ' ' | xargs)" "WL-LAST === window loop: started"
_ofeq "windowLoopT THE LOOP: started after stop with 3 open and 4 kept; the kept click runs kant inside it; three closes keep their frames; it ends with none open" "$(_wlblock '^WL-LAST' '')" "window loop: started, 3 open, 0 shown, 4 kept for later;windowClick tabForm at (300,62): tabThree;click tabForm tabThree selected;click tabForm tabThree fired onClick tabClick;selectTab tabThree;window closed: tabForm kept 360x400 at (400,400);window closed: wlSmall kept 120x80 at (40,60);window closed: tkLoose kept 100x100 at (0,0);window loop: ended, 0 open"

#  ⚑ windowSearchT -- fix stroke W5-1 (SEQ 754, 2026-11-23): the first shown window was blank, REFUSED drawFill. show puts the search list back, so a
#  window's later calls into kant ran with no Utilities on the list and drawWalk bound drawFill to a fresh local. The fixture is tester's shape (the
#  bootstrap show, no include of utilities), which no other window fixture is. H7: runUnder made to ignore the kept list, WS-1 and WS-2 both red.
echo ""
echo "-- a window's calls into kant run under the search list it was opened with (windowSearchT)."
_wsF=$(ip windowSearchT)
INCANT_NOVIEW=1 GCSTRESS=1000 perl -e 'alarm 120; exec @ARGV' "$B" "$_wsF" > "$T/ws.o" 2> "$T/ws.e"; _wsx=$?
_wsblock () { awk -v a="$1" -v b="$2" '$0 ~ a {on=1; next} b != "" && $0 ~ b {on=0} on && /^===/ && !/drawSpans|show viewer off/' "$T/ws.o" | sed 's/^=== //; s/ *=== *$//; s/ *$//' | tr '\n' ';' | sed 's/;$//'; }
_ofeq "windowSearchT exit / sentinel / nothing refused on either stream" "$_wsx $(grep -c '^WS END' "$T/ws.o") $(cat "$T/ws.o" "$T/ws.e" | grep -c 'REFUS')" "0 1 0"
_ofeq "windowSearchT WS-1 the window show made, drawn with Utilities off the search list, paints: the first card's green and tab One's selected green" "$(_wsblock '^WS-1' '^WS END')" "readWindow wsRead title [Using Tabs] size 360x400;pixelAt wsRead (180,200) = r0 g158 b15 a255;pixelAt wsRead (20,62) = r0 g128 b12 a255"
_ofeq "windowSearchT WS-2 inside the loop, the script ended: the click fires tabClick, the resize lays out, the close keeps the frame, the loop ends" "$(_wsblock '^WS END' '')" "window loop: started, 1 open, 0 shown, 3 kept for later;windowClick tabForm at (180,62): tabTwo;click tabForm tabTwo selected;click tabForm tabTwo fired onClick tabClick;selectTab tabTwo;window resized: tabForm now 500x500 at (400,400);window closed: tabForm kept 500x500 at (400,400);window loop: ended, 0 open"

#  ⚑ windowOutlineT -- windows stroke A (SEQ 757, 2026-11-23; Tony's rulings after the watched runs). SELECTION IS AN OUTLINE: a scan across firstLight's held
#  heading (white text on green), before and after it is selected, reads the same green and the same white, and only the line's two ends turn the selection
#  colour (defaultLook's midBlue since SEQ 758; lightBlue was too faint on white). When selection was a fill the scan read no green (the H7: spPaint's old body, WO-1 red). A SECOND SHOW of an open form makes no second window; a form
#  closed and shown again opens at the kept frame. THE DEFAULT: windows is 1 as incant/setup leaves it (WO-D, printed before the fixture sets 2); INCANT_NOVIEW still winning is every show row here that draws a window form to its PDF.
echo ""
echo "-- selection as an outline, the second show, the windows default (windowOutlineT)."
_woF=$(ip windowOutlineT)
INCANT_NOVIEW=1 GCSTRESS=1000 perl -e 'alarm 120; exec @ARGV' "$B" "$_woF" > "$T/wo.o" 2> "$T/wo.e"; _wox=$?
_wosc () { awk -v a="^$1" '$0 ~ a {on=1; next} /^WO-/ {on=0} on && /pixelAt/' "$T/wo.o" | sed 's/.*= //; s/ ===.*//' | awk '{k = ($0 == "r175 g211 b120 a255") ? "green" : ($0 == "r255 g255 b255 a255") ? "white" : ($0 == "r0 g120 b215 a255") ? "midBlue" : "edge"; n[k]++} END {printf "green %d white %d midBlue %d", n["green"], n["white"], n["midBlue"]}'; }
_woends () { awk -v a="^$1" '$0 ~ a {on=1; next} /^WO-/ {on=0} on && /pixelAt .*\((1|498),265\)/' "$T/wo.o" | sed 's/.*= //; s/ ===.*//; s/r175 g211 b120 a255/green/; s/r0 g120 b215 a255/midBlue/' | tr '\n' ' ' | xargs; }
_wol () { awk -v a="^$1" -v b="$2" '$0 ~ a {on=1; next} b != "" && $0 ~ b {on=0} on && /^=== (show|window|openWindow|windowOffscreen)/' "$T/wo.o" | sed 's/^=== //; s/ *=== *$//; s/ *$//' | tr '\n' ';' | sed 's/;$//'; }
_ofeq "windowOutlineT exit / sentinel / nothing refused" "$_wox $(grep -c '^WO END' "$T/wo.o") $(cat "$T/wo.o" "$T/wo.e" | grep -c 'REFUS')" "0 1 0"
_ofeq "windowOutlineT WO-D THE DEFAULT: windows reads 1 before the fixture sets it" "$(grep '^WO-D' "$T/wo.o" | xargs)" "WO-D windows as setup leaves it 1"
_ofeq "windowOutlineT WO-0 nothing selected: the scan across the heading reads its green and its white text; both ends green" "$(_wosc WO-0) / $(_woends WO-0)" "green 86 white 18 midBlue 0 / green green"
_ofeq "windowOutlineT WO-1 THE HEADING SELECTED: the white text is still on green (the same 18 white; green less only the two ends), and the two ends are the selection colour" "$(_wosc WO-1) / $(_woends WO-1)" "green 84 white 18 midBlue 2 / midBlue midBlue"
_ofeq "windowOutlineT WO-2 A SECOND SHOW of the open form: said by name, no second window made (one windowOffscreen line so far); the one window resizes" "$(_wol WO-2 '^WO-3') / made $(grep -c '^=== windowOffscreen: a window' "$T/wo.e")" "show firstLight in a window, not shown;windowOffscreen: firstLight is already open in a window; no second window;window resized: firstLight now 640x700 at (300,450) / made 2"
_ofeq "windowOutlineT WO-3 closed, then shown again: a window is made anew at the frame the close kept" "$(_wol WO-3 '') / $(grep '^=== windowOffscreen: a window' "$T/wo.e" | tail -1 | sed 's/=== //; s/ ===//')" "window closed: firstLight kept 640x700 at (300,450);show firstLight in a window, not shown / windowOffscreen: a window 640 x 700, not shown"

#  ⚑ windowDescribeT -- windows stroke B (SEQ 758, 2026-11-23; Tony's ruling 4): DESCRIBE ON SELECT. Selecting a field puts dESCRIPTIONs' entry of its name in the
#  form's help box (the first field carrying describe), on the laid-out copy. Read from the floor's trace: characters the help box drew, of how many it held.
#  H7: describePick's call removed from setFrame -> WD-1..WD-5 red (every box reads its own text).
echo ""
echo "-- describe on select (windowDescribeT)."
_wdF=$(ip windowDescribeT)
INCANT_NOVIEW=1 GCSTRESS=1000 perl -e 'alarm 120; exec @ARGV' "$B" "$_wdF" > "$T/wd.o" 2> "$T/wd.e"; _wdx=$?
_wdr () { awk -v t="$1" '/^WD-/ {on = ($1 == t)} on && /^=== describe / {sub(/^=== describe /,""); sub(/ *===.*/,""); d=$0} on && $0 ~ "drawSpans ('"$2"') " {sub(/.*drawn /,""); sub(/ next.*/,""); n=$0} END {print (d == "" ? "no describe line" : d) " / " (n == "" ? "not drawn" : n)}' "$T/wd.o"; }
_ofeq "windowDescribeT exit / sentinel / nothing refused" "$_wdx $(grep -c '^WD END' "$T/wd.o") $(cat "$T/wd.o" "$T/wd.e" | grep -c 'REFUS')" "0 1 0"
_ofeq "windowDescribeT WD-0 nothing selected: each help box shows its own text" "$(_wdr WD-0 describeHelp) ; $(_wdr WD-0 wdBox)" "no describe line / 61 of 61 ; no describe line / 8 of 8"
_ofeq "windowDescribeT WD-1 firstLight's heading selected: the help box holds describeHead's description and draws what fits (262 of 2016 since 2026-12-02: the description's single line ends break lines, editing stroke 2, and its two indented list lines are drawn indented, 4 spaces each, SEQ 827; it read 311 of 2008, then 258 of 2008)" "$(_wdr WD-1 describeHelp)" "describeHelp shows the description of describeHead / 262 of 2016"
_ofeq "windowDescribeT WD-2 a picture selected: saber's description; WD-3 the help box itself selected: nothing changes, still saber's" "$(_wdr WD-2 describeHelp) ; $(_wdr WD-3 describeHelp)" "describeHelp shows the description of saber / 111 of 111 ; describeHelp shows the description of saber / 111 of 111"
_ofeq "windowDescribeT WD-4 a second form: A's description in its own help box; WD-5 the box itself: still A's" "$(_wdr WD-4 wdBox) ; $(_wdr WD-5 wdBox)" "wdBox shows the description of wdA / 49 of 49 ; wdBox shows the description of wdA / 49 of 49"
_ofeq "windowDescribeT WD-6 ERRANT a field with no description: the help box is back to its own text (so the definition was never written)" "$(_wdr WD-6 wdBox)" "no describe line / 8 of 8"
_ofeq "windowDescribeT WD-7 ERRANT a form with no help box: the described field is selected and nothing else happens" "$(awk '/^WD-7/ {on=1} on && /^=== (click|describe)/' "$T/wd.o" | sed 's/^=== //; s/ *=== *$//' | tr '\n' ';' | sed 's/;$//')" "click wdNoBox wdC selected;click wdNoBox wdC fired nothing, on the way up through 2 fields"

#  ⚑ typesetT -- typesetting's first slice (Tony, 2026-11-12), in firstLight: two paragraphs in one field separated by a blank line, wrapping in its
#  frame, and one {styleName: text} run in the second. The bands are read from the PDF. Controls: the gap band beside the before band (ink there, none
#  in the gap); the run band beside the before and after bands (red and no blue, against blue and no red). Before the slice the same text drew as one
#  paragraph with the braces printed.
echo ""
echo "-- paragraphs and one run in firstLight (typesetT)."
_tyF=$(ip typesetT)
perl -e 'alarm 120; exec @ARGV' "$B" "$_tyF" > "$T/ty.o" 2> "$T/ty.e"; _tyx=$?
_tyb () { awk -v want="$1" '/^TY BAND/{b=$3} /pixelAt pdfRead/ && b==want { s=$0; sub(/.*= r/,"",s); split(s,a,/[ rgba=]+/); if(a[1]>180&&a[2]<140&&a[3]<140) red++; if(a[3]>120&&a[1]<120) blue++; if(!(a[1]>240&&a[2]>240&&a[3]>240)) ink++; n++ } END{ printf "%s %s %s", (ink?"ink":"none"), (red?"red":"nored"), (blue?"blue":"noblue") }' "$T/ty.o"; }
_tyl () { grep -h "^=== drawSpans $1 " "$T/ty.o" | sed 's/.* lines /lines /; s/ valign.*align [a-z]*//; s/ ===//' | xargs; }
_ofeq "typesetT exit / sentinel" "$_tyx $(grep -c '^TYPESET SENTINEL' "$T/ty.e")" "0 1"
#  TY-1 / TY-2 / TY-3 RE-PINNED SEQ 684 (Tony's settled edit: firstLight 500 wide): paragraph 1 wraps in two lines at 500, so words draws
#  3 lines, the blank line is y 78..92 and paragraph 2 (the run's line) y 93..108; the bands moved with it (incant/pop/typesetT says so).
_ofeq "typesetT TY-1 firstLight's words: two paragraphs, one run, every character drawn in three lines" "$(_tyl words)" "lines 3 drawn 205 of 205 next end paragraphs 2 of 2 runs 1"
_ofeq "typesetT TY-2 THE BLANK LINE: no ink across the field between the paragraphs (y 80..90); the line below it has ink" "$(_tyb gap) / $(_tyb before)" "none nored noblue / ink nored blue"
_ofeq "typesetT TY-3 THE RUN: its band is red with no blue; before it and after it the ink is blue with no red" "$(_tyb run) / $(_tyb before) / $(_tyb after)" "ink red noblue / ink nored blue / ink nored blue"
_ofeq "typesetT TY-4 {{ is a literal brace: five characters, no run" "$(_tyl tsLit)" "lines 1 drawn 5 of 5 next end"
_ofeq "typesetT TY-5 an unknown style warns by name and prints plain" "$(_tyl tsBad) / $(grep -c '^drawSpans: WARNING tsBad -- its text names the style nosuch -- not a style' "$T/ty.e")" "lines 1 drawn 5 of 5 next end paragraphs 1 of 1 runs 1 / 1"
_ofeq "typesetT TY-6 a run with no closing mark ends at its paragraph's end: two paragraphs, one run, no warning for it" "$(_tyl tsOpen) / $(grep -c 'WARNING tsOpen' "$T/ty.e")" "lines 2 drawn 8 of 8 next end paragraphs 2 of 2 runs 1 / 0"
_ofeq "typesetT TY-7 runs nest; TY-8 an insertion naming no field is left as written; TY-10 a single line end is a LINE BREAK (re-pinned 2026-12-02, editing stroke 2, Clay's order with Tony's go: until then it was a space and this read 25 of 25 on one line): the box holds one line, the first is drawn and a line follows" "$(_tyl tsNest) / $(_tyl tsIns) / $(_tyl tsWrapped)" "lines 1 drawn 9 of 9 next end paragraphs 1 of 1 runs 2 / lines 1 drawn 15 of 15 next end / lines 1 drawn 11 of 25 next line"
_ofeq "typesetT TY-9 three paragraphs in a field with room for one line: one drawn, the stop is at a paragraph, and the field is named" "$(_tyl tsThree) / $(grep -c '^drawSpans: WARNING tsThree -- its text does not fit its frame; 3 of 11 characters drawn' "$T/ty.e")" "lines 1 drawn 3 of 11 next paragraph paragraphs 1 of 3 runs 0 / 1"
_ofeq "typesetT TY-11 a run of spaces is one gap (T1): a, four spaces, b draws three characters" "$(_tyl tsCollapse)" "lines 1 drawn 3 of 3 next end"
_ofeq "typesetT TY-12 a mark takes no room: xyz; the space by a closing mark is one gap after the span before it" "$(_tyl tsGlue) / $(_tyl tsAfter)" "lines 1 drawn 3 of 3 next end paragraphs 1 of 1 runs 1 / lines 1 drawn 7 of 7 next end paragraphs 1 of 1 runs 2"
_ofeq "typesetT TY-13 the gap's width is the style's space: space=280 wraps at each gap, the same text in a style with none is one line" "$(_tyl tsWide) / $(_tyl tsNarrow)" "lines 3 drawn 5 of 5 next end paragraphs 1 of 1 runs 1 / lines 1 drawn 5 of 5 next end paragraphs 1 of 1 runs 1"
_ofeq "typesetT TY-14 space=N% is a percent of the font's own space: 20000% wraps at each gap, 300% is one line (as points it would wrap)" "$(_tyl tsPct) / $(_tyl tsSame)" "lines 3 drawn 5 of 5 next end paragraphs 1 of 1 runs 1 / lines 1 drawn 5 of 5 next end paragraphs 1 of 1 runs 1"
_ofeq "typesetT TY-15 a run's style holding a colour by value (color=#ef2b2d): its band has red ink beside the field's blue" "$(_tyb hex)" "ink red blue"
_ofeq "typesetT TY-8b (T3) an insert naming no field of the form warns by name, once" "$(grep -c '^drawSpans: WARNING tsIns -- its text inserts name -- no field of that name in the form; left as written' "$T/ty.e")" "1"
_ofeq "typesetT TY-16 (T3) {name} inserts a field's text, twice in one text: see alpha beta and alpha beta here, 34 characters; the source field draws its own 10" "$(_tyl tsGot) / $(_tyl tsSrc)" "lines 1 drawn 34 of 34 next end / lines 1 drawn 10 of 10 next end"
_ofeq "typesetT TY-17 (T3) an insert inside a run takes the run's style: 14 characters, one run, and its band has red ink beside the field's blue" "$(_tyl tsRunIns) / $(_tyb insrun)" "lines 1 drawn 14 of 14 next end paragraphs 1 of 1 runs 1 / ink red blue"
_ofeq "typesetT TY-18 {registry.name} looks in that registry only and {name} in the form only: two fields named tsSrc with different texts, 28 and 19 characters" "$(_tyl tsQ) / $(_tyl tsQform)" "lines 1 drawn 28 of 28 next end / lines 1 drawn 19 of 19 next end"
_ofeq "typesetT TY-19 a name that is not a registry, and an entry the registry lacks: each left as written (21, 25) and each warned by name" "$(_tyl tsQnoReg) / $(_tyl tsQnoEnt) / $(grep -c '^drawSpans: WARNING tsQnoReg -- its text inserts from nosuchReg -- not a registry; left as written' "$T/ty.e") $(grep -c '^drawSpans: WARNING tsQnoEnt -- its text inserts nosuch from dESCRIPTIONs -- that registry has no such entry; left as written' "$T/ty.e")" "lines 1 drawn 21 of 21 next end / lines 1 drawn 25 of 25 next end / 1 1"

#  ⚑ drawFieldsT -- SEQ 629 (2026-11-12): the drawing fields, spelled capital first and last, defined in FORMs at the top of Topics/forms.
#  DF-3 is why the spelling: an attribute spelled exactly like a FORMs field is the registry's one field. H7 (run 2026-11-12): without
#  include(forms) DF-1 reads 2 and DF-3's second half reads 100 300.
echo ""
echo "-- the drawing fields in FORMs (drawFieldsT)."
perl -e 'alarm 30; exec @ARGV' "$B" "$(ip drawFieldsT)" > "$T/df.o" 2> "$T/df.e"; _dfx=$?
_ofeq "drawFieldsT exit / sentinel" "$_dfx $(grep -c '^DRAWFIELDS SENTINEL' "$T/df.e")" "0 1"
#  RE-PINNED SEQ 741: pour joined the form attributes (Topics/forms, above its bail), 28 -> 29, so FORMs holds 74.
#  RE-PINNED SEQ 742: margin and gap joined them (pour stage 2, D3 and D4), 29 -> 31, so 76.
#  RE-PINNED SEQ 958: bold, lineHeight, literal, receives and continues joined the form attributes and the facts (the attribute list catches up; Clay's GO 1 of 2026-12-30, SEQ 958), 31 -> 36, so 81.
#  RE-PINNED SEQ 959: shape, formats, editable, onEdit and looks joined the form attributes and the facts (six more names, stroke ONE; Tony's ruling of 2026-12-30 15:28, Clay's GO 1 of 15:41, SEQ 959), 36 -> 41, so 86.
#  RE-PINNED SEQ 959, stroke TWO: describe joined them (each form's describe= is now its own, not utilities' one describe field), 41 -> 42, so 87.
#  RE-PINNED SEQ 960: spaceAbove joined the form attributes and the facts (Tony's ruling of 2026-12-30 15:38, Clay's GO 1 of 16:18, SEQ 960), 42 -> 43, so 88.
#  RE-PINNED SEQ 963: paragraphGap joined the form attributes and the facts (Tony's ruling of 2026-12-31 15:17, Clay's GO 1 of 15:20, SEQ 963), 43 -> 44, so 89.
_ofeq "drawFieldsT DF-1 FORMs holds 35 drawing fields, 44 form attributes, 7 unparked drawing entries and this file's three" "$(grep '^DF-1' "$T/df.e" | sed 's/.*holds *//' | xargs)" "89"
_ofeq "drawFieldsT DF-2 LinE carries its Core Graphics call, once; X is defined" "$(grep -c '^	LinE function=CGContextAddLineToPoint signature=v:pdY;' "$T/df.o") $(grep -c '^	X;' "$T/df.o")" "1 1"
#  DF-3 / DF-4 (Tony, 2026-11-12, rulings 1 and then 3 of the next dispatch): every FORMs field a form writes is virtual, the drawing fields included, so each
#  write is the writing field's own copy and the registry's definition keeps no value. The control is dfShared, defined in the fixture and NOT virtual: the same
#  three writes all land in the registry's one field (300 300). The cure's own control: with every fixture loading these definitions and resolveName's
#  virtualInCode lines absent, this script read 128 green (2026-11-12, and seal 460-461's recon).
_ofeq "drawFieldsT DF-3 width= and WidtH= are each field's own (100, 300); dfShared=, not virtual, is the registry's one field (300, 300)" "$(grep '^DF-3' "$T/df.e" | sed 's/.*: //' | xargs)" "dfA width 100 dfB width 300 dfA WidtH 100 dfB WidtH 300 dfA dfShared 300 dfB dfShared 300"
_ofeq "drawFieldsT DF-4 the registry's width, fill and WidtH keep no value; dfShared holds the last write" "$(grep -c '^	width;' "$T/df.o") $(grep -c '^	fill;' "$T/df.o") $(grep -c '^	WidtH function=CGContextSetLineWidth signature=v:pd;' "$T/df.o") $(grep -c '^	dfShared=300;' "$T/df.o")" "1 1 1 1"
#  DF-5 the unparked perforation templates: a template naming one field several times keeps each value (before virtual each write landed in the one definition)
_ofeq "drawFieldsT DF-5 PerfRighT keeps its two DowN apart; PerforatioN's PerfLefT=5 is its own and the registry's PerfLefT keeps no value" "$(grep -c '^	PerfRighT DowN=GaP LefT=DeptH DowN=StridE RighT=DeptH;' "$T/df.o") $(grep '^DF-5' "$T/df.e" | awk '{print $NF}') $(grep -c '^	PerfLefT RighT=DeptH UP=StridE LefT=DeptH UP=GaP;' "$T/df.o") $(grep -c '^	DowN;' "$T/df.o")" "1 5 1 1"
_ofeq "drawFieldsT DF-6 PoinT, ArC and CurvE are defined as rule shapes" "$(grep -c '^	PoinT toX toY;' "$T/df.o") $(grep -c '^	ArC from to RadiuS;' "$T/df.o") $(grep -c '^	CurvE function=CGContextAddCurveToPoint signature=? target control1 control2;' "$T/df.o")" "1 1 1"

#  ⚑ noRoomT -- forms step 6, the rest (SEQ 627 W1, 2026-11-11): what is DRAWN under isHidden and noRoom. The layout rows are in pop.sh. nrForm is
#  200 by 100. H7 (run 2026-11-11): with drawKids' skip removed, (165,20) reads red (nOut is drawn) and NP-1 goes red.
echo ""
echo "-- isHidden and noRoom, drawn (noRoomT)."
_npF=$(ip noRoomT)
perl -e 'alarm 60; exec @ARGV' "$B" "$_npF" > "$T/np.o" 2> "$T/np.e"; _npx=$?
_npp () { grep -h '^=== pixelAt pdfRead ' "$T/np.o" | sed -n "$1,$2p" | sed 's/.*= \(r[0-9]* g[0-9]* b[0-9]* a[0-9]*\) ===.*/\1/' | sed -e 's/r255 g255 b255 a255/white/' -e 's/r239 g43 b45 a255/red/' -e 's/r0 g0 b0 a255/black/' -e 's/r175 g211 b120 a255/green/' | tr '\n' ' ' | sed 's/ $//'; }
_ofeq "noRoomT exit / sentinel / page" "$_npx $(grep -c '^NOROOM SENTINEL' "$T/np.e") $(grep -h '^=== readPDF pdfRead' "$T/np.o" | sed 's/.*size //; s/ ===//')" "0 1 200x100"
_ofeq "noRoomT NP-1 a noRoom field is not drawn: where nOut (red) would be, (165,20), is the form's white; beside it nIn (25,20) is drawn red" "$(_npp 3 3) $(_npp 1 1)" "white red"
_ofeq "noRoomT NP-2 partly outside is drawn: nPart past nBox's edge (110,20) green; nC running off the foot (100,90) red" "$(_npp 2 2) $(_npp 5 5)" "green red"
_ofeq "noRoomT NP-3 a hidden field is not drawn and takes no room: (100,55) is nB's green, where the hidden nH would have left nRow's white or its own red" "$(_npp 4 4)" "green"

echo "-- the parent chain after layout (climbT)."
#  ⚑ climbT -- SEQ 652: a field three levels down climbs to its own laid-out parents. H7: with fillDownAcross's onlyWhenRepeating guard
#  removed, CL-1 and CL-2 read "cd2 newStuff acA" and "ca2 newStuff acA". CL-0 is the definition, never laid out. CL-3 to CL-5 (SEQ 653): under a
#  repeating parent; H7 with seal 485's fillDownAcross: CL-3 and CL-4 climb to newStuff, and CL-5's kids all read y 200.
_clF=$(ip climbT)
perl -e 'alarm 60; exec @ARGV' "$B" "$_clF" > "$T/cl.o" 2> "$T/cl.e"; _clx=$?
_clr () { sed -n "s/^$1 *//p" "$T/cl.o" | xargs; }
_ofeq "climbT exit / sentinel" "$_clx $(grep -c '^CLIMBT SENTINEL' "$T/cl.e")" "0 1"
_ofeq "climbT CL-0 control, the definition: cd3 climbs cd2, cd, clDown" "$(_clr CL-0)" "cd3 cd2 cd clDown"
_ofeq "climbT CL-1 after layout under a down parent the climb is the same" "$(_clr CL-1)" "cd3 cd2 cd clDown"
_ofeq "climbT CL-2 after layout under an across parent: ca3 climbs ca2, ca, clAcross" "$(_clr CL-2)" "ca3 ca2 ca clAcross"
_clp () { awk -v pg="$1" '/^CL PAGE/{b=$3; next} b==pg' "$T/cl.o"; }
_ofeq "climbT CL-3 UNDER A REPEAT, down=3: each of the three kids climbs crCell, crRep, clNum" "$(_clp num | sed -n 's/^CL-3 *//p' | xargs)" "crKid crCell crRep clNum crKid crCell crRep clNum crKid crCell crRep clNum"
_ofeq "climbT CL-4 under down=\"*\": three rows fit, each leaf climbs crRow, crAll, clStar" "$(_clp star | sed -n 's/^CL-4 *//p' | xargs)" "crLeaf crRow crAll clStar crLeaf crRow crAll clStar crLeaf crRow crAll clStar"
_ofeq "climbT CL-5 each repeat owns its child: the kids' y are 0 100 200 (down=3) and the leaves' the same (down=*); the parent's style font and colour reach all three kids" "$(_clp num | grep 'crKid=' | sed 's/.* y=\([0-9]*\) .*/\1/' | xargs) / $(_clp star | grep 'crLeaf=' | sed 's/.* y=\([0-9]*\) .*/\1/' | xargs) / $(_clp num | grep -c '^=== drawSpans crKid font Palatino 24 1 color r239 g43 b45 ')" "0 100 200 / 0 100 200 / 3"
#  CL-6 RETIRED BY MAPPING (G3 item 1, SEQ 727, 2026-11-21): one direction per field; bothDirections and the F-157 warning are gone.
#    "clBoth is warned by name, once"  -> gone with the warning; a field naming both is now REFUSED by name: pop.sh reframeT RF-15 (pBoth).
#    "no other form here is warned"     -> carried below: no setFrame WARNING or REFUSING line in climbT at all.
#  clBoth is respelled as a row level (down="*" holding clRow across=2 height=50 holding clCross) with a leaf under each cell,
#  so the row also asks F-157's question: a field three levels down under a grid climbs to its own parents, once per copy.
_ofeq "climbT CL-6 a grid written as rows: each of the eight leaves climbs clCross, clRow, clBoth; no setFrame warning or refusal in climbT" "$(_clp both | sed -n 's/^CL-6 *//p' | sort | uniq -c | xargs) $(grep -c '^setFrame: \(WARNING\|REFUSING\)' "$T/cl.e")" "8 clLeaf clCross clRow clBoth 0"

echo "-- styles by merge at layout (styleMergeT)."
#  ⚑ styleMergeT -- SEQ 652 R1 (Tony, 2026-11-14): setFrame's mergeStyles merges a deep copy of every style:= into its field on the copy; own
#  attributes win on either side of style:=, of two styles the earlier wins. H7: with the mergeStyles call removed from setFrame, SM-1 to SM-5 go red.
_smF=$(ip styleMergeT)
perl -e 'alarm 60; exec @ARGV' "$B" "$_smF" > "$T/sm.o" 2> "$T/sm.e"; _smx=$?
_smt () { awk -v pg="$1" -v f="$2" '/^SM PAGE/{b=$3} b==pg && $1=="===" && $2=="drawSpans" && $3==f' "$T/sm.o" | sed 's/.*font \(.*\) color \(r[0-9]* g[0-9]* b[0-9]*\) .*valign \([a-z]*\) align \([a-z]*\) ===/\1 \2 \3 \4/'; }
_smb () { awk -v pg="$1" '/^SM PAGE/{b=$3; next} b==pg && !/^=== /' "$T/sm.o"; }
_ofeq "styleMergeT exit / sentinel / nothing clipped" "$_smx $(grep -c '^STYLEMERGE SENTINEL' "$T/sm.e") $(grep -c 'does not fit' "$T/sm.e")" "0 1 0"
_ofeq "styleMergeT SM-1 a style gives its field font, color and align: smA" "$(_smt run1 smA)" "Palatino 24 1 r239 g43 b45 top center"
_ofeq "styleMergeT SM-2 OWN WINS ON EITHER SIDE: color:=green left of style:= (smB) and right of it (smC) both draw green in the style's font" "$(_smt run1 smB) / $(_smt run1 smC)" "Palatino 24 1 r0 g158 b15 top center / Palatino 24 1 r0 g158 b15 top center"
_ofeq "styleMergeT SM-3 of two styles the earlier wins: smT is the first's red and the second's bottom" "$(_smt run1 smT)" "Palatino 24 1 r239 g43 b45 bottom center"
_ofeq "styleMergeT SM-4 a style's text properties reach three levels down, and a nearer own colour wins: smD1, smD3 (black from smD2); smE has no style" "$(_smt run1 smD1) / $(_smt run1 smD3) / $(_smt run1 smE)" "Palatino 24 1 r239 g43 b45 top center / Palatino 24 1 r0 g0 b0 top center / Palatino 14 0 r0 g81 b186 top left"
_ofeq "styleMergeT SM-5 no name lands twice on the laid-out copy: smC holds one color and one font" "$(_smb run1 | grep 'smC=' | grep -o 'color=' | wc -l | tr -d ' ') $(_smb run1 | grep 'smC=' | grep -o 'font=' | wc -l | tr -d ' ')" "1 1"
_ofeq "styleMergeT SM-6 the form's definition and the style print the same after two runs as before (11 lines)" "$(_smb after | md5 -q) $(_smb after | grep -c .)" "$(_smb before | md5 -q) 11"
_ofeq "styleMergeT SM-7 a second run prints and draws as the first" "$(awk '/^SM PAGE/{b=$3; next} b=="run2"' "$T/sm.o" | md5 -q)" "$(awk '/^SM PAGE/{b=$3; next} b=="run1"' "$T/sm.o" | md5 -q)"

echo "-- placeholders and looks (lookT)."
#  ⚑ lookT -- SEQ 652 R2, R3 (Tony, 2026-11-14), built SEQ 654: a placeholder resolves through the request's look, else defaultLook; one in no look
#  is refused by name. H7: with the setLook call removed from setFrame no look is known, so LK-1 to LK-4 and LK-6 go red (LK-4 on lkB's font, inherited from the form's unresolved bodyFont; its fill and colour stay). LK-5 and LK-7 stay green.
_lkF=$(ip lookT)
perl -e 'alarm 60; exec @ARGV' "$B" "$_lkF" > "$T/lk.o" 2> "$T/lk.e"; _lkx=$?
_lkb () { awk -v pg="$1" '/^LK PAGE/{b=$3; next} b==pg' "$T/lk.o"; }
_lkt () { _lkb "$1" | awk -v f="$2" '$1=="===" && $2=="drawSpans" && $3==f' | sed 's/.*font \(.*\) color \(r[0-9]* g[0-9]* b[0-9]*\) .*/\1 \2/'; }
_lkp () { _lkb "$1" | grep 'pixelAt pdfRead' | sed 's/.*= //; s/ ===.*//'; }
_ofeq "lookT exit / sentinel" "$_lkx $(grep -c '^LOOKT SENTINEL' "$T/lk.e")" "4 1"
_ofeq "lookT LK-1 NO LOOK IN THE REQUEST, defaultLook: the page white, lkA in headingFont and textColor, lkC (through a style) in headingFont and accent" "$(_lkp none) / $(_lkt none lkA) / $(_lkt none lkC)" "r255 g255 b255 a255 / Palatino 24 1 r0 g0 b0 / Palatino 24 1 r239 g43 b45"
_ofeq "lookT LK-2 THE SAME FORM UNDER look:=lkNight: the page black, lkA Courier white, lkC Courier lightBlue" "$(_lkp night) / $(_lkt night lkA) / $(_lkt night lkC)" "r0 g0 b0 a255 / Courier New 24 1 r255 g255 b255 / Courier New 24 1 r206 g255 b255"
_ofeq "lookT LK-3 a look that merges defaultLook and writes accent: only lkC's colour changes (green)" "$(_lkp green) / $(_lkt green lkA) / $(_lkt green lkC)" "r255 g255 b255 a255 / Palatino 24 1 r0 g0 b0 / Palatino 24 1 r0 g158 b15"
_ofeq "lookT LK-4 an ordinary name falls through under every look: lkB's fill:=wall and color:=blue, four pages" "$(for _p in none night green none2; do printf '%s %s / ' "$(_lkb $_p | grep 'lkB=' | grep -o 'fill=[a-zA-Z]*')" "$(_lkt $_p lkB)"; done)" "fill=wall Palatino 14 0 r0 g81 b186 / fill=wall Palatino 14 0 r0 g81 b186 / fill=wall Palatino 14 0 r0 g81 b186 / fill=wall Palatino 14 0 r0 g81 b186 / "
_ofeq "lookT LK-5 the form, its style, defaultLook and lkNight print the same after five layouts as before (7 lines)" "$(_lkb after | md5 -q) $(_lkb after | grep -c .)" "$(_lkb before | md5 -q) 7"
_ofeq "lookT LK-6 with no look again the page reads as LK-1 (9 lines each)" "$(_lkb none2 | md5 -q) $(_lkb none2 | grep -c .)" "$(_lkb none | md5 -q) 9"
_ofeq "lookT LK-7 A PLACEHOLDER IN NO LOOK is refused by name, once, and left as written" "$(grep -c '^REFUSED lkBad -- its fill names the placeholder orphan and no look holds it' "$T/lk.e") $(_lkb bad | grep -c 'fill=orphan')" "1 1"
_ofeq "lookT LK-8 A STYLE WITH NO FILL DRAWS WITH NO REFUSAL (F-156): lkC, whose style holds font and colour only, 0 displayFill refusals on four pages; the one refusal in the run is lkBad's unresolved fill" "$(grep -c '^REFUSED lkC .* (displayFill)$' "$T/lk.e") $(grep -c '^REFUSED lkBad .* (displayFill)$' "$T/lk.e") $(grep -c '^REFUSED .* (displayFill)$' "$T/lk.e")" "0 1 1"

echo "-- a run's style through the look; the look goes down to a held form; the box warning (runLookT)."
#  ⚑ runLookT -- stroke 4 (SEQ 655): a run's style is its own deep copy with its placeholders resolved through the look its form was laid out under (the last layout's until SEQ 762; lookCopyT); a form held
#  in a field is laid out under its host's look; a run whose style holds a box attribute is warned by name. H7, one variable each: with resolveLook
#  removed from typeset RL-1, RL-2, RL-5, RL-6 (the colour) and RL-7 go red; with placeForm's look line removed RL-4 and RL-5 go red (the held form stays white and red under the night look).
_rlF=$(ip runLookT)
perl -e 'alarm 60; exec @ARGV' "$B" "$_rlF" > "$T/rl.o" 2> "$T/rl.e"; _rlx=$?
_rlb () { awk -v pg="$1" '/^RL PAGE/{b=$3; next} b==pg' "$T/rl.o"; }
_rls () { _rlb "$1" | sed -n 's/^SPAN //p' | xargs; }
_ofeq "runLookT exit / sentinel" "$_rlx $(grep -c '^RUNLOOKT SENTINEL' "$T/rl.e")" "4 1"
_ofeq "runLookT RL-1 a run's style naming a placeholder (color:=accent), no look: the run's span holds defaultLook's red; the spans beside it hold none of their own" "$(_rls plain)" "plain field run red end field"
_ofeq "runLookT RL-2 the same text under look:=rnNight: the run holds lightBlue; and with no look again, red" "$(_rls night) / $(_rls plain2)" "plain field run lightBlue end field / plain field run red end field"
_ofeq "runLookT RL-3 the style and the form print the same after seven layouts as before (3 lines)" "$(_rlb after | md5 -q) $(_rlb after | grep -c .)" "$(_rlb before | md5 -q) 3"
_ofeq "runLookT RL-4 THE LOOK GOES DOWN: a form held in a field is white under no look and black under its host's look:=rnNight" "$(_rlb host | grep 'rnForm down' | grep -o 'fill=[a-zA-Z]* font=[a-zA-Z]* color=[a-zA-Z]*') / $(_rlb hostnight | grep 'rnForm down' | grep -o 'fill=[a-zA-Z]* font=[a-zA-Z]* color=[a-zA-Z]*')" "fill=white font=normalFont color=black / fill=black font=normalFont color=white"
_ofeq "runLookT RL-5 the held form's run follows the host's look too: red, then lightBlue" "$(_rls host) / $(_rls hostnight)" "plain field run red end field / plain field run lightBlue end field"
_ofeq "runLookT RL-6 THE BOX WARNING: a run whose style holds fill and rounded is warned once for each, by name, and still takes its colour" "$(grep -c '^drawSpans: WARNING rnBoxText -- its text names the style rnBoxy which holds the box attribute fill ' "$T/rl.e") $(grep -c '^drawSpans: WARNING rnBoxText -- its text names the style rnBoxy which holds the box attribute rounded ' "$T/rl.e") $(grep -c 'holds the box attribute' "$T/rl.e") / $(_rls box)" "1 1 2 / a field boxy red run field"
_ofeq "runLookT RL-7 a run's style naming a placeholder no look holds is refused by name, by drawSpans, once" "$(grep -c '^REFUSED rnLost -- its color names the placeholder rnOrphan and no look holds it.*(drawSpans)' "$T/rl.e") $(grep -c '^REFUSED ' "$T/rl.e")" "1 1"

echo "-- show(form): a form fired by one call (showT)."
#  ⚑ showT -- the show dispatch R2 (Tony, 2026-11-14), SEQ 660: show(form) builds its own request; the path is the form's own path=, else
#  IncantForms/PDF/output.pdf; a form naming look:= is laid out under it. SH-4 writes output.pdf, which is Tony's: it is moved aside here and put back.
#  H7 (SEQ 660): the look lines out of show -> SH-2 red (white page, Palatino); the own-path arm out -> SH-1 to SH-3 and SH-5 name output.pdf.
_shF=$(ip showT)
_shOut=IncantForms/PDF/output.pdf
rm -f "$T/sh.keep"; [ -f "$_shOut" ] && mv "$_shOut" "$T/sh.keep"
rm -f /tmp/incantTest.pdf
perl -e 'alarm 60; exec @ARGV' "$B" "$_shF" > "$T/sh.o" 2> "$T/sh.e"; _shx=$?
_shNew=0; [ -s "$_shOut" ] && _shNew=1
[ -f "$T/sh.keep" ] && mv "$T/sh.keep" "$_shOut"
_shb () { awk -v pg="$1" '/^SH PAGE/{b=$3; next} b==pg' "$T/sh.o"; }
#  _shs reads the "=== show <form> to <path> ===" line only: since SEQ 686 show also says "viewer off" or "opened" after it
_shs () { _shb "$1" | grep '^=== show .* to ' | sed 's/^=== show //; s/ ===.*//'; }
_sht () { _shb "$1" | awk '$1=="===" && $2=="drawSpans"' | sed 's/.*drawSpans \([A-Za-z]*\) font \(.*\) color \(r[0-9]* g[0-9]* b[0-9]*\) .*/\1 \2 \3/'; }
_shp () { _shb "$1" | grep 'pixelAt pdfRead' | sed 's/.*= //; s/ ===.*//'; }
_ofeq "showT exit / sentinel" "$_shx $(grep -c '^SHOWT SENTINEL' "$T/sh.e")" "0 1"
_ofeq "showT SH-1 A FORM WITH path=: show names the form and its path, and the page is drawn there under defaultLook" "$(_shs plain) / $(_shp plain) / $(_sht plain)" "shPlain to /tmp/incantTest.pdf / r255 g255 b255 a255 / shA Palatino 24 1 r0 g0 b0"
_ofeq "showT SH-2 A FORM NAMING look:=shNight is laid out under it: black page, Courier white" "$(_shs dark) / $(_shp dark) / $(_sht dark)" "shDark to /tmp/incantTest.pdf / r0 g0 b0 a255 / shB Courier New 24 1 r255 g255 b255"
_ofeq "showT SH-3 the look does not stay in show's request: shPlain again reads as SH-1" "$(_shp plain2) / $(_sht plain2)" "$(_shp plain) / $(_sht plain)"
_ofeq "showT SH-4 A FORM WITH NO path is written to IncantForms/PDF/output.pdf (line / a new file written)" "$(_shs home) / $_shNew" "shHome to IncantForms/PDF/output.pdf / 1"
#  SH-5 re-pinned 10 -> 11 (SEQ 762, popups stroke 0): the laid-out copy's top carries one attribute more, laidLook, the look it was laid out under.
#  SH-5 re-pinned 11 -> 12 (SEQ 763, popups stroke 1): and one more, laidForm, the name of the form the layout was for.
_ofeq "showT SH-5 show returns the laid-out copy: a list of 12 (its attributes, laidLook and laidForm among them, and its one member), width 400" "$(grep '^SH-5 ' "$T/sh.e" | xargs)" "SH-5 list 12 width 400"
_ofeq "ibkantT IB-7 IBkant's OWN listener calls show(IBkant): four show lines (the first page and three clicks), each to the path the fixture put on the form" "$(grep -c '^=== show IBkant to /tmp/incantTest.pdf ===' "$T/ib.o") $(grep -c '^=== show ' "$T/ib.o")" "4 4"

echo "-- selection is per form: two plain windows side by side (windowSelectT)."
#  ⚑ windowSelectT -- popups stroke 1 (SEQ 763, 2026-11-23; Tony's ruling 6, docs/popupsRecon.md): SELECTION IS PER FORM. utilities' selections keeps, by the
#  name of the form a window shows, the name of the field selected there; describedNames the same for what its help box described last. A layout reads its own
#  form's entry (slTop); a click knows its form from laidForm on the copy's top. Two offscreen windows, both laid out again before every read. Each row reads
#  four left-edge pixels (A's first field, A's wsShared, B's first field, B's wsShared; BLUE is the outline, midBlue) and each help box's characters drawn.
#  Control (H7, 2026-11-23, on the committed file, no build): one key for every form (slTop = "one" in setFrame, skF = "one" in selectKeep), which is the
#  one selection for the run that stood until this stroke -> S-2 to S-6 all move: A's outline and help text go when B is clicked, A's box shows B's words
#  at S-3, wsShared is outlined in both at S-4, unselect(wsA) at S-5 leaves B's wsShared outlined.
_wsF=$(ip windowSelectT)
GCSTRESS=1000 perl -e 'alarm 120; exec @ARGV' "$B" "$_wsF" > "$T/ws.o" 2> "$T/ws.e"; _wsx=$?
_wsr() { awk -v p="WS-PAGE $1 " '$0 == p {f=1; next} /^WS-PAGE /{f=0} f' "$T/ws.o" > "$T/ws.page"
         printf '%s / A %s / B %s' "$(grep '^=== pixelAt' "$T/ws.page" | sed 's/.*= //; s/ ===//; s/r0 g120 b215 a255/BLUE/; s/r0 g158 b15 a255/green/; s/r255 g255 b255 a255/white/' | xargs)" \
            "$(grep '^=== drawSpans wsBoxA ' "$T/ws.page" | tail -1 | sed 's/.* drawn \([0-9]*\) of.*/\1/')" "$(grep '^=== drawSpans wsBoxB ' "$T/ws.page" | tail -1 | sed 's/.* drawn \([0-9]*\) of.*/\1/')"; }
_ofeq "windowSelectT exit / sentinel / nothing refused" "$_wsx $(grep -c '^WINDOWSELECT SENTINEL' "$T/ws.e") $(cat "$T/ws.o" "$T/ws.e" | grep -c 'REFUS')" "0 1 0"
_ofeq "windowSelectT S-0 nothing selected: no outline in either window, each help box its own text" "$(_wsr S-0)" "green white green white / A 5 / B 13"
_ofeq "windowSelectT S-1 wsOne clicked in A: outlined, A's box shows its description; B untouched" "$(_wsr S-1)" "BLUE white green white / A 19 / B 13"
_ofeq "windowSelectT S-2 wsTwo clicked in B: B outlines it and describes it; A STILL OUTLINES wsOne AND STILL SHOWS ITS WORDS (both gone until SEQ 763)" "$(_wsr S-2)" "BLUE white BLUE white / A 19 / B 37"
_ofeq "windowSelectT S-3 A's help box itself clicked: A's box still shows what A described last (19), not B's (37)" "$(_wsr S-3)" "green white BLUE white / A 19 / B 37"
_ofeq "windowSelectT S-4 wsShared clicked in A: outlined in A only; B's wsShared plain, B still outlines wsTwo" "$(_wsr S-4)" "green BLUE BLUE white / A 5 / B 37"
_ofeq "windowSelectT S-5 unselect(wsA): A has no outline; B keeps its own" "$(_wsr S-5)" "green white BLUE white / A 5 / B 37"
_ofeq "windowSelectT S-6 the mock click by name is kept under the same form: wsOne outlined and described in A at the next layout" "$(_wsr S-6)" "BLUE white BLUE white / A 19 / B 37"

echo "-- popup(request): a form opened at the field it is opened on, and what it remembers (windowPopupT)."
#  ⚑ windowPopupT -- popups stroke 2 (SEQ 766, 2026-11-23; Tony's rulings 1, 2, 4; docs/popupsRecon.md). utilities' popup(request), form:= the popup form and
#  on:= a field of a laid-out copy in a window: the form opens in its own window with its top left under the field's bottom left (the field's frame is in
#  screen points), every time -- open already, it is closed and opened again there. popupTargets keeps, by the popup form's name, the form and field (and the
#  poured member) it was opened on, by NAME; windowShut removes the entry when the popup closes. Also here: a frame part holding 0 is kept (framePart).
#  Where the window really is, is read from its close line ("kept WxH at (x,y)", the window's own frame), not from popup's own line. GCSTRESS=1000, not shown.
#  (SEQ 770: the row reader takes popup's own "opened" line by its full shape, so the window's new "popup window:" lines, stroke 4's and read by windowOwnerT, are not in these rows.)
#  Controls (H7, 2026-11-23, on the committed file, no build), one each: the frame not handed to the window -> every close reads the declared (5,5);
#  the target not written -> every PP-TARGET reads none (and P-2 no longer moves the popup); framePart's old value test -> P-4 closes at (5,30), x lost.
_ppF=$(ip windowPopupT)
GCSTRESS=1000 perl -e 'alarm 120; exec @ARGV' "$B" "$_ppF" > "$T/pp.o" 2> "$T/pp.e"; _ppx=$?
_ppb() { awk -v p="PP-PAGE $1 " '$0 == p {f=1; next} /^PP-PAGE /{f=0} f' "$T/pp.o"; }
_ppl() { _ppb "$1" | grep '^=== popup [A-Za-z]* opened\|^=== window closed\|^PP-TARGET\|^=== readWindow' | sed 's/^=== //; s/ *=== *$//; s/ *$//; s/^PP-TARGET [^ ]* /target /' | tr '\n' ';' | sed 's/;$//'; }
_ofeq "windowPopupT exit / sentinel / the three refusals and readWindow's, no other" "$_ppx $(grep -c '^WINDOWPOPUP SENTINEL' "$T/pp.e") $(cat "$T/pp.o" "$T/pp.e" | grep -c 'REFUS')" "4 1 4"
_ofeq "windowPopupT P-0 no popup yet: no target" "$(_ppl P-0)" "target none, of 0"
_ofeq "windowPopupT P-1 A FIELD'S CLICK OPENS THE POPUP AT THAT FIELD: under ppA's bottom left (40,100), its own 120x80; it remembers form ppHost, field ppA" "$(_ppl P-1)" "popup ppPop opened on ppHost ppA each none at 40 100;target form ppHost field ppA each none of 1;readWindow ppRead title [A popup] size 120x80"
_ofeq "windowPopupT P-2 OPENED AGAIN ON ANOTHER FIELD: closed where P-1 put it, (40,100), opened at ppB's (40,140); the target is ppB; one entry, one window" "$(_ppl P-2)" "window closed: ppPop kept 120x80 at (40,100);popup ppPop opened on ppHost ppB each none at 40 140;target form ppHost field ppB each none of 1;readWindow ppRead title [A popup] size 120x80"
_ofeq "windowPopupT P-3 THE POPUP CLOSED: it was at (40,140); the target is gone; no window holds it" "$(_ppl P-3) / $(grep -c '^REFUSED ppRead.* (readWindow)$' "$T/pp.e")" "window closed: ppPop kept 120x80 at (40,140);target none, of 0 / 1"
_ofeq "windowPopupT P-4 A FIELD AT THE SCREEN'S (0,0): the popup opens at x 0, y 30 -- a frame part of 0 is kept (dropped until SEQ 766)" "$(_ppl P-4)" "popup ppPop opened on ppEdge ppZ each none at 0 30;target form ppEdge field ppZ each none of 1;window closed: ppPop kept 120x80 at (0,30)"
_ofeq "windowPopupT P-5 ERRANT no on:=, and a field with no frame: each refused by name, once; nothing opened, no target" "$(grep -c '^REFUSED ppNoOn -- its request needs form:=thePopupForm and on:=theField' "$T/pp.e") $(grep -c '^REFUSED ppDef -- the field ppLoose has no frame' "$T/pp.e") / $(_ppl P-5)" "1 1 / target none, of 0"
_ofeq "windowPopupT P-6 ERRANT windows = 0: refused by name, once; nothing opened, no target" "$(grep -c '^REFUSED ppAsk -- windows are off' "$T/pp.e") / $(_ppl P-6)" "1 / target none, of 0"

echo "-- OK and Cancel: a popup's value goes back by name, the popup closes, its form is redrawn in place (windowOkT)."
#  ⚑ windowOkT -- popups stroke 3 (SEQ 768, 2026-11-24; Tony's ruling 4; docs/popupsRecon.md). utilities' popupPick, popupOk and popupCancel, the shared click
#  actions of a popup form, each handed the clicked field and knowing its popup from laidForm on the copy's top. popupPick keeps the field's text as the
#  popup's value (popupTargets, value=); popupOk writes it as the TEXT of the field the popup was opened on, in the DEFINITION, found by name in FORMs, closes
#  the popup and has the form's window laid out again where it is (guiHost.mm windowRedraw: not moved, not raised); popupCancel closes and writes nothing.
#  Every click in the popup is a real mouse-up in the popup's own window, so OK and Cancel close the window they were clicked in (not measured until now).
#  Each row reads: the definition's two texts and okA's height; popups open (targets); the form's window against the bitmap read just after the popup opened
#  (same = equal pixel for pixel); and whether a window still holds the popup (readWindow's refusal by name: gone). GCSTRESS=1000, not shown.
#  Controls (H7, 2026-11-24, on the committed file, no build), one each: the write removed -> K-4 and K-5 keep first / second and the page same; the close
#  removed -> the popup is held and its target stays at K-3 to K-5; windowRedraw removed -> K-4 and K-5 are written but the page reads same; the write made
#  from the string expression, not its .texT -> okA loses its height at K-4 (the read echoes its own name) and the page breaks.
_okF=$(ip windowOkT)
GCSTRESS=1000 perl -e 'alarm 120; exec @ARGV' "$B" "$_okF" > "$T/ok.o" 2> "$T/ok.e"; _okx=$?
_okb() { awk -v p="OK-PAGE $1 " '$0 == p {f=1; next} /^OK-PAGE /{f=0} f' "$2"; }
_okl() { printf '%s / page %s / popup %s' "$(_okb "$1" "$T/ok.o" | grep '^OK-TEXT\|^=== popupPick\|^=== popupOk\|^=== popupCancel\|^=== window closed\|^=== window redrawn' | sed 's/^=== //; s/ *=== *$//; s/ *$//; s/^OK-TEXT [^ ]* //; s/ kept .*//' | tr '\n' ';' | sed 's/;$//')" \
            "$(_okb "$1" "$T/ok.o" | grep '^=== displayDiff okSame' | sed 's/.*differing \([0-9]*\),.*/\1/; s/^0$/same/; s/^[0-9][0-9]*$/differs/')" \
            "$( [ "$(_okb "$1" "$T/ok.e" | grep -c '^REFUSED okPopRead.* (readWindow)$')" = 1 ] && echo gone || echo held)"; }
_ofeq "windowOkT exit / sentinel / refusals: readWindow's seven (no popup window, one a page) and K-6's, no other" "$_okx $(grep -c '^WINDOWOK SENTINEL' "$T/ok.e") $(cat "$T/ok.o" "$T/ok.e" | grep -c 'REFUS')" "4 1 8"
_ofeq "windowOkT K-0 nothing yet: first, second" "$(_okl K-0)" "okA [ first ] okB [ second ] okA height 40 targets 0 / page same / popup gone"
_ofeq "windowOkT K-1 CANCEL, CLICKED IN THE POPUP'S OWN WINDOW: red was picked; nothing written, the popup closed, the form's page equal pixel for pixel" "$(_okl K-1)" "popupPick okPop value red;popupCancel okPop closed, nothing written;window closed: okPop;okA [ first ] okB [ second ] okA height 40 targets 0 / page same / popup gone"
_ofeq "windowOkT K-2 the close button after a pick: the same as Cancel" "$(_okl K-2)" "popupPick okPop value red;window closed: okPop;okA [ first ] okB [ second ] okA height 40 targets 0 / page same / popup gone"
_ofeq "windowOkT K-3 OK with nothing picked: says so, writes nothing, closes; the form laid out again in place, its page equal" "$(_okl K-3)" "popupOk okPop nothing picked, nothing written;window closed: okPop;window redrawn in place: okHost;okA [ first ] okB [ second ] okA height 40 targets 0 / page same / popup gone"
_ofeq "windowOkT K-4 OK: THE VALUE GOES BACK BY NAME -- okA reads red in the definition, its height kept; the popup closed; okHost redrawn in place and its page differs" "$(_okl K-4)" "popupPick okPop value red;popupOk okPop wrote red to okHost okA;window closed: okPop;window redrawn in place: okHost;okA [ red ] okB [ second ] okA height 40 targets 0 / page differs / popup gone"
_ofeq "windowOkT K-5 opened on okB, two picks: the later one is written, to okB; okA keeps red" "$(_okl K-5)" "popupPick okPop value red;popupPick okPop value a longer blue;popupOk okPop wrote a longer blue to okHost okB;window closed: okPop;window redrawn in place: okHost;okA [ red ] okB [ a longer blue ] okA height 40 targets 0 / page differs / popup gone"
_ofeq "windowOkT K-6 ERRANT popupOk fired by a field in no popup: refused by name, once; nothing written" "$(grep -c '^REFUSED okLoose -- it is in no open popup' "$T/ok.e") / $(_okl K-6)" "1 / okA [ red ] okB [ a longer blue ] okA height 40 targets 0 / page same / popup gone"
echo "-- Editing, stroke 1: a field marked editable is typed into and written back by name (windowEditT)."
#  ⚑ windowEditT -- editing stroke 1 (SEQ 821, 2026-12-02; Tony's seven rulings of 2026-12-01, docs/formEditRecon.md). A field carrying editable, clicked,
#  gets Apple's text view over it (guiHost.mm EDITING: the editor knows its field by form name and field name, never by the copy); utilities' clickField
#  asks through editOpen, and the window opens it on the copy the click's own layout made. Typing is windowType (the editor's own insertText:), keys are
#  windowEditKey (its own doCommandBySelector:), a click outside is windowClick at a point. An edit that ends hands utilities' editDone form= field= text=,
#  and editDone writes the TEXT ALONE into the field in the DEFINITION, which tells its listeners, fires onEdit:= once if the field names one, and has the
#  window laid out again in place. Each row reads its page's lines in order, then the three texts in the definition, edOne's height, attribute count and
#  datA, the listener's count, onEdit's count, edPlain's click count, and the window against the bitmap read before anything. GCSTRESS=1000, not shown.
#  Controls (H7, 2026-12-02, on the committed file, no build), one each: the write removed from editDone -> the definition keeps first / a b / late and the
#  listener stays at 0: eleven rows fail, E-1 to E-11; the editable read removed from clickField -> no edit opens anywhere: twelve fail, all but E-0.
_edF=$(ip windowEditT)
GCSTRESS=1000 perl -e 'alarm 120; exec @ARGV' "$B" "$_edF" > "$T/ed.o" 2> "$T/ed.e"; _edx=$?
_edb() { awk -v p="ED-PAGE $1 " '$0 == p {f=1; next} /^ED-PAGE /{f=0} f' "$2"; }
_edl() { _edb "$1" "$T/ed.o" | grep -v '^$' | grep -v '^=== drawSpans\|^=== windowClick\|^=== click .* selected\|fired nothing\|^=== windowEditKey\|^=== readWindow\|^=== window redrawn\|^=== show ' | sed 's/^=== //; s/ *=== *$//; s/ *$//; s/^ED-TEXT [^ ]* //; s/^displayDiff.*differing \([0-9]*\),.*/page \1/; s/^page 0$/page same/; s/^page [0-9][0-9]*$/page differs/; s/ kept .*//' | tr '\n' ';' | sed 's/;$//'; }
_ofeq "windowEditT exit / sentinel / refusals on stderr: the three of E-8, windowType's and windowEditKey's of E-9, the unknown key of E-10, readWindow's after the close, no other" "$_edx $(grep -c '^WINDOWEDIT SENTINEL' "$T/ed.e") $(grep -c 'REFUS' "$T/ed.e") $(grep -c 'REFUS' "$T/ed.o")" "4 1 7 0"
_ofeq "windowEditT E-0 nothing yet: the three texts in the definition, the page equal to itself" "$(_edl E-0)" "one [ first ] many [ a b ] late [ late ] one height 30 attrs 3 datA 13 heard 0 onEdit 0 clicks 0;page same"
_ofeq "windowEditT E-1 ONE LINE, RETURN ENDS IT AND WRITES: firstX is in the DEFINITION, by name; onEdit fired once, handed the field holding the new text; the height and the attribute count as they were; the page differs" "$(_edl E-1)" "window edit opened: edHost edOne, one line (1 fit), text [first];windowType edHost edOne: now [firstX];window edit ended: edHost edOne by return, text [firstX];editDone wrote firstX to edHost edOne;editDone edHost edOne fired onEdit;ED-ONEDIT handed edOne holding [ firstX ];one [ firstX ] many [ a b ] late [ late ] one height 30 attrs 3 datA 13 heard 0 onEdit 1 clicks 0;page differs"
_ofeq "windowEditT E-2 SEVERAL LINES: Return adds a line and the edit stays open; a click on another field ends it and writes; that click then fires the field's own action as before" "$(_edl E-2)" "window edit opened: edHost edMany, several lines (5 fit), text [a b];windowType edHost edMany: now [a bX];windowType edHost edMany: now [a bX;Y];window edit ended: edHost edMany by click, text [a bX;Y];editDone wrote a bX;Y to edHost edMany;click edHost edPlain fired onClick edClicked;one [ firstX ] many [ a bX;Y ] late [ late ] one height 30 attrs 3 datA 13 heard 0 onEdit 1 clicks 1;page differs"
#  lineBreakDrawn (editing stroke 2, part C, SEQ 823): fixit editLineBreakNotDrawn retired by mapping to this row and typesetT TY-10 (the PDF); its text is in incant/attic. H7 (2026-12-02, committed file, no build): typeset's `tsSpan.space = 2` taken out -> this reads lines 1 and TY-10 reads 25 of 25.
_ofeq "windowEditT E-2b THE TYPED LINE BREAK IS DRAWN: after the several-line edit is written, the floor draws edMany as two lines (a bX / Y), all six characters" "$(_edb E-2 "$T/ed.o" | grep '^=== drawSpans edMany ' | tail -1 | sed 's/.* \(lines [0-9]* drawn [0-9]* of [0-9]*\) .*/\1/')" "lines 2 drawn 6 of 6"
_ofeq "windowEditT E-3 ESCAPE: what was typed is dropped, nothing written, onEdit not fired" "$(_edl E-3)" "window edit opened: edHost edOne, one line (1 fit), text [firstX];windowType edHost edOne: now [firstXY];window edit cancelled: edHost edOne by escape, nothing written;one [ firstX ] many [ a bX;Y ] late [ late ] one height 30 attrs 3 datA 13 heard 0 onEdit 1 clicks 1;page differs"
_ofeq "windowEditT E-4 A RESIZE MID-EDIT ends the edit and writes" "$(_edl E-4)" "window edit opened: edHost edOne, one line (1 fit), text [firstX];windowType edHost edOne: now [firstXY];window resized: edHost now 300x330 at (40,60);window edit ended: edHost edOne by resize, text [firstXY];editDone wrote firstXY to edHost edOne;editDone edHost edOne fired onEdit;ED-ONEDIT handed edOne holding [ firstXY ];one [ firstXY ] many [ a bX;Y ] late [ late ] one height 30 attrs 3 datA 13 heard 0 onEdit 2 clicks 1;page differs"
_ofeq "windowEditT E-5 A LISTENER of the written field hears the one write once (heard 0 -> 1); a field naming no onEdit fires none" "$(_edl E-5)" "window edit opened: edHost edLate, one line (1 fit), text [late];windowType edHost edLate: now [lateX];window edit ended: edHost edLate by return, text [lateX];editDone wrote lateX to edHost edLate;one [ firstXY ] many [ a bX;Y ] late [ lateX ] one height 30 attrs 3 datA 13 heard 1 onEdit 2 clicks 1;page differs"
_ofeq "windowEditT E-6 AN EMPTIED BOX writes a text of no characters: the field is still there, its height and attribute count as they were, datA still a string's; onEdit fired handed it" "$(_edl E-6)" "window edit opened: edHost edOne, one line (1 fit), text [firstXY];window edit ended: edHost edOne by return, text [];editDone wrote  to edHost edOne;editDone edHost edOne fired onEdit;ED-ONEDIT handed edOne holding [  ];one [  ] many [ a bX;Y ] late [ lateX ] one height 30 attrs 3 datA 13 heard 1 onEdit 3 clicks 1;page differs"
_ofeq "windowEditT E-7 the emptied box is still clicked and edited: it opens holding nothing and takes text again; the spaces typed at each end are written too" "$(_edl E-7)" "window edit opened: edHost edOne, one line (1 fit), text [];windowType edHost edOne: now [ back];window edit ended: edHost edOne by return, text [ back ];editDone wrote  back  to edHost edOne;editDone edHost edOne fired onEdit;ED-ONEDIT handed edOne holding [  back  ];one [  back  ] many [ a bX;Y ] late [ lateX ] one height 30 attrs 3 datA 13 heard 1 onEdit 4 clicks 1;page differs"
_ofeq "windowEditT E-8 THE THREE REFUSALS, by name, once each, nothing opened and nothing written: a text holding an insert; a poured cell; no window to edit in (windows = 0)" "$(_edb E-8 "$T/ed.e" | grep -c '^REFUSED edIns -- in edHost its text holds an insert.* (windowEdit)$') $(_edb E-8 "$T/ed.e" | grep -c '^REFUSED edCell -- a poured cell') $(_edb E-8 "$T/ed.e" | grep -c '^REFUSED edOne -- no window to edit in (windows = 0') / opened $(_edb E-8 "$T/ed.o" | grep -c 'window edit opened') / $(_edl E-8)" "1 1 1 / opened 0 / one [  back  ] many [ a bX;Y ] late [ lateX ] one height 30 attrs 3 datA 13 heard 1 onEdit 4 clicks 1;page differs"
_ofeq "windowEditT E-9 NOT EDITABLE: a click on a field without editable opens nothing and fires its action as before; typing and a key then refuse by name, no edit being open" "opened $(_edb E-9 "$T/ed.o" | grep -c 'window edit opened') / $(_edb E-9 "$T/ed.e" | grep -c '^REFUSED edTyX -- no edit is open.* (windowType)$') $(_edb E-9 "$T/ed.e" | grep -c '^REFUSED edRet -- no edit is open.* (windowEditKey)$') / $(_edl E-9)" "opened 0 / 1 1 / click edHost edPlain fired onClick edClicked;one [  back  ] many [ a bX;Y ] late [ lateX ] one height 30 attrs 3 datA 13 heard 1 onEdit 4 clicks 2;page differs"
_ofeq "windowEditT E-10 an unknown key is refused by name and the edit stays open until Escape; A LATER SHOW draws the edited text: the floor draws edOne's 4 characters (back, its end spaces not counted), where the first page drew 5 (first)" "$(_edb E-10 "$T/ed.e" | grep -c '^REFUSED edBadKey -- needs key=.* (windowEditKey)$') / $(_edl E-10 | sed 's/;one \[.*//') / first page $(_edb E-0 "$T/ed.o" | grep '^=== drawSpans edOne ' | tail -1 | sed 's/.* drawn \([0-9]* of [0-9]*\) .*/\1/'), after the show $(_edb E-10 "$T/ed.o" | grep '^=== drawSpans edOne ' | tail -1 | sed 's/.* drawn \([0-9]* of [0-9]*\) .*/\1/')" "1 / window edit opened: edHost edOne, one line (1 fit), text [ back ];window edit cancelled: edHost edOne by escape, nothing written;windowOffscreen: edHost is already open in a window; no second window / first page 5 of 5, after the show 4 of 4"
_ofeq "windowEditT E-11 A CLOSE MID-EDIT cancels: what was typed is dropped, nothing written, the window gone (readWindow refuses by name)" "$(_edl E-11 | sed 's/;page .*//') / gone $(_edb E-11 "$T/ed.e" | grep -c '^REFUSED edNow.* (readWindow)$')" "window edit opened: edHost edOne, one line (1 fit), text [ back ];windowType edHost edOne: now [ back Y];window edit cancelled: edHost edOne by close, nothing written;window closed: edHost;one [  back  ] many [ a bX;Y ] late [ lateX ] one height 30 attrs 3 datA 13 heard 1 onEdit 4 clicks 2 / gone 1"
echo "-- Editing, stroke 2: the edit keys in an open box (windowKeysT)."
#  ⚑ windowKeysT -- editing stroke 2, part B (SEQ 823, 2026-12-02; fixit editKeysDead, retired by mapping to these rows; its text is in incant/attic).
#  A Cmd key is a key equivalent, and incant has no menu to turn one into a command, so in an open box the edit keys did nothing (Tony, a real window).
#  The key now comes to the window's Layout (performKeyEquivalent:), which does it on the open editor. windowCmdKey is the fleet's door: the key-down
#  is offered to the window, then to the menu, and the line says who took it. Each row reads its page's lines in order, then the two texts in the
#  definition. THE CONTROL IS RUN HERE: the same file with WINDOW_EDIT_NOKEYS (the Layout does not take the key: the state before the stroke).
_ekF=$(ip windowKeysT)
_ekClip=$(pbpaste 2>/dev/null | md5 -q)
GCSTRESS=1000 perl -e 'alarm 120; exec @ARGV' "$B" "$_ekF" > "$T/ek.o" 2> "$T/ek.e"; _ekx=$?
WINDOW_EDIT_NOKEYS=1 perl -e 'alarm 120; exec @ARGV' "$B" "$_ekF" > "$T/ekn.o" 2> "$T/ekn.e"
_ekb() { awk -v p="EK-PAGE $1 " '$0 == p {f=1; next} /^EK-PAGE /{f=0} f' "$T/ek.o"; }
_ekl() { _ekb "$1" | grep '^=== windowCmdKey\|^=== window edit\|^EK-TEXT' | sed 's/^=== //; s/ *=== *$//; s/ *$//; s/^EK-TEXT [^ ]* //; s/^windowCmdKey ekHost //; s/^window edit key: ekHost //; s/^window edit //' | tr '\n' ';' | sed 's/;$//'; }
_ofeq "windowKeysT exit / sentinel / REFUS lines on either stream / the user's clipboard after the run" "$_ekx $(grep -c '^WINDOWKEYS SENTINEL' "$T/ek.e") $(cat "$T/ek.o" "$T/ek.e" | grep -c 'REFUS') $([ "$(pbpaste 2>/dev/null | md5 -q)" = "$_ekClip" ] && echo untouched || echo CHANGED)" "0 1 0 untouched"
_ofeq "windowKeysT K-0 no box open: Cmd-A is taken by nothing, and nothing else is said" "$(_ekl K-0)" "cmd-a: nothing took it;one [ first ] two [ second ]"
_ofeq "windowKeysT K-1 A BOX OPEN: a Cmd key that is no edit key is taken by nothing; Cmd-A selects all, Cmd-C copies, Cmd-V pastes over the selection, Cmd-V again after it" "$(_ekl K-1)" "opened: ekHost ekOne, one line (1 fit), text [first];cmd-q: nothing took it;ekOne select all, now [first];cmd-a: the window took it;ekOne copy, now [first];cmd-c: the window took it;ekOne paste, now [first];cmd-v: the window took it;ekOne paste, now [firstfirst];cmd-v: the window took it;one [ first ] two [ second ]"
_ofeq "windowKeysT K-2 Cmd-Z undoes the last paste; Shift-Cmd-Z does it again" "$(_ekl K-2)" "ekOne undo, now [first];cmd-z: the window took it;ekOne redo, now [firstfirst];cmd-shift-z: the window took it;one [ first ] two [ second ]"
_ofeq "windowKeysT K-3 Cmd-A then Cmd-X cuts everything; Return writes the emptied box" "$(_ekl K-3)" "ekOne select all, now [firstfirst];cmd-a: the window took it;ekOne cut, now [];cmd-x: the window took it;ended: ekHost ekOne by return, text [];one [  ] two [ second ]"
_ofeq "windowKeysT K-4 a second box: Cmd-V pastes what was cut from the first, and Return writes it into the definition" "$(_ekl K-4)" "opened: ekHost ekTwo, one line (1 fit), text [second];ekTwo paste, now [secondfirstfirst];cmd-v: the window took it;ended: ekHost ekTwo by return, text [secondfirstfirst];one [  ] two [ secondfirstfirst ]"
_ofeq "windowKeysT THE CONTROL, the Layout not taking the key (the state before the stroke): keys the window took / keys nothing took / edit key lines" "$(grep -c 'the window took it' "$T/ekn.o") / $(grep -c 'nothing took it' "$T/ekn.o") / $(grep -c '^=== window edit key' "$T/ekn.o")" "0 / 11 / 0"
echo "-- Editing, stroke 2: the look -- an open box shows its text where kant draws it (windowLookT)."
#  ⚑ windowLookT -- editing stroke 2, part A (SEQ 823, 2026-12-02). Each page reads the window with an editable field's box OPEN and again with it SHUT
#  (the same field, selected, drawn by kant) and compares the two bitmaps pixel for pixel; displayInk says where the ink is inside the field in each.
#  THE TOLERANCE, named: at most 4 pixels of the 156000 may differ at all, and the ink's box (left, right, top, bottom) and count must be the same.
#  WHY 4 AND NOT 0: measured, seven of the eight pages differ by 0 pixels; justified text differs by 2 (kant's floor stretches a line with Core Text's
#  justifier, the text view with its own, and one glyph lands a fraction of a point apart). Anything that moves the text a whole point moves over a
#  thousand pixels (THE CONTROL below), so 4 cannot hide a shift. NOT COVERED: a shown window -- the cursor, and how a real display smooths the glyphs.
#  THE CONTROL IS RUN HERE (H7, the match taken out): the same file with WINDOW_EDIT_NOMATCH, the editor as stroke 1 left it.
_lkF=$(ip windowLookT)
GCSTRESS=1000 perl -e 'alarm 120; exec @ARGV' "$B" "$_lkF" > "$T/wlk.o" 2> "$T/wlk.e"; _lkx=$?
WINDOW_EDIT_NOMATCH=1 perl -e 'alarm 120; exec @ARGV' "$B" "$_lkF" > "$T/wlkn.o" 2> "$T/wlkn.e"
_lkb() { awk -v p="LK-PAGE $1 " '$0 == p {f=1; next} /^LK-PAGE /{f=0} f' "$2"; }
_lkd() { _lkb "$1" "$2" | grep '^=== displayDiff lkCmp' | tail -1 | sed 's/.*differing \([0-9]*\),.*/\1/'; }
_lki() { _lkb "$1" "$2" | grep "^=== displayInk $3 " | tail -1 | sed 's/.*: ink //; s/ *=== *$//'; }
_lkl() { _d=$(_lkd "$1" "$T/wlk.o"); printf '%s / %s' "$( [ -n "$_d" ] && [ "$_d" -le 4 ] && echo "within 4" || echo "differs by ${_d:-nothing read}")" "$( [ -n "$(_lki "$1" "$T/wlk.o" lkInkO)" ] && [ "$(_lki "$1" "$T/wlk.o" lkInkO)" = "$(_lki "$1" "$T/wlk.o" lkInkS)" ] && echo "ink $(_lki "$1" "$T/wlk.o" lkInkO) in both" || echo "ink open [$(_lki "$1" "$T/wlk.o" lkInkO)] shut [$(_lki "$1" "$T/wlk.o" lkInkS)]")"; }
_ofeq "windowLookT exit / sentinel / REFUS lines on either stream / editors opened (ten: nine pages and L-8's own edit)" "$_lkx $(grep -c '^WINDOWLOOK SENTINEL' "$T/wlk.e") $(cat "$T/wlk.o" "$T/wlk.e" | grep -c 'REFUS') $(grep -c '^=== window edit opened' "$T/wlk.o")" "0 1 0 10"
_ofeq "windowLookT L-1 A ONE-LINE BOX with a border, open against shut" "$(_lkl L-1)" "within 4 / ink 426, x 4..104 y 5..19 in both"
_ofeq "windowLookT L-2 A SEVERAL-LINE BOX with a fill: the words wrap where kant wraps them" "$(_lkl L-2)" "within 4 / ink 1593, x 4..284 y 35..64 in both"
_ofeq "windowLookT L-3 align=center valign=center, a border" "$(_lkl L-3)" "within 4 / ink 189, x 127..172 y 134..143 in both"
_ofeq "windowLookT L-4 a larger bold font in another colour" "$(_lkl L-4)" "within 4 / ink 422, x 4..53 y 166..184 in both"
_ofeq "windowLookT L-5 align=right, a bottom border of 3" "$(_lkl L-5)" "within 4 / ink 291, x 227..295 y 209..223 in both"
_ofeq "windowLookT L-6 align=justify, three lines" "$(_lkl L-6)" "within 4 / ink 2082, x 4..295 y 239..268 in both"
_ofeq "windowLookT L-7 valign=bottom, a left border of 2" "$(_lkl L-7)" "within 4 / ink 245, x 4..65 y 346..356 in both"
_ofeq "windowLookT L-8 a typed line break, written, then open against shut: two lines in both" "$(_lkl L-8)" "within 4 / ink 183, x 4..26 y 373..394 in both"
#  lineIndent (SEQ 827, 2026-12-02; Tony saw it in stroke 3's watched run): kant's typeset counts the spaces after a line end and the floor draws them, so an indented line reads the same open and shut. H7 (2026-12-02, committed file, no build): typeset's `tsSpan.indent = tyUse;` taken out -> L-9 differs and the ink's box starts further left when shut.
_ofeq "windowLookT L-9 INDENTED LINES, a definition: open against shut" "$(_lkl L-9)" "within 4 / ink 682, x 4..93 y 469..527 in both"
_ofeq "windowLookT THE CONTROL, the match taken out: pages of the nine that differ by more than 1000 pixels / pages whose ink sits in the same rows open and shut" "$(_n=0; for _k in 1 2 3 4 5 6 7 8 9; do _d=$(_lkd "L-$_k" "$T/wlkn.o"); [ -n "$_d" ] && [ "$_d" -gt 1000 ] && _n=$((_n+1)); done; echo $_n) / $(_n=0; for _k in 1 2 3 4 5 6 7 8 9; do [ "$(_lki "L-$_k" "$T/wlkn.o" lkInkO | sed 's/.* y //')" = "$(_lki "L-$_k" "$T/wlkn.o" lkInkS | sed 's/.* y //')" ] && _n=$((_n+1)); done; echo $_n)" "9 / 0"
echo "-- Editing, stroke 3: a nameless define comes back to its caller, and the newest refusal is kept where a form can read it (refusalsT)."
#  ⚑ refusalsT -- editing stroke 3 (SEQ 825, 2026-12-02; Tony's rulings of 2026-12-01: 15:59 ruling 3, 16:14 ruling 7; docs/formEditRecon.md 3f).
#  A, THE NO-NAME ABANDON (fixit defineNoNameAbandons, retired by mapping to rows A-1 to A-4; its text is in incant/attic). The define rule turns
#  defining on at its first word and off at its last; an entry with no name fails the rule between the two, and defining stayed ON in the caller, whose
#  next statement then did not parse: the file that ran the text was ABANDONED. A pushed field is now its own input for this too (popInputField puts
#  the caller's defining and indent back, as a drive does), and the open define is refused by name, by the pop and by the drive alike.
#  B, THE REFUSALS REGISTRY: rEFUSALs holds newest (the newest refusal's line) and count, two entries and no log; one writer, C++ refusalNote, called
#  at every door: refuse, the eleven lines that say REFUSED without it, ABANDONED, and kant's cerr lines (opCerr: a line beginning REFUSED or ABANDONED).
#  C, A FORM READS IT: utilities' runDefinition runs a field's text as one statement, reads count before and after, and writes "ran clean" or newest
#  into the field the form names, by name. The fixture's Run button is clicked in an unshown window; the box is typed into through the editor.
#  THE CONTROLS ARE RUN HERE (H7), each the same file under a switch: DEFINE_LEAK_STAYS (A's cure out), REFUSALS_NOT_NOTED (the writer out).
_rfF=$(ip refusalsT)
GCSTRESS=1000 perl -e 'alarm 120; exec @ARGV' "$B" "$_rfF" > "$T/rf.o" 2> "$T/rf.e"; _rfx=$?
DEFINE_LEAK_STAYS=1 perl -e 'alarm 120; exec @ARGV' "$B" "$_rfF" > "$T/rfa.o" 2> "$T/rfa.e"
REFUSALS_NOT_NOTED=1 perl -e 'alarm 120; exec @ARGV' "$B" "$_rfF" > "$T/rfn.o" 2> "$T/rfn.e"
REFUSALS_SAID=1 perl -e 'alarm 60; exec @ARGV' "$B" "$(ip refusalsAbandonT)" > "$T/rfb.o" 2> "$T/rfb.e"
_rfb() { awk -v p="RF-PAGE $1 " '$0 == p {f=1; next} /^RF-PAGE /{f=0} f' "$2"; }
_rfl() { _rfb "$1" "$T/rf.o" | grep '^RF-\|^=== runDefinition\|^=== window edit ended' | sed 's/^=== //; s/ *=== *$//; s/ *$//; s/ \[line [0-9]*\]//g; s/ entries 2 / /' | tr '\n' ';' | sed 's/;$//'; }
_ofeq "refusalsT exit / sentinel / REFUSED lines on stderr (A-2, A-3, A-4, B-2, B-3, C-2) / REFUSING lines (C-4's) / ABANDONED lines" "$_rfx $(grep -c '^REFUSALS SENTINEL' "$T/rf.e") $(grep -c '^REFUSED ' "$T/rf.e") $(grep -c 'REFUSING' "$T/rf.e") $(cat "$T/rf.o" "$T/rf.e" | grep -c '^ABANDONED')" "4 1 7 0 0"
_ofeq "refusalsT A-1 a good definition run from an action: defined, the registry untouched (two entries, count 0, newest none)" "$(_rfb A-1 "$T/rf.o" | grep '^RF-' | tr '\n' ';' | sed 's/ *;/;/g; s/;$//')" "RF-SAY before count 0 entries 2 newest [ none ];RF-SAY good count 0 entries 2 newest [ none ];RF-READ greeting [ Hello, Paige ]"
#  RE-PINNED SEQ 865 (a define that did not end): the refusal's wording now covers a ; left off as well as a name left off, and says nothing
#  in that define was defined; refusalsAbandonT B-4's file abandons inside a define, so its ABANDONED line says a define was open and where.
_ofeq "refusalsT A-2 THE NAMELESS DEFINE COMES BACK TO ITS CALLER: refused by name, and THE NEXT LINE OF THE FILE IS READ (the fixit's AFTER line)" "$(_rfb A-2 "$T/rf.e" | grep -c '^REFUSED rfNoName -- a define in it did not end') / $(_rfl A-2)" "1 / RF-AFTER the line after the nameless define is read;RF-SAY noname count 1 newest [ REFUSED rfNoName -- a define in it did not end -- it was still waiting for its closing ; when the text ended (a ; is left off, or an entry is not a definition: is its name left off?), so nothing in that define was defined ]"
_ofeq "refusalsT A-3 the same through two actions: the outer one goes on after the call; a good definition run after it is defined" "$(_rfl A-3)" "RF-OUTER back from the call that ran rfNoName;RF-SAY again count 2 newest [ REFUSED rfNoName -- a define in it did not end -- it was still waiting for its closing ; when the text ended (a ; is left off, or an entry is not a definition: is its name left off?), so nothing in that define was defined ];RF-READ greeting [ Hello, Paige ]"
_ofeq "refusalsT A-4 the same text driven by a rule call (StatemenT(text)): refused by name there too, where the drive said nothing before" "$(_rfb A-4 "$T/rf.e" | grep -c '^REFUSED rfNoName -- a define in it did not end') / $(_rfl A-4)" "1 / RF-AFTER the line after the driven nameless define is read;RF-SAY driven count 3 newest [ REFUSED rfNoName -- a define in it did not end -- it was still waiting for its closing ; when the text ended (a ; is left off, or an entry is not a definition: is its name left off?), so nothing in that define was defined ]"
_ofeq "refusalsT B-1 A CLEAN RUN MOVES NOTHING: an action that refuses nothing leaves count and newest as they were" "$(_rfl B-1)" "RF-SAY clean count 3 newest [ REFUSED rfNoName -- a define in it did not end -- it was still waiting for its closing ; when the text ended (a ; is left off, or an entry is not a definition: is its name left off?), so nothing in that define was defined ]"
_ofeq "refusalsT B-2 THE C++ DOOR (refuse): count 3 -> 4 and newest is the line as printed" "$(_rfl B-2)" "RF-SAY cxx count 4 newest [ REFUSED argument -- \`*argument\` -- argument is a binding and bare argument reads it; a star needs it bound to a holder ]"
_ofeq "refusalsT B-3 THE KANT DOOR (a kant cerr line beginning REFUSED): count 4 -> 5 and newest is that line" "$(_rfl B-3)" "RF-SAY kant count 5 newest [ REFUSED rfKant -- a kant line of its own ]"
_ofeq "refusalsAbandonT B-4 THE ABANDONED DOOR: a file whose statement fails to match is abandoned as before, and the registry is written (said by REFUSALS_SAID; no kant runs after it)" "$(grep -c '^RA NEVER PRINTED' "$T/rfb.o") / $(grep '^=== refusals:' "$T/rfb.o" | tail -1 | sed 's/^=== //; s/ *=== *$//')" "0 / refusals: count 1 newest [ABANDONED incant/pop/refusalsAbandonT -- A DEFINE WAS LEFT OPEN. Look in rfBadFile at the define that begins on line 1: it stopped before its first entry was done. A ; is left off (after a value, or the closing ; line of the define), or an entry there is not a definition (is its name left off?)]"
_ofeq "refusalsT C-1 A FORM RUNS ITS BOX: the Run button's action runs the box's text; nothing refused, the line reads ran clean, its height kept" "$(_rfl C-1)" "runDefinition rfHost rfBox : refusals 5 to 5 , shows [ ran clean ];RF-LINE C-1 [ ran clean ] height 40 ranClean 1"
_ofeq "refusalsT C-2 THE NAME LEFT OFF, typed into the box: the click on Run ends the edit and writes it, the run is refused, THE LINE SHOWS THE REFUSAL, and the window is still there" "$(_rfl C-2) / window $([ "$(_rfb C-3 "$T/rf.o" | grep -c '^=== window edit ended: rfHost rfBox')" = 1 ] && echo up || echo gone)" "window edit ended: rfHost rfBox by click, text [define = \"Hello\"; ;];runDefinition rfHost rfBox : refusals 5 to 6 , shows [ REFUSED rfBox -- a define in it did not end -- it was still waiting for its closing ; when the text ended (a ; is left off, or an entry is not a definition: is its name left off?), so nothing in that define was defined ];RF-LINE C-2 [ REFUSED rfBox -- a define in it did not end -- it was still waiting for its closing ; when the text ended (a ; is left off, or an entry is not a definition: is its name left off?), so nothing in that define was defined ] height 40 ranClean 0 / window up"
_ofeq "refusalsT C-3 FIXED AND RUN AGAIN: a good definition typed in; the line reads ran clean and the field it defined is there" "$(_rfl C-3)" "window edit ended: rfHost rfBox by click, text [define farewell = \"Bye\"; ;];runDefinition rfHost rfBox : refusals 6 to 6 , shows [ ran clean ];RF-LINE C-3 [ ran clean ] height 40 ranClean 1;RF-READ farewell [ Bye ]"
_ofeq "refusalsT C-4 ERRANT: a request naming a box the form does not have is refused by name, nothing run, the line untouched" "$(_rfb C-4 "$T/rf.e" | grep -c '^REFUSED rfAsk -- the form rfHost has no field named rfNoSuchBox') / $(_rfl C-4)" "1 / RF-LINE C-4 [ ran clean ] height 40 ranClean 0"
_ofeq "refusalsT CONTROL, A's cure out (DEFINE_LEAK_STAYS): the file is ABANDONED at the LINE after the nameless define (the rest of its own line still runs) / pages reached after A-2 / sentinel" "$(grep -c '^ABANDONED ' "$T/rfa.e") / $(grep '^RF-PAGE' "$T/rfa.o" | grep -vc 'A-1\|A-2') / $(grep -c '^REFUSALS SENTINEL' "$T/rfa.e")" "1 / 0 / 0"
_ofeq "refusalsT CONTROL, the writer out (REFUSALS_NOT_NOTED): the refusals are still printed (six) / the highest count any page read / pages whose line showed a refusal" "$(grep -c '^REFUSED ' "$T/rfn.e") / $(grep '^RF-SAY' "$T/rfn.o" | sed 's/.* count \([0-9]*\) .*/\1/' | sort -n | tail -1) / $(grep -c '^RF-LINE .*REFUSED' "$T/rfn.o")" "7 / 0 / 0"
#  THE = LEFT OFF, CAUGHT BY THE LESSON'S RUNNER (SEQ 870; Tony's ruling 2 of 2026-12-09). runDefinition reads a box that ran clean for an entry
#  spelled NAME "one quoted text" ; and, when the field of that name has no value and holds a member, says so in the show field and on stderr.
#  The define stands and nothing is refused. Kant at large is unchanged (page 8). The fixture's foot says which shapes are left alone.
_rqF=$(ip runnerEqT)
perl -e 'alarm 120; exec @ARGV' "$B" "$_rqF" > "$T/rq.o" 2> "$T/rq.e"; _rqx=$?
_rqb() { awk -v p="RQ-PAGE $1 " '$0 == p {f=1; next} /^RQ-PAGE /{f=0} f' "$2"; }
_rql() { _rqb "$1" "$T/rq.o" | grep '^RQ-' | sed 's/ *$//' | tr '\n' ';' | sed 's/;$//'; }
_ofeq "runnerEqT exit / sentinel / lines on stderr that say it has no value (pages 1, 6, 7) / REFUSED lines / ABANDONED lines" "$_rqx $(grep -c '^RUNNEREQT SENTINEL' "$T/rq.e") $(grep -c ' -- it has no value; its text became a member' "$T/rq.e") $(grep -c '^REFUSED' "$T/rq.e") $(cat "$T/rq.o" "$T/rq.e" | grep -c '^ABANDONED')" "0 1 3 0 0"
_ofeq "runnerEqT RQ-1 THE = LEFT OFF, run from a form's box: the line names the field first and asks; nothing refused (ranClean 1); THE DEFINE STANDS as kant made it (no value, one member)" "$(_rql 1) / stderr $(_rqb 1 "$T/rq.e" | grep -c '^greeting -- it has no value')" "RQ-LINE slip [ greeting -- it has no value; its text became a member. Did you mean greeting = \"Hello, Paige\";? ] ranClean 1 ranHint 1;RQ-SHAPE greeting value 0 members 1 / stderr 1"
_ofeq "runnerEqT RQ-2 THE GOOD SPELLING SAYS NOTHING: ran clean, and the field has its value" "$(_rql 2)" "RQ-LINE good [ ran clean ] ranClean 1 ranHint 0;RQ-SHAPE salute value 13 members 0"
_ofeq "runnerEqT RQ-3 A REAL LIST LEFT ALONE: two quoted members" "$(_rql 3)" "RQ-LINE two [ ran clean ] ranClean 1 ranHint 0;RQ-SHAPE pair value 0 members 2"
_ofeq "runnerEqT RQ-4 LEFT ALONE: a quoted member and an attribute" "$(_rql 4)" "RQ-LINE attr [ ran clean ] ranClean 1 ranHint 0;RQ-SHAPE tinted value 0 members 2"
_ofeq "runnerEqT RQ-5 LEFT ALONE: a rule that spells a literal" "$(_rql 5)" "RQ-LINE rule [ ran clean ] ranClean 1 ranHint 0"
_ofeq "runnerEqT RQ-6 THREE ENTRIES, THE SLIP SECOND, a ; inside a quoted value: the one slip is named, by its own name" "$(_rql 6)" "RQ-LINE many [ second -- it has no value; its text became a member. Did you mean second = \"two\";? ] ranClean 1 ranHint 1;RQ-SHAPE second value 0 members 1"
_ofeq "runnerEqT RQ-7 THE SLIP IN SINGLE QUOTES is caught too, and the line keeps the quote" "$(_rql 7)" "RQ-LINE single quotes [ single -- it has no value; its text became a member. Did you mean single = 'one';? ] ranClean 1 ranHint 1;RQ-SHAPE single value 0 members 1"
_ofeq "runnerEqT RQ-8 KANT AT LARGE UNCHANGED: the same slip at a file's top level says nothing (stderr lines on the page) and is defined the same way" "$(_rqb 8 "$T/rq.e" | grep -c .) / $(_rql 8)" "0 / RQ-SHAPE topLevel value 0 members 1"

echo "-- the popup belongs to its form: it closes with it, has no resize, and modal stops the form's clicks (windowOwnerT)."
#  ⚑ windowOwnerT -- popups stroke 4 (SEQ 770, 2026-11-24; Tony's rulings 3, 5, 7; docs/popupsRecon.md). utilities' popup hands the window owner:= the form it
#  was opened from (found by name in FORMs); guiHost.mm keeps the owner's view and modal in the window's record. A window that closes closes its popups first,
#  as Cancel; a popup's window has a title bar and close button and no resize (the word in its line is the window's style mask read back); a popup form
#  carrying modal=1 stops its owner's clicks while it is open -- nothing fires and the click line says so. Not modal by default. A shown popup of a shown window
#  is made its child window (above it, moving with it): AppKit's, not reached offscreen, stroke 6's to see.
#  Each row reads the window's lines on that page, the state line (owA's text in the definition, owC's hits, popups open) and which forms a window holds.
#  Controls (H7, 2026-11-24, one build each): the owner never recorded (ownerView nil) -> W-1 reads "has no owner window", W-2 and W-5 leave the popup open
#  with its target, W-3 fires owC and opens a second popup; then, owner recorded, the modal test and the resize mask both removed -> W-3 fires (hits 2) and
#  every popup line reads resizable.
_owF=$(ip windowOwnerT)
GCSTRESS=1000 perl -e 'alarm 120; exec @ARGV' "$B" "$_owF" > "$T/ow.o" 2> "$T/ow.e"; _owx=$?
_owb() { awk -v p="OW-PAGE $1 " '$0 == p {f=1; next} /^OW-PAGE /{f=0} f' "$2"; }
_owl() { printf '%s / holds%s' "$(_owb "$1" "$T/ow.o" | grep '^OW-STATE\|^=== popup window\|^=== window clos\|^=== windowClick [A-Za-z]*: under\|^=== owC fired\|^=== popupCancel\|^=== popupPick' | sed 's/^=== //; s/ *=== *$//; s/ *$//; s/^OW-STATE [^ ]* //; s/ kept .*//' | tr '\n' ';' | sed 's/;$//')" \
            "$(for f in Host Pop Modal; do [ "$(_owb "$1" "$T/ow.e" | grep -c "^REFUSED owRead$f .* (readWindow)$")" = 0 ] && printf ' %s' "$f"; done)"; }
_ofeq "windowOwnerT exit / sentinel / refusals: readWindow's fourteen (a form no window holds), no other" "$_owx $(grep -c '^WINDOWOWNER SENTINEL' "$T/ow.e") $(cat "$T/ow.o" "$T/ow.e" | grep -c 'REFUS')" "4 1 14"
_ofeq "windowOwnerT W-0 only the form is open" "$(_owl W-0)" "owA [ first ] hits 0 targets 0 / holds Host"
_ofeq "windowOwnerT W-1 A POPUP BELONGS TO THE FORM IT WAS OPENED FROM, no resize; NOT MODAL: the form's owC still fires under it" "$(_owl W-1)" "popup window: owPop belongs to owHost, no resize;owC fired, hits 1;owA [ first ] hits 1 targets 1 / holds Host Pop"
_ofeq "windowOwnerT W-2 THE FORM CLOSED WITH ITS POPUP OPEN: the popup closes with it, as Cancel -- red was picked and owA still reads first; no window, no target" "$(_owl W-2)" "popupPick owPop value red;window closing: owHost takes its popup owPop with it;window closed: owPop;window closed: owHost;owA [ first ] hits 1 targets 0 / holds"
_ofeq "windowOwnerT W-3 MODAL (modal=1 on the popup form): the form's clicks fire nothing and say so -- owC does not count, owA opens no second popup" "$(_owl W-3)" "popup window: owModal belongs to owHost, no resize;popup window: owModal is modal: owHost takes no clicks while it is open;windowClick owHost: under its modal popup owModal, nothing fired;windowClick owHost: under its modal popup owModal, nothing fired;owA [ first ] hits 1 targets 1 / holds Host Modal"
_ofeq "windowOwnerT W-4 the modal's own Cancel is not blocked: it closes, and the form's owC fires again" "$(_owl W-4)" "popupCancel owModal closed, nothing written;window closed: owModal;owC fired, hits 2;owA [ first ] hits 2 targets 0 / holds Host"
_ofeq "windowOwnerT W-5 the form closed under its modal popup: the modal closes with it" "$(_owl W-5)" "popup window: owModal belongs to owHost, no resize;popup window: owModal is modal: owHost takes no clicks while it is open;window closing: owHost takes its popup owModal with it;window closed: owModal;window closed: owHost;owA [ first ] hits 2 targets 0 / holds"

#  W-6, Tony's rider (2026-11-24): a popup whose owner form is not in FORMs still opens, unowned, and says so by name. The count is over the whole run, in
#  which five popups open from a form that IS in FORMs and say nothing. Control (H7, 2026-11-24, on the committed file, no build): the line removed -> 0.
_ofeq "windowOwnerT W-6 NO OWNER FORM (the form is registered outside FORMs): the popup still opens, tied to no window, and says so by name, once in the run; its form closed, it stays open with its target" "$(grep -c '^popup owPop: no owner form -- FORMs has no form named owFar' "$T/ow.e") of $(grep -c 'no owner form' "$T/ow.e") / $(_owl W-6)" "1 of 1 / popup window: owPop has no owner window, no resize;window closed: owFar;owA [ first ] hits 2 targets 1 / holds Pop"

echo "-- the return address: every poured row and cell knows its source, entry and member, or why it is read-only (pourAddressT)."
#  ⚑ pourAddressT -- popups stroke 4b, B1 (SEQ 773, 2026-11-24; Tony's rulings of 2026-11-24; docs/popupsRecon.md section 6). At every layout a poured row and
#  each cell that shows something get, on the copy, pourSource, pourEntry (names) and pourMember, or pourReadOnly and why. A written row's cells are read by
#  their text as written (pourCellTag); a derived row is told as it is built (pourRowBuild) and now carries each. utilities' pourAddress(field) answers
#  "source S, entry E, member M", "read-only: why" or "not poured". Nothing is written back (B2). Every click is a real mouse-up, offscreen, GCSTRESS=1000.
#  Controls (H7, 2026-11-24, on the committed file, no build), one each: the written rows' cell walk removed -> A-1 to A-6, A-8 and A-13 all answer the row's
#  "a row holds no value"; the name test removed -> A-1 computed; the lone-insert test removed -> A-2 computed (and A-8, the same cell kind); the attribute test removed -> A-3 the row's;
#  the qualified test removed -> A-4 computed; the brace test removed -> A-6 computed; the entry-kind test removed -> A-8 doIt writable; the derived
#  cells' tags removed -> A-9, A-10, A-12 the row's; the sample-text and look tests removed -> A-10 and A-12 writable; the nested test removed -> A-13 writable.
_paF=$(ip pourAddressT)
GCSTRESS=1000 perl -e 'alarm 120; exec @ARGV' "$B" "$_paF" > "$T/pa.o" 2> "$T/pa.e"; _pax=$?
_pab() { awk -v p="PA-PAGE $1 " '$0 == p {f=1; next} /^PA-PAGE /{f=0} f' "$T/pa.o"; }
_pal() { _pab "$1" | grep '^PA-AT' | sed 's/^PA-AT //; s/ *$//' | tr '\n' ';' | sed 's/;$//'; }
_ofeq "pourAddressT exit / sentinel / nothing refused / the action entry never fired" "$_pax $(grep -c '^POURADDRESS SENTINEL' "$T/pa.e") $(cat "$T/pa.o" "$T/pa.e" | grep -c 'REFUS') $(grep -c 'PA doIt FIRED' "$T/pa.o")" "0 1 0 0"
_ofeq "pourAddressT A-1 written row, {each.taG}: read-only, the name" "$(_pal A-1)" "paName of beta : read-only: the entry's name: a rename is not a write"
_ofeq "pourAddressT A-2 WRITTEN ROW, {each}: THE ADDRESS -- source, entry by name, member" "$(_pal A-2)" "paVal of beta : source PaThree, entry beta, member value"
_ofeq "pourAddressT A-3 no text, fill:=each: the same address" "$(_pal A-3)" "paSwatch of beta : source PaThree, entry beta, member value"
_ofeq "pourAddressT A-4 {PaWords.each}: the source is PaWords, for an entry it holds (alpha) and one it does not hold yet (beta)" "$(_pal A-4)" "paWord of alpha : source PaWords, entry alpha, member value;paWord of beta : source PaWords, entry beta, member value"
_ofeq "pourAddressT A-5 an insert and more text: read-only, computed" "$(_pal A-5)" "paMix of beta : read-only: computed: its text is more than one insert of the entry"
_ofeq "pourAddressT A-6 text with no insert: read-only, written in the form" "$(_pal A-6)" "paLit of beta : read-only: its text is written in the form, not poured"
_ofeq "pourAddressT A-7 the row itself: read-only, a row holds no value" "$(_pal A-7)" "paRow of beta : read-only: a row holds no value of its own; its cells do"
_ofeq "pourAddressT A-8 an entry that is an action: read-only (and not fired); its neighbour is writable" "$(_pal A-8)" "paAval of doIt : read-only: the entry is a rule or an action: it is never read;paAval of plain : source PaActs, entry plain, member value"
_ofeq "pourAddressT A-9 DERIVED ROW (colorList's kind): name read-only, the value in its registry, the description in dESCRIPTIONs; a description cell with no text IS reached by a click and answers for itself (re-pinned 2026-11-25, popups stroke 5: a poured cell carrying a write-back address is selectable when it shows nothing -- Tony, 2026-11-24; the poured field answered, not poured)" "$(_pal A-9)" "pourName of beta : read-only: the entry's name: a rename is not a write;pourShow of beta : source PaThree, entry beta, member value;pourWhat of beta : source dESCRIPTIONs, entry beta, member value;pourWhat of alpha : source dESCRIPTIONs, entry alpha, member value"
_ofeq "pourAddressT A-10 derived from fONTs: a font's sample text, read-only" "$(_pal A-10 | sed 's/^pourShow of [A-Za-z]* : //')" "read-only: computed: a font's sample text"
_ofeq "pourAddressT A-11 a field in no poured row: not poured" "$(_pal A-11)" "paOut of none : not poured"
_ofeq "pourAddressT A-12 derived from sTYLEs, every row clicked: some a style's sample, some the look's value, none writable (re-pinned twice 2026-11-25: stroke 5 made contrast and each clickable and they read writable, 2; Tony ruled them read-only -- virtual in Controls/styles, resolved when drawn, nothing stores them -- so their cells carry no write address, are not selected, and it reads 0 again)" "$( [ "$(_pab A-12 | grep -c "^PA-AT pourShow .*computed: a style's sample text")" -gt 0 ] && echo style) $( [ "$(_pab A-12 | grep -c "^PA-AT pourShow .*the value is the look's, not the entry's")" -gt 0 ] && echo look) writable $(_pab A-12 | grep -c '^PA-AT pourShow .*: source ')" "style look writable 0"
_ofeq "pourAddressT A-13 a pour inside a poured row: read-only" "$(_pal A-13)" "paNinVal of alpha : read-only: a pour inside a poured row;paNinVal of beta : read-only: a pour inside a poured row"

echo "-- the write through the return address: the source is written by name, the text alone, and the form redrawn (pourWriteT)."
#  ⚑ pourWriteT -- popups stroke 4b, B2 (SEQ 774, 2026-11-24; Tony's rulings of 2026-11-24; docs/popupsRecon.md section 6). utilities' pourWriteAt(request),
#  on:= a clicked cell and value=: it reads the cell's address (pourAddress) and calls pourWrite(request) -- source=, entry=, value= by name, make=1 when the
#  entry was not there at the layout, form= the form to lay out again in place. The entry's text alone is written (F-169). No popup; real mouse-ups, offscreen,
#  GCSTRESS=1000. Each row reads the write's own lines, any refusal, and the state line: the three entries IN THE SOURCE, pwTwo's attribute count, the two
#  descriptions (gone = no entry) and pourWrote.
#  Controls (H7, 2026-11-24, on the committed file, no build), one each: the write line removed -> W-1, W-5, W-8 keep the old values; the write made from
#  the string expression -> W-1 reads attrs 3; make ignored -> W-4 refused, pwOne's words stay gone; make forced -> W-6 makes pwThree again; the read-only
#  gate removed -> W-3 writes "renamed" into pwTwo's value; the redraw removed -> no "window redrawn" at W-1, W-4, W-5; the rule test removed -> W-7 writes
#  the action entry. W-2 has no control of its own: it is what one redraw per write leaves in a second form.
_pwF=$(ip pourWriteT)
GCSTRESS=1000 perl -e 'alarm 120; exec @ARGV' "$B" "$_pwF" > "$T/pw.o" 2> "$T/pw.e"; _pwx=$?
_pwb() { awk -v p="PW-PAGE $1 " '$0 == p {f=1; next} /^PW-PAGE /{f=0} f' "$2"; }
_pwl() { printf '%s / %s' "$(_pwb "$1" "$T/pw.o" | grep '^=== pourWrite\|^=== window redrawn\|^PW-SHOWS\|^PW-STATE' | sed 's/^=== //; s/ *=== *$//; s/ *$//; s/^PW-STATE [^ ]* //' | tr '\n' ';' | sed 's/;$//')" \
            "$(_pwb "$1" "$T/pw.e" | grep '^REFUSED \|READ-ONLY' | sed 's/ *$//' | tr '\n' ';' | sed 's/;$//')"; }
_ofeq "pourWriteT exit / sentinel / refusals: W-6's one, W-7's four and W-9's two (added 2026-11-25 with W-9; it read 5), no other / the action entry never fired" "$_pwx $(grep -c '^POURWRITE SENTINEL' "$T/pw.e") $(cat "$T/pw.o" "$T/pw.e" | grep -c 'REFUS') $(grep -c 'pwDoIt FIRED' "$T/pw.o")" "4 1 7 0"
_ofeq "pourWriteT W-0 as defined" "$(_pwl W-0)" "pwOne #000000 pwTwo #f7e8aa attrs 1 pwThree #ef2b2d / words pwOne [ gone ] pwTwo [ words for two ] wrote 0 / "
_ofeq "pourWriteT W-1 A CLICKED CELL WRITES ITS SOURCE, BY NAME: pwTwo reads the new value in PwThree, keeps its attribute (the text alone), and the form is laid out again in place" "$(_pwl W-1)" "pourWrite PwThree pwTwo value #123456;window redrawn in place: pwTpl;pwOne #000000 pwTwo #123456 attrs 1 pwThree #ef2b2d / words pwOne [ gone ] pwTwo [ words for two ] wrote 1 / "
_ofeq "pourWriteT W-2 A SECOND FORM pouring the same source shows the old value until it is laid out again: old at the first click, new at the second" "$(_pwl W-2)" "PW-SHOWS pourShow [ #f7e8aa ];PW-SHOWS pourShow [ #123456 ] / "
_ofeq "pourWriteT W-3 READ-ONLY (the name cell): it says so with the reason; nothing written" "$(_pwl W-3)" "pwOne #000000 pwTwo #123456 attrs 1 pwThree #ef2b2d / words pwOne [ gone ] pwTwo [ words for two ] wrote 0 / pourWriteAt: READ-ONLY pwName -- the entry's name: a rename is not a write ; nothing written"
_ofeq "pourWriteT W-4 A DESCRIPTION WITH NO ENTRY YET: the entry is made and the line says so" "$(_pwl W-4)" "pourWrite: made dESCRIPTIONs entry pwOne;pourWrite dESCRIPTIONs pwOne value new words for one;window redrawn in place: pwTpl;pwOne #000000 pwTwo #123456 attrs 1 pwThree #ef2b2d / words pwOne [ new words for one ] pwTwo [ words for two ] wrote 1 / "
_ofeq "pourWriteT W-5 a description that exists: written, nothing made" "$(_pwl W-5)" "pourWrite dESCRIPTIONs pwTwo value better words for two;window redrawn in place: pwTpl;pwOne #000000 pwTwo #123456 attrs 1 pwThree #ef2b2d / words pwOne [ new words for one ] pwTwo [ better words for two ] wrote 1 / "
_ofeq "pourWriteT W-6 THE ENTRY DELETED MEANWHILE: refused, loudly (re-pinned 2026-12-19, stroke 3a: the cell holds its record, so the refusal says the record is not there; it said no entry of that name); nothing written, and it is not made again" "$(_pwl W-6)" "pwOne #000000 pwTwo #123456 attrs 1 pwThree gone / words pwOne [ new words for one ] pwTwo [ better words for two ] wrote 0 / REFUSED pwThree -- a write to it in PwThree and that record is not there now (deleted since the form was laid out); nothing written (pourWrite)"
_ofeq "pourWriteT W-7 ERRANT: no poured row; no value; no such registry; an action entry -- each refused by name, once; nothing written" "$(_pwb W-7 "$T/pw.e" | grep -c '^REFUSED pwOut -- it is in no poured row') $(_pwb W-7 "$T/pw.e" | grep -c '^REFUSED pwNoValue -- its request needs source=') $(_pwb W-7 "$T/pw.e" | grep -c '^REFUSED pwOne -- a write to it in PwNowhere and there is no registry of that name') $(_pwb W-7 "$T/pw.e" | grep -c '^REFUSED pwDoIt -- a write to it in PwActs and the entry is a rule or an action') / $(_pwb W-7 "$T/pw.o" | grep '^PW-STATE' | sed 's/.* wrote/wrote/; s/ *$//')" "1 1 1 1 / wrote 0"
_ofeq "pourWriteT W-8 pourWrite by names alone, no form named: written, nothing redrawn" "$(_pwl W-8)" "pourWrite PwThree pwOne value #0000ff;pwOne #0000ff pwTwo #123456 attrs 1 pwThree gone / words pwOne [ new words for one ] pwTwo [ better words for two ] wrote 1 / "
_ofeq "pourWriteT W-9 VIRTUAL IN sTYLEs (Tony, 2026-11-25): contrast and pageFill hold nothing and are resolved when drawn -- a write by name is refused with that reason, once each; nothing written (H7 2026-11-25: the test removed, both are written and the count reads 0 0)" "$(_pwb W-9 "$T/pw.e" | grep -c '^REFUSED contrast -- a write to it in sTYLEs and it is virtual in sTYLEs: it is resolved when drawn, and nothing stores it') $(_pwb W-9 "$T/pw.e" | grep -c '^REFUSED pageFill -- a write to it in sTYLEs and it is virtual in sTYLEs') wrote $(_pwb W-9 "$T/pw.o" | grep '^PW-STATE' | sed 's/.* wrote //; s/ *$//')" "1 1 wrote 0"

echo "-- popup:=aForm as an attribute, and OK and Cancel through the pour return link (popupAttrT)."
#  ⚑ popupAttrT -- popups stroke 5 (SEQ 775, 2026-11-25; Tony's ruling 1 on docs/popupsRecon.md and his two of 2026-11-24). clickFire opens a held form
#  under the name popup as a popup AT THE CELL THAT WAS HIT; every action a click fires is handed that cell, not the level that fired; a poured cell carrying
#  a write-back address is selectable even when it shows nothing. popup() reads the hit cell's pour address when it opens and keeps it as names in its
#  target; popupOk writes through it (pourWrite), a read-only cell says so, a field in no poured row is written as stroke 3 writes it. A popup's laid-out
#  copy carries each, the member it was opened on, so its own text may say {each.taG} and {aRegistry.each}. GCSTRESS=1000, not shown.
#  Controls (H7, 2026-11-25, on the committed file, no build), one each: the popup arm removed from clickFire -> no popup opens at Q-1 to Q-7 and Q-9;
#  the pour-address arm removed from selectable -> Q-2 and Q-3 select nothing; the hit cell not handed (the level is) -> Q-1 to Q-5 open on pqRows, kind
#  none, and nothing reaches dESCRIPTIONs; the link removed from popupOk -> Q-2 and Q-4 write nothing to dESCRIPTIONs; each not put on the popup's copy ->
#  Q-1 and Q-2 read each none, and pqWords prints its insert as written (19 characters), refused by name. All five run 2026-11-25, each red as said.
_pqF=$(ip popupAttrT)
GCSTRESS=1000 perl -e 'alarm 180; exec @ARGV' "$B" "$_pqF" > "$T/pq.o" 2> "$T/pq.e"; _pqx=$?
_pqb() { awk -v p="PQ-PAGE $1 " '$0 == p {f=1; next} /^PQ-PAGE /{f=0} f' "$T/pq.o"; }
_pql() { _pqb "$1" | grep '^=== click\|^=== popup [a-zA-Z]* opened\|^PQ-TARGET\|^PQ-EACH\|^=== popupPick\|^=== popupOk\|^=== popupCancel\|^=== pourWrite\|^=== window redrawn\|^PQ-STATE' | sed 's/^=== //; s/ *=== *$//; s/ *$//; s/^PQ-STATE [^ ]* //' | tr '\n' ';' | sed 's/;$//'; }
_ofeq "popupAttrT exit / sentinel / REFUS lines (none) / read-only lines (Q-5's one)" "$_pqx $(grep -c '^POPUPATTR SENTINEL' "$T/pq.e") $(cat "$T/pq.o" "$T/pq.e" | grep -c 'REFUS') $(grep -c '^popupOk: READ-ONLY' "$T/pq.e")" "0 1 0 1"
_ofeq "popupAttrT Q-0 as defined: only pqTwo has words" "$(_pql Q-0)" "words pqOne [ gone ] pqThree [ gone ] pqTwo [ words for two ] pqText [ plain ] targets 0"
_ofeq "popupAttrT Q-1 popup:=aForm ON THE POURED FIELD: a click in pqTwo's description cell opens pqPop at that cell, its target the cell's address; the popup's each is pqTwo; Cancel" "$(_pql Q-1)" "click pqHost pourWhat selected;click pqHost pqRows opened popup pqPop;popup pqPop opened on pqHost pourWhat each pqTwo at 260 140;PQ-TARGET field pourWhat each pqTwo in PqThree kind write source dESCRIPTIONs entry pqTwo make no;click pqPop pqName selected;click pqPop pqName fired onClick pqTell;PQ-EACH the popup's each is pqTwo;click pqPop pqNo selected;click pqPop pqNo fired onClick pqDrop;popupCancel pqPop closed, nothing written;words pqOne [ gone ] pqThree [ gone ] pqTwo [ words for two ] pqText [ plain ] targets 0"
_ofeq "popupAttrT Q-1 THE POPUP SHOWS THAT MEMBER'S WORDS: pqWords draws all 13 characters of pqTwo's description; opened on pqOne (Q-2) it draws nothing and the page differs" "$(_pqb Q-1 | grep -c '^=== drawSpans pqWords .* drawn 13 of 13 ') $(_pqb Q-2 | grep -c '^=== drawSpans pqWords ') $(_pqb Q-2 | grep '^=== displayDiff pqSame' | sed 's/.*differing \([0-9]*\),.*/\1/; s/^0$/same/; s/^[0-9][0-9]*$/differs/')" "2 0 differs"
_ofeq "popupAttrT Q-2 THE EMPTY ADDRESSED CELL IS SELECTED (it has a job), the popup opens on it, make yes; a pick and OK MAKE THE ENTRY THROUGH THE LINK and say so; pqHost laid out again" "$(_pql Q-2)" "click pqHost pourWhat selected;click pqHost pqRows opened popup pqPop;popup pqPop opened on pqHost pourWhat each pqOne at 260 84;PQ-TARGET field pourWhat each pqOne in PqThree kind write source dESCRIPTIONs entry pqOne make yes;click pqPop pqName selected;click pqPop pqName fired onClick pqTell;PQ-EACH the popup's each is pqOne;click pqPop pqNew selected;click pqPop pqNew fired onClick pqPick;popupPick pqPop value fresh words;click pqPop pqYes selected;click pqPop pqYes fired onClick pqDone;pourWrite: made dESCRIPTIONs entry pqOne;pourWrite dESCRIPTIONs pqOne value fresh words;window redrawn in place: pqHost;words pqOne [ fresh words ] pqThree [ gone ] pqTwo [ words for two ] pqText [ plain ] targets 0"
_ofeq "popupAttrT Q-3 CANCEL THROUGH THE LINK: pqThree's empty cell, a pick, Cancel -- nothing written, no entry made" "$(_pql Q-3)" "click pqHost pourWhat selected;click pqHost pqRows opened popup pqPop;popup pqPop opened on pqHost pourWhat each pqThree at 260 112;PQ-TARGET field pourWhat each pqThree in PqThree kind write source dESCRIPTIONs entry pqThree make yes;click pqPop pqNew selected;click pqPop pqNew fired onClick pqPick;popupPick pqPop value fresh words;click pqPop pqNo selected;click pqPop pqNo fired onClick pqDrop;popupCancel pqPop closed, nothing written;words pqOne [ fresh words ] pqThree [ gone ] pqTwo [ words for two ] pqText [ plain ] targets 0"
_ofeq "popupAttrT Q-4 an entry that exists (pqTwo): written through the link, nothing made" "$(_pql Q-4)" "click pqHost pourWhat selected;click pqHost pqRows opened popup pqPop;popup pqPop opened on pqHost pourWhat each pqTwo at 260 140;click pqPop pqNew selected;click pqPop pqNew fired onClick pqPick;popupPick pqPop value fresh words;click pqPop pqYes selected;click pqPop pqYes fired onClick pqDone;pourWrite dESCRIPTIONs pqTwo value fresh words;window redrawn in place: pqHost;words pqOne [ fresh words ] pqThree [ gone ] pqTwo [ fresh words ] pqText [ plain ] targets 0"
_ofeq "popupAttrT Q-5 READ-ONLY: opened on the name cell, a pick, OK -- it says read-only with the reason (once), writes nothing, closes" "$(awk '/^PQ-PAGE Q-5/{f=1; next} /^PQ-PAGE /{f=0} f' "$T/pq.e" | grep -c "^popupOk: READ-ONLY pourName -- the entry's name: a rename is not a write") / $(_pql Q-5)" "1 / click pqHost pourName selected;click pqHost pqRows opened popup pqPop;popup pqPop opened on pqHost pourName each pqOne at 40 84;PQ-TARGET field pourName each pqOne in PqThree kind readOnly source PqThree entry pqOne make no;click pqPop pqNew selected;click pqPop pqNew fired onClick pqPick;popupPick pqPop value fresh words;click pqPop pqYes selected;click pqPop pqYes fired onClick pqDone;window redrawn in place: pqHost;words pqOne [ fresh words ] pqThree [ gone ] pqTwo [ fresh words ] pqText [ plain ] targets 0"
_ofeq "popupAttrT Q-6 A FIELD CARRYING ONLY popup:= IS SELECTABLE (Tony, 2026-11-25: opening a popup is a job; re-pinned, it read selected nothing): pqRoom under it is only room, so the selection climbs to pqBox; the popup opens on the cell that was hit, no address" "$(_pql Q-6)" "click pqPlain pqBox selected;click pqPlain pqBox opened popup pqPop;popup pqPop opened on pqPlain pqRoom each none at 460 80;PQ-TARGET field pqRoom each none in none kind none source none entry none make no;click pqPop pqNo selected;click pqPop pqNo fired onClick pqDrop;popupCancel pqPop closed, nothing written;words pqOne [ fresh words ] pqThree [ gone ] pqTwo [ fresh words ] pqText [ plain ] targets 0"
_ofeq "popupAttrT Q-7 a plain field carrying popup:= itself: a pick and OK write its text in the definition, as stroke 3 does (no link)" "$(_pql Q-7)" "click pqPlain pqText selected;click pqPlain pqText opened popup pqPop;popup pqPop opened on pqPlain pqText each none at 460 130;PQ-TARGET field pqText each none in none kind none source none entry none make no;click pqPop pqNew selected;click pqPop pqNew fired onClick pqPick;popupPick pqPop value fresh words;click pqPop pqYes selected;click pqPop pqYes fired onClick pqDone;popupOk pqPop wrote fresh words to pqPlain pqText;window redrawn in place: pqPlain;words pqOne [ fresh words ] pqThree [ gone ] pqTwo [ fresh words ] pqText [ fresh words ] targets 0"
_ofeq "popupAttrT Q-8 THE NEGATIVE CONTROL for Q-2 and Q-6: an empty field with no popup and no address still climbs -- nothing selected, nothing fired, no popup" "$(_pql Q-8)" "click pqPlain pqGap selected nothing: only room, on the way up through 3 fields;click pqPlain pqGap fired nothing, on the way up through 3 fields;PQ-TARGET none;words pqOne [ fresh words ] pqThree [ gone ] pqTwo [ fresh words ] pqText [ fresh words ] targets 0"
_ofeq "popupAttrT Q-9 THE CUSTOMER, colorList: a point in radialGreen's row opens colorWords showing its name (11 characters) and its words (28); OK closes it, nothing picked, nothing written" "$(_pqb Q-9 | grep -c '^=== drawSpans cwName .* drawn 11 of 11 ') $(_pqb Q-9 | grep -c '^=== drawSpans cwWords .* drawn 28 of 28 ') / $(_pql Q-9)" "2 2 / click colorList pourWhat selected;click colorList clRows opened popup colorWords;popup colorWords opened on colorList pourWhat each radialGreen at 269 356;click colorWords cwOk selected;click colorWords cwOk fired onClick cwDone;popupOk colorWords nothing picked, nothing written;window redrawn in place: colorList;words pqOne [ fresh words ] pqThree [ gone ] pqTwo [ fresh words ] pqText [ fresh words ] targets 0"

echo "-- the climb: only room is not selectable, a held form is crossed into its host, a close clears the selection (windowClimbT)."
#  ⚑ windowClimbT -- SEQ 764 (2026-11-23; Tony's rulings via Clay). utilities' selectable: a field is selectable when it has text, an image, an action or an
#  attribute holding one, a describe, a selectFill of its own, or a dESCRIPTIONs entry; else it is only room. clickField selects the first selectable field at or
#  above the one hit, and fires from the one hit; both climbs cross a held form's top into its host through heldIn, which a held form's setFrame writes on its
#  copy's top. A window's close goes to windowShut: keepFrame, then unselect. Run at GCSTRESS=1000; no window shown.
#  Controls (H7, 2026-11-23, on the committed file, no build), one each: clickUp never crossing -> C-2 reads 5 fields, C-3 "selected nothing" and nothing fired;
#  selectable answering 1 for every field -> C-1 selects space, the heading's outline goes, 4040 pixels differ; windowShut not calling unselect -> C-5's
#  reopened heading is still outlined.
_ccF=$(ip windowClimbT)
GCSTRESS=1000 perl -e 'alarm 120; exec @ARGV' "$B" "$_ccF" > "$T/cc.o" 2> "$T/cc.e"; _ccx=$?
_ccb() { awk -v p="CC-PAGE $1 " '$0 == p {f=1; next} /^CC-PAGE /{f=0} f' "$T/cc.o"; }
_ccl() { _ccb "$1" | grep '^=== click\|^=== describe\|^CC-SAY' | sed 's/^=== //; s/ *=== *$//; s/ *$//' | tr '\n' ';' | sed 's/;$//'; }
_ccp() { _ccb "$1" | grep '^=== pixelAt' | sed 's/.*= //; s/ ===//; s/r0 g120 b215 a255/BLUE/; s/r247 g232 b170 a255/wall/; s/r0 g158 b15 a255/green/' | xargs; }
_ofeq "windowClimbT exit / sentinel / nothing refused" "$_ccx $(grep -c '^WINDOWCLIMB SENTINEL' "$T/cc.e") $(cat "$T/cc.o" "$T/cc.e" | grep -c 'REFUS')" "0 1 0"
_ofeq "windowClimbT C-1 THE EMPTY FIELD LEFT OF OK: only room all the way up, nothing selected; the heading keeps its outline before and after; the window the same pixel for pixel" "$(_ccl C-1 | sed 's/^[^;]*;[^;]*;//') / $(_ccp C-1) / $(_ccb C-1 | grep '^=== displayDiff' | sed 's/.*differing \([0-9]*\),.*/\1/')" "click firstLight space selected nothing: only room, on the way up through 3 fields;click firstLight space fired nothing, on the way up through 3 fields / BLUE BLUE / 0"
_ofeq "windowClimbT C-2 A CLICK IN A HELD FORM BUBBLES ON INTO ITS HOST: describeHead in descriptions in firstLight, 7 fields on the way up (5 until SEQ 764)" "$(_ccl C-2)" "click descriptions describeHead selected;click descriptions describeHead fired nothing, on the way up through 7 fields;describe describeHelp shows the description of describeHead"
_ofeq "windowClimbT C-3 ROOM INSIDE A HELD FORM lands on the host's field that holds it: selected, its onClick fired and handed the room that was hit (re-pinned 2026-11-25, popups stroke 5: the action is handed the cell that was hit, not the level that fired -- Tony, 2026-11-24; it read ccIn), described in the host's help box" "$(_ccl C-3)" "click ccHeld ccIn selected;click ccHeld ccIn fired onClick ccSay;CC-SAY handed ccRoom;describe ccBox shows the description of ccIn"
#  C-3o (SEQ 765, 2026-11-23; Tony: a selected field that holds a form shows its outline OVER the held form). spPaint marks such a field outlineOver on the
#  copy and drawKids draws its border once more after its members (drawOver). Control (H7, on the committed file, no build): the drawOver line removed ->
#  ccIn's edge after the click reads the held form's white, as it did until SEQ 765.
_ofeq "windowClimbT C-3o THE OUTLINE IS OVER THE HELD FORM: ccIn's edge white before the click; after it ccTop's edge green (not selected), ccIn's edge BLUE, the held form's middle still white" "$(_ccp C-3 | sed 's/r255 g255 b255 a255/white/g')" "white green BLUE white"
_ofeq "windowClimbT C-4 ERRANT a form that is only room: a click on its field and on the form itself select nothing and fire nothing" "$(_ccl C-4)" "click ccBare ccGap selected nothing: only room, on the way up through 2 fields;click ccBare ccGap fired nothing, on the way up through 2 fields;click ccBare ccBare selected nothing: only room, on the way up through 1 fields;click ccBare ccBare fired nothing, on the way up through 1 fields"
_ofeq "windowClimbT C-5 A CLOSED WINDOW'S FORM LOSES ITS SELECTION: the heading outlined, then closed and reopened: the page's wall; the other window, laid out again, still describes its own" "$(_ccp C-5) / $(_ccb C-5 | grep -c '^=== window closed: firstLight') $(_ccb C-5 | grep '^=== describe' | sed 's/^=== //; s/ *=== *$//')" "BLUE wall green / 1 describe ccBox shows the description of ccIn"

echo "-- the look rides on the laid-out copy (lookCopyT)."
#  ⚑ lookCopyT -- popups stroke 0 (SEQ 762, 2026-11-23; F-158): setFrame leaves the look it resolved through on the copy's top (laidLook), a held form's
#  top too, and typeset resolves a run through the nearest one above the field it draws, not through the look of the last layout. Run at GCSTRESS=1000.
#  Control (H7, 2026-11-23, on the committed file, no build): typeset's tsLookFind call replaced by tsLkHit = 0 -> LC-1 reads green and 470 differing,
#  LC-2 470 twice, LC-3 the held run green. LC-4 to LC-6 do not move under it (the stamp is still written; they pin the stamp and the unchanged roads).
_lcF=$(ip lookCopyT)
GCSTRESS=1000 perl -e 'alarm 120; exec @ARGV' "$B" "$_lcF" > "$T/lc.o" 2> "$T/lc.e"; _lcx=$?
_lcb() { awk -v p="LC PAGE $1 " '$0 == p {f=1; next} /^LC PAGE /{f=0} f' "$T/lc.o"; }
_lcpx() { _lcb "$1" | grep '^=== pixelAt' | sed 's/.*= //; s/ ===//' | xargs; }
_lcdf() { _lcb "$1" | grep '^=== displayDiff' | sed 's/.*differing \([0-9]*\),.*/\1/' | xargs; }
_lcsp() { _lcb "$1" | grep '^SPAN' | awk '{print $2, $3}' | xargs; }
_lcst() { _lcb "$1" | grep '^LC-STAMP' | awk '{print $2, $3}' | xargs; }
_ofeq "lookCopyT exit / sentinel / no refusal" "$_lcx $(grep -c '^LOOKCOPYT SENTINEL' "$T/lc.e") $(grep -c 'REFUS' "$T/lc.e")" "0 1 0"
_ofeq "lookCopyT LC-0 two windows under two looks: the night window's run red, the day window's green" "$(_lcpx night) / $(_lcpx day)" "r239 g43 b45 a255 / r0 g158 b15 a255"
_ofeq "lookCopyT LC-1 THE NIGHT WINDOW READ AGAIN AFTER THE DAY WINDOW'S LAYOUT: its run still red, 0 of 30000 pixels differ (470 and green until SEQ 762)" "$(_lcpx 'night again') / $(_lcdf 'night again')" "r239 g43 b45 a255 / 0"
_ofeq "lookCopyT LC-2 a click in a third window, then a resize and a click there: the day window unchanged both times, its run still green" "$(_lcdf third) / $(_lcpx third)" "0 0 / r0 g158 b15 a255"
_ofeq "lookCopyT LC-3 A HELD FORM THAT FELL BACK to its own look: its run is its own blue; the host's run, drawn last in hostB, the host's green" "$(_lcsp hostA) / $(_lcsp hostB)" "held field run blue end field / host field run green end field"
_ofeq "lookCopyT LC-4 the copy's top says which look: by name from a list, none, a look field" "$(_lcst hostA) / $(_lcst plain) / $(_lcst nightPdf)" "lcHostA dark / lcPlain none / lcFormN lcNight"
_ofeq "lookCopyT LC-5 no look and a look field on the PDF road, as before: defaultLook's red; lcNight's red on every run word" "$(_lcsp plain) / $(_lcsp nightPdf)" "plain field run red end field / plain field run red run red run red run red end field"
_ofeq "lookCopyT LC-6 the definitions carry no laidLook" "$(_lcb definition | grep -c laidLook) $(_lcb definition | grep -c 'lcFormN x=0')" "0 1"

echo "-- looks by name (looksByNameT)."
#  ⚑ looksByNameT -- SEQ 723 R1-R4 (Tony, 2026-11-20): firstLight carries looks:=firstLightLooks (standard, dark); the first is the default; a
#  request asks by name, look="dark"; a name the list lacks is refused by name and nothing is laid out; the held descriptions form, with no list,
#  uses defaultLook silently; lbHeld, whose list lacks dark, uses its own default with a trace line (ruled 2026-11-20). (450,15) is the heading: the page fill. (200,580) is in the held
#  form, its explicit lightGreen: the control, the same on every page. H7 (run SEQ 723): with setLook's call to setLookByName removed, LB-1, LB-3, LB-4 and LB-5 go red (page white throughout, no refusal, no trace); LB-2 stays green, as it compares to LB-1. H7 (run at the buy fix): with setLookByName's lookFirst call removed, LB-8 goes red (lbHeld white, no trace).
_lbF=$(ip looksByNameT)
perl -e 'alarm 60; exec @ARGV' "$B" "$_lbF" > "$T/lb.o" 2> "$T/lb.e"; _lbx=$?
_lbb () { awk -v pg="$1" '/^LB PAGE/{b=$3; next} b==pg' "$T/lb.o"; }
_lbp () { _lbb "$1" | grep 'pixelAt pdfRead' | sed 's/.*= //; s/ ===.*//' | xargs | sed 's/ a255 / a255 \/ /'; }
_ofeq "looksByNameT exit / sentinel" "$_lbx $(grep -c '^LOOKSBYNAMET SENTINEL' "$T/lb.e")" "4 1"
_ofeq "looksByNameT LB-1 NO LOOK ASKED: the list's first member, standard, gives the page wall; the held form's lightGreen" "$(_lbp none)" "r247 g232 b170 a255 / r175 g211 b120 a255"
_ofeq "looksByNameT LB-2 look=\"standard\" reads as LB-1" "$(_lbp standard)" "$(_lbp none)"
_ofeq "looksByNameT LB-3 look=\"dark\": the page black; the held form's lightGreen unmoved" "$(_lbp dark)" "r0 g0 b0 a255 / r175 g211 b120 a255"
_ofeq "looksByNameT LB-4 A NAME NOT IN THE LIST is refused by name, once, and nothing is laid out or written" "$(grep -c '^REFUSED firstLight -- the request asks for the look print and its looks list holds no look by that name' "$T/lb.e") $(grep -c '^redrawForm: nothing laid out for rqPrint' "$T/lb.e") $(_lbb print | grep -c drawSpans)" "1 1 0"
_ofeq "looksByNameT LB-5 THE HELD FORM WITH NO LIST uses defaultLook silently (R1, ruled 2026-11-20): no trace line and no refusal naming descriptions" "$(grep -c 'descriptions is held under' "$T/lb.o") $(grep -c 'REFUSED descriptions' "$T/lb.e")" "0 0"
_ofeq "looksByNameT LB-7 A HELD FORM WHOSE LIST HAS THE NAME takes it, no trace: lbHost under standard, host page wall, lbHeld's own standard red" "$(_lbp hostStd) / $(_lbb hostStd | grep -c 'held under')" "r247 g232 b170 a255 / r239 g43 b45 a255 / 0"
_ofeq "looksByNameT LB-8 A HELD FORM WHOSE LIST LACKS THE NAME uses its own default with one trace line: lbHost under dark, host black, lbHeld red (standard)" "$(_lbp hostDark) / $(_lbb hostDark | grep -c '^setFrame: lbHeld is held under the look dark and its looks list has none by that name; it uses its own default, standard')" "r0 g0 b0 a255 / r239 g43 b45 a255 / 1"
_ofeq "looksByNameT LB-6 the list prints after four draws as defined" "$(_lbb after | grep -v '^\s*$' | xargs)" "firstLightLooks standard pageFill=wall; dark pageFill=black;"

echo "-- the kant environment, first piece (envT)."
#  ⚑ envT -- SEQ 724 R1-R4 (ruled 2026-11-20): environment (incant/setup) holds root, paths and forShow (searchNames, fileNames, stageNames);
#  show reads only from it, and a request's searchNames:= or fileNames:= replaces that member for one call; one list of loaded files; showPath
#  derives from environment.root. Run after Start() alone; every draw writes output.pdf, Tony's, set aside here and put back.
#  H7 (run SEQ 724): with the request's fileNames:= ignored in show, EN-1 goes red (unitTests loads too).
_enF=$(ip envT)
_enOut=IncantForms/PDF/output.pdf
rm -f "$T/en.keep"; [ -f "$_enOut" ] && mv "$_enOut" "$T/en.keep"
perl -e 'alarm 60; exec @ARGV' "$B" "$_enF" > "$T/en.o" 2> "$T/en.e"; _enx=$?
rm -f "$_enOut"; [ -f "$T/en.keep" ] && mv "$T/en.keep" "$_enOut"
_enb () { awk -v pg="$1" '/^EN PAGE/{b=$3; next} b==pg' "$T/en.o"; }
_ens () { _enb "$1" | grep -E '^=== show firstLight (deferred|to)' | sed 's/ *$//; s/=== show firstLight //; s/ ===$//; s/:.*//' | tr '\n' '|'; }
_ofeq "envT exit / sentinel" "$_enx $(grep -c '^ENVT SENTINEL' "$T/en.e")" "4 1"
#  RE-PINNED BY SENTENCE, THE FLIP (SEQ 889; Tony's ruling c of 2026-12-15 10:19): kgPassTwo ships on, so kantGrammar's foot loads kantPassTwo and the
#  loaded list holds it, once, in EN-1 and EN-6.
#  LOOSENED SEQ 726 (Tony, 2026-11-21): EN-1 and EN-6 check MEMBERSHIP, not load order -- each list is sorted before the compare.
#  The order is the order the files finish loading (only a file's foot writes loadedFiles), which is not the claim; each once is.
_ofeq "envT EN-1 fileNames:= IN PLACE OF environment's: firstLight from the stash, styles and utilities loaded once each though styles is named twice, unitTests not at all; drawn" "$(_ens files) / $(_enb loaded | awk '/^loaded/{print $2}' | sort | xargs)" "deferred|to IncantForms/PDF/output.pdf| / kantGrammar kantPassTwo styles utilities"
_ofeq "envT EN-2 showPath derives from environment.root: root . gives the relative path" "$(_enb path | grep '^showPath' | awk '{print $2}')" "IncantForms/PDF/output.pdf"
_ofeq "envT EN-3 searchNames:= FORMs Utilities: drawn; fileNames not named, so environment's stand and unitTests loads first (deferred)" "$(_ens short)" "deferred|to IncantForms/PDF/output.pdf|"
_ofeq "envT EN-4 searchNames:= naming noSuchRegistry: refused by name, once, and nothing drawn" "$(grep -c '^REFUSED show -- its search list names noSuchRegistry -- not a registry; nothing drawn' "$T/en.e") $(_enb noreg | grep -c '^=== show firstLight')" "1 0"
_ofeq "envT EN-5 a request naming only form:= keeps every default: drawn with nothing to load" "$(_ens plain)" "to IncantForms/PDF/output.pdf|"
_ofeq "envT EN-6 EACH FILE ONCE: after four shows the loaded list holds styles, unitTests and utilities, once each (sorted)" "$(_enb again | awk '/^loaded/{print $2}' | sort | xargs)" "kantGrammar kantPassTwo styles unitTests utilities"
_ofeq "envT EN-7 THE DERIVATION IS REAL: root elsewhere gives elsewhere/IncantForms/PDF/output.pdf; root . back gives the relative path" "$(_enb root | awk '/^showPath/{print $2}' | xargs)" "elsewhere/IncantForms/PDF/output.pdf IncantForms/PDF/output.pdf"

echo "-- the search list holds each registry once (searchOnceT, cheatShow)."
#  ⚑ searchOnceT -- SEQ 790 (Tony, 2026-11-27): the search list's order is its meaning, so show adds its registries as MEMBERS, and show and
#  the plain search command both SKIP a registry already on the list: no second entry, no move. The order changes only by search reset and
#  naming everything. Before, show's stage and search steps each appended (cOLOr fONTs sTYLEs twice during every show) and a repeated
#  search appended again. Every draw writes output.pdf, Tony's, set aside here and put back.
#  H7 (run SEQ 790, each half alone on the committed fix): without aCTionSearch's onList check SO-2, SO-3 and SO-5 go red (repeats);
#  with showAddRegs back to the plain +% SO-1 goes red (cOLOr fONTs sTYLEs twice). No row tells +/ from +% once the skip is there: putting the list back makes every entry a member either way.
_soF=$(ip searchOnceT)
_soOut=IncantForms/PDF/output.pdf
rm -f "$T/so.keep"; [ -f "$_soOut" ] && mv "$_soOut" "$T/so.keep"
perl -e 'alarm 60; exec @ARGV' "$B" "$_soF" > "$T/so.o" 2> "$T/so.e"; _sox=$?
_sop () { awk -v pg="$1" '/^SO PAGE/{b=$3; next} b==pg && /^ENTRY/{print $2":"$3}' "$T/so.e" | xargs; }
_ofeq "searchOnceT exit / sentinel" "$_sox $(grep -c '^SO SENTINEL' "$T/so.e")" "0 1"
_ofeq "searchOnceT SO-1 after show's stage and search steps: each registry once, first-added order, every entry a member (:0)" "$(_sop 1)" "Grokking:0 SoT:0 cOLOr:0 fONTs:0 sTYLEs:0 FORMs:0 Utilities:0"
_ofeq "searchOnceT SO-2 search cOLOr, already there: no second entry, no move" "$(_sop 2)" "Grokking:0 SoT:0 cOLOr:0 fONTs:0 sTYLEs:0 FORMs:0 Utilities:0"
_ofeq "searchOnceT SO-3 two already there and one new: only the new one is added, at the end (search still adds)" "$(_sop 3)" "Grokking:0 SoT:0 cOLOr:0 fONTs:0 sTYLEs:0 FORMs:0 Utilities:0 dESCRIPTIONs:0"
_ofeq "searchOnceT SO-4 search reset then four names: exactly those four, in that order" "$(_sop 4)" "Grokking:0 SoT:0 sTYLEs:0 cOLOr:0"
_ofeq "searchOnceT SO-5 after the reset, sTYLEs keeps its place and fONTs is added" "$(_sop 5)" "Grokking:0 SoT:0 sTYLEs:0 cOLOr:0 fONTs:0"
#  cheatShow (IncantForms/WorkingOn/cheatShow) puts CheaT ahead of Utilities before the first show, so its own copies answer first. No row
#  pinned its hits before SEQ 790; the count is the cheat copies reached, and 0 means the run measured utilities.
perl -e 'alarm 120; exec @ARGV' "$B" IncantForms/WorkingOn/cheatShow > "$T/cs.o" 2> "$T/cs.e"; _csx=$?
rm -f "$_soOut"; [ -f "$T/so.keep" ] && mv "$T/so.keep" "$_soOut"
_ofeq "cheatShow exit / sentinel" "$_csx $(cat "$T/cs.o" "$T/cs.e" | grep -c '^CHEAT SENTINEL')" "0 1"
_ofeq "cheatShow CHEAT hits: CheaT stays ahead of Utilities, its nine copies answer" "$(cat "$T/cs.o" "$T/cs.e" | awk '/^CHEAT hits/{print $3}')" "9"
_ofeq "cheatShow the search list under show: each registry once, CheaT ahead of Utilities" "$(cat "$T/cs.o" "$T/cs.e" | grep '^Search list:' | tail -1 | sed 's/ *$//')" "Search list: Grokking CheaT Utilities cOLOr fONTs sTYLEs dESCRIPTIONs"

#  missingFixtureFoot every fixture a row ran must have existed
for _mf in "$T"/.missingFixture.*; do
    [ -e "$_mf" ] || continue
    echo "  FAIL  fixture MISSING: ${_mf##*.missingFixture.} -- every row that ran it measured nothing"; fail=1
done
echo ""
#  RULE H2 TURNED ON THE HARNESS ITSELF. A green count is a tally of the checks
#  that RAN; a check that evaporates because a helper went missing is INVISIBLE
#  in it, since nobody knows what the number should have been.
echo "-- mergeStyles does not walk a field with no list (mergeNoListT, showQuietT)."
#  GO 6 (Tony, 2026-11-27): a for over a field with no list prints "nextGroup: ERROR <tag> does not contain a list"; mergeStyles and the
#  resolveLook it calls each looped over firstLight's space, so every show(firstLight) printed the line twice. mergeStyles now leaves at
#  once for a field with no list (incant/utilities, noListNoWalk). Fixit mergeStylesNoList retired by mapping: its two lines -> showQuietT's
#  empty stderr; its sentinel -> showQuietT's. H7 (noListNoWalk out): showQuietT stderr holds 2 nextGroup lines, mergeNoListT's 4.
perl -e 'alarm 60; exec @ARGV' "$B" "$(ip mergeNoListT)" > "$T/mn.o" 2> "$T/mn.e"; _mnx=$?
_ofeq "mergeNoListT exit / sentinel" "$_mnx $(grep -c '^MERGENOLIST SENTINEL' "$T/mn.o")" "0 1"
_ofeq "mergeNoListT a field with a list takes its held style; the bare member is left as it was; the member after it is still reached and takes its style; a bare field alone" "$(grep '^MN ' "$T/mn.o" | sed 's/ *$//' | tr '\n' '|')" "MN mnWith length 8 strokeColor red|MN mnBare length 0 strokeColor none|MN mnKid length 3 strokeColor red|MN mnAlone length 0 strokeColor none|"
_ofeq "mergeNoListT stderr: nextGroup lines / bytes" "$(grep -c 'nextGroup' "$T/mn.e" | tr -d ' ') $(wc -c < "$T/mn.e" | tr -d ' ')" "0 0"
_sqOut=IncantForms/PDF/output.pdf
rm -f "$T/sq.keep"; [ -f "$_sqOut" ] && mv "$_sqOut" "$T/sq.keep"
INCANT_NOVIEW=1 perl -e 'alarm 60; exec @ARGV' "$B" "$(ip showQuietT)" > "$T/sq.o" 2> "$T/sq.e"; _sqx=$?
rm -f "$_sqOut"; [ -f "$T/sq.keep" ] && mv "$T/sq.keep" "$_sqOut"
_ofeq "showQuietT exit / sentinel / the form was drawn" "$_sqx $(grep -c '^SHOWQUIET SENTINEL' "$T/sq.o") $(grep -c '^=== show firstLight to ' "$T/sq.o")" "0 1 1"
_ofeq "showQuietT show(firstLight) leaves stderr EMPTY (bytes; seal 531's ruling, its row)" "$(wc -c < "$T/sq.e" | tr -d ' ')" "0"
echo "-- full monty step 3, group 1: drawFill, drawBorder, drawImage on the new road (montyNewT)."
#  Tony's dispatch of 2026-11-27 (Topics/kant, THE FULL MONTY, step 3). The three bodies are marked newRoad in incant/utilities. montyNewT shows
#  firstLight as it is.
#  THE SCAFFOLDING SWEEP (Clay's GO 2, 2026-12-25; the road to one road, step 3): the old-road twins of groups 1 to 11 (56 fixtures, 102 rows) are
#  gone, and with them every row that ran a body on the old road or compared the two roads. What stays in each group: montyNewT's rows (each body
#  goes through the new-road reader, by count), the armed fixtures for what firstLight never reaches, and the rows that read utilities' text.
#  The comments below that speak of twins are the record of how each group was moved; the twins are in git before this commit.
#  INCANT_NEWROAD_CALLS arms measureNewRoadCall (measure.twk): one line a call of an action whose body was read on kantGrammar.
#  PER RUN: the three counts, and the PDF with /CreationDate, /ModDate and the trailer /ID blanked (output.pdf is Tony's: set aside, put back).
#  H7 (the mark taken off drawFill in utilities, committed file, measured): montyNewT's drawFill count reads 0 and its row fails by name; the PDF rows hold.
_mgOut=IncantForms/PDF/output.pdf
_mgRun () {                     # _mgRun <fixture>: sets _mgx, _mgCounts "fill border image", _mgPdf (md5 of the blanked PDF), _mgSent, _mgNoise
    rm -f "$T/mg.keep"; [ -f "$_mgOut" ] && mv "$_mgOut" "$T/mg.keep"
    INCANT_NEWROAD_CALLS=1 INCANT_NOVIEW=1 perl -e 'alarm 60; exec @ARGV' "$B" "$(ip "$1")" > "$T/mg.o" 2> "$T/mg.e"; _mgx=$?
    _mgCounts="$(grep -c '^NEWROADCALL drawFill$' "$T/mg.e" | tr -d ' ') $(grep -c '^NEWROADCALL drawBorder$' "$T/mg.e" | tr -d ' ') $(grep -c '^NEWROADCALL drawImage$' "$T/mg.e" | tr -d ' ')"
    _mgSent=$(grep -c '^MONTY SENTINEL' "$T/mg.o" | tr -d ' ')
    _mgNoise=$(grep -vc '^NEWROADCALL ' "$T/mg.e" | tr -d ' ')
    _mgPdf=none; [ -s "$_mgOut" ] && _mgPdf=$(perl -0777 -pe 's#/(CreationDate|ModDate)\s*\([^)]*\)#/$1 ()#g; s#/ID\s*\[[^\]]*\]#/ID []#g' "$_mgOut" | md5)
    rm -f "$_mgOut"; [ -f "$T/mg.keep" ] && mv "$T/mg.keep" "$_mgOut"
}
_mgRun montyNewT; _mgNewPdf=$_mgPdf
_ofeq "montyNewT exit / sentinel / stderr lines that are not the witness" "$_mgx $_mgSent $_mgNoise" "0 1 0"
for _mgB in "drawFill 1" "drawBorder 2" "drawImage 3"; do
    set -- $_mgB
    _mgN=$(echo "$_mgCounts" | awk -v c="$2" '{print $c}')
    if [ "$_mgN" = "0" ]; then echo "  FAIL  montyNewT $1 NEVER RAN ON THE NEW ROAD (0 calls through the new-road reader): this run measured the old road"; fail=1
    else _ofeq "montyNewT $1: calls through the new-road reader" "$_mgN" "16"; fi
done
_ofeq "montyNewT a PDF was written (anti-vacuity for the compares below)" "$([ "$_mgNewPdf" != none ] && echo 1 || echo 0)" "1"
#  _mgBody <file> <action>: the action's body as written, the mark aside (the rows below that read utilities' text use it)
_mgBody () { awk -v n="$2" '$0 ~ "^    "n" (newRoad )?code=\\{$" {p=1} p {print} p && /^        \};$/ {exit}' "$1" | sed 's/ newRoad code={/ code={/'; }
echo "-- full monty step 3, group 2: drawWalk, drawKids, tsBoxWarn on the new road (montyNewT)."
#  Tony's go of 2026-11-28 on Clay's dispatch of 2026-11-27 (SEQ 803). The three bodies are marked newRoad in incant/utilities, and the filtered
#  for loops of drawKids and tsBoxWarn are respelled for kantGrammar (for members x in y; / for attributes x in y;). The twins keep the old
#  road's spelling (the word after the semicolon): incant/grammar reads no other. Counts in show(firstLight): drawWalk 1, drawKids 8, tsBoxWarn 1.
#  H7 (the mark taken off drawWalk in utilities, committed file, measured; drawWalk because its text has no respelled loop, so the mark is the one variable): montyNewT's drawWalk row fails by name; the PDF rows hold.
_m2Run () {                     # _m2Run <fixture>: as _mgRun, and sets _m2Counts "walk kids box"
    _mgRun "$1"
    _m2Counts="$(grep -c '^NEWROADCALL drawWalk$' "$T/mg.e" | tr -d ' ') $(grep -c '^NEWROADCALL drawKids$' "$T/mg.e" | tr -d ' ') $(grep -c '^NEWROADCALL tsBoxWarn$' "$T/mg.e" | tr -d ' ')"
}
_m2Run montyNewT
_ofeq "montyNewT (group 2) exit / sentinel / stderr lines that are not the witness / the PDF is the one group 1's rows read" "$_mgx $_mgSent $_mgNoise $([ "$_mgPdf" = "$_mgNewPdf" ] && echo same || echo differs)" "0 1 0 same"
for _mgB in "drawWalk 1 1" "drawKids 2 8" "tsBoxWarn 3 1"; do
    set -- $_mgB
    _mgN=$(echo "$_m2Counts" | awk -v c="$2" '{print $c}')
    if [ "$_mgN" = "0" ]; then echo "  FAIL  montyNewT $1 NEVER RAN ON THE NEW ROAD (0 calls through the new-road reader): this run measured the old road"; fail=1
    else _ofeq "montyNewT $1: calls through the new-road reader" "$_mgN" "$3"; fi
done
#  the copies are still utilities' text, the mark and the loop's spelling aside (the old road's filter word goes back before the cursor to compare)
#  tsBoxWarn draws nothing, so the PDF cannot see it: its own evidence is runLookT's warning (RL-6 above), read again here with the witness armed
INCANT_NEWROAD_CALLS=1 perl -e 'alarm 60; exec @ARGV' "$B" "$_rlF" > "$T/m2rl.o" 2> "$T/m2rl.e"; _m2x=$?
_m2Box=$(grep -c '^NEWROADCALL tsBoxWarn$' "$T/m2rl.e" | tr -d ' ')
if [ "$_m2Box" = "0" ]; then echo "  FAIL  runLookT tsBoxWarn NEVER RAN ON THE NEW ROAD (0 calls through the new-road reader): RL-6 measured the old road"; fail=1
else _ofeq "runLookT tsBoxWarn on the new road still warns by name: exit / fill warnings / rounded warnings / all box warnings (RL-6's numbers)" "$_m2x $(grep -c '^drawSpans: WARNING rnBoxText -- its text names the style rnBoxy which holds the box attribute fill ' "$T/m2rl.e") $(grep -c '^drawSpans: WARNING rnBoxText -- its text names the style rnBoxy which holds the box attribute rounded ' "$T/m2rl.e") $(grep -c 'holds the box attribute' "$T/m2rl.e")" "4 1 1 2"; fi
echo "-- full monty step 3, group 3: drawText, typeset on the new road (montyNewT; typesetT and passageT for the paths firstLight never reaches)."
#  GO 3 (Clay, approved by Tony 2026-11-28; SEQ 806), after the += cure (seal 560). The two bodies are marked newRoad in incant/utilities; neither
#  has a loop to respell. Counts in show(firstLight): drawText 16, typeset 5.
#  WHAT firstLight NEVER REACHES: it has no insert, so typeset's insert path ({name}, {registry.name}, a passage, its warnings, and the climb
#  closed by tyHops += 1) is not in those five calls; in drawText, a describe attribute and a field that holds a group. They are read on the new
#  road by the fleet's own rows above (typesetT, passageT, the text rows), which pass with the marks on; the rows here prove those two files went
#  through the new-road reader, and that arming the witness changes nothing they print.
#  H7 (typeset's mark taken off in utilities, committed file, measured): montyNewT's typeset row fails by name; the PDF rows hold.
#  Re-aimed by name (pour lines stroke 3a, 2026-12-28): that pre-pass is typesetRuns now (Tony's ruling 1 of 2026-12-27 15:58), so the
#  witness lines counted here are NEWROADCALL typesetRuns. The counts are the same 5; typeset is the manuscript's action and is not asked here.
_m3Run () {                     # _m3Run <fixture>: as _mgRun, and sets _m3Counts "text typeset"
    _mgRun "$1"
    _m3Counts="$(grep -c '^NEWROADCALL drawText$' "$T/mg.e" | tr -d ' ') $(grep -c '^NEWROADCALL typesetRuns$' "$T/mg.e" | tr -d ' ')"
}
_m3Run montyNewT
_ofeq "montyNewT (group 3) exit / sentinel / stderr lines that are not the witness / the PDF is the one group 1's rows read" "$_mgx $_mgSent $_mgNoise $([ "$_mgPdf" = "$_mgNewPdf" ] && echo same || echo differs)" "0 1 0 same"
for _mgB in "drawText 1 16" "typesetRuns 2 5"; do
    set -- $_mgB
    _mgN=$(echo "$_m3Counts" | awk -v c="$2" '{print $c}')
    if [ "$_mgN" = "0" ]; then echo "  FAIL  montyNewT $1 NEVER RAN ON THE NEW ROAD (0 calls through the new-road reader): this run measured the old road"; fail=1
    else _ofeq "montyNewT $1: calls through the new-road reader" "$_mgN" "$3"; fi
done
#  the paths firstLight never reaches: typesetT (inserts, warnings) and passageT (an insert read as text), run again with the witness armed
for _mgB in "typesetT ty 120" "passageT pg 60"; do
    set -- $_mgB
    INCANT_NEWROAD_CALLS=1 perl -e 'alarm '"$3"'; exec @ARGV' "$B" "$(ip "$1")" > "$T/m3.o" 2> "$T/m3.e"; _m3x=$?
    _m3T=$(grep -c '^NEWROADCALL typesetRuns$' "$T/m3.e" | tr -d ' '); _m3D=$(grep -c '^NEWROADCALL drawText$' "$T/m3.e" | tr -d ' ')
    if [ "$_m3T" = "0" ] || [ "$_m3D" = "0" ]; then echo "  FAIL  $1 typeset or drawText NEVER RAN ON THE NEW ROAD (typeset $_m3T, drawText $_m3D): its rows above measured the old road"; fail=1
    else _ofeq "$1 with the witness armed: exit / its stdout and its stderr (the witness lines aside) are what its own rows above read" "$_m3x $(cmp -s "$T/m3.o" "$T/$2.o" && echo same || echo differs) $(grep -v '^NEWROADCALL ' "$T/m3.e" | cmp -s - "$T/$2.e" && echo same || echo differs)" "$(_xw "$1" $_krx) same same"; fi
done
_ofeq "typesetT reaches typeset's insert path on the new road: inserts in its texts / warnings by name it draws out (anti-vacuity: both more than 0)" "$([ "$(grep -c '{[A-Za-z][A-Za-z.]*}' "$(ip typesetT)")" -gt 0 ] && echo inserts || echo none) $([ "$(grep -c 'WARNING' "$T/ty.e")" -gt 0 ] && echo warnings || echo none)" "inserts warnings"
echo "-- full monty step 3, group 4: resolveLook, mergeStyles, setLook on the new road (montyNewT; seven fixtures for the paths firstLight never reaches)."
#  GO 1 (Clay, agreed by Tony 2026-11-28; SEQ 809), resumed after the subscript cure (seal 562; SEQ 807 stopped on resolveLook's if *lkLook[*msName];).
#  The three bodies are marked newRoad in incant/utilities; resolveLook's one filtered loop and mergeStyles' two are respelled for kantGrammar. The
#  twins keep the old road's spelling. Counts in show(firstLight): resolveLook 16, mergeStyles 16, setLook 2.
#  WHAT firstLight NEVER REACHES. setLook: a request's own look:= with no looks list (lkLook := **slLook), and a looks list that lacks the name.
#  resolveLook: each, contrast and pour (it pours nothing); a placeholder no look holds (the refusal); a placeholder found only in defaultLook.
#  mergeStyles: a style:= to merge, a style that is not held (the refusal), the pour depth, a field with no list. They are read on the new road by
#  the fleet's own rows above (pourT, styleScopeT, styleMergeT, lookT, runLookT, looksByNameT, mergeNoListT), which pass with the marks on; the rows
#  here prove those seven files went through the new-road reader and that arming the witness changes nothing they print.
#  H7 (setLook's mark taken off in utilities, committed file, measured; setLook because its text has no respelled loop, so the mark is the one
#  variable): montyNewT's setLook row and the five witness rows that want setLook fail by name; the PDF rows hold.
_m4Run () {                     # _m4Run <fixture>: as _mgRun, and sets _m4Counts "resolve merge look"
    _mgRun "$1"
    _m4Counts="$(grep -c '^NEWROADCALL resolveLook$' "$T/mg.e" | tr -d ' ') $(grep -c '^NEWROADCALL mergeStyles$' "$T/mg.e" | tr -d ' ') $(grep -c '^NEWROADCALL setLook$' "$T/mg.e" | tr -d ' ')"
}
_m4Run montyNewT
_ofeq "montyNewT (group 4) exit / sentinel / stderr lines that are not the witness / the PDF is the one group 1's rows read" "$_mgx $_mgSent $_mgNoise $([ "$_mgPdf" = "$_mgNewPdf" ] && echo same || echo differs)" "0 1 0 same"
for _mgB in "resolveLook 1 16" "mergeStyles 2 16" "setLook 3 2"; do
    set -- $_mgB
    _mgN=$(echo "$_m4Counts" | awk -v c="$2" '{print $c}')
    if [ "$_mgN" = "0" ]; then echo "  FAIL  montyNewT $1 NEVER RAN ON THE NEW ROAD (0 calls through the new-road reader): this run measured the old road"; fail=1
    else _ofeq "montyNewT $1: calls through the new-road reader" "$_mgN" "$3"; fi
done
#  the paths firstLight never reaches: the seven fixtures run again with the witness armed. <fixture> <its capture above> <alarm> <wants setLook: 1 or 0>
for _mgB in "pourT pt 60 1" "styleScopeT ss 20 0" "styleMergeT sm 60 1" "lookT lk 60 1" "runLookT rl 60 1" "looksByNameT lb 60 1" "mergeNoListT mn 60 0"; do
    set -- $_mgB
    INCANT_NEWROAD_CALLS=1 perl -e 'alarm '"$3"'; exec @ARGV' "$B" "$(ip "$1")" > "$T/m4.o" 2> "$T/m4.e"; _m4x=$?
    _m4M=$(grep -c '^NEWROADCALL mergeStyles$' "$T/m4.e" | tr -d ' '); _m4R=$(grep -c '^NEWROADCALL resolveLook$' "$T/m4.e" | tr -d ' '); _m4L=$(grep -c '^NEWROADCALL setLook$' "$T/m4.e" | tr -d ' ')
    if [ "$_m4M" = "0" ] || [ "$_m4R" = "0" ] || { [ "$4" = "1" ] && [ "$_m4L" = "0" ]; }; then echo "  FAIL  $1 mergeStyles, resolveLook or setLook NEVER RAN ON THE NEW ROAD (mergeStyles $_m4M, resolveLook $_m4R, setLook $_m4L): its rows above measured the old road"; fail=1
    else _ofeq "$1 with the witness armed: exit / its stdout and its stderr (the witness lines aside) are what its own rows above read" "$_m4x $(cmp -s "$T/m4.o" "$T/$2.o" && echo same || echo differs) $(grep -v '^NEWROADCALL ' "$T/m4.e" | cmp -s - "$T/$2.e" && echo same || echo differs)" "$(_xw "$1" pourT $_krx) same same"; fi
done
_ofeq "the seven reach what firstLight does not (anti-vacuity, each more than 0): pourT each outside a poured field / lookT a placeholder no look holds / styleScopeT a style not held / looksByNameT a held form under a look its list lacks, a look the list lacks" "$([ "$(grep -c 'names each outside a poured field' "$T/pt.e")" -gt 0 ] && echo each || echo none) $([ "$(grep -c 'and no look holds it' "$T/lk.e")" -gt 0 ] && echo noLook || echo none) $([ "$(grep -c 'its style is not held' "$T/ss.e")" -gt 0 ] && echo notHeld || echo none) $([ "$(grep -c 'is held under the look' "$T/lb.o")" -gt 0 ] && echo heldUnder || echo none) $([ "$(grep -c 'its looks list holds no look' "$T/lb.e")" -gt 0 ] && echo lacks || echo none)" "each noLook notHeld heldUnder lacks"
echo "-- full monty step 3, group 5: setFrame, placeForm, redrawForm on the new road (montyNewT; four fixtures for the paths firstLight never reaches)."
#  GO 3 (Clay, agreed by Tony 2026-11-29; SEQ 810, assigned by Clod). The three bodies are marked newRoad in incant/utilities. None has a filtered
#  for loop, so nothing is respelled and the twins differ from utilities' text by the mark alone. Counts in show(firstLight): setFrame 2 (the form,
#  and the form its inside field holds), placeForm 1, redrawForm 1.
#  BEFORE MARKING (measured, isGrouP read before and after a show): none of the three calls through a declared holder (their callees setFrame,
#  frameWhole, copyDeep, copyOf, framePart, setLook, pourPlan, fitHeight, mergeStyles, cardsPick, selectionPick, describePick, popupEachOn,
#  frameMembers, drawWalk all read 0; new, openPDF and closePDF are commands). setFrame reads a subscript on two declared fields, sfChain and
#  formFrames; both are lists, not holders (0 before and after). lkLook is a declared holder after a show, and is only read and written with a
#  star here, never subscripted or called.
#  WHAT firstLight NEVER REACHES. setFrame: the two request refusals (no form; a frame lacking a part), the form that holds itself, a formFrames
#  entry for the top field, the early return after a refused look. placeForm: a field written form:=aForm directly (firstLight's inside names a
#  field that holds the form), and a held layout that comes back empty. redrawForm: nothing laid out, no PDF written. They are read on the new
#  road through reframeT and frameStoreT (pop.sh's fixtures, run here unarmed and armed), formNestT and looksByNameT (their own rows above).
#  H7 (redrawForm's mark taken off in utilities, committed file, measured): montyNewT's redrawForm row and the witness rows that want redrawForm
#  fail by name; the PDF rows hold.
_m5Run () {                     # _m5Run <fixture>: as _mgRun, and sets _m5Counts "frame place redraw"
    _mgRun "$1"
    _m5Counts="$(grep -c '^NEWROADCALL setFrame$' "$T/mg.e" | tr -d ' ') $(grep -c '^NEWROADCALL placeForm$' "$T/mg.e" | tr -d ' ') $(grep -c '^NEWROADCALL redrawForm$' "$T/mg.e" | tr -d ' ')"
}
_m5Run montyNewT
_ofeq "montyNewT (group 5) exit / sentinel / stderr lines that are not the witness / the PDF is the one group 1's rows read" "$_mgx $_mgSent $_mgNoise $([ "$_mgPdf" = "$_mgNewPdf" ] && echo same || echo differs)" "0 1 0 same"
for _mgB in "setFrame 1 2" "placeForm 2 1" "redrawForm 3 1"; do
    set -- $_mgB
    _mgN=$(echo "$_m5Counts" | awk -v c="$2" '{print $c}')
    if [ "$_mgN" = "0" ]; then echo "  FAIL  montyNewT $1 NEVER RAN ON THE NEW ROAD (0 calls through the new-road reader): this run measured the old road"; fail=1
    else _ofeq "montyNewT $1: calls through the new-road reader" "$_mgN" "$3"; fi
done
_ofeq "group 5's three bodies hold no filtered for loop in either spelling, so nothing was respelled (loops counted in utilities' three)" "$(for _mgB in setFrame placeForm redrawForm; do _mgBody incant/utilities $_mgB; done | grep -c '^ *for ' | tr -d ' ')" "0"
#  the paths firstLight never reaches. <fixture> <alarm> <capture above, or - to run it unarmed here> <wants placeForm and redrawForm: 1 or 0>
for _mgB in "formNestT 60 nf 1" "looksByNameT 60 lb 1" "reframeT 30 - 0" "frameStoreT 60 - 1"; do
    set -- $_mgB
    _m5base="$3"
    if [ "$3" = "-" ]; then
        INCANT_NOVIEW=1 perl -e 'alarm '"$2"'; exec @ARGV' "$B" "$(ip "$1")" > "$T/m5b.o" 2> "$T/m5b.e"; _m5base=m5b
        INCANT_NEWROAD_CALLS=1 INCANT_NOVIEW=1 perl -e 'alarm '"$2"'; exec @ARGV' "$B" "$(ip "$1")" > "$T/m5.o" 2> "$T/m5.e"; _m5x=$?
    else
        INCANT_NEWROAD_CALLS=1 perl -e 'alarm '"$2"'; exec @ARGV' "$B" "$(ip "$1")" > "$T/m5.o" 2> "$T/m5.e"; _m5x=$?
    fi
    cp "$T/m5.o" "$T/m5.$1.o"; cp "$T/m5.e" "$T/m5.$1.e"
    _m5F=$(grep -c '^NEWROADCALL setFrame$' "$T/m5.e" | tr -d ' '); _m5P=$(grep -c '^NEWROADCALL placeForm$' "$T/m5.e" | tr -d ' '); _m5R=$(grep -c '^NEWROADCALL redrawForm$' "$T/m5.e" | tr -d ' ')
    if [ "$_m5F" = "0" ] || { [ "$4" = "1" ] && { [ "$_m5P" = "0" ] || [ "$_m5R" = "0" ]; }; }; then echo "  FAIL  $1 setFrame, placeForm or redrawForm NEVER RAN ON THE NEW ROAD (setFrame $_m5F, placeForm $_m5P, redrawForm $_m5R): its rows measured the old road"; fail=1
    else _ofeq "$1 with the witness armed: exit / its stdout and its stderr (the witness lines aside) are what it reads unarmed" "$_m5x $(cmp -s "$T/m5.o" "$T/$_m5base.o" && echo same || echo differs) $(grep -v '^NEWROADCALL ' "$T/m5.e" | cmp -s - "$T/$_m5base.e" && echo same || echo differs)" "$(_xw "$1" $_krx) same same"; fi
done
_ofeq "the four reach what firstLight does not (anti-vacuity, each more than 0): reframeT a request with no form, a frame lacking a part / formNestT a form that holds itself, a field written form:=aForm directly / frameStoreT the top field laid out from its formFrames entry / looksByNameT a refused look, nothing laid out by redrawForm" "$([ "$(grep -c 'its request holds no form' "$T/m5.reframeT.e")" -gt 0 ] && echo noForm || echo none) $([ "$(grep -c 'its frame needs x, y, width and height' "$T/m5.reframeT.e")" -gt 0 ] && echo lacks || echo none) $([ "$(grep -c 'holds itself, directly or through another form' "$T/m5.formNestT.e")" -gt 0 ] && echo itself || echo none) $([ "$(grep -c ' form:=descriptions;$' "$(ip formNestT)")" -gt 0 ] && echo direct || echo none) $([ "$(grep -c '^firstLight x=300 y=450 w=1200 h=800' "$T/m5.frameStoreT.o")" -gt 0 ] && echo store || echo none) $([ "$(grep -c 'its looks list holds no look' "$T/m5.looksByNameT.e")" -gt 0 ] && echo refusedLook || echo none) $([ "$(grep -c '^redrawForm: nothing laid out for' "$T/m5.looksByNameT.e")" -gt 0 ] && echo nothingLaid || echo none)" "noForm lacks itself direct store refusedLook nothingLaid"
echo "-- full monty step 3, group 6: frameMembers, frameWhole, fillDownAcross on the new road (montyNewT; starTwoT; eight fixtures for the paths firstLight never reaches)."
#  GO 1 (Clay, agreed by Tony 2026-11-29; SEQ 812, assigned by Clod), resumed after the stop on fillDownAcross line 133: a bare taG there read 1
#  on the new road and the field's name on the old; Tony ruled the respell, argument.taG (the bare read itself is not cured: fixit
#  newRoadBareTagInFor). The three bodies are marked newRoad in incant/utilities; frameMembers' three filtered loops and fillDownAcross' two are
#  respelled for kantGrammar (for members x in y;); frameMembers' two unfiltered loops (for grup in upOut; / in sideOut;) are as they were. The
#  twins keep the old road's spelling. Counts in show(firstLight): frameMembers 7, frameWhole 1, fillDownAcross 3.
#  BEFORE MARKING (read from the text): none of the three calls through a declared holder (callees fillDownAcross, placeForm, frameMembers,
#  pourOpen, pourStamp, copyDeep, copyOf are actions); the subscripts are on argument, on the loop's own cursor, and *fmSelf["form"] on a local of
#  the body. psField and psReg are declared and are written or starred, never subscripted or called.
#  WHAT firstLight NEVER REACHES, and the fixture that reads it on the new road (each is pinned by its own rows, in pop.sh or above; here each is
#  shown to have gone through the new-road reader, armed and unarmed alike). frameMembers: a field naming both down and across (reframeT), pour on
#  a field that is not down="*" (pourT), a hidden member, a member wholly outside, an overlaying parent (noRoomT), margin and gap (pourDeriveT),
#  a percent width or height (frameStoreT). fillDownAcross: down="*" with more than one member, line 133 (starTwoT), a counted and a bare
#  direction (layoutQuietT), the pour count and a refused pour (pourT). frameWhole: a frame lacking a part (reframeT).
#  H7 (frameWhole's mark taken off in utilities, committed file, measured; frameWhole because its text has no respelled loop, so the mark is the
#  one variable): montyNewT's frameWhole row and the witness rows that want frameWhole fail by name; the PDF rows hold.
_m6Run () {                     # _m6Run <fixture>: as _mgRun, and sets _m6Counts "members whole fill"
    _mgRun "$1"
    _m6Counts="$(grep -c '^NEWROADCALL frameMembers$' "$T/mg.e" | tr -d ' ') $(grep -c '^NEWROADCALL frameWhole$' "$T/mg.e" | tr -d ' ') $(grep -c '^NEWROADCALL fillDownAcross$' "$T/mg.e" | tr -d ' ')"
}
_m6Run montyNewT
_ofeq "montyNewT (group 6) exit / sentinel / stderr lines that are not the witness / the PDF is the one group 1's rows read" "$_mgx $_mgSent $_mgNoise $([ "$_mgPdf" = "$_mgNewPdf" ] && echo same || echo differs)" "0 1 0 same"
for _mgB in "frameMembers 1 7" "frameWhole 2 1" "fillDownAcross 3 3"; do
    set -- $_mgB
    _mgN=$(echo "$_m6Counts" | awk -v c="$2" '{print $c}')
    if [ "$_mgN" = "0" ]; then echo "  FAIL  montyNewT $1 NEVER RAN ON THE NEW ROAD (0 calls through the new-road reader): this run measured the old road"; fail=1
    else _ofeq "montyNewT $1: calls through the new-road reader" "$_mgN" "$3"; fi
done
#  starTwoT: line 133, on both roads
INCANT_NEWROAD_CALLS=1 INCANT_NOVIEW=1 perl -e 'alarm 30; exec @ARGV' "$B" "$(ip starTwoT)" > "$T/s2.o" 2> "$T/s2.e"; _s2x=$?
sed -n '/^S2 BEFORE/,/^S2 AFTER/p' "$T/s2.o" > "$T/s2.body"
_ofeq "starTwoT exit / sentinel / fillDownAcross through the new-road reader (more than 0) / marked bodies refused" "$_s2x $(grep -c '^STARTWOT SENTINEL' "$T/s2.e" | tr -d ' ') $([ "$(grep -c '^NEWROADCALL fillDownAcross$' "$T/s2.e")" -gt 0 ] && echo ran || echo NEVER) $(grep -c 'is marked newRoad' "$T/s2.e" | tr -d ' ')" "0 1 ran 0"
_ofeq "starTwoT S2-1 line 133 names the field on the new road (a bare taG read 1 there: SEQ 812)" "$(sed -n 2p "$T/s2.body")" "s2Star can only have one member when down=*"
_ofeq "starTwoT S2-2 the layout after it is the old road's, as read on trunk before the mark (md5 of the lines from S2 BEFORE to S2 AFTER) / its lines" "$(md5 -q "$T/s2.body") $(wc -l < "$T/s2.body" | tr -d ' ')" "f43a20dd2a237854211b2452cf30419e 15"
#  the paths firstLight never reaches. <fixture> <alarm> <wants frameWhole: 1 or 0>
for _mgB in "reframeT 30 1" "pourT 60 0" "noRoomT 60 0" "pourDeriveT 60 0" "frameStoreT 60 1" "layoutQuietT 30 0" "formNestT 60 1" "cardsT 60 0"; do
    set -- $_mgB
    INCANT_NOVIEW=1 perl -e 'alarm '"$2"'; exec @ARGV' "$B" "$(ip "$1")" > "$T/m6b.o" 2> "$T/m6b.e"
    INCANT_NEWROAD_CALLS=1 INCANT_NOVIEW=1 perl -e 'alarm '"$2"'; exec @ARGV' "$B" "$(ip "$1")" > "$T/m6.o" 2> "$T/m6.e"; _m6x=$?
    cp "$T/m6.o" "$T/m6.$1.o"; cp "$T/m6.e" "$T/m6.$1.e"
    _m6M=$(grep -c '^NEWROADCALL frameMembers$' "$T/m6.e" | tr -d ' '); _m6W=$(grep -c '^NEWROADCALL frameWhole$' "$T/m6.e" | tr -d ' '); _m6F=$(grep -c '^NEWROADCALL fillDownAcross$' "$T/m6.e" | tr -d ' ')
    if [ "$_m6M" = "0" ] || [ "$_m6F" = "0" ] || { [ "$3" = "1" ] && [ "$_m6W" = "0" ]; }; then echo "  FAIL  $1 frameMembers, fillDownAcross or frameWhole NEVER RAN ON THE NEW ROAD (frameMembers $_m6M, fillDownAcross $_m6F, frameWhole $_m6W): its rows measured the old road"; fail=1
    else _ofeq "$1 with the witness armed: exit / its stdout and its stderr (the witness lines aside) are what it reads unarmed" "$_m6x $(cmp -s "$T/m6.o" "$T/m6b.o" && echo same || echo differs) $(grep -v '^NEWROADCALL ' "$T/m6.e" | cmp -s - "$T/m6b.e" && echo same || echo differs)" "$(_xw "$1" pourT $_krx) same same"; fi
done
_ofeq "the fixtures reach what firstLight does not (anti-vacuity, each more than 0): reframeT a field naming both down and across, a frame lacking a part / pourT pour on a field that is not down=\"*\" / noRoomT a hidden member, an overlaying parent / pourDeriveT margin, gap / frameStoreT a percent / layoutQuietT a counted direction" "$([ "$(grep -c 'names both down and across' "$T/m6.reframeT.e")" -gt 0 ] && echo both || echo none) $([ "$(grep -c 'its frame needs x, y, width and height' "$T/m6.reframeT.e")" -gt 0 ] && echo lacks || echo none) $([ "$(grep -c 'names pour and is not down' "$T/m6.pourT.e")" -gt 0 ] && echo pourNoStar || echo none) $([ "$(grep -c ' isHiddeN$' "$(ip noRoomT)")" -gt 0 ] && echo hidden || echo none) $([ "$(grep -c ' overlay$' "$(ip noRoomT)")" -gt 0 ] && echo overlay || echo none) $([ "$(grep -c 'margin=' "$(ip pourDeriveT)")" -gt 0 ] && echo margin || echo none) $([ "$(grep -c 'gap=' "$(ip pourDeriveT)")" -gt 0 ] && echo gap || echo none) $([ "$(grep -c '=[0-9]*%' "$(ip frameStoreT)")" -gt 0 ] && echo percent || echo none) $([ "$(grep -c 'down=3' "$(ip layoutQuietT)")" -gt 0 ] && echo counted || echo none)" "both lacks pourNoStar hidden overlay margin gap percent counted"
echo "-- full monty step 3, group 7a: showForm on the new road (montyNewT; showPathsT; three fixtures for the paths firstLight never reaches)."
#  GO 1 (Clay, ruled by Tony 2026-11-30; SEQ 814, assigned by Clod). Group 7 is split in three; 7a is showForm alone, marked newRoad in
#  incant/utilities. It has no for loop, so nothing is respelled. Count in show(firstLight): showForm 1.
#  THE TWIN IS NOT A COPY. showForm is reached by its qualified name (Utilities["showForm"], from showFinish and showNow in incant/setup), so a
#  copy in a registry ahead of Utilities would never be called. montyShowFormOldT takes the mark off utilities' own showForm before the first show
#  (-%), so the same body is read on the old road, and prints that the mark is gone. There is no copy to drift.
#  BEFORE MARKING (SEQ 813, measured with isGrouP after a show): showReq and showPath read 0, plain fields, the only two it subscripts; it calls
#  showPathRoot, isWindowForm, redrawForm (actions) and copyOf, system, openWindow, windowOffscreen (commands) by name; no bare accessor.
#  WHAT firstLight NEVER REACHES: a form with its own path=, a form naming look:= (showT); viewer = 0, and a path that is not the output path
#  (viewerT); windows = 2, a window made and not shown, and a form not written window (windowLoopT); a show that lays nothing out, and
#  windows = 1 turned off by INCANT_NOVIEW (showPathsT, new, with its old-road twin). NOT IN THE FLEET: the viewer really opening (open -g), which
#  every script turns off; read by hand on both roads in a scratch clone with open respelled true and false: "=== show opened" and
#  "show: could not open ... the PDF is written", the same lines on both roads.
#  H7 (showForm's mark taken off in utilities, committed file, measured): montyNewT's showForm row and the witness rows fail by name; the PDF rows hold.
_m7n () { grep -c '^NEWROADCALL showForm$' "$1" | tr -d ' '; }
_mgRun montyNewT
_ofeq "montyNewT (group 7a) exit / sentinel / stderr lines that are not the witness / the PDF is the one group 1's rows read" "$_mgx $_mgSent $_mgNoise $([ "$_mgPdf" = "$_mgNewPdf" ] && echo same || echo differs)" "0 1 0 same"
_mgN=$(_m7n "$T/mg.e")
if [ "$_mgN" = "0" ]; then echo "  FAIL  montyNewT showForm NEVER RAN ON THE NEW ROAD (0 calls through the new-road reader): this run measured the old road"; fail=1
else _ofeq "montyNewT showForm: calls through the new-road reader" "$_mgN" "1"; fi
_ofeq "showForm holds no for loop in either spelling, so nothing was respelled (loops counted in utilities' body) / the body is there (lines)" "$(_mgBody incant/utilities showForm | grep -c '^ *for ' | tr -d ' ') / $([ "$(_mgBody incant/utilities showForm | wc -l)" -gt 40 ] && echo there || echo MISSING)" "0 / there"
#  showPathsT and its twin: the same lines on both roads
rm -f /tmp/incantTest.pdf
INCANT_NEWROAD_CALLS=1 INCANT_NOVIEW=1 perl -e 'alarm 60; exec @ARGV' "$B" "$(ip showPathsT)" > "$T/sp.o" 2> "$T/sp.e"; _spx=$?
_spb () { awk -v pg="$2" '/^SP PAGE/{b=$3; next} b==pg' "$1" | grep -v drawSpans | sed 's/^=== //; s/ *=== *$//; s/ *$//' | tr '\n' ';' | sed 's/;$//'; }
_ofeq "showPathsT exit / sentinel / showForm through the new-road reader (three shows) / marked bodies refused" "$_spx $(grep -c '^SHOWPATHS SENTINEL' "$T/sp.e" | tr -d ' ') $(_m7n "$T/sp.e") $(grep -c 'is marked newRoad' "$T/sp.e" | tr -d ' ')" "4 1 3 0"
_ofeq "showPathsT SP-1 A SHOW THAT LAYS NOTHING OUT (the form names a look its list does not hold): the line, nothing handed back; the refusal and redrawForm's line on stderr" "$(_spb "$T/sp.o" nolook) / $(grep -c '^REFUSED spNoLook ' "$T/sp.e" | tr -d ' ') $(grep -c '^redrawForm: nothing laid out for' "$T/sp.e" | tr -d ' ')" "show spNoLook to /tmp/incantTest.pdf;SP returned 0 / 1 1"
_ofeq "showPathsT SP-2 windows = 1 and a form written window, INCANT_NOVIEW set: no window, the PDF, the copy handed back / SP-3 the control, windows = 0" "$(_spb "$T/sp.o" win1) / $(_spb "$T/sp.o" plain)" "show spWin to /tmp/incantTest.pdf;SP returned 1 / show spWin to /tmp/incantTest.pdf;SP returned 1"
#  the paths firstLight never reaches, in fixtures the rows above already read: run again with the witness armed. <fixture> <capture above> <alarm> <environment>
for _mgB in "showT sh 60 -" "viewerT vt 60 -" "windowLoopT wl 120 INCANT_NOVIEW=1,GCSTRESS=1000"; do
    set -- $_mgB
    rm -f "$T/m7.keep"; [ -f "$_mgOut" ] && mv "$_mgOut" "$T/m7.keep"
    if [ "$4" = "-" ]; then INCANT_NEWROAD_CALLS=1 perl -e 'alarm '"$3"'; exec @ARGV' "$B" "$(ip "$1")" > "$T/m7.o" 2> "$T/m7.e"; _m7x=$?
    else env $(echo "$4" | tr ',' ' ') INCANT_NEWROAD_CALLS=1 perl -e 'alarm '"$3"'; exec @ARGV' "$B" "$(ip "$1")" > "$T/m7.o" 2> "$T/m7.e"; _m7x=$?; fi
    rm -f "$_mgOut"; [ -f "$T/m7.keep" ] && mv "$T/m7.keep" "$_mgOut"
    cp "$T/m7.o" "$T/m7.$1.o"; cp "$T/m7.e" "$T/m7.$1.e"
    if [ "$(_m7n "$T/m7.e")" = "0" ]; then echo "  FAIL  $1 showForm NEVER RAN ON THE NEW ROAD (0 calls through the new-road reader): its rows measured the old road"; fail=1
    else _ofeq "$1 with the witness armed: exit / its stdout and its stderr (the witness lines aside) are what it reads unarmed" "$_m7x $(cmp -s "$T/m7.o" "$T/$2.o" && echo same || echo differs) $(grep -v '^NEWROADCALL ' "$T/m7.e" | cmp -s - "$T/$2.e" && echo same || echo differs)" "$(_xw "$1" $_krx) same same"; fi
done
_ofeq "the three reach what firstLight does not (anti-vacuity, each more than 0): showT a form with its own path, a form naming look:= / viewerT viewer off, a path that is not the output path / windowLoopT a window made and not shown, a form not written window sent to its PDF" "$([ "$(grep -c '^=== show shPlain to /tmp/incantTest.pdf' "$T/m7.showT.o")" -gt 0 ] && echo ownPath || echo none) $([ "$(grep -c ' look:=shNight$' "$(ip showT)")" -gt 0 ] && [ "$(grep -c '^=== show shDark to ' "$T/m7.showT.o")" -gt 0 ] && echo look || echo none) $([ "$(grep -c '^=== show viewer off' "$T/m7.viewerT.o")" -gt 0 ] && echo viewerOff || echo none) $([ "$(grep -c '^VT-3 ' "$T/m7.viewerT.o")" -gt 0 ] && echo notOutput || echo none) $([ "$(grep -c 'in a window, not shown ===' "$T/m7.windowLoopT.o")" -gt 0 ] && echo notShown || echo none) $([ "$(grep -c '^=== show wlSmall to ' "$T/m7.windowLoopT.o")" -gt 0 ] && echo notWindow || echo none)" "ownPath look viewerOff notOutput notShown notWindow"
#  the row 'utilities marks exactly the eighteen' (itself the mapping of 'the fourteen') is retired by mapping to this one. Re-pinned by sentence,
#  group 8 (SEQ 838): pourPlan, pourContrast and fitHeight are marked in incant/utilities, so it marks twenty-one.
#  Re-pinned by sentence, group 9 (SEQ 841): setLookByName, lookFirst and tsLookFind are marked in incant/utilities, so it marks twenty-four.
#  Re-pinned by sentence, group 10 (SEQ 849): cardsPick, cpBars, cpCards, selectionPick, describePick and popupEachOn are marked in incant/utilities, so it marks thirty.
#  Re-pinned by sentence, group 11 (SEQ 853): drawOver and showPathRoot are marked in incant/utilities, so it marks thirty-two: every body show(firstLight) reaches.
#  Re-pinned by sentence (SEQ 870): rnSlipWalk, the lesson runner's walk for the = left off, is marked newRoad because it reads a parse tree through holders as typeset does; no show reaches it (the Run button does). So the file marks thirty-three, and the show census rows below still read thirty-two.
#  RE-AIMED 2026-12-22 (GO 4, Tony's ruling (a): utilities says newRoad once). The thirty-three marks are gone from incant/utilities; one line,
#  kgSayRoad(Utilities), after its include of kantGrammar, marks every action the registry holds there. The row counts both: no mark written, one say.
#  What the say marks at run time is pop.sh's sayRoadT and queryT QT-H3.
_ofeq "utilities writes no mark on an action and says newRoad once (marks written / kgSayRoad(Utilities) lines / for lines in the old filter spelling)" "$(grep -c '^    [A-Za-z]* newRoad code={' incant/utilities | tr -d ' ') $(grep -c '^kgSayRoad(Utilities);$' incant/utilities | tr -d ' ') $(grep -c '^ *for .*; *\(members\|attributes\)' incant/utilities | tr -d ' ')" "0 1 0"
echo "-- full monty step 3, group 7b: show and its five helpers on the new road (montyNewT; tester's shape; a show done twice; the refusals; six fixtures armed)."
#  GO 1 (Clay, 2026-12-02; Tony approved 16:30 with option a; SEQ 829, assigned by Clod). The six bodies live in incant/setup, which is read
#  before Start and cannot carry the mark (a marked body is refused wherever kantGrammar is not loaded). incant/kantGrammar's foot sets the six
#  marks, top-level statements with no action call. A body already built stays on the road it was built on.
#  THE LOOPS. showCheckFiles, showLoadFiles and showAddRegs each held `for grup in argument; attributes`. That spelling is refused on the new
#  road, and the new road's `for attributes grup in argument;` does not parse on the old one (measured: showCheckFiles parse failed in a
#  Start-only show). These three run on BOTH roads (old wherever kantGrammar is not loaded yet), so they are respelled to what both read: a
#  plain loop and a guard, `xA := *grup.isAttributE; if *xA == 0; continue;`. Measured on a list holding attributes and members: the guard
#  walks the attributes only, the same on both roads.
#  BEFORE MARKING (isGrouP after a show): showSearchKeep, showSearchUse, showFilesUse, showFormNow, showSaved read 1 (holders); loadedFiles,
#  queuedFiles, fILEs, registries, sTASh, FORMs, environment read 0. One subscript on a declared holder in the six: showAddRegs'
#  `if *showSearchKeep[arN];` (searchOnceT reads it: each registry once). No bare accessor; no call through a holder (showNow and showFinish
#  have those: group 7c, not marked).
#  THE TWINS ARE NOT COPIES (the 7a way): each takes the mark off the real body before the first show and prints that it is gone.
#  H7 (the showSearch mark line taken out of kantGrammar's foot, committed file, measured 2026-12-02): 16 of this section's rows fail by name
#  (montyNewT's never-ran row, five single twins, tester's shape, the twice and refuse rows, the five armed fixtures, 7a's captures, the marks row);
#  montyShowSearchOldT, montyOld7bT, the refuse twin and the PDF rows hold.
_m7c () { _m7o=""; for _m7b in show showCheckFiles showLoadFiles showStage showSearch showAddRegs; do _m7o="$_m7o $(grep -c "^NEWROADCALL $_m7b\$" "$1" | tr -d ' ')"; done; echo "${_m7o# }"; }
_mgRun montyNewT
_m7New="$(_m7c "$T/mg.e")"
case " $_m7New " in *" 0 "*) echo "  FAIL  montyNewT (group 7b) A BODY NEVER RAN ON THE NEW ROAD (show, showCheckFiles, showLoadFiles, showStage, showSearch, showAddRegs = $_m7New): this run measured the old road"; fail=1 ;;
*) _ofeq "montyNewT (group 7b) exit / sentinel / stderr lines that are not the witness / calls through the new-road reader: show, showCheckFiles, showLoadFiles, showStage, showSearch, showAddRegs" "$_mgx $_mgSent $_mgNoise / $_m7New" "0 1 0 / 1 1 1 1 1 2" ;; esac
_ofeq "montyNewT (group 7b) the PDF is the one group 1's rows read" "$([ "$_mgPdf" = "$_mgNewPdf" ] && [ "$_mgPdf" != none ] && echo same || echo differs)" "same"
_mgRun montyStartOnlyT
_ofeq "montyStartOnlyT TESTER'S SHAPE (Start(); show(firstLight); -- Tony's ruling, option a): exit / sentinel / stderr noise / show, showCheckFiles, showLoadFiles built before kantGrammar loads and old road (0 0 0); showStage, showSearch, showAddRegs new / showForm new / it draws, the PDF = montyNewT's" "$_mgx $_mgSent $_mgNoise / $(_m7c "$T/mg.e") / $(_m7n "$T/mg.e") / $([ "$_mgPdf" = "$_mgNewPdf" ] && [ "$_mgPdf" != none ] && echo same || echo differs)" "0 1 0 / 0 0 0 1 1 2 / 1 / same"
_mgRun montyShowTwiceT
_ofeq "montyShowTwiceT a show done twice (the second goes through showNow): exit / sentinel / stderr noise / new-road calls / showForm / the PDF = montyNewT's" "$_mgx $_mgSent $_mgNoise / $(_m7c "$T/mg.e") / $(_m7n "$T/mg.e") / $([ "$_mgPdf" = "$_mgNewPdf" ] && [ "$_mgPdf" != none ] && echo same || echo differs)" "0 1 0 / 2 2 1 1 2 3 / 2 / same"
_mgRun montyShowRefuseT; cp "$T/mg.o" "$T/mr.o"; cp "$T/mg.e" "$T/mr.e"; _mrx=$_mgx
_ofeq "montyShowRefuseT exit / sentinel / new-road calls (five shows) / marked bodies refused" "$_mrx $_mgSent / $(_m7c "$T/mr.e") / $(grep -c 'is marked newRoad' "$T/mr.e" | tr -d ' ')" "4 1 / 5 5 1 1 3 4 / 0"
_ofeq "montyShowRefuseT on the new road, each refusal once: not in the stash (show) / a files list naming no fILEs entry (showCheckFiles) / a search list naming no registry (showAddRegs); and the shows that draw (a file named twice, a plain request)" "$(grep -c '^REFUSED show zzNoSuchForm -- not in the stash' "$T/mr.e" | tr -d ' ') $(grep -c '^REFUSED show -- its files list names zzNoSuchFile -- not in fILEs' "$T/mr.e" | tr -d ' ') $(grep -c '^REFUSED show -- its search list names zzNoSuchRegistry -- not a registry' "$T/mr.e" | tr -d ' ') / $(grep -c '^=== show firstLight to ' "$T/mr.o" | tr -d ' ')" "1 1 1 / 2"
#  the paths firstLight never reaches, in fixtures the rows above already read: run again with the witness armed. <fixture path> <capture above> <alarm> <the six counts>
for _m7B in "searchOnceT so 60 0 0 0 2 2 4" "cheatShow cs 120 1 1 1 1 1 2" "ibStashT is 60 1 1 1 1 1 2" "stashT st 60 0 0 1 1 1 2" "envT en 60 0 0 0 2 4 6"; do
    set -- $_m7B
    if [ "$1" = cheatShow ]; then _m7F=IncantForms/WorkingOn/cheatShow; else _m7F="$(ip "$1")"; fi
    rm -f "$T/m7.keep"; [ -f "$_mgOut" ] && mv "$_mgOut" "$T/m7.keep"
    INCANT_NEWROAD_CALLS=1 perl -e 'alarm '"$3"'; exec @ARGV' "$B" "$_m7F" > "$T/m7b.o" 2> "$T/m7b.e"; _m7x=$?
    rm -f "$_mgOut"; [ -f "$T/m7.keep" ] && mv "$T/m7.keep" "$_mgOut"
    cp "$T/m7b.e" "$T/m7b.$1.e"
    _ofeq "$1 with the witness armed: exit / its stdout and its stderr (the witness lines aside) are what it reads unarmed / new-road calls: show, showCheckFiles, showLoadFiles, showStage, showSearch, showAddRegs" "$_m7x $(cmp -s "$T/m7b.o" "$T/$2.o" && echo same || echo differs) $(grep -v '^NEWROADCALL ' "$T/m7b.e" | cmp -s - "$T/$2.e" && echo same || echo differs) / $(_m7c "$T/m7b.e")" "$(_xw "$1" stashT envT $_krx) same same / $4 $5 $6 $7 $8 $9"
done
_ofeq "group 7a's three armed captures, group 7b's bodies in them (new-road calls: show, showCheckFiles, showLoadFiles, showStage, showSearch, showAddRegs): showT / viewerT / windowLoopT / and showPathsT" "$(_m7c "$T/m7.showT.e") / $(_m7c "$T/m7.viewerT.e") / $(_m7c "$T/m7.windowLoopT.e") / $(_m7c "$T/sp.e")" "5 5 0 0 5 5 / 3 3 0 0 3 3 / 3 3 0 0 3 3 / 3 3 0 0 3 3"
_ofeq "the three helpers hold no filtered loop in either spelling and each holds the guard both roads read (showCheckFiles / showLoadFiles / showAddRegs: filtered loops, guard lines)" "$(for _m7b in showCheckFiles showLoadFiles showAddRegs; do _m7t="$(_mgBody incant/setup $_m7b)"; printf '%s %s / ' "$(printf '%s\n' "$_m7t" | grep -c -E '^ *for (attributes|members) |^ *for .*; *(attributes|members) *$' | tr -d ' ')" "$(printf '%s\n' "$_m7t" | grep -c ':= \*grup.isAttributE;$' | tr -d ' ')"; done | sed 's| / $||')" "0 1 / 0 1 / 0 1"
echo "-- full monty step 3, group 7c: showFinish and showNow on the new road (montyNewT, montyShowTwiceT, montyStartOnlyT; montyShow7cT; the armed captures)."
#  GO 1 (Clay, 2026-12-03 afternoon, Tony: Clay's pick; SEQ 833, assigned by Clod). It closes group 7. Both bodies live in incant/setup, so
#  their marks are two more top-level lines at incant/kantGrammar's foot, as 7b's six are; incant/setup writes none.
#  WHAT REACHES EACH. showFinish is called by one line, incant/showFinish, which show queues when a form must be loaded first: the first show of
#  a form in a process. showNow is called by one line of show, `return showNow(*showFormNow);`, when the form is defined and nothing is
#  missing: a second show, or the first show in a fixture that defines its own form after utilities.
#  BEFORE MARKING (read, and measured by the runs below): no bare accessor and no loop in either. Subscripts: FORMs[sfN] and
#  Utilities["showForm"], registries (isGrouP 0, measured for 7b), none on a declared holder. THE CALL THROUGH A HOLDER, one in each, both
#  spelled with the star and so calling what the holder holds now (seal 577): showFinish's `*sfShow(*sfF);` in an if arm, showNow's
#  `snOut := *snF(argument);`. Both holders are locals bound by := two lines above. Nothing was respelled: the two bodies are as they were.
#  THE TWINS ARE NOT COPIES (the 7a way): each takes the mark off the real body before the first show and prints that it is gone.
#  WHAT firstLight NEVER REACHES, read by montyShow7cT and its twin: showFinish's refusal (a stash entry whose file defines no form),
#  showNow's refusal (a search list naming no registry once the form is loaded: 0 handed back, the search list put back), a show after it.
#  showFinish's own search-list refusal is montyShowRefuseT's noreg page; showNow's handed-back value is showPathsT's SP returned lines.
#  H7 (the showFinish mark line taken out of kantGrammar's foot, committed file, measured 2026-12-03): 14 rows fail by name (montyNewT's
#  never-ran row, the twice and tester's-shape rows, montyShowNowOldT, montyShow7cT's counts, the armed captures, the marks row, and seven jit
#  rows of step 4 and montyJitTwiceT); montyShowFinishOldT, montyOld7cT, montyShow7cOldT, the refusal row and the PDF rows hold, as they should:
#  with the mark off, showFinish is the old road's body and draws the same page.
_m7d () { echo "$(grep -c '^NEWROADCALL showFinish$' "$1" | tr -d ' ') $(grep -c '^NEWROADCALL showNow$' "$1" | tr -d ' ')"; }
_mgRun montyNewT
if [ "$(grep -c '^NEWROADCALL showFinish$' "$T/mg.e" | tr -d ' ')" = "0" ]; then echo "  FAIL  montyNewT (group 7c) showFinish NEVER RAN ON THE NEW ROAD (0 calls through the new-road reader): this run measured the old road"; fail=1
else _ofeq "montyNewT (group 7c) one show, utilities first: calls through the new-road reader, showFinish showNow (showNow is not reached by a first show) / the PDF is the one group 1's rows read" "$(_m7d "$T/mg.e") / $([ "$_mgPdf" = "$_mgNewPdf" ] && [ "$_mgPdf" != none ] && echo same || echo differs)" "1 0 / same"; fi
_mgRun montyShowTwiceT
if [ "$(grep -c '^NEWROADCALL showNow$' "$T/mg.e" | tr -d ' ')" = "0" ]; then echo "  FAIL  montyShowTwiceT (group 7c) showNow NEVER RAN ON THE NEW ROAD (0 calls through the new-road reader): this run measured the old road"; fail=1
else _ofeq "montyShowTwiceT (group 7c) a show done twice: exit / sentinel / stderr noise / showFinish showNow (the first show finishes through showFinish, the second goes through showNow) / the PDF = montyNewT's" "$_mgx $_mgSent $_mgNoise / $(_m7d "$T/mg.e") / $([ "$_mgPdf" = "$_mgNewPdf" ] && [ "$_mgPdf" != none ] && echo same || echo differs)" "0 1 0 / 1 1 / same"; fi
_mgRun montyStartOnlyT
_ofeq "montyStartOnlyT (group 7c) TESTER'S SHAPE: showFinish is built after kantGrammar loads, so it is new road here too (showFinish showNow) / the PDF = montyNewT's" "$(_m7d "$T/mg.e") / $([ "$_mgPdf" = "$_mgNewPdf" ] && [ "$_mgPdf" != none ] && echo same || echo differs)" "1 0 / same"
_mgRun montyShow7cT; cp "$T/mg.o" "$T/m7c.o"; cp "$T/mg.e" "$T/m7c.e"
_m7page () { awk -v pg="$2" '/^M7 PAGE/{b=$3; next} b==pg' "$1" | grep -c "$3" | tr -d ' '; }
_ofeq "montyShow7cT exit / sentinel / new-road calls showFinish showNow (five shows) / marked bodies refused" "$_mgx $_mgSent / $(_m7d "$T/m7c.e") / $(grep -c 'is marked newRoad' "$T/m7c.e" | tr -d ' ')" "4 1 / 2 3 / 0"
_ofeq "montyShow7cT on the new road, each refusal once: showFinish, a file that loads and defines no form / showNow, a search list naming no registry once the form is loaded; and the pages that draw (first, again, after the refusal) and those that do not (empty, noreg)" "$(grep -c '^REFUSED show m7Empty -- its file loaded and defines no form m7Empty' "$T/m7c.e" | tr -d ' ') $(grep -c '^REFUSED show -- its search list names zzNoSuchRegistry -- not a registry; nothing drawn' "$T/m7c.e" | tr -d ' ') / $(_m7page "$T/m7c.o" first '^=== show firstLight to ') $(_m7page "$T/m7c.o" again '^=== show firstLight to ') $(_m7page "$T/m7c.o" after '^=== show firstLight to ') / $(_m7page "$T/m7c.o" empty '^=== show [A-Za-z0-9]* to ') $(_m7page "$T/m7c.o" noreg '^=== show [A-Za-z0-9]* to ')" "1 1 / 1 1 1 / 0 0"
#  the paths firstLight never reaches, in the captures groups 7a and 7b armed above (each is already compared with its unarmed run there)
_ofeq "the armed captures, group 7c's bodies in them (new-road calls: showFinish showNow): showT / viewerT / windowLoopT / showPathsT / ibStashT / searchOnceT / cheatShow / stashT / envT / montyShowRefuseT" "$(_m7d "$T/m7.showT.e") / $(_m7d "$T/m7.viewerT.e") / $(_m7d "$T/m7.windowLoopT.e") / $(_m7d "$T/sp.e") / $(_m7d "$T/m7b.ibStashT.e") / $(_m7d "$T/m7b.searchOnceT.e") / $(_m7d "$T/m7b.cheatShow.e") / $(_m7d "$T/m7b.stashT.e") / $(_m7d "$T/m7b.envT.e") / $(_m7d "$T/mr.e")" "0 5 / 0 3 / 0 3 / 0 3 / 1 0 / 1 0 / 1 0 / 1 0 / 2 2 / 1 2"
_ofeq "showFinish and showNow hold no for loop, and each holds its one call through a holder, spelled with the star (loops / star calls: showFinish, showNow) / incant/showFinish is the one line that calls showFinish, show's one line the one that calls showNow" "$(for _m7b in showFinish showNow; do _m7t="$(_mgBody incant/setup $_m7b)"; printf '%s %s / ' "$(printf '%s\n' "$_m7t" | grep -c '^ *for ' | tr -d ' ')" "$(printf '%s\n' "$_m7t" | grep -c -E '\*(sfShow\(\*sfF\)|snF\(argument\));$' | tr -d ' ')"; done)$(grep -c '^showFinish();$' incant/showFinish | tr -d ' ') $(grep -c 'showNow(' incant/setup incant/utilities | awk -F: '{n+=$2} END {print n}')" "0 1 / 0 1 / 1 1"
#  the marks-count row. The row "kantGrammar's foot marks exactly the six" (group 7b) is retired by mapping to this one. Re-pinned by sentence:
#  group 7c marks two more bodies that live in incant/setup, at the same foot; utilities' eighteen are unchanged, so twenty-six of the 39 are marked.
#  RE-AIMED 2026-12-22 (GO 4): the eight lines at kantGrammar's foot became one, kgSayRoad(pROPERTIEs), straight after the warm-up. That it marks
#  the eight, by name, is pop.sh's queryT QT-H1, unchanged.
_ofeq "kantGrammar says newRoad once for pROPERTIEs (its say lines / lines that mark one entry) / incant/setup writes no mark itself" "$(grep -c '^kgSayRoad(pROPERTIEs);$' incant/kantGrammar | tr -d ' ') $(grep -c '^pROPERTIEs\["[A-Za-z]*"\] +% new("newRoad");$' incant/kantGrammar | tr -d ' ') / $(grep -c '^    [A-Za-z]* newRoad code={' incant/setup | tr -d ' ')" "1 0 / 0"
echo "-- full monty step 3, group 8: pourPlan, pourContrast, fitHeight on the new road (montyNewT, montyStartOnlyT; four fixtures for the paths firstLight never reaches)."
#  GO 1 part B (Clay, 2026-12-04, on Tony's rulings of 2026-12-03; SEQ 838, assigned by Clod). The layout helpers setFrame and resolveLook call.
#  All three live in incant/utilities, so each is marked there: a bare newRoad on its definition. Counts in show(firstLight): pourPlan 16,
#  pourContrast 16, fitHeight 2, the same in tester's shape (utilities loads after kantGrammar there).
#  BEFORE MARKING (read from the text): no bare accessor (pourPlan's hasMemberS and listLengtH are read off argument; its comment says why).
#  No subscript on a declared holder: the subscripts are on argument, on registries (a registry), and *pcReg[pcPick] on a := local of
#  pourContrast, spelled with the star. No call through a holder: the callees (pourPlanOne, pourPlan, fitAdd, hexToNumber) are actions.
#  THE LOOP, one, in pourPlan: "for grup in argument; members" is respelled as a plain loop with a guard, ppM := *grup.isMembeR;
#  if *ppM == 0; continue; -- 7b's spelling for a body both roads read. fitHeight and pourContrast hold no loop.
#  THE TWINS, the 7a way: each takes the mark off utilities' own body before the first show, so the same text is read on the old road.
#  WHAT firstLight NEVER REACHES (in firstLight no field names pour, color:=contrast or height=fit, so each body returns near its top), and
#  the fixture that reads it on the new road: pourPlan's poured field, pourPlanOne and its refusals (pourT, pourDeriveT, pourWriteT);
#  pourContrast past its first test -- no fill, a literal fill, a held fill, each, black and white picked (pourT PT-2, PT-5, PT-6);
#  fitHeight's sum, its gaps and margin, and the cap said by name (pourDeriveT PD-2, PD-8; colorListT CL-3). Each is pinned by its own rows
#  above, read on the old road before the mark and unmoved with it; here each is shown to have gone through the new-road reader.
#  MEASURED, not a row (2026-12-04): pourT, pourDeriveT, colorListT, pourWriteT, pourAddressT and windowLoopT, run with the three marks on and
#  with them taken off the same text, write the same stdout and stderr, byte for byte.
#  H7 (pourContrast's mark taken off in utilities, committed file, measured; pourContrast because its text has no respelled loop, so the mark
#  is the one variable): see the commit message for the rows that fail by name.
#  RE-PINNED (SEQ 904, setFrame stroke 2): pourPlan 16 -> 15. mergeStyles calls it now, after it has left a field with no list alone, and
#  firstLight's one such field, its space, asks for no rows. Its loop is gone too: the walk is mergeStyles' own, so the three bodies hold none.
_m8c () { echo "$(grep -c '^NEWROADCALL pourPlan$' "$1" | tr -d ' ') $(grep -c '^NEWROADCALL pourContrast$' "$1" | tr -d ' ') $(grep -c '^NEWROADCALL fitHeight$' "$1" | tr -d ' ')"; }
_mgRun montyNewT
_m8New="$(_m8c "$T/mg.e")"
case " $_m8New " in *" 0 "*) echo "  FAIL  montyNewT (group 8) A BODY NEVER RAN ON THE NEW ROAD (pourPlan, pourContrast, fitHeight = $_m8New): this run measured the old road"; fail=1;;
*) _ofeq "montyNewT (group 8) exit / sentinel / stderr lines that are not the witness / calls through the new-road reader: pourPlan, pourContrast, fitHeight / the PDF is the one group 1's rows read" "$_mgx $_mgSent $_mgNoise / $_m8New / $([ "$_mgPdf" = "$_mgNewPdf" ] && [ "$_mgPdf" != none ] && echo same || echo differs)" "0 1 0 / 15 16 2 / same";; esac
_mgRun montyStartOnlyT
_ofeq "montyStartOnlyT (group 8) TESTER'S SHAPE: utilities loads after kantGrammar, so all three are new road here too (pourPlan, pourContrast, fitHeight) / the PDF = montyNewT's" "$(_m8c "$T/mg.e") / $([ "$_mgPdf" = "$_mgNewPdf" ] && [ "$_mgPdf" != none ] && echo same || echo differs)" "15 16 2 / same"
#  the paths firstLight never reaches. <fixture> <alarm>
for _mgB in "pourT 60" "pourDeriveT 90" "colorListT 60" "pourWriteT 60"; do
    set -- $_mgB
    INCANT_NOVIEW=1 perl -e 'alarm '"$2"'; exec @ARGV' "$B" "$(ip "$1")" > "$T/m8b.o" 2> "$T/m8b.e"
    INCANT_NEWROAD_CALLS=1 INCANT_NOVIEW=1 perl -e 'alarm '"$2"'; exec @ARGV' "$B" "$(ip "$1")" > "$T/m8.o" 2> "$T/m8.e"; _m8x=$?
    cp "$T/m8.o" "$T/m8.$1.o"; cp "$T/m8.e" "$T/m8.$1.e"
    case " $(_m8c "$T/m8.e") " in *" 0 "*) echo "  FAIL  $1 pourPlan, pourContrast or fitHeight NEVER RAN ON THE NEW ROAD ($(_m8c "$T/m8.e")): its rows measured the old road"; fail=1;;
    *) _ofeq "$1 with the witness armed: exit / its stdout and its stderr (the witness lines aside) are what it reads unarmed / marked bodies refused" "$_m8x $(cmp -s "$T/m8.o" "$T/m8b.o" && echo same || echo differs) $(grep -v '^NEWROADCALL ' "$T/m8.e" | cmp -s - "$T/m8b.e" && echo same || echo differs) / $(grep -c 'is marked newRoad' "$T/m8.e" | tr -d ' ')" "$(_xw "$1" pourT $_krx) same same / 0";; esac
done
_ofeq "the fixtures reach what firstLight does not (anti-vacuity, each more than 0): firstLight names none of the three / pourT a pour, color:=contrast / pourDeriveT height=fit, the cap said by name / colorListT height=fit / pourWriteT a pour" "$(grep -c 'pour:=\|:=contrast\|height=fit' IncantForms/Windows/firstLight | tr -d ' ') / $([ "$(grep -c 'pour:=' "$(ip pourT)")" -gt 0 ] && echo pour || echo none) $([ "$(grep -c 'color:=contrast' "$(ip pourT)")" -gt 0 ] && echo contrast || echo none) / $([ "$(grep -c 'height=fit' "$(ip pourDeriveT)")" -gt 0 ] && echo fit || echo none) $([ "$(grep -c 'names height=fit and 1 of its members name no height of their own; it takes the cap' "$T/m8.pourDeriveT.e")" -gt 0 ] && echo cap || echo none) / $([ "$(grep -c 'height=fit' IncantForms/Windows/colorList)" -gt 0 ] && echo fit || echo none) / $([ "$(grep -c 'pour:=' "$(ip pourWriteT)")" -gt 0 ] && echo pour || echo none)" "0 / pour contrast / fit cap / fit / pour"
_ofeq "pourPlan, fitHeight and pourContrast hold no for loop; no filtered spelling of either kind in the three (plain loops: pourPlan fitHeight pourContrast / the guard's two lines in pourPlan / filtered loops in the three)" "$(for _m8b in pourPlan fitHeight pourContrast; do _mgBody incant/utilities $_m8b | grep -c '^ *for [A-Za-z]* in [^;]*;$' | tr -d ' '; done | xargs) / $(_mgBody incant/utilities pourPlan | grep -c -E '^ *(ppM := \*grup\.isMembeR;|if \*ppM == 0; +continue;)$' | tr -d ' ') / $(for _m8b in pourPlan fitHeight pourContrast; do _mgBody incant/utilities $_m8b; done | grep -c -E '; (members|attributes)$|^ *for (members|attributes) ' | tr -d ' ')" "0 0 0 / 0 / 0"
echo "-- full monty step 3, group 9: setLookByName, lookFirst, tsLookFind on the new road (montyNewT, montyStartOnlyT; four fixtures for the paths firstLight never reaches)."
#  GO 1 (Clay, 2026-12-04, approved by Tony 10:05; SEQ 841, assigned by Clod). The look helpers: setLook calls setLookByName, which calls
#  lookFirst; typeset calls tsLookFind. All three live in incant/utilities, so each is marked there: a bare newRoad on its definition.
#  Counts in show(firstLight): setLookByName 2, lookFirst 1, tsLookFind 1, the same in tester's shape. Thirty-two of the 39 are marked.
#  BEFORE MARKING (read from the text): no bare accessor (every accessor is read off a starred := local or off grup). No subscript on a
#  declared holder: the subscripts are on := locals, spelled with the star (*lnReq["form"], **lnList[lnName], *tlAt["laidLook"]). No call
#  through a holder: lookFirst is an action, handed **lnList. Nothing needed a cure.
#  THE LOOP, one, in lookFirst: "for grup in argument; members" is respelled as a plain loop with a guard, lfM := *grup.isMembeR;
#  if *lfM == 0; continue; -- 7b's spelling for a body both roads read. setLookByName holds no loop; tsLookFind's is a while.
#  THE TWINS, the 7a way: each takes the mark off utilities' own body before the first show, so the same text is read on the old road.
#  WHAT firstLight NEVER REACHES (firstLight carries a looks list and is shown with no look asked, so setLookByName takes the default and
#  tsLookFind finds laidLook on its first step), and the fixture that reads it on the new road: a look asked by name and found, a name the
#  list lacks refused by name, a held form's own default with its trace line (looksByNameT LB-1 to LB-5); the climb to a held form's top
#  and to the nearest laidLook above (lookCopyT LC-1 to LC-3); a run's look (runLookT); typeset under an edit (windowEditT). Each is pinned
#  by its own rows above, read on the old road before the mark and unmoved with it; here each is shown to have gone through the new-road reader.
#  MEASURED, not a row (2026-12-04): all 82 fixtures this script names that exist under incant/pop, run before the three marks and after,
#  write the same stdout and stderr (the witness lines aside) and the same exit; 50 of them reach at least one of the three.
#  H7 (setLookByName's mark taken off in utilities, committed file, measured; setLookByName because its text has no respelled loop, so the
#  mark is the one variable): see the commit message for the rows that fail by name.
_m9c () { echo "$(grep -c '^NEWROADCALL setLookByName$' "$1" | tr -d ' ') $(grep -c '^NEWROADCALL lookFirst$' "$1" | tr -d ' ') $(grep -c '^NEWROADCALL tsLookFind$' "$1" | tr -d ' ')"; }
_mgRun montyNewT
_m9New="$(_m9c "$T/mg.e")"
case " $_m9New " in *" 0 "*) echo "  FAIL  montyNewT (group 9) A BODY NEVER RAN ON THE NEW ROAD (setLookByName, lookFirst, tsLookFind = $_m9New): this run measured the old road"; fail=1;;
*) _ofeq "montyNewT (group 9) exit / sentinel / stderr lines that are not the witness / calls through the new-road reader: setLookByName, lookFirst, tsLookFind / the PDF is the one group 1's rows read" "$_mgx $_mgSent $_mgNoise / $_m9New / $([ "$_mgPdf" = "$_mgNewPdf" ] && [ "$_mgPdf" != none ] && echo same || echo differs)" "0 1 0 / 2 1 1 / same";; esac
_mgRun montyStartOnlyT
_ofeq "montyStartOnlyT (group 9) TESTER'S SHAPE: utilities loads after kantGrammar, so all three are new road here too (setLookByName, lookFirst, tsLookFind) / the PDF = montyNewT's" "$(_m9c "$T/mg.e") / $([ "$_mgPdf" = "$_mgNewPdf" ] && [ "$_mgPdf" != none ] && echo same || echo differs)" "2 1 1 / same"
#  the paths firstLight never reaches. <fixture> <alarm> <which of the three it must reach: all, or ts for tsLookFind alone>
for _mgB in "looksByNameT 60 all" "lookCopyT 60 all" "runLookT 60 ts" "windowEditT 120 ts"; do
    set -- $_mgB
    INCANT_NOVIEW=1 perl -e 'alarm '"$2"'; exec @ARGV' "$B" "$(ip "$1")" > "$T/m9b.o" 2> "$T/m9b.e"
    INCANT_NEWROAD_CALLS=1 INCANT_NOVIEW=1 perl -e 'alarm '"$2"'; exec @ARGV' "$B" "$(ip "$1")" > "$T/m9.o" 2> "$T/m9.e"; _m9x=$?
    cp "$T/m9.o" "$T/m9.$1.o"; cp "$T/m9.e" "$T/m9.$1.e"
    _m9n="$(_m9c "$T/m9.e")"; [ "$3" = ts ] && _m9n="${_m9n##* }"
    case " $_m9n " in *" 0 "*) echo "  FAIL  $1 A GROUP 9 BODY NEVER RAN ON THE NEW ROAD ($(_m9c "$T/m9.e")): its rows measured the old road"; fail=1;;
    *) _ofeq "$1 with the witness armed: exit / its stdout and its stderr (the witness lines aside) are what it reads unarmed / marked bodies refused" "$_m9x $(cmp -s "$T/m9.o" "$T/m9b.o" && echo same || echo differs) $(grep -v '^NEWROADCALL ' "$T/m9.e" | cmp -s - "$T/m9b.e" && echo same || echo differs) / $(grep -c 'is marked newRoad' "$T/m9.e" | tr -d ' ')" "$(_xw "$1" $_krx) same same / 0";; esac
done
_ofeq "the fixtures reach what firstLight does not (anti-vacuity): looksByNameT a look asked by name, a name refused, a held form's own default said / lookCopyT tsLookFind more often than its forms are laid out (the climb) / firstLight's own show asks no look" "$([ "$(grep -c 'look=' "$(ip looksByNameT)")" -gt 0 ] && echo asked || echo none) $(grep -c '^REFUSED .* holds no look by that name' "$T/m9.looksByNameT.e" | tr -d ' ') $(grep -c 'it uses its own default' "$T/m9.looksByNameT.o" | tr -d ' ') / $([ "$(grep -c '^NEWROADCALL tsLookFind$' "$T/m9.lookCopyT.e")" -gt "$(grep -c '^NEWROADCALL lookFirst$' "$T/m9.lookCopyT.e")" ] && echo more || echo NOT) / $(sed '/^stop();/q' "$(ip montyNewT)" | grep -c 'look=' | tr -d ' ')" "asked 1 1 / more / 0"
_ofeq "lookFirst holds one for loop, the plain one with the member guard both roads read; setLookByName holds none; tsLookFind's loop is a while; no filtered spelling of either kind in the three (plain for loops: lookFirst setLookByName tsLookFind / the guard's two lines in lookFirst / filtered loops in the three)" "$(for _m9b in lookFirst setLookByName tsLookFind; do _mgBody incant/utilities $_m9b | grep -c '^ *for [A-Za-z]* in [^;]*;$' | tr -d ' '; done | xargs) / $(_mgBody incant/utilities lookFirst | grep -c -E '^ *(lfM := \*grup\.isMembeR;|if \*lfM == 0; +continue;)$' | tr -d ' ') / $(for _m9b in lookFirst setLookByName tsLookFind; do _mgBody incant/utilities $_m9b; done | grep -c -E '; (members|attributes)$|^ *for (members|attributes) ' | tr -d ' ')" "1 0 0 / 2 / 0"
echo "-- full monty step 3, group 10: the picks -- cardsPick, cpBars, cpCards, selectionPick, describePick, popupEachOn on the new road (montyNewT, montyStartOnlyT; five fixtures for the paths firstLight never reaches)."
#  GO 1 (Clay, 2026-12-07 morning; Tony's ruling of 2026-12-05 16:18, "group 10 first"; SEQ 849, assigned by Clod). The picks: setFrame calls
#  cardsPick, selectionPick, describePick and popupEachOn on every laid-out copy, and cardsPick calls cpBars and cpCards, which call
#  themselves down the copy. All six live in incant/utilities, so each is marked there: a bare newRoad on its definition.
#  Counts in show(firstLight): cardsPick 2, cpBars 7, cpCards 7, selectionPick 2, describePick 2, popupEachOn 2, the same in tester's shape.
#  Thirty-eight are marked: thirty in utilities, eight at kantGrammar's foot.
#  BEFORE MARKING (read from the text, then measured): no bare accessor in the six (each accessor has a name before its dot: *grup.listLengtH,
#  selections.listLengtH, argument.taG, popupTargets.listLengtH). No call through a holder: every call is to an action by name (cpBar, cpOne,
#  spFind, spPaint, dpFind, pourEntryFind, and cpBars / cpCards calling themselves). Subscripts: on grup and on := locals with the star
#  (*grup["tabs"], *spField["fill"], *peoE["each"]); on the two declared holders lkLook and lkBase, with the star (*lkLook["selectFill"]);
#  and on four declared lists that are no holders, without one (selections[slTop], describedNames[slTop], popupTargets[slTop],
#  registries[...]). Nothing needed a cure.
#  THE LOOPS, two: cpBars' and cpCards' "for grup in argument; members" are respelled as a plain loop with a guard, cbM := *grup.isMembeR;
#  if *cbM == 0; continue; (ccM in cpCards) -- 7b's spelling for a body both roads read. The other four hold no loop.
#  HOW A ROW REACHES A BODY: none of the six is called by a click. setFrame calls them at EVERY layout; a click only changes what a layout
#  then finds (the tab a bar holds, the form's entry in selections, its entry in popupTargets) and asks for a new layout. So three shapes
#  reach the same call: a show with nothing clicked (firstLight, cardsT), a mock click (click(field) / clickShow: tabClickT, windowSelectT)
#  and a click from a point (windowClick: windowSelectT, windowDescribeT, popupAttrT). windowSelectT does both kinds of click in one run.
#  THE TWINS, the 7a way: each takes the mark off utilities' own body before the first show, so the same text is read on the old road.
#  WHAT firstLight NEVER REACHES (it has no tab bar, no selection and no popup, so the two walks find nothing and the other three leave
#  early), and the fixture that reads it on the new road: a bar's selected tab, its card shown, the three tab refusals (cardsT); a tab
#  clicked (tabClickT); a field selected and outlined, the help box describing it (windowSelectT, windowDescribeT); a popup opened on a
#  poured row told its each (popupAttrT). Each is pinned by its own rows above, read on the old road before the mark and unmoved with it;
#  here each is shown to have gone through the new-road reader.
#  MEASURED, not a row (2026-12-07): all 135 fixtures this script names that exist under incant/pop, run before the six marks and after,
#  write the same stdout and stderr (the witness lines aside) and the same exit, but for montyJitT and montyJitTwiceT, whose compileIR
#  lines gain the six names; 112 of them reach all six.
#  H7 (selectionPick's mark taken off in utilities, committed file, measured; selectionPick because its text has no respelled loop, so the
#  mark is the one variable): see the commit message for the rows that fail by name.
_m10names="cardsPick cpBars cpCards selectionPick describePick popupEachOn"
_m10c () { for _m10n in $_m10names; do grep -c "^NEWROADCALL $_m10n\$" "$1" | tr -d ' '; done | xargs; }
_mgRun montyNewT
_m10New="$(_m10c "$T/mg.e")"
case " $_m10New " in *" 0 "*) echo "  FAIL  montyNewT (group 10) A BODY NEVER RAN ON THE NEW ROAD ($_m10names = $_m10New): this run measured the old road"; fail=1;;
*) _ofeq "montyNewT (group 10) exit / sentinel / stderr lines that are not the witness / calls through the new-road reader: $_m10names / the PDF is the one group 1's rows read" "$_mgx $_mgSent $_mgNoise / $_m10New / $([ "$_mgPdf" = "$_mgNewPdf" ] && [ "$_mgPdf" != none ] && echo same || echo differs)" "0 1 0 / 2 7 7 2 2 2 / same";; esac
_mgRun montyStartOnlyT
_ofeq "montyStartOnlyT (group 10) TESTER'S SHAPE: utilities loads after kantGrammar, so all six are new road here too / the PDF = montyNewT's" "$(_m10c "$T/mg.e") / $([ "$_mgPdf" = "$_mgNewPdf" ] && [ "$_mgPdf" != none ] && echo same || echo differs)" "2 7 7 2 2 2 / same"
#  the paths firstLight never reaches. <fixture> <alarm>; every one must reach all six through the new-road reader
for _mgB in "cardsT 60" "tabClickT 60" "windowSelectT 120" "windowDescribeT 120" "popupAttrT 120"; do
    set -- $_mgB
    INCANT_NOVIEW=1 perl -e 'alarm '"$2"'; exec @ARGV' "$B" "$(ip "$1")" > "$T/m10b.o" 2> "$T/m10b.e"
    INCANT_NEWROAD_CALLS=1 INCANT_NOVIEW=1 perl -e 'alarm '"$2"'; exec @ARGV' "$B" "$(ip "$1")" > "$T/m10.o" 2> "$T/m10.e"; _m10x=$?
    cp "$T/m10.o" "$T/m10.$1.o"; cp "$T/m10.e" "$T/m10.$1.e"
    case " $(_m10c "$T/m10.e") " in *" 0 "*) echo "  FAIL  $1 A GROUP 10 BODY NEVER RAN ON THE NEW ROAD ($(_m10c "$T/m10.e")): its rows measured the old road"; fail=1;;
    *) _ofeq "$1 with the witness armed: exit / its stdout and its stderr (the witness lines aside) are what it reads unarmed / marked bodies refused" "$_m10x $(cmp -s "$T/m10.o" "$T/m10b.o" && echo same || echo differs) $(grep -v '^NEWROADCALL ' "$T/m10.e" | cmp -s - "$T/m10b.e" && echo same || echo differs) / $(grep -c 'is marked newRoad' "$T/m10.e" | tr -d ' ')" "$(_xw "$1" $_krx) same same / 0";; esac
done
_ofeq "the fixtures reach what firstLight does not (anti-vacuity): cardsT a tab bar, the three tab refusals said / tabClickT a mock click (clickShow) / windowSelectT a mock click and a click from a point in one run, the help box describing the selected field / windowDescribeT clicks from a point, described / popupAttrT a popup told its each, twice / firstLight names no tabs, cards or describe" "$([ "$(grep -c 'tabs:=' "$(ip cardsT)")" -gt 0 ] && echo bar || echo none) $(grep -c '^REFUSED .* -- the tab' "$T/m10.cardsT.e" | tr -d ' ') / $([ "$(sed '/^stop();/q' "$(ip tabClickT)" | grep -c 'clickShow(')" -gt 0 ] && echo mock || echo none) / $([ "$(sed '/^stop();/q' "$(ip windowSelectT)" | grep -c '[^A-Za-z]click(')" -gt 0 ] && echo mock || echo none) $([ "$(sed '/^stop();/q' "$(ip windowSelectT)" | grep -c 'windowClick(')" -gt 0 ] && echo point || echo none) $([ "$(grep -c '^=== describe .* shows the description of' "$T/m10.windowSelectT.o")" -gt 0 ] && echo described || echo none) / $([ "$(sed '/^stop();/q' "$(ip windowDescribeT)" | grep -c 'windowClick(')" -gt 0 ] && echo point || echo none) $([ "$(grep -c '^=== describe .* shows the description of' "$T/m10.windowDescribeT.o")" -gt 0 ] && echo described || echo none) / $(grep -c "^PQ-EACH the popup's each is pq" "$T/m10.popupAttrT.o" | tr -d ' ') / $(grep -c 'tabs:=\|cards\|describe' IncantForms/Windows/firstLight | tr -d ' ')" "bar 3 / mock / mock point described / point described / 2 / 0"
_ofeq "cpBars and cpCards hold one for loop each, the plain one with the member guard both roads read; the other four hold none; no filtered spelling of either kind in the six (plain for loops: $_m10names / the guard's two lines in cpBars, in cpCards / filtered loops in the six)" "$(for _m10b in $_m10names; do _mgBody incant/utilities $_m10b | grep -c '^ *for [A-Za-z]* in [^;]*;$' | tr -d ' '; done | xargs) / $(_mgBody incant/utilities cpBars | grep -c -E '^ *(cbM := \*grup\.isMembeR;|if \*cbM == 0; +continue;)$' | tr -d ' ') $(_mgBody incant/utilities cpCards | grep -c -E '^ *(ccM := \*grup\.isMembeR;|if \*ccM == 0; +continue;)$' | tr -d ' ') / $(for _m10b in $_m10names; do _mgBody incant/utilities $_m10b; done | grep -c -E '; (members|attributes)$|^ *for (members|attributes) ' | tr -d ' ')" "0 1 1 0 0 0 / 2 2 / 0"
echo "-- full monty step 3, group 11, the last two: drawOver, showPathRoot on the new road (montyNewT, montyStartOnlyT; two fixtures for the arms firstLight never takes)."
#  GO 1 (Clay, 2026-12-09 09:45; Tony: "yes", 09:40; SEQ 853, assigned by Clod). The last two of the 39. Both live in incant/utilities, so each
#  is marked there: a bare newRoad on its definition. Forty are marked: thirty-two in utilities, eight at kantGrammar's foot.
#  Counts in show(firstLight): drawOver 7, showPathRoot 1, the recon's numbers (docs/fullMontyRecon.md), the same in tester's shape.
#  BEFORE MARKING (read from the text, then measured): neither holds a loop, a bare accessor or a call through a holder. drawOver is one
#  line, a subscript on argument with no star (argument["outlineOver"]) and a call by name (drawBorder). showPathRoot: two string
#  expressions, a := from a subscript on a declared field (environment["root"]), a compare of a string, and a dotted write
#  (showPath.path = string $...$). NOTHING WAS RESPELLED and nothing needed a cure.
#  THE TWINS, the 7a way: each takes the mark off utilities' own body before the first show, so the same text is read on the old road.
#  WHAT firstLight NEVER TAKES, and the fixture that reads it on the new road: drawOver's test true, the border drawn again over a held
#  form (windowClimbT, row C-3o above, by pixel); showPathRoot with a root that is not "." (envT's root page: "elsewhere/IncantForms/PDF/output.pdf",
#  pinned here for the first time, and the path as written when root is "." again).
#  MEASURED, not a row (2026-12-09): all 146 fixtures this script names that exist under incant/pop, run before the two marks and after,
#  write the same stdout and stderr (the witness lines aside) and the same exit, but for montyJitT and montyJitTwiceT, whose compileIR
#  lines gain the two names; 77 of them reach both.
#  H7 (drawOver's mark taken off in utilities, committed file, measured): see the commit message for the rows that fail by name.
_m11names="drawOver showPathRoot"
_m11c () { for _m11n in $_m11names; do grep -c "^NEWROADCALL $_m11n\$" "$1" | tr -d ' '; done | xargs; }
_mgRun montyNewT
_m11New="$(_m11c "$T/mg.e")"
case " $_m11New " in *" 0 "*) echo "  FAIL  montyNewT (group 11) A BODY NEVER RAN ON THE NEW ROAD ($_m11names = $_m11New): this run measured the old road"; fail=1;;
*) _ofeq "montyNewT (group 11) exit / sentinel / stderr lines that are not the witness / calls through the new-road reader: $_m11names / the PDF is the one group 1's rows read" "$_mgx $_mgSent $_mgNoise / $_m11New / $([ "$_mgPdf" = "$_mgNewPdf" ] && [ "$_mgPdf" != none ] && echo same || echo differs)" "0 1 0 / 7 1 / same";; esac
_mgRun montyStartOnlyT
_ofeq "montyStartOnlyT (group 11) TESTER'S SHAPE: utilities loads after kantGrammar, so both are new road here too / the PDF = montyNewT's" "$(_m11c "$T/mg.e") / $([ "$_mgPdf" = "$_mgNewPdf" ] && [ "$_mgPdf" != none ] && echo same || echo differs)" "7 1 / same"
#  the arms firstLight never takes. <fixture> <alarm>; each must reach both through the new-road reader
for _mgB in "windowClimbT 120" "envT 60"; do
    set -- $_mgB
    rm -f "$T/m11.keep"; [ -f "$_mgOut" ] && mv "$_mgOut" "$T/m11.keep"
    INCANT_NOVIEW=1 perl -e 'alarm '"$2"'; exec @ARGV' "$B" "$(ip "$1")" > "$T/m11b.o" 2> "$T/m11b.e"
    INCANT_NEWROAD_CALLS=1 INCANT_NOVIEW=1 perl -e 'alarm '"$2"'; exec @ARGV' "$B" "$(ip "$1")" > "$T/m11.o" 2> "$T/m11.e"; _m11x=$?
    rm -f "$_mgOut"; [ -f "$T/m11.keep" ] && mv "$T/m11.keep" "$_mgOut"
    cp "$T/m11.o" "$T/m11.$1.o"; cp "$T/m11.e" "$T/m11.$1.e"
    case " $(_m11c "$T/m11.e") " in *" 0 "*) echo "  FAIL  $1 A GROUP 11 BODY NEVER RAN ON THE NEW ROAD ($(_m11c "$T/m11.e")): its rows measured the old road"; fail=1;;
    *) _ofeq "$1 with the witness armed: exit / its stdout and its stderr (the witness lines aside) are what it reads unarmed / marked bodies refused" "$_m11x $(cmp -s "$T/m11.o" "$T/m11b.o" && echo same || echo differs) $(grep -v '^NEWROADCALL ' "$T/m11.e" | cmp -s - "$T/m11b.e" && echo same || echo differs) / $(grep -c 'is marked newRoad' "$T/m11.e" | tr -d ' ')" "$(_xw "$1" envT $_krx) same same / 0";; esac
done
_ofeq "the two fixtures reach what firstLight does not (anti-vacuity): windowClimbT a field marked outlineOver, so drawOver's test is true and drawBorder is called more often than drawFill (new-road calls) / envT showPathRoot under root elsewhere, then under root . again" "$([ "$(grep -c '^NEWROADCALL drawBorder$' "$T/m11.windowClimbT.e")" -gt "$(grep -c '^NEWROADCALL drawFill$' "$T/m11.windowClimbT.e")" ] && echo more || echo NOTMORE) / $(awk '/^EN PAGE root/{p=1; next} /^EN PAGE end/{p=0} p {print $2}' "$T/m11.envT.o" | xargs)" "more / elsewhere/IncantForms/PDF/output.pdf IncantForms/PDF/output.pdf"
_ofeq "neither body holds a loop or a filtered spelling (for loops: $_m11names / filtered loops in the two)" "$(for _m11b in $_m11names; do _mgBody incant/utilities $_m11b | grep -c '^ *for ' | tr -d ' '; done | xargs) / $(for _m11b in $_m11names; do _mgBody incant/utilities $_m11b; done | grep -c -E '; (members|attributes)$|^ *for (members|attributes) ' | tr -d ' ')" "0 0 / 0"
echo "-- kantGrammar on its own grammar, step 4: a show with pass two switched on (montyPassTwoT, montyPassTwoStartT; SEQ 883)."
#  ⚑ pROPERTIEs' kgPassTwo = 1; before utilities loads: kantGrammar's foot includes incant/kantPassTwo and its 23 action bodies run from the
#  chains kantGrammar built for them (pop.sh's kgPassTwoT rows are the proof). Here: firstLight shown that way draws the same PDF, byte for
#  byte, as with the switch off, in both shapes. The witness names kantGrammar's own bodies only when the switch is on (montyNewT's run reads
#  none: its 39 names are all form bodies), so "own" below cannot pass on a run that measured pass one.
_p2Own () { grep -cE '^NEWROADCALL (EXPRESSIOn|makeInstruct|makePrint|XPRESs|INVOKEr|BLOCk|STARt)$' "$1" | sed 's/^[1-9][0-9]*$/some/'; }
_mgRun montyNewT
#  RE-PINNED BY SENTENCE, THE FLIP (SEQ 889; ruling c): kgPassTwo ships on, so montyNewT is no longer a switch-off sibling and its witness names
#  kantGrammar's own bodies too: 0 -> some. The switch-off reading lives in pop.sh (kgSwapT OFF, THE WAY BACK: 0 of the 23).
_ofeq "montyPassTwoT montyNewT, the default (pass two on since the flip): kantGrammar's own bodies named by the witness" "$(_p2Own "$T/mg.e")" "some"
_mgRun montyPassTwoT
_ofeq "montyPassTwoT show(firstLight) with pass two on: exit / sentinel / stderr noise / drawFill, drawBorder, drawImage calls / kantGrammar's own bodies ran from new-road chains / the PDF = montyNewT's, byte for byte" "$_mgx $_mgSent $_mgNoise / $_mgCounts / $(_p2Own "$T/mg.e") / $([ "$_mgPdf" = "$_mgNewPdf" ] && [ "$_mgPdf" != none ] && echo same || echo "differs $_mgPdf / $_mgNewPdf")" "0 1 0 / 16 16 16 / some / same"
_mgRun montyPassTwoStartT
_ofeq "montyPassTwoStartT tester's shape (Start(); the switch; show(firstLight);): exit / sentinel / stderr noise / draw calls / kantGrammar's own bodies ran / the PDF = montyNewT's" "$_mgx $_mgSent $_mgNoise / $_mgCounts / $(_p2Own "$T/mg.e") / $([ "$_mgPdf" = "$_mgNewPdf" ] && [ "$_mgPdf" != none ] && echo same || echo "differs $_mgPdf / $_mgNewPdf")" "0 1 0 / 16 16 16 / some / same"

echo "-- full monty step 4: the kant jitter at the reader's door (montyJitT, montyJitStartT, jitDoorNoJitterT, jitDoorPrintT, jitWarmT)."
#  GO 1 (Clay, 2026-12-01; ruled by Tony 2026-12-03 09:13 on SEQ 830's stop; SEQ 831, assigned by Clod). THE DOOR is processCode's jitDoor
#  (GroupActions.rtn): a body marked newRoad, just read on kantGrammar, is handed to KantJitter's krResolve and kwCompile when pROPERTIEs'
#  kantJit is 1. THE SWITCH is per process, 0 as shipped: every row above this section runs with it off, and a compile would show there as a
#  stderr line that is not the witness. utilities includes incant/kantJitter when the switch is on as it loads.
#  FIRST, kant only: (i) the callee cure, krCallee -- the kind pass's walks never hand on a call's callee (measured SEQ 830: searchRestore ran,
#  the search list was wrecked; on show the walk ran an include, exit 2); (ii) kantJitter binds its own bodies at its foot (jitWarmT);
#  (iii) the switch on with kantJitter not loaded refuses by name (jitDoorNoJitterT).
#  ONE MORE LINE OF C++ (resolveName, ownerNamesItself): compileIn could not build a body that calls itself (krEmit: "Tried to add krEmit
#  to itself", exit 139), which the foot's warm-up needs.
#  THE NOTES (the buy, Tony 2026-12-03 09:48): the door's compiles print compileIR's "=== compileIR: kw_<name> COMPILED ===" line only while
#  KantJitter's notes are on (jitNotes()); off, as shipped, a run with kantJit on leaves stderr empty (seal 531's ruling for tester, kept).
#  montyJitT turns the notes on and is the "line per body" side; montyJitStartT leaves them off and is the "stderr empty" side. A compile
#  called by hand (kwCompile, compileIR in a fixture) prints as it always did: the fleet's rows that read those lines did not move.
#  NOT PINNED: the statement table (native / testOP per body) and the fallbacks by kind -- genLadder/montyStep4.sh prints them from montyJitT.
#  H7s, each on the committed files, measured 2026-12-03: see the report in the commit message.
_mgRun montyJitT; cp "$T/mg.e" "$T/mj.e"
_ofeq "montyJitT exit / sentinel / stderr lines that are no MJ line, no compileIR line and no witness line" "$_mgx $_mgSent $(grep -vc '^MJ \|^=== compileIR: kw_[A-Za-z]* COMPILED\|^NEWROADCALL ' "$T/mj.e" | tr -d ' ')" "0 1 0"
_ofeq "montyJitT ROW 1: firstLight's PDF with the forty marked bodies one show reaches compiled = montyNewT's (the door off), byte for byte" "$([ "$_mgPdf" = "$_mgNewPdf" ] && [ "$_mgPdf" != none ] && echo same || echo "differs $_mgPdf / $_mgNewPdf")" "same"
#  re-pinned by sentence, group 7c (SEQ 833): showFinish is marked and one show reaches it, so montyJitT compiles twenty-five; showNow needs a second show (montyJitTwiceT, below)
#  re-pinned by sentence, group 9 (SEQ 841): setLookByName, lookFirst and tsLookFind are marked and one show reaches all three, so thirty-one; tester's shape twenty-eight; two shows thirty-two
#  re-pinned by sentence, group 8 (SEQ 838): pourPlan, pourContrast and fitHeight are marked and one show reaches all three, so twenty-eight; tester's shape twenty-five; two shows twenty-nine
#  re-pinned by sentence, group 10 (SEQ 849): the six picks are marked and one show reaches all six, so thirty-seven; tester's shape thirty-four; two shows thirty-eight
#  re-pinned by sentence, group 11 (SEQ 853): drawOver and showPathRoot are marked and one show reaches both, so thirty-nine; tester's shape thirty-six; two shows forty
#  re-pinned by sentence, form-path (2026-12-22, Clay's GO 1 of 15:45): drawPath is in utilities, so marked by the say, and the walk calls it for every field, so forty; tester's shape thirty-seven; two shows forty-one. pathWalk and pathTake are not reached: firstLight names no shape.
_mjWant="cardsPick cpBars cpCards describePick drawBorder drawFill drawImage drawKids drawOver drawPath drawText drawWalk fillDownAcross fitHeight frameMembers frameWhole lookFirst mergeStyles placeForm popupEachOn pourContrast pourPlan redrawForm resolveLook selectionPick setFrame setLook setLookByName show showAddRegs showCheckFiles showFinish showForm showLoadFiles showPathRoot showSearch showStage tsBoxWarn tsLookFind typesetRuns"
_mjNames () { grep -o '^=== compileIR: kw_[A-Za-z]* COMPILED' "$1" | sed 's/^=== compileIR: kw_//; s/ COMPILED//' | sort | xargs; }
if [ "$(grep -c '^=== compileIR: kw_' "$T/mj.e" | tr -d ' ')" = "0" ]; then echo "  FAIL  montyJitT NOTHING WAS COMPILED (0 compileIR lines): this run measured the door switched off"; fail=1
else _ofeq "montyJitT NOTES ON: the door says one compileIR line per body, exactly the forty marked bodies one show reaches, by name" "$(_mjNames "$T/mj.e")" "$_mjWant"; fi
_ofeq "montyJitT each of the forty carries the KanT mark after the show / bodies whose compiled function ran no statement" "$(grep -c '^MJ BODY [A-Za-z]* compiled 1 ' "$T/mj.e" | tr -d ' ') / $(grep '^MJ BODY ' "$T/mj.e" | awk '$7 + 0 < 1' | wc -l | tr -d ' ')" "40 / 0"
#  re-pinned by sentence, group 11 (SEQ 853): showPathRoot is marked, compiled, and its name begins with show, so the count this row reads is nine
_ofeq "montyJitT the nine show bodies one show reaches are among them (the callee cure: the kind pass walked show's calls and ran none)" "$(grep -c '^MJ BODY show[A-Za-z]* compiled 1 ' "$T/mj.e" | tr -d ' ') $(grep -c 'does not contain a list\|nothing to call' "$T/mj.e" | tr -d ' ')" "9 0"
#  RE-PINNED BY SENTENCE, THE FLIP (SEQ 889; Tony's ruling c of 2026-12-15 10:19): the witness line is printed by the new-road reader, and with
#  kgPassTwo on kantGrammar's own bodies go through it. So the pin is "more than 0" (chanT's shape), not an exact count -- and, beside it, the
#  claim the row was written for, sharper: no line names a body the kant jitter compiled.
_mjOwn () { _mjo=$(grep -c '^NEWROADCALL ' "$1" | tr -d ' '); [ "$_mjo" -gt 0 ] && echo "more than 0" || echo 0; }
_mjForm () { grep '^NEWROADCALL ' "$1" | awk '{print $2}' | sort -u | grep -c -x -F "$(echo $2 | tr ' ' '\n')" | tr -d ' '; }
_ofeq "montyJitT no compiled body went through the chain walk: witness lines naming one of the forty / witness lines at all (kantGrammar's own bodies)" "$(_mjForm "$T/mj.e" "$_mjWant") / $(_mjOwn "$T/mj.e")" "0 / more than 0"
_mgRun montyJitStartT; cp "$T/mg.e" "$T/mjs.e"
cp "$T/mg.o" "$T/mjs.o"
_ofeq "montyJitStartT (tester's shape) NOTES OFF: exit / sentinel / stderr lines that are not the witness -- stderr is empty with kantJit on" "$_mgx $_mgSent $(grep -vc '^NEWROADCALL ' "$T/mjs.e" | tr -d ' ')" "0 1 0"
_ofeq "montyJitStartT ROW 1 in tester's shape: the PDF = montyNewT's, byte for byte" "$([ "$_mgPdf" = "$_mgNewPdf" ] && [ "$_mgPdf" != none ] && echo same || echo "differs $_mgPdf / $_mgNewPdf")" "same"
_ofeq "montyJitStartT thirty-seven carry the KanT mark after the show: the forty less the bootstrap three" "$(grep '^MJS [A-Za-z]* compiled 1' "$T/mjs.o" | awk '{print $2}' | sort | xargs)" "$(echo $_mjWant | tr ' ' '\n' | grep -v -x -e show -e showCheckFiles -e showLoadFiles | xargs)"
_ofeq "montyJitStartT the bootstrap three are not compiled (show, showCheckFiles, showLoadFiles: old road in this shape)" "$(grep '^MJS [A-Za-z]* compiled 0' "$T/mjs.o" | awk '{print $2}' | sort | xargs)" "show showCheckFiles showLoadFiles"
_ofeq "montyJitStartT the bootstrap three still go through the old reader, and no compiled body through the chain walk: witness lines naming one of the forty / witness lines at all" "$(_mjForm "$T/mjs.e" "$_mjWant") / $(_mjOwn "$T/mjs.e")" "0 / more than 0"
#  group 7c with the door on: a show done twice, so showNow is built and handed to the jitter too. All twenty-six compile.
_mgRun montyJitTwiceT; cp "$T/mg.e" "$T/mj2.e"
_ofeq "montyJitTwiceT (group 7c, kantJit on, two shows) exit / sentinel / stderr lines that are no MJ line, no compileIR line and no witness line / the PDF = montyNewT's (the door off), byte for byte" "$_mgx $_mgSent $(grep -vc '^MJ \|^=== compileIR: kw_[A-Za-z]* COMPILED\|^NEWROADCALL ' "$T/mj2.e" | tr -d ' ') / $([ "$_mgPdf" = "$_mgNewPdf" ] && [ "$_mgPdf" != none ] && echo same || echo "differs $_mgPdf / $_mgNewPdf")" "0 1 0 / same"
if [ "$(grep -c '^=== compileIR: kw_showNow COMPILED' "$T/mj2.e" | tr -d ' ')" = "0" ]; then echo "  FAIL  montyJitTwiceT showNow WAS NOT COMPILED (no compileIR line for it): this run measured the door switched off, or a show that never reached showNow"; fail=1
else _ofeq "montyJitTwiceT all forty-one marked bodies compile, by name: montyJitT's forty and showNow / none refused by the door" "$(_mjNames "$T/mj2.e")" "$(echo $_mjWant showNow | tr ' ' '\n' | sort | xargs)"; fi
_ofeq "montyJitTwiceT showFinish and showNow carry the KanT mark and each compiled function ran statements (more than 0) / witness lines naming a compiled body, witness lines at all / compiles refused" "$(grep '^MJ BODY showFinish \|^MJ BODY showNow ' "$T/mj2.e" | awk '{printf "%s %s %s ", $3, $5, ($7 + 0 > 0) ? "ran" : "NEVER"}')/ $(_mjForm "$T/mj2.e" "$_mjWant showNow") $(_mjOwn "$T/mj2.e") / $(grep -c 'REFUSED' "$T/mj2.e" | tr -d ' ')" "showFinish 1 ran showNow 1 ran / 0 more than 0 / 0"
_mgRun jitDoorNoJitterT
_ofeq "jitDoorNoJitterT the switch on with kantJitter not loaded: exit / sentinel / refused by name / compiled / a PDF written" "$_mgx $(grep -c '^MONTY SENTINEL' "$T/mg.o" | tr -d ' ') / $(grep -c '^REFUSED show -- is marked newRoad and kantJit is on, and incant/kantJitter is not loaded; its body is not compiled' "$T/mg.e" | tr -d ' ') / $(grep -c 'compileIR' "$T/mg.e" | tr -d ' ') / $_mgPdf" "4 1 / 1 / 0 / none"
INCANT_NOVIEW=1 perl -e 'alarm 60; exec @ARGV' "$B" "$(ip jitDoorPrintT)" > "$T/jp.o" 2> "$T/jp.e"; _jpx=$?
_ofeq "jitDoorPrintT a marked body first built while print is redirected: exit / sentinel / compiled there, and said nothing (notes off) / the buffer holds all three lines / none reached stdout" "$_jpx $(grep -c '^JP SENTINEL' "$T/jp.o" | tr -d ' ') / $(grep -c '^JP compiled 1' "$T/jp.e" | tr -d ' ') $(grep -c 'compileIR' "$T/jp.e" | tr -d ' ') / $(sed -n '/^JP BUFFER HOLDS/,/\]/p' "$T/jp.e" | tr -s ' \n' ' ' | sed 's/ *$//') / $(grep -c '^JP before\|^JP inside\|^JP after' "$T/jp.o" | tr -d ' ')" "0 1 / 1 0 / JP BUFFER HOLDS [ JP before JP inside 3 JP after ] / 0"
INCANT_NOVIEW=1 perl -e 'alarm 60; exec @ARGV' "$B" "$(ip jitWarmT)" > "$T/jw.o" 2> "$T/jw.e"; _jwx=$?
_ofeq "jitWarmT exit / sentinel / stderr lines" "$_jwx $(grep -c '^JITWARMT SENTINEL' "$T/jw.e" | tr -d ' ') $(grep -c . "$T/jw.e" | tr -d ' ')" "0 1 5"
_ofeq "jitWarmT JW-1 lastREF is as the foot found it: before the include / after / after a second include" "$(grep '^LASTREF JW-' "$T/jw.e" | awk '{print $3}' | xargs)" "(null) (null) (null)"
_jwCoded=$(sed -n '/^define$/,/^bail();$/p' incant/kantJitter | grep -c '^    [A-Za-z0-9]* code={')
_ofeq "jitWarmT JW-2 every KantJitter action that carries code is built once the file is loaded (coded = the file's own count, $_jwCoded / built)" "$(grep '^JW-2 ' "$T/jw.e" | xargs)" "JW-2 coded $_jwCoded built $_jwCoded"
_ofeq "the switch ships off: pROPERTIEs' kantJit=0 in incant/setup / utilities includes kantJitter only under it" "$(grep -c '^    kantJit=0;' incant/setup | tr -d ' ') / $(grep -c '^if kantJit == 1;    include(kantJitter);$' incant/utilities | tr -d ' ') $(grep -c '^include(kantJitter);' incant/utilities | tr -d ' ')" "1 / 1 0"
#  layInstanceT SEQ 899 (setFrame stroke 1, 2026-12-16): setFrame lays out an instance, not a deep copy. Every field keeps a spec property holding the field of
#  the definition it came from; the definition is not written. The 55 is put on the definition's template AFTER the layout, so a spec that led to the laid row, or to a copy, reads 20.
run2 layInstanceT "$T/li.o" "$T/li.e"; check "layInstanceT runs" 0 $?
sentinel "layInstanceT sentinel" "$T/li.e" "LAYINSTANCE SENTINEL"
_liL () { grep "^LI $1" "$T/li.e" | sed 's/^LI //; s/ *$//' | tr '\n' '|'; }
_ofeq "layInstanceT spec: the top, its member, the member's member, three repeated rows, an instance of an instance" "$(_liL '[A-Za-z]* comes from')" "ligForm comes from ligForm|ligRow comes from ligRow|ligCell comes from ligCell|ligRep comes from ligRep|ligRep comes from ligRep|ligRep comes from ligRep|ligForm comes from ligForm|"
_ofeq "layInstanceT the definition is not written: a height on the instance / what setFrame's copy and the definition list" "$(_liL height)$(_liL 'the laid')" "height written on the instance 77 the definition 20|the laid copy lists 10 the definition 6|"
_ofeq "layInstanceT a laid row's spec is the definition's own template, not a copy of it" "$(_liL 'a laid row')" "$(for _i in 1 2 3; do printf "a laid row's own height 20 its spec's, the definition now at 55 55|"; done)"
#  layOrderT SEQ 904 (setFrame stroke 2, 2026-12-17): resolve, then measure, then place. The wanted values are worked out by hand in the fixture's foot.
#  H7 (the fixture on utilities as it was before the stroke): 792 for both styled forms, loGaps 60, loOpen 6, and every row outlined by one click.
run2 layOrderT "$T/lo.o" "$T/lo.e"; check "layOrderT runs" 0 $?
sentinel "layOrderT sentinel" "$T/lo.e" "LAYORDER SENTINEL"
_loL () { grep "^LO $1" "$T/lo.o" | sed 's/^LO //; s/ *$//' | tr '\n' '|'; }
_ofeq "layOrderT height=fit, four rows of 18: on the row, merged, by style:= / six rows, on the row, by style:= / the row's own 20 over the style's 18, four and six" "$(_loL height | tr '|' '\n' | sed -n 1,7p | awk '{printf "%s ", $3}' | sed 's/ $//')" "72 72 72 108 108 80 120"
_ofeq "layOrderT gaps and margins of the poured field count / style:=each, a style an entry / no row height at all takes the cap, said by name" "$(_loL height | tr '|' '\n' | sed -n 8,10p | awk '{printf "%s ", $3}' | sed 's/ $//') $(grep -c 'loOpen names height=fit and 1 of its members name no height' "$T/lo.e" | tr -d ' ')" "138 52 792 1"
_ofeq "layOrderT fill:=each, on the cell and through a style" "$(_loL fills)" "fills loA loA|fills loB loB|fills loC loC|fills loD loD|"
_ofeq "layOrderT a click outlines the one field clicked: a written row's cell, a counted row's, a nested pour's, a held form's, a derived row's (name x y; every outlined field of the five layouts)" "$(grep '^LO clicked .* border 2 *$' "$T/lo.o" | awk '{printf "%s %s %s|", $3, $4, $5}')" "loCell 0 36|loCell 0 30|loCell 0 20|loCell 0 60|pourWhat 220 48|"
_ofeq "layOrderT laid out again after the click = a fresh layout with that selection (fields that differ / fields read, more than 40)" "$(grep '^LO clicked' "$T/lo.o" | sed 's/^LO clicked//' > "$T/lo.c"; grep '^LO fresh' "$T/lo.o" | sed 's/^LO fresh//' | diff "$T/lo.c" - | grep -c '^[<>]' | tr -d ' ') $([ "$(wc -l < "$T/lo.c")" -gt 40 ] && echo many || echo few)" "0 many"
#  pourEmptyT SEQ 905 (2026-12-17): an empty pour draws no rows and says nothing; across="*" may pour. Wanted values worked out by hand in its foot.
#  H7 (the fixture on utilities as it was before the stroke): the empty forms keep their template row and refuse, and peAcross is refused.
#  FIXIT kantRefusalExitsZero RETIRED BY MAPPING, 2026-12-21 (Clay's GO 4 of 16:28, item 3; all three strokes of Tony's ruling of 2026-12-20 16:21 are bought).
#  Its two assertions live in the rows below: its exit 4 is this run row's 4, and its line (REFUSED krBody -- its pour holds no registry ... (setFrame)) is
#  peBody's in the stderr row. Its sentinel is pourEmptyT's. Run once more at the retirement: the line, the sentinel, exit 4.
run2 pourEmptyT "$T/pe.o" "$T/pe.e"; check "pourEmptyT runs (exit 4: its two refusals)" 4 $?
sentinel "pourEmptyT sentinel" "$T/pe.e" "POUREMPTY SENTINEL"
_peL () { grep "^PE $1" "$T/pe.e" | sed 's/^PE //; s/ *$//' | tr '\n' '|'; }
_ofeq "pourEmptyT height=fit: an empty registry, a query with matches, one with none, the matches again" "$(_peL 'peList ' | sed 's/ x [^|]*|/|/g; s/peList //g')" "height 60 rows 0|height 98 rows 2|height 60 rows 0|height 98 rows 2|"
_ofeq "pourEmptyT derived rows: an empty registry, then two members" "$(_peL 'peDerived ' | sed 's/ x [^|]*|/|/g')" "peDerived height 200 rows 0|peDerived height 200 rows 2|"
_ofeq "pourEmptyT across=\"*\" pours: three columns in 300" "$(_peL 'peAcross ')" "peAcross height 30 rows 3 x at, 0, 100, 200|"
_ofeq "pourEmptyT the only words on stderr are the two refusals: across with no template, a pour holding no registry (its template row stays) / the definition keeps its template row" "$(grep -v '^PE \|^POUREMPTY' "$T/pe.e" | sed 's/^REFUSED peBody -- //; s/;.*//' | tr '\n' '|') $(_peL 'peNoReg' | sed 's/.*\(rows [0-9]*\).*/\1/') / $(_peL 'the def')" "it pours across and has no template member|its pour holds no registry| rows 1 / the definition holds 1 row|"
#  popupStallT, popupStallWindowT SEQ 899: fixit popupOffscreenStall retired here by mapping: PS-2, PS-3 and its sentinel; PW-2, PW-3 and its sentinel.
#  H7 (copyDeep back in setFrame's one line): both end at exit 139 after the first click.
run2 popupStallWindowT "$T/pw.o" "$T/pw.e"; check "popupStallWindowT runs" 0 $?
sentinel "popupStallWindowT sentinel" "$T/pw.e" "SENTINEL popupStallWindow reached the foot"
_ofeq "popupStallWindowT a popup:= with Utilities searched: the popup opens from the click, then its option fires" "$(grep -c '^=== click tutorialTests tutorialTestPicker opened popup tutorialTestMenu ===' "$T/pw.o" | tr -d ' ') $(grep -c '^=== click tutorialTestMenu openIfTest fired onClick tutorialChooseTest ===' "$T/pw.o" | tr -d ' ')" "1 1"
run2 popupStallT "$T/ps.o" "$T/ps.e"; check "popupStallT runs (its menu has no size, refused by name)" 4 $?
sentinel "popupStallT sentinel" "$T/ps.e" "SENTINEL popupStall reached the foot"
_ofeq "popupStallT both clicks return" "$(grep -c '^PS-[23] ' "$T/ps.e" | tr -d ' ')" "2"
#  ⚑ pathT -- A FORM DRAWS A PATH, stroke 1 (Tony's ruling of 2026-12-22 15:38; Clay's GO 1 of 15:45; branch form-path). A form field names a
#  template with shape:=; the template is written in the drawing fields, in order (HomE X Y UP DowN LefT RighT PercenT FilL StrokE). Kant's
#  pathWalk (utilities) resolves it to page points; the floor's ONE new method, displayPath, replays them, closes, fills and/or strokes.
#  Pixels are read as classes; every white one sits beside a painted one of the same drawing.
#  H7 (run 2026-12-22 on the committed fixture, the two drawPath calls taken out of utilities' walk): PT-1 reads "white white white white white",
#  PT-5 "white white green", and no displayPath line prints.
echo ""
echo "-- a form draws a path (pathT)."
_ptF=$(ip pathT)
perl -e 'alarm 20; exec @ARGV' "$B" "$_ptF" > "$T/pt.o" 2> "$T/pt.e"; _ptx=$?
_ptc () { grep -h "^=== pixelAt $1 " "$T/pt.o" | sed -n "$2,$3p" | sed 's/.*= r\([0-9]*\) g\([0-9]*\) b\([0-9]*\) a\([0-9]*\) ===.*/\1 \2 \3 \4/' | awk '
    { c = "other"
      if ($4 == 0) c = "clear"
      else if ($1 >= 250 && $2 >= 250 && $3 >= 250) c = "white"
      else if ($1 >= 200 && $2 <= 80 && $3 <= 80) c = "red"
      else if ($1 <= 40 && $2 <= 110 && $3 >= 150) c = "blue"
      else if ($1 == 175 && $2 == 211 && $3 == 120) c = "green"
      printf "%s%s", (NR > 1 ? " " : ""), c } END { print "" }'; }
_ptl () { grep -h "^=== displayPath $1 " "$T/pt.o" | sed 's/^=== displayPath [A-Za-z]* //; s/ ===$//'; }
_ofeq "pathT exit (it refuses on purpose) / sentinel" "$_ptx $(grep -c '^PATHT SENTINEL' "$T/pt.e")" "4 1"
_ofeq "pathT PT-1 one filled triangle, percent of the frame: what the floor was handed" "$(_ptl ptField)" "points 3 fill yes stroke no first 50,10 last 10,90"
_ofeq "pathT PT-1 its pixels: centre (50,50), inside low (20,80), corner (5,5), above the tip (50,5), beside it low (5,95)" "$(_ptc ptOne 1 5)" "red red white white white"
_ofeq "pathT PT-2 moves in points from HomE, in a field at (40,40): what the floor was handed" "$(_ptl ptMoved)" "points 4 fill yes stroke no first 40,40 last 40,60"
_ofeq "pathT PT-2 its pixels: inside (50,50), right of it (70,50), below it (50,70), the neighbour field (20,20)" "$(_ptc ptMoves 1 4)" "red white white white"
_ofeq "pathT PT-3 stroked and not filled, half points kept: what the floor was handed" "$(_ptl ptStroked)" "points 3 fill no stroke yes first 10.5,10.5 last 10.5,30.5"
_ofeq "pathT PT-3 its pixels: the closing edge (10,20), inside (15,25), the bottom edge (20,30), outside (25,15)" "$(_ptc ptEdge 1 4)" "blue white blue white"
_ofeq "pathT PT-3b EndPatH leaves the stroke open: handed / the closing edge (10,20), the bottom edge (20,30)" "$(_ptl ptUnclosed) / $(_ptc ptOpen 1 2)" "points 3 fill no stroke open first 10.5,10.5 last 10.5,30.5 / white blue"
_ofeq "pathT PT-4 refused by name, each once: two points / neither FilL nor StrokE / no such colour; nothing drawn (20,20); no displayPath line for the three" "$(grep -c '^REFUSED ptShort -- its path has 2 points; a closed path needs three (displayPath)$' "$T/pt.e") $(grep -c '^REFUSED ptPlain -- its path names neither FilL nor StrokE (displayPath)$' "$T/pt.e") $(grep -c "^REFUSED ptHue -- its path's FilL names no colour that could be realised (displayPath)$" "$T/pt.e") $(_ptc ptWrong 1 1) $(grep -c '^=== displayPath pt\(Short\|Plain\|Hue\) ' "$T/pt.o")" "1 1 1 white 0"
#  PT-6, PT-7: THE POINT RULE (Tony, 2026-12-22 16:17; Clay's GO 1 of 2026-12-23 14:03). An X followed by a Y is one point; otherwise an X or a Y is a
#  point on its own; HomE is a point. H7 is in the templates: on the walk before the rule each gave two points and was refused (no displayPath line).
_ofeq "pathT PT-6 X=10 X=30 Y=30 X=10 is three points, the first X on its own: handed / inside (15,20)" "$(_ptl ptTwoX) / $(_ptc ptCorners 1 1)" "points 3 fill yes stroke no first 10,0 last 10,30 / red"
_ofeq "pathT PT-7 HomE X=30 Y=10 Y=30 is three points, home then (30,10): handed / inside (20,15), below the long edge (10,25)" "$(_ptl ptHomeTwo) / $(_ptc ptCornerH 1 2)" "points 3 fill yes stroke no first 0,0 last 30,30 / red white"
_ofeq "pathT PT-5 a form laid out (the field is 50% of 200) and drawn to a PDF: what the floor was handed" "$(_ptl ptLeft)" "points 3 fill yes stroke no first 50,10 last 10,90"
_ofeq "pathT PT-5 the PDF read back: the triangle's centre (50,50), beside it in the left half (95,50), the right half (150,50); one page" "$(_ptc pdfRead 1 3) $(grep -h '^=== readPDF pdfRead' "$T/pt.o" | sed 's/.*pdfRead //; s/ ===.*//')" "red white green pages 1 size 200x100"

#  ⚑ stampPathT -- THE DRAW FORM'S STAMP AS ONE CLOSED PATH (Tony, 2026-12-22: "it should end up one path, here it is stroke it"; Clay's GO 1 of
#  2026-12-23 14:03; branch stamp-path). IncantForms/Windows/draw's drawPerfs walks PerforatioN once and writes the template drawEdge; the stamp
#  names it with shape:=, filled darkerGray and stroked drawOutline. The form is shown to test.pdf, never to output.pdf. Pixels are read as classes.
#  H7 (run 2026-12-23, the form as it was at 2de09037, the gray cutouts): no displayPath stamp line, so SP-1 reads empty, and SP-2 reads
#  "gray dark gray dark": the cutouts are gray rectangles and stay gray on a green window.
#  RE-PINNED 2026-12-24 (Clay's GO 1 of 10:45; Chati's version of the draw form, branch draw-chati): the form changed, not the engine. The stamp
#  stands one point in (frame margin=1), so the path's first point is 401,849 where it was 400,850 and its last 448.76,849 where it was 448,850;
#  the window is kraft (#BD9868) and the stamp ivory (#FFF7DF) where they were gray and darkerGray. The same four points are read. The classes
#  gray and dark stay in the reader so the 12-23 control above can still be read with it.
echo ""
echo "-- the draw form's stamp is one closed path (stampPathT)."
INCANT_NOVIEW=1 perl -e 'alarm 30; exec @ARGV' "$B" "$(ip stampPathT)" > "$T/sp.o" 2> "$T/sp.e"; _spx=$?
_spc () { grep -h "^=== pixelAt pdfRead " "$T/sp.o" | sed -n "$1,$2p" | sed 's/.*= r\([0-9]*\) g\([0-9]*\) b\([0-9]*\) a\([0-9]*\) ===.*/\1 \2 \3 \4/' | awk '
    { c = "other"
      if ($1 == 214 && $2 == 216 && $3 == 211) c = "gray"
      else if ($1 == 175 && $2 == 188 && $3 == 191) c = "dark"
      else if ($1 == 175 && $2 == 211 && $3 == 120) c = "green"
      else if ($1 == 189 && $2 == 152 && $3 == 104) c = "kraft"
      else if ($1 == 255 && $2 == 247 && $3 == 223) c = "ivory"
      printf "%s%s", (NR > 1 ? " " : ""), c } END { print "" }'; }
_ofeq "stampPathT exit / sentinel / shown to test.pdf twice, never to output.pdf" "$_spx $(grep -c '^STAMPPATHT SENTINEL' "$T/sp.e") $(grep -c '^=== show draw to /tmp/incantTest.pdf ===' "$T/sp.o") $(grep -c 'output.pdf' "$T/sp.o")" "0 1 2 0"
_ofeq "stampPathT SP-1 the path handed to the floor, each show: 86 points from the lower left, filled and stroked" "$(grep -h '^=== displayPath stamp ' "$T/sp.o" | sed 's/^=== displayPath stamp //; s/ ===$//' | tr '\n' '|')" "points 86 fill yes stroke yes first 401,849 last 448.76,849|points 86 fill yes stroke yes first 401,849 last 448.76,849|"
_ofeq "stampPathT SP-1 on the kraft window: a left bite (4,406), the edge beside it (4,370), a top bite (200,52), the top right run (370,56)" "$(_spc 1 4)" "kraft ivory kraft ivory"
_ofeq "stampPathT SP-2 on a green window the bites show the green: the same four points" "$(_spc 5 8)" "green ivory green ivory"
#  ⚑ measureT -- POUR LINES STROKE 1, THE MEASURE AND lineHeight= (Tony's rulings of 2026-12-26 16:18 and 16:34; Clay's GO 1 of 16:36; branch
#  pour-measure). measureText (utilities) asks the floor for the height a field's text needs at its width: nothing painted, no display, the
#  lines counted by the loop that draws them, the answer written back into the request. lineHeight= (points, baseline to baseline) comes from the
#  field or a style; with it written a taller run does not move its line.
#  THE PROOF, at three widths: the sheet is laid out and measured before any display exists, then written exactly that high and drawn (every
#  character, as many lines as measured), then one point less (the last line is cut). Baselines are read from the PDF as the last ink row of an H.
#  H7 (run 2026-12-26 on the committed fixture, each change alone, then put back): see the commit; the reds are named there.
echo ""
echo "-- the measure and lineHeight (measureT)."
_msF=$(ip measureT)
perl -e 'alarm 30; exec @ARGV' "$B" "$_msF" > "$T/ms.o" 2> "$T/ms.e"; _msx=$?
#  _mss <step> <what>: the floor's line between "MS STEP <step> <what>" and the next mark, cut down to its numbers
_mss () { awk -v a="$1" -v b="$2" '$1 == "MS" && $2 == "STEP" { on = ($3 == a && $4 == b); next } on && $1 == "===" && ($2 == "measureSpans" || $2 == "drawSpans")' "$T/ms.o" | sed -n "${3:-1}p" |
    sed 's/^=== measureSpans [A-Za-z]* width [0-9]* \(lines [0-9]*\) characters \([0-9]* of [0-9]*\) \(needs [0-9]*\) ===$/\1 \3 characters \2/; s/^=== drawSpans .* \(lines [0-9]* drawn [0-9]* of [0-9]*\) next \([a-z]*\) .*/\1 next \2/'; }
_msn () { echo "$1" | sed 's/^lines \([0-9]*\) .*/\1/'; }
#  _msb <band>: the distances between the last ink rows of the H that starts each line, in the band of pixels after "MS BAND <band>"
_msb () { awk -v band="$1" '
    $1 == "MS" && $2 == "BAND" { on = ($3 == band); next }
    on && $1 == "===" && $2 == "pixelAt" { split($4, c, /[(,)]/); y = c[3] + 0; if ($6 " " $7 " " $8 " " $9 != "r255 g255 b255 a255") ink[y] = 1; if (y > my) my = y }
    END { out = ""; for (y = 0; y <= my + 1; y++) { if (ink[y]) last = y; else if (y > 0 && ink[y - 1]) { if (had) out = out (out == "" ? "" : " ") (last - prev); prev = last; had = 1 } } print out }' "$T/ms.o"; }
_ofeq "measureT exit (it refuses on purpose, once) / sentinel / refusals" "$_msx $(grep -c '^MEASURET SENTINEL' "$T/ms.e") $(grep -c 'REFUS' "$T/ms.e")" "4 1 1"
_ofeq "measureT MS-0 every measure ran before the top held a display (four sheets)" "$(grep -c '^MS top holds a display 0' "$T/ms.e")" "4"
_ofeq "measureT MS-1 at 240 wide: measured / drawn in a sheet exactly that high / one point less" "$(_mss A measure) / $(_mss A exact) / $(_mss A less)" "lines 11 needs 246 characters 280 of 280 / lines 11 drawn 280 of 280 next end / lines 10 drawn 254 of 280 next space"
_ofeq "measureT MS-2 at 400 wide" "$(_mss B measure) / $(_mss B exact) / $(_mss B less)" "lines 7 needs 167 characters 280 of 280 / lines 7 drawn 280 of 280 next end / lines 6 drawn 246 of 280 next space"
_ofeq "measureT MS-3 at 578 wide, lineHeight=26 from a style" "$(_mss C measure) / $(_mss C exact) / $(_mss C less)" "lines 5 needs 158 characters 280 of 280 / lines 5 drawn 280 of 280 next end / lines 4 drawn 268 of 280 next space"
_ofeq "measureT MS-1..3 measured lines = drawn lines, compared here, each width" "$(for _w in A B C; do [ -n "$(_mss $_w measure)" ] && [ "$(_msn "$(_mss $_w measure)")" = "$(_msn "$(_mss $_w exact)")" ] && printf 'same ' || printf 'differ '; done)" "same same same "
_ofeq "measureT MS-3 lineHeight in the measure: five lines and the blank line between the two paragraphs are 5 x 26 more than one line of the same face needs (msName, 28)" "$(( $(_mss C measure | sed 's/.*needs \([0-9]*\) .*/\1/') - $(_mss I measure 1 | sed 's/.*needs \([0-9]*\) .*/\1/') ))" "130"
_ofeq "measureT MS-4 an insert names a field of the form, before any display: measured with the inserted text (26; left as written it is 18) / drawn / no warning" "$(_mss I measure 2) / $(_mss I draw 2) / $(grep -c 'no field of that name' "$T/ms.e")" "lines 1 needs 28 characters 26 of 26 / lines 1 drawn 26 of 26 next end / 0"
_ofeq "measureT MS-5 baselines from the PDF, lineHeight=26: every distance 26, the line holding a 30-point H not moved" "$(_msb set)" "26 26 26"
_ofeq "measureT MS-5 no lineHeight: the font's own distance, and the line holding the taller run moved down, as before" "$(_msb own)" "20 30 20"
_ofeq "measureT MS-5 lineHeight=tall is refused by name and the font's own distance is used" "$(grep -c '^REFUSED msZero -- its lineHeight is not a number of points above 0' "$T/ms.e") / $(_msb zero)" "1 / 20"

#  ⚑ literalT -- POUR LINES STROKE 2, literal (Clay's GO 1 of 2026-12-27 15:20; Tony's rulings 2 and 3 of 2026-12-26 16:34; branch pour-literal).
#  literal on a field (its own word, or its style's): drawText skips typeset and the floor draws the text as written, cut at line ends only.
#  Nothing is looked up and nothing refuses; a line never wraps; a line wider than the frame is cut at the frame and warned by field and line.
#  The measure counts the same lines. The page is read back from the PDF by pixel: Menlo 11 (a character is 6.62 points wide), lineHeight=14,
#  the text 4 points in, so line n's ink is in rows 4 + 14(n-1) up to 4 + 14n, and a character in column k starts at 4 + 6.62k.
#  H7 (run 2026-12-27 on the committed fixture, each change alone, then put back): see the commit; the reds are named there.
echo ""
echo "-- literal: a text drawn as written (literalT)."
_ltF=$(ip literalT)
perl -e 'alarm 30; exec @ARGV' "$B" "$_ltF" > "$T/lt.o" 2> "$T/lt.e"; _ltx=$?
#  _lts <step> <what> [n]: the floor's n-th line between "LT STEP <step> <what>" and the next mark, cut down to its numbers
_lts () { awk -v a="$1" -v b="$2" '$1 == "LT" && $2 == "STEP" { on = ($3 == a && $4 == b); next } on && $1 == "===" && ($2 == "measureSpans" || $2 == "drawSpans")' "$T/lt.o" | sed -n "${3:-1}p" |
    sed 's/^=== measureSpans [A-Za-z]* width [0-9]* \(lines [0-9]*\) characters \([0-9]* of [0-9]*\) \(needs [0-9]*\)\( literal\)* ===$/\1 \3 characters \2\4/; s/^=== drawSpans .* \(lines [0-9]* drawn [0-9]* of [0-9]*\) next \([a-z]*\) valign top align left\(.*\) ===$/\1 next \2\3/'; }
#  _ltl <line> ...: the first and last ink column of each asked line of ltA, from the band after "LT BAND lines"; a line with no ink says blank
_ltl () { awk -v want=" $* " '
    $1 == "LT" && $2 == "BAND" { on = ($3 == "lines"); next }
    on && $1 == "===" && $2 == "pixelAt" { split($4, c, /[(,)]/); x = c[2] + 0; y = c[3] + 0; if (y < 4) next; b = int((y - 4) / 14) + 1; seen[b] = 1
        if ($6 " " $7 " " $8 " " $9 != "r255 g255 b255 a255") { if (!(b in lo) || x < lo[b]) lo[b] = x; if (!(b in hi) || x > hi[b]) hi[b] = x } }
    END { out = ""; for (b = 1; b <= 9; b++) if (index(want, " " b " ")) out = out (out == "" ? "" : " ") b ":" (!(b in seen) ? "unread" : (b in lo) ? lo[b] "-" hi[b] : "blank"); print out }' "$T/lt.o"; }
_ofeq "literalT exit / sentinel / refusals (nothing refuses: braces in a literal text are characters)" "$_ltx $(grep -c '^LITERALT SENTINEL' "$T/lt.e") $(grep -c 'REFUS' "$T/lt.e")" "0 1 0"
_ofeq "literalT LT-1 nine lines drawn as nine, every character, typeset not asked (no word about ltA on stderr)" "$(_lts page draw 1) / $(grep -c 'ltA' "$T/lt.e")" "lines 9 drawn 52 of 52 next end literal / 0"
_ofeq "literalT LT-2 indent: H alone starts at column 0 (4); after four spaces it starts four characters in (30) and ends where the fifth character of 'H   H' ends (36)" "$(_ltl 1 2 3)" "1:4-9 2:30-36 3:4-36"
_ofeq "literalT LT-3 braces are characters: '{n} {t: x} {{' is 13 wide (ends 88), '{prose:}' 8 (56), '{{prose:}' 9 (62), nothing un-doubled or looked up" "$(_ltl 4 5 6)" "4:4-88 5:4-56 6:4-62"
_ofeq "literalT LT-4 a blank line is a line with no ink; a tab, as read, takes the H to 28 points in (Core Text's own stop); the last line is back at column 0" "$(_ltl 7 8 9)" "7:blank 8:32-37 9:4-9"
_ofeq "literalT LT-5 the cut: a line wider than its 120-point frame is not wrapped (3 lines) and is warned by field and line, exit 0" "$(_lts page draw 2) / $(grep -c '^drawSpans: WARNING ltW -- line 2 is wider than its frame and is cut at the frame; a literal line does not wrap (1 such)$' "$T/lt.e")" "lines 3 drawn 40 of 40 next end literal / 1"
_ofeq "literalT LT-5 by pixel, the wide line's rows from 100 to 300: its last ink column / ink in the frame's last 8 columns (more than 0) / ink past the frame" "$(awk '
    $1 == "LT" && $2 == "BAND" { on = ($3 == "wide"); next }
    on && $1 == "===" && $2 == "pixelAt" { split($4, c, /[(,)]/); x = c[2] + 0; n++; if ($6 " " $7 " " $8 " " $9 != "r255 g255 b255 a255") { if (x > hi) hi = x; if (x >= 120) past++; if (x >= 112 && x < 120) edge++ } }
    END { print (n ? hi : "unread"), (edge > 0 ? "some" : "none"), past + 0 }' "$T/lt.o")" "119 some 0"
_ofeq "literalT LT-6 the same text with no literal is read by typeset as before: three warnings, 7 lines, 32 characters / literal from a style: drawn literal" "$(grep -c '^drawSpans: WARNING ltPlain' "$T/lt.e") $(_lts twin draw 1) / $(_lts twin draw 2)" "3 lines 7 drawn 32 of 32 next end paragraphs 2 of 2 runs 2 / lines 2 drawn 9 of 9 next end literal"
_ofeq "literalT LT-7 line ends, measured: 'a b' is 2 lines; a line end at the very end adds none (2, the same height); two add one blank line (3); a blank line inside is a line (3)" "$(for _n in 1 2 3 4; do _lts ends measure $_n | sed 's/ characters.*//'; done | tr '\n' '/')" "lines 2 needs 35/lines 2 needs 35/lines 3 needs 49/lines 3 needs 49/"
_ofeq "literalT LT-7 the draw counts the same lines as the measure, each of the four" "$(for _n in 1 2 3 4; do [ -n "$(_lts ends measure $_n)" ] && [ "$(_lts ends measure $_n | sed 's/ needs.*//')" = "$(_lts ends draw $_n | sed 's/ drawn.*//')" ] && printf 'same ' || printf 'differ '; done)" "same same same same "
_ofeq "literalT LT-8 lineHeight=14: measured before any display / drawn in a sheet exactly that high / one point less cuts the last line" "$(_lts P measure) / $(_lts P exact) / $(_lts P less)" "lines 6 needs 91 characters 56 of 56 literal / lines 6 drawn 56 of 56 next end literal / lines 5 drawn 49 of 56 next line literal"
_ofeq "literalT LT-9 the font's own line height: the same three" "$(_lts Q measure) / $(_lts Q exact) / $(_lts Q less)" "lines 6 needs 85 characters 56 of 56 literal / lines 6 drawn 56 of 56 next end literal / lines 5 drawn 49 of 56 next line literal"
_ofeq "literalT LT-8, LT-9 every measure ran before the top held a display (three sheets)" "$(grep -c '^LT top holds a display 0' "$T/lt.e")" "3"

#  ⚑ pourLinesT, pourShowT -- POUR LINES STROKE 3a, typeset(manuscript) (Clay's GO 1 of 2026-12-28 15:25; Tony's rulings of 2026-12-26 16:18 and
#  2026-12-27 15:26 and 15:58; branch pour-typeset). A manuscript is a text in hand or a File= field. A line that is only {name:} is a pour line:
#  the first names the sheet, a form, and typeset hands back a furnished deep copy of it; each later one appends a deep copy of the field it
#  names, its text the lines up to the next pour line. pourCut (Commands.rtn) cuts and finds; typeset (incant/utilities) builds and refuses; in
#  layout only the measure is new (frameMembers): a text member typeset made, with no height written, takes the height its text needs.
#  The pre-pass that was called typeset is typesetRuns. H7 (2026-12-28, each change alone on the committed tree, then put back): the commit.
echo ""
echo "-- pour lines: typeset(manuscript) (pourLinesT, pourShowT)."
_plF=$(ip pourLinesT)
perl -e 'alarm 60; exec @ARGV' "$B" "$_plF" > "$T/pl.o" 2> "$T/pl.e"; _plx=$?
#  _plE <n>: stderr between the line that starts "PL-<n> " and the next "PL-" line.  _plO <step>: stdout between "PL STEP <step>" and the next step
_plE () { awk -v a="PL-$1" '$1 ~ /^PL-[0-9]+$/ { on = ($1 == a); next } on' "$T/pl.e"; }
_plO () { awk -v a="$1" '$1 == "PL" && $2 == "STEP" { on = ($3 == a); next } on' "$T/pl.o"; }
#  _plM <n>: the members step n listed, "name line ..." then the count and the sheet.  _plT <step> <k>: the k-th member's text in a step, its lines joined by |
_plM () { _plE "$1" | awk '$1 == "PL" && $2 == "member" { printf "%s %s ", $4, $6 } $1 == "PL" && $2 == "members" { printf "/ %s of %s ", $3, $5 }' | sed 's/ $//'; }
_plT () { _plO "$1" | awk -v k="$2" '$1 == "PL" && $2 == "TEXT" && $3 == "END" { on = 0; next } $1 == "PL" && $2 == "TEXT" { n++; on = (n == k); first = 1; next } on { sub(/ +$/, ""); printf "%s%s", (first ? "" : "|"), $0; first = 0 } END { print "" }'; }
#  _plP <n> <column>: that column (y, height or width) of every member step n placed, in order
_plP () { _plE "$1" | awk -v c="$2" '$1 == "PL" && $2 == "placed" { for (i = 4; i < NF; i += 2) if ($i == c) printf "%s ", $(i + 1) }' | sed 's/ $//'; }
_plN () { _plO "$1" | awk '$1 == "===" && $2 == "measureSpans" { for (i = 4; i < NF; i++) if ($i == "needs") printf "%s %s ", $3, $(i + 1) }' | sed 's/ $//'; }
_ofeq "pourLinesT exit (it refuses on purpose) / sentinel / REFUSED lines (nine manuscripts, one of them saying two, and one again inside an action)" "$_plx $(grep -c '^POURLINEST SENTINEL' "$T/pl.e") $(grep -c '^REFUSED' "$T/pl.e")" "4 1 11"
_ofeq "pourLinesT PL-1 a text in hand: the sheet is a copy of the form its first pour line names, with a member for each later pour line, each knowing its manuscript line; plProse twice is two members" "$(_plM 1)" "plHead 3 plProse 6 plLit 12 plProse 18 plFixed 20 plCard 22 / 6 of plPaper"
_ofeq "pourLinesT PL-1 the texts: blank lines next to a pour line dropped and the inner one kept / into a literal field, {{plProse:} alone on its line arrives {plProse:}, the indent whole, {plNo} and {{ as written / a form arrives furnished, no text" "$(_plT hand 2) / $(_plT hand 3) / $(_plT hand 6)" "First paragraph, long enough to wrap for certain when the sheet is two hundred points wide and no wider.||Second paragraph. / {plProse:}|    four in|{plNo}|{{ / plCard"
_ofeq "pourLinesT PL-2 typeset twice: the second sheet's members / the first sheet's still / the definition's own (never written)" "$(_plM 2 | grep -o '/ [0-9]* of plPaper' | sed 's/^\/ \([0-9]*\) .*/\1/' | tr '\n' ' ' | sed 's/ $//')" "6 6 0"
_ofeq "pourLinesT PL-3 the same manuscript through File=: its members / its six texts against the text in hand's (compared here; anti-vacuity: the text is not empty)" "$(_plM 3) / $([ -n "$(_plT file 3)" ] && [ "$(for _k in 1 2 3 4 5 6; do _plT file $_k; done)" = "$(for _k in 1 2 3 4 5 6; do _plT hand $_k; done)" ] && echo same || echo differ)" "plHead 3 plProse 6 plLit 12 plProse 18 plFixed 20 plCard 22 / 6 of plPaper / same"
_ofeq "pourLinesT PL-4 laid out at 360 wide: the four text members with no height are measured, each once (name, needs) / every member's height: the measured ones as measured, plFixed its written 50 and never measured, plCard its 40" "$(_plN lay) / $(_plP 4 height)" "plHead 28 plProse 108 plLit 63 plProse 28 / 28 108 63 28 50 40"
_ofeq "pourLinesT PL-4 the members stack from the top: each y is the one before plus its height plus the gap of 10 (checked here) / the y's" "$(_plE 4 | awk '$2 == "placed" { if (n && $5 != y + h + 10) bad = 1; y = $5; h = $7; n++ } END { print (n == 6 && !bad) ? "stacked" : "not stacked" }') / $(_plP 4 y)" "stacked / 20 58 176 249 287 347"
_ofeq "pourLinesT PL-5 the same furnished sheet laid out again in a 300-point frame, as a resize does: measured again at 260 (prose 108 -> 127) / what is below moved down 19 / still six members, none doubled" "$(_plN resize) / $(_plP 5 y) / $(_plM 5 | sed 's/.*\/ //')" "plHead 28 plProse 127 plLit 63 plProse 28 / 20 58 195 268 306 366 / 6 of plPaper"
_ofeq "pourLinesT PL-6 a narrower sheet (200 wide): measured / literal by the field's own word: {{plOwn:} alone loses a brace, {{plOwn:} x is left alone" "$(_plN narrow) / $(_plT narrow 2)" "plProse 108 plOwn 35 / {plOwn:}|{{plOwn:} x"
_ofeq "pourLinesT PL-7 a form typeset did not make: its two text fields with no height share the room as before (heights) / measured in layout: none" "$(_plP 7 height) / $(_plO two | grep -c measureSpans)" "100 100 / 0"
_ofeq "pourLinesT PL-8 overflow is a warning naming the first member past the foot and its manuscript line, said once, exit 0 for it (no REFUSED in the step) / the form is still shown: members drawn (the one wholly past the foot is not)" "$(_plE 8 | grep -c '^typeset: WARNING plShort -- its member plProse from line 4 of the manuscript is the first to pass its foot, by 16 points; the sheet does not grow $') $(_plE 8 | grep -c 'WARNING') $(_plE 8 | grep -c REFUSED) / $(_plO over | grep -c '^=== show plShort') $(_plO over | grep -c '^=== drawSpans')" "1 1 0 / 1 2"
_plR () { _plE 9 | grep -c "^REFUSED $1 $"; }
_ofeq "pourLinesT PL-9 a name not found, by manuscript line" "$(_plR 'plR1 -- line 2 names plNowhere and no form field of that name is found (typeset)')" "1"
_ofeq "pourLinesT PL-9 a name not found inside a literal field too" "$(_plR 'plR2 -- line 4 names plGhost and no form field of that name is found (typeset)')" "1"
_ofeq "pourLinesT PL-9 a style of that name is never found (plOnlyStyle is in sTYLEs, which is ahead of FORMs on this search list; a style and a form field of ONE name is not asked: defining the field wrote onto the style, measured 2026-12-28)" "$(_plR 'plR6 -- line 2 names plOnlyStyle and no form field of that name is found (typeset)')" "1"
_ofeq "pourLinesT PL-9 a first pour line that names a text field" "$(_plR "plR3 -- line 1 names plProse which is a text field; a manuscript's first pour line names its sheet, a form (typeset)")" "1"
_ofeq "pourLinesT PL-9 text before any pour line" "$(_plR "plR4 -- line 1 is text before any pour line; a manuscript's first pour line names its sheet (typeset)")" "1"
_ofeq "pourLinesT PL-9 text after a form with members, by the text's own line" "$(_plR 'plR5 -- line 4 is text after the pour line for plCard which is not a text field; text goes into a field that says text (typeset)')" "1"
_ofeq "pourLinesT PL-9 a File that does not open / a manuscript with no text" "$(_plR 'plR7 -- its File names incant/pop/noSuchManuscript.txt and no such file opens (typeset)') / $(_plR "plR8 -- it holds no pour line; a manuscript's first pour line names its sheet (typeset)")" "1 / 1"
_ofeq "pourLinesT PL-9 every bad line of one manuscript is said (plR9: lines 2 and 3)" "$(_plE 9 | grep '^REFUSED plR9 ' | sed 's/.*-- line \([0-9]*\) names \([A-Za-z0-9]*\) .*/\1 \2/' | tr '\n' ' ' | sed 's/ $//')" "2 plA1 3 plA2"
_ofeq "pourLinesT PL-9, PL-10 before any layout: after a refusal show is handed nothing, says nothing and shows nothing (show lines, measures, REFUSED show) / inside an action the same statement refuses the same way" "$(_plO refused | grep -c '^=== show') $(_plO refused | grep -c measureSpans) $(grep -c '^REFUSED show' "$T/pl.e") / $(_plE 10 | grep -c '^REFUSED plR1 -- line 2 names plNowhere') $(_plO inAction | grep -c '^=== show')" "0 0 0 / 1 0"
perl -e 'alarm 60; exec @ARGV' "$B" "$(ip pourShowT)" > "$T/ps.o" 2> "$T/ps.e"; _psx=$?
_ofeq "pourShowT the whole driver is show(typeset(manuscript)): exit / sentinel / refusals / show deferred, then showed / it drew the form it was handed: both members measured and drawn (FORMs' psPaper has none)" "$_psx $(grep -c '^POURSHOWT SENTINEL' "$T/ps.e") $(grep -c REFUSED "$T/ps.e") / $(grep -c '^=== show psPaper deferred' "$T/ps.o") $(grep -c '^=== show psPaper to ' "$T/ps.o") / $(grep -c '^=== measureSpans psProse' "$T/ps.o") $(grep -c '^=== drawSpans psProse' "$T/ps.o")" "0 1 0 / 1 1 / 2 2"
#  ⚑ alongsideT -- THE ALONGSIDE POUR, TEXT THAT GOES ON IN ANOTHER FIELD (Clay's GO 1 of 2026-12-29 15:23; Tony's ruling of 10:03: receives and
#  continues are how a form pours text onward; branch alongside-pour). A form that says receives:=aField takes the text after its pour line into
#  that field of its copy; with continues:=another a copy of that field follows it on the sheet and takes what does not fit, in its own look. The
#  text is never cut: both fields hold it whole, and the second is handed the first one's prepared spans and a place to start. WHERE THE TEXT
#  BREAKS IS SETTLED IN LAYOUT (pourHeads, incant/utilities), so a resize moves it. The floor (drawSpans) answers where it stopped and starts
#  part-way; its trace lines say so: measureSpans <field> ... high <h> stop <paragraph> <character>, and ... from <paragraph> <character>.
#  alBand is a box 120 wide, a gutter of 12 and alSide, across, 60 high, on a sheet 400 wide with a margin of 20: alSide is 228 wide.
#  H7 (run 2026-12-29 at 690f2df3, each change alone in incant/utilities, the twenty rows read, then put back from git and the md5 checked):
#  pourHeads not called from frameMembers: 12 red (every break row, AL-5 and AL-12); the field that goes on not started part-way: 9 red (every
#  break row); the measure handed no height: 9 red, the same nine; the first field not hushed: 2 red (the WARNING count and AL-1 drawn); nothing
#  left and not hidden: AL-5 alone; after the layout refusal not hidden: AL-12 alone; each of the four typeset refusals unsaid: its own AL-11
#  row and the REFUSED count. AL-9 and AL-10 went red under none of these: they pin what typeset and the floor did before this stroke.
#  The floor itself (drawSpans) was not rebuilt broken; the controls remove each use of it.
echo ""
echo "-- the alongside pour: receives and continues (alongsideT)."
perl -e 'alarm 60; exec @ARGV' "$B" "$(ip alongsideT)" > "$T/al.o" 2> "$T/al.e"; _alx=$?
#  _alE <n>: stderr between the line that starts "AL-<n> " and the next "AL-" line.  _alO <step>: stdout between "AL STEP <step>" and the next step
_alE () { awk -v a="AL-$1" '$1 ~ /^AL-[0-9]+$/ { on = ($1 == a); next } on' "$T/al.e"; }
_alO () { awk -v a="$1" '$1 == "AL" && $2 == "STEP" { on = ($3 == a); next } on' "$T/al.o"; }
#  _alS <step> [m|d]: the step's trace lines for the receiving field and the one that goes on, each cut down to what a row reads:
#  m or d (measured or drawn), the field, the font when drawn, characters done/of, needs, stop, from, next; joined by " | "
_alS () { _alO "$1" | awk -v want="$2" '
    $2 == "measureSpans" || $2 == "drawSpans" {
        if ($3 !~ /^al(Side|Tail|LoneSide|B5Side)$/) next
        k = ($2 == "measureSpans") ? "m" : "d"
        if (want != "" && want != k) next
        out = k " " $3
        for (i = 4; i <= NF; i++) {
            if ($i == "font") out = out " " $(i + 1) " " $(i + 2)
            if ($i == "characters" || $i == "drawn") out = out " " $(i + 1) "/" $(i + 3)
            if ($i == "needs") out = out " needs " $(i + 1)
            if ($i == "stop") out = out " stop " $(i + 1) " " $(i + 2)
            if ($i == "from") out = out " from " $(i + 1) " " $(i + 2)
            if ($i == "next") out = out " next " $(i + 1) }
        printf "%s%s", (n++ ? " | " : ""), out }
    END { print "" }'; }
#  _alOnce <step>: every word drawn once, checked here from the drawn lines: for each alSide line and the alTail line after it, what the second
#  was handed is what the first left (its of = the first's of less the first's done), it starts where the first stopped (paragraph 0: from 0 <done>),
#  and it drew all of that. Prints "once" for each pair that holds, "NOT ONCE" for one that does not, and the pairs counted
_alOnce () { _alO "$1" | awk '
    $2 == "drawSpans" && ($3 == "alSide" || $3 == "alTail") {
        done = ""; of = ""; fp = ""; fa = ""
        for (i = 4; i <= NF; i++) { if ($i == "drawn") { done = $(i + 1); of = $(i + 3) } if ($i == "from") { fp = $(i + 1); fa = $(i + 2) } }
        if ($3 == "alSide") { hd = done; ho = of; have = 1; next }
        if (!have) next
        have = 0; pairs++
        ok = (of == ho - hd && done == of && (fp != 0 || fa == hd))
        printf "%s ", (ok ? "once" : "NOT ONCE") }
    END { printf "/ pairs %d\n", pairs }'; }
_alP () { _alE "$1" | awk '$1 == "AL" && $2 == "placed" { printf "%s%s hidden %s y %s height %s", (n++ ? " | " : ""), $3, $5, $7, $9 } END { print "" }'; }
_alM () { _alE "$1" | awk '$1 == "AL" && $2 == "member" { printf "%s ", $4 } $1 == "AL" && $2 == "members" { printf "/ %s of %s ", $3, $5 }' | sed 's/ $//'; }
_alR () { grep -cxF "REFUSED $1 " "$T/al.e"; }
_alText='Plain words, enough of them to pass the foot of a side field sixty points high for certain, and then to run on below it for a line or two more.'
_ofeq "alongsideT exit (it refuses on purpose) / sentinel / REFUSED lines (four manuscripts and one layout) / WARNING lines (the one field with no continues)" "$_alx $(grep -c '^ALONGSIDET SENTINEL' "$T/al.e") $(grep -c '^REFUSED' "$T/al.e") $(grep -c 'WARNING' "$T/al.e")" "4 1 5 1"
_ofeq "alongsideT AL-1 typeset: the band, then a copy of the field continues names, then what the manuscript goes on to / the copy that goes on holds the text WHOLE, not cut (compared here with the manuscript's line; anti-vacuity: it is not empty)" "$(_alM 1) / $(_alO plain | awk '$1 == "AL" && $2 == "TEXT" && $3 == "END" { on = 0 } on { sub(/ +$/, ""); print } $1 == "AL" && $2 == "TEXT" && $3 == "alTail" { on = 1 }' | { IFS= read -r _l; [ -n "$_l" ] && [ "$_l" = "$_alText" ] && echo whole || echo "NOT WHOLE: $_l"; })" "alBand alTail alProse / 3 of alPaper / whole"
_ofeq "alongsideT AL-1 a break in plain words, settled in layout: alSide measured at its 228 by 60 stops at character 50 of 143 / alTail is measured from there (93 left, two lines, 36 points)" "$(_alS plain m | sed 's/ | m alSide.*//')" "m alSide 50/143 needs 48 stop 0 50 | m alTail 93/93 needs 36 from 0 50"
_ofeq "alongsideT AL-1 drawn: alSide in the sheet's Palatino 18 draws 50 and stops at a space; alTail in its own Helvetica 14 starts at 50 and draws the other 93 / every word once (checked here) / nothing is warned: the text went on" "$(_alS plain d) / $(_alOnce plain) / $(_alE 1 | grep -c WARNING)" "d alSide Palatino 18 50/143 next space | d alTail Helvetica 14 93/93 next end from 0 50 / once / pairs 1 / 0"
_ofeq "alongsideT AL-1 placed: the band at 20, 60 high; alTail below it after the gap of 10, as high as its measure; alProse after that (90 + 36 + 10)" "$(_alP 1)" "alBand hidden 0 y 20 height 60 | alTail hidden 0 y 90 height 36 | alProse hidden 0 y 136 height 28"
#  the run opens at character 27 (after "Plain words to start, then ") and is 72 characters long: the stop at 53 is inside it. Plain words take the
#  look of the field they land in and a styled run keeps its own: alTail's two lines need 45 points here and 36 in AL-1, because the line that holds
#  the rest of the run stands in the run's Palatino 18 bold (the floor moves a line holding a taller run down by the difference).
_alRunAt=$(printf '%s' 'Plain words to start, then ' | wc -c | tr -d ' '); _alRunLen=$(printf '%s' 'a styled run that is long enough to be cut by the foot of the side field' | wc -c | tr -d ' ')
_alStop=$(_alS styled m | sed 's/.*m alSide [0-9/]* needs [0-9]* stop 0 \([0-9]*\) .*/\1/')
_ofeq "alongsideT AL-2 a break in a styled run: the stop / it is inside the run (after its start at $_alRunAt and before its end, checked here) / every word once / alTail's two lines need 45, not AL-1's 36: the rest of the run keeps its own 18-point face in the 14-point field" "$_alStop / $([ "$_alStop" -gt "$_alRunAt" ] 2>/dev/null && [ "$_alStop" -lt $((_alRunAt + _alRunLen)) ] && echo inside || echo OUTSIDE) / $(_alOnce styled) / $(_alS styled m | sed 's/.*m alTail [0-9/]* needs \([0-9]*\) .*/\1/')" "53 / inside / once / pairs 1 / 45"
_ofeq "alongsideT AL-3 a break between two paragraphs: alSide draws its one line and stops before the second paragraph (stop 1 0, next paragraph) / alTail starts that paragraph at its top: two lines, 36 points, no blank line above them" "$(_alS paras m) / $(_alS paras d | sed 's/ | d alTail.*//')" "m alSide 14/82 needs 28 stop 1 0 | m alTail 68/68 needs 36 from 1 0 / d alSide Palatino 18 14/82 next paragraph"
#  the insert {alBox} is filled in before anything is counted: the finished text is 115 characters, which is what alSide is handed
_alFin=$(printf '%s' 'The box says twelve and so do we, with enough words after it to pass the foot of the side field and to go on below.' | wc -c | tr -d ' ')
_ofeq "alongsideT AL-4 an insert before the break: the place to start counts the finished text (alSide's of = the text with twelve filled in, counted here: $_alFin) / drawn / every word once" "$(_alS insert d | sed 's/.*d alSide Palatino 18 [0-9]*\/\([0-9]*\) .*/\1/') / $(_alS insert d) / $(_alOnce insert)" "$_alFin / d alSide Palatino 18 52/115 next space | d alTail Helvetica 14 63/63 next end from 0 52 / once / pairs 1"
_ofeq "alongsideT AL-5 all of it fits: alSide draws all 6 / the field that would go on is hidden, with no room and no gap: alProse stands where it would have (20 + 60 + 10) / it is never measured and never drawn (alTail lines in the step) / nothing warned" "$(_alS fits d) / $(_alP 5) / $(_alO fits | grep -c ' alTail ') / $(_alE 5 | grep -c WARNING)" "d alSide Palatino 18 6/6 next end / alBand hidden 0 y 20 height 60 | alTail hidden 1 y alY height alH | alProse hidden 0 y 90 height 28 / 0 / 0"
_ofeq "alongsideT AL-6 the same text on a narrower sheet (330) and a wider one (560): the break moved (31, then 96; 50 at 400) / every word once on each" "$(_alS narrow d | sed 's/.*d alSide Palatino 18 \([0-9]*\)\/.*/\1/') $(_alS broad d | sed 's/.*d alSide Palatino 18 \([0-9]*\)\/.*/\1/') / $(_alOnce narrow) / $(_alOnce broad)" "31 96 / once / pairs 1 / once / pairs 1"
_ofeq "alongsideT AL-7 ONE furnished sheet laid out in a 300-point frame and then a 600-point one, as a resize does: the break moves with the frame (stop 23, then 104) and alTail's height with it (50, then 22) / the sheet itself is not written: still three members" "$(_alS resizeSmall m) / $(_alS resizeBig m) / $(_alP 7 | sed 's/alBand[^|]*| //g; s/ | alProse[^|]*//g; s/| alTail/ | alTail/; s/  */ /g') / $(_alM 7)" "m alSide 23/143 needs 48 stop 0 23 | m alTail 120/120 needs 50 from 0 23 / m alSide 104/143 needs 48 stop 0 104 | m alTail 39/39 needs 22 from 0 104 / alTail hidden 0 y 90 height 50 | alTail hidden 0 y 90 height 22 / alBand alTail alProse / 3 of alPaper"
_ofeq "alongsideT AL-8 two wrappers on one sheet: each text goes on in its own copy, from its own stop (48 of 90, then 50 of 123) / every word once, both pairs" "$(_alS two d) / $(_alOnce two)" "d alSide Palatino 18 48/90 next space | d alTail Helvetica 14 42/42 next end from 0 48 | d alSide Palatino 18 50/123 next space | d alTail Helvetica 14 73/73 next end from 0 50 / once once / pairs 2"
_ofeq "alongsideT AL-9 twice typeset gives two sheets, three members each / the definitions are not written: alPaper has no members and alBand's own alSide still has no text (it reads its name)" "$(_alM 9) / $(_alO twice | awk '$1 == "AL" && $2 == "TEXT" && $3 == "END" { on = 0 } on { sub(/ +$/, ""); print } $1 == "AL" && $2 == "TEXT" && $3 == "alSide" { on = 1 }')" "alBand alTail alProse / 3 of alPaper alBand alTail alProse / 3 of alPaper / 0 of alPaper / alSide"
_ofeq "alongsideT AL-10 receives with no continues: the field takes the text, and what does not fit is cut and warned as before (the warning) / drawn / no REFUSED in the step" "$(_alE 10 | grep -c '^drawSpans: WARNING alLoneSide -- its text does not fit its frame; 61 of 115 characters drawn$') / $(_alS alone d) / $(_alE 10 | grep -c REFUSED)" "1 / d alLoneSide Palatino 18 61/115 next space / 0"
_ofeq "alongsideT AL-11 a receives that names no field in the form, by manuscript line" "$(_alR 'alR1 -- line 2 names alBad1 whose receives names alSide and it holds no field of that name (typeset)')" "1"
_ofeq "alongsideT AL-11 a receives that names a field which does not say text" "$(_alR 'alR2 -- line 2 names alBad2 whose receives names alB2Box which does not say text; text goes into a field that says text (typeset)')" "1"
_ofeq "alongsideT AL-11 a continues that names no text field" "$(_alR 'alR3 -- line 2 names alBad3 whose continues names alRule which is not a text field; text goes on in a field that says text (typeset)')" "1"
_ofeq "alongsideT AL-11 a chain back to itself: continues names the field it receives in" "$(_alR 'alR4 -- line 2 names alBad4 whose continues names alB4Side the field it receives in; text does not go on in the field it started in (typeset)')" "1"
_ofeq "alongsideT AL-11 after each of the four show is handed nothing and shows nothing (show lines, trace lines in the step)" "$(_alO refused | grep -c '^=== show') $(_alO refused | grep -c 'Spans')" "0 0"
_ofeq "alongsideT AL-12 a wrapper whose height is its neighbours' to settle (across, no height, on a sheet that stacks down) is refused by name in layout / the field that would go on is hidden, so nothing is said twice (alTail lines in the step; the wrapper's own field is still drawn: anti-vacuity)" "$(_alR "alBad5 -- its text goes on in another field, and its own width and height are not settled before its neighbours'; write both, so where the text breaks is known (setFrame)") / $(_alO unsettled | grep -c ' alTail ') $(_alO unsettled | grep -c 'drawSpans alB5Side ')" "1 / 0 1"
#  ⚑ boldT -- BOLD IS A STYLE WORD, AS italic IS (Clay's GO 1 of 2026-12-29 16:17; Tony's ruling of 16:06; branch bold-word). bold on a field or in
#  a style draws the text in the bold face of whatever font and size it stands in; bold=off turns it off, a bold font's too. Seat for seat as
#  italic: on a field the nearest field naming it decides (drawText, boldInherits); in a run the open runs' styles, outermost first (typesetRuns);
#  the floor makes the face by trait (drawSpans, boldTrait). bold on a font entry is not touched. A FIELD's face is in the trace: font <family>
#  <size> <1 if bold>. A RUN's face is not, so the run rows read where the text stops: the manuscripts bdM1 to bdM8 hold one sentence of 140
#  characters, poured into a side field 250 by 60 that goes on in bdTail (Helvetica 14); a wider face takes fewer characters before the foot.
#  H7 (run 2026-12-29 at 16f9f80a, each change alone, the ten rows read, then put back from git, rebuilt, md5 checked, ten green again):
#  the field's bold not handed to the floor (kant): 6 red, every field row and the stops (m3 reads 59); a run's style not filling the span's bold
#  (kant): the stops (m2, m5, m7 read as plain or italic) and the run warning; the floor reading off as on: the bold=off row and the stops (m4
#  reads 52); the floor not giving a span the bold face: the stops (m2 to m5, m7) and the run warning. Red under none: the exit row, the
#  warning's words, the agree row (the measure and the draw are one loop) and the 36 / 45 row, whose own control is its second number.
echo ""
echo "-- bold, a style word (boldT)."
perl -e 'alarm 60; exec @ARGV' "$B" "$(ip boldT)" > "$T/bd.o" 2> "$T/bd.e"; _bdx=$?
_bdO () { awk -v a="$1" '$1 == "BD" && $2 == "STEP" { on = ($3 == a); next } on' "$T/bd.o"; }
#  _bdf <field>...: each field's drawn face from the fields step: the bold digit, and " italic" when the trace says so
_bdf () { for _n in "$@"; do _bdO fields | awk -v n="$_n" '$2 == "drawSpans" && $3 == n { printf "%s %s %s%s", $5, $6, $7, ($0 ~ / italic( |$)/ || $0 ~ / italic ===/) ? " italic" : "" }'; printf ' | '; done | sed 's/ | $//'; }
#  _bdStop <step>: where the side field's measure stopped.  _bdAgree <step>: "agree" when the measure and the draw count with the same face:
#  the side field draws exactly the characters its measure stopped at, the tail starts there, measures and draws all the rest, and the two make 140
_bdStop () { _bdO "$1" | awk '$2 == "measureSpans" && $3 ~ /^bdSide/ { for (i = 4; i < NF; i++) if ($i == "stop") print $(i + 2) }'; }
_bdAgree () { _bdO "$1" | awk '
    function val(k,   i) { for (i = 4; i < NF; i++) if ($i == k) return $(i + 1); return "" }
    $2 == "measureSpans" && $3 ~ /^bdSide/ { for (i = 4; i < NF; i++) if ($i == "stop") ms = $(i + 2) }
    $2 == "measureSpans" && $3 == "bdTail" { mt = val("characters"); for (i = 4; i < NF; i++) if ($i == "from") mf = $(i + 2) }
    $2 == "drawSpans" && $3 ~ /^bdSide/ { ds = val("drawn") }
    $2 == "drawSpans" && $3 == "bdTail" { dt = val("drawn"); for (i = 4; i < NF; i++) if ($i == "from") df = $(i + 2) }
    END { print (ms != "" && ms > 0 && ms == ds && mf == ms && df == ms && mt == dt && ds + dt == 140) ? "agree" : "DISAGREE " ms "/" ds "/" mf "/" df "/" mt "/" dt }'; }
_bdNeeds () { _bdO "$1" | awk '$2 == "measureSpans" && $3 == "bdTail" { for (i = 4; i < NF; i++) if ($i == "needs") print $(i + 1) }'; }
_ofeq "boldT exit / sentinel / REFUSED lines / does-not-fit warnings (every field shows its text)" "$_bdx $(grep -c '^BOLDT SENTINEL' "$T/bd.e") $(grep -c '^REFUSED' "$T/bd.e") $(grep -c 'does not fit' "$T/bd.e")" "0 1 0 0"
_ofeq "boldT BD-1 a field that says bold, beside the same text with none: the faces drawn (family, size, bold)" "$(_bdf bdOwn bdPlain)" "Palatino 18 1 | Palatino 18 0"
_ofeq "boldT BD-1 bold inherits: from an enclosing field two levels up; from a held style" "$(_bdf bdKid bdStKid)" "Palatino 18 1 | Palatino 18 1"
_ofeq "boldT BD-1 bold=off both ways: under a field that says bold; on a field whose FONT is bold (off wins) / the control: that font with nothing said stays bold" "$(_bdf bdOff bdFontOff bdFontOn)" "Palatino 18 0 | Palatino 18 0 | Palatino 18 1"
_ofeq "boldT BD-1 bold stands in whatever font and size the field has (Helvetica 14) / with italic it is the bold italic face" "$(_bdf bdSmallOn bdTwo)" "Helvetica 14 1 | Palatino 18 1 italic"
_ofeq "boldT BD-1 a font with no bold face (Zapfino): the field is warned by name once and drawn as it is / a run in it is warned (once a span) / both still draw all their text" "$(grep -c '^drawSpans: WARNING bdNone -- its font has no bold face; drawn as it is$' "$T/bd.e") $(_bdf bdNone) / $(grep -c '^drawSpans: WARNING bdNoneRun -- the font of a run has no bold face; drawn as it is$' "$T/bd.e") / $(_bdO fields | grep -c 'drawSpans bdNone.* drawn \([0-9]*\) of \1 ')" "1 Zapfino 12 0 / 3 / 2"
_ofeq "boldT BD-1 the box-attribute warning's words take bold in" "$(grep -c '^drawSpans: WARNING bdBoxRun -- its text names the style bdBoxed which holds the box attribute fill -- a run takes font, color, italic, bold and space only $' "$T/bd.e")" "1"
_ofeq "boldT BD-2..8 where the same sentence stops in the side field: plain 59 / the whole of it in a bold run 52 / plain words in a field that says bold 52 / a bold=off run in that field 59 / a bold run over the break 52 / the same run by a style holding a bold font 52 / a bold italic run 52 / an italic run 65. Bold is wider and moves the break, the same from a run and from the field; off puts it back" "$(for _s in m1 m2 m3 m4 m5 m6 m7 m8; do printf '%s ' "$(_bdStop $_s)"; done | sed 's/ $//')" "59 52 52 59 52 52 52 65"
_ofeq "boldT BD-2..8 the measure and the draw count with the same face, in all eight: the side field draws what its measure stopped at, the next field starts there and measures and draws the rest, 140 in all" "$(for _s in m1 m2 m3 m4 m5 m6 m7 m8; do printf '%s ' "$(_bdAgree $_s)"; done | sed 's/ $//')" "agree agree agree agree agree agree agree agree"
_ofeq "boldT BD-6, BD-7 a bold run that goes on in the Helvetica 14 field is bold in THAT field's font: its two lines need 36 points, as plain words do (BD-2) / the same run by a style holding the Palatino 18 bold font needs 45: it kept its own" "$(_bdNeeds m5) $(_bdNeeds m1) / $(_bdNeeds m6)" "36 36 / 45"

#  ⚑ spaceAboveT -- spaceAbove=N (Tony's ruling of 2026-12-30 15:38; Clay's GO 1 of 16:18; SEQ 960; branch space-above). On a member of a
#  field that stacks down: N more points above it, over the parent's gap. It adds to the gap and does not replace it. The first member SHOWN
#  takes none; an isHidden member takes none; under across it does nothing. The field's own word or its style's (merged); not inherited.
#  Seats, all in utilities, each reading the attribute where it uses it: frameMembers' sizing loop (the room shared out), its placing loop, fitAdd (height=fit),
#  and fillDownAcross's step (a repeated member). With no spaceAbove written every frame is as it was (SA-7, and every other row here).
#  H7 (2026-12-30, the sizing and placing reads taken out of utilities, then put back from git): SA-1 and SA-6 go red.
echo "-- spaceAbove, more room above a field than below it (spaceAboveT)."
perl -e 'alarm 60; exec @ARGV' "$B" "$(ip spaceAboveT)" > "$T/sa.o" 2> "$T/sa.e"; _sax=$?
_say () { grep "^$1 " "$T/sa.e" | awk '{for(i=1;i<=NF;i++) if($i=="y") printf "%s ", $(i+1)} END{print ""}' | sed 's/ $//'; }
_ofeq "spaceAboveT exit / sentinel / REFUSED lines / WARNING lines" "$_sax $(grep -c '^SPACEABOVE SENTINEL' "$T/sa.e") $(grep -c '^REFUSED' "$T/sa.e") $(grep -c 'WARNING' "$T/sa.e")" "0 1 0 0"
_ofeq "spaceAboveT SA-1 gap=12: the first member takes none (0); a plain member 12 below (32); spaceAbove=24 adds to the gap, 36 (88); a style's spaceAbove=10, 22 (130); then 12 (162)" "$(_say SA-1)" "0 32 88 130 162"
_ofeq "spaceAboveT SA-1 the open member takes what is left and the stack ends at the foot (162 + 238 = 400)" "$(grep '^SA-1 saE ' "$T/sa.e" | awk '{print $NF}')" "238"
_ofeq "spaceAboveT SA-2 a hidden first member: the next is the first shown and takes none (0); a hidden member's spaceAbove takes no room, the one after stands 36 below (56)" "$(_say SA-2) / $(grep -c '^SA-2 sh[AC] hidden' "$T/sa.e")" "0 56 / 2"
_ofeq "spaceAboveT SA-3 height=fit counts it: 20 + 12 + 24 + 20" "$(grep '^SA-3 saFit ' "$T/sa.e" | awk '{print $NF}') / $(_say SA-3)" "76 / 0 56"
_ofeq "spaceAboveT SA-4 under across it does nothing: both at y 0, side by side (x)" "$(_say SA-4) / $(grep '^SA-4 sx' "$T/sa.e" | awk '{printf "%s ", $4}' | sed 's/ $//')" "0 0 / 0 50"
_ofeq "spaceAboveT SA-5 a repeated member (down=\"*\", gap=4, spaceAbove=8, 20 high in 100): three fit, 32 apart" "$(_say SA-5 | cut -d' ' -f2-)" "0 32 64"
_ofeq "spaceAboveT SA-6 a resize (600 high): the same places, and the open member takes the new room (438)" "$(_say SA-6) / $(grep '^SA-6 saE ' "$T/sa.e" | awk '{print $NF}')" "0 32 88 130 162 / 438"
_ofeq "spaceAboveT SA-7 the control, no spaceAbove written: 12 between, as before" "$(_say SA-7) / $(grep '^SA-7 snC ' "$T/sa.e" | awk '{print $NF}')" "0 32 64 / 336"

#  ⚑ describeOwnT -- describe is a form attribute, so each field's is its own (SEQ 959; the row is Clay's GO 1 of 2026-12-30 16:18, item (a)).
#  Before describe was virtual on the list, a form's describe= wrote utilities' ONE describe field: DQ-1 read FORM-B FORM-B with 1 1 1,
#  and a body's bare describe = "BODY" made both read BODY (measured 2026-12-30, the probe of SEQ 959).
echo "-- describe, each field's own (describeOwnT)."
perl -e 'alarm 60; exec @ARGV' "$B" "$(ip describeOwnT)" > "$T/dq.o" 2> "$T/dq.e"; _dqx=$?
_dqWant="dqA FORM-A dqB FORM-B ; dqA's is utilities' 0 ; dqA's is dqB's 0 ; carries the action's code 0 ; utilities' describe holds a value 0"
_ofeq "describeOwnT exit / sentinel / REFUSED lines" "$_dqx $(grep -c '^DESCRIBEOWN SENTINEL' "$T/dq.e") $(grep -c '^REFUSED' "$T/dq.e")" "0 1 0"
_ofeq "describeOwnT DQ-1 two fields of one form, two describe texts: each reads its own; neither is utilities' describe, nor the other's, nor carries the action's code" "$(grep '^DQ-1 ' "$T/dq.e" | sed 's/^DQ-1 //; s/ *$//')" "$_dqWant"
_ofeq "describeOwnT DQ-2 after an action body writes a bare describe: the same (the body's is its own local)" "$(grep '^DQ-2 ' "$T/dq.e" | sed 's/^DQ-2 //; s/ *$//')" "$_dqWant"

#  ⚑ paragraphGapT -- PARAGRAPH SPACING (Tony's ruling of 2026-12-31 15:17; Clay's GO 1 of 15:20; SEQ 963; branch paragraph-gap). paragraphGap=N on
#  a text field: N points between two paragraphs of its text, in place of the whole blank line that stands there when it is not said. A text
#  property: the field's own word, its style's, or the nearest enclosing field's, as lineHeight. drawText (utilities) resolves it into the request
#  and the floor (drawSpans) uses it in the loop that both measures and draws, and in the block count for valign. Every sheet but PG-7's says
#  lineHeight=20 in Helvetica 12, so one line needs 20 and each further line 20 more; baselines are read from the PDF as the last ink row of an H.
#  H7 (run 2026-12-31 on the branch after the fix was committed, each change alone, then put back from git and checked by md5):
#    (a) drawText never puts paragraphGap in the request (the climb's test made false): twelve of the fifteen rows fail; the three that stand are
#        PG-6 (literal) and PG-9's control, which want the unsaid reading, and PG-1's second row, which draws at the height the measure gave
#        and so agrees with it either way (it certifies that the two agree, not the number).
#    (b) the floor's block count without its gaps (the spare computed from lines alone, rebuilt): PG-9's valign=bottom band reads
#        "first 133 then 20 26 last 179" for "first 121 then 20 26 26 last 193", and its sheet draws 4 of 5 characters: the block is placed too low.
echo ""
echo "-- paragraph spacing, paragraphGap (paragraphGapT)."
perl -e 'alarm 60; exec @ARGV' "$B" "$(ip paragraphGapT)" > "$T/pg.o" 2> "$T/pg.e"; _pgx=$?
#  _pgn <sheet>: what the measure said the sheet's text needs.  _pgs <step> <what>: the floor's line after "PG STEP <step> <what>", cut down
_pgn () { grep "^PG measured $1 needs " "$T/pg.e" | sed -n "${2:-1}p" | awk '{print $5 " lines " $7}'; }
_pgs () { awk -v a="$1" -v b="$2" '$1 == "PG" && $2 == "STEP" { on = ($3 == a && $4 == b); next } on && $1 == "===" && ($2 == "measureSpans" || $2 == "drawSpans")' "$T/pg.o" |
    sed 's/^=== drawSpans .* \(lines [0-9]* drawn [0-9]* of [0-9]*\) next \([a-z]*\) .*/\1 next \2/'; }
#  _pgb <band>: the first baseline, the distances between baselines and the last one, in the band of pixels after "PG BAND <band>"
_pgb () { awk -v band="$1" '
    $1 == "PG" && $2 == "BAND" { on = ($3 == band); next }
    on && $1 == "===" && $2 == "pixelAt" { split($4, c, /[(,)]/); y = c[3] + 0; if ($6 " " $7 " " $8 " " $9 != "r255 g255 b255 a255") ink[y] = 1; if (y > my) my = y }
    END { out = ""; for (y = 0; y <= my + 1; y++) { if (ink[y]) last = y; else if (y > 0 && ink[y - 1]) { if (had) out = out " " (last - prev); else first = last; prev = last; had = 1 } } print "first " first " then" out " last " prev }' "$T/pg.o"; }
#  _pgc: the cut step's trace lines for pgSide and pgTail, cut down to field, done/of, needs, stop, from, next
_pgc () { awk '$1 == "PG" && $2 == "STEP" { on = ($3 == "cut"); next } on && ($2 == "measureSpans" || $2 == "drawSpans") && ($3 == "pgSide" || $3 == "pgTail") {
        out = (($2 == "measureSpans") ? "m" : "d") " " $3
        for (i = 4; i <= NF; i++) {
            if ($i == "characters" || $i == "drawn") out = out " " $(i + 1) "/" $(i + 3)
            if ($i == "needs") out = out " needs " $(i + 1)
            if ($i == "stop") out = out " stop " $(i + 1) " " $(i + 2)
            if ($i == "from") out = out " from " $(i + 1) " " $(i + 2)
            if ($i == "next") out = out " next " $(i + 1) }
        printf "%s%s", (n++ ? " | " : ""), out } END { print "" }' "$T/pg.o"; }
_ofeq "paragraphGapT exit (it refuses on purpose, once) / sentinel / REFUSED lines / WARNING lines (the one sheet drawn a point short)" "$_pgx $(grep -c '^PARAGRAPHGAPT SENTINEL' "$T/pg.e") $(grep -c '^REFUSED' "$T/pg.e") $(grep -c 'WARNING' "$T/pg.e")" "4 1 1 1"
_ofeq "paragraphGapT PG-1 three one-line paragraphs: not said, a whole line between each two (20 + 40 + 40) / paragraphGap=6 (20 + 26 + 26)" "$(_pgn pgPlain) / $(_pgn pgOwn)" "100 lines 3 / 72 lines 3"
_ofeq "paragraphGapT PG-1 the measure and the draw agree: drawn in a sheet exactly 72 high, every character / one point less cuts the last paragraph" "$(_pgs own exact) / $(_pgs own less)" "lines 3 drawn 17 of 17 next end / lines 2 drawn 10 of 17 next paragraph"
_ofeq "paragraphGapT PG-2 a style's (72) / the sheet's, the member saying nothing (72) / the nearest field naming it decides: the member's 10 over the sheet's 6 (20 + 30 + 30)" "$(_pgn pgStyled) / $(_pgn pgAbove) / $(_pgn pgNearest)" "72 lines 3 / 72 lines 3 / 80 lines 3"
_ofeq "paragraphGapT PG-3 paragraphGap=0 is said: no space (60) / a value that is no number is refused by name and a whole line is used (100)" "$(_pgn pgZero) / $(grep -c '^REFUSED pgBadT -- its paragraphGap is not a number of points, 0 or more; a whole line is used (drawSpans)' "$T/pg.e") $(_pgn pgBad)" "60 lines 3 / 1 100 lines 3"
_ofeq "paragraphGapT PG-4 one paragraph: none before the first and none after the last, so 30 changes nothing (with / without) / blank lines before the first paragraph and after the last take no gap (72, as PG-1)" "$(_pgn pgSolo) / $(_pgn pgSoloNone) / $(_pgn pgEdges)" "20 lines 1 / 20 lines 1 / 72 lines 3"
_ofeq "paragraphGapT PG-5 three and four blank lines between paragraphs: one gap each (72), as one whole line stands there when it is not said (100)" "$(_pgn pgMany) / $(_pgn pgManyNone)" "72 lines 3 / 100 lines 3"
_ofeq "paragraphGapT PG-6 a literal text: its lines are lines, the blank ones too, and paragraphGap does nothing (with / without)" "$(_pgn pgLit) / $(_pgn pgLitNone)" "100 lines 5 / 100 lines 5"
_ofeq "paragraphGapT PG-7 no lineHeight: the font's own line, and the gap is still 6 in place of it (with / without)" "$(_pgn pgFont) / $(_pgn pgFontNone)" "56 lines 3 / 68 lines 3"
_ofeq "paragraphGapT PG-8 a resize: one sheet laid out 300 wide (4 + 2 lines and one gap: 20 + 5 x 20 + 6) and 600 wide (2 + 2 lines: 20 + 3 x 20 + 6) / drawn whole at each" "$(_pgn pgWrap 1) / $(_pgn pgWrap 2) / $(_pgs wrapNarrow exact) / $(_pgs wrapBroad exact)" "126 lines 6 / 86 lines 4 / lines 6 drawn 259 of 259 next end / lines 4 drawn 259 of 259 next end"
_ofeq "paragraphGapT PG-9 baselines from the PDF, paragraphGap=6: 20 inside a paragraph, 26 across each break" "$(_pgb set)" "first 13 then 20 26 26 last 85"
_ofeq "paragraphGapT PG-9 the control, not said: 20 inside a paragraph, 40 across each break, as before" "$(_pgb none)" "first 13 then 20 40 40 last 113"
_ofeq "paragraphGapT PG-9 paragraphGap=0: every line 20 from the one above" "$(_pgb flush)" "first 13 then 20 20 20 last 73"
_ofeq "paragraphGapT PG-9 valign=bottom in a frame 200 high: the block is counted with its gaps, so the last baseline is the foot's (193) and the distances are the same" "$(_pgb foot)" "first 121 then 20 26 26 last 193"
_ofeq "paragraphGapT PG-10 the alongside pour, cut between two paragraphs: pgSide holds the first one's two lines and stops before the second (stop 1 0) / pgTail starts it at its top with no gap above and has one gap inside: two lines, 18 + 20 + 6" "$(_pgc)" "m pgSide 68/138 needs 40 stop 1 0 | m pgTail 70/70 needs 44 from 1 0 | d pgSide 68/138 next paragraph | d pgTail 70/70 next end from 1 0"

#  ⚑ fieldShowsT -- A FIELD SHOWS WHAT IT HOLDS (Clay's GO 1 of 2026-12-31 15:59; Tony's rulings of 15:47 and 16:00; SEQ 964; branch field-shows).
#  ONE: in a form a field named by a quoted text keeps that text as its value (aCTionDefinE's naming seat, FORMs only), so the floor draws it.
#  TWO: the window keeps the definition's field the box was opened on (the clicked copy's spec) and hands it to editDone as to:=, so of two fields
#  named alike each takes what was typed in it; with none handed, the first of that name, as before. THREE: a field holding a count or a number is
#  drawn and measured as getText prints it, its percent sign with it; a box on such a field reads what is typed as a number and refuses by name what
#  is not one. Kinds below: 13 a string, 14 a token, 5 a count, 9 a number, 0 nothing. windowEditT's shape and helpers. GCSTRESS=1000, not shown.
#  H7 (2026-12-31, each run after the commit and restored from git, md5 checked; the pages of the fixture that then read differently):
#    the naming seat clearing the text in FORMs too, as before (a build): every page; the quoted names hold nothing (kind 0) and are not drawn.
#    the floor passing over counts and numbers, as before (a build): every page; of the numbers only -3, a text, is drawn.
#    editDone ignoring to:=: F-1 on; X typed in the second of the two alike lands in the first.
#    editDone's own guard off: F-12 alone; big=42 handed a text reads 3, the text's length.
echo ""
echo "-- a field shows what it holds: quoted names, two alike, numbers (fieldShowsT)."
GCSTRESS=1000 perl -e 'alarm 120; exec @ARGV' "$B" "$(ip fieldShowsT)" > "$T/fs.o" 2> "$T/fs.e"; _fsx=$?
_fsb () { awk -v p="FS-PAGE $1 " '$0 == p {f=1; next} /^FS-PAGE /{f=0} f' "$2"; }
#  _fsm <page> <names>: what the named members hold in the DEFINITION after the page, as name=value(kind)
_fsm () { _fsb "$1" "$T/fs.o" | sed -n 's/^FS-MEMBER \(.*\) \[ \(.*\) \] datA \([0-9]*\) *$/\1=\2(\3)/p' | grep -E "^($2)=" | tr '\n' ' ' | sed 's/ $//'; }
#  _fsd <page> <names>: the floor's first drawing of the named fields on the page (twelve fields are drawn each time), as name drawn/of
_fsd () { _fsb "$1" "$T/fs.o" | sed -n 's/^=== drawSpans \(.*\) font .* drawn \([0-9]*\) of \([0-9]*\) next .*/\1 \2\/\3/p' | awk 'NR <= 12' | grep -E "^($2) " | tr '\n' ';' | sed 's/;$//'; }
#  _fsw <page>: the window's and editDone's own lines on the page, cut down
_fsw () { _fsb "$1" "$T/fs.o" | grep 'window edit opened\|window edit ended\|window edit cancelled\|editDone\|^FS-ONEDIT' | sed 's/^=== //; s/ *=== *$//; s/ *$//; s/window edit opened: fsHost \(.*\), one line (1 fit), text/opened \1/; s/window edit ended: fsHost \(.*\) by return, text/ended \1/; s/window edit cancelled: fsHost \(.*\) by escape, nothing written/left \1/' | tr '\n' ';' | sed 's/;$//'; }
_fsN='six|big|zero|half|share|quoted|hello'
_ofeq "fieldShowsT exit / sentinel / refusals on stderr (the three it makes on purpose: F-6, F-7, F-12) / on stdout" "$_fsx $(grep -c '^FIELDSHOWS SENTINEL' "$T/fs.e") $(grep -c 'REFUS' "$T/fs.e") $(grep -c 'REFUS' "$T/fs.o")" "4 1 3 0"
_ofeq "fieldShowsT F-0 ONE: in a form a quoted name holds its own text, a string (two fields named 5, the multiplication sign, two words); a bare name holds nothing" "$(_fsm F-0 '5|×|gutter|two words')" "5=5(13) ×=×(13) 5=5(13) gutter=gutter(0) two words=two words(13)"
_ofeq "fieldShowsT F-0 ONE: the floor draws each quoted name, every character, and never the bare name (gutter) / in another registry a quoted name is named and holds nothing, as before" "$(_fsd F-0 '5|×|gutter|two words') / gutter drawn $(_fsb F-0 "$T/fs.o" | grep -c '^=== drawSpans gutter ') / $(_fsb F-0 "$T/fs.o" | grep '^FS-ELSEWHERE' | sed 's/ *$//')" "5 1/1;× 1/1;5 1/1;two words 9/9 / gutter drawn 0 / FS-ELSEWHERE elsewhere datA 0"
_ofeq "fieldShowsT F-1 TWO: X typed in the SECOND of two fields named 5: the box opens on it, the second holds 5X and the first still 5; onEdit is handed the one typed in; the floor draws 1 and 2 characters" "$(_fsm F-1 '5') / $(_fsw F-1) / $(_fsd F-1 '5')" "5=5(13) 5=5X(13) / opened 5 [5];ended 5 [5X];editDone wrote 5X to fsHost 5;editDone fsHost 5 fired onEdit;FS-ONEDIT handed 5 holding [ 5X ] / 5 1/1;5 2/2"
_ofeq "fieldShowsT F-2 TWO: then Y typed in the FIRST: it holds 5Y and the second keeps 5X" "$(_fsm F-2 '5') / $(_fsw F-2)" "5=5Y(13) 5=5X(13) / opened 5 [5];ended 5 [5Y];editDone wrote 5Y to fsHost 5;editDone fsHost 5 fired onEdit;FS-ONEDIT handed 5 holding [ 5Y ]"
_ofeq "fieldShowsT F-0 THREE: what the fields hold as defined: counts 6, 42, 0; -3 a token; 5.5 a number; 55% a count (print leaves its sign off, the floor does not); \"6\" and hello strings; a field with no value" "$(_fsm F-0 'six|big|zero|minus|half|share') / $(_fsm F-0 'quoted|hello|empty')" "six=6(5) big=42(5) zero=0(5) minus=-3(14) half=5.5(9) share=55(5) / quoted=6(13) hello=hello(13) empty=empty(0)"
_ofeq "fieldShowsT F-0 THREE: the floor draws every one, by characters: 6 one, 42 two, 0 one (a zero shows), -3 two, 5.5 three, 55% three (its sign with it), \"6\" one, hello five (never its count); the field with no value is not drawn" "$(_fsd F-0 'six|big|zero|minus|half|share|quoted|hello|empty')" "six 1/1;big 2/2;zero 1/1;minus 2/2;half 3/3;share 3/3;quoted 1/1;hello 5/5"
_ofeq "fieldShowsT F-0b THREE: each box opened and left by Escape shows exactly what was written" "$(_fsw F-0b)" "opened six [6];left six;opened big [42];left big;opened zero [0];left zero;opened minus [-3];left minus;opened half [5.5];left half;opened share [55%];left share;opened quoted [6];left quoted;opened hello [hello];left hello"
_ofeq "fieldShowsT F-3 42 typed over six=6: a count, 42 (never 2, the length of what was typed); onEdit handed it; two characters drawn" "$(_fsm F-3 'six') / $(_fsw F-3) / $(_fsd F-3 'six')" "six=42(5) / opened six [6];ended six [42];editDone wrote 42 to fsHost six;editDone fsHost six fired onEdit;FS-ONEDIT handed six holding [ 42 ] / six 2/2"
_ofeq "fieldShowsT F-4 0 typed over it: the count 0, and it shows (one character)" "$(_fsm F-4 'six') / $(_fsd F-4 'six')" "six=0(5) / six 1/1"
_ofeq "fieldShowsT F-5 5.5 typed over the count: it is the number 5.5, not rounded; three characters" "$(_fsm F-5 'six') / $(_fsd F-5 'six')" "six=5.5(9) / six 3/3"
_ofeq "fieldShowsT F-6 a word typed over zero=0: refused by name, nothing written, zero still the count 0 and still drawn" "$(_fsb F-6 "$T/fs.e" | grep -c '^REFUSED zero -- it holds a number, and what was typed (\[word\]) is not one; nothing written, the number stays (editDone)$') / $(_fsm F-6 'zero') / $(_fsw F-6) / $(_fsd F-6 'zero')" "1 / zero=0(5) / opened zero [0];ended zero [word] / zero 1/1"
_ofeq "fieldShowsT F-7 half=5.5 emptied: refused by name, 5.5 stays and shows" "$(_fsb F-7 "$T/fs.e" | grep -c '^REFUSED half -- it holds a number, and what was typed (\[\]) is not one; nothing written, the number stays (editDone)$') / $(_fsm F-7 'half') / $(_fsd F-7 'half')" "1 / half=5.5(9) / half 3/3"
_ofeq "fieldShowsT F-8 7 typed over the number 5.5: the number 7, one character" "$(_fsm F-8 'half') / $(_fsd F-8 'half')" "half=7(9) / half 1/1"
_ofeq "fieldShowsT F-9 70% typed over share=55%: 70, its sign kept (three characters drawn)" "$(_fsm F-9 'share') / $(_fsw F-9) / $(_fsd F-9 'share')" "share=70(5) / opened share [55%];ended share [70%];editDone wrote 70 to fsHost share / share 3/3"
_ofeq "fieldShowsT F-10 -8 typed over zero: the count -8" "$(_fsm F-10 'zero') / $(_fsd F-10 'zero')" "zero=-8(5) / zero 2/2"
_ofeq "fieldShowsT F-11 42 typed over \"6\" and over hello: each holds a string and takes what is typed as a string" "$(_fsm F-11 'quoted|hello')" "quoted=42(13) hello=42(13)"
_ofeq "fieldShowsT F-12 editDone handed a text for a field holding a number, by name and with no window reading it: refused by name, 42 stays; nothing else moved on the way" "$(_fsb F-12 "$T/fs.e" | grep -c '^REFUSED big -- it holds a number, and a text (\[ abc \]) was handed for it; nothing written, the number stays (editDone) *$') / $(_fsm F-12 "$_fsN")" "1 / six=5.5(9) big=42(5) zero=-8(5) half=7(9) share=70(5) quoted=42(13) hello=42(13)"

#  ⚑ setFrameFormT -- setFrame TAKES A FORM AS WELL AS A REQUEST (Tony, 2027-01-01 08:38; Clay's GO 1 of 15:40; SEQ 967, assigned by Clod; branch
#  setframe-form). A field with a width and a height of its own is a form: setFrame makes the request itself (formReq, beside placeReq), form:= the
#  field and look:= the form's own, as showForm does. A field with neither is a request, as before. Asked of the size FIRST, so a sized field that
#  also holds form:= is laid out as the field it is (before this stroke it was read as a request and only the inner form was laid out, silently).
#  THE COUNT FIRST (a witness line in setFrame, both fleets): 2,632 calls reached setFrame, 2,626 with a form and 6 with none, and not one request
#  carried a width or a height; so no standing call changes its reading. No engine change: incant/utilities only.
#  H7 (on trunk's utilities, the nine rows run against that capture): the exit row and SF-1 to SF-5 go red (the form handed straight is refused
#  "its request holds no form", seven REFUSED lines for two; sfHost lays out sfInner). SF-6, SF-7 and SF-8 are the controls and stay green.
echo "-- setFrame takes a form as well as a request (setFrameFormT)."
perl -e 'alarm 60; exec @ARGV' "$B" "$(ip setFrameFormT)" > "$T/sff.o" 2> "$T/sff.e"; _sffx=$?
_sffl() { awk -v a="SF-LAY $1 " -v b="SF-LAYEND $1 " 'index($0,b)==1{f=0} f&&!/^SF-STAMP/{print} index($0,a)==1{f=1}' "$T/sff.o"; }
_sffs() { awk -v a="SF-LAY $1 " -v b="SF-LAYEND $1 " 'index($0,b)==1{f=0} f&&/^SF-STAMP/{print $3} index($0,a)==1{f=1}' "$T/sff.o" | head -1; }
_sffb() { awk -v a="SF-$1 $3 " -v b="SF-$2 $3 " 'index($0,b)==1{f=0} f{print} index($0,a)==1{f=1}' "$T/sff.o"; }
_ofeq "setFrameFormT exit (4: the two refusals) / sentinel / REFUSED lines" "$_sffx $(grep -c '^SETFRAMEFORM SENTINEL' "$T/sff.e") $(grep -c '^REFUSED' "$T/sff.e")" "4 1 2"
_ofeq "setFrameFormT SF-1 Tony's case, the even grid handed straight: the layout reads line for line as through its request (lines, ten rows of five)" "$([ -n "$(_sffl sfGrid)" ] && [ "$(_sffl sfGrid)" = "$(_sffl sfGridReq | head -61)" ] && echo same || echo differ) $(_sffl sfGrid | wc -l | xargs) $(_sffl sfGrid | grep -c '^		sfCol .* w=100 h=20')" "same 61 50"
_ofeq "setFrameFormT SF-2 a small form with a percent, handed straight: as through its request; half is 100 of 200" "$([ -n "$(_sffl sfPlain)" ] && [ "$(_sffl sfPlain)" = "$(_sffl sfPlainReq | head -3)" ] && echo same || echo differ) $(_sffl sfPlain | grep '^	sfHalf ' | sed 's/.*w=\([0-9]*\).*/\1/')" "same 100"
_ofeq "setFrameFormT SF-3 its look: the form's own look:= is the look it is laid out under (handed straight / the request naming that look / a request naming none / a form naming none)" "$(_sffs sfLooked) $(_sffs sfLookedReq) $(_sffs sfLookedBareReq) $(_sffs sfPlain)" "sfNight sfNight none none"
_ofeq "setFrameFormT SF-4 the definition is not written: it prints the same before and after two runs, still 50, the second run reads like the first, and the run did lay it out (half is 100)" "$([ -n "$(_sffb DEF-BEFORE RUN1 sfPlain)" ] && [ "$(_sffb DEF-BEFORE RUN1 sfPlain)" = "$(_sffb DEF-AFTER END sfPlain)" ] && echo same || echo differ) $(_sffb DEF-AFTER END sfPlain | grep -c 'sfHalf width=50;') $([ -n "$(_sffb RUN1 RUN2 sfPlain)" ] && [ "$(_sffb RUN1 RUN2 sfPlain)" = "$(_sffb RUN2 DEF-AFTER sfPlain)" ] && echo same || echo differ) $(_sffb RUN1 RUN2 sfPlain | grep -c '^	sfHalf .* w=100 ')" "same 1 same 1"
_ofeq "setFrameFormT SF-5 a sized field that holds a form is laid out as the field it is (its own frame, its own name)" "$(_sffl sfHost | head -1 | xargs)" "sfHost x=10 y=20 w=300 h=120"
_ofeq "setFrameFormT SF-6 the control: a height and no width is still a request, and the form it names is what is laid out" "$(_sffl sfHostTall | head -1 | xargs) / $(_sffl sfHostTall | grep -c '^	sfIn[AB] ')" "sfInner x=- y=- w=80 h=40 / 2"
_ofeq "setFrameFormT SF-7 a width alone and no form, and a field with neither: each a request with no form, refused by name, nothing laid out (reframeT RF-6's line)" "$(grep -c '^REFUSED sfWideOnly -- its request holds no form; write form:=theForm (setFrame)' "$T/sff.e") $(grep -c '^REFUSED sfNothing -- its request holds no form; write form:=theForm (setFrame)' "$T/sff.e") $(grep -c '^SF-NONE sf[A-Za-z]* laid 0' "$T/sff.o")" "1 1 2"
_ofeq "setFrameFormT SF-8 a request laid out after all of that reads as it did at the top" "$(awk 'index($0,"SF-LAY sfPlainReq ")==1{n++} n==2&&/^	sf/{print}' "$T/sff.o" | xargs)" "sfHalf x=- y=- w=100 h=100 sfRest x=100 y=- w=100 h=100"

#  newRoadRefusedFoot (Clay's GO 3 item 3c, Tony's ruling 2026-11-29; SEQ 810). Every capture this run left in $T is read for the line
#  "REFUSED <action> -- is marked newRoad, and its body does not build", and the result is compared BY NAME with the bank below: capture file,
#  action, count. A refused marked body can leave every stdout row green (setLook was refused in baselineTestsNew from seal 563, group 4, and no
#  row saw it: the refusal is on stderr and BN-3 / BN-4 read stdout). A capture or an action not in the bank fails this row by name.
#  THE BANK, by fixture: empty. No fixture this script runs has a marked body refused (2026-11-29).
_nrBank=''
_nrGot="$(for _nf in "$T"/*; do [ -f "$_nf" ] || continue; grep -o 'REFUSED [A-Za-z0-9]* -- is marked newRoad, and its body does not build' "$_nf" 2>/dev/null | awk -v f="${_nf##*/}" '{c[$2]++} END {for (a in c) print f, a, c[a]}'; done | sort)"
_nrNew="$(printf '%s\n' "$_nrGot" | grep -v '^$' | while IFS= read -r _nl; do printf '%s\n' "$_nrBank" | grep -qxF "$_nl" || echo "$_nl"; done)"
if [ -n "$_nrNew" ]; then
    printf '%s\n' "$_nrNew" | while IFS= read -r _nl; do echo "  FAIL  a marked newRoad body was REFUSED and is not in the bank (capture, action, count): $_nl"; done; fail=1
else
    _ofeq "marked newRoad bodies refused in this run, by capture and action, are exactly the bank (lines)" "$(printf '%s\n' "$_nrGot" | grep -c .) $([ "$_nrGot" = "$_nrBank" ] && echo same || echo "differs: $(printf '%s' "$_nrGot" | tr '\n' ',')")" "$(printf '%s\n' "$_nrBank" | grep -c .) same"
fi
if [ "$green" -lt 1 ]; then
    echo "FORMS POP FAILED -- ZERO green checks were recorded."
    echo "  That is not 'everything failed'. It is almost certainly a HELPER that"
    echo "  does not exist: the shell prints 'command not found' to stderr and"
    echo "  carries on, so the checks did not pass and did not fail -- they"
    echo "  ceased to exist. Check check/sentinel/pixel/hasmark are all defined."
    fail=1
fi
if [ $fail = 0 ]; then echo "FORMS POP PASSED -- $green checks, displayFill interpreted + jitted"
else echo "FORMS POP FAILED -- $green green, see above"; fi
rm -rf "$T"
exit $fail
