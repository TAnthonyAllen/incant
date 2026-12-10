#!/bin/sh
export INCANT_NOVIEW=1   # SEQ 686: show never opens a viewer from a script of Clod's
#  genParse ladder POP. Run from the Groups directory:  sh genLadder/pop.sh
#  Every line RUN, and EXIT STATUS CHECKED -- a POP is not passed unless the
#  process exited 0 (CLAUDE.md Testing). Prints one line per check.
#  ⚠ THE BINARY IS IDENTIFIED ON THE FIRST LINE OF OUTPUT, AND THAT IS NOT
#  DECORATION. Until 2026-07-31 this script hardcoded an absolute DerivedData
#  path belonging to a project that NO LONGER EXISTS IN THE TREE
#  (`InProcess-*`; the tree has TOK, plg and wbView). It had gone stale, and a
#  stale binary against current incant sources does not fail as a diff -- the
#  first symptom was a HANG, which reads as an infinite loop in whatever you
#  last touched. Printing the resolved path, the mtime and the size makes a
#  stale-binary run a DIFF IN THE LOG rather than a mystery, which is the same
#  move as the sentinel: convert a silent failure into a visible one.
B=${INCANT:-$HOME/bin/incant}          # Tony's canonical symlink

#  ip <name> -- resolve a fixture NAME to its path, so the incant/ layout can change
#  without touching a single row label. Falls back to incant/<name> so an unknown name
#  still produces the old error rather than an empty path.
ip () {
    for _d in incant incant/pop incant/pop/jit incant/fixits; do
        [ -f "$_d/$1" ] && { printf '%s\n' "$_d/$1"; return; }
    done
    #  missingFixtureLoud a name that resolves nowhere FAILS BY NAME -- the silent fallback ran the phantom incant/oneTest
    #  missingFixtureLoud three times (F-O28 09-28, SEQ 183, SEQ 184). ip() runs in $( ), so it leaves a marker the foot reads
    printf '  FAIL  fixture MISSING: %s -- not in incant, incant/pop, incant/pop/jit, incant/fixits\n' "$1" >&2
    mkdir -p "$T" && : > "$T/.missingFixture.$1"
    printf '%s\n' "incant/$1"
}

T=${TMPDIR:-/tmp}/genpop.$$
#  userPdf IncantForms/PDF/output.pdf is the user's (Tony, 2026-11-17); the fleet's is /tmp/incantTest.pdf (outside Dropbox since 2026-11-23). Two runs here write output.pdf --
#  Tony's tester (show(firstLight)) and showT's SH-4 -- so it is set aside now and put back at exit, whatever happens (SEQ 686;
#  found by a binary wrapper logging every run that changed it). formsPop does the same around its showT.
_userPdf=IncantForms/PDF/output.pdf
_userKeep=${TMPDIR:-/tmp}/genpop.userpdf.$$
rm -f "$_userKeep"; [ -f "$_userPdf" ] && cp -p "$_userPdf" "$_userKeep"
trap '[ -f "$_userKeep" ] && mv -f "$_userKeep" "$_userPdf"' EXIT
mkdir -p "$T"
#  helperLoud the fleet's OWN stderr is teed to a file the foot reads (SEQ 386 R0b): a helper called before its
#  helperLoud definition prints "command not found" and its rows evaporate -- the count drops and nothing says so (H5's
#  helperLoud copy-the-idiom-lose-the-helper class). /bin/sh is bash 3.2, so no command_not_found_handle; a FIFO instead.
mkfifo "$T/.errfifo" && { tee "$T/.stderr" < "$T/.errfifo" >&2 & _popTee=$!; exec 3>&2 2> "$T/.errfifo"; }
fail=0

if [ ! -x "$B" ]; then
    echo "  FAIL  binary not executable: $B"; exit 1
fi
echo "  bin   $B"
echo "  bin   $(ls -lL "$B" | awk '{print $5" bytes  "$6" "$7" "$8}')"

#  ⚠ IS THE BINARY BUILT FROM THE SOURCE ON DISK? Added 2026-09-05, and it is
#  rule H1's second half: H1 says ECHO the binary, this says CHECK it against
#  what it claims to be built from. A stale binary does not fail as a diff.
#
#  ⚠ PAID FOR ON 2026-09-05, and the switch it was paid for is now GONE while
#  the check outlives it -- which is the point. jitContext.h read
#  `gNoUnwrap = 0` while the installed binary had been built at 1: flipped,
#  tested, the SOURCE flipped back, no rebuild. The fleet read 141 green against
#  a sealed 197 and looked like a catastrophic regression. It was THE OTHER
#  PROGRAM, and nothing in the tree could say so -- the source was right about
#  itself, the binary was right about itself, and only the PAIR was wrong.
#  ⚠ THE LESSON GENERALISES PAST THAT ONE FLAG: when a switch lives in SOURCE
#  and its effect lives in a BUILD, reading the switch is not reading the
#  system. Bear-trap #49.
#  ⚠ CONTENT, NOT MTIMES (Tony, 2026-10-20). The mtime check cried wolf after every seal: dirCheck's closing bare retok
#  rewrites every .h with identical bytes, so the headers were always "newer" than the binary. The record below holds the
#  binary's md5 and the md5 of every source it checks. A new binary md5 means a rebuild happened: re-record, no warning.
#  Same binary, any source changed: STALE, by name. Like the mtime check, it assumes a rebuild used the current tree.
_rec=genLadder/.binRecord
_binmd5=$(md5 -q "$(readlink "$B" 2>/dev/null || echo "$B")" 2>/dev/null)
_cur=$(md5 -r *.rtn *.twk *.h 2>/dev/null | sort -k2)
if [ ! -f "$_rec" ] || [ "$(head -1 "$_rec")" != "BIN $_binmd5" ]; then
    { echo "BIN $_binmd5"; echo "$_cur"; } > "$_rec"
    echo "  bin   new binary: $(echo "$_cur" | wc -l | tr -d ' ') sources recorded against it"
else
    #  no process substitution: pop.sh runs under sh, where `<(...)` is a syntax error that would leave this empty and SILENT
    tail -n +2 "$_rec" > "$_rec.was"; echo "$_cur" > "$_rec.now"
    _changed=$(diff "$_rec.was" "$_rec.now" | sed -n 's/^> [0-9a-f]* //p; s/^< [0-9a-f]* //p' | sort -u | tr '\n' ' ')
    rm -f "$_rec.was" "$_rec.now"
    if [ -n "$_changed" ]; then
        echo "  ⚠ STALE  source changed since this binary was recorded: $_changed-- REBUILD BEFORE BELIEVING ANY ROW BELOW."
        echo "           Every number in this run is about a program that is not the source on disk."
    fi
fi

#  ===========================================================================
#  THE KITCHEN LAW, 2026-08-04. Clean kitchen is not declared while anything
#  working sits uncommitted -- "clean" means the fleet is green AND git status
#  is quiet, in BOTH repos, Groups and support. Work-in-progress that is
#  deliberately unfinished may ride uncommitted while it is the live task; the
#  moment it becomes SUBSTRATE -- a pin moves on it, a baseline is captured over
#  it, anything else builds on top -- it commits first.
#
#  ⚠ PRINT, DO NOT GATE, and the choice is deliberate. Gating on a clean tree
#  would fail this POP during legitimate mid-task work, which trains people to
#  bypass the check -- the same erosion as leaving a signed diff red. VISIBILITY
#  IS THE ENFORCEMENT; the law supplies the judgement about when visible dirt is
#  acceptable (live task) versus overdue (substrate). So this block can never
#  set fail, and it prints a count with its value rather than staying silent
#  when clean (H4) -- "trees clean" is an assertion, silence is not.
#
#  BOTH REPOS, because groups.ext is the standing counterexample: it is a real
#  build dependency, it lives outside this repo, and it is tracked in the
#  SUPPORT repo -- so `git status` here will never show it and a Groups-only
#  check would report a clean kitchen over an uncommitted layout change.
#  ===========================================================================
#  THIRD LEG, 2026-08-05: PUSHED. Clean kitchen = fleet green + trees quiet +
#  PUSHED. Committed-but-unpushed history is the uncommitted pile one level up,
#  and it reached 118 before anyone counted it -- the same way the working-tree
#  pile reached 109. Dropbox rewrote a tracked file mid-session on 2026-08-04, so
#  "it is safe on disk" is not a property this tree has.
#  ⚠ NO FETCH HERE, DELIBERATELY. The count is against the last-known remote ref,
#  so a POP never blocks on the network and never fails because GitHub is slow.
#  It reads stale-low, never stale-high -- it can under-report being ahead, never
#  over-report -- so it cannot manufacture a false alarm, only miss one, which is
#  the right direction for a line that is printed and not gated.
gdirt=$(git status --porcelain 2>/dev/null | wc -l | tr -d ' ')
sdirt=$(git -C "$HOME/data/support" status --porcelain 2>/dev/null | wc -l | tr -d ' ')
gahead=$(git rev-list --count @{u}..HEAD 2>/dev/null || echo "?")
sahead=$(git -C "$HOME/data/support" rev-list --count @{u}..HEAD 2>/dev/null || echo "?")
echo "  tree  Groups: $gdirt uncommitted, $gahead unpushed   support: $sdirt uncommitted, $sahead unpushed"
if [ "$gahead" != "0" ] || [ "$sahead" != "0" ]; then
    echo "        ^ UNPUSHED history. Not a failure -- but clean kitchen has three"
    echo "          legs now, and this is the third."
fi
if [ "$gdirt" != "0" ] || [ "$sdirt" != "0" ]; then
    git status --porcelain 2>/dev/null | sed 's/^/          Groups   /'
    git -C "$HOME/data/support" status --porcelain 2>/dev/null | sed 's/^/          support  /'
    echo "        ^ NOT a failure. Live-task WIP is legitimate; substrate is not."
    echo "          A wakeup reseal or session close over this either names it or is false."
fi

green=0
parked=0

check () {                      # check <name> <expected-exit> <actual-exit>
    if [ "$2" = "$3" ]; then echo "  ok    $1"; green=$((green+1))
    else echo "  FAIL  $1 (exit $3)"; fail=1; fi
}
diffcheck () {                  # diffcheck <name> <target> <actual>
    if diff "$2" "$3" > "$T/d" 2>&1; then echo "  ok    $1"; green=$((green+1))
    else echo "  FAIL  $1"; sed 's/^/          /' "$T/d"; fail=1; fi
}

sentinel () {                   # sentinel <name> <file> <text>
    #  ⚠ THIS HELPER WAS MISSING UNTIL 2026-08-01 AND THE CALL SITE AT THE
    #  manyScratch CHECK SILENTLY EVAPORATED. It was copied from printPop.sh
    #  along with the idiom but the DEFINITION was not, so every run printed
    #  `pop.sh: line N: sentinel: command not found` and CARRIED ON: the check
    #  did not increment green, did not set fail, and the suite still reported
    #  PASSED. It neither passed nor failed -- it ceased to exist.
    #  THIS IS STANDING RULE H2's OWN FAILURE MODE INSIDE THE HARNESS THAT
    #  ENFORCES H2 -- a sentinel that is never checked -- and it is the second
    #  instance on this project after incant/jiquery's three stop() calls.
    #  Found by minionA round 3, which was told not to fix it because the brief
    #  pinned the count. It was right to report rather than repair.
    if grep -qF "$3" "$2"; then echo "  ok    $1"; green=$((green+1))
    else echo "  FAIL  $1 -- THE RUN TRUNCATED. A row stopped parsing and every"
         echo "        row after it was silently dropped, at exit 0. Find the row"
         echo "        that stopped parsing, not the row that diffed."; fail=1; fi
}
#  fdRow SEQ 345 (defined HERE, beside check and sentinel, since SEQ 347: callers above its first home met "command not found"): a row pinned at TODAY's value with the INTENDED value beside it (R1: the interpreted road is the oracle). Green
#  when they agree; BORN RED while it still reads its today-pin; MOVED for anything else.
fdRow () {
    if [ "$2" = "$4" ]; then echo "  ok    $1 = [$2]"; green=$((green+1))
    elif [ "$2" = "$3" ]; then echo "  FAIL  $1 born red (SEQ 345): today [$2], intended [$4]"; fail=1
    else echo "  FAIL  $1 MOVED: reads [$2], pinned today [$3], intended [$4]"; fail=1; fi
}
_epk () { awk -v k="$1" '$1=="EPK" && $2==k {print $3; exit}' "$T/ept.e"; }

#  PARKED CHECKS -- Tony's reclassification, 2026-08-01. A parked check RUNS and
#  REPORTS exactly like any other; the only difference is that its failure does
#  not fail the suite, because the answer it would be measured against has not
#  been chosen yet.
#
#  ⚠ IT IS NOT A SKIP, AND THE DIFFERENCE IS THE WHOLE DESIGN. A skipped check
#  passes by being absent, which is standing rule H4's failure mode exactly. A
#  parked check still executes the fixture, still prints its real state, and --
#  the part that matters -- GOES LOUD IF IT STARTS PASSING. A pin that silently
#  begins to hold is how a parked item becomes a forgotten item.
parkcheck () {                  # parkcheck <name> <expected-exit> <actual-exit>
    if [ "$2" = "$3" ]; then echo "  ok    $1"; green=$((green+1))
    else echo "  park  $1 (exit $3)  -- old-design pin, semantics parked with Tony"
         parked=$((parked+1)); fi
}
parkdiff () {                   # parkdiff <name> <target> <actual>
    if diff "$2" "$3" > "$T/d" 2>&1; then
        echo "  WOKE  $1 -- A PARKED PIN NOW PASSES."
        echo "        Tony's offline iterator work may have landed. Re-pin it against the"
        echo "        semantics he chose and take it off the parked list; do not leave it here."
        green=$((green+1))
    else echo "  park  $1  -- old-design pin, semantics parked with Tony"
         parked=$((parked+1)); fi
}

#  ============================================================================
#  RULE H5 -- A FIXTURE MUST NOT BE ABLE TO DELETE THE REST OF THE SUITE.
#  Adopted 2026-08-02, paid for the same day.
#
#  `incant/iterT1m` began to HANG rather than return, so pop.sh never reached
#  its own summary line, its own exit status, or the eleven checks below the
#  iterator block. Those checks did not fail and did not pass -- like the
#  missing `sentinel` helper above, THEY CEASED TO EXIST, and the operator sees
#  a terminal that is merely quiet. Worse than the sentinel case, because there
#  is no output at all to be suspicious of.
#
#  ⚠ AND THE FIXTURE THAT DID IT WAS A **PARKED** ONE. The parked mechanism was
#  built so that a fixture whose answer is not yet chosen cannot fail the suite
#  -- and it does that job perfectly. It never contemplated a parked fixture
#  taking the suite hostage by never returning at all. So the containment was
#  real but one dimension short: it bounded the VERDICT and not the RUN.
#
#  Every fixture now runs under a wall-clock cap. A timeout is reported as its
#  own kind of failure, LOUDLY and by name -- never as a diff, because a killed
#  process yields truncated output and a truncation diff names the wrong row.
#  `timeout(1)` is not on macOS, hence the sleep-and-kill; 137 is the SIGKILL
#  that produces, and it is mapped to 124 so it reads like GNU timeout's.
#  Override the cap with POPCAP=<seconds> when a slow machine needs room.
#  ============================================================================
#  ⚠ TWO RUNNERS, AND THE SPLIT IS LOAD-BEARING, NOT STYLE. `run1` merges the
#  streams IN THE CHILD (`2>&1`) exactly as the old call sites did, so ordering
#  by flush is preserved byte for byte; capturing them apart and concatenating
#  afterwards would reorder every merged baseline. `run2` keeps them apart,
#  which is what iterT1's ORDER assertion needs.
POPCAP=${POPCAP:-90}
#  capB (SEQ 512 R3): a DIRECT binary run -- one whose output feeds a pipe, a capture or a check rather than _cap -- goes
#  through this wrapper, so it is capped like every other run (H5). It is a SCRIPT, not a function: `VAR=x func` persists
#  VAR after the call in POSIX sh, and several of these runs carry INCANT_JIT_DUMP=1. A run killed at the cap says so on
#  stderr by name and leaves a marker the foot reads (it may run inside $( ), where fail=1 cannot reach).
mkdir -p "$T"
CB="$T/capB"
cat > "$CB" <<CAPB
#!/bin/sh
perl -e 'alarm shift; exec @ARGV' "\$POPCAPB" "$B" "\$@"
rc=\$?
if [ \$rc = 142 ]; then
    echo "  FAIL  \$(basename "\$1") TIMED OUT after \${POPCAPB}s -- KILLED by the cap, not failed" >&2
    : > "$T/.timedOut.\$(basename "\$1")"
fi
exit \$rc
CAPB
chmod +x "$CB"
POPCAPB=$POPCAP; export POPCAPB
_cap () {                       # _cap <fixture> -- caller has already redirected
    _p=$!
    #  The watchdog is launched inside a brace group whose stderr is discarded,
    #  because reaping it makes the shell announce `Terminated: 15` on EVERY
    #  fixture -- 9 lines of job-control noise per run, in a log whose whole job
    #  is to be diffed. Same reasoning as the FAIL text: an instrument that adds
    #  its own chatter to the evidence is an instrument that will be misread.
    { ( sleep "$POPCAP"; kill -9 $_p 2>/dev/null ) >/dev/null 2>&1 & } 2>/dev/null
    _w=$!
    wait $_p; _ec=$?
    { kill $_w 2>/dev/null; wait $_w 2>/dev/null; } 2>/dev/null
    if [ $_ec = 137 ]; then
        echo "  FAIL  $1 TIMED OUT after ${POPCAP}s -- KILLED, not failed."
        echo "        Its capture is TRUNCATED, so every diff below it would name"
        echo "        the wrong row. Fix the hang before reading anything else."
        #  ⚠ A TIMEOUT FAILS THE SUITE EVEN ON A **PARKED** FIXTURE, and that is
        #  the point of H5 rather than an oversight in it. Parking suspends a
        #  VERDICT -- "the answer this would be measured against has not been
        #  chosen" -- and a hang is not a wrong answer, it is the absence of a
        #  run. Nobody parked that. Letting parkcheck absorb a 124 would restore
        #  exactly the silence H5 exists to remove, one layer further in.
        fail=1
        return 124
    fi
    return $_ec
}
run1 () { $B "$(ip "$1")" > "$2" 2>&1      & _cap "$1"; }   # merged
run2 () { $B "$(ip "$1")" > "$2" 2> "$3"   & _cap "$1"; }   # split

#  RETIRED 2026-09-26 (SEQ 191, the C++ emitter retires by mapping): "genScratch runs",
#  "genScratch sentinel" -- successor shapeBodyT (per-shape generated body on the kant road);
#  "popScratch runs" -- no home: a question about the emitter itself (its plan layer).
run1 oneTest "$T/one";       check "oneTest runs"     0 $?
run1 jsonTest "$T/jsn";      check "jsonTest runs"    0 $?

#  SMOKE CHECK ONLY -- EXIT CODE, NO GOLDEN DIFF (Clay's ruling, 2026-07-31).
#  incant/baselineTests is the ONLY fixture that reaches testUnitTests, so the
#  whole unitTests surface -- printDefinition, stringTest, xpTest -- hangs off
#  it, and it was in NO pop script. On 2026-07-31 it SEGFAULTED while all three
#  POPs stayed green. Its golden moves whenever a unitTests fixture's text
#  moves, which is a different maintenance contract from the ladder targets, so
#  only the exit code is asserted here. Promote to a diffcheck if that contract
#  ever stabilises.
#
#  ⚠⚠ AND IF YOU ARE THE PERSON SWITCHING ON THAT CONTENT DIFF, READ THIS FIRST.
#  incant/baselineTests.golden IS A DELIBERATELY MIXED ARTIFACT AS OF 2026-09-01.
#  Its testOR row (line 16) was re-pinned that day under Tony's ruling -- the
#  function is correct as designed and the pin was eleven weeks stale. Its OTHER
#  TWO drifted clusters were left STALE ON PURPOSE, parked by the same ruling and
#  still unattributed:
#        lines 65-66   second=56 / third=WTF?   (values disappearing)
#        lines 70-71   width=50% / text         (see incant/fixits/goldenDrift)
#  ⚠ 2026-10-03 (SEQ 286): line 5 re-blessed (ifTest test:); lines 44-45 (Saw grup x2,
#  unitTests:204 reads through the cursor) joined the unpinned set. All three: fixIts F-139.
#  ⚠ 2026-11-05 (SEQ 535): testSetFrame added (SEQ 535). Its block is the golden's only new text; no other line moved.
#  ⚠ 2026-11-21 (SEQ 727, G3 item 1): sumple respelled as a row level; its printDefinition (two lines) became three. No other line moved.
#  So a content diff turned on today comes up RED ON TWO CLUSTERS BY DESIGN. That
#  is the pin being honest, NOT a regression -- do not "fix" it by re-pinning
#  them, which is precisely the move goldenDrift's clause 2 prohibits: re-pinning
#  an unattributed drift banks an unknown breakage as normal, permanently, and no
#  later reader can tell the difference. Attribute first, then pin.
run1 baselineTests "$T/base"; check "baselineTests runs (smoke, exit code only)" 0 $?
#  ⚠ AND ITS COMPLETENESS IS ASSERTED SEPARATELY, per standing harness rule H2.
#  Exit-code-only is exactly the shape a truncated run passes: an incant parse
#  failure abandons the rest of the file and still exits 0. baselineTests has no
#  sentinel of its own (its output is testUnitTests', not ours to stamp), so the
#  completeness marker is the LAST LINE OF ITS GOLDEN -- which only appears if
#  the run reached the end. This is a presence check on one line, not the golden
#  diff that ruling 3 deliberately declined.
#  listReturns SEQ 567 R0 (Tony): unitTests' list rule gets an explicit `return *actionLabel;` (F-146, option b); its output in
#  the golden must not move. Both blocks (header + five entries) against the golden's same lines, and both must be there.
_lst=$(grep -A5 '^list tests the for statement:' "$T/base" | tr '\n' '|'); _lstG=$(grep -A5 '^list tests the for statement:' "$(ip baselineTests).golden" | tr '\n' '|')
if [ "$_lst" = "$_lstG" ] && [ "$(grep -c '^list tests the for statement:' "$T/base")" = 2 ]; then
    echo "  ok    baselineTests list's output = the golden's, both blocks (F-146: list hands back its label explicitly)"; green=$((green+1))
else echo "  FAIL  baselineTests list's output moved from the golden -- got [$_lst] want [$_lstG]"; fail=1; fi
#  testRecursion SEQ 374 R3 (Tony): recurSaveT's four cases copied into unitTests (the fleet rows stay in recurSaveT) -- f(4) a
#  local across the call, g(4) the argument after the call, h / k(5 - 1) callee arithmetic beside a computed argument.
#  On the engine before the SEQ 374 cure it read 10 4 104 10.
#  (inline, not kindRow: kindRow is defined further down and a call here would evaporate -- measured, stderr "command not found")
_utr="$(sed -n 's/^testRecursion: should be 10 10 4 4. They are //p' "$T/base" | xargs)"
if [ "$_utr" = "10 10 4 4" ]; then
    echo "  ok    baselineTests testRecursion (unitTests' copy of recurSaveT) = [$_utr]"; green=$((green+1))
else
    echo "  FAIL  baselineTests testRecursion (unitTests' copy of recurSaveT) -- got [$_utr] want [10 10 4 4]"; fail=1
fi
#  testRecursion's JIT cases, SEQ 381 R1 (Tony; SEQ 375 R3): the same four, each through its own driver compiled by
#  testing() before the interpreted calls. Pinned at today's jitted value; intended 10 10 4 4 (= the interpreted road).
#  All four agree since the argument slot (SEQ 380); before it F and G recursed on the baked 4 until the stack died.
_utj="$(sed -n 's/^testRecursion jitted: should be 10 10 4 4. They are //p' "$T/base" | xargs)"
if [ "$_utj" = "10 10 4 4" ]; then
    echo "  ok    baselineTests testRecursion JITTED = interpreted (intended 10 10 4 4) = [$_utj]"; green=$((green+1))
else
    echo "  FAIL  baselineTests testRecursion JITTED = interpreted -- got [$_utj] want [10 10 4 4]"; fail=1
fi
#  formatTestRow SEQ 452 R1 (string-lead): formatTest is in testUnitTests; on the old road a format applies to the expression
#  BEFORE it, so `"Formatted" #12s` right-justifies Formatted in 12. H7 (measured, single fixture, restored by md5): StringXP led
#  by `#` again -> `is Formatted 12 s maybe` (the #12s read as a string expression).
_uft="$(sed -n 's/.*formatTest: \t\(.*\)/\1/p' "$T/base")"
if [ "$_uft" = "is    Formatted maybe " ]; then
    echo "  ok    baselineTests formatTest (old road: the format applies to the expression before it) = [$_uft]"; green=$((green+1))
else
    echo "  FAIL  baselineTests formatTest -- got [$_uft] want [is    Formatted maybe ]"; fail=1
fi
#  testSetFrame (Tony, SEQ 535, 2026-11-05): setFrame's trace, by value, depth kept (a tab reads >). UNBLESSED: pinned at TODAY'S values; Tony's reading of the trace becomes the intended values. stderr is filtered, because the merged file interleaves it.
#  RE-PINNED 2026-11-07 (Tony's offline status: tester's setFrame replaces utilities'): the old pin was the refused setFrame, no child framed. Every child is framed now, and the sizes sum to the parent (sample's heights 63 62 12 63 = 200). The filter keeps the Setting line, the count and the frame lines, because setFrame's dumpContents now prints the wrap text and its apostrophe kills xargs. tsfCount read the cursor holder and said "no frame" for every child, framed or not; it reads *grup now (unframed sample 9 of 9, framed 0 of 9, one run).
#  RE-PINNED 2026-11-07, probe lines removed from utilities' setFrame (SEQ ___ R1): the Setting frame for lines and dumpContents left setFrame; the frames are unchanged and the range now opens at the count line. Still UNBLESSED.
_tsf="$(sed -n '/^testSetFrame simple/,/^testSetFrame end/p' "$T/base" | grep -E '^testSetFrame |x=[^ ]+ y=[^ ]+ w=[^ ]+ h=' | tr '\t' '>' | xargs)"
_tsfW="testSetFrame simple children with no frame: 0 of 3 simple x=100 y=100 w=250 h=212 >quinto x=100 y=100 w=150 h=212 >sexto x=250 y=100 w=50 h=12 >fifth x=300 y=100 w=50 h=212 testSetFrame sample children with no frame: 0 of 9 sample x=300 y=450 w=400 h=200 >second x=300 y=450 w=400 h=63 >third x=300 y=513 w=400 h=62 >>wrap x=300 y=513 w=100 h=62 >>>one x=300 y=513 w=100 h=62 >>two x=400 y=513 w=100 h=62 >>three x=500 y=513 w=200 h=62 >>>stuff x=500 y=513 w=200 h=62 >fourth x=300 y=575 w=400 h=12 >fifth x=300 y=587 w=400 h=63 testSetFrame end"
if [ "$_tsf" = "$_tsfW" ]; then
    echo "  ok    baselineTests testSetFrame UNBLESSED, today's values = [$_tsf]"; green=$((green+1))
else
    echo "  FAIL  baselineTests testSetFrame UNBLESSED MOVED -- got [$_tsf] want [$_tsfW]"; fail=1
fi
if [ -s "$T/base" ] && tail -1 "$(ip baselineTests.golden)" | grep -qFf - "$T/base"; then
    echo "  ok    baselineTests reached its end (completeness, not content)"; green=$((green+1))
else
    echo "  FAIL  baselineTests TRUNCATED -- exited 0 without reaching its last line"; fail=1
fi

#  ============================================================================
#  baselineTestsNew -- baselineTests' NEW-ROAD half, in its own process (SEQ 277 R2, 2026-10-03).
#  parser(Start) runs before testUnitTests(), so every unitTests action body is parsed on the
#  new road at its first call. Compared against baselineTests' run ABOVE ($T/base), not against
#  the golden. The fixture's own header says why each row is shaped as it is.
#  BN-3 and BN-4 are both plain agreements. BN-4 was PINNED RED under F-138 (the generated FOR
#  attached no LoopRestrict, so `for x in y; attributes|members` walked every child) until the
#  cure merged at a342b75 (stroke 1.1a + cure (c)); un-pinned under SEQ 285 R2, F-138 closed.
#  ⚠ STRIPPING: parser(Start)'s generation trace is cut through "setParse ended and that ends
#  compileRules", and the generator's BrancheS warning is filtered BY NAME (the parser file is
#  Tony's; the quieting lives here). BN-2 asserts the cut line is present, so a parser(Start)
#  that stopped running cannot pass BN-3/BN-4 by quietly becoming the old road again (H7).
#  ⚠ SPLIT STREAMS (run2), NOT MERGED, and the reason was measured on the first run: stdout is
#  block-buffered and stderr is not, so in a merged capture the stderr sentinel landed MID-LINE
#  inside a stdout buffer boundary ("outer-then, inner-then BASELINENEW SENTINEL"), and filtering
#  the sentinel line deleted a real output line -- BN-3 went red on an artifact of the capture.
#  The sentinel is checked on stderr; the comparisons read stdout only.
run2 baselineTestsNew "$T/baseN" "$T/baseN.err"; check "baselineTestsNew runs" 0 $?
sentinel "baselineTestsNew reached its end (BASELINENEW SENTINEL)" "$T/baseN.err" "BASELINENEW SENTINEL"
#  exposedA SEQ 329 R0 (Tony), bucket (a), switch on: green on trunk by luck -- bodies built from bare reads of 1; with D1 the real body is generated and the candidate refuses it at compile.
if grep -q "^setParse ended and that ends compileRules" "$T/baseN"; then
    echo "  ok    baselineTestsNew BN-2 parser(Start) ran -- the new road is on"; green=$((green+1))
else
    echo "  FAIL  baselineTestsNew BN-2 no generation trace -- parser(Start) did not run; BN-3/BN-4 would compare the old road with itself"; fail=1
fi
#  blankLines 2026-11-12: the ^$ inside the alternation never matched under /bin/sh's grep, so blank lines were kept and the heads agreed only while
#  both roads printed the same number ahead of the first test. An include added to utilities (forms) prints one more on the old road alone (the
#  new road's are cut with its generation trace), and BN-3 read differ on that line. Blank lines now go in their own grep; nothing else is filtered.
_bnfilt () { grep -v "^stop:\|^Search list\|rules should not have data and a list\|BASELINENEW SENTINEL" | grep -v '^$'; }
sed '1,/^setParse ended and that ends compileRules/d' "$T/baseN" > "$T/baseN.run"
#  jitRecurOwnRow SEQ 381 R1: testRecursion's JIT block -- from its first jitRunAction to the "testRecursion jitted:" line -- is
#  cut from BOTH heads by name and asserted on its own row below. Measured 2026-10-18: on the new road testing() compiles each
#  driver's GENERATED PARSE BODY (term calls, a short-circuit chain), not its code block, so the four read 999 (intended
#  10 10 4 4) -- a new-road disagreement that predates the argument slot and is now visible. Every other head line still diffs.
#  jitRecurOwnRow CURED SEQ 382 R2: the selector was never the body -- processCode ran the drive with jitting ON, so BlocK's
#  jitRecurOwnRow generated parse body was emitted instead of run. processCode now drives with jitting off; the row reads 10 10 4 4.
_bnjit () { awk '/^=== jitRunAction: entering on testRecurJF ===/{skip=1} !skip{print} /^testRecursion jitted:/{skip=0}'; }
awk '/^sumple=/{exit} {print}' "$T/base"     | _bnjit | _bnfilt > "$T/bo.head"
awk '/^sumple=/{exit} {print}' "$T/baseN.run" | _bnjit | _bnfilt > "$T/bn.head"
_bnj="$(sed -n 's/^testRecursion jitted: should be 10 10 4 4. They are //p' "$T/baseN.run" | xargs)"
if [ "$_bnj" = "10 10 4 4" ]; then
    echo "  ok    baselineTestsNew testRecursion JITTED on the new road = the old road (born red 2026-10-18, green since SEQ 382) = [$_bnj]"; green=$((green+1))
else
    echo "  FAIL  baselineTestsNew testRecursion JITTED on the new road -- got [$_bnj] want [10 10 4 4] (999 = the parse ran under jitting, SEQ 382)"; fail=1
fi
awk '/^sumple=/{p=1} p'         "$T/base"     | _bnfilt > "$T/bo.tail"
awk '/^sumple=/{p=1} p'         "$T/baseN.run" | _bnfilt > "$T/bn.tail"
#  vacuity guard (H4): two empty heads agree; the head today is 56 lines
if [ "$(wc -l < "$T/bo.head")" -ge 40 ] && [ -s "$T/bo.tail" ]; then
    #  BN-3 PINNED RED 2026-10-28 (Tony, SEQ 452 R2): a format with no flags does not parse under parser(Start); the generated
    #  parser's optional-term handling never lets the flags term miss; pre-existing, exposed when # stopped leading strings.
    #  So formatTest's body fails on the new road and its line is missing. "formatTest-missing" = equal once that one line is
    #  taken out of the old road's head; anything else reads "differ". Docketed (SEQ 452 R3): BN-3 green, with its own H7.
    perl -0pe 's/formatTest: \tis    Formatted maybe \n//' "$T/bo.head" > "$T/bo.headNoFmt"
    if cmp -s "$T/bo.head" "$T/bn.head"; then _bn3=same
    elif cmp -s "$T/bo.headNoFmt" "$T/bn.head"; then _bn3=formatTest-missing
    else _bn3=differ; diff "$T/bo.head" "$T/bn.head" | head -10 | sed 's/^/          /'; fi
    if [ "$_bn3" = same ]; then echo "  ok    baselineTestsNew BN-3 everything before printDefinitions agrees with the old road = [same]"; green=$((green+1))
    elif [ "$_bn3" = formatTest-missing ]; then echo "  FAIL  baselineTestsNew BN-3 everything before printDefinitions agrees with the old road born red (SEQ 452 R2): today [formatTest-missing], intended [same]"; fail=1
    else echo "  FAIL  baselineTestsNew BN-3 MOVED: reads [$_bn3], pinned today [formatTest-missing], intended [same]"; fail=1; fi
else
    echo "  FAIL  baselineTestsNew BN-3 VACUOUS -- the old-road head is $(wc -l < "$T/bo.head") lines (want >= 40) or its tail is empty"; fail=1
fi
#  exposedA SEQ 329 R0 (Tony), bucket (a), switch on: green on trunk by luck -- bodies built from bare reads of 1; with D1 the real body is generated and the candidate refuses it at compile.
diffcheck "baselineTestsNew BN-4 printDefinitions agrees with the old road" "$T/bo.tail" "$T/bn.tail"

#  ============================================================================
#  ⚑ optFlagsT -- SEQ 454 R1 (Tony, 2026-10-29): BN-3's certificate, PRE-REGISTERED ON TRUNK. One action per format, run
#  on the old road (the fixture as it is) and on the new road (the same file with parser(Start) after its search line,
#  baselineTestsNew's shape), one process each. A row compares the new road's OF-n line with the old road's. BORN RED on
#  trunk: the flagless formats (OF-1..OF-5: #12s #s #.3f #8.2f #5d) fail to parse under parser(Start) and print nothing,
#  because a repeated set term ([..]+) is a group and setParseWalk installs no method for a group (SEQ 453). The flagged
#  formats (OF-6..OF-8: #-12s #-s #012d) agree today and must stay. Cure: SEQ 454 option (a), branch optional-flags.
_ofF=$(ip optFlagsT)
run2 optFlagsT "$T/of.o" "$T/of.e"; check "optFlagsT runs (old road)" 0 $?
sentinel "optFlagsT old road reached its end (OPTFLAGS SENTINEL)" "$T/of.e" "OPTFLAGS SENTINEL"
sed 's/^search OptFlagsT Generating UnitTests Utilities list;$/&\
parser(Start);/' "$_ofF" > "$T/ofNew.k"
perl -e 'alarm 60; exec @ARGV' "$B" "$T/ofNew.k" > "$T/ofn.o" 2> "$T/ofn.e"; check "optFlagsT runs (new road)" 0 $?
sentinel "optFlagsT new road reached its end (OPTFLAGS SENTINEL)" "$T/ofn.e" "OPTFLAGS SENTINEL"
#  H7-shaped guard: a new-road run whose parser(Start) did not happen would compare the old road with itself
#  kindRow is defined far below (pop.sh:5614), so these rows compare inline -- a call to it here would evaporate (copy the idiom, lose the helper)
_ofeq () { if [ "$2" = "$3" ]; then echo "  ok    $1 = [$3]"; green=$((green+1)); else echo "  FAIL  $1 -- got [$2] want [$3]"; fail=1; fi; }
_ofeq "optFlagsT new road ran parser(Start)" "$(grep -c '^setParse ended and that ends compileRules' "$T/ofn.o")" "1"
_ofl () { grep "OF-$2 \[" "$1" | head -1; }
for _n in 1 2 3 4 5 6 7 8; do
    _ofo=$(_ofl "$T/of.o" $_n); _ofv=$(_ofl "$T/ofn.o" $_n)
    #  vacuity guard (H4): the oracle line must be there, or a missing new-road line would agree with nothing
    if [ -z "$_ofo" ]; then echo "  FAIL  optFlagsT OF-$_n VACUOUS -- the old road printed no OF-$_n line"; fail=1; continue; fi
    case $_n in
        1|2|3|4|5) fdRow "optFlagsT OF-$_n a flagless format parses under parser(Start), as the old road prints it" "$_ofv" "" "$_ofo" ;;
        *)         _ofeq "optFlagsT OF-$_n a flagged format under parser(Start) = the old road" "$_ofv" "$_ofo" ;;
    esac
done
#  formatTest on the new road, read by value (BN-3 reads it only as a whole-head agreement) -- unanchored: it prints on stringTest's line, on both roads
fdRow "baselineTestsNew formatTest on the new road" "$(grep -o 'formatTest: .*' "$T/baseN.run" | head -1)" "" "$(printf 'formatTest: \tis    Formatted maybe ')"

#  ============================================================================
#  ⚑ defineOwnT -- SEQ 457 R0 (Tony, 2026-10-29): defineCapture Shape A's certificate, PRE-REGISTERED ON TRUNK. A definition's
#  own name that resolves outside its registry and arrives WITH A VALUE gets its own node (aCTionTraiT, under NewGroup only).
#  BORN RED on trunk: DO-1 Grokking's counter reads data 5 (unitTests' counter=0 wrote into it), DO-3/4 the stop / compile
#  commands carry DesignDocs' prose (13), DO-7/8 KantGrammar's loopOn* share Grokking's body, DO-10 GroupFields' taG accessor
#  holds DoTagT's ENCLOSING (13). Agree today and must stay: DO-2, DO-5/6, the DO-7/8 values, DO-9 (a bare reference shares its
#  body), DO-11. Identity is addrOf's BODY column (H13). The intended references ride on existing rows (fleet row for row).
run2 defineOwnT "$T/dow.o" "$T/dow.e"; check "defineOwnT runs" 0 $?
sentinel "defineOwnT reached its end (DEFINEOWN SENTINEL)" "$T/dow.e" "DEFINEOWN SENTINEL"
_dov () { grep "^$1" "$T/dow.e" | head -1 | sed 's/.*= *//' | xargs; }
_dob () { awk -v a="$1 $2" 'index($0,a)==1 {f=1; next} f && /^ADDROF/ {sub(/.*body=#/,""); sub(/ .*/,""); print; exit}' "$T/dow.e"; }
_dos () { if [ -n "$(_dob $1 Grokking)" ] && [ "$(_dob $1 Grokking)" = "$(_dob $1 "$2")" ]; then echo same; elif [ -n "$(_dob $1 "$2")" ]; then echo own; else echo missing; fi; }
fdRow "defineOwnT DO-1 Grokking's counter keeps its digit set (data kind)" "$(_dov 'DO-1 Grokking counter')" "5" "3"
_ofeq "defineOwnT DO-2 UnitTests' counter is its own 0 (data kind, value)" "$(grep '^DO-2 ' "$T/dow.e" | sed 's/.*datA= *//; s/ value= */ /' | xargs)" "5 0"
fdRow "defineOwnT DO-3 cOMMANDs stop carries no data" "$(_dov 'DO-3 cOMMANDs stop')" "13" "0"
fdRow "defineOwnT DO-4 cOMMANDs compile carries no data" "$(_dov 'DO-4 cOMMANDs compile')" "13" "0"
_ofeq "defineOwnT DO-5 DesignDocs' stop keeps its prose" "$(_dov 'DO-5 DesignDocs stop')" "Immediate method for the stop command."
_ofeq "defineOwnT DO-6 DesignDocs' compile keeps its prose" "$(_dov 'DO-6 DesignDocs compile')" "compiles a rule parse generated in the parser incantation."
_ofeq "defineOwnT DO-7 KantGrammar's loopOnAttributes has Grokking's value" "$(_dov 'DO-7 loopOnAttributes values')" "attributes and attributes"
fdRow "defineOwnT DO-7 KantGrammar's loopOnAttributes has its own body" "$(_dos DO-7 KantGrammar)" "same" "own"
_ofeq "defineOwnT DO-8 KantGrammar's loopOnMembers has Grokking's value" "$(_dov 'DO-8 loopOnMembers values')" "members and members"
fdRow "defineOwnT DO-8 KantGrammar's loopOnMembers has its own body" "$(_dos DO-8 KantGrammar)" "same" "own"
_ofeq "defineOwnT DO-9 a bare reference (KantGrammar's ANYORNUm NumbeR) shares Grokking's NumbeR body" "$(_dos DO-9 'KantGrammar ANYORNUm NumbeR')" "same"
#  RE-PINNED 2026-10-29 (Tony, SEQ 458 R1): GroupFields' taG is taG=1; (setup:250), so its own data is a count. The pinned 0 was a
#  pre-registration slip.
fdRow "defineOwnT DO-10 GroupFields' taG accessor keeps its own count (its id)" "$(_dov 'DO-10 GroupFields taG')" "13" "5"
_ofeq "defineOwnT DO-11 DoTagT's own taG reads ENCLOSING" "$(_dov 'DO-11 DoTagT taG')" "ENCLOSING"

#  ============================================================================
#  ⚑ shortcutOpT -- SEQ 461 (Tony, 2026-10-29): SHORTCUt's own build-only action (Shape S), PRE-REGISTERED ON TRUNK. Per row,
#  the old road and the new grammar's PRINt, one process each (+ and - move a global indent); stdout less noise, | and ^I. Every
#  row agrees today and must stay agreed. SC-10 = two tabs (anti-vacuity). The cut row counts measureShortcutFire inside a
#  second PRINt's drive: 2 today (_ and :), 0 once SHORTCUt no longer borrows aCTionShortcuT.
_scF=$(ip shortcutOpT)
_scv () { grep -v '^stop: \|^Search list: \|^We done\|^ *$' "$1" | cat -t | tr '\n' '|'; }
if [ -f "$_scF" ]; then
sed '/^stop();/,$d' "$_scF" > "$T/sc.pre"
grep '^SC-[0-9]*|' "$_scF" | while IFS='|' read -r _id _st; do
    { cat "$T/sc.pre"; printf '%s\ncerr "SC SENTINEL":;\nstop();\n' "$_st"; } > "$T/sc.$_id.ok"
    { cat "$T/sc.pre"; printf 'pf1 = PRINt("%s");\ntestOP(pf1);\ncerr "SC SENTINEL":;\nstop();\n' "$_st"; } > "$T/sc.$_id.nk"
    perl -e 'alarm 20; exec @ARGV' "$B" "$T/sc.$_id.ok" > "$T/sc.$_id.o" 2> "$T/sc.$_id.oe"
    perl -e 'alarm 20; exec @ARGV' "$B" "$T/sc.$_id.nk" > "$T/sc.$_id.n" 2> "$T/sc.$_id.ne"
    _sco=$(_scv "$T/sc.$_id.o"); _scn=$(_scv "$T/sc.$_id.n")
    _sce="$(grep -c '^SC SENTINEL' "$T/sc.$_id.oe") $(grep -c '^SC SENTINEL' "$T/sc.$_id.ne")"
    if [ "$_sce" != "1 1" ]; then echo "  FAIL  shortcutOpT $_id sentinels old/new = $_sce (want 1 1): $_st"
    elif [ -z "$_sco" ]; then echo "  FAIL  shortcutOpT $_id VACUOUS -- the old road printed nothing: $_st"
    #  noTwoCharRefusal SEQ 469 R2: SC-15..17 are read by value below, each road on its own -- no two-character refusal on the new road
    elif [ "$_id" = SC-15 ] || [ "$_id" = SC-16 ] || [ "$_id" = SC-17 ]; then echo "  ok    shortcutOpT $_id ran on both roads (read by value below): $_st"
    elif [ "$_sco" = "$_scn" ]; then echo "  ok    shortcutOpT $_id new road = old road: $_st = [$_sco]"
    else echo "  FAIL  shortcutOpT $_id new road [$_scn] != old road [$_sco]: $_st"; fi
done > "$T/sc.rows"
cat "$T/sc.rows"
green=$((green + $(grep -c '^  ok ' "$T/sc.rows"))); [ "$(grep -c '^  FAIL ' "$T/sc.rows")" -gt 0 ] && fail=1
_ofeq "shortcutOpT rows ran (18 of 18)" "$(grep -c '^  \(ok\|FAIL\) ' "$T/sc.rows")" "18"
_ofeq "shortcutOpT SC-10 anti-vacuity: print + + ~ qa:; reads two tabs" "$(_scv "$T/sc.SC-10.n")" "^I^I2 |"
#  byValueRefusal SEQ 463 R3 (H17): SC-15..17 compare new with OLD, and the old road shares shortcutTest (R1), so an H7 on the test
#  moves both roads and the equality stays green (measured). These two read the new road by VALUE, where nothing masks them.
#  SC-17 has no value row: the shortcut $$ and the operator $$ both print 2 here, so its value cannot tell the refusal apart.
#  RE-PINNED SEQ 469 R2 (shortcut-one): no two-character refusal on the new road -- `,` already separates a shortcut from an
#  operator in a print line (Tony, 2026-10-29). So ++ / -- / $$ are shortcut runs there and qa prints 2; the old road keeps its
#  refusal (shortcutTest, called by aCTionShortcuT) and increments / decrements.
_ofeq "shortcutOpT SC-15 new road by value: print ++ qa:; (++ is a shortcut run; no two-character refusal on the new road)" "$(_scv "$T/sc.SC-15.n")" "2 |"
_ofeq "shortcutOpT SC-16 new road by value: print -- qa:; (-- is a shortcut run; no two-character refusal on the new road)" "$(_scv "$T/sc.SC-16.n")" "2 |"
_ofeq "shortcutOpT SC-17 new road by value: print \$\$ qa:; (\$\$ is a shortcut run; no two-character refusal on the new road)" "$(_scv "$T/sc.SC-17.n")" "2 |"
_ofeq "shortcutOpT SC-15 / SC-16 / SC-17 old road by value (the old road keeps its refusal)" "$(_scv "$T/sc.SC-15.o") $(_scv "$T/sc.SC-16.o") $(_scv "$T/sc.SC-17.o")" "3 | 1 | 2 |"
{ cat "$T/sc.pre"; printf 'traceParse();\npf0 = PRINt("print qa:;");\ncerr "SCMARK":;\npf1 = PRINt("print qa _ qb:;");\ncerr "SCEND";\ncerr "":;\ntestOP(pf1);\ncerr "SC SENTINEL":;\nstop();\n'; } > "$T/sc.cut.k"
perl -e 'alarm 60; exec @ARGV' "$B" "$T/sc.cut.k" > "$T/sc.cut.o" 2> "$T/sc.cut.e"
_ofeq "shortcutOpT cut probe reached its end and printed" "$(grep -c '^SC SENTINEL' "$T/sc.cut.e") $(_scv "$T/sc.cut.o")" "1 2  3 |"
fdRow "shortcutOpT cut: parse-time aCTionShortcuT calls inside PRINt's drive" "$(awk '/^SCMARK/{f=1} /SCEND/{f=0} f && /SHORTCUTFIRE/' "$T/sc.cut.e" | wc -l | tr -d ' ')" "2" "0"
fi

#  ============================================================================
#  ⚑ adjacentT -- SEQ 468 (Tony, 2026-10-29): adjacent operands on the new road, Option C, PRE-REGISTERED ON TRUNK. Per row
#  the old road and the new road, one process each (P rows through PRINt + testOP, E rows through EXPRESSIOn + testOP), then
#  a readback, `AJ NEXT` (the next statement ran) and a sentinel. Old road: one ExpressioN takes both names and C++ makes the
#  value an isLIST list (SEQ 465). New road: EXPRESSIOn hands a run up as an ADJACENt list, PRINt walks it; any operator
#  meeting it refuses by name -- each refusal row is parked until list operators are ruled (SEQ 467).
_ajF=$(ip adjacentT)
_ajv () { grep -v '^stop: \|^Search list: \|^We done\|^Assign at end\|^ *$' "$1" | cat -t | tr '\n' '|'; }
_ajr () { grep -c '^REFUSED .* -- a list of adjacent operands is not built on the new road yet *$' "$1"; }
_ajk () { sed -n 's/^AJ val  *\([^ ]*\) *$/\1/p' "$1" | head -1; }
_ajx () { grep -c '^AJ NEXT' "$1"; }
if [ -f "$_ajF" ]; then
sed '/^stop();/,$d' "$_ajF" > "$T/aj.pre"
grep '^AJ-[0-9A-Za-z]*|' "$_ajF" > "$T/aj.list"
while IFS='|' read -r _id _kd _st _rb; do
    if [ "$_kd" = P ]; then _ao="$_st"; _an=$(printf 'aj1 = PRINt("%s");\ntestOP(aj1);' "$_st")
    else _ao="$_st;"; _an=$(printf 'aj1 = EXPRESSIOn("%s");\ntestOP(aj1);' "$_st"); fi
    { cat "$T/aj.pre"; printf '%s\n%s\ncerr "AJ NEXT":;\ncerr "AJ SENTINEL":;\nstop();\n' "$_ao" "$_rb"; } > "$T/aj.$_id.ok"
    { cat "$T/aj.pre"; printf '%s\n%s\ncerr "AJ NEXT":;\ncerr "AJ SENTINEL":;\nstop();\n' "$_an" "$_rb"; } > "$T/aj.$_id.nk"
    perl -e 'alarm 20; exec @ARGV' "$B" "$T/aj.$_id.ok" > "$T/aj.$_id.o" 2> "$T/aj.$_id.oe"
    perl -e 'alarm 20; exec @ARGV' "$B" "$T/aj.$_id.nk" > "$T/aj.$_id.n" 2> "$T/aj.$_id.ne"
    _ofeq "adjacentT $_id sentinels old/new" "$(grep -c '^AJ SENTINEL' "$T/aj.$_id.oe") $(grep -c '^AJ SENTINEL' "$T/aj.$_id.ne")" "1 1"
done < "$T/aj.list"
_ofeq "adjacentT rows ran (12 of 12)" "$(ls "$T"/aj.AJ-*.ne 2>/dev/null | wc -l | tr -d ' ')" "12"
#  vacuity guard (H4): every print row's old road printed something
for _id in AJ-0 AJ-0b AJ-1 AJ-2 AJ-3 AJ-4; do [ -z "$(_ajv "$T/aj.$_id.o")" ] && { echo "  FAIL  adjacentT $_id VACUOUS -- the old road printed nothing"; fail=1; }; done
_ofeq "adjacentT AJ-0 control, a single operand: new road = old road" "$(_ajv "$T/aj.AJ-0.n")" "$(_ajv "$T/aj.AJ-0.o")"
_ofeq "adjacentT AJ-0b control, an operator: new road = old road" "$(_ajv "$T/aj.AJ-0b.n")" "$(_ajv "$T/aj.AJ-0b.o")"
fdRow "adjacentT AJ-1 print qa qb:; -- the new road prints each adjacent operand, as the old road" "$(_ajv "$T/aj.AJ-1.n")" "2 |" "$(_ajv "$T/aj.AJ-1.o")"
fdRow "adjacentT AJ-2 print qa qb qc:; -- the new road, three adjacent operands" "$(_ajv "$T/aj.AJ-2.n")" "2 |" "$(_ajv "$T/aj.AJ-2.o")"
#  AJ-3: `-` in a print is a SHORTCUt on both roads (an outdent), never a prefix, so the run is qa qb -- both roads by value
_ofeq "adjacentT AJ-3 print - qa qb:; old road by value (- is a shortcut)" "$(_ajv "$T/aj.AJ-3.o")" "2 3 |"
fdRow "adjacentT AJ-3 print - qa qb:; new road by value (- is a shortcut)" "$(_ajv "$T/aj.AJ-3.n")" "2 |" "2 3 |"
#  AJ-4: `!` is not a shortcut, so it reaches EXPRESSIOn as a prefix: the arm adds the prefix-WRAPPED operand (R3).
#  RE-PINNED SEQ 468, RULED SEQ 469 R0: each adjacent item prints as it would alone; a lone false prints nothing on both roads
#  (Tony, 2026-10-29). The new road reads 3, the old road 0 3.
#  `!qa` is false and a false prints NOTHING on its own on both roads (`print ! qa:;` prints nothing, measured), so 3 is !qa
#  printing nothing and then qb; the old road prints the false as 0 inside its C++ list. The H7 (the arm adds the raw operand)
#  reads 2 3, so 3 is the prefix kept.
fdRow "adjacentT AJ-4 print ! qa qb:; -- the prefix stays on its operand inside a run (R3)" "$(_ajv "$T/aj.AJ-4.n")" "" "3 |"
_ofeq "adjacentT AJ-4 print ! qa qb:; old road by value (its false prints 0 inside the C++ list)" "$(_ajv "$T/aj.AJ-4.o")" "0 3 |"
#  the refusal rows, new road: REFUSED by name, the target unchanged, the next statement ran -- parked until list operators are ruled (SEQ 467)
for _rw in "AJ-R1|holdB +% qa qb qc|0 1 1|1 0 1" "AJ-R2|mwJux +% mwA mwB mwC|0 1 1|1 0 1" "AJ-R3|xm -= qa qb|0 8 1|1 10 1" "AJ-R6|fj(qa qb)|0 1 1|1 0 1"; do
    IFS='|' read -r _id _st _td _in <<< "$_rw"
    fdRow "adjacentT $_id $_st refuses, target unchanged, next runs (refused / value / next) -- parked until list operators are ruled (SEQ 467)" "$(_ajr "$T/aj.$_id.ne") $(_ajk "$T/aj.$_id.ne") $(_ajx "$T/aj.$_id.ne")" "$_td" "$_in"
done
fdRow "adjacentT AJ-R4 print qa + qb qc:; refuses, prints nothing, next runs (refused / stdout / next) -- parked until list operators are ruled (SEQ 467)" "$(_ajr "$T/aj.AJ-R4.ne") [$(_ajv "$T/aj.AJ-R4.n")] $(_ajx "$T/aj.AJ-R4.ne")" "0 [5 |] 1" "1 [] 1"
fdRow "adjacentT AJ-R5 print qa qb + qc:; refuses, prints nothing, next runs (refused / stdout / next) -- parked until list operators are ruled (SEQ 467)" "$(_ajr "$T/aj.AJ-R5.ne") [$(_ajv "$T/aj.AJ-R5.n")] $(_ajx "$T/aj.AJ-R5.ne")" "0 [6 |] 1" "1 [] 1"
#  the old road on the same rows, by value: the non-zero siblings of the refusal rows' zeros (H4), and PA1 / LJ's shape unmoved
_ofeq "adjacentT AJ-R1 old road: holdB +% qa qb qc attaches three" "$(_ajk "$T/aj.AJ-R1.oe")" "3"
_ofeq "adjacentT AJ-R2 old road: mwJux +% mwA mwB mwC attaches three" "$(_ajk "$T/aj.AJ-R2.oe")" "3"
_ofeq "adjacentT AJ-R3 old road: xm -= qa qb subtracts both" "$(_ajk "$T/aj.AJ-R3.oe")" "5"
_ofeq "adjacentT AJ-R6 old road: fj(qa qb) runs" "$(_ajk "$T/aj.AJ-R6.oe")" "1"
_ofeq "adjacentT AJ-R4 / AJ-R5 old road: + over a list refuses (its own refusal), next runs" "$(grep -c '^REFUSED .*Operator + -- cannot apply' "$T/aj.AJ-R4.oe") $(grep -c '^REFUSED .*Operator + -- cannot apply' "$T/aj.AJ-R5.oe") $(_ajx "$T/aj.AJ-R4.oe") $(_ajx "$T/aj.AJ-R5.oe")" "1 1 1 1"
else echo "  FAIL  adjacentT MISSING"; fail=1
fi

#  ============================================================================
#  ⚑ quoteT -- SEQ 471 R7 (Tony, 2026-10-30): a quoted string in a new-road print, both quote characters, and a quoted item
#  beside an expression. A test, not a build. Per row the old road and the new road, one process each under an alarm, read
#  by value against the intended value; the old road is the control. lldb (2026-10-30): the new road reaches QuotE through
#  PRINt / PRINTXp / EXPRESSIOn / TOKEn.
_qtF=$(ip quoteT)
_qtv () { grep -v '^stop: \|^Search list: \|^ *$' "$1" | cat -t | tr '\n' '|'; }
if [ -f "$_qtF" ]; then
sed '/^stop();/,$d' "$_qtF" > "$T/qt.pre"
grep '^Q-[0-9]*|' "$_qtF" > "$T/qt.list"
while IFS='|' read -r _id _qo _qn; do
    { cat "$T/qt.pre"; printf '%s\ncerr "QT NEXT":;\ncerr "QT SENTINEL":;\nstop();\n' "$_qo"; } > "$T/qt.$_id.ok"
    { cat "$T/qt.pre"; printf '%s\ntestOP(qt1);\ncerr "QT NEXT":;\ncerr "QT SENTINEL":;\nstop();\n' "$_qn"; } > "$T/qt.$_id.nk"
    perl -e 'alarm 20; exec @ARGV' "$B" "$T/qt.$_id.ok" > "$T/qt.$_id.o" 2> "$T/qt.$_id.oe"
    perl -e 'alarm 20; exec @ARGV' "$B" "$T/qt.$_id.nk" > "$T/qt.$_id.n" 2> "$T/qt.$_id.ne"
    _ofeq "quoteT $_id sentinels old/new" "$(grep -c '^QT SENTINEL' "$T/qt.$_id.oe") $(grep -c '^QT SENTINEL' "$T/qt.$_id.ne")" "1 1"
done < "$T/qt.list"
_ofeq "quoteT rows ran (3 of 3)" "$(ls "$T"/qt.Q-*.ne 2>/dev/null | wc -l | tr -d ' ')" "3"
_ofeq "quoteT Q-1 old road (control): print \"this for example\":;" "$(_qtv "$T/qt.Q-1.o")" "this for example |"
_ofeq "quoteT Q-1 new road: PRINt('print \"this for example\":;') prints the quote as one piece" "$(_qtv "$T/qt.Q-1.n")" "this for example |"
_ofeq "quoteT Q-2 old road (control): print 'this for example':;" "$(_qtv "$T/qt.Q-2.o")" "this for example |"
_ofeq "quoteT Q-2 new road: PRINt(\"print 'this for example':;\") prints the quote as one piece" "$(_qtv "$T/qt.Q-2.n")" "this for example |"
_ofeq "quoteT Q-3 old road (control): print \"qa is\",qa:;" "$(_qtv "$T/qt.Q-3.o")" "qa is 2 |"
_ofeq "quoteT Q-3 new road: a quoted item beside an expression, comma-separated" "$(_qtv "$T/qt.Q-3.n")" "qa is 2 |"
_ofeq "quoteT next statement ran, every row old/new" "$(cat "$T"/qt.Q-*.oe "$T"/qt.Q-*.ne | grep -c '^QT NEXT')" "6"
else echo "  FAIL  quoteT MISSING"; fail=1
fi

#  ============================================================================
#  ⚑ ifT -- SEQ 472 (Tony, 2026-10-30): IF on the new road, PRE-REGISTERED ON TRUNK, born red. Per row the old road and the
#  new road, one process each under an alarm, read by value; the new road also by exit status and sentinel (IF-1..3 die
#  with exit 139 today: testOP takes the unbuilt If label's first child as an op). The old road is the control.
_ifF=$(ip ifT)
_ifv () { grep -v '^stop: \|^Search list: \|^ *$' "$1" | cat -t | tr '\n' '|'; }
if [ -f "$_ifF" ]; then
sed '/^stop();/,$d' "$_ifF" > "$T/if.pre"
grep '^IF-[0-9A-Z]*|' "$_ifF" > "$T/if.list"
while IFS='|' read -r _id _io _in; do
    if [ -n "$_io" ]; then
        { cat "$T/if.pre"; printf '%s\ncerr "IF NEXT":;\ncerr "IF SENTINEL":;\nstop();\n' "$_io"; } > "$T/if.$_id.ok"
        perl -e 'alarm 20; exec @ARGV' "$B" "$T/if.$_id.ok" > "$T/if.$_id.o" 2> "$T/if.$_id.oe"
        _ofeq "ifT $_id old road sentinel" "$(grep -c '^IF SENTINEL' "$T/if.$_id.oe")" "1"
    fi
    _run="testOP(it1);"; [ "$_id" = IF-0 ] && _run=""
    { cat "$T/if.pre"; printf '%s\n%s\ncerr "IF NEXT":;\ncerr "IF SENTINEL":;\nstop();\n' "$_in" "$_run"; } > "$T/if.$_id.nk"
    perl -e 'alarm 20; exec @ARGV' "$B" "$T/if.$_id.nk" > "$T/if.$_id.n" 2> "$T/if.$_id.ne"; echo $? > "$T/if.$_id.nx"
done < "$T/if.list"
_ofeq "ifT rows ran (6 of 6)" "$(ls "$T"/if.IF-*.ne 2>/dev/null | wc -l | tr -d ' ')" "6"
_ofeq "ifT IF-1 old road (control): if qa < qb; print 77:;" "$(_ifv "$T/if.IF-1.o")" "77 |"
_ofeq "ifT IF-2 old road (control): if qa > qb; print 77:; prints nothing" "$(_ifv "$T/if.IF-2.o")" ""
_ofeq "ifT IF-3 old road (control): the else arm prints 88" "$(_ifv "$T/if.IF-3.o")" "88 |"
_ofeq "ifT IF-4 old road (control): an if between two prints" "$(_ifv "$T/if.IF-4.o")" "1 |2 |3 |"
_ofeq "ifT IF-0 new road: the If built alone, not run, prints nothing and the file runs on (stdout / exit / sentinel)" "[$(_ifv "$T/if.IF-0.n")] $(cat "$T/if.IF-0.nx") $(grep -c '^IF SENTINEL' "$T/if.IF-0.ne")" "[] 0 1"
for _id in IF-1 IF-2 IF-3 IF-4; do
    fdRow "ifT $_id new road runs to its end (exit / sentinel)" "$(cat "$T/if.$_id.nx") $(grep -c '^IF SENTINEL' "$T/if.$_id.ne")" "$([ $_id = IF-4 ] && echo '0 1' || echo '139 0')" "0 1"
done
fdRow "ifT IF-1 new road: if qa < qb; print 77:;" "$(_ifv "$T/if.IF-1.n")" "" "77 |"
_ofeq "ifT IF-2 new road: if qa > qb; print 77:; prints nothing (paired with its exit row)" "$(_ifv "$T/if.IF-2.n")" ""
fdRow "ifT IF-3 new road: the else arm prints 88" "$(_ifv "$T/if.IF-3.n")" "" "88 |"
fdRow "ifT IF-4 new road: an if inside STARt, between two prints" "$(_ifv "$T/if.IF-4.n")" "1 |3 |" "1 |2 |3 |"
#  IF-R (SEQ 473 R3): testOP handed a raw label refuses by name instead of calling null; the next statement runs, the run exits 0
_ofeq "ifT IF-R testOP on a raw label refuses by name, next runs, exit 0 (refused / next / exit)" "$(grep -c '^REFUSED it1 -- not an instruct$' "$T/if.IF-R.ne") $(grep -c '^IF NEXT' "$T/if.IF-R.ne") $(cat "$T/if.IF-R.nx")" "1 1 0"
else echo "  FAIL  ifT MISSING"; fail=1
fi

#  ============================================================================
#  ⚑ callTruthT -- SEQ 669 (Tony's ruling of 2026-11-16, F-160): the truth of a call in `while f();` and `if x = f();`.
#  A: a loop condition that is a call is tested for truth (loopCondition). B1: assigning nothing yields nothing (opAssign,
#  jitAssignNodeRT). Per row the call is written into an if-assign and a while, old road (an action body) and new road (If /
#  WHILe on the text, then testOP), one process each under an alarm, read on stderr with exit and sentinel. The D rows call a
#  rule directly, which only the old road can. CT-H has no break: it ends only if the zero count is read false (H7: with
#  loopCondition reverted it runs until the alarm, exit 142). Before the cure the old road read 3 at CT-1, CT-3 and CT-7's
#  while and 1 at CT-7D's if; the new road already read as ruled.
_ctF=$(ip callTruthT)
if [ -f "$_ctF" ]; then
sed '/^stop();/,$d' "$_ctF" > "$T/ct.pre"
grep '^CT-[0-9D]*|' "$_ctF" > "$T/ct.list"
_ctrun () {   # $1 input, $2 form -> "<value> x<exit> s<sentinel>[ !R]"
    perl -e 'alarm 10; exec @ARGV' "$B" "$1" > "$1.out" 2> "$1.err"; local x=$?
    local v; v=$(grep "^CT $2" "$1.err" | sed "s/^CT $2 *//" | tr -d ' ' | tr '\n' ',' | sed 's/,$//')
    v="$v x$x s$(grep -c '^CT SENTINEL' "$1.err")"
    grep -q 'REFUS\|ERROR\|REMOVED\|ABANDON\|RunRulE\|has no method' "$1.err" && v="$v !R"
    echo "$v"
}
_ctwant () {  # $1 id, $2 form -> the ruled value
    case "$1.$2" in
        CT-1.*|CT-3.*|CT-7.*|CT-7D.*|CT-11D.*) echo 0 ;;
        *.if) echo 1 ;;
        *) echo 3 ;;
    esac
}
_ctn=0
while IFS='|' read -r _id _call _what _roads; do
    for _form in if while; do
        if [ $_form = if ]; then
            _so="if ctX = $_call;\n            ctR = 1;"; _sn="it1 = If(\"if ctX = ${_call//\"/\\\"}; ctR = 1;\");"; _rp='cerr "CT if " ctR:;'
        else
            _so="while $_call;\n            ctN = ctN + 1;\n            if ctN == 3; break;"; _sn="it1 = WHILe(\"while ${_call//\"/\\\"}; { ctN = ctN + 1; if ctN == 3; break; }\");"; _rp='cerr "CT while " ctN:;'
        fi
        { cat "$T/ct.pre"; printf 'define\n    ctGo code={\n        %b\n        };\n    ;\nctGo();\n%s\ncerr "CT SENTINEL":;\nstop();\n' "$_so" "$_rp"; } > "$T/ct.$_id.$_form.ok"
        _ofeq "callTruthT $_id old road, $_form on $_what (value / exit / sentinel)" "$(_ctrun "$T/ct.$_id.$_form.ok" $_form)" "$(_ctwant $_id $_form) x0 s1"
        _ctn=$((_ctn+1))
        if [ "$_roads" = b ]; then
            { cat "$T/ct.pre"; printf '%s\ntestOP(it1);\n%s\ncerr "CT SENTINEL":;\nstop();\n' "$_sn" "$_rp"; } > "$T/ct.$_id.$_form.nk"
            _ofeq "callTruthT $_id new road, $_form on $_what (value / exit / sentinel)" "$(_ctrun "$T/ct.$_id.$_form.nk" $_form)" "$(_ctwant $_id $_form) x0 s1"
            _ctn=$((_ctn+1))
        fi
    done
done < "$T/ct.list"
_ofeq "callTruthT rows ran (60: 15 on both roads, two forms each; the D rows on the new road since F-162, SEQ 691)" "$_ctn" "60"
#  ⚑ F-162 (SEQ 691): a rule called from the new road with no argument, or with one that has no text, refuses by name; the old road
#  reads both false in silence (reported, not copied). H7 (committed file): opCallTest's rule arm out -> every new-road D row !R
#  ("has no method" / processCode) and both refusals 0.
for _e in "ctVal()|no argument" "ctVal(ctEmpty)|an argument that has no text"; do
    _ec=${_e%%|*}; _ew=${_e#*|}
    { cat "$T/ct.pre"; printf '%s\ntestOP(it1);\n%s\ncerr "CT SENTINEL":;\nstop();\n' "it1 = If(\"if ctX = $_ec; ctR = 1;\");" 'cerr "CT if " ctR:;'; } > "$T/ct.err.nk"
    perl -e 'alarm 10; exec @ARGV' "$B" "$T/ct.err.nk" > "$T/ct.err.out" 2> "$T/ct.err.err"; _ecx=$?
    _ofeq "callTruthT a rule called from the new road with $_ew refuses by name, reads false (refusal / if / exit)" "$(grep -c "^REFUSED .* -- a rule called with $_ew" "$T/ct.err.err") $(grep '^CT if' "$T/ct.err.err" | tr -d ' ') x$_ecx" "1 CTif0 x0"
    { cat "$T/ct.pre"; printf 'define\n    ctGo code={\n        if ctX = %s;\n            ctR = 1;\n        };\n    ;\nctGo();\ncerr "CT if " ctR:;\ncerr "CT SENTINEL":;\nstop();\n' "$_ec"; } > "$T/ct.err.ok"
    perl -e 'alarm 10; exec @ARGV' "$B" "$T/ct.err.ok" > "$T/ct.err.out" 2> "$T/ct.err.err"; _ecx=$?
    _ofeq "callTruthT the same on the OLD road reads false in SILENCE, pinned as reported (refusals / if / exit)" "$(grep -c '^REFUSED' "$T/ct.err.err") $(grep '^CT if' "$T/ct.err.err" | tr -d ' ') x$_ecx" "0 CTif0 x0"
done
{ cat "$T/ct.pre"; printf 'define\n    ctGo code={\n        while ctZero(ctR);\n            ctN = ctN + 1;\n        };\n    ;\nctGo();\ncerr "CT while " ctN:;\ncerr "CT SENTINEL":;\nstop();\n'; } > "$T/ct.CT-H.ok"
_ofeq "callTruthT CT-H old road, a while on a zero count with no break ends without entering (value / exit / sentinel)" "$(_ctrun "$T/ct.CT-H.ok" while)" "0 x0 s1"
else echo "  FAIL  callTruthT MISSING"; fail=1
fi

#  ============================================================================
#  ⚑ whileT -- SEQ 475 (Tony, 2026-10-30): WHILe on the new road, PRE-REGISTERED ON TRUNK, born red. Per row the old road and
#  the new road, one process each under an alarm, read by value; the new road also by exit status and sentinel. Today WH-3 and
#  WH-4 die with exit 139 in the parse: break (BRANCh) and a block (BLOCk) hand up no instruct, and If's action attaches a null.
_whF=$(ip whileT)
_whv () { grep -v '^stop: \|^Search list: \|^Assign at end\|^ *$' "$1" | cat -t | tr '\n' '|'; }
if [ -f "$_whF" ]; then
sed '/^stop();/,$d' "$_whF" > "$T/wh.pre"
grep '^WH-[0-9A-Z]*|' "$_whF" > "$T/wh.list"
while IFS='|' read -r _id _wo _wn _wa; do
    if [ -n "$_wo" ]; then
        { cat "$T/wh.pre"; printf '%s\ncerr "WH NEXT":;\ncerr "WH SENTINEL":;\nstop();\n' "$_wo"; } > "$T/wh.$_id.ok"
        perl -e 'alarm 20; exec @ARGV' "$B" "$T/wh.$_id.ok" > "$T/wh.$_id.o" 2> "$T/wh.$_id.oe"
        _ofeq "whileT $_id old road sentinel" "$(grep -c '^WH SENTINEL' "$T/wh.$_id.oe")" "1"
    fi
    _run="testOP(it1);"; [ "$_id" = WH-0 ] && _run=""
    #  wh8Action WH-8 is a new-road ACTION called from the top level (SEQ 509): nothing to testOP
    [ "$_id" = WH-8 ] && _run=""
    #  the 4th field is an OLD-road statement run after the call (WH-8: the print after the call)
    { cat "$T/wh.pre"; printf '%s\n%s\n%s\ncerr "WH NEXT":;\ncerr "WH SENTINEL":;\nstop();\n' "$_wn" "$_run" "$_wa"; } > "$T/wh.$_id.nk"
    perl -e 'alarm 20; exec @ARGV' "$B" "$T/wh.$_id.nk" > "$T/wh.$_id.n" 2> "$T/wh.$_id.ne"; echo $? > "$T/wh.$_id.nx"
done < "$T/wh.list"
_ofeq "whileT rows ran (10 of 10)" "$(ls "$T"/wh.WH-*.ne 2>/dev/null | wc -l | tr -d ' ')" "10"
_ofeq "whileT WH-1 old road (control): count to 3, printing each" "$(_whv "$T/wh.WH-1.o")" "1 |2 |3 |"
_ofeq "whileT WH-2 old road (control): condition false at the start prints nothing" "$(_whv "$T/wh.WH-2.o")" ""
_ofeq "whileT WH-3 old road (control): break when the count reaches 2" "$(_whv "$T/wh.WH-3.o")" "1 |2 |"
_ofeq "whileT WH-4 old road (control): continue past the print at 2" "$(_whv "$T/wh.WH-4.o")" "1 |3 |"
_ofeq "whileT WH-5 old road (control): a while between two prints" "$(_whv "$T/wh.WH-5.o")" "7 |1 |2 |8 |"
_ofeq "whileT WH-6 old road (control): nested, the inner breaks at 2, the outer runs every pass" "$(_whv "$T/wh.WH-6.o")" "1 |2 |9 |1 |2 |9 |"
_ofeq "whileT WH-7 old road (control): no leak, the print after a breaking loop runs" "$(_whv "$T/wh.WH-7.o")" "1 |2 |8 |"
_ofeq "whileT WH-8 old road (control): return through a loop ends the action at 2, the print after the call runs" "$(_whv "$T/wh.WH-8.o")" "1 |2 |8 |"
_ofeq "whileT WH-0 new road: the WHILe built alone, not run, prints nothing and the file runs on (stdout / exit / sentinel)" "[$(_whv "$T/wh.WH-0.n")] $(cat "$T/wh.WH-0.nx") $(grep -c '^WH SENTINEL' "$T/wh.WH-0.ne")" "[] 0 1"
for _id in WH-1 WH-2 WH-3 WH-4 WH-5 WH-6 WH-7 WH-8 WH-8S; do
    #  exit rows: WH-3, 4, 6, 7, 8 died with exit 139 until SEQ 476 (If attached a null for a break or block arm); green since
    _tw="0 1"
    fdRow "whileT $_id new road runs to its end (exit / sentinel)" "$(cat "$T/wh.$_id.nx") $(grep -c '^WH SENTINEL' "$T/wh.$_id.ne")" "$_tw" "0 1"
done
fdRow "whileT WH-1 new road: count to 3, printing each" "$(_whv "$T/wh.WH-1.n")" "" "1 |2 |3 |"
_ofeq "whileT WH-2 new road: condition false at the start prints nothing (paired with its exit row)" "$(_whv "$T/wh.WH-2.n")" ""
fdRow "whileT WH-3 new road: break when the count reaches 2" "$(_whv "$T/wh.WH-3.n")" "" "1 |2 |"
fdRow "whileT WH-4 new road: continue past the print at 2" "$(_whv "$T/wh.WH-4.n")" "" "1 |3 |"
fdRow "whileT WH-5 new road: a while inside STARt, between two prints" "$(_whv "$T/wh.WH-5.n")" "7 |8 |" "7 |1 |2 |8 |"
fdRow "whileT WH-6 new road: nested, the inner breaks at 2, the outer runs every pass" "$(_whv "$T/wh.WH-6.n")" "" "1 |2 |9 |1 |2 |9 |"
#  WH-7 RE-PINNED (SEQ 476): [] -> 8 -- the parse no longer dies; STARt skips the unbuilt WHILe and prints the 8 after it
fdRow "whileT WH-7 new road: no leak, the print after a breaking loop in the same STARt runs" "$(_whv "$T/wh.WH-7.n")" "8 |" "1 |2 |8 |"
#  WH-8 RE-PINNED (Tony, SEQ 476 R0): [] -> 99 8 -- return waits on action bodies (rung 5): it refuses by name at build, STARt skips the unbuilt WHILe
#  WH-8 RE-PINNED (SEQ 478 R3): 99 8 -> 1 2 3 99 8 -- return waits on action bodies (rung 5); WHILe now runs, and the refused return leaves
#  its if arm empty (If refuses it), so nothing stops the loop at 2
#  WH-8 RESHAPED (Tony, SEQ 509): the body is a new-road ACTION (wrN, built by whNew) called from the top level -- same pin,
#  1 2 3 99 8: wrN's return refuses at build, its if arm is empty, nothing stops the loop. The parse-failed count is the road
#  proof: a wrN that failed to build would run on the OLD road at its call and read 1 2 8 as a false green
fdRow "whileT WH-8 new road: return through a loop ends the new-road action at 2, the print after the call runs (value / parse failed)" "$(_whv "$T/wh.WH-8.n") $(grep -c 'parse failed' "$T/wh.WH-8.ne")" "1 |2 |3 |99 |8 | 0" "1 |2 |8 | 0"
#  WH-8S the OLD shape (SEQ 509): a return in a STARt run by a top-level testOP(it1) -- no action around it. Pinned at today's
#  behaviour, value and the control slot after the call (branchKindOf), NOT RULED
#  WH-8S RE-PINNED (SEQ 509 R2): return is built on the new road (SEQ 508). The loop stops at 2 and the print after the call
#  runs -- but no action is there to consume the signal, so kind 3 STAYS SET after testOP. NOT RULED; reported
_ofeq "whileT WH-8S new road (not ruled): a return under a top-level testOP (value / branchKind after)" "$(_whv "$T/wh.WH-8S.n") $(grep '^BRANCHKIND' "$T/wh.WH-8S.ne")" "1 |2 |8 | BRANCHKIND 3"
else echo "  FAIL  whileT MISSING"; fail=1
fi

#  ============================================================================
#  ⚑ branchT -- SEQ 476 (Tony, 2026-10-30): break, continue and blocks on the new road; If's null arm and testOP's guard.
#  PRE-REGISTERED ON TRUNK, born red. Per row the old road and the new road, one process each under an alarm, read by value;
#  the new road also by exit, next and refusals. R4 measured: the old road never refuses a stray break -- a block or an action
#  body stops at it and the next statement runs, so STARt (a seq) is pinned to the block's value.
_btF=$(ip branchT)
_btv () { grep -v '^stop: \|^Search list: \|^Assign at end\|^ *$' "$1" | cat -t | tr '\n' '|'; }
if [ -f "$_btF" ]; then
sed '/^stop();/,$d' "$_btF" > "$T/bt.pre"
grep '^[A-Z][A-Z]-[0-9A-Z]*|' "$_btF" > "$T/bt.list"
while IFS='|' read -r _id _bo _bn _ba; do
    if [ -n "$_bo" ]; then
        { cat "$T/bt.pre"; printf '%s\ncerr "BT NEXT":;\ncerr "BT SENTINEL":;\nstop();\n' "$_bo"; } > "$T/bt.$_id.ok"
        perl -e 'alarm 20; exec @ARGV' "$B" "$T/bt.$_id.ok" > "$T/bt.$_id.o" 2> "$T/bt.$_id.oe"
        _ofeq "branchT $_id old road sentinel" "$(grep -c '^BT SENTINEL' "$T/bt.$_id.oe")" "1"
    fi
    { cat "$T/bt.pre"; printf '%s\ntestOP(it1);\n%s\ncerr "BT NEXT":;\ncerr "BT SENTINEL":;\nstop();\n' "$_bn" "$_ba"; } > "$T/bt.$_id.nk"
    perl -e 'alarm 20; exec @ARGV' "$B" "$T/bt.$_id.nk" > "$T/bt.$_id.n" 2> "$T/bt.$_id.ne"; echo $? > "$T/bt.$_id.nx"
done < "$T/bt.list"
_ofeq "branchT rows ran (12 of 12)" "$(ls "$T"/bt.*-*.ne 2>/dev/null | wc -l | tr -d ' ')" "12"
_ofeq "branchT BR-1 old road (control): a block stops at break" "$(_btv "$T/bt.BR-1.o")" "1 |"
_ofeq "branchT BR-2 old road (control): the statement after a stopped block runs" "$(_btv "$T/bt.BR-2.o")" "1 |3 |"
_ofeq "branchT BR-C old road (control): a block stops at continue" "$(_btv "$T/bt.BR-C.o")" "1 |"
_ofeq "branchT BL-1 old road (control): a block" "$(_btv "$T/bt.BL-1.o")" "1 |2 |"
_ofeq "branchT SL-1 / SL-2 old road (control): two sibling blocks" "$(_btv "$T/bt.SL-1.o") $(_btv "$T/bt.SL-2.o")" "1 |5 | 1 |5 |"
_ofeq "branchT IF-5 old road (control): an if whose arm is a block" "$(_btv "$T/bt.IF-5.o")" "1 |2 |"
_ofeq "branchT IF-6 old road (control): if ...; break; at the top is ignored, the next statement runs" "$(_btv "$T/bt.IF-6.o")" "5 |"
for _id in BR-1 BR-2 BR-C BR-R BL-1 IF-5 IF-6 TG-1 IF-7; do
    _tw="0 1"; case $_id in IF-5|IF-6|TG-1) _tw="139 0";; esac
    fdRow "branchT $_id new road runs to its end (exit / next)" "$(cat "$T/bt.$_id.nx") $(grep -c '^BT NEXT' "$T/bt.$_id.ne")" "$_tw" "0 1"
done
fdRow "branchT BR-1 new road: STARt stops at break, nothing refuses" "$(_btv "$T/bt.BR-1.n") $(grep -c '^REFUSED' "$T/bt.BR-1.ne")" "1 |2 | 0" "1 | 0"
fdRow "branchT BR-2 new road: the top-level statement after the STARt runs (no leak)" "$(_btv "$T/bt.BR-2.n")" "1 |2 |3 |" "1 |3 |"
fdRow "branchT BR-C new road: STARt stops at continue, nothing refuses" "$(_btv "$T/bt.BR-C.n") $(grep -c '^REFUSED' "$T/bt.BR-C.ne")" "1 |2 | 0" "1 | 0"
#  BR-K (SEQ 517 R0, the top-refuse buy): a break at the end of a STARt is caught there -- STARt is a seq, and a seq no loop
#  owns catches its break (SEQ 516). Was 1 before SEQ 516; born red on a scratch revert of opSeq's catch (read 1 there).
fdRow "branchT BR-K new road: a break at the end of a STARt is caught there (stdout / signal after)" "$(_btv "$T/bt.BR-K.n") $(grep '^BRANCHKIND' "$T/bt.BR-K.ne")" "1 | BRANCHKIND 1" "1 | BRANCHKIND 0"
#  BR-R RE-PINNED (SEQ 509 R2): return is built on the new road (SEQ 508). It no longer refuses: the STARt prints 1 and stops
#  at the return. CONTEXT, NOT RULED: a return in a STARt run by a top-level testOP has no action to land in (WH-8S)
_ofeq "branchT BR-R new road (CONTEXT, not ruled): a return in a STARt under a top-level testOP stops the seq (value / refusals)" "$(_btv "$T/bt.BR-R.n") $(grep -c '^REFUSED return' "$T/bt.BR-R.ne")" "1 | 0"
fdRow "branchT BL-1 new road: a block builds a seq" "$(_btv "$T/bt.BL-1.n")" "" "1 |2 |"
fdRow "branchT IF-5 new road: an if whose arm is a block" "$(_btv "$T/bt.IF-5.n")" "" "1 |2 |"
fdRow "branchT IF-6 new road: if ...; break; at the top, the next statement runs" "$(_btv "$T/bt.IF-6.n")" "" "5 |"
fdRow "branchT TG-1 testOP on a raw label whose first child carries a method refuses by name" "$(grep -c '^REFUSED it1 -- not an instruct$' "$T/bt.TG-1.ne")" "0" "1"
#  IF-7 (SEQ 476, H17): an arm that hands up nothing (a refused return) -- If refuses by name, the next statement runs (R6)
#  IF-7 RE-PINNED (SEQ 509 R2): return is built on the new road (SEQ 508), so the arm is an instruct and If no longer refuses.
#  ⚠ R6's "arm handed up no instruct" refusal has LOST ITS LIVE TRIGGER (H17) -- reported; no substitute found (an adjacent-
#  operand arm `qa qb;` does not refuse either)
_ofeq "branchT IF-7 if ...; return; -- the return arm builds, nothing refuses, next runs (refusals / stdout)" "$(grep -c '^REFUSED return' "$T/bt.IF-7.ne") $(grep -c '^REFUSED If -- its \(then arm handed up no instruct\|STATEMENt handed up\)' "$T/bt.IF-7.ne") [$(_btv "$T/bt.IF-7.n")]" "0 0 [5 |]"
#  SL-1, SL-2 (SEQ 478 R0): the STARt leak -- a second STARt, and a second sibling block, each run right; no seq error
fdRow "branchT SL-1 two STARts built in one process each run (stdout / seq errors)" "$(_btv "$T/bt.SL-1.n") $(grep -c 'seq does not contain a list' "$T/bt.SL-1.ne")" "1 | 1" "1 |5 | 0"
fdRow "branchT SL-2 two sibling blocks in one STARt each run (stdout / seq errors)" "$(_btv "$T/bt.SL-2.n") $(grep -c 'seq does not contain a list' "$T/bt.SL-2.ne")" "1 | 1" "1 |5 | 0"
else echo "  FAIL  branchT MISSING"; fail=1
fi

#  ============================================================================
#  ⚑ doT -- SEQ 480 (Tony, 2026-10-30): Do on the new road, PRE-REGISTERED ON TRUNK, born red. Per row the old road and the new
#  road, one process each under an alarm, read by value; the new road also by exit status and sentinel.
_doF=$(ip doT)
_dov () { grep -v '^stop: \|^Search list: \|^Assign at end\|^ *$' "$1" | cat -t | tr '\n' '|'; }
if [ -f "$_doF" ]; then
sed '/^stop();/,$d' "$_doF" > "$T/do.pre"
grep '^DO-[0-9]*|' "$_doF" > "$T/do.list"
while IFS='|' read -r _id _do _dn _da; do
    if [ -n "$_do" ]; then
        { cat "$T/do.pre"; printf '%s\ncerr "DO NEXT":;\ncerr "DO SENTINEL":;\nstop();\n' "$_do"; } > "$T/do.$_id.ok"
        perl -e 'alarm 20; exec @ARGV' "$B" "$T/do.$_id.ok" > "$T/do.$_id.o" 2> "$T/do.$_id.oe"
        _ofeq "doT $_id old road sentinel" "$(grep -c '^DO SENTINEL' "$T/do.$_id.oe")" "1"
    fi
    _run="testOP(it1);"; [ "$_id" = DO-0 ] && _run=""
    { cat "$T/do.pre"; printf '%s\n%s\n%s\ncerr "DO NEXT":;\ncerr "DO SENTINEL":;\nstop();\n' "$_dn" "$_run" "$_da"; } > "$T/do.$_id.nk"
    perl -e 'alarm 20; exec @ARGV' "$B" "$T/do.$_id.nk" > "$T/do.$_id.n" 2> "$T/do.$_id.ne"; echo $? > "$T/do.$_id.nx"
done < "$T/do.list"
_ofeq "doT rows ran (8 of 8)" "$(ls "$T"/do.DO-*.ne 2>/dev/null | wc -l | tr -d ' ')" "8"
_ofeq "doT DO-1 old road (control): count to 3, printing each" "$(_dov "$T/do.DO-1.o")" "1 |2 |3 |"
_ofeq "doT DO-2 old road (control): condition false from the start, the body once" "$(_dov "$T/do.DO-2.o")" "1 |"
_ofeq "doT DO-3 old road (control): break when the count reaches 2" "$(_dov "$T/do.DO-3.o")" "1 |2 |"
_ofeq "doT DO-4 old road (control): continue past the print at 2, and it ends" "$(_dov "$T/do.DO-4.o")" "1 |3 |"
_ofeq "doT DO-5 old road (control): a Do nested in a WHILe, the inner break ends only the inner loop" "$(_dov "$T/do.DO-5.o")" "1 |2 |9 |1 |2 |9 |"
_ofeq "doT DO-6 old road (control): the statement after a Do that broke runs" "$(_dov "$T/do.DO-6.o")" "1 |2 |8 |"
_ofeq "doT DO-7 old road (control): continue on the last pass goes to the test, which ends it" "$(_dov "$T/do.DO-7.o")" "1 |2 |"
_ofeq "doT DO-0 new road: the Do built alone, not run, prints nothing and the file runs on (stdout / exit / sentinel)" "[$(_dov "$T/do.DO-0.n")] $(cat "$T/do.DO-0.nx") $(grep -c '^DO SENTINEL' "$T/do.DO-0.ne")" "[] 0 1"
for _id in DO-1 DO-2 DO-3 DO-4 DO-5 DO-6 DO-7; do
    _ofeq "doT $_id new road runs to its end (exit / sentinel)" "$(cat "$T/do.$_id.nx") $(grep -c '^DO SENTINEL' "$T/do.$_id.ne")" "0 1"
done
fdRow "doT DO-1 new road: count to 3, printing each" "$(_dov "$T/do.DO-1.n")" "" "1 |2 |3 |"
fdRow "doT DO-2 new road: condition false from the start, the body once" "$(_dov "$T/do.DO-2.n")" "" "1 |"
fdRow "doT DO-3 new road: break when the count reaches 2" "$(_dov "$T/do.DO-3.n")" "" "1 |2 |"
fdRow "doT DO-4 new road: continue past the print at 2, and it ends" "$(_dov "$T/do.DO-4.n")" "" "1 |3 |"
fdRow "doT DO-5 new road: a Do nested in a WHILe, the inner break ends only the inner loop" "$(_dov "$T/do.DO-5.n")" "9 |9 |" "1 |2 |9 |1 |2 |9 |"
fdRow "doT DO-6 new road: the statement after a Do that broke runs (no leak)" "$(_dov "$T/do.DO-6.n")" "8 |" "1 |2 |8 |"
_ofeq "doT DO-7 new road: continue on the last pass goes to the test, which ends it" "$(_dov "$T/do.DO-7.n")" "1 |2 |"
else echo "  FAIL  doT MISSING"; fail=1
fi

#  ============================================================================
#  ⚑ slotWordT -- SEQ 843 (2026-12-04): a bare jitEmitter on a define line says so and installs nothing; before, it installed the
#  last emitter named in the run and said nothing. H7: trunk's build reads SW-1 0.
_swF=$(ip slotWordT)
if [ -f "$_swF" ]; then
"$B" "$_swF" > "$T/sw.o" 2> "$T/sw.e"; _ofeq "slotWordT runs (exit)" "$?" "0"
_ofeq "slotWordT sentinel" "$(grep -c '^SW SENTINEL' "$T/sw.e")" "1"
_ofeq "slotWordT SW-1 a bare jitEmitter is said, once; a valued one says nothing (lines)" "$(grep -c '^jitEmitter: expected an emitter name' "$T/sw.e")" "1"
_ofeq "slotWordT SW-2 neither definition keeps the command word as an attribute (dumpField)" "$(grep -v '^stop: \|^Search list: \|^ *$' "$T/sw.o" | tr -d '\t' | tr '\n' '|')" "swQ|compareTier|swOp|compareTier|"
else echo "  FAIL  slotWordT MISSING"; fail=1
fi

#  ============================================================================
#  ⚑ forT -- SEQ 482 (Tony, 2026-10-30): FOr on the new road, PRE-REGISTERED ON TRUNK, born red. Per row the old road and the new
#  road, one process each under an alarm, read by value; the new road also by exit status and sentinel. FR-2 / FR-8 also count the
#  old road's `does not contain a list` line and any REFUSED, since nothing prints either way.
_frF=$(ip forT)
_frv () { grep -v '^stop: \|^Search list: \|^Assign at end\|^ *$' "$1" | cat -t | tr '\n' '|'; }
if [ -f "$_frF" ]; then
sed '/^stop();/,$d' "$_frF" > "$T/fr.pre"
grep '^FR-[0-9A-Z]*|' "$_frF" > "$T/fr.list"
while IFS='|' read -r _id _fo _fn _fa; do
    if [ -n "$_fo" ]; then
        { cat "$T/fr.pre"; printf '%s\ncerr "FR NEXT":;\ncerr "FR SENTINEL":;\nstop();\n' "$_fo"; } > "$T/fr.$_id.ok"
        perl -e 'alarm 20; exec @ARGV' "$B" "$T/fr.$_id.ok" > "$T/fr.$_id.o" 2> "$T/fr.$_id.oe"
        _ofeq "forT $_id old road sentinel" "$(grep -c '^FR SENTINEL' "$T/fr.$_id.oe")" "1"
    fi
    _run="testOP(it1);"; [ "$_id" = FR-0 ] && _run=""
    { cat "$T/fr.pre"; printf '%s\n%s\n%s\ncerr "FR NEXT":;\ncerr "FR SENTINEL":;\nstop();\n' "$_fn" "$_run" "$_fa"; } > "$T/fr.$_id.nk"
    perl -e 'alarm 20; exec @ARGV' "$B" "$T/fr.$_id.nk" > "$T/fr.$_id.n" 2> "$T/fr.$_id.ne"; echo $? > "$T/fr.$_id.nx"
done < "$T/fr.list"
_ofeq "forT rows ran (10 of 10)" "$(ls "$T"/fr.FR-*.ne 2>/dev/null | wc -l | tr -d ' ')" "10"
_ofeq "forT FR-1 old road (control): walk three members in order" "$(_frv "$T/fr.FR-1.o")" "1 |2 |3 |"
#  RE-PINNED 2026-12-04 (Tony: a for over nothing says nothing): FR-2 / FR-8, both roads, the no-list line 1 -> 0. The label's
#  "says so" became "says nothing". Each is read WITH its sentinel row: the file runs on (aCTionFOR hands back falseResult; null ended the run).
_ofeq "forT FR-2 old road (control): an empty source prints nothing, says nothing, nothing refuses (stdout / no-list line / refused)" "[$(_frv "$T/fr.FR-2.o")] $(grep -c 'does not contain a list' "$T/fr.FR-2.oe") $(grep -c '^REFUSED' "$T/fr.FR-2.oe")" "[] 0 0"
_ofeq "forT FR-3 old road (control): break at the second member" "$(_frv "$T/fr.FR-3.o")" "1 |2 |"
_ofeq "forT FR-4 old road (control): continue past the second member" "$(_frv "$T/fr.FR-4.o")" "1 |3 |"
_ofeq "forT FR-5 old road (control): reverse, last first" "$(_frv "$T/fr.FR-5.o")" "3 |2 |1 |"
_ofeq "forT FR-6 old road (control): a FOr nested in a WHILe, the inner break ends only the inner loop" "$(_frv "$T/fr.FR-6.o")" "1 |2 |9 |1 |2 |9 |"
_ofeq "forT FR-7 old road (control): after the loop the cursor holds the last member" "$(_frv "$T/fr.FR-7.o")" "1 |2 |3 |7 |3 |"
_ofeq "forT FR-8 old road (control): a source with no list prints nothing, says nothing, nothing refuses (stdout / no-list line / refused)" "[$(_frv "$T/fr.FR-8.o")] $(grep -c 'does not contain a list' "$T/fr.FR-8.oe") $(grep -c '^REFUSED' "$T/fr.FR-8.oe")" "[] 0 0"
_ofeq "forT FR-0 new road: the FOr built alone, not run, prints nothing and the file runs on (stdout / exit / sentinel)" "[$(_frv "$T/fr.FR-0.n")] $(cat "$T/fr.FR-0.nx") $(grep -c '^FR SENTINEL' "$T/fr.FR-0.ne")" "[] 0 1"
for _id in FR-1 FR-2 FR-3 FR-4 FR-5 FR-6 FR-7 FR-8; do
    _ofeq "forT $_id new road runs to its end (exit / sentinel)" "$(cat "$T/fr.$_id.nx") $(grep -c '^FR SENTINEL' "$T/fr.$_id.ne")" "0 1"
done
fdRow "forT FR-1 new road: walk three members in order" "$(_frv "$T/fr.FR-1.n")" "" "1 |2 |3 |"
fdRow "forT FR-2 new road: an empty source -- as the old road (stdout / no-list line / refused)" "[$(_frv "$T/fr.FR-2.n")] $(grep -c 'does not contain a list' "$T/fr.FR-2.ne") $(grep -c '^REFUSED' "$T/fr.FR-2.ne")" "[] 0 1" "[] 0 0"
fdRow "forT FR-3 new road: break at the second member" "$(_frv "$T/fr.FR-3.n")" "" "1 |2 |"
fdRow "forT FR-4 new road: continue past the second member" "$(_frv "$T/fr.FR-4.n")" "" "1 |3 |"
fdRow "forT FR-5 new road: reverse, last first" "$(_frv "$T/fr.FR-5.n")" "" "3 |2 |1 |"
fdRow "forT FR-6 new road: a FOr nested in a WHILe, the inner break ends only the inner loop" "$(_frv "$T/fr.FR-6.n")" "9 |9 |" "1 |2 |9 |1 |2 |9 |"
fdRow "forT FR-7 new road: after the loop the cursor holds the last member" "$(_frv "$T/fr.FR-7.n")" "7 |" "1 |2 |3 |7 |3 |"
fdRow "forT FR-8 new road: a source with no list -- as the old road (stdout / no-list line / refused)" "[$(_frv "$T/fr.FR-8.n")] $(grep -c 'does not contain a list' "$T/fr.FR-8.ne") $(grep -c '^REFUSED' "$T/fr.FR-8.ne")" "[] 0 1" "[] 0 0"
#  FR-R (SEQ 482 R1): attributes / members refuses by name on the new road, the next statement runs; the old road walks all three
#  RE-PINNED 2026-11-20 (stroke 3, again in 3b): the same trailing word refuses, its line now naming the new road's spellings
_ofeq "forT FR-R old road (control): attributes walks all three (+% attached them as attributes)" "$(_frv "$T/fr.FR-R.o")" "1 |2 |3 |"
_ofeq "forT FR-R new road: attributes / members refuses by name, nothing prints, next runs (refused / stdout / next)" "$(grep -c '^REFUSED FOr a trailing attributes / members -- on the new road the filter goes before the cursor: for members x in y; or for attributes x in y; *$' "$T/fr.FR-R.ne") [$(_frv "$T/fr.FR-R.n")] $(grep -c '^FR NEXT' "$T/fr.FR-R.ne")" "1 [] 1"
else echo "  FAIL  forT MISSING"; fail=1
fi

#  ============================================================================
#  ⚑ ruleDoorT -- SEQ 554 (Tony, 2026-11-07): ITERATe compiled through the rule door. Per row one process interpreted and one with
#  jitterRule(ITERATe);, by value against each other AND the pin, by exit and sentinel. The native count and the per-fire count are
#  asserted by value: compiled = interpreted alone would pass with the interpreted road doing all the work.
_rdF=$(ip ruleDoorT)
_rdv () { grep -v '^stop: \|^Search list: \|^Assign at end\|^ *$' "$1" | cat -t | tr '\n' '|'; }
_rdrun () {  # name  arm-line  statements
    { cat "$T/rd.pre"; [ -n "$2" ] && printf '%s\n' "$2"; printf '%s\ncerr "RD SENTINEL":;\nstop();\n' "$3"; } > "$T/rd.$1.k"
    perl -e 'alarm 30; exec @ARGV' "$B" "$T/rd.$1.k" > "$T/rd.$1.o" 2> "$T/rd.$1.e"; echo $? > "$T/rd.$1.x"
}
if [ -f "$_rdF" ]; then
sed '/^stop();/,$d' "$_rdF" > "$T/rd.pre"
grep '^RD-[0-9]*|' "$_rdF" > "$T/rd.list"
_rdn=0
while IFS='|' read -r _id _st _pin; do
    _rdn=$((_rdn+1)); _pin="${_pin%|}|"
    _rdrun "$_id.i" "" "$_st"
    _rdrun "$_id.c" "jitterRule(ITERATe);" "$_st"
    _ofeq "ruleDoorT $_id interpreted exit, sentinel" "$(cat "$T/rd.$_id.i.x") $(grep -c '^RD SENTINEL' "$T/rd.$_id.i.e")" "0 1"
    _ofeq "ruleDoorT $_id compiled exit, sentinel" "$(cat "$T/rd.$_id.c.x") $(grep -c '^RD SENTINEL' "$T/rd.$_id.c.e")" "0 1"
    _ofeq "ruleDoorT $_id interpreted value" "$(_rdv "$T/rd.$_id.i.o")" "$_pin"
    _ofeq "ruleDoorT $_id compiled = interpreted" "$(_rdv "$T/rd.$_id.c.o")" "$(_rdv "$T/rd.$_id.i.o")"
    #  REGISTERED SEQ 601 (Tony, 2026-11-10): ITERATe is a parent, so jitterRule(ITERATe) opts in its four shapes (SEQ 595's parent arm)
    #  and the exit report names them. The door row SUMS built and fired over the four; fired equals the old single rule's on every
    #  row, built equals it but on RD-6 and RD-7, which fire two DIFFERENT shapes (attributes then members): two rules built, 2 for 1.
    #  The walk line is the default action's, native 3 handed 8 (the hand action's was native 15 handed 8), one per shape that fired.
    _f=1; _b=1; case "$_id" in RD-6|RD-7) _f=2; _b=2;; esac
    #  RE-PINNED SEQ 602 R3 (Tony, 2026-11-10), RD-6 and RD-7 at built 2: each iterate shape is its own rule, so two shapes fired build two (SEQ 601).
    _dl="built, fired summed over ITERATe's four shapes"; [ "$_b" = 2 ] && _dl="$_dl -- each iterate shape is its own rule, so two shapes fired build two (SEQ 601)"
    fdRow "ruleDoorT $_id through the door: $_dl" "$(grep -E '^=== jitter rule: ITER(BOTh|ATTRs|MEMBERs|PLAIn) built [0-9]+ fired [0-9]+ ===$' "$T/rd.$_id.c.e" | awk '{b+=$6; f+=$8} END {print b+0, f+0}')" "0 0" "$_b $_f"
    fdRow "ruleDoorT $_id walk lines: a shape's, native 3 handed 8" "$(grep -cE '^=== jitter rule walk: ITER(BOTh|ATTRs|MEMBERs|PLAIn) native 3 handed 8 ===' "$T/rd.$_id.c.e")" "0" "$_b"
    fdRow "ruleDoorT $_id the parent itself is not opted: lines naming ITERATe built" "$(grep -c '^=== jitter rule: ITERATe built' "$T/rd.$_id.c.e")" "1" "0"
done < "$T/rd.list"
_ofeq "ruleDoorT rows ran (9 of 9)" "$_rdn" "9"
#  jitter; ALONE does not open a rule fire (R1): BRANCh, opted in and never fired, proves the report printed; ITERATe has no line
_rdrun jA 'jitter; jitterRule(BRANCh);' 'it1 = STARt("iterate ic attributes on fm; while ++ic; print *ic:;"); testOP(it1);'
_ofeq "ruleDoorT jitter; alone: value" "$(_rdv "$T/rd.jA.o")" "7 |8 |"
#  SEQ 603 REGISTERED: BRANCh is a parent, so the opt-in names its four shapes; the report prints one line for each, none built, none fired
fdRow "ruleDoorT jitter; alone: the report printed for BRANCh's four shapes, nothing built or fired" "$(grep -cE '^=== jitter rule: (BREAk|CONTINUe|RETURNVALUe|RETURn) built 0 fired 0 ===' "$T/rd.jA.e")" "0" "4"
_ofeq "ruleDoorT jitter; alone: ITERATe did not go through the door" "$(grep -c 'ITERATe' "$T/rd.jA.e")" "0"
#  the opt-in refuses what is not a rule, by name, and the run goes on
_rdrun nR 'jitterRule(fa);' 'print "next":;'
_ofeq "ruleDoorT jitterRule on a non-rule refuses by name" "$(grep -c '^REFUSED fa -- jitterRule: not a rule' "$T/rd.nR.e") $(_rdv "$T/rd.nR.o")" "1 next |"
#  THE R2 GUARD'S REACH: three scratch rules, because ITERATe cannot reach it. Preset it1 so a fire that adopts something shows it
#  F-146 REGISTERED (SEQ 567 R2, on trunk before the cure): each read pinned at today's value with the intended beside it. Option b:
#  a rule that runs off its end is refused by name on both roads, and the guard goes. FELLOFf is the one that runs off its end.
_rdg () {  # rule  interp-today interp-intended  compiled-today compiled-intended  guard-today  offEnd-today offEnd-intended
    _s="it1 = \"untouched\"; it1 = $1(\"abc\"); print \"ANS\" it1:;"
    _rdrun "g$1.i" "" "$_s"
    _rdrun "g$1.c" "jitterRule($1);" "$_s"
    fdRow "ruleDoorT guard $1 interpreted" "$(_rdv "$T/rd.g$1.i.o")" "$2" "$3"
    fdRow "ruleDoorT guard $1 compiled" "$(_rdv "$T/rd.g$1.c.o")" "$4" "$5"
    fdRow "ruleDoorT guard $1 guard lines" "$(grep -c "^REFUSED $1 -- a compiled rule handed back a count" "$T/rd.g$1.c.e")" "$6" "0"
    fdRow "ruleDoorT guard $1 ran-off-its-end refusals, interpreted / compiled" "$(grep -c "^REFUSED $1 -- the rule ran off its end" "$T/rd.g$1.i.e") $(grep -c "^REFUSED $1 -- the rule ran off its end" "$T/rd.g$1.c.e")" "$7" "$8"
    _ofeq "ruleDoorT guard $1 went through the door" "$(grep -c "^=== jitter rule: $1 built 1 fired 1 ===" "$T/rd.g$1.c.e")" "1"
}
_rdg KEEPs   "ANS untouched |" "ANS untouched |"  "ANS untouched |" "ANS untouched |"  0  "0 0" "0 0"
_rdg REFUSEs "ANS untouched |" "ANS untouched |"  "ANS untouched |" "ANS untouched |"  1  "0 0" "0 0"
_rdg FELLOFf "ANS 1 |"         "ANS untouched |"  "ANS untouched |" "ANS untouched |"  1  "0 0" "1 1"
#  F-146 (SEQ 567 R3): a compiled ACTION that refuses mid-body hands back nothing (kind 0), as interpreted. The rule door masks the kind (it
#  re-arms the refusal), so an action carries the row. H7 (the armed exit's kind 0 removed): compiled reads ANS 1, a box.
_ras='it1 = "untouched"; it1 = refAct(); print "ANS" it1:;'; _rdrun aI "" "$_ras"; _rdrun aC "jitter;" "$_ras"
_ofeq "ruleDoorT RA refAct interpreted: refused, adopts nothing; exit, sentinel" "$(_rdv "$T/rd.aI.o") x$(cat "$T/rd.aI.x") s$(grep -c '^RD SENTINEL' "$T/rd.aI.e")" "ANS it1 | x0 s1"
_ofeq "ruleDoorT RA refAct compiled = interpreted: adopts nothing; exit, sentinel" "$(_rdv "$T/rd.aC.o") x$(cat "$T/rd.aC.x") s$(grep -c '^RD SENTINEL' "$T/rd.aC.e")" "ANS it1 | x0 s1"
_ofeq "ruleDoorT RA refAct went compiled: built 1 called 1" "$(grep -c '^=== jitter: refAct built 1 called 1 ===' "$T/rd.aC.e")" "1"
#  SEQ 559: the copy keeps its tag and value, a star on a star reads through natively; native above 0 on both
_rds='it1 = COPYs("abc");'; _rdrun cI "" "$_rds"; _rdrun cC "jitterRule(COPYs);" "$_rds"
_ofeq "ruleDoorT COPYs interpreted: the copy keeps its tag, its value" "$(_rdv "$T/rd.cI.o")" "cpSrc |9 |"
_ofeq "ruleDoorT COPYs compiled = interpreted" "$(_rdv "$T/rd.cC.o")" "$(_rdv "$T/rd.cI.o")"
_ofeq "ruleDoorT COPYs a native copyOf: native above 0, fired 1" "$(grep -c '^=== jitter rule walk: COPYs native [1-9]' "$T/rd.cC.e") $(grep -c '^=== jitter rule: COPYs built 1 fired 1 ===' "$T/rd.cC.e")" "1 1"
_rds='it1 = DBLs("abc");'; _rdrun dI "" "$_rds"; _rdrun dC "jitterRule(DBLs);" "$_rds"
_ofeq "ruleDoorT DBLs interpreted: a star on a star reads through" "$(_rdv "$T/rd.dI.o")" "6 |"
_ofeq "ruleDoorT DBLs compiled = interpreted" "$(_rdv "$T/rd.dC.o")" "$(_rdv "$T/rd.dI.o")"
_ofeq "ruleDoorT DBLs a native **: native above 0, fired 1" "$(grep -c '^=== jitter rule walk: DBLs native [1-9]' "$T/rd.dC.e") $(grep -c '^=== jitter rule: DBLs built 1 fired 1 ===' "$T/rd.dC.e")" "1 1"
_rdrun aI "" 'dblAct();'; _rdrun aC "" 'testing(dblAct);'
_ofeq "ruleDoorT dblAct interpreted: dbl 6" "$(grep -c '^dbl 6' "$T/rd.aI.o")" "1"
_ofeq "ruleDoorT dblAct compiled, ** in an action reads through natively, degrade 0" "$(grep -c '^dbl 6' "$T/rd.aC.o") $(grep -c '^=== jitDegrade count = 0 ===' "$T/rd.aC.o")" "1 1"
#  KEEPs' label keeps its word on both arms: the return handed back the label, and the fire adopted it
_rdrun kI "" 'it1 = "untouched"; it1 = KEEPs("abc"); dumpContents(it1);'
_rdrun kC "jitterRule(KEEPs);" 'it1 = "untouched"; it1 = KEEPs("abc"); dumpContents(it1);'
_ofeq "ruleDoorT KEEPs' label carries its term, interpreted" "$(grep -c 'word=abc' "$T/rd.kI.o")" "1"
_ofeq "ruleDoorT KEEPs' label carries its term, compiled" "$(grep -c 'word=abc' "$T/rd.kC.o")" "1"
fi

#  ============================================================================
#  ⚑ refusedCondT -- F-147, SEQ 556 (Tony, 2026-11-07): a refused condition crashed the new road at exit 139. Per row, by value: exit, the
#  child's refusal, the attach's refusal by name, the statement after it still runs, and the sentinel. Each run bounded at 20 s.
_rcF=$(ip refusedCondT)
if [ -f "$_rcF" ]; then
sed '/^stop();/,$d' "$_rcF" > "$T/rc.pre"
grep '^RC-[A-Za-z]*|' "$_rcF" > "$T/rc.list"
_rcn=0
while IFS='|' read -r _id _st _nm; do
    _rcn=$((_rcn+1))
    { cat "$T/rc.pre"; printf '%s\nprint "NEXT":;\ncerr "RC SENTINEL":;\nstop();\n' "$_st"; } > "$T/rc.$_id.k"
    perl -e 'alarm 20; exec @ARGV' "$B" "$T/rc.$_id.k" > "$T/rc.$_id.o" 2> "$T/rc.$_id.e"; echo $? > "$T/rc.$_id.x"
    _ofeq "refusedCondT $_id exit, sentinel" "$(cat "$T/rc.$_id.x") $(grep -c '^RC SENTINEL' "$T/rc.$_id.e")" "0 1"
    _ofeq "refusedCondT $_id the child's refusal by name" "$(grep -c '^REFUSED + -- a list of adjacent operands' "$T/rc.$_id.e")" "1"
    if [ "$_id" = RC-While ] || [ "$_id" = RC-sWhile ]; then
        #  SEQ 580 REGISTERED: WHILe's default action refuses its condition slot by the slot's label, before any attach
        fdRow "refusedCondT $_id the default action's slot line | REFUSED lines in all (SEQ 596 R1: one refusal per statement)" "$(grep -c '^REFUSED WHILe -- its EXPRESSIOn handed up nothing' "$T/rc.$_id.e") | $(grep -c '^REFUSED' "$T/rc.$_id.e")" "1 | 2" "0 | 1"
    elif [ "$_id" = RC-If ] || [ "$_id" = RC-ElseIf ] || [ "$_id" = RC-sIf ]; then
        #  SEQ 592 REGISTERED: If's and ELSEIf's default action refuses the condition slot by the slot's label, before any attach
        _rcR=If; [ "$_id" = RC-ElseIf ] && _rcR=ELSEIf
        fdRow "refusedCondT $_id the default action's slot line | REFUSED lines in all (SEQ 596 R1: one refusal per statement)" "$(grep -c "^REFUSED $_rcR -- its EXPRESSIOn handed up nothing" "$T/rc.$_id.e") | $(grep -c '^REFUSED' "$T/rc.$_id.e")" "1 | 2" "0 | 1"
    elif [ "$_id" = RC-For ]; then
        #  SEQ 594 REGISTERED: the forward rule's default action refuses its source slot by the slot's label, before any attach
        fdRow "refusedCondT $_id the default action's slot line | REFUSED lines in all (SEQ 596 R1: one refusal per statement)" "$(grep -c '^REFUSED FORWARd -- its EXPRESSIOn handed up nothing' "$T/rc.$_id.e") | $(grep -c '^REFUSED' "$T/rc.$_id.e")" "1 | 2" "0 | 1"
    elif [ "$_id" = RC-Do ]; then
        #  SEQ 591 REGISTERED: Do's default action refuses its condition slot by the slot's label, before any attach
        fdRow "refusedCondT $_id the default action's slot line | REFUSED lines in all (SEQ 596 R1: one refusal per statement)" "$(grep -c '^REFUSED Do -- its EXPRESSIOn handed up nothing' "$T/rc.$_id.e") | $(grep -c '^REFUSED' "$T/rc.$_id.e")" "1 | 2" "0 | 1"
    elif [ "$_id" = RC-Branch ] || [ "$_id" = RC-sBranch ]; then
        #  SEQ 603 REGISTERED: the return-with-a-value shape's default action meets a value slot that handed up nothing; the hand action's
        #  attach into retArms, and its second refusal line, are gone (one refusal per statement, SEQ 596 R1)
        fdRow "refusedCondT $_id the retArms attach line | REFUSED lines in all (SEQ 596 R1: one refusal per statement)" "$(grep -c '^REFUSED retArms -- Operator +% -- an operand that is nothing' "$T/rc.$_id.e") | $(grep -c '^REFUSED' "$T/rc.$_id.e")" "1 | 2" "0 | 1"
    else
        _ofeq "refusedCondT $_id the attach's refusal names $_nm" "$(grep -c "^REFUSED $_nm -- Operator +% -- an operand that is nothing" "$T/rc.$_id.e")" "1"
    fi
    _ofeq "refusedCondT $_id the next statement ran" "$(grep -c '^NEXT' "$T/rc.$_id.o")" "1"
done < "$T/rc.list"
_ofeq "refusedCondT rows ran (11 of 11)" "$_rcn" "11"
fi

#  ⚑ whileOpT -- SEQ 580 (Tony, 2026-11-09): WHILe as an operator, op= and a default action. One process per row: exit and sentinel;
#  stdout and the REFUSED lines naming WHILe / whileArms / xl1 (line numbers stripped, H3), each fdRow today beside intended.
_woF=$(ip whileOpT)
if [ -f "$_woF" ]; then
sed '/^stop();/,$d' "$_woF" > "$T/wo.pre"
grep '^WO-[0-9]*\^' "$_woF" > "$T/wo.list"
_won=0
while IFS='^' read -r _id _st _to _tr _io _ir; do
    _won=$((_won+1))
    { cat "$T/wo.pre"; printf '%s\nprint "NEXT":;\ncerr "WO SENTINEL":;\nstop();\n' "$_st"; } > "$T/wo.$_id.k"
    perl -e 'alarm 20; exec @ARGV' "$B" "$T/wo.$_id.k" > "$T/wo.$_id.o" 2> "$T/wo.$_id.e"; echo $? > "$T/wo.$_id.x"
    _ofeq "whileOpT $_id exit, sentinel" "$(cat "$T/wo.$_id.x") $(grep -c '^WO SENTINEL' "$T/wo.$_id.e")" "0 1"
    fdRow "whileOpT $_id stdout" "$(grep -v '^stop: \|^Search list: \|^NEXT\|^ *$' "$T/wo.$_id.o" | tr '\n' '|')" "$_to" "$_io"
    #  SEQ 596 R1 REGISTERED: the column holds EVERY REFUSED line -- today the first refusal and the default action's slot line, intended the first alone
    fdRow "whileOpT $_id refusals" "$(grep '^REFUSED\|parse failed' "$T/wo.$_id.e" | sed 's/ \[line [0-9]*\]//' | tr '\n' '|')" "$_tr" "$_ir"
done < "$T/wo.list"
_ofeq "whileOpT rows ran (4 of 4)" "$_won" "4"
else echo "  FAIL  whileOpT MISSING"; fail=1; fi

#  ⚑ doOpT -- SEQ 591 (Tony, 2026-11-10): Do as an operator, WHILe's shape. One process per row: exit and sentinel; stdout and the
#  REFUSED lines naming Do / doArms / xl1 or a parse failed line (line numbers stripped, H3), each fdRow today beside intended.
_dpF=$(ip doOpT)
if [ -f "$_dpF" ]; then
sed '/^stop();/,$d' "$_dpF" > "$T/dp.pre"
grep '^DP-[0-9]*\^' "$_dpF" > "$T/dp.list"
_dpn=0
while IFS='^' read -r _id _st _to _tr _io _ir; do
    _dpn=$((_dpn+1))
    { cat "$T/dp.pre"; printf '%s\nprint "NEXT":;\ncerr "DP SENTINEL":;\nstop();\n' "$_st"; } > "$T/dp.$_id.k"
    perl -e 'alarm 20; exec @ARGV' "$B" "$T/dp.$_id.k" > "$T/dp.$_id.o" 2> "$T/dp.$_id.e"; echo $? > "$T/dp.$_id.x"
    _ofeq "doOpT $_id exit, sentinel" "$(cat "$T/dp.$_id.x") $(grep -c '^DP SENTINEL' "$T/dp.$_id.e")" "0 1"
    fdRow "doOpT $_id stdout" "$(grep -v '^stop: \|^Search list: \|^NEXT\|^ *$' "$T/dp.$_id.o" | tr '\n' '|')" "$_to" "$_io"
    #  SEQ 596 R1 REGISTERED: the column holds EVERY REFUSED line -- today the first refusal and the default action's slot line, intended the first alone
    fdRow "doOpT $_id refusals" "$(grep '^REFUSED\|parse failed' "$T/dp.$_id.e" | sed 's/ \[line [0-9]*\]//' | tr '\n' '|')" "$_tr" "$_ir"
done < "$T/dp.list"
_ofeq "doOpT rows ran (6 of 6)" "$_dpn" "6"
else echo "  FAIL  doOpT MISSING"; fail=1; fi

#  ⚑ ifOpT -- SEQ 592 (Tony, 2026-11-10): If and ELSEIf as operators. One process per row: exit and sentinel; stdout and the REFUSED
#  lines naming If / ELSEIf / ifArms / xl1 or a parse failed line (line numbers stripped, H3), each fdRow today beside intended.
_ioF=$(ip ifOpT)
if [ -f "$_ioF" ]; then
sed '/^stop();/,$d' "$_ioF" > "$T/io.pre"
grep '^IO-[0-9]*\^' "$_ioF" > "$T/io.list"
_ion=0
while IFS='^' read -r _id _st _to _tr _io _ir; do
    _ion=$((_ion+1))
    { cat "$T/io.pre"; printf '%s\nprint "NEXT":;\ncerr "IO SENTINEL":;\nstop();\n' "$_st"; } > "$T/io.$_id.k"
    perl -e 'alarm 20; exec @ARGV' "$B" "$T/io.$_id.k" > "$T/io.$_id.o" 2> "$T/io.$_id.e"; echo $? > "$T/io.$_id.x"
    _ofeq "ifOpT $_id exit, sentinel" "$(cat "$T/io.$_id.x") $(grep -c '^IO SENTINEL' "$T/io.$_id.e")" "0 1"
    fdRow "ifOpT $_id stdout" "$(grep -v '^stop: \|^Search list: \|^NEXT\|^ *$' "$T/io.$_id.o" | tr '\n' '|')" "$_to" "$_io"
    #  SEQ 596 R1 REGISTERED: the column holds EVERY REFUSED line -- today the first refusal and the default action's slot line, intended the first alone
    fdRow "ifOpT $_id refusals" "$(grep '^REFUSED\|parse failed' "$T/io.$_id.e" | sed 's/ \[line [0-9]*\]//' | tr '\n' '|')" "$_tr" "$_ir"
done < "$T/io.list"
_ofeq "ifOpT rows ran (8 of 8)" "$_ion" "8"
else echo "  FAIL  ifOpT MISSING"; fail=1; fi

#  ⚑ forOpT -- SEQ 594 (Tony, 2026-11-10): FOr split into FORBACk and FORWARd, each an operator. One process per row: exit and sentinel;
#  stdout and the REFUSED lines naming FOr / FORBACk / FORWARd / forArms / xl1 or a parse failed line (line numbers stripped, H3).
#  ALSO REGISTERED for the cure, no row form on trunk: defineOwnT DO-7 / DO-8 read the two restriction words through
#  KantGrammar["LOOPRESTRICt"]; the words move under LOOPKINd (LOOPRESTRICt becomes a rule over it, so its action fires), and the
#  fixture's path is re-aimed there, values unchanged.
_foF=$(ip forOpT)
if [ -f "$_foF" ]; then
sed '/^stop();/,$d' "$_foF" > "$T/fo.pre"
grep '^FO-[0-9]*\^' "$_foF" > "$T/fo.list"
_fon=0
while IFS='^' read -r _id _st _to _tr _io _ir; do
    _fon=$((_fon+1))
    { cat "$T/fo.pre"; printf '%s\nprint "NEXT":;\ncerr "FO SENTINEL":;\nstop();\n' "$_st"; } > "$T/fo.$_id.k"
    perl -e 'alarm 20; exec @ARGV' "$B" "$T/fo.$_id.k" > "$T/fo.$_id.o" 2> "$T/fo.$_id.e"; echo $? > "$T/fo.$_id.x"
    _ofeq "forOpT $_id exit, sentinel" "$(cat "$T/fo.$_id.x") $(grep -c '^FO SENTINEL' "$T/fo.$_id.e")" "0 1"
    fdRow "forOpT $_id stdout" "$(grep -v '^stop: \|^Search list: \|^NEXT\|^ *$' "$T/fo.$_id.o" | tr '\n' '|')" "$_to" "$_io"
    #  SEQ 596 R1 REGISTERED: the column holds EVERY REFUSED line -- today the first refusal and the default action's slot line, intended the first alone
    fdRow "forOpT $_id refusals" "$(grep '^REFUSED\|parse failed' "$T/fo.$_id.e" | sed 's/ \[line [0-9]*\]//' | tr '\n' '|')" "$_tr" "$_ir"
done < "$T/fo.list"
_ofeq "forOpT rows ran (9 of 9)" "$_fon" "9"
else echo "  FAIL  forOpT MISSING"; fail=1; fi

#  ⚑ arrowExprT -- SEQ 595 R2 (Tony, 2026-11-10): PINNED, NOT CURED. A <- with no target inside an ordinary expression: the old road
#  refuses by name, the new road drops it silently and uses the operand. One process per row per road; intended = the old road.
_axF=$(ip arrowExprT)
if [ -f "$_axF" ]; then
sed '/^stop();/,$d' "$_axF" > "$T/ax.pre"
grep '^AX-[0-9]*\^' "$_axF" > "$T/ax.list"
_axn=0
_axv () { echo "$(grep -v '^stop: \|^Search list: \|^ *$' "$1.o" | tr '\n' '|') / $(grep -c '^REFUSED <- ' "$1.e")"; }
while IFS='^' read -r _id _st _oo _or _no _nr; do
    _axn=$((_axn+1))
    { cat "$T/ax.pre"; printf '%s\nprint "Q":;\ncerr "AX SENTINEL":;\nstop();\n' "$_st"; } > "$T/ax.$_id.o.k"
    { cat "$T/ax.pre"; printf 'it1 = FILe("%s");\nprint "Q":;\ncerr "AX SENTINEL":;\nstop();\n' "$_st"; } > "$T/ax.$_id.n.k"
    for _r in o n; do perl -e 'alarm 20; exec @ARGV' "$B" "$T/ax.$_id.$_r.k" > "$T/ax.$_id.$_r.o" 2> "$T/ax.$_id.$_r.e"; echo $? > "$T/ax.$_id.$_r.x"; done
    _ofeq "arrowExprT $_id exit, sentinel, old | new" "$(cat "$T/ax.$_id.o.x") $(grep -c '^AX SENTINEL' "$T/ax.$_id.o.e") | $(cat "$T/ax.$_id.n.x") $(grep -c '^AX SENTINEL' "$T/ax.$_id.n.e")" "0 1 | 0 1"
    if [ "$_id" = AX-5 ]; then
        #  SEQ 597 R0 REGISTERED: <- retires as an operator, so the ordinary rebind AX-5 stops being the control and refuses by name on both roads
        fdRow "arrowExprT $_id old road: x <- y, stdout / REFUSED <- lines (retired: refused by name)" "$(_axv "$T/ax.$_id.o")" "$_oo / $_or" "Q | / 1"
        fdRow "arrowExprT $_id new road: x <- y, stdout / REFUSED <- lines (retired: refused by name)" "$(_axv "$T/ax.$_id.n")" "$_no / $_nr" "Q | / 1"
    else
        _ofeq "arrowExprT $_id old road (control): stdout / REFUSED <- lines" "$(_axv "$T/ax.$_id.o")" "$_oo / $_or"
        fdRow "arrowExprT $_id new road: stdout / REFUSED <- lines (intended: the old road's)" "$(_axv "$T/ax.$_id.n")" "$_no / $_nr" "$_oo / $_or"
    fi
done < "$T/ax.list"
_ofeq "arrowExprT rows ran (5 of 5)" "$_axn" "5"
else echo "  FAIL  arrowExprT MISSING"; fail=1; fi

#  ⚑ prefixOpT -- SEQ 597 R2 (Tony, 2026-11-10): PINNED, NOT CURED. Every Operators entry in a prefix position, as an assignment's right
#  side and as a print item, both roads; one process each under an alarm. Value: [stdout] r<REFUSED lines> p<the prefix-position wording>
#  x<exit> s<sentinel>. A non-unary entry is an fdRow, today beside intended (refused by name, one wording, the next statement runs);
#  a unary entry is pinned at today's value. On the new road 16 entries end the run at exit 139 (27 of their runs).
_pxF=$(ip prefixOpT)
if [ -f "$_pxF" ]; then
sed '/^stop();/,$d' "$_pxF" > "$T/px.pre"
grep '^PX-[0-9]*	' "$_pxF" > "$T/px.list"
_pxn=0
_pxrun () {  # name  body
    { cat "$T/px.pre"; printf '%s\nprint "Q":;\ncerr "PX SENTINEL":;\nstop();\n' "$2"; } > "$T/px.$1.k"
    perl -e 'alarm 20; exec @ARGV' "$B" "$T/px.$1.k" > "$T/px.$1.o" 2> "$T/px.$1.e"; _pxx=$?
    echo "[$(grep -v '^stop: \|^Search list: \|^ *$' "$T/px.$1.o" | tr '\n' '|')] r$(grep -c '^REFUSED' "$T/px.$1.e") p$(grep -c 'in a prefix position with no target' "$T/px.$1.e") x$_pxx s$(grep -c 'PX SENTINEL' "$T/px.$1.e")"
}
while IFS='	' read -r _id _op _cl _oa _na _opr _npr; do
    _pxn=$((_pxn+1))
    _sa="qr = $_op qb; print qr:;"; _sp="print $_op qb:;"
    _v1=$(_pxrun "$_pxn.oa" "$_sa"); _v2=$(_pxrun "$_pxn.na" "it1 = FILe(\"$_sa\");"); _v3=$(_pxrun "$_pxn.op" "$_sp"); _v4=$(_pxrun "$_pxn.np" "it1 = FILe(\"$_sp\");")
    if [ "$_cl" = n ]; then
        fdRow "prefixOpT $_id $_op old road, assignment" "$_v1" "$_oa" "[0 |Q |] r1 p1 x0 s1"
        fdRow "prefixOpT $_id $_op new road, assignment" "$_v2" "$_na" "[0 |Q |] r1 p1 x0 s1"
        fdRow "prefixOpT $_id $_op old road, print item" "$_v3" "$_opr" "[Q |] r1 p1 x0 s1"
        #  RE-PINNED SEQ 599 A3 (Tony, 2026-11-10): in a print, : + - are shortcuts (SHORTCUt). These five never reach the expression as
        #  an operator in a prefix position -- print's flag reader takes : + and - first -- so they are pinned at the shortcuts' own behaviour.
        case "$_id" in
            PX-44|PX-45|PX-50|PX-57|PX-61) _ofeq "prefixOpT $_id $_op new road, print item -- in a print, : + - are shortcuts (SHORTCUt), pinned" "$_v4" "$_npr" ;;
            *) fdRow "prefixOpT $_id $_op new road, print item" "$_v4" "$_npr" "[Q |] r1 p1 x0 s1" ;;
        esac
    else
        _ofeq "prefixOpT $_id $_op (a unary, pinned) old | new assignment, old | new print item" "$_v1 | $_v2 | $_v3 | $_v4" "$_oa | $_na | $_opr | $_npr"
    fi
done < "$T/px.list"
#  SEQ 603: PX-18 (branchSignal) retired by mapping to PX-69..72, the four ops that replace it: 68 - 1 + 4.
_ofeq "prefixOpT rows ran (71 of 71)" "$_pxn" "71"
else echo "  FAIL  prefixOpT MISSING"; fail=1; fi

#  ⚑ branchOpT -- SEQ 603 (Tony, 2026-11-10): BRANCh as four fixed shapes. Per row one process plain and one with jitterRule(BRANCh);
#  the value by value, compiled against plain, and the door: built and fired summed over the four shapes (was "BRANCh built 1 fired N").
_boF=$(ip branchOpT)
if [ -f "$_boF" ]; then
sed '/^stop();/,$d' "$_boF" > "$T/bo.pre"
grep '^BO-[0-9]*\^' "$_boF" > "$T/bo.list"
_bon=0
_borun () {  # name  arm-line  statements
    { cat "$T/bo.pre"; [ -n "$2" ] && printf '%s\n' "$2"; printf '%s\ncerr "BO SENTINEL":;\nstop();\n' "$3"; } > "$T/bo.$1.k"
    perl -e 'alarm 20; exec @ARGV' "$B" "$T/bo.$1.k" > "$T/bo.$1.o" 2> "$T/bo.$1.e"; _box=$?
    _bov="[$(grep -v '^stop: \|^Search list: \|^===\|^ *$' "$T/bo.$1.o" | tr '\n' '|')] r$(grep -c '^REFUSED' "$T/bo.$1.e") x$_box s$(grep -c 'BO SENTINEL' "$T/bo.$1.e")"
}
while IFS='^' read -r _id _st _v _d; do
    _bon=$((_bon+1))
    _borun "$_id.i" "" "$_st"; _boi="$_bov"
    _borun "$_id.c" "jitterRule(BRANCh);" "$_st"
    _ofeq "branchOpT $_id value" "$_boi" "$_v"
    _ofeq "branchOpT $_id compiled = plain" "$_bov" "$_boi"
    fdRow "branchOpT $_id through the door: built, fired summed over BRANCh's four shapes" "$(grep -E '^=== jitter rule: (BREAk|CONTINUe|RETURNVALUe|RETURn) built [0-9]+ fired [0-9]+ ===$' "$T/bo.$_id.c.e" | awk '{b+=$6; f+=$8} END {print b+0, f+0}')" "0 0" "$_d"
done < "$T/bo.list"
_ofeq "branchOpT rows ran (5 of 5)" "$_bon" "5"
else echo "  FAIL  branchOpT MISSING"; fail=1; fi

#  ⚑ iterOpT -- SEQ 601 (Tony, 2026-11-10): ITERATe as fixed shapes, each an operator built by the default action; three since SEQ 604
#  (ITERBOTh is the plain walk; both filter words are no shape, IO-10). One process per
#  row under an alarm; value = [stdout] r<REFUSED lines> adj / pre / plus <three wordings> x<exit> s<sentinel>; today beside intended.
_ioF=$(ip iterOpT)
if [ -f "$_ioF" ]; then
sed '/^stop();/,$d' "$_ioF" > "$T/io.pre"
grep '^IO-[0-9]*\^' "$_ioF" > "$T/io.list"
_ion=0
while IFS='^' read -r _id _st _tv _iv; do
    _ion=$((_ion+1))
    { cat "$T/io.pre"; printf '%s\ncerr "IO SENTINEL":;\nstop();\n' "$_st"; } > "$T/io.$_id.k"
    perl -e 'alarm 20; exec @ARGV' "$B" "$T/io.$_id.k" > "$T/io.$_id.o" 2> "$T/io.$_id.e"; _iox=$?
    fdRow "iterOpT $_id" "[$(grep -v '^stop: \|^Search list: \|^Assign at end\|^===\|^ *$' "$T/io.$_id.o" | tr '\n' '|')] r$(grep -c '^REFUSED' "$T/io.$_id.e") adj$(grep -c 'a list of adjacent operands' "$T/io.$_id.e") pre$(grep -c 'in a prefix position with no target' "$T/io.$_id.e") plus$(grep -c 'Operator + -- cannot apply' "$T/io.$_id.e") x$_iox s$(grep -c 'IO SENTINEL' "$T/io.$_id.e")" "$_tv" "$_iv"
done < "$T/io.list"
_ofeq "iterOpT rows ran (10 of 10)" "$_ion" "10"
else echo "  FAIL  iterOpT MISSING"; fail=1; fi

#  ⚑ notBuiltT -- SEQ 599 A0 (Tony, 2026-11-10): the ten reserved Operators entries refuse by name between two operands, both roads,
#  as a condition, in an action interpreted and compiled, and in a new-road action body. One process per run under an alarm. Value:
#  [stdout] nb<not-built lines naming the op> o<other REFUSED lines> x<exit> s<sentinel>; today (seal 432's binary) beside intended.
_nbF=$(ip notBuiltT)
if [ -f "$_nbF" ]; then
sed '/^stop();/,$d' "$_nbF" > "$T/nb.pre"
grep '^OP	\|^ROW	' "$_nbF" > "$T/nb.list"
_nbn=0
_nbrun () {  # statements  op
    _nbn=$((_nbn+1))
    { cat "$T/nb.pre"; printf '%s\nprint "Q":;\ncerr "NB SENTINEL":;\nstop();\n' "$1"; } > "$T/nb.$_nbn.k"
    perl -e 'alarm 20; exec @ARGV' "$B" "$T/nb.$_nbn.k" > "$T/nb.$_nbn.o" 2> "$T/nb.$_nbn.e"; _nbx=$?
    _nbv="[$(grep -v '^stop: \|^Search list: \|^===\|^ *$' "$T/nb.$_nbn.o" | tr '\n' '|')] nb$(grep -cF "REFUSED $2 -- is not built yet" "$T/nb.$_nbn.e") o$(grep '^REFUSED' "$T/nb.$_nbn.e" | grep -vcF "REFUSED $2 -- is not built yet") x$_nbx s$(grep -c 'NB SENTINEL' "$T/nb.$_nbn.e")"
}
_nbo=0
while IFS='	' read -r _k _a _b _c _d _e; do
    if [ "$_k" = OP ]; then
        _nbo=$((_nbo+1))
        _nbrun "qr = qa $_a qb; print qr:; print 7:;" "$_a"
        fdRow "notBuiltT $_a between two operands, old road" "$_nbv" "[0 |7 |Q |] nb0 o1 x0 s1" "[0 |7 |Q |] nb1 o0 x0 s1"
        _nbrun "it1 = FILe(\"qr = qa $_a qb; print qr:;\"); print 7:;" "$_a"
        fdRow "notBuiltT $_a between two operands, new road" "$_nbv" "[0 |7 |Q |] nb0 o1 x0 s1" "[7 |Q |] nb1 o0 x0 s1"
    elif [ "$_k" = ROW ]; then
        _nbo=$((_nbo+1))
        _nbrun "$_b" "$_c"
        fdRow "notBuiltT $_a" "$_nbv" "$_d" "$_e"
    fi
done < "$T/nb.list"
_ofeq "notBuiltT lines ran (15 of 15)" "$_nbo" "15"
else echo "  FAIL  notBuiltT MISSING"; fail=1; fi

#  ⚑ arrowRetiredT -- SEQ 597 R0 (Tony, 2026-11-10): <- retires as an operator and refuses by name on both roads, interpreted and compiled.
#  One process per row; value = stdout / retired <its wording> other <other REFUSED lines> x<exit> s<sentinel>; today beside intended.
#  RETIRED BY MAPPING AT THE BUILD (branch arrow-retire), each a row that tested <- itself and has a := twin or a new home here:
#    argBindT "'<-' refusal NAMED"  -> its := twin (the same loop) and AR-6;   percentT "<- through" -> its "PR := through" column;
#    storeT wRebind ("SW <-", 103)  -> its := twin wSetGroup (102);            opPrefixT "rebind <-" (one token, not < then -) -> AR-1.
_arF=$(ip arrowRetiredT)
if [ -f "$_arF" ]; then
sed '/^stop();/,$d' "$_arF" > "$T/ar.pre"
grep '^AR-[0-9]*\^' "$_arF" > "$T/ar.list"
_arn=0
while IFS='^' read -r _id _st _tv _iv; do
    _arn=$((_arn+1))
    { cat "$T/ar.pre"; printf '%s\nprint "Q":;\ncerr "AR SENTINEL":;\nstop();\n' "$_st"; } > "$T/ar.$_id.k"
    perl -e 'alarm 20; exec @ARGV' "$B" "$T/ar.$_id.k" > "$T/ar.$_id.o" 2> "$T/ar.$_id.e"; _arx=$?
    fdRow "arrowRetiredT $_id" "$(grep -v '^stop: \|^Search list: \|^===\|^ *$' "$T/ar.$_id.o" | tr '\n' '|') / retired $(grep -c '^REFUSED <- -- retired as an operator -- write :=' "$T/ar.$_id.e") other $(grep '^REFUSED' "$T/ar.$_id.e" | grep -vc 'retired as an operator') x$_arx s$(grep -c 'AR SENTINEL' "$T/ar.$_id.e")" "$_tv" "$_iv"
done < "$T/ar.list"
_ofeq "arrowRetiredT rows ran (8 of 8)" "$_arn" "8"
else echo "  FAIL  arrowRetiredT MISSING"; fail=1; fi

#  ============================================================================
#  ⚑ ruleXpresT -- F-146's certificate (SEQ 567 R2, registered on trunk before the cure): XPRESs, TOPSTATEMENt and INVOKEr through
#  the rule door. Per row one process interpreted and one with jitterRule(<rule>);. Value, exit and sentinel compiled = interpreted
#  (fdRow: XP-1 and XP-2 lose the statement today), and the guard's line count pinned at today's value, intended 0.
_rxF=$(ip ruleXpresT)
if [ -f "$_rxF" ]; then
sed '/^stop();/,$d' "$_rxF" > "$T/rx.pre"
grep '^[A-Z][A-Z]-[0-9]*|' "$_rxF" > "$T/rx.list"
_rxv () { echo "$(grep -v '^stop: \|^Search list: \|^ *$' "$1" | tr '\n' '|') x$(cat "$2") s$(grep -c '^RX SENTINEL' "$3")"; }
while IFS='|' read -r _id _rule _ent _st _g; do
    for _v in i c; do
        { cat "$T/rx.pre"; [ $_v = c ] && printf 'jitterRule(%s);\n' "$_rule"
          if [ "$_ent" = FILe ]; then printf 'it1 = FILe("%s");\n' "$_st"; else printf 'qr = 0;\nit1 = STARt("%s"); testOP(it1);\n' "$_st"; fi
          printf 'print "QR" qr:;\ncerr "RX SENTINEL":;\nstop();\n'; } > "$T/rx.$_id.$_v.k"
        perl -e 'alarm 20; exec @ARGV' "$B" "$T/rx.$_id.$_v.k" > "$T/rx.$_id.$_v.o" 2> "$T/rx.$_id.$_v.e"; echo $? > "$T/rx.$_id.$_v.x"
    done
    _ofeq "ruleXpresT $_id $_rule interpreted: value, exit, sentinel" "$(_rxv "$T/rx.$_id.i.o" "$T/rx.$_id.i.x" "$T/rx.$_id.i.e")" "$(_rxv "$T/rx.$_id.i.o" "$T/rx.$_id.i.x" "$T/rx.$_id.i.e" | grep -v ' x[1-9]\| s0')"
    fdRow "ruleXpresT $_id $_rule compiled = interpreted: value, exit, sentinel" "$(_rxv "$T/rx.$_id.c.o" "$T/rx.$_id.c.x" "$T/rx.$_id.c.e")" "$([ "$_g" = 1 ] && echo "QR 0 | x0 s1" || _rxv "$T/rx.$_id.i.o" "$T/rx.$_id.i.x" "$T/rx.$_id.i.e")" "$(_rxv "$T/rx.$_id.i.o" "$T/rx.$_id.i.x" "$T/rx.$_id.i.e")"
    fdRow "ruleXpresT $_id $_rule compiled: the guard's lines" "$(grep -c 'a compiled rule handed back a count' "$T/rx.$_id.c.e")" "$_g" "0"
    _ofeq "ruleXpresT $_id $_rule went through the door" "$(grep -c "^=== jitter rule: $_rule built 1 fired [1-9]" "$T/rx.$_id.c.e")" "1"
done < "$T/rx.list"
_ofeq "ruleXpresT rows ran (5 of 5)" "$(ls "$T"/rx.*.c.x 2>/dev/null | wc -l | tr -d ' ')" "5"
else echo "  FAIL  ruleXpresT MISSING"; fail=1; fi

#  ⚑ ruleForT -- SEQ 557 (Tony, 2026-11-07): FOr compiled through the rule door. Per row one process interpreted and one with jitterRule(FOr);,
#  by value, by exit and sentinel, with the walk line (native 2 handed 16) and the fired count asserted by value. Stderr is compared too, the
#  witnesses and the guard's own line aside, and the guard's line is pinned per row.
#  SEQ 594 REGISTERED: FOr becomes the parent of FORBACk and FORWARd, and a parent has no body for the door to compile (jitterRule(FOr)
#  reads "built 0 fired 0", measured in the dry run). _rfArm is the compiled arm's opt-in line: pinned here at jitterRule(FOr);, and the
#  cure sets it to the two rules. The door rows read the fired counts SUMMED over the two; the walk line is OPERATOr's, once per rule.
#  SEQ 595 R0 REGISTERED: jitterRule on a parent with no body opts in each child rule, so the arm goes back to jitterRule(FOr); and its
#  built and fired counts equal the two-rule spelling's. On trunk today a parent builds nothing: the door and walk rows are born red at 0.
_rfArm="jitterRule(FOr);"
#  CORRECTED AT THE CURE (two slips in the rows commit, 941b3905): the sum used \| inside sed, which macOS sed does not take (it read 0);
#  and the walk line was registered at 2 per row, but a rule's walk line prints when that rule first FIRES, so a row reads one line per
#  rule it fired -- 2 on RF-8 (backwards then forwards), 1 on every other row.
_rfsum () { grep '^=== jitter rule: FOR[BW]A[CR][kd] built 1 fired [0-9]* ===' "$1" | awk '{n+=$8} END {print n+0}'; }
_rfF=$(ip ruleForT)
_rfe () { grep -v '^=== jitter rule\|^RF SENTINEL\|a compiled rule handed back a count\|^ *$' "$1" | tr '\n' '|'; }
_rfrun () {  # name  arm-line  statements
    { cat "$T/rf.pre"; [ -n "$2" ] && printf '%s\n' "$2"; printf '%s\nprint "NEXT":;\ncerr "RF SENTINEL":;\nstop();\n' "$3"; } > "$T/rf.$1.k"
    perl -e 'alarm 30; exec @ARGV' "$B" "$T/rf.$1.k" > "$T/rf.$1.o" 2> "$T/rf.$1.e"; echo $? > "$T/rf.$1.x"
}
if [ -f "$_rfF" ]; then
sed '/^stop();/,$d' "$_rfF" > "$T/rf.pre"
grep '^RF-[0-9A-Z]*|' "$_rfF" > "$T/rf.list"
_rfn=0
while IFS='|' read -r _id _f _g _ref _st _pin; do
    _rfn=$((_rfn+1)); _pin="${_pin%|}"; [ -n "$_pin" ] && _pin="$_pin|"
    _rfrun "$_id.i" "" "$_st"
    _rfrun "$_id.c" "$_rfArm" "$_st"
    _ofeq "ruleForT $_id interpreted exit, sentinel" "$(cat "$T/rf.$_id.i.x") $(grep -c '^RF SENTINEL' "$T/rf.$_id.i.e")" "0 1"
    _ofeq "ruleForT $_id compiled exit, sentinel" "$(cat "$T/rf.$_id.c.x") $(grep -c '^RF SENTINEL' "$T/rf.$_id.c.e")" "0 1"
    _ofeq "ruleForT $_id interpreted value" "$(_rdv "$T/rf.$_id.i.o")" "${_pin}NEXT |"
    _ofeq "ruleForT $_id compiled = interpreted, stdout" "$(_rdv "$T/rf.$_id.c.o")" "$(_rdv "$T/rf.$_id.i.o")"
    _ofeq "ruleForT $_id compiled = interpreted, stderr" "$(_rfe "$T/rf.$_id.c.e")" "$(_rfe "$T/rf.$_id.i.e")"
    fdRow "ruleForT $_id through the door, jitterRule(FOr): FORBACk and FORWARd fired, summed" "$(_rfsum "$T/rf.$_id.c.e")" "0" "$_f"
    _rfk=1; [ "$_id" = RF-8 ] && _rfk=2
    fdRow "ruleForT $_id walk line native 3 handed 8, one line per rule fired" "$(grep -c '^=== jitter rule walk: FOR\(BACk\|WARd\) native 3 handed 8 ===' "$T/rf.$_id.c.e")" "0" "$_rfk"
    #  F-146 REGISTERED (SEQ 567 R2): the guard goes, so every row's intended is 0; RF-O reads 1 today
    fdRow "ruleForT $_id guard lines" "$(grep -c '^REFUSED FOr -- a compiled rule handed back a count' "$T/rf.$_id.c.e")" "$_g" "0"
    #  SEQ 594 REGISTERED: RF-S and RF-O move to FORWARd's slot names; RF-R keeps today's wording (LOOPRESTRICt's own action) and the
    #  default action adds its line for the slot that handed up nothing
    case "$_id" in
        RF-S|RF-O) _rn="REFUSED FORWARd -- its STATEMENt handed up nothing"; [ "$_id" = RF-O ] && _rn="REFUSED FORWARd -- its EXPRESSIOn handed up nothing"
            #  SEQ 596 R1 REGISTERED: the default action's slot line goes; one REFUSED line per arm
            fdRow "ruleForT $_id the default's slot line, both arms" "$(grep -c "^$_rn" "$T/rf.$_id.i.e") $(grep -c "^$_rn" "$T/rf.$_id.c.e")" "1 1" "0 0"; fdRow "ruleForT $_id REFUSED lines in all, both arms" "$(grep -c '^REFUSED' "$T/rf.$_id.i.e") $(grep -c '^REFUSED' "$T/rf.$_id.c.e")" "2 2" "1 1";;
        RF-R) _ofeq "ruleForT $_id the arm refuses by name, both arms" "$(grep -c "^$_ref" "$T/rf.$_id.i.e") $(grep -c "^$_ref" "$T/rf.$_id.c.e")" "1 1"
            fdRow "ruleForT $_id the default's line for the refused LOOPRESTRICt slot, both arms" "$(grep -c '^REFUSED FORWARd -- its LOOPRESTRICt handed up nothing' "$T/rf.$_id.i.e") $(grep -c '^REFUSED FORWARd -- its LOOPRESTRICt handed up nothing' "$T/rf.$_id.c.e")" "1 1" "0 0"; fdRow "ruleForT $_id REFUSED lines in all, both arms" "$(grep -c '^REFUSED' "$T/rf.$_id.i.e") $(grep -c '^REFUSED' "$T/rf.$_id.c.e")" "2 2" "1 1";;
    esac
done < "$T/rf.list"
_ofeq "ruleForT rows ran (12 of 12)" "$_rfn" "12"
#  SEQ 595 R0: the parent itself is not opted (no line for FOr at exit); and a rule with neither a body nor child rules refuses by name
#  (today it is opted silently and reports built 0 fired 0)
fdRow "ruleForT jitterRule(FOr): exit lines naming FOr itself | FORBACk | FORWARd (RF-1)" "$(grep -c '^=== jitter rule: FOr built' "$T/rf.RF-1.c.e") | $(grep -c '^=== jitter rule: FORBACk built' "$T/rf.RF-1.c.e") | $(grep -c '^=== jitter rule: FORWARd built' "$T/rf.RF-1.c.e")" "1 | 0 | 0" "0 | 1 | 1"
_rfrun nb "jitterRule(BASICELSe);" 'print 5:;'
fdRow "ruleForT jitterRule on a rule with neither a body nor child rules: refused by name | its exit line | the next statement" "$(grep -c '^REFUSED BASICELSe -- jitterRule: a rule with neither a body nor child rules' "$T/rf.nb.e") | $(grep -c '^=== jitter rule: BASICELSe built' "$T/rf.nb.e") | $(_rdv "$T/rf.nb.o")" "0 | 1 | 5 |NEXT |" "1 | 0 | 5 |NEXT |"
#  SEQ 559: what the fire ADOPTS when the source arm refuses: nothing, on both arms. A value row cannot see it: a native +% that did not end the rule adopted its label with the same stdout
_rfs='it1 = "untouched"; it1 = FOr("for lp in qa qb + 1; print 1:;"); dumpContents(it1);'
_rfrun adI "" "$_rfs"; _rfrun adC "jitterRule(FOr);" "$_rfs"
_ofeq "ruleForT RF-O adopts nothing: terms in the label, interpreted | compiled" "$(grep -c 'LOOPEr' "$T/rf.adI.o") | $(grep -c 'LOOPEr' "$T/rf.adC.o")" "0 | 0"
_rfs='it1 = "untouched"; it1 = FOr("for lp in fsrc; print *lp:;"); dumpContents(it1);'
_rfrun cfI "" "$_rfs"; _rfrun cfC "jitterRule(FOr);" "$_rfs"
_ofeq "ruleForT the anti-vacuity sibling: a clean fire does adopt its built instruct, interpreted | compiled" "$(grep -c 'length 3 *instruct\|instruct' "$T/rf.cfI.o" | sed 's/^[1-9][0-9]*$/some/') | $(grep -c 'instruct' "$T/rf.cfC.o" | sed 's/^[1-9][0-9]*$/some/')" "some | some"
fi

#  ⚑ ruleIfT -- SEQ 569 (Tony, 2026-11-09): If compiled through the rule door, ruleForT's shape. Per row one process interpreted and one
#  on the compiled arm, by value, by exit and sentinel, stdout and stderr compared (witnesses aside, and NO filter for F-146's deleted guard
#  line, so its absence is measured), with the walk line (native 5 handed 10, registered in the fixture before any run) and the fired count.
#  _riArm is the compiled arm's opt-in line. Pinned on trunk with it EMPTY (the door shut): the door and walk rows are born red, intended
#  as written; branch rule-if sets it to jitterRule(If); (R4). SET (rule-if).
_riArm="jitterRule(If);"
_riF=$(ip ruleIfT)
_rie () { grep -v '^=== jitter rule\|^RI SENTINEL\|^ *$' "$1" | tr '\n' '|'; }
_rirun () {  # name  arm-line  statements
    { cat "$T/ri.pre"; [ -n "$2" ] && printf '%s\n' "$2"; printf '%s\nprint "NEXT":;\ncerr "RI SENTINEL":;\nstop();\n' "$3"; } > "$T/ri.$1.k"
    perl -e 'alarm 30; exec @ARGV' "$B" "$T/ri.$1.k" > "$T/ri.$1.o" 2> "$T/ri.$1.e"; echo $? > "$T/ri.$1.x"
}
if [ -f "$_riF" ]; then
sed '/^stop();/,$d' "$_riF" > "$T/ri.pre"
grep '^RI-[0-9A-Z]*|' "$_riF" > "$T/ri.list"
_rin=0
while IFS='|' read -r _id _f _ref _st _pin; do
    _rin=$((_rin+1)); _pin="${_pin%|}"; [ -n "$_pin" ] && _pin="$_pin|"
    _rirun "$_id.i" "" "$_st"
    _rirun "$_id.c" "$_riArm" "$_st"
    _ofeq "ruleIfT $_id interpreted exit, sentinel" "$(cat "$T/ri.$_id.i.x") $(grep -c '^RI SENTINEL' "$T/ri.$_id.i.e")" "0 1"
    _ofeq "ruleIfT $_id compiled exit, sentinel" "$(cat "$T/ri.$_id.c.x") $(grep -c '^RI SENTINEL' "$T/ri.$_id.c.e")" "0 1"
    _ofeq "ruleIfT $_id interpreted value" "$(_rdv "$T/ri.$_id.i.o")" "${_pin}NEXT |"
    _ofeq "ruleIfT $_id compiled = interpreted, stdout" "$(_rdv "$T/ri.$_id.c.o")" "$(_rdv "$T/ri.$_id.i.o")"
    _ofeq "ruleIfT $_id compiled = interpreted, stderr" "$(_rie "$T/ri.$_id.c.e")" "$(_rie "$T/ri.$_id.i.e")"
    fdRow "ruleIfT $_id through the door: built 1 fired $_f" "$(grep -c "^=== jitter rule: If built 1 fired $_f ===" "$T/ri.$_id.c.e")" "0" "1"
    #  SEQ 592 REGISTERED: If takes the default action, so the door compiles OPERATOr's body for it -- the walk line moves to native 3 handed 8
    #  (WHILe's measured figure, SEQ 580), and the three refusals move to the slot names (the fixture's third field stays today's wording)
    fdRow "ruleIfT $_id walk line: native 5 handed 10 | native 3 handed 8" "$(grep -c '^=== jitter rule walk: If native 5 handed 10 ===' "$T/ri.$_id.c.e") | $(grep -c '^=== jitter rule walk: If native 3 handed 8 ===' "$T/ri.$_id.c.e")" "1 | 0" "0 | 1"
    if [ -n "$_ref" ]; then
        case "$_id" in RI-C) _rn="REFUSED If -- its EXPRESSIOn handed up nothing";; RI-S) _rn="REFUSED If -- its STATEMENt handed up nothing";; RI-E) _rn="REFUSED If -- its ELSe handed up nothing";; *) _rn="NO-INTENDED-WORDING";; esac
        #  SEQ 596 R1 REGISTERED: one refusal per statement -- the default action's slot line goes (1 1 -> 0 0) and each arm prints one REFUSED line
        fdRow "ruleIfT $_id the default's slot line, both arms" "$(grep -c "^$_rn" "$T/ri.$_id.i.e") $(grep -c "^$_rn" "$T/ri.$_id.c.e")" "1 1" "0 0"
        fdRow "ruleIfT $_id REFUSED lines in all, both arms" "$(grep -c '^REFUSED' "$T/ri.$_id.i.e") $(grep -c '^REFUSED' "$T/ri.$_id.c.e")" "2 2" "1 1"
    fi
done < "$T/ri.list"
_ofeq "ruleIfT rows ran (15 of 15)" "$_rin" "15"
#  what the fire ADOPTS when the condition refuses: nothing, on both arms; and its anti-vacuity sibling, a clean fire adopts its ifThen instruct
_ris='it1 = "untouched"; it1 = If("if qa qb + 1; print 1:;"); dumpContents(it1);'
_rirun adI "" "$_ris"; _rirun adC "$_riArm" "$_ris"
_ofeq "ruleIfT RI-C adopts nothing: ifThen in the label, interpreted | compiled" "$(grep -c 'ifThen' "$T/ri.adI.o") | $(grep -c 'ifThen' "$T/ri.adC.o")" "0 | 0"
_ris='it1 = "untouched"; it1 = If("if qa == 2; print 1:;"); dumpContents(it1);'
_rirun cfI "" "$_ris"; _rirun cfC "$_riArm" "$_ris"
_ofeq "ruleIfT the anti-vacuity sibling: a clean fire adopts its ifThen instruct, interpreted | compiled" "$(grep -c 'ifThen' "$T/ri.cfI.o") | $(grep -c 'ifThen' "$T/ri.cfC.o")" "1 | 1"
else echo "  FAIL  ruleIfT MISSING"; fail=1; fi

#  ⚑ chainCmpT -- SEQ 570 (Tony, 2026-11-09): a chained comparison refuses by name on the NEW road (kantGrammar's EXPRESSIOn), as the
#  old road does (SEQ 318 R1; its rows are exprPinT E2's, unmoved). Interpreted only (F-151). One process per row: exit and sentinel (the
#  next statement runs), the value (fdRow, today beside intended), and the chain-refusal line counted by name. Controls want no REFUSED line.
_ccF=$(ip chainCmpT)
_ccrun () {  # name  statements
    { cat "$T/cc.pre"; printf '%s\nprint "NEXT":;\ncerr "CC SENTINEL":;\nstop();\n' "$2"; } > "$T/cc.$1.k"
    perl -e 'alarm 30; exec @ARGV' "$B" "$T/cc.$1.k" > "$T/cc.$1.o" 2> "$T/cc.$1.e"; echo $? > "$T/cc.$1.x"
}
if [ -f "$_ccF" ]; then
sed '/^stop();/,$d' "$_ccF" > "$T/cc.pre"
grep '^CC-[0-9A-Z]*\^' "$_ccF" > "$T/cc.list"
_ccn=0
while IFS='^' read -r _id _ref _st _today _int; do
    _ccn=$((_ccn+1))
    _ccrun "$_id" "$_st"
    _ofeq "chainCmpT $_id exit, sentinel (the next statement runs)" "$(cat "$T/cc.$_id.x") $(grep -c '^CC SENTINEL' "$T/cc.$_id.e")" "0 1"
    fdRow "chainCmpT $_id value" "$(_rdv "$T/cc.$_id.o")" "${_today}NEXT |" "${_int}NEXT |"
    if [ -n "$_ref" ]; then
        fdRow "chainCmpT $_id refused by name as a chained comparison, naming $_ref" "$(grep -c "^REFUSED $_ref -- a chained comparison (a < b < c) -- refused by name (SEQ 318 R1)" "$T/cc.$_id.e")" "0" "1"
    else
        _ofeq "chainCmpT $_id control: no REFUSED line" "$(grep -c '^REFUSED' "$T/cc.$_id.e")" "0"
    fi
done < "$T/cc.list"
_ofeq "chainCmpT rows ran (13 of 13)" "$_ccn" "13"
else echo "  FAIL  chainCmpT MISSING"; fail=1; fi

#  ⚑ postfixT -- SEQ 635 (Tony, 2026-11-12): x++ and x-- written after the operand, the prefix form's value, on both roads (the
#  postfixToo mark in incant/setup; interpretXPaccum's arm and kantGrammar EXPRESSIOn's). One process, three columns a row.
_pxF=$(ip postfixT)
if [ -f "$_pxF" ]; then
perl -e 'alarm 30; exec @ARGV' "$B" "$_pxF" > "$T/px.o" 2> "$T/px.e"; echo $? > "$T/px.x"
_ofeq "postfixT exit, sentinel, stderr lines (PX-K1's one refusal)" "$(cat "$T/px.x") $(grep -c '^PX SENTINEL' "$T/px.o") $(grep -c . "$T/px.e")" "0 1 1"
_ofeq "postfixT road proof: the act column is built on the new road" "$(grep '^PX RP' "$T/px.o" | sed 's/ *$//')" "PX RP [ 7 ]"
_ofeq "postfixT PX-K1 an operand after ++ keeps the old reading: binary, refused by name" "$(grep -c '^REFUSED xl1 -- Operator ++ ' "$T/px.e")" "1"
_pxv () { grep "^$1 $2 " "$T/px.o" | head -1 | sed "s/^$1 $2 //; s/ *\$//"; }
grep '^PX-[0-9]*\^' "$_pxF" > "$T/px.list"
_pxn=0
while IFS='^' read -r _id _ex _want; do
    _pxn=$((_pxn+1))
    _ofeq "postfixT $_id old road: $_ex" "$(_pxv "$_id" old)" "$_want"
    _ofeq "postfixT $_id new road, top level: $_ex" "$(_pxv "$_id" top)" "$_want"
    _ofeq "postfixT $_id new road, action body: $_ex" "$(_pxv "$_id" act)" "$_want"
done < "$T/px.list"
_ofeq "postfixT rows ran (9 of 9)" "$_pxn" "9"
else echo "  FAIL  postfixT MISSING"; fail=1; fi

#  ⚑ prefixNestT -- SEQ 571 (Tony, 2026-11-09): stacked prefixes nest inside-out on the NEW road (kantGrammar EXPRESSIOn), as on the
#  old road. One process; per row the old road (the reference, pinned unmoved), the new road at top level and in an action built through
#  kantGrammar (fdRow, today beside intended = the old road's value). Interpreted only (F-151).
_pnF=$(ip prefixNestT)
if [ -f "$_pnF" ]; then
perl -e 'alarm 30; exec @ARGV' "$B" "$_pnF" > "$T/pn.o" 2> "$T/pn.e"; echo $? > "$T/pn.x"
_ofeq "prefixNestT exit, sentinel, stderr empty" "$(cat "$T/pn.x") $(grep -c '^PN SENTINEL' "$T/pn.o") $(wc -c < "$T/pn.e" | tr -d ' ')" "0 1 0"
_ofeq "prefixNestT road proof: the act column is built on the new road" "$(grep '^PN RP' "$T/pn.o" | sed 's/ *$//')" "PN RP [ 7 ]"
_pnv () { grep "^$1 $2 " "$T/pn.o" | head -1 | sed "s/^$1 $2 //; s/ *\$//"; }
grep '^PN-[0-9A-Z]*\^' "$_pnF" > "$T/pn.list"
_pnn=0
while IFS='^' read -r _id _ex _old _today; do
    _pnn=$((_pnn+1))
    _ofeq "prefixNestT $_id old road: $_ex" "$(_pnv "$_id" old)" "$_old"
    fdRow "prefixNestT $_id new road, top level: $_ex" "$(_pnv "$_id" top)" "$_today" "$_old"
    fdRow "prefixNestT $_id new road, action body: $_ex" "$(_pnv "$_id" act)" "$_today" "$_old"
done < "$T/pn.list"
_ofeq "prefixNestT rows ran (16 of 16)" "$_pnn" "16"
else echo "  FAIL  prefixNestT MISSING"; fail=1; fi

#  ⚑ ruleExprT -- F-151, SEQ 575 (Tony, 2026-11-09): EXPRESSIOn compiled through the rule door; the closing `target = <slot>`
#  lines lose the holder's group compiled. Per row one process interpreted and one with jitterRule(EXPRESSIOn);: exit and sentinel,
#  the interpreted value pinned, the compiled value (fdRow: today "QR pre"), the compiled-only refusal lines (fdRow), stderr compared
#  with witnesses and that refusal aside, the door and the walk line (native 8 handed 2: the native count stays above 0).
#  RE-PINNED 2026-12-05 (SEQ 844), native 7 -> 8: the count is of EXPRESSIOn's own body, which gained the takesTwo refusal (one more native statement); every value and stderr row here is unmoved.
_reF=$(ip ruleExprT)
_rer () { grep -v '^stop: \|^Search list: \|^ *$' "$1" | tr '\n' '|'; }
_ree () { grep -v '^=== jitter rule\|^RE SENTINEL\|^REFUSED instruct -- Operator +% -- an operand that is nothing\|^ *$' "$1" | tr '\n' '|'; }
if [ -f "$_reF" ]; then
sed '/^stop();/,$d' "$_reF" > "$T/re.pre"
grep '^RE-[0-9]*\^' "$_reF" > "$T/re.list"
_ren=0
while IFS='^' read -r _id _f _st _iv _rf; do
    _ren=$((_ren+1))
    for _v in i c; do
        { cat "$T/re.pre"; [ $_v = c ] && printf 'jitterRule(EXPRESSIOn);\n'
          printf 'qr = "pre";\nit1 = STARt("%s"); testOP(it1);\nprint "QR" qr:;\nprint "NEXT":;\ncerr "RE SENTINEL":;\nstop();\n' "$_st"; } > "$T/re.$_id.$_v.k"
        perl -e 'alarm 20; exec @ARGV' "$B" "$T/re.$_id.$_v.k" > "$T/re.$_id.$_v.o" 2> "$T/re.$_id.$_v.e"; echo $? > "$T/re.$_id.$_v.x"
    done
    _ofeq "ruleExprT $_id interpreted exit, sentinel" "$(cat "$T/re.$_id.i.x") $(grep -c '^RE SENTINEL' "$T/re.$_id.i.e")" "0 1"
    _ofeq "ruleExprT $_id compiled exit, sentinel" "$(cat "$T/re.$_id.c.x") $(grep -c '^RE SENTINEL' "$T/re.$_id.c.e")" "0 1"
    _ofeq "ruleExprT $_id interpreted value: $_st" "$(_rer "$T/re.$_id.i.o")" "${_iv}NEXT |"
    fdRow "ruleExprT $_id compiled value = interpreted: $_st" "$(_rer "$T/re.$_id.c.o")" "QR pre |NEXT |" "${_iv}NEXT |"
    fdRow "ruleExprT $_id compiled-only refusal lines (+% on nothing)" "$(grep -c '^REFUSED instruct -- Operator +% -- an operand that is nothing' "$T/re.$_id.c.e")" "$_rf" "0"
    _ofeq "ruleExprT $_id compiled = interpreted, stderr" "$(_ree "$T/re.$_id.c.e")" "$(_ree "$T/re.$_id.i.e")"
    _ofeq "ruleExprT $_id through the door: built 1 fired $_f" "$(grep -c "^=== jitter rule: EXPRESSIOn built 1 fired $_f ===" "$T/re.$_id.c.e")" "1"
    _ofeq "ruleExprT $_id walk line: native 8 handed 2" "$(grep -c '^=== jitter rule walk: EXPRESSIOn native 8 handed 2 ===' "$T/re.$_id.c.e")" "1"
done < "$T/re.list"
_ofeq "ruleExprT rows ran (8 of 8)" "$_ren" "8"
else echo "  FAIL  ruleExprT MISSING"; fail=1; fi

#  ⚑ jitAssignHolderT -- F-151, SEQ 575: the trap in an ordinary action under jitter;: a holder written by := in an if-arm, then
#  t = h. Interpreted 7; compiled today the holder's pointer bits as a count, pinned by class ("addr" = 65536 or more; H3).
_jaF=$(ip jitAssignHolderT)
_jav () { grep -v '^stop: \|^Search list: \|^ *$' "$1" | perl -pe 's/\b(\d+)\b/$1 >= 65536 ? "addr" : $1/ge' | tr '\n' '|'; }
if [ -f "$_jaF" ]; then
sed '/^stop();/,$d' "$_jaF" > "$T/ja.pre"
for _v in i c; do
    { cat "$T/ja.pre"; [ $_v = c ] && printf 'jitter;\n'; printf 'oaT = "pre";\noa();\noa();\nprint "OA after" oaT:;\ncerr "OA SENTINEL":;\nstop();\n'; } > "$T/ja.$_v.k"
    perl -e 'alarm 20; exec @ARGV' "$B" "$T/ja.$_v.k" > "$T/ja.$_v.o" 2> "$T/ja.$_v.e"; echo $? > "$T/ja.$_v.x"
done
_ofeq "jitAssignHolderT exit, sentinel, interpreted | compiled" "$(cat "$T/ja.i.x") $(grep -c '^OA SENTINEL' "$T/ja.i.e") | $(cat "$T/ja.c.x") $(grep -c '^OA SENTINEL' "$T/ja.c.e")" "0 1 | 0 1"
_ofeq "jitAssignHolderT interpreted: t = h carries the holder's group" "$(_jav "$T/ja.i.o")" "OA 7 |OA 7 |OA after 7 |"
_ofeq "jitAssignHolderT the action was compiled (built 1 called 2)" "$(grep -c '^=== jitter: oa built 1 called 2 ===' "$T/ja.c.e")" "1"
fdRow "jitAssignHolderT compiled = interpreted: t = h" "$(_jav "$T/ja.c.o")" "OA addr |OA addr |OA after addr |" "OA 7 |OA 7 |OA after 7 |"
else echo "  FAIL  jitAssignHolderT MISSING"; fail=1; fi

#  ⚑ clearHolderT -- SEQ 577 (Tony, 2026-11-09): the old road's holder read-through (getLabelGroup, GroupItem.twk:929-930), PINNED AS
#  TRIPWIRES at today's value (R1), the rule's answer named in each label. The cure is parked; a row that moves is a finding.
_chF=$(ip clearHolderT)
if [ -f "$_chF" ]; then
perl -e 'alarm 30; exec @ARGV' "$B" "$_chF" > "$T/ch.o" 2> "$T/ch.e"; echo $? > "$T/ch.x"
_chv () { grep -a "^CH $1 " "$T/ch.o" | head -1 | sed "s/^CH $1 //; s/ *\$//"; }
_ofeq "clearHolderT exit, sentinel" "$(cat "$T/ch.x") $(grep -c '^CH SENTINEL' "$T/ch.o")" "0 1"
_ofeq "clearHolderT OT-H top clear(h): TODAY target emptied, holder kept (rule: holder emptied)" "$(_chv OT-H)" "tH1 1"
_ofeq "clearHolderT X1 bound in an action, cleared at top: TODAY target emptied (rule: holder emptied)" "$(_chv X1)" "tH2 1"
_ofeq "clearHolderT X2 bound at top, cleared in an action built after: TODAY target emptied (rule: holder emptied)" "$(_chv X2)" "tH3 1"
_ofeq "clearHolderT Z2 action first built after the bind: TODAY target emptied (rule: holder emptied)" "$(_chv Z2)" "tH4 1"
_ofeq "clearHolderT OT-AH clear(argument), holder passed at top: TODAY target emptied (rule: holder emptied)" "$(_chv OT-AH)" "tH5 1"
_ofeq "clearHolderT NA-AH the same into a new-road action, old-road call: TODAY target emptied (rule: holder emptied)" "$(_chv NA-AH)" "tH6 1"
_ofeq "clearHolderT TA addrOf(target) and addrOf(holder) at top: TODAY the same body (rule: different bodies)" "$(grep -a '^ADDROF tH7 ' "$T/ch.o" "$T/ch.e" 2>/dev/null | sed 's/.*body=\(#[0-9]*\).*/\1/' | tr '\n' ' ' | sed 's/ *$//')" "#2 #2"
_ofeq "clearHolderT TS a user action's argument, holder passed at top: TODAY tagged as the target (rule: the holder)" "$(_chv TS)" "argument tag tH8"
_ofeq "clearHolderT JC-H compiled action (jitter;) built after the bind: TODAY target emptied (rule: holder emptied)" "$(_chv JC-H)" "tH9 1"
_ofeq "clearHolderT K1 control, top clear(*h): target emptied, holder kept (= rule)" "$(_chv K1)" "tHB 1"
_ofeq "clearHolderT K2 control, := and clear in the same action: holder emptied, target kept (= rule)" "$(_chv K2)" "tA 0"
else echo "  FAIL  clearHolderT MISSING"; fail=1; fi

#  ⚑ kwExprT -- SEQ 579 (Tony, 2026-11-09): a keyword inside an expression refuses by name on the NEW road (today the statement and
#  everything after it are dropped silently). One process per row: exit and sentinel; stdout and a stderr summary (keywords refused
#  by name, ABANDONED, PARSEFAIL), each fdRow today beside intended. KC- and KO- rows want today = intended (controls).
_kxF=$(ip kwExprT)
_kxs () { { grep -a '^REFUSED [A-Za-z]* -- a keyword inside an expression' "$1" | sed 's/^REFUSED \([A-Za-z]*\) .*/\1/'; grep -a -q '^ABANDONED' "$1" && echo ABANDONED; grep -a '^ERROR processCode:.*parse failed' "$1" | sed 's/.*/PARSEFAIL/'; } | tr '\n' ' ' | sed 's/ *$//'; }
_kxo () { grep -v '^stop: \|^Search list: \|^NEXT\|^ *$' "$1" | tr '\n' '|'; }
if [ -f "$_kxF" ]; then
sed '/^stop();/,$d' "$_kxF" > "$T/kx.pre"
grep '^K[ECO]-[0-9]*\^' "$_kxF" > "$T/kx.list"
_kxn=0
while IFS='^' read -r _id _st _to _te _io _ie; do
    _kxn=$((_kxn+1))
    { cat "$T/kx.pre"; printf '%s\nprint "NEXT":;\ncerr "KX SENTINEL":;\nstop();\n' "$_st"; } > "$T/kx.$_id.k"
    perl -e 'alarm 20; exec @ARGV' "$B" "$T/kx.$_id.k" > "$T/kx.$_id.o" 2> "$T/kx.$_id.e"; echo $? > "$T/kx.$_id.x"
    cat "$T/kx.$_id.o" >> "$T/kx.$_id.e"
    if [ "$_id" = "KO-1" ]; then
        _ofeq "kwExprT $_id exit (old road top level abandons the file, exit 0)" "$(cat "$T/kx.$_id.x")" "0"
    else
        _ofeq "kwExprT $_id exit, sentinel" "$(cat "$T/kx.$_id.x") $(grep -c '^KX SENTINEL' "$T/kx.$_id.e")" "0 1"
    fi
    fdRow "kwExprT $_id stdout" "$(_kxo "$T/kx.$_id.o")" "$_to" "$_io"
    fdRow "kwExprT $_id stderr: keywords refused by name / ABANDONED / PARSEFAIL" "$(_kxs "$T/kx.$_id.e")" "$_te" "$_ie"
done < "$T/kx.list"
_ofeq "kwExprT rows ran (10 of 10)" "$_kxn" "10"
else echo "  FAIL  kwExprT MISSING"; fail=1; fi

#  ============================================================================
#  ⚑ iterT -- SEQ 484 (Tony, 2026-10-30): iterate on the new road, PRE-REGISTERED ON TRUNK, born red. Per row the old road and the
#  new road, one process each, read by value; the new road also by exit and sentinel. The NEW-road runs are bounded at 5 s: today
#  `while ++ic` on a cursor that is not an iterator counts forever (++ on a never-assigned field counts on the new road).
_irF=$(ip iterT)
_irv () { grep -v '^stop: \|^Search list: \|^Assign at end\|^ *$' "$1" | cat -t | tr '\n' '|'; }
if [ -f "$_irF" ]; then
sed '/^stop();/,$d' "$_irF" > "$T/ir.pre"
grep '^IR-[0-9A-Z]*|' "$_irF" > "$T/ir.list"
while IFS='|' read -r _id _io _in _ia; do
    if [ -n "$_io" ]; then
        { cat "$T/ir.pre"; printf '%s\ncerr "IR NEXT":;\ncerr "IR SENTINEL":;\nstop();\n' "$_io"; } > "$T/ir.$_id.ok"
        perl -e 'alarm 20; exec @ARGV' "$B" "$T/ir.$_id.ok" > "$T/ir.$_id.o" 2> "$T/ir.$_id.oe"
        _ofeq "iterT $_id old road sentinel" "$(grep -c '^IR SENTINEL' "$T/ir.$_id.oe")" "1"
    fi
    _run="testOP(it1);"; [ "$_id" = IR-0 ] && _run=""
    { cat "$T/ir.pre"; printf '%s\n%s\n%s\ncerr "IR NEXT":;\ncerr "IR SENTINEL":;\nstop();\n' "$_in" "$_run" "$_ia"; } > "$T/ir.$_id.nk"
    perl -e 'alarm 5; exec @ARGV' "$B" "$T/ir.$_id.nk" > "$T/ir.$_id.n" 2> "$T/ir.$_id.ne"; echo $? > "$T/ir.$_id.nx"
done < "$T/ir.list"
_ofeq "iterT rows ran (7 of 7)" "$(ls "$T"/ir.IR-*.ne 2>/dev/null | wc -l | tr -d ' ')" "7"
_ofeq "iterT IR-1 old road (control): ++ walks three in order" "$(_irv "$T/ir.IR-1.o")" "1 |2 |3 |"
_ofeq "iterT IR-2 old road (control): -- walks last first" "$(_irv "$T/ir.IR-2.o")" "3 |2 |1 |"
_ofeq "iterT IR-3 old road (control): an empty source prints nothing (stdout / refusals)" "[$(_irv "$T/ir.IR-3.o")] $(grep -c '^REFUSED' "$T/ir.IR-3.oe")" "[] 2"
_ofeq "iterT IR-4 old road (control): break at the second member" "$(_irv "$T/ir.IR-4.o")" "1 |2 |"
_ofeq "iterT IR-5 old road (control): after the loop *ic prints nothing" "$(_irv "$T/ir.IR-5.o")" "1 |2 |3 |7 |"
_ofeq "iterT IR-0 new road: the iterate built alone, not run, prints nothing and the file runs on (stdout / exit / sentinel)" "[$(_irv "$T/ir.IR-0.n")] $(cat "$T/ir.IR-0.nx") $(grep -c '^IR SENTINEL' "$T/ir.IR-0.ne")" "[] 0 1"
for _id in IR-1 IR-2 IR-3 IR-4 IR-5; do
    fdRow "iterT $_id new road runs to its end (exit / sentinel)" "$(cat "$T/ir.$_id.nx") $(grep -c '^IR SENTINEL' "$T/ir.$_id.ne")" "142 0" "0 1"
done
fdRow "iterT IR-1 new road: ++ walks three in order" "$(_irv "$T/ir.IR-1.n")" "" "1 |2 |3 |"
fdRow "iterT IR-2 new road: -- walks last first" "$(_irv "$T/ir.IR-2.n")" "" "3 |2 |1 |"
_ofeq "iterT IR-3 new road: an empty source prints nothing (paired with its exit row)" "$(_irv "$T/ir.IR-3.n")" ""
fdRow "iterT IR-4 new road: break at the second member" "$(_irv "$T/ir.IR-4.n")" "" "1 |2 |"
#  IR-5 RE-PINNED (SEQ 486 R0): [] -> 7 -- ++ on the not-yet-iterator ic now refuses, so the while ends at once instead of running away; the 7 after it prints
fdRow "iterT IR-5 new road: after the loop *ic prints nothing" "$(_irv "$T/ir.IR-5.n")" "7 |" "1 |2 |3 |7 |"
#  IR-P (SEQ 486 R1): ++ on a never-assigned field refuses by name on both roads, the next statement runs, the field stays unassigned (its tag)
_ofeq "iterT IR-P old road (control): ++ on a never-assigned field refuses (refused / stdout)" "$(grep -c '^REFUSED ic -- Operator ++ -- this field has no value to bump' "$T/ir.IR-P.oe") [$(_irv "$T/ir.IR-P.o")]" "1 [ic |]"
fdRow "iterT IR-P new road: ++ on a never-assigned field refuses, next runs (refused / stdout / next)" "$(grep -c '^REFUSED ic -- Operator ++ -- this field has no value to bump' "$T/ir.IR-P.ne") [$(_irv "$T/ir.IR-P.n")] $(grep -c '^IR NEXT' "$T/ir.IR-P.ne")" "0 [1 |] 1" "1 [ic |] 1"
else echo "  FAIL  iterT MISSING"; fail=1
fi

#  ============================================================================
#  ⚑ bridgeT -- SEQ 489 (Clay, 2026-10-30): a C++-only statement on the new road, PRE-REGISTERED ON TRUNK, born red. Per row
#  the old road and the new road, one process each under an alarm, each read as `stdout | R<REFUSED lines> x<exit>` with a
#  `Search list:` line read as S. The old road is the control BY VALUE, not the intended value: it is already mixed (Search
#  fires at parse, so S in an untaken arm and once for a 3-pass loop; search in a taken or else arm, and a top-level scope,
#  die 139). Two branches try the two timings (bridge-run, bridge-parse); neither is merged (Tony buys).
_brF=$(ip bridgeT)
_brv () { _o=$(grep -v '^stop: \|^Assign at end\|^ *$' "$1" | sed 's/^Search list: .*/S/' | cat -t | tr '\n' '|'); echo "$_o R$(grep -c '^REFUSED' "$2") x$(cat "$3")"; }
if [ -f "$_brF" ]; then
sed '/^stop();/,$d' "$_brF" > "$T/br.pre"
grep '^BR-[0-9]*|' "$_brF" > "$T/br.list"
while IFS='|' read -r _id _io _in; do
    { cat "$T/br.pre"; printf '%s\ncerr "BR NEXT":;\ncerr "BR SENTINEL":;\nstop();\n' "$_io"; } > "$T/br.$_id.ok"
    perl -e 'alarm 20; exec @ARGV' "$B" "$T/br.$_id.ok" > "$T/br.$_id.o" 2> "$T/br.$_id.oe"; echo $? > "$T/br.$_id.ox"
    #  topLevelDriver BR-3 is a top-level question, so it is driven through FILe, the new top level, which runs as it builds -- no testOP (SEQ 495)
    _ent=STARt; _run='testOP(it1);'; [ "$_id" = BR-3 ] && { _ent=FILe; _run=''; }
    { cat "$T/br.pre"; printf 'it1 = %s("%s");\n%s\ncerr "BR NEXT":;\ncerr "BR SENTINEL":;\nstop();\n' "$_ent" "$_in" "$_run"; } > "$T/br.$_id.nk"
    perl -e 'alarm 20; exec @ARGV' "$B" "$T/br.$_id.nk" > "$T/br.$_id.n" 2> "$T/br.$_id.ne"; echo $? > "$T/br.$_id.nx"
    _ofeq "bridgeT $_id new road sentinel" "$(grep -c '^BR SENTINEL' "$T/br.$_id.ne")" "1"
done < "$T/br.list"
_ofeq "bridgeT rows ran (10 of 10)" "$(ls "$T"/br.BR-*.ne 2>/dev/null | wc -l | tr -d ' ')" "10"
_brO () { _ofeq "bridgeT $1 old road (control, by value): $2" "$(_brv "$T/br.$1.o" "$T/br.$1.oe" "$T/br.$1.ox")" "$3"; }
_brO BR-1 "search between two prints" "1 |S|2 | R0 x0"
_brO BR-2 "debug between two prints" "1 |2 | R0 x0"
_brO BR-3 "define between two prints of qa" "2 |9 | R0 x0"
#  BR-4 RE-PINNED 2026-11-13: a top-level scope no longer dies. aCTionScopeXP refuses it by name (no action to bind locals in) and the run goes on; the row below counts the refusal line
_brO BR-4 "a top-level scope is refused by name, the run goes on" "1 |2 | R0 x0"
_ofeq "bridgeT BR-4 old road: the scope refusal on stderr" "$(grep -c '^aCTionScopeXP: ERROR a scope statement' "$T/br.BR-4.oe")" "1"
_brO BR-5 "cerr between two prints (5 on stderr)" "1 |2 | R0 x0"
_brO BR-6 "cout between two prints" "1 |5 |2 | R0 x0"
_brO BR-7 "search in an untaken arm fires at parse" "S| R0 x0"
_brO BR-8 "search in a 3-pass loop fires once, at parse" "S| R0 x0"
_brO BR-9 "search in a taken arm dies" " R0 x139"
_brO BR-10 "search in an else arm dies" " R0 x139"
_ofeq "bridgeT BR-5 old road: cerr's 5 on stderr" "$(grep -c '^5 *$' "$T/br.BR-5.oe")" "1"
_brN () { fdRow "bridgeT $1 new road: $2" "$(_brv "$T/br.$1.n" "$T/br.$1.ne" "$T/br.$1.nx")" "$3" "$4"; }
_brN BR-1 "the search lands between 1 and 2" "1 |2 | R0 x0" "1 |S|2 | R0 x0"
_brN BR-2 "debug runs, nothing refuses (no witness at this seat)" "1 |2 | R0 x0" "1 |2 | R0 x0"
#  BR-3 driven through FILe (SEQ 495): one statement at a time, so the define lands between the prints
_brN BR-3 "define lands between the two prints (through FILe)" "9 |9 | R0 x0" "2 |9 | R0 x0"
_brN BR-4 "a top-level scope: the run ends, nothing refuses (no witness)" "1 |2 | R0 x0" "1 |2 | R0 x0"
#  BR-5 / BR-6 RE-PINNED 2026-10-31 (SEQ 496): CERr and COUt build as PRINt does (makePrint, sinks cerrList / coutList), so they print, as the old road does; the refusal they pinned is gone
_brN BR-5 "cerr between two prints: the prints on stdout (5 on stderr, next row)" "1 |2 | R1 x0" "1 |2 | R0 x0"
_brN BR-6 "cout between two prints" "1 |2 | R1 x0" "1 |5 |2 | R0 x0"
_brN BR-7 "search in an untaken arm fires nothing" " R1 x0" " R0 x0"
_brN BR-8 "search in a 3-pass loop fires 3 times" " R0 x0" "S|S|S| R0 x0"
_brN BR-9 "search in a taken arm fires once" " R1 x0" "S| R0 x0"
_brN BR-10 "search in an else arm fires once" " R1 x0" "S| R0 x0"
#  RE-AIMED 2026-10-31 (SEQ 496): these two asserted the CERr / COUt refusal; with it gone they assert the output, and that no refusal is printed
fdRow "bridgeT BR-5 new road: cerr's 5 on stderr" "$(grep -c '^5 *$' "$T/br.BR-5.ne")" "0" "1"
fdRow "bridgeT BR-6 new road: no CERr / COUt refusal" "$(grep -c '^REFUSED CERr\|^REFUSED COUt' "$T/br.BR-5.ne" "$T/br.BR-6.ne" | awk -F: '{n+=$2} END {print n}')" "1" "0"
else echo "  FAIL  bridgeT MISSING"; fail=1
fi

#  ============================================================================
#  ⚑ elseIfT -- SEQ 491 (Clay, 2026-10-30): ELSEIf (`or`) on the new road, PRE-REGISTERED ON TRUNK, born red. Per row the old
#  road and the new road, one process each under an alarm, each read as `stdout | R<REFUSED lines> x<exit>`. Today every new-road
#  row dies 139 while the If is built (cause not isolated: with no aCTionIF and no action it still dies -- SEQ 491 H7). The old road is the control.
_eiF=$(ip elseIfT)
_eiv () { _o=$(grep -v '^stop: \|^Search list: \|^Assign at end\|^ *$' "$1" | cat -t | tr '\n' '|'); echo "$_o R$(grep -c '^REFUSED' "$2") x$(cat "$3")"; }
if [ -f "$_eiF" ]; then
sed '/^stop();/,$d' "$_eiF" > "$T/ei.pre"
grep '^EI-[0-9]*|' "$_eiF" > "$T/ei.list"
while IFS='|' read -r _id _it; do
    { cat "$T/ei.pre"; printf '%s\ncerr "EI SENTINEL":;\nstop();\n' "$_it"; } > "$T/ei.$_id.ok"
    perl -e 'alarm 20; exec @ARGV' "$B" "$T/ei.$_id.ok" > "$T/ei.$_id.o" 2> "$T/ei.$_id.oe"; echo $? > "$T/ei.$_id.ox"
    { cat "$T/ei.pre"; printf 'it1 = STARt("%s");\ntestOP(it1);\ncerr "EI SENTINEL":;\nstop();\n' "$_it"; } > "$T/ei.$_id.nk"
    perl -e 'alarm 20; exec @ARGV' "$B" "$T/ei.$_id.nk" > "$T/ei.$_id.n" 2> "$T/ei.$_id.ne"; echo $? > "$T/ei.$_id.nx"
done < "$T/ei.list"
_ofeq "elseIfT rows ran (8 of 8)" "$(ls "$T"/ei.EI-*.ne 2>/dev/null | wc -l | tr -d ' ')" "8"
_eiO () { _ofeq "elseIfT $1 old road (control): $2" "$(_eiv "$T/ei.$1.o" "$T/ei.$1.oe" "$T/ei.$1.ox") $(grep -c '^EI SENTINEL' "$T/ei.$1.oe")" "$3 1"; }
_eiN () { fdRow "elseIfT $1 new road: $2 (value / sentinel)" "$(_eiv "$T/ei.$1.n" "$T/ei.$1.ne" "$T/ei.$1.nx") $(grep -c '^EI SENTINEL' "$T/ei.$1.ne")" " R0 x139 0" "$3 1"; }
_eiO EI-1 "if true, or -- the then arm" "1 | R0 x0"
_eiO EI-2 "if false, or true -- the or arm" "2 | R0 x0"
_eiO EI-3 "neither -- nothing" " R0 x0"
_eiO EI-4 "with else, the then arm" "1 | R0 x0"
_eiO EI-5 "with else, the or arm" "2 | R0 x0"
_eiO EI-6 "with else, the else arm" "3 | R0 x0"
_eiO EI-7 "two or arms, the second" "3 | R0 x0"
_eiO EI-8 "an or arm holding a block and a break, in a loop" "1 |9 |3 | R0 x0"
_eiN EI-1 "if true, or -- the then arm" "1 | R0 x0"
_eiN EI-2 "if false, or true -- the or arm" "2 | R0 x0"
_eiN EI-3 "neither -- nothing" " R0 x0"
_eiN EI-4 "with else, the then arm" "1 | R0 x0"
_eiN EI-5 "with else, the or arm" "2 | R0 x0"
_eiN EI-6 "with else, the else arm" "3 | R0 x0"
_eiN EI-7 "two or arms, the second" "3 | R0 x0"
_eiN EI-8 "an or arm holding a block and a break, in a loop" "1 |9 |3 | R0 x0"
else echo "  FAIL  elseIfT MISSING"; fail=1
fi

#  ============================================================================
#  ⚑ ifElseShapeT -- Clay's ergonomics census (Tony's R2, 2026-11-19): the if / else / or shapes typeset wants, in an
#  ACTION BODY, on both grammars. Per row the old road (incant/grammar, processCode) and the new road (ieNew moves the
#  action and the helpers the row names to kantGrammar), one process each under an alarm, each read as
#  `stdout | R<REFUSED lines> x<exit>` with its sentinel. Every action prints its arm and then "after", so a swallowed
#  statement or a dropped else is a missing line. A row's own define (DEF-<id>| lines) goes into that row's input only.
_ieF=$(ip ifElseShapeT)
_iev () { _o=$(grep -v '^stop: \|^Search list: \|^Assign at end\|^ *$' "$1" | cat -t | tr '\n' '|'); echo "$_o R$(grep -c '^REFUSED' "$2") x$(cat "$3")"; }
if [ -f "$_ieF" ]; then
sed '/^stop();/,$d' "$_ieF" > "$T/ie.pre"
grep '^IE-[0-9]*|' "$_ieF" > "$T/ie.list"
while IFS='|' read -r _id _act _help; do
    sed -n "s/^DEF-$_id|//p" "$_ieF" > "$T/ie.$_id.def"
    { cat "$T/ie.pre" "$T/ie.$_id.def"; printf '%s();\ncerr "IE SENTINEL":;\nstop();\n' "$_act"; } > "$T/ie.$_id.ok"
    perl -e 'alarm 20; exec @ARGV' "$B" "$T/ie.$_id.ok" > "$T/ie.$_id.o" 2> "$T/ie.$_id.oe"; echo $? > "$T/ie.$_id.ox"
    { cat "$T/ie.pre" "$T/ie.$_id.def"; printf 'ieNew(%s);\n' "$_act"; for _h in $_help; do printf 'ieNew(%s);\n' "$_h"; done
      printf '%s();\ncerr "IE SENTINEL":;\nstop();\n' "$_act"; } > "$T/ie.$_id.nk"
    perl -e 'alarm 20; exec @ARGV' "$B" "$T/ie.$_id.nk" > "$T/ie.$_id.n" 2> "$T/ie.$_id.ne"; echo $? > "$T/ie.$_id.nx"
done < "$T/ie.list"
_ofeq "ifElseShapeT rows ran (37 of 37)" "$(ls "$T"/ie.IE-*.ne 2>/dev/null | wc -l | tr -d ' ')" "37"
_ieR () { _ofeq "ifElseShapeT $1 old road: $2 (value / sentinel)" "$(_iev "$T/ie.$1.o" "$T/ie.$1.oe" "$T/ie.$1.ox") $(grep -c '^IE SENTINEL' "$T/ie.$1.oe")" "$3 1"
          _ofeq "ifElseShapeT $1 new road: $2 (value / sentinel)" "$(_iev "$T/ie.$1.n" "$T/ie.$1.ne" "$T/ie.$1.nx") $(grep -c '^IE SENTINEL' "$T/ie.$1.ne")" "${4:-$3} 1"; }
_ieR IE-1  "if / else, one statement each, then arm" "then |after | R0 x0"
_ieR IE-2  "if / else, one statement each, else arm" "else |after | R0 x0"
_ieR IE-3  "several statements per arm, then arm" "then1 |then2 |after | R0 x0"
_ieR IE-4  "several statements per arm, else arm" "else1 |else2 |after | R0 x0"
_ieR IE-5  "if / or / else, the or arm" "or |after | R0 x0"
_ieR IE-6  "if / or / else, the else arm" "else |after | R0 x0"
_ieR IE-7  "if / or / or / else, the second or" "or2 |after | R0 x0"
_ieR IE-8  "a nested if / else inside an else arm" "inner then |after | R0 x0"
_ieR IE-9  "a nested if / else inside a then arm, an outer else" "inner then |after | R0 x0"
_ieR IE-10 "a several-statement then arm, a one-statement else" "else |after | R0 x0"
_ieR IE-11 "a one-statement then arm, a several-statement else" "else1 |else2 |after | R0 x0"
_ieR IE-12 "a brace block arm refuses by name and the action is removed (by design)" " R2 x0" " R3 x0"
_ieR IE-13 "if on a call's truth (F-160), true, with an else" "then |after | R0 x0"
_ieR IE-14 "if on a call's truth (F-160), false, with an else" "else |after | R0 x0"
_ieR IE-15 "an else after an if whose arm returns" "arm1 |5 |arm2 |tail |7 |after | R0 x0"
_ieR IE-16 "if / or / else with several statements per arm, in a while" "other 1 |two |two again |three |three again |other 4 |after | R0 x0"
#  the census rows (docs/ergoCensus.md), pinned as read; IE-23 old and IE-25 new read as not intended (see the fixture)
_ieR IE-17 "break in a while" "1 |2 |after | R0 x0"
_ieR IE-18 "continue in a while" "1 |3 |4 |after | R0 x0"
_ieR IE-19 "break in a for" "1 |after | R0 x0"
_ieR IE-20 "&& in a condition, true then false" "and yes |and no |after | R0 x0"
_ieR IE-21 "|| in a condition, true then false" "or yes |or no |after | R0 x0"
_ieR IE-22 "for over a holder, unstarred, walks what it holds" "1 |2 |3 |after | R0 x0"
_ieR IE-23 "for over a starred holder: old road walks the star and the name (pinned as read)" "* |fsrc |after | R0 x0" "1 |2 |3 |after | R0 x0"
_ieR IE-24 "a parse result's pieces by label (*t.name, *t.reg) and by for" "name cd |reg ab |ab |. |cd |after | R0 x0"
_ofeq "ifElseShapeT IE-25 old road: a parse result's piece by subscript, *t[\"name\"] (value / sentinel)" "$(_iev "$T/ie.IE-25.o" "$T/ie.IE-25.oe" "$T/ie.IE-25.ox") $(grep -c '^IE SENTINEL' "$T/ie.IE-25.oe")" "name cd |after | R0 x0 1"
_ofeq "ifElseShapeT IE-25 new road: *t[\"name\"] reads as the old road does (re-pinned 2026-11-27, starBindsName: it died 139; fixit newRoadLabelSubscriptCrash retired into this row) (value / sentinel)" "$(_iev "$T/ie.IE-25.n" "$T/ie.IE-25.ne" "$T/ie.IE-25.nx") $(grep -c '^IE SENTINEL' "$T/ie.IE-25.ne")" "name cd |after | R0 x0 1"
_ieR IE-26 "a return carrying a named member (a copyDeep record)" "w 5 |after | R0 x0"
#  THE COMPARE LAW (Tony, 2026-11-19, R1-R4): a compare never derefs a holder. A holder against a plain value refuses by name
#  and ends the action at the compare (IE-27, IE-32 to IE-34); holder against holder stays legal (IE-30, IE-31); *h is the
#  spelling (IE-29); a field with a list against a value is user beware, pinned as it reads (IE-35). RE-PIN of IE-27: it read
#  "h == 2 no" in silence until the law; now it refuses.
_ieR IE-27 "h == 2, a holder against a count, refuses by name" "before | R1 x0"
_ieR IE-29 "*h == 2 reads through the holder" "*h == 2 yes |after | R0 x0"
_ieR IE-30 "holder == holder, both hold the same field: legal, yes" "same yes |after | R0 x0"
_ieR IE-31 "holder == holder, different fields: legal, no" "different no |after | R0 x0"
_ieR IE-32 "2 != h, the holder on the right, refuses by name" "before | R1 x0"
_ieR IE-33 "h < qb, a holder against a field carrying a value, refuses by name" "before | R1 x0"
_ieR IE-34 "h == \"x\", a holder against a string, refuses by name" "before | R1 x0"
_ieR IE-35 "a field with a list against a value: user beware, pinned as it reads (R4)" "list == 2 no |list == 3 no |after | R0 x0"
_ieR IE-36 "several arguments as a request field: the callee reads argument.w and argument.h" "12 |20 |after | R0 x0"
_ieR IE-37 "a kept cursor: iterate, break, and a second while ++ goes on from there" "stopped at 2 |then 3 |after | R0 x0"
_ieM () { sed -n 's/^REFUSED \(.*\) \[line [0-9]*\]$/\1/p' "$1" | head -1; }
for _r in o n; do _e=oe; [ $_r = n ] && _e=ne
    _ofeq "ifElseShapeT the refusal names patient and cure ($_r road): IE-27 / IE-32 / IE-33 / IE-34" "$(_ieM "$T/ie.IE-27.$_e") / $(_ieM "$T/ie.IE-32.$_e") / $(_ieM "$T/ie.IE-33.$_e") / $(_ieM "$T/ie.IE-34.$_e")" "h -- Operator == -- h holds qa; compare *h / h -- Operator != -- h holds qa; compare *h / h -- Operator < -- h holds qa; compare *h / h -- Operator == -- h holds qa; compare *h"
done
#  the law at TOP LEVEL: old road the statement in the file, new road STARt on its text then testOP (ieH := qa; ieK := qa)
for _tp in 'TP-1|if ieH == 2; print "yes":; else print "no":;|after | R1 x0 1' 'TP-2|if *ieH == 2; print "yes":; else print "no":;|yes |after | R0 x0 1' 'TP-3|if ieH == ieK; print "same yes":; else print "same no":;|same yes |after | R0 x0 1'; do
    _tid=${_tp%%|*}; _trest=${_tp#*|}; _tit=${_trest%%|*}; _twant=${_trest#*|}
    { cat "$T/ie.pre"; printf '%s\nprint "after":;\ncerr "IE SENTINEL":;\nstop();\n' "$_tit"; } > "$T/ie.$_tid.ok"
    perl -e 'alarm 20; exec @ARGV' "$B" "$T/ie.$_tid.ok" > "$T/ie.$_tid.o" 2> "$T/ie.$_tid.oe"; echo $? > "$T/ie.$_tid.ox"
    _tesc=$(printf '%s' "$_tit" | sed 's/"/\\"/g')
    { cat "$T/ie.pre"; printf 'it1 = STARt("%s");\ntestOP(it1);\nprint "after":;\ncerr "IE SENTINEL":;\nstop();\n' "$_tesc"; } > "$T/ie.$_tid.nk"
    perl -e 'alarm 20; exec @ARGV' "$B" "$T/ie.$_tid.nk" > "$T/ie.$_tid.n" 2> "$T/ie.$_tid.ne"; echo $? > "$T/ie.$_tid.nx"
    _ofeq "ifElseShapeT $_tid top level, old road: $_tit (value / sentinel)" "$(_iev "$T/ie.$_tid.o" "$T/ie.$_tid.oe" "$T/ie.$_tid.ox") $(grep -c '^IE SENTINEL' "$T/ie.$_tid.oe")" "$_twant"
    _ofeq "ifElseShapeT $_tid top level, new road: $_tit (value / sentinel)" "$(_iev "$T/ie.$_tid.n" "$T/ie.$_tid.ne" "$T/ie.$_tid.nx") $(grep -c '^IE SENTINEL' "$T/ie.$_tid.ne")" "$_twant"
done
_ofeq "ifElseShapeT TP-1 the top-level refusal names ieH (old / new)" "$(_ieM "$T/ie.TP-1.oe") / $(_ieM "$T/ie.TP-1.ne")" "ieH -- Operator == -- ieH holds qa; compare *ieH / ieH -- Operator == -- ieH holds qa; compare *ieH"
_ieR IE-28 "a starred write through copyOf reaches the source, through copyDeep not" "5 |5 |after | R0 x0"
_ofeq "ifElseShapeT IE-12 refusal names the brace (old / new)" "$(grep -c '^REFUSED { -- a block brace in an action body' "$T/ie.IE-12.oe") $(grep -c '^REFUSED { -- a block brace in an action body' "$T/ie.IE-12.ne")" "1 1"
else echo "  FAIL  ifElseShapeT MISSING"; fail=1
fi

#  ============================================================================
#  ⚑ ruleResultT -- what if and while read when a rule is called from an action body (Clay's dispatch, 2026-11-19; the
#  ruling is Tony's, from these rows): a match with a value, a match with an empty capture, a failure, and reading a piece
#  by label after. Per row the old road (processCode) and the new road (rrNew moves the action to kantGrammar), one process
#  each under an alarm. Matched-means-true is RULED as it reads (Tony, 2026-11-19). RR-3: a := condition refuses (ruled). RR-5
#  (after if t = rule(x), *t.val refuses) are not what anyone means; RR-9 shows a set-star term does not match empty.
_rrF=$(ip ruleResultT)
_rrv () { _o=$(grep -v '^stop: \|^Search list: \|^Assign at end\|^ *$' "$1" | cat -t | tr '\n' '|'); echo "$_o R$(grep -c '^REFUSED' "$2") x$(cat "$3")"; }
if [ -f "$_rrF" ]; then
sed '/^stop();/,$d' "$_rrF" > "$T/rr.pre"
grep '^RR-[0-9]*|' "$_rrF" > "$T/rr.list"
while IFS='|' read -r _id _act _help; do
    sed -n "s/^DEF-$_id|//p" "$_rrF" > "$T/rr.$_id.def"
    { cat "$T/rr.pre" "$T/rr.$_id.def"; printf '%s();\ncerr "RR SENTINEL":;\nstop();\n' "$_act"; } > "$T/rr.$_id.ok"
    perl -e 'alarm 20; exec @ARGV' "$B" "$T/rr.$_id.ok" > "$T/rr.$_id.o" 2> "$T/rr.$_id.oe"; echo $? > "$T/rr.$_id.ox"
    { cat "$T/rr.pre" "$T/rr.$_id.def"; printf 'rrNew(%s);\n' "$_act"; for _h in $_help; do printf 'rrNew(%s);\n' "$_h"; done
      printf '%s();\ncerr "RR SENTINEL":;\nstop();\n' "$_act"; } > "$T/rr.$_id.nk"
    perl -e 'alarm 20; exec @ARGV' "$B" "$T/rr.$_id.nk" > "$T/rr.$_id.n" 2> "$T/rr.$_id.ne"; echo $? > "$T/rr.$_id.nx"
done < "$T/rr.list"
_ofeq "ruleResultT rows ran (24 of 24)" "$(ls "$T"/rr.RR-*.ne 2>/dev/null | wc -l | tr -d ' ')" "24"
_rrR () { _ofeq "ruleResultT $1 old road: $2 (value / sentinel)" "$(_rrv "$T/rr.$1.o" "$T/rr.$1.oe" "$T/rr.$1.ox") $(grep -c '^RR SENTINEL' "$T/rr.$1.oe")" "$3 1"
          _ofeq "ruleResultT $1 new road: $2 (value / sentinel)" "$(_rrv "$T/rr.$1.n" "$T/rr.$1.ne" "$T/rr.$1.nx") $(grep -c '^RR SENTINEL' "$T/rr.$1.ne")" "${4:-$3} 1"; }
_rrR RR-1  "if rule(x): value, empty match, failure" "value true |empty true |fail false |after | R0 x0"
_rrR RR-2  "if t = rule(x): value, empty match, failure" "value true |empty true |fail false |after | R0 x0"
#  RE-PIN 2026-11-19 (Tony's ruling): a := as an if / while / do condition refuses by name with its cure; RR-3 read
#  "fail true" in silence before. RR-6 and RR-7 respelled to the cure (t := rule(x); if *t) to keep asking their question.
_rrR RR-3  "if t := rule(x) refuses by name with the cure" "before | R1 x0"
_rrR RR-4  "while t = rule(x): a match loops (capped at 3), a failure runs no pass" "value 3 |empty 3 |fail 0 |after | R0 x0"
_rrR RR-5  "after if t = rule(x), *t.val refuses (as read)" " R1 x0"
_rrR RR-6  "t := rule(x); if *t; then *t.val reads the piece" "val ab |after | R0 x0"
_rrR RR-7  "after an empty match, close is there and the absent val echoes its tag" "close ] |val y |after | R0 x0"
_rrR RR-8  "after a failure, reading a piece refuses by name" "before | R1 x0"
#  RE-PIN 2026-11-19 (Tony): a modifier belongs to the term, before the =; rs respelled val*^=[a-z], and RR-9's empty reads true
_rrR RR-9  "the star on the term, val*^=[a-z]: zero or more, [] matches" "set-star value true |set-star empty true |after | R0 x0"
_rrR RR-10 "after if t = rule(x), the unstarred t.val reads the piece" "val ab |after | R0 x0"
_rrR RR-11 "t := rule(x); if *t: value, empty match, failure" "value true |empty true |fail false |after | R0 x0"
_rrR RR-12 "while t := rule(x) refuses by name with the cure" "before | R1 x0"
_rrR RR-13 "a do loop's while t := rule(x) refuses before the body runs" "before | R1 x0"
_rrR RR-14 "a * written after a set refuses where the rule is defined; the rest of the define stands" "rr14 ran |"' R1 x0'
_rrR RR-15 "a ? written after a set refuses where the rule is defined" "rr15 ran |"' R1 x0'
_rrR RR-16 "a + after a set is the set's own run, one or more, and stays legal" "set+ value true |set+ empty false |after | R0 x0"
#  calling an action vs calling a rule (docs/kantPatterns.md), pinned as read; RR-20, RR-21 differ by road
_rrR RR-17 "an empty CSV cell, val*^=[^,]: ab, and , both match; the comma piece reads" "cell ab, true |cell , true |comma , |after | R0 x0"
_rrR RR-18 "cells+ over ,, matches two pieces and ends" "cells ,, true |cells pieces 2 |after | R0 x0"
_rrR RR-19 "a rule's code reads its label as *actionLabel and returns it; the piece reads after" "piece after cd |after | R0 x0"
_ofeq "ruleResultT RR-19 the rule's code ran on its label, reading val (old / new)" "$(grep -c '^RR its val cd' "$T/rr.RR-19.oe") $(grep -c '^RR its val cd' "$T/rr.RR-19.ne")" "1 1"
_rrR RR-20 "a rule with no argument: old road false in silence, new road refuses by name" "before |no argument false |after | R0 x0" "before | R1 x0"
_rrR RR-21 "a rule with an argument that has no text: old false in silence, new refuses" "before |no text false |after | R0 x0" "before | R1 x0"
_rrR RR-22 "an action takes anything as argument and hands back what return gives" "argument 5 |argument ab |argument aGrp |value 7 |after | R0 x0"
#  RE-PIN 2026-11-19 (Tony, R1 and R2): a returned 0 reads false on both grammars (RR-23's new road read true); an action
#  that hands back nothing reads false, as a failed rule does (RR-24 read true on both)
_rrR RR-23 "an action returning its argument: 1 true, 0 false, on both grammars" "returns 1 true |returns 0 false |after | R0 x0"
_rrR RR-24 "an action with no return hands back nothing, and nothing reads false" "returns nothing false |after | R0 x0"
_ofeq "ruleResultT RR-14 / RR-15 the refusal names the term-first cure" "$(sed -n 's/^REFUSED \(.*\) \[line [0-9]*\]$/\1/p' "$T/rr.RR-14.oe" | head -1) / $(sed -n 's/^REFUSED \(.*\) \[line [0-9]*\]$/\1/p' "$T/rr.RR-15.oe" | head -1)" "val -- a * written after a set is not read -- a modifier belongs to the term, before the =: write val*^=[...] / val -- a ? written after a set is not read -- a modifier belongs to the term, before the =: write val?^=[...]"
_rrM () { sed -n 's/^REFUSED \(.*\) \[line [0-9]*\]$/\1/p' "$1" | head -1; }
_ofeq "ruleResultT RR-3 / RR-12 the refusal names t and its cure (old road)" "$(_rrM "$T/rr.RR-3.oe") / $(_rrM "$T/rr.RR-12.oe")" "t -- if t := ... is always true (t holds a field); write t := ...; then if *t / t -- while t := ... is always true (t holds a field); write t := ...; then while *t"
_ofeq "ruleResultT RR-3 / RR-12 the refusal names t and its cure (new road)" "$(_rrM "$T/rr.RR-3.ne") / $(_rrM "$T/rr.RR-12.ne")" "t -- if t := ... is always true (t holds a field); write t := ...; then if *t / t -- while t := ... is always true (t holds a field); write t := ...; then while *t"
#  the same at TOP LEVEL: old road the statement in the file, new road STARt on its text then testOP
for _tp in 'TP-1|if rrT := rv(rvFail); print "yes":; else print "no":;|after | R1 x0 1' 'TP-2|if rrT = rv(rvFail); print "yes":; else print "no":;|no |after | R0 x0 1' 'TP-3|while rrT := rv(rvVal); { rrN = rrN + 1; if rrN == 3; break; }|after | R1 x0 1' 'TP-4|do { rrN = rrN + 1; } while rrT := rv(rvFail);|after | R1 x0 1'; do
    _tid=${_tp%%|*}; _trest=${_tp#*|}; _tit=${_trest%%|*}; _twant=${_trest#*|}
    { cat "$T/rr.pre"; printf '%s\nprint "after":;\ncerr "RR SENTINEL":;\nstop();\n' "$_tit"; } > "$T/rr.$_tid.ok"
    perl -e 'alarm 20; exec @ARGV' "$B" "$T/rr.$_tid.ok" > "$T/rr.$_tid.o" 2> "$T/rr.$_tid.oe"; echo $? > "$T/rr.$_tid.ox"
    _tesc=$(printf '%s' "$_tit" | sed 's/"/\\"/g')
    { cat "$T/rr.pre"; printf 'it1 = STARt("%s");\ntestOP(it1);\nprint "after":;\ncerr "RR SENTINEL":;\nstop();\n' "$_tesc"; } > "$T/rr.$_tid.nk"
    perl -e 'alarm 20; exec @ARGV' "$B" "$T/rr.$_tid.nk" > "$T/rr.$_tid.n" 2> "$T/rr.$_tid.ne"; echo $? > "$T/rr.$_tid.nx"
    _ofeq "ruleResultT $_tid top level, old road: $_tit (value / sentinel)" "$(_rrv "$T/rr.$_tid.o" "$T/rr.$_tid.oe" "$T/rr.$_tid.ox") $(grep -c '^RR SENTINEL' "$T/rr.$_tid.oe")" "$_twant"
    _ofeq "ruleResultT $_tid top level, new road: $_tit (value / sentinel)" "$(_rrv "$T/rr.$_tid.n" "$T/rr.$_tid.ne" "$T/rr.$_tid.nx") $(grep -c '^RR SENTINEL' "$T/rr.$_tid.ne")" "$_twant"
done
_ofeq "ruleResultT RR-5 / RR-8 the refusal is opDot's, by name (old / new)" "$(grep -c '^REFUSED val -- opDot: the left of this dot holds nothing' "$T/rr.RR-5.oe" "$T/rr.RR-5.ne" | awk -F: '{n+=$2} END {print n}') $(grep -c '^REFUSED close -- opDot: the left of this dot holds nothing' "$T/rr.RR-8.oe" "$T/rr.RR-8.ne" | awk -F: '{n+=$2} END {print n}')" "2 2"
else echo "  FAIL  ruleResultT MISSING"; fail=1
fi

#  ============================================================================
#  ⚑ stringJoinT -- the string join on the new road (full monty step 1, stroke 1; fixit newRoadStringJoin retired into it
#  by mapping). Per row the old road (the control) and the new road (sjNew moves the action to kantGrammar), one process
#  each under an alarm; the value must be the same on both. SJ-7: tester's four string-join bodies build on kantGrammar.
_sjF=$(ip stringJoinT)
_sjv () { _o=$(grep -v '^stop: \|^Search list: \|^Assign at end\|^ *$' "$1" | cat -t | tr '\n' '|'); echo "$_o R$(grep -c '^REFUSED' "$2") x$(cat "$3")"; }
if [ -f "$_sjF" ]; then
sed '/^stop();/,$d' "$_sjF" > "$T/sj.pre"
grep '^SJ-[0-9]*|' "$_sjF" > "$T/sj.list"
while IFS='|' read -r _id _act; do
    { cat "$T/sj.pre"; printf '%s();\ncerr "SJ SENTINEL":;\nstop();\n' "$_act"; } > "$T/sj.$_id.ok"
    perl -e 'alarm 20; exec @ARGV' "$B" "$T/sj.$_id.ok" > "$T/sj.$_id.o" 2> "$T/sj.$_id.oe"; echo $? > "$T/sj.$_id.ox"
    { cat "$T/sj.pre"; printf 'sjNew(%s);\n%s();\ncerr "SJ SENTINEL":;\nstop();\n' "$_act" "$_act"; } > "$T/sj.$_id.nk"
    perl -e 'alarm 20; exec @ARGV' "$B" "$T/sj.$_id.nk" > "$T/sj.$_id.n" 2> "$T/sj.$_id.ne"; echo $? > "$T/sj.$_id.nx"
done < "$T/sj.list"
_ofeq "stringJoinT rows ran (6 of 6)" "$(ls "$T"/sj.SJ-*.ne 2>/dev/null | wc -l | tr -d ' ')" "6"
_sjR () { _ofeq "stringJoinT $1 old road (control): $2 (value / sentinel)" "$(_sjv "$T/sj.$1.o" "$T/sj.$1.oe" "$T/sj.$1.ox") $(grep -c '^SJ SENTINEL' "$T/sj.$1.oe")" "$3 1"
          _ofeq "stringJoinT $1 new road: $2 (built / value / sentinel)" "$(grep -c "^SJ BUILT [a-z0-9]* 1" "$T/sj.$1.ne") $(_sjv "$T/sj.$1.n" "$T/sj.$1.ne" "$T/sj.$1.nx") $(grep -c '^SJ SENTINEL' "$T/sj.$1.ne")" "1 $3 1"; }
_sjR SJ-1 "string \$y\$, no spaces" "[ yv ] | R0 x0"
_sjR SJ-2 "string y \"-\" z, spaced as print spaces" "[ yv - zv  ] | R0 x0"
_sjR SJ-3 "string \$y \"-\" z\$" "[ yv-zv ] | R0 x0"
_sjR SJ-4 "a count in the join" "[ n=5 ] | R0 x0"
_sjR SJ-5 "a join as a print item" "yvzv| after | R0 x0"
_sjR SJ-6 "the same join reached twice (bear-trap 22)" "[ k1 ] |[ k2 ] | R0 x0"
#  SJ-7 tester's four string-join bodies build on kantGrammar (the full monty's step-1 count); the control is a body with no join
{ cat "$T/sj.pre"; printf 'sjNew(show);\nsjNew(showFinish);\nsjNew(showForm);\nsjNew(showStage);\ncerr "SJ SENTINEL":;\nstop();\n'; } > "$T/sj.SJ-7.nk"
perl -e 'alarm 30; exec @ARGV' "$B" "$T/sj.SJ-7.nk" > "$T/sj.SJ-7.n" 2> "$T/sj.SJ-7.ne"
_ofeq "stringJoinT SJ-7 show, showFinish, showForm, showStage build on kantGrammar" "$(grep -c '^SJ BUILT show[A-Za-z]* 1' "$T/sj.SJ-7.ne") $(grep -c '^SJ SENTINEL' "$T/sj.SJ-7.ne")" "4 1"
else echo "  FAIL  stringJoinT MISSING"; fail=1
fi

#  ============================================================================
#  ⚑ cmdCallT -- SEQ 492 (Clay, 2026-10-30): command and action calls on the new road, PRE-REGISTERED ON TRUNK, born red; maps the
#  fixit newRoadCommandCall. Per row the old road and the new road, one process each under an alarm, each read as
#  `stdout | R<REFUSED lines> x<exit>`. Today every call with an argument dies 139 (setup's Operators has no `call`); CC-6's empty
#  `()` builds no call at all and prints nothing. The old road is the control.
_ccF=$(ip cmdCallT)
_ccv () { _o=$(grep -v '^stop: \|^Search list: \|^Assign at end\|^ *$' "$1" | cat -t | tr '\n' '|'); echo "$_o R$(grep -c '^REFUSED' "$2") x$(cat "$3")"; }
if [ -f "$_ccF" ]; then
sed '/^stop();/,$d' "$_ccF" > "$T/cc.pre"
grep '^CC-[0-9]*|' "$_ccF" > "$T/cc.list"
while IFS='|' read -r _id _it; do
    { cat "$T/cc.pre"; printf '%s\ncerr "CC SENTINEL":;\nstop();\n' "$_it"; } > "$T/cc.$_id.ok"
    perl -e 'alarm 20; exec @ARGV' "$B" "$T/cc.$_id.ok" > "$T/cc.$_id.o" 2> "$T/cc.$_id.oe"; echo $? > "$T/cc.$_id.ox"
    #  topLevelDriver CC-1 is a top-level question (when is the include read), so it is driven through FILe -- no testOP (SEQ 495)
    _ent=STARt; _run='testOP(it1);'; [ "$_id" = CC-1 ] && { _ent=FILe; _run=''; }
    { cat "$T/cc.pre"; printf 'it1 = %s("%s");\n%s\ncerr "CC SENTINEL":;\nstop();\n' "$_ent" "$_it" "$_run"; } > "$T/cc.$_id.nk"
    perl -e 'alarm 20; exec @ARGV' "$B" "$T/cc.$_id.nk" > "$T/cc.$_id.n" 2> "$T/cc.$_id.ne"; echo $? > "$T/cc.$_id.nx"
done < "$T/cc.list"
_ofeq "cmdCallT rows ran (7 of 7)" "$(ls "$T"/cc.CC-*.ne 2>/dev/null | wc -l | tr -d ' ')" "7"
_ccO () { _ofeq "cmdCallT $1 old road (control): $2" "$(_ccv "$T/cc.$1.o" "$T/cc.$1.oe" "$T/cc.$1.ox") $(grep -c '^CC SENTINEL' "$T/cc.$1.oe")" "$3 1"; }
_ccN () { fdRow "cmdCallT $1 new road: $2 (value / sentinel)" "$(_ccv "$T/cc.$1.n" "$T/cc.$1.ne" "$T/cc.$1.nx") $(grep -c '^CC SENTINEL' "$T/cc.$1.ne")" "$3" "$4 1"; }
_ccO CC-1 "include, then a print" "INCLUDED |5 | R0 x0"
_ccO CC-2 "copyOf" "2 | R0 x0"
_ccO CC-3 "addrOf, then a print" "5 | R0 x0"
_ccO CC-4 "clear" "cx | R0 x0"
#  RE-PIN 2026-11-19 (Tony, R1): ccRule is an ACTION with no return, so it hands back nothing -- cc echoes its tag; it read 1 before
_ccO CC-5 "a call: its action runs and, with no return, hands back nothing" "9 |cc | R0 x0"
_ccO CC-6 "an action call, empty ()" "8 |5 | R0 x0"
_ccO CC-7 "an action call with an argument" "8 |5 | R0 x0"
_ofeq "cmdCallT CC-3 old road: addrOf's line on stderr" "$(grep -c '^ADDROF fa ' "$T/cc.CC-3.oe")" "1"
#  CC-1 today RE-PINNED (SEQ 492 R2): the call now runs, but the include is read AFTER the whole STARt has run -- it pushes its file onto the input, which the new road reads only once the built block is done (the top-level granularity question, BR-3's family)
#  CC-1 driven through FILe (SEQ 495): the include runs when its statement is built, so its file is read before the print
_ccN CC-1 "include, then a print (through FILe)" "5 |INCLUDED | R0 x0 1" "INCLUDED |5 | R0 x0"
_ccN CC-2 "copyOf" " R0 x139 0" "2 | R0 x0"
_ccN CC-3 "addrOf, then a print" " R0 x139 0" "5 | R0 x0"
_ccN CC-4 "clear" " R0 x139 0" "cx | R0 x0"
_ccN CC-5 "a call: its action runs and, with no return, hands back nothing" " R0 x139 0" "9 |cc | R0 x0"
_ccN CC-6 "an action call, empty ()" " R0 x0 1" "8 |5 | R0 x0"
_ccN CC-7 "an action call with an argument" " R0 x139 0" "8 |5 | R0 x0"
fdRow "cmdCallT CC-3 new road: addrOf's line on stderr" "$(grep -c '^ADDROF fa ' "$T/cc.CC-3.ne")" "0" "1"
else echo "  FAIL  cmdCallT MISSING"; fail=1
fi

#  ⚑ topLevelT -- SEQ 495 (Tony, 2026-10-31): the new road's top level runs one statement at a time. FILe / TOPSTATEMENt
#  are the new top-level rules (STARt stays build-only, SEQ 446); a top-level break, continue or return refuses by name
#  and leaves no signal set. PRE-REGISTERED ON TRUNK, born red: FILe does not exist yet, so every row prints nothing.
#  Per row one process: the prelude, `it1 = FILe("<row>");` (FILe RUNS as it builds -- no testOP), a sentinel.
_tlF=$(ip topLevelT)
_tlv () { _o=$(grep -v '^stop: \|^Search list: \|^Assign at end\|^ *$' "$1" | cat -t | tr '\n' '|'); echo "$_o R$(grep -c '^REFUSED' "$2") x$(cat "$3")"; }
if [ -f "$_tlF" ]; then
sed '/^stop();/,$d' "$_tlF" > "$T/tl.pre"
grep '^TL-[0-9]*|' "$_tlF" > "$T/tl.list"
while IFS='|' read -r _id _it; do
    { cat "$T/tl.pre"; printf 'it1 = FILe("%s");\ncerr "TL NEXT":;\ncerr "TL SENTINEL":;\nstop();\n' "$_it"; } > "$T/tl.$_id.nk"
    perl -e 'alarm 20; exec @ARGV' "$B" "$T/tl.$_id.nk" > "$T/tl.$_id.n" 2> "$T/tl.$_id.ne"; echo $? > "$T/tl.$_id.nx"
done < "$T/tl.list"
_ofeq "topLevelT rows ran (12 of 12)" "$(ls "$T"/tl.TL-*.ne 2>/dev/null | wc -l | tr -d ' ')" "12"
_tlN () { fdRow "topLevelT $1 FILe: $2 (value / sentinel)" "$(_tlv "$T/tl.$1.n" "$T/tl.$1.ne" "$T/tl.$1.nx") $(grep -c '^TL SENTINEL' "$T/tl.$1.ne")" "$3" "$4 1"; }
_tlN TL-1 "two prints run in order" " R0 x0 1" "1 |2 | R0 x0"
_tlN TL-2 "a top-level break refuses by name, both prints run" " R0 x0 1" "1 |2 | R1 x0"
_tlN TL-3 "a top-level continue refuses by name, both prints run" " R0 x0 1" "1 |2 | R1 x0"
_tlN TL-4 "a top-level return refuses by name, both prints run" " R0 x0 1" "1 |2 | R1 x0"
_tlN TL-5 "a break inside a top-level block ends that block only" " R0 x0 1" "1 |3 | R0 x0"
_tlN TL-6 "a define lands between two prints" " R0 x0 1" "2 |9 | R0 x0"
#  TL-7 RE-PINNED (intended, Tony, SEQ 513 ruling): a top-level statement that FINISHES with a branch signal set is refused by
#  name and the signal cleared. Was CONTEXT, not ruled (nothing refused). TL-8 continue and TL-9 return added in the same shape
_tlN TL-7 "a break inside a top-level if: the statement is refused by name, the next runs" "2 | R0 x0 1" "2 | R1 x0"
_tlN TL-8 "a continue inside a top-level if: the statement is refused by name, the next runs" "2 | R0 x0 1" "2 | R1 x0"
_tlN TL-9 "a return inside a top-level if: the statement is refused by name, the next runs" "2 | R0 x0 1" "2 | R1 x0"
#  TL-10 the control for the scoping (Tony, 2026-11-02): a break in a BRACED top-level if-arm lands at its block, no refusal
_tlN TL-10 "a break in a braced top-level if-arm lands at its block, nothing refuses, the next runs" "2 | R0 x0 1" "2 | R0 x0"
#  TL-11 / TL-12 born red (SEQ 516 R1): a continue or a return inside a top-level block reaches the top level unlanded
_tlN TL-11 "a continue inside a top-level block: the block stops, the statement is refused by name, the next runs" "1 |3 | R0 x0 1" "1 |3 | R1 x0"
_tlN TL-12 "a return inside a top-level block: the block stops, the statement is refused by name, the next runs" "1 |3 | R0 x0 1" "1 |3 | R1 x0"
fdRow "topLevelT TL-7 the refusal names break" "$(grep -c '^REFUSED break -- at the top level there is no loop or block to end' "$T/tl.TL-7.ne")" "0" "1"
fdRow "topLevelT TL-8 the refusal names continue" "$(grep -c '^REFUSED continue -- at the top level there is no loop or block to end' "$T/tl.TL-8.ne")" "0" "1"
fdRow "topLevelT TL-9 the refusal names return" "$(grep -c '^REFUSED return -- at the top level there is no loop or block to end' "$T/tl.TL-9.ne")" "0" "1"
fdRow "topLevelT TL-11 the refusal names continue" "$(grep -c '^REFUSED continue -- at the top level there is no loop or block to end' "$T/tl.TL-11.ne")" "0" "1"
fdRow "topLevelT TL-12 the refusal names return" "$(grep -c '^REFUSED return -- at the top level there is no loop or block to end' "$T/tl.TL-12.ne")" "0" "1"
fdRow "topLevelT TL-2 the refusal names break" "$(grep -c '^REFUSED break' "$T/tl.TL-2.ne")" "0" "1"
fdRow "topLevelT TL-3 the refusal names continue" "$(grep -c '^REFUSED continue' "$T/tl.TL-3.ne")" "0" "1"
fdRow "topLevelT TL-4 the refusal names return" "$(grep -c '^REFUSED return' "$T/tl.TL-4.ne")" "0" "1"
else echo "  FAIL  topLevelT MISSING"; fail=1
fi

#  ⚑ printSinkT -- SEQ 496 (Tony's standing order, 2026-10-31): CERr and COUt into PRINt -- one print mechanism, three
#  sinks (print: stdout or printTO's divert; cerr: stderr; cout: stdout, never a divert, KANT-23). PRE-REGISTERED ON TRUNK,
#  born red: CERr and COUt refuse by name on the new road. Per row two processes: the OLD road (the control) and the NEW
#  road through FILe. Value: stdout | E: the stderr lines not the harness's own | refusals | exit | sentinel.
_psF=$(ip printSinkT)
_psv () { _o=$(grep -v '^stop: \|^Search list: \|^Assign at end\|^ *$' "$1" | cat -t | tr '\n' '|'); _e=$(grep -v '^stop: \|^Search list: \|^Assign at end\|^ *$\|^PS SENTINEL\|^REFUSED' "$2" | cat -t | tr '\n' '|'); echo "$_o E:$_e R$(grep -c '^REFUSED' "$2") x$(cat "$3") s$(grep -c '^PS SENTINEL' "$2")"; }
if [ -f "$_psF" ]; then
sed '/^stop();/,$d' "$_psF" > "$T/ps.pre"
grep '^PS-[0-9]*|' "$_psF" > "$T/ps.list"
while IFS='|' read -r _id _it; do
    { cat "$T/ps.pre"; printf '%s\ncerr "PS SENTINEL":;\nstop();\n' "$_it"; } > "$T/ps.$_id.ok"
    perl -e 'alarm 20; exec @ARGV' "$B" "$T/ps.$_id.ok" > "$T/ps.$_id.o" 2> "$T/ps.$_id.oe"; echo $? > "$T/ps.$_id.ox"
    { cat "$T/ps.pre"; printf 'it1 = FILe("%s");\ncerr "PS SENTINEL":;\nstop();\n' "$_it"; } > "$T/ps.$_id.nk"
    perl -e 'alarm 20; exec @ARGV' "$B" "$T/ps.$_id.nk" > "$T/ps.$_id.n" 2> "$T/ps.$_id.ne"; echo $? > "$T/ps.$_id.nx"
done < "$T/ps.list"
_ofeq "printSinkT rows ran (6 of 6)" "$(ls "$T"/ps.PS-*.ne 2>/dev/null | wc -l | tr -d ' ')" "6"
_psO () { _ofeq "printSinkT $1 old road (control): $2" "$(_psv "$T/ps.$1.o" "$T/ps.$1.oe" "$T/ps.$1.ox")" "$3"; }
_psN () { fdRow "printSinkT $1 new road: $2" "$(_psv "$T/ps.$1.n" "$T/ps.$1.ne" "$T/ps.$1.nx")" "$3" "$4"; }
_psO PS-1 "cerr alone" " E:5 | R0 x0 s1"
_psO PS-2 "cout alone" "5 | E: R0 x0 s1"
_psO PS-3 "cerr between two prints" "1 |2 | E:5 | R0 x0 s1"
_psO PS-4 "a format through cerr (the old road puts it on qa)" " E:    2 3 | R0 x0 s1"
_psO PS-5 "a shortcut through cout" "2  3 | E: R0 x0 s1"
_psO PS-6 "cout ignores printTO's divert" "2 |1 | E: R0 x0 s1"
_psN PS-1 "cerr alone: 5 on stderr" " E: R1 x0 s1" " E:5 | R0 x0 s1"
_psN PS-2 "cout alone: 5 on stdout" " E: R1 x0 s1" "5 | E: R0 x0 s1"
_psN PS-3 "cerr between two prints" "1 |2 | E: R1 x0 s1" "1 |2 | E:5 | R0 x0 s1"
#  PS-4 wants the NEW road's print rule (a format applies to what follows, SEQ 449), not the old road's value
_psN PS-4 "a format through cerr applies to what follows" " E: R1 x0 s1" " E:2     3 | R0 x0 s1"
_psN PS-5 "a shortcut through cout" " E: R1 x0 s1" "2  3 | E: R0 x0 s1"
_psN PS-6 "cout ignores printTO's divert" "1 | E: R1 x0 s1" "2 |1 | E: R0 x0 s1"
else echo "  FAIL  printSinkT MISSING"; fail=1
fi

#  ⚑ newLocalT -- SEQ 502 (Tony, 2026-11-01): rung 5 step 1, Ruling A -- an undeclared name in a new-road action body
#  becomes a local of the action, at build, once. PRE-REGISTERED ON TRUNK, born red. One process; each block starts with a
#  line `NL <row> <road>`. Every n (new road) row is prefixed with RP n's reading, the road proof: on trunk compileIn
#  ignores `rule` and builds the old road, so without the prefix a 7 from the old road would read as a new-road green.
_nlF=$(ip newLocalT)
_nlv () { awk -v k="NL $1" '$0 ~ /^NL / { on = ($0 == k" ") || ($0 == k); next } on && $0 !~ /^(stop: |Assign at end|Search list: | *$)/ { printf "%s|", $0 }' "$T/nl.o"; }
_nlh () { grep "^NL $1 " "$T/nl.o" | awk '{print $NF}'; }
if [ -f "$_nlF" ]; then
perl -e 'alarm 30; exec @ARGV' "$B" "$_nlF" > "$T/nl.o" 2> "$T/nl.e"; _nlx=$?
_ofeq "newLocalT runs (exit / sentinel / NL END)" "$_nlx $(grep -c '^NEWLOCALT SENTINEL' "$T/nl.e") $(grep -c '^NL END' "$T/nl.o")" "0 1 1"
_ofeq "newLocalT RP old road (control): print \"[\" 7 #5d \"]\" puts the format on the 7 before it" "$(_nlv 'RP o')" "[     7 ] |"
_ofeq "newLocalT AL-W old road (control): the BlocK's first entry is a StatemenT" "$(_nlv 'AL-W o')" "StatemenT |"
_ofeq "newLocalT AL-W ownerless (control): STARt built with no owner hands back instructs" "$(_nlv 'AL-W ownerless')" "instruct |"
_ofeq "newLocalT AL-1 old road (control): lvNew = 7; print lvNew" "$(_nlv 'AL-1 o')" "7 |"
_ofeq "newLocalT AL-1h old road (control): lvNew is the action's / a never-written name is not" "$(_nlh 'AL-1h o') $(_nlh 'AL-1h control')" "1 0"
_ofeq "newLocalT AL-2 old road (control): two calls read alike, the local does not leak" "$(_nlv 'AL-2 o')" "lv2 |3 |lv2 |3 |"
_ofeq "newLocalT AL-3 old road (control): a self-call keeps each level's local" "$(_nlv 'AL-3 o')" "0 |1 |2 |"
_ofeq "newLocalT AL-4 old road (control): an outer field reads 5 inside, the write reaches it" "$(_nlv 'AL-4 o')" "5 |6 |"
_ofeq "newLocalT ML-1 old road (control): an indented two-line arm under a false if does not run" "$(_nlv 'ML-1 o')" "4 |"
_ofeq "newLocalT ML-2 old road (control): the same arm under a true if runs" "$(_nlv 'ML-2 o')" "5 |4 |"
_ofeq "newLocalT ML-3 old road (control): at the TOP LEVEL an indented arm is its first line (no rewrite there)" "$(_nlv 'ML-3 o')" "2 |3 |"
_ofeq "newLocalT AL-5 old road (control): at the top level the name echoes its tag" "$(_nlv 'AL-5 o')" "lv5o |"
_ofeq "newLocalT AL-5h old road (control): nothing created in an action" "$(_nlh 'AL-5h o')" "0"
_nlR="$(_nlv 'RP n')"
fdRow "newLocalT RP new road: the format applies to what follows, so nothing takes it" "$_nlR" "[     7 ] |" "[ 7 ] |"
fdRow "newLocalT AL-W new road: the BlocK's first entry is the seq op (road / tag)" "$_nlR $(_nlv 'AL-W n')" "[     7 ] | StatemenT |" "[ 7 ] | seq |"
fdRow "newLocalT AL-1 new road: lvNew = 7; print lvNew (road / value)" "$_nlR $(_nlv 'AL-1 n')" "[     7 ] | 7 |" "[ 7 ] | 7 |"
fdRow "newLocalT AL-1h new road: lvNew is the action's (road / held)" "$_nlR $(_nlh 'AL-1h n')" "[     7 ] | 1" "[ 7 ] | 1"
fdRow "newLocalT AL-2 new road: two calls read alike (road / value)" "$_nlR $(_nlv 'AL-2 n')" "[     7 ] | lv2 |3 |lv2 |3 |" "[ 7 ] | lv2 |3 |lv2 |3 |"
fdRow "newLocalT AL-3 new road: a self-call keeps each level's local (road / value)" "$_nlR $(_nlv 'AL-3 n')" "[     7 ] | 0 |1 |2 |" "[ 7 ] | 0 |1 |2 |"
fdRow "newLocalT AL-4 new road: the outer field reads 5, the write reaches it (road / value)" "$_nlR $(_nlv 'AL-4 n')" "[     7 ] | 5 |6 |" "[ 7 ] | 5 |6 |"
#  ML-1 BORN RED (SEQ 503 R2): a new-road build has inCompile() false (SEQ 502, by design), and checkSkip turns indentation
#  into braces only when inCompile() || defining (GroupRules.twk:209), so an indented arm is its first line only
fdRow "newLocalT ML-1 new road: an indented two-line arm under a false if does not run (road / value)" "$_nlR $(_nlv 'ML-1 n')" "[ 7 ] | lv7 |4 |" "[ 7 ] | 4 |"
fdRow "newLocalT ML-2 new road: the same arm under a true if runs (road / value)" "$_nlR $(_nlv 'ML-2 n')" "[ 7 ] | 5 |4 |" "[ 7 ] | 5 |4 |"
#  ML-3 the new road's top level agrees with the old road's today (SEQ 504 R1): neither rewrites indentation outside an action
fdRow "newLocalT ML-3 new road: a top-level FILe's indented arm is its first line, as on the old road (road / value)" "$_nlR $(_nlv 'ML-3 n')" "[ 7 ] | 2 |3 |" "[ 7 ] | 2 |3 |"
fdRow "newLocalT AL-5 new road: at the top level the name echoes its tag (road / value)" "$_nlR $(_nlv 'AL-5 n')" "[     7 ] | lv5n |" "[ 7 ] | lv5n |"
fdRow "newLocalT AL-5h new road: nothing created in an action (road / held)" "$_nlR $(_nlh 'AL-5h n')" "[     7 ] | 0" "[ 7 ] | 0"
else echo "  FAIL  newLocalT MISSING"; fail=1
fi
#  newLocalArgT -- newLocalT's AL-3a in its own process (its gap corrupted AL-3 beside it). A KNOWN GAP, pinned: `argument` in
#  (CURED 2026-11-05, R1a: the new road follows the argument binding before an operator runs, so the rows below read the ruled values.) It was:
#  a new-road action body is resolved at build, so lv3a copies a holder, and `lv3a - 1` then refuses. That refusal is RULED
#  (Tony, SEQ 504 R0): holder arithmetic refuses on BOTH roads (`hz - 1` refuses, `*hz - 1` reads through).
_naF=$(ip newLocalArgT)
if [ -f "$_naF" ]; then
perl -e 'alarm 30; exec @ARGV' "$B" "$_naF" > "$T/na.o" 2> "$T/na.e"; _nax=$?
_nav () { awk -v k="NL $1" '$0 ~ /^NL / { on = ($0 == k" ") || ($0 == k); next } on && $0 !~ /^(stop: |Assign at end|Search list: | *$)/ { printf "%s|", $0 }' "$T/na.o"; }
_ofeq "newLocalArgT runs (exit / sentinel / NL END)" "$_nax $(grep -c '^NEWLOCALARGT SENTINEL' "$T/na.e") $(grep -c '^NL END' "$T/na.o")" "0 1 1"
_ofeq "newLocalArgT AL-3a old road (control): a self-call through argument" "$(_nav 'AL-3a o')" "0 |1 |2 |"
fdRow "newLocalArgT AL-3a new road: a self-call through argument (road / value / refusals of -)" "$(_nav 'RP n') $(_nav 'AL-3a n') R$(grep -c '^REFUSED lv3a -- Operator - ' "$T/na.e")" "[ 7 ] | lv3a |2 | R1" "[ 7 ] | 0 |1 |2 | R0"
#  RE-PINNED 2026-11-05 (Tony, R1a): AL-3a's lv3a is the argument's value now, not a copy of a holder, so its plain run recurses to 0 / 1 / 2 with no refusal, and this row's intended value follows it. SEQ 504 R0 stands for every other holder (`hz - 1` still refuses).
#  UNDER jitter; (SEQ 521 R0, born red): nl3an RUNS AWAY -- ~15,800 levels of self-call, thousands of refusals, a stack
#  overflow -- where its plain run refuses `lv3a - 1` once and stops. Capped by the alarm; the count reads 1 or many (H3)
_naK=$(grep -n '^nl\(New\|Old\)(' "$_naF" | tail -1 | cut -d: -f1)
sed "${_naK}a\\
jitter;
" "$_naF" > "$T/naj.k"
perl -e 'alarm 30; exec @ARGV' "$B" "$T/naj.k" > "$T/naj.o" 2> "$T/naj.e"; _najx=$?
_najv () { awk -v k="NL $1" '$0 ~ /^NL / { on = ($0 == k" ") || ($0 == k); next } on && $0 !~ /^(stop: |Assign at end|Search list: | *$)/ { printf "%s|", $0 }' "$T/naj.o"; }
_najR=$(grep -c '^REFUSED lv3a -- Operator - ' "$T/naj.e"); [ "$_najR" -gt 1 ] && _najR=many
fdRow "newLocalArgT nl3an under jitter; = its plain run (value / refusals of - / exit)" "$(_najv 'AL-3a n') R$_najR x$_najx" " Rmany x139" "0 |1 |2 | R0 x0"
else echo "  FAIL  newLocalArgT MISSING"; fail=1
fi
#  newJitT -- SEQ 520 S0 (2026-11-03): the new road's jitter walk. Three new-road actions (arithmetic, an if, a loop with a
#  break) run twice: as written (the twin -- testOP interprets each chain) and with `jitter;` inserted after the builds.
#  Born red: under jitter; the run dies with exit 139 (an op's gate fires on unseeded operands, docs/jitterWalkRecon.md).
#  S1's witness, one line per new-road compile: walked N handed N native 0.
_njF=$(ip newJitT)
if [ -f "$_njF" ]; then
perl -e 'alarm 30; exec @ARGV' "$B" "$_njF" > "$T/nj.o" 2> "$T/nj.e"; _njx=$?
sed '/^njNew(nj7);$/a\
jitter;
' "$_njF" > "$T/njj.k"
#  witnessFile a first-call compile runs SILENCED (jitterReady sends its stdout / stderr to /dev/null); INCANT_JITTER_ERR keeps its stderr
rm -f "$T/njj.w"; INCANT_JITTER_ERR="$T/njj.w" perl -e 'alarm 30; exec @ARGV' "$B" "$T/njj.k" > "$T/njj.o" 2> "$T/njj.e"; _njjx=$?
_njv () { grep -v '^stop: \|^Search list: \|^Assign at end\|^ *$' "$1" | tr '\n' '|'; }
_ofeq "newJitT twin (no jitter): NJ-1 7, NJ-2 1, NJ-3 3, NJ-4 14, NJ-5 4.5, NJ-6 7 21, NJ-7 7 21 (stdout / exit / sentinel)" "$(_njv "$T/nj.o") x$_njx s$(grep -c '^NEWJITT SENTINEL' "$T/nj.e")" "NJ NJ-1 |7 |NJ NJ-2 |1 |NJ NJ-3 |3 |NJ NJ-4 |14 |NJ NJ-5 |4.5 |NJ NJ-6 |7 |21 |NJ NJ-7 |7 |21 |NJ END | x0 s1"
#  SEQ 522 R1: NJ-4..6 added (S2's rows); the jitted run equals the twin today because every statement is handed to testOP
#  NJ-5 SPLIT OUT (Tony, SEQ 523 R0, ruled (c)): a NUMBER written into a kindless local gets an i32 slot -- on BOTH roads'
#  compiled code -- so NJ-5 reads 5. It is pinned red on its own row; the whole-output row covers every other action, so a
#  known red cannot absorb a new one. The cure is the next session's opener (a): kindless-local inference that tells NUMBER from count
_njv5 () { _njv "$1" | sed 's/NJ NJ-5 |[^N]*//'; }
fdRow "newJitT under jitter; = the twin, NJ-5 aside (stdout / exit / sentinel)" "$(_njv5 "$T/njj.o") x$_njjx s$(grep -c '^NEWJITT SENTINEL' "$T/njj.e")" "NJ NJ-1 | x139 s0" "NJ NJ-1 |7 |NJ NJ-2 |1 |NJ NJ-3 |3 |NJ NJ-4 |14 |NJ NJ-6 |7 |21 |NJ NJ-7 |7 |21 |NJ END | x0 s1"
fdRow "newJitT NJ-5 under jitter;: a NUMBER crossing a kindless local = the twin's 4.5" "$(_njv "$T/njj.o" | sed -n 's/.*NJ NJ-5 |\([^|]*\)|.*/\1/p')" "5 " "4.5 "
#  witnessPerAction RE-SHAPED (SEQ 522 R1): S1's row asserted walked = handed and native 0 for every compile -- S1's invariant,
#  which S2 exists to break -- so it retires into this one: per action, walked / handed / native. Today S1's reading (all
#  handed); intended S2's: assigns and arithmetic native, every other statement (print, if, while) still handed
fdRow "newJitT the walk's witness per action (walked handed native)" "$(cat "$T/njj.w" 2>/dev/null | grep '^=== jitter walk: ' | awk '{printf "%s %s %s %s;", $4, $6, $8, $10}')" "nj1 2 1 1;nj2 3 1 2;nj3 6 1 5;nj4 4 1 3;nj5 3 1 2;nj6 6 2 4;nj7 5 3 2;" "nj1 2 0 2;nj2 3 0 3;nj3 6 0 6;nj4 4 0 4;nj5 3 0 3;nj6 6 0 6;nj7 5 1 4;"
fdRow "newJitT nothing refused NOT JITTABLE under jitter;" "$(grep -c 'NOT JITTABLE' "$T/njj.e")" "0" "0"
else echo "  FAIL  newJitT MISSING"; fail=1
fi
#  newJitIfT -- SEQ 525 (S3): ifThen through the jit brackets. Values pass today (every if hands over whole); the witness and the
#  topology are born red. walked counts every statement visited, arm statements included; the if itself is native or handed.
_nifF=$(ip newJitIfT)
if [ -f "$_nifF" ]; then
perl -e 'alarm 30; exec @ARGV' "$B" "$_nifF" > "$T/nif.o" 2> "$T/nif.e"; _nifx=$?
sed '/^ifNew(ih);$/a\
jitter;
' "$_nifF" > "$T/nifj.k"
rm -f "$T/nifj.w"; INCANT_JITTER_ERR="$T/nifj.w" perl -e 'alarm 30; exec @ARGV' "$B" "$T/nifj.k" > "$T/nifj.o" 2> "$T/nifj.e"; _nifjx=$?
_nifWant="IF i1 |1 |IF i2 |2 |IF i3 |3 |IF i4 |4 |IF i5 |2 |IF i6 |2 |IF i7 |6 |12 |IF i8 |IF i9 |1 |IF ia |1 |IF ib |1 |IF ic |IF id |1 |2 |IF ie |2 |IF ig |9 |IF ih |1 |IF END |"
_ofeq "newJitIfT twin (no jitter): every shape's value, exit, sentinel" "$(_njv "$T/nif.o") x$_nifx s$(grep -c '^NEWJITIF SENTINEL' "$T/nif.e")" "$_nifWant x0 s1"
_ofeq "newJitIfT under jitter; = the twin, exit, sentinel" "$(_njv "$T/nifj.o") x$_nifjx s$(grep -c '^NEWJITIF SENTINEL' "$T/nifj.e")" "$_nifWant x0 s1"
_ofeq "newJitIfT nothing refused NOT JITTABLE under jitter;" "$(cat "$T/nifj.e" "$T/nifj.w" 2>/dev/null | grep -c 'NOT JITTABLE')" "0"
fdRow "newJitIfT the walk's witness per action (walked handed native)" "$(grep '^=== jitter walk: ' "$T/nifj.w" 2>/dev/null | awk '{printf "%s %s %s %s;", $4, $6, $8, $10}')" "i1 5 1 4;i2 5 1 4;i3 4 1 3;i4 4 1 3;i5 7 1 6;i6 7 1 6;i7 6 2 4;i8 4 2 2;i9 3 2 1;ia 3 3 0;ib 5 1 4;ic 4 1 3;id 5 2 3;ie 3 2 1;ih 4 2 2;" "i1 5 0 5;i2 5 0 5;i3 4 0 4;i4 4 0 4;i5 7 0 7;i6 7 0 7;i7 6 0 6;i8 4 1 3;i9 3 1 2;ia 3 2 1;ib 5 0 5;ic 4 0 4;id 5 0 5;ie 3 1 2;ih 4 1 3;"
rm -f "$T/nifd.w"; INCANT_JIT_DUMP=2 INCANT_JITTER_ERR="$T/nifd.w" perl -e 'alarm 30; exec @ARGV' "$B" "$T/nifj.k" > /dev/null 2>&1
_nifTopo () { awk -v a="@jit_$1(" 'index($0,"define")==1 {on=index($0,a)>0; if(on) t=""} on && /^(then|else|endif)[0-9]*:/ {x=$1; gsub(/[0-9]*:.*/,"",x); t=t x " "} END{print t}' "$T/nifd.w"; }
fdRow "newJitIfT topology of i1's standing build: then else endif, one each" "$(_nifTopo i1)" "" "then else endif "
fdRow "newJitIfT the if with a handed-over condition has no arms in its IR (ia)" "$(_nifTopo ia)" "" ""
else echo "  FAIL  newJitIfT MISSING"; fail=1; fi
#  newJitLoopT -- SEQ 526 (S4): the loops, break, continue, return through the walk. Values pass today (the loops hand over whole); witness and topology born red.
_nlpF=$(ip newJitLoopT)
if [ -f "$_nlpF" ]; then
perl -e 'alarm 30; exec @ARGV' "$B" "$_nlpF" > "$T/nlp.o" 2> "$T/nlp.e"; _nlpx=$?
sed '/^lpNew(ln);$/a\
jitter;
' "$_nlpF" > "$T/nlpj.k"
rm -f "$T/nlpj.w"; INCANT_JITTER_ERR="$T/nlpj.w" perl -e 'alarm 30; exec @ARGV' "$B" "$T/nlpj.k" > "$T/nlpj.o" 2> "$T/nlpj.e"; _nlpjx=$?
_nlpWant="L l1 |1 |2 |3 |L l2 |1 |2 |8 |L l3 |1 |3 |4 |L l4 |1 |2 |9 |1 |2 |9 |L l5 |1 |2 |L l6 |6 |L l7 |1 |8 |L l8 |1 |3 |L l9 |1 |2 |L la |1 |20 |L lb |1 |8 |L lc |1 |3 |4 |8 |L ld |2 |3 |L le |1 |2 |3 |L lf |1 |1.5 |L lg |2 |L lh |1 |0 |L li |u |L lj |1 |L lk |1 |L ll |1 |2 |L lm |5 |6 |L ln |3 |L END |"
_ofeq "newJitLoopT twin (no jitter): every shape's value, exit, sentinel" "$(_njv "$T/nlp.o") x$_nlpx s$(grep -c '^NEWJITLOOP SENTINEL' "$T/nlp.e")" "$_nlpWant x0 s1"
_ofeq "newJitLoopT under jitter; = the twin, exit, sentinel" "$(_njv "$T/nlpj.o") x$_nlpjx s$(grep -c '^NEWJITLOOP SENTINEL' "$T/nlpj.e")" "$_nlpWant x0 s1"
fdRow "newJitLoopT nothing refused NOT JITTABLE under jitter; (lj's undeclared for cursor is the one today)" "$(cat "$T/nlpj.e" "$T/nlpj.w" 2>/dev/null | grep 'NOT JITTABLE --' | sed 's/.*-- \([a-z0-9]*\).s local.*/\1/' | tr '\n' ' ')" "lj " ""
fdRow "newJitLoopT the walk's witness per action (walked handed native)" "$(grep '^=== jitter walk: ' "$T/nlpj.w" 2>/dev/null | awk '{printf "%s %s %s %s;", $4, $6, $8, $10}')" "l1 4 1 3;l2 7 2 5;l3 6 1 5;l4 10 2 8;l5 4 1 3;l6 4 1 3;l7 7 2 5;l8 6 1 5;l9 7 3 4;la 7 2 5;lb 6 3 3;lc 6 3 3;ld 6 3 3;le 7 3 4;lf 4 1 3;lg 4 3 1;lh 2 1 1;li 4 1 3;lj 3 2 1;lk 3 2 1;ll 6 2 4;lm 7 2 5;ln 5 3 2;" "l1 4 0 4;l2 7 0 7;l3 6 0 6;l4 10 0 10;l5 4 0 4;l6 4 0 4;l7 7 0 7;l8 6 0 6;l9 7 1 6;la 7 0 7;lb 6 1 5;lc 6 1 5;ld 6 0 6;le 7 0 7;lf 4 0 4;lg 4 2 2;lh 2 1 1;li 4 0 4;lj 3 1 2;lk 3 0 3;ll 6 0 6;lm 7 0 7;ln 5 1 4;"
rm -f "$T/nlpd.w"; INCANT_JIT_DUMP=2 INCANT_JITTER_ERR="$T/nlpd.w" perl -e 'alarm 30; exec @ARGV' "$B" "$T/nlpj.k" > /dev/null 2>&1
_nlpTopo () { awk -v a="@jit_$1(" 'index($0,"define")==1 {on=index($0,a)>0; if(on) t=""} on && /^(cond|body|loopexit|dobody|docond|doexit)[0-9]*:/ {x=$1; gsub(/[0-9]*:.*/,"",x); t=t x " "} END{print t}' "$T/nlpd.w"; }
fdRow "newJitLoopT topology of the standing build: l1 a while, l5 a do" "$(_nlpTopo l1)| $(_nlpTopo l5)" "| " "cond loopexit body | dobody docond doexit "
else echo "  FAIL  newJitLoopT MISSING"; fail=1; fi
#  newJitPrintT -- SEQ 527 R3 (S5): print, cerr, cout through the walk. Values pass today (every print hands over); the witness is born red.
#  RE-PINNED SEQ 563 R3 (operator rung stroke 2, a registered mover): pc 2 2 0 -> 2 0 2 -- `h := gc` and `print *h` go native; its value row is unmoved.
_nprF=$(ip newJitPrintT)
if [ -f "$_nprF" ]; then
perl -e 'alarm 30; exec @ARGV' "$B" "$_nprF" > "$T/npr.o" 2> "$T/npr.e"; _nprx=$?
sed '/^prNew(pq);$/a\
jitter;
' "$_nprF" > "$T/nprj.k"
rm -f "$T/nprj.w"; INCANT_JITTER_ERR="$T/nprj.w" perl -e 'alarm 30; exec @ARGV' "$B" "$T/nprj.k" > "$T/nprj.o" 2> "$T/nprj.e"; _nprjx=$?
_ofeq "newJitPrintT under jitter; = the twin: stdout, the cerr line, exit, sentinel" "$(_njv "$T/nprj.o") $(grep -c '^e  3' "$T/nprj.e") x$_nprjx s$(grep -c '^NEWJITPRINT SENTINEL' "$T/nprj.e")" "$(_njv "$T/npr.o") $(grep -c '^e  3' "$T/npr.e") x$_nprx s$(grep -c '^NEWJITPRINT SENTINEL' "$T/npr.e")"
_ofeq "newJitPrintT twin carries real output (not two empties compared): a value, a string, a format, the cout, the cerr" "$(_njv "$T/npr.o" | grep -c 'n=  3') $(_njv "$T/npr.o" | grep -c 'P p6 |str') $(_njv "$T/npr.o" | grep -c ' 1.50') $(_njv "$T/npr.o" | grep -c 'o  3') $(grep -c '^e  3' "$T/npr.e")" "1 1 1 1 1"
fdRow "newJitPrintT the walk's witness per action (walked handed native)" "$(grep '^=== jitter walk: ' "$T/nprj.w" 2>/dev/null | awk '{printf "%s %s %s %s;", $4, $6, $8, $10}')" "p1 1 1 0;p2 2 1 1;p3 2 1 1;p4 3 1 2;p5 2 1 1;p6 2 2 0;p7 2 2 0;p8 2 1 1;p9 1 1 0;pa 1 1 0;pb 1 1 0;pc 2 2 0;pd 1 1 0;pe 2 1 1;pf 2 1 1;pg 2 1 1;ph 1 1 0;pi 3 1 2;pj 4 1 3;pk 2 2 0;pl 3 1 2;pm 2 1 1;pn 1 1 0;po 3 2 1;pp 2 1 1;pq 1 1 0;" "p1 1 0 1;p2 2 0 2;p3 2 0 2;p4 3 0 3;p5 2 0 2;p6 2 1 1;p7 2 0 2;p8 2 1 1;p9 1 0 1;pa 1 0 1;pb 1 0 1;pc 2 0 2;pd 1 1 0;pe 2 0 2;pf 2 0 2;pg 2 0 2;ph 1 1 0;pi 3 0 3;pj 4 0 4;pk 2 0 2;pl 3 0 3;pm 2 1 1;pn 1 0 1;po 3 1 2;pp 2 0 2;pq 1 1 0;"
else echo "  FAIL  newJitPrintT MISSING"; fail=1; fi
#  opWalkT -- SEQ 563 R2 (registered on trunk before stroke 2's build; SEQ 560's owed rows): x := *y, x := copyOf(y) and
#  l +% *y, each in a loop body and an if arm, through the walk. Pinned at TODAY'S values with the intended beside each:
#  today oa..od are NOT JITTABLE (x is kindless; its := writer is handed over), oe and of build with 2 handed.
_owF=$(ip opWalkT)
if [ -f "$_owF" ]; then
perl -e 'alarm 30; exec @ARGV' "$B" "$_owF" > "$T/ow.o" 2> "$T/ow.e"; _owx=$?
sed '/^owNew(of);$/a\
jitter;
' "$_owF" > "$T/owj.k"
rm -f "$T/owj.w"; INCANT_JITTER_ERR="$T/owj.w" perl -e 'alarm 30; exec @ARGV' "$B" "$T/owj.k" > "$T/owj.o" 2> "$T/owj.e"; _owjx=$?
_owv () { grep -v '^stop: \|^Search list: \|^ *$' "$1" | tr '\n' '|'; }
_ofeq "opWalkT plain: the oracle's values, exit, sentinel" "$(_owv "$T/ow.o") x$_owx s$(grep -c '^OPWALK SENTINEL' "$T/ow.e")" "oa |14 |ob |7 |oc |3 |od |3 |oe |2 |of |1 | x0 s1"
_ofeq "opWalkT under jitter; = the oracle: values, exit, sentinel" "$(_owv "$T/owj.o") x$_owjx s$(grep -c '^OPWALK SENTINEL' "$T/owj.e")" "$(_owv "$T/ow.o") x$_owx s1"
fdRow "opWalkT under jitter; each action built (1) or NOT JITTABLE (0)" "$(for _a in oa ob oc od oe of; do printf '%s %s;' $_a $(grep -c "^=== jitter: $_a built 1 called 1 ===" "$T/owj.o" "$T/owj.e" | awk -F: '{s+=$2} END{print s}'); done)" "oa 0;ob 0;oc 0;od 0;oe 1;of 1;" "oa 1;ob 1;oc 1;od 1;oe 1;of 1;"
#  RE-PINNED SEQ 564 R0 (Tony): oe 6 0 6 -> 6 1 5, of 5 0 5 -> 5 1 4. The dot read on a list (print gla.listLengtH) stays handed over; not stroke 2's.
fdRow "opWalkT the walk's witness per action (walked handed native)" "$(grep '^=== jitter walk: ' "$T/owj.w" 2>/dev/null | awk '{printf "%s %s %s %s;", $4, $6, $8, $10}')" "oa 8 2 6;ob 5 2 3;oc 8 2 6;od 5 2 3;oe 6 2 4;of 5 2 3;" "oa 8 0 8;ob 5 0 5;oc 8 0 8;od 5 0 5;oe 6 1 5;of 5 1 4;"
else echo "  FAIL  opWalkT MISSING"; fail=1; fi
#  ruleShareT -- SEQ 528 R2: ruleMethod= shares a coded rule's action. Identity by BODY (H13).
_rsF=$(ip ruleShareT)
if [ -f "$_rsF" ]; then
perl -e 'alarm 30; exec @ARGV' "$B" "$_rsF" > "$T/rsh.o" 2> "$T/rsh.e"; _rshx=$?
_ofeq "ruleShareT If's and ELSEIf's actors read one body, the rule's own another (body numbers, exit, sentinel)" "$(cat "$T/rsh.o" "$T/rsh.e" | sed -n 's/^ADDROF .*body=#\([0-9]*\).*/\1/p' | tr '\n' ' ')x$_rshx s$(grep -c '^RULESHARE SENTINEL' "$T/rsh.e")" "2 2 5 x0 s1"
else echo "  FAIL  ruleShareT MISSING"; fail=1; fi
#  newReturnKindT -- SEQ 527 R2: what a compiled function hands back when it is not a count, both roads. Born red under jitter;.
_rkF=$(ip newReturnKindT)
if [ -f "$_rkF" ]; then
_rkv () { grep '^RK ' "$1" | tr -s ' ' | sed 's/^RK //; s/ kind /:/' | tr '\n' '|'; }
perl -e 'alarm 30; exec @ARGV' "$B" "$_rkF" > "$T/rk.o" 2> "$T/rk.e"; _rkx=$?
awk 'BEGIN{d=0} /^search NewReturnKindT;$/{c++} {print} c==2 && !d {print "jitter;"; d=1}' "$_rkF" > "$T/rkj.k"
perl -e 'alarm 30; exec @ARGV' "$B" "$T/rkj.k" > "$T/rkj.o" 2> "$T/rkj.e"; _rkjx=$?
#  RE-PIN 2026-11-19 (Tony, R1): of, the old road's action with no return, hands back nothing (rof:0), as nf on the new road already did -- the roads agree; it read 4:5 before
_rkWant="ns str:13 |os str:13 |nm loc:13 |om loc:13 |nd 3.5:9 |od 3.5:9 |nc 4.5:9 |oc 4.5:9 |nl 2.5:9 |ol 2.5:9 |nk 7:5 |ok 7:5 |nv 6:5 |ov 6:5 |nh 7:6 |oh 7:5 |nf rnf:0 |of rof:0 |ne arm:13 |oe arm:13 |"
_ofeq "newReturnKindT plain (the control): value:kind per shape, exit, sentinel" "$(_rkv "$T/rk.o") x$_rkx s$(grep -c '^NEWRETURNKIND SENTINEL' "$T/rk.e")" "$_rkWant x0 s1"
fdRow "newReturnKindT under jitter; = plain" "$(_rkv "$T/rkj.o") x$_rkjx s$(grep -c '^NEWRETURNKIND SENTINEL' "$T/rkj.e")" "ns 3:5 |os 3:5 |nm 3:5 |om 3:5 |nd 4:5 |od 3:5 |nc 5:5 |oc 4:5 |nl 3:5 |ol 2:5 |nk 7:5 |ok 7:5 |nv 6:5 |ov 6:5 |nh 7:6 |oh 7:5 |nf rnf:0 |of 4:5 |ne 3:5 |oe 3:5 | x0 s1" "$_rkWant x0 s1"
#  F-146 REGISTERED (SEQ 567 R2): nh's shape is refused by name today (stroke 2's R1); with the cure it compiles and still reads 7:6
fdRow "newReturnKindT nh under jitter;: built 1 called 1 (1) or refused, NOT JITTABLE (0)" "$(cat "$T/rkj.o" "$T/rkj.e" | grep -c '^=== jitter: nh built 1 called 1 ===')" "0" "1"
_rsv () { grep '^RS ' "$1" | tr -s ' ' | tr '\n' '|'; }
_ofeq "newReturnKindT RS plain (the control): an old-road self-call's non-count return" "$(_rsv "$T/rk.o")" "RS s |RS 1.5 |"
fdRow "newReturnKindT RS under jitter;: past the channel's reach, a self-call reads the i32" "$(_rsv "$T/rkj.o")" "RS 1 |RS 1 |" "RS s |RS 1.5 |"
else echo "  FAIL  newReturnKindT MISSING"; fail=1; fi
#  newJitIfUnsetT -- SEQ 525: a local written only in an arm not taken, then read: plain echoes its tag, compiled reads 0. Pinned, not cured.
_nifuF=$(ip newJitIfUnsetT)
if [ -f "$_nifuF" ]; then
sed -e 's/^testing(\(.*\));/\1();/' -e '/^jitter;$/d' "$_nifuF" > "$T/nifu.p"; perl -e 'alarm 30; exec @ARGV' "$B" "$T/nifu.p" > "$T/nifup.o" 2> "$T/nifup.e"; _nifupx=$?
rm -f "$T/nifu.w"; INCANT_JITTER_ERR="$T/nifu.w" perl -e 'alarm 30; exec @ARGV' "$B" "$_nifuF" > "$T/nifu.o" 2> "$T/nifu.e"; _nifux=$?
_nifuv () { grep '^U[NAC] ' "$1" | tr -s ' ' | sort | tr '\n' '|'; }
#  RE-AIMED 2026-11-05 (Tony, R1): after a refusal the new road ENDS THE ACTION, as the old road does -- refusal is terminal for the unit that raised it, and the unit is the action. So `UA new va` must not print. Born red until the cure, its own stroke.
fdRow "newJitIfUnsetT plain (the control): each road's local echoes its tag, exit, sentinel" "$(_nifuv "$T/nifup.o") x$_nifupx s$(grep -c '^NEWJITIFUNSET SENTINEL' "$T/nifup.e")" "UA new va |UC new uc |UC old ud |UN new un |UN old uo | x0 s1" "UC new uc |UC old ud |UN new un |UN old uo | x0 s1"
_ofeq "newJitIfUnsetT compiled runs (exit, sentinel)" "x$_nifux s$(grep -c '^NEWJITIFUNSET SENTINEL' "$T/nifu.e")" "x0 s1"
fdRow "newJitIfUnsetT new road compiled: a local written only in an arm not taken reads its tag" "$(grep '^UN new' "$T/nifu.o" | tr -s ' ')" "UN new 0 " "UN new un "
fdRow "newJitIfUnsetT OLD-road twin compiled: the same shape" "$(grep '^UN old' "$T/nifu.o" | tr -s ' ')" "UN old 0 " "UN old uo "
fdRow "newJitIfUnsetT arithmetic on an unwritten local, both roads, compiled (SEQ 526: past the mark's reach)" "$(grep '^UA ' "$T/nifu.o" | tr -s ' ' | sort | tr '\n' '|')" "UA new 1 |UA old 1 |" ""
fdRow "newJitIfUnsetT a copy of an unwritten local, both roads, compiled (SEQ 526: past the mark's reach)" "$(grep '^UC ' "$T/nifu.o" | tr -s ' ' | sort | tr '\n' '|')" "UC new 0 |UC old 0 |" "UC new uc |UC old ud |"
else echo "  FAIL  newJitIfUnsetT MISSING"; fail=1; fi
#  oldCallsNewT -- SEQ 526 R3: an old-road action calling a new-road action under jitter; segfaults at compile. Born red, no cure yet.
_ocF=$(ip oldCallsNewT)
if [ -f "$_ocF" ]; then
sed '/^jitter;$/d' "$_ocF" > "$T/oc.p"; perl -e 'alarm 30; exec @ARGV' "$B" "$T/oc.p" > "$T/ocp.o" 2> "$T/ocp.e"; _ocpx=$?
perl -e 'alarm 30; exec @ARGV' "$B" "$_ocF" > "$T/oc.o" 2> "$T/oc.e"; _ocx=$?
_ofeq "oldCallsNewT plain (the control): value, exit, sentinel" "$(grep '^OC ' "$T/ocp.o" | tr -s ' ') x$_ocpx s$(grep -c '^OLDCALLSNEW SENTINEL' "$T/ocp.e")" "OC 9  x0 s1"
fdRow "oldCallsNewT under jitter; = plain (value, exit, sentinel)" "$(grep '^OC ' "$T/oc.o" | tr -s ' ') x$_ocx s$(grep -c '^OLDCALLSNEW SENTINEL' "$T/oc.e")" " x139 s0" "OC 9  x0 s1"
else echo "  FAIL  oldCallsNewT MISSING"; fail=1; fi
#  kindNumberT / kindZeroT / kindArmNetT -- SEQ 524 R1 (2026-11-04): a NUMBER into a kindless local, on the old road's compiled code.
_knv () { sed -n 's/^'"$1"'  *\([^ ]*\)  *kind  *\([0-9]*\) *$/\1 \2/p' "$2"; }
_knF=$(ip kindNumberT)
if [ -f "$_knF" ]; then
perl -e 'alarm 30; exec @ARGV' "$B" "$_knF" > "$T/kn.o" 2> "$T/kn.e"; _knx=$?
sed 's/^testing(knNum);/knNum();/' "$_knF" > "$T/kn.p"; perl -e 'alarm 30; exec @ARGV' "$B" "$T/kn.p" > "$T/knp.o" 2> "$T/knp.e"; _knpx=$?
_ofeq "kindNumberT interpreted (the control): value, kind, exit, sentinel" "$(_knv KN "$T/knp.o") x$_knpx s$(grep -c '^KINDNUMBER SENTINEL' "$T/knp.e")" "4.5 9 x0 s1"
fdRow "kindNumberT compiled under testing(): a NUMBER crossing a kindless local (NJ-5's old-road twin)" "$(_knv KN "$T/kn.o" | cut -d' ' -f1) x$_knx s$(grep -c '^KINDNUMBER SENTINEL' "$T/kn.e")" "5 x0 s1" "4.5 x0 s1"
else echo "  FAIL  kindNumberT MISSING"; fail=1; fi
#  the rider (Tony, 2026-11-04): r = 0.0; r = 7 -- "make r a number first". Three roads; pinned, not cured in SEQ 524.
_kzF=$(ip kindZeroT)
if [ -f "$_kzF" ]; then
perl -e 'alarm 30; exec @ARGV' "$B" "$_kzF" > "$T/kz.o" 2> "$T/kz.e"; _kzx=$?
sed 's/^testing(kzR);/kzR();/' "$_kzF" > "$T/kz.p"; perl -e 'alarm 30; exec @ARGV' "$B" "$T/kz.p" > "$T/kzp.o" 2> "$T/kzp.e"; _kzpx=$?
sed 's/^testing(kzR);/jitter;\
kzR();/' "$_kzF" > "$T/kz.j"; perl -e 'alarm 30; exec @ARGV' "$B" "$T/kz.j" > "$T/kzj.o" 2> "$T/kzj.e"; _kzjx=$?
fdRow "kindZeroT r = 0.0; r = 7: value kind exit, interpreted | testing() | jitter;" "$(_knv KZ "$T/kzp.o") x$_kzpx | $(_knv KZ "$T/kz.o") x$_kzx | $(_knv KZ "$T/kzj.o") x$_kzjx" "7 9 x0 | 7 0 x0 | 7 0 x0" "7 9 x0 | 7 9 x0 | 7 9 x0"
else echo "  FAIL  kindZeroT MISSING"; fail=1; fi
#  the ruling's net: first writer inside an if arm, another writer elsewhere -- NOT JITTABLE, refused by name. Born as the refusal.
_kaF=$(ip kindArmNetT)
if [ -f "$_kaF" ]; then
rm -f "$T/ka.w"; INCANT_JITTER_ERR="$T/ka.w" perl -e 'alarm 30; exec @ARGV' "$B" "$_kaF" > "$T/ka.o" 2> "$T/ka.e"; _kax=$?
sed -e 's/^testing(kaOld);/kaOld();/' -e '/^jitter;$/d' "$_kaF" > "$T/ka.p"; perl -e 'alarm 30; exec @ARGV' "$B" "$T/ka.p" > "$T/kap.o" 2> "$T/kap.e"; _kapx=$?
_kav () { grep '^KA ' "$1" | tr -s ' ' | tr '\n' '|'; }
_ofeq "kindArmNetT plain (the control): both arms' locals read their last write, exit, sentinel" "$(_kav "$T/kap.o") x$_kapx s$(grep -c '^KINDARM SENTINEL' "$T/kap.e")" "KA old 1 |KA new 1 | x0 s1"
fdRow "kindArmNetT the net: refusals naming the local, old road | new road, then the values" "$(cat "$T/ka.o" "$T/ka.e" | grep -c 'NOT JITTABLE.*local o7') | $(cat "$T/ka.w" 2>/dev/null | grep -c 'NOT JITTABLE.*local n7') | $(_kav "$T/ka.o") x$_kax" "0 | 0 | KA old 1 |KA new 7.5 | x0" "1 | 1 | KA new 1 | x0"
else echo "  FAIL  kindArmNetT MISSING"; fail=1; fi
#  the narrowing (Tony, 2026-11-04): writers of ONE kind in both arms compile. Counts through each arm, and numbers, on both roads.
_ksF=$(ip kindArmSameT)
if [ -f "$_ksF" ]; then
rm -f "$T/ks.w"; INCANT_JITTER_ERR="$T/ks.w" perl -e 'alarm 30; exec @ARGV' "$B" "$_ksF" > "$T/ks.o" 2> "$T/ks.e"; _ksx=$?
sed -e 's/^testing(\(ksOld.\));/\1();/' -e '/^jitter;$/d' "$_ksF" > "$T/ks.p"; perl -e 'alarm 30; exec @ARGV' "$B" "$T/ks.p" > "$T/ksp.o" 2> "$T/ksp.e"; _kspx=$?
_ksv () { grep '^KS ' "$1" | tr -s ' ' | tr '\n' '|'; }
_ksWant="KS oldThen 1 |KS oldElse 2 |KS oldNum 2.5 |KS newThen 1 |KS newElse 2 |KS newNum 2.5 |"
_ofeq "kindArmSameT plain (the control): each arm's value, exit, sentinel" "$(_ksv "$T/ksp.o") x$_kspx s$(grep -c '^KINDSAME SENTINEL' "$T/ksp.e")" "$_ksWant x0 s1"
_ofeq "kindArmSameT compiled: same-kind writers in both arms read as interpreted, exit, sentinel" "$(_ksv "$T/ks.o") x$_ksx s$(grep -c '^KINDSAME SENTINEL' "$T/ks.e")" "$_ksWant x0 s1"
_ofeq "kindArmSameT nothing refused: NOT JITTABLE across both roads (a refused new-road action still prints its value)" "$(cat "$T/ks.e" "$T/ks.w" 2>/dev/null | grep -c 'NOT JITTABLE')" "0"
else echo "  FAIL  kindArmSameT MISSING"; fail=1; fi
#  newPlusEqT -- SEQ 523 R2 (2026-11-03), born red, a row only: `m6 += 5` in a new-road action body, no jitter. The new
#  road refuses (ERROR Operator += failed on m6 and TOKEn) and prints 2; intended the old road's 7, nothing refused
_peF=$(ip newPlusEqT)
if [ -f "$_peF" ]; then
perl -e 'alarm 30; exec @ARGV' "$B" "$_peF" > "$T/pe.o" 2> "$T/pe.e"; _pex=$?
_pev () { awk -v k="PE $1" '$0 ~ /^PE / { on = ($0 == k" ") || ($0 == k); next } on && $0 !~ /^(stop: |Assign at end|Search list: | *$)/ { printf "%s|", $0 }' "$T/pe.o"; }
_ofeq "newPlusEqT runs (exit / sentinel / PE END)" "$_pex $(grep -c '^NEWPLUSEQT SENTINEL' "$T/pe.e") $(grep -c '^PE END' "$T/pe.o")" "0 1 1"
_ofeq "newPlusEqT old road (control): m6 = 2; m6 += 5 prints 7" "$(_pev o)" "7 |"
fdRow "newPlusEqT new road: m6 += 5 = the old road (value / += refusals)" "$(_pev n) E$(grep -c '^ERROR Operator += failed on m6' "$T/pe.e")" "2 | E1" "7 | E0"
else echo "  FAIL  newPlusEqT MISSING"; fail=1
fi
#  ⚑ newReturnT -- SEQ 508 / 509 (Tony, 2026-11-02): rung 5 part 2, return on the new road. PRE-REGISTERED ON TRUNK, born
#  red. One process; each block starts with `RT <row> <road>`. Every n row is prefixed with RP n's reading, the road proof,
#  and the file asserts no `parse failed`: a new-road build that fails falls back to the old road at the first call,
#  silently. The caller resets rx to 55 before each call; a call that hands back NOTHING clears rx, which echoes its tag, so
#  `rx` reads "nothing". RT-5 RE-PINNED (SEQ 509, before the build): intended 55 -> rx -- 55 was the seq's statement list
#  that a new-road action hands back on trunk, not nothing (my premise, unmeasured). RT-7 is newReturnSelfT, its own process:
#  every new-road call instruct takes the callee of the last call built (pre-existing, measured on trunk), so RT-6's call and
#  RT-7's self-call cannot share one.
#  ⚠ RT-5 / RT-5f / RT-5p OLD ROAD are CONTEXT, not intended (SEQ 509, A3 replaced): pinned at their measured values --
#  the previous statement's value, the return keyword node (read 6, a value nobody wrote), the print's value.
_nrF=$(ip newReturnT)
_nrv () { awk -v k="RT $1" '$0 ~ /^RT / { on = ($0 == k" ") || ($0 == k); next } on && $0 !~ /^(stop: |Assign at end|Search list: | *$)/ { printf "%s|", $0 }' "$T/nr.o"; }
if [ -f "$_nrF" ]; then
perl -e 'alarm 30; exec @ARGV' "$B" "$_nrF" > "$T/nr.o" 2> "$T/nr.e"; _nrx=$?
_ofeq "newReturnT runs (exit / sentinel / RT END / parse failed)" "$_nrx $(grep -c '^NEWRETURNT SENTINEL' "$T/nr.e") $(grep -c '^RT END' "$T/nr.o") $(grep -c 'parse failed' "$T/nr.e")" "0 1 1 0"
_ofeq "newReturnT RP old road (control): the format goes on the 7 before it" "$(_nrv 'RP o')" "[     7 ] |"
_ofeq "newReturnT RT-1 old road (control): return 7 from a plain action" "$(_nrv 'RT-1 o')" "7 |"
_ofeq "newReturnT RT-2 old road (control): return mid-body, the print after never runs" "$(_nrv 'RT-2 o')" "3 |"
_ofeq "newReturnT RT-3 old road (control): return inside an if" "$(_nrv 'RT-3 o')" "4 |"
_ofeq "newReturnT RT-4 old road (control): return from two loops deep" "$(_nrv 'RT-4 o')" "1 |2 |3 |1 |22 |"
_ofeq "newReturnT RT-5 old road (CONTEXT, not intended): a bare return after rl = 4 hands back 4" "$(_nrv 'RT-5 o')" "4 |"
_ofeq "newReturnT RT-5f old road (CONTEXT, not intended): a bare return first hands back the keyword node, read 6" "$(_nrv 'RT-5f o')" "6 |"
_ofeq "newReturnT RT-5p old road (CONTEXT, not intended): a bare return after a print hands back the print's 1" "$(_nrv 'RT-5p o')" "6 |1 |"
_ofeq "newReturnT RT-6 old road (control): the caller's loop keeps running after a callee returns" "$(_nrv 'RT-6 o')" "1 |2 |3 |8 |"
_nrR="$(_nrv 'RP n')"
fdRow "newReturnT RP new road: the format applies to what follows" "$_nrR" "[ 7 ] |" "[ 7 ] |"
fdRow "newReturnT return refusals on the new road" "$(grep -c '^REFUSED return -- not built on the new road yet *$' "$T/nr.e")" "9" "0"
fdRow "newReturnT RT-1 new road: return 7 from a plain action (road / value)" "$_nrR $(_nrv 'RT-1 n')" "[ 7 ] | 55 |" "[ 7 ] | 7 |"
fdRow "newReturnT RT-2 new road: return mid-body, the print after never runs (road / value)" "$_nrR $(_nrv 'RT-2 n')" "[ 7 ] | 99 |55 |" "[ 7 ] | 3 |"
fdRow "newReturnT RT-3 new road: return inside an if (road / value)" "$_nrR $(_nrv 'RT-3 n')" "[ 7 ] | 99 |55 |" "[ 7 ] | 4 |"
fdRow "newReturnT RT-4 new road: return from two loops deep (road / value)" "$_nrR $(_nrv 'RT-4 n')" "[ 7 ] | 1 |2 |3 |1 |2 |3 |1 |2 |3 |99 |55 |" "[ 7 ] | 1 |2 |3 |1 |22 |"
fdRow "newReturnT RT-5 new road: a bare return hands back nothing, A3 (road / value)" "$_nrR $(_nrv 'RT-5 n')" "[ 7 ] | 55 |" "[ 7 ] | rx |"
fdRow "newReturnT RT-5f new road: a bare return first hands back nothing (road / value)" "$_nrR $(_nrv 'RT-5f n')" "[ 7 ] | 55 |" "[ 7 ] | rx |"
fdRow "newReturnT RT-5p new road: a bare return after a print hands back nothing (road / value)" "$_nrR $(_nrv 'RT-5p n')" "[ 7 ] | 6 |55 |" "[ 7 ] | 6 |rx |"
fdRow "newReturnT RT-6 new road: the caller's loop keeps running after a callee returns, A4 (road / value)" "$_nrR $(_nrv 'RT-6 n')" "[ 7 ] | 1 |2 |3 |8 |" "[ 7 ] | 1 |2 |3 |8 |"
#  UNDER jitter; (SEQ 521 R0, born red): the same file with `jitter;` after its builds. A compiled function returns i32 and
#  runAction boxes a count, so a new-road return of a non-count value reads 0 (docs/jitterWalkRecon.md, the docket; rides S4)
_nrK=$(grep -n '^nl\(New\|Old\)(' "$_nrF" | tail -1 | cut -d: -f1)
sed "${_nrK}a\\
jitter;
" "$_nrF" > "$T/nrj.k"
perl -e 'alarm 30; exec @ARGV' "$B" "$T/nrj.k" > "$T/nrj.o" 2> "$T/nrj.e"; _nrjx=$?
_nrjv () { awk -v k="RT $1" '$0 ~ /^RT / { on = ($0 == k" ") || ($0 == k); next } on && $0 !~ /^(stop: |Assign at end|Search list: | *$)/ { printf "%s|", $0 }' "$T/nrj.o"; }
_ofeq "newReturnT under jitter; runs (exit / sentinel)" "$_nrjx $(grep -c '^NEWRETURNT SENTINEL' "$T/nrj.e")" "0 1"
fdRow "newReturnT RT-5 new road under jitter; = its plain run" "$(_nrjv 'RT-5 n')" "0 |" "rx |"
fdRow "newReturnT RT-5f new road under jitter; = its plain run" "$(_nrjv 'RT-5f n')" "0 |" "rx |"
fdRow "newReturnT RT-5p new road under jitter; = its plain run" "$(_nrjv 'RT-5p n')" "6 |0 |" "6 |rx |"
else echo "  FAIL  newReturnT MISSING"; fail=1
fi
_nrS=$(ip newReturnSelfT)
if [ -f "$_nrS" ]; then
perl -e 'alarm 30; exec @ARGV' "$B" "$_nrS" > "$T/ns.o" 2> "$T/ns.e"; _nsx=$?
_nsv () { awk -v k="RT $1" '$0 ~ /^RT / { on = ($0 == k" ") || ($0 == k); next } on && $0 !~ /^(stop: |Assign at end|Search list: | *$)/ { printf "%s|", $0 }' "$T/ns.o"; }
_ofeq "newReturnSelfT runs (exit / sentinel / RT END / parse failed)" "$_nsx $(grep -c '^NEWRETURNSELFT SENTINEL' "$T/ns.e") $(grep -c '^RT END' "$T/ns.o") $(grep -c 'parse failed' "$T/ns.e")" "0 1 1 0"
_ofeq "newReturnSelfT RT-7 old road (control): a self-call returning at depth" "$(_nsv 'RT-7 o')" "0 |1 |2 |"
fdRow "newReturnSelfT RT-7 new road: a self-call returning at depth, each level its own (road / value)" "$(_nsv 'RP n') $(_nsv 'RT-7 n')" "[ 7 ] | r7b |r7b |55 |" "[ 7 ] | 0 |1 |2 |"
else echo "  FAIL  newReturnSelfT MISSING"; fail=1
fi
#  ⚑ S6, THE NEW ROAD'S CALL (SEQ 540 R0, R1, 2026-11-06). PRE-REGISTERED ON TRUNK BEFORE THE BUILD. Handing a call over already gives the
#  right value, so the twin rows are green today and only the witness discriminates: `=== jitter calls: <action> self S inlined I handed H ===`,
#  one line per compile (H4). Today no such line exists. A shape the walk cannot compile is handed over by name and counted.
_clF=$(ip newJitCallT)
if [ -f "$_clF" ]; then
_clK=$(grep -n '^nl\(New\|Old\)(' "$_clF" | tail -1 | cut -d: -f1)
sed "${_clK}a\\
jitter;
" "$_clF" > "$T/cl.k"
perl -e 'alarm 30; exec @ARGV' "$B" "$_clF" > "$T/cl.o" 2> "$T/cl.e"; _clx=$?
rm -f "$T/cl.w"; INCANT_JITTER_ERR="$T/cl.w" perl -e 'alarm 30; exec @ARGV' "$B" "$T/cl.k" > "$T/clj.o" 2> "$T/clj.e"; _cljx=$?
_clv () { grep -v '^stop: \|^Search list: \|^Assign at end\|^=== \|^ *$' "$1" | tr '\n' '|'; }
_ofeq "newJitCallT twin (no jitter): exit, sentinel" "$_clx $(grep -c '^NEWJITCALL SENTINEL' "$T/cl.o")" "0 1"
_ofeq "newJitCallT twin holds the shapes: a string, a number, a callee's return riding up, a refusal ending the callee only" "$(_clv "$T/cl.o" | grep -c 'CL cC |r |s |s |CL cD |r |1.5 |1.5 |.*CL t7 |after r |.*CL h1 |7 |')" "1"
_ofeq "newJitCallT under jitter;: exit, sentinel" "$_cljx $(grep -c '^NEWJITCALL SENTINEL' "$T/clj.o")" "0 1"
_ofeq "newJitCallT under jitter; = the twin, every shape" "$(_clv "$T/clj.o")" "$(_clv "$T/cl.o")"
_ofeq "newJitCallT under jitter; refuses by name once per refusing call, as the twin" "$(grep -c '^REFUSED hz' "$T/clj.e")" "$(grep -c '^REFUSED hz' "$T/cl.e")"
fdRow "newJitCallT the self-call: native above 0 for the call statements" "$(grep -h '^=== jitter calls: c[A-H] ' "$T/cl.w" 2>/dev/null | awk '{printf "%s %s %s %s;", $4, $6, $8, $10}')" "" "cA 1 0 0;cB 1 0 0;cC 1 0 0;cD 1 0 0;cE 1 0 0;cF 1 0 0;cG 1 0 0;cH 1 0 0;"
fdRow "newJitCallT the callee chain: inlined, a return riding up, handed over by name where the walk cannot" "$(grep -h '^=== jitter calls: [thm]' "$T/cl.w" 2>/dev/null | awk '{printf "%s %s %s %s;", $4, $6, $8, $10}')" "" "t1 0 1 0;t2 0 1 0;t3 0 1 0;t4 0 1 0;t5 0 1 0;t6 0 2 0;t7 0 0 1;t8 0 1 0;t9 0 1 0;t10 0 2 0;t11 0 0 1;t13 0 1 0;t14 0 1 0;t15 0 1 0;t16 0 2 0;t18 0 1 0;h1 0 2 0;ma 1 1 0;t12 0 0 1;"
fdRow "newJitCallT NOT JITTABLE names: only a local the build cannot see written" "$(cat "$T/clj.e" "$T/cl.w" 2>/dev/null | grep -o 'NOT JITTABLE -- [a-zA-Z0-9]*.s local' | sed 's/NOT JITTABLE -- //; s/.s local//' | sort -u | tr '\n' ' ')" "cA cB cC cD cE cG h1 h2 k7 k9 ma mb t1 t10 t11 t12 t2 t3 t4 t5 t6 t7 " "cA cG k7 k9 "
#  newReturnT's old-road RT-5f and RT-5p differ under jitter; (0 where plain reads 6 and 1), so the row is its new-road labels only; the old road is not S6's
_nrjN () { awk '/^RT /{ on = ($0 ~ / n *$/); if(on) printf "%s|", $0; next } on && $0 !~ /^(stop: |Assign at end|Search list: |=== | *$)/ { printf "%s|", $0 }' "$1"; }
_ofeq "S6 newReturnT's new-road rows under jitter; = plain" "$(_nrjN "$T/nrj.o")" "$(_nrjN "$T/nr.o")"
sed "$(grep -n '^nl\(New\|Old\)(' "$(ip newReturnSelfT)" | tail -1 | cut -d: -f1)a\\
jitter;
" "$(ip newReturnSelfT)" > "$T/nsj.k"
rm -f "$T/nsj.w"; INCANT_JITTER_ERR="$T/nsj.w" perl -e 'alarm 30; exec @ARGV' "$B" "$T/nsj.k" > "$T/nsj.o" 2> "$T/nsj.e"; _nsjx=$?
_ofeq "S6 newReturnSelfT under jitter; = plain" "$(_clv "$T/nsj.o") x$_nsjx" "$(_clv "$T/ns.o") x$_nsx"
fdRow "S6 newReturnSelfT rt7n's self-call is native" "$(grep -h '^=== jitter calls: rt7n' "$T/nsj.w" 2>/dev/null | awk '{printf "%s %s %s %s;", $4, $6, $8, $10}')" "" "rt7n 1 0 0;"
else echo "  FAIL  newJitCallT MISSING"; fail=1
fi
#  ⚑ newCallBindT -- SEQ 510 (Tony, 2026-11-02): every new-road call took the callee of the LAST call built -- INVOKEr
#  returned its own local `instruct` by identity, one node for every call. PRE-REGISTERED ON TRUNK, born red. ONE process on
#  purpose (the defect is cross-talk between builds); the build order is part of the test, c5 (pz, 7) last. Every n row is
#  prefixed with RP n, and the file asserts no `parse failed` (CC-6's silent fallback to the old road).
_cbF=$(ip newCallBindT)
_cbv () { awk -v k="CB $1" '$0 ~ /^CB / { on = ($0 == k" ") || ($0 == k); next } on && $0 !~ /^(stop: |Assign at end|Search list: | *$)/ { printf "%s|", $0 }' "$T/cb.o"; }
if [ -f "$_cbF" ]; then
perl -e 'alarm 30; exec @ARGV' "$B" "$_cbF" > "$T/cb.o" 2> "$T/cb.e"; _cbx=$?
_ofeq "newCallBindT runs (exit / sentinel / CB END / parse failed)" "$_cbx $(grep -c '^NEWCALLBINDT SENTINEL' "$T/cb.e") $(grep -c '^CB END' "$T/cb.o") $(grep -c 'parse failed' "$T/cb.e")" "0 1 1 0"
_ofeq "newCallBindT RP old road (control)" "$(_cbv 'RP o')" "[     7 ] |"
_ofeq "newCallBindT CB-1 old road (control): two callees, built in either order" "$(_cbv 'CB-1 o')" "9 |8 |8 |9 |"
_ofeq "newCallBindT CB-2 old road (control): a self-call built before unrelated calls" "$(_cbv 'CB-2 o')" "0 |1 |2 |"
_ofeq "newCallBindT CB-3 old road (control): one body, two different calls" "$(_cbv 'CB-3 o')" "9 |8 |"
_ofeq "newCallBindT CB-4 old road (control): a call in a loop body, run twice" "$(_cbv 'CB-4 o')" "9 |9 |9 |9 |9 |9 |"
_ofeq "newCallBindT CB-5 old road (control): the last call built" "$(_cbv 'CB-5 o')" "7 |"
_cbR="$(_cbv 'RP n')"
fdRow "newCallBindT BUILD: nothing prints while the actions are built" "$(_cbv 'BUILD')" "9 |8 |8 |9 |9 |8 |9 |7 |" ""
fdRow "newCallBindT RP new road" "$_cbR" "[ 7 ] |" "[ 7 ] |"
fdRow "newCallBindT CB-1 new road: two callees, built in either order (road / value)" "$_cbR $(_cbv 'CB-1 n')" "[ 7 ] | " "[ 7 ] | 9 |8 |8 |9 |"
fdRow "newCallBindT CB-2 new road: a self-call built before unrelated calls (road / value)" "$_cbR $(_cbv 'CB-2 n')" "[ 7 ] | 7 |2 |" "[ 7 ] | 0 |1 |2 |"
fdRow "newCallBindT CB-3 new road: one body, two different calls (road / value)" "$_cbR $(_cbv 'CB-3 n')" "[ 7 ] | " "[ 7 ] | 9 |8 |"
fdRow "newCallBindT CB-4 new road: a call in a loop body, run twice (road / value)" "$_cbR $(_cbv 'CB-4 n')" "[ 7 ] | " "[ 7 ] | 9 |9 |9 |9 |9 |9 |"
fdRow "newCallBindT CB-5 new road: the last call built (road / value)" "$_cbR $(_cbv 'CB-5 n')" "[ 7 ] | " "[ 7 ] | 7 |"
else echo "  FAIL  newCallBindT MISSING"; fail=1
fi
#  ⚑ codeBraceT -- SEQ 512 (Tony, 2026-11-02): aCTionCodE captured a code={ } body to the FIRST }, so a } in a string, a
#  braced block or a comment ended it and the parse abandoned the file. PRE-REGISTERED ON TRUNK, born red. One process,
#  each row its own define with a stderr sentinel after it; BC-3 is the control (a { in a string never broke).
_bcF=$(ip codeBraceT)
_bcv () { awk -v k="BC $1" '$0 ~ /^BC / { on = ($0 == k" ") || ($0 == k); next } on && $0 !~ /^(stop: |Search list: | *$)/ { printf "%s|", $0 }' "$T/bc.o"; }
if [ -f "$_bcF" ]; then
perl -e 'alarm 30; exec @ARGV' "$B" "$_bcF" > "$T/bc.o" 2> "$T/bc.e"; _bcx=$?
_ofeq "codeBraceT runs (exit)" "$_bcx" "0"
_ofeq "codeBraceT BC-3 (control): a { in a string (sentinel / value)" "$(grep -c '^BC SENTINEL BC-3' "$T/bc.e") $(_bcv 'BC-3')" "1 { |7 |"
#  BIC, BC-2 RE-PINNED (intended, Tony, SEQ 512 amendment): a block brace in an action body is a USER ERROR -- refused by
#  name, the definition removed, the define's other members and the file run on. Was: the braced arm runs
fdRow "codeBraceT BIC braceInCode: the braced action refused and removed, bcFirst still prints 3 (sentinel / value)" "$(grep -c '^BC SENTINEL BIC' "$T/bc.e") $(_bcv 'BIC')" "0 " "1 3 |"
fdRow "codeBraceT BC-1 a } in a quoted string (sentinel / value)" "$(grep -c '^BC SENTINEL BC-1' "$T/bc.e") $(_bcv 'BC-1')" "0 " "1 } |7 |"
fdRow "codeBraceT BC-2 a braced nested block: refused by name, nothing printed, sentinel present (sentinel / value)" "$(grep -c '^BC SENTINEL BC-2' "$T/bc.e") $(_bcv 'BC-2')" "0 " "1 "
fdRow "codeBraceT the block-brace refusals, by name, and the definitions removed (BIC's bcBad, BC-2's bc2)" "$(grep -c '^REFUSED { -- a block brace in an action body; use indentation$' "$T/bc.e") $(grep -c '^REMOVED bcBad from CodeBraceBIC' "$T/bc.e") $(grep -c '^REMOVED bc2 from CodeBrace2' "$T/bc.e")" "0 0 0" "2 1 1"
#  BC-4 (Tony, SEQ 512 correction): the scan steps over comments as it steps over strings -- KANT-40 closes on this row
fdRow "codeBraceT BC-4 a } in a // comment, balanced then lone: works (sentinel / value)" "$(grep -c '^BC SENTINEL BC-4' "$T/bc.e") $(_bcv 'BC-4')" "0 " "1 6 |8 |"
fdRow "codeBraceT reaches its end (BC END / sentinel)" "$(grep -c '^BC END' "$T/bc.o") $(grep -c '^CODEBRACET SENTINEL' "$T/bc.e")" "0 0" "1 1"
#  ⚑ undefinedCall (SEQ 689): bcBad() and bc2() call definitions the boundary removed, so each REFUSES BY NAME, once.
_ofeq "codeBraceT bcBad() and bc2() after their removal refuse by name (bcBad / bc2)" "$(grep -c '^REFUSED bcBad -- a call to a name with nothing to call' "$T/bc.e") $(grep -c '^REFUSED bc2 -- a call to a name with nothing to call' "$T/bc.e")" "1 1"
else echo "  FAIL  codeBraceT MISSING"; fail=1
fi


#  ============================================================================
#  ⚠ argWriteT -- A PRE-FLIP INSTRUMENT, GREEN NOW SO IT CAN GO RED LATER.
#  Added 2026-08-30 with the bind-by-body build plan (docs/wrapperPlan.md (retired 2026-11-11, git 2144dde6) §4).
#
#  A write through an action's argument REACHES THE CALLER'S FIELD today -- R2
#  reads 5. That is delivered by the AUTO-UNWRAP, which the migration removes:
#  plain `=` carries no assign flag, so runOP's !op.isAssign arm is true and the
#  target is unwrapped to the caller. Retire the unwrap without the wrapper and
#  the write silently stops arriving -- no error, no crash, NO K-ROW MOTION.
#  The fleet had nothing that would notice. Now it does.
#
#  R3 is the anti-vacuity sibling and is not decoration: a run where writes leak
#  everywhere, or where every field happens to read 5, passes R2 and means
#  nothing. Asserted by VALUE per H4, never by absence of an error.
run1 argWriteT "$T/aw"; check "argWriteT runs" 0 $?
if grep -q "ARGWRITE SENTINEL" "$T/aw"; then
    echo "  ok    argWriteT sentinel (no truncation)"; green=$((green+1))
else
    echo "  FAIL  argWriteT sentinel MISSING -- run truncated, rows above uninterpretable"; fail=1
fi
for _r in "R1 read through the argument       7" \
          "R2 caller after write through arg  5" \
          "R3 untouched sibling               7" \
          "R4 read a GROUP-carrying caller    99"; do
    if grep -qF "$_r" "$T/aw"; then
        echo "  ok    argWriteT ${_r%% *} (write through an argument reaches the caller)"; green=$((green+1))
    else
        echo "  FAIL  argWriteT ${_r%% *} -- wanted: $_r"; fail=1
    fi
done

#  ============================================================================
#  ⚠ argBindT / argRoundT / argRoundJ -- THE ARGUMENT BINDING (Tony's VERDICT
#  BUY, 2026-09-05). designDocs ArgBinding is the ruling; these are its rows.
#
#  argBindT asserts the two halves that pull in opposite directions. A WRITE
#  through the argument LANDS (B2, 5 -- moved from 7); a REBIND of the binding
#  is REFUSED so the caller is UNMOVED (B4/B5, still 5). ⚠ B2 IS WHAT MAKES B4
#  NON-VACUOUS: without a preceding write that moved the value, "unmoved" is
#  satisfied by a run in which nothing whatever happened.
#
#  The two refusal lines are asserted BY PRESENCE WITH VALUE (H4), naming the
#  operator. A row that only checked "the caller did not move" would go green
#  the day the refusal is deleted and the rebind silently does nothing -- and
#  that is not hypothetical: B's own H7 negative control measured it. Gate
#  removed, B4/B5 read 41, `argument := x` SILENTLY REPOINTS THE CALLER'S FIELD.
run1 argBindT "$T/abt"; check "argBindT runs" 0 $?
sentinel "argBindT sentinel (no truncation)" "$T/abt" "ARGBIND SENTINEL"
for _b in "B1 read through the argument        7" \
          "B2 caller after \`argument = 5\`      5" \
          "B3 untouched sibling                7" \
          "B4 caller after \`argument := x\`     5" \
          "B6 the rebind target itself         41"; do
    if grep -qF "$_b" "$T/abt"; then
        echo "  ok    argBindT ${_b%% *} -- PINNED BY VALUE"; green=$((green+1))
    else
        echo "  FAIL  argBindT ${_b%% *} -- wanted: $_b"; fail=1
    fi
done
#  SEQ 597: <- retired as an operator; its refusal row retired by mapping to the := row below and to arrowRetiredT AR-6
for _o in ':='; do
#  ⚠ RE-PINNED 2026-09-05 to refuse()'s uniform line. Same refusal, same two
#  operators, same presence-with-value discipline -- only the spelling moved
#  into the one funnel.
    if grep -qF "\`$_o\` on argument -- argument is a BINDING" "$T/abt"; then
        echo "  ok    argBindT '$_o' refusal NAMED (presence-with-value, not absence)"; green=$((green+1))
    else
        echo "  FAIL  argBindT '$_o' refusal missing -- the guard stopped naming itself"; fail=1
    fi
done

#  ⚠ noPrintFrameT -- FLAGGING AN ACTION LOCAL `noPrint` DURING THE BODY SHIFTS
#  THE NEXT ACTIVATION'S FRAME RESTORE BY ONE SLOT. saveLocalFields
#  (GroupActions.rtn:1196) walks FORWARD and pushes; restoreLocalFields (:747)
#  walks BACKWARD and pops; the pairing is positional and `noPrint` is IN THE
#  FILTER. So a flag the body sets between the two walks drops that field from
#  the restore set only, and every field below it gets the wrong body back --
#  tag included, because `*groupBody = *body` copies the struct.
#
#  The two arms differ by ONE statement, `npM2 :. noPrinT;`. Rows 1-2 are the
#  control and they are NOT decoration: they are what says the shift is the
#  flag and not the minting, and N2 is the anti-vacuity sibling that fails if
#  a second activation stops binding its argument at all.
#
#  ⚠ N4 GRADUATED 2026-09-06 (H6). It was born pinned RED against the correct
#  answer while the shift was live; the identity pairing + frame floor fixed
#  it in the same session and it is now an ordinary value pin. Row 3 is clean
#  on BOTH arms because the flag is not set until the first body has already
#  run, which is what makes row 4 the discriminator.
#
#  Found 2026-09-06 under IncantForms/WorkingOn/parser, where generateParse's
#  `codeCopy :. noPrinT;` shifted `argument` onto `conjunct` and every call
#  after the first refused inside setParse.
run1 noPrintFrameT "$T/npf"; check "noPrintFrameT runs" 0 $?
sentinel "noPrintFrameT sentinel (no truncation)" "$T/npf" "NOPRINTFRAME SENTINEL"
for _n in "N 1 control  arg  npAlpha local1  npC1" \
          "N 2 control  arg  npBeta local1  npC1" \
          "N 3 treated  arg  npAlpha local1  npM1" \
          "N 4 treated  arg  npBeta local1  npM1"; do
    if grep -qF "$_n" "$T/npf"; then
        echo "  ok    noPrintFrameT row ${_n:2:1} -- PINNED BY VALUE"; green=$((green+1))
    else
        echo "  FAIL  noPrintFrameT row ${_n:2:1} -- wanted: $_n"; fail=1
    fi
done

#  argRoundT -- A->B->A, a LOCAL and an ARGUMENT each carried across the nested
#  call. The intervening arB is passed 41 and every arA is passed 7, ON PURPOSE:
#  had both been 7, a channel that handed every callee the same node would print
#  7 three times and pass. INTERPRETED ARM ONLY -- the JIT arm is argRoundJ.
run1 argRoundT "$T/art"; check "argRoundT runs" 0 $?
sentinel "argRoundT sentinel (no truncation)" "$T/art" "ARGROUND SENTINEL"
#  ⚠ THESE THREE ROWS ARE THE RECURSION-BOUND WITNESS, and 2026-09-06 is when
#  they earned that name. The frame-floor stroke landed an identity-keyed
#  restore whose first cut had NO per-activation bound: the innermost return
#  drained every frame below it, and depths 2 and 1 came back as TAG ECHOES
#  (`argument = argument local = arMine`, bear-trap #26's signature for "no
#  data") while depth 3 stayed correct. These rows caught it. The pins were
#  already by-value and needed no change.
#  ⚠ WHAT DID GO WRONG IS WORTH THE LINE: the same fixture was checked ad hoc
#  ON ITS EXIT STATUS, read as exit 0, and used to declare the recursion
#  hypothesis FALSIFIED -- which sent the hunt away from the real cause for a
#  round. argRoundT exits 0 with every row wrong. NEVER grade a value fixture
#  on its exit code; that is the third corollary in CLAUDE.md's testing block,
#  and this is it walked into head-first.
for _a in "A depth 3 sees argument = 7 local = 3" \
          "A depth 2 sees argument = 7 local = 2" \
          "A depth 1 sees argument = 7 local = 1"; do
    if grep -qF "$_a" "$T/art"; then
        echo "  ok    argRoundT ${_a%% sees*} -- own argument AND own local -- PINNED BY VALUE"; green=$((green+1))
    else
        echo "  FAIL  argRoundT ${_a%% sees*} -- wanted: $_a"; fail=1
    fi
done

#  ============================================================================
#  ⚠ argRetiredT -- A DECLARED `argument` REFUSES BY NAME AND IS NOT INSTALLED.
#  Tony's ruling 2026-09-05: a refusal is terminal for THE UNIT THAT RAISED IT.
#  At run time that unit is the activation; AT DEFINE TIME IT IS THE DEFINITION.
#
#  ⚠ THE `AR AFTER` ROW IS THE ONE THAT COSTS SOMETHING TO GET WRONG, and it is
#  here because getting it wrong was measured. A first attempt armed WITHOUT
#  clearing at the definition boundary, so the first declared `argument` in a
#  file killed EVERY LATER DEFINITION IN IT -- fleet 171 -> 107. This row is
#  what would have caught it, and it is why the boundary clear is not optional.
#
#  ⚠ `AR BAD` IS AN ABSENCE and does not stand alone (H4). It is read only with
#  the sentinel and its two neighbours: sentinel present plus BEFORE and AFTER
#  present means the run COMPLETED and BAD was SKIPPED. Sentinel absent would
#  mean the run DIED, which is a different fact. Without the pairing this passes
#  on any truncated run.
run1 argRetiredT "$T/art2"; check "argRetiredT runs" 0 $?
sentinel "argRetiredT sentinel (no truncation)" "$T/art2" "ARGRETIRED SENTINEL"
if grep -q "REFUSED arBad -- a declared .argument. attribute is retired" "$T/art2"; then
    echo "  ok    argRetiredT the retired spelling REFUSES BY NAME, with the respell"; green=$((green+1))
else
    echo "  FAIL  argRetiredT the refusal is gone or stopped naming the respell"; fail=1
fi
#  ⚠ THE BOUNDARY'S OWN VOICE, 2026-09-17 (Tony's ruling). Until today aCTionDefinE's
#  refusalBoundary deleted a definition in PERFECT SILENCE and the only symptom was
#  that nothing later could find the field. It now names what it removes WHEN it
#  removes it, and this is the row that pins the message. The pairing with the
#  REFUSED row above is guaranteed rather than hoped for: refuse() is the SOLE writer
#  of ruler.refused, so this line cannot print without that one above it.
if grep -q "REMOVED arBad from ArgRetired -- a refusal fired while it was being defined" "$T/art2"; then
    echo "  ok    argRetiredT THE BOUNDARY NAMES WHAT IT REMOVES -- arBad, by name, from its registry"; green=$((green+1))
else
    echo "  FAIL  argRetiredT the boundary removed arBad SILENTLY. Actual:"
    grep -F "REMOVED" "$T/art2" | sed 's/^/          /'; fail=1
fi
#  ⚑ undefinedCall (SEQ 689): the later arBad() calls a definition the boundary removed, so it now REFUSES BY NAME -- once.
_ofeq "argRetiredT arBad() after its removal refuses by name (a call to a name with nothing to call), once" "$(grep -c '^REFUSED arBad -- a call to a name with nothing to call' "$T/art2")" "1"
for _n in BEFORE AFTER; do
    if grep -q "^AR $_n ran" "$T/art2"; then
        echo "  ok    argRetiredT AR $_n ran -- the definition $_n a refusal is unharmed"; green=$((green+1))
    else
        echo "  FAIL  argRetiredT AR $_n did NOT run -- the refusal escaped its definition"; fail=1
    fi
done
if grep -q "ARGRETIRED SENTINEL" "$T/art2" && grep -q "^AR AFTER ran" "$T/art2" && ! grep -q "^AR BAD ran" "$T/art2"; then
    echo "  ok    argRetiredT the REFUSED definition was NOT installed"; green=$((green+1))
elif grep -q "^AR BAD ran" "$T/art2"; then
    echo "  FAIL  argRetiredT the refused definition WAS installed and ran"; fail=1
else
    echo "  FAIL  argRetiredT truncated -- AR BAD's absence asserts nothing"; fail=1
fi

#  ============================================================================
#  ⚠ acceptStartT -- THE ACCEPTANCE LINE. UN-PARKED 2026-09-05 (rule H6).
#  Parked since 2026-08-30 with "un-parks at the flip", because the answer it
#  would be measured against had not been chosen. The flip has landed and B has
#  discharged it, so parking it further is what turns a parked item into a
#  forgotten one -- which is the failure the WOKE alarm exists to prevent.
#
#  THE CRITERION IS THE FIXTURE'S OWN, unchanged since it was written:
#      LEGACY   the argument is a CARRIER -- its groupBody DIFFERS from the caller's
#      FLIPPED  the argument IS the caller's storage -- groupBody IDENTICAL
#  It used to print `asSubject` and `argument` over TWO bodies. It now prints
#  the caller's tag twice over ONE.
#
#  ⚠ THE TWO BODIES ARE COMPARED TO EACH OTHER, NEVER TO A PINNED ADDRESS
#  (rule H3). Addresses move every run for reasons that say nothing about
#  whether the answer is right; a golden diff here would cry wolf daily and be
#  regenerated green, which is not a target.
#  ⚠ ANTI-VACUITY: the row demands exactly TWO BODY lines and a non-empty body
#  value. Two absent lines compare equal, and "equal" over nothing is precisely
#  what a fixture that stopped printing would report.
run1 acceptStartT "$T/acc"; check "acceptStartT runs" 0 $?
sentinel "acceptStartT sentinel (no truncation)" "$T/acc" "ACCEPT SENTINEL"
_accn=$(grep -c '^BODY ' "$T/acc")
_acc1=$(grep '^BODY ' "$T/acc" | sed -n '1s/.*groupBody=//p')
_acc2=$(grep '^BODY ' "$T/acc" | sed -n '2s/.*groupBody=//p')
if [ "$_accn" != 2 ] || [ -z "$_acc1" ]; then
    echo "  FAIL  acceptStartT VACUITY: $_accn BODY line(s), body '$_acc1' -- the fixture stopped reporting, so the comparison below asserts nothing"; fail=1
elif [ "$_acc1" = "$_acc2" ]; then
    echo "  ok    acceptStartT THE ACCEPTANCE LINE: callee and caller share ONE body ($_acc1)"; green=$((green+1))
else
    echo "  FAIL  acceptStartT THE ACCEPTANCE LINE FAILS -- the callee is on a DIFFERENT body"
    echo "          caller $_acc1"
    echo "          callee $_acc2   (a CARRIER; see designDocs ProblemRecords carrierNodeCarrier)"
    fail=1
fi

#  ⚠ argJitT -- THE JITTED ARGUMENT READ, ON THE INLINED ROAD.
#  PROMOTED 2026-09-05 BECAUSE ITS ABSENCE COST A SILENT REGRESSION THAT DAY.
#  Until it existed NO fixture in the tree read an action's `argument` under the
#  JIT -- every jit fixture reads globals. Item 3 moved the argument bind out of
#  runAction's jitting arm, the inlined road stopped reading the passed field
#  and answered 0, and THE FLEET STAYED AT 179 GREEN through it. Found by hand.
#
#  ⚠ AND argRoundJ COULD NOT HAVE CAUGHT IT, which is the sharper half: that row
#  is pinned RED on jitArgBake, so a second, unrelated JIT defect landing
#  underneath it changes nothing anyone can see. A red row absorbs new breakage
#  silently. THIS is the green row that could not.
#
#  8 then 22 -- different ANSWERS, not merely different inputs, so a folded
#  constant cannot satisfy both. Oracle LAST (bear-trap #25): testing() routes
#  on isCoded and an interpreted run consumes it.
run1 argJitT "$T/ajt"; check "argJitT runs" 0 $?
sentinel "argJitT sentinel (no truncation)" "$T/ajt" "ARGJIT SENTINEL"
for _j in "AJ fire 1 result: ajOut = 8" \
          "AJ fire 2 result: ajOut = 22" \
          "AJ interpreted  : ajOut = 14"; do
    if grep -qF "$_j" "$T/ajt"; then
        echo "  ok    argJitT ${_j%%:*} -- jitted body reads the PASSED FIELD -- PINNED BY VALUE"; green=$((green+1))
    else
        echo "  FAIL  argJitT ${_j%%:*} -- wanted: $_j"; fail=1
    fi
done

#  ⚠ assignRoadT -- THE TWO = ROADS AGREE WITH A HOLDER ON THE RIGHT (SEQ 295 R2).
#  Tony's ruling, 2026-10-04: = with a holder on the right carries its group across
#  (setContent sets the target's data to the argument's data); star reads through it.
#  The jitted `=` with a node on the right goes through jitAssignNodeRT, which until
#  this stroke refused a holder through assignFieldCore -- born RED: AR-J read 0 and
#  stderr carried "ERROR = on arOut -- holds a group; say *", while AR-I read ARV.
#  H7: jitAssignNodeRT's old body (the assignFieldCore call) put back -> AR-J red.
run1 assignRoadT "$T/art"; check "assignRoadT runs" 0 $?
sentinel "assignRoadT sentinel (no truncation)" "$T/art" "ASSIGNROAD SENTINEL"
for _j in "=== jitRunAction: entering on arDrive ===" \
          "=== jitDegrade count = 0 ===" \
          "AR-J jitted      : *arOut = ARV" \
          "AR-I interpreted : *arOut = ARV"; do
    if grep -qF "$_j" "$T/art"; then
        echo "  ok    assignRoadT ${_j} -- PINNED BY VALUE"; green=$((green+1))
    else
        echo "  FAIL  assignRoadT -- wanted: $_j"; fail=1
    fi
done

#  ⚠ fieldSetT -- `x.name = v` WRITES THE FIELD (SEQ 295 R3, branch groupFieldSetter).
#  One setter, setGroupField, keyed by groupField number and taking a value; `:.` hands
#  it 1, opAssign hands it v when its target is opDot's copy (marked isAccessorProduct).
#  FS-1/FS-2 are 7-then-0 on lastIndent (the dispatch's processingCodE cannot be driven:
#  setting it stops aCTionXpress running expressions -- see the fixture). FS-4 clears what
#  FS-3 set; FS-5/FS-6 are its non-zero sibling. FS-7: no write case, refused by name.
#  H7: opAssign's accessorWrite line removed -> FS-1, FS-4, FS-6 red.
run1 fieldSetT "$T/fst"; check "fieldSetT runs" 0 $?
sentinel "fieldSetT sentinel (no truncation)" "$T/fst" "FIELDSET SENTINEL"
for _j in "FS-1 lastIndenT = 7       ->  7" \
          "FS-2 lastIndenT = 0       ->  0" \
          "FS-3 :. noPrinT           ->  1" \
          "FS-4 noPrinT = 0 clears   ->  0" \
          "FS-5 fsW noPrinT before   ->  0" \
          "FS-6 noPrinT = 1 sets     ->  1" \
          "FS-7 taG = zz, read back  ->  fsX" \
          "opAssign: \`.taG\` has no write case -- the field is unchanged"; do
    if grep -qF "$_j" "$T/fst"; then
        echo "  ok    fieldSetT ${_j} -- PINNED BY VALUE"; green=$((green+1))
    else
        echo "  FAIL  fieldSetT -- wanted: $_j"; fail=1
    fi
done

#  ⚠ jitDotAssignT -- A JITTED `x.name = v` WRITES THE FIELD (SEQ 297 R0). Promoted from
#  Clod's fixit jitDotAssign, which retires by mapping: its jitted line -> JD-1, its
#  interpreted line -> JD-O. Born red as that fixit (jitted 0, interpreted 1, degrade 0):
#  the left dot left gJitLastIsNode raised and the store took the node branch. JD-1/JD-2
#  are a 0->1 / 1->0 pair; JD-3/JD-4 carry a value (7 then 0) on lastIndent.
#  H7: jitEmitAssign's dotTarget branch disabled -> JD-1 0, JD-2 1, JD-3 0.
run1 jitDotAssignT "$T/jda"; check "jitDotAssignT runs" 0 $?
sentinel "jitDotAssignT sentinel (no truncation)" "$T/jda" "JITDOTASSIGN SENTINEL"
for _j in "=== jitRunAction: entering on jdDrive ===" \
          "=== jitDegrade count = 0 ===" \
          "JD-2 before, set by :.   ->  1" \
          "JD-3 jitted lastIndenT = 7 ->  7" \
          "JD-4 jitted lastIndenT = 0 ->  0" \
          "JD-1 jitted noPrinT = 1     ->  1" \
          "JD-2 jitted noPrinT = 0     ->  0" \
          "JD-O interpreted noPrinT = 1 ->  1"; do
    if grep -qF "$_j" "$T/jda"; then
        echo "  ok    jitDotAssignT ${_j} -- PINNED BY VALUE"; green=$((green+1))
    else
        echo "  FAIL  jitDotAssignT -- wanted: $_j"; fail=1
    fi
done

#  ⚠ compileFloorT -- processingCode IS A MARK ON THE COMPILE'S FLOOR (SEQ 297 R1/R2).
#  CF-0..CF-2: a failed compile leaves nothing set and a later expression runs -- GREEN on
#  trunk too (measured before the change: processCode restored the global on both arms).
#  CF-3/CF-4 + the refusal line: processingCodE is a READ of the nearest floor and a kant write
#  refuses by name -- BORN RED on trunk, where the write set the global and silenced the rest
#  of the file (no CF-3, no CF-4, no sentinel).
run1 compileFloorT "$T/cft"; check "compileFloorT runs" 0 $?
sentinel "compileFloorT sentinel (no truncation)" "$T/cft" "COMPILEFLOOR SENTINEL"
for _j in "CF-0 processingCodE after a good compile   ->  0" \
          "CF-1 processingCodE after a failed compile ->  0" \
          "CF-2 an expression after the failed compile runs ->  9" \
          "REFUSED cfP -- processingCodE is read-only" \
          "CF-3 processingCodE after a kant write      ->  0" \
          "CF-4 an expression after the write runs   ->  4"; do
    if grep -qF "$_j" "$T/cft"; then
        echo "  ok    compileFloorT ${_j} -- PINNED BY VALUE"; green=$((green+1))
    else
        echo "  FAIL  compileFloorT -- wanted: $_j"; fail=1
    fi
done
#  H7 (the floor never marked): compiled bodies RUN while compiling, so CF-2 prints twice and the
#  fleet falls 942 -> 555 green. This row is the fixture's own witness of it.
_n=$(grep -c "CF-2 an expression after the failed compile runs" "$T/cft")
if [ "$_n" = "1" ]; then echo "  ok    compileFloorT CF-2 printed once (no body ran while compiling) = $_n"; green=$((green+1))
else echo "  FAIL  compileFloorT CF-2 printed $_n times, want 1 -- a body ran while it was being compiled"; fail=1; fi

#  ⚠ leafLabelT -- A NEW-ROAD LEAF'S LABEL BY VALUE: its tag and the span it covers (SEQ 302 R1; 1.2f leans on it).
#  The labelled literals lp kw rp are new-road parseString leaves; LlWord (a repeated set) is a new-road parseSet leaf
#  since SEQ 454 and is a SUBJECT row of its own (SEQ 455 R1). THE CONTROL IS THE OLD-ROAD RUN of the same fixture (no
#  generated method yet). H7 (leaves hand the exit no label), this fixture alone under an alarm: lp, kw, rp AND LlWord
#  vanish from the new-road tree, the old-road row does not move -- a wrong value, not a crash.
run1 leafLabelT "$T/llt"; check "leafLabelT runs" 0 $?
sentinel "leafLabelT sentinel (no truncation)" "$T/llt" "LEAFLABEL SENTINEL"
_lo=$(awk '/^--- OLD ROAD/{f=1} /^--- NEW ROAD/{f=0} f&&/^SPAN/' "$T/llt" | tr '\n' '|')
_ln=$(awk '/^--- NEW ROAD/{f=1} f&&/^SPAN/' "$T/llt" | tr '\n' '|')
_lnw=$(awk '/^--- NEW ROAD/{f=1} f&&/^SPAN 2 LlWord /' "$T/llt" | tr '\n' '|')
_lw1="SPAN 1 LlOUT (none)|SPAN 2 lp [(]|SPAN 2 kw [let]|SPAN 2 LlWord [abc]|SPAN 2 rp [)]|"
_lw2="SPAN 1 LlOUT (none)|SPAN 2 lp [(]|SPAN 2 kw [let]|SPAN 2 LlWord [xyzw]|SPAN 2 rp [)]|"
if [ "$_lo" = "$_lw1" ]; then echo "  ok    leafLabelT old road: lp [(] kw [let] LlWord [abc] rp [)]"; green=$((green+1))
else echo "  FAIL  leafLabelT old road read [$_lo], want [$_lw1]"; fail=1; fi
if [ "$_ln" = "$_lw1$_lw2" ]; then echo "  ok    leafLabelT new road: the literal leaves lp kw rp carry their tags and spans -- BY VALUE"; green=$((green+1))
else echo "  FAIL  leafLabelT new road read [$_ln], want [$_lw1$_lw2]"; fail=1; fi
if [ "$_lnw" = "SPAN 2 LlWord [abc]|SPAN 2 LlWord [xyzw]|" ]; then echo "  ok    leafLabelT new road: LlWord, a repeated-set parseSet leaf, carries its tag and span -- BY VALUE (SEQ 455 R1)"; green=$((green+1))
else echo "  FAIL  leafLabelT new road LlWord read [$_lnw], want [SPAN 2 LlWord [abc]|SPAN 2 LlWord [xyzw]|]"; fail=1; fi

#  ⚠ starDotNullT -- `*x.y` WITH x HOLDING NOTHING REFUSES BY NAME (SEQ 301 R0, fixit starDotNull). Born red on trunk:
#  exit 139, zero output (opDot's non-groupField arm read target[tag] through null). H7 (guard removed), this fixture
#  alone under an alarm -> 139 again.
run1 starDotNullT "$T/sdn"; check "starDotNullT runs" 0 $?
sentinel "starDotNullT sentinel (no truncation)" "$T/sdn" "STARDOTNULL SENTINEL"
for _j in "REFUSED result -- opDot: the left of this dot holds nothing" \
          "SD-1 the temporary spelling reads through ->  hv" \
          "SD-3 the file's next statement runs -> 1"; do
    if grep -qF "$_j" "$T/sdn"; then
        echo "  ok    starDotNullT ${_j} -- PINNED BY VALUE"; green=$((green+1))
    else
        echo "  FAIL  starDotNullT -- wanted: $_j"; fail=1
    fi
done
_x=$(grep -c "SD-2x" "$T/sdn")
if [ "$_x" = "0" ]; then echo "  ok    starDotNullT the refusal ended its activation (SD-2x absent) = $_x"; green=$((green+1))
else echo "  FAIL  starDotNullT SD-2x printed $_x times -- the action ran on past the refusal"; fail=1; fi

#  ⚠ compileInT -- compileIn, THE KANT COMPILE (SEQ 299). Born red on trunk (no compileIn there). CI-1 must print
#  ONCE: a second means a body ran while it was compiled (H7: compileIn's floor unmarked). CI-H is R1's fixture: a
#  drive pushed inside a compile reads processingCodE 0, a rule fired by the compile reads 1, in that order.
run1 compileInT "$T/cit"; check "compileInT runs" 0 $?
sentinel "compileInT sentinel (no truncation)" "$T/cit" "COMPILEIN SENTINEL"
for _j in "CI-3 the statement after compileIn runs -> 1" \
          "CI-2 the body's name landed in the action -> 1" \
          "CI-2c the body's name landed in the CALLER -> 0" \
          "CI-2b the action holds a BlocK property before its call ->  1" \
          "CI-2d control: a property it does not hold reads           ->  0" \
          "CI-1 the action compiled by compileIn runs ->  7" \
          "ERROR processCode: ciBad parse failed" \
          "CI-5 the statement after a refused compile runs -> 1" \
          "CI-6 the file's next statement after a refused compile runs -> 1" \
          "CI-7 testing compileIn's answer -> true" \
          "CI-9a after a good compile, request.result holds a group ->  1" \
          "CI-9c a failed compile answered -> false" \
          "CI-9b after a failed compile, request.result holds a group ->  0"; do
    if grep -qF "$_j" "$T/cit"; then
        echo "  ok    compileInT ${_j} -- PINNED BY VALUE"; green=$((green+1))
    else
        echo "  FAIL  compileInT -- wanted: $_j"; fail=1
    fi
done
_a=$(grep -F "CI-4a currentMETHOD before" "$T/cit" | sed 's/.*-> *//; s/ *$//' | head -1)
_b=$(grep -F "CI-4b currentMETHOD after" "$T/cit" | sed 's/.*-> *//; s/ *$//' | head -1)
if [ -n "$_a" ] && [ "$_a" = "$_b" ] && [ "$_a" = "ciCompile" ]; then echo "  ok    compileInT CI-4 currentMETHOD unchanged across compileIn = $_a"; green=$((green+1))
else echo "  FAIL  compileInT CI-4 currentMETHOD before [$_a] after [$_b], want ciCompile both"; fail=1; fi
#  CI-7x: compileIn ANSWERS true/false (SEQ 300) -- a held answer truth-tested fires nothing. Born red at fc22f8c, where
#  it handed back the BlocK label and `if ciAns;` ran the body. H7 (the label returned again) -> red.
_f=$(grep -c "CI-7x FIRED" "$T/cit")
if [ "$_f" = "0" ]; then echo "  ok    compileInT CI-7x testing compileIn's answer fired nothing = $_f"; green=$((green+1))
else echo "  FAIL  compileInT CI-7x testing compileIn's answer FIRED the body $_f times, want 0"; fail=1; fi
_n=$(grep -c "CI-1 the action compiled by compileIn runs" "$T/cit")
if [ "$_n" = "1" ]; then echo "  ok    compileInT CI-1 printed once (no body ran while compiling) = $_n"; green=$((green+1))
else echo "  FAIL  compileInT CI-1 printed $_n times, want 1 -- a body ran while it was being compiled"; fail=1; fi
_h=$(sed -n '/CI-H1 compile begins/,/CI-H1 compile ends/p' "$T/cit" | grep -E '^CI-H[34]|^CIFIRE' | sed 's/ *$//' | tr '\n' '|')
if [ "$_h" = "CI-H3 inside a drive pushed INSIDE the compile, processingCodE ->  0|CIFIRE CiA|CI-H4 a rule fired BY the compile reads processingCodE ->  1|" ]; then
    echo "  ok    compileInT CI-H a drive inside a compile reads 0, the compile's own rule reads 1, in order"; green=$((green+1))
else echo "  FAIL  compileInT CI-H block between the compile markers was: $_h"; fail=1; fi

#  ⚠ setFlagTopT -- `x :. noPrinT` AT TOP LEVEL (SEQ 298 R1, PIN ONLY). Born RED and stays red until the fixit
#  setFlagTopLevel (owner Clod) is stepped: the top-level SET fails ("opSetFlag: missing operand"); the read is sound,
#  as the in-action sibling shows. Two reads: the read-back and dumpContents' noPrint column.
run1 setFlagTopT "$T/sft"; check "setFlagTopT runs" 0 $?
sentinel "setFlagTopT sentinel (no truncation)" "$T/sft" "SETFLAGTOP SENTINEL"
for _j in "SFT-1 top-level :. read-back  ->  1" \
          "SFT-2 in-action :. read-back  ->  1" \
          "SFT-3 never set    read-back  ->  0"; do
    if grep -qF "$_j" "$T/sft"; then
        echo "  ok    setFlagTopT ${_j} -- PINNED BY VALUE"; green=$((green+1))
    else
        echo "  FAIL  setFlagTopT -- wanted: $_j"; fail=1
    fi
done
for _m in sfTop sfAct; do
    if grep -Eq "^[[:space:]]*${_m} +member +noPrint" "$T/sft"; then
        echo "  ok    setFlagTopT dumpContents shows ${_m} noPrint"; green=$((green+1))
    else
        echo "  FAIL  setFlagTopT -- dumpContents shows ${_m} WITHOUT noPrint"; fail=1
    fi
done

#  ⚠ argRoundJ -- THE JIT ARM. Minted pinned RED by name on jitArgBake and
#  RE-PINNED GREEN the same day when the flag hoist discharged it; see the
#  sentence at the argument-column row below. It stays a separate file from
#  argRoundT because a fixture gets ONE testing().
run1 argRoundJ "$T/arj"; check "argRoundJ runs" 0 $?
sentinel "argRoundJ sentinel (no truncation)" "$T/arj" "ARGROUNDJ SENTINEL"
#  The LOCAL column IS covered and IS green -- it agrees with the interpreted
#  oracle at 3/2/1, which is what says the defect is the argument channel and
#  not the frame. Without this row the red below could not be attributed.
_arjloc=$(grep -c 'local = [123] *$' "$T/arj")
if [ "$_arjloc" = 3 ]; then
    echo "  ok    argRoundJ local column agrees with the oracle (3/2/1) -- the JIT frame is sound"; green=$((green+1))
else
    echo "  FAIL  argRoundJ local column moved -- $_arjloc of 3 rows. That is the FRAME, not jitArgBake"; fail=1
fi
#  ⚠ RE-PINNED RED -> 7 ON 2026-09-05, SAME DAY, WITH ITS CAUSE (H6, and a
#  re-pin needs a sentence rather than a green diff). jitArgBake DISCHARGED, and
#  not by the machinery its BEST GUESS proposed building -- it fell out of item
#  3's flag hoist. Setting isArgument ABOVE runAction's jitting gate means the
#  JIT frame prologue's (isLocal || isArgument) walk finally SEES the argument
#  and gives it an alloca, so the read is a FRAME LOAD fed per activation
#  instead of a baked absolute address. Confirmed on the emitted IR: jit_jabA
#  gained `%argument = alloca i32` with its `%prolog` load, where before it had
#  only `%jabMine`. That IS "feed a slot, stop baking"; the guess was right
#  about the shape and wrong about the work.
#  ⚠ THE ROW NOW ASSERTS AGREEMENT WITH THE INTERPRETED ORACLE, which is what it
#  wanted to say all along -- argRoundT reads 7/7/7 interpreted and this reads
#  7/7/7 jitted, same fixture body, two engines.
_arjarg=$(grep -c 'sees argument = 7 ' "$T/arj")
if [ "$_arjarg" = 3 ]; then
    echo "  ok    argRoundJ JIT argument column = 7 at all three depths -- agrees with the interpreted oracle"; green=$((green+1))
else
    echo "  FAIL  argRoundJ JIT argument column moved -- $_arjarg of 3 rows read 7"
    echo "          got:  $(grep -m1 'sees argument' "$T/arj" | sed 's/^ *//')"
    echo "          want: argument = 7, as "$(ip argRoundT)" reads it interpreted"
    fail=1
fi
#  arjDegrade SEQ 333 R1 (Tony, 2026-10-11): argRoundJ's degrade count, which it never asserted -- RESTORED to 0 on both
#  switches by J6 (SEQ 334): the switch-on pin of 1 (the acK base-case IF run whole and interpreted by the safe guard) retired
#  when J6 put acK on the jit road.
_arjdg=$(sed -n 's/.*jitDegrade count = \([0-9][0-9]*\).*/\1/p' "$T/arj" | tail -1)
if [ "$_arjdg" = "0" ]; then echo "  ok    argRoundJ degrade count 0"; green=$((green+1))
else echo "  FAIL  argRoundJ degrade count = '$_arjdg', want 0"; fail=1; fi

#  ============================================================================
#  ⚠ K7 -- THE FRAME BRACKET vs A FIELD THAT IS BOTH DATA AND BEHAVIOUR.
#  Added 2026-08-30, and the reason it is HERE rather than only in kant8T is the
#  promotion convention: would the fleet have caught it? It did not, for 20 days.
#
#  The frame bracket wrote its save-stack into the ACTION NODE'S DATA SLOT. For
#  an ordinary action that slot is empty and the write is free; for a field
#  carrying a VALUE and a CODE BLOCK it held the value, and the bracket
#  destroyed it -- data type 5 becoming 12 (isSTAK), measured. kant8T was in NO
#  pop script, so its whole K-family rode outside the fleet; and every K row was
#  GREEN throughout anyway, because no other row uses a data-carrying action.
#
#  ⚠ ASSERTED BY VALUE, NEVER BY ABSENCE OF THE ERROR (rule H4). The failure
#  prints a NAME plus a toString complaint, so "grep -v the complaint" would go
#  green the day the complaint text changes. Each arm's 46 is compared instead.
#  THREE ARMS BECAUSE ONE CANNOT DISCRIMINATE: K7b falling means `+=` itself is
#  out, K7c falling means actions are broken generally -- and in either case
#  K7a says nothing about THIS class. H7 negative control, run at promotion:
#  with the repair reverted, K7a goes red while K7b, K7c, K1 and K5 stay green.
run1 kant8T "$T/k8"; check "kant8T runs" 0 $?
if grep -q "kant8T SENTINEL" "$T/k8"; then
    echo "  ok    kant8T sentinel (no truncation)"; green=$((green+1))
else
    echo "  FAIL  kant8T sentinel MISSING -- the run truncated; every K row above is uninterpretable"; fail=1
fi
for _arm in "K7a own name returned = 46" \
            "K7b other field returned = 46" \
            "K7c no field at all returned = 46"; do
    if grep -qF "$_arm" "$T/k8"; then
        echo "  ok    ${_arm%% returned*} = 46 (frame bracket leaves a data+code field's value alone)"; green=$((green+1))
    else
        echo "  FAIL  $_arm -- got: $(grep -o "${_arm%% returned*}[^(]*" "$T/k8" | head -1)"; fail=1
    fi
done

#  ============================================================================
#  ⚠⚠ K2x -- A TRIPWIRE PINNED AT A DEFECT ON PURPOSE. Added 2026-09-01, SEQ 103.
#
#  kant8T's K2 asks "does an argument dodge the frame restore?" and answers 7 --
#  and 7 IS WHAT A TRAMPLED RUN PRINTS TOO, because K2 passes `argument` straight
#  down, so the inner activation binds the value the outer already had. It has
#  discriminated nothing for a month while being read as the gate's answer.
#
#  K2x is K2 with the one defect removed: a DIFFERENT node goes down, and the
#  witness is `.taG` rather than the node (printing a group node prints its
#  ATTRIBUTE COUNT -- a legal-looking number in the answer's own range).
#
#  ROWS 0 AND 2 ARE ANTI-VACUITY CONTROLS AND MUST BE GREEN FOREVER. Row 0 is a
#  bare non-recursive call; row 2 is the same action with the recursive branch
#  never taken. If either goes red the fixture is void and row 1 means nothing --
#  which is the whole failure K3 exists to prevent one row up.
#
#  ⚠⚠ ROW 1 RE-PINNED 2026-09-01, k2xSmall -> k2xBig, AND HERE IS THE SENTENCE.
#  It was pinned at the WRONG answer on purpose, as a tripwire for exactly this
#  event, and the tripwire fired: THE FRAME BIND LANDED (SEQ 106) and the trample
#  is fixed in BOTH directions of recursion. The cause is one statement's
#  position -- saveLocalFields now runs BEFORE the argument bind in runAction, so
#  the frame captures the OUTER argument and restore returns it, where before it
#  captured the NEW one and handed the inner's back. K6c moved with it,
#  k6small -> k6big, on the same run and the same mechanism.
#  The falsified asymmetry stays falsified: K6c's own comment claimed "in DIRECT
#  recursion an argument DODGES the emptying", and K2 could not see otherwise
#  because it passed its argument straight down. One mechanism covers both rows.
#  ⚠ K6c IS PINNED HERE AS OF 2026-09-01 BECAUSE IT WAS NOT, AND THAT WAS A HOLE.
#  Certificate 2 of the frame-bind charter leaned on K6c -- mutual recursion
#  A->B->A carrying an argument -- and NO FLEET ROW PINNED IT. When the SEQ 107
#  copy-bind attempt regressed it from k6big to k6small, the fleet stayed at 101
#  green and said nothing; it was caught only because the certificate was re-run
#  by hand. A certificate the fleet cannot see is a certificate that expires the
#  day someone stops re-running it.
#  It is the MUTUAL sibling of K2x row 1's DIRECT case, and the two are pinned
#  together deliberately: the save reorder fixed both, and any change that moves
#  one without the other is a finding.
#  ⚠ K5 AND K6 PINNED 2026-09-06 -- THE FRAME-FLOOR GATE, discharged after the
#  fact. Both were chartered 08-05 and neither was ever on the fleet, so the
#  frame arc's two sharpest questions were answered in a seal and then left
#  unguarded. K5 asks whether INVOCATION HISTORY changes the answer (call 1 vs
#  call 2 of one shape); K6a asks whether A->B->A carries a node-resident local
#  across, which `recursive` can NEVER cover because it is set at parse time by
#  identity.
#  ⚠ K6e's FIRST walk is the anti-vacuity sibling and is pinned with the second:
#  a restart row over a walk that never ran asserts nothing. K6f is AMBIGUOUS BY
#  DESIGN since 08-10 (4 means trample+restart OR fully bracketed) and is read
#  with K6a, so it is pinned as a liveness value and never as a verdict.
for _k in "K5 call 1 returned = 42" \
          "K5 call 2 returned = 42" \
          "K6a outer returned = 3" \
          "K6b outer returned = 3" \
          "K6d second walk counted = 3" \
          "K6e first walk counted = 1" \
          "K6e second walk counted = 1" \
          "K6f outer returned = 4"; do
    if grep -qF "$_k" "$T/k8"; then
        echo "  ok    $_k -- PINNED BY VALUE (frame-floor gate)"; green=$((green+1))
    else
        echo "  FAIL  ${_k%%=*}-- wanted: $_k"; fail=1
    fi
done
#  K6c RE-STATED under the cast rule (SEQ 347 R2): kOut is a reused variable whose first kind is a count (K3's 42), so storing
#  the returned name k6big casts it to its count, its text length -- 5. It still discriminates: the inner's k6small reads 7.
_k6c=$(grep -o 'K6c outer returned = [a-zA-Z0-9]*' "$T/k8" | head -1 | sed 's/.*= //')
fdRow "K6c outer returned (mutual recursion carries its own argument)" "$_k6c" "k6big" "5"
for _arm in "K2x row 0 control  = k2xBig" \
            "K2x row 1 recursed = k2xBig" \
            "K2x row 2 depth 0  = k2xBig"; do
    if grep -qF "$_arm" "$T/k8"; then
        echo "  ok    ${_arm%% =*} = ${_arm##*= } -- PINNED BY VALUE"; green=$((green+1))
    else
        echo "  FAIL  $_arm -- got: $(grep -o "${_arm%% =*}[^(]*" "$T/k8" | head -1)"; fail=1
    fi
done

#  ============================================================================
#  ⚠ chanT -- THE ARGUMENT CHANNEL'S DAILY ROW. Added 2026-09-02, SEQ 132 item 2.
#
#  WHY IT EXISTS: every SAMEFIELD reading taken during the channel campaign
#  needed a TEMPORARY CAMERA under the flip, and a camera is not a fleet
#  instrument. chanReport prints a counter pair incremented at ALL FOUR bind
#  sites -- both arms of both roads -- so the same row reads bare and flipped
#  with no rebuild, and pop.sh runs bare.
#
#  ⚠ SAME MUST EQUAL BINDS. A gap is a bind that did not store the field it was
#  handed: a copy, or a write that did not happen, which is F-46's shape.
#
#  ⚠ AND THE TOTAL MUST BE NON-ZERO, asserted separately. `0 of 0` is agreement
#  between two absences and is exactly what a channel that never ran would
#  print -- H4's other half. The value rows are the second discriminator: a bind
#  that stores the WRONG field passes the counter and fails them.
#
#  ⚠ RE-PINNED 3 -> 4 ON 2026-09-05, WITH THE CAUSE AND NOT A GREEN DIFF. The
#  fixture is unchanged: ctRun calls ctSeen three times. The FOURTH bind is
#  ctRun ITSELF. It declares no `argument`, so the old runAction -- which bound
#  only `if (ruleArg = field->get("argument"))` -- skipped it entirely. Item 3
#  makes runAction MINT the slot when there is none, so every call binds and
#  the population grew by exactly the actions that never declared one.
#  THAT IS THE ITEM'S WHOLE POINT ARRIVING IN THE COUNTER, not drift.
#  ⚠ AND `same` TRACKED TO 4 TOO, which is the half that makes the re-pin safe:
#  the invariant being asserted is SAME == BINDS, and it held across the change.
#  A 4/3 would have been the F-46 shape and would NOT have been re-pinned.
run2 chanT "$T/chan" "$T/chane"; check "chanT runs" 0 $?
sentinel "chanT sentinel (no truncation)" "$T/chan" "CHANT SENTINEL"
chanline=$(grep -m1 '^=== ARGCHANNEL binds' "$T/chane")
#  CHANGED 2026-12-01 (SEQ 818; Tony's ruling of 2026-11-30 14:08, option a): the row asserts that the two numbers are
#  EQUAL, and the row below that they are more than 0. The count itself is no longer pinned. Why: the counter counts every
#  action call the process makes, and kantGrammar's foot now calls its warm-up (70 calls: 4 became 74), so a pinned count
#  moves with any file's foot while saying nothing about the channel. What the row asserts was always same = binds:
#  every bind stored the field it was handed. A 74 / 73 is still the F-46 shape and still fails.
chanbinds=$(printf '%s' "$chanline" | sed -n 's/.*binds = \([0-9]*\) .*/\1/p')
chansame=$(printf '%s' "$chanline" | sed -n 's/.*same = \([0-9]*\) .*/\1/p')
if [ -n "$chanbinds" ] && [ "$chanbinds" = "$chansame" ]; then
    echo "  ok    chanT ARGCHANNEL same = binds -- every bind stored the field it was handed (the count is not pinned)"; green=$((green+1))
else
    echo "  FAIL  chanT ARGCHANNEL pair moved -- a bind did not store the field it was handed"
    echo "          actual:   $chanline"
    echo "          expected: same = binds"
    fail=1
fi
if [ -n "$chanbinds" ] && [ "$chanbinds" -gt 0 ]; then
    echo "  ok    chanT anti-vacuity: binds is NON-ZERO ($chanbinds)"; green=$((green+1))
else
    echo "  FAIL  chanT anti-vacuity: binds is 0 or unreadable -- the pair above"
    echo "        compares two absences and asserts nothing"
    fail=1
fi
chanseen=$(grep -c "CHANT sees ORIG" "$T/chan")
if [ "$chanseen" = "3" ]; then
    echo "  ok    chanT value rows: 3 of 3 read ORIG through the channel"; green=$((green+1))
else
    echo "  FAIL  chanT value rows -- wanted 3 reading ORIG, got $chanseen"; fail=1
fi

#  ============================================================================
#  ⚠ holderT -- .parenT THROUGH AN ACTION-ARGUMENT HOLDER. Added 2026-09-01.
#
#  THIS IS ALL THAT REMAINS OF incant/fixits/parentUnreachable, which retired by
#  ruling in the fixit cull (SEQ 104). The citizen's text is in incant/attic; its
#  ASSERTION is here, and this comment is the mapping.
#
#  An action reaches its argument's PROPERTIES correctly through the holder and
#  its argument's PARENT incorrectly -- runAction binds by `ruleArg.group =
#  argument`, so the node-returning case hands back the HOLDER, tagged
#  `argument`. Rows 1 and 2 are the anti-vacuity pair and must be green always:
#  without the direct read, row 3 cannot tell "the holder loses the parent" from
#  "the accessor is broken everywhere".
#
#  ⚠⚠ RE-PINNED 2026-09-02, AND THE SENTENCE IS THAT IT ARRIVED AT gNoUnwrap 0.
#  Row 3 read `argument` from 2026-08-29 until the embedRule stroke and now reads
#  htWindow, the value it always wanted. THE TRIGGER WAS setGroup'S COPY, NOT THE
#  FLIP -- the pin above predicted the flip and named the wrong cause. runAction
#  binds `ruleArg.group = argument`; the old setGroup COPIED a parented source and
#  reparented the copy onto the holder, so .parenT read the holder. setGroup no
#  longer copies, so it reaches the real parent. The flip is still off.
#
#  CAPABILITY: the argument channel, read through .parenT. This row is now the
#  fleet's daily assertion that an action reaches its argument's real parent and
#  not a carrier's.
run1 holderT "$T/hold"; check "holderT runs" 0 $?
if grep -q "HOLDERT SENTINEL" "$T/hold"; then
    echo "  ok    holderT sentinel (no truncation)"; green=$((green+1))
else
    echo "  FAIL  holderT sentinel MISSING -- the run truncated"; fail=1
fi
for _arm in "holderT 1 direct    .parenT = htWindow" \
            "holderT 2 identity  .taG    = htInside" \
            "holderT 3 holder    .parenT = htWindow"; do
    if grep -qF "$_arm" "$T/hold"; then
        echo "  ok    ${_arm%% =*} = ${_arm##*= } -- PINNED BY VALUE"; green=$((green+1))
    else
        echo "  FAIL  $_arm -- got: $(grep -o "${_arm%% =*}[^ ]*.*" "$T/hold" | head -1)"; fail=1
    fi
done

#  ============================================================================
#  ⚠ nestT -- f(g(x)), A CALL IN ARGUMENT POSITION. Certificate 3 of the frame
#  bind (SEQ 106), added 2026-09-01.
#
#  When the outer call's argument is itself a call, the INNER activation binds an
#  argument while the OUTER one is still being set up. WRITE-LAST is what makes
#  that safe -- the caller evaluates every argument expression first and writes
#  the frame slot last, so g's bind has finished and been consumed before f's is
#  written. Row 2 is the certificate; if it ever reads ntBig, the inner bind
#  clobbered the outer setup.
#
#  ⚠ g DELIBERATELY IGNORES ITS ARGUMENT AND RETURNS A DIFFERENT NODE, and that
#  is the discrimination rather than a quirk: a g that returned its own argument
#  would print the right answer whether or not the channel worked. That is
#  exactly kant8T's K2 mistake, which discriminated nothing for a month.
#  Rows 0 and 1 are the anti-vacuity pair -- f reads its argument at all, and f
#  reports what it is given rather than a constant.
run1 nestT "$T/nest"; check "nestT runs" 0 $?
if grep -q "NESTT SENTINEL" "$T/nest"; then
    echo "  ok    nestT sentinel (no truncation)"; green=$((green+1))
else
    echo "  FAIL  nestT sentinel MISSING -- the run truncated"; fail=1
fi
for _arm in "f(ntBig)      = ntBig" \
            "f(ntSmall)    = ntSmall" \
            "f(g(ntBig))   = ntSmall"; do
    if grep -qF "$_arm" "$T/nest"; then
        echo "  ok    nestT ${_arm%% =*} = ${_arm##*= } -- PINNED BY VALUE"; green=$((green+1))
    else
        echo "  FAIL  nestT $_arm -- got: $(grep -oF "${_arm%% =*}" "$T/nest" | head -1)"; fail=1
    fi
done

#  ============================================================================
#  ⚠ spacingT -- THE SPELLING LAW, and F-36's certificate. Added 2026-09-01.
#
#  TIGHT BINDS, SPACED DOES NOT: an operator character written tight to its
#  operand is the prefix/unary form; the same character with a space is the
#  binary form and binds to what PRECEDES it. Longest match picks the token,
#  spacing picks the operator. User beware, no guard.
#
#  ⚠ ROWS A-D ARE ASSIGNMENT POSITION, ROW E IS PRINT-ITEM POSITION, AND THEY ARE
#  DIFFERENT MEASUREMENTS. With nothing to the left, `* *x` is unary-of-unary and
#  composes; with a literal to the left it is BINARY MULTIPLY. Same three
#  characters, two operators. Row E is the line F-36 actually reported.
#
#  ⚠ ROW A IS THE ANTI-VACUITY CONTROL: a single `*` on a field holding no group
#  must stay a CLEAN error returning nothing. If it becomes a crash, or starts
#  succeeding, rows B-E assert nothing.
#  ⚠ ROWS A, C, D READ BACK AS THEIR OWN TAG. That is bear-trap #26 working as
#  designed -- a refusal leaves the field with no data, and a field with no data
#  returns its tag -- so pinning the echo is pinning "holds nothing".
run1 spacingT "$T/spc"; check "spacingT runs" 0 $?
if grep -q "SPACINGT SENTINEL" "$T/spc"; then
    echo "  ok    spacingT sentinel (no truncation)"; green=$((green+1))
else
    echo "  FAIL  spacingT sentinel MISSING -- F-36 regressed to a crash"; fail=1
fi
for _arm in "spacingT A tight-1  = spA" \
            "spacingT B tight-2  = spB" \
            "spacingT C spaced   = spC" \
            "spacingT D tight-3  = spD" \
            "spacingT E survived"; do
    if grep -qF "$_arm" "$T/spc"; then
        echo "  ok    ${_arm} -- PINNED BY VALUE"; green=$((green+1))
    else
        echo "  FAIL  $_arm -- missing"; fail=1
    fi
done
#  H4: every refusal is asserted BY ITS TEXT, never by the absence of a crash.
#  A check that passed because no message appeared would also pass the day
#  somebody deleted the guard, which is the failure H4 exists to forbid.
#
#  ⚠ F-41's EIGHT ROWS. Each drives ONE operator into a refused operand with the
#  spelling `a OP *b`, where b holds no group -- so the tight unary refuses and
#  hands the operator nothing. Guards added 2026-09-01 after F-36 measured the
#  crash on opMultiply and a structural census found seven siblings with zero
#  guards against 3-6 dereferences each.
#  ⚠ THESE ROWS ARE ONLY MEANINGFUL WHILE spacingT ROW A IS GREEN. Row A is the
#  unary still refusing cleanly; if it ever starts succeeding there is no null,
#  and all eight rows below go green while asserting nothing.
for _op in "*" "+" "-" ">" "<" "==" ">=" "<="; do
    if grep -qF "ERROR Operator $_op failed on Token and a refused operand" "$T/spc"; then
        echo "  ok    spacingT refuses BY NAME on '$_op' (F-41)"; green=$((green+1))
    else
        echo "  FAIL  spacingT '$_op' named refusal missing -- its guard stopped naming it"; fail=1
    fi
done
if grep -qF "spacingT F seven operators driven into a refused operand" "$T/spc"; then
    echo "  ok    spacingT F reached (all eight operators were actually driven)"; green=$((green+1))
else
    echo "  FAIL  spacingT F marker missing -- the operator rows did not run"; fail=1
fi
#  ⚠ THE LONGEST-MATCH ROWS -- the spelling law, certified on the machine.
#  `+*` already existed as opCopyList (incant/setup) with ZERO call sites, so the
#  law could be asked without minting anything. H and I differ from G by ONE
#  SPACE and nothing else, which is the whole hazard and is correct behaviour.
#  ⚠ G USES `**`, NOT `*`, AND THAT IS A MEASURED CORRECTION TO THE LAW AS
#  STATED. A single `*` unwraps one level PAST the leaf and refuses at every
#  wrapping depth, so `a + *b` does not read a pointer -- `a + **b` does.
#  ⚠ G2 PINS `a + *b` AS A REFUSAL ON PURPOSE. The `*` quarantine lifts at the
#  flip; if a single star ever starts reading a pointer, G2 goes RED and somebody
#  re-reads the law. A row that only agreed with itself could not do that.
for _arm in "spacingT G a + **b  = spG" \
            "spacingT G2 a + *b  = spG2" \
            "spacingT H a +* b   = 1" \
            "spacingT I a+*b     = 1"; do
    if grep -qF "$_arm" "$T/spc"; then
        echo "  ok    ${_arm} -- PINNED BY VALUE (longest match)"; green=$((green+1))
    else
        echo "  FAIL  $_arm -- got: $(grep -oF "${_arm%% =*}" "$T/spc" | head -1)"; fail=1
    fi
done

#  ============================================================================
#  ⚠ starT -- THE STAR LAW. Added 2026-09-01 (SEQ 111). `*x` reads ONE level,
#  `**x` is `*` applied TWICE, a `*` past the leaf refuses, and a fixpoint read
#  is a named call or nothing. `**` left the operator table and the UnaryOPS bin;
#  opDerefAll retired with it (zero call sites). derefAllT retired BY MAPPING into
#  this fixture -- it was never in the fleet, so no coverage moved.
#  ⚠ EVERY ROW IS FLIP-GATED AND PINNED AT ITS FLIP-OFF VALUE. Flip-off the
#  auto-unwrap overshoots and every star refuses; the whole file goes red at the
#  flip and re-pins, deliberately, like holderT row 3.
#  ⚠⚠ S3a IS GRADED AS OF 2026-09-01 (C19), AND THIS COMMENT REPLACES THE ONE
#  SAYING IT WAS UNRESOLVED. The blocker was identity and addrOf removed it. The
#  suspicion -- a fixpoint -- was FALSIFIED, and something larger was found:
#
#      ONLY ONE STAR IS EVER APPLIED. N stars behave as exactly one.
#
#  Measured under gNoUnwrap=1 by addrOf's body column. R4 is the discriminator and
#  R2 alone never could have been: a fixpoint AND a working composition both
#  predict `**s3Two` reaches the LEAF; it reaches the MIDDLE. The reading that
#  looked like a fixpoint was a one-deep coincidence.
#  ⚠ AND IT RELOCATES THE ROW THAT MATTERS TO S2b, NOT S3a. S2b is `**x` on a
#  TWO-deep pointer wanting the LEAF and getting the MIDDLE, so when this fixture
#  re-pins at the flip S2b must go RED and stay red until composition works.
#  S3a will read the leaf at the flip and be RIGHT to -- FOR THE WRONG REASON.
#  ⚠ NONE OF THAT IS PINNED BY THE ROWS BELOW, AND SAYING SO IS THE POINT. The
#  grading ran under the FLIP; the fleet runs flip-OFF, where every star refuses
#  for the auto-unwrap's reasons rather than the law's. So these rows pin the
#  flip-OFF baseline and nothing more, and S4 remains the only row asserting
#  something the law uniquely predicts TODAY. The grading lives in starT's dead
#  region and re-pins here when the flip lands.
run1 starT "$T/star"; check "starT runs" 0 $?
if grep -q "START SENTINEL" "$T/star"; then
    echo "  ok    starT sentinel (no truncation)"; green=$((green+1))
else
    echo "  FAIL  starT sentinel MISSING"; fail=1
fi
#  ⚠ S5-S10 ADDED 2026-09-07 -- THE STAR/DOT PRECEDENCE ROTATION. `*a.b` now means
#  `(*a).b` and `*a[k]` means `(*a)[k]`, rotated in aCTionTokenXP's postfix arms.
#  S5 and S6 are S7's control pair: S5 reads the length off the target DIRECTLY (3)
#  and S6 reads the holder's OWN list, which is empty -- so a rotation that did
#  nothing cannot pass S7 by accident.
#  ⚠⚠ S10 IS NOT DECORATION, IT IS THE ROW THAT MADE S9 MEAN ANYTHING. Before the
#  subscript half of the rotation, `*a[k]` read a tag echo for a PRESENT key and
#  for a MISSING one alike -- the subscript was being DROPPED, not applied to the
#  dereferenced target. Pinning S9 alone would have gone green on that the moment
#  it read BB, with nothing asserting the subscript had actually run. S9 and S10
#  must disagree; if they ever agree again, the subscript is being discarded.
for _arm in "starT S1  *x   one-deep   = stA" \
            "starT S3a **x  ONE-deep   = stD" \
            "starT S4  *x   on a LEAF  = stF" \
            "starT S5  a.b     direct   = 3" \
            "starT S6  a.b     holder   = stH" \
            "starT S7  *a.b    holder   = 3" \
            "starT S8  a[k]    holder   = stL" \
            "starT S9  *a[k]   holder   = BB" \
            "starT S10 *a[miss] holder   = stN"; do
    if grep -qF "$_arm" "$T/star"; then
        echo "  ok    ${_arm} -- PINNED BY VALUE"; green=$((green+1))
    else
        echo "  FAIL  $_arm -- moved"; fail=1
    fi
done

#  ============================================================================
#  ⚠ pointerT -- THE `+*` CERTIFICATE. Added 2026-09-01 (SEQ 111). `+*` is now
#  opAddPointer: `a +% b` adds a copy, `a +* b` adds a POINTER to b. Read back
#  with a SUBSCRIPT, which already follows the pointer.
#  ⚠⚠ P1 AND P2 ARE A PAIR AND NEITHER MEANS ANYTHING ALONE. P1 writes to the
#  source after the add and must see the NEW value through the pointer.
#  ⚠ P2 IS PINNED AT `CHANGED`, WHICH IS A FINDING, NOT A TARGET. It was written
#  expecting ORIG -- a copy should not see later writes -- and `+%` sees them too,
#  measured identically with the flip ON and OFF. `+%` ALREADY SHARES the source's
#  GroupBody (Bytecode.twk:77 says so). So the copy/pointer difference is the
#  LINK, not the contents, and any plan resting on `+%` isolating a value needs
#  re-reading. If `+%` ever DOES start isolating, P2 goes red and someone reads
#  pointerT's note.
#  ⚠ ROW D IS A FLIP TRIPWIRE: 0 with the flip off, OTHER with it on, measured
#  both ways. Pinned at the baseline value.
#  ⚠⚠ L AND X RE-PINNED 2026-09-01 (SEQ 113) TO TONY'S FOLLOW-THROUGH LAWS.
#  The VALUES did not move; the MECHANISM they were pinned against was wrong, and
#  a value-pinned row cannot catch that by itself. Law 1 print follows; law 2
#  subscript stops at the ELEMENT; law 3 unary binds tightest, `*a[0]` is
#  `(*a)[0]`; law 4 the read of a pointer out of a list is NAME IT THEN STAR IT.
#  L1 was credited to the subscript and belongs to PRINT. X was credited to "one
#  level too many after the subscript read" and is really the star binding to the
#  BAG -- which is why the X ROW BELOW IS PAIRED WITH AN ERROR-TEXT ASSERTION:
#  a row pinned only at 0 goes green the day the star binds the other way.
#  ⚠ L2/L3 WERE A PAIR: `<-` then star FOLLOWS (CHANGED), `=` then star REFUSED (0)
#  -- until 2026-10-04 (SEQ 295 R1), when `=` went back to setContent and L3 re-pinned to
#  CHANGED; both spellings follow now. "Name it" means REBIND it. L3 exists so the next
#  reader who writes the natural `=` spelling does not conclude the law is broken.
#  ⚠⚠ LAW 2 IS CERTIFIED AS OF 2026-09-01 BY ROW L4, and this comment replaces
#  the one saying it was not. The blocker was identity -- addrOf -- which landed
#  in the SAME stroke (SEQ 113 item 2); nobody walked through the open gate for a
#  day. L4 asks it by ADDRESS: the subscript result is a DIFFERENT BODY from the
#  source (law 2), and the same capture STARRED is the source (law 4).
#  ⚠ THE BODY COLUMN IS PINNED AND THE FIELD COLUMN IS DELIBERATELY NOT. The
#  argument carrier mints a fresh FIELD per call -- the source reads field=#1, #3
#  and #8 in one run while its body stays #2 -- so the rows below match
#  `field=#<anything> body=#<pinned>`. Pinning the field column would be pinning
#  the carrier, which moves for reasons that say nothing about the laws (H3).
#  ⚠ L4b AND L4c ARE THE ANTI-VACUITY PAIR. A column answering "same" to
#  everything passes L4b; one answering "different" to everything passes L4c.
#  Only the pair earns L4d's difference and L4e's match, and those two are each
#  other's control -- law 2 IS the difference, law 4 IS the match, and anything
#  faking one would have to break the other.
#  ⚠ EACH ROW IS ANCHORED TO ITS OWN LABEL LINE (grep -A1), not to a count of
#  matching bodies. Four of the five ADDROF lines carry the tag `ptSrc` and three
#  carry body=#2, so an unanchored grep would pass on the wrong line.
#  ⚠⚠ L6 -- IS `<-` CARRIER-STABLE? YES, AND THIS IS THE ONE PLACE THE FIELD
#  COLUMN IS PINNED ON PURPOSE. Everywhere else in this block the field column is
#  deliberately NOT pinned, because it reports the carrier and the carrier moves
#  for reasons that say nothing about the laws (H3). HERE THE CARRIER IS THE
#  SUBJECT, so the field number is the measurement and the body column is the one
#  that would say nothing.
#  ⚠ L6a AND L6b ARE THE CLAIM AND L6d IS WHAT KEEPS IT FROM BEING VACUOUS. A
#  numbering scheme that simply never advanced would satisfy "the field repeats";
#  L6d asks the define-block field again in the same run and gets a FRESH carrier
#  (#11, after #1/#3/#8/#9), so the scheme demonstrably does advance and L6b's
#  repeat is a real identity rather than a stalled counter.
#  ⚠ WHY IT MATTERS BEYOND THIS FIXTURE: a bare mention of a defined field mints
#  a fresh carrier on EVERY ask, and a `<-` capture does not -- so one road
#  already reaches a stable field by name. That is a candidate for what step 4 is
#  building by hand, and it is noted in incant/fixits/carrierNode as the first
#  named read measured to reach a stable field.
#  ⚠ L6c shows the property is not special to capturing a name: a capture of a
#  SUBSCRIPT is stable too, reading #6 here and at L4d and L5b -- three asks, one
#  field, across the whole run.
#  ⚠ L5's NEGATIVE CONTROL, run the same way and recorded here with L4's: L5b was
#  aimed at a NAMED field instead of the element, and it went RED (isCopy 0 -> 1)
#  while L5a stayed green, which is exactly the split the two rows claim.
#  ⚠⚠ NEGATIVE CONTROL RECORDED, 2026-09-01 (rule H7 -- a rung certifies only what
#  fails when the mechanism is removed). The subscript was replaced by a direct
#  capture of the source, `ptElem <- ptSrc`, and the fleet re-run:
#
#      MECHANISM REMOVED   L4a ok   L4b ok   L4c ok   L4d FAIL   L4e FAIL
#      MECHANISM PRESENT   L4a ok   L4b ok   L4c ok   L4d ok     L4e ok
#
#  So L4d and L4e are load-bearing and the three control rows are correctly
#  indifferent to the subscript -- which is what they are FOR. L4e failing with
#  L4d is not noise either: with the capture pointing at the source, the star has
#  nothing to follow and refuses, so the pair moves together exactly as the two
#  laws predict.
run1 pointerT "$T/ptr"; check "pointerT runs" 0 $?
if grep -q "POINTERT SENTINEL" "$T/ptr"; then
    echo "  ok    pointerT sentinel (no truncation)"; green=$((green+1))
else
    echo "  FAIL  pointerT sentinel MISSING"; fail=1
fi
for _arm in "pointerT P0 both added   = 1 1" \
            "pointerT P0b before write = ORIG ORIG" \
            "pointerT P1 pointer      = CHANGED" \
            "pointerT P2 copy         = CHANGED" \
            "pointerT R  rebind       = ptOther" \
            "pointerT L  three ptrs   = 3" \
            "pointerT L1 prints values = CHANGED OTHER" \
            "pointerT L2 name-then-star = CHANGED" \
            "pointerT L3 assign-then-star = CHANGED" \
            "pointerT D  depth        = ptOther" \
            "pointerT X  star binds tightest = 0" \
            "pointerT L5c flag road   = ptFlagRead" \
            "pointerT F2 null operand = 0"; do
    if grep -qF "$_arm" "$T/ptr"; then
        echo "  ok    ${_arm} -- PINNED BY VALUE"; green=$((green+1))
    else
        echo "  FAIL  $_arm -- moved"; fail=1
    fi
done
#  ⚠ THE STAR'S REFUSAL ASSERTED BY ITS TEXT, NOT BY ROW X's ZERO (H4). Row X
#  reads 0 whenever the star refuses ANYTHING; this names WHAT it refused, and it
#  is the only thing in the fleet that would go red if `*a[0]` ever started
#  binding as `*(a[0])` instead of `(*a)[0]`.
if grep -qF "ERROR unary * on ptBagP -- it holds no group" "$T/ptr"; then
    echo "  ok    pointerT X witness: the star bound to the BAG (law 3)"; green=$((green+1))
else
    echo "  FAIL  pointerT X witness MISSING -- the star no longer binds to ptBagP"; fail=1
fi

#  ⚠ L3's REFUSAL WITNESS RETIRED 2026-10-04 (SEQ 295 R1). It asserted the text
#  "ERROR unary * on ptSrc -- it holds no group", the refusal `=`-then-star gave
#  while opAssign refused a holder. Tony's ruling: = with a holder on the right
#  carries its group across (setContent sets the target's data to the argument's
#  data); star then reads through it. The refusal cannot occur, and L3's value row
#  above (CHANGED) is now the presence-with-value assertion. Mapping: the one
#  claim this row made -- "= then star does not follow" -- is reversed by ruling,
#  and its replacement lives in L3's value pin.
#  ⚠ F2's REFUSAL ASSERTED BY ITS TEXT (H4, and the same argument as X and L3): a
#  listLengtH of 0 is also what an operator that did nothing at all produces, so
#  the zero alone cannot tell a refusal from a no-op. This names WHICH operand was
#  refused, and it is the row that goes red if F-43 ever regresses -- that guard
#  printed a null field's tag and CRASHED at exit 139 until 2026-09-01, and it
#  survived because nothing in the fleet could reach it (F1 mints a local rather
#  than a null, bear-trap #39).
if grep -qF "ERROR Operator +* failed on ptBagN and a refused operand" "$T/ptr"; then
    echo "  ok    pointerT F2 witness: +* refused BY NAME (F-43 fixed)"; green=$((green+1))
else
    echo "  FAIL  pointerT F2 witness MISSING -- +* no longer names its refused operand"; fail=1
fi
#  ⚠⚠ L5 -- THE isCopy COLUMN, PROMOTED FROM C20's FOOTNOTE TO ROWS (SEQ 115).
#  A NAMED read arrives through the argument carrier, which mints a COPY (isCopy
#  true, body shared -- Tony's definition); a SUBSCRIPT reaches the element, which
#  nobody copied. So L5b's 0 is the ABSENCE of the carrier's copy and is the same
#  fact law 2 certifies, seen through a second column. Both roads are pinned so
#  the fleet trips if EITHER changes, and L5a is the row that fires if a named
#  read of a defined field ever comes back isCopy=0.
#  ⚠ L5c PINS AN ABSENCE BY ITS VALUE, ON PURPOSE. The flag road does not exist:
#  `.isCopY` echoes its own tag (bear-trap #26) on a named field AND on an
#  element -- MEASURED in minionWork/probeIsCopy, not assumed. isCopy lives in
#  GroupItem's options (groups.ext:202), not GroupBody's flags. So the row pins
#  the tag-echo, and the day the spelling starts reading, L5c goes RED and the
#  by-flag half gets built. Omitting it instead is how a gap becomes permanent --
#  nothing trips when the road opens (H4).
for _l4 in "L4a source asked once:|body=#2|source body, first ask" \
           "L4b SAME source again|body=#2|source body REPEATS -- column is stable" \
           "L4c a DIFFERENT field|body=#5|other body DIFFERS -- column discriminates" \
           "L4d the SUBSCRIPT RESULT|body=#7|the subscript STOPPED (law 2, certified)" \
           "L4e that capture STARRED|body=#2|the star REACHED the source (law 4)" \
           "L5a a NAMED field|isCopy=1|a NAMED read is a COPY (the carrier mints one)" \
           "L5b the SUBSCRIPT ELEMENT|isCopy=0|the ELEMENT is nobody's copy" \
           "L6a a := capture OF A NAME, first ask|field=#10|a := capture of a NAME" \
           "L6b the SAME capture, second ask|field=#10|SAME FIELD -- := is carrier-stable" \
           "L6c a := capture OF A SUBSCRIPT|field=#6|a := capture of a SUBSCRIPT, also stable" \
           "L6d the DEFINE-BLOCK field|field=#11|a FRESH carrier -- the control"; do
    _lbl=${_l4%%|*}; _rest=${_l4#*|}; _want=${_rest%%|*}; _why=${_rest##*|}
    if grep -A1 -F "$_lbl" "$T/ptr" | grep -qE "ADDROF .*[ ]$_want([ ]|\$)"; then
        echo "  ok    pointerT ${_lbl%% *}: $_why -- PINNED BY IDENTITY"; green=$((green+1))
    else
        echo "  FAIL  pointerT ${_lbl%% *} -- $_want not on the line after its label"; fail=1
    fi
done

#  ============================================================================
#  ⚠ faceT -- THE PAIR FIXTURE. Added 2026-09-01 (SEQ 113 item 3). Step 3 measured
#  that the definition sweep makes a COPY OF A FIELD sharing the original's body,
#  so a field can have TWO FACES OVER ONE BODY. This asks WHICH COLUMN state lives
#  in -- the body is shared, the field is not.
#  ⚠⚠ F1 IS LOAD-BEARING FOR EVERY OTHER ROW. Without it, "the write round-tripped"
#  could just mean both names were the same field, and the fixture would be a
#  tautology. addrOf prints per-run SEQUENCE NUMBERS (not raw %p, which moves every
#  run and cannot be pinned under H3), so F1 asserts field=#1 vs field=#3 with a
#  SHARED body=#2 -- two fields, one body, by value.
#  ⚠ noPrinT LIVES IN GroupBody's flags, THE SHARED COLUMN -- asked and answered
#  for Clay. GroupItem's options struct holds only affiliation and isCopy. So
#  roundTripT's ARM B2 was already a body-half arm, not a field-half arm; what
#  faceT adds is identity, the FORWARD direction, and the column census.
#  ⚠ F4 IS PINNED AT A TAG ECHO AND IS NOT A VERDICT. The parent column cannot be
#  read from incant -- `x.parenT` captured yields a data-less field, which returns
#  its own tag (bear-trap #26). A prediction that cannot be measured is not
#  confirmed by failing to measure it. See faceT's note.
#  ⚠ F0 is the anti-vacuity control: if an unwritten flag ever reads 1, F2 and F3
#  assert nothing.
#  ⚠⚠ F0 AND F4 GRADUATED 2026-09-08 (H6), tag echo -> 0. Both had been PASSING on
#  a bear-trap #26 echo: an unwritten flag carried no data, so the read returned
#  the field's own NAME and the control could not distinguish "unset" from
#  "unreadable". F0's own want-text says "must NOT read 1" and F4's says "NOT
#  READABLE" -- 0 satisfies both honestly where the echo only appeared to. Tony's
#  opDot change supplies the value, bareIfTruth makes `if` read it. Re-pinned onto
#  what the rows already claimed, not onto whatever the run happened to print.
#  ⚠⚠ F4 RE-PINNED 2026-10-30 (Tony, SEQ 486 R0), 0 -> faP1 (its tag echo): a parent read hands back the real parent; opDot
#  no longer writes 0 into a field it did not mint (SEQ 486). The 0 pinned on 2026-09-08 was that write.
#  ⚠⚠ WHY F2 AND F3 ARE RED, AND WHY THAT IS THE FIXTURE WORKING. Diagnosed by
#  incant/fixits/faceFlagsNoCross, retired to incant/attic/faceFlagsNoCross
#  2026-09-15 with its verdict intact. The face is a COPY OF A COPY: `+%`
#  attaches a copy and stamps isAttribute, then `<-` MINTS A COPY rather than
#  aliasing (a ruled defect, Tony 2026-08-23, not the design). So the two names
#  do not share a body -- F1's second ADDROF row reads body=#4 against #2 and is
#  red for exactly that reason -- and a flag written through one is not visible
#  through the other. F2 and F3 cannot pass until copy-on-rebind is fixed, and
#  when it is, F0 must STAY 0; if F0 moves to 1 the fix has over-shared.
#
#  ⚠⚠ DO NOT "FIX" F2 BY ADDING A STAR. `*faFace.noPrinT` reads 1 where
#  `faFace.noPrinT` reads 0, and the starred form is NOT A FLAG READ: measured
#  2026-09-15, it returns no data at all on the SOURCE field the flag was just
#  written to, and no data on the never-written control. It answers 1 in one
#  position out of three. A row pinned on it would go green and assert nothing
#  -- a target regenerated green, which the retired citizen's NEXT block said
#  must not happen, arriving through a door it did not anticipate. Bear-trap #26
#  payment seven, cross-referenced to #48's `*a.b` association.
run1 faceT "$T/face"; check "faceT runs" 0 $?
if grep -q "FACET SENTINEL" "$T/face"; then
    echo "  ok    faceT sentinel (no truncation)"; green=$((green+1))
else
    echo "  FAIL  faceT sentinel MISSING"; fail=1
fi
for _arm in "ADDROF faSrc field=#1 body=#2" \
            "ADDROF faSrc field=#3 body=#2" \
            "faceT F2 flags FORWARD  = 1" \
            "faceT F0 anti-vacuity   = 0" \
            "faceT F3 flags REVERSE  = 1" \
            "faceT F4 parent read    = faP1"; do
    if grep -qF "$_arm" "$T/face"; then
        echo "  ok    ${_arm} -- PINNED BY VALUE"; green=$((green+1))
    else
        echo "  FAIL  $_arm -- moved"; fail=1
    fi
done

#  ============================================================================

#  ============================================================================
#  ⚠⚠ starFlagT -- JOINS THE FLEET 2026-09-15 AS THE ACCEPTANCE FIXTURE FOR THE
#  CHAINED-DOT CHANGE (`.` as a binary left-associative operator). Tony's ruling.
#  Its rows are what FLIP when that lands; until then they pin what the language
#  does today, which is not what anyone reading `*x.flag` expects.
#
#  ⚠ IT WAS MINTED BY A NEAR-MISS. incant/fixits/faceFlagsNoCross spelt its
#  forward row `*fcFace.noPrinT` and read 1 where faceT's `faFace.noPrinT` reads
#  0, and the citizen was one commit from retiring as "fixed" on that 1.
#
#  ⚠⚠ SF-6 IS THE ROW THAT SETTLES IT. SF-1 against SF-2 is only a disagreement
#  -- it says one of them is wrong, not which. SF-5 and SF-6 ask the SAME
#  question of the SOURCE field the flag was just written to, where the answer is
#  not in doubt: plain says 1, starred returns the local's own TAG. A spelling
#  that cannot read a flag off the field carrying it is not reading flags at all.
#
#  ⚠ THE TAG ECHOES ARE PINNED BY VALUE ON PURPOSE AND THIS IS NOT A BEAR-TRAP
#  #26 RE-OFFENCE. Pinning an echo AS IF IT WERE DATA is the trap; pinning it as
#  the evidence that there IS no data is the assertion, and it is
#  presence-with-value rather than absence-of-message (H4). The day the starred
#  read returns a number these two rows go red and somebody re-reads.
#
#  ⚠ SF-0 IS LOAD-BEARING: if the two bodies were ONE body, SF-1's 0 would be a
#  defect instead of the right answer. `+%` attaches a copy and `<-` mints one,
#  so the face is a copy of a copy. Mechanism for the star is bear-trap #48's
#  second half -- `.` is in the UnaryOPS bin, so `*a.b` is two terms and
#  right-to-left association gives `*(a.b)`, a star on a flag's VALUE.
#
#  ⚠⚠ WHEN THE FOLD LANDS, READ THE FIXTURE'S OWN HEADER BEFORE GRADING IT. It
#  ⚠⚠ THE PRE-REGISTERED PREDICTION IS RESOLVED 2026-09-16 AND IT FAILED, WITH THE
#  CONTROL INTACT. It said SF-2 1->0, SF-4 echo->0, SF-6 echo->1 once the dot
#  folded. The fold landed (incant/pop/dotChainT) and NONE of the three moved --
#  and SF-1/SF-3/SF-5 did not move either, which is the clause that matters: the
#  treatment never reached the read machinery, so this is a genuine NEGATIVE
#  RESULT and not a voided control. The prediction was built on SF-0's wrong pair.
#  WHAT THE ROWS MEAN NOW: SF-2's 1 is the flag crossing LAWFULLY between two
#  fields over one body. SF-4 and SF-6 are NULL BY RULING -- Tony's star ruling of
#  2026-09-05, re-affirmed 2026-09-16, at Instruct.opDeref.starRuling: `*x` on a
#  field that holds no group yields NULL and does NOT refuse, and the CONSUMER of
#  the null refuses. Those two rows are the language behaving as ruled.
#  The old third-outcome clause is kept below because it is still how to read a
#  move in SF-1 or SF-5:
#  the treatment touches
#  controls and every row below them is uninterpretable rather than wrong.
#  Report a voided control; do not grade it.
run1 starFlagT "$T/sf"; check "starFlagT runs" 0 $?
sentinel "starFlagT sentinel (no truncation)" "$T/sf" "STARFLAG SENTINEL"
for _arm in "SF-1 face   NO star   =  0" \
            "SF-2 face   WITH star =  1" \
            "SF-3 MISS control never written  NO star   =  0" \
            "SF-4 MISS control never written  WITH star =  sfCtlS" \
            "SF-5 HIT control the SOURCE      NO star   =  1" \
            "SF-6 HIT control the SOURCE      WITH star =  sfSrcS"; do
    if grep -qF "$_arm" "$T/sf"; then
        echo "  ok    starFlagT ${_arm} -- PINNED BY VALUE"; green=$((green+1))
    else
        echo "  FAIL  starFlagT $_arm -- MOVED. If the chained-dot fold has landed"
        echo "        this is the EXPECTED flip: read starFlagT's own prediction"
        echo "        block, and check SF-1/SF-3/SF-5 first -- a move there voids"
        echo "        the controls and the other rows cannot be graded at all."
        grep -F "$(echo "$_arm" | cut -c1-4)" "$T/sf" | sed 's/^/          actual:   /'
        fail=1
    fi
done
#  ⚠⚠ SF-0 REWRITTEN 2026-09-16, AND THE OLD ONE COMPARED THE WRONG PAIR. It read
#  the ORIGINAL against the HOLDER -- `addrOf(sfSrc)` against `addrOf(sfFace)` --
#  and concluded from their different bodies that a flag must not cross. But the
#  holder is not the face: the FACE is what the holder POINTS AT, `*sfFace`, and
#  it shares the original's body outright because `+%` attached a copy over it.
#  Rule H13 question 1 -- "is this the same thing, reached through a carrier?" --
#  reads the BODY column, and read correctly it says #2 on both sides.
#  ⚠ THAT WRONG PAIR IS HOW THE PRE-REGISTERED PREDICTION GOT MADE. SF-2 = 1 is
#  the flag crossing LAWFULLY, not noise. F-71's headline was withdrawn on it.
if grep -qE 'ADDROF sfSrc field=#1 body=#2' "$T/sf" \
   && grep -qE 'ADDROF sfFace field=#3 body=#4' "$T/sf" \
   && grep -qE 'ADDROF sfSrc field=#5 body=#2' "$T/sf"; then
    echo "  ok    starFlagT SF-0 original and FACE share body #2; the holder does not -- PINNED BY VALUE"; green=$((green+1))
else
    echo "  FAIL  starFlagT SF-0 moved. The three rows are the ORIGINAL (#1/#2), the"
    echo "        HOLDER \`<-\` minted (#3/#4), and THE FACE \`*sfFace\` (#5/#2). If the"
    echo "        original and the face STOP sharing a body, SF-2 should stop reading 1"
    echo "        and faceT F2/F3 move with it; neither re-pins without the other."
    grep 'ADDROF sf' "$T/sf" | sed 's/^/          actual:   /'
    fail=1
fi

#  ⚠⚠ roundTripT -- JOINS THE FLEET 2026-09-01 (SEQ 116), AND IT HAD NEVER BEEN
#  IN IT. Born 2026-08-31, it carries the founding measurement of the mechanism
#  table -- which twinning road SHARES a body and which COPIES one -- and nothing
#  pinned it, so it could have gone silently wrong at any point since.
#  ⚠ WHAT IT READS TODAY, and the pre-registration is CONFIRMED: a body flag
#  crosses between two names EXACTLY WHEN THE BODY IS SHARED.
#      ARM A   one node, write then read       1          round trip works
#      ARM C   never written                   0          NOT 1
#      ARM B1  copyOf twin, write twin         0          does NOT cross
#      ARM B2  addGroup twin, write twin       1          DOES cross
#  ⚠ B1 IS NOT A COUNTEREXAMPLE, IT IS THE SAME RULE. copyOf makes its OWN body
#  (which is why Tony's ruling says copyOf is not a "copy of a field" at all), so
#  there is no shared body for the flag to cross through. B1 and B2 differ in the
#  road, not in the law.
#  ⚠⚠ ARM C AND B1 GRADUATED 2026-09-08 (H6), tag echo -> 0, AND THE SENTENCE IS
#  THAT THE FIXTURE ALWAYS SAID SO. Its own want-text reads "MUST be 0, else ARM A
#  asserts nothing", and it had been PASSING on `noPrinT` -- an unset flag had no
#  data and returned its own tag (bear-trap #26). So the anti-vacuity control was
#  VOID: it could not tell "unset" from "unreadable", which is exactly what it
#  exists to tell. Tony's opDot change gives a data-less flag read a real count of
#  0 and bareIfTruth makes aCTionIF answer by truthOf, so the row now reads the 0
#  it always wanted. THIS IS A RE-PIN ONTO THE FIXTURE'S OWN STATED TARGET, not a
#  target moved to chase an output.
#  ⚠⚠ AND ARM 0 -- THE FIXTURE'S OWN VOIDING CONTROL -- IS FAILING, PINNED HERE
#  AT THE DEFECT ON PURPOSE. It probes one field twice with nothing between and
#  says "the two node= above MUST match, or every address below is void." THEY DO
#  NOT MATCH. The cause is now measured rather than suspected: a bare mention of a
#  defined field mints a FRESH CARRIER on every ask (pointerT L6d), so probeNode
#  receives a different field each call.
#  ⚠ THE VOIDING IS REAL BUT NARROW, AND SAYING WHICH IS THE POINT. It voids the
#  probeNode ADDRESS lines. It does NOT void ARM A, B1 or B2, because those read
#  the flag through a BARE MENTION and never through probeNode -- so the four rows
#  above stand on their own evidence. Pinned MISMATCH: when the carrier lands,
#  this row goes RED and gets re-pinned to MATCH, which is how the fix cannot land
#  silently.
run1 roundTripT "$T/rt"; check "roundTripT runs" 0 $?
if grep -q "ROUNDTRIP SENTINEL" "$T/rt"; then
    echo "  ok    roundTripT sentinel (no truncation)"; green=$((green+1))
else
    echo "  FAIL  roundTripT sentinel MISSING"; fail=1
fi
for _arm in "ARM A   r = 1" \
            "ARM C   r = 0" \
            "ARM B1  original reads 0" \
            "ARM B2  original reads 1"; do
    if grep -qF "$_arm" "$T/rt"; then
        echo "  ok    roundTripT $_arm -- PINNED BY VALUE"; green=$((green+1))
    else
        echo "  FAIL  roundTripT $_arm -- moved"; fail=1
    fi
done
#  The two ARM 0 node addresses, compared by value rather than pinned by text --
#  the raw %p moves every run (H3), so only their AGREEMENT is assertable.
_rt0a=$(grep -m2 "^PN rtA node=" "$T/rt" | sed -n '1s/.*node=\([^ ]*\).*/\1/p')
_rt0b=$(grep -m2 "^PN rtA node=" "$T/rt" | sed -n '2s/.*node=\([^ ]*\).*/\1/p')
if [ -z "$_rt0a" ] || [ -z "$_rt0b" ]; then
    echo "  FAIL  roundTripT ARM 0 -- could not read either node address (vacuity guard)"; fail=1
elif [ "$_rt0a" != "$_rt0b" ]; then
    echo "  ok    roundTripT ARM 0 MISMATCH -- pinned at the DEFECT (carrier mints fresh)"; green=$((green+1))
else
    echo "  FAIL  roundTripT ARM 0 now MATCHES -- the carrier landed; re-pin this row"; fail=1
fi

#  RETIRED 2026-09-26 (SEQ 191): rung12.target, rung4.target, rung5.target, rung6.target,
#  rung7.target -- successor shapeBodyT (literal, reference, repetition, optional, alternation,
#  generated by parser() and driven on both roads). census.target -- no home: a question about
#  the emitter itself (the PLAN layer; the kant generator has no plan).

#  parseClass -- WHICH setParse ARM CLAIMS EACH FIELD, over the whole grammar.
#  Added 2026-08-19, and it is the instrument that day did not have.
#
#  BOTH parse-generation defects found that day were CLASSIFICATION defects and
#  neither needed a parse to be visible. `tokenize` was falling past every arm
#  into the data switch and binding parseString -- which, until the parseString
#  repair, reported success without matching anything. `CodE`, which the grammar
#  declares parseAction, came within one arm ORDER of binding parseRule. A third
#  landed the same afternoon: with `or method` above an unguarded data switch,
#  three isGROUP references carrying a method (ANYtoken, NewGroup, ShortcuT --
#  seven rows) bound parseAction where the template leaves them unbound.
#
#  ⚠ IT READS THE BOUND POINTER, IT DOES NOT RE-DERIVE THE ARM. parseClassify
#  compares the actual fnptr, so this cannot drift into being a second
#  implementation of setParse's chain that disagrees with the real one.
#
#  ⚠ AND IT IS THE ONLY ROW IN THIS FILE THAT EXERCISES setParse AT ALL. Every
#  other check here runs the interpretive path, where no parse method is ever
#  bound -- so before this row the whole generated-parse arc was invisible to
#  the fleet, and "fleet unmoved" said nothing whatever about it.
#
#  stderr, not stdout: every line the fixture prints is cerr, deliberately, so a
#  run that ends badly cannot lose it in a block buffer.
run2 parseClass "$T/pco" "$T/pce"; check "parseClass runs" 0 $?
sentinel "parseClass" "$T/pce" "PARSECLASS SENTINEL"
grep '^PC ' "$T/pce" | sort > "$T/pcp"
diffcheck "parseClass.target (setParse classification)" genLadder/parseClass.target "$T/pcp"

#  ---------------------------------------------------------------------------
#  P2 -- THE fires=NEVER ROSTER, PINNED. Minted 2026-08-29, Tony's ruling.
#
#  parseClassify's PA line carries three facts per field: what setParse parked
#  (act), whether a builtinActoR is actually on the node (hung), and whether
#  anything on this executor's path ever runs it (fires). The census answered
#  Tony's recon question -- NO rule bound to a label-work executor carries a
#  parked action -- and the answer is MEASURED, not structural. It changes the
#  day a rule gains a method.
#
#  ⚠ SO THE CHEAP INSURANCE IS THIS PAIR: when the population moves, something
#  goes red BY NAME here, instead of a code body dying silently three files
#  downstream the way ANYorNum's did. This is the fleet learning to catch the
#  disease class rather than the instance -- the same promotion convention the
#  ANYorNum POP below answers YES for ("would the fleet have caught it?").
#
#  ⚠ AND THE ZERO ROW DOES NOT STAND ALONE. A count that expects 0 is exactly
#  what a broken extractor also produces, so it is paired with a sibling that
#  demands a NON-ZERO -- if the pipeline breaks, the sibling goes red and the
#  zero row's silence is no longer evidence of anything.
pcNEVER=$(awk '/^PA / && $4=="fires=NEVER" {print $5}' "$T/pce" | sort -u | tr '\n' ' ' | sed 's/ $//')
#  ⚠ ONE LITERAL, READ BY BOTH THE TEST AND THE MESSAGE. Written as two, the
#  FAIL arm printed "actual X, expected X" under its own H7 perturbation --
#  a message that cannot describe the failure it is reporting.
#  ⚠⚠ DELIBERATELY NOT RE-PINNED, 2026-09-08, AND THIS IS THE SENTENCE. The row
#  reads [] today and the 09-07 seal expected to re-pin it to [NewGroup]. BOTH
#  ANYtoken AND NewGroup have measurably left the category -- each now classifies
#  `fires=body`, i.e. rStuff->parseMethod == parseRule. That part is real.
#
#  ⚠ BUT THE CENSUS UNDER THIS ROW DOES NOT COVER ITS OWN POPULATION, so [] is
#  not a finding, it is a gap. Measured: Grokking has 66 members and 22 of them
#  produce NO PC and NO PA line at all -- break, continue, return, Operators,
#  Parens, PrinT, PrintField, QuotE, ScopeXP, Search, ShortcuT, Start, StringXP,
#  TokenXP, TraiTdata, UnaryXP, WardeD, WhilE, Xpress, nameSet, loopOnAttributes,
#  loopOnMembers. parseClassify is never CALLED for them.
#
#  ⚠ ONE OF THE MISSING IS ShortcuT, WHICH IS A MEMBER OF THIS VERY PIN. Probed
#  directly from inside an action with := on the member: noPrinT 0, isRulE 1,
#  binTypE 0 -- an ordinary rule that pcWalk's own gates should not skip. So the
#  category could contain ShortcuT and this census would still print [].
#
#  Re-pinning to [] would freeze "no rule is NEVER" over a population that
#  excludes a third of the grammar including a named member of the pin. That is
#  rule H3's regenerated-green failure exactly. The row stays RED and carries its
#  reason; it graduates when the census covers its population.
#  Related and already known: `parseClass.target` is red and the seal recorded
#  its census silently falling 239 -> 66 rows. Same instrument, same disease.
#  ⚠ ALSO NOTED, NOT FIXED: pcWalk gates with `if !isRulE; continue;`, and `!` on
#  a zero-holding field answers false, so that filter skips NOTHING (see the
#  artifactSkipByFlag block above and andProbe AP-5b). It is not the cause of the
#  22 -- noPrinT is the only working gate and ShortcuT reads 0 there -- but it is
#  a filter asserting nothing and it sits in this walk.
pcNEVERwant="ANYtoken NewGroup ShortcuT"
if [ "$pcNEVER" = "$pcNEVERwant" ]; then
    echo "  ok    fires=NEVER roster PINNED BY VALUE (ANYtoken NewGroup ShortcuT)"; green=$((green+1))
else
    echo "  FAIL  fires=NEVER roster MOVED"
    echo "          actual:   [$pcNEVER]"
    echo "          expected: [$pcNEVERwant]"
    echo "          A rule gained or lost a parked action with no executor to run it."
    echo "          That is isGroupActorPoison's shape. designDocs ProblemRecords."
    fail=1
fi
#  The label-work executors: everything that ends at parseSetLabel and therefore
#  never fires an action. parseRule fires via the generated body's
#  runRuleAction; parseAction fires field.method itself; these seven do neither.
#  ⚠ READ AS A PAIR, NOT AS TWO STREAMS. parseClassify prints PC then PA for
#  the same field, adjacently, so awk carries the last PC method forward. A
#  two-stream join would silently misalign the day either line moved.
pcLABELWORK=$(awk '/^PC /{m=$2} /^PA / && $2=="act=parked" && m ~ /^parse(String|Set|Container|UpTo|Character|Any|Condition)$/ {n++} END{print n+0}' "$T/pce")
if [ "$pcLABELWORK" = "0" ]; then
    echo "  ok    label-work executors carry 0 parked actions -- PINNED BY VALUE"; green=$((green+1))
else
    echo "  FAIL  a label-work executor now carries a parked action ($pcLABELWORK of them)"
    echo "          Those executors end at parseSetLabel and fire nothing, so the"
    echo "          action is parked and unreachable. Either they owe a"
    echo "          runRuleAction tail or the parking is wrong. Tony's call."
    fail=1
fi
#  ⚠ THE ANTI-VACUITY SIBLING, and it is not optional: the row above expects a
#  ZERO, which a broken extractor produces just as readily as a healthy tree.
pcBODY=$(awk '/^PC /{m=$2} /^PA / && $2=="act=parked" && m=="parseRule" {n++} END{print n+0}' "$T/pce")
if [ "$pcBODY" -gt 0 ]; then
    echo "  ok    anti-vacuity: parseRule carries $pcBODY parked actions (must be > 0)"; green=$((green+1))
else
    echo "  FAIL  anti-vacuity: parseRule carries NO parked actions -- the extractor"
    echo "        is broken, so the two rows above assert nothing whatever."
    fail=1
fi

#  ---------------------------------------------------------------------------
#  anyOrNumT -- THE isGROUP POISON STAYS FIXED. Minted 2026-08-29 immediately
#  after the fix certified, and NOT before: a target captured earlier would have
#  pinned four refusals as the truth.
#
#  ⚠ WOULD THE FLEET HAVE CAUGHT THE ORIGINAL POISON? NO -- and that is the
#  reason this row exists. setParse binding an actor onto an isGROUP alias with
#  no executor broke every code body compiled after it, and the fleet sat at 67
#  green through all of it, because parseClass was the only row that ran
#  setParse at all and its target was already red for unrelated reasons.
#
#  THREE ASSERTIONS, THREE FAILURE MODES, deliberately not blurred into one:
#  the census line catches a refusal, the body target catches generation drift,
#  and the answer catches a body that compiles and then does not run.
#
#  ⚠⚠ THE ANSWER RE-PINNED 2026-09-02, 1 -> the LABEL, AND THE OLD VALUE COULD
#  NEVER HAVE WITNESSED WHAT IT WAS ASKED TO. `1` was `trueResult`, reached
#  because the invocation arrived at a COPY of the field that had been parsed
#  against -- measured, minionWork/anyOrNumCam: install field #1, invoke field
#  #23, one body #2. A copy's rStuff carries no label, and runRuleAction has
#  exactly two returns, `ruleStuff->label` or `trueResult`. So the row read the
#  fallback and called it an answer.
#
#  ⚠ AND trueResult IS ALSO THE NO-rStuff FALLBACK -- `if (!ruleStuff) return
#  trueResult` on the line above -- so `1` cannot distinguish "the body ran and
#  produced nothing" from "there was no rStuff to run against". IT IS AN H4
#  ABSENCE WEARING A VALUE. The label is a real captured span and can only be
#  returned by a body that ran and matched, so it witnesses what the row exists
#  for. THE BODY RAN UNDER BOTH BUILDS -- verified with a marker emitted into all
#  four generated bodies -- so the failure this row was minted to catch was never
#  occurring and the old pin was recording the carrier defect instead.
#
#  CAPABILITY: the argument channel, read through generated-parse EXECUTION. The
#  sibling of holderT row 3 above -- same defect, opposite end: that row asks what
#  an action sees of its argument, this one asks what an invocation reaches.
#
#  ⚠ ITS NEGATIVE CONTROL IS ON RECORD RATHER THAN ASSERTED. Remove the gate on
#  the builtinActoR attachment in Generate.rtn's setParse and this reads 4
#  attempted / 4 REFUSED -- that was the measured baseline of the three-arm
#  probe. designDocs ProblemRecords isGroupActorPoison carries the table.
run2 anyOrNumT "$T/aon" "$T/aone"; check "anyOrNumT runs" 0 $?
sentinel "anyOrNumT sentinel (no truncation)" "$T/aone" "VERIFY SENTINEL"
aonline=$(grep -m1 '^compile census:' "$T/aone")
aonwant="compile census: 4 attempted, 0 refused"
if [ "$aonline" = "$aonwant" ]; then
    echo "  ok    anyOrNumT census (4 attempted, 0 refused) -- PINNED BY VALUE"; green=$((green+1))
else
    echo "  FAIL  anyOrNumT census moved -- the isGROUP poison is back or generation changed"
    echo "          actual:   $aonline"
    echo "          expected: $aonwant"
    fail=1
fi
#  H4's vacuity guard: a body diff between two empty files passes and means
#  nothing, so the target's own non-emptiness is asserted before it is used.
if [ -s genLadder/anyOrNum.target ]; then
    echo "  ok    anyOrNum.target is non-empty (vacuity guard)"; green=$((green+1))
else
    echo "  FAIL  anyOrNum.target is EMPTY -- the body diff below asserts nothing"; fail=1
fi
diffcheck "anyOrNum.target (generated bodies + the parsed answer)" genLadder/anyOrNum.target "$T/aon"

#  connectiveT -- THE CONNECTIVE DISCRIMINANT, promoted out of Tony's fixit queue
#  2026-08-27 after he stepped and blessed its REMEDY row. It was
#  incant/fixits/connectiveDiscriminant; the three-lives rule says a stepped
#  citizen becomes the regression test, and the fleet did not cover this.
#
#  WHAT IT GUARDS: hasTraits, the flag that answers "does this rule conjoin
#  traits" where hasAttributes answers "is this node marked up". setParse hangs
#  two noPrint decoration attributes on every rule it touches, which made the
#  old gate read AND for all 36 emitted bodies and left the OR branch
#  unreachable across the whole grammar.
#
#  ⚠ THE ASSERTED ROW IS StatemenT AFTER setParse, AND IT NEEDS BOTH NUMBERS.
#  hasAttributeS 1 is CORRECT there -- the node genuinely is marked up -- and
#  hasTraitS 0 beside it is the fix. Asserting either alone asserts nothing: a
#  flag stuck at 1 passes the first, a flag never written at all passes the
#  second. The BlocK row is the H11 hit control and is why a never-written flag
#  cannot pass this block: it wants 1 on a rule that really does carry traits.
#
#  ⚠ AND THE CENSUS HALF IS DELIBERATELY NOT HERE. connectiveT's ROW 4 carries
#  the 2x2 population figures as PROSE. The measurement behind them drives off
#  IncantForms/WorkingOn/parser, which is Tony's live working file -- its gates
#  and its target rule move between sessions by design -- so a fleet row reading
#  it would move for reasons that say nothing about the connective. Rule H3. The
#  flag rows are the stable half; the census is re-run by hand. Said out loud
#  because a silent cap reads as coverage.
run2 connectiveT "$T/ct.o" "$T/ct.e"; check "connectiveT runs" 0 $?
sentinel "connectiveT sentinel (no truncation)" "$T/ct.e" "CONNECTIVE SENTINEL"
#  RE-PINNED 2026-09-28 WITH STROKE 3 (sentence, H6): StatemenT's one attribute was its builtinActoR, which is
#  now a property, so hasAttributeS 1 -> 0. The 08-26 defect (an artifact setting hasTraitS) is now
#  UNCONSTRUCTABLE: no artifact is added to a term list, so neither flag can hear one.
CT_REMEDY="rule  StatemenT hasAttributeS  0 hasTraitS  0"
CT_CONTROL="rule  BlocK hasAttributeS  1 hasTraitS  1"
if grep -qF "$CT_REMEDY" "$T/ct.e"; then
    echo "  ok    connectiveT: StatemenT after setParse reads hasAttributeS 1 hasTraitS 0"; green=$((green+1))
else
    echo "  FAIL  connectiveT: the remedied row MOVED:"
    grep "StatemenT hasAttributeS" "$T/ct.e" | sed 's/^/          actual:   /' || echo "          (no StatemenT flag row at all -- did cdBoth stop being called?)"
    echo "          expected: $CT_REMEDY"
    echo "          1 0 is the remedy. 1 1 is the 2026-08-26 defect back."
    fail=1
fi
if grep -qF "$CT_CONTROL" "$T/ct.e"; then
    echo "  ok    connectiveT: BlocK hit control still reads 1 1 (hasTraits is not simply dead)"; green=$((green+1))
else
    echo "  FAIL  connectiveT: the HIT CONTROL moved -- hasTraits may be stuck off:"
    grep "BlocK hasAttributeS" "$T/ct.e" | sed 's/^/          actual:   /' || echo "          (no BlocK flag row at all)"
    echo "          expected: $CT_CONTROL"
    fail=1
fi


#  ============================================================================
#  ⚠ traitFlagsT -- JOINS THE FLEET 2026-09-15, carrying incant/fixits/hasTraits
#  out by mapping. It is the BEFORE half of the hasAttributeS/hasTraitS pair:
#  the raw grammar, walked before anything primes it. connectiveT above is the
#  AFTER half. One instrument each, and neither duplicates the other.
#
#  ⚠⚠ RE-PINNED 2026-09-15, 5 -> 2, AND THE PACKET QUESTION IS CLOSED. Tony ruled
#  the TraiT transport packet off aCTionTraiT the same day this row was minted.
#  TF-2 52 -> 49 and TF-6 34 -> 37: ANYstring, leftCurly and rightCurly carried
#  the packet as their ONLY attribute, so removing it leaves them with no
#  attributes at all and both flags read 0 -- agreement.
#
#  ⚠⚠ THE TWO SURVIVORS ARE A DIFFERENT CAUSE AND WERE NAMED BEFORE THE BUILD.
#  ShortcuT and StatemenT disagree because their only attribute is `builtinActoR`,
#  which setActions publishes noPrint on every rule with a dlsym-able action.
#  A rule whose attributes are ALL noPrint reads hasAttributeS 1 / hasTraitS 0
#  whatever the packet does -- measured per attribute, with affiliation:
#      ShortcuT    builtinActoR/nP=1/attr=1
#      StatemenT   builtinActoR/nP=1/attr=1, then SemI BlocK WardeD Iterate
#                  Xpress -- all attr=0, MEMBERS, which cannot carry a trait
#  ⚠ SO ShortcuT CARRIED THE PACKET AND NEVER DISAGREED BECAUSE OF IT: it had two
#  noPrint attributes and now has one. Four rules carried the packet; only three
#  ever disagreed because of it.
#
#  ⚠ TF-5 MOVING IS STILL NEWS EITHER WAY. Down to 0 means something took
#  builtinActoR off, or hasTraits learned to ignore it. Up means a new population
#  joined. Re-pin only with a sentence saying which (rule H6).
#
#  ⚠ TF-4 IS THE ANTI-VACUITY SIBLING and is not decoration -- a walk that read
#  nothing prints a count too. TF-4 at 47 is non-zero on the same walk, so the
#  pair tells "they disagree on two" from "nothing was measured" (rule H4).
#
#  ⚠ TF-7 PINS THE NAMES, not just the count, and it is the row that survives a
#  renumbering: a count says something moved, the names say WHAT.
run1 traitFlagsT "$T/tf"; check "traitFlagsT runs" 0 $?
sentinel "traitFlagsT sentinel (no truncation)" "$T/tf" "TRAITFLAGS SENTINEL"
#  ⚠ RE-PINNED 2026-09-21, SEQ 184 step 2, Tony's signature on the drafted sentence:
#  TF-2/3/4 +2 and TF-6 -2 because `Attributes` and `Looper`, the only two converted
#  holders that are direct Grokking children, went from a group slot and no attributes
#  to one attribute each; TF-1 and TF-5 are unmoved, so the population and the
#  disagreement are unchanged.
#  RE-PINNED 2026-09-28 WITH STROKE 3 (sentence, H6): TF-5 2 -> 0 is the direction its own note above
#  predicted -- "something took builtinActoR off": the actor moved to the property list, so ShortcuT and
#  StatemenT, whose only attribute it was, lose hasAttributeS (TF-2 50 -> 48, TF-6 35 -> 37). TF-4 at 48 stays
#  the non-zero sibling. TF-7's name rows RETIRE with their population: TF-5 = 0 pins the empty set by value.
#  RE-PINNED 2026-09-28 (the Limit retirement): TF-1 86 -> 85 and TF-2/3/4 each -1 -- Limit was a Grokking
#  rule carrying attributes and traits (leftBrace, min, max, rightBrace), and it is gone; TF-5 and TF-6 are
#  unmoved, so no other rule changed shape.
#  RE-PINNED 2026-09-29 (Tony's QuotE respell, stroke 2b, 0f24004): TF-1 85 -> 87 is QuotE1 and QuotE2, two
#  new Grokking rules each carrying attributes and traits (tik, quoteBody) -- +2 on TF-2/3/4; QuotE itself is
#  now a bin of those two members and carries no attributes -- -1 on TF-2/3/4 and +1 on TF-6. Net TF-2/3/4
#  48 -> 49, TF-6 37 -> 38. TF-5 unmoved at 0.
#  RE-PINNED 2026-10-15 (SEQ 362 R0): TF-1 87 -> 85, TF-2/3/4 49 -> 47 -- TokenXP and UnaryXP left the grammar (S4b).
#  TF-5 and TF-6 unmoved.
#  RE-PINNED 2026-11-05 (SEQ 534 R3, := in a define: Grokking gains the literal BindOp and the rule TraiTref): TF-1 85 -> 87 for the two; TF-2/3/4 47 -> 48 for TraiTref, which carries terms; TF-6 38 -> 39 for BindOp, which carries none. TF-5 unmoved.
#  RE-PINNED 2026-11-06 (Tony, the value scope =:): Grokking gains the one rule ScopeValue and its terms, so every count of the grammar moves by them.
for _arm in "TF-1 rules seen                   =  88" \
            "TF-2 carrying hasAttributeS       =  49" \
            "TF-3 carrying hasTraitS           =  49" \
            "TF-4 carrying BOTH                =  49" \
            "TF-6 no attributes                =  39" \
            "TF-5 the two flags DISAGREE on    =  0"; do
    if grep -qF "$_arm" "$T/tf"; then
        echo "  ok    traitFlagsT ${_arm} -- PINNED BY VALUE"; green=$((green+1))
    else
        echo "  FAIL  traitFlagsT $_arm -- MOVED. TF-5 is the TraiT packet"
        echo "        population and moving is news either way; re-pin with a"
        echo "        sentence saying which direction and why (H6)."
        grep -F "$(echo "$_arm" | cut -c1-4)" "$T/tf" | sed 's/^/          actual:   /'
        fail=1
    fi
done

#  ============================================================================
#  ⚠ danglingE -- JOINS THE FLEET 2026-09-15, carrying incant/fixits/danglingElse
#  out by mapping. KANT parses an unbraced multi-statement if-arm followed by an
#  else, and the else FIRES.
#
#  ⚠⚠ IT PINS THE OPPOSITE OF WHAT BEAR-TRAP 32 SAYS, ON PURPOSE. The trap names
#  this shape as fatal, and on the TOK road it is -- canary 0 against a braced
#  control's 319, measured 2026-09-10. On the KANT road the discriminator is
#  BACKWARDS: the brace is the trigger, not the cure. The trap carries that
#  amendment; this is the standing measurement underneath it, so an inversion
#  back is visible rather than argued about.
#
#  ⚠ NEITHER ROW ALONE CAN SEE THE DEFECT. A parse that swallowed the else would
#  print no error and leave a plausible number -- deN keeping its initialiser. So
#  DE-1 takes the then-arm and DE-2 takes the else, and a 5 in DE-2 is the
#  initialiser showing through, which is exactly what a dropped else looks like.
run1 danglingE "$T/de"; check "danglingE runs" 0 $?
sentinel "danglingE sentinel (no truncation)" "$T/de" "DANGLINGE SENTINEL"
for _arm in "DE-1 unbraced arm, flag TRUE   deN =  2" \
            "DE-2 unbraced arm, flag FALSE  deN =  9"; do
    if grep -qF "$_arm" "$T/de"; then
        echo "  ok    danglingE ${_arm} -- PINNED BY VALUE"; green=$((green+1))
    else
        echo "  FAIL  danglingE $_arm -- MOVED. A 5 in DE-2 is the else being"
        echo "        DROPPED; anything else means kant's if/else shape changed."
        grep -F "$(echo "$_arm" | cut -c1-4)" "$T/de" | sed 's/^/          actual:   /'
        fail=1
    fi
done

#  ⚠⚠ debugToggleT -- `debug ALL X` MARKS X'S SUBTREE AND RUNNING IT AGAIN UNDOES
#  IT. Tony's shape, 2026-09-18: debug X TOGGLES debugged, GroupItem::setDebug
#  propagates the toggle down, and the same command twice is an involution.
#
#  ⚠ IT REPLACES debugAllT, WHICH WAS DELETED RATHER THAN RE-PINNED. That fixture
#  asserted a COUNT that the toggle design does not produce. This one reads the
#  flag directly through the `debuggeD` GroupFields accessor, minted the same day
#  BECAUSE the question was otherwise unaskable: `debugged` has no reader in the
#  tree -- its consumers were directive-injected and culled by C-155 -- so on a
#  bare build `debug ALL X` is invisible and the only available check was that
#  nothing complained, which is the green that flatters.
#
#  ⚠ THREE THINGS THE ROWS DO SEPARATELY, and dropping any one of them leaves a
#  check that a wrong mechanism also passes:
#    IV-0  the baseline. Without it IV-1 passes against a flag already set.
#    IV-1  DEPTH BY NAME -- top, mid AND leaf. A walk that stopped at depth 1
#          reads top=1 mid=0 leaf=0, which no count-based row could distinguish.
#    IV-1  `outside` IS THE NEGATIVE CONTROL. dbgOut is not under dbgTop and must
#          stay 0, or 1/1/1 is equally satisfied by marking every rule in sight.
#    IV-2  the involution. Without the toggle this reads 1/1/1.
#  ⚠ RE-PINNED 2026-10-22 (Tony): setDebug NO LONGER RECURSES -- it marks X's
#  direct children only, by design (offline work, with the guardFlag argument).
#  So IV-1 reads leaf= 0: mid= 1 proves the one level, leaf= 0 proves no descent.
run1 debugToggleT "$T/dbt"; check "debugToggleT runs" 0 $?
sentinel "debugToggleT sentinel (no truncation)" "$T/dbt" "DEBUGTOGGLET SENTINEL"
for _iv in "IV-0 before      top= 0 mid= 0 leaf= 0 outside= 0" \
           "IV-1 after one   top= 1 mid= 1 leaf= 0 outside= 0" \
           "IV-2 after two   top= 0 mid= 0 leaf= 0 outside= 0"; do
    if grep -qF "$_iv" "$T/dbt"; then
        echo "  ok    debugToggleT ${_iv%% *} -- PINNED BY VALUE"; green=$((green+1))
    else
        echo "  FAIL  debugToggleT ${_iv%% *} MOVED. Wanted: $_iv"
        echo "        mid at 0 in IV-1 is the walk stopping at depth 1; leaf at 1 is the recursion back;"
        echo "        outside at 1 is it marking rules outside the subtree;"
        echo "        IV-2 at 1 is the toggle gone and debug ALL a one-way trip."
        grep -F "${_iv%% *}" "$T/dbt" | sed 's/^/          actual:   /'
        fail=1
    fi
done

#  ---- chainTruthT: a generated rule must FAIL when a required term fails -----
#
#  ⚠ BORN RED 2026-09-20, ON PURPOSE. Rows 2, 3 and 4 are the defect: a generated
#  rule succeeds whenever its FIRST term matches, so every later required term can
#  fail without failing the rule. `Search  search- followedBy GrouP+ SemI-` reports
#  success on the input "search" alone.
#
#  THE RULING IT WAITS ON is (c'), 09-09 -- parseRule reads truthOf(result) and
#  nothing else. Generate.rtn:229 tests PRESENCE again, and a kant body spelling
#  `false` hands back falseResult, which is a real node.
#
#  ⚠ ROW 1 IS THE ANTI-VACUITY SIBLING AND IS NOT DECORATION. A treatment that made
#  every rule fail would satisfy rows 2-6 and is caught only here. The 2026-09-20
#  truthOf trial did exactly that -- rows 2-4 went green and ROW 1 WENT RED, because
#  an && chain's success value is not truthOf-true. Reverted; see fixIts F-95.
#
#  ⚠ ROW 7 IS A HAZARD PROBE, NOT A REGRESSION ROW. Terms return their LABEL and
#  truthOf reads a numeric node by VALUE, so a label holding 0 could read false. It
#  stayed green under the trial, so the zero-label hazard did not bite -- the chain
#  did.
_ctrow () {                     # _ctrow <n> <probe> -> 1 if the probe is in row n's window
    awk -v a="CT-ROW$1" -v b="CT-ROW$(( $1 + 1 ))" -v e="CT-ROWEND" -v p="$2" \
        '$0 ~ "^"a"[ ]*$"{f=1;next} f&&($0 ~ "^"b"[ ]*$" || $0 ~ "^"e"[ ]*$"){exit}
         f&&index($0,p){print "1";exit}' "$T/ct"
}
run1 chainTruthT "$T/ct"; check "chainTruthT runs" 0 $?
sentinel "chainTruthT sentinel" "$T/ct" "CHAINTRUTH SENTINEL"
for _r in "1:search list;:1:Search" "2:search list:0:Search" "3:search ;:0:Search" \
          "4:search:0:Search" "5:nonsense:0:Search" "6:xearch list;:0:Search" \
          "7:wzNum 0:1:WZNUM"; do
    _n=${_r%%:*}; _rest=${_r#*:}; _d=${_rest%%:*}; _rest=${_rest#*:}
    _w=${_rest%%:*}; _k=${_rest#*:}
    if [ "$_k" = WZNUM ]; then _p="WZNUM-FIRED"; else _p="fireLabel IN  $_k"; fi
    _g=$(_ctrow "$_n" "$_p"); [ -z "$_g" ] && _g=0
    if [ "$_g" = "$_w" ]; then
        echo "  ok    chainTruthT CT$_n \"$_d\" -> match=$_w"; green=$((green+1))
    else
        echo "  FAIL  chainTruthT CT$_n \"$_d\" -> match=$_g, want $_w"
        echo "        A required term failed and the rule reported success. fixIts F-95."
        red=$((red+1))
    fi
done
#  ⚠ CT8 AND CT9 KEEP THE argument SLOT FROM COMING BACK UNNOTICED. Tony ruled
#  2026-09-20 that a rule carries no argument, and the mint at Generate.rtn was
#  deleted. Each of these fails a DIFFERENT way if it returns.
#  CT8 -- a CALL statement at FILE SCOPE after a drive must RUN. While the slot
#  existed a drive left the file parse unable to match anything identifier-initial,
#  and the statement silently never ran, at exit 0. ⚠ A cerr would NOT do:
#  keyword-initial statements parsed throughout.
#  CT9 -- a RE-EMIT after a drive must carry no `argument()`. The slot was a TERM as
#  well as a frame member, so it shows up in an emitted body first.
#  exposedA SEQ 329 R0 (Tony), bucket (a), switch on: green on trunk by luck -- bodies built from bare reads of 1; with D1 the real body is generated and the candidate refuses it at compile.
if grep -q "CT-CALL-RAN" "$T/ct"; then
    echo "  ok    chainTruthT CT8 a call statement after a drive RAN"; green=$((green+1))
else
    echo "  FAIL  chainTruthT CT8 a call statement after a drive did NOT run -- the file"
    echo "        parse stopped matching identifier-initial statements. The argument slot is back."
    red=$((red+1))
fi
if [ "$(grep -c 'argument()' "$T/ct")" = 0 ]; then
    echo "  ok    chainTruthT CT9 re-emit after a drive carries no argument()"; green=$((green+1))
else
    echo "  FAIL  chainTruthT CT9 re-emit after a drive EMITS argument() as a term --"
    echo "        the slot is back on the rule. fixIts F-94."
    red=$((red+1))
fi

#  ⚠⚠ searchNewParseT -- TONY'S 2026-09-14 ACCEPTANCE AS A ROW, and the graduation
#  of F-90. `parser(Search)` then `Search("search list;")` under traceParse must
#  show the GENERATED body dispatching its terms. It passed at 5f24cf3 and read
#  ZERO term dispatches from 9785324 until the repair landed 2026-09-18.
#
#  ⚠ THE MARKER'S POSITION IS THE INSTRUMENT. The bisect's first probe counted
#  from AHEAD of parser(Search), so the GENERATION walk's own dispatches fell in
#  the window and it reported PASS AT BOTH ENDS -- it would have ended the bisect
#  before it began. The fixture prints its marker after generation and immediately
#  before the drive, and these rows count only what follows it.
#
#  ⚠ SNP-0 IS THE KNOWN-GOOD END (rule H16) AND IS GREEN IN BOTH STATES ON PURPOSE.
#  `Search` dispatches whether or not its generated body runs, so it separates "the
#  trace is silent" from "the terms did not fire" -- without it, a dead instrument
#  and a broken parse are the same reading.
#
#  ⚠ FOUR TERMS, NOT THREE. `Search  search- followedBy GrouP+ SemI-` has four, and
#  `followedBy` is one of them. F-90's certificate says three; that number came from
#  a differently-filtered probe and is not re-cited here.
_snprow () {                    # _snprow <tag> -> the RULEDISPATCH line for it, after the marker
    awk -v t=" $1 " '/SNP MARKER/{f=1;next} f&&/RULEDISPATCH/&&index($0,"RULEDISPATCH"t){print;exit}' "$T/snp"
}
run1 searchNewParseT "$T/snp"; check "searchNewParseT runs" 0 $?
sentinel "searchNewParseT sentinel (no truncation)" "$T/snp" "SEARCHNEWPARSET SENTINEL"
if _snprow Search | grep -q "isRule=1"; then
    echo "  ok    searchNewParseT SNP-0 the drive itself dispatched -- the known-good end"; green=$((green+1))
else
    echo "  FAIL  searchNewParseT SNP-0 -- Search itself never dispatched, so the trace is"
    echo "        DEAD and every row below it is uninterpretable, not merely red."
    fail=1
fi
#  RE-AIMED 2026-09-28 (object model stroke 2): RULEDISPATCH's `isRule=` now prints isRuleTerm() -- the
#  instance's rule-term fact, else the body's isRule -- because after stroke 2 the keyword master `search`
#  no longer carries isRule on its body, while the reference being dispatched still takes part as a rule
#  term. The row asks the dispatch question, so it reads the predicate the dispatch reads.
for _t in search followedBy GrouP SemI; do
    if _snprow "$_t" | grep -q "isRule=1"; then
        echo "  ok    searchNewParseT SNP term \`$_t\` dispatched, isRule=1"; green=$((green+1))
    else
        echo "  FAIL  searchNewParseT SNP term \`$_t\` did NOT dispatch. ⚠ THIS ROW USED TO SAY"
        echo "        \"F-90 is back\" AND THAT WAS A GUESS. Measured 2026-09-22 (SEQ 194/195):"
        echo "        SemI was unreachable because parseLoop handed the enclosing && a NULL for"
        echo "        a repetition that had satisfied its min, so the chain short-circuited"
        echo "        before it. Fixed by the count read in parseLoop. Suspect a term's RETURN"
        echo "        before you suspect the dispatch gate."
        echo "        The generated body is not running: setParse installed nothing, or"
        echo "        something raised hasNewParse before the walk reached it."
        _snprow "$_t" | sed 's/^/          actual:   /'
        fail=1
    fi
done

#  RETIRED 2026-09-26 (SEQ 191), all no home: a question about the emitter itself (its routing to
#  the kant speller and manier): "spellScratch runs", spell.target (RED when retired), the
#  speller-is-kant pin, the MANIER pin, "manyScratch runs", "manyScratch sentinel",
#  manyScratch.target.

#  rStuff audit -- PRESENCE-based, and count-PINNED on the tree.divergence pattern.
#
#  PRESENCE: the instrument this replaces was getRStuff's "no rStuff - creating"
#  cerr, and grepping for that returned zero both when nothing fired late AND
#  when the cerr had been deleted. An absence-based check passes by being
#  removed; this one cannot -- delete the audit and the line vanishes and it
#  goes RED.
#
#  PINNED, NOT ZERO: three known populations are OPEN, not broken, so this
#  asserts they are UNCHANGED -- a fixture on an open item, exactly as
#  tree.sh does for the S2.4 retag divergence. Settle one and the number moves,
#  and whoever moves it accounts for the move.
#      4 missing rules  -- 3 Keywords entries + SearchList/Grokking. Marked
#                          isRule but they are keywords and a registry, so the
#                          likely defect is the isRule mark, not the absent rStuff.
#                          MOVED 2026-07-31, 6 -> 4, and BOTH removals are
#                          accounted for by the StringXP grammar change:
#                          `Keywords/string` -- `string` is no longer a term of
#                          any rule at all (`,` replaced it), so nothing marks it
#                          isRule; and `Keywords/print` -- PrinT's `print` term
#                          gained a noLabel `-`. Two entries LEFT the population
#                          and none arrived, which is the direction the pin
#                          wants. ⚠ The `print-` half is a SIDE EFFECT of a
#                          change made for other reasons; it was not aimed at
#                          this audit and Tony has not ruled on it.
#     15 missing terms  -- 3 CodE tails, 3 alternation reference terms, 9 ordinary.
#                          ⚠ 13 -> 15 on 2026-08-01, and the two are ACCOUNTED FOR:
#                          `CerR [4] stuff` and `CouT [4] stuff`, the two new stream
#                          keyword rules. They are term-for-term copies of PrinT, and
#                          `PrinT [4] stuff` WAS ALREADY IN THIS LIST -- so they inherit
#                          a pre-existing gap rather than opening a new one. Any FUTURE
#                          rule of the `stuff=PrintXP+` shape will add one more; that is
#                          the gap to close, not the count to keep bumping.
#      4 loose          -- pROPERTIEs/UnaryOPS and /delimiter, each seen twice.
#                          rStuff on a node that is neither a rule nor a rule's
#                          term. NO constructor change: no failing case in hand,
#                          whole-tree blast radius, and aCTionDefinE's
#                          `if !isRule rStuff = 0;` is MASKING it -- known-masked,
#                          not accepted.
#  RE-PINNED 15 -> 12 (2026-08-02), and the three that vanished are named
#  because a moved number with no sentence is just a number: JSONtoken[1]
#  JSONblock, JSONvalue[1] JSONblock and JSONvalue[2] JSONarray. All three were
#  `isRule term, no rStuff` -- forward references that had minted empty stubs.
#  Naming JSONblock and JSONarray before JSONtoken/JSONvalue reference them
#  turned all three into real references, which is why they are no longer
#  missing. Explanation plus measurement, not just a green diff.
#  RE-PINNED 12 -> 0 (2026-08-16), and the WHOLE population closed rather than
#  partially moved, which is why this one gets a mechanism and not just a count.
#  Tony's aCTionDefinE change mints rStuff for any isRule term that lacks it --
#      if item.isRule   if !item.rStuff  item.rStuff = new(item);
#  -- and every one of the twelve was an `isRule term, no rStuff`, so they are
#  closed BY CONSTRUCTION, not by accident: CerR[4] CouT[4] PrinT[4] StringXP[2]
#  stuff, FormaT[1] flags, FormaT[4] formatTYPE, Precision[1] precision,
#  ScopeXP[2] scopeList, list[1] entries, list[3] CodE, JSONarray[4] CodE,
#  JSONfield[5] CodE. The `stuff=PrintXP+` gap the 08-01 note called "the gap to
#  close, not the count to keep bumping" is the one that closed.
#  ⚠ THE OTHER TWO POPULATIONS DID NOT MOVE -- 4 missing rules and 4 loose stand
#  exactly as pinned, which is what says this was a targeted close and not the
#  instrument going quiet. It went quiet for four hours on 2026-08-16 for an
#  unrelated reason (see below) and that is precisely how a real move can hide.
#  ⚠ AND THE INSTRUMENT HAD TO BE REPAIRED BEFORE THIS NUMBER COULD BE READ AT
#  ALL. The labelled-literals grammar change broke aCTionParens' empty-parens
#  case, so `audit()` audited a literal and reported `AUDIT rightParen: 0,0,0,0`.
#  Had this line been pinned at the natural-looking ZERO, a completely dead audit
#  would have read GREEN. Pinning open populations at their real non-zero values
#  is what made a dead instrument visible.
#  ⚠⚠ RE-PINNED 10/4 ON 2026-09-01, AND THE ROW NOW COUNTS SOMETHING ELSE THAN
#  ITS NAME SUGGESTS. Tony's ruling on Clay's recommendation. The audit counts
#  `isRule && !rStuff`, and under Ruling D that conjunction IS NOT A DEFECT --
#  it is the lawful signature of a BARE MASTER. The SEQ 100 C3 table then proved
#  no reader in the tree needs rStuff off those ten: all five callers graded
#  ASKING. So the number CANNOT be driven to zero without breaking doctrine, and
#  a gate demanding zero of a lawful count is a gate that never opens.
#
#  WHAT THIS ROW ASSERTS IS NOT "nothing is missing". It is "THE POPULATION OF
#  BARE MASTERS HAS NOT MOVED".
#      reads 11  -> a new route is marking masters
#      reads  9  -> an attachment road started constructing rStuff somewhere it
#                   did not before
#  Either is exactly when somebody should look. Same instrument-shape as
#  incant/broadcastT pinned pre-law: the number is the fact, and MOTION is the
#  alarm.
#
#  10/4 is measured on the PURE binary, twice, on two boards that now agree --
#  which they did not before the getRStuff purity ruling (F-35, closed). The
#  alternative was re-specifying what "missing" should mean, and that is a
#  semantic ruling on code neither seat wrote, starting life unmeasured.
#  ⚠ THE GATE READS "AUDIT AT PIN", NEVER "AUDIT CLEAN".
#  ⚠ RE-PINNED 10 -> 12, 2026-09-08, and the sentence is that the grammar gained
#  EXACTLY TWO PUNCTUATION FIELDS by Tony's ruling: ColoN and EquaL, minted in
#  GroupMain's bootstrap so that literal attributes carry a LABEL for parse
#  generation. Both are isRule with no rStuff -- the lawful bare-master signature
#  this row exists to count -- and they join six siblings of identical shape
#  (leftBrace, leftCurly, leftParen, rightBrace, rightCurly, rightParen) that were
#  already there. TWO ENTERED, NONE LEFT, and the two are named in oneTest's own
#  AUDIT MISSRULE lines, so the arithmetic is checkable rather than asserted.
#  â  RE-PINNED 12 -> 8, 2026-09-10, and the sentence is that FOUR PHANTOM
#  BARE MASTERS LEFT THE POPULATION when the noLabel dash was respelled onto the
#  TRAIT rather than onto its DATA -- `leftBrace-="["` in place of
#  `leftBrace="["-`. In the old spelling the dash reached aCTionTraiTdata, which
#  modifies the DatA node, and aCTionTraiT then setContent's that node onto the
#  trait -- and setContent does not carry flags (bear-trap #1/#2), so the dash was
#  silently dropped and the term was minted as a labelled rule with no rStuff.
#  The four that left are leftBrace, leftParen, rightBrace, rightParen, from the
#  Braced and Parens lines of incant/grammar. FOUR LEFT, NONE ENTERED, and the
#  four are named by their vanished oneTest AUDIT MISSRULE lines, so the
#  arithmetic is checkable here too.
#  â  leftCurly and rightCurly are STILL IN THE COUNT ON PURPOSE. BlocK carries
#  the same respell and it is HELD -- it alone regresses iterT1/iterT1m (7 visits
#  -> 5). When BlocK lands this row goes 8 -> 6 and that will be its own sentence.
#  ⚠ RE-PINNED 2026-09-10 BY RULING: leftCurly and rightCurly LEAVE. The modifier
#  two-class ruling makes BlocK's noLabel dash reach the trait, so the two curlies stop
#  being minted as labelled rules with no rStuff. Tony's words: "leftCurly and rightCurly
#  must not appear as attributes in the new parse, and the hand-up made the grammar say
#  so." TWO LEFT, NONE ENTERED, and they are named by their vanished MISSRULE lines.
#  RE-PINNED 2026-09-26 (SEQ 191): the "unconsumed" column is GONE -- it counted parseMethod=/
#  parseTerms= attributes surviving as terms, and that install vocabulary was deleted with the
#  C++ emitter. The other three columns are unchanged.
#  RE-PINNED 2026-09-28 (object model stroke 2): loose 4 -> 22, and this is the STROKE'S INTENDED EFFECT.
#  The nine keyword masters Keywords/debug, do, else, for, if, or, print, search, while read isRule only
#  because a rule's COPY of each had written it onto the body they share; stroke 2 puts that fact on the
#  copy's rStuff (ruleTerm), so each master now reads "not a rule, not a rule term, has rStuff" -- counted
#  twice, as a registry entry and as a Keywords member: 4 + 18 = 22. The audit's term tests read
#  isRuleTerm(), so a rule's references to them (IF [1] if, ...) are rule terms and are NOT counted.
#  Missing rules (6: ColoN, EquaL, break, continue, return, SearchList/Grokking) is unchanged.
#  RE-PINNED 2026-10-28 (SEQ 452 R1, string-lead): loose 22 -> 23 -- `counter`. Precision now spells its digits [0-9]+,
#  so the bootstrap digit set `counter` lost its only grammar reference; counter+ could not be used because unitTests:87's
#  `counter=0;` captures it (Clod's fixit defineCapture), measured in the counter probe. counter stays in Grokking.
#  RE-PINNED 2026-11-05 (SEQ 534 R3, := in a define: Grokking gains the literal BindOp and the rule TraiTref): missing rules 6 -> 7 -- BindOp is a bare literal, the same as ColoN and EquaL. Loose unmoved.
AUDITLINE="AUDIT all registries: 7 missing rules, 0 missing terms, 23 loose"
if grep -qF "$AUDITLINE" "$T/one"; then
    echo "  ok    bare-master population AT PIN (isRule without rStuff = 7, loose = 23)"; green=$((green+1))
else
    echo "  FAIL  bare-master population MOVED (row pinned 2026-09-01, NOT a defect count):"
    grep "^AUDIT all registries" "$T/one" | sed 's/^/          actual:   /' || echo "          (no AUDIT summary at all -- is audit() still called from oneTest?)"
    echo "          expected: $AUDITLINE"
    fail=1
fi

#  ITERATOR FIXTURES -- and they are in HERE, not in scratch, for one reason:
#  T1 is the ONLY thing standing between saveLocalFields and a silent
#  regression. saveLocalFields copied the locals struct including the list
#  POINTER and then cleared the shared object in place, so NO LOCAL CARRYING A
#  LIST survived recursion -- since the initial commit. The four baselines above
#  came back byte-identical across that fix, because nothing in them reaches a
#  recursive action with a list-carrying local. So BASELINE PARITY IS NOT
#  EVIDENCE THE FIX IS SAFE, and only these fixtures are.
#
#  stdout and stderr are captured SEPARATELY. T1's assertion is ORDER, and the
#  no-list diagnostics go to stderr unbuffered while the trace is buffered, so a
#  2>&1 capture interleaves them by flush timing rather than by event order.
#  ⚠⚠ RECLASSIFIED 2026-08-01 (Tony): THESE THREE FIXTURES ARE WIP-BY-DESIGN,
#  NOT DEBT. Tony reworked the iterator offline -- ++/-- now carry an isIterator
#  gate, an iterator inherits its source's groupList, and exhaustion returns null.
#  These targets were pinned against the OLD design, so they measure a question
#  whose answer has not been chosen yet. The open halves (:= / <- source change,
#  attribute/member restrictions, post-exhaustion restart, leaf-source semantics)
#  are all parked with Tony as part of his offline work.
#
#  SO NOTHING ABOUT THEM IS OWED BY ANYONE. They re-pin when that work lands, as
#  part of it, against semantics Tony chose -- not before, and not by whoever
#  happens to run the POP next. A prior SEQ proposing a no-list guard on ++/--
#  was WITHDRAWN for exactly this reason: it presumed a leaf-source ruling that
#  is his to make.
#
#  GREEN-BUT-FOR-PARKED IS THIS FLEET'S CLEAN STATE, and the summary line says so
#  in both numbers so neither can be read alone.
iterrun () {                    # iterrun <fixture> <target> <label>  -- PARKED
    run2 "$1" "$T/$1.o" "$T/$1.e"; ec=$?
    parkcheck "$3 exit 0" 0 $ec
    grep -vE "^Search list:|^stop:|^$" "$T/$1.o" > "$T/$1.f"
    parkdiff "$3" "$2" "$T/$1.f"
}

#  T1 -- SAME ACTION RECURSING, with cursors that genuinely coexist. trunk's
#  cursor must sit untouched while walk(leafA) runs its own loop to completion
#  and then RESUME at leafB. Any sharing breaks the ORDER, not just the count.
#  ⚠ iterT1 IS NO LONGER PARKED (2026-08-02). It fired WOKE -- the parked-pin
#  alarm -- once Tony's iterator work landed, and its ORIGINAL target matches
#  byte for byte under the new semantics. That is the alarm doing exactly what
#  it was built for, so the pin graduates to a full check rather than sitting in
#  the parked list being quietly right. A parked item that starts passing and is
#  left parked is how a parked item becomes a forgotten one.
iterrunLIVE () {                # iterrunLIVE <fixture> <target> <label>  -- NOT parked
    run2 "$1" "$T/$1.o" "$T/$1.e"; check "$3 exit 0" 0 $?
    grep -vE "^Search list:|^stop:|^$" "$T/$1.o" > "$T/$1.f"
    diffcheck "$3" "$2" "$T/$1.f"
}
iterrunLIVE iterT1 genLadder/iterT1.target "iterT1 (per-frame locals, deep)"

#  T3 -- rewind, and := as the only reset. Fresh and exhausted are the same
#  state deliberately, and emitPlan's two passes depend on it. `resetSame` is
#  the case with teeth: `grup := argument;` READS LIKE A NO-OP AND IS NOT ONE.
iterrun iterT3 genLadder/iterT3.target "iterT3 (rewind, := reset)"

#  T1m -- GRADUATED 2026-08-20, from a pinned WRONG answer to a real target.
#  Tony ran incant/fixits/iterT1m, read the walk, and blessed it. This is the
#  iterT1 graduation a second time (H6): a pin that starts holding must become
#  either a full check or a deliberately pinned defect, never stay a stale pin.
#
#  WHAT THE TARGET NOW HOLDS: the 7-line trace -- A trunk / B leafA / A i /
#  A j / B leafB / A k / A l -- every node visited exactly ONCE, in order.
#  That is the answer incant/iterT1m's own header PRE-REGISTERED as correct
#  ("7 in that order"), so this is not a green diff blessed for being green:
#  the fixture named the right answer before the world produced it.
#
#  THE SENTENCE THE RE-PIN RULE ASKS FOR, and it is a subsequence claim rather
#  than a count: the old 14-line divergence pin differed from today's output by
#  DELETIONS ONLY -- 4d3, 6,7d4, 9,10d5, 13,14d7, nothing added and nothing
#  reordered. Today's walk IS the old walk with its seven duplicate visits
#  removed. That is exactly "each node once" and it is why the move is legible
#  without a bisect. It is also the SAME 7-changed-line diff KE-9 (then KE-4) measured on
#  2026-08-13, so the walk has not moved since; only the refusal count has.
#
#  ⚠ WHAT IS *NOT* CLAIMED, because the fixture's own header would have you
#  claim it: the header reasons "7 in that order -> the inference covers mutual
#  recursion after all". THAT INFERENCE IS UNSUPPORTED. field.recursive is still
#  set by identity against currentMETHOD (ruleActions.rtn:1320, unchanged), so
#  it still covers DIRECT self-reference only and neither walkA nor walkB names
#  itself. The walk is right for some OTHER reason, and which one is not
#  established. The target pins the ANSWER, which Tony has read; it does not
#  pin a mechanism nobody has measured.
iterrunLIVE iterT1m genLadder/iterT1m.target "iterT1m (mutual recursion, each node once)"
#  ⚠ THE REFUSAL IS ASSERTED BY COUNT, NOT BY ABSENCE OF A HANG (rule H4).
#  Before 2026-08-02 this fixture did not fail -- it HUNG, at 1,475,745 refusals,
#  because a refused `iterate` returned before setting isIterator, so `while
#  ++grup` missed opPlusPlus's iterator arm and fell through to the DATA arm,
#  which returns a truthy node forever. A refused source is now announced once
#  and POISONED, and the advance is the poison's only reader.
#  Asserting the NUMBER rather than "it finished" means the check breaks if the
#  announcement is deleted, if the poison stops taking, OR if mutual recursion
#  silently starts working.
#
#  ⚠ RULED AND RESTORED 2026-08-20, and the count is 4 rather than 7 for a
#  reason worth keeping. KE-9 (then KE-4) held this row red pending a cause and named three
#  candidates. It resolved to the FIRST -- the announcement was DELETED, in
#  9c4962b (2026-08-15). The poison was never the problem: the refusal arm's
#  real work, `if iterator iterator.fLAG = true; return 0;`, was intact the
#  whole time and the walk terminated correctly without the cerr. What was lost
#  was the ability to ASSERT it, since nothing printed and the only pin
#  available was zero -- an absence assertion, which H4 forbids.
#  Tony ruled RESTORE. The line is back in ruleActions.rtn's refusal arm,
#  verbatim from 9c4962b^, and the fleet can measure the poison again.
#  ⚠ WHY 4 AND NOT 7: seven was the count under the BROKEN walk, which visited
#  seven leaves because it revisited them. The walk now visits each node once,
#  so there are exactly four leaf visits -- i, j, k, l -- and one refused
#  iterate each. The number moved because the WALK moved, not the announcement.
#  Both halves of this fixture are now live checks and neither is a pinned
#  defect: the trace above, and the count below.
#  ⚠ RE-PINNED 2026-09-05 TO THE refuse() TEXT. Same refusal, same count --
#  the message moved into the one funnel and now reads
#  `REFUSED <src> -- iterate: the source has no list [line N]`. A refusal is
#  still announced once per leaf; only its spelling is uniform now.
n=$(grep -c "iterate: the source has no list" "$T/iterT1m.e")
if [ "$n" = 4 ]; then echo "  ok    iterT1m announces its refusal 4 times (once per leaf)"; green=$((green+1))
else echo "  FAIL  iterT1m refusal count is $n, want 4 -- the announcement, the poison, or the walk's leaf count has moved; 0 means the cerr in aCTionIterate's refusal arm is gone again (it was, once: 9c4962b)"; fail=1; fi

#  BRANCH SEMANTICS -- language-level POPs, here for the same reason iterT1 is:
#  they are the only cover for rules that were RATIFIED on 2026-07-31 and had no
#  fixture at all before that day.
#    retProbe     an action's value is the LAST EXECUTED STATEMENT'S; a bare
#                 `return;` means STOP and yields the prior statement's value
#                 (it used to yield the STRING "return" -- a KANT-10 leak).
#    loopBranchT  a `break` is CONSUMED by the innermost loop and propagates
#                 nothing, so statements AFTER the loop run. Before the fix a
#                 while returned the break-node and the enclosing block broke on
#                 it too, making the code after the loop unreachable.
#  ⚠ VALUES ARE ASSERTED, NOT A GOLDEN DIFF (rule H3): these fixtures print
#  their own expectations, so a diff would move whenever a comment moved.
branchrun () {                  # branchrun <fixture> <sentinel> <name>
    run1 "$1" "$T/$1"
    if [ $? != 0 ]; then echo "  FAIL  $3 (nonzero exit)"; fail=1; return; fi
    if ! grep -qF "$2" "$T/$1"; then
        echo "  FAIL  $3 -- TRUNCATED at exit 0; every line in it is uninterpretable"; fail=1; return; fi
    echo "  ok    $3"; green=$((green+1))
}
valcheck () {                   # valcheck <file> <pattern> <want> <name>
    got=$(sed -n "s/.*$2//p" "$T/$1" | sed 's/[^0-9-].*//' | head -1)
    if [ "$got" = "$3" ]; then echo "  ok    $4"; green=$((green+1))
    else echo "  FAIL  $4 (got '$got', want $3)"; fail=1; fi
}
branchrun retProbe "RP SENTINEL" "retProbe runs (branch/return semantics)"
valcheck retProbe "4 bare return  *->\\[ " 44 "bare return yields the PRIOR statement's value (44)"
valcheck retProbe "3 explicit return value  *->\\[ " 43 "explicit return still yields its expression (43)"
branchrun loopBranchT "LB SENTINEL" "loopBranchT runs (break/continue in loops)"
valcheck loopBranchT "1 bare break in while  *->\\[ " 3 "break is CONSUMED by the loop; code after it runs (3)"
valcheck loopBranchT "2 bare continue in while *->\\[ " 12 "continue still skips correctly (12)"

#  ---------------------------------------------------------------------------
#  trailingContinueT -- A TRAILING `continue` MUST NOT EAT THE REST OF THE BLOCK.
#  Promoted from incant/fixits/trailingContinue on 2026-08-28, remedy stepped and
#  blessed. Three arms, identical shape: a loop whose last executed statement is
#  `continue`, then one statement after the loop. All three must reach it.
#
#  ⚠ WHY THIS IS NOT REDUNDANT WITH loopBranchT ABOVE, WHICH IS THE ADJACENT
#  FIXTURE AND WAS MEASURED BLIND TO IT. loopBranchT asserts that a break is
#  consumed and that continue skips correctly -- both about behaviour INSIDE the
#  loop. This asserts what survives AFTER it. With the remedy stripped from
#  aCTionFOR and aCTionDO and the binary rebuilt, the whole fleet reported 62
#  green and a byte-identical failure set: NOTHING here covered it. That
#  measurement is why the citizen was promoted rather than simply retired.
#
#  ⚠ THE arm-entered ROWS ARE THE ANTI-VACUITY CONTROL AND MUST NOT BE DROPPED
#  AS NOISE. Without them "FOR reported nothing" cannot be told from "the FOR
#  arm never ran", which is a different defect entirely. They are what makes the
#  three value rows below mean the TAIL was reached rather than the arm was.
branchrun trailingContinueT "TC SENTINEL" "trailingContinueT runs (trailing continue in all 3 loop forms)"
armed=$(grep -c "arm entered" "$T/trailingContinueT")
if [ "$armed" = "3" ]; then echo "  ok    trailingContinueT anti-vacuity: all 3 arms ENTERED (3)"; green=$((green+1))
else echo "  FAIL  trailingContinueT anti-vacuity: $armed arms entered, want 3"; fail=1; fi
valcheck trailingContinueT "WhilE  after-loop statement ran -> *" 1 "WhilE: statement after a trailing continue runs (1)"
valcheck trailingContinueT "FOR    after-loop statement ran -> *" 1 "FOR: statement after a trailing continue runs (1)"
valcheck trailingContinueT "DO     after-loop statement ran -> *" 1 "DO: statement after a trailing continue runs (1)"

#  ---------------------------------------------------------------------------
#  THE IA-2 PIN -- THE RULING MADE EXECUTABLE. SEQ 61, 2026-08-13.
#
#  bindSeamB binds a generated C++ parse method to Braced by CROSS-FILE
#  re-definition, so it exercises two things nothing else in this fleet does:
#  the bind-read seam (SEQ 58) and the generated arm of an alternation option
#  (IA-2/GM-29). Its value was unpinnable until 2026-08-13 because the correct
#  answer had not been chosen; the director's PC-1 restatement chose it, which
#  is what dissolved H6's objection to pinning.
#
#  bindSeamA is the ORACLE and is pinned beside it deliberately: the same
#  fixture with no bind, reaching the same rule through the INTERPRETED arm.
#  Both want 251. A pin without its oracle would say nothing about which arm
#  produced the number.
#
#  ⚠ AND THE THIRD ROW IS THE ONE THAT MAKES THE PIN HONEST. 251 ALONE CAN
#  PASS FOR THE WRONG REASON. If the cross-file bind ever silently stops being
#  read -- exactly the SEQ 58 defect, which was live for days -- bindSeamB
#  falls back to the interpreted arm and prints 251 ANYWAY, because the
#  interpreted arm has always worked. The value check would go green while
#  certifying the opposite of what it claims. So the arm is asserted BY NAME:
#  promote=0 on Braced's attachLabel line is the generated arm, promote=1 is
#  the interpreted one. bindSeamA is checked for promote=1 for the same reason
#  in the other direction -- an oracle that quietly started using the generated
#  arm would stop being an oracle.
#
#  ⚠ TRIPWIRE DUTY: this pin is also IT-3's. When the promote/isTarget case is
#  demolished, the IA-2 cell needs an action-layer carrier first (the option's
#  label yielded upward -- attaching it into the grandparent's subtree was
#  built and measured RED, SEQ 59 rung 2b). Delete the case without supplying
#  the carrier and this row goes red. That is intended, not incidental.
#  ---------------------------------------------------------------------------
branchrun bindSeamA "BINDSEAMA SENTINEL" "bindSeamA runs (IA-2 oracle, interpreted arm)"
valcheck  bindSeamA "sumple width is now " 251 "bindSeamA oracle value (251)"
if grep -q "attachLabel lab=Braced promote=1" "$T/bindSeamA"; then
    echo "  ok    bindSeamA reaches Braced by the INTERPRETED arm (promote=1)"; green=$((green+1))
else
    echo "  FAIL  bindSeamA -- no promote=1 Braced attach; the oracle is not on the interpreted arm"; fail=1
fi
#  RETIRED 2026-09-26 (SEQ 191, tier 2 of the parseMethod= deletion): "bindSeamB runs", "bindSeamB
#  PINNED at 251", "bindSeamB reaches Braced by the GENERATED arm" (RED when retired -- it asserted
#  the road nothing had reached since 0150f29). bindSeamB bound Braced through parseMethod=, which
#  is gone. The 251 value stays asserted on the interpreted arm by bindSeamA above; generated vs
#  interpreted agreement now lives on the kant road in treeRowT and shapeBodyT.

#  ---------------------------------------------------------------------------
#  displayForm -- THE INTERPRETER PIN. Step 0 of the displayForm arc (Tony +
#  Clay addendum, 2026-08-04). Tony's own tests in IncantForms/WorkingOn/tester
#  pass and are happy-path by design; this pins the same action against a tree
#  carrying nesting to depth 2, a noPrint attribute, and a leaf with attributes
#  and no members.
#  ⚠ WHAT IT ASSERTS IS "THIS IS WHAT IT DOES TODAY", NOT "THIS IS RIGHT".
#  Tony's standing rule: no error-hunting on working code -- pin it, run it,
#  deal with what the diff turns up when it turns up. The output WAS reviewed
#  once before capture (noPrint attributes correctly skipped, indentation
#  correct at both depths, a bare member printing its tag and nothing else).
#  ⚠ THE ACTION IS A VERBATIM COPY of the one in tester, so this baseline is
#  stale the moment that one changes -- and the diff is the notification.
#  Later designation, not yet in force: displayForm is the convergence fixture
#  for the JIT arc, certifying the assembled stack once the attribute-method
#  POP, the iterator fix and the KANT-8 hunt have landed individually.
run1 displayFormT "$T/dsp";  check "displayFormT runs" 0 $?
sentinel "displayFormT sentinel" "$T/dsp" "displayFormT SENTINEL"
diffcheck "displayForm baseline (interpreter pin)" genLadder/displayForm.base "$T/dsp"

#  ---------------------------------------------------------------------------
#  THE ACTION-LOCAL COUNTER, promoted from Tony's fixit queue 2026-08-25 after
#  bisectQmover was stepped and blessed. It is the regression test for the trap
#  that produced that citizen: an UNDECLARED name in an action body is an action
#  LOCAL, cleared on entry by parseRule/processAction, so two actions sharing an
#  undeclared counter each get their OWN node and the bumps never land.
#
#  ⚠ ROW U EXPECTS ZERO AND THEREFORE CANNOT STAND ALONE -- a fixture that ran
#  nothing would also read 0. ROW D IS ITS ANTI-VACUITY SIBLING and wants 3, so
#  it fails unless the counter mechanism is genuinely live. Pair kept per the
#  standing rule: every zero-expecting row gets a non-zero sibling.
#
#  ⚠ AND ROW U GOING RED IS NOT AUTOMATICALLY A BUG -- it means the LANGUAGE
#  changed. If action locals stop being cleared per invocation, this row is the
#  first thing in the fleet that will say so, and the right response is a ruling,
#  not a repair. bear-trap #38 is its twin one construct over.
run1 actionLocalT "$T/alc";  check "actionLocalT runs" 0 $?
sentinel "actionLocalT sentinel" "$T/alc" "ACTIONLOCALT SENTINEL"
if grep -q "^AL D ok" "$T/alc"; then
    echo "  ok    action-local: a DECLARED counter is shared across actions (3 bumps land)"; green=$((green+1))
else
    echo "  FAIL  actionLocalT row D -- a declared counter did not reach 3, so the"
    echo "        anti-vacuity sibling is dead and row U below asserts nothing."; fail=1
fi
if grep -q "^AL U ok" "$T/alc"; then
    echo "  ok    action-local: an UNDECLARED counter is per-action (bumps do not land)"; green=$((green+1))
else
    echo "  FAIL  actionLocalT row U -- an undeclared counter MOVED across actions."
    echo "        Action-local clearing semantics have changed. This wants a RULING,"
    echo "        not a repair: "$(ip bisectQ)" and every emitter copy depend on it."; fail=1
fi

#  ---------------------------------------------------------------------------
#  starIdiomT -- THE STAR IDIOM THROUGH A COMMAND RETURN. SEQ 152 B2.
#  `iterate cur on *field` is the going-forward spelling and the field is
#  usually whatever a command just handed back, so this drives that shape four
#  ways: a command returning a walkable field, one returning NULL, one returning
#  a listless field, and F-22's own subject (a := capture of compile's return).
#  ⚠ ROWS 2 AND 3 ARE A PAIR AND NEITHER STANDS ALONE: they pin WHICH mechanism
#  declines -- the STAR on a null, the ITERATE on a listless field -- and a
#  fixture carrying only one of them cannot tell the two refusals apart.
#  ⚠ EXIT 0 IS THE F-22 ASSERTION. A 139 here is F-22 reopening and this fixture
#  is its reproducer.
run1 starIdiomT "$T/sid";    check "starIdiomT runs (star idiom through a command return)" 0 $?
sentinel "starIdiomT sentinel" "$T/sid" "IDIOM SENTINEL"
if grep -q "^ROW1 member fifth" "$T/sid"; then
    echo "  ok    star reaches a command-returned field and the walk completes"; green=$((green+1))
else
    echo "  FAIL  starIdiomT row 1 -- the walk did not reach its last member, so the"
    echo "        star did not reach the command's field or the walk stopped short."; fail=1
fi
if grep -q "^ERROR unary \* on idN -- it holds no group" "$T/sid"; then
    echo "  ok    a NULL command return refuses AT THE STAR -- PINNED BY TEXT"; green=$((green+1))
else
    echo "  FAIL  starIdiomT row 2 -- the star did not refuse a null by name. Either the"
    echo "        refusal stopped naming its operand, or something downstream reached a"
    echo "        null first: unWrap has no null guard and the iterate's refusal arm reads"
    echo "        the source's tag, and both segfault on one (exit 139, SEQ 152)."; fail=1
fi
#  ⚠ RE-PINNED 2026-09-05 to refuse()'s uniform line; the pair still
#  distinguishes a star refusal from an iterate refusal.
if grep -q "^REFUSED idLeaf -- iterate: the source has no list" "$T/sid"; then
    echo "  ok    a LISTLESS command return refuses AT THE ITERATE -- PINNED BY TEXT"; green=$((green+1))
else
    echo "  FAIL  starIdiomT row 3 -- the iterate did not refuse a listless source by name."
    echo "        Row 2 now asserts nothing either: the pair is what distinguishes a star"
    echo "        refusal from an iterate refusal."; fail=1
fi
if grep -q "^ROW4 survived the capture" "$T/sid"; then
    echo "  ok    F-22 stays closed: := on a command return does not crash"; green=$((green+1))
else
    echo "  FAIL  F-22 HAS REOPENED -- capturing a command's return with := killed the"
    echo "        process. See docs/fixIts.md F-22; this row is its reproducer."; fail=1
fi

#  ---------------------------------------------------------------------------
#  A3 -- OPTIONAL LABELLED TERMS THAT ARE UNGUARDED. PINNED AT ZERO, SEQ 152.
#
#  ⚠ THE INVERSION SENTENCE, and it is the whole reason this row exists: a
#  reader that asks `if label` on an optional term is asking "did it match", and
#  what actually answers is THE GUARD, not the match. RuleStuff's checkInput
#  mints the label BEFORE the term is matched, gated on its own sukcess, and the
#  TOKEN is stamped much later under `counter && counter >= min`. So a term that
#  matched zero times CAN own a label node that was never tokenised -- present,
#  no data, and bear-trap #26 then makes .text return its own tag.
#  What prevents that today is that checkInput's sukcess needs `unGuarded` or
#  `guardSet.contains(*atRuleMark)`: a literal whose first character is absent
#  fails the guard and the label is never minted at all. Missing stays missing.
#  THE DAY AN OPTIONAL LABELLED TERM ACQUIRES `_` OR `{`, EVERY PRESENCE TEST ON
#  IT SILENTLY INVERTS -- and aCTionFOR's `reversE ? prior : next` means every
#  for loop in the system would run BACKWARDS. Nothing else in the fleet can see
#  that, because a backwards walk is still a walk.
#  ============================================================================
#  ⚠ storeT -- THE WRITERS CENSUS. AN ARMED STATEMENT STORES NOTHING.
#  Tony ruled it 2026-09-05; opAssign was the first writer taught to consult the
#  arm and this is the census that found the other thirteen. Eleven are
#  certified here, one row each, same shape: a target holding a DISTINCT value
#  and one statement whose right-hand side refuses before the write.
#
#  ⚠ THE ELEVEN STARTING VALUES ARE ALL DIFFERENT (101..111) AND THAT IS THE
#  ANTI-VACUITY. A row wanting 0, or wanting its neighbour's number, could be
#  satisfied by a field never written or by a write that landed on the wrong
#  field. A distinct non-zero value can only be there because THAT field was
#  left alone.
#
#  ⚠ H7 CONTROL RUN, NOT CLAIMED: opSetGroup's consult removed and rebuilt makes
#  the `:=` row read `swSetGroup` -- the tag echo of a BLANKED field -- and
#  restoring it returns 102. So these rows are not vacuous: without the consult
#  the writer genuinely destroys its target.
#
#  ⚠ ++ AND -- ARE NOT CERTIFIED AND THE REASON IS STRUCTURAL. They are UNARY:
#  nothing to their left in a statement can arm before they write, so one
#  statement cannot both raise a refusal and reach them. They carry the consult
#  in source; this file cannot exercise it, and saying so beats a row that looks
#  like a test and is not.
#  ⚠ THE ip LOOKUP MUST NEVER BE THE THING THAT PICKS A FILE. Fixtures live in four
#  directories now and the harnesses resolve a NAME, trying incant, incant/pop,
#  incant/pop/jit, incant/fixits in that order. That is only safe while the name is
#  UNIQUE: two files sharing one name would make the ORDER load-bearing, and the row
#  would silently start certifying whichever copy happened to sort first. This row
#  asserts the precondition rather than trusting the layout to stay tidy.
_dup=$(for _d in incant incant/pop incant/pop/jit incant/fixits; do
           [ -d "$_d" ] && ls -p "$_d" 2>/dev/null | grep -v / ; done | sort | uniq -d)
_names=$(for _d in incant incant/pop incant/pop/jit incant/fixits; do
           [ -d "$_d" ] && ls -p "$_d" 2>/dev/null | grep -v / ; done | sort -u | wc -l | tr -d ' ')
if [ -z "$_dup" ]; then
    echo "  ok    fixture names unique across the four incant directories ($_names names)"; green=$((green+1))
else
    echo "  FAIL  fixture name collision -- ip's lookup ORDER is picking the file:"
    printf '        %s\n' $_dup
    echo "        Rename one, or the row above it is certifying an unknown copy."; fail=1
fi

#  ⚠ memberLitT -- +/ REFUSES A LITERAL RIGHT SIDE, by presence rather than by kind.
#  ML-1 is the anti-vacuity control: the same operator with a FIELD on the right must
#  still attach, or the refusal is equally consistent with +/ being broken. ML-3 reads
#  the length from a LATER action, because a refusal is terminal for the action and the
#  line after the refused statement never runs.
run2 memberLitT "$T/ml.o" "$T/ml.e"; check "memberLitT runs" 0 $?
sentinel "memberLitT sentinel (no truncation)" "$T/ml.e" "MEMBERLIT SENTINEL"
if grep -qF "ML-1 length =  1" "$T/ml.e"; then
    echo "  ok    memberLitT ML-1 +/ a FIELD still attaches -- 1 (anti-vacuity control)"; green=$((green+1))
else
    echo "  FAIL  memberLitT ML-1 -- +/ stopped attaching a field; the refusal is over-firing"; fail=1
fi
if grep -qF "Operator +/ -- the right side is a literal" "$T/ml.e"; then
    echo "  ok    memberLitT ML-2 a literal right side refuses BY NAME"; green=$((green+1))
else
    echo "  FAIL  memberLitT ML-2 -- a literal was accepted as a member, or the refusal lost its name"; fail=1
fi
if grep -qF "ML-3 length AFTER the refusal =  1" "$T/ml.e"; then
    echo "  ok    memberLitT ML-3 nothing was attached -- read from a later action"; green=$((green+1))
else
    echo "  FAIL  memberLitT ML-3 -- the list moved despite the refusal"; fail=1
fi

#  ⚠ testPrecedence -- THE PRECEDENCE MAP, and its row is a RATCHET rather than a pin.
#  Thirty-six rows: six target shapes x six operators. The tracked number is the count of
#  rows NOT YET TRUE, and it is meant to go DOWN -- a stroke that makes a spelling work
#  lowers it. So this row goes red only if the count RISES, and prints the number either
#  way (rule H4: the quantity is printed unconditionally and compared, never asserted by
#  the absence of a line). When it falls, lower TPWANT in the same commit with a sentence
#  naming which rows graduated -- that is rule H6, and a ratchet that is never tightened
#  is just a pin that stopped meaning anything.
#  ⚠⚠ RE-BASELINED 12 -> 8 ON 2026-09-15, AND IT IS NOT FOUR GRADUATIONS. The fixture's
#  per-row marker had collapsed into ONE shared latch, so every row after the first success
#  counted true and tpTrue outran tpRows: the printed number was -8 of 27 against 35 real
#  rows. Repairing it changed BOTH the numerator and the denominator -- rows counted went
#  33 -> 35 when the two inverted rows started minting a marker of their own -- so 8 is a
#  reading on a repaired instrument and NOT a distance travelled from 12. Nothing graduated.
#  The eight still pending, named so the next move is checkable: addAttrDot, addAttrStarsub,
#  addAttrSub, addMemberDot, addMemberSub, minusMinusStar, plusPlusStar, plusPlusStarsub.
#  ⚠ THE TWO CHANNELS NOW AGREE -- eight markers printed and eight counted. They did not
#  before: the two INVERTED rows (absentBump, absentStep) count themselves true on a refusal
#  and never set their own marker, so they showed as pending while counting as true. They
#  now mark their slot where they bump the counter, and marker-count and counter say 8 each.
#  THE FLIP, 2026-10-13 (SEQ 350): switch on the ratchet is 5 -- plusPlusStar, plusPlusStarsub and minusMinusStar graduate
#  (a prefix binds its name first, so ++*x / --*x act on the dereferenced field). Switch off it stayed 8 until the old road
#  retired: 5 alone now, the old road retired, 2026-10-13 (SEQ 353).
#  SEQ 689: the fixture called minusMinusStarsub, a name defined nowhere (the action is tpMinusMinusStarsub), so that row never ran
#  and the map read 35 rows; an undefined call now refuses, the typo is cured, the row runs and is TRUE: 5 of 36, ratchet unchanged.
TPWANT=5
run2 testPrecedence "$T/tp.o" "$T/tp.e"; check "testPrecedence runs" 0 $?
sentinel "testPrecedence sentinel (no truncation)" "$T/tp.e" "PRECEDENCE SENTINEL"
#  ⚠ THE EXTRACTOR READS A LEADING MINUS, AND A NEGATIVE COUNT IS LOUD. It used to strip
#  with `s/[^0-9].*//`, which CANNOT PARSE A MINUS SIGN: a `-8` came back as the EMPTY
#  STRING, so the row reported "the map ran but said nothing" -- an instrument reporting
#  SILENCE for the one reading that most needed saying. The count went negative because the
#  fixture's per-row marker had collapsed into a shared latch, so tpTrue outran tpRows; that
#  is fixed in the fixture, and this is the half that makes the next occurrence audible.
_tpn=$(sed -n 's/.*PRECEDENCE ROWS NOT YET TRUE = *//p' "$T/tp.e" | sed 's/[^-0-9].*//' | head -1)
#  the TOTAL is read from the fixture too -- a hardcoded one goes stale the first time a
#  row is added, and then the row reports a true count against a false denominator
_tpt=$(sed -n 's/.*PRECEDENCE ROWS NOT YET TRUE = *-*[0-9]* of *//p' "$T/tp.e" | sed 's/[^-0-9].*//' | head -1)
if [ -z "$_tpn" ]; then
    echo "  FAIL  testPrecedence reported no count -- the map ran but said nothing"; fail=1
elif [ "$_tpn" -lt 0 ]; then
    echo "  FAIL  testPrecedence reported a NEGATIVE count: $_tpn of $_tpt"
    echo "        tpTrue has outrun tpRows, which means the per-row markers are sharing a"
    echo "        slot again -- the number is printed rather than swallowed, on purpose."; fail=1
elif [ "$_tpn" -le "$TPWANT" ]; then
    echo "  ok    testPrecedence $_tpn of $_tpt rows not yet true (ratchet: $TPWANT)"; green=$((green+1))
    if [ "$_tpn" -lt "$TPWANT" ]; then
        echo "        ^ it went DOWN. Lower TPWANT to $_tpn and name the rows that graduated (H6)."
    fi
else
    echo "  FAIL  testPrecedence $_tpn of $_tpt not yet true, was $TPWANT -- a spelling that worked"
    echo "        has stopped working. The pending slugs are listed above the count."; fail=1
fi

#  ⚠ opRoadT -- THE UNKNOWN-OPERATOR REFUSAL. A token registered in Operators with
#  no operateMethod fell through every arm of runOP's chain and returned null: the
#  statement parsed, changed nothing, said nothing. Four measured casualties before
#  the gate landed 2026-09-11 (eq, &&, AND, +/), ten tokens in that state.
#
#  THE ROWS ARE ORDERED BY WHAT THEY DISCRIMINATE, not by what they assert.
#  ROAD-A is the anti-vacuity sibling: a registered operator in the identical shape
#  must still move the length to 1, or the refusal below is equally consistent with a
#  broken fixture. The refusal row greps the TOKEN NAME, never the bare word REFUSED --
#  a gate that refused everything would satisfy a bare check and would be catastrophic.
#  ROAD-C asserts an ABSENCE on purpose and is the one place here that may: a refusal is
#  terminal for the unit, and if the statement after a refused one ever runs, the refusal
#  has silently become a warning. It is paired with ROAD-B's presence so it cannot pass
#  by the fixture failing to reach the subject.
#
#  `<<` IS THE STANDING NEGATIVE CONTROL and must stay methodless. `+/` gains a road in
#  the store-operator fold and stops refusing by design; this row is what keeps the gate
#  honest afterwards. Re-pointing it at another methodless token wants a sentence (H6).
run1 opRoadT "$T/ord"; check "opRoadT runs" 0 $?
if grep -qF "ROAD-A registered +% len =  1" "$T/ord"; then
    echo "  ok    opRoadT ROAD-A registered +% still stores -- 1 (anti-vacuity sibling)"; green=$((green+1))
else
    echo "  FAIL  opRoadT ROAD-A -- a REGISTERED operator stopped storing; the gate is over-firing"; fail=1
fi
if grep -qF "ROAD-B reached" "$T/ord"; then
    echo "  ok    opRoadT ROAD-B the methodless token was reached"; green=$((green+1))
else
    echo "  FAIL  opRoadT ROAD-B missing -- the fixture never reached its subject"; fail=1
fi
#  RE-AIMED SEQ 599 A0 (Tony, 2026-11-10), with its sentence (H6): << is no longer methodless -- the ten reserved entries are bound
#  to opNotBuilt and refuse "is not built yet". The row keeps its question (a reserved operator cannot be silent, and names itself);
#  the old "has no road" gate (refuseUnknownOperator) now has NO Operators entry that can reach it, so this row no longer covers it.
if grep -qF "REFUSED << -- is not built yet" "$T/ord"; then
    echo "  ok    opRoadT '<<' refuses BY NAME -- a methodless operator cannot be silent"; green=$((green+1))
else
    echo "  FAIL  opRoadT '<<' did not refuse by name -- the unknown-operator gate is GONE,"
    echo "        and every methodless token is silently changing nothing again."; fail=1
fi
if grep -qF "ROAD-C" "$T/ord"; then
    echo "  FAIL  opRoadT ROAD-C ran -- the refusal is no longer TERMINAL for the unit"; fail=1
else
    echo "  ok    opRoadT ROAD-C absent -- the refusal is terminal (paired with ROAD-B)"; green=$((green+1))
fi

run1 storeT "$T/stw"; check "storeT runs" 0 $?
sentinel "storeT sentinel (no truncation)" "$T/stw" "STORET SENTINEL"
_swn=0
#  SEQ 597: <- retired as an operator and is no longer a writer; wRebind retired by mapping to wSetGroup (:= 102). Ten writers.
for _w in "=  101" ":=  102" "<:  104" "+=  105" "-=  106" "*=  107" "/=  108" "+%  109" ":+  110" ":%  111"; do
    if grep -qF "SW $_w (want" "$T/stw"; then _swn=$((_swn+1)); fi
done
if [ "$_swn" = 10 ]; then
    echo "  ok    storeT all 10 writers consult the arm -- targets UNCHANGED -- PINNED BY VALUE"; green=$((green+1))
else
    echo "  FAIL  storeT $_swn of 10 writers left their target alone -- a writer stopped"
    echo "        consulting the arm and is blanking its target on a refused rhs."; fail=1
fi

#  ============================================================================
#  ⚠ sentinelT -- THE SENTINEL-AS-DATA PROMOTIONS, one section per site.
#  A sentinel-as-data site announced a failure and then handed its caller a
#  VALUE THAT LOOKED LIKE A SUCCESSFUL ANSWER -- so the failure reached a human
#  on stderr and was CONCEALED FROM THE PROGRAM. Tony ruled them promoted one at
#  a time, each with two rows: the caller's read, and the F-41-style row that
#  the statement after does not run.
#
#  ⚠ ST-1's CALLER ROW IS A FINDING RATHER THAN A FORMALITY. It was predicted to
#  read 111 -- a refusal returns null, so surely nothing is written. It does not:
#  stRead comes back as its own TAG, bear-trap #26's signature for no data. THE
#  ASSIGNMENT TOOK AND WROTE THE NULL. A refusal inside an expression BLANKS ITS
#  ASSIGNMENT TARGET, which is a consequence of the ruling nobody stated. Pinned
#  by value so it cannot change quietly.
#  ---- opIN's three arms, and the directives buffer arm ----------------------
#  Minted 2026-09-08 with the opIN reorder (groupList arm moved to the FRONT).
#  `X IN Y` calls opIN with argument=Y (CONTAINER) and target=X (NEEDLE); the arms
#  are tried in order and FIRST MATCH WINS, so the order is load-bearing and two
#  of the three arms had no cover at all until now.
#
#  ⚠ IA-G3 IS THE ROW THIS BLOCK EXISTS FOR. Before the reorder it read 1: a
#  registry carries BOTH a character set and a group list, the isSET arm matched
#  first, and `set.foundIn(target.text)` on a data-less field gets that field's
#  own TAG back (bear-trap #26) -- so a character-set test was being handed a
#  name and answered true for everything, including a field declared in the
#  fixture's own define block. Any census built on IN was unmeasurable.
#
#  ⚠ EVERY ZERO ROW HERE HAS A NON-ZERO SIBLING. S2 pairs with S1, G3 with G1/G2.
#  A row that only ever wants 0 cannot tell "answered false" from "answered
#  nothing".
run1 inArmsT "$T/ia"; check "inArmsT runs (opIN arms)" 0 $?
sentinel "inArmsT sentinel (no truncation)" "$T/ia" "INARMST SENTINEL"
for _r in "IA-S1 set arm, valid name   = 1|IA-S1 setArm  plain-name  =  1" \
          "IA-S2 set arm, has spaces   = 0|IA-S2 setArm  has-spaces  =  0" \
          "IA-G1 list arm, top level   = 1|IA-G1 listArm top-level   =  1" \
          "IA-G2 list arm, DESCENDS    = 1|IA-G2 listArm deep        =  1" \
          "IA-G3 list arm, absent      = 0|IA-G3 listArm absent      =  0"; do
    _lbl=${_r%%|*}; _want=${_r##*|}
    if grep -qF "$_want" "$T/ia"; then
        echo "  ok    inArmsT $_lbl -- PINNED BY VALUE"; green=$((green+1))
    else
        echo "  FAIL  inArmsT $_lbl -- MOVED. opIN's arm order or firstComponent"
        echo "        changed. G3 back to 1 means the isSET arm is shadowing the"
        echo "        lookup again and every IN answer is true."; fail=1
    fi
done

#  THE BUFFER ARM, gated through incant/directives, which is the only live
#  customer of it (replaceAt: `if fromThis IN source;` where source is a buffer).
#  ⚠ IT IS GATED HERE BECAUSE THE FLEET COULD NOT SEE IT. directives is not a
#  fleet citizen and has no sentinel of its own, so the opIN reorder was checked
#  against it BY HAND. This row makes that hand-check standing (H12: a green
#  fleet is evidence only about what the fleet reads).
#  ⚠ SAFE TO RUN: measured 2026-09-08 -- it mutates no tracked file and its
#  output is byte-identical across consecutive runs.
#  ⚠⚠ ROWS 2 AND 3 GRADUATED 2026-09-15 (H6), AND THEIR OLD PINS ARE THE
#  SENTENCE THIS RULE ASKS FOR. Row 2 pinned "Did not find matchOnThis: in
#  source" as a pre-existing defect; row 3 pinned "toThis        print x:;" as
#  its anti-vacuity sibling -- and that pinned value WAS the bug, because the
#  literal string `toThis` is what got written instead of toThis's value
#  (bear-trap #26's tag echo). Both had ONE cause: replaceAt and insertAt read
#  the hoisted local directly, and the `:argument` hoist makes a HOLDER, whose
#  later reads spell `*name` (bear-trap #50). Three stars fixed both.
#  The rows now pin the edits the fixture's own header promises.
#  ⚠ ROW 5 IS THE ONE THAT MATTERS FOR GENERATED BATCHES: a directive whose
#  fromThis is absent must write NOTHING. It used to write its toThis at the
#  buffer head, so one stale fromThis silently corrupted the top of the file.
#  getMarkLineAt now ARMS on no-match -- which its own comment said it did not
#  -- and insertAt's activation ends. Asserted BY VALUE (the refusal names
#  itself) and paired with row 6, its anti-vacuity sibling.
#  ⚠ DRIVES incant/pop/dirT, NOT incant/directives. Split 2026-09-15: the
#  actions moved to a DEFINITIONS-ONLY incant/directives that ends in bail(),
#  so it can be include()d by a generated directive file instead of being
#  copy-pasted into one. dirT includes it and owns the samples and the driver.
#  neighbour <file> <payload> <offset> <expected> -- assert the line <offset>
#  away from the one carrying <payload>. This is how "before" and "after" are
#  told apart AT ALL: every row here used to grep only that the payload was
#  PRESENT, and presence is satisfied identically by a payload on either side of
#  its anchor. F-67 sat undetected behind exactly that for as long as the rows
#  existed -- where=before wrote its value, so the row was green, and it wrote it
#  in the wrong place.
#  ⚠ IT PRINTS THE LINE IT FOUND ON A FAILURE, because "not where it should be"
#  without saying where it IS costs the next reader a run.
neighbour () {
    local _f=$1 _pay=$2 _off=$3 _want=$4 _lbl=$5
    local _n=$(grep -n -F -- "$_pay" "$_f" | head -1 | cut -d: -f1)
    if [ -z "$_n" ]; then
        echo "  FAIL  directives $_lbl -- the payload '$_pay' is not in the capture"; fail=1; return
    fi
    local _got=$(sed -n "$((_n+_off))p" "$_f")
    if [ "$_got" = "$_want" ]; then
        echo "  ok    directives $_lbl -- PLACEMENT PINNED BY VALUE"; green=$((green+1))
    else
        echo "  FAIL  directives $_lbl -- want the neighbour to read"
        echo "          $_want"
        echo "        got"
        echo "          $_got"; fail=1
    fi
}

run1 dirT "$T/dirv"; check "directives runs (opIN buffer arm)" 0 $?
sentinel "directives sentinel" "$T/dirv" "DIRT SENTINEL"
for _r in "buffer arm reached (replaceAt ran)|Running replaceAt" \
          "replaceAt REPLACED its match|	Stick this in instead" \
          "insertAt where=before DID write its VALUE|print \"Stuck this in before\":;" \
          "insertAt where=after DID write its VALUE|print \"Stuck this in after\":;"; do
    _lbl=${_r%%|*}; _want=${_r##*|}
    if grep -qF "$_want" "$T/dirv"; then
        echo "  ok    directives $_lbl -- PINNED BY VALUE"; green=$((green+1))
    else
        echo "  FAIL  directives $_lbl -- MOVED. The buffer arm of opIN is the"
        echo "        suspect; it is the arm the 2026-09-08 reorder moved past."; fail=1
    fi
done
#  THE MISS PAIR. Row A is presence-with-value on the REFUSAL (H4: the miss
#  announces itself by name, so deleting the guard cannot satisfy this row).
#  Row B is its anti-vacuity sibling -- a mechanism that inserted nothing at all
#  would pass row A for the wrong reason.
if grep -qF "getLine: no line in the buffer contains the match text" "$T/dirv"; then
    echo "  ok    directives a MISS refuses BY NAME -- PINNED BY VALUE"; green=$((green+1))
else
    echo "  FAIL  directives a miss no longer refuses by name. getMarkLineAt's"
    echo "        no-match arm is the suspect; without it a stale fromThis"
    echo "        writes at the buffer head instead of doing nothing."; fail=1
fi
if grep -qF "MISS-MUST-NOT-APPEAR" "$T/dirv"; then
    echo "  FAIL  directives a MISS WROTE ITS PAYLOAD -- the buffer was corrupted"
    echo "        at the head. This is the 2026-09-15 defect returning."; fail=1
else
    echo "  ok    directives a miss wrote nothing (paired with the row above)"; green=$((green+1))
fi

#  ---- dotChainT: what each dot spelling reads --------------------------------
#  Built 2026-09-16 with the chain fold. The tree is seeded with REAL VALUES --
#  dcMid=MIDVAL, dcLeaf=LEAFVAL -- so a row that reaches its node answers with a
#  VALUE while a row that merely reaches a data-less node answers with a TAG, and
#  the two are told apart on sight rather than by trust.
#  ⚠ DC-2 AND DC-4 ARE THE FOLD. Before it they read `xl1` -- interpretXP's
#  juxtaposition accumulator -- because the trailing `.c` parsed as a whole second
#  TokenXP that produced no dot call and simply sat next to the term on its left.
#  ⚠ DC-7 AND DC-8 ARE THE ROWS THAT PROVE THE BARE FORM SURVIVED. They are tag
#  echoes, pinned AS echoes: a leading dot with nothing to its left is unchanged
#  by the fold, and if either ever answers with a value the fold has reached a
#  seam it was ruled to leave alone.
run2 dotChainT "$T/dc.o" "$T/dc.e"; check "dotChainT runs" 0 $?
sentinel "dotChainT sentinel" "$T/dc.o" "DOTCHAIN SENTINEL"
for _r in "DC-1 a.b        = MIDVAL|DC-1 a.b        =  MIDVAL" \
          "DC-2 a.b.c      = LEAFVAL  (THE FOLD)|DC-2 a.b.c      =  LEAFVAL" \
          "DC-3 a[b]       = MIDVAL|DC-3 a[b]       =  MIDVAL" \
          "DC-4 a[b].c     = LEAFVAL  (THE FOLD)|DC-4 a[b].c     =  LEAFVAL" \
          "DC-5 *a.b       = MIDVAL|DC-5 *a.b     =  MIDVAL" \
          "DC-7 .b afterCall stays an ECHO|DC-7 .b afterCall =  dcG" \
          "DC-8 .b noLastREF stays an ECHO|DC-8 .b noLastREF =  dcI"; do
    _lbl=${_r%%|*}; _want=${_r##*|}
    if grep -qF "$_want" "$T/dc.e"; then
        echo "  ok    dotChain $_lbl -- PINNED BY VALUE"; green=$((green+1))
    else
        echo "  FAIL  dotChain $_lbl -- MOVED. Actual:"
        grep -F "${_lbl%% *}" "$T/dc.e" | sed 's/^/          /'; fail=1
    fi
done

#  ---- the CHAIN: four names fold, and the seed is proven first ---------------
#  Built 2026-09-17. `a.b.c.d` read MIDVAL -- depth 2 -- until the fold learned to
#  SPLICE. ⚠ THE PARSE GROUPS DOTS IN PAIRS and that is the whole finding: TokenXP takes
#  ONE leading unary and ONE postfix, so `a.b.c.d` is TWO terms (`a.b` and `.c.d`), not
#  four. The orphan is therefore `.`(c.d), and the old fold WRAPPED it, building
#  `(a.b).(c.d)` and handing opDot a dot node as its right operand. foldDot now pushes the
#  left operand into the INNERMOST-LEFT position instead. docs/dotChain.md has the arms.
#
#  ⚠ DC-S IS THE ROW THAT MAKES DC-A AND DC-B MEAN ANYTHING. The old wrong answer was
#  MIDVAL, which is ALSO what an unseeded dcTwig produces -- so the seed is read stepwise
#  through subscripts, where the answer is not in doubt, before either chain row is read.
if grep -qF "DC-S seed: mid= MIDVAL leaf= LEAFVAL twig= TWIGVAL" "$T/dc.e"; then
    echo "  ok    dotChain DC-S the tree really is four deep -- DC-A/DC-B are not vacuous"; green=$((green+1))
else
    echo "  FAIL  dotChain DC-S seed is wrong, so the two rows below assert NOTHING. Actual:"
    grep -F "DC-S" "$T/dc.e" | sed 's/^/          /'; fail=1
fi
for _r in "DC-A a.b.c.d  = TWIGVAL  (FOUR names)|DC-A a.b.c.d    =  TWIGVAL" \
          "DC-B a[b].c.d = TWIGVAL  (subscript then chain)|DC-B a[b].c.d   =  TWIGVAL"; do
    _lbl=${_r%%|*}; _want=${_r##*|}
    if grep -qF "$_want" "$T/dc.e"; then
        echo "  ok    dotChain $_lbl -- PINNED BY VALUE"; green=$((green+1))
    else
        echo "  FAIL  dotChain $_lbl -- MOVED. A MIDVAL here is the pre-fold answer. Actual:"
        grep -F "${_lbl%% *}" "$T/dc.e" | sed 's/^/          /'; fail=1
    fi
done

#  ---- F-72: a.*b is REFUSED, once, and its value is unchanged ----------------
#  Built 2026-09-17. `a.*b` never reaches opDot as a unary: it parses as TWO
#  terms -- `a` bare and `*b` unary-only, no dot-COMPOSED arm -- and opDot then
#  arrives with a NULL right operand because `*b` on a non-group field yields
#  null by the 09-05 star ruling. opDot's lastREF fixup cannot tell that null
#  from a LEADING dot, so it rewrites BOTH operands and the expression silently
#  becomes `.a`. The refusal therefore sits in interpretXP, where the uxp still
#  carries its operator, and NOT in opDot where the ruling first sited it.
#
#  ⚠ THREE ROWS, AND THE COUNT IS ONE OF THEM. The refusal fires on the
#  EXPRESSION BUILD, not per execution, so a fixture calling dcR9 twice still
#  sees one line. And it must be exactly ONE: the backward walk reaches the arg
#  block once with `op` set and again with `target` set, so a seat placed above
#  the target guard fires TWICE on one expression. That was the first cut, and
#  the count row is what would catch it coming back.
#
#  ⚠ THE VALUE ROW IS NOT REDUNDANT WITH THE REFUSAL ROW. This landing is a
#  DIAGNOSTIC and deliberately changes no value -- `refuse()` proper was NOT used
#  because it raises ruler.refused, which aCTionDefinE's refusalBoundary reads to
#  REMOVE THE DEFINITION FROM THE REGISTRY. Whether a.*b should kill its
#  enclosing define is a ruling nobody has made. The echo row is what will go red
#  the day someone escalates, which is exactly when a human should look.
if grep -qF "REFUSED . -- unary deref on the right of a dot is never seen by opDot" "$T/dc.e"; then
    echo "  ok    dotChain DC-9 a.*b is REFUSED, by message not by absence"; green=$((green+1))
else
    echo "  FAIL  dotChain DC-9 a.*b -- NO REFUSAL. Actual:"
    grep -F "REFUSED" "$T/dc.e" | sed 's/^/          /'; fail=1
fi
_dcn=$(grep -cF "REFUSED . -- unary deref on the right of a dot" "$T/dc.e")
if [ "$_dcn" = 1 ]; then
    echo "  ok    dotChain DC-9 refuses EXACTLY ONCE (seat is inside the target guard)"; green=$((green+1))
else
    echo "  FAIL  dotChain DC-9 refused $_dcn times, want exactly 1 -- a count of 2 means"
    echo "        the seat drifted ABOVE interpretXP's target guard and fires on both"
    echo "        passes of the backward walk"; fail=1
fi
#  ⚠ RE-PINNED 2026-09-17 WITH A SENTENCE (H6), NOT SILENCED. The echo row above
#  predicted its own death -- "the row that goes red the day someone escalates" -- and
#  Tony ruled the escalation the same day. DC-9 no longer prints a value AT ALL:
#  refuse() ends the action, aCTionBlocK breaks, and dcR9's cerr never runs.
#  ⚠ THE COUNT IS HOW THAT IS PINNED, BECAUSE "the line is gone" IS AN ABSENCE AND H4
#  FORBIDS ONE. Eight DC value lines is a VALUE: DC-0,1,2,3,4,5,7,8 present and DC-9
#  absent. Nine would mean the escalation was reverted; seven would mean something
#  ELSE stopped printing, which is a different fact and gets looked at.
_dcv=$(grep -cE "^DC-[0-9]" "$T/dc.e")
if [ "$_dcv" = 8 ]; then
    echo "  ok    dotChain DC-9 ABORTS -- 8 value lines, DC-9 among the missing (escalated)"; green=$((green+1))
else
    echo "  FAIL  dotChain expected 8 DC value lines, got $_dcv -- 9 means the F-72"
    echo "        escalation to refuse() was reverted; fewer means a DIFFERENT row died"
    grep -E "^DC-[0-9]" "$T/dc.e" | sed 's/^/          /'; fail=1
fi

#  ---- parserTest: the LIVE parser incantation's own POP -----------------------
#  Tony, ruled 2026-09-17. IncantForms/WorkingOn/parser became definitions-only so utilities
#  could include it; this is where those definitions are measured, across FOUR roots.
#  ⚠ IT DOES NOT GATHER anyOrNumT's OR trigDO's CALLS, and that is a CORRECTION rather than
#  a shortfall. Those two carry their own COMPLETE FROZEN COPIES of the incantation --
#  generateParse, walkRules, compileRules, parser -- by design; anyOrNumT's header says so
#  in terms. They never called the shared definitions, so there was nothing of theirs to
#  gather. What they needed was for their frozen names to stop COLLIDING with the live
#  ones, which is a rename (aon*/td*), not a move. Their roots are covered here against the
#  LIVE copy, which is NEW coverage rather than relocated coverage.
#  ⚠⚠ NO ROW PINS AN ANSWER, DELIBERATELY. Two of these roots have never run at all -- CASE
#  2 was dead code behind a second stop() in the source file, and the live parser has never
#  been driven at ANYorNum. Pinning a number never produced is inventing a target. What is
#  asserted is that the run REACHES ITS FOOT, by counting markers against the sentinel.
#  ⚠⚠ PT-4 ADDED 2026-09-18 -- STATION 4's ROOT, AND IT COULD NOT BE DRIVEN BEFORE. `list`
#  lives in UnitTests, not Grokking, and `parser` read its root as Grokking[argument.taG],
#  so parser(list) looked up a name absent from that registry and generated for a node called
#  `argument`. The root is now taken BARE. parser(list) generates and compiles.
#  ⚠ PT-4 DOES NOT FIRE `list`, DELIBERATELY: parser(list) followed by testList() SPINS in a
#  file where it is the only case -- 100% CPU, RSS flat, reproduced twice. It completes HERE,
#  after PT-1..PT-3, so the outcome depends on what was generated before it. fixIts F-87.
#  Rule H5: a fixture must not be able to take the suite hostage.
run2 parserTest "$T/ptst.o" "$T/ptst.e"; check "parserTest runs" 0 $?
sentinel "parserTest sentinel" "$T/ptst.e" "PARSERTEST SENTINEL"
_ptn=$(grep -cE "^PT-[0-9]" "$T/ptst.e")
if [ "$_ptn" = 4 ]; then
    echo "  ok    parserTest all 4 roots reached -- Search, DO, ANYorNum, list (no answers pinned)"; green=$((green+1))
else
    echo "  FAIL  parserTest reached $_ptn of 4 roots -- a case died before the next marker."
    echo "        Read WITH the sentinel: a missing sentinel means the last one hung or died."
    grep -E "^PT-" "$T/ptst.e" | sed 's/^/          /'; fail=1
fi
#  ---- THE ROAD CHECK (Clay's dispatch, 2026-09-23). A drive that is meant for the NEW road
#  must reach parseRule; one that silently falls back to the OLD road reads the same answer
#  and was invisible to every row above. Counted from measureParseResult's PARSERESULT lines
#  (parseTrace, switched on in the fixture after parser(Search)), printed every run (H4).
#  PT-1 is the NON-ZERO SIBLING: Search reaches parseRule, so the instrument can see an arrival.
#  PT-2 was BORN RED: since 3f872c4 parser(DO) is refused through define (two DEFINing faces,
#  incant/grammar:66) and installs nothing, so DO("...") ran the old road.
_pt1r=$(awk '/^PT-1 /{f=1} /^PT-2 /{f=0} f' "$T/ptst.e" | grep -c "PARSERESULT")
_pt2r=$(awk '/^PT-2 /{f=1} /^PT-3 /{f=0} f' "$T/ptst.e" | grep -c "PARSERESULT")
echo "  ..    parserTest parseRule arrivals: PT-1 Search = $_pt1r, PT-2 DO = $_pt2r (want each > 0)"
if [ "$_pt1r" -gt 0 ]; then echo "  ok    parserTest PT-1 road check -- the Search drive reached parseRule"; green=$((green+1))
else echo "  FAIL  parserTest PT-1 road check -- 0 arrivals; the instrument cannot see the new road"; fail=1; fi
#  exposedA SEQ 329 R0 (Tony), bucket (a), switch on: green on trunk by luck -- bodies built from bare reads of 1; with D1 the real body is generated and the candidate refuses it at compile.
if [ "$_pt2r" -gt 0 ]; then echo "  ok    parserTest PT-2 road check -- the DO drive reached parseRule (NEW road)"; green=$((green+1))
else echo "  FAIL  parserTest PT-2 road check -- 0 arrivals: the DO drive ran the OLD road. BORN RED 2026-09-23"
     echo "        (parser(DO) refused through define); green when define is labelled."; fail=1; fi

#  ---- paReachT: nothing on the new road reaches parseAction (pinned at 0, Tony 2026-09-24) ----
#  parseAction still clears its label after a successful action; it is left alone ONLY because no
#  face reaches it. The total PARSECLASS count is the anti-vacuity sibling: a zero from an
#  instrument that printed nothing would otherwise pass.
run2 paReachT "$T/par.o" "$T/par.e"; check "paReachT runs" 0 $?
sentinel "paReachT sentinel" "$T/par.e" "PAREACH SENTINEL"
_pat=$(awk '/^PA BEGIN/{f=1} /^PA END/{f=0} f' "$T/par.e" | grep -c "PARSECLASS")
_paa=$(awk '/^PA BEGIN/{f=1} /^PA END/{f=0} f' "$T/par.e" | grep -c "PARSECLASS.*method=parseAction")
echo "  ..    paReachT faces classified = $_pat, of them parseAction = $_paa"
#  exposedA SEQ 329 R0 (Tony), bucket (a), switch on: green on trunk by luck -- bodies built from bare reads of 1; with D1 the real body is generated and the candidate refuses it at compile.
if [ "$_pat" -gt 0 ]; then echo "  ok    paReachT anti-vacuity: generation classified $_pat faces"; green=$((green+1))
else echo "  FAIL  paReachT anti-vacuity: no PARSECLASS lines -- the instrument saw nothing"; fail=1; fi
if [ "$_paa" -eq 0 ]; then echo "  ok    paReachT parseAction faces = 0"; green=$((green+1))
else echo "  FAIL  paReachT: something now reaches parseAction -- apply clear-only-on-failure (docs/parseSiblings.md (retired 2026-11-11, git 2144dde6)) and add a value row"
     awk '/^PA BEGIN/{f=1} /^PA END/{f=0} f' "$T/par.e" | grep "method=parseAction" | sed 's/^/          /'; fail=1; fi

#  ---- unaryNatT: F-114 site 3, a LEADING UNARY, driven natively ----
#  setTargetFlag (2026-09-24) gives the new road the isTarget only getWhatFollows computed. Without it
#  ANYorNum's NumbeR is never retagged and aCTionTokenXP reads a null ANYorNum at 139.
#  H7, measured at minting: the call removed, unNeg and unDot exit 139; unAbc stays green.
for _un in "unNeg ExpressioN" "unDot ExpressioN" "unSet StatemenT" "unAbc ExpressioN" "unPrDot StatemenT" "unPr05 StatemenT"; do
    set -- $_un
    sed "s/^UNDRIVE;\$/$2($1);/" incant/pop/unaryNatT > "$T/$1.twk"
    $B "$T/$1.twk" > "$T/$1.o" 2> "$T/$1.e" & _cap "unaryNatT $1"; check "unaryNatT $1 ($2) runs" 0 $?
    sentinel "unaryNatT $1 sentinel" "$T/$1.e" "UNARYNAT SENTINEL"
    _ur=$(awk '/^UN BEGIN/{f=1} /^UN RETURNED/{f=0} f' "$T/$1.e" | grep -c "PARSERESULT")
    echo "  ..    unaryNatT $1 parseRule arrivals in the drive = $_ur (want > 0)"
    #  exposedA SEQ 329 R0 (Tony), bucket (a), switch on: green on trunk by luck -- bodies built from bare reads of 1; with D1 the real body is generated and the candidate refuses it at compile.
    if [ "$_ur" -gt 0 ]; then echo "  ok    unaryNatT $1 road check -- the drive reached parseRule"; green=$((green+1))
    else echo "  FAIL  unaryNatT $1 road check -- 0 arrivals: no new-road drive happened"; fail=1; fi
done
if grep -qE '^UN S2Y= ?-7 ?$' "$T/unSet.e"; then echo "  ok    unaryNatT unSet value -- s2Y = -7 stored -7"; green=$((green+1))
else echo "  FAIL  unaryNatT unSet value -- s2Y is not -7: $(grep '^UN S2Y=' "$T/unSet.e")"; fail=1; fi

#  F-117 (Tony's ruling (a), 2026-09-24): A NUMBER NEEDS A LEADING DIGIT. `.5` is refused BY NAME on both roads and
#  its print prints nothing; 0.5 is the control. H7, measured at landing: the refusal removed, the old road dies in
#  opDot (139) and the new road prints nothing with no REFUSED line.
_unout() { grep -vE '^(compile|Generating|setParse|walkRules|stop:)|= CodE|^[[:space:]]|^$' "$T/$1.o" | tr -d '\n'; }
for _f in unDot unPrDot; do
    if grep -q 'REFUSED .*`\.5` is not a number.*write 0\.5' "$T/$_f.e"; then echo "  ok    unaryNatT $_f refuses .5 by name"; green=$((green+1))
    else echo "  FAIL  unaryNatT $_f did not refuse .5 by name"; fail=1; fi
done
if [ -z "$(_unout unPrDot)" ]; then echo "  ok    unaryNatT unPrDot value -- the refused print printed nothing"; green=$((green+1))
else echo "  FAIL  unaryNatT unPrDot value -- the refused print printed [$(_unout unPrDot)]"; fail=1; fi
if [ "$(_unout unPr05)" = "0.5 " ]; then echo "  ok    unaryNatT unPr05 control -- print 0.5; printed 0.5"; green=$((green+1))
else echo "  FAIL  unaryNatT unPr05 control -- expected '0.5 ': [$(_unout unPr05)]"; fail=1; fi
run2 dotNumT "$T/dn.o" "$T/dn.e"; check "dotNumT runs" 0 $?
sentinel "dotNumT sentinel" "$T/dn.e" "DOTNUM SENTINEL"
if grep -q 'REFUSED .*`\.5` is not a number.*write 0\.5' "$T/dn.e"; then echo "  ok    dotNumT old road refuses .5 by name"; green=$((green+1))
else echo "  FAIL  dotNumT old road did not refuse .5 by name"; fail=1; fi
if [ "$(grep -vE '^(compile|Generating|stop:)|^$' "$T/dn.o" | tr -d '\n')" = "0.5 " ]; then echo "  ok    dotNumT value -- only 0.5 printed"; green=$((green+1))
else echo "  FAIL  dotNumT value -- expected only '0.5 ': [$(grep -vE '^(compile|Generating|stop:)|^$' "$T/dn.o" | tr '\n' '|')]"; fail=1; fi

#  ---- nestNatT: F-114 site-1 residue, a nested call of the SAME rule, driven natively ----
#  COUNTS MOVED 2026-09-27 (SEQ 209): the parseRule arrivals for nnFmt / nnFmtN / nnFmtS (`#5d`, `#5d s2N`, `#5.2d`)
#  went 27 / 27 / 30 -> 14 / 19 / 17 -- new road now agrees with the old road; the old pin held a zero-width leaf failure (nameSet*/Modifier*), so the format drives stop backtracking round
#  a failed zero-width match. Same family as the pairs inputs `#5.2d` and `#-5s`. The rows pin > 0 and did not move.
#  parseRule's call bracket (2026-09-24) is what these certify: without it the outer ExpressioN
#  fires on an empty list and dies in interpretXP at 139. nnAbc is the no-nesting control.
#  H7, measured at minting: bracket removed -> the three nested copies exit 139, nnAbc stays green.
for _nn in "nnFmt ExpressioN" "nnFmtN ExpressioN" "nnFmtS StatemenT" "nnAbc ExpressioN"; do
    set -- $_nn
    sed "s/^NNDRIVE;\$/$2($1);/" incant/pop/nestNatT > "$T/$1.twk"
    $B "$T/$1.twk" > "$T/$1.o" 2> "$T/$1.e" & _cap "nestNatT $1"; check "nestNatT $1 ($2) runs" 0 $?
    sentinel "nestNatT $1 sentinel" "$T/$1.e" "NESTNAT SENTINEL"
    _nr=$(awk '/^NN BEGIN/{f=1} /^NN RETURNED/{f=0} f' "$T/$1.e" | grep -c "PARSERESULT")
    echo "  ..    nestNatT $1 parseRule arrivals in the drive = $_nr (want > 0)"
    #  exposedA SEQ 329 R0 (Tony), bucket (a), switch on: green on trunk by luck -- bodies built from bare reads of 1; with D1 the real body is generated and the candidate refuses it at compile.
    if [ "$_nr" -gt 0 ]; then echo "  ok    nestNatT $1 road check -- the drive reached parseRule"; green=$((green+1))
    else echo "  FAIL  nestNatT $1 road check -- 0 arrivals: no new-road drive happened"; fail=1; fi
    #  THE DIRECT ROW (2026-09-24): the OUTERMOST ExpressioN fires last, and its label must still
    #  carry its child after the inner same-rule call. H7, measured: bracket removed -> nnFmt's last
    #  fire reads n=0 (then 139), nnAbc still 1 -- so on nnAbc this row is the control, not the claim.
    _nk=$(awk '/^NN BEGIN/{f=1} /^NN RETURNED/{f=0} f' "$T/$1.e" | grep 'LABELKIDS ExpressioN' | tail -1 | sed 's/.*n=//')
    echo "  ..    nestNatT $1 outer ExpressioN label children at its fire = ${_nk:-none} (want >= 1)"
    if [ -n "$_nk" ] && [ "$_nk" -ge 1 ]; then echo "  ok    nestNatT $1 outer label survived the inner call"; green=$((green+1))
    else echo "  FAIL  nestNatT $1 outer label EMPTY at its fire -- an inner same-rule call took it"; fail=1; fi
done

#  ---- quoteNatT: F-114 site 2, quoted input driven NATIVELY, one process per input ----
#  BORN RED 2026-09-24: every quoted drive dies at aCTionQuotE (quoteBody null), exit 139, plain,
#  under MallocScribble and traced alike. The template's dead region says why the inputs live in
#  define fields: an inline literal abandons the file at exit 0 and drives nothing.
#  PRESENCE-WITH-VALUE (H4): QN RETURNED and the sentinel must print, and the road count must be
#  non-zero. The abc copy is the anti-vacuity sibling -- green today, so a template that silently
#  stopped driving anything would turn it red with the rest.
for _qn in "qnHi ExpressioN" "qnPr StatemenT" "qnCe StatemenT" "qnPs StatemenT" "qnEq ExpressioN" "qnAbc ExpressioN"; do
    set -- $_qn
    sed "s/^QNDRIVE;\$/$2($1);/" incant/pop/quoteNatT > "$T/$1.twk"
    $B "$T/$1.twk" > "$T/$1.o" 2> "$T/$1.e" & _cap "quoteNatT $1"; check "quoteNatT $1 ($2) runs" 0 $?
    sentinel "quoteNatT $1 sentinel" "$T/$1.e" "QUOTENAT SENTINEL"
    _qr=$(awk '/^QN BEGIN/{f=1} /^QN RETURNED/{f=0} f' "$T/$1.e" | grep -c "PARSERESULT")
    echo "  ..    quoteNatT $1 parseRule arrivals in the drive = $_qr (want > 0)"
    #  exposedA SEQ 329 R0 (Tony), bucket (a), switch on: green on trunk by luck -- bodies built from bare reads of 1; with D1 the real body is generated and the candidate refuses it at compile.
    if [ "$_qr" -gt 0 ]; then echo "  ok    quoteNatT $1 road check -- the drive reached parseRule"; green=$((green+1))
    else echo "  FAIL  quoteNatT $1 road check -- 0 arrivals: no new-road drive happened"; fail=1; fi
done

#  quoteNatT VALUE ROWS (2026-09-24): returning is not being right. The two print drives must
#  print what they were given -- a quoted literal and a mixed list -- read off stdout.
if grep -qE '^hi ?$' "$T/qnPr.o"; then echo "  ok    quoteNatT qnPr value -- print \"hi\"; printed hi"; green=$((green+1))
else echo "  FAIL  quoteNatT qnPr value -- print \"hi\"; did not print hi"; fail=1; fi
if grep -qE '^0 and 0 ?$' "$T/qnPs.o"; then echo "  ok    quoteNatT qnPs value -- print s2N \"and\" s2Y printed 0 and 0"; green=$((green+1))
else echo "  FAIL  quoteNatT qnPs value -- print s2N \"and\" s2Y did not print 0 and 0"; fail=1; fi

#  ---- deferNatT: F-114 THE HANGS -- deferredAbove walks the activation list on the new road ----
#  H7, measured at minting: the change set removed and rebuilt, dfSub and dfCall hang again.
for _df in "dfSub ExpressioN" "dfCall ExpressioN" "dfPrint StatemenT" "dfAbc ExpressioN" "dfLeak StatemenT dfIf0" "dfLeakW StatemenT dfWh0" "dfLeak1 StatemenT dfIf1"; do
    set -- $_df
    if [ -n "$3" ]; then sed "s/^DFDRIVE;\$/$2($3);\
$2(dfPlain);/" incant/pop/deferNatT > "$T/$1.twk"
    else sed "s/^DFDRIVE;\$/$2($1);/" incant/pop/deferNatT > "$T/$1.twk"; fi
    $B "$T/$1.twk" > "$T/$1.o" 2> "$T/$1.e" & _cap "deferNatT $1"; check "deferNatT $1 ($2) runs" 0 $?
    sentinel "deferNatT $1 sentinel" "$T/$1.e" "DEFERNAT SENTINEL"
done
_dfw() { awk '/^DF BEGIN/{f=1} /^DF RETURNED/{f=0} f' "$T/dfPrint.e"; }
if _dfw | grep -q "DEFERABOVE rule=NumbeR held=1 end=deferred"; then echo "  ok    deferNatT through the recursion: NumbeR inside s2L[1] sees PrinT's defer"; green=$((green+1))
else echo "  FAIL  deferNatT through the recursion: NumbeR did not read held=1 end=deferred"; _dfw | grep "DEFERABOVE rule=NumbeR" | sed 's/^/          /'; fail=1; fi
if _dfw | grep -q "DEFERABOVE rule=PrinT held=0 end=floor"; then echo "  ok    deferNatT drive floor: PrinT's walk stops at the drive's floor"; green=$((green+1))
else echo "  FAIL  deferNatT drive floor: PrinT's walk did not end at the floor"; _dfw | grep "DEFERABOVE rule=PrinT" | sed 's/^/          /'; fail=1; fi
if grep -qE '^aa ?$' "$T/dfPrint.o"; then echo "  ok    deferNatT dfPrint value -- print s2L[1]; printed aa"; green=$((green+1))
else echo "  FAIL  deferNatT dfPrint value -- print s2L[1]; did not print aa"; fail=1; fi
#  THE (b) TRIPWIRE (Tony, 2026-09-24), after ruling (b) refined: a fire INSIDE a drive that took the
#  parentStuff CHAIN walk, on a rule that carries an action, could not see its ancestors. Pinned at 0.
#  Born red under ruling (a) (ShortcuT, held=0); green once every in-drive fire walks the list.
#  COUNT MOVED 2026-09-27 (SEQ 209) 413 -> 429, all of it from nnFmt / nnFmtN / nnFmtS (14/14/17 -> 17/24/20 in-drive
#  fires; every other trace file unmoved): new road now agrees with the old road; the old pin held a zero-width leaf failure (nameSet*/Modifier*). The chain-walk count stays 0.
#  COUNT MOVED 2026-10-01 446 -> 2856 (stroke 5.5a, SEQ 242 R1, accepted, no pin): old-road parse() now pushes activations, so deferredAbove takes the list walk where it took the chain; no answer changed and the guarded chain-walk count stays 0.
#  CHAIN ROW RETIRED 2026-10-01 (stroke 5.5b, SEQ 245 R1): deferredAbove's parentStuff walk is DELETED, so "an action fires
#  inside a drive on the chain" is unconstructable -- the witness lost its walk= column with it. Mapping: the question it
#  guarded (an in-drive fire sees its ancestors) is asserted by value below, ShortcuT held=1 inside a print drive.
_twt=0
for _f in "$T"/nn*.e "$T"/un*.e "$T"/qn*.e "$T"/df*.e "$T"/dwn.e; do
    [ -f "$_f" ] || continue
    _twt=$((_twt + $(grep -c "DEFERABOVE.*inDrive=1" "$_f")))
done
echo "  ..    (b) tripwire: fires inside a drive = $_twt"
#  greenDrift SEQ 452 R1 (string-lead, 2026-10-28), recorded and not pinned (each row asserts > 0 or prints its count): this
#  count 2809 -> 2752, loopVerdict's 297 -> 232, probeDoorT IF / WhilE terms 66 / 67 -> 67 / 68, tokJitT iterate terms 46 -> 48,
#  termCountT's jitted lines 668 -> 670 (= its plain run, green). They moved with StringXP's lead going from `#` to the
#  labelled word `string` (they move with or without followedBy, measured); the per-row mechanism is not measured.
if [ "$_twt" -gt 0 ]; then echo "  ok    (b) tripwire anti-vacuity: $_twt fires inside drives witnessed"; green=$((green+1))
else echo "  FAIL  (b) tripwire anti-vacuity: no fire inside a drive was witnessed"; fail=1; fi
#  THE CERTIFICATE VALUE: ShortcuT, an old-road rule with an action, fired inside the `print ... :;` drive,
#  sees PrinT's defer. H7: under ruling (a) it read held=0, so this row goes red with (b) removed.
if grep -qE "DEFERABOVE rule=ShortcuT .*held=1 .*inDrive=1" "$T/qnPs.e"; then echo "  ok    (b) ShortcuT inside a print drive reads held=1"; green=$((green+1))
else echo "  FAIL  (b) ShortcuT inside a print drive does NOT read held=1"; grep -h "DEFERABOVE rule=ShortcuT" "$T/qnPs.e" | sort | uniq -c | sed 's/^/          /'; fail=1; fi
#  THE LEAK VALUE ROWS -- DISCRIMINATING since the F-120 fix (2026-09-24): `$` now applies on the new road, so a
#  `$` print run under a false guard would print `ab`. dfLeak1 is the positive control: under `if 1;` it prints.
_dfout() { grep -vE '^(compile|Generating|setParse|walkRules|stop:)|= CodE|^[[:space:]]|^$' "$T/$1.o" | tr -d '\n'; }
for _lk in dfLeak dfLeakW; do
    if [ "$(_dfout $_lk)" = "c d " ]; then echo "  ok    deferNatT $_lk value -- a \$ print under a false guard printed nothing; the plain print printed c d"; green=$((green+1))
    else echo "  FAIL  deferNatT $_lk value -- expected exactly 'c d ': [$(_dfout $_lk)]"; fail=1; fi
done
if [ "$(_dfout dfLeak1)" = "abc d " ]; then echo "  ok    deferNatT dfLeak1 positive control -- under if 1 the \$ print ran and applied: abc d (F-120)"; green=$((green+1))
else echo "  FAIL  deferNatT dfLeak1 positive control -- expected 'abc d ': [$(_dfout dfLeak1)]"; fail=1; fi
#  F-116 VALUE ROW: `cerr "hi":;` driven on the new road ends its line.
if grep -qxE 'hi ?' "$T/qnCe.e"; then echo "  ok    quoteNatT qnCe value -- cerr \"hi\":; ended its line (F-116)"; green=$((green+1))
else echo "  FAIL  quoteNatT qnCe value -- cerr \"hi\":; did not end its line: $(grep -m1 '^hi' "$T/qnCe.e")"; fail=1; fi

#  ---- loopVerdict: parseLoop decides on the COUNT; the flag read is gone (Tony, 2026-09-24; SEQ 195) ----
#  measureLoopVerdict prints the flag beside the count at every traced parseLoop verdict. DISAGREE is the case
#  the removed `if sukcess return trueResult` would have decided: a STALE flag and a run short of min.
#  ⚠ RE-PINNED 2026-09-24 WITH A SENTENCE, AND THE "UNCONTROLLED UNTIL REACHABLE" LABEL IS RETIRED: since F-121's
#  fix, parseRule's bracket restores sukcess after every call, so the flag a loop sees afterwards is its PRE-LOOP
#  value -- stale by construction. DISAGREE became reachable at once (13 in the fleet: NamE, Token and PrintXP
#  loops that matched nothing, kount=0, while the restored flag reads 1). Every one of them would have been a
#  FALSE SUCCESS under the removed read; parseLoop returns the count's verdict, and the value rows on those same
#  drives (nestNatT, unaryNatT) stay green. So the row now pins DISAGREE > 0: the witness firing in the fleet is
#  its positive control, and it says why the flag read must stay removed. H7: F-121's sukcess bracket removed ->
#  DISAGREE returns to 0.
#  Since 10921da the flag is stale by construction: this row now shows the COUNT deciding, and the value rows on
#  the same drives (nestNatT, unaryNatT) are the guard (Tony, 2026-09-24).
#  COUNTS MOVED 2026-09-27 (SEQ 206, ruling A) 45 / 13 -> 355 / 152, WITH ITS SENTENCE: every rule body now enters
#  through parseLoop, not only the occurrences with max > 1, so these drives witness many more verdicts. The rows pin
#  > 0 and did not move; the numbers are recorded here so the next reader knows they are expected.
#  AND AGAIN 2026-09-27 (SEQ 209) 355 / 152 -> 310 / 95, all of it from nnFmt / nnFmtN / nnFmtS (verdicts 41/41/47 ->
#  23/32/29): new road now agrees with the old road; the old pin held a zero-width leaf failure (nameSet*/Modifier*). Every other trace file unmoved.
#  AND 37 / 1 -> 310 / 95 on the BRANCH seq212-drive-compile (SEQ 214): ruling A reapplied on top of the driveStep compile and the owner channel.
#  AND 310 / 95 -> 37 / 1 (SEQ 211): RULING A REVERTED 2026-09-27 (SEQ 211): under it a second parser() after BlocK is installed leaves a definer with no method (SEQ 202's compile refusal is the root), so rule bodies no longer all enter parseLoop.
_lvt=0; _lvd=0
for _f in "$T"/nn*.e "$T"/un*.e "$T"/qn*.e; do
    [ -f "$_f" ] || continue
    _lvt=$((_lvt + $(grep -c "LOOPVERDICT" "$_f"))); _lvd=$((_lvd + $(grep -c "LOOPVERDICT.*DISAGREE" "$_f")))
done
echo "  ..    loopVerdict parseLoop verdicts witnessed = $_lvt, of them DISAGREE = $_lvd"
if [ "$_lvt" -gt 0 ]; then echo "  ok    loopVerdict anti-vacuity: $_lvt verdicts witnessed"; green=$((green+1))
else echo "  FAIL  loopVerdict anti-vacuity: no LOOPVERDICT lines -- the instrument saw nothing"; fail=1; fi
#  RETIRED BY MAPPING 2026-10-05 (stroke 1.2d, SEQ 302): "loopVerdict positive control: DISAGREE > 0". Its subject was
#  the success flag on the term face's stuff, printed beside parseLoop's count; RuleStuff.sukcess is gone, so a stale
#  flag cannot exist and LOOPVERDICT prints the count against min only. DISAGREE read 93 on trunk at seal 60 and cannot
#  be printed now. What the row argued -- the COUNT decides parseLoop's verdict -- is carried by the anti-vacuity row
#  above (313 verdicts witnessed, unchanged) and by the value rows on the same drives (nestNatT, unaryNatT), green.

#  ---- probeDoorT: THE NATIVE JITTED DRIVE'S CONTROL (Tony, 2026-09-24) ----
#  probeDrive wraps jitProbeDrive so a jitted drive runs from incant; the lldb probe is for debugging only. Pairs
#  are JITTED then INTERP on one armed carrier (one compile). Rows: every pair agrees on EVERY field (verdict,
#  consumed, terms, fires, true); the certified verdict/consumed hold; the rejects stay 0/0.
#  ⚠ DO accept's term count reads 53 on both roads where station 2 certified 54 (2026-09-23) -- moved by a
#  shared change today, NOT YET EXPLAINED, so the absolute term count is deliberately not pinned here. Single-change
#  test (Tony): with only 5cbe369's leaf sukcess reset removed it reads 55 (and the DO reject 1053, the Token+ spin
#  the reset stops) -- so the reset accounts for -2 and another change today for +1. Bisect PARKED for a jitting
#  pause: verdict, consumed and engine agreement are unaffected.
run2 probeDoorT "$T/pd.o" "$T/pd.e"; check "probeDoorT runs" 0 $?
sentinel "probeDoorT sentinel" "$T/pd.e" "PROBEDOOR SENTINEL"
_pdl() { grep "^PROBEDRIVE root=$1 armed=$2 $3 " "$T/pd.e" | sed -n "${4}p" | sed 's/.* ret=[0-9]* //'; }
for _pp in "ExpressioN ExpressioN 1" "ExpressioN ExpressioN 2" "StatemenT StatemenT 1" "StatemenT PrinT 1" "StatemenT DO 1" "StatemenT DO 2" "StatemenT IF 1" "StatemenT WhilE 1"; do
    set -- $_pp
    _j=$(_pdl $1 $2 JITTED $3); _i=$(_pdl $1 $2 INTERP $3)
    if [ -n "$_j" ] && [ "$_j" = "$_i" ]; then echo "  ok    probeDoorT $2 #$3 jitted = interpreted: $_j"; green=$((green+1))
    else echo "  FAIL  probeDoorT $2 #$3 jitted [$_j] vs interpreted [$_i]"; fail=1; fi
done
_pdv() { if grep -q "^PROBEDRIVE root=$1 armed=$2 INTERP .* verdict=$3 consumed=$4 " "$T/pd.e"; then echo "  ok    probeDoorT $2 on '$5' reads $3/$4"; green=$((green+1)); else echo "  FAIL  probeDoorT $2 on '$5' does not read $3/$4"; fail=1; fi; }
_pdv ExpressioN ExpressioN 1 3 "abc"; _pdv ExpressioN ExpressioN 1 7 "42 rest"; _pdv StatemenT PrinT 1 8 "print 1;"
_pdv StatemenT DO 1 24 "do ... while"; _pdv StatemenT IF 1 18 "if ..."; _pdv StatemenT WhilE 1 21 "while ..."
if [ "$(grep -c '^PROBEDRIVE root=StatemenT armed=StatemenT INTERP .* verdict=0 consumed=0 ' "$T/pd.e")" -ge 3 ]; then echo "  ok    probeDoorT the three stmtRejT rejects read 0/0"; green=$((green+1))
else echo "  FAIL  probeDoorT the stmtRejT rejects do not all read 0/0"; fail=1; fi

#  ---- site1RoadsT: F-114's 29 site-1 rejects, JITTED AGAINST INTERPRETED through the native door ----
#  Owed since the failed-return fix, which was interpreted-only. Each input armed on its root carrier and, where it
#  opens with a keyword, on that rule's carrier. H7 for the door's carrier cache, measured when it was added: without
#  it, re-arming a carrier recompiled it and 20 jitted drives were refused (duplicate symbol).
run2 site1RoadsT "$T/s1r.o" "$T/s1r.e"; check "site1RoadsT runs" 0 $?
sentinel "site1RoadsT sentinel" "$T/s1r.e" "SITE1ROADS SENTINEL"
if [ "$(grep -c 'PROBE REFUSED' "$T/s1r.o")" -eq 0 ]; then echo "  ok    site1RoadsT no jitted drive refused"; green=$((green+1))
else echo "  FAIL  site1RoadsT $(grep -c 'PROBE REFUSED' "$T/s1r.o") jitted drives refused"; fail=1; fi
_s1=$(grep '^PROBEDRIVE root=' "$T/s1r.e" | sed 's/ ret=[^ ]* / /' | awk '{t=$4; sub(/^[^ ]* [^ ]* [^ ]* [^ ]* /,""); if (t=="JITTED") j=$0; else {n++; if (j==$0) a++; if ($1!="verdict=0") nz++}} END{printf "%d %d %d", n, a, nz}')
set -- $_s1
if [ "$1" -eq 47 ] && [ "$2" -eq 47 ]; then echo "  ok    site1RoadsT 47 of 47 jitted/interpreted pairs agree on every field"; green=$((green+1))
else echo "  FAIL  site1RoadsT pairs=$1 agreeing=$2 (want 47/47)"; fail=1; fi
#  ⚠ RE-PINNED 2026-09-27 (SEQ 206, ruling A), WITH ITS SENTENCE: `search Utilities list;` (sr69-sr72) is a VALID
#  statement -- Search is `search- followedBy GrouP+ SemI-` -- and now reads verdict 1 consumed 22 on both engines.
#  The old all-zero pin held only because DatA's bare GrouP was generated before Search's GrouP+, so GrouP got the
#  non-loop method and matched one name. F-114's list (fixIts.md:478) was 29 CRASH sites, never 29 wrong inputs.
#  So the rows are split BY FIXTURE NAME (drive order pasted against the fixture's probeDrive order -- SEQ 151
#  mis-named this pair by reading neighbouring lines): sr69-sr72 read 1/22, every other drive reads verdict 0.
grep '^probeDrive(' "$(ip site1RoadsT)" | sed 's/^probeDrive(\(.*\));.*/\1/' > "$T/s1rNames"
grep '^PROBEDRIVE root=' "$T/s1r.e" > "$T/s1rDrives"
_s1map=$(paste -d' ' "$T/s1rNames" "$T/s1rDrives")
_s1n=$(printf '%s\n' "$_s1map" | grep -c 'PROBEDRIVE')
_s1ok=$(printf '%s\n' "$_s1map" | grep -E '^sr(69J|70I|71J|72I) ' | grep -c ' verdict=1 consumed=22 length=22 ')
_s1nz=$(printf '%s\n' "$_s1map" | grep -vE '^sr(69J|70I|71J|72I) ' | grep -vc ' verdict=0 ')
#  RULING A REVERTED 2026-09-27 (SEQ 211): under it a second parser() after BlocK is installed leaves a definer with no method (SEQ 202's compile refusal is the root) -- so sr69-sr72 are back to verdict 0, PINNED AS THE DIVERGENCE: the ruled value
#  is verdict 1 consumed 22, and the 0 is the generation-order bug (DatA's bare GrouP generated before Search's GrouP+).
#  BRANCH seq212-drive-compile (SEQ 214): ruling A reapplied on top of the driveStep compile and the owner channel -- the ruled value 1/22, cashed again.
if [ "$_s1n" -eq 94 ] && [ "$_s1ok" -eq 4 ]; then echo "  ok    site1RoadsT sr69-sr72 \`search Utilities list;\` (valid) reads verdict 1 consumed 22 on both engines -- PINNED BY VALUE"; green=$((green+1))
else echo "  FAIL  site1RoadsT sr69-sr72 read verdict 1 consumed 22 on $_s1ok of 4 drives (mapped $_s1n of 94)"; fail=1; fi
if [ "$_s1n" -eq 94 ] && [ "$_s1nz" -eq 0 ]; then echo "  ok    site1RoadsT every other drive (90) reads verdict 0 on both engines"; green=$((green+1))
else echo "  FAIL  site1RoadsT $_s1nz of the other drives read a non-zero verdict (mapped $_s1n of 94)"; fail=1; fi
_s1d=$(grep -c '=== jitDegrade count = 0 ===' "$T/s1r.o"); _s1c=$(grep -c 'jitDegrade count' "$T/s1r.o")
if [ "$_s1c" -gt 0 ] && [ "$_s1d" -eq "$_s1c" ]; then echo "  ok    site1RoadsT $_s1c compiles, every one degrade 0"; green=$((green+1))
else echo "  FAIL  site1RoadsT degrade: $_s1d of $_s1c compiles at 0"; fail=1; fi

#  ---- F-122: a control statement whose body is a BARE ASSIGNMENT (Tony's ruling, 2026-09-24) ----
#  Xpress is `defer`; a bound Xpress returns its value; DO/WhilE/FOR/IF return their own label when FIRED DIRECTLY
#  (a yield) and the value when RUN BY AN OWNER (the label carries `deferred`). f122T (old road) and f122NatT (new
#  road) run the eight cases in ONE process, in sequence. yieldT is the discriminator pair. H7, measured at landing:
#  forced to always return the value, yieldT's DIRECT reads the tag s2Y; forced to always the label, OWNER reads gDO.
for _fx in f122T f122NatT; do
    run2 $_fx "$T/$_fx.o" "$T/$_fx.e"; check "$_fx runs" 0 $?
    if grep -qE '^F122(OLD|NEW) SENTINEL ?$' "$T/$_fx.e"; then echo "  ok    $_fx sentinel"; green=$((green+1)); else echo "  FAIL  $_fx sentinel missing"; fail=1; fi
    for _cv in "fDo 3" "fIfElse 7" "fFor 3" "fIfNo 0" "fIfYes 9" "fBraced 3" "fPrint 0" "fTop 4"; do
        set -- $_cv
        if grep -qE "^F122 $1 s2Y= ?$2 ?$" "$T/$_fx.e"; then echo "  ok    $_fx $1 s2Y = $2"; green=$((green+1))
        else echo "  FAIL  $_fx $1 -- want s2Y = $2: $(grep "^F122 $1 " "$T/$_fx.e")"; fail=1; fi
    done
    if grep -qxE '1 ?' "$T/$_fx.o"; then echo "  ok    $_fx fPrint control printed 1"; green=$((green+1)); else echo "  FAIL  $_fx fPrint control did not print 1"; fail=1; fi
done
run2 yieldT "$T/yt.o" "$T/yt.e"; check "yieldT runs" 0 $?
sentinel "yieldT sentinel" "$T/yt.e" "YIELD SENTINEL"
if grep -qE '^YT DIRECT s2Y= ?3 ?$' "$T/yt.e"; then echo "  ok    yieldT DIRECT: a directly fired loop yields its label -- s2Y reads 3"; green=$((green+1))
else echo "  FAIL  yieldT DIRECT: $(grep '^YT DIRECT' "$T/yt.e")"; fail=1; fi
#  REWRITTEN 2026-11-19 (Tony, action-truth): dxOwn hands its value back with return dxN, on purpose, not through a
#  fall-off; the deferred loop's own value-or-label is no longer what this row discriminates (named in the fixture)
if grep -qE '^YT OWNER value= ?3 ?$' "$T/yt.e"; then echo "  ok    yieldT OWNER: an action running a loop returns its value -- 3"; green=$((green+1))
else echo "  FAIL  yieldT OWNER: $(grep '^YT OWNER' "$T/yt.e")"; fail=1; fi

#  ---- adoptT: F-122's (b) census as a standing TRACE row (Tony, 2026-09-24) -- visibility, NOT refusal ----
#  measureAdoption prints one ADOPTION line per non-label return adopted at fireLabelMethod (the yield channel), by
#  kind. The (b) guard stays unarmed; the ruling on what that channel may receive is owed at a pause (fixIts F-122
#  entry 7). FIELD pinned at today's value, 1 (Iterate hands back its cursor s2C); PROPERTY is the non-zero sibling
#  (pROPERTIEs StatemenT/true from PrinT and the fixture's own cerr lines under traceParse). A moved FIELD count means
#  something now adopts more or fewer live fields -- re-pin with a sentence, never silently.
run2 adoptT "$T/ad.o" "$T/ad.e"; check "adoptT runs" 0 $?
sentinel "adoptT sentinel" "$T/ad.e" "ADOPT SENTINEL"
_adf=$(grep -c 'ADOPTION kind=FIELD ' "$T/ad.e"); _adp=$(grep -c 'ADOPTION kind=PROPERTY ' "$T/ad.e")
echo "  info  adoptT live-field adoptions = $_adf, property adoptions = $_adp"
if [ "$_adf" -eq 1 ] && grep -q 'ADOPTION kind=FIELD rule=Iterate returned=s2C ' "$T/ad.e"; then echo "  ok    adoptT FIELD adoptions = 1 (Iterate -> s2C), pinned 2026-09-24"; green=$((green+1))
else echo "  FAIL  adoptT FIELD adoptions MOVED: $_adf, want 1 -- $(grep 'kind=FIELD' "$T/ad.e" | tr '\n' ';')"; fail=1; fi
if [ "$_adp" -gt 0 ]; then echo "  ok    adoptT PROPERTY adoptions = $_adp (non-zero sibling: the witness is live)"; green=$((green+1))
else echo "  FAIL  adoptT PROPERTY adoptions = 0 -- the witness saw nothing, so FIELD proves nothing"; fail=1; fi

#  ---- tokJitT: F-123 -- JITTED Token on an input it cannot start (2026-09-24) ----
#  Operators (a bin: isRule 0, hasNewParse 1) was parsed at EMIT time by runOP's isMethod arm; the OR degraded and read
#  TRUE at consumed 0, and Token+ ran to 100 fires. runOP's jitting term call-through now covers hasNewParse.
#  H7, measured at landing: with the arm back at isRule alone, % reads JITTED consumed 0 fires 100 and : bb cc JITTED
#  verdict 1. Controls (abc, 42 rest, the iterate line) first; subjects jitted twice.
run2 tokJitT "$T/tj.o" "$T/tj.e"; check "tokJitT runs" 0 $?
sentinel "tokJitT sentinel" "$T/tj.e" "TOKJIT SENTINEL"
_tjl() { grep "^PROBEDRIVE root=ExpressioN armed=Token $1 " "$T/tj.e" | sed -n "${2}p" | sed 's/.* ret=[0-9]* //'; }
for _tp in "1 1 abc" "2 2 42rest" "3 3 iterate" "4 4 %-fire1" "5 4 %-fire2" "6 5 colon-fire1" "7 5 colon-fire2"; do
    set -- $_tp
    _j=$(_tjl JITTED $1); _i=$(_tjl INTERP $2)
    if [ -n "$_j" ] && [ "$_j" = "$_i" ]; then echo "  ok    tokJitT $3 jitted = interpreted: $_j"; green=$((green+1))
    else echo "  FAIL  tokJitT $3 jitted [$_j] vs interpreted [$_i]"; fail=1; fi
done
#  RE-PINNED terms 6 -> 5 (SEQ 288 R1, 2026-10-03): guardOK as an argument cannot outlive its call; the stored bit
#  survived getStuff's in-process copy and gave later parses of the rule an unearned guard pass, one extra term
#  attempted per drive.
#  RE-PINNED switch on (SEQ 331, 2026-10-10): a lone % is not an ExpressioN (SEQ 327 R1) -- the candidate refuses it by
#  name and the drive reads verdict 0 at consumed 0. The old road's "accepts 1 of 1" stays the switch-off pin.
#  RE-PINNED refusals 1 -> 3, switch on (SEQ 336 R1, 2026-10-12): a lone operator's by-name refusal count is 3 -- SEQ 327 R1
#  holding on all three drives: the jitted drives now reach the operator and refuse it by name, as the interpreted drive does.
#  The old road's "accepts 1 of 1" was the switch-off pin: the old road retired, 2026-10-13 (SEQ 353).
#  RE-PINNED 2026-10-15 (SEQ 362 R0): % (L) and : bb cc terms 5 -> 6 -- Token gained an alternative in S4b's respell; verdicts
#  and refusals unchanged.
if [ "$(_tjl INTERP 4)" = "verdict=0 consumed=0 length=1 terms=6 fires=1 true=1" ] && [ "$(grep -c '^REFUSED % -- a prefix operator with no operand' "$T/tj.e")" = 3 ]; then echo "  ok    tokJitT % (L) a lone operator is refused by name"; green=$((green+1)); else echo "  FAIL  tokJitT % (L) reads $(_tjl INTERP 4), refusals $(grep -c '^REFUSED % -- a prefix operator with no operand' "$T/tj.e")"; fail=1; fi
if [ "$(_tjl INTERP 5)" = "verdict=0 consumed=0 length=7 terms=6 fires=1 true=0" ]; then echo "  ok    tokJitT : bb cc rejects in one fire"; green=$((green+1)); else echo "  FAIL  tokJitT : bb cc reads $(_tjl INTERP 5)"; fail=1; fi
_tjd=$(grep -c '=== jitDegrade count = 0 ===' "$T/tj.o"); _tjc=$(grep -c 'jitDegrade count' "$T/tj.o")
if [ "$_tjc" -gt 0 ] && [ "$_tjd" -eq "$_tjc" ]; then echo "  ok    tokJitT $_tjc compile(s), degrade 0"; green=$((green+1))
else echo "  FAIL  tokJitT degrade: $_tjd of $_tjc compiles at 0"; fail=1; fi

#  ---- driveLeakT: F-125 -- a drive restores the caller's lastIndent and defining (2026-09-24) ----
#  H7, measured at landing: with neither restore, DL RETURNED and the sentinel are both missing (ABANDONED at exit 0).
run2 driveLeakT "$T/dl.o" "$T/dl.e"; check "driveLeakT runs" 0 $?
if grep -qxE 'DL RETURNED ?' "$T/dl.e" && grep -qxE 'DRIVELEAK SENTINEL ?' "$T/dl.e"; then echo "  ok    driveLeakT the caller continues after an indented drive and an unterminated define (exact lines)"; green=$((green+1))
else echo "  FAIL  driveLeakT the caller was abandoned after the drives (F-125)"; fail=1; fi

#  ---- sweepT: JITTER STATION 2, THE ONE-PROCESS SWEEP (Tony, 2026-09-24) ----
#  Every carrier reachable from DO but the stuff faces, calibrated interpreted over pairs.sweep, picked, and certified
#  JITTED against INTERPRETED, two fires each, one compile. Coverage 45 of 61 (16 carriers pick nothing; named in
#  fixIts F-114). Sentinel FIRST and exact: before F-125 the certificate printed and the file was then abandoned.
#  ⚠ RE-PINNED 2026-09-27 (SEQ 209) 45 -> 47, nopick 16 -> 14: new road now agrees with the old road; the old pin held a zero-width leaf failure (nameSet*/Modifier*). The
#  sweep re-picks from each carrier's accepts, and `define aa isRule; ;` (pairs, root StatemenT) now reads 1/19 on the
#  new road as on the old (was 1/17) -- which gives Attributes and endDef their first accept, so both leave nopick and
#  certify. The other flips under it (old road = new road after, all six): `aa isRule tt=[a-z]+;` 1/17, `e+3` 1/3,
#  `#5.2d` 1/5, `#-5s` 1/4, `=[a-z]` 1/5. Engines agree throughout (diff=0).
run2 sweepT "$T/sw.o" "$T/sw.e"; check "sweepT runs" 0 $?
if grep -qxE 'SWEEP SENTINEL ?' "$T/sw.e"; then echo "  ok    sweepT sentinel (exact line)"; green=$((green+1)); else echo "  FAIL  sweepT sentinel missing -- the file was abandoned or truncated"; fail=1; fi
#  RE-PINNED 2026-09-29 (0f24004, Tony's QuotE respell): 47 -> 49 carriers certified -- QuotE1 and QuotE2 are two new
#  rules the sweep reaches, and both AGREE at degrade 0; diff stays 0.
#  RE-PINNED 2026-10-15 (SEQ 362 R0): 49 -> 47 certified, carriers 66 -> 64 -- TokenXP and UnaryXP left the grammar (S4b);
#  exactly those two results left the set, and every remaining one still AGREEs, diff 0.
if grep -q '^SWEEP END .* certified=48 agree=48 diff=0$' "$T/sw.e"; then echo "  ok    sweepT certified=48 agree=48 diff=0"; green=$((green+1))
else echo "  FAIL  sweepT MOVED: $(grep '^SWEEP END' "$T/sw.e")"; fail=1; fi
_swr=$(grep -c '^SWEEP RESULT .* AGREE degrade=0$' "$T/sw.e"); _swa=$(grep -c '^SWEEP RESULT ' "$T/sw.e")
if [ "$_swa" -eq 48 ] && [ "$_swr" -eq 48 ]; then echo "  ok    sweepT 48 carrier results, every one AGREE at degrade 0"; green=$((green+1))
else echo "  FAIL  sweepT $_swr of $_swa carrier results AGREE at degrade 0 (want 48 of 48)"; fail=1; fi
if [ "$(grep -c 'JIT DEGRADE' "$T/sw.e" "$T/sw.o" | awk -F: '{n+=$2} END{print n}')" -eq 0 ] && grep -q '^SWEEP ROW .* J fire2 ' "$T/sw.e"; then echo "  ok    sweepT no degrade line anywhere (and jitted rows ran)"; green=$((green+1))
else echo "  FAIL  sweepT a degrade line appeared, or no jitted row ran"; fail=1; fi

#  ---- sweepT's OLD-ROAD COLUMN (SEQ 211, 2026-09-27) ----
#  sweepT certifies JITTED against INTERPRETED; both are the NEW road, so an input both engines read wrong reads
#  green. This column asks the old road. genLadder/oldRoadOracle.py drives every unique input of pairs.sweep through
#  tell, one process per column: OLD (no parser), DO (parser(DO), sweepT's order) and SE (parser(StatemenT);
#  parser(ExpressioN), the second order -- ruling A's revert was about exactly that order). A refusing drive prints
#  no line and reads REFUSED. Rows: every column complete and at its foot; the new road equals the old on every
#  input in BOTH orders but the pinned ones; any other disagreement FAILS and prints the input and both readings.
#  PINNED BY NAME: 'q' (ExpressioN) -- old 1/3, new 0/0 in both orders, pre-existing at 09-26 (SEQ 210).
#  H7, measured on a clone of 4656409 (09-26, before the leaf-only fix): both new-road columns disagree with the old
#  road on SIX more inputs -- define aa isRule; ;  aa isRule tt=[a-z]+;  e+3  #5.2d  #-5s  =[a-z] -- so the rows go RED
#  and name each one. That is SEQ 209's table, found again by the column rather than by hand.
_orcN=$(sort -u jitLadder/station2/pairs.sweep | grep -c .)
if grep -q '#)' jitLadder/station2/pairs.sweep; then echo "  FAIL  oldRoad column: pairs.sweep carries #) -- a (...#) literal cannot hold it"; fail=1; fi
for _om in old do se; do
    python3 genLadder/oldRoadOracle.py jitLadder/station2/pairs.sweep $_om "$T/orc_$_om.twk" "$T/orcKeys"
    $B "$T/orc_$_om.twk" > "$T/orc_$_om.o" 2> "$T/orc_$_om.e" & _cap "oldRoad $_om"; check "oldRoad column $_om runs" 0 $?
    sentinel "oldRoad column $_om sentinel" "$T/orc_$_om.e" "ORACLE SENTINEL"
    awk '/^KEY /{if(k!="" && k!="warm") print k" REFUSED"; k=$2; next} /^ORC /{if(k!="warm") print k" "$3"/"$5; k=""} /^ORACLE SENTINEL/{if(k!="" && k!="warm") print k" REFUSED"; k=""}' "$T/orc_$_om.e" > "$T/orc_$_om.v"
    _on=$(grep -c . "$T/orc_$_om.v")
    if [ "$_on" -eq "$_orcN" ]; then echo "  ok    oldRoad column $_om complete: $_on of $_orcN inputs read"; green=$((green+1))
    else echo "  FAIL  oldRoad column $_om read $_on of $_orcN inputs"; fail=1; fi
done
_orcReal=$(grep -vc ' REFUSED$' "$T/orc_old.v")
if [ "$_orcReal" -gt 150 ]; then echo "  ok    oldRoad column anti-vacuity: the old road reads a verdict on $_orcReal inputs"; green=$((green+1))
else echo "  FAIL  oldRoad column anti-vacuity: the old road read only $_orcReal verdicts"; fail=1; fi
for _om in do se; do
    _obad=""; _oagree=0; _opin=""
    while read _ok _ov; do
        _nv=$(grep "^$_ok " "$T/orc_$_om.v" | cut -d' ' -f2); _oin=$(grep "^$_ok|" "$T/orcKeys" | cut -d'|' -f2-)
        if [ "$_ov" = "$_nv" ]; then _oagree=$((_oagree+1))
        elif [ "$_oin" = "ExpressioN|'q'" ]; then _opin="old=$_ov new=$_nv"
        else _obad="$_obad [$_oin old=$_ov new=$_nv]"; fi
    done < "$T/orc_old.v"
    if [ -z "$_obad" ]; then echo "  ok    oldRoad column $_om: the new road equals the old road on $_oagree of $_orcN inputs, all but the pinned"; green=$((green+1))
    else echo "  FAIL  oldRoad column $_om: new road != old road on:$_obad"; fail=1; fi
    #  RE-PINNED 2026-09-29 (H6): 'q' was F-O25 -- a single-quoted literal read 0/0 on the new road. Tony's QuotE
    #  respell (0f24004) fixed it: the new road now reads 1/3 like the old, so the column agrees on every input and
    #  the pin becomes a value row on the case that used to diverge.
    _oqk=$(grep "|ExpressioN|'q'$" "$T/orcKeys" | cut -d'|' -f1); _oqn=$(grep "^$_oqk " "$T/orc_$_om.v" | cut -d' ' -f2)
    if [ -z "$_opin" ] && [ "$_oqn" = "1/3" ]; then echo "  ok    oldRoad column $_om: 'q' (F-O25) new road reads 1/3, equal to the old"; green=$((green+1))
    else echo "  FAIL  oldRoad column $_om: 'q' MOVED -- ${_opin:-new=$_oqn} (pinned: equal to the old road, 1/3)"; fail=1; fi
done

#  ---- opLenT: F-124 -- a two-character operator consumes exactly its own length (2026-09-24) ----
#  parseContainer's lookup loops kept matching after a hit (== then =), overran the message and relabelled the match;
#  on the new road `==` assigned and `+=` did nothing. H7, measured at landing: without the break, consumed reads -1,
#  oEqNo reads s2Y 5 s2N 3 and oPe reads 1.
run2 opLenT "$T/ol.o" "$T/ol.e"; check "opLenT runs" 0 $?
sentinel "opLenT sentinel" "$T/ol.e" "OPLEN SENTINEL"
_oll() { grep "^PROBEDRIVE root=ExpressioN armed=Token" "$T/ol.e" | sed -n "${1}p" | sed 's/.* ret=[0-9]* //'; }
#  RE-PINNED terms 6 -> 5 (SEQ 288 R1, 2026-10-03): guardOK as an argument cannot outlive its call; the stored bit
#  survived getStuff's in-process copy and gave later parses of the rule an unearned guard pass, one extra term
#  attempted per drive. Per operator: '+=' was not moved (no leaked pass on its drives) and stays 6.
#  RE-PINNED 2026-10-15 (SEQ 362 R0): '==' '<=' '=' terms 5 -> 6 -- Token gained an alternative in S4b's respell; verdicts and
#  refusals unchanged. '+=' did not move (measured) and stays 6.
for _op in "1 2 3 == 2 6" "4 5 6 <= 2 6" "7 8 9 += 2 6" "10 11 12 = 1 6"; do
    set -- $_op
    _a=$(_oll $1); _b=$(_oll $2); _c=$(_oll $3)
    #  RE-PINNED switch on (SEQ 331, 2026-10-10): each message is a LONE operator, and a lone operator is not an
    #  ExpressioN (SEQ 327 R1) -- the candidate refuses it by name and the drive reads verdict 0 at consumed 0.
    #  The jitted halves are (b) (SEQ 311 R4), their own row.
    #  RETIRED BY MAPPING, the old road retired, 2026-10-13 (SEQ 353): the switch-off row "opLenT '<op>' consumes N of N,
    #  jitted twice and interpreted" asserted the old road's verdict=1 on all three drives. Its interpreted drive now
    #  lives in (L) (verdict 0, consumed 0, length N, refused by name), its two jitted drives in (b) (equal to the
    #  interpreted). Its no-overrun half stays below ("no drive's mark passes the end", 12 drives).
    _w="verdict=0 consumed=0 length=$5 terms=$6 fires=1 true=1"
    #  RE-PINNED refusals 1 -> 3, switch on (SEQ 336 R1, 2026-10-12): a lone operator's by-name refusal count is 3 --
    #  SEQ 327 R1 holding on all three drives: the jitted drives now reach the operator and refuse it by name, as the
    #  interpreted drive does.
    _r=$(grep -c "^REFUSED $4 -- a prefix operator with no operand" "$T/ol.e")
    if [ "$_c" = "$_w" ] && [ "$_r" = 3 ]; then echo "  ok    opLenT '$4' (L) a lone operator is refused by name: I [$_c]"; green=$((green+1))
    else echo "  FAIL  opLenT '$4' (L) want I [$_w] and 3 refusals by name: I [$_c], refusals $_r"; fail=1; fi
    if [ "$_a" = "$_c" ] && [ "$_b" = "$_c" ]; then echo "  ok    opLenT '$4' (b) jitted twice = interpreted"; green=$((green+1))
    else echo "  FAIL  opLenT '$4' (b) jitted twice = interpreted -- the jit refusal (SEQ 311 R4): J1 [$_a] J2 [$_b] I [$_c]"; fail=1; fi
done
if [ "$(grep -c '^PROBEDRIVE .* consumed=-1 ' "$T/ol.e")" -eq 0 ] && [ "$(grep -c '^PROBEDRIVE ' "$T/ol.e")" -eq 12 ]; then echo "  ok    opLenT no drive's mark passes the end of its message (12 drives)"; green=$((green+1))
else echo "  FAIL  opLenT a mark passed the end, or drives went missing: $(grep -c '^PROBEDRIVE ' "$T/ol.e") drives"; fail=1; fi
for _ov in "oEq s2Y= ?5 s2N= ?2" "oEqNo s2Y= ?0 s2N= ?2" "oLe s2Y= ?0 s2N= ?2" "oPe s2Y= ?5" "oAs s2Y= ?6"; do
    if grep -qE "^OV $_ov ?$" "$T/ol.e"; then echo "  ok    opLenT new road $(echo $_ov | tr -d '?')"; green=$((green+1))
    else echo "  FAIL  opLenT want $(echo $_ov | tr -d '?'): $(grep "^OV ${_ov%% *} " "$T/ol.e")"; fail=1; fi
done

#  ---- stmtRejT: F-121 -- a REJECTED new-road StatemenT drive no longer abandons its caller ----
#  One process per input. EXACT-LINE ran-marker and sentinel (the ABANDONED message quotes the rest of the file,
#  and a substring check once matched it). The caller's old-road Xpress flag after the drive must read 1.
#  H7, measured at landing: sukcess taken out of parseRule's bracket -> every rejecting copy loses its ran-marker
#  and sentinel, and the Xpress flag reads 0.
for _sr in srElse srIf srPrint srDo srSub srDot srOk; do
    sed "s/SRDRIVE/$_sr/" incant/pop/stmtRejT > "$T/$_sr.twk"
    $B "$T/$_sr.twk" > "$T/$_sr.o" 2> "$T/$_sr.e" & _cap "stmtRejT $_sr"; check "stmtRejT $_sr runs" 0 $?
    if grep -qxE 'SR RETURNED ?' "$T/$_sr.e" && grep -qxE 'STMTREJ SENTINEL ?' "$T/$_sr.e"; then
         echo "  ok    stmtRejT $_sr -- the drive returned and the file reached its sentinel (exact lines)"; green=$((green+1))
    else echo "  FAIL  stmtRejT $_sr -- the file did not continue past the drive (F-121)"; fail=1; fi
    if awk '/^SR BEGIN/{f=1} f' "$T/$_sr.e" | grep -q "OLDFIREFLAG rule=Xpress sukcess=1"; then
         echo "  ok    stmtRejT $_sr -- the caller's Xpress flag reads 1 after the drive"; green=$((green+1))
    else echo "  FAIL  stmtRejT $_sr -- the caller's Xpress flag was overwritten: $(awk '/^SR BEGIN/{f=1} f' "$T/$_sr.e" | grep 'OLDFIREFLAG rule=Xpress' | head -1)"; fail=1; fi
done

#  srDot -- A BARE `.5` DRIVE, AND WHAT A REJECTED PARSE REPORTS. The drive has no `;`, so
#  it is REJECTED on both engines. RULED 2026-09-25 (Tony, ipc SEQ 122 (ii)): A REJECTED
#  PARSE FIRES NOTHING -- actions fire from a tree, a failed parse builds none. So:
#    a parse that FIRES AS IT GOES (trunk, or the branch at PTF=0): TokenXP's action runs
#      before the parse fails, and the refusal prints.
#    parse-then-fire (the branch at PTF=1): the refusal is a record of a failed parse; the
#      recording scope DISCARDS it, counted, and the drive's verdict (0) is the whole report.
#  The engine is read off the binary (ptfScopeOpen), never assumed. The branch row asserts
#  the discard BY VALUE beside the refusal's absence, so the absence never stands alone (H4).
#  RE-PINNED 2026-10-15 (SEQ 362 R0): the refusal now names Token; .5 still refused (S4b moved it to pass 2, where its subject
#  is the literal -- there is no ANYorNum label any more).
_srRef='REFUSED Token -- `.5` is not a number -- a number needs a leading digit; write 0.5'
if nm -gU "$(readlink "$B" || echo "$B")" 2>/dev/null | grep -q '_ptfScopeOpen$' && [ "${PTF:-1}" != 0 ]; then
    PTF_TRACE=1 $B "$T/srDot.twk" > "$T/srDotT.e" 2>&1
    if grep -qF 'PTF DISCARD rejected parse rule=StatemenT records=3' "$T/srDotT.e" && ! grep -qF "$_srRef" "$T/srDotT.e"; then
         echo "  ok    stmtRejT srDot -- rejected drive DISCARDED its 3 records and refused nothing (parse-then-fire)"; green=$((green+1))
    else echo "  FAIL  stmtRejT srDot -- want the 3-record discard and no refusal: $(grep -F 'PTF DISCARD' "$T/srDotT.e" | head -1)"; fail=1; fi
elif grep -qF "$_srRef" "$T/srDot.e"; then
     echo "  ok    stmtRejT srDot -- the bare .5 statement REFUSED BY NAME (the parse fires as it goes)"; green=$((green+1))
else echo "  FAIL  stmtRejT srDot -- the bare .5 statement was NOT refused"; fail=1; fi

#  A TOP-LEVEL STATEMENT WHOSE PARSE FAILS STILL SAYS SO, LOUDLY (Tony, 2026-09-25, with the
#  rejected-parse ruling): the rejection IS the report, so it must never go quiet. `.5` with
#  no `;` at the top of a file: the ABANDONED report names the file and the text left over.
printf 'Start();\ninclude(utilities);\nsearch reset stack Grokking;\ncerr "TL BEFORE":;\n.5\ncerr "TL AFTER":;\ncerr "TL SENTINEL":;\nstop();\n' > "$T/tlFail.twk"
$B "$T/tlFail.twk" > "$T/tlFail.e" 2>&1; check "top-level failed statement runs (exit 0)" 0 $?
if grep -q '^TL BEFORE' "$T/tlFail.e" && grep -q 'ABANDONED .*tlFail.twk -- the parse STOPPED' "$T/tlFail.e" && grep -q '^    \.5#' "$T/tlFail.e"; then
     echo "  ok    a top-level statement whose parse fails reports ABANDONED, naming what was left (.5)"; green=$((green+1))
else echo "  FAIL  a top-level parse failure went QUIET -- no ABANDONED report naming .5"; fail=1; fi

#  ---- doWhileNameT: the new parse road dies on a non-literal while expression ----
#  BORN RED ON PURPOSE, 2026-09-20, Clay's SEQ 171 step 1; oracle twin added under SEQ 172.
#  Two of these four rows are the pin and they are RED until the label channel lands; the
#  other two are their controls.
#  THE CRASH, with frames: EXC_BAD_ACCESS at GroupRules.mm:1265 in aCTionTokenXP. Per
#  bear-trap 36 the dying line is not the reading line -- the PRODUCER is :1249,
#  ruleActions.rtn:987, `GroupItem ANYtoken = xpress["ANYorNum"]`. xpress carries a real
#  address; what is null is its ANYorNum member, i.e. the sub-term label never attached.
#  ⚠⚠ `result` WAS NEVER THE VARIABLE, AND DW-4 IS THE ROW THAT SAYS SO. It drives a
#  counter DECLARED IN THE FIXTURE and dies exactly as DW-5's unassigned name does. DW-5
#  stays pinned anyway: it is the string the ladder and the report were measured on, and a
#  pin that quietly changes its subject is not the same pin.
#  ⚠ THE ORACLE ROW IS PRESENCE-WITH-VALUE AND IT IS READ OFF STDERR. A crash discards
#  block-buffered stdout, so the oracle's printed line is gone from the capture even though
#  it was really produced; the counter is echoed to stderr instead, which survives. dwN
#  reads 0 before the drive and 1 after -- a NON-ZERO sibling, so the row cannot be
#  satisfied by a slot that merely defaults.
#  ⚠ WHAT THE ORACLE SHOWS IS ONE PASS, NOT A LOOP: the old-road body runs exactly once
#  for every condition tried, including a constant true. Whether that is do-while not
#  iterating or a rule-drive not executing a loop is NOT MEASURED and nothing claims either.
#  ⚠ THE CONTROL ROW IS THE ANTI-VACUITY SIBLING AND IT IS NOT OPTIONAL. Every drive after
#  DW-2 runs under ONE generated parse, so the control returning proves generation is not
#  the variable and proves the file got past its own preamble. A pin whose file never
#  started would otherwise be indistinguishable from a pin that ran and failed.
run2 doWhileNameT "$T/dwn.o" "$T/dwn.e"; check "doWhileNameT runs" 0 $?
sentinel "doWhileNameT sentinel" "$T/dwn.e" "DOWHILENAME SENTINEL"
#  ⚠ RE-PINNED 1 -> 2, 2026-09-23 (Clay, Tony's merge ruling): A DIRECT DO NOW LOOPS; ONE PASS WAS
#  THE OLD ROAD'S DEFECT. try-fire-root moved statement execution into fireLabelMethod (gated by
#  deferredAbove), so a do-while driven directly runs 0 -> 1 -> 2 and stops. The fixture now
#  resets dwN = 0 before DW-1 and before DW-4, so no row reads another row's leftover. The
#  "ONE PASS, NOT A LOOP" paragraph above is the pre-merge reading and stands as history.
if grep -qF "DW-1 ORACLE RETURNED dwN= 2" "$T/dwn.e"; then
    echo "  ok    doWhileNameT oracle = 2 -- old-road twin LOOPED and shares the counter"; green=$((green+1))
else
    echo "  FAIL  doWhileNameT oracle did NOT read 2 -- the OLD road moved, so the two red"
    echo "        rows below are no longer measured against what they were pinned against."
    grep -E "^DW-" "$T/dwn.e" | sed 's/^/          /'; fail=1
fi
if grep -qF "DW-3 CONTROL RETURNED" "$T/dwn.e"; then
    echo "  ok    doWhileNameT control returned -- a literal while expression completes"; green=$((green+1))
else
    echo "  FAIL  doWhileNameT control did NOT return -- the literal while expression now"
    echo "        dies too, so the red rows are no longer about the while EXPRESSION."
    grep -E "^DW-" "$T/dwn.e" | sed 's/^/          /'; fail=1
fi
#  ---- DW-6/7/8: the THREE VALUE ROWS. Minted 2026-09-21, SEQ 176 step A, BORN RED.
#  WHY THEY EXIST: the four rows above went GREEN on 2026-09-21 and the green was HOLLOW.
#  They assert that each drive RETURNED, and a drive that parses nothing returns fastest of
#  all. Measured under SEQ 175: dwN is 1 before DW-4 and 1 after, so the twin never bumps it;
#  a traceParse window across DW-4 dispatches 20 rules and TokenXP is not one of them; and
#  PARSERESULT reads `rule=DO ... truthOf=0`, i.e. the drive FAILED and said RETURNED.
#  ⚠ THE CONTROL WAS HOLLOW TOO, which is why DW-3 gets a row of its own: the literal-while
#  control carries the same `REFUSED parseRule: stuff` line as both targets. A control that
#  is broken in the same way as its targets discriminates nothing.
#  DW-6 IS PRESENCE-WITH-VALUE WITH A NON-ZERO SIBLING BUILT IN (rule H4): the pre-drive
#  value is 1, so 2 is the only reading a drive that did nothing cannot produce. A row
#  pinned at 1 would be satisfied by the oracle's bump alone.
#  ⚠ AMENDED 2026-09-23: the pre-drive value is now 0 (dwN is reset before DW-4), so 2 is
#  the only reading that neither a drive that did nothing (0) nor a one-pass drive (1) can
#  produce -- the row now discriminates LOOPING, which it could not before.
#  DW-7/DW-8 COUNT AND COMPARE, they do not grep for an absence (rule H4): the count is
#  echoed on every run, so deleting the code that emits the refusal breaks the row instead
#  of satisfying it.
#  These three go GREEN when the generated road actually parses. They are NOT to be re-pinned
#  to the values they read today; that is precisely the hollow green they were minted against.
#  DW-9, THE ROAD CHECK (2026-09-23): the DW-4 drive must reach parseRule. A fall back to the
#  old road reads dwN 2 all the same, so DW-6 alone cannot tell. BORN RED: parser(DO) is
#  refused through define since 3f872c4. parseTrace is on from just before DW-4.
_dw4r=$(awk '/^DW-4 target/{f=1} /^DW-4 TWIN RETURNED/{f=0} f' "$T/dwn.e" | grep -c "PARSERESULT")
echo "  ..    doWhileNameT DW-9 parseRule arrivals in the DW-4 window = $_dw4r (want > 0)"
#  exposedA SEQ 329 R0 (Tony), bucket (a), switch on: green on trunk by luck -- bodies built from bare reads of 1; with D1 the real body is generated and the candidate refuses it at compile.
if [ "$_dw4r" -gt 0 ]; then echo "  ok    doWhileNameT DW-9 road check -- the DW-4 drive ran the NEW road"; green=$((green+1))
else echo "  FAIL  doWhileNameT DW-9 road check -- 0 arrivals: DW-4 ran the OLD road. BORN RED 2026-09-23"
     echo "        (parser(DO) refused through define); green when define is labelled."; fail=1; fi
_dw4=$(grep -F "DW-4 dwN AFTER =" "$T/dwn.e" | sed 's/.*= *//' | tr -d ' ')
echo "  ..    doWhileNameT DW-6 reads dwN after the DW-4 drive = ${_dw4:-<absent>} (want 2)"
if [ "$_dw4" = 2 ]; then
    echo "  ok    doWhileNameT DW-6 dwN == 2 -- the twin bumped the shared counter"; green=$((green+1))
else
    echo "  FAIL  doWhileNameT DW-6 dwN == ${_dw4:-<absent>}, want 2 -- BORN RED 2026-09-21."
    echo "        The DW-4 drive returns without executing its body. RED BY DESIGN; see the"
    echo "        block header. Do not re-pin to ${_dw4:-<absent>}."; fail=1
fi
_dw3r=$(awk '/DW-3 control/{f=1} /DW-3 CONTROL RETURNED/{f=0} f' "$T/dwn.e" | grep -c "REFUSED parseRule:")
_dw3end=$(grep -c "DW-3 CONTROL RETURNED" "$T/dwn.e")
echo "  ..    doWhileNameT DW-7 reads REFUSED parseRule inside the DW-3 window = $_dw3r, window closed = $_dw3end (want 0 and 1)"
if [ "$_dw3end" != 1 ]; then
    echo "  FAIL  doWhileNameT DW-7 the DW-3 window NEVER CLOSED -- its RETURNED marker is"
    echo "        absent, so the window is EMPTY and a zero count asserts nothing."; fail=1
elif [ "$_dw3r" = 0 ]; then
    echo "  ok    doWhileNameT DW-7 control drive refuses nothing"; green=$((green+1))
else
    echo "  FAIL  doWhileNameT DW-7 control drive carries $_dw3r refusal(s), want 0 -- BORN RED"
    echo "        2026-09-21. The anti-vacuity CONTROL is broken the same way as its targets."
    awk '/DW-3 control/{f=1} /DW-3 CONTROL RETURNED/{f=0} f' "$T/dwn.e" | grep -A1 "REFUSED parseRule:" | sed 's/^/          /'; fail=1
fi
_dw5r=$(awk '/DW-5 target/{f=1} /DW-5 TARGET RETURNED/{f=0} f' "$T/dwn.e" | grep -c "REFUSED parseRule:")
_dw5end=$(grep -c "DW-5 TARGET RETURNED" "$T/dwn.e")
echo "  ..    doWhileNameT DW-8 reads REFUSED parseRule inside the DW-5 window = $_dw5r, window closed = $_dw5end (want 0 and 1)"
if [ "$_dw5end" != 1 ]; then
    echo "  FAIL  doWhileNameT DW-8 the DW-5 window NEVER CLOSED -- its RETURNED marker is"
    echo "        absent, so the window is EMPTY and a zero count asserts nothing."; fail=1
elif [ "$_dw5r" = 0 ]; then
    echo "  ok    doWhileNameT DW-8 target drive refuses nothing"; green=$((green+1))
else
    echo "  FAIL  doWhileNameT DW-8 target drive carries $_dw5r refusal(s), want 0 -- BORN RED"
    echo "        2026-09-21."
    awk '/DW-5 target/{f=1} /DW-5 TARGET RETURNED/{f=0} f' "$T/dwn.e" | grep -A1 "REFUSED parseRule:" | sed 's/^/          /'; fail=1
fi

#  ---- convDriveT: A FIELD PARSES A MESSAGE AGAINST ITS OWN GRAMMAR (conversation step 1) ----
#  Born 2026-09-23, Clay's conversation dispatch, Tony's ruling that it comes ahead of F-110.
#  lamp is a rule whose members are its vocabulary; root and member are marked defer, so a
#  matching member's action PARKS on the returned label. The fixture's dead region carries the
#  measurement. TWO CONTROLS GREEN, TWO PINS RED BY DESIGN:
#    CD-3 goes green with step 2 (the verdict's consumed length) -- GREEN 2026-09-23,
#    CD-4 goes green with step 3 (the default handler's "does not understand" line).
#  CD-1b IS A COUNT, and it is not vacuous: with defer removed from the member the same file
#  fires ask twice (run by hand 2026-09-23, rule H7).
run2 convDriveT "$T/cdt.o" "$T/cdt.e"; check "convDriveT runs" 0 $?
sentinel "convDriveT sentinel" "$T/cdt.e" "CONVDRIVE SENTINEL"
#  _cdv <header> <field> -- a number from the verdict line that follows a CD header.
#  Step 2 (2026-09-23): CD-1/CD-3/CD-5 drive through tell and print the verdict
#  unconditionally; the comparisons are made HERE, on printed numbers, because comparing
#  two captures in kant needs *a == *b and a shell compare cannot mis-spell it.
_cdv () { awk -v h="$1" -v f="$2" 'index($0,h)==1{n=1;next} n&&index($0,"verdict "){
          sub(".*"f"= *","");sub(" .*","");print;exit}' "$T/cdt.e"; }
_c1c=$(_cdv "CD-1 tell" consumed); _c1l=$(_cdv "CD-1 tell" length); _c1m=$(_cdv "CD-1 tell" matched)
_c3c=$(_cdv "CD-3 tell" consumed); _c3l=$(_cdv "CD-3 tell" length); _c3m=$(_cdv "CD-3 tell" matched)
_c5k=$(_cdv "CD-5 tell" known)
_cd2=$(grep -F "CD-2 failure verdict" "$T/cdt.e" | sed 's/.*= *//' | tr -d ' ')
_cdf=$(grep -c "lamp ask FIRED" "$T/cdt.e")
_cd4=$(awk '/CD-1 tell/{f=1} /CD-4 window closed/{f=0} f' "$T/cdt.e" | grep -c "does not understand")
_cd4end=$(grep -c "CD-4 window closed" "$T/cdt.e")
echo "  ..    convDriveT reads CD-1 matched=${_c1m:-?} consumed=${_c1c:-?} length=${_c1l:-?}  CD-3 matched=${_c3m:-?} consumed=${_c3c:-?} length=${_c3l:-?}  CD-5 known=${_c5k:-?}  CD-2=${_cd2:-?} fired=$_cdf CD-4 count=$_cd4"
if [ "$_c1m" = 1 ]; then echo "  ok    convDriveT CD-1 tell(\"lamp value?\") matches (matched 1)"; green=$((green+1))
else echo "  FAIL  convDriveT CD-1 matched ${_c1m:-<absent>}, want 1"; fail=1; fi
if [ -n "$_c1c" ] && [ "$_c1c" = "$_c1l" ] && [ "$_c1c" != 0 ]; then
    echo "  ok    convDriveT CD-1 consumed == length ($_c1c) -- the whole message was understood"; green=$((green+1))
else echo "  FAIL  convDriveT CD-1 consumed ${_c1c:-<absent>}, length ${_c1l:-<absent>}, want equal and non-zero"; fail=1; fi
if [ "$_cdf" = 0 ]; then echo "  ok    convDriveT CD-1b no member action fired during any drive -- they PARK"; green=$((green+1))
else echo "  FAIL  convDriveT CD-1b $_cdf member action(s) fired during the drives, want 0 -- parking broke"; fail=1; fi
if [ "$_cd2" = 0 ]; then echo "  ok    convDriveT CD-2 lamp(\"fly\") fails (verdict 0)"; green=$((green+1))
else echo "  FAIL  convDriveT CD-2 failure verdict ${_cd2:-<absent>}, want 0"; fail=1; fi
if [ -n "$_c3c" ] && [ -n "$_c3l" ] && [ "$_c3c" -lt "$_c3l" ] && [ "$_c3c" != 0 ]; then
    echo "  ok    convDriveT CD-3 a prefix-only message fails on CONSUMED ($_c3c of $_c3l)"; green=$((green+1))
else echo "  FAIL  convDriveT CD-3 consumed ${_c3c:-<absent>} of ${_c3l:-<absent>}, want 0 < consumed < length"; fail=1; fi
if [ "$_c5k" = 0 ]; then echo "  ok    convDriveT CD-5 tell to an unknown target reads known 0"; green=$((green+1))
else echo "  FAIL  convDriveT CD-5 known ${_c5k:-<absent>}, want 0"; fail=1; fi
if [ "$_cd4end" != 1 ]; then
    echo "  FAIL  convDriveT CD-4 its window never closed, so a zero count asserts nothing"; fail=1
elif [ "$_cd4" = 1 ]; then echo "  ok    convDriveT CD-4 the failed drive says it does not understand"; green=$((green+1))
else echo "  FAIL  convDriveT CD-4 'does not understand' lines = $_cd4, want 1 -- BORN RED 2026-09-23."
     echo "        A failed drive is silent today; green with step 3 (the default handler)."; fail=1; fi

#  ---- convLeakT: A DRIVE THAT FAILS AT END OF MESSAGE CORRUPTS THE SENDER'S INPUT ----
#  Born RED 2026-09-23. ITS OWN FIXTURE ON PURPOSE: the defect truncates whatever file it is
#  in (exit 139 today), so a row sharing the file would be silently deleted (rule H5's cousin).
#  Mechanism, measured with an lldb watchpoint and recorded in the fixture's dead region:
#  matchFailed's end-of-input branch pops the drive's own input, then the failure rewind
#  writes a null hereAt. Goes green with the floor.
#  ⚠ CL-2 IS UNREACHABLE WHILE CL-1 STANDS -- CL-1 kills the file first.
run2 convLeakT "$T/clt.o" "$T/clt.e"; check "convLeakT runs" 0 $?
for _cl in "CL-1 AFTER the failing drive" "CL-2 AFTER the failing drive"; do
    if grep -qF "$_cl" "$T/clt.e"; then echo "  ok    convLeakT '$_cl' printed"; green=$((green+1))
    else echo "  FAIL  convLeakT '$_cl' MISSING -- the failing drive took the sender's input down. BORN RED"
         echo "        2026-09-23; green with the floor."; fail=1; fi
done
sentinel "convLeakT sentinel" "$T/clt.e" "CONVLEAK SENTINEL"

#  ---- modSeamT: THE MODIFIER SEAM IS CLOSED, AND IT WAS A SPELLING FAULT ----
#
#  Commissioned SEQ 192, re-rooted SEQ 193 on Tony's Xcode walk, both 2026-09-22.
#  The root is now the LABELLED, LABEL-MODIFIER spelling:
#      optT isRule one-="a" two?-="b" ;   ->   optT = CodE { return one() && two(); }
#  A bare `"a"-` steals `GrouP` as its tag and the tag is promoted to a rule, which
#  is where the old `return GrouP() && GrouP();` came from -- two different literals
#  emitting the same call. And the modifier belongs on the LABEL: `one="a"-` refuses.
#  ⚠ THERE IS NO generateParse MODIFIER-DROP DEFECT.
#
#  ⚠⚠ THE `?` IS ASSERTED BY A PAIR OF DRIVES, NEVER BY READING THE BODY. `two()`
#  is spelled identically whether two is optional or mandatory -- the modifier lives
#  in two's own rStuff min/max and the call site never mentions it. So:
#      optT("a")   optional ABSENT   must WIN and `two` must NOT fire
#      optT("ab")  optional PRESENT  must WIN, `two` MUST fire, consumed 2
#  THE FIRST ROW READS THE `?`: a rule whose min stayed at 1 would FAIL optT("a").
#  THE SECOND IS ITS ANTI-VACUITY SIBLING: a rule that dropped `two` from the chain
#  entirely passes the first and leaves `b` uneaten in the second. It is also the
#  zero/non-zero pair -- "two did not fire" cannot stand alone.
#
#  ⚠ MS-3's BORN-RED ROW IS RETIRED AS A SUBJECT CHANGE, NOT AS A ROW THAT STARTED
#  PASSING. Its pin (`NEW consumed 0, want 1`) was measured on the bare-literal root,
#  which the ruling names as a spelling fault -- the thing it was pinned against is
#  gone from the fixture. Under the labelled root the two roads agree cell for cell,
#  and THAT AGREEMENT is the seam closing.
#
#  CONSUMED IS AN OFFSET, `mark - base`, NEVER AN ADDRESS -- addresses move every run
#  under ASLR and a pinned one is rule H3's exact prohibition. It is read ONLY where
#  `in=DRIVE-STRING`; on a fully-consumed 1-char drive the mark leaves the drive
#  arena entirely and the two numbers are not comparable, so those cells assert
#  `in=not-in-drive` instead. `MARKARM drive base=` is the zero point and
#  `MARKPT 2b-before-pop` the last instant the drive's own cursor exists; both are
#  parseTrace-gated and both fire on BOTH roads, which is what makes this one
#  comparison rather than two measurements.
#
#  ⚠ EVERY ROW GUARDS ITS OWN WINDOW FIRST. A window whose MARKARM or 2b line is
#  ABSENT reports UNREADABLE by name and fails -- it never reports "consumed 0",
#  because a missing line and a zero offset are the same string to a shell and only
#  one of them is a measurement (rule H4).
#
#  ⚠⚠ [HISTORY -- F-103 FIXED 2026-09-29, re-pinned below] MS-5 WAS PINNED AS A CRASH AND IT WAS PRE-EXISTING. `repT("aaa")` exits 139 --
#  getText() on a null `this`, GroupItem.mm:1322, through `ACTFIRE fireLabelMethod
#  GrouP`. MEASURED AT b5e1557, the seal before the attachLabel conversion, where it
#  exits 139 too with optT's cells reading identically. `"a"+-` (noLabel) does NOT
#  crash; the LABELLED repetition does. IT IS NOT THE MODIFIER SEAM -- docs/fixIts.md
#  F-103 carries it. If this row ever stops reading 139, RE-PIN IT WITH A SENTENCE
#  (H6): a pin that silently starts passing is how a known defect becomes a forgotten
#  one, and MS-6/MS-7 and the sentinel stop being unreachable and want real values.
#
#  ⚠ THE H7 NEGATIVE CONTROL IS RECORDED IN THE FIXTURE'S DEAD REGION, NOT RUN HERE.
#  Dropping the `?` (`two-="b"`) makes ctlT("a") refuse to fire -- which is the
#  discriminator these rows need -- and then EXITS 139 at GroupItem::parse with
#  pStuff=0x0, GroupItem.mm:1704, a DIFFERENT site from MS-5's. Installing it would
#  let one fixture delete the rest of the suite (rule H5). docs/fixIts.md F-104.
_mswin () {                     # _mswin <startMarker> <endMarker> <field> -> value or empty
    awk -v a="$1" -v b="$2" -v f="$3" \
        '$0 ~ "^"a"[ ]*$"{n=1;next} n&&($0 ~ "^"b"[ ]*$"){exit}
         n&&index($0,"MARKARM drive base=")&&f=="base"{sub(/.*base=/,"");sub(/ .*/,"");print;exit}
         n&&index($0,"2b-before-pop")&&f=="mark"{sub(/.*mark=/,"");sub(/ .*/,"");print;exit}
         n&&index($0,"2b-before-pop")&&f=="in"{sub(/.*in=/,"");sub(/ .*/,"");print;exit}' "$T/mst"
}
_msfired () {                   # _msfired <startMarker> <endMarker> <rule> -> 1 or empty
    awk -v a="$1" -v b="$2" -v r="CAPFIRE fireLabelMethod $3 " \
        '$0 ~ "^"a"[ ]*$"{n=1;next} n&&($0 ~ "^"b"[ ]*$"){exit}
         n&&index($0,r){print "1";exit}' "$T/mst"
}
#  _mscell <start> <end> <label> <want-in> -- the four optT cells share one shape.
#  <want-in> selects the cell: not-in-drive means optional ABSENT (the NAME is historical --
#  since 2026-09-23 that cell asserts consumed 1, see the re-pin below), or
#  DRIVE-STRING (optional PRESENT, and then consumed must read 2).
_mscell () {
    _cs="$1"; _ce="$2"; _cl="$3"; _cw="$4"
    _cb=$(_mswin "$_cs" "$_ce" base); _cm=$(_mswin "$_cs" "$_ce" mark)
    _ci=$(_mswin "$_cs" "$_ce" in)
    _cf=$(_msfired "$_cs" "$_ce" optT); _ct=$(_msfired "$_cs" "$_ce" two)
    if [ -z "$_cb" ] || [ -z "$_cm" ]; then
        echo "  FAIL  modSeamT $_cl window UNREADABLE -- MARKARM or 2b-before-pop absent."
        echo "        Not 'consumed 0': the trace did not report, so nothing is measured."
        fail=1; return
    fi
    if [ "$_cf" = 1 ]; then
        echo "  ok    modSeamT $_cl WINS -- fireLabelMethod optT reached"; green=$((green+1))
    else echo "  FAIL  modSeamT $_cl did NOT win, want WIN"; fail=1; fi
    if [ "$_cw" = not-in-drive ]; then
        #  the `?` row: the optional is ABSENT, so two must be SILENT.
        if [ -z "$_ct" ]; then
            echo "  ok    modSeamT $_cl the OPTIONAL was skipped -- \`two\` never fired, and the"
            echo "        rule still won. THIS IS THE ROW THAT READS THE \`?\`: min 0 is honoured."
            green=$((green+1))
        else
            echo "  FAIL  modSeamT $_cl \`two\` FIRED on a drive with no \"b\" in it. The optional"
            echo "        is not optional -- the \`?\` is being read as something else."; fail=1
        fi
        #  ⚠ RE-PINNED 2026-09-23 (Tony): not-in-drive -> CONSUMED 1 (mark - base == drive length).
        #  MS-1: the old reading pinned the leak -- matchFailed had already popped the drive's
        #  input when two? failed at end of input. MS-3: the old reading pinned a stale rewind --
        #  checkInput left hereAt unset at end of input, and exitFromParse rewound to an earlier
        #  drive's position (measured: mark 0x...d4e1 BELOW its own drive base 0x...de00).
        if [ "$_ci" != DRIVE-STRING ]; then
            echo "  ..    modSeamT $_cl cursor in=$_ci (want DRIVE-STRING, consumed 1)"
            echo "  FAIL  modSeamT $_cl mark in=$_ci -- the mark left its own drive, so consumed"
            echo "        is unreadable across arenas and is NOT reported as a number."; fail=1
        else
            _cc=$(( _cm - _cb ))
            echo "  ..    modSeamT $_cl cursor in=$_ci consumed=$_cc (want 1)"
            if [ "$_cc" = 1 ]; then
                echo "  ok    modSeamT $_cl consumed 1 -- the 1-char drive was fully consumed"; green=$((green+1))
            else echo "  FAIL  modSeamT $_cl consumed $_cc, want 1"; fail=1; fi
        fi
    else
        #  the anti-vacuity sibling: the optional is PRESENT and must be eaten.
        if [ "$_ct" = 1 ]; then
            echo "  ok    modSeamT $_cl the OPTIONAL was TAKEN -- \`two\` fired. Non-zero sibling"
            echo "        to the min-0 row: a chain that dropped \`two\` would pass that and fail this."
            green=$((green+1))
        else
            echo "  FAIL  modSeamT $_cl \`two\` did NOT fire on a drive carrying \"b\". The optional"
            echo "        term is gone from the chain, not merely optional."; fail=1
        fi
        if [ "$_ci" != DRIVE-STRING ]; then
            echo "  ..    modSeamT $_cl cursor in=$_ci (want DRIVE-STRING, consumed 2)"
            echo "  FAIL  modSeamT $_cl mark in=$_ci -- consumed is unreadable across arenas,"
            echo "        so it is NOT reported as a number. H3: an offset, never an address."; fail=1
        else
            _cc=$(( _cm - _cb ))
            echo "  ..    modSeamT $_cl cursor in=$_ci consumed=$_cc (want 2)"
            if [ "$_cc" = 2 ]; then
                echo "  ok    modSeamT $_cl consumed 2 -- both \"a\" and the optional \"b\" were eaten"
                green=$((green+1))
            else echo "  FAIL  modSeamT $_cl consumed $_cc, want 2"; fail=1; fi
        fi
    fi
}
run1 modSeamT "$T/mst"; _msec=$?
#  ⚠ RE-PINNED 2026-09-29 (H6): F-103 IS FIXED BY TONY'S QuotE RESPELL (stroke 2b, 0f24004).
#  The crash was aCTionQuotE firing on repT's `"a"` term (labelled GrouP) -- DEFERABOVE read
#  action=1 on GrouP -- and dereferencing a tik child that label does not have (getText(null),
#  frame #1 aCTionQuotE). With QuotE a two-member bin, GrouP reads action=0 and nothing fires.
#  So MS-5 now WINS and consumes all 3, and MS-6/MS-7/the sentinel are reachable.
#  MS-7 is PINNED to the bare-literal spelling fault this file's header already names: the new
#  road refuses `GrouP has a parse method but no compiled body` and consumes 0. It is the root's
#  spelling, not a defect -- re-root repT as `one="a"+` to ask the new road a real question.
if [ "$_msec" = 0 ]; then
    echo "  ok    modSeamT exit 0 -- F-103 no longer crashes (fixed by 0f24004)"; green=$((green+1))
else
    echo "  FAIL  modSeamT exit $_msec, want 0 (F-103 was fixed by 0f24004; 139 is its return)"; fail=1
fi
_r5f=$(_msfired "MS-5 repT OLD" "MS-5-BACK" repT)
_r5b=$(_mswin "MS-5 repT OLD" "MS-5-BACK" base); _r5m=$(_mswin "MS-5 repT OLD" "MS-5-BACK" mark)
_r5i=$(_mswin "MS-5 repT OLD" "MS-5-BACK" in)
if [ "$_r5f" = 1 ] && [ -n "$_r5b" ] && [ "$_r5i" = DRIVE-STRING ] && [ $(( _r5m - _r5b )) = 3 ]; then
    echo "  ok    modSeamT MS-5 repT(\"aaa\") OLD WINS, consumed 3"; green=$((green+1))
else
    echo "  FAIL  modSeamT MS-5 repT(\"aaa\") OLD fired=$_r5f in=$_r5i base=$_r5b mark=$_r5m, want WIN consumed 3"; fail=1
fi
_r7r=$(awk '/^MS-7 repT NEW/{n=1;next} n&&/^MS-7-BACK/{exit} n&&index($0,"REFUSED parseRule: GrouP has a parse method but no compiled body"){print 1;exit}' "$T/mst")
_r7b=$(_mswin "MS-7 repT NEW" "MS-7-BACK" base); _r7m=$(_mswin "MS-7 repT NEW" "MS-7-BACK" mark)
if [ "$_r7r" = 1 ] && [ -n "$_r7b" ] && [ $(( _r7m - _r7b )) = 0 ]; then
    echo "  ok    modSeamT MS-7 repT NEW refuses GrouP, consumed 0 -- PINNED: the bare-literal"
    echo "        spelling fault named in this row's header, not a defect"; green=$((green+1))
else
    echo "  FAIL  modSeamT MS-7 MOVED: refused=$_r7r base=$_r7b mark=$_r7m (pinned: GrouP refusal, consumed 0)."
    echo "        Re-pin with a sentence (H6)."; fail=1
fi
if grep -q '^MODSEAM SENTINEL' "$T/mst"; then
    echo "  ok    modSeamT sentinel reached"; green=$((green+1))
else echo "  FAIL  modSeamT sentinel MISSING"; fail=1; fi
_mscell "MS-1 optT OLD"     "MS-1-BACK"  "MS-1  optT(\"a\")  OLD"  not-in-drive
_mscell "MS-1b optTab OLD"  "MS-1b-BACK" "MS-1b optT(\"ab\") OLD"  DRIVE-STRING
_mscell "MS-3 optT NEW"     "MS-3-BACK"  "MS-3  optT(\"a\")  NEW"  not-in-drive
_mscell "MS-3b optTab NEW"  "MS-3b-BACK" "MS-3b optT(\"ab\") NEW"  DRIVE-STRING

#  ---- skipT: the line-comment rule can be WRITTEN; what it consumes cannot be READ ---
#  The blocker (docs/checkSKIP.md 2a): the two-character line-comment literal kills the define
#  it is written in -- no lexer, so the parser reads it as a comment in its own source and eats
#  the rest of the line, closing quote and semicolon included. The block delimiters are innocent.
#  ⚠ SK-1/SK-2 ARE WHY THE ESCAPE FORM IS PREFERRED AND THEY ARE A MEASUREMENT, NOT A TASTE.
#  The escaped spelling yields ONE term matching both characters; the two-literal spelling yields
#  TWO one-character terms -- and terms are skip points, so a skipper may run between them. That
#  is a DIFFERENT rule wearing the same intent, and it is the one that accepts slash-space-slash.
#  ⚠ SK-5 IS THE WALL: a rule driven standalone has no enclosing activation to take its label, so
#  its terms still read their DEFINITIONS afterwards. fixIts F-83 through a second door; station 6.
run2 skipT "$T/sk.o" "$T/sk.e"; check "skipT runs (SK-4)" 0 $?
sentinel "skipT sentinel" "$T/sk.e" "SKIPT SENTINEL"
if grep -qF "skIn=// a real line comment" "$T/sk.o"; then
    echo "  ok    skipT SK-3 the input really carries a line comment -- anti-vacuity for SK-4"; green=$((green+1))
else
    echo "  FAIL  skipT SK-3 the input lost its comment, so SK-4 asserts nothing"; fail=1
fi
_sk1=$(grep -cF "GrouP=// string" "$T/sk.o")
_sk2=$(grep -cF "GrouP=/ string" "$T/sk.o")
if [ "$_sk1" = 2 ]; then
    echo "  ok    skipT SK-1 escaped spelling = ONE term reading // (twice: before and after)"; green=$((green+1))
else
    echo "  FAIL  skipT SK-1 wanted 2 sightings of a single // term, read $_sk1"; fail=1
fi
if [ "$_sk2" = 2 ]; then
    echo "  ok    skipT SK-2 two-literal spelling = TWO terms of ONE character -- a different rule"; green=$((green+1))
else
    echo "  FAIL  skipT SK-2 wanted 2 single-slash terms in one rule, read $_sk2"; fail=1
fi
#  ⚠ SK-5 IS PINNED AT THE WALL, not at a value we want. The dump of lcEsc is IDENTICAL before
#  and after the drive -- which is what SK-1's count of 2 says -- because the matched data never
#  reaches the terms. When label population lands this row moves and THAT IS THE WIN.
if [ "$(grep -cF "commentBody=" "$T/sk.o")" = 3 ]; then
    echo "  ok    skipT SK-5 terms unchanged across the drive -- PINNED AT THE WALL (F-83)"; green=$((green+1))
else
    echo "  FAIL  skipT SK-5 the term dump MOVED. If matched data now lands, that is the win:"
    echo "        re-pin with a sentence (H6) and take it to F-83."; fail=1
fi

#  ---- carrierT: the parse parks in builtinParseR, the rule keeps its action ---
#  Station 4's landing, 2026-09-18. generateParse used to write the generated parse into the
#  rule's own CodE -- where a rule with a code body keeps its ACTION -- so generating a parse
#  DELETED the action (fixIts F-87). A rule that already carries an action body now gets its
#  parse parked in a noPrint builtinParseR attribute, builtinActoR's shape, CodE untouched.
#  ⚠ TWO OTHER CHANGES LANDED WITH IT, each a one-variable A/B, each load-bearing:
#    walkRules skips noPrint -- CodE reads isRulE=1 AND noPrinT=1, so the isRulE test alone let
#      the walk descend INTO THE ACTION BODY and generate a parse for it.
#    hasNewParse is WITHHELD when the parse parks -- that flag says A PARSE IS INSTALLED AND
#      FIRABLE, not merely that one was generated. Raised over a parked carrier it is a promise
#      nothing keeps: runRule takes the gMethod arm and SPINS. fixIts F-88, closed here.
#      A/B: withheld -> exit 0 and the action fires; raised -> exit 142 on a 45s alarm, no output.
run2 carrierT "$T/ct.o" "$T/ct.e"; check "carrierT runs (CT-6 -- no spin)" 0 $?
sentinel "carrierT sentinel" "$T/ct.e" "CARRIER SENTINEL"
if grep -qF "Processing testList action that runs list rule" "$T/ct.o"; then
    echo "  ok    carrierT CT-1 the driver ran -- anti-vacuity sibling for every row below"; green=$((green+1))
else
    echo "  FAIL  carrierT CT-1 testList did not run, so nothing below asserts anything"; fail=1
fi
for _r in "CT-2 THE ACTION FIRES after parser(list) -- F-87 closed|list tests the for statement:|o" \
          "CT-3 sumGrup still in list CodE -- the action BODY survived, by its own local|sumGrup|o" \
          "CT-4 builtinParseR is ON the rule, by lookup -- the parse was parked, not discarded (stroke 3: a property now, read by lookup with a miss control)|CT-4 carrier present  1 miss control  0|e"; do
    _lbl=${_r%%|*}; _rest=${_r#*|}; _want=${_rest%|*}
    if grep -qF "$_want" "$T/ct.o"; then
        echo "  ok    carrierT $_lbl"; green=$((green+1))
    else
        echo "  FAIL  carrierT $_lbl -- MOVED. Wanted: $_want"; fail=1
    fi
done
#  ⚠⚠ CT-5 RE-PINNED 2026-10-02 (SEQ 260, deepClean D-2) -- THE WIN IT WAS WAITING FOR. It was pinned
#  wrong on purpose on F-83's label gap (`nextGroup: ERROR DatA does not contain a list`). Label
#  population landed: the body's for loop now walks the matched entries, and the frontier's station 6
#  agrees. The re-pin asserts the LAST matched entry on the line after the loop's header walk, which a
#  body that stopped at its first statement, or saw no terms, cannot print. F-83 closed.
if grep -A6 -F "list tests the for statement:" "$T/ct.o" | grep -qE "^	nine ?$"; then
    echo "  ok    carrierT CT-5 the body walks its matched terms (last = nine) -- F-83 closed"; green=$((green+1))
else
    echo "  FAIL  carrierT CT-5 the body no longer walks its matched terms (wanted nine after the for header)"; fail=1
fi

#  ---- firstUseT: runRule GATES on hasNewParse and never installs --------------
#  ⚠⚠ RE-PINNED 2026-09-18 AS A WITHDRAWAL, NOT A REGRESSION. Tony withdrew the 2026-09-17
#  first-use install: runRule was compiling and installing a rule's parse on first use, and
#  that is GENERATION HAPPENING INSIDE THE GATE. Generation is explicit, through `parser`;
#  runRule only asks whether it already happened. docs/fixIts.md F-83 ruling 2.
#  ⚠ THE ROWS ASSERT THE CELL THE WITHDRAWN INSTALL USED TO FORK ON, by value and never by
#  absence (H4): after driving `list`, isCodeD reads 1 and hasNewParsE reads 0.
#  FU-2 is the NON-ZERO SIBLING for FU-2b's zero and FU-2c is the miss control, so neither
#  zero can be a lookup that quietly found nothing.
#  ⚠ FU-3 RETIRED WITH ITS SUBJECT. It pinned F-83's label gap, reachable only after the
#  rule's body fires; with the install withdrawn the body does not fire. F-83's second half
#  is unchanged in docs/fixIts.md and the row returns when explicit generation reaches list.
#  ⚠ THE READS NAME UnitTests BECAUSE THAT IS WHERE `list` LIVES -- Grokking["list"] reads
#  0 and UnitTests["list"] reads 1, measured 2026-09-18. Tony's seal-day suspicion, confirmed.
run2 firstUseT "$T/fu.o" "$T/fu.e"; check "firstUseT runs" 0 $?
sentinel "firstUseT sentinel" "$T/fu.e" "FIRSTUSE SENTINEL"
if grep -qF "Processing testList action that runs list rule" "$T/fu.o"; then
    echo "  ok    firstUseT FU-1 the driver ran -- the anti-vacuity sibling for every row below"; green=$((green+1))
else
    echo "  FAIL  firstUseT FU-1 testList did not run, so nothing below asserts anything"; fail=1
fi
for _r in "FU-2  isCodeD 1 -- the flag read reaches a real node (non-zero sibling)|FU-2  list isCodeD        =  1" \
          "FU-2b hasNewParsE 0 -- DRIVING THE RULE INSTALLED NO PARSE|FU-2b list hasNewParsE    =  0" \
          "FU-2c miss control 0 -- FU-2b's zero is not a lookup that found nothing|FU-2c miss control isCodeD=  0"; do
    _lbl=${_r%%|*}; _want=${_r##*|}
    if grep -qF "$_want" "$T/fu.e"; then
        echo "  ok    firstUseT $_lbl"; green=$((green+1))
    else
        echo "  FAIL  firstUseT $_lbl -- MOVED. Actual:"
        grep -E "^FU-" "$T/fu.e" | sed 's/^/          /'; fail=1
    fi
done

#  ---- slashValT / slashLeadT: a leading // kills the value -------------------
#  G03's blocker, measured 2026-09-17. A `//` at the START of a define's value breaks the
#  parse; mid-value is fine. ⚠ IN BOTH SPELLINGS -- the `(...#)` delimited form is NOT
#  opaque to a leading `//`, which is the thing a reader will get wrong, because the first
#  workaround anyone reaches for is the other quoting style. A leading space does not help.
#  ⚠ THE TWO FILES ARE SPLIT BECAUSE THE FAILURE IS NOT LOCAL: a leading-// define kills
#  the WHOLE block, so the defect arm would delete its own controls. slashValT carries the
#  controls WITH VALUES (a run where nothing parses cannot pass them); slashLeadT asserts
#  the failure by PRESENCE of the RunRulE line, never by absence of a value.
#  ⚠ SYMPTOM ONLY. The mechanism is not recorded -- bear-trap #18. docs/fixIts.md F-81.
run2 slashValT "$T/sv.o" "$T/sv.e"; check "slashValT runs" 0 $?
sentinel "slashValT sentinel" "$T/sv.e" "SLASHVAL SENTINEL"
for _r in "SV-1 delimited, // mid-value|SV-1 delimited, // mid-value  =  has // a comment" \
          "SV-2 quoted,    // mid-value|SV-2 quoted,    // mid-value  =  has // a comment"; do
    _lbl=${_r%%|*}; _want=${_r##*|}
    if grep -qF "$_want" "$T/sv.e"; then
        echo "  ok    slashValT $_lbl reads back INTACT -- PINNED BY VALUE"; green=$((green+1))
    else
        echo "  FAIL  slashValT $_lbl -- MOVED. Actual:"
        grep -F "${_lbl%% *}" "$T/sv.e" | sed 's/^/          /'; fail=1
    fi
done
run2 slashLeadT "$T/sl.o" "$T/sl.e"; check "slashLeadT runs" 0 $?
#  ⚠ RE-PINNED 2026-09-17 WITH A SENTENCE (H6). This row used to assert the FAILURE, red-
#  shaped on purpose, with its own note saying "when the opaque scan lands this row goes red
#  -- that is the signal, not a regression." It landed the same day and the row said so.
#  The fix is one modifier character at the delimiter's MINT SITE (GroupMain's hand-built
#  bootstrap, modify(item,"}^")): the scan target inherits the `^` its driver already had.
#  ⚠ PRESENCE-WITH-VALUE, and the SENTINEL is what makes it non-vacuous: SL-NEVER alone
#  would also be absent from a run that died before reaching it.
sentinel "slashLeadT sentinel" "$T/sl.e" "SLASHLEAD SENTINEL"
if grep -qF "SL-NEVER the define survived" "$T/sl.e"; then
    echo "  ok    slashLeadT a LEADING // NO LONGER kills the define -- G03's blocker is gone"; green=$((green+1))
else
    echo "  FAIL  slashLeadT the leading-// define is failing again -- the delimiter stopped"
    echo "        inheriting its driver's noSkip. Actual:"
    grep -E "RunRulE|^SL-" "$T/sl.e" | sed 's/^/          /'; fail=1
fi

#  ---- truncT / truncLitT: a failed MATCH ends the file, and now says so ------
#  F-79, 2026-09-17. `Start` is `StatemenT+`, so a statement that fails to MATCH ends that
#  repetition and every byte after it is never parsed -- no error, no stop: line, exit 0.
#  The report sits in main() after boot.parse(0) returns and reads LEFTOVER INPUT.
#  ⚠ IT DOES NOT READ ruler.refused, AND truncLitT IS WHY. Four shapes measured: a refusing
#  define AND an unterminated literal both truncate; `x = @@@` and a bad operator both run
#  clean. HALF THE TRUNCATING CASES RAISE NO REFUSAL, so the flag was the wrong channel.
#  ⚠ BOTH FILES TRUNCATE BY DESIGN and have no reachable stop(). Safe under H5: a
#  truncating run is not a HANGING run. Their terminal marker is the ABANDONED line, which
#  main emits AFTER the parse returns, so a truncation cannot fake it.
#  ⚠ EACH -2 ROW IS A COUNT OF 0 AND IS READ WITH ITS -1 SIBLING, never alone: without the
#  sibling, "the later statement did not run" is also true of a file that died at line one.
for _f in truncT truncLitT; do
    pfx=TR; if [ "$_f" = truncLitT ]; then pfx=TL; fi
    run2 "$_f" "$T/$_f.o" "$T/$_f.e"; check "$_f runs (exit 0 -- truncation is SILENT to the shell)" 0 $?
    if grep -q "^$pfx-1 the statement before the bad define RAN" "$T/$_f.e"; then
        echo "  ok    $_f $pfx-1 ran -- the run got as far as the bad define"; green=$((green+1))
    else
        echo "  FAIL  $_f $pfx-1 did not run, so $pfx-2's zero asserts nothing"; fail=1
    fi
    _n=$(grep -c "^$pfx-2 " "$T/$_f.e")
    if [ "$_n" = 0 ]; then
        echo "  ok    $_f $pfx-2 the statement AFTER did not run (0) -- read with $pfx-1"; green=$((green+1))
    else
        echo "  FAIL  $_f $pfx-2 ran $_n times -- the file was NOT truncated, so this fixture"
        echo "        is measuring nothing and the report below is about something else"; fail=1
    fi
    if grep -qF "ABANDONED incant/pop/$_f -- the parse STOPPED with input left over" "$T/$_f.e"; then
        echo "  ok    $_f $pfx-3 the abandonment is NAMED, with the file"; green=$((green+1))
    else
        echo "  FAIL  $_f $pfx-3 the file was abandoned SILENTLY. Actual:"
        grep -F "ABANDONED" "$T/$_f.e" | sed 's/^/          /'; fail=1
    fi
done
#  ⚠ THE RESUME ROWS ARE WHAT MAKE THIS A DIAGNOSIS RATHER THAN AN ALARM. truncT's quotes
#  the first statement that was never parsed; truncLitT's quotes THE OFFENDING LINE ITSELF,
#  because the scanner is still standing inside the unterminated literal.
if grep -qF 'cerr "TR-2 the statement after it RAN' "$T/truncT.e"; then
    echo "  ok    truncT TR-4 the resume point quotes the first UNPARSED statement"; green=$((green+1))
else
    echo "  FAIL  truncT TR-4 no resume text -- the report names no place"; fail=1
fi
if grep -qF '= "unterminated ;' "$T/truncLitT.e"; then
    echo "  ok    truncLitT TL-4 the resume point quotes THE OFFENDING LINE"; green=$((green+1))
else
    echo "  FAIL  truncLitT TL-4 the resume text does not reach the bad line"; fail=1
fi
_tlr=$(grep -c "^REFUSED" "$T/truncLitT.e")
if [ "$_tlr" = 0 ]; then
    echo "  ok    truncLitT TL-5 NO refusal raised (0) -- read with TL-4; this arm proves"
    echo "        the report is not built on ruler.refused"; green=$((green+1))
else
    echo "  FAIL  truncLitT TL-5 raised $_tlr refusals -- this arm has stopped being the"
    echo "        no-refusal case and no longer discriminates the channel"; fail=1
fi

#  ---- abandonT: A REFUSAL'S SCOPE IS THE STATEMENT ---------------------------
#  Tony, ruled 2026-09-17. aCTionStatemenT clears ruler.refused on the way out of every
#  statement, whether or not a method ran, because the refusal may have been raised
#  during the MATCH and never reached a method. clearRefusal is the SINGLE WRITER of the
#  0, as refuse() is of the 1, and the define boundary and runAction both route through
#  it. docs/refusalScope.md carries the argument.
#
#  ⚠ AB-1's COUNT FLIPPED FROM 1 TO 2 AND THAT IS THE WHOLE ASSERTION. One meant the file
#  was abandoned at the refusal; two means execution carried straight past it. A 1 here
#  is the old behaviour returning.
#  ⚠ AB-5 IS PINNED AT ZERO AND IS NEVER READ ALONE -- a zero is exactly what a REMOVED
#  reporter produces. AB-4 is its non-zero sibling. And the honest state of that reporter
#  is RECORDED, not asserted: reportRunAbandoned has NO REACHABLE CASE LEFT, five shapes
#  tried, every one cleared at a statement boundary with refused=0 at main's tail.
#  ⚠ THE FIXTURE DELIBERATELY USES A BARE STATEMENT, NOT A DEFINE. A refusal inside a
#  define still truncates -- and that is NOT the flag: with the boundary in place the run
#  reaches main reading refused=0 and truncates anyway, so it is the failed MATCH
#  abandoning the parse. Using a define here would measure that instead.
run2 abandonT "$T/ab.o" "$T/ab.e"; check "abandonT runs" 0 $?
_abn=$(grep -c "^AB-1 marker ran" "$T/ab.e")
if [ "$_abn" = 2 ]; then
    echo "  ok    abandonT AB-1 ran TWICE -- the refusal is scoped to its statement"; green=$((green+1))
else
    echo "  FAIL  abandonT AB-1 ran $_abn times, want exactly 2 -- a 1 means the refusal"
    echo "        escaped its statement again and the file was abandoned"; fail=1
fi
if grep -qF "AB-2 a plain statement after the refusal RAN" "$T/ab.e"; then
    echo "  ok    abandonT AB-2 a plain statement after the refusal RAN"; green=$((green+1))
else
    echo "  FAIL  abandonT AB-2 did not run -- execution did not survive the refusal"; fail=1
fi
if grep -qF "REFUSED . -- unary deref on the right of a dot" "$T/ab.e"; then
    echo "  ok    abandonT AB-3 the refusal fired -- without it AB-1 and AB-2 are vacuous"; green=$((green+1))
else
    echo "  FAIL  abandonT AB-3 NO REFUSAL -- every row above passes trivially now"; fail=1
fi
if grep -q "stop: end parsing" "$T/ab.o"; then
    echo "  ok    abandonT AB-4 the run ended properly -- stop() fired with a refusal behind it"; green=$((green+1))
else
    echo "  FAIL  abandonT AB-4 stop() did not fire"; fail=1
fi
_aba=$(grep -c "^ABANDONED" "$T/ab.e")
if [ "$_aba" = 0 ]; then
    echo "  ok    abandonT AB-5 not abandoned (0) -- read WITH AB-4, never alone"; green=$((green+1))
else
    echo "  FAIL  abandonT AB-5 ABANDONED $_aba times -- a refusal reached end of file"; fail=1
fi

#  ---- stopPreT: stop() WORKS WITH A REFUSAL STANDING -------------------------
#  Tony, ruled 2026-09-17: stop() and bail() work as intended, ALWAYS. Not working is not
#  an option.
#  ⚠ SP-2 FLIPPED FROM A RED-SHAPED PIN TO AN ABSENCE, AND THE ROW SAYS SO. It used to
#  pin the WRONG behaviour on purpose -- a statement below stop() that ran, because an
#  outstanding refusal silenced command dispatch and stop() was never entered. The
#  statement boundary retired that, so the day arrived and this is the row saying so.
#  ⚠ AN ABSENCE ASSERTS NOTHING ALONE (H4), so SP-2 is read with TWO positives: SP-1 says
#  execution continued at all, and SP-3 says the stop actually FIRED rather than the file
#  merely ending. Without SP-3, SP-2 would pass on any run that died early.
run2 stopPreT "$T/sp.o" "$T/sp.e"; check "stopPreT runs" 0 $?
if grep -qF "SP-1 a plain statement after the refusal STILL RAN" "$T/sp.e"; then
    echo "  ok    stopPreT SP-1 execution is NOT halted by a refusal"; green=$((green+1))
else
    echo "  FAIL  stopPreT SP-1 did not run -- the refusal halted execution"; fail=1
fi
_sp2=$(grep -c "^SP-2" "$T/sp.e")
if [ "$_sp2" = 0 ]; then
    echo "  ok    stopPreT SP-2 the statement below stop() did NOT run (0) -- stop() STOPS"; green=$((green+1))
else
    echo "  FAIL  stopPreT SP-2 ran $_sp2 times -- stop() was not entered, which is the"
    echo "        2026-09-17 ruling broken: stop() works as intended, ALWAYS"; fail=1
fi
if grep -q "stop: end parsing" "$T/sp.o"; then
    echo "  ok    stopPreT SP-3 stop() FIRED -- the positive that makes SP-2 readable"; green=$((green+1))
else
    echo "  FAIL  stopPreT SP-3 stop() never fired, so SP-2's zero means nothing"; fail=1
fi
if grep -qF "REFUSED . -- unary deref on the right of a dot" "$T/sp.e"; then
    echo "  ok    stopPreT SP-4 the refusal was standing -- without it the fixture is vacuous"; green=$((green+1))
else
    echo "  FAIL  stopPreT SP-4 NO REFUSAL -- nothing here is being tested"; fail=1
fi

#  ---- opPrefixT: every operator with a prefix sibling reads as ONE term ------
#  Built 2026-09-16. Twenty-three registered operators have another registered
#  operator as a strict prefix. If one were ever read as its shorter sibling the
#  rest of the token would be swallowed into the next term, and for the pairs
#  whose prefix HAS a road that would be silent -- `3 +/ 4` would simply answer 7.
#
#  ⚠ THIS DOES NOT PIN THE ROW ORDER IN incant/setup, DELIBERATELY. Order was
#  measured on 2026-09-16 and does NOT drive the match: the vertical-bar pair was
#  registered short-first for months and `||` still read correctly, and `+/` read
#  correctly from BELOW `+`. A row-order pin would go red for a reason unrelated
#  to correctness, which rule H3 forbids. These rows pin THE ANSWER, so they
#  survive a reorder and fail the day longest-match does.
#
#  EVERY ROW DISCRIMINATES: the long read and the prefix read give DIFFERENT
#  answers. 3>=3 is 1 where 3>3 is 0; 1+=2 is 3 where 1+2 leaves 1; 3+/4 is 3
#  where 3+4 is 7. A row both reads could satisfy would pin nothing.
run2 opPrefixT "$T/opp.o" "$T/opp.e"; check "opPrefixT runs" 0 $?
sentinel "opPrefixT sentinel" "$T/opp.o" "OPPREFIXT SENTINEL"
for _r in "ge     3>=3 (prefix > answers 0)|OPP ge     3>=3   =  1" \
          "le     3<=3 (prefix < answers 0)|OPP le     3<=3   =  1" \
          "eq     3==3 (prefix = would assign)|OPP eq     3==3   =  1" \
          "ne     3!=4 (prefix ! is unary)|OPP ne     3!=4   =  1" \
          "lt     3<4  anti-vacuity sibling|OPP lt     3<4    =  1" \
          "pluseq  1+=2 (prefix + leaves 1)|OPP pluseq  1+=2  =  3" \
          "minuseq 5-=2 (prefix - leaves 5)|OPP minuseq 5-=2  =  3" \
          "diveq   6/=2 (prefix / leaves 6)|OPP diveq   6/=2  =  3" \
          "muleq   3*=2 (prefix * leaves 3)|OPP muleq   3*=2  =  6" \
          "addptr  3+*4 (prefix + answers 7)|OPP addptr  3+*4  =  3" \
          "addattr 3+%4 (prefix + answers 7)|OPP addattr 3+%4  =  3" \
          "addmem  3+/4 (prefix + answers 7)|OPP addmem  3+/4  =  3" \
          "settag  <:   (prefix < leaves the tag)|OPP settag  <:    =  opRenamed" \
          "oror    3||0 (prefix | would refuse)|OPP oror    3||0  =  1" \
          "oror    0||0 non-vacuity sibling|OPP oror    0||0  =  0" \
          "andand  3&&0 (prefix & would refuse)|OPP andand  3&&0  =  0" \
          "andand  3&&4 non-vacuity sibling|OPP andand  3&&4  =  1"; do
    _lbl=${_r%%|*}; _want=${_r##*|}
    if grep -qF "$_want" "$T/opp.o"; then
        echo "  ok    opPrefix $_lbl -- PINNED BY VALUE"; green=$((green+1))
    else
        echo "  FAIL  opPrefix $_lbl -- MOVED. The operator was read as its PREFIX,"
        echo "        or its road changed. Actual:"
        grep -F "${_want%% =*}" "$T/opp.o" | sed 's/^/          /'; fail=1
    fi
done
#  ⚠ THE TWO ROADLESS LONG FORMS ARE ASSERTED THE OTHER WAY ROUND, AND IT IS THE
#  STRONGER WAY. A token registered with no operateMethod refuses BY NAME and
#  prints the tag it ACTUALLY READ. Read as `>` or `<` these would find a road, do
#  a comparison, and refuse NOTHING -- so the row fails by the value's ABSENCE
#  instead of passing by it, which is H4 satisfied by the mechanism not by care.
#  The three one-character rows below are the anti-vacuity half: they prove the
#  refusal channel is live and reports the token it read. Without them, a build
#  where refusals had stopped printing would pass the two rows above in silence.
for _op in '>>' '<<' '|' '&' '^'; do
    #  RE-AIMED SEQ 599 A0: the reserved entries refuse "is not built yet" by their own name; the question is unchanged.
    if grep -qF "REFUSED $_op -- is not built yet" "$T/opp.e"; then
        echo "  ok    opPrefix roadless '$_op' refuses BY ITS OWN NAME"; green=$((green+1))
    else
        echo "  FAIL  opPrefix roadless '$_op' did not refuse by name. Either the"
        echo "        token was read as something else, or the roadless refusal"
        echo "        stopped naming its operator."; fail=1
    fi
done

#  ---- deleteAt (F-66), ruled 2026-09-16: a separate verb, not an absent field --
#  Three rows. The HIT is pinned by the buffer line it produces, not by the
#  verb's own chatter, so a deleteAt that announced itself and removed nothing
#  cannot pass it. The MISS is presence-with-value on the refusal text (H4).
#  ⚠ THE THIRD ROW IS THE ONE THAT CERTIFIES THE RULING rather than the code:
#  dIRECTive5 is fired TWICE and the buffer after both fires must read exactly
#  the SAME line as after one. That is what "absent toThis is undiscriminable"
#  cost us -- a verb that decided by reading what was missing could not tell a
#  second fire from a first. Pinning the line rather than counting the fires is
#  also its anti-vacuity half: a delete that took the whole line out would
#  satisfy "it is gone" and fail this.
if grep -qF 'y = "Thats all ": };' "$T/dirv"; then
    echo "  ok    directives deleteAt HIT removed exactly its span -- PINNED BY VALUE"; green=$((green+1))
else
    echo "  FAIL  directives deleteAt HIT -- want the sample's last line to read"
    echo '        y = "Thats all ": };  -- either the delete missed, or it took'
    echo "        more than the matched span. Actual line:"
    grep -F 'Thats all' "$T/dirv" | sed 's/^/          /'; fail=1
fi
if grep -qF "Did not find zzzNotInTheSampleEither in source" "$T/dirv"; then
    echo "  ok    directives deleteAt MISS refuses BY NAME -- PINNED BY VALUE"; green=$((green+1))
else
    echo "  FAIL  directives deleteAt a miss no longer names itself. An absence-"
    echo "        based check here would pass by having the arm deleted; this"
    echo "        one cannot."; fail=1
fi
#  ⚠ THE COUNT IS OF THE POST-DELETE LINE, NEVER OF 'Thats all' -- the fixture
#  prints the buffer BEFORE and AFTER, so the shorter substring is in the capture
#  TWICE by design and a count of it reads 2 on a perfectly good run. Cost one
#  red row on 2026-09-16; the tell was the refusal text being present anyway.
if grep -qF "Did not find she wrote in source" "$T/dirv" \
   && [ "$(grep -cF 'y = "Thats all ": };' "$T/dirv")" = "1" ] \
   && [ "$(grep -cF 'Thats all she wrote' "$T/dirv")" = "1" ]; then
    echo "  ok    directives deleteAt SECOND FIRE is inert and says so"; green=$((green+1))
else
    echo "  FAIL  directives deleteAt second fire is NOT inert. It must take the"
    echo "        miss arm -- the text is already gone -- and leave the buffer"
    echo "        untouched. This row is F-66's ruling, not its code."; fail=1
fi

#  ---- F-67: where=before/after PLACEMENT at middle and tail ------------------
#  Landed 2026-09-16. `where == "before"` was never true -- a hoisted local is a
#  HOLDER and every other read in incant/directives already starred it, so this
#  one line was the file's only unstarred read and where=before silently became
#  where=after. Measured 5 spellings x 2 with a control before the star went in.
#  ⚠ THESE ARE RE-PINS AND THEY NEED THIS SENTENCE (H6): the middle rows moved
#  because the BEHAVIOUR moved, and it moved toward what the fixture always said
#  it did. They are not re-pinned to silence anything.
neighbour "$T/dirv" 'print "Stuck this in before":;'  1 '        x = "hi";' \
    "where=before lands AHEAD of its line (middle)"
neighbour "$T/dirv" 'print "Stuck this in after":;'  -1 '        print x:;' \
    "where=after lands BEHIND its line (middle)"
#  The two tail rows BRACKET the same neighbour, so a payload on the wrong side
#  of the last line cannot satisfy either of them.
neighbour "$T/dirv" 'TAIL-BEFORE'  1 '        y = "Thats all ": };' \
    "where=before lands AHEAD of its line (tail)"
neighbour "$T/dirv" 'TAIL-AFTER'  -1 '        y = "Thats all ": };' \
    "where=after lands BEHIND its line (tail)"

#  ---- where=before on the FIRST line of a buffer -----------------------------
#  ⚠ GRADUATED 2026-09-16, SAME DAY IT WAS MINTED, and H6 is why the label moved
#  with it: a pin that starts passing must stop calling itself a pin. It was born
#  RED ON PURPOSE (H7's other half) -- the payload landed ONE CHARACTER INTO line
#  one, `hHEAD-PAYLOAD` then `eadLine alpha` -- and it was pinned to the RIGHT
#  answer precisely so that the repair would turn it green without anyone having
#  to notice. It did.
#  THE REPAIR, one line in Instruct.rtn getMarkLineAt: `if lineStart >= start
#  lineStart++;` became `if lineStart == '\n' lineStart++;`. lineStart can never
#  be BELOW start, so the old test always fired -- right when the walk stopped at
#  a newline, one character too far when it stopped at the buffer head. The new
#  test asks what the walk actually stopped ON.
#  ⚠ IT HAS ITS OWN RUN because getFile is once per FIELD and the mark only
#  advances -- a head case cannot share a buffer with anything.
run1 dirHeadT "$T/dirh"; check "dirHeadT runs" 0 $?
sentinel "dirHeadT sentinel" "$T/dirh" "DIRHEADT SENTINEL"
neighbour "$T/dirh" 'HEAD-PAYLOAD'  1 'headLine alpha' \
    "where=before at the HEAD leaves line one intact"

#  ---- artifactSkipByFlag: the skip reads the STRUCTURAL fact ----------------
#  Retired citizen, 2026-09-08, retirement BY MAPPING: this is where its census
#  now lives. walkRules used to skip a generated artifact by reading `noPrinT`,
#  so noPrint carried two meanings -- "do not print me" AND "I am an artifact".
#  It gates on `isRulE == 0` now. Terms are rules; minted artifacts are not.
#
#  ⚠ THE GATE IS `== 0` AND NOT `!isRulE`, AND THAT IS NOT A STYLE CHOICE. The
#  bang form was MEASURED and it skips NOTHING -- both artifacts read VISITED --
#  because `!` on a zero-holding field answers false (andProbe AP-5b, a
#  pre-existing defect). Writing the obvious spelling would have produced a
#  walker that silently visits every artifact at exit 0. Do not "tidy" this.
#
#  ⚠ ASSERTABILITY, NOT BEHAVIOUR: the two gates agree on today's data (parser
#  walks 21 either way, WITNESS 1 either way) because no node is a noPrint rule
#  or a printing artifact. That agreement is exactly why noPrint appeared to
#  work. The rows below pin the FACT each child answers, so the day those two
#  populations diverge the fleet says so instead of guessing.
run1 artifactSkipT "$T/ask"; check "artifactSkipT runs (promoted citizen; census carried here)" 0 $?
sentinel "artifactSkipT sentinel (no truncation)" "$T/ask" "ARTIFACTSKIP SENTINEL"
#  ⚠ THE builtinParsE ROW RETIRED 2026-09-14, BY MAPPING RATHER THAN BY DELETION.
#  builtinParsE HAS NO WRITER ANY MORE: setParse minted it at Generate.rtn:414 as of
#  1947e59 and the parser rework dropped that line, so the attribute is never created
#  and the string could not match on any tree. It is not a regression in the SKIP --
#  it is the absence of the thing being skipped.
#  WHAT IT ASSERTED AND WHERE THAT LIVES NOW: "a minted artifact reads isRulE 0 and
#  noPrinT 1, so the walker skips it structurally". Its surviving sibling below,
#  builtinActoR, asserts exactly that fact on the artifact that IS still minted, so
#  the structural claim keeps a live witness and the census is 1 1 0 rather than 1 1 0 0.
#  STROKE 3 (2026-09-28, sentence, H6): the actor is a PROPERTY now, so the walk no longer meets it; the
#  fixture probes it by lookup (asAct := NumbeR["builtinActoR"]) and the pinned line is unchanged. The skip
#  it certified has nothing left to skip on this rule -- termCountT asserts that.
for _r in "term numberSet    is a rule|child  numberSet isRulE  1 noPrinT  0" \
          "term FloaT        is a rule|child  FloaT isRulE  1 noPrinT  0" \
          "artifact builtinActoR is NOT|child  builtinActoR isRulE  0 noPrinT  1"; do
    _lbl=${_r%%|*}; _want=${_r##*|}
    if grep -qF "$_want" "$T/ask"; then
        echo "  ok    artifactSkip $_lbl -- PINNED BY VALUE"; green=$((green+1))
    else
        echo "  FAIL  artifactSkip $_lbl -- MOVED. The 1 1 0 0 census is the"
        echo "        certificate the citizen retired on; if it moved, the skip's"
        echo "        structural fact moved with it."; fail=1
    fi
done

#  ---- bareIfTruth: aCTionIF answers by truthOf ------------------------------
#  Tony's ruling, 2026-09-08. `if noPrinT;` must work as spelled. aCTionIF used
#  to test `result && isInitialized`, and setCount RAISES isInitialized -- so the
#  moment opDot gave a data-less flag read a real `count = 0`, every FALSE flag
#  started testing TRUE. It filtered odoPopulation from 64 rules to 0 at exit 0.
#
#  ⚠ THESE ROWS ARE PINNED BY VALUE AND EACH ONE HAS A NON-ZERO SIBLING, because
#  a row that only ever wants "false" cannot tell ANSWERED-BY-VALUE from
#  ANSWERED-BY-NOTHING -- the two look identical from outside. AP-5 pairs aFalse
#  with aTrue; AP-6 pairs an empty list with a 3-member one.
#
#  ⚠ AND AP-5b IS PINNED AT A DEFECT ON PURPOSE (H7's other half): `if !aFalse;`
#  reads false when aFalse holds 0, which is wrong. It was measured false on BOTH
#  arms of bareIfTruth's own control, so it did not move and is not this ruling's
#  doing. Pinned wrong with a sentence rather than left uncovered, so the day it
#  changes -- in either direction -- the fleet says so.
run1 andProbe "$T/apr"; check "andProbe runs (bareIfTruth driver)" 0 $?
sentinel "andProbe sentinel (no truncation)" "$T/apr" "AP SENTINEL"
for _r in "AP-4  a 0-holding conjunction result|and if andOut; reads it false" \
          "AP-5  if aFalse; on a 0-holding field|if aFalse; -> false" \
          "AP-5s anti-vacuity sibling: if aTrue;|if aTrue;  -> TRUE" \
          "AP-6  if length; on an EMPTY list|if length; on an EMPTY list -> false" \
          "AP-6s anti-vacuity sibling: 3 members|if length; on a 3-MEMBER list -> TRUE"; do
    _lbl=${_r%%|*}; _want=${_r##*|}
    if grep -qF "$_want" "$T/apr"; then
        echo "  ok    andProbe $_lbl -- PINNED BY VALUE"; green=$((green+1))
    else
        echo "  FAIL  andProbe $_lbl -- MOVED. bareIfTruth is the ruling; aCTionIF"
        echo "        must answer by truthOf (absent false, numeric by value, else"
        echo "        true by presence). Do not re-pin to silence it."; fail=1
    fi
done
#  ⚠ GRADUATED 2026-09-10, and the sentence is that `!` NOW ANSWERS BY truthOf.
#  This row was pinned at a PRE-EXISTING DEFECT and its own failure message asked for
#  exactly this re-pin. opNOT read `!contents()` -- the PRESENCE question -- so `!0`
#  came back false, because a node holding zero HAS contents. It now reads
#  `!truthOf(result)`, which is the layered contract this file already governs for the
#  word forms: absent is false, a numeric node answers BY ITS VALUE, a node with no
#  numeric value is true by presence. So `if !aFalse;` reads TRUE, which is what a
#  0-holding field should give.
#  ⚠ THE GAP THE truthOf HEADER NAMED IS NOW HALF CLOSED, and the half that remains is
#  named rather than left to be rediscovered: that header records `if <field>` and
#  `<field> AND ...` disagreeing in the shipping language, and says closing it is a
#  separate ruling. `!` has crossed to the operator side; bare `if aFalse;` (AP-5) has
#  NOT and is still pinned reading TRUE. Two spellings, one contract, one still owed.
if grep -qF "if !aFalse; -> TRUE" "$T/apr"; then
    echo "  ok    andProbe AP-5b if !aFalse; -> TRUE -- ! answers by truthOf (graduated)"; green=$((green+1))
else
    echo "  FAIL  andProbe AP-5b if !aFalse; MOVED -- it was graduated to TRUE on 2026-09-10"
    echo "        when opNOT stopped asking !contents() and started asking !truthOf."
    echo "        Reading \`false\` again means opNOT went back to the presence question."; fail=1
fi
#  AP-5c -- AP-5b's NON-ZERO SIBLING (H4: a row that wants TRUE from `!` is paired with one that wants false).
#  Carried from stash@{1}'s testNot (bytecode-era unary WIP, `if !righty;` with righty 13 -> else) before the
#  stash was dropped, 2026-10-04 (R6). H7, measured: opNOT made to return trueResult always -> `if !aTrue;`
#  reads TRUE, this row red, AP-5b still green; restored md5-identical.
if grep -qF "if !aTrue;  -> false" "$T/apr"; then
    echo "  ok    andProbe AP-5c if !aTrue; -> false -- ! on a non-zero field"; green=$((green+1))
else
    echo "  FAIL  andProbe AP-5c if !aTrue; MOVED -- ! on a 1-holding field must read false"; fail=1
fi

run1 sentinelT "$T/snt"; check "sentinelT runs" 0 $?
sentinel "sentinelT sentinel (no truncation)" "$T/snt" "SENTINELT SENTINEL"
if grep -qF "ST-1 caller read       = 111" "$T/snt"; then
    echo "  ok    sentinelT ST-1 opAddPointer: an armed statement STORES NOTHING (111 stands)"; green=$((green+1))
else
    echo "  FAIL  sentinelT ST-1 caller read moved -- the store ruling broke -- a refused rhs is blanking its target again"; fail=1
fi
if grep -qF "ST-1 statement after   = 0" "$T/snt"; then
    echo "  ok    sentinelT ST-1 the statement after the refusal did NOT run"; green=$((green+1))
else
    echo "  FAIL  sentinelT ST-1 the statement after the refusal RAN -- not terminal"; fail=1
fi
#  ST-2 opRem returned `tempField`, which at the refusal point HAS NO DATA -- so
#  the caller got a field that looks like an answer and reads back as its own tag.
if grep -qF "ST-2 caller read       = 222" "$T/snt"; then
    echo "  ok    sentinelT ST-2 opRem: the caller keeps 222 -- no dataless tempField handed back"; green=$((green+1))
else
    echo "  FAIL  sentinelT ST-2 opRem is handing back a value again, or the store ruling broke"; fail=1
fi
if grep -qF "ST-2 statement after   = 0" "$T/snt"; then
    echo "  ok    sentinelT ST-2 the statement after the refusal did NOT run"; green=$((green+1))
else
    echo "  FAIL  sentinelT ST-2 the statement after the refusal RAN -- not terminal"; fail=1
fi
#  ⚠ ST-3 IS THE STAR RULING AND IT PULLS THE OTHER WAY FROM ST-1 AND ST-2.
#  `*x` on a field holding no group yields the TESTABLE NOTHING and does NOT
#  refuse: refusal is for CATEGORY errors, and asking a field what it holds is a
#  legitimate question with a legitimate empty answer. So `if *x` takes its else
#  arm and THE ACTIVATION CARRIES ON -- the opposite of every other row here,
#  which is why both halves are asserted.
if grep -qF "ST-3 if *x else arm    = 2" "$T/snt"; then
    echo "  ok    sentinelT ST-3 \`*x\` on an empty holder yields NULL -- the else arm ran"; green=$((green+1))
else
    echo "  FAIL  sentinelT ST-3 \`*x\` on an empty holder did not take the else arm"; fail=1
fi
if grep -qF "ST-3 statement after   = 1" "$T/snt"; then
    echo "  ok    sentinelT ST-3 the activation was NOT ended -- a star is not a refusal"; green=$((green+1))
else
    echo "  FAIL  sentinelT ST-3 a star ENDED the activation -- the star ruling regressed"; fail=1
fi

#  ============================================================================
#  ⚠ THE `ERROR` CENSUS -- Tony's ruling 2026-09-05, part of B.
#  A refusal now speaks through refuse(), which prints REFUSED. So the word
#  ERROR belongs at NO refusal site: the routed ones cannot say it, and the
#  PLANNER family never should have, because a planner refusing a rule it cannot
#  plan is a NORMAL ANSWER ITS CALLER HANDLES rather than a failure.
#
#  ⚠ THE PLANNER ROW IS PINNED AT ZERO AND IS THE ONE THAT MATTERS. genParse's
#  odometer is 46 refusals of 64 rules, RED BY DESIGN, all in ONE walk. Calling
#  those ERROR is what made "route the remaining 92" look reasonable, and
#  routing them would have armed on the first unplannable rule and destroyed the
#  odometer. The word is the guard against repeating that reading.
#
#  The TOTAL is a RATCHET, not a pin: it may only fall as B routes the
#  candidate-TERMINAL bucket. Asserted BY VALUE (H4), never by absence.
plannerErr=$(python3 -c "
import re
chain=['Commands.rtn','GroupActions.rtn','ruleActions.rtn','Debug.rtn','Instruct.rtn','jitEmitters.rtn','genParse.rtn','Generate.rtn']
P={'planRule','planTerm','emitPlan','emitLeaf','emitMany','genKant','kantLeaf','kantDoor','activateAll','activateBody','compileStored','storeBody','actK','setParseMethod','parseRuleMethod','parseTermCount'}
f_=re.compile(r'^extern\s+[A-Za-z_][A-Za-z0-9_ *]*\s+\**([A-Za-z_][A-Za-z0-9_]*)\s*\(')
n=0
for f in chain:
    cur=''
    for l in open(f,errors='ignore'):
        m=f_.match(l)
        if m: cur=m.group(1)
        if cur in P and 'ERROR' in l and ('cerr' in l or 'fprintf' in l): n+=1
print(n)")
totalErr=$(python3 -c "
chain=['Commands.rtn','GroupActions.rtn','ruleActions.rtn','Debug.rtn','Instruct.rtn','jitEmitters.rtn','genParse.rtn','Generate.rtn']
print(sum(1 for f in chain for l in open(f,errors='ignore') if ('cerr' in l or 'fprintf' in l) and 'ERROR' in l))")
if [ "$plannerErr" = 0 ]; then
    echo "  ok    ERROR census: ZERO planner sites say ERROR -- PINNED AT ZERO"; green=$((green+1))
else
    echo "  FAIL  ERROR census: $plannerErr planner site(s) say ERROR. A planner refusing a rule"
    echo "        it cannot plan is a NORMAL ANSWER its caller handles, not a failure --"
    echo "        and calling it ERROR is what makes routing it look reasonable."; fail=1
fi
if [ "$totalErr" -le 23 ]; then
    echo "  ok    ERROR census ratchet: $totalErr of 23 remain (falls as B routes; may not rise)"; green=$((green+1))
else
    echo "  FAIL  ERROR census ratchet ROSE to $totalErr, was 23. A new refusal site should"
    echo "        speak through refuse(), which prints REFUSED and never ERROR."; fail=1
fi

#  ============================================================================
#  ⚠ groups.ext MIRROR ARITY -- A DRIFT THAT tok CANNOT SEE, BY DESIGN.
#  Added 2026-09-05, Tony's explanation + Clay's ruling, after two instances.
#
#  TONY: "tok does not worry about parameters -- it finds jitInlinePop by name
#  and is satisfied." So a groups.ext line is a ROUTING declaration -- which
#  external <Header>.h block, therefore which #include tok emits -- and NOT a
#  signature contract. The parameter list is documentation the toolchain never
#  checks: tok reads the name, and the C++ compiler only ever sees the REAL
#  prototype, because the whole .rtn chain is one TU with GroupRules.h in scope.
#  MEASURED THE SAME DAY: correcting jitInlinePop's mirror and running a full
#  bare tokall produced ZERO codegen change. That byte-identity IS the proof.
#
#  ⚠ WHICH MAKES IT SILENT BY CONSTRUCTION, and puts it in bear-trap #45's
#  family: a name that resolves but means less than it reads. Nothing in any
#  build, canary or fleet row could ever have caught either instance -- the
#  extern canary read 350 throughout both.
#
#  Two found, two fixed: jitInlinePop (mirrored 0, real 1) and opDivEQ (mirrored
#  1, real 2 -- its own siblings opPlusEQ/opMinusEQ were already right).
#  ⚠ WHY A ROW AND NOT A LINT: the census IS the lint and costs nothing here. A
#  separate script would be a second population for one subject.
#  Compared by ARITY, not by type text: the mirror writes `GroupItem` where the
#  header writes `GroupItem *`, and that difference is not drift.
mirrordrift=$(python3 -c "
import os,re,glob
ext=os.path.expanduser('~/Dropbox/data/InProcess/Include/groups.ext')
mirror={}
for line in open(ext):
    m=re.match(r'\s*extern\s+[A-Za-z_][A-Za-z0-9_]*\s+([A-Za-z_][A-Za-z0-9_]*)\s*\((.*?)\)\s*;',line)
    if m:
        a=m.group(2).strip()
        mirror[m.group(1)]=0 if a=='' else len([x for x in a.split(',') if x.strip()])
real={}
for h in glob.glob('*.h'):
    for line in open(h,errors='ignore'):
        m=re.match(r'extern\s+.C.\s+[A-Za-z_][A-Za-z0-9_ *]*?\s*\*?\s*([A-Za-z_][A-Za-z0-9_]*)\s*\((.*?)\)\s*;',line)
        if m:
            a=m.group(2).strip()
            real[m.group(1)]=0 if a in ('','void') else len([x for x in a.split(',') if x.strip()])
both=set(mirror)&set(real)
d=[k for k in sorted(both) if mirror[k]!=real[k]]
print('%d %d %s' % (len(d), len(both), ' '.join(d)))
")
mdn=$(echo "$mirrordrift" | cut -d' ' -f1)
mdcmp=$(echo "$mirrordrift" | cut -d' ' -f2)
mdnames=$(echo "$mirrordrift" | cut -d' ' -f3-)
#  ⚠ ANTI-VACUITY: the comparable count must be large, or a regex that matched
#  nothing would report zero drift and read as green (H4's other half).
if [ "$mdcmp" -lt 250 ]; then
    echo "  FAIL  groups.ext mirror census compared only $mdcmp names -- the census is broken, not the mirrors"; fail=1
elif [ "$mdn" = 0 ]; then
    echo "  ok    groups.ext mirror arity: 0 drift over $mdcmp comparable names -- PINNED AT ZERO"; green=$((green+1))
else
    echo "  FAIL  groups.ext mirror arity: $mdn of $mdcmp drift -- $mdnames"
    echo "        tok resolves by NAME, so nothing else in the fleet can see this."
    fail=1
fi

#  Censused 2026-09-03 (SEQ 149 recon): the set is EMPTY. This row keeps it so.
#  ⚠ THE CHECK STRIPS CHARACTER CLASSES FIRST, and that is not a detail: `_` and
#  `{` are ordinary MEMBERS of two character sets in this grammar (modifySet and
#  Modifier, lines 30 and 60), so a plain regex reads them as modifiers and the
#  row fails on two false positives. A modifier is what follows the term body,
#  never what sits inside [ ].
unguarded=$(python3 -c "
import re,sys
n=0
for l in open('"$(ip grammar)"'):
    if l.lstrip().startswith('//'): continue
    b=re.sub(r'\[[^]]*\]','',l)          # drop character classes
    for m in re.finditer(r'[A-Za-z_][A-Za-z0-9_]*\??=\S+', b):
        t=m.group(0)
        if ('?' in t or '*' in t) and ('_' in t.split('=',1)[1] or '{' in t.split('=',1)[1]): n+=1
print(n)")
if [ "$unguarded" = "0" ]; then
    echo "  ok    no optional labelled term is unguarded -- PINNED AT ZERO (presence tests hold)"; green=$((green+1))
else
    echo "  FAIL  $unguarded optional labelled term(s) carry _ or { and are therefore UNGUARDED."
    echo "        checkInput will mint their label even when they do not match, so every"
    echo "        presence test on them inverts -- aCTionFOR's reversE would send every for"
    echo "        loop backwards. Give the term a guard, or stop presence-testing its label."; fail=1
fi

#  ---------------------------------------------------------------------------
#  A4 -- THE isContinue CENSUS. SEQ 152, from SEQ 151's finding.
#
#  ⚠ THERE ARE THREE IDENTICAL GUARD BODIES, NOT TWO, and the third is why this
#  is pinned. aCTionDO, aCTionFOR and aCTionWhilE each carry the same seven
#  lines (md5-identical with comments stripped). A comment on two of them read
#  "SITE-SPECIFIC READ, not a paste", which was true about the RATIONALE and
#  false about the code -- and reading it as a barrier is what kept aCTionWhilE's
#  copy unnoticed by two separate passes, because it was never named as part of
#  "the pair". A count is the only thing that would have said so.
#  The guard is NOT extractable: its arms are continue/return/break over the
#  CALLER'S loop, so a callee cannot carry them. So the three copies are
#  permanent, and what this row protects is that a fourth does not appear
#  unnoticed, and that one of the three does not quietly go missing.
#  RE-AIMED 2026-09-26 (P4, SEQ 194): the kind moved from the isBranch stamp to the ruler
#  slot, so the arm is spelled `if branchKind == 2 {` and the setter `branchKind  = 2;`.
#  Same question, same 3 and 1; only the spelling the count reads moved.
cont=$(grep -c "^ *if branchKind == 2 {" ruleActions.rtn | tr -d " ")
setr=$(grep -c "branchKind  = 2;" ruleActions.rtn | tr -d " ")
if [ "$cont" = "3" ] && [ "$setr" = "1" ]; then
    echo "  ok    continue guard (branchKind == 2): 3 guard arms, 1 setter -- PINNED BY VALUE"; green=$((green+1))
else
    echo "  FAIL  continue-guard census moved: $cont guard arms (want 3), $setr setter (want 1)."
    echo "        A fourth arm is a fourth copy of a body that cannot be extracted -- give it"
    echo "        the ruleActions.trailingContinueGuard pointer. A missing arm is a loop form"
    echo "        that no longer consumes its trailing continue; "$(ip trailingContinueT)""
    echo "        covers all three and will say which."; fail=1
fi

#  ---------------------------------------------------------------------------
#  A9 -- THE `||` TRUTH TABLE AND ITS SHORT-CIRCUIT. Banked 2026-09-10, and it is
#  banked because a REAL `||` REGRESSION WAS INVISIBLE TO THIS FLEET.
#
#  ⚠ WHAT HAPPENED. A try at giving `||` the tier-3 short-circuit binding made
#  `true || false` read FALSE. incant/orProbe caught it in one line; THE FLEET DID NOT
#  MOVE AT ALL -- 261 green before and after -- because no row read orProbe's operator
#  table. The change was reverted, and this row exists so the next try cannot be silent.
#
#  ⚠ IT PINS BOTH HALVES, and they are different questions. The TABLE is what `||`
#  ANSWERS; the SHORT-CIRCUIT row is what it EVALUATES. The measured state on
#  2026-09-10 is that the table is correct and the short-circuit is NOT -- `OR` does not
#  evaluate its right operand when the left decides, and `||` does. THAT ROW IS PINNED
#  AT THE DEFECT ON PURPOSE, the way andProbe's AP-5b was: it is a known gap with a
#  ruling owed, and pinning it means the day it closes, the fleet says so.
run2 orProbe "$T/orp.o" "$T/orp.e"; check "orProbe runs" 0 $?
_orfail=0
for _r in "true  || false -> TRUE" "false || false -> false" "false || true  -> TRUE"; do
    grep -qF "$_r" "$T/orp.o" || _orfail=1
done
if [ "$_orfail" = 0 ]; then
    echo "  ok    orProbe: the || truth table holds (T|F, F|F, F|T) -- PINNED BY VALUE"; green=$((green+1))
else
    echo "  FAIL  orProbe: the || TRUTH TABLE moved. This is the row that a short-circuit"
    echo "        change breaks first -- \`true || false\` reading false is the measured"
    echo "        signature of the tier-3 binding being given to the symbol form."
    grep -E '\-> ' "$T/orp.o" | sed 's/^/          actual:   /'; fail=1
fi
#  ⚠ GRADUATED 2026-09-10, AND IT MOVED HOUSE. The row above pinned `||` AT THE DEFECT
#  and asked, in its own failure text, to be re-pinned when the gap closed. IT HAS CLOSED
#  -- two spelling lists became registrations -- so the pin does not merely flip, it moves
#  to incant/shortCircuitT, which COUNTS FIRES IN PAIRS. orProbe cannot host it: it has a
#  single loudZero case, so post-fix its marker count is 0 with NO NON-ZERO SIBLING, and a
#  lone zero is what a right arm that never ran at all would also print. The table row
#  above stays here; the evaluation rows go where they can be paired.
run2 shortCircuitT "$T/sq.o" "$T/sq.e"; check "shortCircuitT runs" 0 $?
sentinel "shortCircuitT sentinel (no truncation)" "$T/sq.o" "SHORTCIRCUIT SENTINEL"
_sqfail=0
#  ⚠ FOUR ROWS SINCE THE WORD FORMS RETIRED. The AND/OR rows went when `AND` and `OR`
#  left incant/setup: the 2c scrub respelled their operators and left their labels, so
#  they printed "AND" while testing `&&` -- green, duplicated, and lying.
for _r in "SC-5 false &&  loud  fires =  0" "SC-6 true  &&  loud  fires =  1" \
          "SC-7 true  ||  loud  fires =  0" "SC-8 false ||  loud  fires =  1"; do
    grep -qF "$_r" "$T/sq.e" || _sqfail=1
done
if [ "$_sqfail" = 0 ]; then
    echo "  ok    short-circuit: && and || skip and evaluate correctly, in pairs -- PINNED BY VALUE"; green=$((green+1))
else
    echo "  FAIL  the short-circuit table moved:"
    grep "^SC-" "$T/sq.e" | sed 's/^/          actual:   /'
    echo "          Each row is paired: the 0 rows are the SKIP, the 1 rows are their"
    echo "          non-zero siblings. SC-7 going to 1 means \`||\` stopped short-circuiting --"
    echo "          check that \`shortCircuit\` and \`isOR\` are still on '||' in "$(ip setup)";"
    echo "          BOTH are needed, one for the tier-3 binding and one for the skip direction."; fail=1
fi

#  ---------------------------------------------------------------------------
#  A8 -- THE DOT'S RIGHT OPERAND IS A NAME, NEVER A VALUE. Landed 2026-09-10.
#
#  BEFORE IT, `A.B` on a member name read 0. The right operand arrived RESOLVED, and a
#  resolved node WITH DATA returns its DATA from .text (bear-trap #26), so the lookup
#  key was the member's whole contents instead of its name -- `DesignDocs.TokFiles`
#  looked up TokFiles' entire description paragraph and missed. handleDot now hands
#  opDot a fresh DATA-LESS node carrying the name as its tag: #26 working deliberately
#  instead of by accident.
#
#  ⚠ THE FOUR ROWS ARE NOT SEPARABLE. DN-1 is the capability. DN-2 is the MISS and it
#  must stay EMPTY -- a fix that minted a node for every right-hand name would pass DN-1
#  and be wrong. DN-3/DN-4 are the ACCESSOR EXEMPTION, and they are a PAIR because DN-3
#  wants 0 and a DEAD accessor reads 0 too: DN-4 writes the flag and wants 1, so only a
#  live accessor produces both. DN-0 is the anti-vacuity control on the walk itself.
#
#  ⚠ WHY THE EXEMPTION EXISTS AT ALL: a groupFields entry is selected by REGISTRY
#  MEMBERSHIP, and re-minting strips the registry -- which would take the WHOLE accessor
#  family off its road. Measured the expensive way on the first cut of this change, which
#  left the operand unwrapped instead and sent `ANYtoken` to opDot as the key: FC-3,
#  cursorRead and the unary buy row all moved at once.
run2 dotNameT "$T/dn.o" "$T/dn.e"; check "dotNameT runs" 0 $?
sentinel "dotNameT sentinel (no truncation)" "$T/dn.o" "DOTNAME SENTINEL"
if grep -q "DN-0 control  dnBag.listLengtH        =  2 " "$T/dn.e" \
   && grep -q "DN-1 member   dnBag.dnKid       taG   =  dnKid " "$T/dn.e" \
   && grep -q "DN-2 miss     dnBag.zzNoSuchMember    =  0 " "$T/dn.e" \
   && grep -q "DN-3 accessor dnBag.noPrinT  BEFORE   =  0 " "$T/dn.e" \
   && grep -q "DN-4 accessor dnBag.noPrinT  AFTER    =  1 " "$T/dn.e"; then
    echo "  ok    dot right-operand is a NAME: member resolves, miss stays empty, accessor road live -- PINNED BY VALUE"; green=$((green+1))
else
    echo "  FAIL  the dot's right-operand rows moved:"
    grep "^DN-" "$T/dn.e" | sed 's/^/          actual:   /'
    echo "          expected: DN-0 2, DN-1 dnKid, DN-2 0, DN-3 0, DN-4 1."
    echo "          DN-1 falling back to 0 means the operand is being EVALUATED again."
    echo "          DN-4 falling to 0 means the accessor exemption was lost -- a re-minted"
    echo "          groupFields entry loses its registry and the whole accessor family goes dark."; fail=1
fi

#  ---------------------------------------------------------------------------
#  A7 -- THE UNARY CLASS SPLIT, the BUY ROW for a try-and-buy ruling. 2026-09-10.
#
#  THE RULING: a prefix unary is ACCESS class, binding to the PRIMARY before the
#  postfix chain, or VALUE class, binding to the chain's RESULT. `*A.B` is `(*A).B`;
#  `!A.B` is `!(A.B)`. The class is a REGISTRATION -- `accessClass` on the operator
#  in incant/setup -- and the dispatch asks one predicate, so there is no list in the
#  action and adding a class member is an edit to setup.
#
#  ⚠ THE PAIR UC-1/UC-2 IS THE WHOLE ASSERTION AND NEITHER ROW STANDS ALONE. `ucH` is
#  a holder over a three-member bag: reading THROUGH it gives the holder's own length,
#  dereferencing FIRST gives the bag's. So UC-1 wants 3 and UC-2 wants 0, and the two
#  differing is what says the star bound to the primary. H7 control run: deleting
#  `accessClass` from the registration takes UC-1 from 3 to 0 -- it collapses onto UC-2
#  and the two become indistinguishable, which is exactly the failure the pair exists
#  to catch. The registration is load-bearing, not decoration.
#
#  ⚠ UC-0 IS THE ANTI-VACUITY CONTROL. A run that read nothing would print 0 for both
#  UC-1 and UC-2; UC-0 at 3 says the bag really does have three members.
run2 unaryClassT "$T/uc.o" "$T/uc.e"; check "unaryClassT runs" 0 $?
sentinel "unaryClassT sentinel (no truncation)" "$T/uc.o" "UNARYCLASS SENTINEL"
if grep -q "UC-0 control  ucBag.listLengtH  bare  =  3 " "$T/uc.e" \
   && grep -q "UC-1 access   \*ucH.listLengtH         =  3 " "$T/uc.e" \
   && grep -q "UC-2 holder    ucH.listLengtH         =  0 " "$T/uc.e"; then
    echo "  ok    unary class: deref binds to the PRIMARY (3), the bare read to the holder (0) -- PINNED BY VALUE"; green=$((green+1))
else
    echo "  FAIL  unary class split moved:"
    grep "^UC-" "$T/uc.e" | sed 's/^/          actual:   /'
    echo "          expected: UC-0 = 3, UC-1 = 3, UC-2 = 0."
    echo "          UC-1 falling to 0 means the star stopped binding to the primary -- check that"
    echo "          \`accessClass\` is still on '*' in "$(ip setup)"; the predicate is presence-based"
    echo "          and a missing registration silently demotes the star to value class."; fail=1
fi

#  ---------------------------------------------------------------------------
#  A6 -- HOW A MEMBER'S TAG IS READ FROM INSIDE AN ITERATE BODY. 2026-09-10,
#  stroke 6b's PRE-MEASURE, banked as a row rather than as prose.
#
#  ⚠ WHAT IT PROTECTS, and it is a RULING'S PRECONDITION rather than a defect.
#  The `.`-is-binary ruling retires the leading/bare accessor form and says a
#  collision between a bare name and a member is spelled explicitly, `btCur.taG`.
#  MEASURED BEFORE ANY OF THAT IS BUILT, two arms, because a ruling that retires
#  the working spelling in favour of a broken one is a ruling that goes dark:
#
#      ARM A, no collision      bare taG -> crAlpha / crBeta   CORRECT
#                               crCur.taG -> `crCur`           THE CURSOR, not the member
#      ARM B, a field named taG bare taG -> 0
#      declared in the define   crCur.taG -> 1
#
#  So TODAY the bare form is the one that works, the explicit form the ruling
#  names as the escape hatch reads the CURSOR (bear-trap #35's chained-read
#  family), and a declared same-named field shadows BOTH. Two independent
#  fixtures agree on the explicit form: incant/attic/branchTagTruth's table has
#  `if btCur.taG eq "return"` at 3 of 3 and `*btCur.taG == "return"` at 0.
#
#  ⚠ BOTH ARMS ARE REQUIRED. A alone cannot see the shadowing; B alone cannot
#  show that bare is the working spelling when nothing shadows it. Each carries
#  its own walked-count control at 2, so a row that read nothing cannot pass.
run2 cursorReadT "$T/cra.o" "$T/cra.e"; check "cursorReadT runs" 0 $?
sentinel "cursorReadT sentinel (no truncation)" "$T/cra.o" "CURSORREAD SENTINEL"
if grep -q "CR-A 1 bare= crAlpha explicit= crCur" "$T/cra.e" && grep -q "CR-A walked =  2 " "$T/cra.e"; then
    echo "  ok    cursorRead A: bare reads the MEMBER, explicit reads the CURSOR -- PINNED BY VALUE"; green=$((green+1))
else
    echo "  FAIL  cursorRead A moved -- the two spellings no longer read what they read on 2026-09-10:"
    grep "^CR-A" "$T/cra.e" | sed 's/^/          actual:   /'
    echo "          expected: CR-A 1 bare= crAlpha explicit= crCur   (and walked = 2)"
    echo "          If \`explicit\` now reads the member, the .-is-binary ruling's escape"
    echo "          hatch has started working and this row is a RE-PIN owed a sentence."; fail=1
fi
run2 cursorReadTb "$T/crb.o" "$T/crb.e"; check "cursorReadTb runs" 0 $?
sentinel "cursorReadTb sentinel (no truncation)" "$T/crb.o" "CURSORREADB SENTINEL"
#  RE-PINNED 2026-10-29 (Tony, SEQ 458 R2): the fixture's field taG="ENCLOSING" is respelled crTag. On trunk that define was
#  a capture -- it wrote ENCLOSING into GroupFields' taG accessor entry -- and the arm's subject is the bare accessor read. With
#  no field borrowing the name, the bare read takes each member's tag and the explicit crCur.taG the cursor's own, as arm A.
if grep -q "CR-B 1 bare= crAlpha explicit= crCur" "$T/crb.e" && grep -q "CR-B 2 bare= crBeta explicit= crCur" "$T/crb.e" && grep -q "CR-B walked =  2 " "$T/crb.e"; then
    echo "  ok    cursorRead B: a declared field that borrows no accessor name leaves the bare read on the member -- PINNED BY VALUE"; green=$((green+1))
else
    echo "  FAIL  cursorRead B moved:"
    grep "^CR-B" "$T/crb.e" | sed 's/^/          actual:   /'
    echo "          expected: CR-B 1 bare= crAlpha explicit= crCur, CR-B 2 bare= crBeta explicit= crCur   (and walked = 2)"; fail=1
fi

#  ---------------------------------------------------------------------------
#  A5 -- aCTionBrancH's TWO JIT ARMS BOTH DISCRIMINATE BY CONTENT. 2026-09-10.
#  This is the coverage incant/fixits/branchTagTruth carried out with it when it
#  retired; the citizen is in incant/attic/ and this row is where BT-3 now lives.
#
#  WHAT IT PROTECTS. The arm used to read `or BrancheS.tag {` -- a bare presence
#  test on a char*, which is non-null for every tag -- so break fell into the
#  RETURN emitter and the jitDegrade below it was unreachable for anything at all.
#  ⚠ AND THE READING THAT SETTLED IT WAS THE GENERATED .mm, NOT THE SOURCE: the
#  surviving 'c' arm looked equally suspect, because tok's `==` is numeric and
#  `.tag` is a char*. It is NOT broken -- tok renders `BrancheS.tag == 'c'` as
#  `*BrancheS->groupBody->tag == 'c'`, a real first-character compare. So the fix
#  owed ONE arm, not both, and reading the source alone would have owed two.
#
#  ⚠ H4-SHAPED ON PURPOSE. It counts a PRESENT construct rather than asserting the
#  absence of a bad one: a presence test cannot pass by someone deleting the line,
#  because deleting it drops the count. Both arms are in ONE grep so that reverting
#  either is visible.
arms=$(grep -c "\*BrancheS->groupBody->tag == " GroupRules.mm | tr -d " ")
if [ "$arms" = "2" ]; then
    echo "  ok    aCTionBrancH: $arms jit arms discriminate by content -- PINNED BY VALUE"; green=$((green+1))
else
    echo "  FAIL  aCTionBrancH content-test arms = $arms, want 2."
    echo "        One arm has gone back to a bare presence test on the tag. \`or BrancheS.tag {\`"
    echo "        is true for EVERY tag, so break walks into the return emitter and the"
    echo "        jitDegrade below becomes unreachable. Spell it \`BrancheS.tag == 'r'\`;"
    echo "        tok renders that as a first-character compare, same as the 'c' arm."; fail=1
fi

#  ---------------------------------------------------------------------------
#  THE ITERATE DRIFT ROW, SEQ 148. The modifier now precedes `on`:
#  the modifier keyword goes BEFORE `on`, never after the source.
#  The old form does not fail -- it PARSES, binds the source, and leaves the
#  modifier behind as a stray statement, so the walk silently loses its filter.
#  A fixture written the old way therefore goes GREEN on a wrong population, or
#  hangs, and NOTHING in the fleet can see it: there is no row for a filter that
#  quietly stopped filtering. Hence a text pin at zero.
#
#  ⚠ REPO-WIDE, NOT `incant/`, AND THAT SCOPE IS THE WHOLE VALUE OF THIS ROW.
#  The SEQ 148 respell was written against `incant/` and MISSED FOUR LIVE
#  HARNESS FIXTURES IN `genLadder/` -- countPopulation, odoPopulation,
#  breakSpecimen, breakFire. They unfiltered two census walks and moved three
#  pinned counts by +15 and +19, which read exactly like a grammar disaster and
#  was a scope error in the sweep. A drift row scoped to the same directory the
#  sweep used would have gone green through all of it.
#  docs/, ipc/ and .trace files are excluded because they are PROSE and dated
#  records: the old form appears there as quotation and rewriting it would
#  falsify the record.
#  IncantForms/ is excluded because it is Tony's, and its live count is
#  reported in the seal rather than swept.
drift=$(grep -rn "iterate  *[A-Za-z_][A-Za-z0-9_]*  *on  *[A-Za-z_][A-Za-z0-9_]*  *\(attributes\|members\) *;" . 2>/dev/null \
        | grep -v "^\./docs/" | grep -v "^\./\.git/" | grep -v "^\./ipc/" | grep -v "^\./IncantForms/" | grep -v "^\./BeforeSave/" | grep -v "^\./Aside/" | grep -v "^\./BackupIncant/" | wc -l | tr -d " ")
if [ "$drift" = "0" ]; then
    echo "  ok    iterate drift: zero old-form \`on X attributes;\` sites -- PINNED AT ZERO"; green=$((green+1))
else
    echo "  FAIL  iterate drift: $drift site(s) still write the OLD form \`on X attributes;\`."
    echo "        That form still PARSES -- it binds the source and drops the modifier as a"
    echo "        stray statement -- so the walk silently loses its filter and the fixture"
    echo "        goes green on the wrong population. Respell to \`attributes on X;\`:"
    grep -rn "iterate  *[A-Za-z_][A-Za-z0-9_]*  *on  *[A-Za-z_][A-Za-z0-9_]*  *\(attributes\|members\) *;" . 2>/dev/null \
        | grep -v "^\./docs/" | grep -v "^\./\.git/" | grep -v "^\./ipc/" | grep -v "^\./IncantForms/" | grep -v "^\./BeforeSave/" | grep -v "^\./Aside/" | grep -v "^\./BackupIncant/" | sed "s|^|          |"
    fail=1
fi

#  ---------------------------------------------------------------------------
#  A REFUSED ITERATE MUST REFUSE AND RETURN, NOT RUN AWAY. Added 2026-09-03,
#  SEQ 147 item 0, and it is a CERTIFICATION of standing behaviour rather than
#  a regression test for a repair -- the mechanism was measured correct on main
#  and nothing was changed.
#
#  WHY IT EARNED A ROW ANYWAY. Nothing in the fleet covered it, and the poison
#  aCTionIterate writes on refusal is the only thing between a refused iterate
#  and an unbounded loop: the advance on a non-iterator sets a count to one and
#  increments it forever, and every value it yields is true. Measured at over
#  eleven million iterations in fifteen seconds, with no output to be
#  suspicious of. SEQ 146 showed the poison is one wrong operand away from
#  landing on the parse wrapper instead of the cursor, at which point this
#  hangs -- so the behaviour is fragile as well as uncovered.
#
#  ⚠ THE NEGATIVE CONTROL WAS RUN, per rule H7, and it is why this row is a
#  certification and not a decoration. With the poison write removed from
#  aCTionIterate's refusal arm and the binary rebuilt, row R HANGS: exit 137
#  under the cap, 7,559,089 lines of the line that must never print. Restored,
#  it refuses and returns. This row fails when the mechanism is removed.
#
#  ⚠ THE TIMEOUT IS THE POINT, so read a cap here as the defect and never as a
#  slow machine. Every other row's cap is a safety net; this one's is the
#  assertion.
#
#  ROW W IS THE ANTI-VACUITY SIBLING AND IT ASSERTS BY NAME. Row R expects a
#  walk of length zero and a dead fixture would produce zero too. W walks a
#  real eight member group and the fleet greps its LAST member, because a walk
#  that stops early agrees with a walk that works about everything except how
#  far it got. Counting was tried first and abandoned on a measurement: an
#  undeclared counter incremented in an iterate body reads back zero while the
#  same walk demonstrably prints all eight members. Separate finding, reported;
#  this row does not depend on it.
run1 iterRefuseT "$T/irf";   check "iterRefuseT runs (a refused iterate returns)" 0 $?
sentinel "iterRefuseT sentinel" "$T/irf" "ITERREFUSET SENTINEL"
#  ⚠ RE-PINNED 2026-09-05 to refuse()'s uniform line.
if grep -q "^REFUSED irLeaf -- iterate: the source has no list" "$T/irf"; then
    echo "  ok    refused iterate ANNOUNCES BY NAME -- PINNED BY TEXT (H4)"; green=$((green+1))
else
    echo "  FAIL  the refusal line is GONE. Either the refusal stopped naming its"
    echo "        source, or the iterate stopped refusing a listless leaf. An"
    echo "        absence here is not 'nothing went wrong' -- it is the only"
    echo "        warning a refused iterate ever gives."; fail=1
fi
#  ⚠⚠ THIS ROW IS INVERTED, 2026-09-05, AND THE INVERSION IS THE RULING LANDING.
#  It used to assert `R ok` -- the statement AFTER the refused loop -- was
#  REACHED, because the old law was "a refusal announces and the action carries
#  on". Tony ruled the opposite on f31's 2,808,029 lines: A REFUSAL ENDS THE
#  ACTIVATION THAT RAISED IT. So the statement after a refused loop MUST NOT
#  RUN, and `R ok` must now be ABSENT.
#  ⚠ AN ABSENCE CANNOT STAND ALONE (H4), so it is paired with the SENTINEL: the
#  run must have reached its foot. Sentinel present plus `R ok` absent means the
#  statement was SKIPPED; sentinel absent would mean the run died, which is a
#  different fact and is caught as a different row. Without the pairing this
#  would pass on any truncated run.
if grep -q "ITERREFUSET SENTINEL" "$T/irf" && ! grep -q "^R ok" "$T/irf"; then
    echo "  ok    refusal is TERMINAL: the statement after a refused loop did NOT run"; green=$((green+1))
elif ! grep -q "ITERREFUSET SENTINEL" "$T/irf"; then
    echo "  FAIL  iterRefuseT truncated -- the absence of R ok below asserts nothing"; fail=1
else
    echo "  FAIL  iterRefuseT row R -- \`R ok\` STILL PRINTS, so the statement after"
    echo "        a refused loop still runs. The refusal did not arm, or"
    echo "        aCTionBlocK is not checking the arm."; fail=1
fi
if grep -q "^R BAD" "$T/irf"; then
    echo "  FAIL  iterRefuseT row R -- the advance MOVED on a refused iterate."
    echo "        The cursor was not poisoned; the walk is running on a node that"
    echo "        has no list."; fail=1
else
    echo "  ok    refused iterate did not move the cursor"; green=$((green+1))
fi
if grep -q "^W member fifth" "$T/irf"; then
    echo "  ok    row W reached its LAST member -- row R's zero means refusal"; green=$((green+1))
else
    echo "  FAIL  iterRefuseT row W -- the walk did not reach 'fifth', so the"
    echo "        iterate machinery is dead or short and ROW R ASSERTS NOTHING."
    echo "        Fix this before reading row R at all."; fail=1
fi

#  ---------------------------------------------------------------------------
#  F-15 REGRESSION + THE PARTITION GUARD. Both landed 2026-08-18 with the guard
#  reorder in parse; ruling 3 makes the census a standing fleet check.
#
#  altShadowT is the F-15 control, graduated per H6. It poisons a members-shaped
#  rule with one noPrint attribute and asserts the alternation still matches. Its
#  row C is the vacuity guard: a poison that never landed would also let row B
#  pass, so the attribute is named back rather than assumed.
run1 altShadowT "$T/alt";    check "altShadowT runs (F-15 regression)" 0 $?
sentinel "altShadowT sentinel" "$T/alt" "ALTSHADOWT SENTINEL"
if grep -q "^B ok" "$T/alt"; then
    echo "  ok    F-15 stays closed: a poisoned alternation rule still parses"; green=$((green+1))
else
    echo "  FAIL  F-15 HAS RETURNED -- one noPrint attribute killed an alternation rule."
    echo "        The arm order in parse, or its !data gate, has moved. See fixIts F-15."; fail=1
fi
if grep -q "^C guard poisoned rule carries attribute" "$T/alt"; then
    echo "  ok    altShadowT vacuity guard: the poison demonstrably landed"; green=$((green+1))
else
    echo "  FAIL  altShadowT VACUITY: no attribute on the poisoned rule, so the row"
    echo "        above asserts nothing. The check passed by not testing anything."; fail=1
fi

#  ⚠ THE PARTITION GUARD ASSERTS A SET BY NAME, NOT A COUNT, AND THE SET IS NOW
#  EMPTY. Re-pinned 2026-08-19. It used to expect { BrancheS Operators } and its
#  own note said the row goes red "when it splits". It did not split -- the
#  CLASSIFIER was wrong about it. A bin or registry's data is DERIVED, not
#  authored: GroupItem::addGroup folds each member's first character into the set
#  at add-member time, one character per member, and nothing anywhere authors it.
#  So that datum is a cache of the membership, never a rule-level alternative to
#  it, and the two rules were reported as hybrids that were never written.
#  shadowCensus now exempts a container by the SAME `binTypE` test addGroup writes
#  under. Both rules moved -MD- -> -M--, the members-shaped population went 11 ->
#  13, and pick-one holds with NO exceptions for the first time.
#
#  ⚠ AN EMPTY EXPECTED SET IS AN ABSENCE CHECK UNLESS SOMETHING PROVES THE COLUMN
#  STILL WORKS (rule H4), and a D column that had gone inert would produce exactly
#  this empty set. So the data-only population is asserted non-zero on the row
#  below, beside the existing rows/members guards. All three must hold before the
#  emptiness means anything.
run1 shadowCensus "$T/sc";   check "shadowCensus runs (pick-one partition)" 0 $?
sentinel "shadowCensus sentinel" "$T/sc" "SHADOWCENSUS SENTINEL"
scrows=$(grep -c "^row " "$T/sc")
scmembers=$(grep "^row " "$T/sc" | awk '$3=="M"' | wc -l | tr -d " ")
scdata=$(grep "^row " "$T/sc" | awk '$4=="D"' | wc -l | tr -d " ")
schybrid=$(grep "^row " "$T/sc" | awk '$3=="M" && $4=="D" {print $NF}' | sort | tr "\n" " ")
#  Anti-vacuity: a census that walked nothing would report an empty hybrid set
#  and pass. Both populations are asserted non-zero first, so an inert walk is
#  a failure and not a clean bill of health.
if [ "$scrows" -gt 0 ] && [ "$scmembers" -gt 0 ] && [ "$scdata" -gt 0 ]; then
    echo "  ok    shadowCensus walked $scrows rules, $scmembers members-shaped, $scdata data-shaped (non-vacuous)"; green=$((green+1))
else
    echo "  FAIL  shadowCensus walked nothing, or a COLUMN went inert"
    echo "        ($scrows rows, $scmembers members-shaped, $scdata data-shaped)."
    echo "        The empty hybrid set below would be empty for that reason, not"
    echo "        because the population is clean."; fail=1
fi
#  ⚠ THE EMPTINESS CHECK CARRIES ITS OWN ROW-COUNT GUARD, and it is NOT a
#  duplicate of the non-vacuity row above. Measured 2026-09-04 (C-156 group 1):
#  under the flip the unstarred walk returned ZERO rows, so this row read
#  "data-plus-members set is EMPTY -- no exceptions" and went GREEN while the
#  row above correctly went red. One green and one red on the same empty walk,
#  and the green one is the claim a reader believes. An assertion must not
#  outsource its own precondition to a neighbouring row: the neighbour can be
#  read as a separate failure, re-pinned, or moved, and this row would go on
#  passing for want of rows rather than for want of exceptions. That is rule
#  H4's absence-versus-value applied to a SET, and the third member of the
#  "a constant the default could also produce asserts nothing" family.
if [ "$scrows" -gt 0 ] && [ -z "$schybrid" ]; then
    echo "  ok    pick-one: data-plus-members set is EMPTY over $scrows rows -- no exceptions"; green=$((green+1))
elif [ "$scrows" -eq 0 ]; then
    echo "  FAIL  pick-one is VACUOUS -- the walk returned ZERO rows, so the empty"
    echo "        set says nothing about the partition. This row asserts its own"
    echo "        precondition; it does not borrow the row above's."; fail=1
else
    echo "  FAIL  pick-one partition MOVED: data-plus-members set is { $schybrid}"
    echo "        Expected EMPTY over $scrows rows. A container's derived set is"
    echo "        exempt by binTypE; anything appearing here is a rule that was"
    echo "        genuinely written as both, which is what pick-one forbids."; fail=1
fi

#  ⚠ BOTH RE-BASED 2026-09-08, and each cluster of the delta is NAMED -- a target
#  that moved is a claim that the world changed, and the claim needs a cause. Both
#  bases dated 2026-07-29 and had absorbed drift silently ever since, which is what a
#  long-red row does.
#
#  oneTest, five clusters, and the arithmetic closes:
#    - SIX punctuation MISSRULE lines (leftBrace, leftCurly, leftParen, rightBrace,
#      rightCurly, rightParen) that PREDATE this session -- measured present on a
#      HEAD build -- plus ColoN and EquaL, Tony's two new ones. 4 + 8 = 12, which is
#      exactly what the AUDIT summary line now reads and what the row above pins.
#    - AUDIT TERM IterSource [1] UnaryOPS arrives with the 09-03 iterate re-rule.
#    - AUDIT TERM Limit [4] ] LEAVES, because Limit's bare "]" literal became a
#      labelled reference to grok/rightBrace. That is the whole point of the
#      punctuation conversion: the term stops being an unlabelled rule-level literal.
#    - "stop: end parsing", emitted by stopParsingInput and present at HEAD.
#
#  jsonTest, and 38 of its 40 error lines were FIXED rather than banked:
#    - "ERROR = on JSONtoken -- holds a group; say *" x38 was a PRE-FLIP SPELLING in
#      the fixture's own grammar. JSONfield's body said `token = JSONvalue;` and under
#      the landed ruling an `=` whose source holds a group refuses and tells you to
#      say `*`. Respelt to `token = *JSONvalue;` (incant/utilities:97) and all 38 go.
#      The base predates the flip, so it never saw them.
#    - "nextGroup: ERROR JSONlist does not contain a list" x2 REMAINS, attributed and
#      not yet fixed: it is the EMPTY-ARRAY case. JSONarray guards with `if JSONlist;`
#      and, when the optional term did not match, that name falls back to the RULE --
#      which exists, so the guard passes and the walk reads a rule that carries no
#      list. Two `{"a":[]}` calls, two lines. Bear-traps #26/#34. The fixture still
#      answers ok on both, so this is noise and not a wrong answer; two guard
#      respellings were tried and both failed, so it is banked ATTRIBUTED and owed.
#      docs/fixIts.md carries the row.
#    - "stop: end parsing", same as above.
#  ⚠ oneTest RE-BASED 2026-09-10, four lines only, and the sentence is the noLabel
#  dash moving onto the TRAIT rather than onto its DATA -- `leftBrace-="["` in place
#  of `leftBrace="["-`. Both spellings parse: TraiT is `NamE Modifier* Limit?
#  TraiTdata?` and TraiTdata is `'=' DatA Modifier* Limit?`, so the dash lands in one
#  Modifier* or the other. In the OLD spelling it reached aCTionTraiTdata, which
#  modifies the DatA node -- and aCTionTraiT then setContent's that node onto the
#  trait, which does not carry flags (bear-trap #1/#2). So the dash was applied to a
#  node whose flags were about to be discarded, and the term was minted as a labelled
#  rule with no rStuff. In the NEW spelling it reaches aCTionTraiT, which modifies the
#  trait itself, and the trait survives.
#  THE WHOLE DELTA IS FOUR VANISHED MISSRULE LINES -- leftBrace, leftParen,
#  rightBrace, rightParen -- and the summary going 12 -> 8. Measured additively, one
#  respelled grammar line at a time: Braced removes its pair, Parens removes its pair,
#  StringXP and ScopeXP remove none. Nothing else in the capture moved.
#  ⚠ leftCurly and rightCurly SURVIVE ON PURPOSE. BlocK carries the same respell and
#  is HELD: it alone takes iterT1/iterT1m from 7 visits to 5, a nested walk losing the
#  second member of each leaf after the first refuses. That is a fixit citizen, not an
#  attribution. When it lands, this base loses two more lines and 8 -> 6.
#  ⚠ BOTH BASES RE-PINNED 2026-09-14, and each gets its sentence (rule H6 -- a
#  re-pin is a claim that the world changed, and the claim needs a cause).
#
#  oneTest: +37 lines, ALL of them `AUDIT TERM <rule> builtinActoR -- rule TERM,
#  not isRule, has rStuff`, zero removals and zero other additions. Tony's
#  builtinActoR relocation became visible to the audit block: rule actions moved
#  off gMethod into a published builtinActoR attribute, and the audit reports
#  every TERM now carrying one. One of the 37 is ElseIf, added by the stroke-1
#  fix that made `or` arms fire at all. The audit is reporting a real new state,
#  not drifting.
#
#  jsonTest: -2 lines, EXACTLY the two `nextGroup: ERROR JSONlist does not
#  contain a list`. Measured at HEAD under lldb rather than inferred: the emitter
#  is aCTionFOR, i.e. `for grup in JSONlist;` at incant/utilities:104, guarded
#  only by `if JSONlist;`. An unmatched optional `JSONlist?` used to leave a
#  truthy empty label behind, so the guard passed and the for walked a listless
#  node; it no longer does. The populated case still parses, so the for still
#  runs when there IS a list. A spurious error stopped firing -- this base moved
#  in the good direction. (The fixture's own guard is still an existence test
#  where project memory wants `if JSONlist.listLengtH;`; that is unfixed and is
#  not what moved.)
#  ⚠ RE-PINNED 2026-09-15, ONE LINE, AND IT IS THE PACKET REMOVAL SHOWING ITS WORK:
#  `AUDIT TERM ShortcuT [2] builtinActoR` -> `[1]`. ShortcuT carried TWO attributes, the
#  spent Modifier packet and builtinActoR; the packet came off aCTionTraiT, so the audit's
#  slot index drops by one. Nothing else in the baseline moved, which is the useful half --
#  the removal is visible here and invisible everywhere it should be.
diffcheck "oneTest baseline"  genLadder/oneTest.base  "$T/one"
#  ⚠⚠ PARKED 2026-09-21, SEQ 185, TONY'S RULING: jsonTest is out of the line of fire
#  until fonts. DATE 2026-09-21 · REASON the two `nextGroup: ERROR JSONlist does not
#  contain a list` lines, which the answer has not been chosen for · ORIGIN SLOT this
#  line, diffcheck "jsonTest baseline" genLadder/jsonTest.base "$T/jsn".
#  ⚠ PARKED IS NOT SKIPPED: parkdiff still runs the fixture, still prints its real
#  state, and goes LOUD with WOKE if it starts passing. Do not convert it to a skip.
#  ⚠⚠ AND THE CAUSE IS **PRE-EXISTING ON TRUNK**, which is the correction that closed
#  four sequences of wrong attribution. The two lines are present on a build with the
#  holder-attribute conversion ENTIRELY ABSENT -- sources at 9475ae0, measured live on
#  2026-09-21, not inferred. They were red at the branch baseline too, in the very
#  capture that was used to call them movers. docs/fixIts.md F-99.
#  ⚠⚠ RETIRED 2026-09-25 (SEQ 176/178, Tony's ruling): the parked `jsonTest baseline` row
#  that stood here asserted only ok/FAIL per input -- NON-NULL -- and a wrong tree is still
#  non-null. Until dc8b0b9 every member of every JSONblock shared ONE body with no key, and
#  it read "ok" throughout. RETIREMENT BY MAPPING, what it asserted and where it lives now:
#    ok-per-input (13 inputs)      -> JT-OK: 13 "ok" lines, 0 "FAIL"
#    the section headers, in order -> JT-TREE: the filtered transcript diff below
#    the two nextGroup lines       -> JT-5: the leftover now runs the empty array ONCE, so
#                                     ONE line, pinned as it stands (F-99, not chased)
#    "stop:" lines                 -> JT-0's sentinel, which can only print after the last case
#  H7 CONTROL, run by hand 2026-09-25: incant/utilities at dc8b0b9^ (the pre-fix JSONfield/
#  JSONarray) -- JT-1, JT-2 (43 nodes, 7 distinct bodies), JT-3, JT-4, JT-5 and JT-TREE go
#  RED; JT-OK and JT-5b stay green. JT-OK staying green IS the retired row's blindness.
jtcase () {                     # jtcase <label> <input> <expected block>
    _got=$(awk -v k="ok  : $2 " '$0==k{on=1;next} on&&/^JT/{print;next} on{exit}' "$T/jsn")
    if [ "$_got" = "$3" ]; then echo "  ok    $1"; green=$((green+1))
    else echo "  FAIL  $1 -- got:"; printf '%s\n' "$_got" | sed 's/^/          /'; fail=1; fi
}
sentinel "jsonTest JT-0 sentinel (no truncation)" "$T/jsn" "JSONTEST SENTINEL"
jtcase "jsonTest JT-1 two members: keys and values" '{"a":"b","c":"d"}' 'JT ROOT len= 2 
JT   MEMBER a len= 0 value= b 
JT   MEMBER c len= 0 value= d '
jtcase "jsonTest JT-3 array holds x and y as two members" '{"a":["x","y"]}' 'JT ROOT len= 1 
JT   MEMBER a len= 2 value= a 
JT     KID JSONitem len= 0 value= x 
JT     KID JSONitem len= 0 value= y '
jtcase "jsonTest JT-4 nesting beside a sibling" '{"a":{"b":"c","d":"e"},"f":"g"}' 'JT ROOT len= 2 
JT   MEMBER a len= 2 value= a 
JT     KID b len= 0 value= c 
JT     KID d len= 0 value= e 
JT   MEMBER f len= 0 value= g '
#  JT-5 AS IT STANDS: an empty array reads back with no data -- the value column is the
#  JSONvalue tag echo (#26) -- and JSONarray's `if JSONlist;` still walks a listless node.
jtcase "jsonTest JT-5 empty array, as it stands" '{"a":[]}' 'JT ROOT len= 1 
JT   MEMBER a len= 0 value= JSONvalue '
_jtng=$(grep -c 'nextGroup: ERROR JSONlist does not contain a list' "$T/jsn")
#  RE-PINNED 2026-12-04 (Tony: a for over nothing says nothing): 1 -> 0. The line was the for in JSONarray walking the listless node;
#  JT-5's value row above is unmoved and is the row that says the case still ran.
if [ "$_jtng" = 0 ]; then echo "  ok    jsonTest JT-5b the empty-array nextGroup line is no longer said = 0"; green=$((green+1))
else echo "  FAIL  jsonTest JT-5b nextGroup lines = $_jtng, want 0 (moved -- say why)"; fail=1; fi
#  JT-2 ONE NODE PER MEMBER: every addrOf in the run names a DIFFERENT body. Pre-fix, every
#  top-level member read body #2. The count is pinned beside it so a run that printed no
#  addrOf at all cannot pass (anti-vacuity).
_jta=$(grep -c '^ADDROF ' "$T/jsn"); _jtu=$(grep '^ADDROF ' "$T/jsn" | sed 's/.*body=\(#[0-9]*\).*/\1/' | sort -u | wc -l | tr -d ' ')
if [ "$_jta" = 35 ] && [ "$_jtu" = 35 ]; then echo "  ok    jsonTest JT-2 35 JSON nodes, 35 distinct bodies"; green=$((green+1))
else echo "  FAIL  jsonTest JT-2 $_jta nodes, $_jtu distinct bodies -- want 35 and 35"; fail=1; fi
_jtok=$(grep -c '^ok  :' "$T/jsn"); _jtf=$(grep -c '^FAIL:' "$T/jsn")
if [ "$_jtok" = 13 ] && [ "$_jtf" = 0 ]; then echo "  ok    jsonTest JT-OK 13 inputs parse, 0 FAIL"; green=$((green+1))
else echo "  FAIL  jsonTest JT-OK ok=$_jtok FAIL=$_jtf -- want 13 and 0"; fail=1; fi
grep '^JT \|^ok  :\|^FAIL:\|^===' "$T/jsn" > "$T/jsn.tree"
diffcheck "jsonTest JT-TREE every case's tree, by value" genLadder/jsonTest.tree "$T/jsn.tree"

#  RETIRED 2026-09-26 (SEQ 191): "genParse odometer" -- successor parserCoverage (how many grammar
#  rules parser() generates and compiles, by name).

#  RETIRED BY MAPPING 2026-10-02 (SEQ 260 R3, deepClean D-4): "countPop runs", "countPop sentinel",
#  "countPop headline". Its scorer had been dead since 2026-09-08 (ad35796 removed the compile-census
#  increments, so every rule read MISSING) and its f31 scaffold no longer installs a CodE after stroke 3.
#  Each assertion and where it lives now:
#    per-rule "compiles clean"            -> parserCoverage.target, one COMPILES/LEAF row per rule
#    "DatA does not crash the compiler"   -> parserCoverage.target "COMPILES  DatA" (own process, sentinel)
#    population derived live, not a file -> parserCoverage recomputes from Grokking, same four filters
#    H2 (walk reached its end, non-empty) -> parserCoverage's summary line, reachable only after the last rule
#    "a name compile never took" (MISSING) -> PARTLY carried: parserCoverage names REFUSED/ERROR by rule; no
#                                            dedicated ghost row (judged low value)
#  Lost: the install-ALL-then-compile-one interference question; its scaffold rode the retired C++ emitter.
#  countPop.sh, mkProbeOne.py and countPopulation stay in genLadder/ as history.

#  ---------------------------------------------------------------------------
#  RAW ->rStuff READS IN THE GENERATED .mm -- THE MIRROR-DRIFT TRIPWIRE.
#  SEQ 100 C1, 2026-09-01. This row exists because F-35 was discovered as an
#  AUDIT DISCREPANCY when it was really codegen drift, and the drift came from
#  ONE LINE IN AN OUT-OF-REPO FILE that a Groups `git status` can never show.
#
#  Adding getRStuff to groups.ext's external GroupItem mirror moved ~129 reads
#  from the raw field onto the accessor -- measured: 8 getRStuff() call sites
#  before, 137 after. That is harmless while the getter is PURE and would be a
#  tree-wide mutation the day anybody puts work back into it (bear-trap #11's
#  sequel; the getter's own header carries the argument).
#
#  H4: the count is printed and compared BY VALUE, never asserted as an absence.
#  The 21 survivors are hand-written `-%` passthrough sites, which no mirror
#  change can reach. If this row moves, the mirror moved -- go and read it
#  BEFORE believing any audit number taken on the new binary.
#  ⚠ THE FILE LIST WAS A HARDCODED SIX AND IS NOW `*.mm`, 2026-09-04. The cleanup
#  arc moved fourteen methods out of the GroupRules chain into a new measure.twk,
#  and SIXTEEN of the thirty reads went with them -- so the row read 14 and cried
#  drift when nothing had drifted. The accounting is exact and was checked before
#  the re-pin, not after: 14 in the old six + 16 in measure.mm = 30, none of them
#  comment text (designDocs carries zero `-`+`>rStuff` after the move). `*.mm` over
#  the top level gives 30, the same number the six-file list gave before the move,
#  and it now matches what `rawlines` below already globs. Bear-trap #47: a census
#  population is every file that can carry the thing, not a list someone maintains.
rawreads=$(grep -o -- "->rStuff" *.mm 2>/dev/null | grep -vc "getRStuff\|setRStuff")
rawlines=$(grep -l -- "->rStuff" *.mm 2>/dev/null | wc -l | tr -d ' ')
#  ⚠ WENT 30 -> 32 -> 30 ON 2026-09-01 AND IS BACK AT ITS ORIGINAL VALUE, which is
#  the strongest thing this row could say: SEQ 106's frame bind added one line
#  carrying two raw reads, SEQ 107 stripped it, and the codegen returned EXACTLY to
#  where it started. Adding and then removing `frameArg` in the groups.ext RuleStuff
#  block moved nothing else in either direction -- verified line-by-line against the
#  commits, not inferred from the total. That is the opposite of F-35, where a single
#  mirror line took one getter's blast radius from 8 sites to 137.
#
#  ⚠⚠ AND A WEAKNESS IN THIS ROW, FOUND BY IT MISCOUNTING ITSELF: THE MATCH COUNTS
#  COMMENT TEXT. During the strip the count came back 31 instead of 30, and the extra
#  hit was a COMMENT in runAction that quoted the guard verbatim. Nothing had drifted;
#  prose had. The `grep -v getRStuff` above is also a no-op -- `grep -o` prints the
#  matched text, so the filter can never fire -- which is fine for a pure occurrence
#  count but is not the filter it looks like.
#  SO: WHEN THIS ROW MOVES, CHECK WHETHER A COMMENT MOVED IT BEFORE BELIEVING THE
#  CODEGEN DID. And do not write `->rStuff` literally in prose near this file.
if [ "$rawreads" = "30" ]; then
    echo "  ok    raw ->rStuff reads = 30 across $rawlines .mm -- PINNED BY VALUE (mirror-drift tripwire)"; green=$((green+1))
else
    echo "  FAIL  raw ->rStuff reads MOVED -- the groups.ext mirror changed codegen"
    echo "          actual:   $rawreads"
    echo "          expected: 30   (21 hand-written passthrough lines)"
    echo "          => read ~/Dropbox/data/InProcess/Include/groups.ext before trusting"
    echo "             any audit number taken on this binary. See F-35."
    fail=1
fi

#  ⚑ THE DRIVE CENSUS (SEQ 175 item B, installed SEQ 179 P1) -- EVERY CALLER OF pushInput, BY
#  NAME. A drive is a parse run over diverted input, and pushInput (GroupRules.twk) is the one
#  writer of inputSTAK, so its callers ARE the drive seats. probeDrive bypassing driveStep was
#  found by accident (ipc SEQ 123) and treeOf/demoRprime by a census (SEQ 124); this row is what
#  finds the next one. A caller not in the list goes RED BY NAME, to be classed: drive (it must
#  go through driveStep, Tony 2026-09-25), divert (include), compile (processCode) or bootstrap.
#  ⚠ codeOnly.py IS LOAD-BEARING: without it the census reads 8 -- a pushInput( inside a
#  COMMENT at GroupActions.rtn's runOP counts as a caller. An EMPTY set fails too (a broken
#  extractor reads zero). H7: DRIVE_CENSUS_DIR pointed at a copy with one extra caller goes red
#  naming it. When P3 routes treeOf and demoRprime through driveStep they LEAVE this list.
_dcDir=${DRIVE_CENSUS_DIR:-.}
_dcGot=$(for _f in "$_dcDir"/*.twk "$_dcDir"/*.rtn; do python3 genLadder/codeOnly.py "$_f" 2>/dev/null | awk -v F="$(basename "$_f")" '/^(extern |[A-Za-z]+ +)?[A-Za-z*]+ +[A-Za-z_]+\(.*\)[ \t]*$/ && !/;/ {fn=$0} /pushInput\(/ && !/int pushInput/ {sub(/\(.*/,"",fn); n=split(fn,a," "); print F":"a[n]}'; done | LC_ALL=C sort -u | tr "\n" " ")
#  RE-PINNED 7 -> 6, 2026-09-26 (SEQ 185, P3a's routing): treeOf LEFT the list -- it drives through
#  driveStep now, so it is no longer a seat of its own. demoRprime stays until ruling 3.
#  RE-PINNED 6 -> 5, 2026-09-26 (SEQ 189, ruling 3a): demoRprime was DELETED.
#  RE-PINNED 5 -> 4, BRANCH seq212-drive-compile (SEQ 214): ruling A reapplied on top of the driveStep compile and the owner channel: processCode LEFT the list -- a compile is a driveStep drive now
#  (F-128), so it is no longer a seat of its own.
#  RE-PINNED 4 -> 5, 2026-11-15 (Clod, tester's comma-delimited-file draft): Commands.rtn:pushInputField
#  JOINED the list -- a new incant command wrapping GroupRules::pushInput so an action can divert
#  input to a field explicitly and pop it back later, same category as loadInputFromFile (divert),
#  just callable from anywhere instead of only from the include command. Classed divert, not drive:
#  it wraps pushInput for a caller outside driveStep, exactly as loadInputFromFile already does.
_dcWant="Commands.rtn:loadInputFromFile Commands.rtn:pushInputField GroupActions.rtn:driveStep GroupMain.twk:bootstrapper jitEmitters.rtn:jitProbeDrive "
if [ -n "$_dcGot" ] && [ "$_dcGot" = "$_dcWant" ]; then
    echo "  ok    drive census: pushInput's callers are the 5 named seats"; green=$((green+1))
else
    echo "  FAIL  drive census MOVED -- pushInput's callers are not the 5 named seats; class every newcomer"
    echo "          actual:   ${_dcGot:-(none -- the extractor read nothing)}"
    echo "          expected: $_dcWant"
    fail=1
fi

#  ⚑ driveDoorT -- ITEM A, P3a's ROUTING CERTIFICATE (SEQ 184/185, 2026-09-26). One Scaf rule
#  with an ORDINARY action on ScafA, driven four ways from top-level statements: IA-1 tell
#  accept, IA-2 tell reject, IA-3 treeOf accept, IA-4 treeOf reject ("(a": ScafA matches, then
#  the close fails). BORN RED before treeOf went through driveStep: door 1/1/0/0, and the
#  SENTINEL ABSENT -- treeOf's rejected pass popped the FILE's input (no inputFloor) and the rest
#  of the file was abandoned at exit 0. Fires are UNCHANGED by the routing (1 each: a non-
#  StatemenT drive root records nothing at step 1); discard is 0, P7's by design, and the fires
#  row is its non-zero sibling. Run with PTF_TRACE=1 so the branch can print DISCARD lines.
( PTF_TRACE=1; export PTF_TRACE; run2 driveDoorT "$T/ddt.o" "$T/ddt.e" ); check "driveDoorT runs" 0 $?
sentinel "driveDoorT sentinel" "$T/ddt.e" "DRIVEDOOR SENTINEL"
_ddSeg () { awk -v w="$1" '/^IA-[1-4] /{seg=$1} index($0,w){n[seg]++} END{printf "%d/%d/%d/%d", n["IA-1"], n["IA-2"], n["IA-3"], n["IA-4"]}' "$T/ddt.e"; }
#  FIRES ARE COUNTED ON THE FIRE LINE ITSELF (anchored), BRANCH seq212-drive-compile (SEQ 214): ruling A reapplied on top of the driveStep compile and the owner channel: a compile is a drive now, and under
#  traceParse the drive's mark callouts print its TEXT -- `[{ cerr "IAFIRE ScafA]` -- which an unanchored match
#  counted as two more fires (3/1/1/1). The real count is unchanged.
_ddFireSeg () { awk -v w="$1" '/^IA-[1-4] /{seg=$1} index($0,w)==1{n[seg]++} END{printf "%d/%d/%d/%d", n["IA-1"], n["IA-2"], n["IA-3"], n["IA-4"]}' "$T/ddt.e"; }
_ddDoor=$(_ddSeg "runRule DOOR on ScafOUT"); _ddFire=$(_ddFireSeg "IAFIRE ScafA"); _ddDisc=$(_ddSeg "PTF DISCARD")
echo "  ..    driveDoorT reads door=$_ddDoor fires=$_ddFire discard=$_ddDisc"
if [ "$_ddDoor" = "1/1/1/1" ]; then echo "  ok    driveDoorT door 1/1/1/1 -- every drive, tell and treeOf, went through driveStep"; green=$((green+1))
else echo "  FAIL  driveDoorT door $_ddDoor, want 1/1/1/1 (a 0 is a drive that bypassed driveStep)"; fail=1; fi
if [ "$_ddFire" = "1/1/1/1" ]; then echo "  ok    driveDoorT fires 1/1/1/1 -- the rejected pass fires ScafA on both entries (step 1)"; green=$((green+1))
else echo "  FAIL  driveDoorT fires $_ddFire, want 1/1/1/1"; fail=1; fi
if [ "$_ddDisc" = "0/0/0/0" ]; then echo "  ok    driveDoorT discard 0/0/0/0 -- P7's by design; fires is the non-zero sibling"; green=$((green+1))
else echo "  FAIL  driveDoorT discard $_ddDisc, want 0/0/0/0 until P7"; fail=1; fi
#  IA-5/IA-6 (SEQ 186, the floor reader): a GENERATED root driven by tell hands back its label on
#  accept (reply 1) and nothing on reject (reply 0). Before the floor carried the label both
#  REFUSED -- "no enclosing activation to take the label" -- and read 0/0.
_ddRep=$(awk '/^IA-5 /{s=5} /^IA-6 /{s=6} s&&/reply=/{v=$0; sub(/.*reply= */,"",v); sub(/ .*/,"",v); r[s]=v; s=0} END{printf "%s/%s", r[5], r[6]}' "$T/ddt.e")
if [ "$_ddRep" = "1/0" ]; then echo "  ok    driveDoorT generated root: reply 1 on accept, 0 on reject -- the floor hands back its label"; green=$((green+1))
else echo "  FAIL  driveDoorT generated root reply $_ddRep, want 1/0 (0/0 is the refusal the floor reader cured)"; fail=1; fi

#  ⚑ treeRowT -- THE TREE ROW (SEQ 183-186, 2026-09-26): does the GENERATED tree agree with the
#  INTERPRETIVE one? tree.sh/mixed.sh's question, carried onto the kant road -- they drove the
#  parseMethod= road, which nothing has reached since 0150f29, so they compared the interpretive
#  tree with itself. Subject: section 2.4's retag -- ScafA/ScafI must come back as ScafALT. One
#  process, OLD arm first (parser is one-way); both arms read through tell (driveStep) and print
#  through labelTree. Rows: the ROAD each arm took (H16 -- a probe that wrapped ScafOUT in an
#  old-road root read identical trees because BOTH arms were interpretive); AGREEMENT per case;
#  the pinned SHAPE, which names the depth-2 retag so two arms agreeing on a shallow or
#  retag-less tree cannot pass. H7: promote=0 in exitFromParse -> NEW tree reads ScafA, RED.
run2 treeRowT "$T/trr.o" "$T/trr.e"; check "treeRowT runs" 0 $?
sentinel "treeRowT sentinel" "$T/trr.e" "TREEROW SENTINEL"
_trArm () { awk -v h="$1" 'index($0,h)==1{f=1;next} /^(OLD|NEW) \(|TREEROW SENTINEL/{f=0} f&&/^TREE /' "$T/trr.e" | sed 's/ *$//' | tr "\n" "|"; }
_trOld=$(awk '/^OLD \(/{f=1} /^NEW \(/{f=0} f&&/runRule DOOR on ScafOUT/&&/hasNewParse=0/' "$T/trr.e" | wc -l | tr -d ' ')
_trNew=$(awk '/^NEW \(/{f=1} f&&/runRule DOOR on ScafOUT/&&/hasNewParse=1/' "$T/trr.e" | wc -l | tr -d ' ')
if [ "$_trOld/$_trNew" = "3/3" ]; then echo "  ok    treeRowT roads: OLD arm interpretive (hasNewParse=0 x3), NEW arm generated (hasNewParse=1 x3)"; green=$((green+1))
else echo "  FAIL  treeRowT roads $_trOld/$_trNew, want 3/3 -- an arm did not take its road, so the comparison is VOID"; fail=1; fi
_trBad=""
for _c in "(a)" "(i)" "(x)"; do
    [ "$(_trArm "OLD $_c")" = "$(_trArm "NEW $_c")" ] || _trBad="$_trBad $_c[old=$(_trArm "OLD $_c") new=$(_trArm "NEW $_c")]"
done
if [ -z "$_trBad" ]; then echo "  ok    treeRowT the generated tree AGREES with the interpretive one on (a), (i) and the reject (x)"; green=$((green+1))
else echo "  FAIL  treeRowT the trees DIVERGE:$_trBad"; fail=1; fi
_trShape=$(_trArm "NEW (a)")
if [ "$_trShape" = "TREE 1 ScafOUT|TREE 2 ScafALT|" ] && [ "$(_trArm "NEW (x)")" = "TREE (none)|" ]; then
    echo "  ok    treeRowT shape pinned: ScafOUT over ScafALT (the winner RETAGGED), reject hands back none"; green=$((green+1))
else echo "  FAIL  treeRowT shape moved: accept=[$_trShape] reject=[$(_trArm "NEW (x)")]"; fail=1; fi

#  ⚑ shapeBodyT -- THE PER-SHAPE ROW ON THE KANT ROAD (SEQ 191 stroke 1, 2026-09-26). Successor
#  to the C++ emitter's rung4/5/6/7/12 targets: parser() on one small rule per term shape --
#  literal, reference, repetition, optional (reference and literal), alternation -- with the
#  generated BODIES pinned (genLadder/shapeBody.target). The body does not carry + or ?, so each
#  shape is also DRIVEN through tell on both roads: old first, then after parser(). The roads agree
#  on all 16 since ruling A (2026-09-27); until then the 16th was PINNED BY NAME as a divergence -- ShRep "aaac": old matched 1
#  consumed 4, generated matched 0 consumed 0. CAUSE MEASURED 2026-09-27 (SEQ 202-203): GENERATION
#  ORDER. setParseWalk decides loop-or-not ONCE, from the first ShA occurrence it walks, into the
#  slot every occurrence shares; parser(ShRef) walks the bare ShA first, so ShRep's ShA+ gets the
#  non-loop method ("already installed ShA, leaving it alone"). parser(ShRep) first -> 1/4.
#  The road row proves each arm took its road (H16). H7: a doctored generator (conjunct respelled)
#  changes the bodies -> RED.
run2 shapeBodyT "$T/sb.o" "$T/sb.e"; check "shapeBodyT runs" 0 $?
sentinel "shapeBodyT sentinel" "$T/sb.e" "SHAPEBODY SENTINEL"
awk '/ = CodE \{/{n=$1; getline b; gsub(/^[ \t]+/,"",b); print n": "b}' "$T/sb.o" > "$T/sbb"
diffcheck "shapeBody.target (parser()'s generated body per term shape)" genLadder/shapeBody.target "$T/sbb"
_sbOld=$(awk '/^--- OLD ROAD/{f=1} /^--- NEW ROAD/{f=0} f&&/runRule DOOR on Sh[A-Za-z]* field=1 fieldData=1 hasNewParse=0/' "$T/sb.e" | wc -l | tr -d ' ')
_sbNew=$(awk '/^--- NEW ROAD/{f=1} f&&/runRule DOOR on Sh[A-Za-z]* field=1 fieldData=1 hasNewParse=1/' "$T/sb.e" | wc -l | tr -d ' ')
if [ "$_sbOld/$_sbNew" = "16/16" ]; then echo "  ok    shapeBodyT roads: 16 old-road drives, 16 generated -- the comparison is not void"; green=$((green+1))
else echo "  FAIL  shapeBodyT roads $_sbOld/$_sbNew, want 16/16"; fail=1; fi
awk '/^--- OLD ROAD/{f=1} /^--- NEW ROAD/{f=0} f&&/^DRIVE/' "$T/sb.e" > "$T/sbo"
awk '/^--- NEW ROAD/{f=1} f&&/^DRIVE/' "$T/sb.e" > "$T/sbn"
_sbDiff=$(diff "$T/sbo" "$T/sbn" | grep '^[<>]' | sed 's/  */ /g' | tr "\n" "|")
#  ⚠ RULING A (SEQ 206) made the roads agree on all 16; RULING A REVERTED 2026-09-27 (SEQ 211): under it a second parser() after BlocK is installed leaves a definer with no method (SEQ 202's compile refusal is the root). So the ShRep "aaac" divergence
#  is PINNED again, its cause the generation order.
#  BRANCH seq212-drive-compile (SEQ 214): ruling A reapplied on top of the driveStep compile and the owner channel -- the roads agree on all 16 again.
if [ "$(wc -l < "$T/sbn" | tr -d ' ')" = 16 ] && [ -z "$_sbDiff" ]; then
    echo "  ok    shapeBodyT the roads agree on all 16 drives (ShRep aaac 1/4 on both, ruling A)"; green=$((green+1))
else echo "  FAIL  shapeBodyT the road comparison MOVED -- want no difference, got: ${_sbDiff:-<no difference>}"; fail=1; fi
#  ⚑ shapeBodyT LABEL ROW (SEQ 204, Tony's ruling 2026-09-27: TOKENize stays, and ShRep "aaac"'s
#  label text READS aaac ON BOTH ROADS). shSay prints `LABEL <drive> text=[...]` from the verdict's
#  reply (the label's data, starred; a label with no data would echo its tag). TODAY THE NEW ROAD
#  CANNOT CASH THE RULING: its ShRep "aaac" drive fails 0/0 (generation order -- the pin above), so it
#  has no label, and the row pins that reading BY NAME. When ruling (A) lands the new-road cell must
#  read aaac, this row goes red, and the re-pin's sentence is "the ruled value, now cashed".
#  CONTROL (H16): ShRep "ac" reads ac on BOTH roads, so the new-road read is live, not void.
_sbLab() { awk -v road="$1" -v drv="$2" '/^--- OLD ROAD/{r="OLD"} /^--- NEW ROAD/{r="NEW"} r==road && index($0,"LABEL  " drv " ")==1 {sub("LABEL  " drv " ",""); gsub(/ +/," "); sub(/ $/,""); print; exit}' "$T/sb.e"; }
_sbLo=$(_sbLab OLD "ShRep aaac"); _sbLn=$(_sbLab NEW "ShRep aaac"); _sbCo=$(_sbLab OLD "ShRep ac"); _sbCn=$(_sbLab NEW "ShRep ac")
if [ "$_sbCo" = "text=[ ac ]" ] && [ "$_sbCn" = "text=[ ac ]" ]; then echo "  ok    shapeBodyT label control: ShRep \"ac\" reads ac on both roads -- the new-road label read is live"; green=$((green+1))
else echo "  FAIL  shapeBodyT label control: ShRep \"ac\" old [$_sbCo] new [$_sbCn], want text=[ ac ] on both"; fail=1; fi
if [ "$_sbLo" = "text=[ aaac ]" ]; then echo "  ok    shapeBodyT label: ShRep \"aaac\" OLD road reads aaac -- PINNED BY VALUE (Tony, TOKENize stays)"; green=$((green+1))
else echo "  FAIL  shapeBodyT label: ShRep \"aaac\" OLD road reads [$_sbLo], want text=[ aaac ]"; fail=1; fi
#  Ruling A cashed the ruled value aaac (SEQ 206); RULING A REVERTED 2026-09-27 (SEQ 211): under it a second parser() after BlocK is installed leaves a definer with no method (SEQ 202's compile refusal is the root) -- so the new road has no label again, PINNED.
#  BRANCH seq212-drive-compile (SEQ 214): ruling A reapplied on top of the driveStep compile and the owner channel -- the ruled value aaac, cashed again.
if [ "$_sbLn" = "text=[ aaac ]" ]; then echo "  ok    shapeBodyT label: ShRep \"aaac\" NEW road reads aaac -- PINNED BY VALUE, the ruled value"; green=$((green+1))
else echo "  FAIL  shapeBodyT label: ShRep \"aaac\" NEW road reads [$_sbLn], want text=[ aaac ]"; fail=1; fi

#  ⚑ zeroWidthT -- A ZERO-WIDTH LEAF ON THE NEW ROAD (SEQ 209, 2026-09-27). nameSet* and Modifier* are max > 1 LEAVES
#  with min 0: they never enter parseLoop, and until SEQ 209 exitFromParse's min-zero tail (guarded max <= 1) answered
#  0 for their zero-width match. BlocK `{ x = 1; }` is the nameSet case (a one-letter name), driven at TOP LEVEL --
#  inside an action the enclosing-rule lookup finds the action's own cached body, also tagged BlocK. Read off the
#  drive's 2b-before-pop mark. TraiT `abc` / `abc+?!` are Modifier* with zero and several modifiers, both roads.
#  H7, measured before the fix: NEW BlocK leaves the whole message and NEW `TraiT abc` reads 0/0 -> both rows RED.
run2 zeroWidthT "$T/zw.o" "$T/zw.e"; check "zeroWidthT runs" 0 $?
sentinel "zeroWidthT sentinel" "$T/zw.e" "ZEROWIDTH SENTINEL"
_zwBlk=$(awk '/^--- NEW BLOCK/{f=1} f&&/2b-before-pop/{sub(/.*text=/,""); print; exit}' "$T/zw.e" | sed 's/ *$//')
if [ "$_zwBlk" = "[:reached end of input]" ]; then echo "  ok    zeroWidthT BlocK { x = 1; } on the NEW road consumes it all"; green=$((green+1))
else echo "  FAIL  zeroWidthT BlocK { x = 1; } NEW road leaves $_zwBlk"; fail=1; fi
_zwOBlk=$(awk '/^--- OLD BLOCK/{f=1} f&&/2b-before-pop/{sub(/.*text=/,""); print; exit}' "$T/zw.e" | sed 's/ *$//')
if [ "$_zwOBlk" = "[:reached end of input]" ]; then echo "  ok    zeroWidthT BlocK { x = 1; } on the OLD road consumes it all (the oracle)"; green=$((green+1))
else echo "  FAIL  zeroWidthT BlocK { x = 1; } OLD road leaves $_zwOBlk"; fail=1; fi
_zw() { awk -v road="$1" -v drv="$2" '/^--- OLD$|^--- OLD /{r="OLD"} /^--- NEW$|^--- NEW /{r="NEW"} r==road && index($0,"ZWDRIVE  " drv " ")==1 {x=substr($0,length("ZWDRIVE  " drv " ")+1); gsub(/ +/," ",x); sub(/ $/,"",x); print x; exit}' "$T/zw.e"; }
for _zc in "OLD|TraiT abc|matched= 1 consumed= 3 length= 3" "NEW|TraiT abc|matched= 1 consumed= 3 length= 3" \
           "OLD|TraiT abc+?!|matched= 1 consumed= 6 length= 6" "NEW|TraiT abc+?!|matched= 1 consumed= 6 length= 6"; do
    _zr=${_zc%%|*}; _zd=${_zc#*|}; _zw1=${_zd#*|}; _zd=${_zd%%|*}
    _zg=$(_zw "$_zr" "$_zd")
    if [ "$_zg" = "$_zw1" ]; then echo "  ok    zeroWidthT Modifier* $_zr road \"$_zd\": $_zg"; green=$((green+1))
    else echo "  FAIL  zeroWidthT Modifier* $_zr road \"$_zd\": got [$_zg], want [$_zw1]"; fail=1; fi
done

#  ⚑ zeroWidthT PARSERETURN -- WHAT AN OLD-ROAD parse() HANDS BACK, BY VALUE (SEQ 306 R0). measureParseReturn, armed for
#  TraiTdata and Modifier, prints each return in the OLD drives ("TraiT abc", then "TraiT abc+?!"). Pinned to the value
#  shape (A) gives -- a call reads its OWN record: Modifier* matching nothing and TraiTdata (a members rule) own no label,
#  so they return labelNO; "+?!"'s Modifier owns its label. BORN RED ON TRUNK (Tony, ruled accepted): trunk returns
#  Modifier / TraiTdata there, labels ANOTHER call left on the stuff (the F-121 family). Green once 1.2f lands.
#  envScoped a switch is EXPORTED INSIDE A SUBSHELL, never written `VAR=x func`: this file is #!/bin/sh (bash 3.2, POSIX
#  mode), where a prefix assignment on a FUNCTION call outlives the call and arms the trace for every later fixture (SEQ 380 R0)
( export INCANT_PARSE_RETURN=TraiTdata,Modifier; run2 zeroWidthT "$T/zwr.o" "$T/zwr.e" ); check "zeroWidthT PARSERETURN run" 0 $?
_zwr=$(awk '/^--- OLD$|^--- OLD /{f=1} /^--- NEW/{f=0} f&&/^PARSERETURN/{sub(/^PARSERETURN rule=/,""); sub(/ label=/,"="); print}' "$T/zwr.e" | tr '\n' '|')
if [ "$(echo "$_zwr" | tr '|' '\n' | grep -c .)" = 4 ]; then echo "  ok    zeroWidthT PARSERETURN anti-vacuity: 4 old-road returns witnessed"; green=$((green+1))
else echo "  FAIL  zeroWidthT PARSERETURN anti-vacuity: want 4 returns in the OLD drives, got [$_zwr]"; fail=1; fi
if [ "$_zwr" = "Modifier=labelNO|TraiTdata=labelNO|Modifier=Modifier|TraiTdata=labelNO|" ]; then echo "  ok    zeroWidthT PARSERETURN each call returns its OWN label: $_zwr"; green=$((green+1))
else echo "  FAIL  zeroWidthT PARSERETURN returns [$_zwr], want [Modifier=labelNO|TraiTdata=labelNO|Modifier=Modifier|TraiTdata=labelNO|]"; fail=1; fi

#  ⚑ ownerT -- NO GRAMMAR RULE GAINS A CHILD FROM AN ACTION BODY (SEQ 214, 2026-09-27). A new-road compile (processCode
#  drives BlocK's generated parse) used to mint the body's names into whatever currentMETHOD a generated body had made
#  current -- ANYtoken, and through its shared list six rules more -- and the next top-level statement reading the
#  name was abandoned (SEQ 213). aCTionNamE now takes its owner from gCompileOwner, processCode's one-writer slot.
#  grammarHolds(name) scans the Grokking registry and every rule's terms. H7, measured on the pre-fix branch build:
#  owX, owY and owZ each read 7 -> RED.
run2 ownerT "$T/ow.o" "$T/ow.e"; check "ownerT runs" 0 $?
sentinel "ownerT sentinel" "$T/ow.e" "OWNER SENTINEL"
if [ "$(grep -c '^GRAMMARHOLDS owX = 0' "$T/ow.e")" -eq 2 ]; then echo "  ok    ownerT owX in the grammar: 0 before parser(), 0 after a new-road compile"; green=$((green+1))
else echo "  FAIL  ownerT owX: $(grep '^GRAMMARHOLDS owX' "$T/ow.e" | tr '\n' ' ')"; fail=1; fi
for _on in owY owZ; do
    if grep -q "^GRAMMARHOLDS $_on = 0" "$T/ow.e"; then echo "  ok    ownerT $_on in the grammar after a new-road compile: 0"; green=$((green+1))
    else echo "  FAIL  ownerT $_on: $(grep "^GRAMMARHOLDS $_on" "$T/ow.e") -- a name from the action body landed in the grammar"; fail=1; fi
done

#  ⚑ definerT -- EVERY OCCURRENCE ANSWERS THE REGISTRY'S ENTRY AS ITS DEFINER (SEQ 216, 2026-09-27). A rule's child list
#  is shared, and definingRule() reads its owner off the first child's parent; compile() and setParseWalk used to write
#  `parent = field` over it (5f24cf3), so the definer drifted to whichever occurrence was visited last. definersOf(name)
#  counts occurrences and how many answer the registry's entry. H7, measured with the two writers restored: after
#  parser(Start) all 11 ExpressioN occurrences answer someone else -> RED.
run2 definerT "$T/df.o" "$T/df.e"; check "definerT runs" 0 $?
sentinel "definerT sentinel" "$T/df.e" "DEFINER SENTINEL"
_dfn=$(grep -c '^DEFINERS ExpressioN occurrences=11 registry=11 others=0' "$T/df.e")
if [ "$_dfn" -eq 3 ]; then echo "  ok    definerT all 11 ExpressioN occurrences answer the registry's entry -- before parser(), after parser(Start), after a second parser()"; green=$((green+1))
else echo "  FAIL  definerT: $(grep '^DEFINERS' "$T/df.e" | tr '\n' ' ')"; fail=1; fi
#  ⚑ definerT DF-2 -- THE WATCH GIVEN BACK (2026-09-30, SEQ 233). Retiring definingRule() (stroke 4.4a) left the row
#  above green but blind: instanceRule() never reads a child's parent. definersOf now also walks the shared list and
#  asks each child whether its parent is the list's OWNER (the registry entry). Asserted by value at all three points,
#  children=1 as the non-zero sibling. H7, measured behind a reverted probe: compile()'s `grup.parent = field;`
#  restored -> after parser(Start) CHILDPARENTS reads owner=0 strays=1 while the DEFINERS row above still read 11/0.
_dfc=$(grep -c '^CHILDPARENTS ExpressioN children=1 owner=1 strays=0' "$T/df.e")
if [ "$_dfc" -eq 3 ]; then echo "  ok    definerT DF-2 ExpressioN's shared child is parented to the list's owner -- before parser(), after parser(Start), after a second parser()"; green=$((green+1))
else echo "  FAIL  definerT DF-2: $(grep -E '^CHILDPARENTS|CHILDPARENT ' "$T/df.e" | tr '\n' ' ')"; fail=1; fi

#  ⚑ failNotT -- F-130's FIRST HALF (SEQ 233, 2026-09-30): parse()'s aCTionFailed(owner) reader, which recon 22 measured
#  at 0 calls. The fail flag sets notifyFail; a flagged rule that fails on the old road calls aCTionFailed(owner), which
#  prints "Rule <tag>" / "Failed at:" on STDOUT and ENDS THE RUN (stopParsingInput) -- so there is no sentinel line and
#  "Rule FnA" is the terminal marker: it can only appear after FN-3 ran. FN-2 is the control: a rejecting rule WITHOUT
#  the flag prints no Rule line. The second half (processCode's label branch) has no fixture -- F-130's attempt log.
run2 failNotT "$T/fn.o" "$T/fn.e"; check "failNotT runs" 0 $?
if grep -q '^FN-3 fail flag, reject' "$T/fn.e" && [ "$(grep -c '^Rule FnA' "$T/fn.o")" -eq 1 ] && grep -q 'Failed at:' "$T/fn.o"; then echo "  ok    failNotT FN-3 a flagged rule that fails reaches aCTionFailed(owner): Rule FnA, once, with Failed at:"; green=$((green+1))
else echo "  FAIL  failNotT FN-3: stdout $(grep -E '^Rule|Failed' "$T/fn.o" | tr '\n' ' ') / stderr tail $(tail -1 "$T/fn.e")"; fail=1; fi
if grep -qE 'tell matched= +1' "$T/fn.e" && grep -qE 'tell matched= +0' "$T/fn.e" && [ "$(grep -c '^Rule ' "$T/fn.o")" -eq 1 ]; then echo "  ok    failNotT FN-1/FN-2 accept with the flag and reject without it print no Rule line (matched 1 / 0)"; green=$((green+1))
else echo "  FAIL  failNotT FN-1/FN-2: $(grep 'matched' "$T/fn.e" | tr '\n' ' ') / Rule lines $(grep -c '^Rule ' "$T/fn.o")"; fail=1; fi

#  ⚑ driveCompileT -- AN ACTION COMPILED AFTER parser() RUNS ON THE NEW ROAD (F-128's POP entry, closed 2026-09-27).
#  processCode's compile is a driveStep drive (the merge of seq212-drive-compile). A: rsRun first called after
#  parser(Start) fires once, rsN 1. B: a two-statement action runs both, 11 / 22. C: a second parser(ExpressioN)
#  after BlocK is installed completes with NO refusal and ExpressioN still parses, 1/5. H7 measured: pre-merge trunk
#  A reads 0 with the refusal; a426178 C reads the ExpressioN refusal and 0/0.
run2 driveCompileT "$T/dc.o" "$T/dc.e"; check "driveCompileT runs" 0 $?
sentinel "driveCompileT sentinel" "$T/dc.e" "DRIVECOMPILE SENTINEL"
if grep -qE '^A rsN= +1 ?$' "$T/dc.e" && [ "$(grep -c '^RS SINK FIRED' "$T/dc.e")" -eq 1 ]; then echo "  ok    driveCompileT A rsRun compiled after parser(Start) fires once: rsN 1"; green=$((green+1))
else echo "  FAIL  driveCompileT A: $(grep -E '^A |^RS SINK' "$T/dc.e" | tr '\n' ' ')"; fail=1; fi
if grep -qE '^B tsX= +11 tsY= +22 ?$' "$T/dc.e"; then echo "  ok    driveCompileT B a two-statement action runs both: 11 / 22"; green=$((green+1))
else echo "  FAIL  driveCompileT B: $(grep '^B ' "$T/dc.e")"; fail=1; fi
if [ "$(grep -c '^EXDRIVE m= *1 c= *5' "$T/dc.e")" -eq 2 ] && ! grep -q 'REFUSED' "$T/dc.e"; then echo "  ok    driveCompileT C a second parser() after BlocK: no refusal, and ExpressioN still reads 1/5"; green=$((green+1))
else echo "  FAIL  driveCompileT C: $(grep -E '^EXDRIVE|REFUSED' "$T/dc.e" | tr '\n' ' ')"; fail=1; fi

#  ⚑ parserCoverage -- THE KANT ROAD'S COVERAGE ROW (SEQ 191 stroke 1, 2026-09-26). Successor to
#  the C++ emitter's odometer: for every grammar rule (the odometer's four filters, recomputed
#  from the live registry), one process runs parser(<rule>) and reads GEN / COMPILE / LEAF /
#  refusal. Pinned per rule in genLadder/parserCoverage.target: 62 rules, 46 generate a body and
#  46 compile, 14 leaves, 2 no body (ColoN, EquaL refused -- no rStuff). H7: the parser form with
#  its compile call removed (doctored in place, restored by checkout) -> 0 compile, RED.
#  RE-PINNED 2026-09-26, the day it was born, 11 -> 14 leaves and 5 -> 2 no body: the harness
#  now names each rule by SUBSCRIPT. `parser(break)` named a keyword, so break, continue and
#  return were never reached on trunk and were REFUSED by parse-then-fire's keyword check.
sh genLadder/parserCoverage.sh 2>&1 | grep -v '^  bin ' > "$T/pcov"
#  RE-PINNED 2026-09-28 (the Limit retirement): 62 -> 61 rules and 46 -> 45 compiling bodies -- the one line
#  gone is `COMPILES  Limit`; every other rule reads exactly as before.
#  RE-PINNED 2026-09-29 (0f24004, Tony's QuotE respell): 61 -> 63 rules, 45 -> 47 compiling bodies -- the two lines
#  added are `COMPILES  QuotE1` and `COMPILES  QuotE2`; every other rule reads exactly as before.
#  RE-PINNED 2026-10-16 (SEQ 363 R0): stroke 4 (SEQ 361 S4b): TokenXP / UnaryXP left the grammar; Token takes ANYorNum and
#  InvokeArg directly. Four lines move -- `COMPILES  TokenXP` and `COMPILES  UnaryXP` gone, `COMPILES  ANYorNum` and
#  `COMPILES  InvokeArg` new -- so the totals hold at 63 rules, 47 compiling bodies, 14 leaves, 2 no body.
diffcheck "parserCoverage.target (parser() over the whole grammar: 47 compile of 63)" genLadder/parserCoverage.target "$T/pcov"

#  ⚑ trigDO -- THE NEW PARSE ROAD'S FIRST STANDING COVERAGE. Until 2026-09-09
#  NO FLEET FIXTURE REACHED parseRule AT ALL: the 09-08 H7 control forced
#  ruleAsLabel to 1, refusing EVERY generated parse, and the fleet stayed at 243
#  green, UNMOVED. A green fleet was evidence about nothing on this road.
#  ⚠ THE TWO ARMS ARE EACH OTHER'S ANTI-VACUITY PARTNER, in ONE run and ONE
#  compile. Arm 1 is the good input; arm 2 breaks the `while` term against
#  `xyzzy` and must FAIL. Both print the same generated line with different
#  values, so a road that stopped discriminating fails arm 2 while arm 1 still
#  passes -- which is exactly the failure a single-arm row could not see.
#  ⚠ mintedLen IS THE PARSING-vs-MATCHING LINE. Before ruling B the terms
#  attached into the argument HOLDER and this read 0 on both arms while every
#  other signal looked healthy. A zero here is the road matching and not parsing.
#  ⚠ THE ATTACH COUNT IS PINNED AT EXACTLY 1, NOT "at least 1": arm 2 must not
#  attach. A road that attached on failure would pass every row above this one.
#  H7 CONTROL, RUN 2026-09-09 and recorded rather than run here (it needs a
#  source edit and a rebuild, which pop.sh cannot do). Forcing ruleAsLabel to 1
#  prints `REFUSED DO -- parseRule: the generated body returned a RULE where the
#  chain's truth was owed`, arm 1 reads `chainTrue=1 yielded=0`, the attach count
#  goes to 0, and ALL THREE value rows below go red -- fleet 248/49 -> 245/52.
#  The rows are not vacuous, measured rather than asserted.
#  The all-39 companion that exits 139 by design is incant/trigDO39, and it is
#  DELIBERATELY NOT HERE -- rule H5, a fixture that cannot return deletes the
#  rest of the suite.
run1 trigDO "$T/tdo"; check "trigDO runs" 0 $?
#  ⚠ TWO ROWS ADDED 2026-09-17 WITH THE STATEMENT-BOUNDARY RULING, AND THEY ARE ABOUT
#  THIS FILE'S DEAD REGION RATHER THAN ITS ARMS. trigDO has stop() at line 95 and 425
#  lines of prose below it. While an outstanding refusal silenced command dispatch, that
#  stop() was NEVER ENTERED and the prose was parsed as source -- `RunRulE: expected a
#  method not THE / NEW / PARSE / FIRES`, words out of the prose, at exit 0.
#  ⚠ THE ZERO IS READ WITH THE POSITIVE, NEVER ALONE: a file that died before reaching
#  its dead region also parses none of it. `stop: end parsing` is what says the stop
#  actually fired. docs/refusalScope.md carries the argument.
#  ⚠ AND THIS FIXTURE'S OTHER ROWS ARE RED BY CHOICE (F-62/F-63 family). A red row absorbs
#  new breakage silently, which is why the dead-region facts get their OWN rows here
#  instead of being read off the arms.
if grep -q "stop: end parsing" "$T/tdo"; then
    echo "  ok    trigDO stop() FIRED -- the positive that makes the next row readable"; green=$((green+1))
else
    echo "  FAIL  trigDO stop() never fired -- a refusal is silencing command dispatch again"; fail=1
fi
_tdp=$(grep -cE "RunRulE: expected a method not (THE|NEW|PARSE|FIRES)" "$T/tdo")
if [ "$_tdp" = 0 ]; then
    echo "  ok    trigDO its 425 lines of dead prose are NOT parsed (0) -- read WITH the row above"; green=$((green+1))
else
    echo "  FAIL  trigDO parsed $_tdp lines of its own dead prose as source -- stop() was"
    echo "        not entered and the parse-dead region is live again"; fail=1
fi
sentinel "trigDO sentinel" "$T/tdo" "TRIG SENTINEL -- reached the foot"
#  ⚠ ARM 1 / ARM 2 LABELPROBE ROWS RETIRED BY MAPPING, 2026-09-23 (F-109). measureLabelProbe has
#  had no caller since 5f24cf3, so both rows were red by construction and asserted nothing.
#    arm 1 (good DO input parses, the chain is true, DO's label holds its terms)
#        -> doWhileNameT DW-6: a new-road DO parses, aCTionDO finds StatemenT AND ExpressioN in
#           its label (it refuses by name otherwise), and the loop reads 2 -- a real value.
#        -> DW-8: the new-road drive refuses nothing.
#    arm 2 (a broken while term fails and does NOT attach)
#        -> the attach-count row below, KEPT: exactly one attach under DO, so arm 2 did not.
#           ⚠ That row is RED today (0 attaches: StatemenT "has a parse method but no compiled
#           body" in this fixture), so arm 2's half has a home but not a green one. No DW row
#           drives a broken term.
tdoAttach=$(grep -c "attachLabel lab=DO " "$T/tdo")
if [ "$tdoAttach" = "1" ]; then
    echo "  ok    trigDO attached under DO exactly once -- arm 2 did NOT attach"; green=$((green+1))
else
    echo "  FAIL  trigDO attached under DO $tdoAttach times, want exactly 1"; fail=1
fi

#  ⚑ walkRefT -- THE WALK-WRITER ROW, AND ROW 3 IS A TRIPWIRE FOR THE FLIP
#  LANDING. A bare accessor DIRECTLY inside a ++ walk with NO intervening call,
#  so only the walk writer can have aimed lastREF at the read. Rows 1 and 2 are
#  the invariant and hold on both arms. ROW 3 IS PINNED TO THE ARM THE FLEET RUNS
#  ON, NOT TO THE ANSWER THAT WILL SURVIVE: wrHeld is a member that is itself a
#  holder, bare reads `wrTarget` because the bare road auto-unwraps, and the flip
#  reads `wrHeld`. WHEN THE FLIP LANDS THIS ROW GOES RED AND THAT IS IT WORKING --
#  re-pin to wrHeld THEN, with a sentence (H6), and not before.
#  R2 retired on this fixture's evidence 2026-09-04: the walk writers store the
#  HELD at all four sites, so there was nothing for R2 to change and following a
#  holder level at the write would have regressed row 3 under the flip.
run1 walkRefT "$T/wrt"; check "walkRefT runs" 0 $?
sentinel "walkRefT sentinel" "$T/wrt" "WALKREFT SENTINEL"
wrn=$(grep -c "^W bare taG = " "$T/wrt")
if [ "$wrn" = "3" ]; then
    echo "  ok    walkRefT walked 3 members (anti-vacuity: an empty walk pins nothing)"; green=$((green+1))
else
    echo "  FAIL  walkRefT walked '$wrn' members, want 3 -- the pins below mean nothing"; fail=1
fi
for _wr in "W bare taG = aa" "W bare taG = bb"; do
    if grep -qF "$_wr" "$T/wrt"; then
        echo "  ok    ${_wr} -- PINNED BY VALUE (invariant, both arms)"; green=$((green+1))
    else
        echo "  FAIL  $_wr -- moved"; fail=1
    fi
done
if grep -qF "W bare taG = wrTarget" "$T/wrt"; then
    echo "  ok    walkRefT row 3 = wrTarget -- BARE PIN, the flip tripwire"; green=$((green+1))
elif grep -qF "W bare taG = wrHeld" "$T/wrt"; then
    echo "  FAIL  walkRefT row 3 = wrHeld -- THE FLIP HAS LANDED, or the binary is"
    echo "        flipped. This row is DOING ITS JOB. Re-pin to wrHeld with a"
    echo "        sentence (H6); do not re-pin to silence it."; fail=1
else
    echo "  FAIL  walkRefT row 3 is neither wrTarget nor wrHeld -- a third answer"
    echo "        means the walk writer changed, which is not what either arm does."; fail=1
fi

#  ⚑ bailT -- BAIL LEAVES THE FILE, STOP LEAVES THE PROCESS. Minted 2026-09-15
#  with the verb. bail is registered against the SAME extern as stop
#  (stopParsingInput); the two are told apart by the node handed in, which only
#  works because an empty () stopped handing on the InvokeArg wrapper --
#  ruleActions.handleCall.emptyParens. So these rows cover the TokenXP change
#  as much as the verb.
#  ALL THREE ROWS ARE PRESENCE-WITH-VALUE (H4). The poison below bailInc's bail
#  is never asserted by its ABSENCE from stderr: if it were parsed, the parse
#  failure would abandon the rest of the input and rows A and the sentinel would
#  not print at all. That is the H7 negative control, measured 2026-09-15 on the
#  fixture alone -- bail() deleted gives `RunRulE: expected a method not ANTI`,
#  BAILINC ALIVE still printing, and A and the sentinel GONE, at exit 0.
#  ⚠ BAILINC ALIVE IS THE ANTI-VACUITY ROW AND IS NOT THE ASSERTION: it prints
#  in the control too. It is here so that an include which silently loaded
#  nothing cannot pass row A by default.
run1 bailT "$T/bail"; check "bailT runs" 0 $?
sentinel "bailT sentinel" "$T/bail" "BAILT SENTINEL"
if grep -qF "BAILINC ALIVE" "$T/bail"; then
    echo "  ok    bailT anti-vacuity: the included file really parsed"; green=$((green+1))
else
    echo "  FAIL  bailT anti-vacuity: the include loaded nothing -- rows below mean nothing"; fail=1
fi
if grep -qF "BAILT A: control RETURNED" "$T/bail"; then
    echo "  ok    bail RETURNED to the includer -- bail is not stop"; green=$((green+1))
else
    echo "  FAIL  bail did NOT return to the includer. Either bail exited the"
    echo "        process (it is behaving as stop), or the text below the bail"
    echo "        was parsed and its failure abandoned the run."; fail=1
fi


#  ---------------------------------------------------------------------------
#  kindT / kindJitT -- THE PER-KIND += SPLIT. Minted 2026-09-25 with the first
#  member, '+=isCOUNT' -> opPlusEQisCOUNT, picked per fire by checkOP in runOP.
#  The fork is value-transparent by construction, so EVERY ROW ASSERTS THE ARM
#  BY NAME AS WELL AS THE VALUE: the tags of the KINDARM lines between a row's
#  own MARK pair, compared as a string. A missing arm reads as "" and fails the
#  rows that want one; R2a wants "" and is paired with R2b, which wants kE.
#  Armed by INCANT_KIND_PROBE (measureKindArm), for these two runs only.
#  H7, measured on the fixture alone 2026-09-25: with the member unregistered
#  every KINDARM goes and every value stays the same.
kindArms () {                   # kindArms <file> <region>  -> tags, space-joined
    awk -v r="$2" '$0 ~ "^MARK "r" begin" {on=1; next} $0 ~ "^MARK "r" end" {on=0}
        on && /^KINDARM / { sub(/^.*tag=/,""); sub(/ .*/,""); t = t (t==""?"":" ") $0 }
        END {print t}' "$1"
}
kindRow () {                    # kindRow <label> <got> <want>
    if [ "$2" = "$3" ]; then echo "  ok    $1 = [$3]"; green=$((green+1))
    else echo "  FAIL  $1 -- got [$2] want [$3]"; fail=1; fi
}
export INCANT_KIND_PROBE=1
run1 kindT "$T/kind";        check "kindT runs" 0 $?
run1 kindJitT "$T/kindj";    check "kindJitT runs" 0 $?
unset INCANT_KIND_PROBE
sentinel "kindT sentinel" "$T/kind" "KINDT SENTINEL"
sentinel "kindJitT sentinel" "$T/kindj" "KINDJITT SENTINEL"
#  ⚠ RE-PINNED 2026-09-25 (FINISH += batch 1): the string member '+=isSTRING' now
#  takes kB, so every member of the mixed walk names an arm -- one per member, per
#  pass. kindLiftT carries WHICH member by name; this row reads the tags.
kindRow "kindT R1 mixed-kind walk: arms"     "$(kindArms "$T/kind" R1)"  "kA kB kC"
kindRow "kindT R1 mixed-kind walk: values"   "$(grep '^R1 value' "$T/kind" | awk '{print $3}' | tr '\n' ' ')" "3 x2 5 "
#  ⚠ RE-PINNED 2026-09-25 (FINISH +=): the count member now handles an EMPTY target
#  itself -- pick step 4b, the argument's kind -- instead of handing it back to
#  opPlusEQ, so the first fire names its arm. The value row below is unmoved.
kindRow "kindT R2a empty target, 1st fire: arms" "$(kindArms "$T/kind" R2a)" "kE"
kindRow "kindT R2a empty target, 1st fire: value" "$(grep '^R2a value' "$T/kind" | awk '{print $3}')" "4"
kindRow "kindT R2b now-typed, 2nd fire: arms"    "$(kindArms "$T/kind" R2b)" "kE"
kindRow "kindT R2b now-typed, 2nd fire: value"   "$(grep '^R2b value' "$T/kind" | awk '{print $3}')" "10"
kindRow "kindT R4 no-space +=: arms"         "$(kindArms "$T/kind" R4)"  "kR4"
kindRow "kindT R4 no-space +=: value"        "$(grep '^R4 value' "$T/kind" | awk '{print $3}')" "9"
kindRow "kindJitT R3 values jit1 jit2 oracle" "$(grep '^R3 ' "$T/kindj" | awk '{print $NF}' | tr '\n' ' ')" "8 17 8 "
#  ⚠ RE-PINNED 2026-09-25: the pick runs at RUN time, so the arm fires once per
#  FIRE -- jit, refire, oracle -- where it used to fire once at EMIT and never on
#  a refire ("kjN kjN "). That is ruling 5's "per fire" now true on both roads.
kindRow "kindJitT R3 arms (jit, refire, oracle)" "$(grep '^KINDARM ' "$T/kindj" | sed 's/^.*tag=//; s/ .*//' | tr '\n' ' ')" "kjN kjN kjN "
kindRow "kindJitT R3 degrade count"          "$(grep -o 'jitDegrade count = [0-9]*' "$T/kindj" | awk '{print $NF}')" "0"


#  ---------------------------------------------------------------------------
#  kindHolderT / kindHolderJitT -- += ON A HOLDER: THE REFUSAL STANDS (Tony,
#  2026-09-25). checkOP asks getDataType, which refuses on a group holder;
#  opPlusEQ then answers from its default arm. Each row COUNTS a named line
#  inside its own MARK region, so a vanished line reads 0 and fails (H4).
#  The jitted road now refuses once per FIRE, as the interpreted road does (the
#  run-time call-through, 2026-09-25); it refused once per COMPILE before that.
#  H7, measured 2026-09-25: with the member unregistered, hasMembers is false,
#  checkOP never runs, and every refusal row goes red while the arm rows hold.
kindCount () {                  # kindCount <file> <region> <fixed text> -> count
    awk -v r="$2" -v t="$3" '$0 ~ "^MARK "r" begin" {on=1; next} $0 ~ "^MARK "r" end" {on=0}
        on && index($0,t) {n++} END {print n+0}' "$1"
}
KREF="ERROR getDataType on kH -- holds a group; say *"
KARM="ERROR Operator += failed on kH"
KDEG="+= on an unhandled datA"
export INCANT_KIND_PROBE=1
run1 kindHolderT "$T/kho";       check "kindHolderT runs" 0 $?
run1 kindHolderJitT "$T/khj";    check "kindHolderJitT runs" 0 $?
unset INCANT_KIND_PROBE
sentinel "kindHolderT sentinel" "$T/kho" "KINDHOLDERT SENTINEL"
sentinel "kindHolderJitT sentinel" "$T/khj" "KINDHOLDERJITT SENTINEL"
kindRow "kindHolderT fire 1: refusal, opPlusEQ default arm" "$(kindCount "$T/kho" H1 "$KREF") $(kindCount "$T/kho" H1 "$KARM")" "1 1"
kindRow "kindHolderT fire 2: refusal, opPlusEQ default arm" "$(kindCount "$T/kho" H2 "$KREF") $(kindCount "$T/kho" H2 "$KARM")" "1 1"
kindRow "kindHolderT values after fires 1 and 2 (holder source)" "$(grep '^H[12] holder' "$T/kho" | awk '{print $3, $5}' | tr '\n' ' ')" "5 5 5 5 "
#  ⚠ RE-PINNED 2026-09-25, Tony's ruling (+= per fire on the jitted road, no
#  degrade): the pick is fired at RUN time through jitOpFireRT, so the refusal
#  and opPlusEQ's default arm print once per FIRE -- compile-fire and refire
#  alike -- matching the interpreted road, and nothing degrades. These two rows
#  read "1 1 / 0 1" while the jitted road refused once per COMPILE.
kindRow "kindHolderJitT jit fire 1: refusal, arm, degrade" "$(kindCount "$T/khj" HJ1 "$KREF") $(kindCount "$T/khj" HJ1 "$KARM") $(kindCount "$T/khj" HJ1 "$KDEG")" "1 1 0"
kindRow "kindHolderJitT refire: refusal, arm, nothing-compiled" "$(kindCount "$T/khj" HJ2 "$KREF") $(kindCount "$T/khj" HJ2 "$KARM") $(kindCount "$T/khj" HJ2 "NOTHING COMPILED YET")" "1 1 0"
kindRow "kindHolderJitT oracle: refusal, opPlusEQ default arm" "$(kindCount "$T/khj" HI "$KREF") $(kindCount "$T/khj" HI "$KARM")" "1 1"
kindRow "kindHolderJitT values jit1 jit2 oracle (holder)" "$(grep -E '^H(J1|J2|I) holder' "$T/khj" | awk '{print $3}' | tr '\n' ' ')" "5 5 5 "


#  ---------------------------------------------------------------------------
#  kindJ1T / kindJ2T -- += ON THE JITTED ROAD, PER FIRE (Tony's ruling,
#  2026-09-25). Each body is compiled ONCE and fired twice, jitted beside
#  interpreted; every pass is asserted by value AND by arm, and degrade is 0.
#  J1 is the row a baked pick fails: the kind changes within one compiled body.
#  J2 is compiled while its target is empty.
export INCANT_KIND_PROBE=1
run1 kindJ1T "$T/kj1";   check "kindJ1T runs" 0 $?
run1 kindJ2T "$T/kj2";   check "kindJ2T runs" 0 $?
unset INCANT_KIND_PROBE
sentinel "kindJ1T sentinel" "$T/kj1" "KINDJ1T SENTINEL"
sentinel "kindJ2T sentinel" "$T/kj2" "KINDJ2T SENTINEL"
kjv () { awk -v h="$2" '$0 ~ "^"h"( |$)" {on=1; next} /^J1 (jit|interp)/ {on=0} on && /^J1 value/ {printf "%s ", $3}' "$1"; }
kindRow "kindJ1T jit fire 1: values"   "$(kjv "$T/kj1" 'J1 jit fire 1')"      "3 x2 5 "
kindRow "kindJ1T jit fire 2: values"   "$(kjv "$T/kj1" 'J1 jit fire 2')"      "5 x22 7 "
kindRow "kindJ1T interpreted 1 and 2: values" "$(kjv "$T/kj1" 'J1 interpreted 1')/$(kjv "$T/kj1" 'J1 interpreted 2')" "3 x2 5 /5 x22 7 "
#  ⚠ RE-PINNED 2026-09-25 (FINISH += batch 1): the string member now takes kjB/kjiB on
#  both roads, so each pass names all three; values unmoved.
kindRow "kindJ1T arms jit1 jit2 int1 int2" "$(kindArms "$T/kj1" J1jit1)/$(kindArms "$T/kj1" J1jit2)/$(kindArms "$T/kj1" J1int1)/$(kindArms "$T/kj1" J1int2)" "kjA kjB kjC/kjA kjB kjC/kjiA kjiB kjiC/kjiA kjiB kjiC"
kindRow "kindJ1T degrade count"         "$(grep -o 'jitDegrade count = [0-9]*' "$T/kj1" | awk '{print $NF}')" "0"
kindRow "kindJ2T values jit1 jit2 int1 int2" "$(grep -E '^J2 (jit fire|interpreted) [12]' "$T/kj2" | awk '{print $NF}' | tr '\n' ' ')" "4 10 4 10 "
#  ⚠ RE-PINNED 2026-09-25 (FINISH +=): the empty-target first fire now names the
#  count member on both roads (pick step 4b); values 4 10 4 10 unmoved.
kindRow "kindJ2T arms jit1 jit2 int1 int2" "$(kindArms "$T/kj2" J2jit1)/$(kindArms "$T/kj2" J2jit2)/$(kindArms "$T/kj2" J2int1)/$(kindArms "$T/kj2" J2int2)" "kjE/kjE/kjI/kjI"
kindRow "kindJ2T degrade count"         "$(grep -o 'jitDegrade count = [0-9]*' "$T/kj2" | awk '{print $NF}')" "0"
kindRow "kindHolderJitT degrade count"  "$(grep -o 'jitDegrade count = [0-9]*' "$T/khj" | awk '{print $NF}')" "0"


#  ---------------------------------------------------------------------------
#  kindSRT -- STORE-THEN-READ ACROSS THE += CALL-THROUGH (2026-09-25). Compiled
#  once, fired twice, jitted beside interpreted. The LOCAL row is the one that
#  found the frame-slot KIND gap (jitted read 2 on fire 1 where interpreted read
#  7 -- that run is its negative control); gJitFrameAssigned is the fix.
#  ⚠ THE EMPTY ROW IS PINNED AS A MEASURED DIVERGENCE, NOT A CLAIM (H7's other
#  half): a jitted action local keeps its value across fires where the
#  interpreted road clears it, with or without +=. Jitted 2 4, interpreted 2 2.
#  If the frame model is fixed this row goes red and re-pins to "2 2 / 2 2".
export INCANT_KIND_PROBE=1
run1 kindSRT "$T/ksr";   check "kindSRT runs" 0 $?
unset INCANT_KIND_PROBE
sentinel "kindSRT sentinel" "$T/ksr" "KINDSRT SENTINEL"
ksr () { grep "^SR $2 " "$1" | awk -v c="$3" '{for(i=1;i<=NF;i++) if ($i==c) print $(i+1)}'; }
kindRow "kindSRT local: jit1 jit2 / int1 int2"  "$(ksr "$T/ksr" 'jit 1' local) $(ksr "$T/ksr" 'jit 2' local) / $(ksr "$T/ksr" 'int 1' local) $(ksr "$T/ksr" 'int 2' local)" "7 12 / 7 12"
kindRow "kindSRT field: jit1 jit2 / int1 int2"  "$(ksr "$T/ksr" 'jit 1' field) $(ksr "$T/ksr" 'jit 2' field) / $(ksr "$T/ksr" 'int 1' field) $(ksr "$T/ksr" 'int 2' field)" "7 9 / 7 9"
kindRow "kindSRT EMPTY local (PINNED DIVERGENCE): jit / int" "$(ksr "$T/ksr" 'jit 1' empty) $(ksr "$T/ksr" 'jit 2' empty) / $(ksr "$T/ksr" 'int 1' empty) $(ksr "$T/ksr" 'int 2' empty)" "2 4 / 2 2"
kindRow "kindSRT degrade count"  "$(grep -o 'jitDegrade count = [0-9]*' "$T/ksr" | awk '{print $NF}')" "0"


#  ---------------------------------------------------------------------------
#  kindCellsT -- the two += cells no fixture reached (Amendment 2, 2026-09-25),
#  PINNED AS THEY BEHAVE TODAY by the branch witness: node onto an empty field
#  (F), node and count onto a bin (C). Re-pins to the structural member's name
#  when it lands; the lengths must not move.
klArms () {                     # klArms <file> <region> -> arm per fire, in walk order
    awk -v r="$2" '$0 ~ "^MARK "r" begin" {on=1; next} $0 ~ "^MARK "r" end" {on=0}
        on && /^KINDARM / { a=$2; sub(/^opPlusEQ/,"",a); printf "%s ", a }
        on && /^PEQBRANCH / { printf "P%s ", $2 }' "$1"
}
peqBranch () {                  # peqBranch <file> <region> -> branch letters
    awk -v r="$2" '$0 ~ "^MARK "r" begin" {on=1; next} $0 ~ "^MARK "r" end" {on=0}
        on && /^PEQBRANCH / {printf "%s", $2}' "$1"
}
export INCANT_PEQ_PROBE=1 INCANT_KIND_PROBE=1
run1 kindCellsT "$T/kcel";   check "kindCellsT runs" 0 $?
unset INCANT_PEQ_PROBE INCANT_KIND_PROBE
sentinel "kindCellsT sentinel" "$T/kcel" "KINDCELLST SENTINEL"
#  ⚠ RE-PINNED 2026-09-25 (FINISH += batch 3): the three cells reach the structural
#  member by name -- C4 through pick step 4c (a dataless node onto an EMPTY field),
#  C1n and C1c through step 1 (a bin). The branch letter goes blank because opPlusEQ
#  is no longer reached; THE LENGTHS DID NOT MOVE, which is the claim.
kindRow "kindCellsT C4 node onto EMPTY: branch, arm, length" "[$(peqBranch "$T/kcel" C4)] $(klArms "$T/kcel" C4)$(grep '^C4 length' "$T/kcel" | awk '{print $NF}')" "[] struct 1"
kindRow "kindCellsT C1n node onto BIN: branch, arm, length" "[$(peqBranch "$T/kcel" C1n)] $(klArms "$T/kcel" C1n)$(grep '^C1n length' "$T/kcel" | awk '{print $NF}')" "[] struct 2"
kindRow "kindCellsT C1c count onto BIN: branch, arm, length" "[$(peqBranch "$T/kcel" C1c)] $(klArms "$T/kcel" C1c)$(grep '^C1c length' "$T/kcel" | awk '{print $NF}')" "[] struct 3"


#  ---------------------------------------------------------------------------
#  kindLiftT -- FINISH += (Tony, 2026-09-25). Every kind in one walk, jitted
#  (compiled once, fired twice) beside interpreted (twice). VALUES are pinned and
#  must never move; ARMS are the member each target reached (its name) or the
#  opPlusEQ branch letter (P+letter) -- they move from letters to names as each
#  batch registers, and nowhere else. Stak depth is read before each fire.
klVals () {                     # klVals <file> <fire> -> value per member
    awk -v f="$2" '$0=="KL SHOW "f" " || $0=="KL SHOW "f {on=1; next} /^MARK |^KL LIST|^KL SHOW/ {on=0}
        on && /^KL value/ { v=$3; if (index($0,"toString")) v="stak"; if ($NF>0) v="len" $NF; printf "%s ", v }' "$1"
}
klArms () {                     # klArms <file> <region> -> arm per fire, in walk order
    awk -v r="$2" '$0 ~ "^MARK "r" begin" {on=1; next} $0 ~ "^MARK "r" end" {on=0}
        on && /^KINDARM / { a=$2; sub(/^opPlusEQ/,"",a); printf "%s ", a }
        on && /^PEQBRANCH / { printf "P%s ", $2 }' "$1"
}
klStak () { awk -v r="$2" '$0 ~ "^MARK "r" begin" {on=1; next} $0 ~ "^MARK "r" end" {on=0}
        on && /K data=|tag=k[ij]K / { for(i=1;i<=NF;i++) if ($i ~ /^sdepth=/) {sub(/sdepth=/,"",$i); print $i} }' "$1"; }
export INCANT_KIND_PROBE=1 INCANT_PEQ_PROBE=1
run1 kindLiftT "$T/klift";   check "kindLiftT runs" 0 $?
unset INCANT_KIND_PROBE INCANT_PEQ_PROBE
sentinel "kindLiftT sentinel" "$T/klift" "KINDLIFTT SENTINEL"
KLV1="3 3.5 s2 2 stak 2 len2 len2 "
KLV2="5 5.5 s22 22 stak 4 len3 len3 "
kindRow "kindLiftT values jit fire 1"    "$(klVals "$T/klift" J1)" "$KLV1"
kindRow "kindLiftT values jit fire 2"    "$(klVals "$T/klift" J2)" "$KLV2"
kindRow "kindLiftT values interpreted 1" "$(klVals "$T/klift" I1)" "$KLV1"
kindRow "kindLiftT values interpreted 2" "$(klVals "$T/klift" I2)" "$KLV2"
kindRow "kindLiftT list args jit1 jit2 int1 int2" "$(grep '^KL LIST' "$T/klift" | sed 's/^KL LIST [JI][12] *//' | tr -s ' ' | tr '\n' '|')" "a b c / s a b |a b c a b c / s a b a b |a b c / s a b |a b c a b c / s a b a b |"
kindRow "kindLiftT stak depth before each fire J1 J2 I1 I2" "$(klStak "$T/klift" J1) $(klStak "$T/klift" J2) $(klStak "$T/klift" I1) $(klStak "$T/klift" I2)" "0 1 0 1"
#  THE ARMS -- pinned per batch. Batch 1: isCOUNT, isNUMBER, isSTRING (+isTOKEN) --
#  the number and the string leave the switch, and BOTH list rows (4a onto the
#  empty field, A onto the string) name the string member.
#  Batch 2: + isBUFFER, isSTAK -- the switch is empty of every armed kind.
#  Batch 3: + struct -- the field with MEMBERS (step 3) and the BIN (step 1) name
#  the structural member. No opPlusEQ branch letter is left in the walk.
KLA="isCOUNT isNUMBER isSTRING isBUFFER isSTAK isCOUNT struct struct isSTRING isSTRING "
kindRow "kindLiftT arms jit fire 1"      "$(klArms "$T/klift" J1)" "$KLA"
kindRow "kindLiftT arms jit fire 2"      "$(klArms "$T/klift" J2)" "$KLA"
kindRow "kindLiftT arms interpreted 1"   "$(klArms "$T/klift" I1)" "$KLA"
kindRow "kindLiftT arms interpreted 2"   "$(klArms "$T/klift" I2)" "$KLA"
kindRow "kindLiftT degrade count"        "$(grep -o 'jitDegrade count = [0-9]*' "$T/klift" | awk '{print $NF}')" "0"


#  ---------------------------------------------------------------------------
#  THE GRAFT (FINISH += Amendment 2): `WardeD += PfCoutGraft;` -- a RULE with no
#  data but with members -- reaches the structural member by pick step 3 and
#  appends, exactly as branch F did. printPop pins its OUTPUT; this row pins the
#  ARM, twice (cout and cerr grafts). Interpreted only: the graft is a top-level
#  statement, so it has no jitted body to compile.
INCANT_KIND_PROBE=1 $B "$(ip printFamilyNew)" > "$T/pfn" 2>&1; check "printFamilyNew runs (graft arm)" 0 $?
kindRow "printFamilyNew graft: arms on WardeD" "$(grep '^KINDARM ' "$T/pfn" | grep 'tag=WardeD ' | awk '{print $2}' | tr '\n' ' ')" "opPlusEQstruct opPlusEQstruct "


#  ---------------------------------------------------------------------------
#  nullAccessT -- the seven accessors that lawfully answer NULL (nullAccessorDeref,
#  2026-09-25). Before the guard each segfaulted on opDot's tail (born fb9e4de,
#  2026-09-08); the sentinel sits after all seven, so ANY one crashing takes every
#  later row and the sentinel with it -- a fix for nexT alone cannot pass.
#  H7, measured: guard removed -> exit 139, rows gone; restored -> all green.
run1 nullAccessT "$T/nacc";   check "nullAccessT runs (a lawful null does not crash)" 0 $?
sentinel "nullAccessT sentinel (all seven survived)" "$T/nacc" "NULLACCESST SENTINEL"
naRow () { kindRow "nullAccessT $1" "$(grep -E "^NA $1 +[0-9]+ *\$" "$T/nacc" | awk '{print $NF}')" "$2"; }
naRow "parenT" 0; naRow "registrY" 0
naRow "nexT on the LAST term" 0; naRow "nexT on the FIRST term" 1
naRow "prioR on the FIRST term" 0; naRow "prioR on the LAST term" 1
naRow "firsT" 0; naRow "firsT on a list" 1
naRow "lasT" 0; naRow "lasT on a list" 1
naRow "firstMembeR" 0; naRow "firstMembeR on a list" 1


#  ---------------------------------------------------------------------------
#  omModT -- OBJECT MODEL STROKE 1 (docs/objectModel.md): A MATCH MODIFIER IS A FACT ABOUT ONE
#  REFERENCE. `_ { }` `%` `&` used to land on the BODY every reference shares with its rule, so
#  SetBrackets' `rightBrace}` unguarded Braced's and Limit's rightBrace too. Born RED on the
#  instrument commit (every rightBrace and every OmA reference read isUnGuarded 1, OmA's body
#  pct 1 ptr 1). isUnGuarded is the predicate the guard test calls, so the rows read what the
#  parser reads. H7: revert modify()'s instance writes alone and OM-1/OM-2 go red.
run2 omModT "$T/om.o" "$T/om.e"; check "omModT runs" 0 $?
sentinel "omModT sentinel" "$T/om.e" "OMMODT SENTINEL"
omv () { grep "^MODSOF $1 in $2 " "$T/om.e" | sed -n "s/.* $3=\([0-9-]*\).*/\1/p" | head -1; }
kindRow "omModT OM-1 SetBrackets' rightBrace} is unguarded on its own instance" "$(omv rightBrace SetBrackets modUnGuarded)/$(omv rightBrace SetBrackets isUnGuarded)" "1/1"
kindRow "omModT OM-1 Braced's rightBrace is NOT unguarded (no leak)" "$(omv rightBrace Braced isUnGuarded)" "0"
#  RETIRED 2026-09-28 with the Limit rule itself: "omModT OM-1 Limit's rightBrace is NOT unguarded (no
#  leak)" -- the reference no longer exists. Its assertion lives on in the Braced row above, which asks the
#  same question of the other non-declaring reference to the same shared body.
kindRow "omModT OM-2 OmA% : modPercent on the instance, body pct untouched" "$(omv OmA OmP modPercent)/$(omv OmA OmP pct)" "1/0"
kindRow "omModT OM-2 OmA& : modPointer on the instance, body ptr untouched" "$(omv OmA OmQ modPointer)/$(omv OmA OmQ ptr)" "1/0"
kindRow "omModT OM-2 OmA_ : modUnGuarded on the instance, and isUnGuarded reads it" "$(omv OmA OmU modUnGuarded)/$(omv OmA OmU isUnGuarded)" "1/1"
kindRow "omModT OM-2 plain OmA in OmN carries none of the three" "$(omv OmA OmN isUnGuarded)/$(omv OmA OmN pct)/$(omv OmA OmN ptr)" "0/0/0"
omd () { grep "^OMDRIVE  $1 matched=" "$T/om.e" | awk '{print $5"/"$7}'; }
kindRow "omModT OM-3 drives OmP ap / OmQ aq / OmU au / OmN an / OmN xn" "$(omd 'OmP ap') $(omd 'OmQ aq') $(omd 'OmU au') $(omd 'OmN an') $(omd 'OmN xn')" "1/2 1/2 1/2 1/2 0/0"

#  ---------------------------------------------------------------------------
#  leafClassT -- OBJECT MODEL STROKE 1b (F-O23): A LEAF'S PARSE METHOD IS WHAT THE RULE IMPLIES. The walk
#  used to classify a leaf from the FIRST reference it reached (its { }) and install that on the shared
#  body, so which reference was walked first decided every reference's parse. Born RED on trunk:
#  SetBrackets [abc] read 0/0 on the new road (Limit's plain rightBrace- walked first); with Limit gone,
#  Braced [1] read 1/2 instead. H7: drop `&& !field.isCopy` in setParseWalk and LC-2 goes red.
run2 leafClassT "$T/lc.o" "$T/lc.e"; check "leafClassT runs" 0 $?
sentinel "leafClassT sentinel" "$T/lc.e" "LEAFCLASST SENTINEL"
lcd () { awk -v want="$1" '/^LC NEW ROAD/{nr=1} /^LCDRIVE/ { line=$0; sub(/^LCDRIVE  /,"",line); split(line,a," matched="); if (a[1]==want) { if (nr) nw=$(NF-2)"/"$NF; else od=$(NF-2)"/"$NF } } END { print od" "nw }' "$T/lc.e"; }
kindRow "leafClassT LC-1 rightBrace's shared body method is the rule's: a literal" "$(grep -oE 'MODSOF rightBrace in Grokking .*bodyMethod=[a-zA-Z]+' "$T/lc.e" | sed 's/.*bodyMethod=//')" "parseString"
kindRow "leafClassT LC-2 SetBrackets [abc]: old road / new road (rightBrace} parses up-to)" "$(lcd 'SetBrackets [abc]')" "1/5 1/5"
kindRow "leafClassT LC-3 SetBrackets []: old road / new road" "$(lcd 'SetBrackets []')" "1/2 1/2"
kindRow "leafClassT LC-4 Braced [1]: old road / new road (plain rightBrace keeps its ])" "$(lcd 'Braced [1]')" "1/3 1/3"
#  LC-5 WAS PINNED AT A KNOWN DIVERGENCE (F-O25, QuotE 'abc' 0/0 on the new road). RE-PINNED 2026-09-29 (H6):
#  Tony's QuotE respell (0f24004) fixed it -- two fixed-close members need no back-reference, and the new road
#  now reads 1/5 like the old.
kindRow "leafClassT LC-5 QuotE 'abc': old road / new road (F-O25 fixed by 0f24004)" "$(lcd "QuotE 'abc'")" "1/5 1/5"
#  LC-6 (2026-09-29): a DOUBLE-quoted QuotE on the new road -- F-O37, which exited 139 until 0f24004. No row drove
#  it before; H7: on the pre-0f24004 binary the fixture dies at this drive, the sentinel is missing, and this row reads red.
kindRow "leafClassT LC-6 QuotE \"abc\": old road / new road (F-O37 fixed by 0f24004)" "$(lcd 'QuotE "abc"')" "1/5 1/5"

#  ---- propGetT: A KANT SUBSCRIPT READS A PROPERTY (SEQ 223 item 2, 2026-09-29) ----
#  field["name"] is opGet -> get(String), which searches terms then the property list (stroke 3). PG-1 reads
#  QuotE's actor (a property) by subscript; PG-2 is the miss (0) and PG-3 a term, the non-zero sibling; PG-4
#  walks QuotE's terms and must read exactly QuotE1 QuotE2, so PG-1 came from the property list.
#  H7 (recorded in the fixture): without get's property fallback the run voids -- no PG row, no sentinel.
run2 propGetT "$T/pg.o" "$T/pg.e"; check "propGetT runs" 0 $?
sentinel "propGetT sentinel" "$T/pg.e" "PROPGET SENTINEL"
kindRow "propGetT PG-1 QuotE[\"builtinActoR\"] reads the property" "$(grep '^PG-1 ' "$T/pg.e" | awk '{print $NF}')" "builtinActoR"
#  missPrint SEQ 329 R1 (Tony): the miss is pinned EXPLICITLY -- if *x printing HIT, else MISS -- because a null inside a
#  juxtaposed print item prints printField's falseResult (0), not the lookup (SEQ 328 R2). Each miss has a HIT control.
kindRow "propGetT PG-2 a missing name reads MISS" "$(grep '^PG-2 ' "$T/pg.e" | awk '{print $NF}')" "MISS"
kindRow "propGetT PG-2c control: a present name reads HIT" "$(grep '^PG-2c ' "$T/pg.e" | awk '{print $NF}')" "HIT"
kindRow "propGetT PG-3 a term reads by subscript (non-zero sibling of PG-2)" "$(grep '^PG-3 ' "$T/pg.e" | awk '{print $NF}')" "QuotE1"
kindRow "propGetT PG-4 QuotE's terms, walked" "$(grep '^PG-4 ' "$T/pg.e" | awk '{print $NF}' | tr '\n' ' ')" "QuotE1 QuotE2 "

#  ---- propOpT: THE PROPERTY OPERATORS +< (addProperty) AND =< (getProperty) (SEQ 224, 2026-09-29) ----
#  +< files on the property list, never among the terms; =< reads it back; a miss reads 0. PO-4 is the groupList
#  proof (only the +% child is a term). PO-5/PO-6 make the term/property collision answerable by VALUE (both nodes
#  are tagged BlocK). PO-7..9: on the live grammar StatemenT's BlocK is a term and StatemenT carries no BlocK
#  property at rest (its body sits on its builtinActoR carrier), while =< does reach its builtinActoR.
#  PO-3 is INTENDED BEHAVIOUR (SEQ 225 R1, 2026-09-29): =% and the subscript read BY NAME -- terms first, then
#  properties -- so =% answers the property here; =< reads properties only. Writes stay explicit (+% attributes, +<
#  properties). Mechanism: getAttribute is get(name) filtered by isAttribute, and addProperty sets isAttribute.
#  H7: on the commit before SEQ 224 (+< and =< unregistered) the fixture's first action does not parse -- every
#  row below is red.
run2 propOpT "$T/po.o" "$T/po.e"; check "propOpT runs" 0 $?
sentinel "propOpT sentinel" "$T/po.e" "PROPOP SENTINEL"
_po () { grep "^$1 " "$T/po.e" | awk '{print $NF}' | tr '\n' ' ' | sed 's/ $//'; }
kindRow "propOpT PO-1 +< files, =< reads it back by value" "$(_po PO-1)" "KID"
kindRow "propOpT PO-2 =< a miss reads MISS" "$(_po PO-2)" "MISS"
kindRow "propOpT PO-2c control: the filed property reads HIT" "$(_po PO-2c)" "HIT"
kindRow "propOpT PO-3 =% reads by name: terms first, then properties (intended, SEQ 225 R1)" "$(_po PO-3)" "poKid"
kindRow "propOpT PO-4 host's terms are the +% child only -- +< is not on groupList" "$(_po PO-4)" "poTerm"
kindRow "propOpT PO-5 collision: host[BlocK] answers the TERM" "$(_po PO-5)" "TERM"
kindRow "propOpT PO-6 collision: host =< BlocK answers the PROPERTY" "$(_po PO-6)" "PROP"
kindRow "propOpT PO-7 StatemenT[BlocK] is the grammar term" "$(_po PO-7)" "BlocK"
kindRow "propOpT PO-8 StatemenT =< BlocK: no BlocK property at rest, MISS" "$(_po PO-8)" "MISS"
kindRow "propOpT PO-8c control: StatemenT =< builtinActoR reads HIT" "$(_po PO-8c)" "HIT"
kindRow "propOpT PO-9 StatemenT =< builtinActoR reaches its real property" "$(_po PO-9)" "builtinActoR"

#  ---- macroStrip: THE RULE-SIDE isMacro CENSUS, PINNED (SEQ 225, 2026-09-29) ----
#  The rule side of isMacro is stripped: RuleStuff.hasMacro, getWhatFollows' and setTestMatch's isMacro arms,
#  parse()'s setMacroValue call, and setMacroValue itself; incant/grammar's `$` QuotE line with them. The count
#  was measured ZERO first -- W1 0, RR1 0/257, RR2 0/258, RR3 0/258 across the fleet (0f24004's certificate).
#  MX-1 is the source census of the stripped names and must read 0. MX-2 is its non-zero sibling: the isMacro
#  sites that STAY -- modify's `$` arm (Tony, 2026-09-28), the `macro` command, aCTionDefinE's three macro-
#  definition reads, and the GroupBody flag -- so a grep that silently matched nothing cannot pass MX-1.
#  H7: on the commit before the strip MX-1 reads 9 (7 hasMacro/setMacroValue lines + 2 isMacro arms).
_msR=$(cat *.twk *.rtn | grep -cE 'hasMacro|setMacroValue')
_msR=$((_msR + $(cat RuleStuff.twk GroupItem.twk | grep -c 'isMacro')))
_msN=$(cat *.twk *.rtn | grep -c 'isMacro')
kindRow "macroStrip MX-1 rule-side hasMacro/setMacroValue/isMacro sites in source" "$_msR" "0"
#  RE-PINNED 6 -> 8, 2026-11-06: Tony's offline isMacrO read and write in Instruct.rtn (opDot case 47, setGroupField case 47), both field flags, neither on the rule side.
kindRow "macroStrip MX-2 the non-rule isMacro sites that stay (anti-vacuity for MX-1)" "$_msN" "8"

#  ---- ruleOfT: STROKE 4.1 -- THE INSTANCE -> RULE LINK IS WRITTEN (SEQ 227, 2026-09-29) ----
#  GroupItem.ruleOf is set by the copy constructor on EVERY copy, aimed at the ORIGINAL (a copy of a copy takes its
#  source's ruleOf). ruleOfCensus walks every node reachable from the registries (terms AND properties) and from its
#  argument -- at rest, after a tell() (labels, and a <- data copy), and after parser(Start) + a compiled action.
#  RO-1 the invariants read 0 in all three phases: ruleOf set exactly where isCopy is, never aimed at a copy, same
#  body. RO-2/3 are their non-zero siblings: copies and labels were really in the walk. RO-4 pins the 17
#  cross-registry copies by name -- classified in recon 17 (SEQ 227 R2), NOT ruled, nothing changed.
#  H7: on the commit before 4.1 there is no ruleOfCensus (no RULEOF line); with the root chase removed (a copy of a
#  copy aims at its source) RO-1 reads aimsAtCopy > 0; with the write removed, missingOnCopy == copies.
run2 ruleOfT "$T/ro.o" "$T/ro.e"; check "ruleOfT runs" 0 $?
sentinel "ruleOfT sentinel" "$T/ro.e" "RULEOF SENTINEL"
#  RE-PINNED 2026-09-29 (stroke 4.2, SEQ 228): isCopy is deleted, so RO-1 can no longer compare ruleOf with it. It
#  asserts the ruleOf-only invariants instead: never aimed at a copy, same body as the original, and ONE ROOT PER BODY
#  (rootConflict) -- only the copy constructor shares a body (census of `groupBody =` writes), so "set on every copy"
#  becomes "every node on a shared body names the same original". The 4.1 form held (0 over three phases) the day
#  before, which is what licenses the replacement. H7: root chase removed -> aimsAtCopy > 0; write removed ->
#  rootConflict > 0 (every copy names itself as a second root).
kindRow "ruleOfT RO-1 ruleOf-only invariants, three phases: never on a copy's copy, same body, one root per body" "$(grep -c 'aimsAtCopy=0 bodyMismatch=0 rootConflict=0' "$T/ro.e")" "3"
_roc=$(grep -m1 '^RULEOF nodes' "$T/ro.e" | sed 's/.* copies=\([0-9]*\).*/\1/')
kindRow "ruleOfT RO-2 copies at rest > 300 (anti-vacuity for RO-1)" "$([ "${_roc:-0}" -gt 300 ] && echo yes || echo "no ($_roc)")" "yes"
_rol=$(grep '^RULEOF nodes' "$T/ro.e" | tail -1 | sed 's/.* labels=\([0-9]*\).*/\1/')
kindRow "ruleOfT RO-3 labels in the walk after parser(Start) > 100 (anti-vacuity: labels were censused)" "$([ "${_rol:-0}" -gt 100 ] && echo yes || echo "no ($_rol)")" "yes"
#  RE-PINNED 2026-10-29 (Tony, SEQ 458 R0): 17 -> 16, UnitTests/counter dropped -- UnitTests' counter is its own node since define-own (Shape A).
kindRow "ruleOfT RO-4 the 23 cross-registry copies, by name (16 + kantGrammar's seven borrowed leaf rules and branch words, since utilities loads kantGrammar: re-pinned 2026-11-27, kantgrammar-once)" "$(awk '/RO-PHASE rest/{f=1} /RO-PHASE tell/{f=0} f && /RULEOF XREG/ {print $3}' "$T/ro.e" | tr '\n' ' ')" "Grokking/break Grokking/continue Grokking/return KantGrammar/ANYtoken KantGrammar/NumbeR KantGrammar/QuotE KantGrammar/SemI KantGrammar/break KantGrammar/continue KantGrammar/return Keywords/define Keywords/new Modifiers/! Modifiers/% Modifiers/& Modifiers/* Modifiers/+ Modifiers/- Modifiers/< Modifiers/? Modifiers/@ Modifiers/^ Utilities/parser "
#  RO-5 (stroke 4.2, SEQ 228): isCopy is DELETED -- the zero-reader census. Every *.twk/*.rtn line naming isCopy, less
#  comment lines and the three measure prints whose pinned `isCopy=%d` label now reports ruleOf (pointerT L5a/L5b), must
#  read 0. RO-6 is its non-zero sibling: the code lines that name ruleOf (the copy constructor's write, the four switched
#  readers, the measure prints, the census). H7: on stroke 4.1's commit RO-5 reads 12.
kindRow "ruleOfT RO-5 isCopy code references in source (zero-reader census)" "$(cat *.twk *.rtn | grep 'isCopy' | grep -v 'isCopy=%d' | grep -vc '^[[:space:]]*//')" "0"
#  RE-PINNED 2026-09-29 (stroke 4.3 family 1): 14 -> 18 -- GroupItem.instanceRule() adds four ruleOf lines (its test and
#  return), the reader the definingRule() callers switch onto.
kindRow "ruleOfT RO-6 ruleOf code lines in source (non-zero sibling of RO-5)" "$(cat *.twk *.rtn | grep -v '^[[:space:]]*//' | grep -c 'ruleOf')" "18"
#  RO-7 (stroke 4.3, SEQ 231): the definingRule() ENGINE callers still to switch. Engine callers name their result
#  `definer`; the instruments (canonOf, definersOf) do not, and are not counted. 5 on trunk before 4.3; family 1
#  (runLeafParse, installParseMethod -> instanceRule) leaves 3: parse(), jitFieldMethod, jitShowRecord. Pinned by value
#  and re-pinned per family; the stroke ends when it reads 0.
#  RE-PINNED 2026-09-29 (family 2): 3 -> 2 -- parse()'s definer reads instanceRule(); its value is never read.
#  RE-PINNED 2026-09-29 (family 3, the last): 2 -> 0 -- jitFieldMethod and jitShowRecord read instanceRule(). STROKE 4.3's
#  END STATE: no engine caller of definingRule() is left; the instruments canonOf and definersOf still call it.
#  2026-09-30 (stroke 4.4a): canonOf and definersOf respelled onto instanceRule() and definingRule() DELETED; this row
#  stays pinned at 0 as the record, and cannot move now that the method does not exist.
kindRow "ruleOfT RO-7 definingRule() engine callers left" "$(cat *.twk *.rtn | grep -c 'definer *= .*definingRule()')" "0"
#  RO-8, RO-7's non-zero sibling: the engine callers that now read instanceRule() -- runLeafParse, installParseMethod,
#  parse(), jitFieldMethod, jitShowRecord. A zero in RO-7 asserts nothing unless the callers are shown to exist.
#  RE-PINNED 2026-10-02 (SEQ 260, deepClean D-15): 5 -> 4 -- parse()'s `definer = instanceRule()` was CUT with its
#  unread defStuff (written, never read since stroke 4.3 family 2). Still non-zero: runLeafParse, installParseMethod,
#  jitFieldMethod, jitShowRecord.
#  RE-PINNED 2026-10-06 (stroke 1.4, SEQ 215 R3): 4 -> 2 -- the rule facts moved onto the shared groupBody, so
#  runLeafParse reads the body and no longer looks the definer up, and installParseMethod (a copy from a face onto its
#  definer -- the same body) is RETIRED. Still non-zero: jitFieldMethod and jitShowRecord, which want the definer as a
#  NODE (its name, jitBodyField, jitRunAction), so instanceRule() stays.
kindRow "ruleOfT RO-8 instanceRule() engine callers (non-zero sibling of RO-7)" "$(cat *.twk *.rtn | grep -c 'definer *= .*instanceRule()')" "2"

#  ---------------------------------------------------------------------------
#  ruleTermT -- OBJECT MODEL STROKE 2: "this term takes part as a rule term" is the REFERENCE'S fact (rStuff
#  ruleTerm), never the shared body's. Born RED on the writers-reverted build (the three copy-writers put
#  isRule back on the body): RT-1 and RT-2's masters read bodyIsRule 1. RT-3 is 0/0 on both builds.
run2 ruleTermT "$T/rt.o" "$T/rt.e"; check "ruleTermT runs" 0 $?
sentinel "ruleTermT sentinel" "$T/rt.e" "RULETERMT SENTINEL"
rtv () { grep "^MODSOF $1 in $2 " "$T/rt.e" | sed -n 's/.* bodyIsRule=\([0-9]*\) isRuleTerm=\([0-9]*\).*/\1\/\2/p' | head -1; }
kindRow "ruleTermT RT-1 Keywords/if's body (through IF's reference): bodyIsRule/isRuleTerm" "$(rtv if IF)" "0/1"
kindRow "ruleTermT RT-2 RtL's master is not made a rule by RtR referencing it" "$(rtv RtL RtReg)" "0/0"
kindRow "ruleTermT RT-2 RtR's reference to RtL takes part as a rule term" "$(rtv RtL RtR)" "0/1"
kindRow "ruleTermT RT-3 RtN, referenced by nothing (negative control)" "$(rtv RtN RtReg)" "0/0"
kindRow "ruleTermT RT-4 leftBrace is a rule by REGISTRATION (no punctuation master was this leak's subject)" "$(rtv leftBrace Grokking)" "1/1"

#  ---------------------------------------------------------------------------
#  actorOrderT -- OBJECT MODEL STROKE 3a: a rule's builtinActoR FOLLOWS its real terms. Born RED on
#  trunk e680c77 (12 rules: the bootstrap called setActions() before adding terms, and forward
#  definitions got their actor before the later definition added terms). Counted here in shell from
#  the printed child order, never through an accessor (bear-trap 55). "actors" is the non-zero sibling.
run2 actorOrderT "$T/ao.o" "$T/ao.e"; check "actorOrderT runs" 0 $?
sentinel "actorOrderT sentinel" "$T/ao.o" "ACTORORDER SENTINEL"
#  RESPELLED 2026-09-28 WITH STROKE 3 (sentence, H6): the actor left the term list for the property list, so
#  AO-1 counts actors FOUND BY LOOKUP (33, unchanged in value) and AO-2 counts rules with a builtinActoR
#  anywhere in their child walk (3a's "after the terms" generalised to "not among them"; 0).
aoCount () { awk '
/^AORULE /{r=$2; next}
/^AOACTOR /{act[$2]=1; next}
/^AOCHILD /{if($2=="builtinActoR") bad[r]=1}
END{na=0;nb=0;names="";for(k in act)na++; for(k in bad){nb++; names=names " " k}; print na "/" nb names}' "$T/ao.e"; }
#  RE-PINNED 2026-11-05 32 -> 33 (SEQ 534 R3, := in a define: Grokking gains the literal BindOp and the rule TraiTref): aCTionTraiTref is found by lookup.
#  RE-PINNED 2026-10-15 33 -> 32 (SEQ 361 R0, S4a, sentence): aCTionTokenXP deleted (measured inert, SEQ 358 tap 2), so
#  TokenXP's actor is no longer found by lookup -- the one rule that left the count.
AO=$(aoCount)
kindRow "actorOrderT AO-1 rules whose builtinActoR is found by lookup (non-zero sibling)" "${AO%%/*}" "34"
AOB=${AO#*/}
kindRow "actorOrderT AO-2 rules with a builtinActoR AMONG their children (names follow if any)" "$AOB" "0"

#  ---------------------------------------------------------------------------
#  termCountT -- OBJECT MODEL STROKE 3: artifacts no longer change a rule's term count. Every Grokking
#  rule's list walked at rest and again after parser(Start) + a compiled action; counted in shell.
#  Born RED on 0733d44 (56 rules move; Braced/Parens/QuotE read 4/4/3 at rest against the grammar's 3/3/2).
run2 termCountT "$T/tc.o" "$T/tc.e"; check "termCountT runs" 0 $?
sentinel "termCountT sentinel" "$T/tc.o" "TERMCOUNT SENTINEL"
tcCount () { awk -v want="$1" '/^TCPHASE/{p=$2;next} /^TCR /{r=$2;n[p" "r]+=0;next} /^TCC /{n[p" "r]++; tot[p]++}
 END{ if(want=="differ"){d=0;for(k in n){split(k,a," "); if(a[1]=="rest" && n["after "a[2]]!=n[k]) d++}; print d}
      else if(want=="total") print tot["rest"]+0
      else print n["rest "want]+0 "/" n["after "want]+0 }' "$T/tc.e"; }
kindRow "termCountT TC-0 children counted at rest (non-zero sibling)" "$( [ "$(tcCount total)" -gt 0 ] && echo nonzero || echo zero )" "nonzero"
kindRow "termCountT TC-1 rules whose count moves between rest and after parser(Start) + a compile" "$(tcCount differ)" "0"
kindRow "termCountT TC-2 Braced at rest / after (grammar: leftBrace ExpressioN rightBrace)" "$(tcCount Braced)" "3/3"
kindRow "termCountT TC-3 Parens at rest / after (grammar: leftParen ExpressioN? rightParen)" "$(tcCount Parens)" "3/3"
kindRow "termCountT TC-4 QuotE at rest / after (grammar: tik quoteBody; carries an action)" "$(tcCount QuotE)" "2/2"
#  ⚑ ctlStampT -- P4, THE CONTROL SIGNAL LEAVES THE RETURNED VALUE (SEQ 194, 2026-09-26).
#  aCTionBrancH used to stamp isBranch 1/2/3 on whatever it returned; the kind now rides the
#  ruler slot branchKind (one writer; read by the firing parent; saved/restored at
#  processAction, parseRule's fire and the jit emit walk). CERTIFICATE, controls pinned in the
#  fixture: `continue v;` leaves v at 0 (pre-P4 2), a testing()-compiled `return w;` leaves w
#  at 0 (pre-P4 3). SL-1..3 are the per-bracket slot-leak rows, each red when its bracket's
#  restore is removed (H7, measured -- the fixture's notes). isBrancH is read-only (GF 45).
run1 ctlStampT "$T/cts";   check "ctlStampT runs" 0 $?
sentinel "ctlStampT sentinel" "$T/cts" "CTLSTAMP SENTINEL"
ctRow () { kindRow "ctlStampT $1" "$(grep -E "^CT $1 +[0-9]+ *\$" "$T/cts" | awk '{print $NF}')" "$2"; }
#  RETIRED BY MAPPING 2026-10-02 (T1b): "P4-1 continue v isBranch", "P4-2 compiled return w isBranch", "LV-1 action
#  returned x isBranch" -- the isBranch bit is deleted from GroupBody, so the stamp they watched for cannot be written;
#  their certificate (2 -> 0, 3 -> 0, with the stamp-put-back H7) stands in commit 221f31a.
ctRow "P4-1s continue v loop ran" 2
ctRow "LV-1 action returned value" 7
ctRow "SL-1 loop over a returning action ran" 3
ctRow "SL-2 loop over generated drives ran" 3
ctRow "SL-3 statement after a compile ran" 5
#  THE DRIVE DOORS ARE branchKind FRAMES (SEQ 264). driveStep's bracket is witnessed by the oldRoad do/se rows (bracket
#  removed -> StatemenT|break; old=REFUSED). jitProbeDrive's by probeFrameT: probe-drive `break;` from an action, the
#  next statement must run. H7 (fixture notes): probe AND fire brackets removed -> 0; either present -> 1 (H17 masking).
run1 probeFrameT "$T/pbf";  check "probeFrameT runs" 0 $?
sentinel "probeFrameT sentinel" "$T/pbf" "PROBEFRAME SENTINEL"
kindRow "probeFrameT the statement after a probe drive of break ran" "$(grep '^PB statement after' "$T/pbf" | awk '{print $NF}')" "1"

#  ⚑ retagOwnT -- F-134 (T2): promote's retag renames only a node the parse owns (a minted label, or a fresh node nobody
#  else holds), never the shared `true`, a registry member or a live field. RT TWO's CerR used to return "StatemenT".
#  H7 (fixture notes): the unguarded retag put back -> StatemenT, red.
run1 retagOwnT "$T/rto";   check "retagOwnT runs" 0 $?
sentinel "retagOwnT sentinel" "$T/rto" "RETAGOWN SENTINEL"
kindRow "retagOwnT RT TWO's CerR returns the shared true by its own name" "$(awk '/^RT TWO/{f=1;next} f&&/ADOPTION/{print;exit}' "$T/rto" | sed 's/.*returned=\([^ ]*\).*/\1/')" "true"


#  ⚑ ruleGlobalT -- F-133: a rule action reads a declared global and the global survives the fire. processAction's
#  labelToLocals clear wiped every code attribute the label lacked, globals included (shared body). H7: the ungated
#  clear put back -> RG-1 and RG-2 read the tag, RG-3 does not reach 2, red.
run1 ruleGlobalT "$T/rgl";   check "ruleGlobalT runs" 0 $?
sentinel "ruleGlobalT sentinel" "$T/rgl" "RULEGLOBAL SENTINEL"
kindRow "ruleGlobalT RG-1 the rule action read the global" "$(grep '^RG-1' "$T/rgl" | awk '{print $NF}')" "987654"
kindRow "ruleGlobalT RG-2 the global survived two fires" "$(grep '^RG-2' "$T/rgl" | awk '{print $NF}')" "987654"
kindRow "ruleGlobalT RG-3 a global counter bumped by two fires" "$(grep '^RG-3' "$T/rgl" | awk '{print $NF}')" "2"
kindRow "ruleGlobalT RG-4 no fire saw the last fire's local" "$(grep '^RG-4' "$T/rgl" | awk '{print $NF}')" "0"

#  ⚑ flagRetiredT -- SEQ 267 R1: kant's generic flag (case 12) is retired; `x :. flaG` refuses by name, so kant can no
#  longer set the bit that steers ++ (F-131 closed by construction). H7: `flaG=12;` restored in incant/setup -> no
#  refusal, FR-0 prints, red.
#  RETIRED BY MAPPING 2026-10-15 (SEQ 359 R1): flaG is a GroupField again (Tony), so FR-1 / FR-0 re-aim to `:. fLAG`,
#  still no groupField -- the notAFlag refusal keeps its only pin. The fixture's dead region carries the mapping.
run1 flagRetiredT "$T/frt";   check "flagRetiredT runs" 0 $?
sentinel "flagRetiredT sentinel" "$T/frt" "FLAGRETIRED SENTINEL"
kindRow "flagRetiredT FR-1 the refusal names :. fLAG" "$(grep -c '^REFUSED frX -- `:. fLAG` -- not a groupField' "$T/frt")" "1"
kindRow "flagRetiredT FR-0 the refused statement's block was abandoned" "$(grep -c '^FR-0' "$T/frt")" "0"
kindRow "flagRetiredT FR-2 an unflagged count increments" "$(grep '^FR-2' "$T/frt" | awk '{print $NF}')" "6"

#  ⚑ valueTargetT -- SEQ 360 R1 (Tony, 2026-10-15): an assigning operator (= += -= *= /= ++ --) whose target IS
#  ruler.tempField refuses by name, "the left of <op> is a value, not a field" -- -a and a + b hand back tempField, and
#  before the cure every VT case wrote it silently (a stayed 10, no word). Born red: 0 REFUSED lines on cb074ba.
#  Controls cannot refuse: the fixture's total REFUSED count is exactly VT-1..7. Interpreted only: under jitting
#  tempField is opDot's accessor carrier, and the identity refused jitDotAssignT's x.name = v (measured, JD-1..3 red). R2 pins a *= -1 and a = -a,
#  value and kind. H7: refuseValueTarget's test removed -> the REFUSED rows red. The jit road is jitValueTargetT below.
run1 valueTargetT "$T/vtt";   check "valueTargetT runs" 0 $?
sentinel "valueTargetT sentinel" "$T/vtt" "VALUETARGET SENTINEL"
for _vt in "1 +=" "2 =" "3 -=" "4 *=" "5 /=" "6 ++" "7 --"; do
    set -- $_vt
    kindRow "valueTargetT VT-$1 -a $2 leaves a" "$(grep "^VT-$1 " "$T/vtt" | awk '{print $NF}')" "10"
    kindRow "valueTargetT VT-$1 the line before it is the refusal naming $2" "$(awk -v n="^VT-$1 " -v w="REFUSED $2 -- the left of $2 is a value, not a field" '$0 ~ n {print (index(prev,w)==1)} {prev=$0}' "$T/vtt")" "1"
done
#  VT-8 is R1's REPORT case, pinned as it stands: `a + b += 1` is ONE arithmetic fold, so += is a fold step whose target is
#  runAccFold's copy-out node acRun (14), not tempField -- runAccAssign never runs and R1's identity cannot see it. Not fixed.
kindRow "valueTargetT VT-8 a + b += 1 does NOT refuse (REPORT pin: += lands on the fold's acRun)" "$(awk -v w='REFUSED' '/^VT-8 / {print (index(prev,w)==1)} {prev=$0}' "$T/vtt")" "0"
kindRow "valueTargetT VT-8 a + b += 1 leaves a, b" "$(grep '^VT-8 ' "$T/vtt" | awk '{print $(NF-2), $NF}')" "10 4"
kindRow "valueTargetT REFUSED lines, the whole fixture (VT-1..7; VT-8 and the controls add none)" "$(grep -c '^REFUSED' "$T/vtt")" "7"
kindRow "valueTargetT VK-1 a += 3" "$(grep '^VK-1 ' "$T/vtt" | awk '{print $NF}')" "13"
kindRow "valueTargetT VK-2 a = -a" "$(grep '^VK-2 ' "$T/vtt" | awk '{print $NF}')" "-10"
kindRow "valueTargetT VK-3 a.datA = 1 leaves a, kind" "$(grep '^VK-3 ' "$T/vtt" | awk '{print $(NF-2), $NF}')" "10 5"
kindRow "valueTargetT VK-4 an action local assigned" "$(grep '^VK-4 ' "$T/vtt" | awk '{print $NF}')" "1"
kindRow "valueTargetT R2-1 count a *= -1, kind" "$(grep '^R2-1 ' "$T/vtt" | awk '{print $(NF-2), $NF}')" "-7 5"
kindRow "valueTargetT R2-2 count a = -a, kind" "$(grep '^R2-2 ' "$T/vtt" | awk '{print $(NF-2), $NF}')" "-7 5"
kindRow "valueTargetT R2-3 number a *= -1, kind" "$(grep '^R2-3 ' "$T/vtt" | awk '{print $(NF-2), $NF}')" "-2.5 9"
kindRow "valueTargetT R2-4 number a = -a, kind" "$(grep '^R2-4 ' "$T/vtt" | awk '{print $(NF-2), $NF}')" "-2.5 9"

#  ⚑ jitValueTargetT -- SEQ 360 R1 / R2 on the jit road; refusing since SEQ 365; SPLIT one action per case by SEQ 370 R4
#  (Tony, 2026-10-16). A refusal ends the ACTION on both roads, so the old single body (whose first refusal would have
#  ended every later case) became eleven case actions and a driver, run jitted then interpreted in one process. Every
#  JIT row is pinned by value AND must equal its INT twin. History: JVT-1/2/6/8 were 13 / 3 / -9 / 11 (KNOWN DEFECT)
#  until SEQ 365; SEQ 365 refused all four at EMIT time (four REFUSED lines, JVT-8's a jit-only fold-step refusal);
#  SEQ 370 runs a refused statement interpreted at RUN time, so the jitted half raises exactly what the interpreted half
#  raises -- three (+=, =, ++); JVT-8 a 10 with no refusal, VT-8's answer.
run1 jitValueTargetT "$T/jvt";   check "jitValueTargetT runs" 0 $?
sentinel "jitValueTargetT sentinel" "$T/jvt" "JITVALUETARGET SENTINEL"
kindRow "jitValueTargetT jitted (not routed to jitRunIfTest)" "$(grep -c '^=== jitRunAction: entering on jvDrive' "$T/jvt")" "1"
kindRow "jitValueTargetT degrade count" "$(sed -n 's/^=== jitDegrade count = \([0-9]*\) ===/\1/p' "$T/jvt")" "0"
for _jv in "JVT-1 10" "JVT-2 10" "JVT-6 10" "JVT-8 10" "JVK-1 13" "JVK-2 -10" "JVP-1 -7"; do
    set -- $_jv
    kindRow "jitValueTargetT $1 jitted" "$(grep "^JIT $1 " "$T/jvt" | awk '{print $NF}')" "$2"
    kindRow "jitValueTargetT $1 jitted = interpreted" "$(grep "^JIT $1 " "$T/jvt" | awk '{print $NF}')" "$(grep "^INT $1 " "$T/jvt" | awk '{print $NF}')"
done
for _jv in "JR2-1 -7:5" "JR2-2 -7:5" "JR2-3 -2.5:9" "JR2-4 -2.5:9"; do
    set -- $_jv
    kindRow "jitValueTargetT $1 jitted, kind" "$(grep "^JIT $1 " "$T/jvt" | awk '{print $(NF-2)":"$NF}')" "$2"
    kindRow "jitValueTargetT $1 jitted = interpreted" "$(grep "^JIT $1 " "$T/jvt" | awk '{print $(NF-2)":"$NF}')" "$(grep "^INT $1 " "$T/jvt" | awk '{print $(NF-2)":"$NF}')"
done
_jvJ=$(sed -n '1,/^JVT INTERPRETED HALF/p' "$T/jvt"); _jvI=$(sed -n '/^JVT INTERPRETED HALF/,$p' "$T/jvt")
kindRow "jitValueTargetT jitted half: REFUSED lines (+=, =, ++ -- raised at RUN time)" "$(printf '%s\n' "$_jvJ" | grep -c '^REFUSED')" "3"
kindRow "jitValueTargetT jitted half: one each of += = ++" "$(printf '%s\n' "$_jvJ" | grep '^REFUSED' | awk '{print $2}' | sort | tr '\n' ' ')" "++ += = "
kindRow "jitValueTargetT interpreted half: REFUSED lines" "$(printf '%s\n' "$_jvI" | grep -c '^REFUSED')" "3"

#  ⚑ refuseScopeT / jitRefuseScopeT / jitRefuseFlagT / jitRefuseUntakenT -- SEQ 370 (Tony, 2026-10-16): A STATEMENT THE JIT
#  CANNOT EMIT RUNS INTERPRETED; ITS REFUSAL ENDS THE ACTION. Each jitted body is its own process and must equal its
#  interpreted twin (refuseScopeT). Born red on trunk (SEQ 365's local clear): JRS-A n 10 b 1 c 7 d 6, JRS-F a 0 b 0 c 7
#  d 5, JRS-U printed an emit-time REFUSED line. H7: the run-time call replaced by emitting nothing -> JRS-A, JRS-F and
#  JRS-U red; the refusal exit removed -> JRS-A red.
run1 refuseScopeT "$T/rst";   check "refuseScopeT runs" 0 $?
sentinel "refuseScopeT sentinel" "$T/rst" "REFUSESCOPE SENTINEL"
kindRow "refuseScopeT RS-A a refusal ends the body: n b c d" "$(grep '^RS-A ' "$T/rst" | awk '{print $6, $8, $10, $12}')" "10 0 1 5"
kindRow "refuseScopeT RS-F :. does not refuse interpreted: a b c d" "$(grep '^RS-F ' "$T/rst" | awk '{print $6, $8, $10, $12}')" "1 1 7 6"
kindRow "refuseScopeT RS-U untaken branch: n b c d" "$(grep '^RS-U ' "$T/rst" | awk '{print $6, $8, $10, $12}')" "10 1 7 6"
kindRow "refuseScopeT REFUSED lines (RS-A's only)" "$(grep -c '^REFUSED' "$T/rst")" "1"
run1 jitRefuseScopeT "$T/jrs";   check "jitRefuseScopeT runs" 0 $?
sentinel "jitRefuseScopeT sentinel" "$T/jrs" "JITREFUSESCOPE SENTINEL"
kindRow "jitRefuseScopeT jitted" "$(grep -c '^=== jitRunAction: entering on rsBody' "$T/jrs")" "1"
kindRow "jitRefuseScopeT JRS-A = RS-A: n b c d (born red 2026-10-16, green since SEQ 372)" "$(grep '^JRS-A ' "$T/jrs" | awk '{print $6, $8, $10, $12}')" "10 0 1 5"
kindRow "jitRefuseScopeT the refusal raised by name, once" "$(grep -c '^REFUSED += -- the left of += is a value, not a field' "$T/jrs")" "1"
run1 jitRefuseFlagT "$T/jrf";   check "jitRefuseFlagT runs" 0 $?
sentinel "jitRefuseFlagT sentinel" "$T/jrf" "JITREFUSEFLAG SENTINEL"
kindRow "jitRefuseFlagT jitted" "$(grep -c '^=== jitRunAction: entering on rfBody' "$T/jrf")" "1"
kindRow "jitRefuseFlagT JRS-F = RS-F: b c d -- the later statements land (born red 2026-10-16, green since SEQ 372)" "$(grep '^JRS-F ' "$T/jrf" | awk '{print $8, $10, $12}')" "1 7 6"
#  JRS-F's `a`: KNOWN DEFECT, jitSetFlagTemp re-aimed (SEQ 370 R3). The refused `a :. noPrinT` now runs interpreted at
#  RUN time, and there opSetFlag receives a NULL argument (measured: interpreted, before or after the build, it receives
#  `noPrinT`), takes its leading-dot arm, and sets nothing. Moves to 1 when that is cured.
#  RE-PINNED 0 -> 1, SEQ 863: a body run from testing() is now entered as a call is, lastREF on the action itself, so the statement's bare
#  noPrinT has a field to read at RUN time as it has interpreted, and the flag is set. The intended value; = RS-F.
kindRow "jitRefuseFlagT JRS-F a's flag = RS-F (was the known defect, 0, until SEQ 863)" "$(grep '^JRS-F ' "$T/jrf" | awk '{print $6}')" "1"
kindRow "jitRefuseFlagT REFUSED lines (jit-only, raises nothing)" "$(grep -c '^REFUSED' "$T/jrf")" "0"
#  THE BOUNDARY CLEAR'S WITNESS: no value row can see it -- without it the refusal stands and every LATER statement is
#  handed to the run-time call too, so the values still land (H7 #4, measured). The IR shows it: one run-time call with
#  the clear, four without (statement 1 and each of the three after it).
kindRow "jitRefuseFlagT run-time interpreted calls in the IR (the refused statement only)" "$(INCANT_JIT_DUMP=1 "$CB" "$(ip jitRefuseFlagT)" 2>&1 | grep -c 'stmtRT[0-9]* = call')" "1"
run1 jitRefuseUntakenT "$T/jru";   check "jitRefuseUntakenT runs" 0 $?
sentinel "jitRefuseUntakenT sentinel" "$T/jru" "JITREFUSEUNTAKEN SENTINEL"
kindRow "jitRefuseUntakenT jitted" "$(grep -c '^=== jitRunAction: entering on ruBody' "$T/jru")" "1"
kindRow "jitRefuseUntakenT JRS-U = RS-U: n b c d" "$(grep '^JRS-U ' "$T/jru" | awk '{print $6, $8, $10, $12}')" "10 1 7 6"
kindRow "jitRefuseUntakenT REFUSED lines (an untaken branch refuses nothing) (born red 2026-10-16, green since SEQ 372)" "$(grep -c '^REFUSED' "$T/jru")" "0"

#  ⚑ jitParseRefuseT / jitScCountT -- SEQ 372 (Tony, 2026-10-16), two repairs on jit-refuse-scope.
#  jitParseRefuseT (R0, R1): pgAct's first parse happens inside testing()'s build (jitting set). Its pass-1 refusal
#  ("kant has no parenthetical expressions") must PRINT, once, as on trunk -- the silence is scoped to the emit walk -- and
#  must end with the parse: no run-time interpreted call in the IR. Born red on 02f2cec: REFUSED 0, stmtRT 1.
run1 jitParseRefuseT "$T/jpr";   check "jitParseRefuseT runs" 0 $?
sentinel "jitParseRefuseT sentinel" "$T/jpr" "JITPARSEREFUSE SENTINEL"
kindRow "jitParseRefuseT a c (= interpreted: 12 7)" "$(grep '^JPR ' "$T/jpr" | awk '{print $(NF-2), $NF}')" "12 7"
kindRow "jitParseRefuseT the parse's refusal printed, once (born red 2026-10-16, green since SEQ 372)" "$(grep -c '^REFUSED Token -- kant has no parenthetical expressions' "$T/jpr")" "1"
kindRow "jitParseRefuseT run-time interpreted calls in the IR (none: never pinned on a statement) (born red 2026-10-16, green since SEQ 372)" "$(INCANT_JIT_DUMP=1 "$CB" "$(ip jitParseRefuseT)" 2>&1 | grep -c 'stmtRT[0-9]* = call')" "0"
#  jitScCountT (R2): each AND/OR operand the jit cannot emit runs interpreted at run time (jitScOperandRT); the statement is
#  handed over ONCE. Born red on 02f2cec: jitted 4 calls, interpreted 2 -- the boundary handed the whole statement over too.
run1 jitScCountT "$T/jsc";   check "jitScCountT runs" 0 $?
sentinel "jitScCountT sentinel" "$T/jsc" "JITSCCOUNT SENTINEL"
kindRow "jitScCountT interpreted calls a b" "$(grep '^JSC interpreted ' "$T/jsc" | awk '{print $4, $6, $8}')" "2 1 1"
kindRow "jitScCountT jitted calls = interpreted (born red 2026-10-16, green since SEQ 372)" "$(grep '^JSC jitted ' "$T/jsc" | awk '{print $4, $6, $8}')" "$(grep '^JSC interpreted ' "$T/jsc" | awk '{print $4, $6, $8}')"

#  ⚑ recurSaveT / jitRecurSaveT / jitRecurSaveGT -- SEQ 373 (Tony, 2026-10-16): RECURSION'S SAVE/RESTORE, BOTH ROADS,
#  MEASURE ONLY. Pinned at today's values; nothing fixed. RS-1 t = n; r = f(n-1); r = r + t (intended 10). RS-2
#  r = g(n-1); r = r + n (intended 10). The jit half is two processes: rsG's build is refused as INVALID IR, and a refused
#  build runs nothing, so it would have hidden RS-1. Cap (R1): `if argument < 0; return -1;` plus POPCAP.
run1 recurSaveT "$T/rcs";   check "recurSaveT runs" 0 $?
sentinel "recurSaveT sentinel" "$T/rcs" "RECURSAVE SENTINEL"
kindRow "recurSaveT RS-1 f(4), a local live across the call" "$(grep '^RS-1 ' "$T/rcs" | awk '{print $NF}')" "10"
#  SEQ 374 (Tony, R0/R1): the argument read after a recursive call reads the value THIS activation was handed, and a
#  computed argument (`argument - 1`, `5 - 1`) is owned by the call that computed it -- no callee arithmetic lands on it.
#  BORN RED 2026-10-17: the binding was restored per activation but pointed at ruler.tempField, the one scratch node every
#  arithmetic operator answers in (RS-2 read 4, SC-1 104, SC-2 10).
kindRow "recurSaveT RS-2 g(4), the argument after the call" "$(grep '^RS-2 ' "$T/rcs" | awk '{print $NF}')" "10"
kindRow "recurSaveT SC-1 h(5 - 1), the argument after the callee's own arithmetic" "$(grep '^SC-1 ' "$T/rcs" | awk '{print $NF}')" "4"
kindRow "recurSaveT SC-2 k(5 - 1), the argument after a counter's +=" "$(grep '^SC-2 ' "$T/rcs" | awk '{print $NF}')" "4"
run1 jitRecurSaveT "$T/jrcs";   check "jitRecurSaveT runs" 0 $?
sentinel "jitRecurSaveT sentinel" "$T/jrcs" "JITRECURSAVE SENTINEL"
#  SEQ 378 R2 (Tony): value read; argument still baked until the argument slot (SEQ 376 R1c). 193 = the guard's -7 + 50
#  levels of `r + t`, t the baked 4. (The old "empty, kind 14" was rs1's own kind: a define's -9 is a TOKEN; rs1 starts at 999.)
kindRow "jitRecurSaveT JRS-1 f(4) value:kind = RS-1 (born red 2026-10-18, green since SEQ 381: the argument slot)" "$(sed -n 's/^JRS-1 .*\[ *\([^ ]*\) *\] kind *\([0-9]*\).*/\1:\2/p' "$T/jrcs")" "10:5"
kindRow "jitRecurSaveT RS-3 degrade count" "$(sed -n 's/^=== jitDegrade count = \([0-9]*\) ===/\1/p' "$T/jrcs")" "0"
kindRow "jitRecurSaveT RS-3 rsF built as its own function (one restart)" "$(grep -c '^=== jitRunAction: 1 restart(s), 1 callee function(s) ===' "$T/jrcs")" "1"
kindRow "jitRecurSaveT RS-3 the recursion is a REAL call (jitEmitSelfCall), not inlined: selfcalls in the IR" "$(INCANT_JIT_DUMP=1 "$CB" "$(ip jitRecurSaveT)" 2>&1 | grep -c 'selfcall[0-9]* = call')" "2"
#  SEQ 377 R0 (Tony): a depth guard (rsDepth, cap 50) -- the self-call bakes its argument; guard sentinel until the
#  argument slot (SEQ 376 R1c). Once a compare's result stopped riding on the argument node (jit-compare-result) the folded
#  `== 0` no longer stopped the recursion by accident. Interpreted, the same bodies run in the same process after the jitted
#  half: depth 5, never tripped, f(4) = 10.
_jg () { sed -n "s/^JRS guard tripped *\([0-9]*\) depth *\([0-9]*\) *\$/\1 \2/p" "$1"; }
_ji () { sed -n "s/^JRS interpreted -> *\([^ ]*\) guard tripped *\([0-9]*\) depth *\([0-9]*\) *\$/\1 \2 \3/p" "$1"; }
kindRow "jitRecurSaveT JRS-G jitted: tripped, depth -- the guard never trips, depth = JRS-I (born red 2026-10-18, green since SEQ 381: the argument slot)" "$(_jg "$T/jrcs")" "0 5"
kindRow "jitRecurSaveT JRS-I interpreted twin: f(4), tripped, depth -- the guard never trips there" "$(_ji "$T/jrcs")" "10 0 5"
run1 jitRecurSaveGT "$T/jrcg";   check "jitRecurSaveGT runs" 0 $?
sentinel "jitRecurSaveGT sentinel" "$T/jrcg" "JITRECURSAVEG SENTINEL"
#  SEQ 377 R1 (registered mover): rsG's IR was INVALID (`add i32 %frame, i1 false` -- a compare's i1 written back onto the
#  argument node). With computed results on their own nodes the IR verifies and adds the baked argument (`add i32 ..., 4`),
#  no constant from a write-back.
kindRow "jitRecurSaveGT the build verifies (no INVALID IR)" "$(grep -c '^=== jitRunAction: INVALID IR for jit_rs' "$T/jrcg")" "0"
_rgir="$(INCANT_JIT_DUMP=1 "$CB" "$(ip jitRecurSaveGT)" 2>&1)"
kindRow "jitRecurSaveGT IR: argument - 1 is a live sub, not a folded constant (born red 2026-10-18, green since SEQ 381: the argument slot)" "$(echo "$_rgir" | grep -c '= sub i32 %')" "1"
#  SEQ 378 R0: r is the call's value -- the add reads %selfcall (before: an unbox of rsG's own node).
kindRow "jitRecurSaveGT IR: r + argument adds %selfcall to a run-time argument, not a baked 4 (born red 2026-10-18, green since SEQ 381: the argument slot)" "$(echo "$_rgir" | grep -c 'add i32 %selfcall, %')" "1"
#  SEQ 377 R0: the self-call bakes its argument; guard sentinel until the argument slot (SEQ 376 R1c). g(4) prints empty
#  -- until SEQ 378 the call's value was read from the action node (seal 168 (c)).  # intended: 10 (= RS-2)
kindRow "jitRecurSaveGT JRS-2 g(4) = RS-2 (born red 2026-10-18, green since SEQ 381: the argument slot)" "$(grep -c '^JRS-2 ' "$T/jrcg"):$(grep '^JRS-2 ' "$T/jrcg" | sed 's/^JRS-2 g(4), the argument read after the call -> *//' | tr -d ' ')" "1:10"
kindRow "jitRecurSaveGT JRS-G jitted: tripped, depth -- the guard never trips, depth = JRS-I (born red 2026-10-18, green since SEQ 381: the argument slot)" "$(_jg "$T/jrcg")" "0 5"
kindRow "jitRecurSaveGT JRS-I interpreted twin: g(4), tripped, depth -- the guard never trips there" "$(_ji "$T/jrcg")" "10 0 5"

#  ⚑ jitStarIdiomT -- SEQ 385 R2 (Tony, 2026-10-19): starIdiomT's ROW 1 UNDER THE JIT, PINNED AT TODAY'S VALUE. IT HANGS,
#  so it runs under its own 10 s alarm and the EXIT is pinned (142), never under run1 (POPCAP would cost 90 s and fail
#  the suite, H5). THE CLASS: AN EMITTER READS AT BUILD A VALUE THAT A RUN-TIME SETTER WRITES -- `idF := copyOf(..)`
#  hands over to run time, aCTionIterate resolves `*idF` at build and poisons, opPlusPlus reads isIterator at build and
#  emits a plain increment, so `while ++w` never ends. # intended: exit 0, jitted walk = interpreted, 8 members.
perl -e 'alarm 10; exec @ARGV' "$B" "$(ip jitStarIdiomT)" > "$T/jsi" 2>&1; _jsix=$?
#  RE-PINNED SEQ 403 R3 (Tony's ruling): exit 0, 8 members = the twin; the build-time isIterator read on a handed-over
#  iterate's cursor, cured with Stroke B (SEQ 402).
kindRow "jitStarIdiomT jitted run's exit under a 10 s alarm (re-pinned SEQ 403: was 142, it hung)" "$_jsix" "0"
kindRow "jitStarIdiomT JSI-1 jitted: members walked = JSI-I's 8 (re-pinned SEQ 403)" "$(sed -n 's/^JSI-1 .*\[ *\([0-9]*\) *\].*/\1/p' "$T/jsi")" "8"
sed -e 's/^testing(jsDrive);$//' -e '/JSI-1/d' "$(ip jitStarIdiomT)" > "$T/jsi.src"
kindRow "jitStarIdiomT JSI-I the interpreted twin alone: members walked (the intended value)" "$("$CB" "$T/jsi.src" 2>&1 | sed -n 's/^JSI-I .*\[ *\([0-9]*\) *\].*/\1/p')" "8"

#  ⚑ itRT -- SEQ 402 R0 (2026-10-23): STROKE B'S RUNAWAY (seal 195), PINNED BORN RED AT TODAY'S VALUE. An inlined callee
#  iterates its run-time argument (`iterate itCur on argument; while ++itCur;`) inside a compiled loop. On trunk the
#  argument is unbound, so every iterate refuses and IT-1 reads 0; jit-arg-runtime binds it, and the compiled ++itCur then
#  never ends (142). So it runs under its own 10 s alarm, jitStarIdiomT's shape, never under run1 (H5).
#  # intended: exit 0, IT-1 = the interpreted twin's 247, its REFUSED lines = the twin's (24 leaves with no list), by name.
perl -e 'alarm 10; exec @ARGV' "$B" "$(ip itRT)" > "$T/itrt" 2>&1; _itrtx=$?
sed '/^jitter;$/d' "$(ip itRT)" > "$T/itrtI.src"; "$CB" "$T/itrtI.src" > "$T/itrtI" 2>&1; _itrtIx=$?
_itv () { sed -n 's/^IT-1 children walked \[ *\([0-9]*\) *\].*/\1/p' "$1"; }
fdRow "itRT jitted run's exit under a 10 s alarm" "$_itrtx" "0" "0"
#  ⚠ RE-PINNED SEQ 442 R4 (2026-10-28): 247 -> 248. The walk counts Operators' entries, and rung 1 added one (printList).
#  Control: printList removed from incant/setup, the walk read 247 again on the same binary.
#  ⚠ RE-PINNED SEQ 446 S2 (2026-10-28): 248 -> 249, the seq entry in Operators (control: removed, 248 again).
#  250 RE-PINNED 2026-10-28 (SEQ 452 R1, string-lead): 249 -> 250 on this row and its five siblings (itRT twin, jitCursorLifeT,
#  itBackRT) -- the walk counts grammar children, and StringXP's `followedBy` term (so `stringy` stays a name) is one more.
#  251 RE-PINNED 2026-10-29 (Tony, SEQ 463 R2): 250 -> 251 on this row and its five siblings -- SHORTCUt's term is shortcut=SHORTCUTs
#  (Shape S): a code action fires on a labelled term, and the parse test lives on its own rule.
#  252 RE-PINNED 2026-10-30 (Tony, SEQ 474 R0): 251 -> 252 on this row and its five siblings -- ifThen is registered in Operators
#  (SEQ 473) (control: the ifThen line removed from incant/setup, every one read 251 again on the same binary).
#  253 RE-PINNED 2026-10-30 (Tony, SEQ 476 R7): 252 -> 253 on this row and its five siblings -- branchSignal is registered in Operators (SEQ 476).
#  254 RE-PINNED 2026-10-30 (Tony, SEQ 478 R2): 253 -> 254 on this row and its five siblings -- whileLoop is registered in Operators (SEQ 478).
#  255 RE-PINNED 2026-10-30 (Tony, SEQ 480 R2): 254 -> 255 on this row and its five siblings -- doLoop is registered in Operators (SEQ 480).
#  256 RE-PINNED 2026-10-30 (Tony, SEQ 482 R3): 255 -> 256 on this row and its five siblings -- forLoop is registered in Operators (SEQ 482).
#  257 RE-PINNED 2026-10-30 (Tony, SEQ 486 R2): 256 -> 257 on this row and its five siblings -- iterateOn is registered in Operators (SEQ 486).
#  258 RE-PINNED 2026-10-30 (SEQ 489 R1, branch bridge-run): 257 -> 258 on this row and its five siblings -- runRule is registered in Operators (SEQ 489).
#  259 RE-PINNED 2026-10-30 (SEQ 492 R2, branch command-call): 258 -> 259 on this row and its five siblings -- call is registered in Operators (SEQ 492).
#  261 RE-PINNED 2026-10-31 (SEQ 496, branch print-sinks): 259 -> 261 on this row and its five siblings -- cerrList and coutList are registered in Operators (SEQ 496).
#  RE-PINNED 2026-11-06 (Tony, the value scope =:): Grokking gains the one rule ScopeValue and its terms, so every count of the grammar moves by them.
#  265 RE-PINNED 2026-11-05 (SEQ 534 R3, := in a define: Grokking gains the literal BindOp and the rule TraiTref): 262 -> 265 on this row and its five siblings -- the two new Grokking children plus TraiT's new term.
#  262 RE-PINNED 2026-11-03 (SEQ 516, branch top-refuse): 261 -> 262 on this row and its five siblings -- bodySeq is registered in Operators (SEQ 516) (control: the bodySeq line removed from incant/setup, all six read 261 again on the same binary).
#  SEQ 594 REGISTERED, 269 -> 270 on the six sibling rows (itRT, jitCursorLifeT, itBackRT) and 67 -> 68 on opEntryT OE-R: the walk counts
#  Operators' entries, and forBack (the reverse for's own op) is one more.
#  REGISTERED SEQ 603 (Tony, 2026-11-10): four entries (breakSignal, continueSignal, returnValue, returnSignal) replace branchSignal, three more:
#  276 for 273 and 74 for 71. A count of the registry, not behaviour.
#  REGISTERED SEQ 604 (Tony, 2026-11-10): iterateBoth leaves Operators (ITERBOTh is the plain walk, op iterateOn), one fewer: 275 for 276
#  and 73 for 74. A count of the registry, not behaviour.
#  REGISTERED SEQ 601 (Tony, 2026-11-10): three more Operators entries (iterateAttrs, iterateMembers, iterateBoth), so every walk of
#  Operators reads 273 for 270 (itRT, jitCursorLifeT, itBackRT) and its length 71 for 68 (opEntryT). A count of the registry, not behaviour.
#  REGISTERED 2026-11-12 (Tony, wakeup dispatch ruling 2): the remove-attribute operator is one more Operators entry: 276 for 275 on the six
#  sibling rows and 74 for 73 on opEntryT OE-R. A count of the registry, not behaviour.
#  REGISTERED 2026-11-19 (full monty step 1, stroke 1): stringList, the string join's sink, is one more Operators entry: 277 for 276
#  on the six sibling rows and 75 for 74 on opEntryT OE-R. A count of the registry, not behaviour.
#  REGISTERED 2026-11-20 (full monty step 1, stroke 3): forMembers and forBackMembers, the members-only for loops' ops, are two more
#  Operators entries: 279 for 277 on the six sibling rows and 77 for 75 on opEntryT OE-R. A count of the registry, not behaviour.
#  REGISTERED 2026-11-20 (stroke 3b): forAttrs and forBackAttrs, two more: 281 and 79.
fdRow "itRT IT-1 jitted: children walked" "$(_itv "$T/itrt")" "276" "281"
_itr () { grep '^REFUSED' "$1" | sed 's/ \[line [0-9]*\]//'; }
fdRow "itRT REFUSED lines in the jitted run (intended: the twin's count)" "$(_itr "$T/itrt" | grep -c .)" "85" "$(_itr "$T/itrtI" | grep -c .)"
fdRow "itRT REFUSED lines in the jitted run = the twin's, by name" "$( [ "$(_itr "$T/itrt")" = "$(_itr "$T/itrtI")" ] && echo same || echo differ)" "differ" "same"
check "itRT interpreted twin runs" 0 $_itrtIx
sentinel "itRT interpreted twin sentinel" "$T/itrtI" "ITRT SENTINEL"
fdRow "itRT IT-1 the interpreted twin: children walked (the intended value)" "$(_itv "$T/itrtI")" "276" "281"

#  ⚑ jitCursorLifeT -- SEQ 403 R0 (2026-10-23): THE HANDED-OVER-CURSOR RECORD'S LIFETIME. One compile, two functions: bRec
#  gets its own function (its self-call) after lDrive's walk recorded lc as a handed-over cursor; bRec's `++lc` is on a
#  plain count. BORN RED at SEQ 402's cure: the record lives for the whole compile, so bRec emits the iterator step (LB-2
#  reads 5, jit_bRec carries an iterNext). # intended: LB-2 = the twin's 6, no iterNext in jit_bRec. lDrive's own loop
#  keeps the iterator step for lc (iterNext x2: lR, lc). Its own 10 s alarm (a cursor gone wrong can run away, H5).
INCANT_JIT_DUMP=1 INCANT_JITTER_ERR="$T/jcl.ir" perl -e 'alarm 10; exec @ARGV' "$B" "$(ip jitCursorLifeT)" > "$T/jcl" 2>&1; check "jitCursorLifeT runs" 0 $?
sentinel "jitCursorLifeT sentinel" "$T/jcl" "JITCURSORLIFE SENTINEL"
sed '/^jitter;$/d' "$(ip jitCursorLifeT)" > "$T/jclI.src"; "$CB" "$T/jclI.src" > "$T/jclI" 2>&1; check "jitCursorLifeT interpreted twin runs" 0 $?
sentinel "jitCursorLifeT interpreted twin sentinel" "$T/jclI" "JITCURSORLIFE SENTINEL"
_jcl2 () { sed -n 's/^LB-2 B.s ++lc value \[ *\([^ ]*\) *\].*/\1/p' "$1"; }
_jclIt () { awk -v f="define i32 @$2(" '/^=== IR .*post-mem2reg/{p=0} index($0,f)==1{p=1;next} p&&/^}/{p=0} p&&/%iterNext[0-9]* = call/{n++} END{print n+0}' "$1"; }
#  ⚠ RE-PINNED SEQ 442 R4 (2026-10-28): 247 -> 248. The walk counts Operators' entries, and rung 1 added one (printList).
#  Control: printList removed from incant/setup, the walk read 247 again on the same binary.
#  ⚠ RE-PINNED SEQ 446 S2 (2026-10-28): 248 -> 249, the seq entry in Operators (control: removed, 248 again).
fdRow "jitCursorLifeT the interpreted twin: LB-1 LB-2 (the intended values)" "$(sed -n 's/^LB-1 .*\[ *\([0-9]*\) *\].*/\1/p' "$T/jclI") $(_jcl2 "$T/jclI")" "276 6" "281 6"
fdRow "jitCursorLifeT LB-1 jitted: A's walk = the twin's" "$(sed -n 's/^LB-1 .*\[ *\([0-9]*\) *\].*/\1/p' "$T/jcl")" "276" "281"
fdRow "jitCursorLifeT LB-2 jitted: B's ++lc on a count" "$(_jcl2 "$T/jcl")" "5" "6"
fdRow "jitCursorLifeT jit_bRec's IR: iterNext calls (B's ++ must be a count increment)" "$(_jclIt "$T/jcl.ir" jit_bRec)" "1" "0"
kindRow "jitCursorLifeT jit_lDrive's IR: iterNext calls -- lR and the handed-over lc keep the iterator step" "$(_jclIt "$T/jcl.ir" jit_lDrive)" "2"

#  ⚑ itBackRT -- SEQ 403 R2 (2026-10-23): itRT with `--`. The inlined callee walks its run-time argument backward (`iterate
#  ibCur on argument; while --ibCur;`); the iterate is handed over, so at build opMinusMinus reads isIterator 0 and emits a
#  count decrement that never reaches 0. BORN RED: exit 142 under its own 10 s alarm, IB-1 never printed, 2 REFUSED lines
#  before the kill. # intended: exit 0, IB-1 = the twin's 247, its REFUSED lines = the twin's (24), by name.
perl -e 'alarm 10; exec @ARGV' "$B" "$(ip itBackRT)" > "$T/ibrt" 2>&1; _ibrtx=$?
sed '/^jitter;$/d' "$(ip itBackRT)" > "$T/ibrtI.src"; "$CB" "$T/ibrtI.src" > "$T/ibrtI" 2>&1; _ibrtIx=$?
_ibv () { sed -n 's/^IB-1 children walked back \[ *\([0-9]*\) *\].*/\1/p' "$1"; }
fdRow "itBackRT jitted run's exit under a 10 s alarm" "$_ibrtx" "142" "0"
#  ⚠ RE-PINNED SEQ 442 R4 (2026-10-28): 247 -> 248. The walk counts Operators' entries, and rung 1 added one (printList).
#  Control: printList removed from incant/setup, the walk read 247 again on the same binary.
#  ⚠ RE-PINNED SEQ 446 S2 (2026-10-28): 248 -> 249, the seq entry in Operators (control: removed, 248 again).
fdRow "itBackRT IB-1 jitted: children walked back" "$(_ibv "$T/ibrt")" "276" "281"
fdRow "itBackRT REFUSED lines in the jitted run (intended: the twin's count)" "$(_itr "$T/ibrt" | grep -c .)" "2" "$(_itr "$T/ibrtI" | grep -c .)"
fdRow "itBackRT REFUSED lines in the jitted run = the twin's, by name" "$( [ "$(_itr "$T/ibrt")" = "$(_itr "$T/ibrtI")" ] && echo same || echo differ)" "differ" "same"
check "itBackRT interpreted twin runs" 0 $_ibrtIx
sentinel "itBackRT interpreted twin sentinel" "$T/ibrtI" "ITBACKRT SENTINEL"
fdRow "itBackRT IB-1 the interpreted twin: children walked back (the intended value)" "$(_ibv "$T/ibrtI")" "276" "281"

#  ⚑ seedScopeAT / seedScopeBT -- SEQ 405 R1 (2026-10-23): A SEEDED VALUE READ OUTSIDE THE INLINED REGION THAT SEEDED IT,
#  SILENT (the build verifies and runs). A: three straight-line inlined copies of saBump; copies 2 and 3 reuse copy 1's load
#  of saN. B: the callee's `*sbMark = 0` seeds a load of the node the holder's LEFTOVER state points at (its writer was
#  handed over); the caller's `if *sbMark == 0` reuses it. BORN RED at today's values: A saN 1, B counted 0; both built 1
#  called 1 (no -5). # intended: the interpreted twins, A 3, B 1. Their own 10 s alarm each.
_ss () { sed -n "s/^$2 .*\[ *\([0-9]*\) *\].*/\1/p" "$1"; }
for _sf in seedScopeAT seedScopeBT; do
    perl -e 'alarm 10; exec @ARGV' "$B" "$(ip $_sf)" > "$T/$_sf" 2>&1; check "$_sf runs" 0 $?
    sed '/^jitter;$/d' "$(ip $_sf)" > "$T/$_sf.I.src"; "$CB" "$T/$_sf.I.src" > "$T/$_sf.I" 2>&1; check "$_sf interpreted twin runs" 0 $?
done
sentinel "seedScopeAT sentinel" "$T/seedScopeAT" "SEEDSCOPEA SENTINEL"
sentinel "seedScopeAT interpreted twin sentinel" "$T/seedScopeAT.I" "SEEDSCOPEA SENTINEL"
sentinel "seedScopeBT sentinel" "$T/seedScopeBT" "SEEDSCOPEB SENTINEL"
sentinel "seedScopeBT interpreted twin sentinel" "$T/seedScopeBT.I" "SEEDSCOPEB SENTINEL"
kindRow "seedScopeAT the interpreted twin: SA-1 saN (the intended value)" "$(_ss "$T/seedScopeAT.I" SA-1)" "3"
fdRow "seedScopeAT SA-1 jitted: saN after three inlined bumps" "$(_ss "$T/seedScopeAT" SA-1)" "1" "3"
kindRow "seedScopeAT witness: saDrive built 1 called 1 (compiled, no -5: the reuse is silent)" "$(grep -c '^=== jitter: saDrive built 1 called 1 ===' "$T/seedScopeAT")" "1"
kindRow "seedScopeBT the interpreted twin: SB-1 counted (the intended value)" "$(_ss "$T/seedScopeBT.I" SB-1)" "1"
fdRow "seedScopeBT SB-1 jitted: the caller's *sbMark == 0 counted" "$(_ss "$T/seedScopeBT" SB-1)" "0" "1"
kindRow "seedScopeBT witness: sbDrive built 1 called 1 (compiled, no -5: the reuse is silent)" "$(grep -c '^=== jitter: sbDrive built 1 called 1 ===' "$T/seedScopeBT")" "1"

#  ⚑ inlineConstArgT -- SEQ 405 R2 (2026-10-23): AN INLINED CALLEE HANDED A CONSTANT ARGUMENT READS `argument` UNBOUND IN
#  ITS HANDED-OVER STATEMENTS. BORN RED, silent (built 1 called 1): AP-1 reads `argument 0`. # intended: the twin's `nine 9`.
perl -e 'alarm 10; exec @ARGV' "$B" "$(ip inlineConstArgT)" > "$T/ica" 2>&1; check "inlineConstArgT runs" 0 $?
sentinel "inlineConstArgT sentinel" "$T/ica" "INLINECONSTARG SENTINEL"
sed 's/^jitter;$/jitterOff;/' "$(ip inlineConstArgT)" > "$T/icaI.src"; "$CB" "$T/icaI.src" > "$T/icaI" 2>&1; check "inlineConstArgT interpreted twin runs" 0 $?
sentinel "inlineConstArgT interpreted twin sentinel" "$T/icaI" "INLINECONSTARG SENTINEL"
_ica () { sed -n 's/^AP-1 name \[ *\([^ ]*\) *\] value \[ *\([^ ]*\) *\].*/\1 \2/p' "$1"; }
kindRow "inlineConstArgT the interpreted twin: AP-1 name value (the intended values)" "$(_ica "$T/icaI")" "nine 9"
fdRow "inlineConstArgT AP-1 jitted: the inlined callee's argument, name and value" "$(_ica "$T/ica")" "argument 0" "nine 9"
kindRow "inlineConstArgT witness: apDrive built 1 called 1 (compiled, no -5: silent)" "$(grep -c '^=== jitter: apDrive built 1 called 1 ===' "$T/ica")" "1"

#  ⚑ inlineFieldArgT -- SEQ 407 R0 (2026-10-23): A FIELD WITH DATA AS AN INLINED CALLEE'S ARGUMENT. fdX = 5, changed by a
#  handed-over statement to 7, then fdShow(fdX) inlined reads `argument` in handed-over statements. BORN RED: Stroke B's bind
#  boxes the count -- FD-1 reads `argument 7` (the box's tag). # intended: the twin's `fdX 7`; FD-2 the twin's 7.
perl -e 'alarm 10; exec @ARGV' "$B" "$(ip inlineFieldArgT)" > "$T/ifa" 2>&1; check "inlineFieldArgT runs" 0 $?
sentinel "inlineFieldArgT sentinel" "$T/ifa" "INLINEFIELDARG SENTINEL"
sed 's/^jitter;$/jitterOff;/' "$(ip inlineFieldArgT)" > "$T/ifaI.src"; "$CB" "$T/ifaI.src" > "$T/ifaI" 2>&1; check "inlineFieldArgT interpreted twin runs" 0 $?
sentinel "inlineFieldArgT interpreted twin sentinel" "$T/ifaI" "INLINEFIELDARG SENTINEL"
_ifa () { sed -n 's/^FD-1 name \[ *\([^ ]*\) *\] value \[ *\([^ ]*\) *\].*/\1 \2/p' "$1"; }
_ifb () { sed -n 's/^FD-2 .*\[ *\([^ ]*\) *\].*/\1/p' "$1"; }
kindRow "inlineFieldArgT the interpreted twin: FD-1 name value, FD-2 (the intended values)" "$(_ifa "$T/ifaI") $(_ifb "$T/ifaI")" "fdX 7 7"
fdRow "inlineFieldArgT FD-1 jitted: the inlined callee's argument, name and value" "$(_ifa "$T/ifa")" "argument 7" "fdX 7"
kindRow "inlineFieldArgT FD-2 jitted: fdX after the run = the twin's" "$(_ifb "$T/ifa")" "7"
kindRow "inlineFieldArgT witness: fdDrive built 1 called 1 (compiled, no -5: silent)" "$(grep -c '^=== jitter: fdDrive built 1 called 1 ===' "$T/ifa")" "1"

#  ⚑ inlineArgWriteT -- SEQ 419 R0 (2026-10-26): AN INLINED CALLEE'S WRITE THROUGH A STARRED ARGUMENT DOES NOT REACH THE CALLER'S
#  FIELD (testPrecedence's four *Arg rows, minimal). BORN RED, silent: AW-1..AW-4 read 7. # intended: the twin's 9 8 8 6.
#  Controls agree today: AW-C (callee writes a local only), AW-5 / AW-6 (a plain field argument).
#  CURED SEQ 421 (d84fc89a): the write-through at the cast arm, the += fire and the unary store -- AW-1..4 = the twin.
perl -e 'alarm 10; exec @ARGV' "$B" "$(ip inlineArgWriteT)" > "$T/iawt" 2>&1; check "inlineArgWriteT runs" 0 $?
sentinel "inlineArgWriteT sentinel" "$T/iawt" "INLINEARGWRITE SENTINEL"
sed 's/^jitter;$/jitterOff;/' "$(ip inlineArgWriteT)" > "$T/iawtI.src"; "$CB" "$T/iawtI.src" > "$T/iawtI" 2>&1; check "inlineArgWriteT interpreted twin runs" 0 $?
sentinel "inlineArgWriteT interpreted twin sentinel" "$T/iawtI" "INLINEARGWRITE SENTINEL"
_iaw () { sed -n "s/^$2 .*\[ *\([0-9]*\) *\].*/\1/p" "$1"; }
_iawc () { sed -n 's/^AW-C .*kid \[ *\([0-9]*\) *\] local \[ *\([0-9]*\) *\].*/\1 \2/p' "$1"; }
kindRow "inlineArgWriteT the interpreted twin: AW-1..AW-4 (the intended values)" "$(_iaw "$T/iawtI" AW-1) $(_iaw "$T/iawtI" AW-2) $(_iaw "$T/iawtI" AW-3) $(_iaw "$T/iawtI" AW-4)" "9 8 8 6"
fdRow "inlineArgWriteT AW-1 jitted: argument = 9 through *awK, kid after" "$(_iaw "$T/iawt" AW-1)" "7" "9"
fdRow "inlineArgWriteT AW-2 jitted: argument += 1 through *awK, kid after" "$(_iaw "$T/iawt" AW-2)" "7" "8"
fdRow "inlineArgWriteT AW-3 jitted: ++argument through *awK, kid after" "$(_iaw "$T/iawt" AW-3)" "7" "8"
fdRow "inlineArgWriteT AW-4 jitted: --argument through *awK, kid after" "$(_iaw "$T/iawt" AW-4)" "7" "6"
kindRow "inlineArgWriteT AW-C control: callee writes a local only, jitted = twin (kid local)" "$(_iawc "$T/iawt") / $(_iawc "$T/iawtI")" "7 4 / 7 4"
kindRow "inlineArgWriteT AW-5 / AW-6 control: a plain field argument, jitted = twin" "$(_iaw "$T/iawt" AW-5) $(_iaw "$T/iawt" AW-6) / $(_iaw "$T/iawtI" AW-5) $(_iaw "$T/iawtI" AW-6)" "9 8 / 9 8"
kindRow "inlineArgWriteT witness: awAssign built 1 called 1 (compiled, no -5: silent)" "$(grep -c '^=== jitter: awAssign built 1 called 1 ===' "$T/iawt")" "1"

#  ⚑ argSlotWriteT -- SEQ 420 R0 (2026-10-26): CONTROLS FOR THE ARGUMENT WRITE-THROUGH, each callee built ALONE (its argument
#  is the SEQ 380 slot). Born at today's values, each beside its interpreted twin. Two disagree today: SW-1 srX 0 (twin 1,
#  the outer activation's ++argument never reaches srX) and SW-4 cfOut 4 (twin 14, `argument = argument + 10` writes the
#  argSlot NODE, so the next read of argument loads the stale slot). # intended: the twins.
#  CURED SEQ 421 (d84fc89a): SW-1 srX 1, SW-4 cfOut 14 = the twins.
perl -e 'alarm 10; exec @ARGV' "$B" "$(ip argSlotWriteT)" > "$T/aswt" 2>&1; check "argSlotWriteT runs" 0 $?
sentinel "argSlotWriteT sentinel" "$T/aswt" "ARGSLOTWRITE SENTINEL"
sed 's/^jitter;$/jitterOff;/' "$(ip argSlotWriteT)" > "$T/aswtI.src"; "$CB" "$T/aswtI.src" > "$T/aswtI" 2>&1; check "argSlotWriteT interpreted twin runs" 0 $?
sentinel "argSlotWriteT interpreted twin sentinel" "$T/aswtI" "ARGSLOTWRITE SENTINEL"
_asw () { sed -n "s/^$2 .*$3 \[ *\([0-9]*\) *\].*/\1/p" "$1"; }
kindRow "argSlotWriteT the interpreted twin: SW-1 srX srSum, SW-2 SW-3 lfOut, SW-4 cfOut cfN (the intended values)" "$(_asw "$T/aswtI" SW-1 srX) $(_asw "$T/aswtI" SW-1 srSum) $(_asw "$T/aswtI" SW-2 lfOut) $(_asw "$T/aswtI" SW-3 lfOut) $(_asw "$T/aswtI" SW-4 cfOut) $(_asw "$T/aswtI" SW-4 cfN)" "1 10 5 5 14 5"
fdRow "argSlotWriteT SW-1 jitted: srX after a self-recursive ++argument" "$(_asw "$T/aswt" SW-1 srX)" "0" "1"
kindRow "argSlotWriteT SW-1 jitted: srSum = the twin's" "$(_asw "$T/aswt" SW-1 srSum)" "10"
kindRow "argSlotWriteT SW-2 / SW-3 jitted: a literal argument written, two calls = the twin's" "$(_asw "$T/aswt" SW-2 lfOut) $(_asw "$T/aswt" SW-3 lfOut)" "5 5"
fdRow "argSlotWriteT SW-4 jitted: cfOut after argument = argument + 10 on a computed argument" "$(_asw "$T/aswt" SW-4 cfOut)" "4" "14"
kindRow "argSlotWriteT SW-4 jitted: cfN unmoved = the twin's" "$(_asw "$T/aswt" SW-4 cfN)" "5"
kindRow "argSlotWriteT witness: srF / lfF / cfF built alone" "$(grep -cE '^=== jitter: (srF built 1 called 1|lfF built 1 called 2|cfF built 1 called 1) ===' "$T/aswt")" "3"

#  ⚑ ifSeedT -- SEQ 422 R0 (2026-10-26): DOCKET (a), A VALUE SEEDED IN AN IF'S THEN-ARM AND READ AFTER ITS ENDIF (tpTestResult's
#  shape), in a compiled action. Witnesses: isAfter / isBoth / isLoop refused -5 today (interpreted, values = twin); intended
#  compiled. Silent wrong values, born red: IS-C1 (read inside the arm), IS-S (a read before the if), SN-1 (`*h = 1` writes
#  nothing), SN-2 (a star in a condition leaks its node into the arm's assignment). # intended: the twin on every row.
perl -e 'alarm 10; exec @ARGV' "$B" "$(ip ifSeedT)" > "$T/ist" 2>&1; check "ifSeedT runs" 0 $?
sentinel "ifSeedT sentinel" "$T/ist" "IFSEED SENTINEL"
sed 's/^jitter;$/jitterOff;/' "$(ip ifSeedT)" > "$T/istI.src"; "$CB" "$T/istI.src" > "$T/istI" 2>&1; check "ifSeedT interpreted twin runs" 0 $?
sentinel "ifSeedT interpreted twin sentinel" "$T/istI" "IFSEED SENTINEL"
_isv () { sed -n "s/^$2 .*$3 \[ *\([0-9]*\) *\].*/\1/p" "$1"; }
_isj () { if grep -q "^=== jitter: $2 NOT JITTABLE (compile returned -5)" "$1"; then echo "-5"; elif grep -q "^=== jitter: $2 built 1 called 1 ===" "$1"; then echo "built"; else echo "other"; fi; }
kindRow "ifSeedT the interpreted twin: IS-1 isOut, C1 isIn, C2 isBo, C3 isLo, S isPre isSt mark, SN-1 mark, SN-2 snA" "$(_isv "$T/istI" IS-1 isOut) $(_isv "$T/istI" IS-C1 isIn) $(_isv "$T/istI" IS-C2 isBo) $(_isv "$T/istI" IS-C3 isLo) $(_isv "$T/istI" IS-S isPre) $(_isv "$T/istI" IS-S isSt) $(_isv "$T/istI" IS-S mark) $(_isv "$T/istI" SN-1 mark) $(_isv "$T/istI" SN-2 snA)" "1 1 1 1 1 1 1 1 1"
fdRow "ifSeedT IS-1 witness: isAfter's compile (seed in the arm, read after the endif)" "$(_isj "$T/ist" isAfter)" "-5" "built"
kindRow "ifSeedT IS-1 jitted values = the twin (isOut mark)" "$(_isv "$T/ist" IS-1 isOut) $(_isv "$T/ist" IS-1 mark)" "1 1"
kindRow "ifSeedT IS-C1 witness: isInside compiles (the read inside the arm)" "$(_isj "$T/ist" isInside)" "built"
fdRow "ifSeedT IS-C1 jitted: isIn after a read inside the arm" "$(_isv "$T/ist" IS-C1 isIn)" "0" "1"
kindRow "ifSeedT IS-C2 witness: isBoth (if / else, both arms seed) compiles (re-pinned SEQ 423: a fresh node per dereference, so no arm load is shared past the join)" "$(_isj "$T/ist" isBoth)" "built"
kindRow "ifSeedT IS-C2 jitted values = the twin (isBo mark)" "$(_isv "$T/ist" IS-C2 isBo) $(_isv "$T/ist" IS-C2 mark)" "1 1"
kindRow "ifSeedT IS-C3 witness: isLoop (seed in a while body, read after) compiles (re-pinned SEQ 423: a fresh node per dereference)" "$(_isj "$T/ist" isLoop)" "built"
kindRow "ifSeedT IS-C3 jitted values = the twin (isLo mark)" "$(_isv "$T/ist" IS-C3 isLo) $(_isv "$T/ist" IS-C3 mark)" "1 2"
kindRow "ifSeedT IS-S witness: isStale compiles (a read before the if dominates)" "$(_isj "$T/ist" isStale)" "built"
fdRow "ifSeedT IS-S jitted: isPre isSt mark" "$(_isv "$T/ist" IS-S isPre) $(_isv "$T/ist" IS-S isSt) $(_isv "$T/ist" IS-S mark)" "0 0 0" "1 1 1"
fdRow "ifSeedT SN-1 jitted: *h = 1, mark after" "$(_isv "$T/ist" SN-1 mark)" "0" "1"
fdRow "ifSeedT SN-2 jitted: if *h == 0; snA = snA + 1" "$(_isv "$T/ist" SN-2 snA)" "0" "1"

#  ⚑ testerChainT -- SEQ 427 R0 (2026-10-26): TONY'S LIVE tester, its chain (kantGrammar's EXPRESSIOn action, xpListTest until SEQ 440, + testOP) against kant's own value
#  per expression. One process per row, each its own 20 s alarm. Row input = tester through its define block + the fixture's
#  prelude + the row (see the fixture's prose). Born at today's values: TC-3 / TC-8 / TC-9 / TC-10 crash (exit 139);
#  TC-3c and TC-4b mis-group (the compare and logic tiers). # intended: every chain = its kant value, exit 0.
#  RE-AIMED 2026-11-12: the fixture carries tester's old head itself (Start, the includes, kantGrammar); tester is no longer read. Tony moved
#  tester's kantGrammar include below its stop() that day, and 15 chain rows read the tag whatsIt. No pinned value moved.
_tcF=$(ip testerChainT)
if [ ! -f "$_tcF" ]; then fail=1; else
_tcv () { sed -n "s/^$2 $3 \[ *\([^ ]*\) *\].*/\1/p" "$1"; }
#  id | kant | chain today | exit today [| intended, where it is not kant's value -- TC-10, SEQ 434]
while IFS='|' read -r _id _kv _ct _ex _in; do
    _row=$(grep "^$_id|" "$_tcF"); _md=$(echo "$_row" | cut -d'|' -f2); _xp=$(echo "$_row" | cut -d'|' -f3-)
    { sed '/^stop();/,$d' "$_tcF"
      case $_md in
      v) printf 'kv = %s;\ncerr "%s kant [" kv "]":;\nwhatsIt = EXPRESSIOn("%s");\ncerr "%s chain [" testOP(whatsIt) "]":;\n' "$_xp" "$_id" "$_xp" "$_id" ;;
      t) printf 'kt = 0;\nif %s;    kt = 1;\ncerr "%s kant [" kt "]":;\nwhatsIt = EXPRESSIOn("%s");\nct = 0;\nif testOP(whatsIt);    ct = 1;\ncerr "%s chain [" ct "]":;\n' "$_xp" "$_id" "$_xp" "$_id" ;;
      s) printf '%s;\ncerr "%s kant [" righty "]":;\nrighty = 0;\nwhatsIt = EXPRESSIOn("%s");\ntestOP(whatsIt);\ncerr "%s chain [" righty "]":;\n' "$_xp" "$_id" "$_xp" "$_id" ;;
      esac
      printf 'cerr :;\ncerr "TESTERCHAIN SENTINEL":;\nstop();\n'; } > "$T/tc.$_id.k"
    perl -e 'alarm 20; exec @ARGV' "$B" "$T/tc.$_id.k" > "$T/tc.$_id" 2>&1; _x=$?
    _sn=$(grep -c '^TESTERCHAIN SENTINEL' "$T/tc.$_id")
    if [ -n "$_in" ]; then
        fdRow "testerChainT $_id kant: $_xp" "$(_tcv "$T/tc.$_id" $_id kant)" "$_kv" "$_in"
    else
        kindRow "testerChainT $_id kant: $_xp" "$(_tcv "$T/tc.$_id" $_id kant)" "$_kv"
    fi
    fdRow "testerChainT $_id exit / sentinel: $_xp" "$_x $_sn" "$_ex" "0 1"
    fdRow "testerChainT $_id chain: $_xp" "$(_tcv "$T/tc.$_id" $_id chain)" "$_ct" "${_in:-$_kv}"
done <<'TCROWS'
TC-1|10|10|0 1
TC-2|3|3|0 1
TC-3|0|0|0 1
TC-3b|1|1|0 1
TC-3c|0|1|0 1
TC-4|1|1|0 1
TC-4b|0|1|0 1
TC-5|1|1|0 1
TC-5b|0|0|0 1
TC-6|1|1|0 1
TC-7|6|6|0 1
TC-8|20||139 0
TC-9|10||139 0
TC-10|4|0|0 1|0
TC-11|1|0|0 1
TC-12|1|0|0 1
TC-13|0|0|0 1
TC-14|1|1|0 1
TC-15|1|1|0 1
TC-16|5|2|0 1
TC-17|1|0|0 1
TCROWS
#  ⚠ SEQ 432 (2026-10-27): + refuses a null TARGET by name (R1). TC-10 stopped crashing: its chain hands + a null (qa[qb]
#  misses) and now reads the refusal -- 0, where kant reads 4 (kant's own road does not refuse it; not ruled). TC-3 moved
#  too, unregistered: its chain is mis-grouped (qa > qb) + qc, the false compare is a null target, and its 0 now agrees
#  with kant's 0 BY THE REFUSAL, not by the tier. The refusal rows below say which: TC-10's is the intended answer;
#  TC-3's is pinned RED ON PURPOSE (# intended: 0 refusals, once the tier split groups qa > (qb + qc)).
#  The `cerr :;` before the sentinel: a chain value that is null prints without its line end, so the sentinel landed on
#  the chain's line and the line-start grep missed it (TC-10 read exit 0, sentinel 0 with the sentinel printed).
#  ⚠ RE-PINNED SEQ 434 (Tony, 2026-10-27, R0 / R1): a subscript of a field with no list REFUSES BY NAME, so qa[qb] + qc
#  refuses -- TC-10's intended is the refusal on BOTH roads, read as 0 (kv keeps its preset 0; a null chain value prints 0),
#  with the refusal row below as the presence assertion. The chain meets it today (by +'s null-target refusal; the
#  subscript itself does not yet refuse in its own name). Kant's own road reads 4, silently: a defect, pinned born red on
#  the kant row, its cure queued in TODO.md after TC-8.
_tcr () { grep -c "^REFUSED (none) -- Operator + -- a target that is nothing" "$1"; }
kindRow "testerChainT TC-10 refuses + on a null target by name" "$(_tcr "$T/tc.TC-10")" "1"
fdRow "testerChainT TC-3 refusals: green by the null-target refusal, not by the tier" "$(_tcr "$T/tc.TC-3")" "1" "0"
#  TC-12 (SEQ 434): the same mis-grouping under || -- (qa > qb) + qc hands + a null today. # intended: 0 after the tier split
fdRow "testerChainT TC-12 refusals: the null-target refusal of a mis-grouped compare" "$(_tcr "$T/tc.TC-12")" "1" "0"
fi

#  ⚑ instructTargetT -- SEQ 442 R1 (2026-10-28): kantGrammar's EXPRESSIOn takes everything left of = as the target (Tony,
#  R1), so `qa > qb || righty = 42` assigns INTO the instruct's result -- the shared true node (righty non-zero) or false
#  node (righty 0) -- and a later compare reads 42. The three-part line hands true to both sides: setContent's self-assign.
#  One process per row (a written sentinel must not reach the next row). BORN RED: IT-2 true / IT-4 false read 42, no
#  refusal, IT-3 carries the setContent line. # intended: an instruct target refused by name at build, sentinels = IT-0.
#  OR- rows: the OLD road (Grokking only) on the same lines, pinned at their measured values, not ruled -- it binds = to
#  righty alone (right to left), so righty reads 42 and both sentinels hold.
#  ⚠ CURED SEQ 442 R2: EXPRESSIOn's assign tier refuses an instruct target by name (incant/kantGrammar, instructTarget);
#  H7, the refusal removed: IT-2 true and IT-4 false read 42 again.
_itF=$(ip instructTargetT)
if [ -f "$_itF" ]; then
_itv () { sed -n "s/^$2 \[ *\([^ ]*\) *\].*/\1/p" "$T/it.$1"; }
_itr () { grep -c '^REFUSED = -- the left of = is an instruct, not a field' "$T/it.$1"; }
_its () { grep -c '^setContent: tried to set group to itself' "$T/it.$1"; }
for _id in $(sed -n 's/^\([IO][TR]-[0-9]*\)|.*/\1/p' "$_itF"); do
    _rd=$(grep "^$_id|" "$_itF" | cut -d'|' -f2); _bd=$(grep "^$_id|" "$_itF" | cut -d'|' -f3-)
    { if [ "$_rd" = old ]; then sed -e '/^stop();/,$d' -e '/include(kantGrammar)/d' -e 's/KantGrammar //' "$_itF"
      else sed '/^stop();/,$d' "$_itF"; fi
      printf '%s\ncerr :;\ncerr "ITT SENTINEL":;\nstop();\n' "$(printf '%s' "$_bd" | sed 's/; /;\
/g')"; } > "$T/it.$_id.k"
    perl -e 'alarm 20; exec @ARGV' "$B" "$T/it.$_id.k" > "$T/it.$_id" 2>&1; _x=$?
    _ie="0 1"; [ "$_id" = OR-12 ] && _ie="139 0"
    kindRow "instructTargetT $_id exit / sentinel" "$_x $(grep -c '^ITT SENTINEL' "$T/it.$_id")" "$_ie"
done
kindRow "instructTargetT IT-0 control: true / false read" "$(_itv IT-0 'IT-0 true') $(_itv IT-0 'IT-0 false')" "1 0"
kindRow "instructTargetT IT-1 control: righty = 42 || qb > qc, righty / refusals" "$(_itv IT-1 'IT-1 righty') $(_itr IT-1)" "1 0"
fdRow "instructTargetT IT-2 qa > qb || righty = 42: refusals" "$(_itr IT-2)" "0" "1"
fdRow "instructTargetT IT-2 a later qc > qa reads (the true sentinel)" "$(_itv IT-2 'IT-2 true')" "42" "1"
kindRow "instructTargetT IT-2 righty untouched" "$(_itv IT-2 'IT-2 righty')" "7"
fdRow "instructTargetT IT-3 three-part line: refusals" "$(_itr IT-3)" "0" "1"
fdRow "instructTargetT IT-3 setContent self-assign lines" "$(_its IT-3)" "1" "0"
kindRow "instructTargetT IT-3 righty / a later qc > qa" "$(_itv IT-3 'IT-3 righty') $(_itv IT-3 'IT-3 true')" "7 1"
fdRow "instructTargetT IT-4 righty 0: refusals" "$(_itr IT-4)" "0" "1"
fdRow "instructTargetT IT-4 a later qa > qc reads (the false sentinel)" "$(_itv IT-4 'IT-4 false')" "42" "0"
kindRow "instructTargetT IT-4 righty untouched" "$(_itv IT-4 'IT-4 righty')" "0"
kindRow "instructTargetT OR-1 old road: righty" "$(_itv OR-1 'OR-1 righty')" "1"
kindRow "instructTargetT OR-2 old road: righty / true" "$(_itv OR-2 'OR-2 righty') $(_itv OR-2 'OR-2 true')" "42 1"
kindRow "instructTargetT OR-3 old road: righty / true / setContent lines" "$(_itv OR-3 'OR-3 righty') $(_itv OR-3 'OR-3 true') $(_its OR-3)" "42 1 0"
kindRow "instructTargetT OR-4 old road, righty 0: righty / false" "$(_itv OR-4 'OR-4 righty') $(_itv OR-4 'OR-4 false')" "42 0"
#  SEQ 443 (Tony, R1 / R2 / R1'): the target allow-list is =[ deref . =% =/ =< -- every other top op refused by name; a
#  by-name lookup target that misses refuses by name. BORN RED at SEQ 442's refuse-every-instruct: IT-5 / 6 / 8 / 9 refuse
#  and write nothing, IT-10 refuses as an instruct, not as a miss. # intended: the old road's values (OR-5 / 6 / 8 / 9).
#  IT-7 (- qa), IT-11 (call), IT-12 (!) stay refused. OR- rows pinned at measured values, not ruled: OR-10 the miss is
#  silent, OR-11 the call writes nothing silently, OR-12 crashes 139 (context, not chased).
_itm () { grep -c '^REFUSED =% -- the left of = looks up zz, and finds none' "$T/it.$1"; }
fdRow "instructTargetT IT-5 tbl[1] = 9: refusals / value" "$(_itr IT-5) $(_itv IT-5 'IT-5 value')" "1 1" "0 9"
fdRow "instructTargetT IT-6 hh := qb; * hh = 9 (through the holder): refusals / qb" "$(_itr IT-6) $(_itv IT-6 'IT-6 value')" "1 3" "0 9"
kindRow "instructTargetT IT-7 - qa = 3 stays refused: refusals / qa" "$(_itr IT-7) $(_itv IT-7 'IT-7 value')" "1 2"
fdRow "instructTargetT IT-8 qa.noPrinT = 1: refusals / flag" "$(_itr IT-8) $(_itv IT-8 'IT-8 value')" "1 0" "0 1"
fdRow "instructTargetT IT-9 tbl =% k1 = 9 (a lookup hit): refusals / value" "$(_itr IT-9) $(_itv IT-9 'IT-9 value')" "1 1" "0 9"
fdRow "instructTargetT IT-10 tbl =% zz = 9 (a miss): instruct refusals / miss refusals / qa" "$(_itr IT-10) $(_itm IT-10) $(_itv IT-10 'IT-10 value')" "1 0 2" "0 1 2"
kindRow "instructTargetT IT-11 fw(qa) = 9 stays refused: refusals / qb qa" "$(_itr IT-11) $(sed -n 's/^IT-11 value \[ *\(.*[^ ]\) *\].*/\1/p' "$T/it.IT-11")" "1 3 2"
kindRow "instructTargetT IT-12 ! qa = 9 stays refused: refusals / qa" "$(_itr IT-12) $(_itv IT-12 'IT-12 value')" "1 2"
kindRow "instructTargetT OR-5..9 old road: tbl[1] / *hh / - qa / qa.noPrinT / =% k1" "$(_itv OR-5 'OR-5 value') $(_itv OR-6 'OR-6 value') $(_itv OR-7 'OR-7 value') $(_itv OR-8 'OR-8 value') $(_itv OR-9 'OR-9 value')" "9 9 2 1 9"
kindRow "instructTargetT OR-7 old road refuses - qa = 3 as a value" "$(grep -c '^REFUSED = -- the left of = is a value, not a field' "$T/it.OR-7")" "1"
kindRow "instructTargetT OR-10 / OR-11 old road: the miss and the call, silent (REFUSED lines, values)" "$(grep -c '^REFUSED' "$T/it.OR-10") $(grep -c '^REFUSED' "$T/it.OR-11") $(_itv OR-10 'OR-10 value') $(sed -n 's/^OR-11 value \[ *\(.*[^ ]\) *\].*/\1/p' "$T/it.OR-11")" "0 0 2 3 2"
fi

#  ⚑ printListT -- SEQ 442 R4, rung 1 (2026-10-28): kantGrammar's PRINt BUILDS one instruct (op printList = opPrintList,
#  operand the item list) and testOP runs it; the old road is PrinT. Certificate (Tony, 2026-10-27): the new road prints
#  what PrinT("print 77:;") prints, byte for byte. PL-0: the build alone prints nothing. One process per row; a row's
#  stdout less the run's noise lines is what is compared.
_plF=$(ip printListT)
if [ -f "$_plF" ]; then
for _id in $(sed -n 's/^\(PL-[0-9o]*\)|.*/\1/p' "$_plF"); do
    { sed '/^stop();/,$d' "$_plF"; grep "^$_id|" "$_plF" | cut -d'|' -f2-; printf 'cerr "PLT SENTINEL":;\nstop();\n'; } > "$T/pl.$_id.k"
    perl -e 'alarm 20; exec @ARGV' "$B" "$T/pl.$_id.k" > "$T/pl.$_id" 2> "$T/pl.$_id.e"; _x=$?
    kindRow "printListT $_id exit / sentinel" "$_x $(grep -c '^PLT SENTINEL' "$T/pl.$_id.e")" "0 1"
    grep -v '^stop: \|^Search list: \|^We done\|^ *$' "$T/pl.$_id" > "$T/pl.$_id.o"
done
kindRow "printListT PL-0 the build alone prints nothing (bytes)" "$(wc -c < "$T/pl.PL-0.o" | tr -d ' ')" "0"
kindRow "printListT PL-1o the old road prints 77" "$(cat "$T/pl.PL-1o.o")" "77 "
kindRow "printListT PL-1 new = old, print 77:;" "$(cmp -s "$T/pl.PL-1.o" "$T/pl.PL-1o.o" && echo same || echo differ) $(cat "$T/pl.PL-1.o")" "same 77 "
kindRow "printListT PL-2 new = old, print qa + qb:; (an instruct item)" "$(cmp -s "$T/pl.PL-2.o" "$T/pl.PL-2o.o" && echo same || echo differ) $(cat "$T/pl.PL-2.o")" "same 5 "
fi

#  ⚑ printFormatT -- SEQ 449 R4 S0 (2026-10-28): the PRINTXp reshape (FORMAt; SHORTCUt; EXPRESSIOn;). A format item sets
#  the implicit format for its letter's type -- d i u x X o c a count, f e E g G a number, s a string or token -- for the
#  later items of that type, to the end of its print statement. The old road is NOT the oracle: a `#` after an expression
#  was a STRINGXp on both roads (`print qa #5d:;` -> `2 5 d`), so the rows pin INTENDED values (Tony, R4). One process per
#  row; a row's stdout less the noise lines, newlines as `|`, is compared. BORN RED on trunk: a print that starts with a
#  format prints nothing; `qa #5d qb` prints `2 5`. # intended: the fixture's dead region, row by row.
#  GREEN on print-reshape: PRINTXp FORMAt; SHORTCUt; EXPRESSIOn;, opPrintList keeps one format slot per type as its own
#  locals (so a format ends with its statement), printFormatted applies it. H7 in the fixture's dead region.
_pfF=$(ip printFormatT)
if [ -f "$_pfF" ]; then
for _id in $(sed -n 's/^\(PF-[0-9]*\)|.*/\1/p' "$_pfF"); do
    { sed '/^stop();/,$d' "$_pfF"; grep "^$_id|" "$_pfF" | cut -d'|' -f2- | sed 's/ @@ /\
/g'; printf 'cerr "PFT SENTINEL":;\nstop();\n'; } > "$T/pf.$_id.k"
    perl -e 'alarm 20; exec @ARGV' "$B" "$T/pf.$_id.k" > "$T/pf.$_id" 2> "$T/pf.$_id.e"; _x=$?
    kindRow "printFormatT $_id exit / sentinel" "$_x $(grep -c '^PFT SENTINEL' "$T/pf.$_id.e")" "0 1"
    grep -v '^stop: \|^Search list: \|^We done\|^Assign at end\|^ *$' "$T/pf.$_id" > "$T/pf.$_id.o"
done
_pfv () { tr '\n' '|' < "$T/pf.$1.o"; }
kindRow "printFormatT PF-0 the build alone prints nothing (bytes)" "$(wc -c < "$T/pf.PF-0.o" | tr -d ' ')" "0"
kindRow "printFormatT PF-1 control, no format: print qa" "$(_pfv PF-1)" "2 |"
fdRow "printFormatT PF-2 a format first: print #5d qa" "$(_pfv PF-2)" "" "    2 |"
fdRow "printFormatT PF-3 a format after an expression applies to what follows: print qa #5d qb" "$(_pfv PF-3)" "2 5 |" "2     3 |"
fdRow "printFormatT PF-4 a number format leaves a count alone: print #8.2f qa" "$(_pfv PF-4)" "" "2 |"
fdRow "printFormatT PF-5 a number format on a number: print #8.2f qn" "$(_pfv PF-5)" "" "    2.50 |"
fdRow "printFormatT PF-6 a second count format replaces the first: print #5d qa #3d qb" "$(_pfv PF-6)" "" "    2   3 |"
fdRow "printFormatT PF-7 a string format: print #6s qs" "$(_pfv PF-7)" "" "    ab |"
fdRow "printFormatT PF-8 the format ends with its statement: print #5d qa, then print qa" "$(_pfv PF-8)" "2 |" "    2 |2 |"
fi

#  ⚑ seqT -- SEQ 446 S0 (2026-10-28): the seq half of rung 1 -- STARt builds one seq instruct (op seq, its operand the
#  list of statement instructs), testOP runs it. One process per row; a row's stdout less the noise lines is compared, an
#  -o row is the old road on the same statements. BORN RED on trunk: SQ-1 / SQ-3 / SQ-4 crash (139: testOP handed
#  STARt's bare label), SQ-2 reads 88 (PRINt's shared local list, bear-trap 50). # intended: SQ-1 / SQ-3 = their -o row
#  byte for byte, SQ-2 77, SQ-0 nothing. SQ-4 (an expression statement in STARt) is NOT in this stroke: it stays red
#  until the XPRESs collapse is fixed (SEQ 446 R3).
_sqF=$(ip seqT)
if [ -f "$_sqF" ]; then
for _id in $(sed -n 's/^\(SQ-[0-9o]*\)|.*/\1/p' "$_sqF"); do
    { sed '/^stop();/,$d' "$_sqF"; grep "^$_id|" "$_sqF" | cut -d'|' -f2- | sed 's/ @@ /\
/g'; printf 'cerr "SEQT SENTINEL":;\nstop();\n'; } > "$T/sq.$_id.k"
    perl -e 'alarm 20; exec @ARGV' "$B" "$T/sq.$_id.k" > "$T/sq.$_id" 2> "$T/sq.$_id.e"; _x=$?
    _sqe="$_x $(grep -c '^SEQT SENTINEL' "$T/sq.$_id.e")"
    case $_id in
    SQ-1|SQ-3|SQ-4) fdRow "seqT $_id exit / sentinel" "$_sqe" "139 0" "0 1" ;;
    *)              kindRow "seqT $_id exit / sentinel" "$_sqe" "0 1" ;;
    esac
    grep -v '^stop: \|^Search list: \|^We done\|^Assign at end\|^ *$' "$T/sq.$_id" > "$T/sq.$_id.o"
done
_sqv () { tr '\n' '|' < "$T/sq.$1.o"; }
_sqc () { cmp -s "$T/sq.$1.o" "$T/sq.$1o.o" && echo same || echo differ; }
kindRow "seqT SQ-0 the build alone prints nothing (bytes)" "$(wc -c < "$T/sq.SQ-0.o" | tr -d ' ')" "0"
kindRow "seqT SQ-1o / SQ-3o / SQ-4o the old road" "$(_sqv SQ-1o) $(_sqv SQ-3o) $(_sqv SQ-4o)" "77 |88 | 77 |20 | 77 |88 |"
fdRow "seqT SQ-1 STARt(print 77, print 88) built then run = the old road" "$(_sqc SQ-1) $(_sqv SQ-1)" "differ " "same 77 |88 |"
fdRow "seqT SQ-2 two PRINt builds, the first run prints 77" "$(_sqv SQ-2)" "88 |" "77 |"
fdRow "seqT SQ-3 an instruct operand inside a seq (fId(qa + qb) * qc) = the old road" "$(_sqc SQ-3) $(_sqv SQ-3)" "differ " "same 77 |20 |"
#  SQ-4 GREEN, SEQ 448 (2026-10-28): EXPRESSIOn ends before the `;` (its SemI?- removed), so XPRESs parses and STARt keeps
#  every statement. SQ-5 is the row that says the statement RAN (SQ-4's `qa + qb` has no effect): XPRESs's action hands up
#  **EXPRESSIOn, the instruct, not the label opSeq would skip. SQ-6: the build alone runs nothing.
#  H7 (one variable each, single fixture): one star (*EXPRESSIOn) -> SQ-5 reads 0, SQ-4 holds; SemI?- back -> SQ-4 77 alone,
#  SQ-5 prints nothing.
kindRow "seqT SQ-4 an expression statement inside STARt = the old road" "$(_sqc SQ-4) $(_sqv SQ-4)" "same 77 |88 |"
kindRow "seqT SQ-5o the old road: kv = 5 then print kv" "$(_sqv SQ-5o)" "5 |"
kindRow "seqT SQ-5 an assign statement inside STARt runs = the old road" "$(_sqc SQ-5) $(_sqv SQ-5)" "same 5 |"
kindRow "seqT SQ-6 the build alone runs nothing: kv after STARt builds kv = 5" "$(_sqv SQ-6)" "0 |"
fi

#  ⚑ staleTempT -- SEQ 432 (2026-10-27): F-144. An arithmetic operator that cannot use its operand reads the SHARED
#  tempField to decide whether it produced a value, so after a computation it hands back that computation's value (77)
#  instead of refusing. Measured in kant, one process per row (the control needs a process where nothing has computed).
#  BORN RED: ST-1..ST-5 read 77 with no refusal. # intended: sr keeps 9, one REFUSED line. SC-1..SC-5 are the controls:
#  they refuse today and must refuse after.
_stF=$(ip staleTempT)
if [ -f "$_stF" ]; then
_stv () { sed -n "s/^$2 \[ *\([^ ]*\) *\].*/\1/p" "$1"; }
#  id | sr today | refusals today
while IFS='|' read -r _id _sv _rc; do
    _row=$(grep "^$_id|" "$_stF"); _pre=$(echo "$_row" | cut -d'|' -f2); _xp=$(echo "$_row" | cut -d'|' -f3)
    { sed '/^stop();/,$d' "$_stF"
      printf 'register(StaleTempRow);\ndefine\n    R code={ sr = 9; %s sr = %s; };\n    ;\nsearch StaleTempRow Generating UnitTests Utilities StaleTempT list;\nR();\ncerr "%s [" sr "]":;\ncerr "STALETEMP SENTINEL":;\nstop();\n' "$_pre" "$_xp" "$_id"; } > "$T/st.$_id.k"
    perl -e 'alarm 20; exec @ARGV' "$B" "$T/st.$_id.k" > "$T/st.$_id" 2>&1; _x=$?
    _sn=$(grep -c '^STALETEMP SENTINEL' "$T/st.$_id"); _rf=$(grep -c '^REFUSED ' "$T/st.$_id")
    kindRow "staleTempT $_id exit / sentinel: $_pre $_xp" "$_x $_sn" "0 1"
    if [ "${_id%%-*}" = "SC" ]; then
        kindRow "staleTempT $_id control sr / refusals: $_pre $_xp" "$(_stv "$T/st.$_id" $_id) $_rf" "$_sv $_rc"
    else
        fdRow "staleTempT $_id sr / refusals: $_pre $_xp" "$(_stv "$T/st.$_id" $_id) $_rf" "$_sv $_rc" "9 1"
    fi
done <<'STROWS'
ST-1|77|0
ST-2|77|0
ST-3|77|0
ST-4|77|0
ST-5|77|0
SC-1|9|1
SC-2|9|1
SC-3|9|1
SC-4|9|1
SC-5|9|1
STROWS
fi

#  ⚑ jitContinueRT -- SEQ 409 R2 (2026-10-23): A `continue` IN A HANDED-OVER STATEMENT IS DROPPED (jitStmtRT honours only
#  `return`). BORN RED, silent: PC-1 3. # intended: the twin's 2.
perl -e 'alarm 10; exec @ARGV' "$B" "$(ip jitContinueRT)" > "$T/jcr" 2>&1; check "jitContinueRT runs" 0 $?
sentinel "jitContinueRT sentinel" "$T/jcr" "JITCONTINUERT SENTINEL"
sed 's/^jitter;$/jitterOff;/' "$(ip jitContinueRT)" > "$T/jcrI.src"; "$CB" "$T/jcrI.src" > "$T/jcrI" 2>&1; check "jitContinueRT interpreted twin runs" 0 $?
_jcr () { sed -n 's/^PC-1 .*\[ *\([0-9]*\) *\].*/\1/p' "$1"; }
kindRow "jitContinueRT the interpreted twin: PC-1 (the intended value)" "$(_jcr "$T/jcrI")" "2"
fdRow "jitContinueRT PC-1 jitted: members walked past a handed-over continue" "$(_jcr "$T/jcr")" "3" "2"
kindRow "jitContinueRT witness: pcWalk built 1 called 1 (compiled, no -5: silent)" "$(grep -c '^=== jitter: pcWalk built 1 called 1 ===' "$T/jcr")" "1"

#  ⚑ jitBreakRT / jitInlineContRT / jitInlineBreakRT -- SEQ 410 R0 (2026-10-23): CONTROL OUT OF A HANDED-OVER STATEMENT.
#  jitStmtRT honours only `return`; a `break` in a compiled loop, and a `continue` / `break` in an inlined loopless callee
#  (which the interpreter treats as the END OF THAT CALLEE, the caller's loop untouched) are dropped. BORN RED at today's
#  values; each its own 10 s alarm. # intended: the interpreted twins -- PB-1 1; IC-1 3 IC-2 2; IK-1 3 IK-2 2.
_rt () { sed -n "s/^$2 .*\[ *\([0-9]*\) *\].*/\1/p" "$1"; }
for _rf in jitBreakRT jitInlineContRT jitInlineBreakRT; do
    perl -e 'alarm 10; exec @ARGV' "$B" "$(ip $_rf)" > "$T/$_rf" 2>&1; check "$_rf runs" 0 $?
    sed 's/^jitter;$/jitterOff;/' "$(ip $_rf)" > "$T/$_rf.I.src"; "$CB" "$T/$_rf.I.src" > "$T/$_rf.I" 2>&1; check "$_rf interpreted twin runs" 0 $?
done
sentinel "jitBreakRT sentinel" "$T/jitBreakRT" "JITBREAKRT SENTINEL"
sentinel "jitInlineContRT sentinel" "$T/jitInlineContRT" "JITINLINECONTRT SENTINEL"
sentinel "jitInlineBreakRT sentinel" "$T/jitInlineBreakRT" "JITINLINEBREAKRT SENTINEL"
kindRow "jitBreakRT the interpreted twin: PB-1 (the intended value)" "$(_rt "$T/jitBreakRT.I" PB-1)" "1"
fdRow "jitBreakRT PB-1 jitted: members walked before a handed-over break" "$(_rt "$T/jitBreakRT" PB-1)" "3" "1"
kindRow "jitInlineContRT the interpreted twin: IC-1 IC-2 (the intended values)" "$(_rt "$T/jitInlineContRT.I" IC-1) $(_rt "$T/jitInlineContRT.I" IC-2)" "3 2"
fdRow "jitInlineContRT IC-1 IC-2 jitted: the caller's count, the callee's statements after its continue" "$(_rt "$T/jitInlineContRT" IC-1) $(_rt "$T/jitInlineContRT" IC-2)" "3 3" "3 2"
kindRow "jitInlineBreakRT the interpreted twin: IK-1 IK-2 (the intended values)" "$(_rt "$T/jitInlineBreakRT.I" IK-1) $(_rt "$T/jitInlineBreakRT.I" IK-2)" "3 2"
fdRow "jitInlineBreakRT IK-1 IK-2 jitted: the caller's count, the callee's statements after its break" "$(_rt "$T/jitInlineBreakRT" IK-1) $(_rt "$T/jitInlineBreakRT" IK-2)" "3 3" "3 2"
kindRow "jitBreakRT / jitInlineContRT / jitInlineBreakRT witness: each driver built 1 called 1 (silent)" "$(grep -c '^=== jitter: \(pbWalk\|icWalk\|ibkWalk\) built 1 called 1 ===' "$T/jitBreakRT" "$T/jitInlineContRT" "$T/jitInlineBreakRT" | awk -F: '{s+=$2} END{print s}')" "3"

#  ⚑ jitterT -- SEQ 386 R3 (Tony, 2026-10-19): THE jitter; COMMAND. After `jitter;` an action compiles at its first call
#  and every later call answers from the cache; a refused compile is NOT JITTABLE, announced once, interpreted from then
#  on. Each JT value is read three ways: the jittered run, the same file with `jitter;` removed (the interpreted twin),
#  and a twin with parser(Start) after its last search (the new road). BORN RED 2026-10-19 on trunk: a bare `jitter;`
#  is a name that does nothing there, so the values agree and the WITNESS rows (the jitter's exit lines) are absent.
_jt () { sed -n "s/^$2 .*\[ *\([^] ]*\) *\].*/\1/p" "$1" | tr '\n' ' ' | sed 's/ $//'; }
_jtv () { echo "$(_jt "$1" JT-0) $(_jt "$1" JT-1) $(_jt "$1" JT-3) $(_jt "$1" JT-4)"; }
run1 jitterT "$T/jtr";   check "jitterT runs" 0 $?
sentinel "jitterT sentinel" "$T/jtr" "JITTER SENTINEL"
sed '/^jitter;$/d' "$(ip jitterT)" > "$T/jtI.src"; "$CB" "$T/jtI.src" > "$T/jtI" 2>&1
_jtln=$(awk '/^stop\(\);|^bail\(\);/{exit} /^search /{l=NR} END{print l}' "$(ip jitterT)")
awk -v L=$_jtln '{print} NR==L{print "parser(Start);"}' "$(ip jitterT)" > "$T/jtN.src"; "$CB" "$T/jtN.src" > "$T/jtN" 2>&1; _jtNx=$?
kindRow "jitterT the interpreted twin: JT-0 JT-1 JT-3 JT-4 (the intended values)" "$(_jtv "$T/jtI")" "1 9 2 3"
kindRow "jitterT JT-0..JT-4 jittered = the interpreted twin" "$(_jtv "$T/jtr")" "$(_jtv "$T/jtI")"
kindRow "jitterT JT-1 witness: jtAdd built once, three compiled calls (born red 2026-10-19)" "$(grep -c '^=== jitter: jtAdd built 1 called 3 ===' "$T/jtr")" "1"
#  RE-PINNED SEQ 408 R0 (the buy of R1 + (c)): jtBad was refused (-5) only because its inlined jtResult reused a load of
#  jtMintRow's argument node, which `*jtSlot` resolved to at build after `jtSlot`'s writer was handed over (SEQ 404 shape B).
#  (c) hands that dereference over, so jtBad now builds and fires compiled twice; JT-3 stays 2 = the twin.
kindRow "jitterT JT-3 witness: jtBad never announced NOT JITTABLE (re-pinned SEQ 408: (c) builds it)" "$(grep -c '^=== jitter: jtBad NOT JITTABLE' "$T/jtr")" "0"
kindRow "jitterT JT-3 witness: jtBad built 1 called 2 (re-pinned SEQ 408: was not jittable, called 2 interpreted)" "$(grep -c '^=== jitter: jtBad built 1 called 2 ===' "$T/jtr")" "1"
kindRow "jitterT JT-4 witness: jtPreA reused from testing()'s compile, built 0, called 2 (born red 2026-10-19)" "$(grep -c '^=== jitter: jtPreA built 0 called 2 ===' "$T/jtr")" "1"
kindRow "jitterT JT-4 one compile of jtPreA in the run, testing()'s (the jitter adds none)" "$(grep -c '^=== jitRunAction: entering on jtPreA ===' "$T/jtr")" "1"
_jtt () { sed -n 's/^JTT .*\[ *\([0-9]*\) *\].*/\1/p' "$1"; }
kindRow "jitterT JTT the interpreted twin: jtTrue (SEQ 423 R0)" "$(_jtt "$T/jtI")" "2"
fdRow "jitterT JTT jitted: jtTrue after jtBad's inlined jtResult (M2, the star's node on a foreign assignment)" "$(_jtt "$T/jtr")" "0" "2"
check "jitterT new road (parser(Start) twin) runs" 0 $_jtNx
sentinel "jitterT new road sentinel" "$T/jtN" "JITTER SENTINEL"
kindRow "jitterT new road: JT-0..JT-4 = the interpreted twin" "$(_jtv "$T/jtN")" "$(_jtv "$T/jtI")"
kindRow "jitterT new road witness: jtAdd built 1 called 3 (born red 2026-10-19)" "$(grep -c '^=== jitter: jtAdd built 1 called 3 ===' "$T/jtN")" "1"

#  ⚑ jitArgStaleT -- jitterT's cure (2026-11-08, branch jitterT-cure): an inlined callee's `argument`, followed at build to the
#  caller's `kk=1`, read the slot's value from BEFORE jitEmitAssign stored 1 (the seed's load). Trunk read 0 hits jitted, 2
#  interpreted, exit 0, silent. JTT above cannot show it on trunk (its compare hands over); this row can. The fixture's dead
#  region carries the mechanism.
_asv () { sed -n 's/^AS hits .*\[ *\([0-9]*\) *\].*/\1/p' "$1"; }
run1 jitArgStaleT "$T/as";   check "jitArgStaleT runs" 0 $?
sentinel "jitArgStaleT sentinel" "$T/as" "AS SENTINEL"
sed '/^jitter;$/d' "$(ip jitArgStaleT)" > "$T/asI.src"; "$CB" "$T/asI.src" > "$T/asI" 2>&1
kindRow "jitArgStaleT the interpreted twin: two calls, two hits" "$(_asv "$T/asI")" "2"
fdRow "jitArgStaleT jitted: an inlined callee's argument after the caller's kk=1 (trunk read the pre-store load)" "$(_asv "$T/as")" "0" "2"
kindRow "jitArgStaleT witness: asCa built 1 called 2 (the hits come from the compiled run)" "$(grep -c '^=== jitter: asCa built 1 called 2 ===' "$T/as")" "1"

#  ⚑ kindlessNetT -- SEQ 388 R2 (Tony, 2026-10-21): THE NET. A kindless local with no writer the build can see is NOT
#  JITTABLE -- refused by name, interpreted after. Nothing in the fleet reaches it (SEQ 388 R1), so this fixture is its
#  only reach. KN-1 is the control (a `= 2` writer compiles); KN-2's knLoc is read and never written. Intended = the
#  interpreted twin (the file with `jitter;` deleted). BORN RED 2026-10-21 on the branch point: KN-2 printed the slot, 0.
run1 kindlessNetT "$T/kn";   check "kindlessNetT runs" 0 $?
sentinel "kindlessNetT sentinel" "$T/kn" "KINDLESSNET SENTINEL"
sed '/^jitter;$/d' "$(ip kindlessNetT)" > "$T/knI.src"; "$CB" "$T/knI.src" > "$T/knI" 2>&1; check "kindlessNetT interpreted twin runs" 0 $?
sentinel "kindlessNetT interpreted twin sentinel" "$T/knI" "KINDLESSNET SENTINEL"
kindRow "kindlessNetT the interpreted twin: KN-1 KN-2 (the intended values)" "$(_jt "$T/knI" KN-1) $(_jt "$T/knI" KN-2)" "7 knLoc"
kindRow "kindlessNetT KN-1 control: knC written by = 2, compiled = the twin" "$(_jt "$T/kn" KN-1)" "7"
kindRow "kindlessNetT KN-1 witness: knCtl built 1 called 1" "$(grep -c '^=== jitter: knCtl built 1 called 1 ===' "$T/kn")" "1"
kindRow "kindlessNetT KN-2 knLoc read and never written = the twin (born red 2026-10-21, green since jit-kindless-infer)" "$(_jt "$T/kn" KN-2)" "knLoc"
kindRow "kindlessNetT KN-2 witness: knRead NOT JITTABLE by name, compile -8 (born red 2026-10-21, green since jit-kindless-infer)" "$(grep -c '^=== jitter: knRead NOT JITTABLE (compile returned -8)' "$T/kn")" "1"

#  ⚑ jitPrintInlineT -- SEQ 390 R0 (a) (Tony, 2026-10-21): A PRINT INSIDE AN INLINED CALLEE, CALLED FROM WITHIN A PRINT
#  LINE, DROPS THE CALLER'S LINE under the jitter (piCall compiled, piL inlined). PI-2 is the control (the callee does not
#  print). PINNED AT TODAY'S VALUES, intended = the interpreted twin (the file with `jitter;` deleted). BORN RED 2026-10-21.
run1 jitPrintInlineT "$T/jpi";   check "jitPrintInlineT runs" 0 $?
sentinel "jitPrintInlineT sentinel" "$T/jpi" "JITPRINTINLINE SENTINEL"
sed '/^jitter;$/d' "$(ip jitPrintInlineT)" > "$T/jpiI.src"; "$CB" "$T/jpiI.src" > "$T/jpiI" 2>&1; check "jitPrintInlineT interpreted twin runs" 0 $?
sentinel "jitPrintInlineT interpreted twin sentinel" "$T/jpiI" "JITPRINTINLINE SENTINEL"
kindRow "jitPrintInlineT the interpreted twin: PI-0 PI-1 PI-2 (the intended values)" "$(_jt "$T/jpiI" PI-0) $(_jt "$T/jpiI" PI-1) $(_jt "$T/jpiI" PI-2)" "46 46 46"
kindRow "jitPrintInlineT PI-2 control, a silent callee: = the twin" "$(_jt "$T/jpi" PI-2)" "46"
kindRow "jitPrintInlineT PI-1 the caller's line: DROPPED WHOLE (born red 2026-10-21; intended 1 line = the twin)" "$(grep -c '^PI-1 ' "$T/jpi")" "0"
kindRow "jitPrintInlineT PI-0 the callee's own print of piL (a field carrying its code) = the twin (born red 2026-10-21 empty; green since jit-list-handover: the list read hands over)" "$(_jt "$T/jpi" PI-0)" "46"
kindRow "jitPrintInlineT witness: piCall built 1 called 1 (piL inlined, no build of its own)" "$(grep -c '^=== jitter: piCall built 1 called 1 ===' "$T/jpi") $(grep -c '^=== jitter: piL ' "$T/jpi")" "1 0"

#  ⚑ jitReturnListT -- SEQ 392 R1, a find pinned on trunk (717c72f3): lefty's shape under an INTERPRETED caller --
#  rlOuter (refused by the net, interpreted) calls the compiled rlT, which calls the compiled rlY, whose `return rlY` is a
#  bare read of a field carrying a list. SEQ 393 A (Tony, R1): a handed-over return delivers its value and ends the
#  compiled function, so the caller's block runs on. RESPELLED SEQ 394 R1: the refusal device is a print reading the
#  unwritten rlLoc (RL-4), no longer the bare statement `rlLoc;`, which is F-129 (exit 139 once the caller ran past the
#  call). RL-1 is PI-1's (rlY's print inside rlT's print line) and is parked at today's value (SEQ 394 R2).
perl -e 'alarm 10; exec @ARGV' "$B" "$(ip jitReturnListT)" > "$T/jrl" 2>&1; _jrlx=$?
kindRow "jitReturnListT jitted run's exit = the twin" "$_jrlx" "0"
sentinel "jitReturnListT sentinel" "$T/jrl" "JITRETURNLIST SENTINEL"
kindRow "jitReturnListT RL-2 the interpreted caller's statements after the call = the twin (born red SEQ 394: 0, truncated)" "$(grep -c '^RL-2 ' "$T/jrl")" "2"
kindRow "jitReturnListT RL-4 the caller's last statement ran = the twin (born red SEQ 394: 0, truncated)" "$(grep -c '^RL-4 ' "$T/jrl")" "1"
kindRow "jitReturnListT RL-1 lines -- PI-1 (one-slot print buffer), parked: today 0, intended 1 line [ 46 ] = the twin" "$(grep -c '^RL-1 ' "$T/jrl")" "0"
sed '/^jitter;$/d' "$(ip jitReturnListT)" > "$T/jrlI.src"; "$CB" "$T/jrlI.src" > "$T/jrlI" 2>&1; check "jitReturnListT interpreted twin runs" 0 $?
sentinel "jitReturnListT interpreted twin sentinel" "$T/jrlI" "JITRETURNLIST SENTINEL"
kindRow "jitReturnListT the interpreted twin: RL-1, RL-2 lines, RL-4 lines (the intended values)" "$(_jt "$T/jrlI" RL-1) $(grep -c '^RL-2 ' "$T/jrlI") $(grep -c '^RL-4 ' "$T/jrlI")" "46 2 1"

#  ⚑ jitReturnMidT -- SEQ 394 R3: a handed-over return MID-BODY, with a statement after it whose effect shows. rmY is a
#  field carrying its code, so `return rmY;` is S6's list read, handed to run time; `rmAfter = 99;` follows it. rmT
#  (compiled) takes the call's value into rmV. Interpreted: rmV 46, rmAfter 0. Before SEQ 393 A the return ran at run time
#  and the function went on -- rmAfter 99, and rmV the last statement's 99. Stroke A's H7 lives here: the return's exit
#  branch removed -> RM-1 and RM-2 back to 99.
perl -e 'alarm 10; exec @ARGV' "$B" "$(ip jitReturnMidT)" > "$T/jrm" 2>&1; check "jitReturnMidT runs" 0 $?
sentinel "jitReturnMidT sentinel" "$T/jrm" "JITRETURNMID SENTINEL"
kindRow "jitReturnMidT RM-1 the call's value through a mid-body handed-over return = the twin (born red SEQ 394: 99)" "$(_jt "$T/jrm" RM-1)" "46"
kindRow "jitReturnMidT RM-2 the statement after the return did not run = the twin (born red SEQ 394: 99)" "$(_jt "$T/jrm" RM-2)" "0"
kindRow "jitReturnMidT witness: rmT built 1 called 1" "$(grep -c '^=== jitter: rmT built 1 called 1 ===' "$T/jrm")" "1"
sed '/^jitter;$/d' "$(ip jitReturnMidT)" > "$T/jrmI.src"; "$CB" "$T/jrmI.src" > "$T/jrmI" 2>&1; check "jitReturnMidT interpreted twin runs" 0 $?
sentinel "jitReturnMidT interpreted twin sentinel" "$T/jrmI" "JITRETURNMID SENTINEL"
kindRow "jitReturnMidT the interpreted twin: RM-1 RM-2 (the intended values)" "$(_jt "$T/jrmI" RM-1) $(_jt "$T/jrmI" RM-2)" "46 0"

#  ⚑ jitInlineBindT -- SEQ 396 B1: the inline arm's run-time argument bind (option (c)) and its push / pop-and-restore
#  on every exit of the inlined region. Each section: an inlined callee with the caller's argument, a self-call, then the
#  caller reads its own `argument` field at run time (a handed-over cerr). PINNED AT TODAY'S VALUES (trunk, seal 194),
#  which are the twin's; these rows carry Stroke B's H7 (ii) and (iii), and the cure must leave them as they are.
perl -e 'alarm 10; exec @ARGV' "$B" "$(ip jitInlineBindT)" > "$T/jib" 2>&1; check "jitInlineBindT runs" 0 $?
sentinel "jitInlineBindT sentinel" "$T/jib" "JITINLINEBIND SENTINEL"
kindRow "jitInlineBindT IB-1 fall-through: the caller's argument after each self-call = the twin" "$(_jt "$T/jib" IB-1)" "0 1 2"
kindRow "jitInlineBindT IB-2 callee ends on a refused statement: = the twin" "$(_jt "$T/jib" IB-2)" "0 1 2"
kindRow "jitInlineBindT IB-2 refusals (one per call; names differ by road) = the twin's count" "$(grep -c 'iterate: the source has no list' "$T/jib")" "3"
kindRow "jitInlineBindT IB-3 callee ends on a handed-over mid-body return: = the twin" "$(_jt "$T/jib" IB-3)" "0 1 2"
kindRow "jitInlineBindT IB-4 nested inline: = the twin" "$(_jt "$T/jib" IB-4)" "0 1 2"
kindRow "jitInlineBindT IB-5 the tail after the mid-body return never ran = the twin" "$(_jt "$T/jib" IB-5)" "0"
kindRow "jitInlineBindT witness: ibF ibFr ibFm ibFn each built 1 called 1" "$(grep -c '^=== jitter: ibF[rmn]* built 1 called 1 ===' "$T/jib")" "4"
sed '/^jitter;$/d' "$(ip jitInlineBindT)" > "$T/jibI.src"; "$CB" "$T/jibI.src" > "$T/jibI" 2>&1; check "jitInlineBindT interpreted twin runs" 0 $?
sentinel "jitInlineBindT interpreted twin sentinel" "$T/jibI" "JITINLINEBIND SENTINEL"
kindRow "jitInlineBindT the interpreted twin: IB-1 IB-2 IB-3 IB-4, IB-5 (the intended values)" "$(_jt "$T/jibI" IB-1) / $(_jt "$T/jibI" IB-2) / $(_jt "$T/jibI" IB-3) / $(_jt "$T/jibI" IB-4) / $(_jt "$T/jibI" IB-5)" "0 1 2 / 0 1 2 / 0 1 2 / 0 1 2 / 0"

#  ⚑ termCountT JITTED -- SEQ 396 B1: termCountT with `jitter;` after Start() (gen26's construction). tcWalk is compiled and
#  inlines tcRule(*tcR) and, inside it, tcChild(*tcCur) -- each a RUN-TIME argument (a published node) that the inline arm
#  bound at emit only, to null; tcRule's handed-over iterate then read an unbound `argument` (SEQ 392 R2). Intended = the
#  plain run. BORN RED at SEQ 396's pre-registration (170 `REFUSED argument` lines; 170 TCR / TCC lines against 664).
awk '/^Start\(\);/ && !d {print; print "jitter;"; d=1; next} {print}' "$(ip termCountT)" > "$T/tcJ.src"
perl -e 'alarm 60; exec @ARGV' "$B" "$T/tcJ.src" > "$T/tcJ.o" 2> "$T/tcJ.e"; check "termCountT jitted runs" 0 $?
sentinel "termCountT jitted sentinel" "$T/tcJ.o" "TERMCOUNT SENTINEL"
kindRow "termCountT jitted: REFUSED argument lines -- an unbound inlined argument (born red SEQ 396: 170)" "$(grep -c '^REFUSED argument ' "$T/tcJ.e")" "0"
#  greenDrift SEQ 463 R2 (2026-10-29): 670 -> 672 -- SHORTCUt's term is shortcut=SHORTCUTs (Shape S): a code action fires on a
#  labelled term, and the parse test lives on its own rule.
kindRow "termCountT jitted: TCR / TCC lines = the plain run's (born red SEQ 396: 170)" "$(grep -c '^TCR\|^TCC' "$T/tcJ.e")" "$(grep -c '^TCR\|^TCC' "$T/tc.e")"
#  noLineNumbers the jitted source carries one more line (`jitter;`), so every [line N] is one higher: compare the names
#  with the line numbers stripped. Until SEQ 402 this row compared them raw and could not go green (instrument defect).
kindRow "termCountT jitted: the refusals, by name, = the plain run's (born red SEQ 396)" "$(grep '^REFUSED' "$T/tcJ.e" | sed 's/ \[line [0-9]*\]//' | sort | md5 -q)" "$(grep '^REFUSED' "$T/tc.e" | sed 's/ \[line [0-9]*\]//' | sort | md5 -q)"

#  ⚑ jitHoistT -- SEQ 390 R0 (b) (Tony, 2026-10-21): A `:x a b` SCOPE HOIST CRASHES THE JITTER'S BUILD -- aCTionBlocK
#  (ruleActions.rtn:67) reads result = 0x1 inside jitBuildFunction's walk. Pinned at 139 under a 10 s alarm, BORN RED
#  2026-10-21; RE-PINNED at the twin's values SEQ 391 R1: aCTionScopeXP was `extern void`, so the walk read a garbage
#  register as the statement's result; it is now `extern GroupItem` and returns its argument. hzAct is then refused by the
#  net on hzL (the hoist is an unknown writer, docketed, SEQ 389 R2) and runs interpreted.
perl -e 'alarm 10; exec @ARGV' "$B" "$(ip jitHoistT)" > "$T/jhz" 2>&1; _jhzx=$?
kindRow "jitHoistT jitted run's exit = the twin (born red 2026-10-21, 139; green since SEQ 391)" "$_jhzx" "0"
kindRow "jitHoistT jitted HZ-1 printed (born red 2026-10-21; green since SEQ 391)" "$(grep -c '^HZ-1 ' "$T/jhz")" "1"

#  ---- refusalEndsT: AFTER A REFUSAL THE NEW ROAD ENDS THE ACTION, AS THE OLD ROAD DOES (Tony, SEQ 535 R1, SEQ 537 R1). The unit is
#  the action, not its caller, so the caller rows are the non-zero sibling. Each new-road row has its old-road twin, the oracle.
#  H7 (fix committed first, single fixture, alarm): opBodySeq's guard out, the movers AR-8, AR-J1, newJitIfUnsetT plain go red; opWhile's and opDo's out, while1 and do1 hang (exit 142); opIf's out, ifcall reads tail 1 -- an action called in the else arm clears the refusal, so the action runs on; opFor's out, the refusal count reads 19, the body running again and refusing once per pass. seq, while, do, for and if otherwise wind down with the guards out too, because a standing refusal silences operators, so those rows pin the behaviour and do not discriminate. No twin for while1 / do1: the old road hangs on both.
perl -e 'alarm 30; exec @ARGV' "$B" "$(ip refusalEndsT)" > "$T/re" 2> "$T/re.e"; _rex=$?
kindRow "refusalEndsT runs" "$_rex" "0"
sentinel "refusalEndsT sentinel" "$T/re" "REFUSALENDS SENTINEL"
_re () { grep "^RE $1 " "$T/re" | sed -e "s/^RE $1 //" -e 's/ *$//'; }
kindRow "refusalEndsT every action refused, by name" "$(grep -c '^REFUSED hz' "$T/re.e")" "16"
kindRow "refusalEndsT seq: the statement after the refusal does not run, new road" "$(_re 'seq new')" "tail 0"
kindRow "refusalEndsT seq: the old road's twin" "$(_re 'seq old')" "tail 0"
kindRow "refusalEndsT while: one pass, then the action ends, new road" "$(_re 'while new')" "passes 1 tail 0"
kindRow "refusalEndsT while: the old road's twin" "$(_re 'while old')" "passes 1 tail 0"
kindRow "refusalEndsT do: no second pass, new road" "$(_re 'do new')" "passes 0 tail 0"
kindRow "refusalEndsT do: the old road's twin" "$(_re 'do old')" "passes 0 tail 0"
kindRow "refusalEndsT for: one member, then the action ends, new road" "$(_re 'for new')" "passes 1 tail 0"
kindRow "refusalEndsT for: the old road's twin" "$(_re 'for old')" "passes 1 tail 0"
kindRow "refusalEndsT if: a refused condition takes neither arm, new road" "$(_re 'if new')" "arm 0 tail 0"
kindRow "refusalEndsT if: the old road's twin" "$(_re 'if old')" "arm 0 tail 0"
kindRow "refusalEndsT caller: the refusal ends the callee only, new road (non-zero sibling)" "$(_re 'caller new')" "tail 7"
kindRow "refusalEndsT caller: the old road's twin" "$(_re 'caller old')" "tail 7"
kindRow "refusalEndsT while 1: a literal condition ends with the action, new road" "$(_re 'while1 new')" "tail 0"
kindRow "refusalEndsT do while 1: a literal condition ends with the action, new road" "$(_re 'do1 new')" "tail 0"
kindRow "refusalEndsT if: a call in the else arm does not run the action on, new road" "$(_re 'ifcall new')" "arm 0 tail 0"
kindRow "refusalEndsT if: the old road's twin" "$(_re 'ifcall old')" "arm 0 tail 0"

#  ---- scopeValueT: =: THE VALUE SCOPE (Tony, 2026-11-06). A local takes the found field's value, a bare flag reads 1, an
#  absent field clears, a held group warns and clears. SV-6 is the claim the spelling exists for, and SV-7 is : on the same
#  field, still a holder. H7 (fix committed first, single fixture): the warning arm and the bare-flag arm out, SV-3a reads flagish, SV-10 has data, no warning; SV-11 stays, its non-zero sibling.
perl -e 'alarm 20; exec @ARGV' "$B" "$(ip scopeValueT)" > "$T/sv" 2> "$T/sv.e"; _svx=$?
kindRow "scopeValueT runs" "$_svx" "0"
sentinel "scopeValueT sentinel" "$T/sv" "SCOPEVALUE SENTINEL"
_sv () { grep "^$1 " "$T/sv" | sed 's/ *$//' | tr '\n' '|'; }
kindRow "scopeValueT SV-1 present values" "$(_sv SV-1)" "SV-1 present values 250 50|"
kindRow "scopeValueT SV-3a a bare flag and a member with no data read 1" "$(_sv SV-3a)" "SV-3a a bare flag reads 1 and a member with no data reads 1|"
kindRow "scopeValueT SV-4 absent has no data" "$(_sv SV-4)" "SV-4 absent no data|"
kindRow "scopeValueT SV-6 writing the local leaves the source" "$(_sv SV-6)" "SV-6 local 7 source 250|"
kindRow "scopeValueT SV-7 : on the same field still writes through" "$(_sv SV-7)" "SV-7 colon still writes through, source 8|"
kindRow "scopeValueT SV-8 value, miss clears, value" "$(_sv SV-8)" "SV-8 8|SV-8 no data|SV-8 8|"
kindRow "scopeValueT SV-9 through a cursor" "$(_sv SV-9)" "SV-9 a 11|SV-9 b 22|"
kindRow "scopeValueT SV-10 a held group leaves the local empty" "$(_sv SV-10)" "SV-10 held group left the local empty|"
kindRow "scopeValueT SV-11 its neighbour still reads (non-zero sibling)" "$(_sv SV-11)" "SV-11 its neighbour still reads 4|"
kindRow "scopeValueT the warning names the field and the form, once" "$(grep -c '^WARNING =: height in svHeld holds a group' "$T/sv.e")" "1"
#  ---- scopeValueNewT: =: ON kantGrammar (full monty step 1, stroke 2; fixit newRoadScopeStatement retired into it by mapping).
#  scopeValueT's actions moved to the new road; every SV line must equal scopeValueT's (the old road, run just above as $T/sv),
#  but SV-9: since stroke 3 (2026-11-20) it walks `for members grup in argument;` and its heights equal the old road's; its bare taG
#  reads 1 on the new road where the old road reads the member's tag -- pinned as read; fixit newRoadBareTagInFor (Clod's lane, Tony 2026-11-20).
perl -e 'alarm 20; exec @ARGV' "$B" "$(ip scopeValueNewT)" > "$T/svn" 2> "$T/svn.e"; _svnx=$?
kindRow "scopeValueNewT runs" "$_svnx" "0"
sentinel "scopeValueNewT sentinel" "$T/svn" "SCOPEVALUE SENTINEL"
kindRow "scopeValueNewT the six actions, frameMembers and frameWhole build on kantGrammar" "$(grep -c '^SVN BUILT [A-Za-z]* 1' "$T/svn.e" | tr -d ' ') of 8" "8 of 8"
_svo=$(grep '^SV-' "$T/sv" | grep -v '^SV-9 ' | tr '\n' '|'); _svn=$(grep '^SV-' "$T/svn" | grep -v '^SV-9 ' | tr '\n' '|')
kindRow "scopeValueNewT every SV line but SV-9 equals the old road's (vacuity: 13 lines)" "$( [ -n "$_svo" ] && [ "$_svo" = "$_svn" ] && echo same || echo differ) $(grep '^SV-' "$T/svn" | grep -vc '^SV-9 ' | tr -d ' ')" "same 13"
#  the refusal counted is the one printed while viaCursor builds (between heldWarns' and viaCursor's SVN BUILT lines); frameMembers
#  and frameWhole print three more of the same while they build, below
_sv9 () { grep '^SV-9 ' "$1" | sed 's/^SV-9 [^ ]* //' | tr '\n' '|'; }
kindRow "scopeValueNewT SV-9 for members walks the members: its heights = the old road's (vacuity: 2 lines)" "$( [ -n "$(_sv9 "$T/sv")" ] && [ "$(_sv9 "$T/sv")" = "$(_sv9 "$T/svn")" ] && echo same || echo differ) $(grep -c '^SV-9 ' "$T/svn" | tr -d ' ')" "same 2"
kindRow "scopeValueNewT SV-9 bare taG in the walk reads 1 on the new road, the tag on the old (fixit newRoadBareTagInFor)" "$(grep '^SV-9 ' "$T/svn" | awk '{print $2}' | tr '\n' ' ')/ $(grep '^SV-9 ' "$T/sv" | awk '{print $2}' | tr '\n' ' ')" "1 1 / a b "

#  ---- forMembersT: THE FOR-FILTER ON kantGrammar (full monty step 1, stroke 3; Tony, 2026-11-20: `for members x in y;`, members only).
#  Fixit newRoadForFilter retired into it by mapping: its control fxCtl (a plain for builds) -> FM-4 and FM-5; its gap fxBad (the trailing
#  word refused) -> FM-9, now by ruling (the line names the new spelling); the filter it waited for -> FM-1, FM-2, FM-10.
#  H7 (fix committed first, single fixture): forWalk's members-only line out -> FM-1 reads at1 at2 m1 m2 m3, FM-2 and FM-10 walk the
#  attributes too, red; the second followedBy (after members) out -> FM-8 reads ft ft ft (membersX taken as members + cursor X), red;
#  FORWORd out -> FM-6 and FM-7 refuse as "a keyword inside an expression" and print a line, red.
#  Stroke 3b (2026-11-20, for attributes): FORATTRs/FORBACKATTRs out -> FM-6 and FM-3 refused, red; followedBy after attributes out ->
#  FM-11 reads ft ft, red; the attrs ops passing no filter (rebuilt) -> FM-3 and FM-6 walk m1 m2 m3 too, red.
perl -e 'alarm 30; exec @ARGV' "$B" "$(ip forMembersT)" > "$T/fm" 2> "$T/fm.e"; _fmx=$?
kindRow "forMembersT runs" "$_fmx" "0"
sentinel "forMembersT sentinel" "$T/fm" "FORMEMBERS SENTINEL"
_fm () { grep "^$1 " "$T/fm" | sed 's/^[^ ]* //' | tr -d ' ' | tr '\n' '|'; }
kindRow "forMembersT the eleven bodies build on kantGrammar" "$(grep -c '^FMN BUILT [A-Za-z]* 1' "$T/fm.e" | tr -d ' ') of 11" "11 of 11"
kindRow "forMembersT FM-0 the old road's for x in y; members (the oracle)" "$(_fm FM-0)" "m1|m2|m3|"
kindRow "forMembersT FM-1 for members x in y; = the old road's walk" "$(_fm FM-1) $( [ -n "$(_fm FM-0)" ] && [ "$(_fm FM-0)" = "$(_fm FM-1)" ] && echo same || echo differ)" "m1|m2|m3| same"
kindRow "forMembersT FM-2 for members x in <- y; last to first" "$(_fm FM-2)" "m3|m2|m1|"
kindRow "forMembersT FM-4 the plain for walks all five (control)" "$(_fm FM-4)" "at1|at2|m1|m2|m3|"
kindRow "forMembersT FM-5 a plain for with its block on the next line still builds and walks" "$(_fm FM-5)" "at1|at2|m1|m2|m3|after|"
kindRow "forMembersT FM-10 members, block on the next line, continue and break" "$(_fm FM-10)" "m1|m3|after|"
kindRow "forMembersT FM-0a the old road's for x in y; attributes (the oracle)" "$(_fm FM-0a)" "at1|at2|"
kindRow "forMembersT FM-6 for attributes x in y; (stroke 3b) = the old road's walk, then the next statement" "$(_fm FM-6) $( [ -n "$(_fm FM-0a)" ] && [ "$(_fm FM-0a)after|" = "$(_fm FM-6)" ] && echo same || echo differ)" "at1|at2|after| same"
kindRow "forMembersT FM-3 for attributes x in <- y; last to first" "$(_fm FM-3)" "at2|at1|"
kindRow "forMembersT FM-11 a cursor named attributesX is a cursor: the plain walk" "$(_fm FM-11)" "at1|at2|m1|m2|m3|"
kindRow "forMembersT FM-7 any other word refuses by its name (each)" "$(grep -c '^REFUSED FOr each -- only members or attributes is ruled between for and the cursor' "$T/fm.e") $(_fm FM-7)" "1 after|"
kindRow "forMembersT FM-8 a cursor named membersX is a cursor: the plain walk" "$(_fm FM-8)" "at1|at2|m1|m2|m3|"
kindRow "forMembersT FM-9 the trailing old-road spelling refuses, naming the new spelling" "$(grep -c '^REFUSED FOr a trailing attributes / members -- on the new road the filter goes before the cursor: for members x in y; or for attributes x in y;' "$T/fm.e") $(_fm FM-9)" "1 after|"
kindRow "forMembersT REFUSED lines, all (two by name above; nothing else)" "$(grep -c '^REFUSED' "$T/fm.e")" "2"

#  ---- printDotT: A DOTTED PRINT ITEM ON kantGrammar (full monty step 1, stroke 4; fixit newRoadPrintDotItem retired into it by mapping:
#  its control fxCtl (plain items build) -> PD-4; its gap fxBad (`cerr "a" x.taG "b"` refused) -> PD-1 and PD-2, now built and equal).
#  A dot and its name bind to the operand before a run or an operator sees them (Tony, 2026-10-06 R1: prefix first, then postfixes).
#  H7 (fix committed first): the dotPostfix block out -> PD-1, PD-2, PD-3, PD-5, PD-6 vanish, four "REFUSED ." lines and one "Operator +
#  cannot apply", red.
perl -e 'alarm 30; exec @ARGV' "$B" "$(ip printDotT)" > "$T/pd" 2> "$T/pd.e"; _pdx=$?
kindRow "printDotT runs" "$_pdx" "0"
sentinel "printDotT sentinel" "$T/pd" "PRINTDOT SENTINEL"
kindRow "printDotT the body builds on kantGrammar, nothing refused" "$(grep -c '^PDN BUILT pdBody 1' "$T/pd.e") $(grep -c '^REFUSED' "$T/pd.e")" "1 0"
_pdo=$(sed -n '/^PD OLD/,/^PD NEW/p' "$T/pd" | grep '^PD-' | tr '\n' '|'); _pdn=$(sed -n '/^PD NEW/,$p' "$T/pd" | grep '^PD-' | tr '\n' '|')
kindRow "printDotT PD-1..PD-6 on the new road = the old road's (vacuity: 6 lines)" "$( [ -n "$_pdo" ] && [ "$_pdo" = "$_pdn" ] && echo same || echo differ) $(sed -n '/^PD NEW/,$p' "$T/pd" | grep -c '^PD-' | tr -d ' ')" "same 6"
kindRow "printDotT PD-2 argument.taG mid-list (tester's six statements' shape)" "$(sed -n '/^PD NEW/,$p' "$T/pd" | grep '^PD-2 ' | sed 's/ *$//')" "PD-2 x pdArg y pdY"
kindRow "printDotT PD-5 pdA + pdB.val reads 7 (the dot binds first; non-zero)" "$(sed -n '/^PD NEW/,$p' "$T/pd" | grep '^PD-5 ' | sed 's/ *$//')" "PD-5 7"

#  ---- newRoadMarkT / newRoadMarkNoKgT: THE newRoad MARK (full monty step 2, Tony, 2026-11-20). A bare `newRoad` on an action's
#  definition makes processCode read its body on kantGrammar's STARt; a marked body that does not build there (a statement refused
#  in the build counts: kantGrammar's bodyRefused) is refused naming the action and NOT read on the old grammar; unmarked bodies are
#  untouched. Road proof: `7 #5d` reads [ 7 ] on kantGrammar, [     7 ] on the old grammar.
#  H7 (fix committed first, single fixture): (1) the mark not read -> NM-1 [     7 ] and nmBad walks, red; (2) bodyRefused not read
#  -> nmBad is not refused and prints NM-3 ran, red.
perl -e 'alarm 30; exec @ARGV' "$B" "$(ip newRoadMarkT)" > "$T/nm" 2> "$T/nm.e"; _nmx=$?
kindRow "newRoadMarkT runs" "$_nmx" "0"
sentinel "newRoadMarkT sentinel" "$T/nm" "NEWROADMARK SENTINEL"
kindRow "newRoadMarkT unmarked twins on the old grammar: road proof, and the old for-filter walks a b c" "$(sed -n '/^NM OLD/,/^NM NEW/p' "$T/nm" | grep '^NM-1 ' | sed 's/ *$//') $(sed -n '/^NM OLD/,/^NM NEW/p' "$T/nm" | grep -c '^NM-3 nmE' | tr -d ' ')" "NM-1 [     7 ] 3"
kindRow "newRoadMarkT marked nmGood read on kantGrammar, both calls (cached body reached twice)" "$(sed -n '/^NM NEW/,/^NM AFTER/p' "$T/nm" | grep '^NM-[12] ' | sed 's/ *$//' | tr '\n' '|')" "NM-1 [ 7 ]|NM-2 7 nmArg|NM-1 [ 7 ]|NM-2 7 nmArg2|"
kindRow "newRoadMarkT marked nmBad refused by name on both calls, and nothing of it ran (no fallback)" "$(grep -c '^REFUSED nmBad -- is marked newRoad, and its body does not build on kantGrammar' "$T/nm.e" | tr -d ' ') $(sed -n '/^NM NEW/,$p' "$T/nm" | grep -c '^NM-3' | tr -d ' ')" "2 0"
kindRow "newRoadMarkT the only other refusal lines are the two FOr trailing-word lines" "$(grep -c '^REFUSED' "$T/nm.e" | tr -d ' ')" "4"
perl -e 'alarm 30; exec @ARGV' "$B" "$(ip newRoadMarkNoKgT)" > "$T/nk" 2> "$T/nk.e"; _nkx=$?
kindRow "newRoadMarkNoKgT runs" "$_nkx" "0"
sentinel "newRoadMarkNoKgT sentinel" "$T/nk" "NEWROADMARKNOKG SENTINEL"
kindRow "newRoadMarkNoKgT marked body refused by name with kantGrammar not loaded, not run; the unmarked one runs" "$(grep -c "^REFUSED nkGood -- is marked newRoad, and KantGrammar's STARt is not loaded" "$T/nk.e" | tr -d ' ') $(grep -c '^NK-1' "$T/nk" | tr -d ' ') $(grep -c '^NK-2 ran' "$T/nk" | tr -d ' ')" "1 0 1"
#  ---- starSubT: A STAR THEN A SUBSCRIPT ON A HELD FIELD, BOTH ROADS (full monty step 3, GO 4 item 1; 2026-11-27). *h["name"] is (*h)["name"].
#  On kantGrammar the star was handed the folded subscript's nothing and the run ended at exit 139 (what stopped drawImage; fixit
#  newRoadLabelSubscriptCrash, retired into IE-25's new-road row above and these). Each action has an old-road twin and a newRoad twin.
#  H7 (starBindsName taken out of kantGrammar): exit 139, no sentinel, the NEW block empty -- every row below but the old-road one red.
perl -e 'alarm 30; exec @ARGV' "$B" "$(ip starSubT)" > "$T/ss" 2> "$T/ss.e"; _ssx=$?
kindRow "starSubT runs" "$_ssx" "0"
sentinel "starSubT sentinel" "$T/ss.e" "STARSUB SENTINEL"
_ssOld="$(sed -n '/^SS OLD/,/^SS NEW/p' "$T/ss.e" | grep '^SS-' | sed 's/ *$//' | tr '\n' '|')"
_ssNew="$(sed -n '/^SS NEW/,$p' "$T/ss.e" | grep '^SS-' | sed 's/ *$//' | tr '\n' '|')"
kindRow "starSubT old road: the read, the number beside it plus one, the if, two holders, a name the field lacks" "$_ssOld" "SS-1 cd|SS-1n 8|SS-2 present|SS-2 done|SS-3 cd|SS-4 after|SS-4 ssV|"
kindRow "starSubT new road reads what the old road reads, row for row" "$_ssNew" "$_ssOld"
kindRow "starSubT new road by value (not only by agreement): SS-1n 8 and SS-3 cd" "$(echo "$_ssNew" | tr '|' '\n' | grep -c '^SS-1n 8$' | tr -d ' ') $(echo "$_ssNew" | tr '|' '\n' | grep -c '^SS-3 cd$' | tr -d ' ')" "1 1"
kindRow "starSubT nothing refused on either road" "$(grep -c '^REFUSED' "$T/ss.e" | tr -d ' ')" "0"
#  ---- starHeldIfT: A STAR AND A SUBSCRIPT ON A HOLDER, WHATEVER KIND OF NAME IT IS, BOTH ROADS (Clay's GO 2, ruled by Tony 2026-11-28; SEQ 808).
#  *h["x"] is the held field's x and h["x"] the holder's own. The holder: a declared field written before the body is first built (SH-1), a local
#  (SH-2), the argument, read with no star (SH-3), two hops, declared and local (SH-4, SH-5). MOVED: the declared holder is pointed at another
#  field and read again. Before the cure (incant/kantGrammar INVOKEr, baseIsTheName) the new road's SH-1 and SH-4 read 0 1 0 1 with nothing read,
#  and after the move SH-1 still read 7. H7 (the cure taken out, committed first): those three new-road rows and the agreement row go red.
perl -e 'alarm 30; exec @ARGV' "$B" "$(ip starHeldIfT)" > "$T/sh" 2> "$T/sh.e"; _shx=$?
kindRow "starHeldIfT runs" "$_shx" "0"
sentinel "starHeldIfT sentinel" "$T/sh.e" "STARHELD SENTINEL"
_shBlk () { awk -v a="$1" -v b="$2" '$0 ~ "^"a" *$" {p=1; next} $0 ~ "^"b" *$" {p=0} p && /^SH-/' "$T/sh.e" | sed 's/ *$//' | tr '\n' '|'; }
_shOld=$(_shBlk "SH OLD" "SH NEW"); _shNew=$(_shBlk "SH NEW" "SH MOVED OLD")
_shStar="if-star-held 1 if-less-held 0 if-star-plain 1 if-less-plain 0 read-star-plain 7 if-star-missing 0"
kindRow "starHeldIfT old road: declared, local, the argument, two hops declared and local -- the star reaches the held field, one star less does not, a missing name is silent" "$_shOld" "SH-1 declared $_shStar|SH-2 local $_shStar|SH-3 argument if-held 1 if-plain 1 read-plain 7 if-missing 0|SH-4 declared-two-hops $_shStar|SH-5 local-two-hops $_shStar|"
kindRow "starHeldIfT new road reads what the old road reads, row for row" "$_shNew" "$_shOld"
kindRow "starHeldIfT new road by value, the declared holder (SH-1) and the declared two hops (SH-4): lines that read 1 0 1 0 7 0" "$(echo "$_shNew" | tr '|' '\n' | grep -c "^SH-[14] declared.* $_shStar\$" | tr -d ' ')" "2"
kindRow "starHeldIfT MOVED: the declared holder pointed at another field reads that field's 9, old road / new road (a body does not keep what the holder held when it was built)" "$(_shBlk "SH MOVED OLD" "SH MOVED NEW" | grep -c 'read-star-plain 9 ' | tr -d ' ') $(_shBlk "SH MOVED NEW" "STARHELD SENTINEL" | grep -c 'read-star-plain 9 ' | tr -d ' ')" "1 1"
kindRow "starHeldIfT nothing refused on either road" "$(grep -c '^REFUSED' "$T/sh.e" | tr -d ' ')" "0"
#  ---- takesTwoT: AN OPERATOR WITH NOTHING ON ITS RIGHT REFUSES BY NAME, NEW ROAD ONLY (Tony's takes / leaves ruling 6, 2026-12-04; Clay's GO 1 of 2026-12-05; SEQ 844).
#  sq = x *; and sq = x +; read 7 silently on both roads: the operator was dropped. On the new road (incant/kantGrammar EXPRESSIOn, takesTwo) each now
#  refuses as "REFUSED <op> -- <op> takes two, it was given one" and its marked body does not build. The old road is pinned as it reads. TT-3 (sq = * x;)
#  is a star read and does not refuse; TT-4 refused before and still does; TT-5 and TT-6 are controls; TT-7 (if x ==;) and TT-8 (sq =;) are caught by the
#  same test. H7 (the takesTwo block out, committed first): the four refusal rows, the count row and the new-road value row go red.
perl -e 'alarm 30; exec @ARGV' "$B" "$(ip takesTwoT)" > "$T/tt" 2> "$T/tt.e"; _ttx=$?
kindRow "takesTwoT runs" "$_ttx" "0"
sentinel "takesTwoT sentinel" "$T/tt.e" "TAKESTWO SENTINEL"
_ttBlk () { awk -v a="$1" -v b="$2" '$0 ~ "^"a" *$" {p=1; next} $0 ~ "^"b" *$" {p=0} p && /^(TT-[0-9] sq|REFUSED)/' "$T/tt.e" | sed 's/ *$//; s/ \[line [0-9]*\]$//' | tr '\n' '|'; }
_ttOld=$(_ttBlk "TT OLD" "TT NEW"); _ttNew=$(_ttBlk "TT NEW" "TAKESTWO SENTINEL")
kindRow "takesTwoT old road, pinned as it reads: x * and x + read 7 with nothing said, * x leaves no value, x * 3 4 and if x ==; refuse in the old road's words, sq =; leaves no value" "$_ttOld" "TT-1 sq 7|TT-2 sq 7|TT-3 sq sq|REFUSED x -- Operator * -- cannot apply to these operands|TT-5 sq 21|TT-6 sq 8|REFUSED x -- Operator == -- an operand that is nothing|TT-8 sq sq|"
kindRow "takesTwoT old road says 'takes two' nowhere" "$(sed -n '/^TT OLD/,/^TT NEW/p' "$T/tt.e" | grep -c 'takes two' | tr -d ' ')" "0"
_ttRef () { sed -n '/^TT NEW/,$p' "$T/tt.e" | sed 's/ *$//' | grep -cxF "REFUSED $1 -- $1 takes two, it was given one" | tr -d ' '; }
kindRow "takesTwoT new road TT-1 sq = x *; refused by name: * takes two, it was given one" "$(_ttRef '*')" "1"
kindRow "takesTwoT new road TT-2 sq = x +; refused by name: + takes two, it was given one" "$(_ttRef '+')" "1"
kindRow "takesTwoT new road TT-7 if x ==; refused by name: == takes two, it was given one" "$(_ttRef '==')" "1"
kindRow "takesTwoT new road TT-8 sq =; refused by name: = takes two, it was given one" "$(_ttRef '=')" "1"
kindRow "takesTwoT 'takes two' is said four times in the run, no more" "$(grep -c 'takes two, it was given one' "$T/tt.e" | tr -d ' ')" "4"
kindRow "takesTwoT new road, what ran: * x reads as on the old road (a star read, not refused), x * 3 4 refused as before, the controls read 21 and 8, and nothing of a refused body ran" "$(echo "$_ttNew" | tr '|' '\n' | grep -v 'takes two\|is marked newRoad' | grep . | tr '\n' '|')" "TT-3 sq sq|REFUSED * -- a list of adjacent operands is not built on the new road yet|TT-5 sq 21|TT-6 sq 8|"
kindRow "takesTwoT new road: the five refused bodies say they do not build, by name (ttN1 ttN2 ttN4 ttN7 ttN8)" "$(grep -o 'REFUSED ttN[0-9] -- is marked newRoad, and its body does not build' "$T/tt.e" | awk '{print $2}' | tr '\n' ' ')" "ttN1 ttN2 ttN4 ttN7 ttN8 "
#  ---- queryT: isQUERY, THE FIRST BUILD -- flat queries, kant only (Clay's GO 1 of 2026-12-05 15:44; Tony's rulings 1 to 8 of that day; SEQ 848).
#  incant/query: runQuery (a request with query:= and source:=), queryBuild (writes and compiles the body, one queryLeaf call a child of the
#  query, kept on the query as the property queryBody<children>), queryLeaf (one term against the candidate: any child with the
#  term's tag, attribute or member; a valued term needs a child with an equal value), querySigns (the refusals). All four marked newRoad.
#  Each match row stands against a hand loop where one can be written. The signs refuse by name; ? + * and jitEmitter= leave nothing kant
#  can read and are PINNED AS READ (a ruling for Tony). H7 (the leaf's value check out, committed first): QT-2, QT-3, QT-4, QT-R2 and QT-R4 go red; the member guard out of runQuery: QT-7 reads 2:att:m1:.
perl -e 'alarm 30; exec @ARGV' "$B" "$(ip queryT)" > "$T/qt" 2> "$T/qt.e"; _qtx=$?
kindRow "queryT runs" "$_qtx" "0"
sentinel "queryT sentinel" "$T/qt.e" "QUERYT SENTINEL"
_qt () { sed 's/^ *//; s/ *$//' "$T/qt.e" | grep "^QT-$1 " | sed 's/.*-> *//' | tr '\n' '|'; }
_qtSix="6:>=:>:==:<=:<:!=:|"
kindRow "queryT QT-1 qTest (compareTier irWIDE) over Operators finds the six, by name" "$(_qt 1)" "$_qtSix"
kindRow "queryT QT-1h a hand loop asking both attributes finds the same six" "$(_qt 1h)" "$(_qt 1)"
#  QT-1b re-pinned by sentence (SEQ 854, the query repair): the body no longer names a shared field. Each leaf call is handed the run's call record and takes
#  the next term from its counter, so the text is the same call once a child; the text is read off the body (queryText), there being no shared buffer.
kindRow "queryT QT-1b the generated body: one queryLeaf call a child of the query, joined by &&, each handed the call record" "$(_qt 1b)" "{ return queryLeaf(argument)&& queryLeaf(argument)&& queryLeaf(argument); }|"
kindRow "queryT QT-2 a valued term no operator has finds none" "$(_qt 2)" "0:|"
kindRow "queryT QT-3 a valued term some have (irCOUNT=add i32) finds exactly those / the hand loop comparing the text" "$(_qt 3)$(_qt 3h)" "1:+:|1:+:|"
kindRow "queryT QT-4 kind=blue: c2 (the tag, no value) and c3 (another value) fail; c4 (the tag only as a member) and c5 (the tag twice, the second passes) are found" "$(_qt 4)" "3:c1:c4:c5:|"
kindRow "queryT QT-5 a term with no value asks only that the child is there (c6 has no kind)" "$(_qt 5)" "5:c1:c2:c3:c4:c5:|"
kindRow "queryT QT-7 only a source's MEMBERS are candidates: an attribute of the source that holds kind=blue is not tried, the member is (the guard out: 2:att:m1:)" "$(_qt 7)" "1:m1:|"
kindRow "queryT QT-6 over firstLight's members, ok is found in bar, which holds it as a member" "$(_qt 6)" "1:bar:|"
kindRow "queryT QT-B1 a query run twice keeps its body: the same field, and there" "$(_qt B1)" "11|"
kindRow "queryT QT-R a query REDEFINED after it was built (irWIDE=zzz added): 8 before, none after, a second body beside the first, none again" "$(_qt R1)$(_qt R2)$(_qt R3)$(_qt R4)" "8:~=:IN:>=:>:==:<=:<:!=:|0:|1 1 0|0:|"
_qtRef () { sed 's/^ *//; s/ *$//' "$T/qt.e" | grep -cxF "REFUSED $1" | tr -d ' '; }
kindRow "queryT sign a, refused by name: a term written as a member / a term with a term of its own; each hands back nothing" "$(_qtRef 'qMember -- term inner is written as a member; nested terms are not built yet') $(_qtRef 'qNested -- term irWIDE has terms of its own; nested terms are not built yet') $(_qt Sa1)$(_qt Sa2)" "1 1 0:|0:|"
kindRow "queryT sign b, refused by name: operateMethod, ruleMethod, parseAction on a query's define line" "$(_qtRef 'qOp -- it carries the slot word operateMethod -- slot words in a query are not built yet') $(_qtRef 'qRule -- it carries the slot word ruleMethod -- slot words in a query are not built yet') $(_qtRef 'qParse -- it carries the slot word parseAction -- slot words in a query are not built yet') $(_qt Sb1)$(_qt Sb2)$(_qt Sb3)" "1 1 1 0:|0:|0:|"
kindRow "queryT sign b, PINNED AS READ, NOT RULED RIGHT: jitEmitter=name is run and not kept, kant cannot see it, the query matches on its other term (8)" "$(_qt Sb4)" "8:~=:IN:>=:>:==:<=:<:!=:|"
kindRow "queryT sign c, refused by name: a query that carries code; the code never ran" "$(_qtRef "qCode -- a query's action (its code) is not built yet") $(_qt Sc) $(grep -c 'QT FIRED' "$T/qt.e" | tr -d ' ')" "1 0:| 0"
kindRow "queryT sign d, PINNED AS READ, NOT RULED RIGHT: ? + * on a term leave nothing kant can read; the term is required and nothing says so" "$(_qt Sd1)$(_qt Sd2)$(_qt Sd3)" "$_qtSix$_qtSix$_qtSix"
kindRow "queryT errant, refused by name: no isQuery mark / no terms / a request with no query / with no source; each hands back nothing" "$(_qtRef 'qNoMark -- it is not a query: it carries no isQuery mark') $(_qtRef 'qNoTerms -- a query with no terms would match everything') $(_qtRef 'runQuery -- the request qtNoQuery holds no query (query:=)') $(_qtRef 'runQuery -- the request qtNoSource holds no source (source:=)') $(_qt E1)$(_qt E2)$(_qt E3)$(_qt E4)" "1 1 1 1 0:|0:|0:|0:|"
kindRow "queryT errant: a source with no list hands back an empty result and says nothing" "$(_qt E5) $(sed -n '/^QT-E4/,/^QT TOP/p' "$T/qt.e" | grep -vc '^QT\|^ *$' | tr -d ' ')" "0:| 0"
kindRow "queryT the run says REFUSED ten times, no more (the ten rows above)" "$(grep -c '^ *REFUSED' "$T/qt.e" | tr -d ' ')" "10"
kindRow "queryT QT-T1 runQuery called at a file's top level finds the six / QT-T2 Operators keeps its 79 and >= its parent" "$(_qt T1)$(_qt T2)" "${_qtSix}79 Operators|"
#  THE QUERY REPAIR (Clay's GO 1 of 2026-12-09 10:20; SEQ 854, assigned by Clod; fixit queryHolderCandidate retired by mapping to these four rows).
#  runQuery's working fields (queryAt, queryNow, queryN, queryKey, queryReq, queryBuf) are gone from Utilities: a run makes a call record with new()
#  and hands it on as the argument, and queryBuild joins its text in a local. A candidate that is a holder is passed over.
#  H7s, each on the committed file, measured: the holder guard out of runQuery -> QT-H1 reads 9 (currentMETHOD); incant/query as it was at seal 589 ->
#  the run never ends at QT-H2 (alarm, exit 142) and every row from the sentinel on is red.
kindRow "queryT QT-H1 PIN 1: newRoad over pROPERTIEs finds the eight marked at kantGrammar's foot, by name; currentMETHOD, a holder, is no hit" "$(_qt H1)" "8:show:showAddRegs:showCheckFiles:showFinish:showLoadFiles:showNow:showSearch:showStage:|"
kindRow "queryT QT-H2 PIN 2: a query over Utilities comes back (a term nothing carries: 0 hits)" "$(_qt H2)" "0:|"
_qtH3="$(_qt H3)"
kindRow "queryT QT-H3 a query whose source is the registry its own actions live in: newRoad over Utilities finds as many as incant/utilities and incant/query mark (more than 0), runQuery, querySigns, queryBuild and queryLeaf among them" "${_qtH3%%:*} $(for a in runQuery querySigns queryBuild queryLeaf; do printf '%s' "$_qtH3" | grep -c ":$a:" | tr -d ' \n'; done) $([ "${_qtH3%%:*}" -gt 0 ] 2>/dev/null && echo some || echo NONE)" "$(( $(grep -c '^    [A-Za-z]* newRoad code={' incant/utilities) + $(grep -c '^    [A-Za-z]* newRoad code={' incant/query) )) 1111 some"
kindRow "incant/query defines its four actions and no other field: no working field of a query is a candidate (names defined at the file's define)" "$(sed -n '/^define$/,/^    ;$/p' incant/query | grep '^    [^ /;]' | awk '{print $1}' | sort | xargs)" "queryBuild queryLeaf querySigns runQuery"
INCANT_NEWROAD_CALLS=1 perl -e 'alarm 30; exec @ARGV' "$B" "$(ip queryT)" > "$T/qtw" 2> "$T/qtw.e"; _qtwx=$?
_qtW () { sed 's/^ *//; s/ *$//' "$T/qtw.e" | awk -v a="$1" -v b="$2" '$0==a {p=1; next} $0==b {p=0} p' | grep -c "^NEWROADCALL $3\$" | tr -d ' '; }
kindRow "queryT armed run exits 0, and all four actions are read on kantGrammar (each called at least once on the new road)" "$_qtwx $(for a in runQuery querySigns queryBuild queryLeaf; do grep -q "NEWROADCALL $a\$" "$T/qtw.e" && printf '%s ' "$a"; done)" "0 runQuery querySigns queryBuild queryLeaf "
kindRow "queryT A QUERY RUN TWICE BUILDS ITS BODY ONCE: in the second run of qTest, runQuery calls / queryBuild calls" "$(_qtW 'QT BLOCK B' 'QT BLOCK R' runQuery) $(_qtW 'QT BLOCK B' 'QT BLOCK R' queryBuild)" "1 0"
kindRow "queryT the redefined query: three runs, two builds (first use, and once after the redefinition)" "$(_qtW 'QT BLOCK R' 'QT SIGNS' runQuery) $(_qtW 'QT BLOCK R' 'QT SIGNS' queryBuild)" "3 2"
#  ---- assignTextT: F-169, THE CURE AT THE ROOT (Clay's GO 1 of 2026-12-09 15:30; Tony, 11:08: "yes on the three line cure"; SEQ 858).
#  A string expression read on incant/grammar (an unmarked body, a file's top level) handed back the grammar's own parse node, so = copied
#  its three parts (PrintXP) onto the target and the target's attributes were gone. aCTionStringXP now hands back a fresh field holding the
#  text, as the new road's opStringList does; opAssign is not changed. Each row prints text, the count of parts, the last part's name and
#  the height it holds. H7 (the binary before the cure, kept and run on this fixture): AT-1, AT-3, AT-8 read "parts 3 last PrintXP height 0",
#  AT-2 and AT-9 read "parts 3", the slot and the new() field read "parts 3 last PrintXP"; AT-6 and AT-7 read as they do now.
perl -e 'alarm 30; exec @ARGV' "$B" "$(ip assignTextT)" > "$T/at" 2> "$T/at.e"; _atx=$?
kindRow "assignTextT runs" "$_atx" "0"
sentinel "assignTextT sentinel" "$T/at.e" "ASSIGNTEXTT SENTINEL"
_at () { sed 's/^ *//; s/ *$//' "$T/at.e" | grep "^AT-$1 " | sed "s/^AT-$1 //" | tr '\n' '|'; }
kindRow "assignTextT AT-1 old road: a string expression onto a field that holds height: the text is written, the one part is its height, 40" "$(_at 1)" "red parts 1 last height height 40|"
kindRow "assignTextT AT-2 old road: a local that took a string expression holds the text and no parts" "$(_at 2)" "redx parts 0|"
kindRow "assignTextT AT-3 old road: a plain = from that local wipes nothing" "$(_at 3)" "redx parts 1 last height height 40|"
kindRow "assignTextT AT-4 old road: a slot holds the text and no parts / the field it sits on keeps its two" "$(_at '4 slot')$(_at '4 host')" "red parts 0 last none height 0|atReq parts 2 last height height 40|"
kindRow "assignTextT AT-5 old road: a field made by new() holds the text and no parts" "$(_at 5)" "red parts 0 last none height 0|"
kindRow "assignTextT AT-6, AT-7 the same two writes in a body marked newRoad" "$(_at 6)$(_at 7)" "red parts 1 last height height 40|redx parts 1 last height height 40|"
kindRow "assignTextT THE TWO ROADS AGREE: AT-1 = AT-6 and AT-3 = AT-7 (and neither is empty)" "$(_at 1)$(_at 3) $([ -n "$(_at 1)" ] && echo read || echo EMPTY)" "$(_at 6)$(_at 7) read"
kindRow "assignTextT AT-8 top level: a string expression onto a declared field that holds height / AT-9 onto one that holds nothing" "$(_at 8)$(_at 9)" "red parts 1 last height height 40|redy parts 0|"
kindRow "assignTextT no part named PrintXP is left on any target, and nothing was refused" "$(grep -c 'PrintXP' "$T/at.e" | tr -d ' ') $(grep -c 'REFUSED' "$T/at.e" | tr -d ' ')" "0 0"
#  ---- defineRefuseT: THE EMPTIED TEXT AND THE UNCLOSED QUOTE REFUSE BY NAME (Clay's GO 1 of 2026-12-09 16:10; Tony: "yes", 16:05; SEQ 860).
#  Census docs/defineMistakesRecon.md, rows 3 and 1. An entry's OWN value written "" or '' read quoteBody; one whose quote never closed read
#  "Hello, and took the next word as a part. Both are refused where the name and the value meet (refuseDefineValue, called by aCTionTraiT),
#  before the value is written; aCTionDefinE then defines nothing for that entry, removes nothing, and ends the refusal there. Each block
#  lists the registry afterwards. NOT COVERED, pinned as read: an attribute's emptied text; the unclosed quote written in a file (ABANDONED).
#  H7 (the call out of aCTionTraiT, committed first, rebuilt): 0 refusals; DR-1 defines greeting reading quoteBody; DR-4 reads "Hello,.
perl -e 'alarm 30; exec @ARGV' "$B" "$(ip defineRefuseT)" > "$T/dr" 2> "$T/dr.e"; _drx=$?
kindRow "defineRefuseT runs" "$_drx" "0"
sentinel "defineRefuseT sentinel" "$T/dr.e" "DEFINEREFUSET SENTINEL"
_dr () { sed 's/^ *//; s/ *$//' "$T/dr.e" | grep "^DR-$1 " | sed "s/^DR-$1 //; s/^FIELD //" | tr '\n' '|'; }
_drB () { sed 's/^ *//; s/ *$//' "$T/dr.e" | awk -v a="DR BLOCK $1" -v b="DR BLOCK $(($1 + 1))" '$0==a {p=1; next} $0==b {p=0} p' | grep -c "$2" | tr -d ' '; }
_drE='REFUSED greeting -- its text is empty: the two quotes hold nothing, and kant has no empty text -- put the text between the quotes; it was not defined'
_drO='REFUSED greeting -- its text opens with a quote that is never closed -- add the closing quote; it was not defined'
_drG="holds 1|greeting [ Hello, Paige ]|"
kindRow "defineRefuseT DR-1 the emptied text, pushed, into an empty registry: refused by name once / nothing defined" "$(_drB 1 "^$_drE") $(_dr 1)" "1 holds 0|"
kindRow "defineRefuseT DR-2 a good define right after works" "$(_dr 2)" "$_drG"
kindRow "defineRefuseT DR-3 the emptied text over an entry already defined: refused once / greeting keeps its old value" "$(_drB 3 "^$_drE") $(_dr 3)" "1 $_drG"
kindRow "defineRefuseT DR-4 the unclosed quote, pushed: refused by name once / greeting keeps its old value, no stray part" "$(_drB 4 "^$_drO") $(_dr 4)" "1 $_drG"
kindRow "defineRefuseT DR-5 driven: the emptied text, the unclosed quote, the emptied text in single quotes: 2 and 1 refusals / nothing moves" "$(_drB 5 "^$_drE") $(_drB 5 "^$_drO") $(_dr 5)" "2 1 $_drG"
kindRow "defineRefuseT DR-6 three entries, the middle one emptied: one refusal, nothing REMOVED / before and after defined, greeting kept" "$(_drB 6 "^$_drE") $(_drB 6 '^REMOVED') $(_dr 6)" "1 0 holds 3|after [ two ]|before [ one ]|greeting [ Hello, Paige ]|"
kindRow "defineRefuseT DR-7 in a file: inFile refused by name and not defined, inFileAfter defined, the file goes on" "$(_drB 7 '^REFUSED inFile -- its text is empty') $(_drB 7 '^REMOVED') $(_dr 7)" "1 0 holds 4|after [ two ]|before [ one ]|greeting [ Hello, Paige ]|inFileAfter [ ok ]|"
kindRow "defineRefuseT DR-8 NOT refused: a text that is the word quoteBody / PINNED AS READ, NOT COVERED: an attribute's emptied text reads quoteBody" "$(_drB 8 '^REFUSED') $(_dr 8)" "0 holds 6|after [ two ]|before [ one ]|box [ box ]|greeting [ Hello, Paige ]|inFileAfter [ ok ]|named [ quoteBody ]|box.label reads quoteBody|"
kindRow "defineRefuseT DR-9 a good define at the foot still works" "$(_dr 9)" "holds 6|after [ two ]|before [ one ]|box [ box ]|greeting [ Hello, Paige ]|inFileAfter [ ok ]|named [ quoteBody ]|"
kindRow "defineRefuseT the run says REFUSED eight times (blocks 1, 3, 4, 6 and 7 one each, block 5 three), no more, and never ABANDONED" "$(grep -c '^ *REFUSED' "$T/dr.e" | tr -d ' ') $(grep -c 'ABANDONED' "$T/dr.e" | tr -d ' ')" "8 0"
#  ---- compoundT: += -= *= /= IN A NEW-ROAD BODY DO WHAT THE OLD ROAD DOES (GO 4, SEQ 805, 2026-11-28; Tony's ruling on SEQ 804).
#  The cause: testOP, the new road's runner, never picked the per-kind member of an operator that has members ('+=isCOUNT' and its kin),
#  so += reached opPlusEQ, which is only the named refusal ("ERROR Operator += failed on x and TOKEn") and left the target as it was; a
#  while closed by += never ended (drawText's dtHops). The cure is one line in testOP: pickKindOP, as runOPdirect picks. -= *= /= have
#  no members and already agreed; they are pinned here beside +=. Fixit newRoadPlusEqFails retired into these rows (its a += 1.5 is
#  'plus count by number'). Each case is one action written twice, old road and newRoad; docs/compoundAssignTable.md reads this output.
#  H7 (the pick taken out of testOP, committed file first, rebuilt, measured): the blocks differ, the ERROR count is not 0, the while row fails.
perl -e 'alarm 30; exec @ARGV' "$B" "$(ip compoundT)" > "$T/ca" 2> "$T/ca.e"; _cax=$?
kindRow "compoundT runs" "$_cax" "0"
sentinel "compoundT sentinel" "$T/ca" "COMPOUNDT SENTINEL"
_caOld=$(awk '/^CAROAD old/{b=1;next} /^CAROAD /{b=0} b' "$T/ca.e" | sed 's/ *$//' | tr '\n' '|')
_caNew=$(awk '/^CAROAD new/{b=1;next} /^CAROAD /{b=0} b' "$T/ca.e" | sed 's/ *$//' | tr '\n' '|')
kindRow "compoundT old road: 56 lines, one a case (anti-vacuity for the compare below; 44 of SEQ 805 and the twelve list cases of SEQ 806)" "$(echo "$_caOld" | tr '|' '\n' | grep -c '^CA ' | tr -d ' ')" "56"
kindRow "compoundT THE NEW ROAD READS WHAT THE OLD ROAD READS, all 56 cases, the engine's own ERROR lines included" "$_caNew" "$_caOld"
kindRow "compoundT no ERROR line on either road / none REFUSED" "$(grep -c '^ERROR' "$T/ca.e" | tr -d ' ') $(grep -c '^REFUSED' "$T/ca.e" | tr -d ' ')" "0 0"
_caN () { echo "$_caNew" | tr '|' '\n' | grep "^CA $1" | sed "s/^CA $1 *//" | tr '\n' ';'; }
kindRow "compoundT new road by value, +=: count by count, count by number (the fixit's case), number by count, string by string, string by count" "$(_caN 'plus count by count')$(_caN 'plus count by number')$(_caN 'plus number by count')$(_caN 'plus string by string')$(_caN 'plus string by count')" "9;9;9.5;abcd;ab2;"
kindRow "compoundT new road by value, -= *= /= on a count by a count" "$(_caN 'minus count by count')$(_caN 'times count by count')$(_caN 'over count by count')" "5;14;4;"
kindRow "compoundT new road, the operand a name, a call, an expression (12 and 3): += -= *= /=" "$(_caN 'plus operand')|$(_caN 'minus operand')|$(_caN 'times operand')|$(_caN 'over operand')" "a name 15;a call 15;an expression 15;|a name 9;a call 9;an expression 9;|a name 36;a call 36;an expression 36;|a name 4;a call 4;an expression 4;"
kindRow "compoundT new road, THE WHILE ENDS BY ITSELF (drawText's dtHops shape; a loop its turn counter had to stop reads 1000 or more than 20 turns)" "$(_caN 'plus in a while')$(_caN 'minus in a while')$(_caN 'times in a while')$(_caN 'over in a while')" ": ends at 5 after turns 5;: ends at 0 after turns 5;: ends at 64 after turns 6;: ends at 1 after turns 6;"
kindRow "compoundT pinned as read, both roads, NOT RULED RIGHT: an attribute-only list keeps its two attributes under all four (length 2, first 1; what += does to its VALUE is the next row); -= *= /= leave a string as it was" "$(_caN 'plus list')$(_caN 'minus list')$(_caN 'times list')$(_caN 'over list')/$(_caN 'minus string by string')$(_caN 'times string by string')$(_caN 'over string by string')" "by count: length 2 first 1;by count: length 2 first 1;by count: length 2 first 1;by count: length 2 first 1;/ab;ab;ab;"
#  SEQ 806 (GO 3's added line; Clay, Tony's yes): WHICH LIST. += on a field with attributes only and no value gives the field the operand as
#  its OWN value (the per-kind arm's "an empty target takes the argument's data") and adds no entry; += on a field WITH MEMBERS appends the
#  operand as one more entry (the struct arm; SEQ 797's reading). -= *= /= change neither. Pinned as read on both roads, not ruled right.
kindRow "compoundT += by list kind, new road: attribute-only (length / has a value: 0 before) | with members by a count | with members by a field" "$(_caN 'plus attribute list')|$(_caN 'plus member list by count')|$(_caN 'plus member list by a field')" "by count, seen whole: length 2 has a value of its own 5;|: length 4 has a value of its own 0;|: length 4 has a value of its own 0;"
kindRow "compoundT -= *= /= by list kind, new road: neither list changes (attribute-only length 2, no value; with members length 3)" "$(for _o in minus times over; do _caN "$_o attribute list"; _caN "$_o member list by count"; _caN "$_o member list by a field"; done)" "$(for _o in 1 2 3; do printf 'by count, seen whole: length 2 has a value of its own 0;: length 3 has a value of its own 0;: length 3 has a value of its own 0;'; done)"
#  ---- kgOnceT: kantGrammar LOADS ONCE (full monty step 3, GO 4 item 2; 2026-11-27). utilities includes kantGrammar (it carries newRoad-marked
#  bodies), and kantGrammar's own first line leaves the file when loadedFiles holds its mark. Before: a second load gave each rule its terms
#  twice and the next new-road body ended at exit 139. H7 (the first line taken out): exit 139, no sentinel.
perl -e 'alarm 30; exec @ARGV' "$B" "$(ip kgOnceT)" > "$T/ko" 2> "$T/ko.e"; _kox=$?
kindRow "kgOnceT runs" "$_kox" "0"
sentinel "kgOnceT sentinel" "$T/ko.e" "KGONCE SENTINEL"
kindRow "kgOnceT one KantGrammar registry after utilities, after a second include, after a third" "$(grep '^KO registries' "$T/ko.e" | awk '{print $NF}' | tr '\n' ' ')" "1 1 1 "
kindRow "kgOnceT its rules keep their length across the includes (FOr 7, STARt 3: a second load would grow them)" "$(grep '^KO terms' "$T/ko.e" | sed 's/ *$//' | sort -u | tr '\n' '|') $(grep -c '^KO terms' "$T/ko.e" | tr -d ' ')" "KO terms FOr 7 STARt 3| 3"
kindRow "kgOnceT one kantGrammar mark in loadedFiles each time" "$(grep '^KO loadedFiles' "$T/ko.e" | awk '{print $NF}' | tr '\n' ' ')" "1 1 1 "
kindRow "kgOnceT a newRoad body runs after the third include, twice, on kantGrammar (road proof [ 7 ]) and reads 7" "$(grep -c '^KO-BODY \[ 7 \] *7 *$' "$T/ko.e" | tr -d ' ')" "2"

#  ---- compareMixT: A NUMBER AGAINST A STRING (Tony, 2026-11-06). A string that is a number in full compares by value, any
#  other has no order; both warn. The number-only and string-only pairs are the controls and must not warn.
#  H7 (fix committed first, single fixture): compareValues' mixed block out, no warnings; 1 vs * reads 010000 -> 011100 and '12' vs 2 reads 010011 -> 011100, both red.
perl -e 'alarm 20; exec @ARGV' "$B" "$(ip compareMixT)" > "$T/cm" 2> "$T/cm.e"; _cmx=$?
kindRow "compareMixT runs" "$_cmx" "0"
sentinel "compareMixT sentinel" "$T/cm" "COMPAREMIX SENTINEL"
_cm () { grep -F "CM $1 " "$T/cm" | sed -e 's/ *$//' -e 's/^.* //' | tr -d '\n'; }
#  each row is its six truths in the order == != < <= > >=
kindRow "compareMixT 1 vs * has no order" "$(_cm '1 vs *')" "010000"
kindRow "compareMixT * vs 1 has no order" "$(_cm '* vs 1')" "010000"
kindRow "compareMixT 3 vs '3' by value" "$(_cm "3 vs '3'")" "100101"
kindRow "compareMixT '3' vs 3 by value" "$(_cm "'3' vs 3")" "100101"
kindRow "compareMixT 1 vs '3' by value, not length" "$(_cm "1 vs '3'")" "011100"
kindRow "compareMixT '12' vs 2 by value, not length" "$(_cm "'12' vs 2")" "010011"
kindRow "compareMixT 1.5 vs '1.5' by value" "$(_cm "1.5 vs '1.5'")" "100101"
kindRow "compareMixT 3 vs 3, the number control" "$(_cm '3 vs 3 (no string, no warning)')" "100101"
kindRow "compareMixT * vs *, the string control" "$(_cm '* vs * (no number, no warning)')" "100101"
kindRow "compareMixT the seven mixed pairs warn on all six operators" "$(grep -c '^WARNING compare' "$T/cm.e")" "42"
kindRow "compareMixT the two control pairs do not warn" "$(grep '^WARNING compare' "$T/cm.e" | grep -c 'three2\|star2')" "0"
perl -e 'alarm 20; exec @ARGV' "$B" "$(ip compareMixCompT)" > "$T/cmc" 2>&1; _cmcx=$?
kindRow "compareMixCompT under jitter;: exit, built, warned, answer" "$_cmcx $(grep -c 'cmcAct built 1 called 1' "$T/cmc") $(grep -c '^WARNING compare' "$T/cmc") $(sed -n 's/^CMC \([0-9]*\) *$/\1/p' "$T/cmc")" "0 1 1 0"
sentinel "compareMixCompT sentinel" "$T/cmc" "CMC SENTINEL"
sed '/^jitter;$/d' "$(ip jitHoistT)" > "$T/jhzI.src"; "$CB" "$T/jhzI.src" > "$T/jhzI" 2>&1; check "jitHoistT interpreted twin runs" 0 $?
sentinel "jitHoistT interpreted twin sentinel" "$T/jhzI" "JITHOIST SENTINEL"
kindRow "jitHoistT the interpreted twin: HZ-1 printed (the intended value)" "$(grep -c '^HZ-1 ' "$T/jhzI")" "1"
kindRow "jitHoistT jitted output = the twin's, the jitter's own lines aside" "$(grep -v '^=== jitter' "$T/jhz" | grep -c '^HZ-1 \|^JITHOIST SENTINEL')" "$(grep -c '^HZ-1 \|^JITHOIST SENTINEL' "$T/jhzI")"
kindRow "jitHoistT witness: hzAct refused by the net (the hoist is an unknown writer, SEQ 389 R2)" "$(grep -c '^=== jitter: hzAct NOT JITTABLE (compile returned -8)' "$T/jhz")" "1"

#  ⚑ jitForCursorT / jitForBodyT -- SEQ 390 R2 (Tony, 2026-10-21): A FOR STATEMENT'S CURSOR AND ITS BODY'S WRITES ARE
#  WRITERS. Each road gives a frame local a scalar writer (= 7) and makes it a group at run time inside a for -- the cursor,
#  or a := in the body. Before the cure the local keeps its i32 slot and the raw epilogue writes 7 over the pointer (exit
#  139). Intended = the interpreted twin's exit 0. jitForCursorT carries incant/fixits/epilogueWriteBack (retired by
#  mapping: its control -> FC-0, its defect -> the exit and sentinel rows). BORN RED 2026-10-21 on the branch point.
for _fc in jitForCursorT:JITFORCURSOR jitForBodyT:JITFORBODY; do
    _fn=${_fc%%:*}; _fs=${_fc##*:}
    perl -e 'alarm 10; exec @ARGV' "$B" "$(ip $_fn)" > "$T/$_fn" 2>&1; _fx=$?
    kindRow "$_fn jitted run's exit (born red 2026-10-21; intended 0 = the twin)" "$_fx" "0"
    kindRow "$_fn jitted run reached its SENTINEL (born red 2026-10-21)" "$(grep -c "^$_fs SENTINEL" "$T/$_fn")" "1"
    sed 's/^testing(fcAct);/fcAct();/' "$(ip $_fn)" > "$T/$_fn.I.src"; "$CB" "$T/$_fn.I.src" > "$T/$_fn.I" 2>&1; check "$_fn interpreted twin runs" 0 $?
    sentinel "$_fn interpreted twin sentinel" "$T/$_fn.I" "$_fs SENTINEL"
done
kindRow "jitForCursorT FC-0 control: a frame local that stays a count dumps clean (epilogueWriteBack's control)" "$(grep -c '^FC-0 control dumped' "$T/jitForCursorT")" "1"

#  ⚑ plusUnwrapT -- SEQ 399 (Tony, 2026-10-22): A DATED EXCEPTION TO THE STAR LAW. opAddAttribute's list arm unwraps each
#  holder entry one level before attaching it; a non-holder attaches as before. Read back by value (dumpField's entries).
#  BORN RED at SEQ 399's pre-registration on the holder rows (pb, pm, pe); pn (a field `:=` to nothing is NOT a holder)
#  and PU-0 are today's values on both sides. The jitted rows run the same file with `jitter;` and must read the same.
_pu () { sed -n "/^== $2 /,/^== /p" "$1" | grep "^	" | tr -d '\t' | tr '\n' ' ' | sed 's/ $//'; }
run1 plusUnwrapT "$T/pu";   check "plusUnwrapT runs" 0 $?
sentinel "plusUnwrapT sentinel" "$T/pu" "PLUSUNWRAP SENTINEL"
kindRow "plusUnwrapT PU-0 the statement after the four +% ran" "$(grep -c '^PU-0 ' "$T/pu")" "1"
kindRow "plusUnwrapT pb +% hOp hTgt hArg: the holders' contents (born red SEQ 399: hOp=nOp hTgt=nTgt hArg=nArg)" "$(_pu "$T/pu" pb)" "nOp=1 nTgt=2 nArg=3"
kindRow "plusUnwrapT pm +% hOp nTgt nArg: the holder unwrapped, the plain fields as before (born red SEQ 399: hOp=nOp ...)" "$(_pu "$T/pu" pm)" "nOp=1 nTgt=2 nArg=3"
kindRow "plusUnwrapT pe +% hDataless nArg: a holder of a data-less field unwraps to it (born red SEQ 399: hDataless=nEmpty ...)" "$(_pu "$T/pu" pe)" "nEmpty nArg=3"
kindRow "plusUnwrapT pn +% hNull nArg: hNull is := nothing, NOT a holder -- attaches as itself, both sides of the exception" "$(_pu "$T/pu" pn)" "hNull nArg=3"
awk '/^puSetUp\(\);/ && !d {print "jitter;"; d=1} {print}' "$(ip plusUnwrapT)" > "$T/puJ.src"; "$CB" "$T/puJ.src" > "$T/puJ" 2>&1; check "plusUnwrapT jitted runs" 0 $?
sentinel "plusUnwrapT jitted sentinel" "$T/puJ" "PLUSUNWRAP SENTINEL"
kindRow "plusUnwrapT jitted: pb pm pe pn read as the interpreted run's" "$(_pu "$T/puJ" pb) / $(_pu "$T/puJ" pm) / $(_pu "$T/puJ" pe) / $(_pu "$T/puJ" pn)" "$(_pu "$T/pu" pb) / $(_pu "$T/pu" pm) / $(_pu "$T/pu" pe) / $(_pu "$T/pu" pn)"
kindRow "plusUnwrapT jitted witness: puRun built 1 called 1 (the +% lines are compiled)" "$(grep -c '^=== jitter: puRun built 1 called 1 ===' "$T/puJ")" "1"

#  ⚑ ruleThisT / ruleThisTopT -- SEQ 401 (Tony, 2026-10-22): `$$this;` in a RULE's code. A rule's code locals are minted
#  into its CodE, so that CodE gets `this` (holding the CodE) and `tempField`; `dumpField(this)` then lists the locals by
#  name, as an action's `this` lists the action's. BORN RED at SEQ 401's pre-registration on the rule rows (both bodies
#  refused `$$` and failed to parse). The action rows and the top-level rows are today's values and must not move.
_rtd () { sed -n "/^RT-DUMP $2/,/^RT-END $2/p" "$1" | grep -c "^	$3="; }
run1 ruleThisT "$T/rt";   check "ruleThisT runs" 0 $?
sentinel "ruleThisT sentinel" "$T/rt" "RULETHIS SENTINEL"
kindRow "ruleThisT RT-1 the rule's code ran past \$\$this (born red SEQ 401: 0)" "$(grep -c '^RT-1 ' "$T/rt")" "1"
kindRow "ruleThisT RT-2 tester's InvokeR shape ran past \$\$this (born red SEQ 401: 0)" "$(grep -c '^RT-2 ' "$T/rt")" "1"
kindRow "ruleThisT no rule body refuses \$\$ or fails to parse (born red SEQ 401: 2 2)" "$(grep -c '^REFUSED \$\$ ' "$T/rt") $(grep -c 'parse failed' "$T/rt")" "0 0"
kindRow "ruleThisT dumpField(this) in the rule lists rtFirst, rtSecond by name (born red SEQ 401: 0 0)" "$(_rtd "$T/rt" rule rtFirst) $(_rtd "$T/rt" rule rtSecond)" "1 1"
kindRow "ruleThisT control: RT-3 the action ran past \$\$this" "$(grep -c '^RT-3 ' "$T/rt")" "1"
kindRow "ruleThisT control: dumpField(this) in the action lists atFirst, atSecond" "$(_rtd "$T/rt" action atFirst) $(_rtd "$T/rt" action atSecond)" "1 1"
"$CB" "$(ip ruleThisTopT)" > "$T/rtt" 2>&1; check "ruleThisTopT runs (a top-level refusal abandons the file, still exit 0)" 0 $?
kindRow "ruleThisTopT a top-level \$\$this stays refused, and what follows it is abandoned: REFUSED \$\$, RTT-0, RTT-1" "$(grep -c '^REFUSED \$\$ ' "$T/rtt") $(grep -c '^RTT-0 ' "$T/rtt") $(grep -c '^RTT-1 ' "$T/rtt")" "1 1 0"

#  ⚑ irWhole / irParts / irDoor -- SEQ 664 (Tony, 2026-11-16): THE KANT JITTER'S ONE DOOR. kant writes LLVM IR as text
#  into a buffer (irWhole whole, irParts from a counter, a name and two numbers); compileIR(field) compiles the field's
#  text under the field's tag and callIR(field) calls it. The text rows compare bytes with the target; ID-1 wants 42 (a
#  value no default yields); ID-2 is compile-once (REUSED, count still 1); ID-3 to ID-6 are the refusals, each printing
#  its line with the run going on; ID-7 calls an engine extern declared by name in the text, with no registration.
printf 'define i32 @kantProbe(ptr %%a) {\nentry:\n  %%t1 = add i32 40, 2\n  ret i32 %%t1\n}\n' > "$T/ir.want"
"$CB" "$(ip irWhole)" > "$T/irw.o" 2> "$T/irw.e"; check "irWhole runs" 0 $?
kindRow "irWhole the buffer holds the IR text byte for byte" "$(cmp -s "$T/irw.e" "$T/ir.want" && echo same)" "same"
"$CB" "$(ip irParts)" > "$T/irp.o" 2> "$T/irp.e"; check "irParts runs" 0 $?
kindRow "irParts the text built from parts is the same bytes, and the counter's next temp is %t2" "$(cmp -s "$T/irp.e" "$T/ir.want" && echo same) $(grep -c '^next temp would be %t2' "$T/irp.o")" "same 1"
"$CB" "$(ip irDoor)" > "$T/ird" 2>&1; check "irDoor runs" 0 $?
sentinel "irDoor sentinel" "$T/ird" "ID SENTINEL"
kindRow "irDoor ID-1 kant text compiled through the door returns 42" "$(grep -c '^ID-1 first call returns 42 ' "$T/ird")" "1"
kindRow "irDoor ID-2 compile once: COMPILED 1, REUSED 1 at count 1, second call 42" "$(grep -c '^=== compileIR: kantProbe COMPILED, compile count = 1 ===' "$T/ird") $(grep -c '^=== compileIR: kantProbe REUSED, compile count = 1 ===' "$T/ird") $(grep -c '^ID-2 second call returns 42 ' "$T/ird")" "1 1 1"
kindRow "irDoor ID-3 a text that does not parse refuses with LLVM's text, and the run goes on" "$(grep -c '^REFUSED irBad -- compileIR: the text does not parse -- .*error: expected instruction opcode' "$T/ird") $(grep -c '^ID-3 ' "$T/ird") $(grep -c '^ID-3x' "$T/ird")" "1 1 0"
kindRow "irDoor ID-4 a text that fails the verifier refuses with LLVM's text, and the run goes on" "$(grep -c '^REFUSED irUnverified -- compileIR: the text fails the verifier -- Instruction does not dominate all uses' "$T/ird") $(grep -c '^ID-4 ' "$T/ird")" "1 1"
kindRow "irDoor ID-5 a name the text does not define refuses by name, and the run goes on" "$(grep -c '^REFUSED irNoName -- compileIR: the text defines no function @irNoName' "$T/ird") $(grep -c '^ID-5 ' "$T/ird")" "1 1"
kindRow "irDoor ID-6 a call of a name never compiled refuses by name, and the run goes on" "$(grep -c '^REFUSED irNoName -- callIR: nothing is compiled under the name irNoName' "$T/ird") $(grep -c '^ID-6 ' "$T/ird")" "1 1"
kindRow "irDoor ID-7 an engine extern declared by name resolves with no registration: compile 2, returns 1" "$(grep -c '^=== compileIR: irHelper COMPILED, compile count = 2 ===' "$T/ird") $(grep -c '^ID-7 a helper declared by name and called returns 1 ' "$T/ird")" "1 1"

#  ⚑ kantJitT / kantJitArgT -- SEQ 666 (Tony, 2026-11-16): THE KANT JITTER, STEP 2 -- an action's body runs through the door.
#  kjWrite (kant) writes the action's function as IR text, one call to testOP by name; compileIR compiles it, callIR runs
#  it on the action's finished chain. The rows are the C++ walk's S1 rows (newJitT's actions; want = newJitT's twin string)
#  and S1b's (newLocalArgT's nl3an), plus a refusal inside a body. NJ-5 reads 4.5 here: testOP runs the whole chain.
_kjF=$(ip kantJitT)
perl -e 'alarm 30; exec @ARGV' "$B" "$_kjF" > "$T/kj.o" 2> "$T/kj.e"; _kjx=$?
perl -e 'alarm 30; exec @ARGV' "$B" "$_kjF" > "$T/kj2.o" 2> "$T/kj2.e"
_kjv () { sed -n "/^$2/,/^$3/p" "$1" | grep -v '^stop: \|^Search list: \|^Assign at end\|^ *$' | tr '\n' '|'; }
_ofeq "kantJitT every action through the door = newJitT's twin, row for row (stdout / exit / sentinel)" "$(_kjv "$T/kj.o" 'NJ NJ-1' 'NJ END') x$_kjx s$(grep -c '^KANTJITT SENTINEL' "$T/kj.e")" "NJ NJ-1 |7 |NJ NJ-2 |1 |NJ NJ-3 |3 |NJ NJ-4 |14 |NJ NJ-5 |4.5 |NJ NJ-6 |7 |21 |NJ NJ-7 |7 |21 |NJ END | x0 s1"
_ofeq "kantJitT seven compiles, one per action, and the second run of nj1 is REUSED and reads 7 again" "$(grep -c '^=== compileIR: kj_nj[1-7] COMPILED' "$T/kj.e") $(grep -c '^=== compileIR: kj_nj1 REUSED' "$T/kj.e") $(_kjv "$T/kj.o" 'KJ AGAIN' 'KJ CONTROL')" "7 1 KJ AGAIN |7 |KJ CONTROL |"
_ofeq "kantJitT control: a function that never calls testOP compiles and prints nothing" "$(grep -c '^=== compileIR: kjctl_nj1 COMPILED' "$T/kj.e") $(_kjv "$T/kj.o" 'KJ CONTROL' 'KJ END')" "1 KJ CONTROL |KJ END |"
printf 'declare ptr @testOP(ptr)\ndefine ptr @kj_nj1(ptr %%a) {\nentry:\n  %%t1 = call ptr @testOP(ptr %%a)\n  ret ptr %%t1\n}\n' > "$T/kj.want"
sed -n '/^KJ TEXT BEGIN/,/^KJ TEXT END/p' "$T/kj.e"  | sed -e '1d' -e '$d' > "$T/kj.t1"
sed -n '/^KJ TEXT BEGIN/,/^KJ TEXT END/p' "$T/kj2.e" | sed -e '1d' -e '$d' > "$T/kj.t2"
_ofeq "kantJitT nj1's text is the pinned text, and two runs write the same bytes" "$(cmp -s "$T/kj.t1" "$T/kj.want" && echo pinned) $([ -s "$T/kj.t1" ] && cmp -s "$T/kj.t1" "$T/kj.t2" && echo same)" "pinned same"
_kaF=$(ip kantJitArgT)
perl -e 'alarm 30; exec @ARGV' "$B" "$_kaF" > "$T/ka.o" 2> "$T/ka.e"; _kax=$?
_ofeq "kantJitArgT S1b: nl3an(2) through the door = its plain run (value / refusals of lv3a / exit / sentinel)" "$(_kjv "$T/ka.o" 'NL AL-3a n' 'NL KR plain') R$(grep -c '^REFUSED lv3a ' "$T/ka.e") x$_kax s$(grep -c '^KANTJITARGT SENTINEL' "$T/ka.e")" "NL AL-3a n |0 |1 |2 |NL KR plain | R0 x0 s1"
_ofeq "kantJitArgT a refusal inside the body crosses the door as it does plainly: 1, one refusal each, no 2, the driver goes on" "$(_kjv "$T/ka.o" 'NL KR plain' 'NL END') R$(grep -c '^REFUSED hz -- Operator - ' "$T/ka.e")" "NL KR plain |1 |NL KR after plain |NL KR door |1 |NL KR after door |NL END | R2"

#  ⚑ kantJitCallT -- SEQ 667 (Tony, 2026-11-16): THE KANT JITTER, STEP 2b -- the engine calls the compiled function. An action
#  marked KanT (an attribute whose text names a door-compiled function) runs that function in place of the chain walk, from
#  processAction's doorBody seat: the bind, the save, the clear and the restore are the call's own. Run twice: as written and
#  with the top-level kjCompile( / kjFired( lines deleted (the twin, all interpreted). KJ FIRED is the text's own counter.
_kcF=$(ip kantJitCallT)
perl -e 'alarm 30; exec @ARGV' "$B" "$_kcF" > "$T/kc.o" 2> "$T/kc.e"; _kcx=$?
sed '/^kjCompile(/d;/^kjFired(/d' "$_kcF" > "$T/kc.twin"
perl -e 'alarm 30; exec @ARGV' "$B" "$T/kc.twin" > "$T/kct.o" 2> "$T/kct.e"; _kctx=$?
_kcWant="KC ROW1 nl3an(2), no plain call first |0 |1 |2 |KC ROW2 locals, called twice |seen |5 |seen |5 |KC ROW3 a self-call with two locals |0 0 |1 2 |2 4 |KC ROW4a compiled called from interpreted |ki in |kc 4 |ki out |KC ROW4b interpreted called from compiled |kr in |kp 8 |kr out |KC END |"
_ofeq "kantJitCallT twin (nothing compiled): rows 1-4, exit, sentinel, compiles of kj_" "$(_kjv "$T/kct.o" 'KC ROW1' 'KC END') x$_kctx s$(grep -c '^KANTJITCALLT SENTINEL' "$T/kct.e") c$(grep -c '^=== compileIR: kj_' "$T/kct.e")" "$_kcWant x0 s1 c0"
_ofeq "kantJitCallT compiled, ordinary calls = the twin: rows 1-4, exit, sentinel" "$(_kjv "$T/kc.o" 'KC ROW1' 'KC END') x$_kcx s$(grep -c '^KANTJITCALLT SENTINEL' "$T/kc.e")" "$_kcWant x0 s1"
_ofeq "kantJitCallT the compiled functions ran, one fire per call, self-calls included (nl3an kl kd kc kr)" "$(grep '^KJ FIRED ' "$T/kc.e" | awk '{printf "%s %s;", $3, $4}')" "nl3an 3;kl 2;kd 3;kc 1;kr 1;"
_ofeq "kantJitCallT nothing refused in rows 1-4 (REFUSED lines other than ky's)" "$(grep '^REFUSED ' "$T/kc.e" | grep -vc '^REFUSED ky ')" "0"
_ofeq "kantJitCallT control: unmarked kx prints its chain; marked with a function that never calls testOP it prints nothing" "$(_kjv "$T/kc.o" 'KC CONTROL' 'KC BAD MARK')" "KC CONTROL |kx ran its chain |KC BAD MARK |"
_ofeq "kantJitCallT a mark naming nothing compiled refuses by name and does not fall back to the chain" "$(grep -c '^REFUSED ky -- is marked KanT, and no ptr (ptr) function is compiled under the name the mark carries' "$T/kc.e") $(grep -c 'ky ran its chain' "$T/kc.o") $(_kjv "$T/kc.o" 'KC BAD MARK' 'KC FOOT')" "1 0 KC BAD MARK |KC FOOT |"

#  ⚑ kantJitWalkT -- SEQ 668 (Tony, 2026-11-16): THE KANT JITTER, STEP 2c -- the walk. kwCompile (kant) walks an action's chain
#  and writes one testOP call per top-level statement, each followed by the go-on check (irGoOn), statement k reached by
#  position (irAt), the ending opSeq's (irSeqEnd). Run twice: as written and with the top-level kwCompile( / kwRan( lines
#  deleted (the twin). KW RAN is the text's own count of statements run; KW LEN is the chain's length, read in kant.
_kwF=$(ip kantJitWalkT)
perl -e 'alarm 30; exec @ARGV' "$B" "$_kwF" > "$T/kw.o" 2> "$T/kw.e"; _kwx=$?
perl -e 'alarm 30; exec @ARGV' "$B" "$_kwF" > "$T/kw2.o" 2> "$T/kw2.e"
sed '/^kwCompile(/d;/^kwRan(/d' "$_kwF" > "$T/kw.twin"
perl -e 'alarm 30; exec @ARGV' "$B" "$T/kw.twin" > "$T/kwt.o" 2> "$T/kwt.e"; _kwtx=$?
_kwWant="KW S1 |7 |1 |3 |14 |4.5 |7 |21 |7 |21 |KW ROW2 a return in the middle |r1 |got 42 |KW ROW3 a break that reaches the top |b1 |loop 1 |b1 |loop 2 |after loop |KW ROW4 a refusal in the middle |1 |caller went on |KW ROW5 a member that is no instruct |n1 |n2 |KW END |"
_ofeq "kantJitWalkT twin (nothing compiled): the seven, a return, a break, a refusal (stdout / exit / sentinel / compiles / refusals of hz)" "$(_kjv "$T/kwt.o" 'KW S1' 'KW END') x$_kwtx s$(grep -c '^KANTJITWALKT SENTINEL' "$T/kwt.e") c$(grep -c '^=== compileIR: kw_.* COMPILED' "$T/kwt.e") R$(grep -c '^REFUSED hz -- Operator - ' "$T/kwt.e")" "$_kwWant x0 s1 c0 R1"
_ofeq "kantJitWalkT walked, ordinary calls = the twin (stdout / exit / sentinel / compiles / refusals of hz)" "$(_kjv "$T/kw.o" 'KW S1' 'KW END') x$_kwx s$(grep -c '^KANTJITWALKT SENTINEL' "$T/kw.e") c$(grep -c '^=== compileIR: kw_.* COMPILED' "$T/kw.e") R$(grep -c '^REFUSED hz -- Operator - ' "$T/kw.e")" "$_kwWant x0 s1 c11 R1"
_ofeq "kantJitWalkT the seven ran every statement: the text's count = the chain's length, per action" "$(grep '^KW RAN nj' "$T/kw.e" | awk '{printf "%s %s;", $3, $4}')" "$(grep '^KW LEN nj' "$T/kw.e" | awk '{printf "%s %s;", $3, $4}')"
_ofeq "kantJitWalkT the seven's lengths are real numbers (anti-vacuity for the row above)" "$(grep '^KW LEN nj' "$T/kw.e" | awk '{printf "%s %s;", $3, $4}')" "nj1 2;nj2 2;nj3 3;nj4 4;nj5 3;nj6 5;nj7 5;"
_ofeq "kantJitWalkT early endings, statements run of length: return 2 of 3, break 4 of 3 over two calls, refusal 3 of 4" "$(grep '^KW RAN kw[rbf]' "$T/kw.e" | awk '{printf "%s %s;", $3, $4}') $(grep '^KW LEN kw[rbf]' "$T/kw.e" | awk '{printf "%s %s;", $3, $4}')" "kwr 2;kwb 4;kwf 3; kwr 3;kwb 3;kwf 4;"
#  R4 (SEQ 670): a statement-list member that is not an instruct (kwn's bare 7) gets no testOP call, as the interpreter's walk skips it. H7: without the gate in kwCompile the text runs 3 of 3.
_ofeq "kantJitWalkT ROW5 a member that is no instruct is skipped by the text: statements run of length" "$(grep '^KW RAN kwn' "$T/kw.e" | awk '{printf "%s %s;", $3, $4}') $(grep '^KW LEN kwn' "$T/kw.e" | awk '{printf "%s %s;", $3, $4}')" "kwn 2; kwn 3;"
sed -n '/^KW TEXT BEGIN/,/^KW TEXT END/p' "$T/kw.e"  | sed -e '1d' -e '$d' > "$T/kw.t1"
sed -n '/^KW TEXT BEGIN/,/^KW TEXT END/p' "$T/kw2.e" | sed -e '1d' -e '$d' > "$T/kw.t2"
_ofeq "kantJitWalkT kwr's walked text is the pinned text (genLadder/kantJitWalkT.kwr.ll), and two runs write the same bytes" "$(cmp -s "$T/kw.t1" genLadder/kantJitWalkT.kwr.ll && echo pinned) $([ -s "$T/kw.t1" ] && cmp -s "$T/kw.t1" "$T/kw.t2" && echo same)" "pinned same"

#  ⚑ kindTableT / kindResolveT -- SEQ 670 (Tony's ruling of 2026-11-16): THE KANT JITTER, STEP 3a -- the kind-resolve pass, alone.
#  The jitter has its own incantation, incant/kantJitter (R0), which the fixtures include: the walk from 2c and krResolve, a
#  kant pass that marks each two-operand instruct with its operator's per-kind IR attribute (KinD = irCOUNT / irNUMBER) when it
#  is sure of the kind. No IR is written. kindTableT is R1's measured table (what kind + - * / and the compares give on the new
#  road); kindResolveT prints the marked chains (KR) and the operators' data (KD, R2). Then every 2b and 2c row is run again on
#  actions the pass has marked, twin and compiled: unchanged.
_ktF=$(ip kindTableT)
perl -e 'alarm 30; exec @ARGV' "$B" "$_ktF" > "$T/kt.o" 2> "$T/kt.e"; _ktx=$?
grep -v '^stop: \|^Search list: \|^ *$' "$T/kt.o" | awk '/^R1 /{if(l!="")print l; l=$2; next} {l=l" "$1} END{if(l!="")print l}' > "$T/kt.txt"
_ofeq "kindTableT R1: the measured kind table = the pinned table (genLadder/kindTableT.txt), 40 rows (pinned / rows / exit / sentinel / stderr lines)" "$(cmp -s "$T/kt.txt" genLadder/kindTableT.txt && echo pinned) $(wc -l < "$T/kt.txt" | tr -d ' ') x$_ktx s$(grep -c '^KINDTABLET SENTINEL' "$T/kt.e") e$(grep -vc '^stop: \|^KINDTABLET SENTINEL\|^ *$' "$T/kt.e")" "pinned 40 x0 s1 e0"
_ofeq "kindTableT + - * give a count from two counts and a number otherwise; / gives a number even from two counts (add cc / add cn / div cc)" "$(grep '^r1addcc \|^r1addcn \|^r1divcc ' "$T/kt.txt" | tr '\n' ';')" "r1addcc 5 5 5 9;r1addcn 5 9 9 9.5;r1divcc 5 5 9 3.5;"
_ofeq "kindTableT a true compare is a count 1 and a false one is nothing, whatever the operands (gt nn / lt nn)" "$(grep '^r1gtnn \|^r1ltnn ' "$T/kt.txt" | tr '\n' ';')" "r1ltnn 9 9 0 rr;r1gtnn 9 9 5 1;"
_krF=$(ip kindResolveT)
perl -e 'alarm 30; exec @ARGV' "$B" "$_krF" > "$T/kr.o" 2> "$T/kr.e"; _krx=$?
grep '^KR \|^KD ' "$T/kr.e" | sed 's/ *$//' > "$T/kr.txt"
_krm () { grep "^KR $1 " "$T/kr.txt" | grep -v ' marked ' | grep -v "^KR $1 = " | sed "s/^KR $1 //" | tr '\n' ';'; }
#  RE-PINNED SEQ 675 (step 4): four KD lines moved and nothing else -- the number spellings of <= >= == != are now fcmp ule / uge / ueq /
#  one (were ole / oge / oeq / une), because interpreted a nan difference counts as equal (M3, incant/pop/kantCondT ROW2). The six
#  compares also gained irWIDE, which KD does not print; no KR line moved.
_ofeq "kindResolveT every printed chain and the operators' data = the pinned text (genLadder/kindResolveT.kr.txt) (pinned / exit / sentinel / refusals)" "$(cmp -s "$T/kr.txt" genLadder/kindResolveT.kr.txt && echo pinned) x$_krx s$(grep -c '^KINDRESOLVET SENTINEL' "$T/kr.e") R$(grep -c 'REFUSED\|ERROR' "$T/kr.e")" "pinned x0 s1 R0"
#  RE-PINNED SEQ 671 (step 3b): = now carries its store as data (irCOUNT / irNUMBER on its own line), so the pass marks an = whose two
#  sides have the same known kind. The op rows below did not move; the "marked N" totals grew by each action's same-kind stores
#  (nj4 2 -> 5, nj5 0 -> 2, krDiv 0 -> 2), and the pinned text gained those = lines and the KD line for =.
_ofeq "kindResolveT nj4 marks its + and its * as count, and a second krResolve does nothing (still 5: two ops, three stores)" "$(_krm nj4) $(grep '^KR nj4 marked' "$T/kr.txt")" "+ a4 4 -> irCOUNT = add i32;* b4 2 -> irCOUNT = mul i32; KR nj4 marked 5"
#  RE-PINNED SEQ 672 (step 3c, Tony's ruling): a count mixed with a number in + - * is marked with its result kind and the side that
#  widens (nj5); / is marked on any pair, both sides widening on two counts (krDiv); a local's kind is its first writer's when that
#  writer is a top-level statement, so a two-kind local is marked (krTwoKind: w stays a count, the 2.5 is cast in by the store).
_ofeq "kindResolveT nj5, a number with a count: its + is marked a number, the right side (the count 1) widening" "$(_krm nj5) $(grep '^KR nj5 marked' "$T/kr.txt")" "+ a5 1 -> irNUMBER = fadd double widening 3; KR nj5 marked 3"
_ofeq "kindResolveT number with number is marked irNUMBER (krNum: * > /)" "$(_krm krNum)" "* a 2.5 -> irNUMBER = fmul double;> b 3.5 -> irNUMBER = fcmp ogt double;/ b 0.5 -> irNUMBER = fdiv double;"
_ofeq "kindResolveT count / count is marked a number, both sides widening (krDiv)" "$(_krm krDiv) $(grep '^KR krDiv marked' "$T/kr.txt")" "/ a 2 -> irNUMBER = fdiv double widening 23; KR krDiv marked 3"
_ofeq "kindResolveT a typeless local in arithmetic is unmarked (krTypeless)" "$(_krm krTypeless) $(grep '^KR krTypeless marked' "$T/kr.txt")" "+ u 1 -> unmarked; KR krTypeless marked 0"
_ofeq "kindResolveT a field from outside the action is unmarked, and what is computed from it (krOutside)" "$(_krm krOutside) $(grep '^KR krOutside marked' "$T/kr.txt")" "+ kq 1 -> unmarked;* o 2 -> unmarked; KR krOutside marked 0"
_ofeq "kindResolveT a local written as a count at the top level and later given a number stays a count: its ops are marked count (krTwoKind)" "$(_krm krTwoKind) $(grep '^KR krTwoKind marked' "$T/kr.txt")" "+ w 1 -> irCOUNT = add i32;* w 2 -> irCOUNT = mul i32; KR krTwoKind marked 6"
_ofeq "kindResolveT the insides of a while and an if are walked (nj3: < + ==), and a nested expression takes its inner result's kind (krNest)" "$(_krm nj3) $(_krm krNest)" "< n3 5 -> irCOUNT = icmp slt i32;+ n3 1 -> irCOUNT = add i32;== n3 3 -> irCOUNT = icmp eq i32; * (+)a -> irCOUNT = mul i32;+ a b -> irCOUNT = add i32;"
_ofeq "kindResolveT R2: the ten operators carry their IR as attributes and none has members, so the engine's per-kind pick is not entered (operators / with members)" "$(grep -c '^KD ' "$T/kr.txt") $(grep '^KD ' "$T/kr.txt" | grep -vc ' members 0 ')" "11 0"
#  ROW 3: every 2b and 2c row again, on actions the pass has marked (krResolve and krShow inserted after each njNew)
for _v in kc kw; do
    if [ $_v = kc ]; then _src="$_kcF"; _del='/^kjCompile(/d;/^kjFired(/d'; else _src="$_kwF"; _del='/^kwCompile(/d;/^kwRan(/d'; fi
    perl -pe 's/^njNew\((\w+)\);$/njNew($1);\nkrResolve($1);\nkrShow($1);/' "$_src" > "$T/$_v.res"
    sed "$_del" "$T/$_v.res" > "$T/$_v.restwin"
    perl -e 'alarm 30; exec @ARGV' "$B" "$T/$_v.res"     > "$T/${_v}r.o"  2> "$T/${_v}r.e";  echo $? > "$T/${_v}r.x"
    perl -e 'alarm 30; exec @ARGV' "$B" "$T/$_v.restwin" > "$T/${_v}rt.o" 2> "$T/${_v}rt.e"; echo $? > "$T/${_v}rt.x"
done
_krsum () { grep '^KR .* marked ' "$1" | awk '{n+=$4} END{print n+0}'; }
_ofeq "kindResolveT row 3, 2b marked: twin = the unmarked want (rows 1-4 / exit / sentinel / instructs marked)" "$(_kjv "$T/kcrt.o" 'KC ROW1' 'KC END') x$(cat "$T/kcrt.x") s$(grep -c '^KANTJITCALLT SENTINEL' "$T/kcrt.e") m$(_krsum "$T/kcrt.e")" "$_kcWant x0 s1 m$(_krsum "$T/kcr.e")"
_ofeq "kindResolveT row 3, 2b marked: compiled = the unmarked want, one fire per call (rows 1-4 / exit / sentinel / fires)" "$(_kjv "$T/kcr.o" 'KC ROW1' 'KC END') x$(cat "$T/kcr.x") s$(grep -c '^KANTJITCALLT SENTINEL' "$T/kcr.e") $(grep '^KJ FIRED ' "$T/kcr.e" | awk '{printf "%s %s;", $3, $4}')" "$_kcWant x0 s1 nl3an 3;kl 2;kd 3;kc 1;kr 1;"
_ofeq "kindResolveT row 3, 2c marked: twin = the unmarked want (stdout / exit / sentinel)" "$(_kjv "$T/kwrt.o" 'KW S1' 'KW END') x$(cat "$T/kwrt.x") s$(grep -c '^KANTJITWALKT SENTINEL' "$T/kwrt.e")" "$_kwWant x0 s1"
_ofeq "kindResolveT row 3, 2c marked: walked = the unmarked want, and the statement counts are the unmarked run's (stdout / exit / sentinel / KW RAN)" "$(_kjv "$T/kwr.o" 'KW S1' 'KW END') x$(cat "$T/kwr.x") s$(grep -c '^KANTJITWALKT SENTINEL' "$T/kwr.e") $(grep '^KW RAN ' "$T/kwr.e" | awk '{printf "%s %s;", $3, $4}')" "$_kwWant x0 s1 $(grep '^KW RAN ' "$T/kw.e" | awk '{printf "%s %s;", $3, $4}')"
#  2b's actions all compute from `argument`, whose kind the pass cannot know, so it marks none of their ops (kl's `seen = 5` is the one store); nl3an and kd call themselves,
#  which the walk must not follow into the callee (before krInside the pass never ended on them: exit 139).
_ofeq "kindResolveT row 3 is not vacuous: the pass ran on every action (2b: 9 actions, 1 marked -- kl's store, two self-calls; 2c: 11 actions, 28 marked -- nj5's + since 3c)" "$(grep -c '^KR .* marked ' "$T/kcr.e") $(_krsum "$T/kcr.e") $(grep -c '^KR .* marked ' "$T/kwr.e") $(_krsum "$T/kwr.e")" "9 1 11 28"

#  ⚑ kantNativeT -- SEQ 671 (Tony's ruling of 2026-11-16): THE KANT JITTER, STEP 3b -- native arithmetic, values in the fields.
#  On a resolved action kwCompile writes a top-level = into a local natively when its right side is, all the way down, a marked
#  + - or *, a literal, or a local an earlier top-level statement wrote: fields by position (irAt), read by irCountOf / irNumberOf,
#  computed with the operator's own IR text, written back by irSetCount / irSetNumber (opAssign). Everything else is 2c's testOP
#  call. Run twice: as written and with the top-level kwCompile( / kwRan( lines deleted (the twin). KN RAN is the text's own count
#  of statements run and of testOP calls. Row 6 (every 2b, 2c and 3a row) is the rows above; with 3b, row 3's 2c variant is native.
_knF=$(ip kantNativeT)
perl -e 'alarm 30; exec @ARGV' "$B" "$_knF" > "$T/kn.o" 2> "$T/kn.e"; _knx=$?
perl -e 'alarm 30; exec @ARGV' "$B" "$_knF" > "$T/kn2.o" 2> "$T/kn2.e"
sed '/^kwCompile(/d;/^kwRan(/d' "$_knF" > "$T/kn.twin"
perl -e 'alarm 30; exec @ARGV' "$B" "$T/kn.twin" > "$T/knt.o" 2> "$T/knt.e"; _kntx=$?
_knWant="KN ROW1 nj4, + and * native |14 |KN ROW2 all number |4.75 |KN ROW3 native and testOP statements see each other |3 |11 |KN ROW5a called twice |10 |9 |10 |9 |KN ROW5b calls itself |7 |14 |7 |14 |KN END |"
_ofeq "kantNativeT twin (nothing compiled): rows 1 2 3 5 (stdout / exit / sentinel / compiles)" "$(_kjv "$T/knt.o" 'KN ROW1' 'KN END') x$_kntx s$(grep -c '^KANTNATIVET SENTINEL' "$T/knt.e") c$(grep -c '^=== compileIR: kw_.* COMPILED' "$T/knt.e")" "$_knWant x0 s1 c0"
_ofeq "kantNativeT native = the twin: rows 1 2 3 5 (stdout / exit / sentinel / compiles / refusals)" "$(_kjv "$T/kn.o" 'KN ROW1' 'KN END') x$_knx s$(grep -c '^KANTNATIVET SENTINEL' "$T/kn.e") c$(grep -c '^=== compileIR: kw_.* COMPILED' "$T/kn.e") R$(grep -c '^REFUSED\|ERROR' "$T/kn.e")" "$_knWant x0 s1 c5 R0"
_ofeq "kantNativeT rows 1 and 2: the native lines ran and testOP was called only for the print (statements run / testOP calls)" "$(grep '^KN RAN nj4 \|^KN RAN nn ' "$T/kn.e" | awk '{printf "%s %s %s;", $3, $4, $6}')" "nj4 4 1;nn 4 1;"
#  RE-PINNED SEQ 675 (step 4): nx's `if a > 2; a = 10;` is a marked compare over one native store, so the whole if is native now and
#  nx calls testOP for its two prints only (3 -> 2). nr's if holds a call and its d comes from `argument`: still testOP, unmoved.
_ofeq "kantNativeT rows 3 and 5: statements run / testOP calls (nx 5 / 2; nt twice 10 / 4; nr, called with 1, 14 / 8)" "$(grep '^KN RAN nx \|^KN RAN nt \|^KN RAN nr ' "$T/kn.e" | awk '{printf "%s %s %s;", $3, $4, $6}')" "nx 5 2;nt 10 4;nr 14 8;"
_ofeq "kantNativeT row 4: a native write notifies as the interpreted write does (interpreted fired / value; native fired / value)" "$(grep '^KN LISTEN ' "$T/kn.e" | awk '{printf "%s %s;", $(NF-2), $NF}')" "1 9;1 7;"
sed -n '/^KN TEXT BEGIN/,/^KN TEXT END/p' "$T/kn.e"  | sed -e '1d' -e '$d' > "$T/kn.t1"
sed -n '/^KN TEXT BEGIN/,/^KN TEXT END/p' "$T/kn2.e" | sed -e '1d' -e '$d' > "$T/kn.t2"
#  RE-PINNED SEQ 682 (the reload kind check): the three texts again, lines added only -- the irKindOf declare, a kind check per
#  slot at each reload, and the interpreted copy of the chain the check jumps into (5 testOP calls in nj4 and wqW: 1 + the chain's 4).
#  RE-PINNED SEQ 680 (step 5, slot locals): nj4.ll, nj5.ll and kantCondT.wqW.ll were re-pinned. Every local those texts store is a
#  slot now (wqW's j excepted: its first writer is inside the loop), so each native store is a store to an alloca with no helper call
#  and no go-on check, each literal is read once at the top, and a testOP call is preceded by flag-guarded write-backs and followed
#  by reloads. Every value row of the three fixtures is unmoved.
_ofeq "kantNativeT row 7: nj4's native text is the pinned text (genLadder/kantNativeT.nj4.ll), two runs write the same bytes, and it holds no address" "$(cmp -s "$T/kn.t1" genLadder/kantNativeT.nj4.ll && echo pinned) $([ -s "$T/kn.t1" ] && cmp -s "$T/kn.t1" "$T/kn.t2" && echo same) $(grep -c '0x\|inttoptr' "$T/kn.t1")" "pinned same 0"
_ofeq "kantNativeT the native text computes with the operators' own IR and writes back through the helpers (add / mul / irSetCount calls / testOP calls in nj4's text; SEQ 680: 6 = its 3 slots written back, guarded, before the print and at the end; SEQ 682: 5 testOP = the print + the interpreted chain's 4)" "$(grep -c '= add i32 %vt' "$T/kn.t1") $(grep -c '= mul i32 %vt' "$T/kn.t1") $(grep -c 'call ptr @irSetCount(' "$T/kn.t1") $(grep -c 'call ptr @testOP(' "$T/kn.t1")" "1 1 6 5"

#  ⚑ kantMixedT -- SEQ 672 (Tony's ruling of 2026-11-16): THE KANT JITTER, STEP 3c -- mixed kinds, / and the notes toggle.
#  A count mixed with a number in + - * runs natively as the interpreter does it: the count side widens (the operator's irWIDE
#  text, data in incant/setup), the result is a number. / is a plain double division on any pair (measured: 7 / 2 is 3.5, a zero
#  divisor gives inf or nan, nothing refuses). A store of the other kind is cast by the write helper, which is opAssign. jitNotes()
#  toggles a note per mixed op at compile, off by default. Run twice: as written and with kwCompile( / kwRan( deleted (the twin).
_kmF=$(ip kantMixedT)
perl -e 'alarm 30; exec @ARGV' "$B" "$_kmF" > "$T/km.o" 2> "$T/km.e"; _kmx=$?
perl -e 'alarm 30; exec @ARGV' "$B" "$_kmF" > "$T/km2.o" 2> "$T/km2.e"
sed '/^kwCompile(/d;/^kwRan(/d' "$_kmF" > "$T/km.twin"
perl -e 'alarm 30; exec @ARGV' "$B" "$T/km.twin" > "$T/kmt.o" 2> "$T/kmt.e"; _kmtx=$?
_kmWant="KM ROW1 nj5 |4.5 |KM ROW2 count with number, both ways, + - * |9.5 |9.5 |4.5 |-4.5 |17.5 |17.5 |66.5 |KM ROW3a a count local given a number |3 |4 |6 |KM ROW3b a number local given a count |3 |4 |8 |KM ROW4 division |3.5 |inf |3.75 |7 |KM ROW5 the notes actions |3 |3.5 |KM END |"
_ofeq "kantMixedT twin (nothing compiled): rows 1-5 (stdout / exit / sentinel / compiles / refusals)" "$(_kjv "$T/kmt.o" 'KM ROW1' 'KM END') x$_kmtx s$(grep -c '^KANTMIXEDT SENTINEL' "$T/kmt.e") c$(grep -c '^=== compileIR: kw_.* COMPILED' "$T/kmt.e") R$(grep -c '^REFUSED\|ERROR' "$T/kmt.e")" "$_kmWant x0 s1 c0 R0"
_ofeq "kantMixedT native = the twin: nj5 4.5, both ways of + - *, the two casts, division (stdout / exit / sentinel / compiles / refusals)" "$(_kjv "$T/km.o" 'KM ROW1' 'KM END') x$_kmx s$(grep -c '^KANTMIXEDT SENTINEL' "$T/km.e") c$(grep -c '^=== compileIR: kw_.* COMPILED' "$T/km.e") R$(grep -c '^REFUSED\|ERROR' "$T/km.e")" "$_kmWant x0 s1 c7 R0"
_ofeq "kantMixedT every statement but the prints ran natively (statements run / testOP calls: nj5 mx mc mn md)" "$(grep '^KM RAN ' "$T/km.e" | awk '{printf "%s %s %s;", $3, $4, $6}')" "nj5 3 1;mx 16 7;mc 7 3;mn 7 3;md 10 4;"
_ofeq "kantMixedT the marks as printed: nj5's + a number widening its right side; mc's cast store and its widening *; md's / on two counts widening both" "$(grep '^KR nj5 + \|^KR mc = w 2.5 \|^KR mc \* \|^KR md / a b ' "$T/km.e" | sed 's/ *$//' | tr '\n' ';')" "KR nj5 + a5 1 -> irNUMBER = fadd double widening 3;KR mc = w 2.5 -> irNUMBER = call ptr @irSetNumber;KR mc * x 1.5 -> irNUMBER = fmul double widening 2;KR md / a b -> irNUMBER = fdiv double widening 23;"
_kmn () { sed -n "/^KM NOTES $1/,/^KM NOTES /p" "$T/km.e" | grep -c '^JIT NOTE'; }
_ofeq "kantMixedT row 5 notes: off, five actions compiled, 0 lines; toggled on, mq compiled, 1; on, mq called twice and compiled again, 0; toggled off, ms compiled, 0" "$(_kmn 'off, compiling') $(_kmn 'toggled on') $(_kmn 'on, calling') $(_kmn 'toggled off')" "0 1 0 0"
_ofeq "kantMixedT the one note, as printed" "$(grep '^JIT NOTE' "$T/km.e" | sed 's/ *$//')" "JIT NOTE kw_mq : * widens its left count to a number"
sed -n '/^KM TEXT BEGIN/,/^KM TEXT END/p' "$T/km.e"  | sed -e '1d' -e '$d' > "$T/km.t1"
sed -n '/^KM TEXT BEGIN/,/^KM TEXT END/p' "$T/km2.e" | sed -e '1d' -e '$d' > "$T/km.t2"
_ofeq "kantMixedT nj5's native text is the pinned text (genLadder/kantMixedT.nj5.ll), two runs the same bytes; the widening is the operator's own text (pinned / same / sitofp lines)" "$(cmp -s "$T/km.t1" genLadder/kantMixedT.nj5.ll && echo pinned) $([ -s "$T/km.t1" ] && cmp -s "$T/km.t1" "$T/km.t2" && echo same) $(grep -c '= sitofp i32 %vt2_3_3 to double' "$T/km.t1")" "pinned same 1"

#  ⚑ kantCondT -- SEQ 675 (Tony's ruling of 2026-11-17): THE KANT JITTER, STEP 4 -- native compare, if and while, all or nothing.
#  An if or a while is written natively only when its condition is a compare the kind pass marked and every statement in every arm
#  or body is native (a step-3b store, or another native if or while, to any depth); anything else in it leaves the whole statement
#  on testOP. A compare as a value (x = a < b) is never native. Mixed compares are data: irWIDE on the six compare lines in
#  incant/setup. The number spellings there follow M3 as measured: interpreted, a nan difference counts as equal, so == <= >= are
#  fcmp ueq / ule / uge and != is fcmp one. Run twice: as written and with kwCompile( / kwRan( deleted (the twin).
#  H7 (run SEQ 675, on the committed build): with == put back to fcmp oeq the native row goes red (mqno reads 0 1 0 1 0 0); with
#  krLeave's kill line removed, fqR's second if is planned native and the fall-back row goes red.
_k4F=$(ip kantCondT)
perl -e 'alarm 30; exec @ARGV' "$B" "$_k4F" > "$T/k4.o" 2> "$T/k4.e"; _k4x=$?
perl -e 'alarm 30; exec @ARGV' "$B" "$_k4F" > "$T/k42.o" 2> "$T/k42.e"
sed '/^kwCompile(/d;/^kwRan(/d' "$_k4F" > "$T/k4.twin"
perl -e 'alarm 30; exec @ARGV' "$B" "$T/k4.twin" > "$T/k4t.o" 2> "$T/k4t.e"; _k4tx=$?
_k4Want="KC ROW1 the six compares (< <= > >= == !=), counts, numbers, mixed both ways |3 with 5: 1 1 0 0 0 1 |5 with 3: 0 0 1 1 0 1 |4 with 4: 0 1 0 1 1 0 |1.5 with 2.5: 1 1 0 0 0 1 |2.5 with 1.5: 0 0 1 1 0 1 |2.5 with 2.5: 0 1 0 1 1 0 |3 with 3.5: 1 1 0 0 0 1 |4 with 3.5: 0 0 1 1 0 1 |3 with 3.0: 0 1 0 1 1 0 |3.5 with 3: 0 0 1 1 0 1 |3.5 with 4: 1 1 0 0 0 1 |3.0 with 3: 0 1 0 1 1 0 |KC ROW2 the six compares on nan (n, m), inf (f), -inf (g) and 1.5 (o) |f with o: 0 0 1 1 0 1 |o with f: 1 1 0 0 0 1 |n with o: 0 1 0 1 1 0 |o with n: 0 1 0 1 1 0 |n with n: 0 1 0 1 1 0 |n with m: 0 1 0 1 1 0 |f with f: 0 1 0 1 1 0 |f with g: 0 0 1 1 0 1 |n with f: 0 1 0 1 1 0 |KC ROW3 if, if-else, elseif, blocks, nested |1 |0 |10 |20 |10 |30 |20 |40 |4 8 |7 |KC ROW4 while: zero, one, many passes; numbers; mixed; a loop in a loop; an if in a loop; a loop in an if |5 0 |3 |100 4950 |16 5 |3 1.25 |5 17772 |6 12 3 |4 |KC ROW5 called twice |5 17772 |5 17772 |30 |30 |KC ROW6 the fall-backs |0 |1 |2 |3 |3 |1 |6 |1 |KC END |"
_ofeq "kantCondT twin (nothing compiled): rows 1-6 (stdout / exit / sentinel / compiles / refusals)" "$(_kjv "$T/k4t.o" 'KC ROW1' 'KC END') x$_k4tx s$(grep -c '^KANTCONDT SENTINEL' "$T/k4t.e") c$(grep -c '^=== compileIR: kw_.* COMPILED' "$T/k4t.e") R$(grep -c '^REFUSED\|ERROR' "$T/k4t.e")" "$_k4Want x0 s1 c0 R0"
_ofeq "kantCondT native = the twin: the compares, nan and inf, if / else / elseif, while, nested, the fall-backs (stdout / exit / sentinel / compiles / refusals)" "$(_kjv "$T/k4.o" 'KC ROW1' 'KC END') x$_k4x s$(grep -c '^KANTCONDT SENTINEL' "$T/k4.e") c$(grep -c '^=== compileIR: kw_.* COMPILED' "$T/k4.e") R$(grep -c '^REFUSED\|ERROR' "$T/k4.e")" "$_k4Want x0 s1 c44 R0"
_k4n () { grep -o "KC NATIVE $1 [01 ]*" "$T/k4.e" | sed "s/KC NATIVE $1 //; s/ *$//"; }
_ofeq "kantCondT rows 1 and 2: in all 21 compare actions every statement but the print is native (actions with testOP called once / with every if marked native)" "$(grep '^KC RAN [cm]q' "$T/k4.e" | awk '$6 == 1' | wc -l | tr -d ' ') $(grep -o 'KC NATIVE [cm]q[a-zA-Z]* [01 ]*' "$T/k4.e" | sed 's/ *$//' | grep -c '^KC NATIVE [a-zA-Z]*\( 1\)* 0$')" "21 21"
_ofeq "kantCondT rows 3 and 4: each if and while is one native statement (statements run / testOP calls; iqO2 and wqW called three times)" "$(grep '^KC RAN [iw]q' "$T/k4.e" | awk '{printf "%s %s %s;", $3, $4, $6}')" "iqT 4 1;iqF 4 1;iqET 3 1;iqEF 3 1;iqO1 3 1;iqO2 9 3;iqO3 3 1;iqO4 4 1;iqB 5 1;iqN 5 1;wq0 4 1;wq1 3 1;wqN 4 1;wqX 4 1;wqM 4 1;wqW 12 3;wqI 5 1;iqW 4 1;"
_ofeq "kantCondT row 6, the fall-backs stay on testOP, per top-level statement 1 native / 0 testOP: a print in the body, a break in the body, a compare as a value, a local only an earlier if wrote, a bare field as the condition" "$(_k4n fqP);$(_k4n fqB);$(_k4n fqV);$(_k4n fqR);$(_k4n fqC)" "1 0 0;1 0 0;1 1 1 0 0 0;1 1 1 0 0;1 1 0 0"
_ofeq "kantCondT row 6: the fall-backs' own counts (statements run / testOP calls)" "$(grep '^KC RAN fq' "$T/k4.e" | awk '{printf "%s %s %s;", $3, $4, $6}')" "fqP 3 2;fqB 3 2;fqV 6 3;fqR 5 2;fqC 4 2;"
_ofeq "kantCondT M1, interpreted: what the last statement hands back (an arm's store: its target; a block arm: a list; no arm run, and a while: nothing, which addrOf prints as its own name)" "$(grep '^M1 .*hands back' "$T/k4.e" | awk '{printf "%s %s;", $2, $9}')" "hqT qa;hqF addrOf;hqET qa;hqEF qa;hqB blockStmts;hqEB blockStmts;hqO qa;hqW0 addrOf;hqWN addrOf;"
_ofeq "kantCondT M1: the list a block arm hands back is the block's own, not the action's (hqB, hqEB: fields differ)" "$(for _a in hqB hqEB; do [ "$(grep "^M1 $_a its last" "$T/k4.e" | grep -o 'field=#[0-9]*')" != "$(grep "^M1 $_a its own" "$T/k4.e" | grep -o 'field=#[0-9]*')" ] && printf 'differ '; done)" "differ differ "
grep '^M2 ' "$T/k4.e" | sed 's/ *$//' > "$T/k4.m2"
_ofeq "kantCondT M2: the built shapes = the pinned text (genLadder/kantCondT.m2.txt); an or arm is an ifThen instruct in the else slot (ifThen instructs in hqO)" "$(cmp -s "$T/k4.m2" genLadder/kantCondT.m2.txt && echo pinned) $(sed -n '/^M2 ACTION hqO/,/^M2 ACTION hqEB/p' "$T/k4.m2" | grep -c 'instruct len 2 op ifThen')" "pinned 2"
_ofeq "kantCondT a count against a number is marked by data, the count side widening (cqcnLt's < and <=, cqncGt's > and >=)" "$(grep '^KR cqcnLt <\|^KR cqncGt >' "$T/k4.e" | sed 's/ *$//; s/^KR //' | tr '\n' ';')" "cqcnLt < a b -> irNUMBER = fcmp olt double widening 2;cqcnLt <= a b -> irNUMBER = fcmp ule double widening 2;cqncGt > a b -> irNUMBER = fcmp ogt double widening 3;cqncGt >= a b -> irNUMBER = fcmp uge double widening 3;"
sed -n '/^KC TEXT BEGIN/,/^KC TEXT END/p' "$T/k4.e"  | sed -e '1d' -e '$d' > "$T/k4.t1"
sed -n '/^KC TEXT BEGIN/,/^KC TEXT END/p' "$T/k42.e" | sed -e '1d' -e '$d' > "$T/k4.t2"
_ofeq "kantCondT wqW's native text is the pinned text (genLadder/kantCondT.wqW.ll), two runs the same bytes, no address; SEQ 680: a go-on check follows the two stores of j (no slot) and the one testOP call, 2 + 1, and SEQ 682 adds the interpreted chain's 4 (go-on 7, testOP 5); the 6 irSet calls are j's 2 and the slots i and s written back at 2 sites (pinned / same / addresses / irSet calls / go-on checks / testOP calls / compares)" "$(cmp -s "$T/k4.t1" genLadder/kantCondT.wqW.ll && echo pinned) $([ -s "$T/k4.t1" ] && cmp -s "$T/k4.t1" "$T/k4.t2" && echo same) $(grep -c '0x\|inttoptr' "$T/k4.t1") $(grep -c 'call ptr @irSet' "$T/k4.t1") $(grep -c 'call i32 @irGoOn()' "$T/k4.t1") $(grep -c 'call ptr @testOP(' "$T/k4.t1") $(grep -c '= icmp slt i32 %vt' "$T/k4.t1")" "pinned same 0 6 7 5 2"

#  ⚑ sureKindT -- SEQ 678 (Tony's ruling of 2026-11-17, on SEQ 677's M1): THE KANT JITTER'S SURE-KIND CURE, in the resolve pass.
#  Trunk's native text (3b, 4) read a local's field by the kind its first top-level writer gave it, and three things change that
#  kind where the pass did not look: clear(a), a = new("x"), a = a group field -- directly, by a callee on its argument, or through
#  a holder. Now a local is NOT SURE (every read of it on testOP) if anywhere in the action it is the target of an = whose right
#  side's kind is unknown, or the right operand of any assigning operator but = (a call's argument, a := source, +% and its kin).
#  Run twice: as written and with kwCompile( / kwRan( deleted (the twin). M5 is FOUND, NOT RULED, pinned as read on each side.
#  H7 (run SEQ 678, on the committed file): with the krUnsure loop taken out of krResolve the native row goes red (sqClr 1,
#  sqNew 2, sqGrp 4, and so by a callee and through a holder; no refusal) and sqClr's marks read 1 0 1 0, the old native read.
_skF=$(ip sureKindT)
perl -e 'alarm 30; exec @ARGV' "$B" "$_skF" > "$T/sk.o" 2> "$T/sk.e"; _skx=$?
sed '/^kwCompile(/d;/^kwRan(/d' "$_skF" > "$T/sk.twin"
perl -e 'alarm 30; exec @ARGV' "$B" "$T/sk.twin" > "$T/skt.o" 2> "$T/skt.e"; _sktx=$?
_skWant="SK ROW1 the three misreads of SEQ 677, directly: clear, = new, = a group field |sqNew x1 |sqGrp skG1 |SK ROW2 the same three by a callee on its argument |sqNewC x1 |sqGrpC skG1 |SK ROW3 M4, through a holder: a group, a new field, clear, a number |sqH1 skG1 |sqH2 x1 |sqH4 4 |SK ROW4 a printed local is still native |sqPr 3 |sqPr 4 |SK ROW5 a callee writes a value into its argument: 2.5 into a count, 4 into a number |sqArg 4 |sqArgN 5 |SK ROW6 a store into a not-sure local; what is computed from one; one handed to a call after a native loop |sqSt 4 41 |sqChain skG11 6 |sqLoop 3 4 |SK ROW7 called twice |sqGrp skG1 |sqGrp skG1 |sqLoop 3 4 |sqLoop 3 4 |SK END |"
_skR () { grep -c '^REFUSED a -- Operator + -- cannot apply' "$1"; }
_skn () { grep -o "SK NATIVE $1 [01 ]*" "$T/sk.e" | sed "s/SK NATIVE $1 //; s/ *$//"; }
_ofeq "sureKindT twin (nothing compiled): rows 1-7; sqClr, sqClrC and sqH3 refuse at the + and print nothing (stdout / exit / sentinel / compiles / + refusals in rows 1-7 and M5 / other refusals)" "$(_kjv "$T/skt.o" 'SK ROW1' 'SK END') x$_sktx s$(grep -c '^SUREKINDT SENTINEL' "$T/skt.e") c$(grep -c '^=== compileIR: kw_.* COMPILED' "$T/skt.e") R$(_skR "$T/skt.e") o$(grep '^REFUSED\|ERROR' "$T/skt.e" | grep -vc 'Operator + -- cannot apply')" "$_skWant x0 s1 c0 R4 o0"
_ofeq "sureKindT native = the twin: the three misreads directly, by a callee and through a holder; the printed local; the callee's value; the store, the chain, the loop (stdout / exit / sentinel / compiles / + refusals: the twin's 4, M5's sqBy2 refusing as the twin does since SEQ 682 / other refusals)" "$(_kjv "$T/sk.o" 'SK ROW1' 'SK END') x$_skx s$(grep -c '^SUREKINDT SENTINEL' "$T/sk.e") c$(grep -c '^=== compileIR: kw_.* COMPILED' "$T/sk.e") R$(_skR "$T/sk.e") o$(grep '^REFUSED\|ERROR' "$T/sk.e" | grep -vc 'Operator + -- cannot apply')" "$_skWant x0 s1 c19 R4 o0"
_ofeq "sureKindT a not-sure local's reads are on testOP, per top-level statement 1 native / 0 testOP: clear, = new, = group; by a callee; through a holder" "$(_skn sqClr);$(_skn sqNew);$(_skn sqGrp);$(_skn sqClrC);$(_skn sqNewC);$(_skn sqGrpC);$(_skn sqH1);$(_skn sqH2);$(_skn sqH3);$(_skn sqH4)" "1 0 0 0;1 0 0 0;1 0 0 0;1 0 0 0;1 0 0 0;1 0 0 0;1 0 0 0 0;1 0 0 0 0;1 0 0 0 0;1 0 0 0 0"
_ofeq "sureKindT a printed local stays sure and its read native (sqPr); a local handed to a call is on testOP, the answer unchanged (sqArg, sqArgN)" "$(_skn sqPr);$(_skn sqArg);$(_skn sqArgN)" "1 0 1 0;1 0 0 0;1 0 0 0"
_ofeq "sureKindT a known-kind store into a not-sure local is still native (sqSt's third); what is computed from one is not sure, its neighbours are (sqChain: b c on testOP, d e native); a loop writing a local handed to a call later goes to testOP whole (sqLoop)" "$(_skn sqSt);$(_skn sqChain);$(_skn sqLoop)" "1 0 1 0 0;1 0 0 0 1 1 0;1 1 0 0 0 0"
_ofeq "sureKindT the text's own counts, statements run / testOP calls (sqGrp called three times, sqLoop three)" "$(grep '^SK RAN sq[A-Z][a-z]*[A-Z0-9]* \|^SK RAN sq[A-Z][a-z]* ' "$T/sk.e" | grep -v ' sqBy' | awk '{printf "%s %s %s;", $3, $4, $6}')" "sqClr 3 2;sqNew 4 3;sqGrp 12 9;sqClrC 3 2;sqNewC 4 3;sqGrpC 4 3;sqH1 5 4;sqH2 5 4;sqH3 4 3;sqH4 5 4;sqPr 4 2;sqArg 4 3;sqArgN 4 3;sqSt 5 3;sqChain 7 4;sqLoop 18 12;"
_ofeq "sureKindT the marks as printed: after a = skG the + on a is unmarked (sqGrp); after skNum(a) the same (sqArg); a printed a keeps its + marked (sqPr)" "$(grep '^KR sqGrp + \|^KR sqArg + \|^KR sqPr + ' "$T/sk.e" | sed 's/ *$//' | tr '\n' ';')" "KR sqGrp + a 1 -> unmarked;KR sqArg + a 1 -> unmarked;KR sqPr + a 1 -> irCOUNT = add i32;"
#  M5, FOUND NOT RULED (SEQ 678): another action writes the local by name during a call. The pass cannot see it; pinned as read, each side.
_ofeq "sureKindT M5, found not ruled, the twin: a group by name skG1; clear by name refuses, no line; a count by name 10" "$(_kjv "$T/skt.o" 'SK M5 another' 'SK M5 END' | sed 's/^SK M5 another[^|]*|//; s/SK M5 END |$//')" "sqBy1 skG1 |sqBy3 10 |"
#  RE-PINNED SEQ 682: the reload kind check cures M5 natively. After the call the reload finds a's field is no longer a count and
#  hands the rest of the action to the interpreter, so sqBy1 reads skG1 and sqBy2 refuses, as the twin; the statement stays
#  marked native (1 0 1 0), the jump is at run time. Was: sqBy1 4, sqBy2 1. The fixit calleeWritesCallerLocal retired to the attic.
_ofeq "sureKindT M5, native = the twin since SEQ 682: the group by name reads skG1 and the cleared one refuses (marks still 1 0 1 0)" "$(_kjv "$T/sk.o" 'SK M5 another' 'SK M5 END' | sed 's/^SK M5 another[^|]*|//; s/SK M5 END |$//') $(_skn sqBy1)" "sqBy1 skG1 |sqBy3 10 | 1 0 1 0"
#  ⚑ kantSlotT -- SEQ 680 (Clay's dispatch of 2026-11-17, Tony's rulings SEQ 677-679): THE KANT JITTER, STEP 5 -- values out of the
#  fields. A SLOT LOCAL (a local the pass is sure of, count or number, first writer top-level, and no native number-into-count store
#  anywhere) lives in an alloca: a native read is a load, a native store a store with no go-on check (the target field to %last).
#  Before a testOP statement only the slots stored natively since the last read are written back (a flag per slot); after it every
#  slot is read again; the normal end writes back and leaves by irSeqEnd; a stop after a testOP statement leaves with no write-back.
#  Each literal is read once, at the top. Run twice: as written and with kwCompile( / kwRan( deleted (the twin).
#  The refused native field store the dispatch asked for cannot be built: opAssign of a boxed count or number never refuses, so the
#  go-on check after a non-slot store is never taken (row 9 refuses on testOP instead). M5's group case is pinned as read.
_slF=$(ip kantSlotT)
perl -e 'alarm 30; exec @ARGV' "$B" "$_slF" > "$T/sl.o" 2> "$T/sl.e"; _slx=$?
sed '/^kwCompile(/d;/^kwRan(/d' "$_slF" > "$T/sl.twin"
perl -e 'alarm 30; exec @ARGV' "$B" "$T/sl.twin" > "$T/slt.o" 2> "$T/slt.e"; _sltx=$?
_slWant="SL ROW1 a slot local read after a testOP statement changed it |slRd in 11 |slRd 11 12 |SL ROW2 printed after native stores |slPr 8 6 |SL ROW3 returned as the action's value |slRet 16 |SL ROW4 a count into a number slot |slWid 2 3 |SL ROW5 the excluded narrowing local |slNar 3 4 |SL ROW6 a not-sure local and slot locals in one loop |slMix 6 4 3 |SL ROW7 nested loops |slNest 69 4 3 |SL ROW8 a return on testOP mid-function after native stores, the locals read by a callee just before |slMid peek 6 7 |slMid 7 |SL ROW9 a refusal on testOP after a native loop, the locals read by a callee just before |slRef peek 3 3 |SL ROW10 a callee writes a count by name into a slot local stored no more after |slBy peek 9 4 10 |SL ROW11 each called again |slRd in 11 |slRd 11 12 |slPr 8 6 |slRet 16 |slWid 2 3 |slNar 3 4 |slMix 6 4 3 |slNest 69 4 3 |slMid peek 6 7 |slMid 7 |slRef peek 3 3 |slBy peek 9 4 10 |SL ROW12 the reload kind check: a callee changes a slot local's kind by name; the rest of the action runs interpreted |slGr peek slG 4 slG1 |slKS count <- string 3 2 |slKN count <- number 4 3 |slKCN count <- clear, number 3.5 2.5 |slKNC number <- count 5 4 |slKNCC number <- clear, count 5 4 |slKCS count <- clear, string xy1 xy |slGr peek slG 4 slG1 |slKS count <- string 3 2 |slKN count <- number 4 3 |slKCN count <- clear, number 3.5 2.5 |slKNC number <- count 5 4 |slKNCC number <- clear, count 5 4 |slKCS count <- clear, string xy1 xy |SL ROW13 the riders: the change from a call inside a loop body and an if body; the excused local given a value first |slLp group from a loop body slG1 2 |slIf group from an if body slG1 |slEs empty, then a string, then a = 3 31 3 |slEg empty, then a group, then a = 3 31 3 |slLp group from a loop body slG1 2 |slIf group from an if body slG1 |slEs empty, then a string, then a = 3 31 3 |slEg empty, then a group, then a = 3 31 3 |SL END |"
_slR () { grep -c '^REFUSED [ga] -- Operator + -- cannot apply' "$1"; }
_sln () { grep -o "SL NATIVE $1 [01 ]*" "$T/sl.e" | sed "s/SL NATIVE $1 //; s/ *$//"; }
_ofeq "kantSlotT twin (nothing compiled): rows 1-13 (stdout / exit / sentinel / compiles / slRef's and slKC's refusals at the + / other refusals)" "$(_kjv "$T/slt.o" 'SL ROW1' 'SL END') x$_sltx s$(grep -c '^KANTSLOTT SENTINEL' "$T/slt.e") c$(grep -c '^=== compileIR: kw_.* COMPILED' "$T/slt.e") R$(_slR "$T/slt.e") o$(grep '^REFUSED\|ERROR' "$T/slt.e" | grep -vc 'Operator + -- cannot apply')" "$_slWant x0 s1 c0 R4 o0"
_ofeq "kantSlotT native = the twin: read after testOP changed it; printed; returned; a count into a number slot; the narrowing local; a not-sure local beside slots in a loop; nested loops; a return and a refusal on testOP after native stores; a callee's count by name survives; row 12, a callee changes a slot local's kind by name; row 13, the same from a loop body and an if body, and an unwritten local given a value first (stdout / exit / sentinel / compiles / refusals / other)" "$(_kjv "$T/sl.o" 'SL ROW1' 'SL END') x$_slx s$(grep -c '^KANTSLOTT SENTINEL' "$T/sl.e") c$(grep -c '^=== compileIR: kw_.* COMPILED' "$T/sl.e") R$(_slR "$T/sl.e") o$(grep '^REFUSED\|ERROR' "$T/sl.e" | grep -vc 'Operator + -- cannot apply')" "$_slWant x0 s1 c22 R4 o0"
_ofeq "kantSlotT per top-level statement 1 native / 0 testOP (slRd's if prints, so it is testOP; slRef stops at its seventh)" "$(_sln slRd);$(_sln slMix);$(_sln slMid);$(_sln slRef);$(_sln slBy)" "1 0 1 0;1 1 1 1 0 0;1 1 1 0 0 1 0;1 1 1 0 1 0 0 1 0;1 1 0 1 0"
_ofeq "kantSlotT the text's own counts, statements run / testOP calls, each called twice (slRef stops at 7 of 9 each time)" "$(grep '^SL RAN sl' "$T/sl.e" | grep -v ' slGr\| slK\| slLp\| slIf\| slE' | awk '{printf "%s %s %s;", $3, $4, $6}')" "slRd 8 4;slPr 8 2;slRet 6 2;slWid 8 2;slNar 8 2;slMix 12 4;slNest 8 2;slMid 10 4;slRef 14 6;slBy 10 4;"
sed -n '/^SL TEXT BEGIN/,/^SL TEXT END/p' "$T/sl.e" | sed -e '1d' -e '$d' > "$T/sl.t1"
_ofeq "kantSlotT slMix's text: s and i are slots (2 allocas), a is not (a not-sure local keeps its field); 8 irSetCount = a's 2 stores + 2 slots x 3 guarded write-backs; 10 go-on checks and 8 testOP calls (a's 2 and the 2 testOP statements, plus the interpreted chain's 6, SEQ 682); 4 slot stores; 6 reads from the fields (entry + 2 testOP calls, x 2); no address; 4 kind checks (2 reloads x 2 slots, SEQ 682)" "$(for _p in 'alloca i32' '%Fa ' 'call ptr @irSetCount' 'call i32 @irGoOn()' 'call ptr @testOP(' 'store i1 1' 'call i32 @irCountOf(ptr %F' '0x\|inttoptr' 'call i32 @irKindOf'; do printf '%s ' "$(grep -c "$_p" "$T/sl.t1")"; done)" "2 0 8 10 8 4 6 0 4 "
#  RE-PINNED SEQ 682 (the reload kind check, calleeWritesCallerLocal): seal 497's row "M5 group under slots, pinned as read" (native
#  slGr peek slG 4 4 against the twin's slG 4 slG1) is retired; slGr is now in row 12 and equal to its twin, with the M1 cases.
#  The statements run / testOP calls show the door: a case whose kind changed runs its last two statements interpreted (6 calls in
#  two calls of the action), one whose kind is kept stays native (4); slKC stops at its refusal. H7 (SEQ 682, on the committed
#  file): with the kind check's branch taken out, row 12's native output goes red (slGr 4, slKCN 4, slKC prints 1 where both refuse, slKCS 3); slKNCC prints alike either
#  way (a number slot reads the count 4 as 4.0; only c's kind differs, which a print does not show).
_ofeq "kantSlotT row 12, the reload kind check: statements run / testOP calls, each action called twice (slGr, then the M1 cases)" "$(grep '^SL RAN slGr \|^SL RAN slK' "$T/sl.e" | awk '{printf "%s %s %s;", $3, $4, $6}')" "slGr 10 6;slKCS 10 6;slKNCC 10 6;slKNC 10 4;slKC 8 4;slKCN 10 6;slKN 10 4;slKS 10 4;"
#  ROW 13, SEQ 683 (Clay's riders): a loop and an if holding the call are not native (all or nothing), so each is one testOP
#  statement and the reload after it is checked (marks 1 1 0 1 0 and 1 0 1 0). An unwritten local given a string or a group by
#  name mismatches at the reload (the excuse is NO DATA only): the call, then 3 statements interpreted, 4 testOP calls a call.
#  H7 (SEQ 683, on the committed file): with every unwritten slot excused whatever its kind, slEs and slEg read 4 3 (native).
_ofeq "kantSlotT row 13: statements run / testOP calls, each called twice; marks of the loop and the if (testOP: 0)" "$(grep '^SL RAN slLp \|^SL RAN slIf \|^SL RAN slE' "$T/sl.e" | awk '{printf "%s %s %s;", $3, $4, $6}') $(_sln slLp);$(_sln slIf)" "slLp 10 6;slIf 8 6;slEs 8 8;slEg 8 8; 1 1 0 1 0;1 0 1 0"

#  ⚑ emptyCallT -- SEQ 673 (Tony's ruling of 2026-11-16, F-161): ON THE NEW ROAD f() IS A CALL WITH NO ARGUMENT, as on the old.
#  kantGrammar's INVOKEd takes `EXPRESSIOn?` inside the parentheses (it took `EXPRESSIOn`); INVOKEr builds the call instruct with
#  no third slot. Before: a new-road action holding f() failed to build and a STARt text holding f() dropped its statement in
#  silence. incant/grammar is not touched. An empty subscript a[] refuses by name. Run twice: as written and with the kwCompile(
#  lines deleted (the twin). H7 (run SEQ 673): with the `?` taken back out the TOP rows are empty and ERROR processCode reads 12,
#  not 1. ⚠ THE NEW ROWS KEEP THEIR VALUES UNDER THAT CONTROL: an action whose new-road build fails still has its old-road body and
#  runs on it. So the first row's E1 (every njNew built) is what certifies that the NEW rows ran on the new road, not their values.
_ecF=$(ip emptyCallT)
perl -e 'alarm 30; exec @ARGV' "$B" "$_ecF" > "$T/ec.o" 2> "$T/ec.e"; _ecx=$?
sed '/^kwCompile(/d' "$_ecF" > "$T/ec.twin"
perl -e 'alarm 30; exec @ARGV' "$B" "$T/ec.twin" > "$T/ect.o" 2> "$T/ect.e"; _ectx=$?
_ecr () { _kjv "$T/ec.o" "EC $1" "EC $2" | sed "s/^EC $1 |//; s/EC $2 |\$//"; }
_ofeq "emptyCallT runs to its end, nothing fails to build but the old road's empty subscript (exit / sentinel / processCode errors / twin exit)" "x$_ecx s$(grep -c '^EMPTYCALLT SENTINEL' "$T/ec.e") E$(grep -c '^ERROR processCode' "$T/ec.e") x$_ectx" "x0 s1 E1 x0"
_ofeq "emptyCallT a: f() as a statement and inside an expression, old road (control)" "$(_ecr 'a OLD' 'a NEW')" "fz ran |fz ran |8 |"
_ofeq "emptyCallT a: the same in a new-road action, a new-road action calling a new-road callee, and a top-level text" "$(_ecr 'a NEW' 'a NEW callee new')/$(_ecr 'a NEW callee new' 'a TOP')/$(_ecr 'a TOP' 'b OLD')" "fz ran |fz ran |8 |/fz ran |fz ran |8 |/fz ran |fz ran |8 |"
_ofeq "emptyCallT b: inside f called as f(), old road (control): argument has no data and prints its own name, taG and @.taG read f" "$(_ecr 'b OLD' 'b NEW')" "0 |argument |fb |fb |"
_ofeq "emptyCallT b: the same called from a new-road action and from a top-level text" "$(_ecr 'b NEW' 'b NEW callee new')/$(_ecr 'b TOP' 'c OLD')" "0 |argument |fb |fb |/0 |argument |fb |fb |"
_ofeq "emptyCallT b: a new-road callee called as f(): argument is nothing and @.taG reads f (its bare taG reads 1 -- the new road's bare accessor, pinned, not cured)" "$(_ecr 'b NEW callee new' 'b TOP')" "0 |argument |1 |fbN |"
_ofeq "emptyCallT c: f(x), argument is x, on the old road, from a new-road action, and into a new-road callee (bare taG 1 there too)" "$(_ecr 'c OLD' 'c NEW')/$(_ecr 'c NEW' 'c NEW callee new')/$(_ecr 'c NEW callee new' 'd OLD')" "5 |5 |ex |ex |/5 |5 |ex |ex |/5 |5 |1 |ex |"
_ofeq "emptyCallT d: a C++ command called as m() receives itself, old road and new" "$(_ecr 'd OLD' 'd NEW' | cat -t)/$(_ecr 'd NEW' 'h OLD' | cat -t)" "dumpField|^I^I(no list) |/dumpField|^I^I(no list) |"
_ofeq "emptyCallT h: f's own name reads f's attribute, called as f() and as f(x): old road, new-road caller, new-road callee" "$(_ecr 'h OLD' 'h NEW')/$(_ecr 'h NEW' 'h NEW callee new')/$(_ecr 'h NEW callee new' 'g')" "red |red |/red |red |/red |red |"
_ofeq "emptyCallT g: f() in an action compiled through the door, callee compiled too = its interpreted twin, row b included (compiled / twin / compiles)" "$(_ecr 'g' 'END')/$(_kjv "$T/ect.o" 'EC g' 'EC END' | sed 's/^EC g |//; s/EC END |$//')/c$(grep -c '^=== compileIR: kw_.* COMPILED' "$T/ec.e")" "0 |argument |1 |fbN |g went on |/0 |argument |1 |fbN |g went on |/c2"

echo "-- holdCallT / holdCallJitT: a call through a holder, both roads side by side (GO 1 of 2026-12-03, SEQ 832)."
#  RULED (Tony, 2026-11-30): on the new road *h(x) calls what h holds NOW; a bare h(x) refuses by name, as the old road does; no spelling
#  crashes. THE CURE: incant/kantGrammar -- INVOKEr's callee is the name written (it was unWrap(ANYtoken), which followed every holder when
#  the body was first built, so the first held action was kept for good), and EXPRESSIOn binds a star to the name before a call
#  (starBindsCallee), as before a subscript. C++ (Instruct.rtn opCallTest, 2 lines, Tony's yes of 2026-12-03 10:35): a callee that is
#  nothing refuses (it was exit 139), and one that cannot be called refuses in the old road's words (it printed "has no method" and went on).
#  THE FIXIT newRoadCallThroughHolder IS RETIRED BY MAPPING (incant/attic): its OLD and NEW lines are R3 old / R3 new here, on both sides of
#  the move. H7 (2026-12-03, kantGrammar's two edits out, committed binary): see the commit message.
_hcRun () { INCANT_NOVIEW=1 perl -e 'alarm 60; exec @ARGV' "$B" "$(ip $1)" > "$T/$1.o" 2> "$T/$1.e"; _hcx=$?; sed 's/ \[line [0-9]*\]$//; s/ *$//' "$T/$1.e" > "$T/$1.n"; }
_hcOf () { awk -v want="$2" -v road="$3" '/^R[0-9A-Z]+ (old|new)$/ { on = ($1 == want && $2 == road); next } /^MOVED$|SENTINEL/ { on = 0; next } on { sub(/^ */,""); printf "%s|", $0 }' "$T/$1.n"; }
_hcRun holdCallT
_ofeq "holdCallT exit / sentinel / bodies that did not build / 'has no method' lines" "$_hcx $(grep -c '^HOLDCALLT SENTINEL' "$T/holdCallT.n") $(grep -c 'parse failed' "$T/holdCallT.n") $(grep -c 'has no method' "$T/holdCallT.n")" "0 1 0 0"
_hcNo="a call to a name with nothing to call -- not a rule, an action or a method (defined nowhere, or bound to a fresh local when its body was built)"
_ofeq "holdCallT rows 1, 2: *hH(7) runs what hH holds now, hA and after the move hB, in the same marked body" "$(_hcOf holdCallT R1 new)" "ran hA 7|ran hB 7|"
_ofeq "holdCallT row 3: bare hH(7) is refused by name on the new road, before and after the move" "$(_hcOf holdCallT R3 new)" "REFUSED hH -- $_hcNo|REFUSED hH -- $_hcNo|"
_ofeq "holdCallT row 4: *hE(7), a holder that holds nothing, is refused (the short form; it was exit 139)" "$(_hcOf holdCallT R4 new)" "REFUSED call -- a call with no target -- its target yields nothing to call|"
_ofeq "holdCallT row 4, the old road quotes the call" "$(_hcOf holdCallT R4 old)" 'REFUSED `*hE(Token)` -- a call with no target -- its target yields nothing to call|'
_ofeq "holdCallT row 5: a local holder on a plain field is refused by that field's name" "$(_hcOf holdCallT R5 new)" "REFUSED hPlain -- $_hcNo|"
_ofeq "holdCallT row 6: a local holder moved inside one body / *argument(7) / argument(7)" "$(_hcOf holdCallT R6L new) / $(_hcOf holdCallT R6A new) / $(_hcOf holdCallT R6B new)" 'ran hA 7|ran hB 8| / REFUSED argument -- `*argument` -- argument is a binding and bare argument reads it; a star needs it bound to a holder| / ran hA 7|'
_ofeq "holdCallT row 7: showFinish's own line, *sfShow(*sfF) in an if arm, runs both times (the 7c door) / *hH() with nothing handed" "$(_hcOf holdCallT R7 new) / $(_hcOf holdCallT R9 new)" "ran hShow hPlain|ran hShow hPlain| / ran hB argument|"
for _hc in R1 R3 R5 R6L R6B R7 R9; do [ "$(_hcOf holdCallT $_hc old)" = "$(_hcOf holdCallT $_hc new)" ] || echo -n "$_hc "; done > "$T/hc.dis"
_ofeq "holdCallT the two roads say the same lines in R1 R3 R5 R6L R6B R7 R9 (cases that differ; R4 and R6A are pinned each above: the old road also quotes the call)" "$(cat "$T/hc.dis")" ""
_hcRun holdCallJitT
_ofeq "holdCallJitT kantJit on: exit / sentinel / stderr = holdCallT's, line numbers apart" "$_hcx $(grep -c '^HOLDCALLT SENTINEL' "$T/holdCallJitT.n") $(cmp -s "$T/holdCallT.n" "$T/holdCallJitT.n" && echo same || echo differs)" "0 1 same"
_ofeq "emptyCallT the whole file compiled = its twin (stdout a OLD to END)" "$(_kjv "$T/ec.o" 'EC a OLD' 'EC END' | cksum)" "$(_kjv "$T/ect.o" 'EC a OLD' 'EC END' | cksum)"
_ofeq "emptyCallT f: an empty subscript refuses by name on the new road, in an action and in a top-level text; the old road fails the action's build by name (refusals of ea / processCode oF)" "$(grep -c '^REFUSED ea -- an empty subscript' "$T/ec.e") $(grep -c '^ERROR processCode: oF parse failed' "$T/ec.e")" "2 1"
_ofeq "emptyCallT i (measured, not ruled): inside fi, @.taG then this.taG, called fi() fi(ex) box.fi() box.fi(ex): old road / new road" "$(_ecr 'i OLD' 'i NEW')/$(_ecr 'i NEW' 'i END')" "fi |this |ex |this |fi |this |ex |this |/fi |this |ex |this |fi |this |ex |this |"

#  ⚑ ruleReturnT / ruleReturnOpT -- SEQ 411 R0 (Tony, 2026-10-23): A RULE'S CODE RETURNS ITS LABEL, NOT THE LABEL'S
#  CONTENTS. tester's xpListTest shape: the code makes the label it fired on hold the chain it built and ends
#  `return *argument;`. Road i (fired on a label, InvokeD's attribute) and road ii (called from the command line) both
#  hand back the chain today: aCTionBlocK's foot unwraps the returned label one level. BORN RED on RR-1, RR-2, RR-2S and
#  ruleReturnOpT (today 139: testOP is handed null). RR-IN and RR-0 are today's values and must not move.
_rrb () { sed -n "/^$2 BEGIN/,/^$2 END/p" "$1" | sed -e '1d' -e '$d' -e 's/^[[:space:]]*//' -e 's/[[:space:]]*$//' | awk 'NF'; }
run1 ruleReturnT "$T/rr";   check "ruleReturnT runs" 0 $?
sentinel "ruleReturnT sentinel" "$T/rr" "RULERETURN SENTINEL"
kindRow "ruleReturnT RR-IN inside the code, before the return, the label holds the chain" "$(_rrb "$T/rr" RR-IN | head -1)" "xpListTest=instruct"
fdRow "ruleReturnT RR-1 road i: InvokeD's held entry is the label holding the chain" "$(_rrb "$T/rr" RR-1 | sed -n 3p)" "instruct" "xpListTest=instruct"
fdRow "ruleReturnT RR-2 road ii: the command-line call's return is the label" "$(_rrb "$T/rr" RR-2 | head -1)" "ret=instruct" "ret=xpListTest"
fdRow "ruleReturnT RR-2S road ii: * of the return is the label holding the chain" "$(_rrb "$T/rr" RR-2S | head -1)" "instruct" "xpListTest=instruct"
kindRow "ruleReturnT RR-0 control: an action's return of a holder, and of a field (must not move)" "$(_rrb "$T/rr" RR-0 | head -1) $(_rrb "$T/rr" RR-0P | head -1)" "v=rrLeaf w=rrLeaf"
perl -e 'alarm 10; exec @ARGV' "$B" "$(ip ruleReturnOpT)" > "$T/rro" 2>&1; _rrx=$?
#  RR-2T re-pinned 0 5 -> 0 3 (SEQ 414 R3): 2 - 3 + 4 folds left to 3; the 5 pinned at SEQ 411 R0 was testOP's swapped
#  operands, cured by Tony's testOP / opCallTest order fix (2026-10-24).
fdRow "ruleReturnOpT RR-2T road ii: testOP(**ret) runs the chain -- exit, value" "$_rrx $(awk '$1=="RR-2T" && $2=="value" {print $3; exit}' "$T/rro")" "139 " "0 3"

#  ⚑ fireSeatT -- REJOINED 2026-11-11 (SEQ 613 R4, Tony): the witness for "a coded rule's action fires ONCE, at one seat,
#  AFTER its terms attach, on both roads", three fill shapes, six rules. Built red before the buy (2026-09-19) and never
#  wired when the buy landed; no other row counts the seat per coded rule. PINNED AT TODAY'S VALUES. FS-4's LEN reads 0 on
#  BOTH roads where the fixture's header predicted 3: pinned as measured, not blessed (entries.listLengtH inside the code).
_fsR="fsOldRule fsNewRule fsFieldOld fsFieldNew fsArrayOld fsArrayNew"
run1 fireSeatT "$T/fst";   check "fireSeatT runs" 0 $?
sentinel "fireSeatT sentinel" "$T/fst" "FIRESEAT SENTINEL"
_fsA=""; _fsO=""; for _r in $_fsR; do
    _fsA="$_fsA$(grep -c "ACTFIRE fireLabelMethod $_r\$" "$T/fst") "
    _fl=$(grep -n "attachLabel .*pRule=$_r\$" "$T/fst" | head -1 | cut -d: -f1); _al=$(grep -n "ACTFIRE fireLabelMethod $_r\$" "$T/fst" | head -1 | cut -d: -f1)
    if [ -n "$_fl" ] && [ -n "$_al" ] && [ "$_fl" -lt "$_al" ]; then _fsO="${_fsO}1 "; else _fsO="${_fsO}0 "; fi
done
_ofeq "fireSeatT FS-1 the seat fires each coded rule once (old, new x 3 shapes)" "$_fsA" "1 1 1 1 1 1 "
_ofeq "fireSeatT FS-2 each body runs once" "$(for _m in FSOLD FSNEW FSFLDO FSFLDN FSARRO FSARRN; do printf '%s ' "$(grep -c "^$_m-MARK action entered" "$T/fst")"; done)" "1 1 1 1 1 1 "
_ofeq "fireSeatT FS-3 a term attaches before the seat fires, every rule" "$_fsO" "1 1 1 1 1 1 "
_ofeq "fireSeatT FS-4 the values read inside the code, old then new (LEN 0 as measured; DATA the non-zero sibling)" "$(grep -E '^FS(OLD|NEW)-LEN|^FSFLD[ON]-DATA' "$T/fst" | sed 's/ *$//' | tr '\n' ' ')" "FSOLD-LEN 0 FSNEW-LEN 0 FSFLDO-DATA 6 FSFLDN-DATA 6 "

#  ⚑ xpLocT -- F-129's fleet row (SEQ 394 R0, Tony): a bare-name statement in an action body crashes aCTionXpress on its
#  SECOND run; under `jitter;` the net's refused compile walk (-8, xLoc has no writer) is the first. PINNED AT TODAY'S VALUE
#  (139) under a 10 s alarm; intended = the interpreted twin (exit 0, XP after two). No cure yet (F-129 open).
perl -e 'alarm 10; exec @ARGV' "$B" "$(ip xpLocT)" > "$T/xpl" 2>&1; _xplx=$?
kindRow "xpLocT jitted run's exit -- F-129, pinned at today's 139 (intended 0 = the twin)" "$_xplx" "139"
sed '/^jitter;$/d' "$(ip xpLocT)" > "$T/xplI.src"; "$CB" "$T/xplI.src" > "$T/xplI" 2>&1; check "xpLocT interpreted twin runs" 0 $?
sentinel "xpLocT interpreted twin sentinel" "$T/xplI" "XPLOCT SENTINEL"
kindRow "xpLocT the interpreted twin: XP after two printed (the intended value)" "$(grep -c '^XP after two' "$T/xplI")" "1"

#  ⚑ jitArgListT -- SEQ 392 R1 (Tony, 2026-10-21): testARG's shape. A compiled `print argument` whose argument carries a
#  list at build: before the cure jitEmitBareRead's list arm degraded to NOTHING and the part was dropped. Intended = the
#  interpreted twin (the file with `jitter;` deleted). BORN RED 2026-10-21 on the branch point (three empty calls).
run1 jitArgListT "$T/jal";   check "jitArgListT runs" 0 $?
sentinel "jitArgListT sentinel" "$T/jal" "JITARGLIST SENTINEL"
sed '/^jitter;$/d' "$(ip jitArgListT)" > "$T/jalI.src"; "$CB" "$T/jalI.src" > "$T/jalI" 2>&1; check "jitArgListT interpreted twin runs" 0 $?
sentinel "jitArgListT interpreted twin sentinel" "$T/jalI" "JITARGLIST SENTINEL"
kindRow "jitArgListT the interpreted twin: three calls (the intended values)" "$(_jt "$T/jalI" AL)" "hasGroup 35 57"
kindRow "jitArgListT jitted = the twin (born red 2026-10-21)" "$(_jt "$T/jal" AL)" "hasGroup 35 57"

#  ⚑ jitterDatAT -- docket item 1 (SEQ 387), R0 (2026-10-20): THE datA MISREAD. A compiled `x.datA != 0` (or the bare
#  `datA != 0` of generateParse's data exit) compares against tempField AS IT STOOD AT BUILD: runAccCompare's copy-out
#  (GroupActions.rtn:1065) hands the compare an acRun copy with no jit value, and jitSeedOperands bakes a load of its
#  count. The top-level `zz = 5 - 2;` / `zz = 3 - 3;` set that history. PINNED AT TODAY'S VALUES; each label carries the
#  intended value, which is the interpreted twin's (the file with `jitter;` deleted). jit-datA-carry cured DA-1, DA-2, DA-F, DA-3;
#  DA-Y (the dot's product stored for the sum) is pinned, not cured.
_da () { grep -c "^$2 ARM" "$1"; }
run1 jitterDatAT "$T/jda";   check "jitterDatAT runs" 0 $?
sentinel "jitterDatAT sentinel" "$T/jda" "JITTERDATA SENTINEL"
sed '/^jitter;$/d' "$(ip jitterDatAT)" > "$T/jdaI.src"; "$CB" "$T/jdaI.src" > "$T/jdaI" 2>&1; check "jitterDatAT interpreted twin runs" 0 $?
sentinel "jitterDatAT interpreted twin sentinel" "$T/jdaI" "JITTERDATA SENTINEL"
kindRow "jitterDatAT the interpreted twin: DA-1 DA-2 DA-C DA-F DA-3 arms taken, DA-Y yy (the intended values)" "$(_da "$T/jdaI" DA-1) $(_da "$T/jdaI" DA-2) $(_da "$T/jdaI" DA-C) $(_da "$T/jdaI" DA-F) $(_da "$T/jdaI" DA-3) $(_jt "$T/jdaI" 'DA-Y yy')" "0 0 1 0 1 1"
kindRow "jitterDatAT DA-C kop.datA != 0 jitted, kop has data: arm taken = the twin" "$(_da "$T/jda" DA-C)" "1"
kindRow "jitterDatAT DA-1 kres.datA != 0 jitted, tempField 3 at build: arm not taken = the twin (born red 2026-10-20, green since jit-datA-carry)" "$(_da "$T/jda" DA-1)" "0"
kindRow "jitterDatAT DA-2 bare datA != 0 on argument kres jitted (generateParse's data exit): arm not taken = the twin (born red 2026-10-20, green since jit-datA-carry)" "$(_da "$T/jda" DA-2)" "0"
kindRow "jitterDatAT DA-F kres.datA + 0 != 0 jitted (runAccFold's copy-out): arm not taken = the twin (born red 2026-10-20, green since jit-datA-carry)" "$(_da "$T/jda" DA-F)" "0"
kindRow "jitterDatAT DA-Y yy = kres.datA + 1 jitted = the twin (re-pinned SEQ 423: the node arm takes the shared slot only from its own producer, so the sum is stored, not the dot's product)" "$(_jt "$T/jda" 'DA-Y yy')" "1"
kindRow "jitterDatAT DA-3 compiled at tempField 0, called before and after kres = 5: one arm taken, the second call = the twin (born red 2026-10-20, green since jit-datA-carry)" "$(_da "$T/jda" DA-3)" "1"
kindRow "jitterDatAT DA-3 ran twice, both ends" "$(grep -c '^DA-3 end' "$T/jda")" "2"
kindRow "jitterDatAT witness: dA3 built once, called twice (every row is compiled)" "$(grep -c '^=== jitter: dA3 built 1 called 2 ===' "$T/jda")" "1"
kindRow "jitterDatAT witness: dA1 dA2 dAc dAf dAy each built once" "$(grep -c '^=== jitter: dA[12cfy] built 1 called 1 ===' "$T/jda")" "5"

#  ⚑ jitterKindT -- docket item 3 (2026-10-20), R0: AN EMITTER'S CHOICE OF A VALUE'S KIND IS A RUN-TIME FACT. The two
#  shapes generateParse builds CodE from, compiled by the jitter and read back at top level (interpreted on both roads):
#  print "abc" into a buffer, and x = a buffer. PINNED AT TODAY'S VALUES, intended = the interpreted twin (the file with
#  `jitter;` deleted), asserted by its own row. Born red; jit-kind-handover cured JK-1 and JK-2 (the jitted number JK-2
#  stored moved run to run, so its born-red row pinned the shape, H3).
_jk () { sed -n "s/^$2 [a-zA-Z]* \[ *\(.*[^ ]\) *\].*/\1/p" "$1"; }
run1 jitterKindT "$T/jkd";   check "jitterKindT runs" 0 $?
sentinel "jitterKindT sentinel" "$T/jkd" "JITTERKIND SENTINEL"
sed '/^jitter;$/d' "$(ip jitterKindT)" > "$T/jkdI.src"; "$CB" "$T/jkdI.src" > "$T/jkdI" 2>&1; check "jitterKindT interpreted twin runs" 0 $?
sentinel "jitterKindT interpreted twin sentinel" "$T/jkdI" "JITTERKIND SENTINEL"
kindRow "jitterKindT the interpreted twin: JK-1 JK-2 JK-I (the intended values)" "$(_jk "$T/jkdI" JK-1) $(_jk "$T/jkdI" JK-2) $(_jk "$T/jkdI" JK-I)" "abc xyz xyz"
kindRow "jitterKindT JK-1 print \"abc\" into a buffer, jitted = the twin (born red 2026-10-20, green since jit-kind-handover: the statement hands over)" "$(_jk "$T/jkd" JK-1)" "abc"
kindRow "jitterKindT JK-2 x = buf, jitted = the twin (born red 2026-10-20, green since jit-kind-handover: the statement hands over)" "$(_jk "$T/jkd" JK-2)" "xyz"
kindRow "jitterKindT JK-I the copied buffer is untouched = the twin" "$(_jk "$T/jkd" JK-I)" "xyz"
kindRow "jitterKindT witness: jkFill and jkCopy each built once" "$(grep -c '^=== jitter: jk\(Fill\|Copy\) built 1 called 1 ===' "$T/jkd")" "2"

#  ⚑ jitCompileOnceT -- SEQ 385 R1 (Tony, 2026-10-19): COMPILE ONCE. A compiled action is reused, never rebuilt, so a
#  later testing(), jitRefire or forced compile answers from the cache. BORN RED 2026-10-19 on trunk: coF's second compile
#  (a callee of coDrive2) is refused by the JIT as a duplicate symbol, and a second testing(coDrive1) routes to
#  jitRunIfTest because the first parse consumed isCoded. Intended values are the interpreted twins (CO-I).
_co () { sed -n "s/^$2 .*\[ *\([^] ]*\) *\].*/\1/p" "$1"; }
run1 jitCompileOnceT "$T/jco";   check "jitCompileOnceT runs" 0 $?
sentinel "jitCompileOnceT sentinel" "$T/jco" "JITCOMPILEONCE SENTINEL"
kindRow "jitCompileOnceT CO-1 first compile: coF(4)" "$(_co "$T/jco" CO-1)" "10"
kindRow "jitCompileOnceT CO-2 coF's second compile (callee of coDrive2): coF(3) = CO-I (born red 2026-10-19)" "$(_co "$T/jco" CO-2)" "6"
kindRow "jitCompileOnceT CO-3 coDrive1's second testing(): coF(4) = CO-I (born red 2026-10-19)" "$(_co "$T/jco" CO-3)" "10"
kindRow "jitCompileOnceT CO-4 jitRefire after the second compile: coF(4)" "$(_co "$T/jco" CO-4)" "10"
kindRow "jitCompileOnceT CO-I interpreted twins: coF(4) coF(3)" "$(sed -n 's/^CO-I .*coF(4) = \[ *\([^] ]*\) *\] coF(3) = \[ *\([^] ]*\) *\].*/\1 \2/p' "$T/jco")" "10 6"
kindRow "jitCompileOnceT no duplicate-symbol refusal (born red 2026-10-19)" "$(grep -c 'duplicate definition of symbol' "$T/jco")" "0"
kindRow "jitCompileOnceT compile counts as printed: two modules built, the third testing() reuses (born red 2026-10-19)" "$(sed -n 's/^=== jitCompile count = \([0-9]*\) ===/\1/p' "$T/jco" | tr '\n' ' ' | sed 's/ $//')" "1 2 2"
kindRow "jitCompileOnceT the reuse lines: coF as a callee, coDrive1 as a driver (born red 2026-10-19)" "$(grep -c '^=== jitRunAction: callee coF REUSED as jit_coF ===' "$T/jco") $(grep -c '^=== jitRunAction: coDrive1 REUSED as jit_coDrive1 ===' "$T/jco")" "1 1"
kindRow "jitCompileOnceT IR: jit_coF defined once, declared once (born red 2026-10-19)" "$(INCANT_JIT_DUMP=1 "$CB" "$(ip jitCompileOnceT)" 2>&1 | grep -c '^define i32 @jit_coF(') $(INCANT_JIT_DUMP=1 "$CB" "$(ip jitCompileOnceT)" 2>&1 | grep -c '^declare i32 @jit_coF(')" "1 1"

#  ⚑ jitCmpOperandT / jitCmpOperandAT -- SEQ 376 (Tony, R1 a / R2): A COMPARE'S RESULT IS ITS OWN SSA VALUE, never its
#  operand's jitData. Measured 2026-10-17: a plain field compared twice is fine (each occurrence is its own node); an
#  inlined callee's `argument` is ONE node (the caller's operand), so the first compare's i1 rode on it and the second
#  compare aborted the build (icmp i1 vs i32, exit 134). BORN RED: the AT rows. R0's measurement is CMI: an inlined
#  callee's argument reads the caller's RUN-TIME value (7; the build saw 3). CMS is context, a disagreement that is not
#  this stroke's: `cmB = cmA < 0` stores the i1 into cmB's count jitted (0), interpreted cmB is data-less (its tag).
run1 jitCmpOperandT "$T/jcmp";   check "jitCmpOperandT runs" 0 $?
sentinel "jitCmpOperandT sentinel" "$T/jcmp" "JITCMPOPERAND SENTINEL"
_cm () { sed -n "s/^CM $1 *twice *\([^ ]*\) \/ \([^ ]*\) *store *\([^ ]*\) \/ \([^ ]*\) *inl *\([^ ]*\) \/ \([^ ]*\) *\$/\1 \2 \3 \4 \5 \6/p" "$T/jcmp"; }
kindRow "jitCmpOperandT CMT a field compared twice, jitted = interpreted" "$(_cm jitted | cut -d' ' -f1-2)" "$(_cm interpreted | cut -d' ' -f1-2)"
kindRow "jitCmpOperandT CMT interpreted (neither compare true)" "$(_cm interpreted | cut -d' ' -f1-2)" "5 5"
kindRow "jitCmpOperandT CMI an inlined callee's argument reads the caller's run-time value (R0), jitted" "$(_cm jitted | cut -d' ' -f5-6)" "7 7"
kindRow "jitCmpOperandT CMI interpreted" "$(_cm interpreted | cut -d' ' -f5-6)" "7 7"
kindRow "jitCmpOperandT CMS jitted  # context: the i1 stored into cmB's count" "$(_cm jitted | cut -d' ' -f3-4)" "0 3"
kindRow "jitCmpOperandT CMS interpreted  # context: cmB data-less, its tag" "$(_cm interpreted | cut -d' ' -f3-4)" "cmB 3"
run1 jitCmpOperandAT "$T/jcma";   check "jitCmpOperandAT runs  (born red 2026-10-17 exit 134, icmp i1 vs i32; green since SEQ 377)" 0 $?
sentinel "jitCmpOperandAT sentinel" "$T/jcma" "JITCMPOPERANDA SENTINEL"
_ca () { grep "^CA $1 " "$T/jcma" | sed "s/^CA $1 *//" | tr -d ' '; }
kindRow "jitCmpOperandAT CA interpreted" "$(_ca interpreted)" "5/5/7/7"
kindRow "jitCmpOperandAT CA jitted = interpreted (born red 2026-10-17, green since SEQ 377)" "$(_ca jitted)" "5/5/7/7"
_cair="$(INCANT_JIT_DUMP=1 "$CB" "$(ip jitCmpOperandAT)" 2>&1)"
kindRow "jitCmpOperandAT IR: the second compare reads an i32, not the first compare's i1 (born red 2026-10-17, green since SEQ 377)" "$(echo "$_cair" | grep -c 'icmp eq i32 %')" "1"
kindRow "jitCmpOperandAT IR: no i1 stored where the argument is read" "$(echo "$_cair" | grep -c 'store i1')" "0"

#  ⚑ jitArithOperandT -- SEQ 377 R1 (Tony): SEQ 376 R2 covers jitEmitBinary and unary negate. BORN RED 2026-10-17: an
#  inlined callee's `argument - 1` left its sub on the caller's operand node, so the next read of argument read 6; `-argument`
#  likewise (jitted 6/6/-6/-6/-6). AO-X reads the binary's RETURNED node (R2's witness for the own-node half).
run1 jitArithOperandT "$T/jao";   check "jitArithOperandT runs" 0 $?
sentinel "jitArithOperandT sentinel" "$T/jao" "JITARITHOPERAND SENTINEL"
_ao () { grep "^AO $1 " "$T/jao" | sed "s/^AO $1 *//" | tr -d ' '; }
kindRow "jitArithOperandT AO interpreted" "$(_ao interpreted)" "6/7/-7/7/7"
kindRow "jitArithOperandT AO jitted = interpreted (born red 2026-10-17, green since SEQ 377)" "$(_ao jitted)" "6/7/-7/7/7"
kindRow "jitArithOperandT AO-X jitted, the binary's returned node (own-node witness)" "$(_ao jitted | cut -d/ -f1)" "6"

#  ⚑ jitSelfCallValT -- SEQ 378 R1 (Tony): a jitted self-call's value is %selfcall, never the action node's own count.
#  Each level returns inner + 1; the argument is still baked (SEQ 376 R1c), so the guard (cap 5) ends it: jitted top =
#  100 + 5 = 105, tripped at depth 6. Interpreted twin (same process, after): 103, never tripped, depth 4 -- the control.
#  BORN RED 2026-10-17: jitted top empty, kind 14. vcTop then started at -9, a TOKEN-kind field the jitted `=` never re-kinds
#  (seal 171); corrected to 999 on jit-selfcall, where the engine before the cure reads 0 -- the vcF node's own count.
run1 jitSelfCallValT "$T/jvc";   check "jitSelfCallValT runs" 0 $?
sentinel "jitSelfCallValT sentinel" "$T/jvc" "JITSELFCALLVAL SENTINEL"
_vc () { sed -n "s/^VC $1 *top *\([^ ]*\) *kind *\([0-9]*\) *tripped *\([0-9]*\) *depth *\([0-9]*\) *\$/\1 \2 \3 \4/p" "$T/jvc"; }
kindRow "jitSelfCallValT VC interpreted: top, kind, tripped, depth (the control)" "$(_vc interpreted)" "103 5 0 4"
kindRow "jitSelfCallValT VC jitted = VC interpreted: top, kind, tripped, depth (born red 2026-10-18, green since SEQ 381: the argument slot)" "$(_vc jitted)" "103 5 0 4"

#  ⚑ jitArgChainT -- SEQ 380 R1 (Tony): THE CHAIN RULE. acF is self-recursive (its own function); acH is inlined into it,
#  and its operand is acF's own argument, so acH must read THIS activation's value: acF(3) = 103 + 102 + 101 = 306, depth 4.
#  BORN RED 2026-10-18: every argument read folds to the emit-time literal 3 -- 5143 (-7 + 50 x 103), tripped at 51.
run1 jitArgChainT "$T/jac";   check "jitArgChainT runs" 0 $?
sentinel "jitArgChainT sentinel" "$T/jac" "JITARGCHAIN SENTINEL"
_ac () { sed -n "s/^AC $1 *top *\([^ ]*\) *kind *\([0-9]*\) *tripped *\([0-9]*\) *depth *\([0-9]*\) *\$/\1 \2 \3 \4/p" "$T/jac"; }
kindRow "jitArgChainT AC interpreted: top, kind, tripped, depth (the control)" "$(_ac interpreted)" "306 5 0 4"
kindRow "jitArgChainT AC jitted = AC interpreted (born red 2026-10-18, green since SEQ 381: the argument slot)" "$(_ac jitted)" "306 5 0 4"
kindRow "jitArgChainT acF is its own function, acH is inlined (one restart, one callee)" "$(grep -c '^=== jitRunAction: 1 restart(s), 1 callee function(s) ===' "$T/jac")" "1"
kindRow "jitArgChainT degrade count" "$(sed -n 's/^=== jitDegrade count = \([0-9]*\) ===/\1/p' "$T/jac")" "0"

#  ⚑ jitArgNumberT -- SEQ 381 R2 (Tony): a NUMBER argument to a separately built function. The argument slot (SEQ 380) is
#  i32 only, so nmF's reads follow the emit-time literal 3.5 and the guard ends the recursion. Pinned at today's value;
#  intended = the interpreted twin, 9 5 0 4 since SEQ 417 (was 10 5 0 5; not 7.5: r is count-kind and rounds -- see the fixture's dead region).
run1 jitArgNumberT "$T/jan";   check "jitArgNumberT runs" 0 $?
sentinel "jitArgNumberT sentinel" "$T/jan" "JITARGNUMBER SENTINEL"
_nm () { sed -n "s/^NM $1 *top *\([^ ]*\) *kind *\([0-9]*\) *tripped *\([0-9]*\) *depth *\([0-9]*\) *\$/\1 \2 \3 \4/p" "$T/jan"; }
#  NM interpreted re-pinned 10 5 0 5 -> 9 5 0 4 (SEQ 417): nmF(0.5) now meets argument < 1, so the recursion stops at
#  depth 4; r is count-kind and rounds at each step: 0, 2 (0+1.5), 5 (2+2.5), 9 (5+3.5).
kindRow "jitArgNumberT NM interpreted: top, kind, tripped, depth (the control)" "$(_nm interpreted)" "9 5 0 4"
kindRow "jitArgNumberT NM jitted  # intended: 9 5 0 4 (= interpreted) -- a number argument keeps the old road (SEQ 380 limit; parked, SEQ 382 R0)" "$(_nm jitted)" "193 5 1 51"
kindRow "jitArgNumberT degrade count" "$(sed -n 's/^=== jitDegrade count = \([0-9]*\) ===/\1/p' "$T/jan")" "0"

#  ⚑ halfLessT -- SEQ 382 R1 (Tony, 2026-10-19): INTERPRETED, `0.5 < 1` reads false (intended true), on BOTH parse roads.
#  hlOld is parsed on the old road (called before parser(Start)), hlNew on the new road (first called after it); the
#  generation-trace row says the second line really is the new road. Cured SEQ 417 (compareValues) -- fixit
#  halfLessFalse (owner Clod; retired by mapping onto these rows, SEQ 417). Columns: 0.5<1 (the subject), 1<2 (true control), 1<0.5 (false control,
#  paired with the true one), 1.5<2 (a second fractional left operand, also false today).
run1 halfLessT "$T/hl";   check "halfLessT runs" 0 $?
sentinel "halfLessT sentinel" "$T/hl" "HALFLESS SENTINEL"
kindRow "halfLessT parser(Start) ran between the two lines (the second line is the new road)" "$(grep -c '^setParse ended and that ends compileRules' "$T/hl")" "1"
_hl () { sed -n "s/^.*HL $1 *0\.5<1 *\([0-9]*\) *1<2 *\([0-9]*\) *1<0\.5 *\([0-9]*\) *1\.5<2 *\([0-9]*\) *\$/\1 \2 \3 \4/p" "$T/hl"; }
#  HL rows re-pinned 0 1 0 0 -> 1 1 0 1 (SEQ 417): 0.5 < 1 and 1.5 < 2 now compare the values -- compareValues' number arm
#  was (int)(a - b). The intended value since 2026-10-19; halfLessFalse retires by mapping onto these two rows.
kindRow "halfLessT HL old road: 0.5<1, 1<2, 1<0.5, 1.5<2" "$(_hl old)" "1 1 0 1"
kindRow "halfLessT HL new road: 0.5<1, 1<2, 1<0.5, 1.5<2" "$(_hl new)" "1 1 0 1"

#  ⚑ numCompareT -- SEQ 417 R0 (Tony, 2026-10-25): A NUMBER COMPARE COMPARES THE VALUES. Ten compares (<, >, ==, <=, >=, !=
#  on numbers less than 1 apart; 1<1.5, 1<1.4, 1>=1.4 with the count on the left; 1<2 as the control), jitted then
#  interpreted. The jitted road compares doubles and reads the truth. BORN RED on the interpreted half: compareValues'
#  number arm was (int)(a - b), and its count arm read a right-hand number through getCount's half-up round.
run1 numCompareT "$T/nct";   check "numCompareT runs" 0 $?
sentinel "numCompareT sentinel" "$T/nct" "NUMCOMPARE SENTINEL"
_nct () { sed -n "s/^NC $1 *//p" "$T/nct" | sed 's/ *$//'; }
kindRow "numCompareT NC jitted: 0.5<1 2.5>2 0.5==1 1.4<=1 0.6>=1 0.5!=1 1<1.5 1<1.4 1>=1.4 1<2" "$(_nct jitted)" "1 1 0 0 0 1 1 1 0 1"
fdRow "numCompareT NC interpreted = the jitted truth" "$(_nct interpreted)" "0 0 1 1 1 0 1 0 1 1" "1 1 0 0 0 1 1 1 0 1"
kindRow "numCompareT degrade count" "$(sed -n 's/^=== jitDegrade count = \([0-9]*\) ===/\1/p' "$T/nct")" "0"

#  ⚑ SEQ 384 R1 (Tony, 2026-10-19): COMPILING HAS NO SIDE EFFECTS -- four fixtures, BORN RED on trunk, committed before
#  the cure (branch jit-no-side-effects, green since). Each jitted body against its interpreted twin; nothing runs at build time.
#  jitSinkFireT -- a cerr in a jitted body prints once per FIRE (refireSkipsDegraded's repro). Today: once, at build, "0".
run1 jitSinkFireT "$T/jsf";   check "jitSinkFireT runs" 0 $?
sentinel "jitSinkFireT sentinel" "$T/jsf" "JITSINKFIRE SENTINEL"
kindRow "jitSinkFireT SFI interpreted twin: the values each call printed (the control)" "$(sed -n 's/^SFI fired *\([0-9]*\) *$/\1/p' "$T/jsf" | xargs)" "1 2"
kindRow "jitSinkFireT SFJ jitted, fired twice: the values each fire printed = SFI (born red 2026-10-19, green since SEQ 384)" "$(sed -n 's/^SFJ fired *\([0-9]*\) *$/\1/p' "$T/jsf" | xargs)" "1 2"
#  jitIfNoValueT -- an IF whose condition is a command (no value) runs once per fire. stdout only (the dump and the
#  markers are both stdout, so their order is the run's). Each segment's dump count: build+fire 1, fire 2, int 1, int 2.
run2 jitIfNoValueT "$T/jiv.o" "$T/jiv.e"; check "jitIfNoValueT runs" 0 $?
sentinel "jitIfNoValueT sentinel" "$T/jiv.e" "JITIFNOVALUE SENTINEL"
_ivseg () { awk '/^IV /{if (s) printf "%d ", c; s=1; c=0; next} /ivDump  /{c++} END{printf "%d\n", c}' "$T/jiv.o" | awk '{print $1, $2, $3, $4}'; }
kindRow "jitIfNoValueT dumps per segment: jit fire 1, jit fire 2 | int 1, int 2 (born red 2026-10-19 at 2 1 1 1, green since SEQ 384)" "$(_ivseg)" "1 1 1 1"
kindRow "jitIfNoValueT the IF's arm ran once per fire and per call: n after each" "$(sed -n 's/^IV after .* n *\([0-9]*\) *$/\1/p' "$T/jiv.o" | xargs)" "1 2 1 2"
#  jitStopT / jitStopIT -- stop() in a jitted body ends the run AT RUN TIME. Today it runs at build: "SPJ ran n 0".
#  The SPJ / SPI line is each file's sentinel: stop() in the body ends the process, so nothing can follow it.
run1 jitStopT "$T/jsp";   check "jitStopT runs" 0 $?
run1 jitStopIT "$T/jspi"; check "jitStopIT runs" 0 $?
kindRow "jitStopIT SPI interpreted: the body ran, then stop() ended the run (the control)" "$(sed -n 's/^SPI ran n *\([0-9]*\) *$/\1/p' "$T/jspi") $(grep -c '^SP AFTER' "$T/jspi")" "1 0"
kindRow "jitStopT SPJ jitted: the FIRE ran the body, then stop() ended the run = SPI (born red 2026-10-19, green since SEQ 384)" "$(sed -n 's/^SPJ ran n *\([0-9]*\) *$/\1/p' "$T/jsp") $(grep -c '^SP AFTER' "$T/jsp")" "1 0"
#  jitNestTestT -- testing() inside a jitted body compiles AT RUN TIME, no nested build. Today: exit 139 (cluster F).
run1 jitNestTestT "$T/jnt";   check "jitNestTestT runs (born red 2026-10-19 at 139, green since SEQ 384)" 0 $?
sentinel "jitNestTestT sentinel" "$T/jnt" "JITNESTTEST SENTINEL"
kindRow "jitNestTestT interpreted twin: n m (the control)" "$(sed -n 's/^NT interpreted after call n *\([0-9]*\) *m *\([0-9]*\) *$/\1 \2/p' "$T/jnt")" "1 10"
kindRow "jitNestTestT jitted: n m = the twin (born red 2026-10-19, green since SEQ 384)" "$(sed -n 's/^NT jitted after fire n *\([0-9]*\) *m *\([0-9]*\) *$/\1 \2/p' "$T/jnt")" "1 10"
kindRow "jitNestTestT the line before the inner compile is the outer FIRE's (n 1), not its build's -- no nested build" "$(grep -B1 '^=== jitRunAction: entering on ntInner' "$T/jnt" | head -1 | sed -n 's/^NT outer fire n *\([0-9]*\) *$/\1/p')" "1"

#  ⚑ opEqFoldT / jitOpEqFoldT -- SEQ 367 R0-R1 (Tony, 2026-10-16): THE op= FOLD ODDITIES, PINNED AT TODAY'S VALUES, NOT
#  CURED (fixit incant/fixits/opEqFoldsMidRun, owner Clod, latent). A compound assignment folds MID-RUN as an arithmetic
#  step instead of splitting at the assignment tier. Each row is green today and goes red only if something moves; the
#  intended value is in its label: refused by name ("the left of <op> is a value, not a field"), operands unchanged.
#  `a + b += 1` alone is VT-8 (interpreted) and JVT-8 (jitted) above -- not duplicated.
run1 opEqFoldT "$T/oef";   check "opEqFoldT runs" 0 $?
sentinel "opEqFoldT sentinel" "$T/oef" "OPEQFOLD SENTINEL"
kindRow "opEqFoldT OF-1 a < b += 1 -> a b  # intended: refused, 10 4" "$(grep '^OF-1 ' "$T/oef" | awk '{print $(NF-2), $NF}')" "10 5"
kindRow "opEqFoldT OF-2 s + t += x -> s t  # intended: refused, ab cd" "$(grep '^OF-2 ' "$T/oef" | awk '{print $(NF-2), $NF}')" "ab cd"
kindRow "opEqFoldT OF-3 r = a < b += 1 -> r (its own tag)  # intended: refused" "$(grep '^OF-3 ' "$T/oef" | awk '{print $NF}')" "ofQ"
kindRow "opEqFoldT OF-4 r = a + b += 1 -> a r  # intended: refused, a 10" "$(grep '^OF-4 ' "$T/oef" | awk '{print $(NF-2), $NF}')" "10 15"
kindRow "opEqFoldT REFUSED lines  # intended: 4" "$(grep -c '^REFUSED' "$T/oef")" "0"
run1 jitOpEqFoldT "$T/joef";   check "jitOpEqFoldT runs" 0 $?
sentinel "jitOpEqFoldT sentinel" "$T/joef" "JITOPEQFOLD SENTINEL"
kindRow "jitOpEqFoldT jitted (not routed to jitRunIfTest)" "$(grep -c '^=== jitRunAction: entering on joAct' "$T/joef")" "1"
kindRow "jitOpEqFoldT JOF-1 a < b += 1 -> a b  # intended: refused, 10 4" "$(grep '^JOF-1 ' "$T/joef" | awk '{print $(NF-2), $NF}')" "10 5"
kindRow "jitOpEqFoldT JOF-2 s + t += x -> s t = ab cd, its intended value (green since jit-kind-handover: a string operand hands the statement over)" "$(grep '^JOF-2 ' "$T/joef" | awk '{print $(NF-2), $NF}')" "ab cd"
kindRow "jitOpEqFoldT JOF-3 r = a < b += 1 -> r  # intended: refused" "$(grep '^JOF-3 ' "$T/joef" | awk '{print $NF}')" "0"
kindRow "jitOpEqFoldT JOF-4 r = a + b += 1 -> a r  # intended: refused, a 10" "$(grep '^JOF-4 ' "$T/joef" | awk '{print $(NF-2), $NF}')" "10 15"
#  RE-PINNED 2026-10-20 (jit-kind-handover) 1 -> 6: the five new are hand-overs of string operands -- JOF-2's `+` and four
#  `joK = joS`-shaped string assigns -- each a correct fallback to run time (docket item 3). The outer `=`'s null still degrades once.
kindRow "jitOpEqFoldT JOF-4 degrade count: the outer = gets a null (1) + five string hand-overs  # intended: 0 for the null" "$(sed -n 's/^=== jitDegrade count = \([0-9]*\) ===/\1/p' "$T/joef")" "6"
#  RE-PINNED 2026-10-16 (SEQ 370 R1) 1 -> 0: JOF-4's fold-step refusal is jit-only (interpreted the step lands on the acRun
#  copy and refuses nothing, opEqFoldT REFUSED 0), and a jit-only refusal now raises nothing -- the statement runs
#  interpreted at run time. JOF-4's values (a 10 r 15) and its degrade (1) do not move.
kindRow "jitOpEqFoldT REFUSED lines (= opEqFoldT's 0)  # intended: 4" "$(grep -c '^REFUSED' "$T/joef")" "0"

#  ⚑ flagPlusT / jitFlagPlusT -- F-131 (SEQ 364, Tony, 2026-10-16): opPlusPlus stops reading fLAG. A flagged count ++s like
#  any other count, and a flagged iterator steps. Born red on trunk: `if result.fLAG return 0;` sat in opPlusPlus twice --
#  copy 1 above the iterator arm (so above both jitting gates: it guarded counts on both roads, and at EMIT time on the
#  jit road), copy 2 inside the iterator arm below its jitting gate (interpreted iterators only). Census before the cut:
#  0 flagged hits on either copy across pop.sh and jitLadder; no kant `:. flaG` in the fleet; the engine's own fLAG writers
#  (aCTionIterate's poison, Braced, define attributes, attachLabel) never reached ++. FP-F / JFP-F prove the flag is set.
#  The jit row sets the flag interpreted (jfSet): `:. flaG` in a jitted action refuses (jitSetFlagTemp), so no jit
#  iterator row can be built.
run1 flagPlusT "$T/fpt";   check "flagPlusT runs" 0 $?
sentinel "flagPlusT sentinel" "$T/fpt" "FLAGPLUS SENTINEL"
kindRow "flagPlusT FP-0 control ++y" "$(grep '^FP-0 ' "$T/fpt" | awk '{print $NF}')" "6"
kindRow "flagPlusT FP-F the flag is set" "$(grep '^FP-F ' "$T/fpt" | awk '{print $NF}')" "1"
kindRow "flagPlusT FP-1 x :. flaG; ++x (born red 2026-10-16, green since SEQ 364)" "$(grep '^FP-1 ' "$T/fpt" | awk '{print $NF}')" "6"
kindRow "flagPlusT FP-2 control unflagged walk" "$(grep '^FP-2 ' "$T/fpt" | awk '{print $NF}')" "3"
kindRow "flagPlusT FP-3 flagged iterator walks (born red 2026-10-16, green since SEQ 364)" "$(grep '^FP-3 ' "$T/fpt" | awk '{print $NF}')" "3"
run1 jitFlagPlusT "$T/jfp";   check "jitFlagPlusT runs" 0 $?
sentinel "jitFlagPlusT sentinel" "$T/jfp" "JITFLAGPLUS SENTINEL"
kindRow "jitFlagPlusT jitted (not routed to jitRunIfTest)" "$(grep -c '^=== jitRunAction: entering on jfAct' "$T/jfp")" "1"
kindRow "jitFlagPlusT degrade count" "$(sed -n 's/^=== jitDegrade count = \([0-9]*\) ===/\1/p' "$T/jfp")" "0"
kindRow "jitFlagPlusT JFP-0 control ++y jitted" "$(grep '^JFP-0 ' "$T/jfp" | awk '{print $NF}')" "6"
kindRow "jitFlagPlusT JFP-F the flag is set" "$(grep '^JFP-F ' "$T/jfp" | awk '{print $NF}')" "1"
kindRow "jitFlagPlusT JFP-1 flagged ++x jitted (born red 2026-10-16, green since SEQ 364)" "$(grep '^JFP-1 ' "$T/jfp" | awk '{print $NF}')" "6"

#  ⚑ pass1SeqT -- SEQ 361 R3 (Tony, 2026-10-15): STROKE 4's CERTIFICATE, pre-registered on trunk before S4b. SEQ 358's 21
#  recon inputs verbatim, run under INCANT_ACCUM_TRACE=pa; each prints ACCUM SEQ (accTraceSeq: interpretXPaccum's FIRST pass,
#  the pieces pass 2 reads by position). Compared by TAG -- a name's =value is run-time state, so it is stripped; a Token
#  keeps its literal value; an operator keeps (op). After S4b all 21 identical, the six calls / subscripts (09 10 11 15 16
#  21) included. H7 (S4b): Parens' label dropped -> those six red by value. PC-1..5 are controls by value.
#  envScoped exported inside a subshell, so it ends with the call -- see zeroWidthT's PARSERETURN run (SEQ 380 R0)
( export INCANT_ACCUM_TRACE=pa; run1 pass1SeqT "$T/p1s" );   check "pass1SeqT runs" 0 $?
sentinel "pass1SeqT sentinel" "$T/p1s" "PASS1SEQ SENTINEL"
_p1s () { awk -v m="^PS-$1 " '$0 ~ m {f=1; next} f && /^ACCUM SEQ/ {sub(/^ACCUM SEQ +/,""); o=""; for(i=1;i<=NF;i++){t=$i; if(t !~ /\(op\)$/ && t !~ /^Token=/) sub(/=.*/,"",t); o=o (o==""?"":" ") t}; print o; exit}' "$T/p1s"; }
kindRow "pass1SeqT ACCUM SEQ lines (exactly the 21 pa statements)" "$(grep -c '^ACCUM SEQ' "$T/p1s")" "21"
while IFS='|' read -r _n _want; do
    kindRow "pass1SeqT PS-$_n pass-1 sequence" "$(_p1s $_n)" "$_want"
done <<'P1SEQ'
01|pa =(op) Token=5
02|pa =(op) pb
03|pa =(op) Token=2 *(op) Token=10 +(op) Token=3
04|pa =(op) -(op) pb
05|pa =(op) !(op) pb
06|pa =(op) *(op) ph
07|pa =(op) ++(op) pc
08|pa =(op) --(op) pc
09|pa =(op) pf acPostCall
10|pa =(op) pf acPostCall *(op) Token=2
11|pa =(op) ps acPostSub
12|pa =(op) ph .(op) taG
13|pa =(op) *(op) ph .(op) taG
14|pa =(op) pp .(op) pq .(op) taG
15|pa =(op) pf acPostCall
16|pa =(op) ps acPostSub
17|pa =(op) Token=str +(op) pb
18|pa =(op) pb &&(op) pc ||(op) pd
19|pa =(op) .(op) taG
20|pa =(op) pb <(op) pc
21|pa =(op) -(op) pf acPostCall
P1SEQ
kindRow "pass1SeqT PC-1 pf(-pw), fId(-qa)'s shape" "$(grep '^PC-1 ' "$T/p1s" | awk '{print $NF}')" "-5"
kindRow "pass1SeqT PC-2 *block(code) pz, rc" "$(grep '^PC-2 ' "$T/p1s" | awk '{print $(NF-2), $NF}')" "7 7"
kindRow "pass1SeqT PC-3 pf (pw) -- spacing not significant, still a call" "$(grep '^PC-3 ' "$T/p1s" | awk '{print $NF}')" "5"
kindRow "pass1SeqT PC-4 pl[0] -- indexing starts at 1, the tag echo" "$(grep '^PC-4 ' "$T/p1s" | awk '{print $NF}')" "pv"
kindRow "pass1SeqT PC-5 pl[1]" "$(grep '^PC-5 ' "$T/p1s" | awk '{print $NF}')" "11"

#  ⚑ groupRefuseT -- SEQ 361 R2 / R3: kant has no parenthetical expressions (standing, 2026-09-29). A Parens or Braced with
#  no operand directly before it refuses by name and the next statement runs. BORN RED: today each ABANDONS THE FILE, so
#  no GR line, no AB-1, no sentinel. AB-1 is a.b(c) -- R3 named it a control, but pob.pm(pb) abandons today (TokenXP's one
#  InvokeArg slot); pinned at its 2026-10-06 reading, (pob.pm)(pb) = 5.
run1 groupRefuseT "$T/grf";   check "groupRefuseT runs" 0 $?
sentinel "groupRefuseT sentinel (born red 2026-10-15 -- the file abandoned; green since SEQ 362)" "$T/grf" "GROUPREFUSE SENTINEL"
for _gr in 1 2 3 4 5; do
    kindRow "groupRefuseT GR-$_gr the line before 'next ran' is the refusal (born red 2026-10-15, green since SEQ 362)" "$(awk -v n="^GR-$_gr next ran" '$0 ~ n {print (index(prev,"REFUSED")==1 && index(prev,"kant has no parenthetical expressions")>0)} {prev=$0}' "$T/grf")" "1"
done
kindRow "groupRefuseT REFUSED lines naming the rule (born red 2026-10-15, green since SEQ 362)" "$(grep -c '^REFUSED.*kant has no parenthetical expressions' "$T/grf")" "5"
kindRow "groupRefuseT AB-1 pob.pm(pb) = (pob.pm)(pb) (born red 2026-10-15, green since SEQ 362)" "$(grep '^AB-1 ' "$T/grf" | awk '{print $NF}')" "5"

#  ⚑ parseRT -- STROKE 1.1 SITE 2 (2026-10-04): driveStep's no-data arm, parseR, attaches into the caller's field
#  with into as an ARGUMENT to parse()/attachLabel() -- the throwaway RuleStuff is gone. Nothing else in the fleet
#  reaches parseR (a tap counted 0). H7: attachLabel's into arm returning without attaching -> PR-1 and PR-2 read 0.
run1 parseRT "$T/prt";   check "parseRT runs" 0 $?
sentinel "parseRT sentinel" "$T/prt" "PARSER SENTINEL"
kindRow "parseRT PR-1 one drive attaches one label into the field" "$(grep '^PR-1' "$T/prt" | awk '{print $NF}')" "1"
kindRow "parseRT PR-2 a second drive attaches a second" "$(grep '^PR-2' "$T/prt" | awk '{print $NF}')" "2"

#  ⚑ anyLeafT -- STROKE 1.1 SITE 3 (2026-10-04): testAny, one of the three self-repeating leaf tests whose result parse()'s
#  loop now takes by RETURN (RuleStuff.isOK is gone). A tap counted 0 testAny calls fleet-wide before this row; Any is a
#  bootstrap rule nothing in the grammar uses. H7: testAny's tester never matching -> matched 0 consumed 0, red.
#  The SITE's witness is the whole fleet: leafDone never set -> pop.sh 895 -> 410 green, baselineTests truncated first.
run2 anyLeafT "$T/alt.o" "$T/alt.e"; check "anyLeafT runs" 0 $?
sentinel "anyLeafT sentinel" "$T/alt.e" "ANYLEAF SENTINEL"
kindRow "anyLeafT AL-1 Any matched" "$(grep 'verdict matched' "$T/alt.e" | awk '{print $3}')" "1"
kindRow "anyLeafT AL-1 Any consumed one character of three" "$(grep 'verdict matched' "$T/alt.e" | awk '{print $5}')" "1"

#  ⚑ failPointT -- STROKE 1.2a (SEQ 292): a drive reports its ROOT's own failure point off the drive's floor
#  (ParseActivation.failPoint), both roads; RuleStuff.failedAt is gone. Each FP-x label line is followed by its verdict.
#  Born red on trunk: FP-C, FP-A, FP-B read 0. H7: both root writes made no-ops -> the same three read 0.
run2 failPointT "$T/fpt.o" "$T/fpt.e"; check "failPointT runs" 0 $?
sentinel "failPointT sentinel" "$T/fpt.e" "FAILPOINT SENTINEL"
_fp () { awk -v k="$1" 'index($0,k)==1 {f=1; next} f && /verdict matched/ {print $NF; exit}' "$T/fpt.e"; }
kindRow "failPointT FP-0 old road, a witness (red under the H7): fails at 1" "$(_fp 'FP-0')" "1"
kindRow "failPointT FP-C old road, root re-entered (a getStuff copy): fails at 1" "$(_fp 'FP-C inner')" "1"
kindRow "failPointT FP-A new road: a failing drive reports its point" "$(_fp 'FP-A')" "1"
kindRow "failPointT FP-B new road: the current point after an earlier failure" "$(_fp 'FP-B')" "2"
kindRow "failPointT FP-M new road, control: matched, stoppedAt = consumed" "$(_fp 'FP-M')" "3"

#  ⚑ failNotRootT -- FP-N, SEQ 187 R2: a notifyFail rule that is NOT the drive root reports its OWN failure point, handed
#  to aCTionFailed by parse() as an argument (the floor holds the root's). aCTionFailed ends the run, so the Failed-at
#  line on stdout is the last output and the fixture has no sentinel. Trunk: QZ. stroke12a as built: ":reached end of
#  input" (the floor's point, empty -- red). Fixed: QZ.
run2 failNotRootT "$T/fnr.o" "$T/fnr.e"; check "failNotRootT runs" 0 $?
kindRow "failNotRootT FP-N a non-root notifyFail rule reports where IT failed" "$(grep 'Failed at:' "$T/fnr.o" | awk -F'\t' '{print $3}')" "QZ"

#  ⚑ hasActionT -- SEQ 205 R2 (Tony, 2026-10-06): hasActioN (opDot 36) answers from the actor, read at rest. Born red on
#  trunk (the RuleStuff.actionMethod cache is empty until a rule first fires; only coded rules were stamped at definition):
#  the five read 0. Green once the cache retires (stroke-actionMethod). SemI, a term with no actor, reads 0 on both.
run2 hasActionT "$T/hat.o" "$T/hat.e"; check "hasActionT runs" 0 $?
sentinel "hasActionT sentinel" "$T/hat.e" "HASACTION SENTINEL"
_ha () { awk -v k="$1" '$1=="HA" && $2==k {print $4; exit}' "$T/hat.e"; }
for _r in IF DO FOR ExpressioN NamE; do
    kindRow "hasActionT HA $_r has an action, at rest" "$(_ha $_r)" "1"
done
kindRow "hasActionT HA SemI control: no actor, no action" "$(_ha SemI)" "0"

#  ⚑ exprPinT -- SEQ 310 R1/R2 (Tony, 2026-10-06): the D6 trunk pins and the difficult list, AT TODAY'S VALUES. WRONG
#  TODAY AND EXPECTED TO MOVE under D1-D4 (docs/expressionRecon.md). Each row's INTENDED value is the comment beside it,
#  never the pin. A "tag echo" is the field's own name (bear-trap 26: a false compare or opNOT returns null). jitAttrPop
#  :69-70 are also pinned on the jit road by jitLadder rung JA (25/75/125); A6/A7 are their shapes, interpreted.
run2 exprPinT "$T/ept.o" "$T/ept.e"; check "exprPinT runs" 0 $?
sentinel "exprPinT sentinel" "$T/ept.e" "EXPRPIN SENTINEL"
_ep () { awk -v k="$1" '$1=="EP" && $2==k {print $3; exit}' "$T/ept.e"; }
kindRow "exprPinT A1 qa * qb + qc"                         "$(_ep A1)"    "23"        # intended 23
kindRow "exprPinT A2 2 * 10 + 3 (KANT-43 split)"           "$(_ep A2)"    "23"        # intended 23 -- re-pinned to switch on, the flip; the old road retired, 2026-10-13
kindRow "exprPinT A3 qa - qb + qc"                         "$(_ep A3)"    "-5"        # intended -5
kindRow "exprPinT A4 qa + qb - qc"                         "$(_ep A4)"    "9"         # intended 9
#  RE-STATED under the cast rule (SEQ 347 R0/R2, Tony 2026-10-12): qr is a count (its first kind) and keeps it -- the NUMBER
#  result is cast into it, rounding half up toward +inf. Today's pin is the first value, intended the second.
fdRow "exprPinT A5 qa / qb + qc" "$(_ep A5)" "3.2" "3"  # the old road retired, 2026-10-13
kindRow "exprPinT A6 bgSpec * 3 + 2 (jitAttrPop:69)"       "$(_ep A6)"    "17"        # intended 17 -- re-pinned to switch on, the flip; the old road retired, 2026-10-13
kindRow "exprPinT A7 lt + bk * sc, 1 17 3 (jitAttrPop:70)" "$(_ep A7)"    "54"        # intended 54 -- re-pinned to switch on, the flip; the old road retired, 2026-10-13
kindRow "exprPinT U70 xw > px && xw < pxw, xw 20"          "$(_ep U70)"   "0"         # intended false -- re-pinned to switch on, the flip; the old road retired, 2026-10-13
kindRow "exprPinT U72 y > py && y < pyh, y 20"             "$(_ep U72)"   "0"         # intended false -- re-pinned to switch on, the flip; the old road retired, 2026-10-13
kindRow "exprPinT U75 yh > py && yh < pyh, yh 20"          "$(_ep U75)"   "0"         # intended false -- re-pinned to switch on, the flip; the old road retired, 2026-10-13
kindRow "exprPinT B1 utilities:67, x 5"                    "$(_ep B1)"    "1"         # intended true
kindRow "exprPinT B2 utilities:67, x 0"                    "$(_ep B2)"    "0"  # intended false -- re-pinned to switch on, the flip; the old road retired, 2026-10-13
kindRow "exprPinT B3 utilities:67, x 20"                   "$(_ep B3)"    "0"         # intended false -- re-pinned to switch on, the flip; the old road retired, 2026-10-13
kindRow "exprPinT U302a across > 0 || down > 0, 0 5"       "$(_ep U302a)" "1"         # intended 1 -- re-pinned to switch on, the flip; the old road retired, 2026-10-13
kindRow "exprPinT U302b across > 0 || down > 0, 5 0"       "$(_ep U302b)" "1"         # intended 1
kindRow "exprPinT U302c across > 0 || down > 0, 0 0"       "$(_ep U302c)" "0"         # intended 0
kindRow "exprPinT S1 a && b || c, 0 1 1"                   "$(_ep S1)"    "1"         # intended 1 -- re-pinned to switch on, the flip; the old road retired, 2026-10-13
kindRow "exprPinT S2 a || b && c, 0 1 0"                   "$(_ep S2)"    "0"         # intended 0
#  RE-PINNED to intended (SEQ 340, falseResultTruthy cured): kant names trueResult / falseResult now resolve to registered
#  nodes valued as the sentinels (GroupControl.twk setBaseRegistries) -- both roads read falseResult false, trueResult true.
kindRow "exprPinT S3 fFalse() && gSay(): g ran, lines"     "$(grep -c '^EP S3-G g RAN' "$T/ept.e")" "0"  # intended 0
kindRow "exprPinT S3 value"                                "$(_ep S3)"    "0"         # intended false
kindRow "exprPinT N1 fId(qa + qb) * qc"                    "$(_ep N1)"    "36"        # intended 36
kindRow "exprPinT N2 qa + fNest(qb) + qc"                  "$(_ep N2)"    "37"        # intended 37
kindRow "exprPinT O1 *block(src) -- pz"                    "$(awk '$1=="EP" && $2=="O1" {print $4; exit}' "$T/ept.e")" "7"   # intended 7 [on: 7 since expr-h, (h)] -- the old road loses a star-call before the drive (interpretXP's binding, seal 85); the candidate binds prefix first and reads 7 -- retires when the switch flips. -- re-pinned to switch on, the flip; the old road retired, 2026-10-13
kindRow "exprPinT O1 *block(src) -- r3"                    "$(awk '$1=="EP" && $2=="O1" {print $6; exit}' "$T/ept.e")" "7"  # intended the BlocK's result [on: 7 since expr-h, (h); switch off the star-call loses the call] -- the old road loses a star-call before the drive (interpretXP's binding, seal 85); the candidate binds prefix first and reads 7 -- retires when the switch flips. -- re-pinned to switch on, the flip; the old road retired, 2026-10-13
kindRow "exprPinT O2 -qa + qb"                             "$(_ep O2)"    "8"         # intended 8
kindRow "exprPinT O3 !fTrue(qa)"                           "$(_ep O3)"    "nr"        # intended false (null), fTrue runs
#  O3b RE-PINNED switch on (SEQ 340 R1, falseResultTruthy cured): !fFalse(qa) reads 1. Switch off keeps nr -- the old
#  road's ! is a separate behaviour.
kindRow "exprPinT O3b !fFalse(qa)"                         "$(_ep O3b)"   "1"  # intended true -- the old road retired, 2026-10-13
kindRow "exprPinT O3 the called action runs, lines"        "$(grep -c '^EP f\(True\|False\) RAN' "$T/ept.e")" "3"  # intended 3 (fFalse from S3 + both O3s) -- re-pinned to switch on, the flip; the old road retired, 2026-10-13
kindRow "exprPinT O4 *ph.pMid + 1, pMid 41"                "$(_ep O4)"    "42"        # intended 42
kindRow "exprPinT H1 hz += qa * qb, hz 1"                  "$(_ep H1)"    "21"        # intended 21
kindRow "exprPinT H2 hw := qa * qb + qc"                   "$(_ep H2)"    "23"        # intended 23
kindRow "exprPinT H3 hx.noPrinT = hy.noPrinT"              "$(_ep H3)"    "1"         # intended 1
kindRow "exprPinT E1 qa > qb + qc (open edge)"             "$(_ep E1)"    "qr"        # intended: Tony's to rule
#  chainedCompare SEQ 318 R1: a < b < c is refused by name -- today it refuses by ACCIDENT (right-to-left fold, a null operand)
#  e2PerSwitch SEQ 350 R2a (Tony, 2026-10-13): the search follows SW -- switch on, the candidate's refusal BY NAME; switch off,
#  the old road's "an operand that is nothing": the old road refuses by accident; retires with the old road. Both read 1.
#  The old road's accidental refusal was the switch-off search: the old road retired, 2026-10-13 (SEQ 353).
_e2pat='^REFUSED < -- a chained comparison (a < b < c) -- refused by name'
kindRow "exprPinT E2 qa < qb < qc refused, lines"          "$(grep -c "$_e2pat" "$T/ept.e")" "1"  # intended 1, refused BY NAME as a chained comparison
kindRow "exprPinT E2 qa < qb < qc printed a value, lines"  "$(grep -c '^EP E2' "$T/ept.e")" "0"  # intended 0
#  callRows SEQ 314 step 0: the call rows, the careful build's measuring stick for opCall (SEQ 313 R1)
kindRow "exprPinT C1 qa + fId(qb)"                         "$(_ep C1)"    "12"        # intended 12
kindRow "exprPinT C2 qa + fId(qb) + qc"                    "$(_ep C2)"    "15"        # intended 15
kindRow "exprPinT C3 fId(qa + qb * qc)"                    "$(_ep C3)"    "36"        # intended 36 -- re-pinned to switch on, the flip; the old road retired, 2026-10-13
kindRow "exprPinT C4 fNone(), empty argument"              "$(_ep C4)"    "5"         # intended 5
kindRow "exprPinT C4 fNone runs, lines"                    "$(grep -c '^EP fNone RAN' "$T/ept.e")" "1"  # intended 1
#  c5Walk SEQ 323 R0 (c4, expr-accum): C5 WALKS the call's list in stored order -- 2 10 since both builders build in
#  source order (it read 10 2 before), and xl1 no longer carries the InSet set, so nothing reads xl1InSet any more
kindRow "exprPinT C5 fId(qa qb), walked"                   "$(awk '$1=="EP" && $2=="C5" {print $3" "$4; exit}' "$T/ept.e")" "2 10"  # intended 2 10
kindRow "exprPinT C5 fId(qa qb), length"                   "$(_ep C5L)"   "2"         # intended 2
kindRow "exprPinT C6 fId(-qa)"                             "$(_ep C6)"    "-2"        # intended -2
#  foldedAnd SEQ 323 R1a: if a != 0 && b != 0 && c != 0; -- intended identical to the nested ifs
kindRow "exprPinT FA1 folded &&, all three set"           "$(_ep FA1)"   "1"         # intended 1
kindRow "exprPinT FA2 folded &&, the middle one 0"        "$(_ep FA2)"   "0"         # intended 0 (it reads a != 0) -- re-pinned to switch on, the flip; the old road retired, 2026-10-13
#  staleValue SEQ 323 R1b: qs = 7; qs = fId(qa qb); -- = copies data only, so nothing is left behind
#  staleValue RE-PINNED on expr-accum at c4 (SEQ 323 R0): xl1 no longer carries the InSet set, so it has a list and no
#  data, and setContent (=) copies the list and leaves qs's 7 -- the stale value R1b names. setData (= copies data
#  only) is what turns it to qs; not built.
kindRow "exprPinT ST1 qs = 7 then qs = fId(qa qb)"        "$(_ep ST1)"   "7"         # intended qs (its tag)
#  plusPctOrder SEQ 324 R1: holdB +% qa qb qc; -- length, then entries 1 2 3 by value; nothing else pins this order
kindRow "exprPinT PA1 +% over a juxtaposed list, order"     "$(_ep PA1n): $(_ep PA1a) $(_ep PA1b) $(_ep PA1c)"   "3: 2 10 3"  # intended 3: 2 10 3 (source order)
#  orHolder 2026-10-11 (Tony's tester orTest, Clay's pin-it): || between two comparisons. Today the fold is right to left, so
#  a == x || b == y is a == (x || (b == y)); the candidate's tiers bind the comparisons first [on: OR1 1, OR2 1, OR3 1].
#  OR1 is the tester line verbatim: its LEFT half compares the := holder unstarred, which is never equal (bear-trap 55) on
#  either road, so OR1 is true only through its right half. OR2 is the starred discriminator; OR3 its non-zero sibling.
#  RE-PIN 2026-11-19, the compare law (Tony, R1): OR1's left half compares the := holder unstarred, which now REFUSES by name
#  and ends OR1 before its cerr, where it read false in silence and OR1 was true through its right half only.
kindRow "exprPinT OR1 oh == 0 || *oh == 1, holder of 1: the left half refuses (refusals / EP line)"   "$(grep -c '^REFUSED oh -- Operator == -- oh holds orOne; compare \*oh' "$T/ept.e") $(_o=$(_ep OR1); echo "${_o:-none}")"   "1 none"
kindRow "exprPinT OR2 *oh == 1 || *oh == 0, holder of 0"  "$(_ep OR2)"   "1"         # intended 1 -- re-pinned to switch on, the flip; the old road retired, 2026-10-13
kindRow "exprPinT OR3 *oh == 1 || *oh == 0, holder of 1"  "$(_ep OR3)"   "1"         # intended 1
#  FP1-FP8 SEQ 343 (Tony, 2026-10-12, R0 restating 2026-10-06): ARITHMETIC IS A STRICT LEFT FOLD, NO PRECEDENCE --
#  a + b * c is (a+b)*c = 36, never a+(b*c) = 32; a * b + c and a / b - c are the controls, where fold and precedence agree.
#  Each line jitted (j: a jitRefire after qr = 0; f, the testing() fire, is printed beside it) and interpreted (last, bear-
#  trap 25). Pinned at TODAY's value per switch; the intended value is the comment. Switch off reads the old road's
#  right-to-left fold (I). FP7 / FP8 jitted read -3 on switch on: jitEmitBinary (jitEmitters.rtn:1088) divides two counts
#  with CreateSDiv, an integer divide, where the interpreted road promotes to 0.2 -- the jit's numeric type, not the fold.
kindRow "exprPinT FP1 qa + qb * qc, 2 10 3, jit" "$(_ep FP1j)" "36"  # intended 36 -- the old road retired, 2026-10-13
kindRow "exprPinT FP1 qa + qb * qc, 2 10 3, int" "$(_ep FP1)" "36"  # intended 36 -- the old road retired, 2026-10-13
kindRow "exprPinT FP2 2 + 10 * 3, jit" "$(_ep FP2j)" "36"  # intended 36 -- the old road retired, 2026-10-13
kindRow "exprPinT FP2 2 + 10 * 3, int" "$(_ep FP2)" "36"  # intended 36 -- the old road retired, 2026-10-13
kindRow "exprPinT FP3 qa - qb * qc, 2 10 3, jit" "$(_ep FP3j)" "-24"  # intended -24 -- the old road retired, 2026-10-13
kindRow "exprPinT FP3 qa - qb * qc, 2 10 3, int" "$(_ep FP3)" "-24"  # intended -24 -- the old road retired, 2026-10-13
kindRow "exprPinT FP4 2 - 10 * 3, jit" "$(_ep FP4j)" "-24"  # intended -24 -- the old road retired, 2026-10-13
kindRow "exprPinT FP4 2 - 10 * 3, int" "$(_ep FP4)" "-24"  # intended -24 -- the old road retired, 2026-10-13
kindRow "exprPinT FP5 qa * qb + qc, 2 10 3 (control), jit" "$(_ep FP5j)" "23"  # intended 23 -- the old road retired, 2026-10-13
kindRow "exprPinT FP5 qa * qb + qc, 2 10 3 (control), int" "$(_ep FP5)" "23"  # intended 23 -- the old road retired, 2026-10-13
kindRow "exprPinT FP6 2 * 10 + 3 (control), jit" "$(_ep FP6j)" "23"  # intended 23 -- the old road retired, 2026-10-13
kindRow "exprPinT FP6 2 * 10 + 3 (control), int" "$(_ep FP6)" "23"  # intended 23 -- the old road retired, 2026-10-13
fdRow "exprPinT FP7 qa / qb - qc, 2 10 3 (control), jit" "$(_ep FP7j)" "-3" "-3"  # intended under the cast rule (SEQ 347) -- the old road retired, 2026-10-13
#  RE-STATED under the cast rule (SEQ 347 R0/R2, Tony 2026-10-12): qr is a count (its first kind) and keeps it -- the NUMBER
#  result is cast into it, rounding half up toward +inf. Today's pin is the first value, intended the second.
fdRow "exprPinT FP7 qa / qb - qc, 2 10 3 (control), int" "$(_ep FP7)" "-2.8" "-3"  # the old road retired, 2026-10-13
fdRow "exprPinT FP8 2 / 10 - 3 (control), jit" "$(_ep FP8j)" "-3" "-3"  # intended under the cast rule (SEQ 347) -- the old road retired, 2026-10-13
#  RE-STATED under the cast rule (SEQ 347 R0/R2, Tony 2026-10-12): qr is a count (its first kind) and keeps it -- the NUMBER
#  result is cast into it, rounding half up toward +inf. Today's pin is the first value, intended the second.
fdRow "exprPinT FP8 2 / 10 - 3 (control), int" "$(_ep FP8)" "-2.8" "-3"  # the old road retired, 2026-10-13
#  FD1-FD9 intended RE-STATED SEQ 347 (cast rule): qr is a count and keeps it -- 10/2 -> 5, 7/2 -> 3.5 -> 4, 2/10 -> 0.2 -> 0,
#  kind count (5) on both roads. The interpreted cells are born red at NUMBER; the jit cells at their raw stores.
#  FD1-FD9 SEQ 345 (fixit jitDivide): / on counts, a NUMBER left, a NUMBER right -- value and KIND (datA: 5 count, 9 NUMBER),
#  jitted (refire) and interpreted, into qr (a count). The interpreted road is the oracle: / is always a NUMBER (opDiv).
#  Both switches read the same. The jit keeps the TARGET's kind (count) and stores an integer divide, or drops / garbles a
#  double -- jitEmitBinary's CreateSDiv AND jitted assignment's target-kind store (seal 135).
fdRow "exprPinT FD1 10 / 2, counts, jit value" "$(_ep FD1j)" "5" "5"
fdRow "exprPinT FD1 10 / 2, counts, jit kind" "$(_epk FD1j)" "5" "5"
fdRow "exprPinT FD1 10 / 2, counts, int value" "$(_ep FD1)" "5" "5"
fdRow "exprPinT FD1 10 / 2, counts, int kind" "$(_epk FD1)" "9" "5"
fdRow "exprPinT FD2 10.0 / 2, NUMBER left, jit value" "$(_ep FD2j)" "0" "5"
fdRow "exprPinT FD2 10.0 / 2, NUMBER left, jit kind" "$(_epk FD2j)" "5" "5"
fdRow "exprPinT FD2 10.0 / 2, NUMBER left, int value" "$(_ep FD2)" "5" "5"
fdRow "exprPinT FD2 10.0 / 2, NUMBER left, int kind" "$(_epk FD2)" "9" "5"
fdRow "exprPinT FD3 10 / 2.0, NUMBER right, jit value" "$(_ep FD3j)" "0" "5"
fdRow "exprPinT FD3 10 / 2.0, NUMBER right, jit kind" "$(_epk FD3j)" "5" "5"
fdRow "exprPinT FD3 10 / 2.0, NUMBER right, int value" "$(_ep FD3)" "5" "5"
fdRow "exprPinT FD3 10 / 2.0, NUMBER right, int kind" "$(_epk FD3)" "9" "5"
fdRow "exprPinT FD4 7 / 2, counts, jit value" "$(_ep FD4j)" "3" "4"
fdRow "exprPinT FD4 7 / 2, counts, jit kind" "$(_epk FD4j)" "5" "5"
fdRow "exprPinT FD4 7 / 2, counts, int value" "$(_ep FD4)" "3.5" "4"
fdRow "exprPinT FD4 7 / 2, counts, int kind" "$(_epk FD4)" "9" "5"
fdRow "exprPinT FD5 7.0 / 2, NUMBER left, jit value" "$(_ep FD5j)" "0" "4"
fdRow "exprPinT FD5 7.0 / 2, NUMBER left, jit kind" "$(_epk FD5j)" "5" "5"
fdRow "exprPinT FD5 7.0 / 2, NUMBER left, int value" "$(_ep FD5)" "3.5" "4"
fdRow "exprPinT FD5 7.0 / 2, NUMBER left, int kind" "$(_epk FD5)" "9" "5"
fdRow "exprPinT FD6 7 / 2.0, NUMBER right, jit value" "$(_ep FD6j)" "0" "4"
fdRow "exprPinT FD6 7 / 2.0, NUMBER right, jit kind" "$(_epk FD6j)" "5" "5"
fdRow "exprPinT FD6 7 / 2.0, NUMBER right, int value" "$(_ep FD6)" "3.5" "4"
fdRow "exprPinT FD6 7 / 2.0, NUMBER right, int kind" "$(_epk FD6)" "9" "5"
fdRow "exprPinT FD7 2 / 10, counts, jit value" "$(_ep FD7j)" "0" "0"
fdRow "exprPinT FD7 2 / 10, counts, jit kind" "$(_epk FD7j)" "5" "5"
fdRow "exprPinT FD7 2 / 10, counts, int value" "$(_ep FD7)" "0.2" "0"
fdRow "exprPinT FD7 2 / 10, counts, int kind" "$(_epk FD7)" "9" "5"
fdRow "exprPinT FD8 2.0 / 10, NUMBER left, jit value" "$(_ep FD8j)" "-1717986918" "0"
fdRow "exprPinT FD8 2.0 / 10, NUMBER left, jit kind" "$(_epk FD8j)" "5" "5"
fdRow "exprPinT FD8 2.0 / 10, NUMBER left, int value" "$(_ep FD8)" "0.2" "0"
fdRow "exprPinT FD8 2.0 / 10, NUMBER left, int kind" "$(_epk FD8)" "9" "5"
fdRow "exprPinT FD9 2 / 10.0, NUMBER right, jit value" "$(_ep FD9j)" "-1717986918" "0"
fdRow "exprPinT FD9 2 / 10.0, NUMBER right, jit kind" "$(_epk FD9j)" "5" "5"
fdRow "exprPinT FD9 2 / 10.0, NUMBER right, int value" "$(_ep FD9)" "0.2" "0"
fdRow "exprPinT FD9 2 / 10.0, NUMBER right, int kind" "$(_epk FD9)" "9" "5"
#  foldAndT the same misfire where the body touches the empty field: today a crash, pinned by exit and lines
run2 foldAndT "$T/fat.o" "$T/fat.e"; _fat=$?
kindRow "foldAndT folded && with an empty clause, exit"   "$_fat"        "0"       # intended 0 -- re-pinned to switch on, the flip; the old road retired, 2026-10-13
kindRow "foldAndT it ran up to the if, lines"            "$(grep -c '^FC before' "$T/fat.e")" "1"  # intended 1
kindRow "foldAndT the body ran to its end, lines"         "$(grep -c '^FC body ran' "$T/fat.e")" "0"  # intended 0
kindRow "foldAndT reached the line after the if, lines"   "$(grep -c '^FC after' "$T/fat.e")" "1"  # intended 1 -- re-pinned to switch on, the flip; the old road retired, 2026-10-13
kindRow "foldAndT sentinel, lines"                        "$(grep -c '^FOLDANDT SENTINEL' "$T/fat.e")" "1"  # intended 1 -- re-pinned to switch on, the flip; the old road retired, 2026-10-13
#  lastRefT SEQ 328 R3: WHICH FIELD lastREF HOLDS at the slot a bare accessor is read, by value -- the same on both roads
#  (measured before D1 was built: the STOP check). lastRefOf is a read-only report verb. The bare rows are D1's subject.
run2 lastRefT "$T/lr.o" "$T/lr.e"; check "lastRefT runs" 0 $?
sentinel "lastRefT sentinel" "$T/lr.e" "LASTREFT SENTINEL"
_lr () { awk -v k="$1" '$1=="LASTREF" && $2==k {printf "%s ", $3}' "$T/lr.e"; }
_lb () { awk -v k="$1" '$1=="LR" && $2==k && $3=="bare" {printf "%s ", $4}' "$T/lr.e"; }
kindRow "lastRefT W in a walk, lastREF at the slot"        "$(_lr W-walk)"          "lrAlpha lrBeta "    # both roads
#  X, Y, Z RE-PINNED SEQ 863 (Tony, 2026-12-10, ruling c): a call puts lastREF back, so after lrEcho(lrOther) -- later in the item, earlier in
#  it, or on the next statement -- lastREF is the walked member again. They read lrOther while runAction left its argument behind.
kindRow "lastRefT X after a call in the item"              "$(_lr X-afterCall)"     "lrAlpha lrBeta "    # both roads
kindRow "lastRefT Y before a call in the item"             "$(_lr Y-beforeCall)"    "lrAlpha lrBeta "    # both roads
kindRow "lastRefT Z the next statement"                    "$(_lr Z-nextStatement)" "lrAlpha lrBeta "    # both roads
#  putBackT SEQ 863 (lastREF step 1; Tony's five rulings of 2026-12-10): a call leaves nothing behind, a rule's action holds its label, and a
#  bare accessor at a file's top level refuses by name. H7 (runAction's write-back line out, rebuilt, 2026-12-10): T-before reads kgBindAll
#  (kantGrammar's foot), T-afterCall pbOther, T-afterRun and T-afterFile pbSolo; the top-level taG refuses nothing; lastRefT X, Y, Z read
#  lrOther. N-afterCall and the new road's refusal stay: there the top-level run itself holds nothing (refuseTopSignal), not the put-back.
run2 putBackT "$T/pb.o" "$T/pb.e"; check "putBackT runs" 0 $?
sentinel "putBackT sentinel" "$T/pb.e" "PUTBACKT SENTINEL"
_pb () { awk -v k="$1" '$1=="LASTREF" && $2==k {printf "%s ", $3}' "$T/pb.e"; }
_ofeq "putBackT NOTHING LEFT BEHIND at the top level: before / after a call / after an action that fires a rule / after a string run on the new road" "$(_pb T-before)$(_pb T-afterCall)$(_pb T-afterRun)$(_pb T-afterFile)" "(null) (null) (null) (null) "
_ofeq "putBackT the same on the new road: a top-level statement after a call" "$(_pb N-afterCall)" "(null) "
_ofeq "putBackT A RULE'S ACTION: lastREF is the label it fired on, and a bare taG reads it (ruling b)" "$(_pb R-inRule)/ $(grep '^PB-R ' "$T/pb.e" | awk '{print $NF}')" "pbRule / pbRule"
_ofeq "putBackT back in the action that fired the rule, lastREF is its own argument again" "$(_pb R-afterRule)" "pbSolo "
_ofeq "putBackT TOP LEVEL, old road: a bare accessor refuses by name and the next statement runs (refusal lines / ran on)" "$(grep -c "^REFUSED taG -- a bare accessor at a file's top level has no field to read; write the field: x.taG" "$T/pb.e") $(grep -c '^PB-T ran on' "$T/pb.e")" "1 1"
_ofeq "putBackT TOP LEVEL, new road: a . with nothing on its left refuses by the same line (refusal lines / all REFUSED lines in the run)" "$(grep -c "^REFUSED pbOther -- a bare accessor at a file's top level has no field to read; write the field: x.pbOther" "$T/pb.e") $(grep -c '^REFUSED' "$T/pb.e")" "1 2"
kindRow "lastRefT O outside: the argument, then the action" "$(_lr O-outside)"     "lrSolo lrOut "      # both roads
kindRow "lastRefT W bare taG in a walk"                    "$(_lb W)"               "lrAlpha lrBeta "    # intended the same [on: 1 1 -- D1]
kindRow "lastRefT O bare taG outside a walk"               "$(_lb O)"               "lrSolo lrOut "      # intended the same [on: 1 1 -- D1]
#  methodWriteT 2026-10-09 (Tony's testListed): +% given plain names side by side attaches each (already true); x.methoD = "name"
#  binds a method by dlsym and sets isMethod. L3 and M0 are the controls; MB is the refusal, read back 0.
run2 methodWriteT "$T/mw.o" "$T/mw.e"; check "methodWriteT runs" 0 $?
sentinel "methodWriteT sentinel" "$T/mw.e" "METHODWRITE SENTINEL"
_mw () { awk -v k="$1" '$1=="MW" && $2==k {print $3; exit}' "$T/mw.e"; }
kindRow "methodWriteT L3 three +% lines, length"            "$(_mw L3)" "3"
kindRow "methodWriteT LJ +% a b c, length"                  "$(_mw LJ)" "3"
kindRow "methodWriteT M1 methoD after binding testOP"       "$(_mw M1)" "1"
kindRow "methodWriteT I1 isMethoD after binding"            "$(_mw I1)" "1"
kindRow "methodWriteT M0 methoD never written, control"     "$(_mw M0)" "0"
kindRow "methodWriteT MB unknown name refused, lines"       "$(grep -c '^REFUSED mwBad -- `.methoD`: no method named' "$T/mw.e")" "1"
kindRow "methodWriteT MB unknown name binds nothing"        "$(_mw MB)" "0"
kindRow "methodWriteT IA invokE = 1 sets invoke"            "$(_mw IA)" "1"
kindRow "methodWriteT IS :. invokE sets invoke"             "$(_mw IS)" "1"
kindRow "methodWriteT IC invokE = 1 then = 0 clears"        "$(_mw IC)" "0"
kindRow "methodWriteT I0 invokE never written, control"     "$(_mw I0)" "0"
#  loneOpT SEQ 327 R1 (Tony): a lone operator is NOT an ExpressioN -- the candidate refuses each by name. It ran with the
#  switch forced on, whatever the caller's; a plain run now, the old road retired, 2026-10-13 (SEQ 353).
$B "$(ip loneOpT)" > "$T/lo.o" 2> "$T/lo.e" & _cap loneOpT; check "loneOpT runs" 0 $?
sentinel "loneOpT sentinel" "$T/lo.e" "LONEOP SENTINEL"
kindRow "loneOpT + refused by name, lines"     "$(grep -c '^REFUSED + -- a prefix operator with no operand' "$T/lo.e")" "1"   # intended 1
kindRow "loneOpT ! refused by name, lines"     "$(grep -c '^REFUSED ! -- a prefix operator with no operand' "$T/lo.e")" "1"   # intended 1
kindRow "loneOpT read a verdict anyway, lines" "$(grep -c '^LO matched' "$T/lo.e")" "0"   # intended 0
#  opEntryT SEQ 330 A1 (Tony): an operator is an ENTRY of Operators, never the registry itself. It ran with the switch
#  forced on; a plain run now, the old road retired, 2026-10-13 (SEQ 353).
#  H7: the isREGISTRY clause removed, OE-R and OE-E vanish (the refusal ends the action) and the sentinel still prints.
$B "$(ip opEntryT)" > "$T/oe.o" 2> "$T/oe.e" & _cap opEntryT; check "opEntryT runs" 0 $?
sentinel "opEntryT sentinel" "$T/oe.e" "OPENTRY SENTINEL"
#  ⚠ RE-PINNED SEQ 442 R4 (2026-10-28): 53 -> 54, rung 1 added printList to Operators (control: removed, 53 again).
#  ⚠ RE-PINNED SEQ 446 S2 (2026-10-28): 54 -> 55, the seq entry (control: removed, 54 again).
#  RE-PINNED 2026-10-29 (Tony, SEQ 463 R2): 55 -> 56 -- printShortcut is registered (Shape S).
#  RE-PINNED 2026-10-30 (Tony, SEQ 474 R0): 56 -> 57 -- ifThen is registered in Operators (SEQ 473) (control: removed, 56 again).
#  RE-PINNED 2026-10-30 (Tony, SEQ 476 R7): 57 -> 58 -- branchSignal is registered in Operators (SEQ 476).
#  RE-PINNED 2026-10-30 (Tony, SEQ 478 R2): 58 -> 59 -- whileLoop is registered in Operators (SEQ 478).
#  RE-PINNED 2026-10-30 (Tony, SEQ 480 R2): 59 -> 60 -- doLoop is registered in Operators (SEQ 480).
#  RE-PINNED 2026-10-30 (Tony, SEQ 482 R3): 60 -> 61 -- forLoop is registered in Operators (SEQ 482).
#  RE-PINNED 2026-10-30 (Tony, SEQ 486 R2): 61 -> 62 -- iterateOn is registered in Operators (SEQ 486).
#  RE-PINNED 2026-10-30 (SEQ 489 R1, branch bridge-run): 62 -> 63 -- runRule is registered in Operators (SEQ 489).
#  RE-PINNED 2026-10-30 (SEQ 492 R2, branch command-call): 63 -> 64 -- call is registered in Operators (SEQ 492).
#  OE-R RE-PINNED 2026-10-31 (SEQ 496): 64 -> 66 -- cerrList and coutList are registered in Operators
#  OE-R RE-PINNED 2026-11-03 (SEQ 516): 66 -> 67 -- bodySeq is registered in Operators (control: the bodySeq line removed, 66 again)
#  OE-R REGISTERED 2026-11-12 (Tony, wakeup dispatch ruling 2): 73 -> 74 -- the remove-attribute operator is registered in Operators
fdRow "opEntryT OE-R bare Operators is an operand, its length" "$(sed -n 's/^OE-R .* reads  *\([0-9]*\).*/\1/p' "$T/oe.e")" "74" "79"
kindRow "opEntryT OE-E an entry is still an operator, 3 + 4"     "$(sed -n 's/^OE-E .* reads  *\([0-9]*\).*/\1/p' "$T/oe.e")" "7"
kindRow "opEntryT no refusal names Operators, lines"            "$(grep -c '^REFUSED Operators' "$T/oe.e")" "0"
#  blockCallT SEQ 325 R0 (h): a rule called with a HOLDER drives the holder's NAME text. pz 7 only if the source was
#  driven; rc is what came back (its tag = nothing). Pins are switch OFF today; [on: x] is the switch-on read today.
run2 blockCallT "$T/bct.o" "$T/bct.e"; check "blockCallT runs" 0 $?
sentinel "blockCallT sentinel" "$T/bct.e" "BLOCKCALL SENTINEL"
_bc () { awk -v k="$1" '$1=="BC" && $2==k {print $3; exit}' "$T/bct.e"; }
kindRow "blockCallT BC0 BlocK(pSrc), the control -- pz"     "$(_bc BC0pz)" "7"         # intended 7 [on: 7]
kindRow "blockCallT BC0 BlocK(pSrc), the control -- rc"     "$(_bc BC0rc)" "7"         # intended 7 [on: 7]
kindRow "blockCallT BC1 rc = BlocK(holder) -- pz"           "$(_bc BC1pz)" "7"         # intended 7 [on: 7] -- (h) fixed, expr-h
kindRow "blockCallT BC1 rc = BlocK(holder) -- rc"           "$(_bc BC1rc)" "7"         # intended 7 [on: 7] -- (h) fixed, expr-h
kindRow "blockCallT BC2 rc = *block(holder) -- pz"          "$(_bc BC2pz)" "7"         # intended 7 [on: 7] -- switch off it is the star-call (BC4), not (h) -- the old road loses a star-call before the drive (interpretXP's binding, seal 85); the candidate binds prefix first and reads 7 -- retires when the switch flips. -- re-pinned to switch on, the flip; the old road retired, 2026-10-13
kindRow "blockCallT BC2 rc = *block(holder) -- rc"          "$(_bc BC2rc)" "7"        # intended 7 [on: 7] -- switch off it is the star-call (BC4), not (h) -- the old road loses a star-call before the drive (interpretXP's binding, seal 85); the candidate binds prefix first and reads 7 -- retires when the switch flips. -- re-pinned to switch on, the flip; the old road retired, 2026-10-13
kindRow "blockCallT BC3 BlocK(holder); a statement -- pz"   "$(_bc BC3pz)" "7"         # intended 7 [on: 7] -- (h) fixed, expr-h
kindRow "blockCallT BC4 rc = *block(pSrc), no holder -- pz" "$(_bc BC4pz)" "7"         # intended 7 [on: 7] -- the star-call, not (h) -- the old road loses a star-call before the drive (interpretXP's binding, seal 85); the candidate binds prefix first and reads 7 -- retires when the switch flips. -- re-pinned to switch on, the flip; the old road retired, 2026-10-13
kindRow "blockCallT BC4 rc = *block(pSrc), no holder -- rc" "$(_bc BC4rc)" "7"        # intended 7 [on: 7] -- the star-call, not (h) -- the old road loses a star-call before the drive (interpretXP's binding, seal 85); the candidate binds prefix first and reads 7 -- retires when the switch flips. -- re-pinned to switch on, the flip; the old road retired, 2026-10-13

#  ⚑ shortCircT -- SEQ 337 (Tony, 2026-10-12): && and || EXIT EARLY (the C1 buy, 2026-10-06, R1) -- measured on both roads
#  of whichever switch this run is. Operands X Y a b c are callees that bump their own counter; each line prints what ran
#  and the value. The jit cell is a jitRefire after a counter reset (run time only); the interpreted oracle runs last
#  (bear-trap 25). Seats (SEQ 338): A as `=`; I the folded condition `if a && b;`; N the same as nested ifs `if a; if b;`
#  (&& lines only -- || has no nested spelling without else); B an if with an indented two-statement body.
#  k1-k4 put a CALL on the left (SEQ 338). k1 / k2 return 0 / 1 and agree everywhere: the call is not the difference.
#  k3 / k4 return falseResult / trueResult and the ROADS DISAGREE, both switches -- the node kant's sentinel names resolve
#  to carries no count (fixit falseResultTruthy): the jit's jitSeedField loads its gCount (0, both read false), the
#  interpreted truthOf answers 1 for a non-count (both read true). k3 int and k4 jit were born red; cured SEQ 340.
#  n1 / n2 are the WITNESS CONTROL: X runs once, so a 0 there means the counter is broken and no other row means anything.
#  scRow pins TODAY'S value and the INTENDED value (R2): green when they agree; a row whose today differs from intended is
#  BORN RED and stays red until a stroke cures it; any other value is MOVED. m1 is the strict left fold, (a || b) && c:
#  switch off read the old road's right-to-left fold, a || (b && c) (KANT-43), and its six off rows were born red; one pin
#  now, the old road retired, 2026-10-13 (SEQ 353).
run2 shortCircT "$T/sc.o" "$T/sc.e"; check "shortCircT runs" 0 $?
sentinel "shortCircT sentinel" "$T/sc.e" "SHORTCIRC SENTINEL -- run reached the end"
_scv () { tr -s ' ' < "$T/sc.e" | grep "^SC $1 " | head -1 | sed "s/^SC $1 //" | sed 's/ $//'; }   # cerr pads items: squeeze first
scRow () {
    _sv=$(_scv "$1"); _sl="shortCircT $1 [$2] ${1##* }"
    if [ "$_sv" = "$4" ]; then echo "  ok    $_sl: $_sv"; green=$((green+1))
    elif [ "$_sv" = "$3" ]; then echo "  FAIL  $_sl born red (SEQ 337 R2): today $_sv, intended $4"; fail=1
    else echo "  FAIL  $_sl MOVED: reads [$_sv], pinned today [$3], intended [$4]"; fail=1; fi
}
scRow "d1 A jit" "false && X, as =" "x 0 y 0 a 0 b 0 c 0 v 0" "x 0 y 0 a 0 b 0 c 0 v 0"
scRow "d1 A int" "false && X, as =" "x 0 y 0 a 0 b 0 c 0 v 0" "x 0 y 0 a 0 b 0 c 0 v 0"
scRow "d1 I jit" "false && X, folded if a && b;" "x 0 y 0 a 0 b 0 c 0 v 0" "x 0 y 0 a 0 b 0 c 0 v 0"
scRow "d1 I int" "false && X, folded if a && b;" "x 0 y 0 a 0 b 0 c 0 v 0" "x 0 y 0 a 0 b 0 c 0 v 0"
scRow "d1 N jit" "false && X, nested if a; if b;" "x 0 y 0 a 0 b 0 c 0 v 0" "x 0 y 0 a 0 b 0 c 0 v 0"
scRow "d1 N int" "false && X, nested if a; if b;" "x 0 y 0 a 0 b 0 c 0 v 0" "x 0 y 0 a 0 b 0 c 0 v 0"
scRow "d1 B jit" "false && X, if, two-statement body" "x 0 y 0 a 0 b 0 c 0 v 0" "x 0 y 0 a 0 b 0 c 0 v 0"
scRow "d1 B int" "false && X, if, two-statement body" "x 0 y 0 a 0 b 0 c 0 v 0" "x 0 y 0 a 0 b 0 c 0 v 0"
scRow "d2 A jit" "true || X, as =" "x 0 y 0 a 0 b 0 c 0 v 1" "x 0 y 0 a 0 b 0 c 0 v 1"
scRow "d2 A int" "true || X, as =" "x 0 y 0 a 0 b 0 c 0 v 1" "x 0 y 0 a 0 b 0 c 0 v 1"
scRow "d2 I jit" "true || X, folded if a && b;" "x 0 y 0 a 0 b 0 c 0 v 1" "x 0 y 0 a 0 b 0 c 0 v 1"
scRow "d2 I int" "true || X, folded if a && b;" "x 0 y 0 a 0 b 0 c 0 v 1" "x 0 y 0 a 0 b 0 c 0 v 1"
scRow "d2 B jit" "true || X, if, two-statement body" "x 0 y 0 a 0 b 0 c 0 v 1" "x 0 y 0 a 0 b 0 c 0 v 1"
scRow "d2 B int" "true || X, if, two-statement body" "x 0 y 0 a 0 b 0 c 0 v 1" "x 0 y 0 a 0 b 0 c 0 v 1"
scRow "n1 A jit" "true && X (control), as =" "x 1 y 0 a 0 b 0 c 0 v 1" "x 1 y 0 a 0 b 0 c 0 v 1"
scRow "n1 A int" "true && X (control), as =" "x 1 y 0 a 0 b 0 c 0 v 1" "x 1 y 0 a 0 b 0 c 0 v 1"
scRow "n1 I jit" "true && X (control), folded if a && b;" "x 1 y 0 a 0 b 0 c 0 v 1" "x 1 y 0 a 0 b 0 c 0 v 1"
scRow "n1 I int" "true && X (control), folded if a && b;" "x 1 y 0 a 0 b 0 c 0 v 1" "x 1 y 0 a 0 b 0 c 0 v 1"
scRow "n1 N jit" "true && X (control), nested if a; if b;" "x 1 y 0 a 0 b 0 c 0 v 1" "x 1 y 0 a 0 b 0 c 0 v 1"
scRow "n1 N int" "true && X (control), nested if a; if b;" "x 1 y 0 a 0 b 0 c 0 v 1" "x 1 y 0 a 0 b 0 c 0 v 1"
scRow "n1 B jit" "true && X (control), if, two-statement body" "x 1 y 0 a 0 b 0 c 0 v 1" "x 1 y 0 a 0 b 0 c 0 v 1"
scRow "n1 B int" "true && X (control), if, two-statement body" "x 1 y 0 a 0 b 0 c 0 v 1" "x 1 y 0 a 0 b 0 c 0 v 1"
scRow "n2 A jit" "false || X (control), as =" "x 1 y 0 a 0 b 0 c 0 v 1" "x 1 y 0 a 0 b 0 c 0 v 1"
scRow "n2 A int" "false || X (control), as =" "x 1 y 0 a 0 b 0 c 0 v 1" "x 1 y 0 a 0 b 0 c 0 v 1"
scRow "n2 I jit" "false || X (control), folded if a && b;" "x 1 y 0 a 0 b 0 c 0 v 1" "x 1 y 0 a 0 b 0 c 0 v 1"
scRow "n2 I int" "false || X (control), folded if a && b;" "x 1 y 0 a 0 b 0 c 0 v 1" "x 1 y 0 a 0 b 0 c 0 v 1"
scRow "n2 B jit" "false || X (control), if, two-statement body" "x 1 y 0 a 0 b 0 c 0 v 1" "x 1 y 0 a 0 b 0 c 0 v 1"
scRow "n2 B int" "false || X (control), if, two-statement body" "x 1 y 0 a 0 b 0 c 0 v 1" "x 1 y 0 a 0 b 0 c 0 v 1"
scRow "c1 A jit" "false && X && Y, as =" "x 0 y 0 a 0 b 0 c 0 v 0" "x 0 y 0 a 0 b 0 c 0 v 0"
scRow "c1 A int" "false && X && Y, as =" "x 0 y 0 a 0 b 0 c 0 v 0" "x 0 y 0 a 0 b 0 c 0 v 0"
scRow "c1 I jit" "false && X && Y, folded if a && b;" "x 0 y 0 a 0 b 0 c 0 v 0" "x 0 y 0 a 0 b 0 c 0 v 0"
scRow "c1 I int" "false && X && Y, folded if a && b;" "x 0 y 0 a 0 b 0 c 0 v 0" "x 0 y 0 a 0 b 0 c 0 v 0"
scRow "c1 N jit" "false && X && Y, nested if a; if b;" "x 0 y 0 a 0 b 0 c 0 v 0" "x 0 y 0 a 0 b 0 c 0 v 0"
scRow "c1 N int" "false && X && Y, nested if a; if b;" "x 0 y 0 a 0 b 0 c 0 v 0" "x 0 y 0 a 0 b 0 c 0 v 0"
scRow "c1 B jit" "false && X && Y, if, two-statement body" "x 0 y 0 a 0 b 0 c 0 v 0" "x 0 y 0 a 0 b 0 c 0 v 0"
scRow "c1 B int" "false && X && Y, if, two-statement body" "x 0 y 0 a 0 b 0 c 0 v 0" "x 0 y 0 a 0 b 0 c 0 v 0"
scRow "c2 A jit" "true || X || Y, as =" "x 0 y 0 a 0 b 0 c 0 v 1" "x 0 y 0 a 0 b 0 c 0 v 1"
scRow "c2 A int" "true || X || Y, as =" "x 0 y 0 a 0 b 0 c 0 v 1" "x 0 y 0 a 0 b 0 c 0 v 1"
scRow "c2 I jit" "true || X || Y, folded if a && b;" "x 0 y 0 a 0 b 0 c 0 v 1" "x 0 y 0 a 0 b 0 c 0 v 1"
scRow "c2 I int" "true || X || Y, folded if a && b;" "x 0 y 0 a 0 b 0 c 0 v 1" "x 0 y 0 a 0 b 0 c 0 v 1"
scRow "c2 B jit" "true || X || Y, if, two-statement body" "x 0 y 0 a 0 b 0 c 0 v 1" "x 0 y 0 a 0 b 0 c 0 v 1"
scRow "c2 B int" "true || X || Y, if, two-statement body" "x 0 y 0 a 0 b 0 c 0 v 1" "x 0 y 0 a 0 b 0 c 0 v 1"
scRow "m1 A jit" "a || b && c, a=1 b=1 c=0, as =" "x 0 y 0 a 1 b 0 c 1 v 0" "x 0 y 0 a 1 b 0 c 1 v 0"  # the old road retired, 2026-10-13
scRow "m1 A int" "a || b && c, a=1 b=1 c=0, as =" "x 0 y 0 a 1 b 0 c 1 v 0" "x 0 y 0 a 1 b 0 c 1 v 0"  # the old road retired, 2026-10-13
scRow "m1 I jit" "a || b && c, a=1 b=1 c=0, folded if a && b;" "x 0 y 0 a 1 b 0 c 1 v 0" "x 0 y 0 a 1 b 0 c 1 v 0"  # the old road retired, 2026-10-13
scRow "m1 I int" "a || b && c, a=1 b=1 c=0, folded if a && b;" "x 0 y 0 a 1 b 0 c 1 v 0" "x 0 y 0 a 1 b 0 c 1 v 0"  # the old road retired, 2026-10-13
scRow "m1 B jit" "a || b && c, a=1 b=1 c=0, if, two-statement body" "x 0 y 0 a 1 b 0 c 1 v 0" "x 0 y 0 a 1 b 0 c 1 v 0"  # the old road retired, 2026-10-13
scRow "m1 B int" "a || b && c, a=1 b=1 c=0, if, two-statement body" "x 0 y 0 a 1 b 0 c 1 v 0" "x 0 y 0 a 1 b 0 c 1 v 0"  # the old road retired, 2026-10-13
scRow "k1 A jit" "fF() && X, fF returns 0, as =" "x 0 y 0 a 1 b 0 c 0 v 0" "x 0 y 0 a 1 b 0 c 0 v 0"
scRow "k1 A int" "fF() && X, fF returns 0, as =" "x 0 y 0 a 1 b 0 c 0 v 0" "x 0 y 0 a 1 b 0 c 0 v 0"
scRow "k1 I jit" "fF() && X, fF returns 0, folded if a && b;" "x 0 y 0 a 1 b 0 c 0 v 0" "x 0 y 0 a 1 b 0 c 0 v 0"
scRow "k1 I int" "fF() && X, fF returns 0, folded if a && b;" "x 0 y 0 a 1 b 0 c 0 v 0" "x 0 y 0 a 1 b 0 c 0 v 0"
scRow "k1 N jit" "fF() && X, fF returns 0, nested if a; if b;" "x 0 y 0 a 1 b 0 c 0 v 0" "x 0 y 0 a 1 b 0 c 0 v 0"
scRow "k1 N int" "fF() && X, fF returns 0, nested if a; if b;" "x 0 y 0 a 1 b 0 c 0 v 0" "x 0 y 0 a 1 b 0 c 0 v 0"
scRow "k1 B jit" "fF() && X, fF returns 0, if, two-statement body" "x 0 y 0 a 1 b 0 c 0 v 0" "x 0 y 0 a 1 b 0 c 0 v 0"
scRow "k1 B int" "fF() && X, fF returns 0, if, two-statement body" "x 0 y 0 a 1 b 0 c 0 v 0" "x 0 y 0 a 1 b 0 c 0 v 0"
scRow "k2 A jit" "fT() || X, fT returns 1, as =" "x 0 y 0 a 1 b 0 c 0 v 1" "x 0 y 0 a 1 b 0 c 0 v 1"
scRow "k2 A int" "fT() || X, fT returns 1, as =" "x 0 y 0 a 1 b 0 c 0 v 1" "x 0 y 0 a 1 b 0 c 0 v 1"
scRow "k2 I jit" "fT() || X, fT returns 1, folded if a && b;" "x 0 y 0 a 1 b 0 c 0 v 1" "x 0 y 0 a 1 b 0 c 0 v 1"
scRow "k2 I int" "fT() || X, fT returns 1, folded if a && b;" "x 0 y 0 a 1 b 0 c 0 v 1" "x 0 y 0 a 1 b 0 c 0 v 1"
scRow "k2 B jit" "fT() || X, fT returns 1, if, two-statement body" "x 0 y 0 a 1 b 0 c 0 v 1" "x 0 y 0 a 1 b 0 c 0 v 1"
scRow "k2 B int" "fT() || X, fT returns 1, if, two-statement body" "x 0 y 0 a 1 b 0 c 0 v 1" "x 0 y 0 a 1 b 0 c 0 v 1"
#  RE-PINNED to intended (SEQ 340, falseResultTruthy cured): kant names trueResult / falseResult now resolve to registered
#  nodes valued as the sentinels (GroupControl.twk setBaseRegistries) -- both roads read falseResult false, trueResult true.
scRow "k3 A jit" "fF() && X, fF returns falseResult, as =" "x 0 y 0 a 1 b 0 c 0 v 0" "x 0 y 0 a 1 b 0 c 0 v 0"
scRow "k3 A int" "fF() && X, fF returns falseResult, as =" "x 0 y 0 a 1 b 0 c 0 v 0" "x 0 y 0 a 1 b 0 c 0 v 0"
scRow "k3 I jit" "fF() && X, fF returns falseResult, folded if a && b;" "x 0 y 0 a 1 b 0 c 0 v 0" "x 0 y 0 a 1 b 0 c 0 v 0"
scRow "k3 I int" "fF() && X, fF returns falseResult, folded if a && b;" "x 0 y 0 a 1 b 0 c 0 v 0" "x 0 y 0 a 1 b 0 c 0 v 0"
scRow "k3 N jit" "fF() && X, fF returns falseResult, nested if a; if b;" "x 0 y 0 a 1 b 0 c 0 v 0" "x 0 y 0 a 1 b 0 c 0 v 0"
scRow "k3 N int" "fF() && X, fF returns falseResult, nested if a; if b;" "x 0 y 0 a 1 b 0 c 0 v 0" "x 0 y 0 a 1 b 0 c 0 v 0"
scRow "k3 B jit" "fF() && X, fF returns falseResult, if, two-statement body" "x 0 y 0 a 1 b 0 c 0 v 0" "x 0 y 0 a 1 b 0 c 0 v 0"
scRow "k3 B int" "fF() && X, fF returns falseResult, if, two-statement body" "x 0 y 0 a 1 b 0 c 0 v 0" "x 0 y 0 a 1 b 0 c 0 v 0"
scRow "k4 A jit" "fT() || X, fT returns trueResult, as =" "x 0 y 0 a 1 b 0 c 0 v 1" "x 0 y 0 a 1 b 0 c 0 v 1"
scRow "k4 A int" "fT() || X, fT returns trueResult, as =" "x 0 y 0 a 1 b 0 c 0 v 1" "x 0 y 0 a 1 b 0 c 0 v 1"
scRow "k4 I jit" "fT() || X, fT returns trueResult, folded if a && b;" "x 0 y 0 a 1 b 0 c 0 v 1" "x 0 y 0 a 1 b 0 c 0 v 1"
scRow "k4 I int" "fT() || X, fT returns trueResult, folded if a && b;" "x 0 y 0 a 1 b 0 c 0 v 1" "x 0 y 0 a 1 b 0 c 0 v 1"
scRow "k4 B jit" "fT() || X, fT returns trueResult, if, two-statement body" "x 0 y 0 a 1 b 0 c 0 v 1" "x 0 y 0 a 1 b 0 c 0 v 1"
scRow "k4 B int" "fT() || X, fT returns trueResult, if, two-statement body" "x 0 y 0 a 1 b 0 c 0 v 1" "x 0 y 0 a 1 b 0 c 0 v 1"
#  RE-PINNED to intended (SEQ 340, falseResultTruthy cured): kant names trueResult / falseResult now resolve to registered
#  nodes valued as the sentinels (GroupControl.twk setBaseRegistries) -- both roads read falseResult false, trueResult true.
#  s1-s4 (SEQ 339): the bare sentinels, no call -- falseResultTruthy's certificate with k3, k4 and exprPinT S3.
scRow "s1 I jit" "if falseResult;, bare sentinel" "x 0 y 0 a 0 b 0 c 0 v 0" "x 0 y 0 a 0 b 0 c 0 v 0"
scRow "s1 I int" "if falseResult;, bare sentinel" "x 0 y 0 a 0 b 0 c 0 v 0" "x 0 y 0 a 0 b 0 c 0 v 0"
scRow "s2 I jit" "if trueResult;, bare sentinel" "x 0 y 0 a 0 b 0 c 0 v 1" "x 0 y 0 a 0 b 0 c 0 v 1"
scRow "s2 I int" "if trueResult;, bare sentinel" "x 0 y 0 a 0 b 0 c 0 v 1" "x 0 y 0 a 0 b 0 c 0 v 1"
scRow "s3 A jit" "scR = falseResult; read back, bare sentinel" "x 0 y 0 a 0 b 0 c 0 v 0" "x 0 y 0 a 0 b 0 c 0 v 0"
scRow "s3 A int" "scR = falseResult; read back, bare sentinel" "x 0 y 0 a 0 b 0 c 0 v 0" "x 0 y 0 a 0 b 0 c 0 v 0"
scRow "s4 A jit" "scR = trueResult; read back, bare sentinel" "x 0 y 0 a 0 b 0 c 0 v 1" "x 0 y 0 a 0 b 0 c 0 v 1"
scRow "s4 A int" "scR = trueResult; read back, bare sentinel" "x 0 y 0 a 0 b 0 c 0 v 1" "x 0 y 0 a 0 b 0 c 0 v 1"

#  ⚑ jitBlock*T -- SEQ 344 (2026-10-12): a bare BlocK in an action body crashed the jit. jitExecBlock found the body by a
#  tag search for "BlocK" (tok's `BlocK:;`), and the body's own mention mints a child tagged BlocK with no method, so the jit
#  called address 0 (exit 139). One process per fixture, jitted (testing, refire) then interpreted. Born red at 139; cured when
#  jitExecBlock reaches the body as an artifact through actionBlocK() (the property list, stroke 3).
_bjv () { tr -s ' ' < "$T/$1.e" | awk -v k="$2" '$1=="BJ" && $2==k {print $4; exit}'; }
for _bj in jitBlockCallT jitBlockNameT; do
    run2 $_bj "$T/$_bj.o" "$T/$_bj.e"; _bje=$?
    kindRow "$_bj jitted, exit"                 "$_bje"                                  "0"   # born red: 139
    kindRow "$_bj sentinel, lines"              "$(grep -c '^BJ SENTINEL' "$T/$_bj.e")"  "1"
    kindRow "$_bj jitted refire, pz"            "$(_bjv $_bj jit)"                        "7"
    kindRow "$_bj interpreted, pz"              "$(_bjv $_bj int)"                        "7"
done
#  the CONTROL: the rule reached through Grokking["BlocK"], no bare name -- exit 0 before and after. pz is the star-call's:
#  switch off the old road loses the call (0, BC4's (P) row), switch on 7.
run2 jitBlockCtlT "$T/jitBlockCtlT.o" "$T/jitBlockCtlT.e"; _bje=$?
kindRow "jitBlockCtlT jitted, exit (control)"   "$_bje"                                       "0"
kindRow "jitBlockCtlT sentinel, lines"          "$(grep -c '^BJ SENTINEL' "$T/jitBlockCtlT.e")" "1"
kindRow "jitBlockCtlT jitted refire, pz"        "$(_bjv jitBlockCtlT jit)"  "7"  # intended 7 -- the old road retired, 2026-10-13
kindRow "jitBlockCtlT interpreted, pz"          "$(_bjv jitBlockCtlT int)"  "7"  # intended 7 -- the old road retired, 2026-10-13

#  ⚑ unaryNoTargetT -- SEQ 347 R4: a binary operator in a prefix position (`x &= y` read as `x & (= y)`). Intended on both
#  switches: exit 0 and the statement refused by name. Today switch on exits 139 (runOPaccum's acU arm calls opAssign as a
#  unary); switch off the old road refuses `&` by name.
run2 unaryNoTargetT "$T/ut.o" "$T/ut.e"; _ute=$?
fdRow "unaryNoTargetT x &= y, exit" "$_ute" "139" "0"  # the old road retired, 2026-10-13
fdRow "unaryNoTargetT x &= y, refused by name, lines" "$(grep -c '^REFUSED' "$T/ut.e")" "0" "1"  # the old road retired, 2026-10-13

#  ⚑ opMixT -- SEQ 347 R3 (Tony, 2026-10-12): mixed operands. Count / NUMBER left reads a STRING / TOKEN right as its count;
#  STRING / TOKEN left concatenates. Cells "text datA": jitF first fire into a no-kind target, jitR refire (kept kind), int,
#  int2. Today every cell reads the target's own tag and kind 0: interpreted refuses, the jit stores with no kind.
run2 opMixT "$T/om.o" "$T/om.e"; check "opMixT runs" 0 $?
sentinel "opMixT sentinel" "$T/om.e" "OPMIX SENTINEL"
_omv () { tr -s ' ' < "$T/om.e" | awk -v k="$1" -v c="$2" '$1=="OM"{m=($2==k && $3==c); next} $1=="OMV" && m {print $2" "$3; exit}'; }
#  the TOKENs themselves (SEQ 350 step 0): each is a TOKENize rule's label via tell -- its text alone, kind 14. H7: one minted
#  through getLine instead reads "12\n" (its terminator) and goes red by value.
kindRow "opMixT T1 tk12, text kind" "$(_omv T1 tk12)" "12 14"
kindRow "opMixT T2 tkab, text kind" "$(_omv T2 tkab)" "ab 14"
kindRow "opMixT T3 tkcd, text kind" "$(_omv T3 tkcd)" "cd 14"
fdRow "opMixT L1 3 + "12", jitF" "$(_omv L1 jitF)" "o1J 0" "5 5"
fdRow "opMixT L1 3 + "12", jitR" "$(_omv L1 jitR)" "o1J 0" "5 5"
fdRow "opMixT L1 3 + "12", int" "$(_omv L1 int)" "o1I 0" "5 5"
fdRow "opMixT L1 3 + "12", int2" "$(_omv L1 int2)" "o1I 0" "5 5"
fdRow "opMixT L2 3.5 + "12", jitF" "$(_omv L2 jitF)" "o2J 0" "5.5 9"
fdRow "opMixT L2 3.5 + "12", jitR" "$(_omv L2 jitR)" "o2J 0" "5.5 9"
fdRow "opMixT L2 3.5 + "12", int" "$(_omv L2 int)" "o2I 0" "5.5 9"
fdRow "opMixT L2 3.5 + "12", int2" "$(_omv L2 int2)" "o2I 0" "5.5 9"
fdRow "opMixT L3 "12" + 3, jitF" "$(_omv L3 jitF)" "o3J 0" "123 13"
fdRow "opMixT L3 "12" + 3, jitR" "$(_omv L3 jitR)" "o3J 0" "123 13"
fdRow "opMixT L3 "12" + 3, int" "$(_omv L3 int)" "o3I 0" "123 13"
fdRow "opMixT L3 "12" + 3, int2" "$(_omv L3 int2)" "o3I 0" "123 13"
fdRow "opMixT L4 "ab" + "cd", jitF" "$(_omv L4 jitF)" "o4J 0" "abcd 13"
fdRow "opMixT L4 "ab" + "cd", jitR" "$(_omv L4 jitR)" "o4J 0" "abcd 13"
fdRow "opMixT L4 "ab" + "cd", int" "$(_omv L4 int)" "o4I 0" "abcd 13"
fdRow "opMixT L4 "ab" + "cd", int2" "$(_omv L4 int2)" "o4I 0" "abcd 13"
fdRow "opMixT L5 3 + tok12, jitF" "$(_omv L5 jitF)" "o5J 0" "5 5"
fdRow "opMixT L5 3 + tok12, jitR" "$(_omv L5 jitR)" "o5J 0" "5 5"
fdRow "opMixT L5 3 + tok12, int" "$(_omv L5 int)" "o5I 0" "5 5"
fdRow "opMixT L5 3 + tok12, int2" "$(_omv L5 int2)" "o5I 0" "5 5"
fdRow "opMixT L6 3.5 + tok12, jitF" "$(_omv L6 jitF)" "o6J 0" "5.5 9"
fdRow "opMixT L6 3.5 + tok12, jitR" "$(_omv L6 jitR)" "o6J 0" "5.5 9"
fdRow "opMixT L6 3.5 + tok12, int" "$(_omv L6 int)" "o6I 0" "5.5 9"
fdRow "opMixT L6 3.5 + tok12, int2" "$(_omv L6 int2)" "o6I 0" "5.5 9"
fdRow "opMixT L7 tok12 + 3, jitF" "$(_omv L7 jitF)" "o7J 0" "123 13"
fdRow "opMixT L7 tok12 + 3, jitR" "$(_omv L7 jitR)" "o7J 0" "123 13"
fdRow "opMixT L7 tok12 + 3, int" "$(_omv L7 int)" "o7I 0" "123 13"
fdRow "opMixT L7 tok12 + 3, int2" "$(_omv L7 int2)" "o7I 0" "123 13"
fdRow "opMixT L8 tokab + tokcd, jitF" "$(_omv L8 jitF)" "o8J 0" "abcd 13"
fdRow "opMixT L8 tokab + tokcd, jitR" "$(_omv L8 jitR)" "o8J 0" "abcd 13"
fdRow "opMixT L8 tokab + tokcd, int" "$(_omv L8 int)" "o8I 0" "abcd 13"
fdRow "opMixT L8 tokab + tokcd, int2" "$(_omv L8 int2)" "o8I 0" "abcd 13"

#  stylesT -- M5 (Tony, 2026-11-05; docs/m5Recon.md): IncantForms/Controls/styles' colours and fonts, realised through the real paths, read BY PIXEL and by the font NSFont reports. The file is NOT on the default search list until defineCapture B2 lands. H7: the # skip removed.
_stF=$(ip stylesT)
perl -e 'alarm 30; exec @ARGV' "$B" "$_stF" > "$T/st.o" 2> "$T/st.e"; _stX=$?
_ofeq "stylesT exit status" "$_stX" "0"
_ofeq "stylesT sentinel" "$(grep -c '^ST SENTINEL' "$T/st.e")" "1"
_stp () { grep "^=== pixelAt $1 " "$T/st.o" | sed 's/.* = //; s/ ===.*//'; }
#  ST-1 RE-PINNED 2026-11-12 (Tony's ruling of that day): the styles file searches cOLOr and fONTs itself, so a style can hold a colour by name (color:=red).
#  "Loaded but not searched" therefore no longer exists: once styles is included, wall is found and drawn. Before: r0 g0 b0 a0 on both canvases and 2 errors.
#  The not-loaded half is unchanged and is the control: nothing drawn, and the one error names wall.
_ofeq "stylesT ST-1 not loaded: wall is not found, nothing drawn; once styles is included wall is found and drawn (the file searches its own colours)" "$(_stp stPreCanvas) / $(_stp stPre2Canvas) $(grep -c '^getColor: ERROR could not find wall' "$T/st.e")" "r0 g0 b0 a0 / r247 g232 b170 a255 1"
#  ST-2 RE-PINNED 2026-11-23 (SEQ 758): cOLOr gained midBlue (Tony: the default selection colour), 14 -> 15. Nothing else in the row moved.
_ofeq "stylesT ST-2 searched explicitly, the registries hold 15 and 7" "$(grep '^ST counts' "$T/st.e" | xargs)" "ST counts colours= 15 fonts= 7"
_ofeq "stylesT ST-3 setColor: a bare hex and a # hex realise alike" "$(_stp stBareCanvas) / $(_stp stHashCanvas)" "r255 g0 b0 a255 / r255 g0 b0 a255"
_ofeq "stylesT ST-4 five hex characters after the # still refuse: the skip takes the #, nothing more" "$(_stp stBadCanvas) $(grep -c '^ERROR: expected a six character hex string not:12345' "$T/st.o")" "r0 g0 b0 a0 1"
for _stc in "red r239 g43 b45" "blue r0 g81 b186" "lightBlue r206 g255 b255" "lightGreen r175 g211 b120" "radialGreen r175 g211 b120" "green r0 g158 b15" "paleGray r241 g241 b241" "gray r214 g216 b211" "darkerGray r175 g188 b191" "wall r247 g232 b170" "white r255 g255 b255" "black r0 g0 b0" "saberBrown r230 g209 b162" "darkBrown r107 g71 b20"; do
    _ofeq "stylesT colour ${_stc%% *}" "$(_stp "can${_stc%% *}")" "${_stc#* } a255"
done
_stf () { grep "^FONT $1 " "$T/st.e" | sed "s/^FONT $1 //"; }
_ofeq "stylesT font courierFont" "$(_stf courierFont)" "family=Courier New size=24 bold=1"
_ofeq "stylesT font titleFont" "$(_stf titleFont)" "family=Palatino size=24 bold=1"
_ofeq "stylesT font headerFont" "$(_stf headerFont)" "family=Palatino size=14 bold=1"
_ofeq "stylesT font normalFont (bold off, the sibling)" "$(_stf normalFont)" "family=Palatino size=14 bold=0"
_ofeq "stylesT font copperFont" "$(_stf copperFont)" "family=Copperplate size=12 bold=0"
_ofeq "stylesT font defaultFont" "$(_stf defaultFont)" "family=Helvetica size=10 bold=0"
#  Its family is not on every machine, and on this one it falls back to the system font, not bold, silently (H3: the size is what the file controls).
_ofeq "stylesT font EBgaramondFont: the size arrives" "$(_stf EBgaramondFont | sed 's/.*size=\([0-9]*\).*/\1/')" "18"
_ofeq "stylesT ST-5 PINNED DEFECT, defineCapture's family, why the file is off the default search list: an attribute red=5 writes the colour" "$(grep '^ST capture red' "$T/st.e" | xargs)" "ST capture red kind= 5 value= 5"
#  ⚑ fillHeldT, fillCostT -- M3 (Tony, SEQ 535 R1, SEQ 542 R0-R2). PINNED ON TRUNK BEFORE THE BUILD. No colour cache: a colour is parsed when it is drawn; fillColor:=wall draws the field := holds, never a lookup by name.
_fhF=$(ip fillHeldT)
perl -e 'alarm 20; exec @ARGV' "$B" "$_fhF" > "$T/fh.o" 2> "$T/fh.e"; _fhx=$?
_fhl () { grep "^FH $1" "$T/fh.o" | sed "s/^FH $1 *//; s/ *$//"; }
_ofeq "fillHeldT exit / sentinel" "$_fhx $(grep -c '^FILLHELD SENTINEL' "$T/fh.o")" "0 1"
_ofeq "fillHeldT the control: a colour before any draw reads kind 14, its text" "$(_fhl 'pre kind')" "14 value #0000ff"
_fhpx () { grep '^=== pixelAt '"$1" "$T/fh.o" "$T/fh.e" 2>/dev/null | sed 's/.*= \(r[0-9]* g[0-9]* b[0-9]* a[0-9]*\) ===.*/\1/' | tr '\n' '/'; }
_ofeq "fillHeldT a quoted name still looks up (the control)" "$(_fhpx fhNameCanvas)" "r0 g255 b0 a255/"
_ofeq "fillHeldT := with no nearer field draws its colour (non-zero sibling)" "$(_fhpx fhPreCanvas)" "r0 g0 b255 a255/"
_ofeq "fillHeldT two walls, really: the near define minted its own (anti-vacuity, defineCapture)" "$(_fhl 'two walls:')" "near #0000ff far #ff0000"
fdRow "fillHeldT fillColor:=wall, a nearer wall in scope: the held field, then the held field's new value" "$(_fhpx fhCanvas)" "r0 g0 b255 a255/r0 g0 b255 a255/" "r255 g0 b0 a255/r0 g255 b0 a255/"
fdRow "fillHeldT the nearer wall is what a lookup would have found, and a draw leaves it" "$(_fhl 'nearest wall by name') / $(_fhl 'nearest wall unmoved')" "#0000ff / walldata type has no toString() method" "#0000ff / #0000ff"
fdRow "fillHeldT a draw leaves the colour readable" "$(_fhl 'readable after a draw,')" "kind 10 value fhPredata type has no toString() method" "kind 14 value #0000ff"
fdRow "fillHeldT a draw notifies no listener" "$(_fhl 'listener after a draw')" "fhHeardata type has no toString() method" "7"
#  R2: maximum resident size, the loop with displayFillRT against the loop without, over the million, to the nearest 8 bytes. Two truncateString(x,2) in setColor, malloc(3) and never freed, are 16 + 16.
_fcF=$(ip fillCostT); sed '/^            displayFillRT(fcCanvas);$/d' "$_fcF" > "$T/fc0"
_fcr () { /usr/bin/time -l perl -e 'alarm 60; exec @ARGV' "$B" "$1" 2>&1 >/dev/null | awk '/maximum resident/{print $1}'; }
_fcA=$(_fcr "$T/fc0"); _fcB=$(_fcr "$_fcF")
_ofeq "fillCostT anti-vacuity: both loops ran" "$( [ -n "$_fcA" ] && [ -n "$_fcB" ] && [ "$_fcA" -gt 1000000 ] && echo ran)" "ran"
fdRow "fillCostT bytes each colour parse costs" "$(( ( (_fcB - _fcA) / 1000000 + 4 ) / 8 * 8 ))" "32" "0"
#  ⚑ fillPageT RETIRED FROM pop.sh BY MAPPING, 2026-11-07 (Tony: drawing rows live in one place, genLadder/formsPop.sh). Each row, and its new home:
#    fillPageT exit / sentinel  -> formsPop, same label
#    fillPageT FP-1 firstLight at (300,450) paints wall at its own top-left, page (5,5)  -> formsPop, same label
#    fillPageT FP-2 a child, words, paints white inside its frame, page (5,100)  -> formsPop, same label
#    fillPageT FP-3 just above words, page (5,29), reads wall: the child's fill stays inside  -> formsPop, same label
#    fillPageT FP-4 just below words, page (5,166), reads wall  -> formsPop, same label
#    fillPageT FP-5 the flip: the band at the top of the form paints the top of the bitmap, page (5,2)  -> formsPop, same label
#    fillPageT FP-6 the flip's pair: the bottom of the form reads wall, page (5,97)  -> formsPop, same label
#    fillPageT FP-7 the handed-down display is a property: words and bar keep their list length across makeDisplay  -> formsPop, same label
#    fillPageT a child takes the top's context: no child refuses no display  -> formsPop, same label
#  ⚑ fillReadT -- a reader for fill= (SEQ 547 recon, SEQ 549 R0-R3). PINNED ON TRUNK, BORN RED, BEFORE THE BUILD. The field's own fill first, then its style's fillColor; a # value parsed where it sits, on both; any other plain value looked up by name at draw, a miss refusing by name; fill not inherited.
_frF=$(ip fillReadT)
perl -e 'alarm 20; exec @ARGV' "$B" "$_frF" > "$T/fr.o" 2> "$T/fr.e"; _frx=$?
_frp () { grep "^=== pixelAt $1 " "$T/fr.o" | sed 's/^.* = //; s/ ===$/\//' | tr -d '\n'; }
_frr () { grep "^displayFill: REFUSING $1 " "$T/fr.e" | sed "s/^displayFill: REFUSING $1 -- //"; }
_ofeq "fillReadT exit / sentinel" "$_frx $(grep -c '^FILLREAD SENTINEL' "$T/fr.o")" "0 1"
_ofeq "fillReadT what each spelling holds, on fill" "$(grep '^FR kind held' "$T/fr.o" | xargs)" "FR kind held 6 quoted 13 late 13 copy 14 hex 14 white 14"
_ofeq "fillReadT what each spelling holds, on fillColor" "$(grep '^FR kind style held' "$T/fr.o" | xargs)" "FR kind style held 6 quoted 13 late 13 copy 14 hex 14 white 14"
fdRow "fillReadT fill:=wall draws the held field" "$(_frp frHeldF)" "r0 g0 b0 a0/" "r255 g0 b0 a255/"
fdRow "fillReadT fill=quoted looks up by name" "$(_frp frQuoteF)" "r0 g0 b0 a0/" "r0 g255 b0 a255/"
fdRow "fillReadT fill=a name with no value at define looks up at draw" "$(_frp frLateF)" "r0 g0 b0 a0/" "r0 g255 b255 a255/"
fdRow "fillReadT fill=wall, a value copy, draws the hex it holds" "$(_frp frCopyF)" "r0 g0 b0 a0/" "r255 g0 b0 a255/"
fdRow "fillReadT fill=#00ff00 draws where it sits" "$(_frp frHexF)" "r0 g0 b0 a0/" "r0 g255 b0 a255/"
fdRow "fillReadT fill=white, the colour file on the list: a copy of the hex draws" "$(_frp frWhiteF)" "r0 g0 b0 a0/" "r255 g255 b255 a255/"
_ofeq "fillReadT fillColor:=wall still draws the held field" "$(_frp frHeldS)" "r255 g0 b0 a255/"
_ofeq "fillReadT fillColor=quoted still looks up by name" "$(_frp frQuoteS)" "r0 g255 b0 a255/"
_ofeq "fillReadT fillColor=a name with no value at define still looks up at draw" "$(_frp frLateS)" "r0 g255 b255 a255/"
fdRow "fillReadT fillColor=wall, a value copy, draws the hex it holds" "$(_frp frCopyS)" "r0 g0 b0 a0/" "r255 g0 b0 a255/"
fdRow "fillReadT fillColor=#00ff00 draws where it sits" "$(_frp frHexS)" "r0 g0 b0 a0/" "r0 g255 b0 a255/"
fdRow "fillReadT fillColor=white, the colour file on the list: a copy of the hex draws" "$(_frp frWhiteS)" "r0 g0 b0 a0/" "r255 g255 b255 a255/"
_ofeq "fillReadT a miss on fill draws nothing and names the colour" "$(_frp frMissF) $(grep -c '^getColor: ERROR could not find frNoSuch$' "$T/fr.e")" "r0 g0 b0 a0/ 2"
fdRow "fillReadT a miss on fill refuses as fill" "$(_frr frMissF)" "its style names no fillColor component" "fill names no colour that could be realised"
#  RE-PINNED 2026-11-14 (SEQ 657, Tony R1): a style spells its fill fill and is merged into the field, so a miss through a style is refused under the name fill; "fillColor names no colour" was the retired spelling's wording.
_ofeq "fillReadT a miss on a style's fill refuses as fill" "$(_frp frMissS) $(_frr frMissS)" "r0 g0 b0 a0/ fill names no colour that could be realised"
fdRow "fillReadT fill=off refuses by name until its form is repaired (R3)" "$(_frp frOffF) $(_frr frOffF) $(grep -c '^getColor: ERROR could not find off$' "$T/fr.e")" "r0 g0 b0 a0/ its style names no fillColor component 0" "r0 g0 b0 a0/ fill names no colour that could be realised 1"
fdRow "fillReadT a bare fill names no colour and refuses" "$(_frp frBareF) $(_frr frBareF)" "r0 g0 b0 a0/ its style names no fillColor component" "r0 g0 b0 a0/ fill names no colour that could be realised"
#  RE-PINNED 2026-11-14 (SEQ 657, F-156): the floor no longer reads a held style, so a field with no fill of its own is refused as "it names no fill"; "its style names no fillColor component" went with the read. This row and the R1 child row below.
_ofeq "fillReadT neither fill nor style refuses by name" "$(_frp frNeither) $(_frr frNeither)" "r0 g0 b0 a0/ it names no fill"
fdRow "fillReadT precedence: a field's own fill over its style's fillColor" "$(_frp frBoth)" "r0 g0 b0 a0/" "r0 g255 b0 a255/"
fdRow "fillReadT precedence's control: the same style with no own fill draws the style" "$(_frp frStyleOnly)" "r0 g0 b0 a0/" "r0 g0 b255 a255/"
_ofeq "fillReadT the child's parent really is the filled field (anti-vacuity for R1)" "$(grep '^FR kid parent' "$T/fr.o" | xargs)" "FR kid parent is mom frMom"
fdRow "fillReadT R1 the filled parent draws (non-zero sibling)" "$(_frp frMom)" "r0 g0 b0 a0/" "r255 g0 b0 a255/"
_ofeq "fillReadT R1 a child of a filled field draws no fill" "$(_frp frKid) $(_frr frKid)" "r0 g0 b0 a0/ it names no fill"
fdRow "fillReadT R1 a styled child draws its style, not the parent's fill" "$(_frp frKidStyled)" "r0 g0 b0 a0/" "r0 g0 b255 a255/"
fdRow "fillReadT R1 a child's own fill draws its own" "$(_frp frKidOwn)" "r0 g0 b0 a0/" "r0 g255 b0 a255/"
_ofeq "fillReadT a draw leaves the copied value readable" "$(grep '^FR copy readable' "$T/fr.o" | xargs)" "FR copy readable after a draw, kind 14 value #ff0000"
fdRow "fillReadT after a write to the source: fill:= follows it" "$(_frp frMoveHeld)" "r0 g0 b0 a0/r0 g0 b0 a0/" "r255 g0 b0 a255/r0 g0 b255 a255/"
fdRow "fillReadT after a write to the source: plain fill= stays the copy" "$(_frp frMoveCopy)" "r0 g0 b0 a0/r0 g0 b0 a0/" "r255 g0 b0 a255/r255 g0 b0 a255/"
#  ⚑ reframeT -- forms step 6, stroke 1 (Tony's design of 2026-11-07; SEQ 626 W1, 2026-11-11): setFrame takes a request holding form:=, lays out a COPY
#  and returns it; the definition is never written, so every run is a fresh run. Six shapes, the six of docs/setFrameProbes/secondRun.sh, where a second
#  in-place run multiplied down=3 (6 cells -> 18) and a percent was overwritten. Layout rows, so they live here, not in formsPop.
_rfF=$(ip reframeT)
perl -e 'alarm 30; exec @ARGV' "$B" "$_rfF" > "$T/rf.o" 2> "$T/rf.e"; _rfx=$?
_rfb () { sed -n "/^RF-$1 $3 /,/^RF-$2 $3 /p" "$T/rf.o" | sed '1d;$d'; }
_ofeq "reframeT exit / sentinel" "$_rfx $(grep -c '^REFRAME SENTINEL' "$T/rf.e")" "0 1"
_rfSame=""; _rfTwice=""; _rfLaid=""
for _rfs in pSimple pSumple pPct pTri pStar pNest pDeep pOver pStack pBare; do
    _rfd1=$(_rfb DEF-BEFORE RUN1 ${_rfs}Req); _rfd2=$(_rfb DEF-AFTER END ${_rfs}Req)
    _rfr1=$(_rfb RUN1 RUN2 ${_rfs}Req); _rfr2=$(_rfb RUN2 DEF-AFTER ${_rfs}Req)
    [ -n "$_rfd1" ] && [ "$_rfd1" = "$_rfd2" ] && _rfSame="$_rfSame$_rfs "
    [ -n "$_rfr1" ] && [ "$_rfr1" = "$_rfr2" ] && _rfTwice="$_rfTwice$_rfs "
    printf '%s' "$_rfr1" | grep -q 'w=[0-9]' && [ "$_rfr1" != "$_rfd1" ] && _rfLaid="$_rfLaid$_rfs "
done
_ofeq "reframeT RF-1 the definition reads the same before and after two runs (shapes that agree)" "$_rfSame" "pSimple pSumple pPct pTri pStar pNest pDeep pOver pStack pBare "
_ofeq "reframeT RF-2 a second run reads like the first (shapes whose two runs agree)" "$_rfTwice" "pSimple pSumple pPct pTri pStar pNest pDeep pOver pStack pBare "
_ofeq "reframeT RF-3 anti-vacuity: the returned copy carries frames (shapes whose run prints a width)" "$_rfLaid" "pSimple pSumple pPct pTri pStar pNest pDeep pOver pStack pBare "
_ofeq "reframeT RF-4 down=3 gives 6 cells on the first run and 6 on the second, not 18" "$(_rfb RUN1 RUN2 pTriReq | grep -c '^	t[AB] ') $(_rfb RUN2 DEF-AFTER pTriReq | grep -c '^	t[AB] ')" "6 6"
_ofeq "reframeT RF-5 a declared 50% is still a percent for the second run: half is 100 of 200 both times" "$(_rfb RUN1 RUN2 pPctReq | grep '^	half ' | sed 's/.*w=\([0-9]*\).*/\1/') $(_rfb RUN2 DEF-AFTER pPctReq | grep '^	half ' | sed 's/.*w=\([0-9]*\).*/\1/')" "100 100"
_ofeq "reframeT RF-6 a request with no form refuses by name" "$(grep -c '^setFrame: REFUSING pNoForm -- its request holds no form' "$T/rf.e") $(grep -c '^RF-NONE done' "$T/rf.o")" "1 2"
#  RE-PIN of RF-6 and the three shape lists (SEQ 626 W2, same day): the fixture gained pDeep and a second refused request, so "RF-NONE done" prints twice
#  and the lists gain pDeep. pDeep is five levels deep and is the row for copyDeep: on copyOf's copy the definition's own deep fields were framed.
#  STROKE 2 (W2): the request may hold frame:= a field of its own. The oracle for a resize is a FRESH RUN of a form declared at that size (pPct400).
#  RE-WORDED 2026-11-21 (G3 item 2, SEQ 729): a resize now goes through formFrames (frameStoreT, below). frame:= stays as a request's explicit frame,
#  the road placeForm hands a held form its host field by; RF-7 to RF-10 claim that road. Values unchanged.
_rff () { sed -n "/^RF-$1 $3 /,/^RF-$2 $3 /p" "$T/rf.o" | sed '1d;$d' | sed 's/^pPct400 /pPct /'; }
_ofeq "reframeT RF-7 a request's frame lays the top out as a fresh run would: pPct (declared 200 at 0,0) in a frame of 400 at 10,20 equals pPct400 laid out as declared" "$([ -n "$(_rff FRAME1 FRAME2 pPctWideReq)" ] && [ "$(_rff FRAME1 FRAME2 pPctWideReq)" = "$(_rff FRAME1 FRAME2 pPct400Req)" ] && echo same || echo differ) $(_rff FRAME1 FRAME2 pPctWideReq | grep '^	half ' | sed 's/.*w=\([0-9]*\).*/\1/')" "same 200"
_ofeq "reframeT RF-8 a second run with the request's frame reads like the first, and the definition still reads 200 wide at 0,0" "$([ "$(_rff FRAME1 FRAME2 pPctWideReq)" = "$(_rff FRAME2 FRAMEDEF pPctWideReq)" ] && echo same || echo differ) $(_rff FRAMEDEF FRAMEEND pPctWideReq | head -1)" "same pPct across x=0 y=0 width=200 height=100"
_ofeq "reframeT RF-9 a frame at 0,0 is a value, not an absence: pPct400 (declared at 10,20) in a frame of 300x60 at 0,0 puts rest at x=150, not 160" "$(_rff FRAME1 FRAME2 pPctZeroReq | grep '^	rest ' | sed 's/.*x=\([0-9-]*\) .*w=\([0-9]*\) h=\([0-9]*\).*/\1 \2 \3/')" "150 150 60"
_ofeq "reframeT RF-10 no frame given: the declared four stand (pPct400 at 10,20, 400 wide)" "$(_rff FRAME1 FRAME2 pPct400Req | head -1 | xargs)" "pPct x=10 y=20 w=400 h=100"
#  STROKE 3 (SEQ 626 W3, R4): a parent that NAMES overlay (and neither down nor across) overlays its children; a child's declared x and y are measured
#  from that parent. The shape lists above gain pOver, pStack and pBare (re-pinned with this sentence). pStack (down) and pBare (no direction) are the
#  controls. R3 as dispatched (no direction = overlay) was built first and moved descT DE-1, DE-4 and testSetFrame's sample: the old GUI's default with
#  no direction is DOWN (GUI/Details.twk "or !flexed down = true"), so the proposal's premise was wrong. RF-14 pins today's default; it is Tony's to re-rule.
_rfl () { _rfb RUN1 RUN2 $1 | sed 's/^[	 ]*//' | sed 's/ *$//' | tr '\n' '/'; }
_ofeq "reframeT RF-14 a parent naming NO direction stacks its children as down does, and their x and y are not read (the default; today's, and the old GUI's)" "$(_rfl pBareReq)" "pBare x=100 y=200 w=300 h=150/bA x=100 y=200 w=300 h=40/bB x=100 y=240 w=300 h=110/"
_ofeq "reframeT RF-12 overlay, parent at 100,200 300x150: a bare child fills it; x=10 y=20 lands at 110,220; x=0 y=0 at the origin; width=50% y=100; a child of a placed child is measured from that child" "$(_rfl pOverReq)" "pOver x=100 y=200 w=300 h=150/oFull x=100 y=200 w=300 h=150/oPlaced x=110 y=220 w=50 h=40/oZero x=100 y=200 w=30 h=30/oWide x=100 y=300 w=150 h=150/oInner x=300 y=205 w=80 h=80/oKid x=303 y=209 w=10 h=10/"
_ofeq "reframeT RF-13 the control: under down, declared x and y are not read and the children stack" "$(_rfl pStackReq)" "pStack x=100 y=200 w=300 h=150/sA x=100 y=200 w=300 h=40/sB x=100 y=240 w=300 h=110/"
_ofeq "reframeT RF-11 a frame lacking x and y refuses by name" "$(grep -c '^setFrame: REFUSING pPctShortReq -- its frame needs x, y, width and height' "$T/rf.e")" "1"
#  ⚑ frameStoreT -- G3 item 2 (built in the cheat, stroke 3b, SEQ 729; in utilities since the buy, 3c, SEQ 730; Tony ruled 2026-11-21): frames kept by form name in formFrames. setFrame reads its own
#  form's entry for the top field when the request names no frame, then clears it; a missing part keeps the declared value. keepFrame writes an entry
#  (a close); redrawWindow keeps the window's frame, then redraws (a resize, a click redraw). Mock events on firstLight, the window kept in flWin.
#  The fixture includes IncantForms/WorkingOn/cheat. The rows read laid-out frames only, so at the buy (3c) they must read the same with the include
#  dropped; the cheat row is a guard and retires then. Where descriptions is held (S1-S5), its line is read too: it follows its host field. H7 (run 2026-11-21, the store read disabled in the cheat): FS-2, FS-3, FS-4, FS-5, FS-7, FS-9 go red
#  (each reads declared). H7 of the frame-first gate (the store read even when the request names a frame): FS-10 goes red. A depth test (top
#  field only) was tried beside it and removed: its H7 stayed green, masked by this gate, since placeForm always hands a held form a frame.
#  SINCE THE BUY (3c, SEQ 730): no cheat include; the same rows read the same against utilities.
_fsF=$(ip frameStoreT)
perl -e 'alarm 60; exec @ARGV' env INCANT_NOVIEW=1 "$B" "$_fsF" > "$T/fs.o" 2> "$T/fs.e"; _fsx=$?
_fss () { sed -n "/^FS $1 /,/^FS /p" "$T/fs.o" | grep -E "^(firstLight|descriptions) |^	inside |^		descriptions " | sed 's/^[	 ]*//; s/ *$//' | tr '\n' '/'; }
_ofeq "frameStoreT exit / sentinel" "$_fsx $(grep -c '^FRAMESTORE SENTINEL' "$T/fs.e")" "0 1"
#  RETIRED AT THE BUY (3c, SEQ 730): "frameStoreT the cheat was reached" -- a guard for the cheat include, which is gone; nothing to map.
_ofeq "frameStoreT FS-1 a plain open with no entry: declared" "$(_fss S1)" "firstLight x=300 y=450 w=500 h=600/inside x=300 y=690 w=500 h=360/descriptions x=300 y=690 w=500 h=360/"
_ofeq "frameStoreT FS-2 a resize to 1200x800 lays out from the store; inside (60%) is 480" "$(_fss S2)" "firstLight x=300 y=450 w=1200 h=800/inside x=300 y=770 w=1200 h=480/descriptions x=300 y=770 w=1200 h=480/"
_ofeq "frameStoreT FS-3 a second resize, 900x500 at 100,100: the percent is right after two resizes, inside 300" "$(_fss S3)" "firstLight x=100 y=100 w=900 h=500/inside x=100 y=300 w=900 h=300/descriptions x=100 y=300 w=900 h=300/"
_ofeq "frameStoreT FS-4 A RESIZE THEN A REOPEN KEEPS THE SIZE: close keeps the window's frame, the reopen reads it" "$(_fss S5)" "firstLight x=100 y=100 w=900 h=500/inside x=100 y=300 w=900 h=300/descriptions x=100 y=300 w=900 h=300/"
_ofeq "frameStoreT FS-5 A RESIZE THEN A CLICK REDRAW KEEPS THE SIZE (the click swaps inside to okNote)" "$(_fss S6)" "firstLight x=100 y=100 w=900 h=500/inside x=100 y=300 w=900 h=300/"
_ofeq "frameStoreT FS-6 close firstLight, open descriptions: descriptions opens at its declared frame, not firstLight's" "$(_fss S7)" "descriptions x=500 y=200 w=500 h=600/"
_ofeq "frameStoreT FS-7 firstLight's entry was untouched by descriptions: the reopen reads 900x500 at 100,100" "$(_fss S8)" "firstLight x=100 y=100 w=900 h=500/inside x=100 y=300 w=900 h=300/"
_ofeq "frameStoreT FS-8 the read cleared the entry: an open with no event is declared" "$(_fss S9)" "firstLight x=300 y=450 w=500 h=600/inside x=300 y=690 w=500 h=360/"
_ofeq "frameStoreT FS-9 an entry holding only a width: width from the store, x y height declared" "$(_fss S10)" "firstLight x=300 y=450 w=700 h=600/inside x=300 y=690 w=700 h=360/"
_ofeq "frameStoreT FS-10 A HELD FORM NEVER READS THE STORE (a request's frame comes first, and placeForm always names one): with an entry kept for descriptions, firstLight's held descriptions is laid out in its host field" "$(_fss S11)" "firstLight x=300 y=450 w=500 h=600/inside x=300 y=690 w=500 h=360/descriptions x=300 y=690 w=500 h=360/"
_ofeq "frameStoreT FS-11 the entry was left for descriptions' own open: 300x300 at 10,20" "$(_fss S12)" "descriptions x=10 y=20 w=300 h=300/"
#  G3 item 1 (SEQ 727, 2026-11-21): one direction per field. A field naming both down and across is refused by name at layout, in
#  frameMembers, and its members are not laid out (bCross keeps no x, y or width). Only pBoth is refused so; pSumple, the same grid
#  written as rows, is laid out (RF-1 to RF-3). H7: the refusal removed, the line is gone and bCross is laid out.
_ofeq "reframeT RF-15 a field naming both down and across refuses by name, once, and its member is not laid out" "$(grep -c '^setFrame: REFUSING pBoth -- it names both down and across' "$T/rf.e") $(grep -c 'names both down and across' "$T/rf.e") $(_rfb BOTH BOTHEND pBothReq | grep -c '^	bCross x=- y=- w=- h=50')" "1 1 1"
_ofeq "reframeT RF-16 the same grid written as rows lays out 4 rows of 2 cells, 125x50, rows at y 100 150 200 250" "$(_rfb RUN1 RUN2 pSumpleReq | grep -c '^		crossing .* w=125 h=50') $(_rfb RUN1 RUN2 pSumpleReq | grep '^	pSumpleRow ' | sed 's/.* y=\([0-9]*\) .*/\1/' | xargs)" "8 100 150 200 250"
#  ⚑ layoutQuietT -- SEQ 745 (Tony ruled 2026-11-22, item 2 of the registries dispatch: tester's noise, cured at its source). fillDownAcross
#  compared a direction's value with 0 and with "*" whatever it held; a bare down or across reads as its own name and a counted one is a
#  number, so one compare or the other warned at every layout. Each is now made only on the kind it is for.
#  H7 (SEQ 745, committed file, fixture alone): the count guard out -> 2 compare warnings (the two bare directions); the star guard out ->
#  2 (down=3, across=2).
_lqF=$(ip layoutQuietT)
perl -e 'alarm 30; exec @ARGV' env INCANT_NOVIEW=1 "$B" "$_lqF" > "$T/lq.o" 2> "$T/lq.e"; _lqx=$?
_ofeq "layoutQuietT exit / sentinel" "$_lqx $(grep -c '^LAYOUTQUIETT SENTINEL' "$T/lq.e")" "0 1"
_ofeq "layoutQuietT LQ-1 no compare warning from a bare down, a bare across, down=3, across=2 and down=\"*\"" "$(grep -c 'WARNING compare' "$T/lq.e")" "0"
_ofeq "layoutQuietT LQ-2 control, the counts are still read: down=3 three rows of 30; across=2 two cells; down=\"*\" three rows of 20; the bare across side by side" "$(grep -E '^\s*lq(Row|Cell|Each|A|B) ' "$T/lq.o" | awk '{printf "%s %s %s %s|", $1, $2, $3, $5}')" "lqA x=- y=- h=20|lqB x=100 y=- h=20|lqRow x=- y=20 h=30|lqRow x=- y=50 h=30|lqRow x=- y=80 h=30|lqCell x=- y=110 h=20|lqCell x=150 y=110 h=20|lqEach x=- y=130 h=20|lqEach x=- y=150 h=20|lqEach x=- y=170 h=20|"

#  ⚑ registryHomeT -- SEQ 744 (Tony ruled 2026-11-22, item 1 of the registries dispatch; docs/warningsRecon.md section 3): every registry's
#  entries sit under registries (makeRegistry adopts the node registries holds, as getRegistry does), and traitOwnsValue knows a registry
#  by its own marker (binType isREGISTRY), so a definition whose name is found in another registry gets its own entry.
#  H7 (three builds, the fixture alone; H17: the two fixes mask each other, so each control runs where the other is absent):
#  makeRegistry back (the marker kept) -> RH-1 reads parent [ acC ] for the three kant-made registries, RH-2 still green (the marker
#  alone protects); the marker back to the parent test (makeRegistry kept) -> all green, masked; BOTH back -> RH-2 reads
#  cOLOr black [ words for black ].
_rhF=$(ip registryHomeT)
perl -e 'alarm 30; exec @ARGV' env INCANT_NOVIEW=1 "$B" "$_rhF" > "$T/rh.o" 2> "$T/rh.e"; _rhx=$?
_ofeq "registryHomeT exit / sentinel / no refusal" "$_rhx $(grep -c '^REGISTRYHOMET SENTINEL' "$T/rh.e") $(grep -c 'REFUS' "$T/rh.e")" "0 1 0"
_ofeq "registryHomeT RH-1 every registry's entries sit under registries: bootstrap (cOMMANDs), file-made (Utilities, cOLOr), the fixture's own" "$(grep '^RH-1 ' "$T/rh.e" | sed 's/.*the home.s parent \[ *//; s/ *\].*//' | tr '\n' ' ')" "registries registries registries registries "
_ofeq "registryHomeT RH-2 a definition under one registry does not write another's entry: cOLOr's black stays, RhWords has its own" "$(grep '^RH-2 ' "$T/rh.e" | sed 's/ *$//')" "RH-2 cOLOr black [ #000000 ] RhWords black [ words for black ] RhWords entries 2"
_ofeq "registryHomeT RH-3 control: a name said twice in its own registry still overwrites, the last winning" "$(grep '^RH-3 ' "$T/rh.e" | sed 's/ *$//')" "RH-3 the same registry said twice: rhOwn [ said again, in its own registry ]"

#  ⚑ stringPointerT -- SEQ 735 (Tony, 2026-11-21): kant's string-pointer operations. RE-PINNED SEQ 737 under Tony's rulings of 2026-11-22:
#  R1a ++ on a one-character string leaves no value; R1b a string walk tests data (while s.datA;); R2 numbeR (27) is the first character's
#  code, read only. hexToNumber (incant/utilities) gets its own rows. A re-pin here needs a sentence. The fixture's foot says what each row asserts.
#  H7 (SEQ 737, committed file, fixture alone): R1a reverted -> SP-1/SP-2 four turns (the empty string reads data) and SP-7's first step
#  leaves it empty; case 27 out of opDot -> SP-3 and HX red; case 27 out of setGroupField -> SP-8's refusal gone.
_spF=$(ip stringPointerT)
perl -e 'alarm 30; exec @ARGV' env INCANT_NOVIEW=1 "$B" "$_spF" > "$T/sp.o" 2> "$T/sp.e"; _spx=$?
_spl () { grep "^$1" "$T/sp.e" | sed "s/^$1 *//; s/ *$//" | tr '\n' '/'; }
_ofeq "stringPointerT exit / sentinel" "$_spx $(grep -c '^STRINGPOINTER SENTINEL' "$T/sp.e")" "0 1"
#  RE-PINNED SEQ 737: the walk tests data (R1b) and the last step leaves no value (R1a), so it is three turns and ends by itself.
_ofeq "stringPointerT SP-1 while s.datA; ++s; over ff9 reads ff9, f9, 9" "$(_spl 'SP-1 turn')" "1 reads [ ff9 ]/2 reads [ f9 ]/3 reads [ 9 ]/"
_ofeq "stringPointerT SP-2 the walk takes 3 turns over 3 characters and ends by itself" "$(_spl 'SP-2 turns')" "3/"
#  RE-PINNED SEQ 737: numbeR is accessor 27 again (R2).
_ofeq "stringPointerT SP-3 s.numbeR on A reads 65" "$(_spl 'SP-3')" "numbeR reads [ 65 ]/is 65: 1/"
_ofeq "stringPointerT SP-4 a string + 2 joins (SEQ 347 R3; once: skip two characters)" "$(_spl 'SP-4 plus 2 reads')" "[ abcdef2 ]/"
_ofeq "stringPointerT SP-5 a string - 4 drops four characters from the end" "$(_spl 'SP-5 minus 4 reads')" "[ ab ]/"
_ofeq "stringPointerT SP-6 a string -= 2 drops two in place; the other two strings are untouched" "$(_spl 'SP-6')" "minus-equals 2 reads [ abcd ]/the others are untouched [ abcdef ] [ abcdef ]/"
#  RE-PINNED SEQ 737 (R1a): one step leaves no value, never an empty string; the second step refuses.
_ofeq "stringPointerT SP-7 ++ on a one-character string: no value (its tag), then one refusal by name that ends the action" "$(_spl 'SP-7') $(grep -c '^REFUSED spUsed -- Operator ++ -- this field has no value to bump' "$T/sp.e")" "after one step [ spUsed ]/ 1"
_ofeq "stringPointerT SP-8 a write to numbeR refuses by name; the string is unchanged" "$(grep -c '^REFUSED spCode -- numbeR is read-only' "$T/sp.e") $(_spl 'SP-8 code after the write')" "1 [ A ]/"
_ofeq "stringPointerT SP-9 numbeR on a field with no string refuses by name, naming the field" "$(grep -c '^REFUSED spNone -- numbeR -- this field holds no string' "$T/sp.e") $(grep -c 'NOT REACHED' "$T/sp.e")" "1 0"
_ofeq "stringPointerT HX hexToNumber: ff 255, ef 239, 2b 43, 2d 45; the strings handed in are untouched" "$(_spl 'HX')" "ff 255 ef 239 2b 43 2d 45/the strings handed in are untouched [ ff ] [ 2d ]/"

#  ⚑ noRoomT -- forms step 6, the rest (Tony's ruling of 2026-11-07; SEQ 627 W1, 2026-11-11): noRoom means only "does not fit"; isHidden is its own
#  author-declared flag. Two GroupBody flags (isHiddeN 49, noRooM 50). An isHidden member takes no room and gets no frame, nor does anything under it.
#  After a parent's members are placed, one wholly outside the parent's box on an axis is flagged noRoom on the laid-out COPY; nothing under it is laid
#  out. Partly outside is not flagged. The PDF rows (what is drawn) are in formsPop.sh. H7 (run 2026-11-11): with the `*grup :. noRooM` line removed
#  NR-2 reads nOut 0 / nD 0 and NR-4's nOutKid and nDkid gain frames.
_nrF=$(ip noRoomT)
perl -e 'alarm 60; exec @ARGV' "$B" "$_nrF" > "$T/nr.o" 2> "$T/nr.e"; _nrx=$?
_nrb () { sed -n "/^NR-$1 $3/,/^NR-$2 $3/p" "$T/nr.o" | sed '1d;$d'; }
_nrv () { _nrb RUN1 RUN2 nrReq | sed 's/^[	 ]*//' | grep "^$1 " | sed 's/ *$//'; }
_ofeq "noRoomT exit / sentinel" "$_nrx $(grep -c '^NOROOM SENTINEL' "$T/nr.e")" "0 1"
_ofeq "noRoomT NR-1 isHidden takes no room: nH has no frame and nB sits directly under nRow (y=440, not 470)" "$(_nrv nH) / $(_nrv nB)" "nH x=- y=- w=- h=30 hidden 1 noRoom 0 / nB x=300 y=440 w=200 h=30 hidden 0 noRoom 0"
_ofeq "noRoomT NR-2 noRoom is wholly outside: nOut (starts past nBox's right edge) 1, nD (starts below the form) 1" "$(_nrv nOut | sed 's/.*noRoom //') $(_nrv nD | sed 's/.*noRoom //')" "1 1"
_ofeq "noRoomT NR-3 partly outside is not noRoom: nPart (ends past nBox) 0, nC (runs off the foot) 0; and a field that fits, nIn, 0" "$(_nrv nPart | sed 's/.*noRoom //') $(_nrv nC | sed 's/.*noRoom //') $(_nrv nIn | sed 's/.*noRoom //')" "0 0 0"
_ofeq "noRoomT NR-4 nothing under a hidden or a noRoom field is laid out: nHkid, nOutKid, nDkid" "$(_nrv nHkid) / $(_nrv nOutKid) / $(_nrv nDkid)" "nHkid x=- y=- w=- h=- hidden 0 noRoom 0 / nOutKid x=- y=- w=- h=- hidden 0 noRoom 0 / nDkid x=- y=- w=- h=10 hidden 0 noRoom 0"
_ofeq "noRoomT NR-5 the second run reads like the first, and the run is not empty (lines)" "$([ -n "$(_nrb RUN1 RUN2 nrReq)" ] && [ "$(_nrb RUN1 RUN2 nrReq)" = "$(_nrb RUN2 DEF nrReq)" ] && echo same || echo differ) $(_nrb RUN1 RUN2 nrReq | wc -l | xargs)" "same 14"
_ofeq "noRoomT NR-6 the definition after two runs: noRoom is on the copy only (count of noRoom 1: 0), isHidden is the author's (count of hidden 1: 1, nH)" "$(_nrb DEF END nrReq | grep -c 'noRoom 1') $(_nrb DEF END nrReq | grep -c 'hidden 1') $(_nrb DEF END nrReq | wc -l | xargs)" "0 1 14"
_ofeq "noRoomT NR-7 the control, three fields that fit: no flag anywhere, and the three stack at y=400, 430, 460" "$(_nrb RUN1 RUN2 nrPlainReq | grep -c 'hidden 1\|noRoom 1') $(_nrb RUN1 RUN2 nrPlainReq | sed 's/^[	 ]*//' | grep '^p[ABC] ' | sed 's/.* y=\([0-9]*\) .*/\1/' | tr '\n' ' ' | sed 's/ $//')" "0 400 430 460"
#  ⚑ percentT, percentJitT -- a % after a value is a unit on that value (SEQ 538, SEQ 551 recon, SEQ 552 R0-R4). PINNED ON TRUNK, BORN RED, BEFORE THE BUILD. The 100-against-200 row is in docs/setFrameSpec.md (R4).
_pcF=$(ip percentT)
perl -e 'alarm 20; exec @ARGV' "$B" "$_pcF" > "$T/pc.o" 2> "$T/pc.e"; _pcx=$?
_pcl () { grep "^$1" "$T/pc.o" | sed "s/^$1 *//; s/ *$//"; }
_pcm () { grep "^MODSOF width in $1 " "$T/pc.e" | sed -n 's/.* pct=\([0-9]*\) .* modPercent=\([0-9]*\) .*/pct=\1 modPercent=\2/p'; }
_ofeq "percentT exit / sentinel" "$_pcx $(grep -c '^PERCENT SENTINEL' "$T/pc.o")" "0 1"
_ofeq "percentT the read's control: source set, a field never set" "$(_pcl 'PC control source') $(_pcl 'PC control unset')" "1 0"
fdRow "percentT width=50% is a unit on the value" "$(_pcl 'PD width=50% bit')" "0 value 50" "1 value 50"
fdRow "percentT a field's own value, declared=50%" "$(_pcl 'PD declared=50% bit')" "0 value 50" "1 value 50"
_ofeq "percentT width=50 has no unit (sibling)" "$(_pcl 'PD width=50 bit')" "0"
fdRow "percentT the split: a value's % is the body bit, not the term's modPercent" "$(_pcm fValue)" "pct=0 modPercent=1" "pct=1 modPercent=0"
_ofeq "percentT the split: width%=50 stays the term's modPercent, bit 0" "$(_pcm fName) $(_pcl 'PD width%=50 bit')" "pct=0 modPercent=1 0"
fdRow "percentT = into a new local carries" "$(_pcl 'PR = new local')" "0 value 50" "1 value 50"
fdRow "percentT = into the same kind carries" "$(_pcl 'PR = same kind')" "0 value 50" "1 value 50"
fdRow "percentT = into another kind (castStore) carries" "$(_pcl 'PR = other kind')" "0 value 50%" "1 value 50%"
fdRow "percentT = into an empty field carries" "$(_pcl 'PR = empty')" "0 value 50" "1 value 50"
fdRow "percentT = copy of an argument carries" "$(_pcl 'PR = copy of argument')" "0" "1"
fdRow "percentT =: value scope carries" "$(_pcl 'PR =: value scope')" "0 value 50" "1 value 50"
#  SEQ 597: <- retired as an operator; the "<- through" column retired by mapping to "PR := through" beside it
_ofeq "percentT carries already: argument, := through, copyOf, +% copy, +% field, : through" "$(_pcl 'PR argument') $(_pcl 'PR := through') $(_pcl 'PR copyOf') $(_pcl 'PR +% copy through') $(_pcl 'PR +% field through') $(_pcl 'PR : through')" "1 1 1 1 1 1"
_ofeq "percentT a product is a new value, no unit" "$(_pcl 'PR product')" "0 value 100"
fdRow "percentT a plain write clears, same kind" "$(_pcl 'PC plain write, same kind')" "1 value 60" "0 value 60"
fdRow "percentT a plain write clears, other kind (castStore)" "$(_pcl 'PC plain write, other kind')" "1 value 3" "0 value 3"
fdRow "percentT term=5% in a rule host refuses by name" "$(grep -c '^REFUSED pRuleHost -- a % after a value' "$T/pc.e")" "0" "1"
_ofeq "percentT term=5 in a rule host does not refuse (control)" "$(grep -c '^REFUSED pRuleOK' "$T/pc.e") $(_pcl 'PH control host present')" "0 pRuleOK"
fdRow "percentT w = 50%; and w = v%; in a body refuse by name" "$(grep -c '^REFUSED % -- a % after a value' "$T/pc.e")" "0" "2"
_ofeq "percentT a % between two operands stays modulo" "$(_pcl 'PM modulo literal') $(_pcl 'PM modulo field')" "2 0"
_pjF=$(ip percentJitT); sed 's/^testing(pjCopy);$/testing(pjClear);/' "$_pjF" > "$T/pj2"
perl -e 'alarm 20; exec @ARGV' "$B" "$_pjF" > "$T/pj.o" 2> "$T/pj.e"; _pjx=$?
perl -e 'alarm 20; exec @ARGV' "$B" "$T/pj2" > "$T/pj2.o" 2> "$T/pj2.e"; _pjy=$?
_ofeq "percentJitT exit / sentinel, both runs, and each compiled" "$_pjx $_pjy $(grep -c '^PERCENTJIT SENTINEL' "$T/pj.o") $(grep -c '^PERCENTJIT SENTINEL' "$T/pj2.o") $(grep -c 'jitRunAction: entering' "$T/pj.o") $(grep -c 'jitRunAction: entering' "$T/pj2.o")" "0 0 1 1 1 1"
fdRow "percentJitT = carries under the JIT" "$(grep '^PJ = copy' "$T/pj.o" | head -1 | xargs)" "PJ = copy 0 value 50" "PJ = copy 1 value 50"
fdRow "percentJitT a plain write clears under the JIT" "$(grep '^PJ plain write' "$T/pj2.o" | head -1 | xargs)" "PJ plain write 1 value 60" "PJ plain write 0 value 60"
#  ⚑ replaceFlagT -- :% and :+ keep the field's content flags true (Tony, 2026-11-06). PINNED ON TRUNK, BORN RED, BEFORE THE BUILD. replace() adds by the entry's old affiliation, so on an empty field :% set hasMembers and not hasAttributes: printDefinition printed it bare, with no closing ;.
_rfF=$(ip replaceFlagT)
perl -e 'alarm 20; exec @ARGV' "$B" "$_rfF" > "$T/rf.o" 2> "$T/rf.e"; _rfx=$?
_rfv () { grep "^RF $1" "$T/rf.o" | sed "s/^RF $1 *//; s/ *$//" | tr '\n' ' ' | sed 's/ *$//'; }
_ofeq "replaceFlagT exit / sentinel" "$_rfx $(grep -c '^REPLACEFLAG SENTINEL' "$T/rf.o")" "0 1"
fdRow "replaceFlagT :% on an empty field sets hasAttributes" "$(_rfv 'attr a1')" "0" "1"
_ofeq "replaceFlagT +% (control), :% of a list, :% on a field that had one" "$(_rfv 'attr a2') $(_rfv 'attr a3') $(_rfv 'attr a4')" "1 1 1"
_ofeq "replaceFlagT :+ of one, +/ (control), :+ on a field that had one" "$(_rfv 'mem m1') $(_rfv 'mem m2') $(_rfv 'mem m4')" "1 1 1"
fdRow "replaceFlagT :+ of a list sets hasMembers" "$(_rfv 'mem m3')" "0" "1"
_ofeq "replaceFlagT the walks find them: attributes 1 2, members 1 2" "$(_rfv 'walk attrs') / $(_rfv 'walk mems')" "1 2 / 1 2"
fdRow "replaceFlagT :% on an empty field leaves no stale hasMembers" "$(grep -A1 '^RF cross' "$T/rf.o" | tail -1 | xargs)" "RF mem a1 1" "RF mem a1 0"
fdRow "replaceFlagT :+ of a list leaves no stale hasAttributes" "$(grep '^RF attr m3' "$T/rf.o" | xargs)" "RF attr m3 1" "RF attr m3 0"
fdRow "replaceFlagT printDefinition shows what :% attached, and closes" "$(grep -A1 '^RF def$\|^RF def ' "$T/rf.o" | sed -n 2p | xargs)" "a1" "a1 vv=7;"
#  argRoadsT -- argument is a binding, and bare argument is the spelling on both roads (Tony, 2026-11-05, R1; docs/argumentRecon.md). Each pair: the same text on both roads, at 0 and at 3, so a row cannot pass on a constant. Born red on trunk: every new-road row here.
_arF=$(ip argRoadsT)
perl -e 'alarm 30; exec @ARGV' "$B" "$_arF" > "$T/ar.o" 2> "$T/ar.e"; _arX=$?
_ofeq "argRoadsT exit status" "$_arX" "0"
_ofeq "argRoadsT sentinel" "$(grep -c '^AR SENTINEL' "$T/ar.e")" "1"
_arv () { grep "^AR $1" "$T/ar.e" | sed "s/^AR $1 *//" | xargs; }
_ofeq "argRoadsT AR-1 argument - 1, new road, 0 and 3" "$(_arv 'Minus new x=')" "-1 2"
_ofeq "argRoadsT AR-1 the old road's control" "$(_arv 'Minus old x=')" "-1 2"
_ofeq "argRoadsT AR-2 1 + argument, new road" "$(_arv 'Right new x=')" "1 4"
_ofeq "argRoadsT AR-3 argument < 1, new road (it was silently false)" "$(_arv 'Lt new')" "yes no"
_ofeq "argRoadsT AR-3 the old road's control" "$(_arv 'Lt old')" "yes no"
_ofeq "argRoadsT AR-4 y = argument, then y - 1, new road" "$(_arv 'Copy new z=')" "-1 2"
_ofeq "argRoadsT AR-5 argument.datA reads the value's kind, new road" "$(_arv 'Dot new kind=')" "5 5"
_ofeq "argRoadsT AR-6 recursion through bare argument, new road, depth 0 and 3" "$(_arv 'Rec new 0=') $(_arv 'Rec new 3=')" "s s"
_ofeq "argRoadsT AR-6 the old road's control" "$(_arv 'Rec old 0=') $(_arv 'Rec old 3=')" "s s"
fdRow "argRoadsT AR-8 *argument on a non-holder refuses by name at all four sites, both roads (R1b); nothing is stored, and each road ends the action (R1, 2026-11-05; the new road running its next statement is today's, and is the cure's to move)" "$(grep -c '^REFUSED argument -- .\*argument. -- argument is a binding' "$T/ar.e") $(_arv 'StarPlain old x=')/$(_arv 'StarPlain new x=') $(_arv 'IterStar old n=')/$(_arv 'IterStar new n=')" "4 /x /0" "4 / /"
_ofeq "argRoadsT AR-9 *argument bound to a holder reads through it, both roads (the non-zero sibling)" "$(_arv 'StarHeld old x=') $(_arv 'StarHeld new x=')" "5 5"
_ofeq "argRoadsT AR-10 a star on any other plain field still yields null and does not refuse (the star ruling, 2026-09-05)" "$(grep -c '^AR PlainStar null, no refusal' "$T/ar.e")" "1"
_ofeq "argRoadsT AR-11 iterate on bare argument, old road (the respell's control)" "$(_arv 'IterBare old n=')" "2"
_ofeq "argRoadsT AR-13 iterate on bare argument, new road (opIterate follows)" "$(_arv 'IterBare new n=')" "2"
_ofeq "argRoadsT AR-14 iterate on *h, new road: the star is built, not dropped, as the old road reads it" "$(_arv 'StarSrc old n=') $(_arv 'StarSrc new n=')" "2 2"
_ofeq "argRoadsT AR-12 return argument, both roads" "$(_arv 'Ret old=') $(_arv 'Ret new=')" "3 3"
#  RE-PINNED 2026-11-06 (SEQ 539 R0) x 5 1 -> 5 1: the action now ends at hz - 1, so its witness line does not print; the refusal and *hz's 5 still read.
_ofeq "argRoadsT AR-7 no other holder is followed (SEQ 504 R0): hz - 1 refuses, *hz - 1 reads, on the new road" "$(_arv 'Other new hz=') $(_arv 'Star new hz=') $(grep -c '^REFUSED hz -- Operator - ' "$T/ar.e")" " 5 1"
#  The same fixture under jitter;: a compiled *argument is handed to the interpreter, so it refuses at run time as it does plain (R1b); the bare rows read the same.
sed "$(grep -n '^search ArgRoadsT' "$_arF" | tail -1 | cut -d: -f1)a\\
jitter;
" "$_arF" > "$T/arj.k"
perl -e 'alarm 30; exec @ARGV' "$B" "$T/arj.k" > "$T/arj.o" 2> "$T/arj.e"; _arjX=$?
_arjv () { grep "^AR $1" "$T/arj.e" | sed "s/^AR $1 *//" | xargs; }
_ofeq "argRoadsT under jitter; exit, sentinel" "$_arjX $(grep -c '^AR SENTINEL' "$T/arj.e")" "0 1"
fdRow "argRoadsT AR-J1 under jitter; *argument on a non-holder refuses at all four sites, and the old road's silent -1 is gone" "$(grep -c '^REFUSED argument -- .\*argument. -- argument is a binding' "$T/arj.e") $(_arjv 'StarPlain old x=')/$(_arjv 'StarPlain new x=')" "4 /x" "4 /"
_ofeq "argRoadsT AR-J2 under jitter; *argument bound to a holder reads through it" "$(_arjv 'StarHeld old x=') $(_arjv 'StarHeld new x=')" "5 5"
_ofeq "argRoadsT AR-J3 under jitter; bare argument, new road" "$(_arjv 'Minus new x=') $(_arjv 'Rec new 3=')" "-1 2 s"
#  SEQ 563 R2 (registered on trunk before stroke 2's build): argRoadsT's four actions SEQ 560's census saw go from NOT JITTABLE to
#  compiled, by name, today's state with the intended beside it; and their values under jitter; = plain, which must hold across the flip.
fdRow "argRoadsT under jitter; nMid oStarSrc nStarSrc nStar: built (1) or NOT JITTABLE (0)" "$(for _a in nMid oStarSrc nStarSrc nStar; do printf '%s %s;' $_a $(cat "$T/arj.o" "$T/arj.e" | grep -c "^=== jitter: $_a built 1 called "); done)" "nMid 0;oStarSrc 0;nStarSrc 0;nStar 0;" "nMid 1;oStarSrc 1;nStarSrc 1;nStar 1;"
_ofeq "argRoadsT under jitter; the four actions' values = plain" "$(_arjv 'StarHeld new x=')/$(_arjv 'StarSrc old n=')/$(_arjv 'StarSrc new n=')/$(_arjv 'Star new hz=')" "$(_arv 'StarHeld new x=')/$(_arv 'StarSrc old n=')/$(_arv 'StarSrc new n=')/$(_arv 'Star new hz=')"
#  parentChainT -- a member's parent is its enclosing field (Tony, 2026-11-05, R1-R3; docs/parseLabelParent.md (retired 2026-11-11, git c3180398)). Reads the FIELD column (H13: the stale twin shares its body). Born red on trunk: PC-1 to PC-4. H7: the repoint removed.
_pcF=$(ip parentChainT)
perl -e 'alarm 30; exec @ARGV' "$B" "$_pcF" > "$T/pc.o" 2> "$T/pc.e"; _pcX=$?
_ofeq "parentChainT exit status" "$_pcX" "0"
_ofeq "parentChainT sentinel" "$(grep -c '^PC SENTINEL' "$T/pc.e")" "1"
_pcf () { awk -v k="PC $1" 'f && /^ADDROF/ {print $2, $3; exit} { s=$0; sub(/ *$/,"",s); f=(s==k) }' "$T/pc.e"; }
_ofeq "parentChainT PC-1 evLeaf's parent is the evDeep reached going down" "$(_pcf 'UP 1')" "$(_pcf 'DOWN evDeep')"
_ofeq "parentChainT PC-2 then the evBody reached going down" "$(_pcf 'UP 2')" "$(_pcf 'DOWN evBody')"
_ofeq "parentChainT PC-3 then the registry's evWin" "$(_pcf 'UP 3')" "$(_pcf 'DOWN evWin')"
_ofeq "parentChainT PC-4 then the registry" "$(_pcf 'UP 4' | cut -d' ' -f1)" "EvR"
_ofeq "parentChainT PC-5 control: depth 1 was already right" "$(_pcf 'CONTROL evBody')" "$(_pcf 'DOWN evWin')"
_ofeq "parentChainT PC-6 a field placed in two hosts: a copy per host, each with its own host" "$(_pcf 'TWO inA parent' | cut -d' ' -f1) $(_pcf 'TWO inB parent' | cut -d' ' -f1)" "evHostA evHostB"
_ofeq "parentChainT PC-7 its one child, reached three ways, is one field" "$(_pcf 'TWO kid via A') $(_pcf 'TWO kid via B')" "$(_pcf 'TWO kid via entry') $(_pcf 'TWO kid via entry')"
_ofeq "parentChainT PC-8 PINNED TODAY, intended NOT RULED: that child's parent is the registry entry, in neither host" "$(_pcf 'TWO kid parent')" "$(_pcf 'TWO entry')"
#  flagAttrT -- an attribute whose name is a GroupFields flag goes through setGroupField on the field being defined and is not added (Tony, SEQ 533 R1; docs/flagAttrRecon.md (retired 2026-11-11, git c3180398)).
#  FA-1 is the non-zero siblings' zero. FA-9 PINS A KNOWN DEFECT, NOT A WANT: noPrinT=0 writes the registry's own field number, because aCTionTraiT writes the value onto the entry (the value-capture half of incant/fixits/defineCapture). The cure moves that row.
_faF=$(ip flagAttrT)
perl -e 'alarm 30; exec @ARGV' "$B" "$_faF" > "$T/fa.o" 2> "$T/fa.e"; _faX=$?
_ofeq "flagAttrT exit status" "$_faX" "0"
_ofeq "flagAttrT sentinel" "$(grep -c '^FA SENTINEL' "$T/fa.e")" "1"
_fav () { grep "^FA $1" "$T/fa.e" | sed "s/^FA $1 *//" | xargs; }
_ofeq "flagAttrT FA-1 no flag attribute: the zeros" "$(_fav 'plain noPrint=')" "0 attrs= 0"
_ofeq "flagAttrT FA-2 noPrinT sets the flag, is not added" "$(_fav 'noPrinT noPrint=')" "1 attrs= 0"
_ofeq "flagAttrT FA-3 isBiN, through its own case" "$(_fav 'isBiN bin=')" "1 attrs= 0"
_ofeq "flagAttrT FA-4 isActioN, through its own case" "$(_fav 'isActioN action=')" "1 attrs= 0"
_ofeq "flagAttrT FA-5 isVirtuaL mergeON byReF invokE, none added (opDot has no read case for three)" "$(_fav 'four unreadable flags attrs=')" "0"
#  RE-PINNED 2026-11-06 (SEQ 545 R2) 0 attrs= 1 -> 0 attrs= 0: a flag with no write case refuses (SEQ 545 R2).
_ofeq "flagAttrT FA-6 isRulE has no write case: refused by name, the field removed" "$(_fav 'isRulE no write case rule=') R$(grep -c '^REFUSED faE -- a flag with no write case' "$T/fa.e")" "0 attrs= 0 R1"
_ofeq "flagAttrT FA-7 lastIndenT is not a flag: the ordinary path, added" "$(_fav 'lastIndenT not a flag attrs=')" "1"
_ofeq "flagAttrT FA-8 ordinary attributes beside a flag stay" "$(_fav 'mixed noPrint=')" "1 attrs= 2"
_ofeq "flagAttrT FA-10 a rule host" "$(_fav 'rule host noPrint=') $(grep -c '^FA rule host found' "$T/fa.e")" "1 attrs= 0 1"
_ofeq "flagAttrT FA-11 through FILe" "$(_fav 'FILe noPrint=') $(grep -c '^FA FILe found' "$T/fa.e")" "1 attrs= 0 1"
_ofeq "flagAttrT FA-9 PINNED DEFECT: noPrinT=0 writes the table's field number" "$(_fav 'table after noPrinT=0 reads')" "access to noPrinT not supported yet"
#  flagNearT -- SEQ 545: a name that looks like a flag warns by name and stays an attribute (R0, R1); an exact flag with no write case refuses (R2).
#  H7 (fix committed first, single fixture): the near-miss arm out, the six and noPrinX=5 go silent; the exact-flag arm out, isRulE is silent and its field survives.
_fnF=$(ip flagNearT)
perl -e 'alarm 20; exec @ARGV' "$B" "$_fnF" > "$T/fn.o" 2> "$T/fn.e"; _fnX=$?
_ofeq "flagNearT exit / sentinel" "$_fnX $(grep -c '^FLAGNEAR SENTINEL' "$T/fn.e")" "0 1"
_fnw () { grep -c "^WARNING $1 in $2 looks like flag $3 -- kept as an attribute" "$T/fn.e"; }
_fnv () { grep "^FN $1" "$T/fn.e" | sed "s/^FN $1 *//" | xargs; }
for _fn in "isLocal fnL isLocaL" "isMacro fnM isMacrO" "byRef fnB byReF" "isBin fnI isBiN" "noprint fnP noPrinT" "noPrinX fnX noPrinT"; do set -- $_fn
    _ofeq "flagNearT $1 warns by name and keeps its attribute" "$(_fnw $1 $2 $3) $(_fnv "$1 attrs=")" "1 1"
done
_ofeq "flagNearT noPrinX=5 warns and keeps its value" "$(_fnw noPrinX fnV noPrinT) $(_fnv 'noPrinX=5 reads')" "1 5"
_ofeq "flagNearT the warnings, all of them: nothing else looks like a flag" "$(grep -c 'looks like flag' "$T/fn.e")" "7"
_ofeq "flagNearT isRulE refuses by name, its field removed, the next field defined" "$(grep -c '^REFUSED fnE -- a flag with no write case' "$T/fn.e") $(grep -c '^FN isRulE field gone' "$T/fn.e") $(grep -c '^FN the next field defined' "$T/fn.e")" "1 1 1"
_ofeq "flagNearT the controls: noPrinT noPrint isRule isList take no attribute, quietly" "$(_fnv 'noPrinT attrs=') $(_fnv 'noPrint attrs=') $(_fnv 'isRule attrs=') $(_fnv 'isList attrs=')" "0 0 0 0"
_ofeq "flagNearT the controls: across, InvokeD and plain words stay attributes (non-zero sibling)" "$(_fnv 'across attrs=') $(_fnv 'InvokeD attrs=') $(_fnv 'plain attrs=')" "1 1 3"
_ofeq "flagNearT the rule term flags is defined and quiet" "$(grep -c '^FN rule term found' "$T/fn.e") $(grep -c 'WARNING flags' "$T/fn.e")" "1 0"
#  The corpus: every tracked live file but this fixture, one run each. Reads empty, and the rows above are its non-zero sibling.
#  RE-PINNED 2026-11-07, one warning in tabs -> none: Tony's offline edit took dataNames out of Windows/tabs, and its isGROUP was the warning SEQ 545 R3 left standing. The old file, run the same day, still warns.
_fnC=""; for _f in $(git ls-files incant IncantForms | grep -vE 'attic/|BackupXML/|\.target$|\.base$|\.md$|incant/pop/flagNearT$'); do [ -f "$_f" ] || continue
    _w=$(perl -e 'alarm 4; exec @ARGV' "$B" "$_f" 2>&1 </dev/null | grep -c 'looks like flag'); [ "$_w" -gt 0 ] && _fnC="$_fnC$_f=$_w "; done
_ofeq "flagNearT the corpus: no warnings" "$_fnC" ""
#  defineRefT -- := in a define (Tony, 2026-11-05, SEQ 534 R1, R3): a form attribute that means a field is spelled :=. Plain = stays a value copy (traitGridT).
#  N rows go through FILe. A row whose value is a later change's is paired with the same field's row before the change. H7s are in docs/traitRefRecon.md (retired 2026-11-11, git c3180398).
_drF=$(ip defineRefT)
perl -e 'alarm 30; exec @ARGV' "$B" "$_drF" > "$T/dr.o" 2> "$T/dr.e"; _drX=$?
_ofeq "defineRefT exit status" "$_drX" "0"
_ofeq "defineRefT sentinel" "$(grep -c '^DR SENTINEL' "$T/dr.e")" "1"
_drv () { grep "^DR $1" "$T/dr.e" | sed "s/^DR $1 *//" | xargs; }
_ofeq "defineRefT DR-1 := holds the field, then sees wall go 5 -> 6" "$(_drv 'hold kind=')" "6 value= 5 6 value= 6"
_ofeq "defineRefT DR-2 the same in an action host" "$(_drv 'holdCoded value=')" "5 6"
_ofeq "defineRefT DR-3 the same through FILe" "$(_drv 'holdN value=')" "5 6"
_ofeq "defineRefT DR-4 plain = stays a value copy (R1), the same two reads" "$(_drv 'plain kind=')" "5 value= 5 5 value= 5"
_ofeq "defineRefT DR-5 := on a field empty at define, then written" "$(_drv 'emptyHold value=')" "drEmpty 7"
_ofeq "defineRefT DR-6 listenTo:= arms on a target holding a value" "$(_drv 'drTen notify length=')" "1 first= drListen"
_ofeq "defineRefT DR-7 listenTo:= arms through FILe" "$(_drv 'drLate notify length=')" "1 first= drListenN"
_ofeq "defineRefT DR-8 listenTo= hands over no field, refuses once (non-zero sibling of DR-6)" "$(grep -c '^listenTo: should be invoked' "$T/dr.e")" "1"
_ofeq "defineRefT DR-9 := on a rule holds the rule" "$(_drv 'on a rule, holds')" "drRule"
_ofeq "defineRefT DR-10 onClick:= holds the action" "$(_drv 'click holds')" "drFire"
_ofeq "defineRefT DR-11 the held action fires (direct + held)" "$(grep -c '^DR fired' "$T/dr.e")" "2"
_ofeq "defineRefT DR-12 := naming nothing refuses by name" "$(grep -c '^REFUSED drNoSuchField' "$T/dr.e")" "1"
_ofeq "defineRefT DR-13 := in a rule host refuses by name" "$(grep -c '^REFUSED drRuleHost -- a := attribute' "$T/dr.e")" "1"
_ofeq "defineRefT DR-14 the refused hosts are gone, the good host stands" "$(grep -c '^DR missing host present' "$T/dr.e") $(grep -c '^DR rule host present' "$T/dr.e") $(grep -c '^DR hold host present' "$T/dr.e")" "0 0 1"

#  listenT -- the listener with no onNotify (Tony, 2026-11-05): it copies its notifier's value only, on every write. No flag. H7s: setContent back reds LN-2, LN-3, LN-4; the road before his runNotified hunk reds LN-1.
_lnF=$(ip listenT)
perl -e 'alarm 30; exec @ARGV' "$B" "$_lnF" > "$T/ln.o" 2> "$T/ln.e"; _lnX=$?
_ofeq "listenT exit status" "$_lnX" "0"
_ofeq "listenT sentinel" "$(grep -c '^LN SENTINEL' "$T/ln.e")" "1"
_ofeq "listenT LN-1 three writes reach the listener" "$(grep '^LN writes' "$T/ln.e" | sed 's/^LN writes *//' | xargs)" "1 22 33 44"
_ofeq "listenT LN-2 before a notify: its own attribute, none of the notifier's" "$(grep '^LN attrs before' "$T/ln.e" | xargs)" "LN attrs before mine= 5 extra= 0 len= 1 val= 1"
_ofeq "listenT LN-2 after a notify: the value moved, its own attribute stays, none of the notifier's arrives" "$(grep '^LN attrs after' "$T/ln.e" | xargs)" "LN attrs after mine= 5 extra= 0 len= 1 val= 22"
_ofeq "listenT LN-3 one write to a reaches c through b" "$(grep '^LN chain' "$T/ln.e" | xargs)" "LN chain a= 9 b= 9 c= 9"
_ofeq "listenT LN-4 the copy never reports set group to itself" "$(grep -c 'tried to set group to itself' "$T/ln.e")" "0"
#  LN-5 (Tony, 2026-11-12): runNotified fires a listener's method, else its action, and copies the notifier's value only when it has neither.
#  H7 (run 2026-11-12): with the else removed the first line reads "fired= 1 own= 77" -- the copy overwrote the listener's own 5.
_ofeq "listenT LN-5 a listener with an action fires once per write and keeps its own value (5, not the notifier's 77)" "$(grep '^LN action' "$T/ln.e" | xargs)" "LN action fired= 1 own= 5 LN action fired= 2"

#  LN-6 a whole write (Tony, 2026-11-12, stroke 4): control, measured before setContent's listenersStay lines: fired= 0 on both writes, and the listener list gone
_ofeq "listenT LN-6 a whole-list write to a listened-to field fires once with all values arrived, and the listener survives it" "$(grep '^LN whole' "$T/ln.e" | sed 's/.*: //' | tr '\n' ' ' | xargs)" "fired= 1 saw= 600 width= 600 fired= 2 saw= 800 width= 800"

#  assignListenT -- F-170 (Tony, 2026-11-25, SEQ 782): B = A gives B the value of A and never A's listeners. H7: setContent's and copyListFrom's cure out reds AL-1, AL-2, AL-4 and AL-5; AL-3 is the control and stays green.
_alF=$(ip assignListenT)
perl -e 'alarm 30; exec @ARGV' "$B" "$_alF" > "$T/al.o" 2> "$T/al.e"; _alX=$?
_ofeq "assignListenT exit status" "$_alX" "0"
_ofeq "assignListenT sentinel" "$(grep -c '^ASSIGNLISTENT SENTINEL' "$T/al.e")" "1"
_ofeq "assignListenT AL-1 top level, B = A with A listened to: B's listener fires, A's does not, on the copy and on a later write to B; a write to A fires A's only" "$(grep '^AL top' "$T/al.e" | sed 's/^AL top *//' | tr '\n' ' ' | xargs)" "copy: C fired 1 listener of A fired 0 B= 1 B list 1 then a write to B: C fired 2 listener of A fired 0 B= 6 then a write to A: C fired 2 listener of A fired 1"
_ofeq "assignListenT AL-2 in an action body, a middleman writing B = A runs once per write and its listener fires each time it changes" "$(grep '^AL body' "$T/al.e" | sed 's/^AL body *//' | tr '\n' ' ' | xargs)" "small: B ran 1 C fired 0 B= 0 copy: B ran 2 C fired 1 C saw 9 B= 9 copy again: B ran 3 C fired 2 C saw 12"
_ofeq "assignListenT AL-3 control, the middleman writing a computed value" "$(grep '^AL computed' "$T/al.e" | sed 's/^AL computed *//' | tr '\n' ' ' | xargs)" "small: B ran 1 C fired 0 B= 0 big: B ran 2 C fired 1 B= 1"
_ofeq "assignListenT AL-4 a source holding only its listener list carries no list: the target keeps its own attribute" "$(grep '^AL own attribute' "$T/al.e" | xargs)" "AL own attribute: B= 3 mine= 5 B list 1"
_ofeq "assignListenT AL-5 a source with an attribute beside its listeners: the attribute arrives, the listener list does not, the target's listener fires" "$(grep '^AL real list' "$T/al.e" | sed 's/^AL real list *//' | tr '\n' ' ' | xargs)" ": B= 4 x= 8 B list 2 C fired 1 then a write to B: C fired 2"

#  copyListenT -- a copy starts with no listeners (Tony, 2026-11-25, SEQ 783). H7: copyOf's and copyDeep's takeListeners out reds CL-1, CL-2, CL-3 and CL-5; CL-4 is the control and stays green.
_clF=$(ip copyListenT)
perl -e 'alarm 30; exec @ARGV' "$B" "$_clF" > "$T/cl.o" 2> "$T/cl.e"; _clX=$?
_ofeq "copyListenT exit status" "$_clX" "0"
_ofeq "copyListenT sentinel" "$(grep -c '^COPYLISTENT SENTINEL' "$T/cl.e")" "1"
_ofeq "copyListenT CL-1 the copies carry no listener list (the original's list is 2, each copy's 1)" "$(grep '^CL lists' "$T/cl.e" | xargs)" "CL lists: A 2 copyOf 1 copyDeep 1"
_ofeq "copyListenT CL-2 a write to the copyOf and to the copyDeep fires none of the original's listeners" "$(grep '^CL copy.* write' "$T/cl.e" | sed 's/^CL *//' | tr '\n' ' ' | xargs)" "copyOf write: listener of A fired 0 A= 1 copy= 5 copyDeep write: listener of A fired 0 A= 1 copy= 6"
_ofeq "copyListenT CL-3 the original's listeners still fire, once per write, and the copies do not move" "$(grep '^CL write to A' "$T/cl.e" | sed 's/^CL *//' | tr '\n' ' ' | xargs)" "write to A: listener of A fired 1 A= 7 copyOf= 5 copyDeep= 6 write to A again: listener of A fired 2"
_ofeq "copyListenT CL-4 control: copyOf shares the original's attributes, copyDeep does not" "$(grep '^CL .* attribute' "$T/cl.e" | sed 's/^CL *//' | tr '\n' ' ' | xargs)" "shared attribute, written through the copyOf: A reads 40 own attribute, written through the copyDeep: A reads 40 the copy reads 50"
_ofeq "copyListenT CL-5 every level of a copyDeep: a write to the copy of a listened-to child fires nothing; a write to the child fires once" "$(grep '^CL nested\|^CL write to the child' "$T/cl.e" | sed 's/^CL *//' | tr '\n' ' ' | xargs)" "nested copyDeep write: listener of the child fired 0 the child= 2 its copy= 3 write to the child: listener of the child fired 1"

#  ⚑ notifyT -- which writes tell a field's listeners (Tony, 2026-11-12, SEQ 629): arithmetic writes notify, with a re-entry guard.
#  BEFORE the stroke (measured the same day, same probe): count += *= ++ -- and number += fired 0. H7 for the guard, run on this fixture
#  alone under an alarm: with updateListeners' two hasListeners lines removed, a listener writing its own notifier recurses until the run dies: exit 139, no re-entry row, no sentinel.
_ntF=$(ip notifyT)
perl -e 'alarm 30; exec @ARGV' "$B" "$_ntF" > "$T/nt.o" 2> "$T/nt.e"; _ntX=$?
_ofeq "notifyT exit / sentinel" "$_ntX $(grep -c '^NOTIFYT SENTINEL' "$T/nt.e")" "0 1"
_ofeq "notifyT NT-1 every value write fires once: count = += *= /= ++ --, += in an action; number = += *=; text = +=; holder :=" "$(grep '^NT fires' "$T/nt.e" | awk '{print $NF}' | xargs)" "1 1 1 1 1 1 1 1 1 1 1 1 1"
_ofeq "notifyT NT-2 an attach (+%) and a flag (:.) change no value and fire nothing; the arithmetic itself is right (nSrc 31, nNum 7)" "$(grep '^NT quiet' "$T/nt.e" | awk '{print $NF}' | xargs) / $(grep '^NT value' "$T/nt.e" | xargs)" "0 0 / NT value nSrc 31 nNum 7"
#  NT-3 CURED 2026-11-12 (Tony, wakeup dispatch ruling 2): opMinusEQ asks hasMembers, so a field's attributes -- the listener list among them -- are not its content.
#  Its control is this row's own reading on the binary before the change: fired 0 value 31, pinned red at seal 461.
_ofeq "notifyT NT-3 -= on a listened-to count subtracts and fires once" "$(grep '^NT minus' "$T/nt.e" | sed 's/.*-= //' | xargs)" "fired 1 value 29"
_ofeq "notifyT NT-4 RE-ENTRY: a listener writing its own notifier fires once per outside write and ends (= twice, then +=)" "$(grep '^NT reentry' "$T/nt.e" | sed 's/.*: //' | tr '\n' ' ' | xargs)" "fired 1 value 30 fired 2 value 48 fired 1 value 30"
#  NT-5 CURED 2026-11-12 (Tony, wakeup dispatch ruling 3): a compiled store straight into a field calls jitNotifyRT, so a jitted write fires once per
#  write. The action now makes four writes (= += -= ++). Its control is this row before the cure, same binary otherwise: = then += fired 1 where the twin fired 2.
_ofeq "notifyT NT-5 JITTED: an action's four writes (= += -= ++) fire its listener four times, on the first run, on a refire, and interpreted" "$(grep '^NT jitted\|^NT interpreted' "$T/nt.e" | sed 's/.*: //' | tr '\n' ' ' | xargs) / degrade $(grep -c 'jitDegrade count = 0' "$T/nt.o")" "fired 4 value 7 fired 4 value 7 fired 4 value 7 / degrade 1"

#  ⚑ minusAttrT / minusAttrNewT -- the remove-attribute operator (minus then percent; Tony, 2026-11-12, wakeup dispatch ruling 2), the opposite of +%,
#  and -= on a valued field holding an attribute. One Operators entry, read by incant/grammar (minusAttrT: top level and an action body) and by
#  incant/kantGrammar (minusAttrNewT: EXPRESSIOn + testOP). Every count row has a non-zero sibling: the start row.
_maF=$(ip minusAttrT)
perl -e 'alarm 30; exec @ARGV' "$B" "$_maF" > "$T/ma.o" 2> "$T/ma.e"; _maX=$?
_mav () { grep "^MA $1" "$T/ma.e" | sed 's/.*: *//' | xargs; }
_ofeq "minusAttrT exit / sentinel" "$_maX $(grep -c '^MINUSATTRT SENTINEL' "$T/ma.e")" "0 1"
_ofeq "minusAttrT MA-1 three attributes attached, then one removed at top level" "$(grep '^MA start' "$T/ma.e" | awk '{print $NF}') / $(_mav 'top level')" "3 / attributes 2 first maB"
_ofeq "minusAttrT MA-2 one removed in an action body" "$(_mav 'action body')" "attributes 1 first maC"
_ofeq "minusAttrT MA-3 a name the field does not hold is left alone; a list argument removes each it holds" "$(_mav 'absent name') / $(_mav 'list')" "attributes 1 / attributes 1 first maB"
_ofeq "minusAttrT MA-4 a valued field holding an attribute: -= subtracts and the attribute stays; then the remover takes it and the value stays" "$(_mav 'valued field') / $(_mav 'its attribute') / $(_mav 'then')" "value 7 / attributes 1 / attributes 0 value 7"
_ofeq "minusAttrT MA-5 members: -= still removes a member by name" "$(grep '^MA members' "$T/ma.e" | sed 's/.*length //' | xargs)" "1 first maM2"
_mnF=$(ip minusAttrNewT)
perl -e 'alarm 30; exec @ARGV' "$B" "$_mnF" > "$T/mn.o" 2> "$T/mn.e"; _mnX=$?
_ofeq "minusAttrNewT exit / sentinel" "$_mnX $(grep -c '^MINUSATTRNEWT SENTINEL' "$T/mn.e")" "0 1"
_ofeq "minusAttrNewT MN-1 the new road removes one of two attributes" "$(grep '^MN start' "$T/mn.e" | awk '{print $NF}') / $(grep '^MN new road -% one' "$T/mn.e" | sed 's/.*: //' | xargs)" "2 / attributes 1 first mnB"
_ofeq "minusAttrNewT MN-2 the new road: -= on a valued field holding an attribute subtracts" "$(grep '^MN new road -= ' "$T/mn.e" | sed 's/.*: //' | xargs)" "value 7 attributes 1"

#  traitGridT -- SEQ 530 amended step 2 (Tony via Clay, 2026-11-04): what a define's attribute holds once the define is done, pinned
#  at today's values on both roads (N rows go through FILe). Columns: kind, list length, value. Rows read kind 6 only where the
#  value names a rule or carries a modifier that makes it one (ruleActions.rtn:1155; + writes isRule on the target, the sideEffect rows).
_tgF=$(ip traitGridT)
perl -e 'alarm 30; exec @ARGV' "$B" "$_tgF" > "$T/tg.o" 2> "$T/tg.e"; _tgX=$?
_ofeq "traitGridT exit status" "$_tgX" "0"
_ofeq "traitGridT sentinel" "$(grep -c '^TG SENTINEL' "$T/tg.e")" "1"
_tgv () { grep "^TG $1 " "$T/tg.e" | sed 's/^TG [A-Z0-9]* kind= *//; s/ len= */ /; s/ value= */ /' | xargs; }
_ofeq "traitGridT G1 rule host, a rule, +: kind, len, value" "$(_tgv G1)" "0 1 tdG1"
_ofeq "traitGridT G2 rule host, a rule, none: kind, len, value" "$(_tgv G2)" "0 1 tdG2"
_ofeq "traitGridT G3 rule host, a plain field, +: kind, len, value" "$(_tgv G3)" "6 0 gP3"
_ofeq "traitGridT G4 rule host, a plain field, none: kind, len, value" "$(_tgv G4)" "13 0 gP4"
_ofeq "traitGridT G5 action host, a rule, none: kind, len, value" "$(_tgv G5)" "6 0 gRule"
_ofeq "traitGridT G6 action host, a plain field, none (the tester case): kind, len, value" "$(_tgv G6)" "13 0 gP6"
_ofeq "traitGridT G7 action host, a plain field holding 10, none: kind, len, value" "$(_tgv G7)" "5 0 10"
_ofeq "traitGridT G8 action host, a plain field holding members, none: kind, len, value" "$(_tgv G8)" "0 2 tdG8"
_ofeq "traitGridT G9 action host, a plain field, +: kind, len, value" "$(_tgv G9)" "6 0 gP9"
_ofeq "traitGridT N1 the same through FILe: kind, len, value" "$(_tgv N1)" "0 1 tdN1"
_ofeq "traitGridT N2 the same through FILe: kind, len, value" "$(_tgv N2)" "0 1 tdN2"
_ofeq "traitGridT N3 the same through FILe: kind, len, value" "$(_tgv N3)" "6 0 nP3"
_ofeq "traitGridT N4 the same through FILe: kind, len, value" "$(_tgv N4)" "13 0 nP4"
_ofeq "traitGridT N5 the same through FILe: kind, len, value" "$(_tgv N5)" "6 0 gRule"
_ofeq "traitGridT N6 the same through FILe: kind, len, value" "$(_tgv N6)" "13 0 nP6"
_ofeq "traitGridT N7 the same through FILe: kind, len, value" "$(_tgv N7)" "5 0 10"
_ofeq "traitGridT N8 the same through FILe: kind, len, value" "$(_tgv N8)" "0 2 tdN8"
_ofeq "traitGridT N9 the same through FILe: kind, len, value" "$(_tgv N9)" "6 0 nP9"
_tgs () { grep "^TG sideEffect $1 $2 " "$T/tg.e" | sed 's/.*isRule= *//' | xargs; }
_ofeq "traitGridT no modifier leaves the target plain: gP4 isRule" "$(_tgs plain gP4)" "0"
_ofeq "traitGridT no modifier leaves the target plain: gTen isRule" "$(_tgs plain gTen)" "0"
_ofeq "traitGridT + writes isRule on the target: gP3 (rule host)" "$(_tgs plus gP3)" "1"
_ofeq "traitGridT + writes isRule on the target: gP9 (action host)" "$(_tgs plus gP9)" "1"

#  ⚑ systemT -- SEQ 587 (Tony, 2026-11-10): the system command restored (runSystem). R1: harmless commands only, never a
#  window or an app. true answers 1 (trueResult), false 0 (falseResult), and a command that writes a file this script reads back.
_stF=$(ip systemT)
if [ -f "$_stF" ]; then
SYSTEMT_OUT="$T/st.file" perl -e 'alarm 20; exec @ARGV' "$B" "$_stF" > "$T/st.o" 2> "$T/st.e"; echo $? > "$T/st.x"
_ofeq "systemT exit, sentinel" "$(cat "$T/st.x") $(grep -c '^ST SENTINEL' "$T/st.e")" "0 1"
_ofeq "systemT true answers trueResult (1)" "$(grep '^ST true ' "$T/st.o" | awk '{print $3}')" "1"
_ofeq "systemT false answers falseResult (0)" "$(grep '^ST false ' "$T/st.o" | awk '{print $3}')" "0"
_ofeq "systemT a file-writing command answers 1" "$(grep '^ST write ' "$T/st.o" | awk '{print $3}')" "1"
_ofeq "systemT the file it wrote reads back" "$(cat "$T/st.file" 2>/dev/null)" "systemT-wrote"
else echo "  FAIL  systemT MISSING"; fail=1; fi

#  ⚑ gcT -- SEQ 588 (GC stroke 1, Tony, 2026-11-10): the GC instruments, pinned at today's value. Run under GCSTRESS=0 (the
#  poison armed, no forced collections). Nothing is collectable (KE-5), so nothing is found. BORN TO MOVE on the stroke-2
#  branch: GC-1 (the copies found) and GC-2 (before R4 the Stak-only node is poisoned; after R4 it reads stakKept again).
#  GC-3 is the instrument's own known-bad end and stays 16 everywhere.
_gcF=$(ip gcT)
if [ -f "$_gcF" ]; then
GCSTRESS=0 perl -e 'alarm 30; exec @ARGV' "$B" "$_gcF" > "$T/gc.o" 2> "$T/gc.e"; echo $? > "$T/gc.x"
_gcv () { sed -n "s/^$1 .*\[ *\([^] ]*\) *\].*/\1/p" "$T/gc.o" | head -1; }
_ofeq "gcT exit, sentinel" "$(cat "$T/gc.x") $(grep -c '^GCT SENTINEL' "$T/gc.o")" "0 1"
#  RE-PIN, SEQ 589 (GC stroke 2 on gc-collect, registered in the dispatch's certificate): the four node classes are
#  collectable, so collect finds the copy loop's garbage. The count varies run to run (conservative scanning: a stale
#  stack word keeps a different few alive), measured 127 217 767 161 1767 on five runs, so the row asks for MORE THAN 0.
#  H7: the base removed -> 0 again. GC-2's node is held only on a Stak, whose array is uncollectable since R4, so it pops
#  stakKept; found is the collection's other garbage, > 0 for the same reason. H7: the array back to calloc -> GC-2 fails.
_gcPos () { case "$1" in ''|*[!0-9]*) echo "no: [$1]";; *) if [ "$1" -gt 0 ]; then echo yes; else echo "no: [$1]"; fi;; esac; }
_ofeq "gcT GC-1 copy loop then collect: objects found > 0 (the copies are collected)" "$(_gcPos "$(_gcv GC-1)")" "yes"
_gc2=$(sed -n 's/^GC-2 .*popped \[ *\([^] ]*\) *\] then \[ *\([^] ]*\) *\], found \[ *\([^] ]*\) *\].*/\1 \2 \3/p' "$T/gc.o")
_ofeq "gcT GC-2 Stak-only node after a collection: popped stakKept, then empty, found > 0 (R4 keeps the array scanned)" "${_gc2% *} $(_gcPos "${_gc2##* }")" "stakKept skAgain yes"
_ofeq "gcT GC-3 poisonProbe fills 16 of 16 (the known-bad end; stays 16)" "$(_gcv GC-3)" "16"
#  RE-PIN, SEQ 590 R1 (Tony, 2026-11-10): collect now also frees engine objects (SEQ 589), so the probe's one collection
#  finds its 16 blocks AND whatever engine garbage is waiting -- the counter reads AT LEAST 16 (290 measured). GC-3's fill
#  count stays 16 of 16 (the row above).
_gc3n=$(sed -n 's/^=== poisonProbe: of 16 unreachable blocks, collect.s counter found \([0-9]*\), 16 filled ===$/\1/p' "$T/gc.e" | head -1)
_gcAtLeast16 () { case "$1" in ''|*[!0-9]*) echo "no: [$1]";; *) if [ "$1" -ge 16 ]; then echo yes; else echo "no: [$1]"; fi;; esac; }
_ofeq "gcT GC-3 collect's counter found at least the 16 (the counter collect answers with)" "$(_gcAtLeast16 "$_gc3n")" "yes"
else echo "  FAIL  gcT MISSING"; fail=1; fi

#  ⚑ gcOffMainT -- SEQ 589 (GC stroke 2, R2): gcEngine's new refuses an allocation off the main thread, by name. The probe
#  makes a GroupItem on a pthread named offMainProbe, so the run must END there: exit 134, OM-1 printed, the refusal line
#  on stderr, and OM-2 not reached (its sentinel is the H7 -- refusal removed, OM-2 prints and the exit is 0).
_omF=$(ip gcOffMainT)
if [ -f "$_omF" ]; then
perl -e 'alarm 30; exec @ARGV' "$B" "$_omF" > "$T/om.o" 2> "$T/om.e"; echo $? > "$T/om.x"
_ofeq "gcOffMainT exit 134 (aborted at the refusal)" "$(cat "$T/om.x")" "134"
_ofeq "gcOffMainT OM-1 printed before the probe" "$(grep -c '^OM-1 before the probe' "$T/om.o")" "1"
_ofeq "gcOffMainT the refusal names gcEngine and the thread" "$(grep -c "^=== gcEngine: REFUSED -- an engine object ([0-9]* bytes) allocated OFF THE MAIN THREAD (thread 'offMainProbe')" "$T/om.e")" "1"
_ofeq "gcOffMainT OM-2 and the sentinel not reached (0 0)" "$(grep -c '^OM-2 ' "$T/om.o") $(grep -c '^GCOFFMAIN SENTINEL' "$T/om.o")" "0 0"
else echo "  FAIL  gcOffMainT MISSING"; fail=1; fi

#  ⚑ reference -- SEQ 659 (Tony, 2026-11-14): the forms Reference's shape is settled and pinned. It is generated by
#  IncantForms/WorkingOn/reference from IncantForms/Controls/formFacts (generate, don't type; SEQ 656 R1). Pinned: the run
#  ends at its sentinel at exit 0; the groups in order, style a group of its own and typeset SILENT (a group with no
#  attributes prints nothing, its heading included); the heading line and one row byte for byte; every row's four padded
#  columns starting where the heading's do (the count of rows checked is in the row, so 0 misaligned of 0 cannot pass);
#  the count line; the two controls named. REF_FILE lets an H7 copy be run through the same rows.
#  H7 (SEQ 659, on copies): the formats off the row print -> "28 rows, 28 misaligned" and the fill row red; a typeset fact
#  added -> the group order reads "layout box text style typeset action"; style filed under text -> "layout box text action".
#  RE-PINNED SEQ 686 (the show dispatch, stroke 1): viewer joins the facts in a group of its own, show, after action. A show-group
#  fact is a property show reads, not a form attribute, so the walk prints it as a row and does not name it as a fact with no
#  attribute: groups "... action show", 6 headings, rows 29 of 30 facts; the two controls unchanged.
#  RE-PINNED SEQ 741 (pour): pour joined the form attributes and the facts (layout group), so rows 30 of 31 facts; the two controls unchanged.
#  RE-PINNED SEQ 742 (pour stage 2): margin and gap joined them (layout group), so rows 32 of 33 facts.
_rfF=${REF_FILE:-IncantForms/WorkingOn/reference}
if [ -f "$_rfF" ]; then
perl -e 'alarm 60; exec @ARGV' "$B" "$_rfF" > "$T/rf.o" 2> "$T/rf.e"; echo $? > "$T/rf.x"
_ofeq "reference exit 0 and its sentinel (the last statement before stop)" "$(cat "$T/rf.x") $(grep -c '^REFERENCE SENTINEL' "$T/rf.e")" "0 1"
_rfHead='name          values                                  inherited  status           what it does '
_ofeq "reference the groups in order: style its own group, typeset (no attributes) prints nothing" "$(grep -B1 -F -x "$_rfHead" "$T/rf.o" | grep -v -F -x "$_rfHead" | grep -v '^--$' | tr -d ' ' | tr '\n' ' ' | sed 's/ $//')" "layout box text style action show"
_ofeq "reference one heading line a group, byte for byte (6 groups)" "$(grep -c -F -x "$_rfHead" "$T/rf.o")" "6"
_ofeq "reference the fill row, byte for byte (the widest value: one space before the next column)" "$(grep '^fill ' "$T/rf.o")" "fill          a held colour (fill:=wall), or #rrggbb  no         built            paints the field's box "
_ofeq "reference the style group holds style and nothing else" "$(awk '/^style $/{on=1;next} on&&/^$/{on=0} on&&!/^name /{print $1}' "$T/rf.o" | tr '\n' ' ')" "style "
_ofeq "reference every row's columns start where the heading's do (rows, misaligned)" "$(awk -v h="$_rfHead" '$0==h{on=1;next} /^$/{on=0} on{n++; if (substr($0,14,1)!=" "||substr($0,15,1)==" "||substr($0,54,1)!=" "||substr($0,55,1)==" "||substr($0,65,1)!=" "||substr($0,66,1)==" "||substr($0,82,1)!=" "||substr($0,83,1)==" ") bad++} END{printf "%d %d", n, bad}' "$T/rf.o")" "32 0"
_ofeq "reference the count line: rows, facts, and the two controls counted" "$(grep '^REFERENCE rows' "$T/rf.e")" "REFERENCE rows 32 of 33 facts; facts with no attribute 1 ; attributes with no fact 1 ; drawing fields skipped 23 "
_ofeq "reference the two controls are named (ghost has no attribute, lonely has no fact)" "$(grep -c '^CHECK a fact with no attribute in FORMs: ghost' "$T/rf.e") $(grep -c '^CHECK a form attribute with no fact: lonely' "$T/rf.e")" "1 1"
else echo "  FAIL  reference MISSING ($_rfF)"; fail=1; fi

echo "-- a rule reads up to (or over) a set, written in the rule or held in a field (upToSetT; fixit upToSetDelimiter, SEQ 697)."
#  ⚑ upToSetT -- dispatch of 2026-11-18 (Tony's item 1): upToMatch takes a delimiter holding a set, as delimitedData's
#  DataInputField line. H7 (SEQ 697, committed files, measured): parse's onGroup parse (GroupItem, old road) back for an upTo
#  term -> UT-1 and UT-3 read ",", UT-2 fires 0, UT-4 reads 0 rows; upToMatch's string read back ahead of the set test -> exit
#  139, no output.
_utF=$(ip upToSetT)
perl -e 'alarm 60; exec @ARGV' "$B" "$_utF" > "$T/ut.o" 2> "$T/ut.e"; _utx=$?
_ofeq "upToSetT exit / sentinel" "$_utx $(grep -c '^UPTOSETT SENTINEL' "$T/ut.e")" "0 1"
_ofeq "upToSetT UT-1..UT-3 held set up to, held set over, written set up to: each fires and reads the first field" "$(grep -c '^UT- [123] fired  1 ' "$T/ut.e") $(grep -c '^UT-[123] read \[ 1 \] ' "$T/ut.e")" "3 3"
_ofeq "upToSetT UT-4 DataInputField's shape (up to the held set, then the delimiter as a term) reads 2 rows of 3 cells" "$(grep '^UT-4 rows' "$T/ut.e") $(grep '^UT-4 cell' "$T/ut.e" | sed 's/^UT-4 cell \[ \(.*\) \].*/\1/' | tr '\n' '|')" "UT-4 rows  2 cells  6  1|second|42|3|third|43|"

echo "-- a refusal names the true file line (lineNoT, searchAtBuild; SEQ 694)."
#  ⚑ lineNoT -- seal 506's step A (Tony, 2026-11-18): the counter starts at 1, and the newlines a quoted string, a (...#)
#  literal or a code={ } body swallows join it when the token is taken. H7 (SEQ 694, committed file): the counter back to 0 and
#  no swallowed lines -> LN-1 reads 0, LN-2 4, LN-3 9, LN-4 11; searchAtBuild 16 and 23 (measured).
_lnF=$(ip lineNoT)
perl -e 'alarm 60; exec @ARGV' "$B" "$_lnF" > "$T/ln.o" 2> "$T/ln.e"; _lnx=$?
_lnL () { grep "^REFUSED $1 -- " "$T/ln.e" | sed 's/.*\[line \([0-9]*\)\].*/\1/' | tr '\n' ' '; }
_ofeq "lineNoT exit / sentinel" "$_lnx $(grep -c '^LINENOT SENTINEL' "$T/ln.e")" "0 1"
_ofeq "lineNoT LN-1..LN-4 line 1; after a three-line string; after a (...#) literal and a code body; two lines on" "$(_lnL lnOne)$(_lnL lnTwo)$(_lnL lnThree)$(_lnL lnFour)" "1 7 17 19 "
perl -e 'alarm 60; exec @ARGV' "$B" IncantForms/WorkingOn/searchAtBuild > "$T/sab.o" 2> "$T/sab.e"; _sabx=$?
_ofeq "searchAtBuild its two refusals name the lines of the calls that ran the body (exit / lines)" "$_sabx $(grep '^REFUSED fxLaterOne -- ' "$T/sab.e" | sed 's/.*\[line \([0-9]*\)\].*/\1/' | tr '\n' ' ')" "0 30 37 "

echo "-- a call to an undefined name refuses by name (undefCallT, SEQ 689)."
#  ⚑ undefCallT -- Tony, 2026-11-18: a call to a name with nothing to call refuses by name; it used to do nothing at exit 0.
#  H7 (SEQ 689, committed file): runOPaccum's foot back to refuseUnknownOperator -> every REFUSED count below 0, and UC-3's
#  "statement after" prints (the action no longer ends).
_ucF=$(ip undefCallT)
perl -e 'alarm 60; exec @ARGV' "$B" "$_ucF" > "$T/uc.o" 2> "$T/uc.e"; _ucx=$?
_ucR () { grep -c "^REFUSED $1 -- a call to a name with nothing to call" "$T/uc.e"; }
_ofeq "undefCallT exit / sentinel" "$_ucx $(grep -c '^UNDEFCALLT SENTINEL' "$T/uc.e")" "0 1"
_ofeq "undefCallT UC-1 a name defined nowhere, called at the top level: refused by name; the next statement runs" "$(_ucR ucTopNoSuch) $(grep -c '^UC-1 next top-level statement runs' "$T/uc.e")" "1 1"
_ofeq "undefCallT UC-2 SB-1's case: a call bound to a fresh local at build refuses by name, before and after the callee exists; a body built later runs it" "$(_ucR ucLater) $(grep -c '^UC-2 ucLater ran' "$T/uc.e")" "2 1"
_ofeq "undefCallT UC-3 the refusal ends the action: the statement after the call does not run, the next top-level one does" "$(_ucR ucNoSuchName) $(grep -c '^UC-3 a statement after the refused call' "$T/uc.e") $(grep -c '^UC-2b a statement after' "$T/uc.e") $(grep -c '^UC-3 next top-level statement runs' "$T/uc.e")" "1 0 0 1"

echo "-- a := inside an if arm holds after the arm (armBindT; F-163 retired, SEQ 689)."
#  ⚑ armBindT -- F-163 did not reproduce (Tony retired it 2026-11-18); its seven shapes are pinned. AB-0 is the control: an arm
#  not taken binds nothing, so the same read yields no value (the tag abN0), and the seven cannot pass by reading anything at all.
_abF=$(ip armBindT)
perl -e 'alarm 60; exec @ARGV' "$B" "$_abF" > "$T/ab.o" 2> "$T/ab.e"; _abx=$?
_ofeq "armBindT exit / sentinel" "$_abx $(grep -c '^ARMBINDT SENTINEL' "$T/ab.e")" "0 1"
_ofeq "armBindT AB-1..AB-7 each binding reads length 2 after its arm (top level, in the arm, after it, subscript, nested, return, computed name)" "$(grep '^AB-[1-7] ' "$T/ab.e" | awk '{print $NF}' | tr '\n' ' ')" "2 2 2 2 2 2 2 "
_ofeq "armBindT AB-0 control: an arm not taken binds nothing (no value, the tag comes back)" "$(grep '^AB-0 ' "$T/ab.e" | awk '{print $NF}')" "abN0"

echo "-- kantGrammar binds itself: the warm-up at its foot (warmupT; SEQ 818)."
#  ⚑ warmupT -- fixit newRoadBodyNeedsUtilities, cured (Tony's rulings of 2026-11-30; Clay's GO 1). kantGrammar's foot builds
#  every coded action's body once, with Utilities the current registry, so makeInstruct, makePrint, refusalSaid and bodyRefused
#  are bound whoever first uses the new road. It fires nothing, prints nothing, does no arithmetic, and puts lastREF back.
#  THE FIXIT'S REPRO, RETIRED BY MAPPING (incant/attic/newRoadBodyNeedsUtilities keeps its text): its five bodies, with the
#  search line naming only the file's own registry, are WU-1; "today five REFUSED pairs" is the standing control WU-H7 below.
#  CONTROLS, each measured 2026-12-01 on a scratch copy of incant/kantGrammar, one change each:
#    the call line out                  WU-3 built 0, plain 0 0; all seven bodies refuse on makeInstruct (WU-H7, run every time)
#    only the lastREF keep / restore out WU-0 reads "(null) / makePrint": the call primes lastREF
#    refusalSaid's definition renamed    WU-2: the body holding the refused for RUNS (the silent half: a field that misses is
#                                        a fresh local in each action, bear-trap 39, and nothing says so)
_wuK=incant/kantGrammar
run2 warmupT "$T/wu.o" "$T/wu.e"; check "warmupT runs" 0 $?
sentinel "warmupT sentinel" "$T/wu.e" "WARMUPT SENTINEL"
_ofeq "warmupT WU-0 lastREF is as the foot found it: before include(utilities) / after" "$(grep '^LASTREF WU-' "$T/wu.e" | awk '{print $3}' | xargs)" "(null) (null)"
_ofeq "warmupT WU-1 THE FIXIT'S FIVE: newRoad bodies with a cerr or print line, only their own registry searched, all run" "$(grep '^WU-1 ' "$T/wu.e" "$T/wu.o" | sed 's/^[^:]*://; s/ *$//' | sort | tr '\n' ';') $(grep -c 'REFUSED makeInstruct\|REFUSED makePrint' "$T/wu.e")" "WU-1 A two words 3;WU-1 Bword 3;WU-1 C two words 3;WU-1 D two words 3;WU-1 E plus-equals 4; 0"
_ofeq "warmupT WU-2 THE SILENT HALF: a refused statement refuses its body (refusal / body refused / body ran) and the next good body runs" "$(grep -c '^REFUSED FOr bogus' "$T/wu.e") $(grep -c '^REFUSED wuBadFor -- is marked newRoad' "$T/wu.e") $(grep -c '^WU-2 the body with a refused for RAN' "$T/wu.e") / $(grep -c '^WU-2 the next good body ran' "$T/wu.e")" "1 1 0 / 1"
#  WU-3's expected count is read off the file: a rule with its own code={ } plus a rule sharing one by ruleMethod=. A rule added
#  with an action is walked by construction; this row fails if a walked rule is left unbuilt.
_wuOwn=$(awk '/^registry\(KantGrammar\);/{on=1} on && /^    ;$/{exit} on' $_wuK | grep -c 'code={')
_wuShare=$(awk '/^registry\(KantGrammar\);/{on=1} on && /^    ;$/{exit} on' $_wuK | grep -c 'ruleMethod=')
_ofeq "warmupT WU-3 COMPLETE: every KantGrammar rule that carries a coded action is built before any new-road use (coded / built = own $_wuOwn + shared $_wuShare)" "$(grep '^WU-3 coded' "$T/wu.e" | xargs)" "WU-3 coded $((_wuOwn+_wuShare)) built $((_wuOwn+_wuShare))"
_ofeq "warmupT WU-3 the two plain actions the rule actions call are built too" "$(grep '^WU-3 plain' "$T/wu.e" | awk '{printf "%s %s;", $3, $5}')" "makeInstruct 1;makePrint 1;"
#  A plain action added to kantGrammar's first Utilities block is NOT walked: the warm-up names each. This row fails until it does.
_wuPlain=$(awk '/^registry\(Utilities\);/{on=1} /^registry\(KantGrammar\);/{exit} on' $_wuK | sed -n 's/^    \([A-Za-z]*\) code={.*/\1/p' | sort | xargs)
_wuNamed=$(sed -n 's/^        kgBindAction(\([A-Za-z]*\));/\1/p' $_wuK | sort | xargs)
_ofeq "warmupT WU-3 the warm-up names every plain action of kantGrammar's first Utilities block" "$_wuNamed" "$_wuPlain"
#  WU-4 and WU-H7 run on a scratch copy of kantGrammar with the call line out (the cwd's file shadows the tree's).
mkdir -p "$T/wuNo/incant"
grep -vxF -e 'kgBindAll();' $_wuK > "$T/wuNo/incant/kantGrammar"
printf 'Start();\ninclude(utilities);\ncerr "WQ SENTINEL":;\nstop();\n' > "$T/wuQuiet"
_wuRoot=$(pwd); _wuF="$_wuRoot/$(ip warmupT)"; _wuSF="$_wuRoot/$(ip sentinelT)"
#  the control captures go under $T/wuNo, not $T: newRoadRefusedFoot reads every capture in $T, and these refusals are the control's
perl -e 'alarm 60; exec @ARGV' "$B" "$T/wuQuiet" > "$T/wq.o" 2> "$T/wq.e"; _wqx=$?
( cd "$T/wuNo" && INCANT_ROOT="$_wuRoot" perl -e 'alarm 60; exec @ARGV' "$B" "$T/wuQuiet" > wqn.o 2> wqn.e; echo $? > wqn.x
  INCANT_ROOT="$_wuRoot" perl -e 'alarm 60; exec @ARGV' "$B" "$_wuF" > wun.o 2> wun.e; echo $? > wun.x
  INCANT_ROOT="$_wuRoot" perl -e 'alarm 60; exec @ARGV' "$B" "$_wuSF" > wsn.o 2>&1; echo $? > wsn.x )
_ofeq "warmupT the scratch copy differs from kantGrammar by the call line only (one line since SEQ 863: the kgKeep pair around it went with the put-back)" "$(diff $_wuK "$T/wuNo/incant/kantGrammar" | grep -c '^<') $(diff $_wuK "$T/wuNo/incant/kantGrammar" | grep -c '^>')" "1 0"
_ofeq "warmupT WU-4 THE WARM-UP PRINTS NOTHING: Start(); include(utilities); reads the same on both streams with the call and without (exits / stderr lines / same)" "$_wqx $(cat "$T/wuNo/wqn.x") / $(grep -c . "$T/wq.e") / $(cmp -s "$T/wq.o" "$T/wuNo/wqn.o" && cmp -s "$T/wq.e" "$T/wuNo/wqn.e" && echo same)" "0 0 / 1 / same"
_ofeq "warmupT WU-H7 WITHOUT THE CALL (the fixit as it was): nothing built, and all seven bodies refuse on makeInstruct (exit / sentinel / built / refusals / bodies run)" "$(cat "$T/wuNo/wun.x") $(grep -c '^WARMUPT SENTINEL' "$T/wuNo/wun.e") / $(grep '^WU-3 coded' "$T/wuNo/wun.e" | awk '{print $5}') $(grep '^WU-3 plain' "$T/wuNo/wun.e" | awk '{printf "%s", $5}') / $(grep -c '^REFUSED makeInstruct' "$T/wuNo/wun.e") $(grep -c '^REFUSED wu.* -- is marked newRoad' "$T/wuNo/wun.e") / $(grep -c '^WU-[12] ' "$T/wuNo/wun.e" "$T/wuNo/wun.o" | awk -F: '{n+=$2} END{print n}')" "0 1 / 0 00 / 7 7 / 0"
#  sentinelT's two ST-2 rows (above) are read with the warm-up, since sentinelT includes utilities. This row says they read the
#  same without it: a first draft of the warm-up counted with n = n + 1, left a value in the shared scratch field, and turned
#  both red (SEQ 816). The warm-up does no arithmetic.
_ofeq "warmupT sentinelT's two ST-2 lines read as banked with the warm-up, and the same without it" "$(grep '^ST-2 ' "$T/snt" | sed 's/ *(.*//' | tr '\n' ';') | $(grep '^ST-2 ' "$T/wuNo/wsn.o" | sed 's/ *(.*//' | tr '\n' ';')" "ST-2 caller read       = 222;ST-2 statement after   = 0; | ST-2 caller read       = 222;ST-2 statement after   = 0;"
echo "-- the stash file and incant's root (SEQ 688)."
#  ⚑ stashCheck -- incant/stash is GENERATED from the hand-kept list incant/stashList (Tony, 2026-11-17): a fresh regeneration
#  must equal the committed file. The walk's three refusals (a listed name with no file, with two files, a directory that cannot
#  be read) were each driven by hand at SEQ 688 and wrote nothing.
_skOut=$(INCANT="$B" genLadder/stash.sh --check 2>&1); _skx=$?
#  RE-PINNED SEQ 700: 2 -> 3 entries, tabForm joined incant/stashList (tabs stroke 1); the two rows below move together.
#  RE-PINNED SEQ 741: 3 -> 4 entries, colorList joined incant/stashList (the pour stroke); the two rows move together again.
#  RE-PINNED SEQ 818: 4 -> 5 entries, IBkant joined incant/stashList (Tony, 2026-12-01); the two rows move together again.
_ofeq "stash incant/stash = a fresh regeneration from incant/stashList (exit / line)" "$_skx $(echo "$_skOut" | head -1 | sed 's/^ *//')" "0 ok    incant/stash = a fresh regeneration (5 entries)"
#  ⚑ stashRefusals -- the walk's three refusals, each on a scratch tree (stash.sh --in: run there, never write; SEQ 689). The tree
#  links every incant file and IncantForms; one file is replaced per case. A control tree, unchanged, would write 2.
_swR=$PWD; _swT () { rm -rf "$T/sw.$1"; mkdir -p "$T/sw.$1/incant"; ln -s "$_swR/IncantForms" "$T/sw.$1/IncantForms"; for _f in "$_swR"/incant/*; do ln -s "$_f" "$T/sw.$1/incant/"; done; }
_swM=$(md5 -q incant/stash)
_swT ctl; _swCtl=$(INCANT="$B" genLadder/stash.sh --in "$T/sw.ctl" 2>&1); _swCtlx=$?
_swT none; rm "$T/sw.none/incant/stashList"; sed 's/^        descriptions;$/        descriptions;\n        zzNoSuchForm;/' incant/stashList > "$T/sw.none/incant/stashList"
_swNone=$(INCANT="$B" genLadder/stash.sh --in "$T/sw.none" 2>&1); _swNonex=$?
_swT two; cp IncantForms/Windows/firstLight "$T/sw.two/incant/firstLight"
_swTwo=$(INCANT="$B" genLadder/stash.sh --in "$T/sw.two" 2>&1); _swTwox=$?
_swT dir; rm "$T/sw.dir/incant/stashWalk"; sed 's|directory="incant" load|directory="incantNoSuchDir" load|' incant/stashWalk > "$T/sw.dir/incant/stashWalk"
_swDir=$(INCANT="$B" genLadder/stash.sh --in "$T/sw.dir" 2>&1); _swDirx=$?
_ofeq "stash walk control: an unchanged tree would write 5 (exit / line)" "$_swCtlx $(echo "$_swCtl" | sed 's/^ *//')" "0 would write 5 entries"
_ofeq "stash walk a listed name with no file: refused by name, nothing written (exit / refusal / failed)" "$_swNonex $(echo "$_swNone" | grep -c 'REFUSED stash -- zzNoSuchForm is on the list and no stated directory has a file of that name') $(echo "$_swNone" | grep -c 'nothing written')" "1 1 1"
_ofeq "stash walk a listed name with two files: refused naming both" "$_swTwox $(echo "$_swTwo" | grep -c 'REFUSED stash -- two files named firstLight : IncantForms/Windows/firstLight and incant/firstLight')" "1 1"
_ofeq "stash walk a stated directory that cannot be read: refused by name" "$_swDirx $(echo "$_swDir" | grep -c 'REFUSED stash -- a stated directory cannot be read: incantNoSuchDir')" "1 1"
_ofeq "stash walk none of the four wrote incant/stash (md5 unchanged)" "$(md5 -q incant/stash)" "$_swM"
#  ⚑ incantRoot -- getFile retries a relative path under INCANT_ROOT, else the directory the source was compiled in, recorded
#  in the binary at build time. So a run from outside a checkout works on the machine that built it. A copy of the binary on
#  another machine, with no INCANT_ROOT set, finds no such directory: Start() cannot open incant/setup and the run exits 2.
#  That case is pinned here with INCANT_ROOT naming a missing directory, which takes the same path in getFile. Not cured (SEQ 688).
mkdir -p "$T/rootRun"; printf 'Start();\ncerr "ROOT OK":;\nstop();\n' > "$T/rootRun/rootProbe"
( cd "$T/rootRun" && env -u INCANT_ROOT "$B" rootProbe > ro1.o 2> ro1.e; echo $? > ro1.x
  INCANT_ROOT=/nonexistent/incantRoot "$B" rootProbe > ro2.o 2> ro2.e; echo $? > ro2.x )
_ofeq "incantRoot a run from outside the checkout, no INCANT_ROOT: the built-in root opens incant/setup (exit / ROOT OK)" "$(cat "$T/rootRun/ro1.x") $(grep -c '^ROOT OK' "$T/rootRun/ro1.e")" "0 1"
_ofeq "incantRoot no root to be found (another machine's case): exit 2, getFile names incant/setup, nothing runs" "$(cat "$T/rootRun/ro2.x") $(grep -c 'getFile: could not open file: incant/setup' "$T/rootRun/ro2.e") $(grep -c '^ROOT OK' "$T/rootRun/ro2.e")" "2 1 0"

#  ---------------------------------------------------------------------------
#  ownTermLocalT -- a rule body that names one of the rule's own terms gets a LOCAL
#  holding the label, never the global of that name the term matches with (Tony,
#  2026-11-24; resolveName, ownTermIsLocal). hits 3 is the non-zero sibling: the
#  term matched on all three fires. H7 (the change removed, rebuilt): the line
#  reads isGroup 0 data 0 hits 1 text [ otSep ].
run1 ownTermLocalT "$T/otl";  check "ownTermLocalT runs" 0 $?
sentinel "ownTermLocalT sentinel" "$T/otl" "OWNTERMLOCALT SENTINEL"
_otl=$(grep "^OT global" "$T/otl" | tr -s ' ')
if [ "$_otl" = "OT global isGroup 0 data 13 hits 3 text [ ; ] " ]; then
    echo "  ok    ownTermLocalT: the global a term matches with is untouched after three fires, and the body saw the label each time"; green=$((green+1))
else
    echo "  FAIL  ownTermLocalT: got [$_otl] want [OT global isGroup 0 data 13 hits 3 text [ ; ] ]"; fail=1
fi

#  ---------------------------------------------------------------------------
#  heldFieldEndT -- a field pushed with pushInputField is its own floor (SEQ 779,
#  2026-11-25; the cure of fixit heldFieldEndLosesFile, retired by mapping to these
#  rows). A rule that reads the field to its very end fails THERE and the calling
#  file goes on. Every row prints its count, and each wants a non-zero one but
#  HF-3, whose sibling is HF-4's outer count. H7 (2026-11-25, the floor line taken
#  out of pushInputField, rebuilt): no HF line prints and no sentinel, at exit 0 --
#  the file is lost at the first field's end.
run1 heldFieldEndT "$T/hfe";  check "heldFieldEndT runs" 0 $?
sentinel "heldFieldEndT sentinel" "$T/hfe" "HELDFIELDEND SENTINEL"
_hfe=$(grep '^HF-' "$T/hfe" | sed 's/^\(HF-[0-9]\).*: \(.*\)$/\1 \2/; s/(want [0-9]*)//g; s/, and the .*//' | tr -s ' ' | tr '\n' ';')
_hfw="HF-1 lines 2 ;HF-2 cells 4 ;HF-3 its second line read, then its own end 0 ;HF-4 outer lines 2 inner cells 4 ;HF-5 lines 4 ;"
if [ "$_hfe" = "$_hfw" ]; then
    echo "  ok    heldFieldEndT: a pushed field read to its very end ends THERE -- the file goes on, a set-delimited field too, nested fields each end alone, and the floor is put back = [$_hfw]"; green=$((green+1))
else
    echo "  FAIL  heldFieldEndT: got [$_hfe] want [$_hfw]"; fail=1
fi

#  helperLoud close the fleet's end of the FIFO and let tee drain (bounded: a stray child may hold it open), then read it
if [ -n "$_popTee" ]; then
    exec 2>&3 3>&-
    _w=0; while kill -0 $_popTee 2>/dev/null && [ $_w -lt 20 ]; do sleep 0.1; _w=$((_w+1)); done
    _cnf=$(grep -c 'command not found' "$T/.stderr" 2>/dev/null)
    if [ "${_cnf:-0}" != 0 ]; then
        grep 'command not found' "$T/.stderr" | sed 's/^/  FAIL  /'
        echo "  FAIL  the fleet's own output has $_cnf 'command not found' line(s) -- those rows did not run"; fail=1
    fi
fi
#  timedOutFoot a capped direct run killed at the cap fails the suite by name (SEQ 512 R3, H5)
for _to in "$T"/.timedOut.*; do
    [ -e "$_to" ] || continue
    echo "  FAIL  ${_to##*.timedOut.} TIMED OUT -- a capped direct run was killed; every row that read it measured nothing"; fail=1
done
#  lateAttrT -- an attribute added after the members goes before the first member (Tony, 2026-11-27, SEQ 791). Both sit on one chain; before, a late +% landed
#  after the members. H7 (run SEQ 791, on the committed fix): without addAttribute's placeBeforeMembers call LA-2, LA-3, LA-5, LA-6 and LA-8 go red; LA-1, LA-4 and LA-7 are
#  the controls and stay green (the definition's own order, the filtered walks, and a field with no member).
_laF=$(ip lateAttrT)
perl -e 'alarm 30; exec @ARGV' "$B" "$_laF" > "$T/la.o" 2> "$T/la.e"; _laX=$?
_lap () { awk -v pg="$1" '/^LA PAGE/{b=$3; next} /^LA SENTINEL/{b=0} b==pg{$1=$1; print}' "$T/la.e" | sed 's/^ALL //; s/^ITERATE //; s/^POS //' | tr '\n' ',' | sed 's/,$//'; }
_ofeq "lateAttrT exit status" "$_laX" "0"
_ofeq "lateAttrT sentinel" "$(grep -c '^LA SENTINEL' "$T/la.e")" "1"
_ofeq "lateAttrT LA-1 control: as defined, attributes then the member (name affiliation, 1 = attribute)" "$(_lap 1)" "one 1,two 1,m1 0"
_ofeq "lateAttrT LA-2 +% laLate lands at the end of the attributes, before the member" "$(_lap 2)" "one 1,two 1,laLate 1,m1 0"
_ofeq "lateAttrT LA-3 iterate walks the same chain order" "$(_lap 3)" "one,two,laLate,m1"
_ofeq "lateAttrT LA-4 control: for ... attributes and for ... members filter as before" "$(_lap 4)" "ATTRS one,ATTRS two,ATTRS laLate,MEMBERS m1"
_ofeq "lateAttrT LA-5 position reads: [3] is laLate, [4] is m1" "$(_lap 5)" "laLate m1"
_ofeq "lateAttrT LA-6 a second late attribute goes after the first; a member added later still goes last" "$(_lap 6)" "one 1,two 1,laLate 1,laLate2 1,m1 0,laMem 0"
_ofeq "lateAttrT LA-7 control: no member yet, the attribute is added at the end and the member after it" "$(_lap 7)" "one 1,laLate 1,laMem 0"
_ofeq "lateAttrT LA-8 no attribute and one member: both late attributes land before it, in the order added" "$(_lap 8)" "laLate 1,laLate2 1,laMem 0"

#  newRoadRefusedFoot (Clay's GO 3 item 3c, Tony's ruling 2026-11-29; SEQ 810). Every capture this run left in $T is read for the line
#  "REFUSED <action> -- is marked newRoad, and its body does not build", and the result is compared BY NAME with the bank below: capture file,
#  action, count. A refused marked body can leave every stdout row green (setLook was refused in baselineTestsNew from seal 563, group 4, and no
#  row saw it: the refusal is on stderr and BN-3 / BN-4 read stdout). A capture or an action not in the bank fails this row by name.
#  THE BANK, by fixture: baseN.err is baselineTestsNew's stderr (setFrame, twice: testSetFrame calls it twice; the fault is fixit
#  newRoadAfterParserStart, and BN-4 is banked red for it); nm.e is newRoadMarkT's (nmBad, twice, refused on purpose: its own rows read it);
#  wu.e is warmupT's (wuBadFor, once, refused on purpose: WU-2 reads it; SEQ 818); tt.e is takesTwoT's (five, refused on purpose: its own rows read them; SEQ 844).
_nrBank='baseN.err setFrame 2
nm.e nmBad 2
tt.e ttN1 1
tt.e ttN2 1
tt.e ttN4 1
tt.e ttN7 1
tt.e ttN8 1
wu.e wuBadFor 1'
_nrGot="$(for _nf in "$T"/*; do [ -f "$_nf" ] || continue; grep -o 'REFUSED [A-Za-z0-9]* -- is marked newRoad, and its body does not build' "$_nf" 2>/dev/null | awk -v f="${_nf##*/}" '{c[$2]++} END {for (a in c) print f, a, c[a]}'; done | sort)"
_nrNew="$(printf '%s\n' "$_nrGot" | grep -v '^$' | while IFS= read -r _nl; do printf '%s\n' "$_nrBank" | grep -qxF "$_nl" || echo "$_nl"; done)"
if [ -n "$_nrNew" ]; then
    printf '%s\n' "$_nrNew" | while IFS= read -r _nl; do echo "  FAIL  a marked newRoad body was REFUSED and is not in the bank (capture, action, count): $_nl"; done; fail=1
else
    _ofeq "marked newRoad bodies refused in this run, by capture and action, are exactly the bank (lines)" "$(printf '%s\n' "$_nrGot" | grep -c .) $([ "$_nrGot" = "$_nrBank" ] && echo same || echo "differs: $(printf '%s' "$_nrGot" | tr '\n' ',')")" "$(printf '%s\n' "$_nrBank" | grep -c .) same"
fi
#  missingFixtureFoot every fixture a row ran must have existed; a missing one makes the rows that read it measure nothing
for _mf in "$T"/.missingFixture.*; do
    [ -e "$_mf" ] || continue
    echo "  FAIL  fixture MISSING: ${_mf##*.missingFixture.} -- every row that ran it measured nothing"; fail=1
done
echo ""
if [ $fail = 0 ]; then echo "POP PASSED -- $green green / $parked parked-WIP"
else echo "POP FAILED -- $green green / $parked parked-WIP"; fi
if [ $parked != 0 ]; then
    echo "              parked = iterator fixtures pinned to the OLD design;"
    echo "              semantics are Tony's offline work and nothing is owed until it lands."
fi
rm -rf "$T"
exit $fail
