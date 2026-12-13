class GroupItem;
class RuleStuff;

// SEQ 166: the drive string's extent, recorded by measureMarkArm and read by
// measureMarkPoint. Instrument-only state -- nothing in the program reads it.
static char *gMarkDriveBase = 0;
static long  gMarkDriveLen  = 0;


class measure
{
public:
int dummy;
void run();
};
extern "C" GroupItem *addrOf(GroupItem *field);
extern "C" int auditMissingRules(GroupItem *registry);
extern "C" int auditMissingTerms(GroupItem *registry);
extern "C" GroupItem *auditRStuff(GroupItem *argument);
extern "C" int auditSpurious(GroupItem *registry);
extern "C" GroupItem *branchKindOf(GroupItem *argument);
extern "C" GroupItem *canonOf(GroupItem *argument);
extern "C" GroupItem *chainSpans(GroupItem *field);
extern "C" GroupItem *chanReport(GroupItem *input);
extern "C" void includeGroupList(GroupItem *field);
extern "C" GroupItem *labelSpans(GroupItem *field);
extern "C" GroupItem *labelTree(GroupItem *field);
extern "C" GroupItem *lastRefOf(GroupItem *label);
extern "C" GroupItem *measureAdoption(GroupItem *field, GroupItem *handed, GroupItem *adopted);
extern "C" GroupItem *measureAttachRepeat(RuleStuff *stuff, GroupItem *lab);
extern "C" GroupItem *measureBlockResult(GroupItem *input, GroupItem *result, int stopped);
extern "C" GroupItem *measureDeferredAbove(GroupItem *field, RuleStuff *stuff, int held, int endKind, int inDrive);
extern "C" GroupItem *measureDotOperands(GroupItem *argument, GroupItem *target);
extern "C" GroupItem *measureFireLabelActionIn(GroupItem *field, GroupItem *myLabel);
extern "C" GroupItem *measureFireLabelActionOut(GroupItem *field, GroupItem *myLabel);
extern "C" GroupItem *measureFireLabelEntry(GroupItem *field);
extern "C" GroupItem *measureFireLabelFork(GroupItem *field, GroupItem *myLabel);
extern "C" GroupItem *measureFrameProbe(GroupItem *field, GroupItem *rule);
extern "C" GroupItem *measureKindArm(char *arm, GroupItem *field);
extern "C" GroupItem *measureLabelMint(GroupItem *field, GroupItem *myLabel, GroupItem *into);
extern "C" GroupItem *measureLoopVerdict(GroupItem *field, int timesMatched);
extern "C" GroupItem *measureMarkArm(GroupItem *driveNode);
extern "C" GroupItem *measureMarkPoint(char *where);
extern "C" GroupItem *measureNewRoadCall(GroupItem *action, GroupItem *block);
extern "C" GroupItem *measureOldFireFlag(GroupItem *field, int callOK);
extern "C" GroupItem *measureParentProbe(GroupItem *field);
extern "C" GroupItem *measureParseClass(GroupItem *field);
extern "C" GroupItem *measureParseResult(GroupItem *field, GroupItem *result);
extern "C" GroupItem *measureParseReturn(GroupItem *field, GroupItem *label);
extern "C" GroupItem *measurePlusEQWrite(GroupItem *field);
extern "C" GroupItem *measurePlusPlusWrite(GroupItem *field);
extern "C" GroupItem *measureRuleDispatch(GroupItem *op, GroupItem *target, GroupItem *arg);
extern "C" GroupItem *measureRuleDoor(GroupItem *field, GroupItem *rule);
extern "C" GroupItem *measureShortcutFire(GroupItem *field);
extern "C" GroupItem *measureStopCaller(GroupItem *caller);
extern "C" GroupItem *measureTargetAgree(RuleStuff *stuff, int computed, GroupItem *field);
extern "C" GroupItem *modsOf(GroupItem *field);
extern "C" GroupItem *parseClassify(GroupItem *field);
extern "C" GroupItem *probeNode(GroupItem *argument);
extern "C" GroupItem *showBody(GroupItem *field);
