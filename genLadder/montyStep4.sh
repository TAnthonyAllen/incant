#!/bin/bash
export INCANT_NOVIEW=1   # SEQ 686: show never opens a viewer from a script of Clod's
#  montyStep4.sh -- full monty step 4 (2026-12-03, SEQ 831): THE REPORT, not a seal instrument and on no checklist. It prints
#  counts and times; neither is a row (rule H3: the counts move whenever a marked body is edited). formsPop pins what must hold.
#      TABLE   per marked body: compiled or not, statements its compiled function ran in show(firstLight), and its TOP-LEVEL
#              statements native / testOP (a top-level statement is what kwCompile writes one piece of text for).
#      KINDS   the top-level testOP statements by operator, largest first; then the same for every statement INSIDE one
#              (an if or a loop is all-or-nothing, so what is inside says what would have to be native to free it).
#      SPEED   show(firstLight), the whole process, best of RUNS: the door off, the door on; then a show done twice, so
#              the second show's cost (nothing left to build or compile) reads as the difference, both ways.
#  usage: genLadder/montyStep4.sh [runs, default 5]
cd "$(dirname "$0")/.." || exit 1
B="${INCANT:-$HOME/bin/incant}"; RUNS="${1:-5}"
T=$(mktemp -d); OUT=IncantForms/PDF/output.pdf
echo "  bin   $B"; echo "  bin   $(stat -L -f '%z bytes  %Sm' "$B")"
[ -f "$OUT" ] && cp "$OUT" "$T/keep.pdf"
perl -e 'alarm 120; exec @ARGV' "$B" incant/pop/montyJitT > "$T/o" 2> "$T/e"; x=$?
[ "$x" = 0 ] && grep -q '^MONTY SENTINEL' "$T/o" || { echo "montyStep4: montyJitT did not run to its end (exit $x)"; exit 1; }
echo; echo "TABLE  body, compiled, statements run compiled, top-level native / testOP"
grep '^MJ BODY ' "$T/e" | while read -r _ _ name _ k _ ran; do
    nat=$(grep -c "^MJ STMT $name depth 1 native 1 " "$T/e"); tst=$(grep -c "^MJ STMT $name depth 1 native 0 " "$T/e")
    printf '    %-16s %s  ran %5d   %3d / %3d\n' "$name" "$([ "$k" = 1 ] && echo compiled || echo REFUSED)" "$ran" "$nat" "$tst"
done
#  showNow (group 7c) is built only by a show of a form already loaded, so its line comes from montyJitTwiceT, a show done twice
perl -e 'alarm 120; exec @ARGV' "$B" incant/pop/montyJitTwiceT > "$T/o2" 2> "$T/e2"; x2=$?
[ "$x2" = 0 ] && grep -q '^MONTY SENTINEL' "$T/o2" || { echo "montyStep4: montyJitTwiceT did not run to its end (exit $x2)"; exit 1; }
grep '^MJ BODY showNow ' "$T/e2" | while read -r _ _ name _ k _ ran; do
    nat=$(grep -c "^MJ STMT $name depth 1 native 1 " "$T/e2"); tst=$(grep -c "^MJ STMT $name depth 1 native 0 " "$T/e2")
    printf '    %-16s %s  ran %5d   %3d / %3d   (in the second of two shows)\n' "$name" "$([ "$k" = 1 ] && echo compiled || echo REFUSED)" "$ran" "$nat" "$tst"
done
grep '^MJ STMT showNow ' "$T/e2" >> "$T/e"
echo "    TOTAL top-level: $(grep -c ' depth 1 native 1 ' "$T/e") native of $(grep -c ' depth 1 ' "$T/e")"
echo; echo "KINDS  top-level statements on testOP, by operator"
grep ' depth 1 native 0 ' "$T/e" | awk '{k[$NF]++} END {for (o in k) printf "    %4d  %s\n", k[o], o}' | sort -rn
echo; echo "KINDS  statements inside those (any depth below the top), by operator"
grep '^MJ STMT ' "$T/e" | awk '$5 > 1 {k[$NF]++} END {for (o in k) printf "    %4d  %s\n", k[o], o}' | sort -rn
mk () { { echo 'Start();'; [ "$1" = on ] && echo 'kantJit = 1;'; echo 'include(utilities);'; for i in $(seq "$2"); do echo 'show(firstLight);'; done; echo 'print "S4 SENTINEL":;'; echo 'stop();'; } > "$T/s.$1.$2"; }
best () { b=999999; for i in $(seq "$RUNS"); do t=$(perl -MTime::HiRes=time -e '$s=time; system("$ARGV[0] $ARGV[1] > $ARGV[2] 2>/dev/null"); printf "%d", (time-$s)*1000' "$B" "$1" "$T/so"); grep -q '^S4 SENTINEL' "$T/so" || { echo FAILED; return; }; [ "$t" -lt "$b" ] && b=$t; done; echo "$b"; }
echo; echo "SPEED  whole process, ms, best of $RUNS"
for n in 1 2; do for w in off on; do mk $w $n; eval "t_${w}_$n=$(best "$T/s.$w.$n")"; done; done
echo "    one show     door off $t_off_1   door on $t_on_1"
echo "    two shows    door off $t_off_2   door on $t_on_2"
echo "    the second show alone (two less one):   door off $((t_off_2 - t_off_1))   door on $((t_on_2 - t_on_1))"
rm -f "$OUT"; [ -f "$T/keep.pdf" ] && cp "$T/keep.pdf" "$OUT"
rm -rf "$T"
