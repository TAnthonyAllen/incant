class GroupItem;
@class Layout;
/*******************************************************************************
	A class that contains drawing data and methods
*******************************************************************************/

class GroupDraw
{
public:
GroupItem *drawRegistry;
Layout *layout;
};
void castShadow(GroupItem *field);
extern "C" GroupItem *closePDF(GroupItem *request);
extern "C" GroupItem *displayBorder(GroupItem *field);
extern "C" GroupItem *displayFillRT(GroupItem *field);
extern "C" GroupItem *displayImage(GroupItem *request);
GroupItem *displayOf(GroupItem *field);
extern "C" GroupItem *displayPath(GroupItem *request);
extern "C" GroupItem *drawSpans(GroupItem *request);
extern "C" NSRect getFrame(GroupItem *item);
void handDisplay(GroupItem *field, GroupItem *top);
extern "C" GroupItem *makeDisplay(GroupItem *field);
double opacityOf(GroupItem *field);
extern "C" GroupItem *openPDF(GroupItem *request);
extern "C" GroupItem *pixelAt(GroupItem *field);
extern "C" GroupItem *readPDF(GroupItem *request);
extern "C" void refusedSay(char *action, char *field, char *why);
double roundedAsk(GroupItem *field, int quiet);
double roundedOf(GroupItem *field);
int shadowPart(GroupItem *field);
extern "C" GroupItem *styleComponent(GroupItem *field, char *component);
GroupItem *styleOf(GroupItem *field);
char *toString(NSPoint p);
char *toString(NSRect f);
