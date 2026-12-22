#!/bin/bash
#  seal.sh -- THE SEAL'S FLEET, IN A CLONE OF ITS OWN WITH ITS OWN BINARY (Clay's GO 1, Tony's yes, 2026-12-22).
#  It never touches ~/bin/incant, and it never writes a file in the tree you are working in.
#
#     genLadder/seal.sh setup                  make or refresh the clone (three repos) and build it once
#     genLadder/seal.sh check                  no merge: trunk as it stands live, built and run against the captures
#     genLadder/seal.sh try <branch>           the buy, rehearsed: merge, build, run, compare; nothing committed to trunk, nothing pushed
#     genLadder/seal.sh buy <branch> <file>    THE STROKE SEAL: merge <branch> into trunk in the clone (support's branch
#                                              of the same name too, if there is one), put <file>'s FIRST line on the
#                                              shared page under "## Last seal", commit with <file> as the message,
#                                              build, run the checklist, and PUSH ONLY IF EVERYTHING READS AS BANKED.
#
#  Run it in the background. It ends in ONE line, VERDICT ..., also left in $R/verdict.txt; what did not match is in
#  $R/out/. Exit 0 is SEALED (or, for check, AS BANKED); anything else is a call for Clod.
#
#  WHAT "AS BANKED" MEANS: the captures in the MERGED tree. A stroke that moves a number re-banks it ON ITS BRANCH
#  (docs/sealCaptures/counts.txt, pop.fails.txt, formsPop.txt, ...), so the buy compares trunk-with-the-branch against
#  what the branch said it would read.
#
#  WHAT IT DOES NOT DO: it does not retok. It builds the committed .mm, so it STOPS when the merge's sources differ from
#  the branch's (trunk moved under the branch: a retok is owed, in the main tree). And dirCheck stays a shutdown step in
#  the main tree: it needs the gitignored Directives.
#
#  The clone lives OUTSIDE Dropbox and outside /tmp (a /tmp clone is reaped overnight): $SEALROOT, default below.
set -u
LIVE=/Users/anthony/Library/CloudStorage/Dropbox/data/InProcess
SUP=/Users/anthony/Library/CloudStorage/Dropbox/data/support
R=${SEALROOT:-$HOME/Library/Caches/incantSeal}
TRUNK=jit-unified-emit-wip
G=$R/InProcess/Groups
BIN=$R/dd/Build/Products/Debug/Groups
O=$R/out
PBX=$R/InProcess/TOK/TOK.xcodeproj/project.pbxproj

say ()     { printf '%s  %s\n' "$(date +%H:%M:%S)" "$*"; }
verdict () { printf 'VERDICT %s\n' "$*" | tee "$R/verdict.txt"; }
stop ()    { verdict "STOP -- $*  (details: $O)"; exit 1; }

setup () {
    mkdir -p "$R/InProcess" "$O"
    if [ ! -d "$G/.git" ]; then
        say "cloning the three repos into $R"
        git clone -q -o live "$LIVE/Groups" "$G"                 || exit 1
        git clone -q -o live "$LIVE/TOK"    "$R/InProcess/TOK"   || exit 1
        git clone -q -o live "$SUP"         "$R/support"         || exit 1
        git -C "$G"         remote add origin "$(git -C "$LIVE/Groups" remote get-url origin)"
        git -C "$R/support" remote add origin "$(git -C "$SUP" remote get-url origin)"
        for d in Frame Include KeyTable; do ln -s "$R/support/$d" "$R/InProcess/$d"; done
        for d in Parse Tokf PLG Bot Buffer.C Buffer.mm GroupList.h RuleStuff.h PLGmain.C Stash; do
            [ -e "$LIVE/$d" ] && ln -s "$LIVE/$d" "$R/InProcess/$d"
        done
    fi
}

#  sync -- the clone's three repos to what is live now. The clone is disposable: it is reset, never merged into.
sync () {
    git -C "$G" fetch -q live || stop "fetch of Groups failed"
    git -C "$G" merge --abort 2>/dev/null
    git -C "$G" checkout -q -f -B "$TRUNK" "live/$TRUNK" && git -C "$G" reset -q --hard "live/$TRUNK" && git -C "$G" clean -qfd
    BASE=$(git -C "$G" rev-parse HEAD)
    git -C "$R/support" fetch -q live || stop "fetch of support failed"
    git -C "$R/support" merge --abort 2>/dev/null
    git -C "$R/support" checkout -q -f -B main live/main && git -C "$R/support" reset -q --hard live/main
    SBASE=$(git -C "$R/support" rev-parse HEAD)
    git -C "$R/InProcess/TOK" fetch -q live || stop "fetch of TOK failed"
    git -C "$R/InProcess/TOK" checkout -q -f --detach live/main
    sed -i '' -e "s|/Users/anthony/Dropbox/data/InProcess/|$R/InProcess/|g" \
              -e "s|/Users/anthony/Library/CloudStorage/Dropbox/data/InProcess/|$R/InProcess/|g" \
              -e "s|/Users/anthony/Dropbox/data/support/|$R/support/|g" \
              -e "s|/Users/anthony/Library/CloudStorage/Dropbox/data/support/|$R/support/|g" "$PBX"
    #  the gitignored inputs some fixtures read; copied, never deleted
    for d in IncantForms/Tests Tests; do
        [ -d "$LIVE/Groups/$d" ] && rsync -a "$LIVE/Groups/$d/" "$G/$d/"
    done
    [ -f "$LIVE/Groups/IncantForms/WorkingOn/incant++" ] && cp -p "$LIVE/Groups/IncantForms/WorkingOn/incant++" "$G/IncantForms/WorkingOn/incant++"
}

build () {
    say "building (log: $R/build.log)"
    xcodebuild -project "$R/InProcess/TOK/TOK.xcodeproj" -scheme Groups -configuration Debug -derivedDataPath "$R/dd" build > "$R/build.log" 2>&1 \
        || { tail -20 "$R/build.log" > "$O/build.tail"; stop "the build failed"; }
    _n=$(grep -c "$LIVE/Groups" "$R/build.log")
    [ "$_n" = 0 ] || stop "the build log names $_n live Groups paths: the clone compiled live files"
    [ -x "$BIN" ] || stop "no binary at $BIN"
}

#  strip -- the lines of an instrument's output that move for reasons that say nothing (H1's binary echo, H3 noise)
strip () { grep -v -e '^ *bin  ' -e '^binary:' -e 'size [0-9]* *mtime' -e 'STALE' "$1"; }

#  fleet -- the checklist, run from the clone's Groups with the clone's binary, each compared against its capture.
#  Every instrument prints one line; a mismatch leaves its diff in $O and counts.
fleet () {
    cd "$G" || stop "no clone Groups"
    export INCANT="$BIN" INCANT_NOVIEW=1
    bad=0; rm -f "$O"/*.out "$O"/*.diff "$O/counts.now"
    _x=$(git ls-files -s genLadder/pop.sh jitLadder/ladder.sh genLadder/decodePop.sh genLadder/ddPop.sh genLadder/printPop.sh genLadder/fixitNag.sh genLadder/dirCheck.sh genLadder/formsPop.sh genLadder/seal.sh | grep -v '^100755')
    [ -z "$_x" ] && say "ok    exec bits" || { say "RED   exec bits: $_x"; bad=$((bad+1)); }
    for n in pop ladder formsPop printPop decodePop ddPop; do
        case $n in ladder) s=jitLadder/ladder.sh;; *) s=genLadder/$n.sh;; esac
        _t=$(date +%s); ./$s > "$O/$n.out" 2>&1; echo $? > "$O/$n.exit"
        say "ran   $n  exit $(cat "$O/$n.exit")  $(( $(date +%s) - _t ))s"
    done
    perl -e 'alarm 120; exec @ARGV' "$BIN" incant/frontier > "$O/frontier.out" 2>&1; echo $? > "$O/frontier.exit"

    #  the counts, read off the runs, against docs/sealCaptures/counts.txt
    {
        echo "pop green $(grep -c '^  ok' "$O/pop.out") red $(grep -c '^  FAIL' "$O/pop.out") exit $(cat "$O/pop.exit")"
        echo "ladder exit $(cat "$O/ladder.exit")"
        echo "formsPop green $(grep -c '^  ok' "$O/formsPop.out") red $(grep -c '^  FAIL' "$O/formsPop.out")"
        echo "printPop exit $(cat "$O/printPop.exit")"
        echo "ddPop green $(grep -c '^  ok' "$O/ddPop.out") red $(grep -c '^  FAIL' "$O/ddPop.out")"
        echo "frontier exit $(cat "$O/frontier.exit")"
        echo "canary $(grep -c '^extern' GroupRules.h)"
    } > "$O/counts.now"
    cmpTo () {   # cmpTo <label> <now> <banked>
        if diff "$2" "$3" > "$O/$1.diff" 2>&1; then say "ok    $1 = its capture"; rm -f "$O/$1.diff"
        else say "RED   $1 differs from its capture ($(grep -c '^[<>]' "$O/$1.diff") lines): $O/$1.diff"; bad=$((bad+1)); fi
    }
    cmpTo counts "$O/counts.now" docs/sealCaptures/counts.txt
    #  the bank holds its FAIL rows flush left under # comment lines
    grep '^  FAIL' "$O/pop.out" | sed 's/^ *//' | sort > "$O/pop.fails.now"; grep -v '^#' docs/sealCaptures/pop.fails.txt | sed 's/^ *//' | sort > "$O/pop.fails.bank"
    cmpTo pop.fails "$O/pop.fails.now" "$O/pop.fails.bank"
    for n in formsPop decodePop frontier; do
        strip "$O/$n.out" > "$O/$n.now"; strip docs/sealCaptures/$n.txt > "$O/$n.bank"; cmpTo $n "$O/$n.now" "$O/$n.bank"
    done
    say "counts: $(tr '\n' ';' < "$O/counts.now")"
    cd - > /dev/null
}

case ${1:-} in
setup)
    setup; sync; build; say "the clone is at $R, its binary at $BIN"; verdict "SETUP DONE" ;;
check)
    setup; sync; say "check: trunk at $(git -C "$G" log -1 --format=%h)"; build; fleet
    [ $bad = 0 ] && { verdict "AS BANKED -- trunk $(git -C "$G" log -1 --format=%h): $(tr '\n' ';' < "$O/counts.now")"; exit 0; }
    stop "check: $bad instruments do not read as banked" ;;
buy|try)
    mode=$1; br=${2:?branch}
    if [ $mode = buy ]; then msg=${3:?message file}; [ -s "$msg" ] || { echo "no message file $msg"; exit 2; }; fi
    setup; sync
    git -C "$G" rev-parse -q --verify "live/$br" > /dev/null || stop "no branch $br in the live Groups"
    say "$mode: $br ($(git -C "$G" log -1 --format=%h "live/$br")) onto trunk $(git -C "$G" log -1 --format=%h)"
    git -C "$G" merge -q --no-ff --no-commit "live/$br" > "$O/merge.out" 2>&1 || stop "the Groups merge of $br has conflicts"
    #  no retok here: the committed .mm is right only when the merge's sources are the branch's
    _src=$(git -C "$G" diff --name-only "live/$br" -- '*.twk' '*.rtn' '*.mm' '*.h' '*.ext' groupIncludes grammar)
    [ -z "$_src" ] || stop "trunk moved under $br: the merge's sources differ from the branch's, a retok is owed: $(echo $_src)"
    #  the one line on the shared page: the message's first line, put first under the heading
    if [ $mode = buy ]; then
        _line=$(head -1 "$msg")
        perl -0pi -e 'BEGIN{$l=shift} s/(## Last seal\n)/$1$l\n/ or die "no Last seal heading\n"' "$_line" "$G/docs/wakeup.md" || stop "docs/wakeup.md has no '## Last seal' heading"
        git -C "$G" add docs/wakeup.md && git -C "$G" commit -q -F "$msg" || stop "the merge commit failed"
    else git -C "$G" commit -q -m "try $br (never pushed)" || stop "the merge commit failed"; fi
    sup=""
    if git -C "$R/support" rev-parse -q --verify "live/$br" > /dev/null && [ -n "$(git -C "$R/support" rev-list "main..live/$br")" ]; then
        git -C "$R/support" merge -q --no-ff -m "Merge $br (bought with Groups' branch of the same name)" "live/$br" > "$O/merge.support.out" 2>&1 || stop "the support merge of $br has conflicts"
        sup=" support $(git -C "$R/support" log -1 --format=%h)"
    fi
    build; fleet
    [ $bad = 0 ] || stop "$mode $br: $bad instruments do not read as banked; nothing pushed"
    if [ $mode = try ]; then verdict "WOULD SEAL -- $br on trunk $(git -C "$G" log -1 --format=%h "$BASE") reads as banked: $(tr '\n' ';' < "$O/counts.now")"; exit 0; fi
    #  nothing may have landed on trunk while this ran
    [ "$(git -C "$LIVE/Groups" rev-parse "$TRUNK")" = "$BASE" ] || stop "live trunk moved during the seal; nothing pushed"
    [ "$(git -C "$SUP" rev-parse main)" = "$SBASE" ]            || stop "live support moved during the seal; nothing pushed"
    if [ -n "$sup" ]; then git -C "$R/support" push -q origin main > "$O/push.out" 2>&1 || stop "the support push failed"; fi
    git -C "$G" push -q origin "$TRUNK" "$TRUNK:main" >> "$O/push.out" 2>&1 || stop "the Groups push failed"
    #  bring the live repos' refs up: a fetch moves a branch only when it is not the one checked out, and only forward
    live=""
    for pair in "$LIVE/Groups:$TRUNK main" "$SUP:main"; do
        d=${pair%%:*}; for b in ${pair#*:}; do
            if [ "$(git -C "$d" rev-parse --abbrev-ref HEAD)" = "$b" ]; then live="$live; in $(basename "$d") on $b: git pull --ff-only"
            else git -C "$d" fetch -q origin "$b:$b" >> "$O/push.out" 2>&1 || live="$live; $(basename "$d") $b did not move"; fi
        done
    done
    verdict "SEALED -- $br merged as $(git -C "$G" log -1 --format=%h)$sup, pushed, main = trunk: $(tr '\n' ';' < "$O/counts.now")${live:+  OWED$live}" ;;
*)
    sed -n '2,14p' "$0"; exit 2 ;;
esac
