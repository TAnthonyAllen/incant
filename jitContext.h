#include <set>
#include <functional>
#include <map>
// jitContext.h — Phase JIT codegen state (LLVM 22). Hand-written C++ — NOT tok-processed.
// JitData mirrors OLDtawkDoNotTouch/Tokf/JitData.h (the proven pattern): a global
// struct with fully-qualified llvm:: pointer fields + get/set methods. See
// docs/jitDesign.md (codegen) and docs/jit.md (frame/calling convention).
#ifndef JITCONTEXT_H
#define JITCONTEXT_H

#include "llvm/IR/LLVMContext.h"
#include "llvm/IR/IRBuilder.h"
#include "llvm/IR/Module.h"
#include "llvm/IR/Function.h"
#include "llvm/IR/Type.h"
#include "llvm/IR/Value.h"
#include "llvm/IR/Verifier.h"
#include "llvm/Support/TargetSelect.h"
#include "llvm/ExecutionEngine/Orc/LLJIT.h"
#include "llvm/Passes/PassBuilder.h"
#include "llvm/Transforms/Utils/Mem2Reg.h"
#include "llvm/Support/raw_ostream.h"
#include "llvm/AsmParser/Parser.h"
#include "llvm/Support/SourceMgr.h"
#include <memory>
#include <vector>
#include <string>

// WHY HAND-DECLARED GLOBALS LIVE IN THIS HEADER, a reason worth not re-learning: a file-scope `-% %-` passthrough
// in a .rtn is RELOCATED BY TOK TO THE END of the generated .mm, so a static declared there lands after its users
// ("use of undeclared identifier"), and a bare tok-level file-scope declaration is simply dropped. This header is
// hand-written and not tok-processed, so its declarations survive a retok. (gParseRecordArmed and the gKant* kant
// parse frame lived here for that reason; both were cut 2026-10-02, deepClean S5, with no reader left.)

// The builder the emitters write into. Set by the compile driver before walking
// an action body; grabbed by each emitter in a one-line -% %- (the only passthrough
// the otherwise tok-native emitters need). C++17 inline var → one definition across
// TUs, header-defined so it never reaches GroupRules.h.
inline llvm::IRBuilder<> *gJitBuilder = nullptr;

// The SSA value the action body last produced. The jitting gate (aCTionExpressioN)
// emits into gJitBuilder and leaves the running result here; the compile driver
// (jitRunAction) reads it after the body walk to emit the function's CreateRet.
// Single-result for the Phase-1 straight-line proof; widens to per-field rebox later.
inline llvm::Value *gJitResult = nullptr;

// Stack of pending "endif" merge blocks for the gIF emitter. jitIfBegin pushes
// the endif block (after emitting the CreateCondBr that splits to the then
// block); jitIfEnd branches the finished then block to it and resumes insertion
// there, popping. A stack (not a scalar) so nested ifs nest correctly. Header-
// inline like gJitBuilder so it never reaches GroupRules.h.
inline std::vector<llvm::BasicBlock*> gIfEndBlocks;

// Stack of pending "else" blocks, parallel to gIfEndBlocks and pushed/popped in
// lockstep with it (2026-07-31, the else arm). jitIfBegin now ALWAYS creates
// three blocks -- then, else, endif -- and branches the condition to then/else.
// jitIfElse closes the then arm and resumes in the else block; jitIfEnd closes
// whichever arm is current and resumes at endif.
//
// ALWAYS three, even when the source has no `else`, and that is deliberate: an
// if-without-else then emits an EMPTY else block that branches straight to
// endif. That is valid IR, it costs one branch that LLVM folds, and it means
// there is exactly ONE block topology instead of two -- so the no-else case
// cannot drift away from the with-else case, which is precisely how the else arm
// came to be missing in the first place.
inline std::vector<llvm::BasicBlock*> gIfElseBlocks;

// LOOP BLOCK TOPOLOGY (2026-07-31, rung J3). The loop analog of gIfElseBlocks
// /gIfEndBlocks, pushed and popped in lockstep so nested loops nest.
//
//   preheader -> br cond
//   cond:  <condition sub-walk emits HERE>  ; br i1 %c, body, exit
//   body:  <body sub-walk emits HERE>       ; br cond      <-- back edge
//   exit:  (emission continues here)
//
// ⚠ THE CONDITION IS EMITTED INSIDE `cond`, WHICH IS WHY jitLoopBegin RUNS
// BEFORE THE CONDITION WALK -- the opposite order from gIF, where the condition
// is emitted into the CURRENT block and jitIfBegin then splits. A loop's
// condition must re-execute every iteration, so it has to live in a block the
// back edge returns to. Get this backwards and the condition is evaluated once,
// before the loop, and the loop is infinite or never runs.
inline std::vector<llvm::BasicBlock*> gLoopCondBlocks;
inline std::vector<llvm::BasicBlock*> gLoopExitBlocks;

// The loop BODY block, needed only by `do` -- a while's back edge targets cond,
// a do's targets body. Pushed/popped in lockstep with the other two.
inline std::vector<llvm::BasicBlock*> gLoopBodyBlocks;

// SHORT-CIRCUIT TOPOLOGY (2026-08-11, the AND/OR rung -- docs/andOrRung.md (retired 2026-11-11, git 2144dde6)
// section 3 part 2). Two blocks, not three, and ONE SLOT:
//
//   <left arm emits into the current block>
//   store <short-circuit answer> -> slot     ; 0 for AND, 1 for OR
//   br i1 %left, scRhs, scEnd                ; AND: true evaluates the right
//   br i1 %left, scEnd, scRhs                ; OR:  false evaluates the right
//   scRhs: <right arm emits HERE>  store %right -> slot   br scEnd
//   scEnd: %out = load slot
//
// ⚠ NO BLOCK FOR THE SKIPPED PATH, and that is the point rather than a saving.
// PRE-STORING the short-circuit answer before the branch means the skipped arm
// needs no block, so there is no second place where a "false" could be written
// and no way for the two writers to disagree. The whole construct has ONE
// writer per path into ONE location.
//
// ⚠ NO PHI IS WRITTEN, per the never-write-a-phi rule. This DOES allocate --
// unlike the gIF emitter, whose comment correctly notes it has no allocas
// because a field slot is a baked absolute address. An AND/OR result is an
// EXPRESSION TEMPORARY with no field behind it, so it has no address to store
// to and genuinely needs a slot; mem2reg then inserts the phi. That is the
// documented resultSlotLanded pattern, and the difference from gIF is worth
// stating because the gIF comment would otherwise read as a blanket claim.
//
// Stacks, not scalars, so nested/chained conjunctions nest -- `a AND b AND c`
// builds two of these, and the inner must pop before the outer reads.
inline std::vector<llvm::BasicBlock*> gScEndBlocks;
inline std::vector<llvm::Value*>      gScSlots;

// THE RESULT SLOT (2026-07-31, Tony's ruling). An i32 alloca in the function's
// entry block holding the action's value. Every statement stores to it; the cap
// loads it and rets. gJitResult-as-last-value retires.
//
// WHY A SLOT AND NOT A PHI: the ruling is that the compiled action returns what
// the interpreted action returns, and the interpreted rule is "the value of the
// LAST EXECUTED STATEMENT" -- so on a two-armed if the answer differs per path
// and has to be merged. RESULTS ARE MEMORY, exactly as fields are: each arm
// STORES and the exit LOADS, and the merge is the memory location. No phi is
// written, and unlike the field slots this one IS an alloca, so mem2reg can
// promote it and insert the phi itself if it wants to.
//
// ⚠ It is the FIRST alloca this emitter has ever produced. The standing note
// that "mem2reg has nothing to promote" was true of field slots (baked absolute
// addresses) and is no longer true of the function as a whole.
inline llvm::Value *gJitResultSlot;

// Did ANY statement commit a value this run? Set by jitStoreResult, reset by
// jitRunAction. This replaces the old "is gJitResult non-null at the end" test,
// which the result slot falsified: a bracketing emitter (gIF, and later the
// loops) COMMITS its arms and then clears gJitResult on purpose, so a null
// in-flight value at the end became the NORMAL case for any action ending in
// control flow -- and the old guard read it as "the gate never fired" and
// bailed before emitting the return.
inline bool gJitEmitted;

// THE COMPILED FUNCTION, kept so it can be FIRED AGAIN without recompiling
// (2026-07-31, the jitLadder). Every rung must compile ONCE and fire TWICE at
// different inputs, because a right answer is not proof the COMPILED code
// produced it: under jitting the interpreter executes the body for real at emit
// time, so a naive end-to-end POP can go green on an emit-time side effect with
// the compiled function returning a baked constant -- right answer, wrong
// universe, exit 0 throughout. If the second fire tracks an input changed AFTER
// emission, the computation happened at RUN time. Nothing else proves it.
class GroupItem;
inline int (*gJitLastFn)(GroupItem*) = nullptr;
// What the last compiled body runs on is RE-READ at every fire, never cached:
// an action's argument changes between fires, which is the whole point of a
// refire. jitBodyField (jitEmitters.rtn) does the reading.
inline GroupItem *gJitLastAction = nullptr;
// THE PROBE DOOR (jitter station 2, 2026-09-23). Armed only inside jitProbeDrive:
// while gJitProbeCarrier is set, parseRule fires THAT carrier's compiled body in
// place of its BlocK -- the one line the door will change -- and everything
// around it (checkInput, frame, currentMETHOD, sukcess, exitFromParse) stays the
// interpreted road's. Null everywhere else, so an ordinary run cannot reach it.
inline GroupItem *gJitProbeCarrier = nullptr;
inline int (*gJitProbeFn)(GroupItem*) = nullptr;
// The door WATCHES the carrier on both roads -- counting how often that rule fired
// and how often it succeeded -- and FIRES the compiled body only when gJitProbeFn is
// set. A rule is judged by its own fires, wherever in the drive they happen.
inline int gProbeRuleFires = 0, gProbeRuleTrue = 0;
// jitRunAction compiles WITHOUT firing while this is set: a probe must never fire
// a parse body against whatever input happens to be live.
inline int gJitCompileOnly = 0;
// TERM CALLS, counted at runOP's rule arm, which BOTH roads pass at run time (the
// jitted one through jitTermCallRT). Only a count shows a skipped arm: values can
// agree while a right operand runs anyway.
inline int gTermCallCount = 0;
// jitProbeDrive's last reading, for an lldb driver to read back.
inline int gProbeVerdict = -9, gProbeConsumed = -9, gProbeLength = -9, gProbeTerms = -9;
inline int gProbeFires = -9, gProbeTrue = -9;

// Degrade count as a readable global rather than a function-local static, so a
// rung can ASSERT it. Zero is the claim "this rung's constructs are all covered
// -- nothing silently fell through to emit-time interpretation". Still a C++
// static and not a node slot, for CLAIM KANT-4's reason: GroupBody's value slots
// are one union and a counter parked in gCount destroys whatever shares it.
inline int gJitDegradeCount = 0;

// THE SLOT COUNTER (step 2, 2026-08-17). Counts emissions that went through an
// op's gJitEmitter slot rather than through its `if jitting` gate inside the
// interpreter op.
//
// ⚠ IT EXISTS BECAUSE THE MIGRATION IS VALUE-TRANSPARENT AND THEREFORE INVISIBLE
// TO EVERY VALUE ASSERTION. A migrated `*` and an unmigrated `*` emit the same
// IR and return the same answer -- that is the whole point of a presence-gated
// fork -- so a rung that checks the product cannot tell whether the slot fired,
// and would stay green with the registration deleted. This counter is the
// discriminator, and it is a COUNT rather than a message for H4's reason: an
// absence check on a trace line passes the day someone removes the line.
inline int gJitSlotCount = 0;

// THE UNARY REFUSAL COUNT (step 2 hardening, 2026-08-17). runOP's fork accepts
// any node carrying a gJitEmitter, and its seed gate spans isOperator AND
// isUnary -- so a unary op given a slot would be dispatched through a path that
// has never had an op-one-grade specimen. Nothing but convention prevented that.
//
// ⚠ IT IS A COUNT AND A LOUD LINE, NOT A SILENT SKIP, and that is KE-4's posture:
// REFUSALS ARE COUNTED, QUIET ACCEPTANCES ARE COUNTED BY NOTHING. A guard that
// merely declined would be indistinguishable from a guard that was never reached,
// which is the whole failure class this project keeps paying for.
//
// RETIRE THIS WHEN UNARY OPENS with its own specimen -- see the parked section of
// docs/jitSlotMigration.md. Retiring it means deleting the guard AND this counter
// AND the rung row that asserts it, by mapping, not by letting the line vanish.
inline int gJitSlotUnaryRefused = 0;

// THE COMPILE COUNTER (Clay SEQ 27 v2, 2026-08-04). Compile-on-first-fire is the
// ruling, so "did the second fire recompile?" is the POP's central question and
// it needs an instrument rather than an inference. Incremented ONCE per
// jitRunAction compile and printed with its VALUE on every fire (H4:
// presence-with-value, never absence-of-message). A check that asserted "no
// second compile happened" by the absence of a message would go green the day
// the message was deleted; asserting `count == 1` across two fires cannot.
inline int gJitCompileCount = 0;

// THE EMITTED IR, captured as TEXT for the `JiT` attribute. Captured in
// jitRunAction immediately BEFORE addIRModule, and that placement is forced, not
// stylistic: addIRModule std::move()s the module and the context into the JIT, so
// after that line there is no module left to print. Post-mem2reg, matching the
// INCANT_JIT_DUMP=1 dump, because what is recorded should be what RUNS.
// ⚠ RECORD, NOT DISPATCH. Nothing reconstructs a function pointer from this
// string. It exists for persistence and inspection, and Clay SEQ 27 v2 rules that
// boundary explicitly: dispatch is only ever through rStuff.jitMethod.
inline std::string gJitLastIR;
// compileIR's cache, by function name -- the function and its shape, 0 = i32 (ptr), 1 = ptr (ptr) -- and its compile count (the kant jitter's one door, SEQ 664, 666)
inline std::map<std::string,std::pair<void*,int>> gIRDoor;
inline int gIRDoorCompiles = 0;
//  doorQuiet set by processCode's jitDoor around its two calls while KantJitter's notes are off: compileIR then prints no COMPILED / REUSED line, so a run with kantJit on leaves stderr empty (Tony, 2026-12-03). A compile called by hand prints as before
inline int gIRDoorQuiet = 0;

// THE PRINT BUFFER IN FLIGHT (2026-08-04). jitEmitPrint brackets a print
// statement: one emitted call to jitPrintBegin acquires the buffer, one emitted
// call per item appends into it, one emitted call to opPrint sinks it. The
// buffer is an SSA value produced by the first call and consumed by the rest, so
// it has to survive between the emitter's own statements -- exactly the job
// gJitBuilder and the block stacks already do. A C++ local could not, because
// the walk between them is tok code, not one passthrough block.
// Cleared by jitEmitPrint on the way out (E1: nothing left in flight).
inline llvm::Value *gJitPrintBuf = nullptr;

// THE RESULT NODE IN FLIGHT (2026-08-05). A SECOND CHANNEL, on purpose, and the
// reason is one-channel-one-meaning rather than convenience: gJitResult means
// "the i32 value in flight", and "the GroupItem the last emitted op produced" is
// a DIFFERENT FACT. Conflating them is how a string accessor printed as a number.
//
// WHY IT EXISTS. opDot unboxes its result to a count, which is right for
// noPrinT/isMethoD and wrong for taG -- and the emitter CANNOT KNOW WHICH:
// the gate returns before opDot's interpreted body, so nothing populates
// tempField at emit time, and the accessor node's own datA describes the
// accessor, not its result. The type is a RUN-TIME fact.
// So the print path does not try to type it. It takes the NODE and hands it to
// appendGroup's existing pointer entry, which formats by the node's real datA at
// run time -- the same call the interpreted walk makes.
// ⚠ AND THE STALE-FRAME DISEASE CANNOT APPLY HERE, which is what makes the
// pointer safe in this one case: this node is FRESHLY COMPUTED by the emitted
// call, not a field whose live value is sitting in an unflushed frame slot.
inline llvm::Value *gJitResultNode = nullptr;
// ⚠ A SECOND CHANNEL, NOT A CLEVERER TEST OF THE FIRST (SEQ 138). gJitResultNode
// non-null means "a node value is in flight"; it does NOT mean "the thing being
// assigned is a node", because the slot survives its consumer. This flag says the
// latter and only the latter, is raised by jitEmitDeref, and is cleared by the
// consumer that acts on it. One channel, one meaning.
inline bool gJitLastIsNode = false;
// ⚠ WHICH NODE THE LAST DOT SEEDED, AND WITH WHAT (SEQ 297 R0, fixit jitDotAssign).
// jitEmitDot publishes its result into a node (ruler->tempField) and raises
// gJitLastIsNode; a `=` whose TARGET is that node is `x.name = v`, and must write
// the field through the accessor setter, not store into the copy. gJitLastIsNode
// cannot say this: it means "the last value is a node", and on `x.name = 1` the
// last node is the LEFT operand. So the dot records the node and the SSA value it
// seeded it with; jitEmitAssign matches BOTH, so a later re-seed of the same
// shared node by another emitter cannot be mistaken for the dot's.
inline GroupItem   *gJitDotSeeded    = nullptr;
inline llvm::Value *gJitDotSeededVal = nullptr;
inline llvm::Value *gJitDotProduct   = nullptr;
// ⚠ THE LAST COMPUTED VALUE (SEQ 365 R0). jitEmitBinary and jitEmitUnary's negate hand back
// their LEFT OPERAND carrying the result as its jitValue, so a store that follows lands in
// that operand's slot: a jitted `-a += 3` wrote a. Each records the SSA value it computed
// here, and refuseValueTarget refuses an assigning operator whose target's jitValue IS this
// value -- the value's identity, never a name or a flag. A read re-seeds the field with a
// fresh load, so a field read after the arithmetic no longer matches. Reset per function
// build (jitBuildFunction). An opDot product never comes from these emitters (R1).
inline llvm::Value *gJitComputedVal  = nullptr;
// ⚠ WHERE A TARGET'S VALUE LIVES (SEQ 141, F-50). jitEmitAssign's NODE branch
// stores through jitAssignNodeRT, which writes the FIELD; the ordinary branch
// stores into the jitSlot, which is a REGISTER. A print must read whichever one
// the value went to, and at emit time nothing on the node says which -- both
// look like `data=0, seeded=1`. So the emitter that DECIDES records it here, and
// the print consults it. One channel, one meaning; a set rather than a JitData
// bit because that would be a layout change for a fact the emitter owns.
inline std::set<void*> gJitFieldResident;
// ⚠ A FRAME SLOT CARRIES A VALUE, NEVER A KIND (2026-09-25). The jitted `=` stores
// the SSA into the slot; the interpreted `=` also gives the local the source's KIND.
// Nothing read a local's kind inside compiled code until jitOpFireRT, which hands the
// FIELD to a helper that picks by kind. So the scalar `=` records here which frame
// homes it has written this compile, in emission order, and the op-fire flush stamps
// the kind (setCount/setNumber) only for those -- a never-assigned local stays EMPTY,
// so it still picks by the argument's kind, as it does interpreted.
inline std::set<void*> gJitFrameAssigned;
// THE KIND A KINDLESS LOCAL'S WRITER GIVES IT (SEQ 388 R1, Tony): written by jitNoteWriter during the emit walk, keyed on
// the local's GroupBody; 5 = a count, 9 = a number (SEQ 524: its FIRST writer's, in walk order), anything else = that
// non-scalar kind (6 a holder or a cursor, 13 a string ...).
// Cleared at jitRunAction's entry and NOT by jitFlushTransient -- it is what a restart starts over knowing.
class GroupBody;
inline std::map<GroupBody*, int> gJitLocalKind;
inline int gJitKindRestarts = 0;
inline bool jitLocalNonScalar(GroupBody *b) {
    auto it = gJitLocalKind.find(b);
    return it != gJitLocalKind.end() && it->second != 5 && it->second != 9;
}
inline bool jitLocalNumber(GroupBody *b) {
    auto it = gJitLocalKind.find(b);
    return it != gJitLocalKind.end() && it->second == 9;
}
// THE IF-ARM NET (SEQ 524, Tony): walk order is not run-time order inside an if arm. gJitWriterArm is the arm each kindless
// local's first writer sits in (null: none); a later writer not in that arm puts the local in gJitArmNet. gJitWriterKinds is
// every writer's kind seen this build: 1 a count, 2 a number, 4 not known at build. The net refuses a local in gJitArmNet whose
// writers are not all of one kind (R2's ruling): one kind gets the same slot whichever runs first, and a writer not known at
// build cannot be said to agree. All cleared at each build's top, because each build's walk notes them again.
inline std::vector<void*> gJitArmStack;
inline std::map<GroupBody*, void*> gJitWriterArm;
inline std::map<GroupBody*, int> gJitWriterKinds;
inline std::set<GroupBody*> gJitArmNet;
// The jitter walk's witness counts (SEQ 525): every statement visited, arm statements included; each one native or handed.
inline int gJitWalkWalked = 0, gJitWalkHanded = 0, gJitWalkNative = 0;
// Where a break lands in the walk (SEQ 526 S4): a seq's exit or a loop's, innermost last. A bodySeq pushes nothing, which is the whole
// difference between them. Empty: the action's own seq catches it, so it leaves through the epilogue.
inline std::vector<llvm::BasicBlock*> gJitWalkBreak;
inline bool jitArmNetRefuses(GroupBody *b) {
    if ( !gJitArmNet.count(b) ) return false;
    int k = gJitWriterKinds[b];
    return k != 1 && k != 2;
}
inline void jitNoteArm(GroupBody *b, int seen) {
    gJitWriterKinds[b] |= seen;
    void *cur = gJitArmStack.empty() ? nullptr : gJitArmStack.back();
    auto it = gJitWriterArm.find(b);
    if ( it == gJitWriterArm.end() ) { gJitWriterArm[b] = cur; return; }
    if ( !it->second ) return;
    for ( void *a : gJitArmStack ) if ( a == it->second ) return;
    gJitArmNet.insert(b);
}

// Nodes seeded with JitData during the current compile. JitData is transient (one
// compile, into a per-run LLVMContext that jitRunAction destroys), but the field/
// literal GroupItems that carry it persist (BDWGC). The runOP seeding gate skips a
// node that already has jitData (bear-trap #9: never re-seed an inner op-result),
// and that same guard would make a STALE jitData from a PRIOR run look "already
// seeded" — so the driver must null these between runs, else run 2 reads a Value*
// from run 1's freed context. Recorded by jitSeedField/jitSeedLiteral; reset at the
// top of jitRunAction. (The old jitXpress re-seeded unconditionally, so it never
// needed this; the #9 guard makes it necessary.)
class GroupItem;
inline std::vector<GroupItem*> gJitSeeded;
// gFileRootFloor the floor parseOnFloor pushed for the file being run, 0 outside one. attachLabel reads it: a finished
// statement's label is not attached under the file's root, so the collector can free it (the collector, step 1; SEQ 877).
// A stack address held as void*: it is compared, never followed.
inline void *gFileRootFloor = 0;
// gCommandRoot the old-road rule being run as a command with no text of its own (a file's first line, Start();, runs the
// grammar's Start this way, and that Start parses the rest of the file), 0 outside one. Compared, never followed.
inline void *gCommandRoot = 0;

// gNewParseInFlight — ABOLISHED 2026-08-29, WITH THE TWO-CHANNEL WORLD IT
// GUARDED. Obituary kept deliberately: it was a correct answer to a question
// that has since stopped being asked, and a reader who finds its name in the
// git history or in a 2026-08-25 seal should land here rather than nowhere.
//
// WHAT IT WAS. A file-scope int raised by parseRule around the generated
// body's run and read by runRuleAction, saved and restored in C++ locals so
// the call stack was the frame stack. It gated captureSpan, because
// runRuleAction is NOT reached only by the new parse — aCTionBrancH
// (GroupRules.mm:157) and runOP both dispatch a rule action through gMethod
// and land there, and on those roads rStuff.hereAt is whatever the last parse
// left behind, so a stale start against a live atRuleMark yields a plausible
// span written silently into the label the action is about to read.
//
// WHY IT IS GONE, and it is not because the hazard stopped existing. It is
// because the hazard's PREMISE did. Those roads reach a rule action by finding
// it in gMethod; after the eviction there is nothing in gMethod to find, and
// the only road to a rule action is builtinActoR through runRuleAction, from
// inside its own parse. The guard was making an unwanted road safe. The
// eviction deletes the road.
//
// AND THE SPELLING WAS THE SMALLER HALF OF THE OBJECTION. Tony objected to the
// -% escape pockets it forced at both ends before anyone noticed the gate
// could be structural. runRuleAction now asks pMethod — does THIS FIELD carry
// a builtinParsE — which is a property of the subject rather than of time, so
// it needs no global, no save, no restore, and no escape. The lesson worth
// keeping is that an awkward spelling was the visible symptom of a guard asking
// its question about the wrong thing.

// THE FRAME (Increment 1, 2026-08-01). The action's own field list IS the frame
// schema -- (isArgument || isLocal) && !noPrint -- which is not a new invention:
// it is the exact predicate saveLocalFields/restoreLocalFields have walked in the
// interpreter since the beginning (GroupActions.rtn). INHERIT THE SCHEMA, NOT THE
// BUG: the enumeration is taken, the save/restore discipline is not.
//
// Holds the nodes given a frame alloca by this compile's prologue, in walk order,
// so the epilogue can store them back. A subset of gJitSeeded -- every frame local
// is seeded (the prologue IS its seed), but literals and globals are not framed.
// Cleared at the top of jitRunAction alongside gJitSeeded.
//
// ⚠ INCREMENT 1 IS NOT INDEPENDENTLY PROVABLE, and the rung says so itself.
// Without recursion, allocas-for-locals is BEHAVIOUR-NEUTRAL -- the same answers
// come out, because one activation's alloca and one field's storage hold the same
// value at every observable point. What a structure rung can assert is that the
// allocas EXIST and that no local kept a baked address, plus a value-regression
// net. THE PROOF IS J-R: per-call storage only becomes observable when two calls
// are live at once, and depth-1 passes on aliased slots where depth-N cannot.
// ⚠ KEYED ON THE FIELD'S STORAGE ADDRESS, NOT ON THE NODE, AND THAT IS THE
// FINDING OF INCREMENT 1. The first cut keyed on GroupItem* and pre-seeded each
// framed node's jitData. It framed nothing: MEASURED with a node-identity trace,
// the action's field-list entry for a local is a DIFFERENT NODE from the ones the
// runOP tree references, and each OCCURRENCE in the body is its own node again --
// `jfTmp` framed at 0x10243e080, then baked twice at 0x102452540 and 0x102453780.
// All three resolve to the same storage, which is exactly why the baked-address
// model never had to care about node identity.
//
// So the frame cannot be keyed on identity the emitter does not preserve. It is
// keyed on `home` -- the address of the field's gCount/gNumber -- which is the
// one thing every occurrence agrees on.
struct JitFrameSlot {
    void        *home;   // &gCount or &gNumber -- the identity that survives
    llvm::Value *slot;   // the alloca
    llvm::Type  *ty;
    llvm::Value *mark = nullptr;   // a kindless local's written mark (SEQ 526): an i32 alloca, 0 until a compiled store runs. Clear means the field is the truth
};
inline std::vector<JitFrameSlot> gJitFrame;

// THE ARGUMENT SLOT (SEQ 380, Tony 2026-10-18). A separately built function reads its OWN argument from an alloca
// filled at entry from %field -- never the argument field's count, which shares storage with the binding pointer.
// gJitArgBody is the built action's `argument` body (every occurrence in the body shares it); null = no slot this
// function. gJitArgOrigin is the emit-time node the slot replaces. i32 only: a number-valued argument keeps the old road.
class GroupBody;
inline GroupBody   *gJitArgBody   = nullptr;
inline llvm::Value *gJitArgSlot   = nullptr;
inline GroupItem   *gJitArgOrigin = nullptr;

// THE FUNCTION AND ACTION CURRENTLY BEING COMPILED. Needed so a SELF-CALL can be
// emitted as a real `call` instead of being inlined by emit-on-walk.
// ⚠ WHY A CALL IS MANDATORY HERE AND OPTIONAL EVERYWHERE ELSE: a non-recursive
// call INLINES correctly today (measured, incant/jitJC -- fire 2 tracks the
// input and there is no `call` in the IR). A SELF-call cannot, and not merely
// because it would not terminate: the re-walk reuses nodes that already carry
// jitData from the enclosing pass, and jitEmitCompare has written its i1 RESULT
// into the target node's jitValue. Measured -- the second pass sees
// `jrN type=[i1]` against a literal i32 and LLVM asserts. That is one channel
// carrying two meanings (the field's value and the last op's result), and the
// cure is a second channel, not a cleverer test: emit a CALL and stop re-walking.
class GroupItem;
// THE INLINE STACK (2026-08-05). gJitCurrentAction names the action the COMPILED
// FUNCTION was built for; this names the actions currently being INLINED INTO it.
// The distinction is the whole point: a non-recursive call inlines (emit-on-walk
// re-executes the callee's BlocK into the caller's builder), so while that is
// happening the "current action" for self-detection purposes is the CALLEE, not
// the function's own action.
// ⚠ WITHOUT IT, RECURSION INSIDE AN INLINED CALLEE IS NOT RECOGNISED AS
// RECURSION. It is compared against the wrong action, fails the self-test, and
// INLINES AGAIN -- over nodes that already carry jitData from the enclosing
// pass. jitEmitSelfCall's own header predicted the consequence before anyone hit
// it: "the condition target's jitValue is by then an i1 (jitEmitCompare's
// result), so the second pass asserts inside LLVM."
// Measured 2026-08-05, identical body both ways: fired DIRECTLY (so the guard
// matches) it compiles clean; driven through a one-line wrapper it dies on
// "Both operands to ICmp instruction are not of the same type".
// Keyed on GroupBody, not the node -- storage is identity, nodes are
// occurrences, the same finding Increment 1 and jitEmitSelfCall both record.
//
// ⚠ IT IS A STACK MATCHED BY "ANY OF THEM", AND THAT MUST NOT BE "SIMPLIFIED"
// TO A SINGLE SLOT. Matching any entry makes MUTUAL recursion correct by
// construction as well as self-recursion: A -> B -> A resolves as a self-call at
// the third frame because A is still on the stack. A one-slot version would see
// only B, misclassify the call to A as ordinary, and inline it again -- the same
// defect this exists to fix, wearing a longer cycle.
// That property is not incidental: genParse's grammar rules reference each other
// constantly, so mutual recursion is the NORMAL case on the road ahead, and this
// fix bought more than the bug cost. Keep the stack.
class GroupBody;
inline std::vector<GroupBody*> gJitInlining;

// ================== E2: THE INLINED CALLEE'S OWN EXIT (2026-08-09) ============
// ⚠ THE WHOLE OF E2 IS "AN INLINED REGION NEEDS AN EPILOGUE OF ITS OWN."
// A `return` inside an inlined callee must terminate THE INLINED REGION. Branching
// to gJitEpilogueBB there returns from the CALLER -- a wrong answer wearing valid
// IR -- which is why jitEmitReturn refused the case outright until now.
//
// ONE FRAME PER INLINE, PARALLEL TO gJitInlining and pushed/popped by the same two
// functions, so the two stacks cannot drift. `exitBB` is created UNPARENTED and is
// inserted into the function only on FIRST USE:
//
// ⚠ THAT LAZINESS IS AN H7 REQUIREMENT, NOT AN OPTIMISATION. An inlined callee
// with no return must emit BYTE-IDENTICAL IR to what it emits today, or every
// currently-green rung's topology moves for a reason unrelated to its subject --
// H3's assertion-that-cries-wolf, manufactured on purpose. `used` is the second
// channel that makes "did any return actually target this" answerable, rather than
// inferring it from the block having predecessors.
//
// THE VALUE CHANNEL IS THE RESULT SLOT, and it needs no phi for the same reason
// jitStoreResult's header already gives for a two-armed if: THE MERGE IS THE MEMORY
// LOCATION. Every return stores before it branches, the fall-through path has
// stored via the ordinary per-statement commit, so the load at exitBB reads
// whichever path ran.
struct JitInlineFrame {
    llvm::BasicBlock *exitBB = nullptr;
    bool              used   = false;
    //  retSlots a new-road callee's return channel: its own locals, as an activation has, because its caller reads the kind (SEQ 540). Null on the old road's inline.
    llvm::Value      *retKindSlot = nullptr;
    llvm::Value      *retNodeSlot = nullptr;
    //  chanPushed the region's entry pushed the argument channel (a run-time bind was emitted); its join pops it (SEQ 396)
    bool              chanPushed = false;
    //  seededAt gJitSeeded's size at the region's entry: what is seeded after it is the region's, and is cleared at its join (SEQ 407 (a))
    size_t            seededAt = 0;
    //  loopDepth the loop stack's depth at the region's entry: a loop above it is the region's own (SEQ 410)
    size_t            loopDepth = 0;
};
// The argument jitEmitArgBind just bound, as emitted -- the self-call passes it to its callee (SEQ 396).
inline llvm::Value *gJitBoundArg = nullptr;
inline std::vector<JitInlineFrame> gJitInlineFrames;

inline GroupItem       *gJitCurrentAction = nullptr;
inline llvm::Function  *gJitCurrentFn     = nullptr;

// ================= THE S1 EXTRACTION'S SEAM (2026-08-05) =====================
// jitBuildFunction builds ONE function start to finish -- shell, entry block,
// result slot, prologue, body walk, epilogue, ret, verify, mem2reg -- and
// jitRunAction owns everything module-scoped either side of it (the engine, the
// context, the module, the IR capture, addIRModule, lookup, call).
//
// ⚠ WHY THESE THREE ARE GLOBALS AND NOT PARAMETERS, WHICH LOOKS LIKE THE WRONG
// CHOICE UNTIL YOU TRY IT: jitBuildFunction is a tok extern, and a tok-extern
// signature carrying an llvm type POISONS THE GENERATED HEADER -- the same
// constraint JitContext's own comment records, and the reason jitEngine() hands
// back a void*. So the routine takes `GroupItem action` and returns `int`, and
// the two llvm objects it cannot name in its signature travel here.
// The brief's rule was "parameters over globals only where the extraction forces
// it". This is where it forces it.
inline llvm::LLVMContext *gJitCtx    = nullptr;   // owned by jitRunAction
inline llvm::Module      *gJitModule = nullptr;   // owned by jitRunAction

// THE FUNCTION jitBuildFunction JUST FINISHED, and the name it was given.
// ⚠ THE NAME IS CARRIED, NOT RECONSTRUCTED, because S4's whole point is that the
// driver is looked up BY NAME rather than by being the last one created. With one
// function those are the same string; with two they are not, and "correct by
// position" is exactly the accident rung JC is currently green on.
inline llvm::Function    *gJitBuiltFn = nullptr;
inline std::string        gJitBuiltName;

// ============ THE CALLEE MAP (S3, build-on-discovery, 2026-08-05) ============
// ⚠ THIS MAP IS THE PREDICATE, and that is the ruling rather than an
// implementation detail. At every emit site the question is "IS THERE A Function*
// FOR THIS CALLEE'S groupBody" -- not "is the recursive flag set", which misses
// A->B->A and is cleared at run time by GroupActions.rtn:587, and not "is it on
// the inline stack", which is only answerable at the INNER self-call, by which
// time the enclosing function is half-built and there is no "before the driver"
// left to build anything in front of.
//
// The map is populated BY the inline-stack test, at discovery. So the correct
// predicate still does the finding; the map is what makes its answer available
// EARLY, at the outer call, where a decision can still be acted on.
//
// KEYED ON GroupBody, like every other identity in this file: storage is
// identity, nodes are occurrences. The GroupItem is carried alongside because
// jitBuildFunction needs a node to walk, not because it identifies anything.
// ⚠ NOTE NEITHER POINTER IS DEREFERENCED HERE -- both classes are only
// forward-declared in this header, and the find below is a pointer compare. Keep
// it that way; a deref would drag GroupItem.h into every JIT translation unit.
//
// CLEARED PER COMPILE by jitRunAction: an llvm::Function belongs to the Module,
// and the Module is moved into the JIT and destroyed at the end of every compile.
// A surviving entry would be a pointer into a dead module wearing the shape of a
// cache hit.
struct JitFnSlot { GroupBody *body; GroupItem *action; llvm::Function *fn; };
inline std::vector<JitFnSlot> gJitFnMap;

inline llvm::Function *jitFnMapFind(GroupBody *b) {
    for (JitFnSlot &s : gJitFnMap) if (s.body == b) return s.fn;
    return nullptr;
}

// THE COMPILED-FUNCTION CACHE (SEQ 385 R1, compile once). Every function the JIT has
// accepted, for the life of the process: a later compile of the same body REUSES it --
// a driver answers from here, a callee is DECLARED in the new module by its name and
// the JIT links the call to the function already there. A rebuild could not succeed
// anyway: names are jit_<tag> and the JIT keeps every symbol, so a second definition
// is refused as a duplicate. NO INVALIDATION, measured rather than assumed: a second
// `define` replaces neither an action's code nor its callee's, interpreted or compiled
// (docs/jitterRecon.md (retired 2026-11-11, git 2144dde6) (d), re-measured 2026-10-19). If redefinition ever lands, this
// cache owes it an answer. Keyed on GroupBody, like the map above; written only by
// jitRunAction, after the lookup succeeds.
//
// THE PIN LIST (GC stroke 2, R3, SEQ 589). `pins` holds every collector object the slot's code bakes in as an
// address: once LLVM drops the module, the immediate in the machine code is the only reference to an emit-time mint
// (docs/gcRecon.md 3a), and the collector does not scan code. The vector's storage comes from gcThreads.mm's new, so
// on the main thread it is uncollectable and scanned, and what it lists lives as long as the slot -- for the life of
// the process. Filled by jitPinsOf before addIRModule moves the module away: every 64-bit integer constant in the
// function, ConstantExprs opened, kept when GC_base finds it inside a collector block (the block's base is kept, so
// an address into a body pins the body). A constant that only happens to look like a heap address pins one block
// too many, which is the safe direction. Function addresses are not collector blocks and are dropped.
struct JitCacheSlot { GroupBody *body; std::string name; int (*fn)(GroupItem*); std::vector<void*> pins; };
inline std::vector<JitCacheSlot> gJitCache;

//  heapBase gcThreads.mm's GC_base, so this header needs no collector include
extern "C" void *gcHeapBase(void *p);

inline void jitPinConstant(llvm::Constant *c, std::set<void*> &out, std::set<llvm::Constant*> &seen) {
    if (!seen.insert(c).second) return;
    if (auto *ci = llvm::dyn_cast<llvm::ConstantInt>(c)) {
        if (ci->getBitWidth() == 64)
            if (void *b = gcHeapBase((void*)(uintptr_t)ci->getZExtValue())) out.insert(b);
        return; }
    if (llvm::isa<llvm::GlobalValue>(c)) return;
    for (llvm::Use &u : c->operands())
        if (auto *k = llvm::dyn_cast<llvm::Constant>(u.get())) jitPinConstant(k, out, seen);
}

//  pinsOf the collector objects one function's code bakes in (see THE PIN LIST above)
inline std::vector<void*> jitPinsOf(llvm::Function *f) {
    std::set<void*> out;
    std::set<llvm::Constant*> seen;
    for (llvm::BasicBlock &bb : *f)
        for (llvm::Instruction &in : bb)
            for (llvm::Use &u : in.operands())
                if (auto *k = llvm::dyn_cast<llvm::Constant>(u.get())) jitPinConstant(k, out, seen);
    return std::vector<void*>(out.begin(), out.end());
}

inline JitCacheSlot *jitCacheFind(GroupBody *b) {
    for (JitCacheSlot &s : gJitCache) if (s.body == b) return &s;
    return nullptr;
}

// THE JITTER (SEQ 386). `jitter;` sets gJitter -- that command is its ONE writer -- and from then on runAction's
// interpreted arm hands each call to jitterReady: a first call compiles into gJitCache, every later call fires the
// cached function. A refused compile marks the body NOT JITTABLE for the rest of the run. One tally per body the
// jitter met, printed at exit -- the witness the fixtures read. Keyed on GroupBody like the cache; the tag is copied
// so the exit report needs no live node.
inline int gJitter = 0;
inline int (*gJitterFn)(GroupItem*) = nullptr;
struct JitterTally { GroupBody *body; std::string tag; int built; int called; bool notJittable; int fired; };
inline std::vector<JitterTally> gJitterTally;

//  THE RULE DOOR (SEQ 554). `jitterRule(X);` is gJitterRules' one writer, and only a rule on this list runs compiled:
//  processAction's door asks here, so `jitter;` alone opens no rule fire. The two counters are the old-road walk line's,
//  one function's own statements, zeroed per build (R3).
inline std::vector<GroupBody*> gJitterRules;
inline bool jitterRuleOpted(GroupBody *b) {
    for (GroupBody *r : gJitterRules) if (r == b) return true;
    return false; }
inline int gJitOldNative = 0, gJitOldHanded = 0;
inline JitterTally *jitterTallyFind(GroupBody *b) {
    for (JitterTally &t : gJitterTally) if (t.body == b) return &t;
    return nullptr;
}

// DISCOVERED, NOT YET BUILT. An inlined callee found calling itself; the enclosing
// function is about to be discarded and this is what the rebuild must build first.
struct JitPending { GroupBody *body; GroupItem *action; };
inline std::vector<JitPending> gJitNeedOwnFn;

inline bool jitPendingHas(GroupBody *b) {
    for (JitPending &p : gJitNeedOwnFn) if (p.body == b) return true;
    return false;
}

// ============ THE EPILOGUE BLOCK (item 2, the return emitter, 2026-08-05) ====
// ⚠ THE EPILOGUE USED NOT TO BE A BLOCK AT ALL. It was a run of stores emitted
// into whatever block the body walk happened to end in, followed by CreateRet --
// which is correct for exactly one control-flow shape: fall off the end. A
// `return` has to LEAVE from somewhere else, and it cannot duplicate the frame
// writeback at every exit without the two copies drifting. So the epilogue
// becomes a real block that every exit BRANCHES to, and the frame writeback and
// the ret live there once.
//
// ⚠ ONE NEW GLOBAL, AND THE BRIEF SAID NONE -- FLAGGED RATHER THAN SMUGGLED.
// Making the epilogue reachable from a return needs the emitter to name it, and
// the only two ways are this pointer or a lookup by block name. The pointer wins
// on the project's own grounds: it is exactly parallel to gJitResultSlot and
// gJitCurrentFn, which are already per-function globals set by jitBuildFunction
// and cleared between functions, whereas a stringly-typed lookup can silently
// find nothing and would be a second mechanism for the same fact.
//
// Created WITHOUT a parent so it can be appended AFTER every body block, which
// costs nothing and makes the dumps read in execution order.
inline llvm::BasicBlock *gJitEpilogueBB = nullptr;

// ⚠ THE STATEMENT-LOCAL GATE (Tony, 2026-09-05). A3 emits the refusal check
// after every statement of every inlined body, which measured DOUBLE the lines
// and TRIPLE the blocks on argJitT -- paid whether or not anything in the
// statement can refuse. This flag is the predicate that makes it selective.
//
// ⚠ THE PREDICATE IS NARROWER THAN "CONTAINS A REFUSABLE SITE", and the reason
// is what makes the gate worth anything. Almost every OPERATOR can refuse when
// INTERPRETED -- but in an emitted body an operator is IR, not a call, and its
// interpreted refusal never runs. What can refuse at RUN time inside emitted
// code is only a call to a run-time helper that refuses. Today that is exactly
// one: jitPrintNodeRT. So an arithmetic body needs no checks at all.
inline bool gJitStmtCanRefuse = false;

// THE STATEMENT UNDER EMISSION (SEQ 335 R2). aCTionBlocK sets it for each statement it walks under jitting and restores
// the enclosing one on the way out, so an emitter that cannot emit its part can hand the WHOLE statement to one run-time
// call (jitStmtRT) instead of emitting nothing for it. gJitStmtRTDone keeps that call to one per statement.
inline GroupItem *gJitStmt = nullptr;
inline bool gJitStmtRTDone = false;
// A handed-over statement that RETURNED (branchKind 3 at run time) parks its value here for the emitted code, which
// reads it once into the result slot and leaves the function (SEQ 393 A). Null for a bare `return;`.
inline GroupItem *gJitStmtRTValue = nullptr;
// THE RETURN CHANNEL (SEQ 527 R2): the i32 a compiled function returns can only carry a count, and its signature stays. So each build keeps two
// locals, what it hands back (0 nothing, 1 the i32, 2 a node) and the node, and its epilogue publishes them here just before the ret. Locals because
// a nested call publishes its own: the caller reads these immediately after the call, and nothing runs between. A new road's starts at 0 (A3, a
// new-road action hands back only what a return gives); an old road's at 1 (its value is the last statement's, in the i32).
inline int gJitRetKind = 1;
inline GroupItem *gJitRetNode = nullptr;
inline llvm::Value *gJitRetKindSlot = nullptr;
inline llvm::Value *gJitRetNodeSlot = nullptr;
inline int gJitRetPendKind = -1;
// THE ENDING CHANNEL (F-146, SEQ 567 R3): how the activation's body ended -- 0 a return, 1 it ran off its end, 2 it refused. A second channel
// beside the kind, because the kind says what is handed back and this says how the body ended. 1 at entry. Published by the epilogue beside the
// kind; only the rule door reads it: 1 is refused by name, 2 re-arms the refusal the epilogue cleared, as the interpreted rule leaves it armed.
inline int gJitRetEnding = 0;
inline llvm::Value *gJitRetEndSlot = nullptr;
// gJitStmtRTNewRoad the handed-over statement that RETURNED was a new-road instruct (testOP): its holder leaves as the holder (F-146).
// gJitReturnLabel a native return's operand, when it is a label: it leaves as the node, never its count (F-146). Set by the walk around jitEmitReturn.
inline bool gJitStmtRTNewRoad = false;
inline GroupItem *gJitReturnLabel = nullptr;
// THE NEW ROAD'S CALL (SEQ 540 S6). A native call's value is a run-time node, read from the return channel before the frame restores, because a callee may
// return a string, a number or nothing. gJitCallTakesNode asks jitEmitSelfCall for it; gJitCallResult is the node standing for it, which jitNoteWriter reads as a non-scalar writer.
inline bool gJitCallTakesNode = false;
inline GroupItem *gJitCallResult = nullptr;
inline int gJitCallSelf = 0, gJitCallInlined = 0, gJitCallHanded = 0;
inline GroupItem *gJitRetPendNode = nullptr;
// handOver THIS STATEMENT CANNOT BE EMITTED WITHOUT RUNNING SOMETHING AT BUILD (SEQ 384, Tony: compiling has no side
// effects). Set by jitHandOver; at the statement's end aCTionBlocK rolls back what the statement emitted and emits one
// run-time call (jitStmtEnd). A mark per statement under emission, nested blocks included; each mark saves the
// enclosing statement's flag, so an inner statement can never consume its outer statement's hand-over.
inline bool gJitHandOver = false;
// gJitRTCursors the cursors of iterates handed over at build (SEQ 402): their ++ is the iterator step. Cleared per function build (SEQ 403).
inline std::set<void*> gJitRTCursors;
// gJitRTHolders the holders a statement handed to run time writes (:=, <-): their value is known only at run time, so a
// dereference of one is handed over too (SEQ 405). gJitStmtHolderWrites holds the writes of the statements still open,
// with the depth that wrote them; a statement that is not handed over passes its writes up. Both cleared per function build.
inline std::set<void*> gJitRTHolders;
// gJitNativeHolders the holders a COMPILED := wrote this build (operator rung stroke 2, SEQ 563). Cleared per build.
inline std::set<void*> gJitNativeHolders;
inline std::vector<std::pair<size_t, void*>> gJitStmtHolderWrites;
// gJitArgFollowNode / gJitArgFollowVal a rule-holding argument followed at build: the node followArgument returned, and the
// value that holds the binding at RUN time (SEQ 409). Read by jitEmitArgBind alone; cleared per statement and per build.
inline GroupItem   *gJitArgFollowNode = nullptr;
inline llvm::Value *gJitArgFollowVal  = nullptr;
struct JitStmtMark {
    llvm::BasicBlock  *bb      = nullptr;
    llvm::Instruction *last    = nullptr;
    size_t             nBlocks = 0;
    bool               outer   = false;
    //  branches the continue (2) / break (1) this statement carries, for its hand-over (SEQ 410)
    int                branches = 0;
};
// gJitStmtRTBranches the handed-over statement's continue / break marks, read by jitEmitStmtRT (SEQ 410)
inline int gJitStmtRTBranches = 0;
inline std::vector<JitStmtMark> gJitStmtMarks;
// ⚠ THE EMIT WALK IS ON (SEQ 372 R0). refuse() is silent only while this is set: a refusal raised in the emit walk is
// announced by the statement's run-time interpreted run instead. Set by jitBuildFunction around jitExecBlock only;
// processCode suspends it, so a parse's refusal prints as on trunk even when the parse happens mid-walk.
inline bool gJitEmitWalk = false;

// SET BY DISCOVERY, READ BY THE BUILD LOOP. The function currently under
// construction is now known to be wrong and must be erased rather than finished
// into the module -- so this is not an error channel, it is "start over knowing
// one more thing". A SECOND CHANNEL on purpose: "a discovery happened" is a
// different fact from "the build failed", and jitBuildFunction's return code
// already carries the second one.
inline bool gJitRestartNeeded = false;

// Look a field's storage up in the current frame. Returns null when the field is
// a GLOBAL, which is the common case and the correct one -- globals keep baked
// addresses and immediate store-through (Part III's phase scope).
inline JitFrameSlot *jitFrameFind(void *home) {
    for (JitFrameSlot &f : gJitFrame) if (f.home == home) return &f;
    return nullptr;
}

// Binary-op selector for jitEmitBinary — readable names, not magic ints. Each
// arithmetic opMethod's jitting gate passes one of these; the int/float variant
// of the actual LLVM instruction is picked inside jitEmitBinary from operand type.
enum jitOp { jitAdd, jitSub, jitMul, jitSDiv };

// Compare-op selector for jitEmitCompare — the relational sibling of jitOp,
// same style and same home. jitEQ/jitNE are sign-agnostic (ICmp EQ/NE, FCmp
// OEQ/ONE); the ordered four resolve to signed-int (ICmp SLT/SLE/SGT/SGE) on
// the integer path and ordered-float (FCmp OLT/OLE/OGT/OGE) on the double path.
// The emitter yields an i1, distinct from jitOp's operand-typed result.
enum jitCmp { jitEQ, jitNE, jitLT, jitLE, jitGT, jitGE };

// Unary-op selector for jitEmitUnary — ++/-- write back in place; jitNeg
// (unary minus) is value-producing: negate the operand, NO store-back.
enum jitUnary { jitInc, jitDec, jitNeg };

// Per-field JIT state, hung on the GroupItem node during emission (the Emitter.twk
// JitData pattern). Transient: meaningful only while an action is being compiled.
class JitData {
public:
    llvm::Value *jitSlot;    // the alloca for this field (set in prologue)
    llvm::Value *jitValue;   // current SSA value (load/store traffic)
    llvm::Type  *jitType;    // LLVM type for this field (set at gate check)
    //  jitNode a dereference's RUN-TIME node, on the fresh node that carries it -- its consumers write into it or read it
    //  by this, never from the shared slot (SEQ 423)
    llvm::Value *jitNode;
    llvm::Value *getJitter()              { return jitValue; }
    //  computed THIS value is one the build computed -- a minted result node's, never a named field's (SEQ 407)
    bool         computed;
    void         setJitter(llvm::Value *v){ jitValue = v; }
    JitData() : jitSlot(0), jitValue(0), jitType(0), jitNode(0), computed(false) {}
};

// Per-action emission context. C++-internal — never appears in a tok-extern
// signature (that would poison the generated header). Reached from emitters via a
// file-static current-context pointer, not passed as a parameter.
//
// ⚠ RESERVED FOR THE FRAME-MODEL ARC; DO NOT ADOPT PIECEMEAL. Declared and used
// by NOTHING as of 2026-08-05 (verified by grep: two hits, both in this file).
// The sixteen file-scope globals above are the live mechanism, and the S1
// extraction below deliberately did NOT migrate them -- a lift, not a migration,
// because a half-migrated context is two mechanisms for one fact, which is the
// one-channel-one-meaning failure this project has now paid for four times.
// Adopt it whole, in the frame-model arc, or leave it alone.
class JitContext {
public:
    llvm::LLVMContext &ctx;
    llvm::IRBuilder<> &builder;
    llvm::Function    *fn;        // the function being built
    llvm::BasicBlock  *entryBB;   // entry block (allocas live here)
    bool               ok;        // cleared on any emit error → fall back

    JitContext(llvm::LLVMContext &c, llvm::IRBuilder<> &b)
        : ctx(c), builder(b), fn(0), entryBB(0), ok(true) {}
};

// jitInitOnce() / jitEngine() are emitted by jitEmitters.rtn as extern "C"
// (tok generates their prototypes in GroupRules.h). jitEngine() returns the
// llvm::orc::LLJIT* as void* to keep its tok-extern signature header-clean.

// ---------------------------------------------------------------------------
// THE COMPILE CENSUS — Tony's ruling 2026-08-26 (tally-then-exit).
//
// Two counters, not one, because a tally is only readable beside the
// population it came out of: "3 refused" means nothing without "of how many".
// ATTEMPTED counts every field that reached compile() carrying a body;
// REFUSED counts those processCode would not parse.
//
// ⚠ IT LIVES IN THIS HEADER FOR ONE MECHANICAL REASON, not a design one: tok
// honours a -% passthrough only INSIDE a function body, so a .rtn cannot
// declare a file-scope C++ global at all. gNewParseInFlight above was the
// standing precedent for exactly this; it was abolished 2026-08-29 and its
// obituary now holds that slot, so this is the last resident of the idiom. It
// is not JIT machinery and does not belong to this header's subject; move it
// the day a hand-written header for runtime globals exists.
//
// ⚠ NOT AN INCANT FIELD, DELIBERATELY. An incant field would be visible to the
// very grammar this road rewrites, and a census that can be read — or written
// — by its own subject is not a census.
// ---------------------------------------------------------------------------
// ===========================================================================

// ⚠ THE EMITTED PATH'S CHANNEL BRACKET (F-45, Tony SEQ 129). runAction saves the
// argument attribute's previous gGroup/data pair across its own processAction
// call and restores after; the emitted path spans THREE functions, so the state
// cannot live in a local and needs a stack.
//
// ⚠ WHY A PENDING SLOT AND NOT A PUSH IN jitBindArgRT. The emitter's order is
// bindArg -> saveFrame -> selfcall -> restoreFrame, and bindArg is emitted ONLY
// `if (argument)` while the frame pair is emitted UNCONDITIONALLY. A stack pushed
// at the bind and popped at the restore therefore goes out of step the first time
// a jitted call has no argument. Instead the bind records into a single PENDING
// slot; jitSaveFrameRT pushes that slot -- or an EMPTY entry -- and clears it, and
// jitRestoreFrameRT pops. Push and pop are then both unconditional and paired, and
// the pending slot is live only between two adjacent emitted calls, so nothing can
// interleave. Both frame wrappers were checked ungated: the `if field.recursive`
// lives inside saveLocalFields/restoreLocalFields, not in them.
#define GCHAN_DEPTH 256
static GroupBody *gChanPendBody  = 0;
static GroupItem *gChanPendGroup = 0;
static int        gChanPendData  = 0;
static GroupBody *gChanStkBody[GCHAN_DEPTH];
static GroupItem *gChanStkGroup[GCHAN_DEPTH];
static int        gChanStkData[GCHAN_DEPTH];
// lastREF rides the same bracket: what it held at the push, written back at the pop (a compiled call leaves nothing behind; Tony, 2026-12-10 09:29)
static GroupItem *gChanStkRef[GCHAN_DEPTH];
static int        gChanStkRefData[GCHAN_DEPTH];
static int        gChanStkTop = 0;

// ⚠ THE CHANNEL'S DAILY INSTRUMENT MOVED OUT, 2026-09-04. gChanBinds/gChanSame
// are now chanBinds/chanSame ON GroupRules, declared in groups.ext. They were
// `static int` here, which gives every translation unit its OWN copy -- fine
// while every reader and writer compiled into GroupRules.mm, and a silent
// zero-reading the moment one of them moved. chanReport is that one.
// The gChanPend/gChanStk family above is untouched and has the same hazard.

// THE COMPILE OWNER (SEQ 214) moved to GroupRules (gCompileOwner, declared in groups.ext) 2026-10-04 so tok can see it.

//  gJitNodeOwner the node a producer of gJitResultNode handed back -- an assignment takes the shared slot only when its
//  argument IS this node, so no other statement's assignment can read it (SEQ 423, R-B)
inline GroupItem *gJitNodeOwner = nullptr;
//  gJitDerefNode the fresh node jitEmitDeref just minted, read by opDeref on the next line -- jitEmitDeref keeps its int
//  signature so groups.ext is untouched on the branch (SEQ 423)
inline GroupItem *gJitDerefNode = nullptr;

#endif // JITCONTEXT_H
