#include <Cocoa/Cocoa.h>
#include <dispatch/dispatch.h>
#include <dlfcn.h>
#include <string.h>
#include <stdio.h>
#include <stdlib.h>
#include "OCroutines.h"
#include "StringRoutines.h"
#include "GroupItem.h"
#include "gcEngine.h"
#include "jitContext.h"
#include "Stak.h"
#include "Buffer.h"
#include "DispatchQ.h"
#include "GroupRules.h"
#include "GroupControl.h"
#include "GroupList.h"
#include "GroupBody.h"
#include "regex.h"
#include "RuleStuff.h"
#include "GroupStak.h"
#include "PLGset.h"
#include "PLGrgx.h"
#include "PLGitem.h"
#include "Stylish.h"
#include "measure.h"
#include "GroupDraw.h"

/*****************************************************************************
                                compareAttribute
    Compare attribute value of group1 to attribute value of group2. The results
    get a little arbitrary if the values differ in type. Attributes are less than members.
    The way this works is text in the group being sorted is set to the name
    of the tag in the attributes whose values are used in the compare for the sort
*****************************************************************************/
int compareAttribute(GroupItem *group1, GroupItem *group2)
{
char 		*traitName = group1->parent->getText();
GroupItem 	*trait1 = group1->get(traitName);
GroupItem 	*trait2 = group2->get(traitName);
int 		result = 0;
	if ( isAttribute(group1->options.affiliation) && !isAttribute(group2->options.affiliation) )
		result = -1;
	else
	if ( isMember(group1->options.affiliation) && !isMember(group2->options.affiliation) )
		result = 1;
	else
	if ( !result && isMember(group1->options.affiliation) )
		{
		if ( trait1->groupBody->flags.data == trait2->groupBody->flags.data )
			switch (trait1->groupBody->flags.data)
				{
				case 5:
				case 9:
					result = (int)(trait1->getNumber() - trait2->getNumber());
					break;
				case 7:
					result = trait1->getItem()->compare(trait2->getItem());
					break;
				case 13:
					result = ::compare(trait1->getText(),trait2->getText());
				}
		else
		if ( !trait1->groupBody->flags.data )
			result = -1;
		else	result = 1;
		}
	return result;
}

/*****************************************************************************
                                compareMixed
    A number against a string, for compareValues, and it warns. A string that is a
    number in full compares by value; any other string has no order against a
    number, which is returned as 2147483647. sign is 1 when the number is on the
    left and -1 when the string is. Anything else against a number is less (-1).
*****************************************************************************/
int compareMixed(GroupItem *numberSide, GroupItem *textSide, int sign)
{
char 	*scan = textSide->getText();
int 	digits = 0;
int 	dots = 0;
double 	diff = 0;
	if ( !isSTRING(textSide->groupBody->flags.data) && !isTOKEN(textSide->groupBody->flags.data) && !isBUFFER(textSide->groupBody->flags.data) )
		return -1;
	while ( *scan == ' ' )
		scan++;
	if ( *scan == '-' || *scan == '+' )
		scan++;
	while ( (*scan >= '0' && *scan <= '9') || *scan == '.' )
		{
		if ( *scan == '.' )
			dots++;
		else	digits++;
		scan++;
		}
	while ( *scan == ' ' )
		scan++;
	if ( *scan || !digits || dots > 1 )
		{
		::fprintf(stderr,"WARNING compare: number %s [ %s ] against string %s [ %s ] -- the string is not a number, so they have no order\n",numberSide->groupBody->tag,numberSide->getText(),textSide->groupBody->tag,textSide->getText());
		return 2147483647;
		}
	::fprintf(stderr,"WARNING compare: string %s [ %s ] read as a number against %s [ %s ]\n",textSide->groupBody->tag,textSide->getText(),numberSide->groupBody->tag,numberSide->getText());
	diff = numberSide->getNumber() - ::atof(textSide->getText());
	if ( diff < 0 )
		return 0 - sign;
	if ( diff > 0 )
		return sign;
	return 0;
}

/*****************************************************************************
                                compareTags
    Compare tag of group1 to tag of group2. Attributes are less than members.
*****************************************************************************/
int compareTags(GroupItem *group1, GroupItem *group2)
{
int 	result = 0;
	if ( isAttribute(group1->options.affiliation) && !isAttribute(group2->options.affiliation) )
		result = -1;
	else
	if ( isMember(group1->options.affiliation) && !isMember(group2->options.affiliation) )
		result = 1;
	else
	if ( !result && isMember(group1->options.affiliation) )
		{
		result = ::compare(group1->groupBody->tag,group2->groupBody->tag);
		if ( !result && group2->groupBody->registry && group2->groupBody->registry == group1->groupBody->registry && group2->groupBody->registry->getAttribute("loadByValue") )
			result = ::compare(group1->getText(),group2->getText());
		}
	return result;
}

/*****************************************************************************
                                compareValues
    Compare value of group1 to value of group2. A number against a string warns: a
    string that is a number in full compares by value, and any other string has no
    order against a number, which compareValues returns as 2147483647. opEQ, opNotEQ,
    opLT and opLE read that value correctly as it stands; opGT and opGE test for it.
*****************************************************************************/
int compareValues(GroupItem *group1, GroupItem *group2)
{
int 	result = -1;
int 	numeric = 0;
double 	diff = 0;
char 	*text1 = 0;
char 	*text2 = 0;
	if ( group1 && !group2 )
		result = 1;
	else
	if ( group2 && !group1 )
		result = -1;
	else
	if ( group1->groupBody == group2->groupBody )
		result = 0;
	else
	if ( group1->groupBody->flags.data )
		switch (group1->groupBody->flags.data)
			{
			case 7:
				result = group1->getItem()->compare(group2->getItem());
				break;
			case 9:
				if ( isCOUNT(group2->groupBody->flags.data) || isNUMBER(group2->groupBody->flags.data) )
					{
					numeric = 1;
					diff = group1->groupBody->gNumber - group2->getNumber();
					}
				else	result = ::compareMixed(group1,group2,1);
				break;
			case 5:
				// countsToo two counts compare as numbers: their int difference wraps past 2^31 and takes the wrong sign
				if ( isCOUNT(group2->groupBody->flags.data) || isNUMBER(group2->groupBody->flags.data) )
					{
					numeric = 1;
					diff = group1->getNumber() - group2->getNumber();
					}
				else	result = ::compareMixed(group1,group2,1);
				break;
			case 4:
			case 13:
			case 14:
				if ( isCOUNT(group2->groupBody->flags.data) || isNUMBER(group2->groupBody->flags.data) )
					result = ::compareMixed(group2,group1,-1);
				else {
					text1 = group1->getText();
					text2 = group2->getText();
					result = ::compare(text1,text2);
					}
				break;
			default:
				result = ::compare(group1->getText(),group2->getText());
			}
	else
	if ( group2->groupBody->flags.data )
		result = -1;
	// numberCompare a number against a number compares the values -- never (int)(a - b), never a rounded count
	if ( numeric )
		{
		if ( diff < 0 )
			result = -1;
		else
		if ( diff > 0 )
			result = 1;
		else	result = 0;
		}
	return result;
}

/*******************************************************************************
                                GroupItem
    GroupItem constructors
*******************************************************************************/
GroupItem::GroupItem()
{
	labelOf = 0;
	ruleOf = 0;
	parent = 0;
	nextInParent = 0;
	priorInParent = 0;
	rStuff = 0;
	jitData = 0;
	groupBody = new GroupBody();
	groupBody->flags.isSingleton = 1;
}

/******************************************************************************
                                GroupItem
    Copy constructor. Changes to this group will change the group passed in and
    vice versa. This group will have no parent (that will change as soon as it
    is added to another). The affiliation remains the same pending any change
    in parent.
******************************************************************************/
GroupItem::GroupItem(GroupItem *grup)
{
	labelOf = 0;
	ruleOf = 0;
	parent = 0;
	nextInParent = 0;
	priorInParent = 0;
	rStuff = 0;
	jitData = 0;
	groupBody = grup->groupBody;
	// rootLink every copy points at the ORIGINAL -- a copy of a copy takes its source's ruleOf, never the intermediate (stroke 4.1)
	if ( grup->ruleOf )
		this->ruleOf = grup->ruleOf;
	else	this->ruleOf = grup;
	if ( grup->rStuff )
		{
		rStuff = new RuleStuff(this);
		*rStuff = *grup->getRStuff();
		rStuff->followed = 0;
		}
}

GroupItem::GroupItem(char *c)
{
	labelOf = 0;
	ruleOf = 0;
	parent = 0;
	nextInParent = 0;
	priorInParent = 0;
	rStuff = 0;
	jitData = 0;
	groupBody = new GroupBody(c);
	groupBody->flags.isSingleton = 1;
}

/***************************************************************************
                                actionBlocK
    // actionBlocK the compiled body, wherever it lives -- see actionHolder
***************************************************************************/
GroupItem *GroupItem::actionBlocK()
{
GroupItem 	*holder = actionHolder();
	return holder->getProperty("BlocK");
}

/***************************************************************************
                                actionBody
    // actionBody the action's SOURCE, wherever it lives -- see actionHolder. Every reader of a
    // actionBody rule's CodE comes through here, so the two homes are resolved in ONE place
***************************************************************************/
GroupItem *GroupItem::actionBody()
{
GroupItem 	*holder = actionHolder();
	return holder->getProperty("CodE");
}

/***************************************************************************
                                actionHolder
    The node that HOLDS this one's action body: the builtinActoR carrier once it
    has taken CodE, and otherwise this. THE CodE's PRESENCE IS THE TEST, never the
    carrier's -- an uncoded rule carries a builtinActoR holding only a method
***************************************************************************/
GroupItem *GroupItem::actionHolder()
{
GroupItem 	*carrier = getProperty("builtinActoR");
	if ( carrier && carrier->getProperty("CodE") )
		return carrier;
	return this;
}

/***************************************************************************
                                addAttribute
	Add an attribute.
***************************************************************************/
GroupItem *GroupItem::addAttribute(GroupItem *grup)
{
	if ( !grup )
		return 0;
	if ( grup->groupBody->flags.mergeOn && groupBody->flags.mergeOn )
		{
		merge(grup);
		return this;
		}
	grup = addGroup(grup);
	grup->options.affiliation = 1;
	groupBody->flags.hasAttributes = 1;
	// lateBeforeMembers an attribute added after the members goes at the end of the attributes, before the first member (Tony, 2026-11-27); a sorted or stacked list keeps its own order
	if ( groupBody->flags.hasMembers && !groupBody->flags.isSorted && !groupBody->flags.actionType )
		placeBeforeMembers(grup);
	/***************************************************************
	hasTraits is set if the field passed in is not noPrint-class.
	***************************************************************/
	if ( !grup->groupBody->flags.noPrint )
		groupBody->flags.hasTraits = 1;
	return grup;
}

/***************************************************************************
                                addGroup
	Add a group to this group. Should only be called from addAttribute()
    or addMember().
***************************************************************************/
GroupItem *GroupItem::addGroup(GroupItem *group)
{
	if ( group )
		{
		if ( !groupBody->groupList )
			groupBody->groupList = new GroupList(this);
		if ( group == this )
			{
			::fprintf(stderr,"GroupItem add: Tried to add %s to itself\n",group->groupBody->tag);
			return 0;
			}
		if ( isREGISTRY(groupBody->flags.binType) || isCLASS(groupBody->flags.binType) )
			if ( !group->groupBody->registry )
				group->groupBody->registry = this;
		/***************************************************************
		The following handles adding an attribute or member.
		Note: if group has a parent it gets copied (using new) before
		it is added.
		***************************************************************/
		if ( group->parent )
			group = new GroupItem(group);
		group->parent = this;
		if ( groupBody->flags.isSorted || groupBody->flags.actionType )
			put(group);
		else	push(group);
		groupBody->flags.isInitialized = 1;
		if ( !isREGISTRY(groupBody->flags.binType) && group->groupBody->registry && group->groupBody->registry->get("grouped") )
			group->addMember(this);
		// listHasNoSet  a LIST is a value, not a bin: no set to grow (c4, SEQ 322)
		if ( groupBody->flags.binType && !isLIST(groupBody->flags.binType) )
			{
			PLGset 	*binGuard = groupBody->guardSet;
			groupBody->flags.altered = 1;
			binGuard->set((int)*group->groupBody->tag);
			binGuard = getCharacterSet();
			binGuard->setSimple(group->groupBody->tag);
			if ( groupBody->flags.isIndexed )
				group->setCount(groupBody->groupList->listLength);
			}
		}
	return group;
}

/***************************************************************************
                                addMember
	Add a member.
***************************************************************************/
GroupItem *GroupItem::addMember(GroupItem *grup)
{
	if ( !grup )
		return 0;
	grup = addGroup(grup);
	grup->options.affiliation = 2;
	groupBody->flags.hasMembers = 1;
	groupBody->flags.isSingleton = 0;
	return grup;
}

// addProperty an artifact goes on the property list beside the terms, never among them (object-model stroke 3)
GroupItem *GroupItem::addProperty(GroupItem *grup)
{
GroupItem 	*last = 0;
	if ( !grup )
		return 0;
	if ( grup->parent )
		grup = new GroupItem(grup);
	if ( !groupBody->propertyList )
		groupBody->propertyList = new GroupList();
	last = groupBody->propertyList->lastInList;
	grup->parent = this;
	grup->options.affiliation = 1;
	grup->priorInParent = last;
	grup->nextInParent = 0;
	if ( last )
		last->nextInParent = grup;
	else	groupBody->propertyList->firstInList = grup;
	groupBody->propertyList->lastInList = grup;
	groupBody->propertyList->listLength = groupBody->propertyList->listLength + 1;
	return grup;
}

/***************************************************************************
                                addString
	Adds an attribute, or if this is a container (binType), adds a member.
    If the entry already exists, returns it,
***************************************************************************/
GroupItem *GroupItem::addString(char *n)
{
GroupItem 	*group = 0;
	if ( n )
		{
		group = getFromList(n);
		if ( !group )
			{
			group = new GroupItem(n);
			if ( groupBody->flags.binType )
				group = addMember(group);
			else	group = addAttribute(group);
			}
		}
	return group;
}

/*****************************************************************************
                                append
	Append the group passed in to this one. Does not care if there is no
    parent (does not increment parent or listLength).
*****************************************************************************/
void GroupItem::append(GroupItem *grup)
{
	grup->priorInParent = this;
	grup->nextInParent = nextInParent;
	if ( nextInParent )
		nextInParent->priorInParent = grup;
	else
	if ( parent )
		parent->groupBody->groupList->lastInList = grup;
	nextInParent = grup;
}

/***************************************************************************
                                attachLabel
    // attachLabel the yield protocol IS the skip -- NULL failed, labelNO yields nothing, anything else
    // attachLabel attaches. Do not reach for a flag here, it was falsified fleet-wide
***************************************************************************/
void GroupItem::attachLabel(RuleStuff *stuff, RuleStuff *pStuff, int promote, GroupItem *into, GroupItem *lab)
{
GroupRules 			*ruler = GroupControl::groupController->groupRules;
char 				*destName = groupBody->tag;
GroupItem 			*dest = into;
ParseActivation 	*destRec = 0;
	// useRuler a ParseActivation local captures the ruler's bare names (labelNO, parseTrace) -- bear-trap #58
	if ( !lab || lab == ruler->labelNO )
		return;
	// intoArgument with no parent stuff the destination is the caller's into and the name is this term's own (parseR, stroke 1.1 site 2)
	// parentRecord the parent's label is its RECORD's, the nearest live record over its stuff (1.2f, SEQ 306)
	// askTheRule the retag name is the parent record's own instance tag -- ruleName is Tony's debug aid, read by no engine code (ruleName stroke)
	if ( pStuff )
		{
		destRec = ruler->gParseActive;
		while ( destRec && ruler->stuffOf(destRec) != pStuff )
			destRec = destRec->prev;
		dest = 0;
		if ( destRec )
			{
			dest = destRec->label;
			destName = destRec->instance->groupBody->tag;
			}
		}
	else
	if ( !into )
		return;
	// caseLocalizer parseTrace-gated -- the interesting failure is a SILENT return at the no-label guard, and
	// caseLocalizer an absent attach announces nothing on its own
	if ( ruler->parseTrace )
		::fprintf(stderr,"    attachLabel lab=%s promote=%d isTarget=%u pLabel=%lu pRule=%s\n",lab->groupBody->tag,promote,stuff->isTarget,(dest != 0),destName);
	// promoteUnguarded promotion is an assign and is NOT guarded on the destination -- a parent with no label
	// promoteUnguarded yet is the normal case here, and this is what gives it one
	// pc1Restated the disjunct is PC-1 RESTATED, not loosened -- the forbidden consult is the one where a
	// pc1Restated parent label exists, because that is the one with a subtree to destroy
	if ( (promote || !dest) && stuff->isTarget )
		{
		if ( pStuff )
			::parkInRecord(pStuff,lab);
		// ownedRetag rename only a node this parse owns -- a minted label, or a fresh node nobody else holds; never a shared sentinel, a registry member or a live field (F-134)
		if ( lab->labelOf || (!lab->groupBody->registry && !lab->parent) )
			lab->groupBody->tag = destName;
		return;
		}
	// attachGuardHere the guard belongs HERE and not above the promote case -- both placements were measured
	// attachGuardHere and each crashes the fleet the other way, three lines apart
	// ia2Narrow the landed spelling is the NARROW one -- the broad one was also green and was rejected
	// ia2Narrow because ZERO of 216 calls fell in the cell where the two differ
	if ( !dest )
		{
		// dropSiteProbe parseTrace-gated -- at the instant an option's label is dropped, is there a reachable
		// dropSiteProbe destination in the frame, or is the label simply homeless
		
		if ( GroupControl::groupController->groupRules->parseTrace )
		{
		const char *pName  = (pStuff && pStuff->ruleName) ? pStuff->ruleName : "(none)";
		ParseActivation *lr = GroupControl::groupController->groupRules->gParseActive;
		if ( lr && lr->instance == this && lr->instance->rStuff == stuff ) lr = lr->prev;
		if ( lr && lr->isFloor ) lr = 0;
		RuleStuff *lrStuff = GroupControl::groupController->groupRules->stuffOf(lr);
		const char *ppName = (lrStuff && lrStuff->ruleName) ? lrStuff->ruleName : "(none)";
		const char *ppLab  = (lr && lr->label) ? lr->label->groupBody->tag : "(null)";
		::fprintf(stderr,"    IA2 DROP  lab=%s  pRule=%s  listParent=%s lp.label=%s\n",
		lab->groupBody->tag,pName,ppName,ppLab);
		}
		
		// rung2bRed reachable is not correct -- an alternation must YIELD its winning option's label upward,
		// rung2bRed never park it in the grandparent's subtree
		return;
		}
	// alreadyIsParentLabel this label IS the parent's label already, so there is nothing to attach and the
	// alreadyIsParentLabel lines below would attach it to itself
	if ( lab == dest )
		return;
	// rootKeepsNone a statement that has finished is not attached under the root that is reading the file: nothing reads that list, and it was the one holder of every parsed statement (the collector, step 1; SEQ 877; docs/gcRelook.md sections 6 to 8)
	// rootKeepsNone ONLY a repeating noLabel term (Start's StatemenT-+) under one of the two roots: the record on parseOnFloor's floor, or the rule run as a command with no text (a file's Start();). A driven STARt walks its own statements and is neither
	 if ( pStuff && destRec && stuff->noLabel && stuff->max > 1 && ( (destRec->prev && (void*)destRec->prev == gFileRootFloor) || (gCommandRoot && (void*)destRec->instance == gCommandRoot) ) ) return; 
	if ( promote && isGROUP(lab->groupBody->flags.data) && stuff->max > 1 )
		{
		 ::measureAttachRepeat(stuff,lab); 
		dest->addAttribute(lab->getGroup());
		lab->clear();
		lab->groupBody->flags.fLAG = 1;
		return;
		}
	dest->addAttribute(lab);
}

/***************************************************************************
                                captureSpan
    // captureSpan the formula is THIS chair's -- from the action's chair the same rule reads the other way
    // captureSpan round, so the action-chair spelling must never be copied here
***************************************************************************/
void GroupItem::captureSpan(GroupItem *spanLab, char *spanAt)
{
GroupRules 	*ruler = GroupControl::groupController->groupRules;
GroupItem 	*label = spanLab;
char 		*spanFrom = spanAt;
char 		*spanTo = ruler->atRuleMark;
int 		spanLen = 0;
	if ( !label )
		return;
	if ( !spanFrom )
		return;
	if ( !spanTo )
		return;
	spanLen = (int)(spanTo - spanFrom);
	if ( spanLen < 0 )
		return;
	// oracleBeforeWrite the comparator samples the product BEFORE the write below, or it compares this function
	// oracleBeforeWrite to itself and reads MATCH forever
	if (ruler->parseTrace)
		{
		int 	shipLen = isTOKEN(label->groupBody->flags.data) ? label->getCount() : -1;
		char 	*shipFrom = isTOKEN(label->groupBody->flags.data) ? (char*)label->getText() : (char*)0;
		char 	*verdict = 0;
		if (!shipFrom)
			verdict = "ORACLE-ABSENT";
		else
		if ( shipLen <= 0 && spanLen <= 0 )
			verdict = "VOID-bothEmpty";
		else
		if ( shipLen != spanLen )
			verdict = "DIVERGE-len";
		else
		if ( ::strncmp(shipFrom,spanFrom,spanLen) )
			verdict = "DIVERGE-bytes";
		else	verdict = "MATCH";
		
		::fprintf(stderr,"CAPTURE %s rule=%s shipLen=%d spanLen=%d ship=[%.*s] span=[%.*s]\n",
		verdict, groupBody->tag ? groupBody->tag : "?", shipLen, spanLen,
		shipLen > 0 ? shipLen : 0, shipFrom ? shipFrom : "",
		spanLen > 0 ? spanLen : 0, spanFrom);
		
		}
	label->setToken(spanFrom,spanLen);
}

/*******************************************************************************
        checkOP looks for a data specific version of the op passed in and
        returns it if found, otherwise returns the op passed in
*******************************************************************************/
GroupItem *GroupItem::checkOP(GroupItem *op)
{
GroupItem 	*dataOP = 0;
	// membersGate an op with attributes but no members has nothing to pick; groupList alone is true for nearly every operator
	if ( !op->groupBody->flags.hasMembers )
		return op;
	// nameOnStack the member name is built on the stack, never in stringBUFFER -- an op fires while other code is mid-fill
	
	char    name[128];
	::snprintf(name,sizeof name,"%s%s",op->groupBody->tag,groupBody->flags.data ? getDataType() : "list");
	dataOP = op->getMember(name);
	
	if ( dataOP )
		return dataOP;
	return op;
}

/******************************************************************************
                                clear
    Clear list and data. Flags are not cleared, neither is rStuff.
******************************************************************************/
void GroupItem::clear()
{
	clearData();
	clearList();
}

/******************************************************************************
                                clearData
    Clears data. Does not clear pointer.
******************************************************************************/
void GroupItem::clearData()
{
	if ( !groupBody->flags.isPointer )
		groupBody->gText = 0;
	groupBody->flags.data = 0;
	groupBody->gNumber = 0;
}

/***************************************************************************
                                clearList
	Clear the list.
***************************************************************************/
void GroupItem::clearList()
{
	if ( !groupBody->groupList )
		return;
	groupBody->groupList = 0;
	groupBody->flags.hasAttributes = groupBody->flags.hasMembers = 0;
}

/*****************************************************************************
                                contents
	Returns true if this is a registry or data or has anything on its list
    If fLAG is set return true even without contents
*****************************************************************************/
int GroupItem::contents()
{
	if ( isREGISTRY(groupBody->flags.binType) || groupBody->flags.data )
		return 1;
	if ( groupBody->groupList && groupBody->groupList->listLength )
		return 1;
	return 0;
}

/*****************************************************************************
                                copyData
	copyData copies data but not lists. Data type is changed to match input.
    It is called by setContent() which then copies list;
*****************************************************************************/
void GroupItem::copyData(GroupItem *item)
{
	// unitTravels a % is a unit on the value, so it comes with the value and a plain value clears it (SEQ 538, SEQ 552 R2)
	if ( item )
		if ( !item->groupBody->flags.data )
			{
			setText(item->groupBody->tag);
			groupBody->flags.isPercent = 0;
			}
		else {
			groupBody->flags.data = item->groupBody->flags.data;
			groupBody->gText = item->groupBody->gText;
			groupBody->gNumber = item->groupBody->gNumber;
			groupBody->flags.isPercent = item->groupBody->flags.isPercent;
			}
	if ( groupBody->flags.data )
		groupBody->flags.isInitialized = 1;
	else	groupBody->flags.isInitialized = 0;
	if ( groupBody->flags.hasListeners )
		updateListeners();
}

/*****************************************************************************
                                copyListFrom
    Copy the list of this from the list of the group passed in. The new entries
    have the same data content as the source entries (but they are copies
    so they have a new parent);
*****************************************************************************/
void GroupItem::copyListFrom(GroupItem *grup)
{
GroupItem 	*fild = 0;
GroupItem 	*entry = 0;
	clearList();
	if ( grup->groupBody->groupList )
		while ( entry = grup->next(entry) )
			{
			if ( ::compare(entry->groupBody->tag,"notifyLIST") == 0 )
				{
				continue;
				}
			if ( entry->groupBody->groupList )
				fild = new GroupItem(entry);
			else	fild = entry;
			if ( isAttribute(entry->options.affiliation) )
				addAttribute(fild);
			else	addMember(fild);
			}
}

/*****************************************************************************
                                copyListTo
    Copy this list into the grup passed in.
*****************************************************************************/
void GroupItem::copyListTo(GroupItem *grup)
{
GroupItem 	*entry = 0;
	if ( groupBody->groupList )
		while ( entry = next(entry) )
			if ( isAttribute(entry->options.affiliation) )
				grup->addAttribute(entry);
			else	grup->addMember(entry);
}

/***************************************************************************
                                dQ
	Like pop treats the list as stack but pops off first item, not last.
***************************************************************************/
GroupItem *GroupItem::dQ()
{
GroupItem 	*stuff = 0;
	if ( groupBody->groupList->firstInList )
		{
		GroupItem 	*follows = groupBody->groupList->firstInList->nextInParent;
		stuff = groupBody->groupList->firstInList->remove();
		if ( follows )
			follows->priorInParent = 0;
		groupBody->groupList->firstInList = follows;
		if ( !groupBody->groupList->listLength )
			groupBody->groupList = 0;
		}
	return stuff;
}

/***************************************************************************
                                deferredAbove
    True when a deferred action must WAIT: code is being compiled, or some
    enclosing rule is itself deferred and will run this one when it runs.
***************************************************************************/
int GroupItem::deferredAbove(RuleStuff *stuff)
{
GroupRules 			*ruler = GroupControl::groupController->groupRules;
ParseActivation 	*top = ruler->gParseActive;
int 				inDrive = 0;
	// listOnly WHO IS ACTIVE ABOVE is the activation list, walked to the first floor (a drive hides its caller); the parentStuff chain is gone -- it held stale parents and never ended on F-114's cycles (stroke 5.5b)
	if ( top && !top->isFloor )
		inDrive = 1;
	if ( ruler->inCompile() )
		{
		::measureDeferredAbove(this,stuff,1,3,inDrive);
		return 1;
		}
	if ( top && ruler->stuffOf(top) == stuff )
		top = top->prev;
	while ( top && !top->isFloor )
		{
		if ( ruler->stuffOf(top) && top->instance->groupBody->flags.deferred )
			{
			::measureDeferredAbove(this,stuff,1,2,inDrive);
			return 1;
			}
		top = top->prev;
		}
	if ( top )
		::measureDeferredAbove(this,stuff,0,1,inDrive);
	else	::measureDeferredAbove(this,stuff,0,0,inDrive);
	return 0;
}

/*****************************************************************************
                                dispatch
	Run a group method in the dispatch Q
	PARKED, not dead (Tony, SEQ 588 R0): a feature Tony has used and will use
	again. A revival must keep engine allocation on the main thread: off it,
	the collector is unlocked (F-152) and the stack is not scanned
	(docs/gcRecon.md 3c), so the queued work must hand back to main before it
	makes or holds a field.
*****************************************************************************/
void GroupItem::dispatch()
{
DispatchQ 	*dq = GroupControl::groupController->dispatchQ;
	dq->data = (void*)this;
	if ( dq->dispatchGroup )
		::dispatch_group_async_f(dq->dispatchGroup,dq->qu,dq->data,::dispatcher);
	else	::dispatch_async_f(dq->qu,dq->data,::dispatcher);
}

/*****************************************************************************
                                dumpField
	dumpField — debugging dump of one field: tag, data value, and (if it has
	a list) the member tags only. tok cousin of the incant dumpField action.
	Uses cerr (not print) so it never disturbs the sticky print default.
	Read-only; never mutates. Call as item.dumpField().
*****************************************************************************/
void GroupItem::dumpField()
{
GroupItem 	*grup = 0;
	if ( groupBody->groupList )
		{
		::fprintf(stderr,"   %s  | data= %s  | listLen= %d\n",groupBody->tag,getText(),groupBody->groupList->listLength);
		while ( grup = next(grup) )
			::fprintf(stderr,"      -  %s\n",grup->groupBody->tag);
		}
	else	::fprintf(stderr,"   %s  | data= %s  | (no list)\n",groupBody->tag,getText());
}

/***************************************************************************
                                embedAttribute
    embedAttribute -- A COMPLETING FIELD WHOSE GROUP CARRIES A LIST TAKES THAT
    RULE AS AN ATTRIBUTE, not in its group slot. Tony ruled it 2026-09-21.
    // notFromBootstrap NEVER call this from GroupMain's embedRule sites: each of
    // notFromBootstrap them reads the copy back through the group slot to land its
    // notFromBootstrap modifier, and this clears that slot.   GroupItem.embedAttribute
    // staleOnGroup THE FIRST ARM IS NOT A NO-OP. Two faces share one body, so a
    // staleOnGroup second face arrives already converted and its OWN rStuff still
    // staleOnGroup carries the old group as onGroup.   GroupItem.embedAttribute
***************************************************************************/
void GroupItem::embedAttribute(GroupItem *g)
{
GroupItem 	*copy = 0;
RuleStuff 	*stuff = getRStuff();
RuleStuff 	*cstuff = 0;
	if ( !isGROUP(groupBody->flags.data) )
		{
		if ( stuff )
			{
			stuff->onGroup = 0;
			stuff->followed = 0;
			}
		return;
		}
	// artifactsAreNoPrint a holder is a TERM; compile()'s `this` and tempField are ARTIFACTS and
	// artifactsAreNoPrint noPrint is their standing classifier, so they keep trunk's embedRule behaviour
	if ( groupBody->flags.noPrint || !g || !g->isRuleTerm() || !g->groupBody->groupList )
		{
		embedRule(g);
		return;
		}
	// oneCopyOnly addGroup re-copies anything that already has a parent, so the parent is NOT set here and the RETURN is taken -- this is InitiatE's spelling in GroupMain
	copy = new GroupItem(g);
	setGroup(0);
	copy = addAttribute(copy);
	// affiliationIsTerm the copy is a TERM of its holder, not an embedded group
	copy->options.affiliation = 1;
	if ( stuff )
		{
		stuff->onGroup = 0;
		stuff->followed = 0;
		}
	cstuff = copy->getRStuff();
	if ( cstuff && cstuff->max == 1 )
		cstuff->isTarget = 1;
}

/***************************************************************************
                                embedRule
    embedRule -- THE ONE LEGITIMATE COPY OF AN EMBEDDED RULE, AND THE SOLE WRITER
    OF isEmbedded.   GroupItem.embedRule
***************************************************************************/
void GroupItem::embedRule(GroupItem *g)
{
GroupItem 	*copy = 0;
	if ( !g || !g->isRuleTerm() )
		setGroup(g);
	else {
		copy = new GroupItem(g);
		copy->parent = this;
		copy->options.affiliation = 3;
		setGroup(copy);
		}
}

/***************************************************************************
                                ensureGuard
    // ensureGuard builds and memoises the guard set -- LINE 1 raises isRule on the SHARED body
***************************************************************************/
PLGset *GroupItem::ensureGuard()
{
GroupRules 	*ruler = GroupControl::groupController->groupRules;
GroupItem 	*item = 0;
PLGset 		*itemGuard = 0;
char 		*junk = 0;
int 		noMoreAttributes = 0;
	setRuleStuff();
	if ( groupBody->flags.guarding )
		goto returnGuard;
	if ( !isAttribute(options.affiliation) && !contents() )
		goto returnGuard;
	if ( groupBody->flags.isCondition )
		{
		groupBody->flags.guarding = 2;
		goto endSetGuard;
		}
	groupBody->flags.guarding = 3;
	if ( isSET(groupBody->flags.data) )
		{
		groupBody->guardSet = getCharacterSet();
		groupBody->flags.guarding = 1;
		goto endSetGuard;
		}
	groupBody->guardSet = new PLGset();
	/***************************************************************************
	Handle data
	***************************************************************************/
	if ( groupBody->registry == ruler->opFields || (!groupBody->flags.data && !groupBody->groupList) )
		{
		groupBody->guardSet->set((int)*groupBody->tag);
		goto endSetGuard;
		}
	if ( !groupBody->flags.binType )
		if ( groupBody->flags.data )
			{
			switch (groupBody->flags.data)
				{
				case 6:
					item = getGroup();
					itemGuard = item->ensureGuard();
					if ( guardInProcess(item->groupBody->flags.guarding) )
						goto returnGuard;
					if ( item->isUnGuarded() )
						groupBody->flags.guarding = 2;
					else	groupBody->guardSet->set(itemGuard);
					if ( item->getRStuff() && item->getRStuff()->min )
						goto endSetGuard;
					break;
				case 1:
				case 4:
				case 7:
				case 8:
				case 10:
				case 11:
				case 12:
					groupBody->flags.guarding = 2;
					break;
				default:
					if ( junk = getText() )
						groupBody->guardSet->set((int)*junk);
					else	groupBody->flags.guarding = 2;
				}
			if ( getRStuff()->min )
				goto endSetGuard;
			}
		else
		if ( !groupBody->groupList )
			groupBody->guardSet->set((int)*groupBody->tag);
	/***************************************************************************
	Handle hashes, attributes and members
	***************************************************************************/
	if ( groupBody->flags.binType )
		while ( item = next(item) )
			groupBody->guardSet->set(*item->groupBody->tag);
	else {
		if ( groupBody->flags.hasAttributes )
			while ( item = nextAttribute(item) )
				{
				if ( noMoreAttributes )
					break;
				itemGuard = item->ensureGuard();
				if ( isAttribute(item->options.affiliation) )
					if ( noMoreAttributes )
						continue;
					else
					if ( guardInProcess(item->groupBody->flags.guarding) )
						goto returnGuard;
					else
					if ( guarded(item->groupBody->flags.guarding) && item->getRStuff()->min )
						noMoreAttributes = 1;
				if ( item->isUnGuarded() )
					groupBody->flags.guarding = 2;
				if ( itemGuard )
					groupBody->guardSet->set(itemGuard);
				if ( unGuarded(groupBody->flags.guarding) )
					break;
				}
		item = 0;
		if ( groupBody->flags.hasMembers )
			while ( item = nextMember(item) )
				if ( item->contents() )
					if ( itemGuard = item->ensureGuard() )
						groupBody->guardSet->set(itemGuard);
		}
	/***************************************************************************
	Rule guard set built. Assess result and see if we need to keep it.
	***************************************************************************/
endSetGuard:
	if ( groupBody->guardSet )
		{
		if ( groupBody->guardSet->isEmpty() )
			groupBody->guardSet = 0;
		if ( groupBody->guardSet )
			{
			groupBody->guardSet->name = ::concat(2,groupBody->tag," Guardset");
			groupBody->guardSet->setBuffer->appendString(groupBody->guardSet->toString(),0,0);
			groupBody->flags.guarding = 1;
			if ( isMember(options.affiliation) && parent->groupBody->guardSet )
				parent->groupBody->guardSet->set(groupBody->guardSet);
			}
		}
	else	groupBody->flags.guarding = 2;
returnGuard:
	return groupBody->guardSet;
}

/*******************************************************************************
                                ensureRStuff
    // ensureRStuff the constructing half -- it is NOT setRuleStuff, whose second arm
    // re-clones an rStuff belonging to another node
*******************************************************************************/
RuleStuff *GroupItem::ensureRStuff()
{
	if ( !getRStuff() )
		{
		RuleStuff 	*fresh = new RuleStuff(this);
		setRStuff(fresh);
		}
	return getRStuff();
}

/*****************************************************************************
                                findAttribute
	Searches ancestors bottom up for the first attribute matching name.
    Keep in mind the parent hierarchy has to be reset first for this to work.
*****************************************************************************/
GroupItem *GroupItem::findAttribute(char *name)
{
GroupItem 	*result = 0;
GroupItem 	*group = this;
	while ( group )
		{
		if ( result = group->getAttribute(name) )
			break;
		if ( group = group->parent )
			if ( result = group->findAttribute(name) )
				break;
		}
	return result;
}

/*****************************************************************************
                                findParent
	Returns the named parent.
*****************************************************************************/
GroupItem *GroupItem::findParent(char *name)
{
GroupItem 	*group = this;
	while ( group )
		{
		if ( ::compare(group->groupBody->tag,name) == 0 )
			break;
		group = group->parent;
		}
	return group;
}

/***************************************************************************
                                fireLabelMethod
    // fireLabelMethod hands back the label after the fire (SEQ 301, 1.2c) -- a null back means the
    // fireLabelMethod action failed ONLY when a label went in; the caller holds that, so one channel keeps one meaning
***************************************************************************/
GroupItem *GroupItem::fireLabelMethod(RuleStuff *stuff, GroupItem *fireLab, char *fireAt)
{
GroupRules 	*ruler = GroupControl::groupController->groupRules;
int 		held = deferredAbove(stuff);
GroupItem 	*fireActor = getProperty("builtinActoR");
	ruler->ruleSTUFF = stuff;
	// collisionProbe this seat stays ABOVE captureSpan, so the capture's own comparator
	// line prints inside the bracket
	::measureFireLabelEntry(this);
	if ( groupBody->flags.tokened )
		captureSpan(fireLab,fireAt);
	::measureFireLabelFork(this,fireLab);
	// askTheActor the action is the rule's builtinActoR, asked at every fire -- no cache to fill or clear (SEQ 205)
	if ( fireActor && fireActor->groupBody->gMethod && fireLab )
		{
		// heldAbove a deferred action waits only if a DEFERRED ANCESTOR will run it; with none above, nobody else ever will
		if ( groupBody->flags.deferred && held )
			{
			fireLab->setMethod(fireActor->groupBody->gMethod);
			fireLab->groupBody->flags.deferred = 1;
			}
		else
		if ( !parseACTION(groupBody->flags.methodType) )
			{
			// replacementReturn IN and OUT are two seats -- one read after the fire
			// cannot tell a replacement from a pass-through
			::measureFireLabelActionIn(this,fireLab);
			 GroupItem *adoptHanded = fireLab; 
			fireLab = fireActor->groupBody->gMethod(fireLab);
			// adoptionSeat what the yield channel received, by kind -- F-122's (b) census as a standing witness
			 ::measureAdoption(this,adoptHanded,fireLab); 
			::measureFireLabelActionOut(this,fireLab);
			}
		}
	// handsBack the label after the fire; the CALLER knows whether one went in, so a null back from a non-null in is the action failing (SEQ 301, 1.2c)
	return fireLab;
}

/***************************************************************************
                                firstComponent
	Returns first component with matching tag. Unlike get() it recurses and descends.
    This should check to make sure it does not search the same field more
    than once or it ends up in an infinite loop. TBD need a searchable Stak
***************************************************************************/
GroupItem *GroupItem::firstComponent(char *name)
{
GroupItem 	*grup = 0;
GroupItem 	*entry = get(name);
	if ( !entry )
		if ( groupBody->groupList )
			while ( entry = next(entry) )
				if ( grup = entry->firstComponent(name) )
					{
					entry = grup;
					break;
					}
	return entry;
}

/***************************************************************************
                                get
	Returns first component with tag == name. The search does not descend.
***************************************************************************/
GroupItem *GroupItem::get(char *name)
{
GroupItem 	*entry = 0;
	if ( name )
		if ( groupBody->groupList )
			{
			if ( groupBody->flags.binType )
				{
				if ( groupBody->groupList->stakked )
					return groupBody->groupList->stakked->getFromStak(name);
				else
				if ( guarded(groupBody->flags.guarding) && !groupBody->guardSet->contains(*name) )
					return 0;
				}
			if ( groupBody->groupList->listLength )
				while ( entry = next(entry) )
					if ( ::compare(entry->groupBody->tag,name) == 0 )
						return entry;
			}
	// termsThenProperties a plain name lookup searches the terms, then the properties (stroke 3)
	return getProperty(name);
}

/*****************************************************************************
                                get
    Return nth component if it exists. Not efficient unless this is stakked.
*****************************************************************************/
GroupItem *GroupItem::get(int offset)
{
GroupItem 	*entry = 0;
int 		i = 0;
	if ( offset && groupBody->groupList )
		{
		if ( groupBody->groupList->stakked )
			return groupBody->groupList->stakked->getFromStak(offset);
		else
		if ( --offset <= groupBody->groupList->listLength )
			{
			entry = groupBody->groupList->firstInList;
			while ( offset > i++ )
				entry = entry->nextInParent;
			}
		return entry;
		}
	return 0;
}

/*****************************************************************************
                                getAttribute
	Get the named attribute. This will return an attribute even if the
	attribute noPrint flag is set.
*****************************************************************************/
GroupItem *GroupItem::getAttribute(char *name)
{
GroupItem 	*block = 0;
	if ( name )
		if ( block = get(name) )
			if ( isAttribute(block->options.affiliation) )
				return block;
	return 0;
}

/*****************************************************************************
                                getBuffer
	Value getters
*****************************************************************************/
Buffer *GroupItem::getBuffer()
{
	if ( isBUFFER(groupBody->flags.data) )
		return groupBody->gBuffer;
	return 0;
}

char GroupItem::getCharacter()
{
char 	*atStart = 0;
char 	*atNext = 0;
	if ( groupBody->flags.data )
		if ( isCHAR(groupBody->flags.data) )
			return groupBody->gCharacter;
		else
		if ( isSTRING(groupBody->flags.data) && groupBody->gCount == 1 )
			atStart = groupBody->gText;
	if ( atStart )
		{
		if ( *atStart != '\\' )
			return *atStart;
		else {
			atNext = atStart + 1;
			switch (*atNext)
				{
				case 'n':
					return '\n';
				case 'r':
					return '\r';
				case 'f':
					return '\f';
				case 't':
					return '\t';
				case '\\':
					return '\\';
				default:
					return *atNext;
				}
			}
		}
	return 0;
}

PLGset *GroupItem::getCharacterSet()
{
	if ( isSET(groupBody->flags.data) )
		return groupBody->gCharacterSet;
	return 0;
}

int GroupItem::getCount()
{
	if ( groupBody->flags.data )
		{
		if ( isCOUNT(groupBody->flags.data) || isTOKEN(groupBody->flags.data) || isCHAR(groupBody->flags.data) || isSTRING(groupBody->flags.data) )
			return groupBody->gCount;
		// roundHalfUp THE site -- every .count read of a double lands here, and it is floor(x+0.5) and NOT
		// roundHalfUp lround, which rounds half AWAY from zero and would send -2.5 to -3
		if ( isNUMBER(groupBody->flags.data) )
			return (int)floor(groupBody->gNumber + 0.5);
		if ( isBUFFER(groupBody->flags.data) )
			return groupBody->gBuffer->length();
		if ( isGROUP(groupBody->flags.data) )
			{
			::fprintf(stderr,"ERROR getCount on %s -- holds a group; say *\n",groupBody->tag);
			return 0;
			}
		}
	return 0;
}

char *GroupItem::getDataType()
{
	// oneTable the kind NAME, from dataName -- the one data->name table; never a copy (Tony, 2026-09-25: was the integer)
	if ( isGROUP(groupBody->flags.data) )
		if ( getGroup() == this )
			return dataName(0);
		else {
			::fprintf(stderr,"ERROR getDataType on %s -- holds a group; say *\n",groupBody->tag);
			return dataName(0);
			}
	return dataName(groupBody->flags.data);
}

/***************************************************************************
                                getFromList
	Returns first component with tag == name. The search does not descend.
    Called from put() because unlike get() it does not search stakked.
***************************************************************************/
GroupItem *GroupItem::getFromList(char *name)
{
GroupItem 	*entry = 0;
	if ( name )
		if ( groupBody->groupList )
			if ( guarded(groupBody->flags.guarding) && !groupBody->guardSet->contains(*name) )
				return 0;
			else
			if ( groupBody->groupList->listLength )
				while ( entry = next(entry) )
					if ( ::compare(entry->groupBody->tag,name) == 0 )
						return entry;
	return 0;
}

/*****************************************************************************
                                getGroup
	Need to test how getMacro works in this case
*****************************************************************************/
GroupItem *GroupItem::getGroup()
{
	if ( isGROUP(groupBody->flags.data) )
		return groupBody->gGroup;
	return 0;
}

PLGitem *GroupItem::getItem()
{
	if ( isITEM(groupBody->flags.data) || "isDate" )
		return groupBody->gItem;
	if ( isGROUP(groupBody->flags.data) )
		{
		::fprintf(stderr,"ERROR getItem on %s -- holds a group; say *\n",groupBody->tag);
		return 0;
		}
	return 0;
}

/***************************************************************************
                                getLabelGroup
	Initializer method for accessing rule results (used in rule actions);
***************************************************************************/
GroupItem *GroupItem::getLabelGroup(char *name)
{
GroupItem 	*block = get(name);
	while ( block && isGROUP(block->groupBody->flags.data) && !isMethod(block->groupBody->flags.instructType) && !block->groupBody->flags.isRule )
		block = block->getGroup();
	return block;
}

/*****************************************************************************
                                getMember
	Return the member matching the tag passed in.
*****************************************************************************/
GroupItem *GroupItem::getMember(char *name)
{
	if ( name && groupBody->flags.hasMembers )
		{
		GroupItem 	*block = get(name);
		if ( block && isMember(block->options.affiliation) )
			return block;
		}
	return 0;
}

double GroupItem::getNumber()
{
	if ( groupBody->flags.data )
		{
		if ( isNUMBER(groupBody->flags.data) )
			return groupBody->gNumber;
		if ( isCOUNT(groupBody->flags.data) )
			return (double)groupBody->gCount;
		// countAsNumber a STRING or TOKEN read as a number is its count, its text length (SEQ 347 R3)
		if ( isSTRING(groupBody->flags.data) || isTOKEN(groupBody->flags.data) )
			return (double)groupBody->gCount;
		if ( isGROUP(groupBody->flags.data) )
			{
			::fprintf(stderr,"ERROR getNumber on %s -- holds a group; say *\n",groupBody->tag);
			return 0;
			}
		}
	return 0;
}

NSObject *GroupItem::getObject()
{
	if ( isOBJECT(groupBody->flags.data) )
		return groupBody->gObject;
	if ( isGROUP(groupBody->flags.data) )
		{
		::fprintf(stderr,"ERROR getObject on %s -- holds a group; say *\n",groupBody->tag);
		return 0;
		}
	return 0;
}

void *GroupItem::getPointer()
{
	if ( groupBody->flags.isPointer )
		return groupBody->gPointer;
	return 0;
}

// getProperty a name lookup on the property list only -- the artifact accessors ask here and nowhere else (stroke 3)
GroupItem *GroupItem::getProperty(char *name)
{
GroupItem 	*entry = 0;
	if ( !name || !groupBody->propertyList )
		return 0;
	entry = groupBody->propertyList->firstInList;
	while ( entry )
		{
		if ( ::compare(entry->groupBody->tag,name) == 0 )
			return entry;
		entry = entry->nextInParent;
		}
	return 0;
}

/*******************************************************************************
                                getRStuff
    // getRStuff a PURE getter -- it does not construct, and no miss-complaint belongs
    // in this seat: every caller is asking whether there is one
*******************************************************************************/
RuleStuff *GroupItem::getRStuff()
{
	return rStuff;
}

Stak *GroupItem::getStak()
{
	if ( isSTAK(groupBody->flags.data) )
		return groupBody->gStak;
	return 0;
}

/*******************************************************************************
                                getStuff
	Returns rStuff -- every call of a rule shares it; the in-process copy retired with stroke 1.2g
*******************************************************************************/
RuleStuff *GroupItem::getStuff(RuleStuff *pStuff)
{
	// lazyMaterialisation it asks ensureRStuff BY NAME -- a node arriving with no rStuff is the parser's design,
	// lazyMaterialisation not a mis-use to be repaired
RuleStuff *stuff = ensureRStuff();
char *why = 0;
	// borrowedRefuses a label holding its rule's rStuff is the one lawful borrow and never parses through here -- refuse by name, never mint (SEQ 248)
	if ( labelOf && stuff == labelOf->getRStuff() )
		{
		why = ::concat(2,"getStuff: a label holding its rule's rStuff reached the parse; its rule is ",labelOf->groupBody->tag);
		::refuse(this,why);
		return stuff;
		}
	// sharedStuff no re-entry copy: per-call state lives on the activation since 1.2a-1.2f, and the copy only discarded actionMethod's lazy install, the same value the outer call installs (SEQ 307 R2)
	if ( !stuff->followed )
		stuff->getWhatFollows(this);
	return stuff;
}

/*****************************************************************************
                                getText
	getText does what it can to return the contents of this group as text.
    Note: if has text but is not a string, text is ignored.
*****************************************************************************/
char *GroupItem::getText()
{
char 	*junkText = 0;
	if ( isTOKEN(groupBody->flags.data) )
		{
		junkText = (char*)::malloc(groupBody->gCount + 1);
		::strncpy(junkText,groupBody->gText,groupBody->gCount);
		*(junkText + groupBody->gCount) = 0;
		}
	else
	if ( groupBody->flags.data && !groupBody->flags.binType )
		switch (groupBody->flags.data)
			{
			case 13:
				if ( groupBody->gText )
					junkText = groupBody->gText;
				else	groupBody->flags.data = 0;
				break;
			case 5:
			case 9:
				junkText = (char*)::malloc(20);
				if ( isCOUNT(groupBody->flags.data) )
					::sprintf(junkText,"%d",groupBody->gCount);
				else
				if ( isNUMBER(groupBody->flags.data) )
					::sprintf(junkText,"%g",groupBody->gNumber);
				if ( groupBody->flags.isPercent )
					::strcat(junkText,"%");
				// printDoesNotFollow print reads the TAG of a held field and never follows
				// gGroup -- cyclic chains are legal data, so no overflow guard belongs here
				break;
			case 6:
				if ( groupBody->gGroup )
					junkText = groupBody->gGroup->groupBody->tag;
				break;
			case 3:
				junkText = groupBody->gCharacterSet->name;
				break;
			case 4:
				junkText = groupBody->gBuffer->toString();
				break;
			case 7:
				junkText = groupBody->gItem->toString();
				break;
			case 2:
				junkText = (char*)::malloc(2);
				*junkText = groupBody->gCharacter;
				*(junkText + 1) = 0;
				break;
			default:
				junkText = ::concat(2,groupBody->tag,"data type has no toString() method");
			}
	else
	if ( groupBody->tag )
		junkText = groupBody->tag;
	return junkText;
}

void GroupItem::giveListeners(GroupItem *list)
{
	if ( !list )
		return;
	addAttribute(list);
	groupBody->flags.hasListeners = 1;
	updateListeners();
}

/***************************************************************************
                                instanceRule
    The rule this node is an instance of: its ruleOf when that is a REGISTERED
    entry, else the node itself. An inline definition's ruleOf is the parse-time
    node it was copied from, which is not a rule, so a registry test and not
    isRule decides -- isRule lives on the shared body and reads the same on both.
    The test is the holder's REGISTRY FLAG, not "its parent is the registries list":
    a registry referenced as a term (Token's Utilities) is a copy whose parent is
    the bin, and its entries are parented to it (stroke 4.3, recon 21).
***************************************************************************/
GroupItem *GroupItem::instanceRule()
{
GroupItem 	*holder = 0;
	if ( ruleOf )
		holder = ruleOf->parent;
	if ( holder && isREGISTRY(holder->groupBody->flags.binType) )
		return ruleOf;
	return this;
}

/***************************************************************************
                                isRuleTerm
    // ruleTermDual the instance's "I take part as a rule term", else the rule's own isRule -- the union today's body flag held (stroke 2)
***************************************************************************/
int GroupItem::isRuleTerm()
{
	if ( getRStuff() && getRStuff()->ruleTerm )
		return 1;
	return groupBody->flags.isRule;
}

/***************************************************************************
                                isUnGuarded
    // instanceThenRule the modifier fact on this instance, else the rule's own guard state
***************************************************************************/
int GroupItem::isUnGuarded()
{
	if ( getRStuff() && getRStuff()->modUnGuarded )
		return 1;
	return unGuarded(groupBody->flags.guarding);
}

/***************************************************************************
                                makeRegistry
    Makes the group passed in a registry
***************************************************************************/
void GroupItem::makeRegistry()
{
	if ( groupBody->groupList && groupBody->groupList->listLength && !sortAscending(groupBody->flags.isSorted) )
		::fprintf(stderr,"ERROR makeRegistry: %s has unsorted list\n",groupBody->tag);
	else
	if ( !GroupControl::groupController->groupRules->registries->get(groupBody->tag) )
		{
		/*******************************************************************
		Set the registry. Note: stakked is not set here, it is set
		after the registry is filled using the define command (if there
		are more than 10 members defined).
		*******************************************************************/
		groupBody->flags.binType = 4;
		groupBody->flags.isSorted = 1;
		if ( groupBody->groupList && groupBody->groupList->listLength )
			{
			GroupItem 	*grup = 0;
			groupBody->guardSet = new PLGset();
			while ( grup = next(grup) )
				groupBody->guardSet->set(*grup->groupBody->tag);
			groupBody->flags.guarding = 1;
			}
		// homeInRegistries the registry's home is the node registries holds, as getRegistry's is: entries are parented to it, so every registry's entries sit under registries (Tony, 2026-11-22, SEQ 744). Before, a registry made by the registry command kept the parse's own node as home
		GroupItem *home = GroupControl::groupController->groupRules->registries->addMember(this);
		groupBody->registry = home;
		}
	else	::fprintf(stderr,"%s is already a registry\n",groupBody->tag);
}

/*****************************************************************************
                                matches
    Returns true if this data matches data of the group passed in.
*****************************************************************************/
int GroupItem::matches(GroupItem *arg)
{
char 	*thisString = groupBody->flags.data ? getText() : groupBody->tag;
char 	*argString = arg->groupBody->flags.data ? arg->getText() : arg->groupBody->tag;
	if ( groupBody->flags.data && groupBody->flags.data == arg->groupBody->flags.data )
		switch (groupBody->flags.data)
			{
			case 5:
				return groupBody->gCount == arg->groupBody->gCount;
			case 9:
				return groupBody->gNumber == arg->groupBody->gNumber;
			case 7:
				return getItem()->compare(arg->getItem()) == 0;
			default:
				return ::compare(thisString,argString) == 0;
			}
	return ::compare(thisString,argString) == 0;
}

/*****************************************************************************
                                matches
	Check to see if this matches the string passed in. If this has text
    it matches with the text, otherwise it matches the tag (registry matches
    are always against the tag). If this matches, returns the matching text
    and advances the stream pointer passed in.
*****************************************************************************/
char *GroupItem::matches(char *&atString)
{
char 	*atText = getText();
char 	*matchText = atString;
char 	*atStart = atText;
	while ( *atText )
		if ( *atText == *atString )
			{
			atText++;
			atString++;
			}
		else	break;
	if ( !*atText )
		return atStart;
	atString = matchText;
	return 0;
}

/***************************************************************************
                                merge
	Merge group into this item. Does not add matching attributes.
***************************************************************************/
void GroupItem::merge(GroupItem *group)
{
	if ( group && group->groupBody->groupList->listLength )
		{
		if ( group->groupBody->flags.hasAttributes )
			mergeAttributes(group,0);
		if ( group->groupBody->flags.hasMembers )
			{
			GroupItem 	*item = 0;
			groupBody->flags.isSingleton = 0;
			groupBody->flags.hasMembers = 1;
			while ( item = group->nextMember(item) )
				addMember(item);
			}
		}
}

/***************************************************************************
                                mergeAttributes
	Merge attributes from the group passed in into this item. Does not add
    matching attributes.
***************************************************************************/
void GroupItem::mergeAttributes(GroupItem *group, int mergeFlag)
{
GroupItem 	*existing = 0;
GroupItem 	*replacement = 0;
GroupItem 	*item = 0;
	while ( item = group->nextAttribute(item) )
		{
		existing = getAttribute(item->groupBody->tag);
		if ( !existing || (mergeFlag && existing != item) )
			{
			/***************************************************************
			The following only happens if item is supposed to override
			an existing copy (based on the mergeFlag passed in)
			***************************************************************/
			if ( existing )
				existing->remove();
			/***************************************************************
			Note: if the attribute to be merged has its own attributes
			or members, the attributes and members are merged but not
			the attribute itself
			***************************************************************/
			if ( item->groupBody->flags.mergeOn && item->groupBody->groupList->listLength )
				{
				merge(item);
				continue;
				}
			if ( !item->groupBody->flags.data )
				{
				if ( replacement = GroupControl::groupController->locate(item->groupBody->tag) )
					{
					if ( replacement->groupBody->flags.mergeOn && replacement->groupBody->groupList->listLength )
						{
						merge(replacement);
						continue;
						}
					}
				addAttribute(item);
				continue;
				}
			else	addAttribute(item);
			}
		}
}

/***************************************************************************
                                next
	Iterates thru attributes and members. The group passed in is taken as
    the last item iterated. If it is null, the first entry found is returned.
***************************************************************************/
GroupItem *GroupItem::next(GroupItem *current)
{
	while ( current = nextGroup(current) )
		if ( GroupControl::groupController->groupRules->ignoreNoPrint && current->groupBody->flags.noPrint )
			continue;
		else	break;
	return current;
}

/***************************************************************************
                                nextAttribute
	Iterates thru attributes. The group passed in is taken as the last item
	iterated. If it is null, the first attribute found is returned.
***************************************************************************/
GroupItem *GroupItem::nextAttribute(GroupItem *current)
{
	while ( current = nextGroup(current) )
		if ( isAttribute(current->options.affiliation) )
			break;
	return current;
}

/***************************************************************************
                                nextGroup
    Return the group following the group passed in. If a null group is
    passed in, returns the first group;
***************************************************************************/
GroupItem *GroupItem::nextGroup(GroupItem *grup)
{
	if ( groupBody->groupList )
		if ( grup )
			return grup->nextInParent;
		else	return groupBody->groupList->firstInList;
	else	::fprintf(stderr,"nextGroup: ERROR %s does not contain a list\n",groupBody->tag);
	return 0;
}

/***************************************************************************
                                nextMember
	Iterates thru members. The group passed in is taken as the last member
	iterated thru. If it is null, the first member found is returned.
***************************************************************************/
GroupItem *GroupItem::nextMember(GroupItem *current)
{
	while ( current = nextGroup(current) )
		if ( isMember(current->options.affiliation) )
			break;
	return current;
}

// nextProperty walks the property list: null starts it, null ends it
GroupItem *GroupItem::nextProperty(GroupItem *entry)
{
	if ( entry )
		return entry->nextInParent;
	if ( groupBody->propertyList )
		return groupBody->propertyList->firstInList;
	return 0;
}

/***************************************************************************
                                parse
    Treat this field as a rule and match it against the input stream.
***************************************************************************/
GroupItem *GroupItem::parse(RuleStuff *pStuff, int guardPassed, GroupItem *into)
{
GroupRules 			*ruler = GroupControl::groupController->groupRules;
ParseActivation 	oldActive;
RuleStuff 			*ruleStuff = getStuff(pStuff);
int 				leafDone = 0;
int 				repeatCount = 0;
int 				callOK = 0;
char 				*callHere = 0;
char 				*ownPoint = 0;
	// oldRoadPush this call's record on the activation list, after getStuff and before anything that recurses; one pop, before the single return (stroke 5.5a)
	oldActive.instance = this;
	oldActive.isFloor = 0;
	oldActive.compileOwner = 0;
	oldActive.label = 0;
	oldActive.prev = ruler->gParseActive;
	oldActive.failPoint = 0;
	ruler->gParseActive = &oldActive;
	// activeNotSubject the record takes GroupRules' scope, so re-mention ruler then ruleStuff or ruler's bare names bind to oldActive (bear-trap #58)
	// bindReadSeamProbe
	while ( !leafDone && repeatCount < ruleStuff->maxRepeat )
		{
continueHere:
		// guardVerdict checkInput RETURNS the guard's verdict and stores none; a rule with no test below succeeds on it alone (1.2d, SEQ 302)
		// callHereLocal this call's start mark is a local, handed to checkInput, the fire and the failure rewind (1.2e, SEQ 303)
		callHere = ruleStuff->inputAt();
		// topUnknownFirst a statement at the top level that starts with an unknown name refuses here, before its match (ruleActions topUnknown, SEQ 891); the first letter keeps every other rule's parse at one compare
		 if ( *groupBody->tag == 'S' || *groupBody->tag == 'T' ) callHere = ::topUnknown(this,callHere); 
		callOK = ruleStuff->checkInput(this,guardPassed,callHere);
		// ownRecord this call's label is minted into its own record -- RuleStuff.label retired in 1.2f (SEQ 306)
		if ( callOK )
			oldActive.label = ruleStuff->mintLabel(this);
		if ( !callOK )
			goto matchFailed;
		// guardHandoff testOptions' passed guard is an ARGUMENT, spent by the first checkInput that reaches it -- one that fails before the guard (end of input) keeps it for the retry, as the rStuff flag did (stroke 1.1 site 1)
		guardPassed = 0;
		/*******************************************************************
		Run the matches that determine if this rule succeeds
		//runParseMatches
		*******************************************************************/
		// instanceFirst the reference's own { } before the rule's test, as runLeafParse does for parseMethod (stroke 1.4)
		if ( isRuleTerm() && groupBody->flags.hasMembers && !groupBody->flags.data )
			callOK = ::testOptions(ruleStuff,this);
		else
		if ( ruleStuff->overTo || this->groupBody->gTestMatch || ruleStuff->onGroup || groupBody->flags.hasAttributes )
			{
			if ( ruleStuff->overTo )
				callOK = ::testUpTo(this);
			else
			if ( this->groupBody->gTestMatch )
				callOK = this->groupBody->gTestMatch(this);
			// leafDone the leaf hands its result back by RETURN; a self-repeating leaf has done the whole repetition, so its success ends the loop (stroke 1.1 site 3)
			if ( callOK && !ruleStuff->overTo && (this->groupBody->gTestMatch == ::testAny || this->groupBody->gTestMatch == ::testCharacter || this->groupBody->gTestMatch == ::testSet) )
				leafDone = 1;
			// heldDelimiter an upTo's held group IS its delimiter, already read by testUpTo -- parsing it again ate the delimiter, or failed past it (upToSetDelimiter)
			if ( !parseACTION(groupBody->flags.methodType) )
				{
				if ( callOK && ruleStuff->onGroup && !ruleStuff->overTo && !ruleStuff->onGroup->parse(ruleStuff,0,0) )
					callOK = 0;
				if ( callOK && groupBody->flags.hasAttributes )
					callOK = ::testAttributes(ruleStuff,this);
				}
			}
		if ( !callOK )
			goto matchFailed;
		/*******************************************************************
		Success. Fire label method if there is one.
		*******************************************************************/
beforeAction:
		ownPoint = 0;
		// oldRoadWriteBack the old road's label is its own record's (1.2f) and its verdict the local callOK (1.2d) -- a null back from a non-null label is the action failing, as before (SEQ 301)
		 { GroupItem *firedLab = this->fireLabelMethod(ruleStuff, oldActive.label, callHere); if ( oldActive.label && !firedLab ) callOK = 0; oldActive.label = firedLab; } 
		// oldFireFlag the flag this activation reads next -- a nested new-road drive used to overwrite it (F-121)
		 ::measureOldFireFlag(this,callOK); 
		if ( callOK )
			{
			repeatCount++;
			attachLabel(ruleStuff,pStuff,1,into,oldActive.label);
			}
		else	break;
		}
	if ( repeatCount >= ruleStuff->maxRepeat && ruleStuff->maxRepeat > 1 )
		::reportRepeatLimit(this,repeatCount,ruleStuff->maxRepeat);
matchFailed:
	if ( !callOK )
		{
		if ( !callOK && repeatCount >= ruleStuff->min )
			callOK = 1;
debugHere:
		if ( !*ruler->atRuleMark && ruler->inputDiverted )
			{
			// inputFloor a drive's own message is below the floor -- an end-of-message failure fails THERE and never pops out into the sender (0 outside a drive, so nothing else changes)
			while ( ruler->inputDiverted && !*ruler->atRuleMark && ruler->inputSTAK->length > ruler->inputFloor )
				{
				ruler->lastIndent = 0;
				ruler->popInput();
				}
			if ( callOK && *ruler->atRuleMark )
				goto continueHere;
			}
		if ( !callOK )
			{
			// ownPointHanded this call's own failure point, handed to aCTionFailed below -- a notifyFail rule reports where IT failed (SEQ 187 R1)
			ownPoint = ruler->atRuleMark;
			// rootFailPoint the ROOT's own failure point goes on the floor below it -- a call whose record sits on a floor is the root (SEQ 292, SEQ 186 R2)
			if ( oldActive.prev && oldActive.prev->isFloor )
				oldActive.prev->failPoint = ruler->atRuleMark;
			ruler->atRuleMark = callHere;
			oldActive.label = 0;
			}
		}
generatedExit:
	// nodeInHand this, never RuleStuff.owner -- getStuff makes them one node (stroke 5.2)
	if ( !callOK && ruleStuff->notifyFail )
		::aCTionFailed(this,ownPoint);
	if ( callOK && !oldActive.label )
		oldActive.label = ruler->labelNO;
	ruler->gParseActive = oldActive.prev;
	// returnSeat what this call hands back -- a standing callout (SEQ 306 R0)
	 ::measureParseReturn(this,oldActive.label); 
	return oldActive.label;
}

/***************************************************************************
                                parseBlocK
    // parseBlocK the compiled GENERATED PARSE, wherever it lives -- see parseHolder
***************************************************************************/
GroupItem *GroupItem::parseBlocK()
{
GroupItem 	*holder = parseHolder();
	return holder->getProperty("BlocK");
}

/***************************************************************************
                                parseBody
    // parseBody the generated parse's SOURCE, wherever it lives -- see parseHolder
***************************************************************************/
GroupItem *GroupItem::parseBody()
{
GroupItem 	*holder = parseHolder();
	return holder->getProperty("CodE");
}

/***************************************************************************
                                parseHolder
    // parseHolder actionHolder's twin for the PARSE side. TWO CARRIERS, TWO ACCESSORS, never one
    // parseHolder resolver with a priority -- a rule can carry an action AND a generated parse, and
    // parseHolder a single answer to "where is the body" would have to mean two things at once
***************************************************************************/
GroupItem *GroupItem::parseHolder()
{
GroupItem 	*carrier = getProperty("builtinParseR");
	if ( carrier && carrier->getProperty("CodE") )
		return carrier;
	return this;
}

/***************************************************************************
                                placeBeforeMembers
    Move the attribute just added, which addGroup put last, to sit before
    the first member. Does nothing when there is no member, when the entry
    is not the last in this list, or when the list is stacked.
***************************************************************************/
void GroupItem::placeBeforeMembers(GroupItem *grup)
{
GroupItem 	*member = 0;
GroupItem 	*before = 0;
	if ( !grup || this->groupBody->groupList->lastInList != grup || this->groupBody->groupList->stakked )
		return;
	member = this->nextMember(0);
	before = grup->priorInParent;
	if ( !member || member == grup || !before )
		return;
	before->nextInParent = 0;
	this->groupBody->groupList->lastInList = before;
	grup->priorInParent = 0;
	grup->nextInParent = 0;
	member->prepend(grup);
}

/***************************************************************************
                                pop
    Pop treats the list as a stack and pops off the last item.
***************************************************************************/
GroupItem *GroupItem::pop()
{
GroupItem 	*stuff = 0;
	if ( groupBody->groupList && groupBody->groupList->listLength )
		{
		stuff = groupBody->groupList->lastInList;
		if ( groupBody->groupList->lastInList = stuff->priorInParent )
			groupBody->groupList->lastInList->nextInParent = 0;
		stuff->parent = 0;
		stuff->priorInParent = 0;
		groupBody->groupList->listLength--;
		if ( !groupBody->groupList->listLength )
			groupBody->groupList = 0;
		}
	return stuff;
}

/*****************************************************************************
                                prepend
	Insert the group passed in before this one. Does not update listLength
    or parent (in case called from addHash).
*****************************************************************************/
void GroupItem::prepend(GroupItem *grup)
{
	grup->priorInParent = priorInParent;
	grup->nextInParent = this;
	if ( priorInParent )
		priorInParent->nextInParent = grup;
	else
	if ( parent )
		parent->groupBody->groupList->firstInList = grup;
	priorInParent = grup;
}

/***************************************************************************
                                prior
    Return the group preceeding the group passed in. If a null group is
    passed in, returns the last group;
***************************************************************************/
GroupItem *GroupItem::prior(GroupItem *grup)
{
	if ( groupBody->groupList )
		if ( grup )
			return grup->priorInParent;
		else	return groupBody->groupList->lastInList;
	else	::fprintf(stderr,"nextGroup: ERROR %s does not contain a list\n",groupBody->tag);
	return 0;
}

/*****************************************************************************
                                push
	Add to list. Does not care about duplicates. If sorted sorts in ascending
    order. next and prior methods flip if sort is descending.
*****************************************************************************/
GroupItem *GroupItem::push(GroupItem *grup)
{
int 		comparison = 0;
GroupItem 	*entry = 0;
	if ( !groupBody->groupList )
		groupBody->groupList = new GroupList(this);
	entry = groupBody->groupList->firstInList;
	if ( !grup )
		{
		::fprintf(stderr,"GroupBody add: tried to add a null entry\n");
		return grup;
		}
	if ( groupBody->flags.isSorted )
		{
		while ( entry )
			{
			comparison = ::compare(grup->groupBody->tag,entry->groupBody->tag);
			if ( comparison > 0 )
				if ( entry = entry->nextInParent )
					continue;
				else	goto appendLink;
			else
			if ( comparison == 0 )
				goto appendLink;
			else	goto insertLink;
			}
		}
	else {
		if ( groupBody->groupList->lastInList )
			groupBody->groupList->lastInList->append(grup);
		else	groupBody->groupList->firstInList = grup;
		groupBody->groupList->lastInList = grup;
		goto finishAdd;
		}
appendLink:
	if ( entry )
		entry->append(grup);
	else
	if ( groupBody->groupList->lastInList )
		{
		groupBody->groupList->lastInList->append(grup);
		groupBody->groupList->lastInList = grup;
		}
	else {
		groupBody->groupList->firstInList = groupBody->groupList->lastInList = grup;
		grup->nextInParent = 0;
		grup->priorInParent = 0;
		}
	goto finishAdd;
insertLink:
	if ( entry )
		entry->prepend(grup);
	else
	if ( groupBody->groupList->firstInList )
		groupBody->groupList->firstInList->prepend(grup);
	else {
		groupBody->groupList->firstInList = groupBody->groupList->lastInList = grup;
		grup->nextInParent = 0;
		grup->priorInParent = 0;
		}
finishAdd:
	groupBody->groupList->listLength++;
	return grup;
}

/*****************************************************************************
                                put
	Adds an entry unless it already exists. No duplicates
*****************************************************************************/
void GroupItem::put(GroupItem *grup)
{
	if ( !getFromList(grup->groupBody->tag) )
		push(grup);
}

/*****************************************************************************
                                remove
	Remove this group from its parent list and return it.
*****************************************************************************/
GroupItem *GroupItem::remove()
{
	// propertiesFirst a property is unlinked from its owner's property list, never its term list (stroke 3)
	if ( parent && parent->removeProperty(this) )
		return this;
	if ( parent && parent->groupBody->groupList )
		{
		GroupItem 	*grup = 0;
		if ( parent->groupBody->groupList->listLength )
			parent->groupBody->groupList->listLength--;
		if ( !parent->groupBody->groupList->listLength )
			parent->clearList();
		else {
			if ( priorInParent )
				priorInParent->nextInParent = nextInParent;
			else	parent->groupBody->groupList->firstInList = nextInParent;
			if ( nextInParent )
				nextInParent->priorInParent = priorInParent;
			else	parent->groupBody->groupList->lastInList = priorInParent;
			nextInParent = priorInParent = 0;
			if ( isAttribute(options.affiliation) )
				{
				grup = parent->nextAttribute(grup);
				if ( !grup )
					parent->groupBody->flags.hasAttributes = 0;
				}
			else
			if ( isMember(options.affiliation) )
				{
				grup = parent->nextMember(grup);
				if ( !grup )
					parent->groupBody->flags.hasMembers = 0;
				}
			if ( parent->groupBody->groupList->stakked )
				parent->groupBody->flags.altered = 1;
			parent = 0;
			}
		}
	return this;
}

/*****************************************************************************
                                remove
	Remove named group from this list, if there is a matching group on the list.
    Returns the removed group.
*****************************************************************************/
GroupItem *GroupItem::remove(char *name)
{
GroupItem 	*group = getFromList(name);
	if ( group )
		group->remove();
	return group;
}

// removeProperty unlinks grup when it is on this node's property list; answers whether it was
int GroupItem::removeProperty(GroupItem *grup)
{
GroupItem 	*entry = 0;
	if ( !grup || !groupBody->propertyList )
		return 0;
	entry = groupBody->propertyList->firstInList;
	while ( entry && entry != grup )
		entry = entry->nextInParent;
	if ( !entry )
		return 0;
	if ( grup->priorInParent )
		grup->priorInParent->nextInParent = grup->nextInParent;
	else	groupBody->propertyList->firstInList = grup->nextInParent;
	if ( grup->nextInParent )
		grup->nextInParent->priorInParent = grup->priorInParent;
	else	groupBody->propertyList->lastInList = grup->priorInParent;
	grup->nextInParent = 0;
	grup->priorInParent = 0;
	grup->parent = 0;
	groupBody->propertyList->listLength = groupBody->propertyList->listLength - 1;
	return 1;
}

/*****************************************************************************
                                replace
	If this contains an entry matching the tag of the argument passed in, replace
    the entry with the argument. If no matching entry, insert the argument.
*****************************************************************************/
GroupItem *GroupItem::replace(GroupItem *argument)
{
GroupItem 	*grup = getFromList(argument->groupBody->tag);
	if ( grup )
		grup->remove();
	if ( isAttribute(argument->options.affiliation) )
		argument = addAttribute(argument);
	else	argument = addMember(argument);
	return argument;
}

/***************************************************************************
                                resolvedTag
    Returns the right tag in case of loadByValue groups
***************************************************************************/
char *GroupItem::resolvedTag()
{
	if ( isAttribute(options.affiliation) && groupBody->registry && groupBody->registry->getAttribute("loadByValue") )
		return groupBody->registry->groupBody->tag;
	return groupBody->tag;
}

/***************************************************************************
                                runNotified
    called by updateListeners() to handle listener notifications.
***************************************************************************/
GroupItem *GroupItem::runNotified(GroupItem *notified)
{
	if ( notified->groupBody->gMethod )
		notified->groupBody->gMethod(notified);
	else
	if ( notified->groupBody->flags.actionType )
		::processAction(notified);
	else	notified->copyData(this);
	return this;
}

/*******************************************************************************
                                setActions
    setActions adds builtinActoR to contain rule action method. It is not
    a setter. Every reader of a rule's action asks builtinActoR (SEQ 205).
*******************************************************************************/
void GroupItem::setActions()
{
	// actorIsAProperty the actor lives on the property list, so a later definition's terms can never land behind it (stroke 3; 3a's reorder retired with it)
	if ( getProperty("builtinActoR") )
		return;
	if ( isCoded(groupBody->flags.actionType) )
		{
		setMethod(::processAction);
		// markThenAdd noPrint before the attach, as the two arms below -- addAttribute reads it to decide hasTraits (fixIts F-58)
		GroupItem *builtinActoR = new GroupItem("builtinActoR");
		builtinActoR->groupBody->flags.noPrint = 1;
		builtinActoR->setMethod(::processAction);
		addProperty(builtinActoR);
		// bodyMoves CodE IS THE ACTION'S SLOT, so it leaves the rule -- a rule that keeps it
		// bodyMoves carries two bodies under one name, which is what the parse generator collides with
		GroupItem *actionCodE = getProperty("CodE");
		if ( actionCodE )
			{
			actionCodE->parent = this;
			actionCodE->remove();
			builtinActoR->addProperty(actionCodE);
			}
		}
	else
	if ( !isMethod(groupBody->flags.instructType) )
		{
		char 	*methodName = ::concat(2,"aCTion",groupBody->tag);
		void 	*methodAddress = 0;
		// exprAccum  ExpressioN's actor is the accumulator's interpretXPaccum, always -- the old road retired, 2026-10-13 (SEQ 353)
		
		if ( !strcmp(groupBody->tag,"ExpressioN") ) {
		free(methodName);
		methodName = strdup("interpretXPaccum"); }
		
		if ( methodAddress = ::dlsym(RTLD_SELF,methodName) )
			{
			// markThenAdd noPrint is set BEFORE the node is attached, because addAttribute reads it at the instant of adding to decide hasTraits -- marking after is always too late (fixIts F-58)   GroupItem.setActions.markThenAdd
			GroupItem *builtinActoR = new GroupItem("builtinActoR");
			builtinActoR->groupBody->flags.noPrint = 1;
			builtinActoR->setMethod((GroupItem*(*)(GroupItem*))methodAddress);
			addProperty(builtinActoR);
			}
		::free(methodName);
		if ( groupBody->gMethod )
			groupBody->flags.methodType = 1;
		}
	else
	if ( groupBody->gMethod )
		{
		// registeredActor a ruleMethod= registration has ALREADY set gMethod, so the dlsym arm is skipped and NOTHING publishes the actor   GroupItem.setActions.registeredActor
		void *actorAddress = (void*)groupBody->gMethod;
		// markThenAdd as the dlsym arm above -- noPrint before the attach, never after (fixIts F-58)
		GroupItem *builtinActoR = new GroupItem("builtinActoR");
		builtinActoR->groupBody->flags.noPrint = 1;
		builtinActoR->setMethod((GroupItem*(*)(GroupItem*))actorAddress);
		addProperty(builtinActoR);
		}
}

/*****************************************************************************
                                setBuffer
	Value setters
*****************************************************************************/
void GroupItem::setBuffer(Buffer *b)
{
	groupBody->gBuffer = b;
	if ( b )
		groupBody->flags.data = 4;
	else	groupBody->flags.data = 0;
	groupBody->flags.isInitialized = 1;
	if ( groupBody->flags.hasListeners )
		updateListeners();
}

void GroupItem::setCharacter(char c)
{
	groupBody->gCharacter = c;
	if ( c )
		groupBody->flags.data = 2;
	else	groupBody->flags.data = 0;
	groupBody->flags.isInitialized = 1;
	if ( groupBody->flags.hasListeners )
		updateListeners();
}

void GroupItem::setCharacterSet(PLGset *set)
{
	groupBody->gCharacterSet = set;
	if ( set )
		groupBody->flags.data = 3;
	else	groupBody->flags.data = 0;
	groupBody->flags.isInitialized = 1;
	if ( groupBody->flags.hasListeners )
		updateListeners();
}

/*****************************************************************************
                                setContent
	setContent is not a setter. It updates data.
*****************************************************************************/
void GroupItem::setContent(GroupItem *item)
{
GroupItem 	*listeners = 0;
int 		listening = 0;
int 		carried = 0;
	if ( item )
		{
		if ( item->groupBody->groupList )
			if ( item->groupBody->groupList->listLength > 1 || !item->getAttribute("notifyLIST") )
				carried = 1;
		if ( groupBody != item->groupBody )
			if ( !item->contents() )
				{
				// emptyEmpties = from a field with no value and no members empties the receiver's list, listeners kept and told once (Tony, 2026-12-17, the silent ones, ruling 5)
				if ( groupBody->groupList )
					{
					if ( groupBody->flags.hasListeners )
						{
						listening = 1;
						listeners = takeListeners();
						}
					clearList();
					}
				setText(item->groupBody->tag);
				if ( listening )
					giveListeners(listeners);
				}
			else {
				// listenersStay a field that is listened to and takes a whole list (a frame's four values in one write) keeps its listener list, which the list copy would replace, and tells its listeners once, after everything has arrived (Tony, 2026-11-12, stroke 4)
				if ( carried && groupBody->flags.hasListeners )
					{
					listening = 1;
					listeners = takeListeners();
					}
				if ( carried )
					copyListFrom(item);
				if ( isGROUP(item->groupBody->flags.data) )
					setGroup(item->groupBody->gGroup);
				else
				if ( isBUFFER(item->groupBody->flags.data) )
					setText(item->getText());
				else
				if ( item->groupBody->flags.data )
					copyData(item);
				if ( listening )
					giveListeners(listeners);
				}
		else	::fprintf(stderr,"setContent: tried to set group to itself %s\n",groupBody->tag);
		}
	else	clearData();
}

void GroupItem::setCount(int i)
{
	groupBody->flags.data = 5;
	groupBody->gCount = i;
	if ( groupBody->flags.hasListeners )
		updateListeners();
	groupBody->flags.isInitialized = 1;
}

/***************************************************************************
                                setDebug
	Debug every component below this one.
***************************************************************************/
void GroupItem::setDebug(GroupItem *guardFlag)
{
GroupItem 	*grup = 0;
int 		debugStatus = groupBody->flags.debugged;
	while ( grup = next(grup) )
		{
		if ( grup->groupBody->flags.noPrint )
			continue;
		if ( grup->groupBody->flags.debugged == debugStatus )
			continue;
		if ( guardFlag )
			grup->groupBody->flags.debugGuard = !grup->groupBody->flags.debugGuard;
		grup->groupBody->flags.debugged = !grup->groupBody->flags.debugged;
		}
}

void GroupItem::setGroup(GroupItem *g)
{
	if ( !g )
		{
		groupBody->gGroup = 0;
		groupBody->flags.data = 0;
		}
	else {
		// selfAdd the self-add guard is RETIRED -- a one-element cycle is legal data and nothing follows
		// selfAdd gGroup transitively
		// setGroup NEVER copies; embedRule() owns the one legitimate copy   GroupItem.setGroup
		groupBody->gGroup = g;
		groupBody->flags.isInitialized = 1;
		groupBody->flags.data = 6;
		if ( groupBody->flags.hasListeners )
			updateListeners();
		}
}

void GroupItem::setItem(PLGitem *i)
{
	groupBody->gItem = i;
	if ( i )
		groupBody->flags.data = 7;
	else	groupBody->flags.data = 0;
	groupBody->flags.isInitialized = 1;
	if ( groupBody->flags.hasListeners )
		updateListeners();
}

void GroupItem::setJitEmitter(void *m)
{
	// noFlagSet it sets NO flag deliberately -- presence of the slot IS the gate, and the emitter rides
	// noFlagSet alongside the interpreter binding rather than replacing it
	 groupBody->gJitEmitter = (GroupItem*(*)(GroupItem*,GroupItem*))m; 
}

/***************************************************************************
                                setMethod
    // setMethod SYMMETRIC, and the sole maintainer of isMethod -- a raw gMethod write anywhere else
    // setMethod desynchronises the shape fact by construction
***************************************************************************/
void GroupItem::setMethod(GroupItem *(*m)(GroupItem *))
{
	groupBody->gMethod = m;
	if ( m )
		groupBody->flags.instructType = 1;
	else	groupBody->flags.instructType = 0;
}

void GroupItem::setNumber(double d)
{
	groupBody->flags.data = 9;
	groupBody->gNumber = d;
	if ( groupBody->flags.hasListeners )
		updateListeners();
	groupBody->flags.isInitialized = 1;
}

void GroupItem::setObject(NSObject *v)
{
	groupBody->gObject = v;
	if ( v )
		groupBody->flags.data = 10;
	else	groupBody->flags.data = 0;
	groupBody->flags.isInitialized = 1;
	if ( groupBody->flags.hasListeners )
		updateListeners();
}

void GroupItem::setOperat(void *m)
{
	groupBody->flags.instructType = 2;
	// gOp by-ref: tok can't render a fnptr cast with a reference param (FormatC.twk bug).
	// Until that's fixed, take the dlsym result as void* and hand-cast it here in raw C++.
	// Revise to typed `void setOperat(GroupItem &m(GroupItem,GroupItem&)){ operat = m; }` post-fix.
	 groupBody->gOp = (GroupItem*(*)(GroupItem*,GroupItem*))m; 
}

/*******************************************************************************
                                setParseAction
    // setParseAction the ONE writer for a parseAction, on both roads -- it raises the flag,
    // setParseAction installs the method as the LEAF undisguised, and says so with hasNewParse
*******************************************************************************/
void GroupItem::setParseAction(GroupItem *(*m)(GroupItem *))
{
	ensureRStuff();
	groupBody->flags.methodType = 2;
	if ( m )
		{
		this->groupBody->gParseMethod = m;
		groupBody->flags.hasNewParse = 1;
		}
}

void GroupItem::setPointer(void *v)
{
	groupBody->gPointer = v;
	groupBody->flags.isPointer = 1;
	groupBody->flags.isInitialized = 1;
	if ( groupBody->flags.hasListeners )
		updateListeners();
}

/*******************************************************************************
                                setRStuff
    setRStuff is the single writer of the rStuff field. Route every rStuff
    assignment through here so the field has one observable chokepoint (set a
    breakpoint/log here to trace where rStuff took a wrong turn). For now plain.
*******************************************************************************/
void GroupItem::setRStuff(RuleStuff *stuff)
{
	rStuff = stuff;
}

void GroupItem::setRegex(PLGrgx *v)
{
	groupBody->gRegex = v;
	if ( v )
		groupBody->flags.data = 11;
	else	groupBody->flags.data = 0;
	groupBody->flags.isInitialized = 1;
	if ( groupBody->flags.hasListeners )
		updateListeners();
}

/*******************************************************************************
                                setRuleStuff
    Set rStuff and isRule. This takes no argument so not a setter
*******************************************************************************/
void GroupItem::setRuleStuff()
{
int 	asTerm = 0;
char 	*why = 0;
	// copyIsATerm attached under a rule, a COPY takes part as a rule term -- that fact is the instance's, never the shared body's (stroke 2)
	if ( !groupBody->flags.isRule )
		if ( groupBody->registry && groupBody->registry->groupBody->flags.isRule )
			groupBody->flags.isRule = 1;
		else
		if ( parent && parent->isRuleTerm() )
			if ( !groupBody->registry || groupBody->registry == GroupControl::groupController->groupRules->keyWords )
				{
				if ( ruleOf )
					asTerm = 1;
				else	groupBody->flags.isRule = 1;
				}
	// borrowedRefuses a label holding its rule's rStuff is never made a rule here -- refuse by name, never mint (SEQ 248)
	if ( !getRStuff() )
		setRStuff(new RuleStuff(this));
	else
	if ( labelOf && getRStuff() == labelOf->getRStuff() )
		{
		why = ::concat(2,"setRuleStuff: a label holding its rule's rStuff was asked to become a rule; its rule is ",labelOf->groupBody->tag);
		::refuse(this,why);
		return;
		}
	if ( asTerm )
		getRStuff()->ruleTerm = 1;
}

void GroupItem::setStak(Stak *s)
{
	if ( s )
		{
		groupBody->flags.data = 12;
		groupBody->gStak = s;
		}
	else	groupBody->flags.data = 0;
	groupBody->flags.isInitialized = 1;
	if ( groupBody->flags.hasListeners )
		updateListeners();
}

void GroupItem::setText(char *s)
{
	groupBody->gText = s;
	if ( s )
		{
		groupBody->gCount = (int)::strlen(s);
		groupBody->flags.data = 13;
		}
	else	groupBody->flags.data = 0;
	groupBody->flags.isInitialized = 1;
	if ( groupBody->flags.hasListeners )
		updateListeners();
}

/*****************************************************************************
                                setToken
	setToken is not a setter (there is no token field)
*****************************************************************************/
void GroupItem::setToken(char *s, int length)
{
	groupBody->flags.data = 14;
	groupBody->gText = s;
	groupBody->gCount = length;
	groupBody->flags.isInitialized = 1;
}

/***************************************************************************
                                sort
    Sorts list using the compare method. The basic idea is to walk the list
    forward, and keep the already traversed part of the list in order.
    At the end of the list we done. If order is not null, sort is descending
    NEED TO MAKE SURE THIS WORKS
***************************************************************************/
void GroupItem::sort(int (*comparisor)(GroupItem *, GroupItem *))
{
GroupItem 	*follow = 0;
GroupItem 	*current = 0;
	if ( groupBody->flags.isSorted )
		{
		int 	order = sortDescending(groupBody->flags.isSorted) ? -1 : 1;
		while ( current = next(current) )
			{
moveForward:
			follow = nextInParent;
			if ( order * comparisor(current,follow) <= 0 )
				continue;
			else {
				while ( current = priorInParent )
					{
					if ( order * comparisor(follow,current) < 0 )
						continue;
					else {
						current->append(follow);
						goto moveForward;
						}
					}
				if ( !current && groupBody->groupList->firstInList )
					{
					groupBody->groupList->firstInList->prepend(follow);
					goto moveForward;
					}
				}
			}
		return;
		}
	::fprintf(stderr,"GroupBody sort: must set isSorted first\n");
}

/*****************************************************************************
                                takeListeners / giveListeners
	setContent's two halves around a list copy. takeListeners unlinks the
    listener list and lowers hasListeners, so nothing fires while the content
    arrives; giveListeners puts the list back and tells the listeners once.
*****************************************************************************/
GroupItem *GroupItem::takeListeners()
{
GroupItem 	*list = getAttribute("notifyLIST");
	groupBody->flags.hasListeners = 0;
	if ( list )
		list->remove();
	return list;
}

/*******************************************************************************
                                updateContentFlags
	Make sure affiliation and content flags (hasMembers, hasAttributes) match
*******************************************************************************/
void GroupItem::updateContentFlags()
{
	if ( parent )
		if ( isAttribute(options.affiliation) )
			{
			parent->groupBody->flags.hasAttributes = 1;
			if ( !groupBody->flags.noPrint )
				parent->groupBody->flags.hasTraits = 1;
			}
		else
		if ( isMember(options.affiliation) )
			parent->groupBody->flags.hasMembers = 1;
	// groupListGuard a LEAF has no list, so a bare listLength read goes through a null groupList and dies at
	// groupListGuard EXC_BAD_ACCESS
	if ( groupBody->groupList && groupBody->groupList->listLength )
		{
		GroupItem 	*item = 0;
		// onePassNoEarlyOut three flags, ONE pass -- the old early-outs could break out before a
		// onePassNoEarlyOut trait-bearing attribute was reached, leaving the third flag answering about a partial scan
		groupBody->flags.hasAttributes = 0;
		groupBody->flags.hasMembers = 0;
		groupBody->flags.hasTraits = 0;
		while ( item = next(item) )
			if ( isAttribute(item->options.affiliation) )
				{
				groupBody->flags.hasAttributes = 1;
				if ( !item->groupBody->flags.noPrint )
					groupBody->flags.hasTraits = 1;
				}
			else
			if ( isMember(item->options.affiliation) )
				groupBody->flags.hasMembers = 1;
		}
}

/*****************************************************************************
                                updateListeners
	Notify groups listening to this one.
*****************************************************************************/
void GroupItem::updateListeners()
{
GroupItem 	*grup = 0;
GroupItem 	*listener = 0;
	// reentryGuard a write to this field from inside one of its own listeners does not fire them again: every caller tests hasListeners, so it is down for the walk
	groupBody->flags.hasListeners = 0;
	if ( listener = getAttribute("notifyLIST") )
		while ( grup = listener->next(grup) )
			runNotified(grup);
	groupBody->flags.hasListeners = 1;
}

/***************************************************************************
                                walk
	Iterates thru the member hierarchy in a depth first walk. The group pointer
    passed in is taken as the last item iterated. If it is null, this group
    is returned. If the item passed in is this group, the first member of
    this group is returned. This way the walk starts with the calling block
    that is, the first block returned is the calling block, unless you pass
    the calling block as the item parameter.
***************************************************************************/
GroupItem *GroupItem::walk(GroupItem *item)
{
GroupItem 	*result = 0;
GroupItem 	*group = 0;
	if ( !item )
		result = this;
	else
	if ( item == this )
		result = next(result);
	else
	if ( item->groupBody->groupList->listLength )
		result = item->next(result);
	else {
		group = item->parent;
		if ( group->groupBody == groupBody || !group )
			{
			if ( item->groupBody->groupList->listLength )
				result = item->next(result);
			if ( !result )
				{
				result = item;
				result = next(result);
				}
			}
		else {
			result = item->nextInParent;
			if ( !result )
				while ( item = item->parent )
					{
					if ( item->groupBody == groupBody )
						break;
					if ( group = item->parent )
						{
						result = item;
						if ( result = group->next(result) )
							break;
						}
					}
			}
		}
	return result;
}
/*	Warning: the following methods were referenced but not declared
	floor(double)
	dataName(int)
	dataName(unsigned int)
*/
