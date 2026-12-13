#include <Cocoa/Cocoa.h>
#include <string.h>
#include <stdio.h>
#include "OCroutines.h"
#include "StringRoutines.h"
#include "GroupItem.h"
#include "Stak.h"
#include "GroupRules.h"
#include "GroupControl.h"
#include "GroupList.h"
#include "GroupBody.h"
#include "RuleStuff.h"
#include "Stylish.h"
#include "GroupDraw.h"
#include "measure.h"

/*  identity as a SMALL STABLE INTEGER, because a raw %p moves every run and a
    fixture cannot pin it (rule H3). ⚠ H13: name the QUESTION before the column.
    measure.addrOf  */
extern "C" GroupItem *addrOf(GroupItem *field)
{
	if ( !field )
		{
		::fprintf(stderr,"addrOf: no field\n");
		return 0;
		}
	/*  ⚠ NO WIDTH SPECIFIER IN ANY FORMAT STRING BELOW -- `%` followed by `-`
	is the passthrough CLOSE marker and ends the block inside the string
	literal, wiping the extern block to zero. Bear-trap #40, measured
	2026-09-01 in this very file.  */
	
	{
	static void *seenTable[512];
	static int   seenCount = 0;
	void *nodeKey = (void*)field;
	void *bodyKey = (void*)field->groupBody;
	int nodeNum = 0, bodyNum = 0, i;
	for ( i = 0; i < seenCount; i++ )
	{
	if ( seenTable[i] == nodeKey ) nodeNum = i + 1;
	if ( seenTable[i] == bodyKey ) bodyNum = i + 1;
	}
	if ( !nodeNum && seenCount < 512 ) { seenTable[seenCount++] = nodeKey; nodeNum = seenCount; }
	if ( !bodyNum && seenCount < 512 ) { seenTable[seenCount++] = bodyKey; bodyNum = seenCount; }
	::fprintf(stderr,"ADDROF %s field=#%d body=#%d  isCopy=%d  raw %p %p\n",
	field->groupBody->tag ? field->groupBody->tag : "(untagged)",
	nodeNum, bodyNum, (field->ruleOf ? 1 : 0),
	nodeKey, bodyKey);
	::fflush(stderr);
	}
	
	return field;
}

/*  the invariant is a BICONDITIONAL -- isRule IFF has rStuff -- and the summary
    prints even when clean, because an absence check passes by being deleted.
    measure.auditMissingRules  */
extern "C" int auditMissingRules(GroupItem *registry)
{
GroupItem 	*entry = 0;
int 		missing = 0;
	while ( entry = registry->next(entry) )
		if ( entry->groupBody->flags.isRule && !entry->getRStuff() )
			{
			::fprintf(stderr,"AUDIT MISSRULE %s/%s -- isRule, no rStuff\n",registry->groupBody->tag,entry->groupBody->tag);
			missing++;
			}
	return missing;
}

/*  a TERM of a rule carrying no rStuff. Split from MISSRULE deliberately; the two
    are not one population.   measure.auditMissingRules  */
extern "C" int auditMissingTerms(GroupItem *registry)
{
GroupItem 	*entry = 0;
GroupItem 	*term = 0;
int 		i = 0;
int 		missing = 0;
	while ( entry = registry->next(entry) )
		if ( entry->groupBody->flags.isRule )
			{
			i = 1;
			while ( term = entry->get(i) )
				{
				if ( term->groupBody->flags.isRule && !term->getRStuff() )
					{
					::fprintf(stderr,"AUDIT MISSTERM %s [%s] %s -- isRule term, no rStuff\n",entry->groupBody->tag,::toStringFromInt(i),term->groupBody->tag);
					missing++;
					}
				i++;
				}
			}
	return missing;
}

/*  A NO-ARGUMENT CALL HANDS BACK THE COMMAND NODE ITSELF -- that is the test for
    "no argument given", and it is asked of the REGISTRY, not the tag. Run it AFTER
    the definitions are in place.   measure.auditRStuff  */
extern "C" GroupItem *auditRStuff(GroupItem *argument)
{
GroupRules 	*ruler = GroupControl::groupController->groupRules;
GroupItem 	*registry = 0;
GroupItem 	*target = 0;
int 		missRules = 0;
int 		missTerms = 0;
int 		loose = 0;
	target = argument;
	if ( isGROUP(target->groupBody->flags.data) )
		target = target->getGroup();
	if ( target->groupBody->registry == ruler->commands )
		target = 0;
	if ( target )
		{
		missRules = ::auditMissingRules(target);
		missTerms = ::auditMissingTerms(target);
		loose = ::auditSpurious(target);
		::fprintf(stderr,"AUDIT %s: %s missing rules, %s missing terms, %s loose\n",target->groupBody->tag,::toStringFromInt(missRules),::toStringFromInt(missTerms),::toStringFromInt(loose));
		}
	else {
		while ( registry = ruler->registries->next(registry) )
			{
			missRules += ::auditMissingRules(registry);
			missTerms += ::auditMissingTerms(registry);
			loose += ::auditSpurious(registry);
			}
		/*  ⚠ REPORTED UNCONDITIONALLY AND WITH ITS VALUE (rule H4). The fourth
		column, "unconsumed", retired 2026-09-26 with the parseMethod=/parseTerms=
		install vocabulary it counted (SEQ 191).  */
		::fprintf(stderr,"AUDIT all registries: %s missing rules, %s missing terms, %s loose\n",::toStringFromInt(missRules),::toStringFromInt(missTerms),::toStringFromInt(loose));
		}
	return argument;
}

/*  TERM and LOOSE are TWO populations and must not be totalled together -- only
    LOOSE is a defect.   measure.auditMissingRules  */
extern "C" int auditSpurious(GroupItem *registry)
{
GroupItem 	*entry = 0;
GroupItem 	*term = 0;
int 		i = 0;
int 		spurious = 0;
	while ( entry = registry->next(entry) )
		{
		if ( !entry->isRuleTerm() && entry->getRStuff() )
			{
			::fprintf(stderr,"AUDIT LOOSE    %s/%s -- not a rule, not a rule term, has rStuff\n",registry->groupBody->tag,entry->groupBody->tag);
			spurious++;
			}
		i = 1;
		while ( term = entry->get(i) )
			{
			if ( !term->isRuleTerm() && term->getRStuff() )
				if ( entry->groupBody->flags.isRule )
					::fprintf(stderr,"AUDIT TERM     %s [%s] %s -- rule TERM, not isRule, has rStuff\n",entry->groupBody->tag,::toStringFromInt(i),term->groupBody->tag);
				else {
					::fprintf(stderr,"AUDIT LOOSE    %s [%s] %s -- not a rule, not a rule term, has rStuff\n",entry->groupBody->tag,::toStringFromInt(i),term->groupBody->tag);
					spurious++;
					}
			i++;
			}
		}
	return spurious;
}

/*  the control slot as it stands right now, printed unconditionally (H4) -- a witness for a signal no reader shows: every reader of branchKind clears it first (SEQ 509, WH-8t)   measure.branchKindOf  */
extern "C" GroupItem *branchKindOf(GroupItem *argument)
{
	
	::fprintf(stderr,"BRANCHKIND %d\n",GroupControl::groupController->groupRules->branchKind);
	
	return GroupControl::groupController->groupRules->trueResult;
}

/*  canon is instanceRule() -- the registered original for a copy of one, else the node (stroke 4.4a; definingRule() retired)   measure.canonOf  */
extern "C" GroupItem *canonOf(GroupItem *argument)
{
GroupItem 	*canon = 0;
	if ( !argument )
		{
		::fprintf(stderr,"canonOf: no field passed in\n");
		return 0;
		}
	canon = argument->instanceRule();
	if ( !canon )
		{
		::fprintf(stderr,"canonOf: %s resolved to nothing\n",argument->groupBody->tag);
		return 0;
		}
	/*  ⚠ POINTERS, NOT TAGS, AND THE TRIAL IS WHY. On 2026-08-22 this
	function reported `canonOf: Braced -> Braced` and that sentence was
	USELESS: the whole question was whether the catalog face and canon are
	the SAME NODE, and two nodes of one rule share a tag by construction.
	A resolver that reports names cannot answer a question about identity.
	Passthrough because %p on a GroupItem* is not sayable in tok.  */
	
	::fprintf(stderr,"canonOf: %s face=%p canon=%p  %s  faceStuff=%p canonStuff=%p canonParseMethod=%p\n",
	argument->groupBody->tag,(void*)argument,(void*)canon,
	argument == canon ? "SAME NODE" : "DIFFERENT NODES",
	(void*)argument->rStuff,(void*)canon->rStuff,
	(void*)canon->groupBody->gParseMethod);
	
	return canon;
}

// chainSpans print a built chain as CHAIN <depth> <tag>, one line per node, the chain's own nodes only -- an Operators entry, any other registry's own entry and an action's local are NAMED and not walked, and print no value: what they hold is setup data or run state, never the chain (Clay's GO 2 of 2026-12-13; H3). A chain's own node prints its span or text as labelSpans does; no addresses
extern "C" GroupItem *chainSpans(GroupItem *field)
{
	
	struct CS {
	static const char *stopAt(GroupItem *n)
	{
	GroupItem *reg = n->groupBody->registry;
	if ( reg && reg == GroupControl::groupController->groupRules->opFields ) return "(op)";
	if ( reg && n->groupBody->tag )
	{
	GroupItem *own = reg->get(n->groupBody->tag);
	if ( own && own->groupBody == n->groupBody ) return "(entry)";
	}
	if ( n->groupBody->flags.isLocal || n->groupBody->flags.isArgument ) return "(local)";
	return 0;
	}
	static void walk(GroupItem *n, int d)
	{
	if ( !n ) return;
	const char *tag = n->groupBody->tag ? n->groupBody->tag : "(untagged)";
	const char *stop = d > 1 ? stopAt(n) : 0;
	if ( stop ) { ::fprintf(stderr,"CHAIN %d %s %s\n",d,tag,stop); return; }
	if ( isTOKEN(n->groupBody->flags.data) && n->getText() )
	::fprintf(stderr,"CHAIN %d %s [%.*s]\n",d,tag,(int)n->getCount(),n->getText());
	else if ( n->groupBody->flags.data && !isGROUP(n->groupBody->flags.data) && n->getText() )
	::fprintf(stderr,"CHAIN %d %s [%s]\n",d,tag,n->getText());
	else
	::fprintf(stderr,"CHAIN %d %s\n",d,tag);
	if ( n->groupBody->groupList )
	for ( GroupItem *c = n->groupBody->groupList->firstInList; c; c = c->nextInParent )
	walk(c,d + 1);
	}
	};
	GroupItem *n = field;
	int hops = 0;
	while ( n && isGROUP(n->groupBody->flags.data) && !n->groupBody->groupList && hops++ < 8 ) n = n->getGroup();
	if ( !n ) ::fprintf(stderr,"CHAIN (none)\n");
	else      CS::walk(n,1);
	::fflush(stderr);
	
	return GroupControl::groupController->groupRules->trueResult;
}

/*  SAME MUST EQUAL BINDS, and the row asserts a NON-ZERO total too, because 0 of 0
    is agreement between two absences. ⚠ It reads the counters through
    GroupControl::groupController->groupRules -- a class member, NOT a file static,
    which is what lets this live outside the GroupRules TU at all.
    measure.chanReport  */
extern "C" GroupItem *chanReport(GroupItem *input)
{
	
	::fprintf(stderr,"=== ARGCHANNEL binds = %d same = %d ===\n",GroupControl::groupController->groupRules->chanBinds,GroupControl::groupController->groupRules->chanSame);
	::fflush(stderr);
	
	return GroupControl::groupController->groupRules->trueResult;
}

// includeGroupList pulls GroupList.h into measure.mm -- every instrument here reads groupList only inside passthrough, which tok cannot see, so without one tok-native use the include drops (it went with bodyCensus in deepClean S3; the same idiom as jitEmitters' jitForceInclude)
extern "C" void includeGroupList(GroupItem *field)
{
	if ( field->groupBody->groupList )
		return;
}

// labelSpans print a label tree as SPAN <depth> <tag> [<text>], one line per node -- labelTree plus the span each label covers, so a leaf's label is read BY VALUE (SEQ 302 R1); a token prints its span, other data its text, no data (none); no addresses (H3)
extern "C" GroupItem *labelSpans(GroupItem *field)
{
	
	struct LS {
	static void walk(GroupItem *n, int d)
	{
	if ( !n ) return;
	const char *tag = n->groupBody->tag ? n->groupBody->tag : "(untagged)";
	if ( isTOKEN(n->groupBody->flags.data) && n->getText() )
	::fprintf(stderr,"SPAN %d %s [%.*s]\n",d,tag,(int)n->getCount(),n->getText());
	else if ( n->groupBody->flags.data && !isGROUP(n->groupBody->flags.data) && n->getText() )
	::fprintf(stderr,"SPAN %d %s [%s]\n",d,tag,n->getText());
	else
	::fprintf(stderr,"SPAN %d %s (none)\n",d,tag);
	if ( n->groupBody->groupList )
	for ( GroupItem *c = n->groupBody->groupList->firstInList; c; c = c->nextInParent )
	walk(c,d + 1);
	}
	};
	GroupItem *n = field;
	int hops = 0;
	while ( n && isGROUP(n->groupBody->flags.data) && !n->groupBody->groupList && hops++ < 8 ) n = n->getGroup();
	if ( !n ) ::fprintf(stderr,"SPAN (none)\n");
	else      LS::walk(n,1);
	::fflush(stderr);
	
	return GroupControl::groupController->groupRules->trueResult;
}

// labelTree print a label tree as TREE <depth> <tag>, one line per node, depth-first -- unwraps holders first, prints no addresses (H3), so a fixture can pin it
extern "C" GroupItem *labelTree(GroupItem *field)
{
	
	struct LT {
	static void walk(GroupItem *n, int d)
	{
	if ( !n ) return;
	::fprintf(stderr,"TREE %d %s\n",d,n->groupBody->tag ? n->groupBody->tag : "(untagged)");
	if ( n->groupBody->groupList )
	for ( GroupItem *c = n->groupBody->groupList->firstInList; c; c = c->nextInParent )
	walk(c,d + 1);
	}
	};
	GroupItem *n = field;
	int hops = 0;
	while ( n && isGROUP(n->groupBody->flags.data) && !n->groupBody->groupList && hops++ < 8 ) n = n->getGroup();
	if ( !n ) ::fprintf(stderr,"TREE (none)\n");
	else      LT::walk(n,1);
	::fflush(stderr);
	
	return GroupControl::groupController->groupRules->trueResult;
}

// lastRefOf a report verb: print the field lastREF holds at this moment, by tag -- reads only, writes nothing; a command, so calling it does not move lastREF (SEQ 328 R3)
extern "C" GroupItem *lastRefOf(GroupItem *label)
{
	
	GroupItem *lr = GroupControl::groupController->groupRules->lastREF;
	GroupItem *held = ( lr && isGROUP(lr->groupBody->flags.data) ) ? lr->groupBody->gGroup : 0;
	char *name = label ? label->getText() : 0;
	fprintf(stderr,"LASTREF %s %s\n", name ? name : "(none)", held ? held->groupBody->tag : "(null)");
	
	return 0;
}

// measureAdoption witness: at fireLabelMethod's adoption (the yield channel), a return that is not the label handed in and not a label, by kind -- RULE (isRule or hasNewParse), PROPERTY (the pROPERTIEs registry: StatemenT, true, labelNO -- measured isRule 0, not the grammar rule), FIELD (anything else: a live field). F-122's (b) census; visibility, not refusal. parseTrace-gated, reads only
extern "C" GroupItem *measureAdoption(GroupItem *field, GroupItem *handed, GroupItem *adopted)
{
	
	if ( GroupControl::groupController->groupRules->parseTrace && field && adopted && adopted != handed && !adopted->groupBody->flags.isLabel )
	{
	GroupItem *reg = adopted->groupBody->registry;
	const char *rt = reg && reg->groupBody->tag ? reg->groupBody->tag : "-";
	const char *kind = (adopted->groupBody->flags.isRule || adopted->groupBody->flags.hasNewParse) ? "RULE"
	: ::strcmp(rt,"pROPERTIEs") == 0 ? "PROPERTY" : "FIELD";
	::fprintf(stderr,"  ADOPTION kind=%s rule=%s returned=%s registry=%s\n",kind,field->groupBody->tag,adopted->groupBody->tag,rt);
	}
	
	return 0;
}

// measureAttachRepeat witness: attachLabel's labelled-repetition branch fired -- the occurrence's max and tag, so a max-1 term arriving there is visible (SEQ 203). Armed by INCANT_COUNT_LOOPS in the environment or parseTrace; reads only
extern "C" GroupItem *measureAttachRepeat(RuleStuff *stuff, GroupItem *lab)
{
	
	if ( (::getenv("INCANT_COUNT_LOOPS") || GroupControl::groupController->groupRules->parseTrace) && stuff && lab )
	::fprintf(stderr,"  ATTACHREPEAT rule=%s max=%d lab=%s\n",stuff->ruleName ? stuff->ruleName : "(none)",stuff->max,lab->groupBody->tag);
	
	return 0;
}

/*  WHAT A BLOCK HANDS BACK, and whether the thing it hands back is a VALUE or a
    SIGNAL. parseTrace gated. ⚠ It READS the state at the foot of the walk; it does not
    re-derive which arm ended it. ⚠ No percent-dash in the format string (bear-trap
    #40).   measure.measureBlockResult  */
extern "C" GroupItem *measureBlockResult(GroupItem *input, GroupItem *result, int stopped)
{
	
	if ( GroupControl::groupController->groupRules->parseTrace )
	::fprintf(stderr,"BLOCKRESULT items=%d stopped=%d result=%s branchKind=%d refused=%d\n",
	(input && input->groupBody->groupList) ? (int)input->groupBody->groupList->listLength : 0,
	stopped,
	result ? result->groupBody->tag : "(null)",
	GroupControl::groupController->groupRules->branchKind,
	GroupControl::groupController->groupRules->refused);
	
	return result;
}

// measureDeferredAbove witness: a fire's answer, where the activation-list walk ended, whether it fired inside a drive and whether it carries an action -- the rule is the node in hand, never stuff.owner. parseTrace-gated
extern "C" GroupItem *measureDeferredAbove(GroupItem *field, RuleStuff *stuff, int held, int endKind, int inDrive)
{
	
	if ( GroupControl::groupController->groupRules->parseTrace && field )
	{
	int action = (field->groupBody->flags.actionType || field->getAttribute((char*)"builtinActoR")) ? 1 : 0;
	const char *end = endKind == 1 ? "floor" : endKind == 2 ? "deferred" : endKind == 3 ? "processingCode" : "empty";
	::fprintf(stderr,"  DEFERABOVE rule=%s held=%d end=%s inDrive=%d action=%d\n",
	field->groupBody->tag, held, end, inDrive, action);
	}
	
	return 0;
}

/*  WHAT opDot RECEIVES ON THE RIGHT. parseTrace gated. The accessor family turns on
    one test -- `argument.registry == groupFields` -- and everything else is a
    subscript by text, so this prints the RIGHT operand's registry membership, its
    gCount and its tag, plus the target it will read from. ⚠ No percent-dash in the
    format string (bear-trap #40).   measure.measureDotOperands  */
extern "C" GroupItem *measureDotOperands(GroupItem *argument, GroupItem *target)
{
	
	if ( GroupControl::groupController->groupRules->parseTrace )
	::fprintf(stderr,"DOTOPERANDS right=%s rightAt=%p isGroupField=%d gCount=%d rightData=%d left=%s leftAt=%p\n",
	argument ? argument->groupBody->tag : "(null)",
	(void*)argument,
	(argument && argument->groupBody->registry == GroupControl::groupController->groupRules->groupFields) ? 1 : 0,
	argument ? (int)argument->groupBody->gCount : -1,
	argument ? (int)argument->groupBody->flags.data : -1,
	target ? target->groupBody->tag : "(null)",
	(void*)target);
	
	return argument;
}

/*  THE ACTION SEAT, BEFORE THE FIRE -- the label's isLabel bit on the way IN, then the
    fire marker itself, so the pair brackets whatever the action prints. parseTrace-gated,
    inert otherwise. ⚠ No percent-dash in the format string (bear-trap #40).
    measure.measureFireLabelActionIn  */
extern "C" GroupItem *measureFireLabelActionIn(GroupItem *field, GroupItem *myLabel)
{
	
	if ( GroupControl::groupController->groupRules->parseTrace && field )
	{
	::fprintf(stderr,"    fireLabel IN  %s isLabel=%d\n",
	field->groupBody->tag,
	(myLabel && myLabel->groupBody->flags.isLabel) ? 1 : 0);
	::fprintf(stderr,"  ACTFIRE fireLabelMethod %s\n",field->groupBody->tag);
	// labelKids how many children the label carries AT THE FIRE -- the direct witness that a nested call of the same rule left the outer label intact (F-114)
	::fprintf(stderr,"    LABELKIDS %s n=%d\n",field->groupBody->tag,
	(myLabel && myLabel->groupBody->groupList) ? myLabel->groupBody->groupList->listLength : 0);
	}
	
	return field;
}

/*  THE ACTION SEAT, AFTER THE FIRE -- whether the node coming BACK is the node that went
    in, and whether it still carries isLabel. A NULL is printed as NULL and never as
    isLabel=0: the two say different things and one channel may not carry both.
    parseTrace-gated, inert otherwise. ⚠ No percent-dash in the format string
    (bear-trap #40).   measure.measureFireLabelActionOut  */
extern "C" GroupItem *measureFireLabelActionOut(GroupItem *field, GroupItem *myLabel)
{
	
	if ( GroupControl::groupController->groupRules->parseTrace && field )
	{
	if ( myLabel )
	::fprintf(stderr,"    fireLabel OUT %s isLabel=%d tag=%s\n",
	field->groupBody->tag,
	myLabel->groupBody->flags.isLabel != 0,
	myLabel->groupBody->tag);
	else
	::fprintf(stderr,"    fireLabel OUT %s NULL\n",field->groupBody->tag);
	}
	
	return field;
}

/*  THE CAPTURE SEAT in GroupItem's fireLabelMethod -- printed BEFORE captureSpan, so
    the capture's own comparator line sits between this line and measureFireLabelFork's.
    parseTrace-gated, inert otherwise. ⚠ It reads the node it is handed and re-derives
    nothing. ⚠ No percent-dash in the format string (bear-trap #40).
    measure.measureFireLabelEntry  */
extern "C" GroupItem *measureFireLabelEntry(GroupItem *field)
{
	
	if ( GroupControl::groupController->groupRules->parseTrace && field )
	::fprintf(stderr,"  CAPFIRE fireLabelMethod %s tokened=%d\n",
	field->groupBody->tag,
	field->groupBody->flags.tokened != 0);
	
	return field;
}

/*  THE FORK SEAT in GroupItem's fireLabelMethod -- the four flags the action fork below
    it reads, printed before it forks. parseTrace-gated, inert otherwise. ⚠ The label is
    PASSED IN rather than re-read off the stuff, because the question is what the fork
    saw. ⚠ No percent-dash in the format string (bear-trap #40).
    measure.measureFireLabelFork  */
extern "C" GroupItem *measureFireLabelFork(GroupItem *field, GroupItem *myLabel)
{
	
	if ( GroupControl::groupController->groupRules->parseTrace && field )
	::fprintf(stderr,"  fireLabelMethod %s isMethod=%d label=%d deferred=%d parseACTION=%d\n",
	field->groupBody->tag,
	isMethod(field->groupBody->flags.instructType) != 0,
	myLabel != 0,
	field->groupBody->flags.deferred != 0,
	parseACTION(field->groupBody->flags.methodType) != 0);
	
	return field;
}

/*  THE FRAME SEAT in runRule -- the rule, the field, and the stuff/label chain the
    fork below is about to read. parseTrace-gated, inert otherwise. ⚠ No percent-dash in the format string -- that
    token closes passthrough (bear-trap #40).   measure.measureFrameProbe  */
extern "C" GroupItem *measureFrameProbe(GroupItem *field, GroupItem *rule)
{
	
	if ( GroupControl::groupController->groupRules->parseTrace )
	::fprintf(stderr,"FRAMEPROBE rule=%s field=%p fieldTag=%s fieldParent=%p fieldStuff=%p topRecordLabel=%p topRecordLabelTag=%s ruleSTUFF=%p\n",
	rule ? rule->groupBody->tag : "(none)",
	(void*)field,
	field ? field->groupBody->tag : "(none)",
	field ? (void*)field->parent : (void*)0,
	field ? (void*)field->rStuff : (void*)0,
	GroupControl::groupController->groupRules->gParseActive ? (void*)GroupControl::groupController->groupRules->gParseActive->label : (void*)0,
	(GroupControl::groupController->groupRules->gParseActive && GroupControl::groupController->groupRules->gParseActive->label) ? GroupControl::groupController->groupRules->gParseActive->label->groupBody->tag : "(none)",
	(void*)GroupControl::groupController->groupRules->ruleSTUFF);
	
	return field;
}

/*  THE PER-KIND ARM WITNESS. Names the kind-specific operator method that ran and the
    target it ran on, so a fixture can count the fork -- which is value-transparent by
    construction, so nothing but a count can see it. Armed by INCANT_KIND_PROBE, inert
    otherwise. Reads what it is handed; re-derives nothing.
    measure.measureKindArm  */
extern "C" GroupItem *measureKindArm(char *arm, GroupItem *field)
{
int 	sdepth = -1;
	if ( field && isSTAK(field->groupBody->flags.data) && field->getStak() )
		sdepth = field->getStak()->length;
	
	if ( ::getenv("INCANT_KIND_PROBE") && field )
	::fprintf(stderr,"KINDARM %s tag=%s data=%s sdepth=%d\n",
	arm, field->groupBody->tag ? field->groupBody->tag : "(untagged)",
	::dataName(field->groupBody->flags.data), sdepth);
	
	return field;
}

/*  TEMPORARY, parseTrace-gated. Prints at the MINT so an outer activation's line
    brackets its inner one's: distinctness is an address comparison, survival is the
    same address appearing again at measureLabelProbe. ⚠ No percent-dash in the format
    string -- that token closes passthrough (bear-trap #40).   measure.measureLabelMint  */
extern "C" GroupItem *measureLabelMint(GroupItem *field, GroupItem *myLabel, GroupItem *into)
{
	
	if ( GroupControl::groupController->groupRules->parseTrace )
	::fprintf(stderr,"LABELMINT %s at=%p into=%s intoAt=%p intoLen=%d\n",
	field->groupBody->tag,(void*)myLabel,
	into ? into->groupBody->tag : "(none)",(void*)into,
	(into && into->groupBody->groupList) ? (int)into->groupBody->groupList->listLength : 0);
	
	return field;
}

// measureLoopVerdict witness: at parseLoop's verdict (its only exit, so INCANT_COUNT_LOOPS's LOOPENTRY line counts entries), the count against min -- the success flag it printed beside the count left with RuleStuff.sukcess (1.2d, SEQ 302); parseTrace-gated
extern "C" GroupItem *measureLoopVerdict(GroupItem *field, int timesMatched)
{
	
	if ( ::getenv("INCANT_COUNT_LOOPS") && field )
	::fprintf(stderr,"  LOOPENTRY rule=%s\n",field->groupBody->tag);
	if ( GroupControl::groupController->groupRules->parseTrace && field && field->rStuff )
	{
	RuleStuff *st = field->rStuff;
	::fprintf(stderr,"  LOOPVERDICT rule=%s kount=%d min=%d\n",field->groupBody->tag,timesMatched,st->min);
	}
	
	return 0;
}

/*  THE DRIVE STRING'S EXTENT, RECORDED ONCE SO EVERY LATER POINT CAN ASK "IS THE MARK
    STILL IN HERE". It writes ONLY to the instrument's own static and nothing the program
    reads, so it witnesses without deciding. SEQ 166. parseTrace-gated.
    measure.measureMarkArm  */
extern "C" GroupItem *measureMarkArm(GroupItem *driveNode)
{
	
	if ( GroupControl::groupController->groupRules->parseTrace && driveNode )
	{
	gMarkDriveBase = driveNode->getText();
	gMarkDriveLen  = gMarkDriveBase ? (long)::strlen(gMarkDriveBase) : 0;
	::fprintf(stderr,"  MARKARM drive base=%p len=%ld text=[%s]\n",
	(void*)gMarkDriveBase, gMarkDriveLen,
	::getDebugText(gMarkDriveBase,20));
	}
	
	return driveNode;
}

/*  atRuleMark AT A NAMED POINT: the pointer, WHICH BUFFER it is in, and the next 20
    characters. The buffer answer is the whole point -- text that merely looks plausible
    is not proof the mark is in the right buffer, and on this road it has been seen to
    walk out of the diverted string entirely. SEQ 166. parseTrace-gated.
    measure.measureMarkPoint  */
extern "C" GroupItem *measureMarkPoint(char *where)
{
	
	GroupRules *r = GroupControl::groupController->groupRules;
	if ( r->parseTrace )
	{
	char *m = r->atRuleMark;
	const char *inside = "?";
	if ( gMarkDriveBase && m >= gMarkDriveBase && m <= gMarkDriveBase + gMarkDriveLen )
	inside = "DRIVE-STRING";
	else if ( m ) inside = "not-in-drive";
	else          inside = "NULL";
	::fprintf(stderr,"  MARKPT %s mark=%p in=%s diverted=%d level=%s text=[%s]\n",
	where, (void*)m, inside,
	r->inputDiverted ? 1 : 0,
	(r->sourceFILE ? r->sourceFILE->groupBody->tag : "(none)"),
	::getDebugText(m,20));
	}
	
	return 0;
}

/*  THE NEW-ROAD CALL WITNESS (full monty step 3). One line a call of an action whose body was read on
    kantGrammar: such a body's BlocK is bound to testOP by processCode's newRoad arm, an old-road body's to
    aCTionBlocK, and the witness reads that off the block it is handed; it re-derives nothing. A fixture counts
    the lines per action: a body that never ran on the new road counts 0, and a run that measured the old road
    cannot pass for one that measured the new. Armed by INCANT_NEWROAD_CALLS, inert otherwise.
    SCAFFOLDING (Tony, 2026-11-27): it leaves, with its callout and its rows, in the sweep that takes the newRoad marks off.
    measure.measureNewRoadCall  */
extern "C" GroupItem *measureNewRoadCall(GroupItem *action, GroupItem *block)
{
	
	if ( action && block && ::getenv("INCANT_NEWROAD_CALLS") && block->groupBody->gMethod == ::testOP )
	::fprintf(stderr,"NEWROADCALL %s\n", action->groupBody->tag ? action->groupBody->tag : "(untagged)");
	
	return action;
}

// measureOldFireFlag witness: an OLD-road activation's own verdict right after its action fired, handed in -- a local since 1.2d, so no nested drive can overwrite it (F-121). parseTrace-gated, reads only
extern "C" GroupItem *measureOldFireFlag(GroupItem *field, int callOK)
{
	
	if ( GroupControl::groupController->groupRules->parseTrace && field )
	::fprintf(stderr,"  OLDFIREFLAG rule=%s sukcess=%d\n",field->groupBody->tag,callOK);
	
	return 0;
}

/*  TEMPORARY, parseTrace-gated. Which parent can a parseMethod see from the field
    handed in -- the structural one, or the per-invocation parse-time one. Prints
    both with POINTERS, because the discriminator is recursion: one structural node
    in flight at two depths prints the same address twice. ⚠ No percent-dash in the
    format string (bear-trap #40).   measure.measureParentProbe  */
extern "C" GroupItem *measureParentProbe(GroupItem *field)
{
	
	// listLabel the enclosing RECORD's label -- RuleStuff.label retired in 1.2f (SEQ 306)
	ParseActivation *lr = GroupControl::groupController->groupRules->gParseActive;
	if ( lr && lr->instance == field ) lr = lr->prev;
	if ( lr && lr->isFloor ) lr = 0;
	if ( GroupControl::groupController->groupRules->parseTrace )
	::fprintf(stderr,"PARENTPROBE %s self=%p parent=%p parentTag=%s stuff=%p listLabel=%p listLabelTag=%s\n",
	field->groupBody->tag,
	(void*)field,
	(void*)field->parent,
	field->parent ? field->parent->groupBody->tag : "(none)",
	(void*)field->rStuff,
	lr ? (void*)lr->label : (void*)0,
	(lr && lr->label) ? lr->label->groupBody->tag : "(none)");
	
	return field;
}

// measureParseClass witness: which parse method setParseWalk just installed on this face -- parseTrace-gated; the fleet pins the parseAction count at 0 (docs/parseSiblings.md (retired 2026-11-11, git 2144dde6))
extern "C" GroupItem *measureParseClass(GroupItem *field)
{
	
	if ( GroupControl::groupController->groupRules->parseTrace && field && field->rStuff )
	{
	void *m = (void*)field->groupBody->gParseMethod;
	const char *name = !m ? "none" : m == (void*)parseAction ? "parseAction" : m == (void*)parseRule ? "parseRule"
	: m == (void*)parseContainer ? "parseContainer" : m == (void*)parseString ? "parseString" : m == (void*)parseSet ? "parseSet"
	: m == (void*)parseCharacter ? "parseCharacter" : m == (void*)parseUpTo ? "parseUpTo"
	: m == (void*)parseCondition ? "parseCondition" : "other";
	::fprintf(stderr,"  PARSECLASS rule=%s method=%s\n",field->groupBody->tag,name);
	}
	
	return 0;
}

/*  WHAT parseRule's SUCCESS TEST IS ACTUALLY READING: the rule, the node the body
    returned, and what truthOf makes of it. This settles row 1 independently of any
    crash. parseTrace-gated. ⚠ No percent-dash in the format string (bear-trap #40).
    measure.measureParseResult  */
extern "C" GroupItem *measureParseResult(GroupItem *field, GroupItem *result)
{
	
	if ( GroupControl::groupController->groupRules->parseTrace )
	::fprintf(stderr,"  PARSERESULT rule=%s result=%p tag=%s truthOf=%d\n",
	(field ? field->groupBody->tag : "(none)"),
	(void*)result,
	(result ? result->groupBody->tag : "(null)"),
	(result ? ::truthOf(result) : -1));
	
	return result;
}

// measureParseReturn witness: the label an OLD-road parse() hands back, by tag -- armed by INCANT_PARSE_RETURN (a comma list of rule names, or ALL), inert otherwise; reads only (SEQ 306 R0)
extern "C" GroupItem *measureParseReturn(GroupItem *field, GroupItem *label)
{
	
	const char *arm = ::getenv("INCANT_PARSE_RETURN");
	if ( arm && field && field->groupBody->tag )
	{
	const char *tag = field->groupBody->tag;
	int hit = !::strcmp(arm,"ALL");
	if ( !hit )
	{
	size_t n = ::strlen(tag);
	for ( const char *p = arm; *p; )
	{
	const char *e = ::strchr(p,',');
	size_t len = e ? (size_t)(e - p) : ::strlen(p);
	if ( len == n && !::strncmp(p,tag,n) ) { hit = 1; break; }
	if ( !e ) break;
	p = e + 1;
	}
	}
	if ( hit )
	::fprintf(stderr,"PARSERETURN rule=%s label=%s\n",tag,
	!label ? "(null)" : (label->groupBody->tag ? label->groupBody->tag : "(untagged)"));
	}
	
	return 0;
}

/*  measure.measurePlusEQWrite  */
extern "C" GroupItem *measurePlusEQWrite(GroupItem *field)
{
	
	if ( GroupControl::groupController->groupRules->parseTrace && field ) {
	char cnt[24];
	if ( isCOUNT(field->groupBody->flags.data) )  ::snprintf(cnt,sizeof cnt,"%d",(int)field->groupBody->gCount);
	else                                          ::strcpy(cnt,"-");
	::fprintf(stderr,"PEQWRITE tag=%s field=%p body=%p data=%d count=%s jitting=%d isCopy=%d isVirtual=%d\n",
	field->groupBody->tag ? field->groupBody->tag : "(untagged)",
	(void*)field, (void*)field->groupBody,
	(int)field->groupBody->flags.data,
	cnt,
	(int)GroupControl::groupController->groupRules->jitting,
	(field->ruleOf ? 1 : 0),
	(int)field->groupBody->flags.isVirtual); }
	
	return field;
}

/*  THE TWO STORE SEATS, printed as RAW POINTERS so they are comparable with addrOf's
    `raw` columns across instruments -- the small-integer tables are per-instrument and
    two of them cannot be compared. parseTrace-gated, inert otherwise.
    ⚠ Each reads the field it is HANDED and re-derives nothing.
    ⚠ No percent-dash in any format string (bear-trap #40).
    measure.measurePlusPlusWrite  */
extern "C" GroupItem *measurePlusPlusWrite(GroupItem *field)
{
	
	if ( GroupControl::groupController->groupRules->parseTrace && field ) {
	char cnt[24];
	if ( isCOUNT(field->groupBody->flags.data) )  ::snprintf(cnt,sizeof cnt,"%d",(int)field->groupBody->gCount);
	else                                          ::strcpy(cnt,"-");
	::fprintf(stderr,"PPWRITE tag=%s field=%p body=%p data=%d count=%s jitting=%d isCopy=%d isVirtual=%d\n",
	field->groupBody->tag ? field->groupBody->tag : "(untagged)",
	(void*)field, (void*)field->groupBody,
	(int)field->groupBody->flags.data,
	cnt,
	(int)GroupControl::groupController->groupRules->jitting,
	(field->ruleOf ? 1 : 0),
	(int)field->groupBody->flags.isVirtual); }
	if ( GroupControl::groupController->groupRules->parseTrace && field )
	::fprintf(stderr,"PPWRITE   isIterator=%d fLAG=%d isGROUP=%d hasAttributes=%d hasMembers=%d\n",
	(int)field->groupBody->flags.isIterator,
	(int)field->groupBody->flags.fLAG,
	isGROUP(field->groupBody->flags.data) ? 1 : 0,
	(int)field->groupBody->flags.hasAttributes,
	(int)field->groupBody->flags.hasMembers);
	
	return field;
}

/*  THE FORK ABOVE runRule, and it prints the node the NAME actually reached --
    not the node a subscript reaches. parseTrace-gated.
    ⚠ THE `arm=` STRING RE-DERIVES runOP's LADDER AND MUST BE EDITED WITH IT. It went
    stale within the hour on 2026-09-10: the door widened to hasNewParse and this still
    said arm=NONE for the node that had just gone through. A witness that recomputes its
    subject's decision drifts from it silently.   measure.measureRuleDispatch ⚠ No percent-dash in the
    format string (bear-trap #40).   measure.measureRuleDispatch  */
extern "C" GroupItem *measureRuleDispatch(GroupItem *op, GroupItem *target, GroupItem *arg)
{
	
	if ( GroupControl::groupController->groupRules->parseTrace && target )
	::fprintf(stderr,"RULEDISPATCH %s at=%p body=%p isRule=%d binType=%d hasNewParse=%d actionType=%d isMethod=%d isOperator=%d arm=%s\n",
	target->groupBody->tag,
	(void*)target,
	(void*)target->groupBody,
	target->isRuleTerm(),
	target->groupBody->flags.binType,
	target->groupBody->flags.hasNewParse,
	target->groupBody->flags.actionType,
	isMethod(target->groupBody->flags.instructType) ? 1 : 0,
	isOperator(target->groupBody->flags.instructType) ? 1 : 0,
	(op && isOperator(op->groupBody->flags.instructType)) ? "operator"
	: (op && isMethod(op->groupBody->flags.instructType)) ? "opMethod"
	: target->groupBody->flags.hasNewParse ? "runRule"
	: target->groupBody->flags.isRule ? "runRule"
	: target->groupBody->flags.actionType ? "runAction"
	: isMethod(target->groupBody->flags.instructType) ? "method"
	: "NONE");
	
	return target;
}

/*  THE DOOR SEAT in runRule -- WHICH DOOR a rule arrived through, which is the one
    question the dispatch fork above cannot answer. parseTrace-gated, inert otherwise.
    ⚠ IT READS THE STATE IT IS HANDED AND NAMES NO ARM. measureRuleDispatch already
    carries the re-derived `arm=` string and the warning about what that cost; this seat
    prints the two flags the fork will read and lets the reader do the forking.
    ⚠ Null-safe on BOTH operands, which the kant line it replaced was not: that line
    read field.data behind a parseTrace gate, so a null field was a crash waiting for
    somebody to turn tracing on. ⚠ No percent-dash in the format string (bear-trap #40).
    measure.measureRuleDoor  */
extern "C" GroupItem *measureRuleDoor(GroupItem *field, GroupItem *rule)
{
	
	if ( GroupControl::groupController->groupRules->parseTrace )
	::fprintf(stderr,"  runRule DOOR on %s field=%d fieldData=%d hasNewParse=%d gMethod=%d\n",
	rule ? rule->groupBody->tag : "(none)",
	field != 0,
	(field && field->groupBody->flags.data) != 0,
	(rule && rule->groupBody->flags.hasNewParse) != 0,
	(rule && rule->groupBody->gMethod) != 0);
	
	return field;
}

// measureShortcutFire witness: the old road's shortcut action fired on this text -- parseTrace-gated; shortcutOpT counts it inside PRINt's drive (SEQ 461)
extern "C" GroupItem *measureShortcutFire(GroupItem *field)
{
	
	if ( GroupControl::groupController->groupRules->parseTrace && field )
	::fprintf(stderr,"  SHORTCUTFIRE text=%s\n",field->getText() ? field->getText() : "(none)");
	
	return 0;
}

/*  WHO ASKED THE PARSE TO STOP, and by which verb. parseTrace gated. stopParsingInput
    serves both `stop` and `bail`, and the two are told apart by the node handed in --
    so this prints that node's TAG, which is the discriminator itself, and NOT a
    re-derived verdict.   measure.measureStopCaller  */
extern "C" GroupItem *measureStopCaller(GroupItem *caller)
{
	
	if ( GroupControl::groupController->groupRules->parseTrace )
	::fprintf(stderr,"STOPCALLER tag=%s node=%p diverted=%d\n",
	caller ? (caller->groupBody->tag ? caller->groupBody->tag : "(untagged)") : "(null)",
	(void*)caller,
	GroupControl::groupController->groupRules->inputDiverted ? 1 : 0);
	
	return caller;
}

// measureTargetAgree witness: on a face the old road already visited (followed), does the new road's isTarget agree with what getWhatFollows wrote -- parseTrace-gated, reads only
extern "C" GroupItem *measureTargetAgree(RuleStuff *stuff, int computed, GroupItem *field)
{
	
	if ( GroupControl::groupController->groupRules->parseTrace && stuff && field )
	::fprintf(stderr,"  TARGETAGREE rule=%s parent=%s followed=%d old=%d new=%d %s\n",
	field->groupBody->tag,
	field->parent ? field->parent->groupBody->tag : "(none)",
	(int)stuff->followed, (int)stuff->isTarget, computed,
	!stuff->followed ? "unvisited" : ((int)stuff->isTarget == computed ? "agree" : "DISAGREE"));
	
	return 0;
}

// modsOf print a term's four modifier facts on its BODY and on its INSTANCE, isUnGuarded's answer, and the body's bound method -- it calls the readers' predicate and reads the bound pointer, never re-derives either
extern "C" GroupItem *modsOf(GroupItem *field)
{
	if ( !field )
		{
		::fprintf(stderr,"modsOf: no field\n");
		return 0;
		}
	
	{
	RuleStuff *s = field->rStuff;
	GroupItem *up = field->parent;
	GroupItem *(*bm)(GroupItem *) = field->groupBody->gMethod;
	const char *bodyMethod = !bm ? "none" : bm == ::parseString ? "parseString" : bm == ::parseUpTo ? "parseUpTo"
	: bm == ::parseLoop ? "parseLoop" : bm == ::parseRule ? "parseRule" : "other";
	::fprintf(stderr,"MODSOF %s in %s  body guarding=%d pct=%d ptr=%d  inst rStuff=%d modUnGuarded=%d modPercent=%d modPointer=%d  isUnGuarded=%d  bodyMethod=%s  bodyIsRule=%d isRuleTerm=%d\n",
	field->groupBody->tag ? field->groupBody->tag : "(untagged)",
	(up && up->groupBody && up->groupBody->tag) ? up->groupBody->tag : "(no parent)",
	(int)field->groupBody->flags.guarding, (int)field->groupBody->flags.isPercent, (int)field->groupBody->flags.isPointer,
	s ? 1 : 0, s ? (int)s->modUnGuarded : 0, s ? (int)s->modPercent : 0, s ? (int)s->modPointer : 0,
	field->isUnGuarded() ? 1 : 0, bodyMethod, (int)field->groupBody->flags.isRule, field->isRuleTerm() ? 1 : 0);
	::fflush(stderr);
	}
	
	return field;
}

/*  IT READS THE BOUND POINTER, it does not re-derive the arm. ⚠ `fires` is a table
    over that pointer and goes stale if a builtin ever gains a fire.
    measure.parseClassify  */
extern "C" GroupItem *parseClassify(GroupItem *field)
{
char 	*pcName = "other";
	
	if (!field)                 pcName = (char *)"null-field";
	else if (isREGISTRY(field->groupBody->flags.binType))
	pcName = (char *)"skipped-registry";
	else if (!field->rStuff)    pcName = (char *)"NO-rSTUFF";
	else {
	GroupItem *(*pm)(GroupItem *) = field->groupBody->gParseMethod;
	if      (!pm)                    pcName = (char *)"none";
	else if (pm == ::parseUpTo)      pcName = (char *)"parseUpTo";
	else if (pm == ::parseContainer) pcName = (char *)"parseContainer";
	else if (pm == ::parseCondition) pcName = (char *)"parseCondition";
	else if (pm == ::parseAction)    pcName = (char *)"parseAction";
	else if (pm == ::parseRule)      pcName = (char *)"parseRule";
	else if (pm == ::parseCharacter) pcName = (char *)"parseCharacter";
	else if (pm == ::parseSet)       pcName = (char *)"parseSet";
	else if (pm == ::parseString)    pcName = (char *)"parseString";
	}
	
	::fprintf(stderr,"PC %s %s\n",pcName,field->groupBody->tag);
	
	if ( field ) {
	const char *acted = "n/a", *hung = "n/a", *fires = "n/a";
	GroupItem *actor = field->get("builtinActoR");
	if ( field->rStuff ) {
	GroupItem *(*am)(GroupItem *) = actor ? actor->groupBody->gMethod : 0;
	GroupItem *(*pm)(GroupItem *) = field->groupBody->gParseMethod;
	acted = am ? "parked" : "none";
	hung  = actor ? "yes" : "no";
	if      ( !am )                  fires = "nothing-parked";
	else if ( pm == ::parseRule )    fires = "body";
	else if ( pm == ::parseAction )  fires = "self";
	else                             fires = "NEVER";
	}
	::fprintf(stderr,"PA act=%s hung=%s fires=%s %s\n",
	acted,hung,fires,field->groupBody->tag);
	}
	
	return field;
}

/*  reports POINTERS, never names -- two faces of one rule share a tag by
    construction, so names cannot answer identity.   measure.probeNode  */
extern "C" GroupItem *probeNode(GroupItem *argument)
{
GroupItem 	*probed = 0;
	if ( !argument )
		{
		::fprintf(stderr,"probeNode: no field passed in\n");
		return 0;
		}
	probed = argument;
	
	RuleStuff *rs = probed->rStuff;
	::fprintf(stderr,"PN %s node=%p body=%p gMethod=%p rStuff=%p\n",
	probed->groupBody->tag,
	(void*)probed,(void*)probed->groupBody,
	(void*)probed->groupBody->gMethod,
	(void*)rs);
	
	return probed;
}

/*  an instrument, not a feature: every incant accessor is snapshot-by-value, so
    matching text proves text equality and never node identity.   measure.showBody  */
extern "C" GroupItem *showBody(GroupItem *field)
{
	if ( !field )
		{
		::fprintf(stderr,"showBody: no field\n");
		return 0;
		}
	/*  ⚠ NO WIDTH SPECIFIER IN THE FORMAT STRING. A printf width of the form
	percent-minus is the passthrough CLOSE delimiter, so it ends the block
	in the middle of a string literal: tok exits 139 with a zero-byte log
	and the extern canary drops to 0. Measured 2026-08-17. Pad by hand if
	alignment is ever wanted here.  */
	
	::fprintf(stderr,"BODY  %s  node=%p  groupBody=%p\n",
	field->groupBody->tag ? field->groupBody->tag : "(untagged)",
	(void*)field, (void*)field->groupBody);
	::fflush(stderr);
	
	return field;
}

void measure::run()
{
GroupItem 	*node = 0;
	if ( node )
		return;
	return;
}
