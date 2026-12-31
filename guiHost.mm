/***************************************************************************
    GUI host — the minimal Apple shim, hand-written Objective-C++ that
    bypasses tok entirely (tok can't parse inline [bracket] message sends).
    Keep Apple in its lane: open a window, hang a Layout, pump the event
    loop — nothing more. incant does layout/font/color above this; Layout
    paints into the window below it.

    openWindow(field): creates an NSWindow whose contentView is a Layout
    bound (view->base) to the laid-out form, shows it, and RETURNS AT ONCE
    (W1): the event loop starts when the script ends (windowsRun) and stops
    when the last shown window closes. extern "C" so the incant runtime
    dlsym-binds it (incant/setup: openWindow immediateAction=openWindow).

    windowOffscreen(field): the same window, never shown -- no focus taken,
    no dock icon, no run loop; it finishes launching, drains the events
    waiting, and returns. The fleet's door (incant/pop/windowGcT).
    windowRootProbe: what the collector still scans (below).
    Either door takes a laid-out copy (the window shows it and nothing more)
    or a REQUEST, form:= the form: the window then lays the form out itself
    and again after every resize and click, and keeps its frame at a close.

    This file is compiled directly by the Xcode Groups target — it is NOT
    included via GroupRules.twk and never goes through tok.
***************************************************************************/
#import <Cocoa/Cocoa.h>
#import <stdio.h>
#import <vector>
#import <mach-o/dyld.h>
#import "gc/gc.h"   // quoted: Groups/include (bdw-gc 8.3.0, the library this links), never /usr/local/include (seal 298, SEQ 505)
#import "OCroutines.h"
#import "GroupItem.h"
#import "GroupControl.h"
#import "GroupDraw.h"
#import "Layout.h"
#import "GroupBody.h"
#import "GroupRules.h"
#import "Stylish.h"

//  refusedSayF the window host's refusals, with a format: REFUSED <field> -- <why> (<action>), through GroupDraw.twk's refusedSay, the engine's one say (noted, exit 4)
static void refusedSayF(const char *action, const char *field, const char *fmt, ...)
{
    char why[800];
    va_list args;
    va_start(args, fmt);
    vsnprintf(why, sizeof(why), fmt, args);
    va_end(args);
    refusedSay((char *)action, (char *)field, why);
}

//  windows every window made, with the cell that keeps its form alive; found by the form's body (a field and its faces share one)
//  windows held[0] is the laid-out copy, held[1] the request the window was opened with (0 for a window handed a bare copy), held[2] the search list in force when it was opened
//  windows owner is the view of the window a popup belongs to (popups stroke 4), nil for an ordinary window; modal, the popup's form carries modal: while it is open its owner takes no clicks
struct WindowRecord { Layout *view; GroupItem **held; bool shown; Layout *owner; bool modal; };
static std::vector<WindowRecord> gWindows;

/***************************************************************************
    THE LOOP (windows stroke 4; W1, Tony 2026-11-22). openWindow returns at
    once. windowsRun is called where a script ends (stop's exit, and main's
    foot): with a shown window open it runs the application's event loop,
    and the loop stops when the last shown window closes, so the process
    then exits as it always did. With no shown window it returns at once.
    FOR THE FLEET: windowClick, windowResize and windowClose on a request
    that carries `later` are not done when called; they are kept, in order,
    and done inside the loop once it is running. Kept requests start the
    loop too, and it stops when they are all done and no shown window is
    open -- so a fixture runs the real loop with nothing on the screen.
***************************************************************************/
static bool gLooping, gDraining;
static std::vector<std::pair<int, GroupItem *> > gLater;

static int shownWindows()
{
    int n = 0;
    for ( WindowRecord &w : gWindows ) if ( w.shown ) n++;
    return n;
}

static void loopCheck()
{
    if ( !gLooping || gDraining || shownWindows() || !gLater.empty() ) return;
    [NSApp stop:nil];
    //  wakeTheLoop stop: takes effect when the loop next returns from an event, so it is handed one
    [NSApp postEvent:[NSEvent otherEventWithType:NSEventTypeApplicationDefined location:NSZeroPoint modifierFlags:0
                                       timestamp:0 windowNumber:0 context:nil subtype:0 data1:0 data2:0] atStart:YES];
}

static bool keptForLater(GroupItem *request, int kind)
{
    if ( gDraining || !request || !request->get((char *)"later") ) return false;
    gLater.push_back(std::make_pair(kind, request));
    return true;
}


/***************************************************************************
    THE ROOT PROBE (windows stroke 0, F-153) -- measures what the collector
    still scans. Four sets of 8 collectable blocks, each block with a
    finalizer that fills it with 0xDE: one set held ONLY by raw-pointer
    globals of this image in bss, one by globals in data (the question), one
    only by hidden pointers (the known-bad end), one by an uncollectable
    array (the known-good end). One collection, then one stderr line saying
    how many of each set were kept.
    READING IT: the collector is conservative, so a stray word on the stack
    can keep a block nothing else holds -- "kept" can be an accident, a filled
    block cannot. Scanned globals therefore read kept 8 of 8, always; globals
    NOT scanned read fewer than 8 (measured: 0 of 8 on 15 runs of 15).
***************************************************************************/
enum { kProbeN = 8 };
static void *gRootProbeBss[kProbeN];                                    // zero-initialised: __DATA,__bss
static void *gRootProbeData[kProbeN] = { (void *)1, (void *)1, (void *)1, (void *)1, (void *)1, (void *)1, (void *)1, (void *)1 };   // __DATA,__data
static GC_hidden_pointer gRootProbeH[4][kProbeN];
static void **gRootProbeGood;

static void rootProbeFill(void *obj, void *) { memset(obj, 0xDE, 64); }

static __attribute__((noinline)) GC_hidden_pointer rootProbeBlock(void **holder)
{
    void *p = GC_malloc(64);
    memset(p, 0x11, 64);
    GC_register_finalizer_no_order(p, rootProbeFill, 0, 0, 0);
    if ( holder ) *holder = p;
    return GC_HIDE_POINTER(p);
}

static __attribute__((noinline)) void rootProbeAllocate()
{
    if ( !gRootProbeGood ) gRootProbeGood = (void **)GC_MALLOC_UNCOLLECTABLE(sizeof(void *) * kProbeN);
    for (int i = 0; i < kProbeN; i++) {
        gRootProbeH[0][i] = rootProbeBlock(&gRootProbeBss[i]);
        gRootProbeH[1][i] = rootProbeBlock(&gRootProbeData[i]);
        gRootProbeH[2][i] = rootProbeBlock(0);
        gRootProbeH[3][i] = rootProbeBlock(&gRootProbeGood[i]); }
}

//  scrub overwrite the stack the allocation used, so no stale copy of a block's address is left for the collector to find
static __attribute__((noinline)) void rootProbeScrub()
{
    volatile char pad[4096];
    for (int i = 0; i < 4096; i++) pad[i] = 0;
}

static int rootProbeKept(int set)
{
    int kept = 0;
    for (int i = 0; i < kProbeN; i++) {
        unsigned char *q = (unsigned char *)GC_REVEAL_POINTER(gRootProbeH[set][i]);
        if ( !(q[0] == 0xDE && q[63] == 0xDE) ) kept++; }
    return kept;
}

extern "C" GroupItem *windowRootProbe(GroupItem *input)
{
    rootProbeAllocate();
    rootProbeScrub();
    GC_gcollect();
    GC_invoke_finalizers();
    fprintf(stderr, "=== rootProbe: no_dls %d; of %d blocks each, kept: by bss globals %d; by data globals %d; hidden (bad end) %d; uncollectable (good end) %d ===\n",
            GC_get_no_dls(), (int)kProbeN, rootProbeKept(0), rootProbeKept(1), rootProbeKept(2), rootProbeKept(3));
    return input;
}

/***************************************************************************
    THE WINDOW'S REQUEST (windows stroke 3). A window opened with a request
    (form:= the form, look= or look:= optional, frame:= optional) keeps it,
    and every later layout goes back through kant with the window's frame
    now: Utilities' windowLay keeps the frame in formFrames (keepFrame) and
    lays the form out from there (setFrame), as redrawWindow does, writing no
    PDF. windowLay hands the laid-out copy back through windowTake -- a
    command's argument is the field itself, where an action's returned value
    reaches C++ as a copy. A resize, a click and a close all come here.
***************************************************************************/
static GroupItem **gTaken;

/***************************************************************************
    THE WINDOW'S SEARCH LIST (fix stroke W5-1, 2026-11-23). A window calls
    kant long after the statement that opened it: a draw, a click, a resize,
    a close, all from the event loop, which runs when the script has ended.
    show puts the search list back when it returns, so by then Utilities is
    not on it -- and a kant body binds its names when it is first built, with
    the search list of that moment. drawWalk, first built inside the loop,
    bound drawFill to a fresh local and the first window anyone saw was blank
    (REFUSED drawFill; Tony's watched run). So each window keeps the search
    list in force when it was opened (held[2]), and every call a window makes
    into kant runs under that list, the caller's put back after.
***************************************************************************/
static GroupItem *runUnder(GroupItem *search, GroupItem *argument, GroupItem *action)
{
    if ( !search ) return runAction(argument, action);
    GroupItem *was = searchSave(0);
    searchRestore(search);
    GroupItem *result = runAction(argument, action);
    searchRestore(was);
    return result;
}

extern "C" GroupItem *windowTake(GroupItem *input)
{
    if ( !gTaken ) gTaken = (GroupItem **)GC_MALLOC_UNCOLLECTABLE(sizeof(GroupItem *));
    *gTaken = input;
    return input;
}

static GroupItem *utilityAction(const char *name)
{
    GroupItem *utilities = GroupControl::groupController->getRegistry((char *)"Utilities");
    GroupItem *action = utilities ? utilities->get((char *)name) : 0;
    if ( !action ) refusedSayF("window", name, "no such action in Utilities");
    return action;
}

//  frameField a field holding x y width height, as a form's frame is written: whole points, y down from the top of the screen
static GroupItem *frameField(NSRect r)
{
    GroupItem *frame = new GroupItem((char *)"windowFrame");
    const char *names[4] = { "x", "y", "width", "height" };
    double      values[4] = { r.origin.x, r.origin.y, r.size.width, r.size.height };
    for (int i = 0; i < 4; i++) {
        GroupItem *part = new GroupItem((char *)names[i]);
        part->setCount((int)values[i]);
        frame->addAttribute(part); }
    return frame;
}

//  windowRequest a request of the window's own for one call: the opening request's form and look, and frame:= the frame given (or the opening request's own, when none is)
static GroupItem *windowRequest(GroupItem *opened, NSRect *frame)
{
    GroupItem *request = new GroupItem((char *)"windowRequest");
    const char *carried[4] = { "form", "look", "frame", "owner" };
    for (int i = 0; i < 4; i++) {
        GroupItem *part = opened->get((char *)carried[i]);
        if ( !part || (i == 2 && frame) ) continue;
        //  freshNodes never a copy of the caller's attribute: a copy shares its body, so the caller re-pointing its form:= (showForm's showReq does, at the next show) would re-point this window's too (measured, stroke 4)
        GroupItem *own = new GroupItem((char *)carried[i]);
        if ( isGROUP(part->groupBody->flags.data) )    own->setGroup(part->getGroup());
        else                                            own->setContent(part);
        request->addAttribute(own); }
    if ( frame ) {
        GroupItem *holder = new GroupItem((char *)"frame");
        holder->setGroup(frameField(*frame));
        request->addAttribute(holder); }
    return request;
}

//  displayPublish the display's usable size -- the main screen less menu bar and dock -- written into Utilities' displaySize (width, height), where windowLay reads the cap for height=fit
static void displayPublish()
{
    GroupItem *utilities = GroupControl::groupController->getRegistry((char *)"Utilities");
    GroupItem *size = utilities ? utilities->get((char *)"displaySize") : 0;
    GroupItem *wide = size ? size->get((char *)"width") : 0, *high = size ? size->get((char *)"height") : 0;
    if ( !wide || !high ) return;
    @autoreleasepool {
        [NSApplication sharedApplication];
        NSRect usable = [[NSScreen mainScreen] visibleFrame];
        wide->setCount((int)usable.size.width);
        high->setCount((int)usable.size.height); }
}

static GroupItem *windowLayout(GroupItem *opened, NSRect *frame, GroupItem *search)
{
    GroupItem *lay = utilityAction("windowLay");
    if ( !lay ) return 0;
    displayPublish();
    windowTake(0);
    runUnder(search, windowRequest(opened, frame), lay);
    return *gTaken;
}

//  formFrame the window's content rectangle as a form's frame: x from the left, y down from the top of the screen
static NSRect formFrame(Layout *view)
{
    NSWindow *win = [view window];
    NSRect c = [win contentRectForFrameRect:[win frame]];
    c.origin.y = [[NSScreen mainScreen] frame].size.height - c.origin.y - c.size.height;
    return c;
}

static WindowRecord *windowHolding(GroupItem *top);

static WindowRecord *windowOf(Layout *view)
{
    for ( WindowRecord &w : gWindows ) if ( w.view == view ) return &w;
    return 0;
}

/***************************************************************************
    EDITING (editing stroke 1, 2026-12-02; Tony's rulings of 2026-12-01 in
    docs/formEditRecon.md). A field marked editable, clicked, gets Apple's
    text view over it: a child of the window's Layout at the field's frame,
    with the field's font, colour and fill. ONE editor at a time. The editor
    knows its field BY NAME (form name, field name) and holds no pointer to
    a field: every layout makes a new copy, and a text view is malloc memory
    the collector never scans.
    OPEN  kant's clickField asks (windowEdit); asked from inside a click, the
          open waits until the click's own layout is done, then finds the
          field by name on the NEW copy.
    END   writes: Return in a one-line box; a click anywhere in the window
          outside the box; a resize or a redraw of the window. The text is
          handed to Utilities' editDone as form= field= text=, by name.
    CANCEL writes nothing: Escape; the window closing.
    ONE LINE OR SEVERAL is read off the frame: fewer than two lines of the
    field's font fit inside kant's inset of 4, a one-line box; else several,
    where Return adds a line.
    FOR THE FLEET: windowType(request) form:= text= sends text through the
    editor's own insertText:; windowEditKey(request) form:= key= return,
    escape, selectAll or delete through its own doCommandBySelector:.
***************************************************************************/
//  EditText the text view, with the place its text starts set by us: kant's inset, less the border the view is kept inside, plus the drop a valign of center or bottom gives the block of lines (THE LOOK, below)
@interface EditText : NSTextView
{
@public
    NSPoint origin;
    double  lineH, ascent, descent, room, top;
    int     valign;
}
@end
@implementation EditText
- (NSPoint)textContainerOrigin { return origin; }
@end

@interface EditWatcher : NSObject <NSTextViewDelegate>
@end

//  spec the field in the DEFINITION that the edited copy was laid out from (layInstance's spec property). It lives in FORMs and no layout replaces it, so it is held here, in static storage the collector scans; what is typed is written through it, so of two fields named alike each takes its own (Tony, 2026-12-31 15:47). Null where the click handed none: then by name, as before
struct EditState { NSTextView *text; Layout *host; char *form; char *field; bool oneLine; GroupItem *spec; };
static EditState gEdit;
static struct { char *form; char *field; bool set; GroupItem *spec; } gEditAsked;
static bool gClicking;
static EditWatcher *gEditWatcher;

//  editFinish the one way an edit ends. The editor is gone before kant is called, so a redraw from kant's write finds none open
static void editFinish(bool write, const char *why)
{
    if ( !gEdit.text ) return;
    EditState was = gEdit;
    gEdit.text = nil; gEdit.host = nil; gEdit.form = 0; gEdit.field = 0; gEdit.spec = 0;
    const char *typed = [[was.text string] UTF8String];
    size_t n = typed ? strlen(typed) : 0;
    char *text = (char *)GC_MALLOC_ATOMIC(n + 1);
    if ( n ) memcpy(text, typed, n);
    text[n] = 0;
    [was.text setDelegate:nil];
    if ( [[was.host window] firstResponder] == was.text ) [[was.host window] makeFirstResponder:was.host];
    [was.text removeFromSuperview];
    [was.text autorelease];
    [was.host setNeedsDisplay:YES];
    if ( !write ) printf("=== window edit cancelled: %s %s by %s, nothing written ===\n", was.form, was.field, why);
    else          printf("=== window edit ended: %s %s by %s, text [%s] ===\n", was.form, was.field, why, text);
    fflush(stdout);
    WindowRecord *w = windowOf(was.host);
    //  typedIntoANumber the box was opened on a field that holds a count or a number (asked of its kind): what was typed is read as a number, a percent sign at its end kept. If it is not one, or the box was emptied, it is refused by name, nothing is written, and the window shows the old number again
    unsigned int holds = was.spec ? was.spec->groupBody->flags.data : 0;
    bool numeric = isCOUNT(holds) || isNUMBER(holds), whole = false, percent = false;
    double typedNumber = 0;
    if ( write && numeric ) {
        const char *at = text;
        while ( *at == ' ' || *at == '\n' || *at == '\t' ) at++;
        char *end = 0;
        typedNumber = strtod(at, &end);
        bool read = end != at && (isdigit((unsigned char)*at) || *at == '-' || *at == '+' || *at == '.');
        whole = read && !memchr(at, '.', end - at) && !memchr(at, 'e', end - at) && !memchr(at, 'E', end - at) && fabs(typedNumber) < 2.0e9;
        if ( read && *end == '%' ) { percent = true; end++; }
        while ( read && (*end == ' ' || *end == '\n' || *end == '\t') ) end++;
        if ( !read || *end || typedNumber != typedNumber || fabs(typedNumber) > 1.0e300 ) {
            refusedSayF("editDone", was.field, "it holds a number, and what was typed ([%s]) is not one; nothing written, the number stays", text);
            write = false; } }
    //  aCountTakesAFraction 5.5 typed over a count: kant's = keeps the kind of the field it writes, and would round. The field is made a number first, holding what it held, so the write that follows is a number into a number
    if ( write && numeric && !whole && isCOUNT(holds) ) {
        int percentWas = was.spec->groupBody->flags.isPercent;
        was.spec->setNumber((double)was.spec->getCount());
        was.spec->groupBody->flags.isPercent = percentWas; }
    GroupItem *done = write ? utilityAction("editDone") : 0;
    if ( done ) {
        GroupItem *edited = new GroupItem((char *)"edited");
        const char *names[3] = { "form", "field", "text" };
        char *values[3] = { was.form, was.field, text };
        for (int i = 0; i < 3; i++) {
            GroupItem *part = new GroupItem((char *)names[i]);
            size_t len = strlen(values[i]);
            char *own = (char *)GC_MALLOC_ATOMIC(len + 1);
            memcpy(own, values[i], len + 1);
            //  emptiedIsAText an emptied box hands a text of no characters: the field then holds a string that is there and empty, which every reader measured takes (windowEditT E-6, E-7)
            part->setText(own);
            //  asANumber text= is handed as the number it was read as, so editDone writes a number into a field that holds one
            if ( i == 2 && numeric ) {
                if ( whole ) part->setCount((int)typedNumber); else part->setNumber(typedNumber);
                part->groupBody->flags.isPercent = percent ? 1 : 0; }
            edited->addAttribute(part); }
        //  toItsOwn the definition's field the box was opened on, held: editDone writes through it and looks nothing up by name
        if ( was.spec ) {
            GroupItem *to = new GroupItem((char *)"to");
            to->setGroup(was.spec);
            edited->addAttribute(to); }
        runUnder(w ? w->held[2] : 0, edited, done); }
    free(was.form);
    free(was.field);
}

/***************************************************************************
    THE LOOK (editing stroke 2, part A). The open box shows its text where
    kant's text floor (drawSpans) draws it, so nothing shifts when a box
    opens and closes:
      the place   the floor starts 4 points inside the field's frame, left
                  and top. The view is kept inside the field's border (so
                  the border, and a selection's outline, stay in sight), and
                  its text starts at 4 less that border.
      the line    the floor's line is ascent + descent + leading of the
                  field's font. The view's lines are fixed at that height;
                  a fixed line sets its glyphs at the line's foot, the
                  leading above them, so they are raised by the leading
                  (measured: without it Palatino 14 sat 3 points low).
      the width   the floor wraps at the frame's width less 8; so does the
                  view's text container.
      align       left, center, right, justify: the paragraph's alignment.
      valign      center and bottom: the floor counts the lines, then moves
                  the block down in the room left. editPlace does the same
                  from the view's own line count, again after every change.
***************************************************************************/
static void editPlace(EditText *editor)
{
    NSLayoutManager *layout = [editor layoutManager];
    [layout ensureLayoutForTextContainer:[editor textContainer]];
    NSUInteger glyphs = [layout numberOfGlyphs], at = 0;
    int lines = 0;
    while ( at < glyphs ) {
        NSRange range;
        [layout lineFragmentRectForGlyphAtIndex:at effectiveRange:&range];
        at = NSMaxRange(range);
        lines++; }
    if ( !NSIsEmptyRect([layout extraLineFragmentRect]) ) lines++;
    if ( lines < 1 ) lines = 1;
    double spare = editor->room - ((lines - 1) * editor->lineH + editor->ascent + editor->descent);
    double drop = (editor->valign && spare > 0) ? (editor->valign == 1 ? spare / 2 : spare) : 0;
    //  wholePoints the view places its text on whole points, so the drop is rounded to the nearest (measured: unrounded, a bottom box sat a pixel high)
    drop = round(drop);
    if ( editor->origin.y == editor->top + drop ) return;
    editor->origin.y = editor->top + drop;
    [editor setNeedsDisplay:YES];
}

@implementation EditWatcher
- (void)textDidChange:(NSNotification *)note
{
    if ( [note object] == gEdit.text ) editPlace((EditText *)gEdit.text);
}
- (BOOL)textView:(NSTextView *)textView doCommandBySelector:(SEL)command
{
    if ( textView != gEdit.text ) return NO;
    if ( command == @selector(cancelOperation:) ) { editFinish(false, "escape"); return YES; }
    if ( command == @selector(insertNewline:) && gEdit.oneLine ) { editFinish(true, "return"); return YES; }
    return NO;
}
@end

//  fieldNamed the first field of that name on a laid-out copy, the top itself or a member at any depth; the members are gathered before the descent, since a walk's own state is shared
static GroupItem *fieldNamed(GroupItem *base, const char *name)
{
    if ( !base ) return 0;
    if ( !strcmp(base->groupBody->tag, name) ) return base;
    std::vector<GroupItem *> kids;
    for ( GroupItem *item = base->nextMember(0); item; item = base->nextMember(item) ) kids.push_back(item);
    for ( GroupItem *kid : kids ) if ( !strcmp(kid->groupBody->tag, name) ) return kid;
    for ( GroupItem *kid : kids ) {
        GroupItem *found = kid->groupBody->flags.hasMembers ? fieldNamed(kid, name) : 0;
        if ( found ) return found; }
    return 0;
}

//  specOf the field in the definition a laid-out field was made from, or null
static GroupItem *specOf(GroupItem *field)
{
    GroupItem *link = field ? field->getProperty((char *)"spec") : 0;
    return (link && isGROUP(link->groupBody->flags.data)) ? link->getGroup() : 0;
}

//  fieldOfSpec the first field on a laid-out copy that was made from that field of the definition; walked as fieldNamed walks
static GroupItem *fieldOfSpec(GroupItem *base, GroupItem *spec)
{
    if ( !base || !spec ) return 0;
    GroupItem *from = specOf(base);
    if ( from && from->groupBody == spec->groupBody ) return base;
    std::vector<GroupItem *> kids;
    for ( GroupItem *item = base->nextMember(0); item; item = base->nextMember(item) ) kids.push_back(item);
    for ( GroupItem *kid : kids ) {
        GroupItem *found = fieldOfSpec(kid, spec);
        if ( found ) return found; }
    return 0;
}

//  nearest the field's own attribute of that name, else the enclosing field's, up to the copy's top (as kant's drawText resolves font and color), followed through holders to what it holds
static GroupItem *nearest(GroupItem *field, GroupItem *top, const char *name)
{
    GroupItem *slot = 0;
    for ( GroupItem *at = field; at && !slot; at = at->parent ) {
        slot = at->get((char *)name);
        if ( at->groupBody == top->groupBody ) break; }
    int hops = 0;
    while ( slot && isGROUP(slot->groupBody->flags.data) && hops++ < 4 ) slot = slot->getGroup();
    return slot;
}

static NSColor *colourOf(GroupItem *node)
{
    char *value = node ? node->getText() : 0;
    if ( !value || !*value ) return nil;
    return (*value == '#') ? setColor(node) : getColor(value);
}

//  editOpenNow the editor on the field of that name in the copy the window holds now. Refuses by name, nothing opened: no field of that name on the copy
static bool editOpenNow(Layout *view, const char *form, const char *name, GroupItem *spec)
{
    if ( gEdit.text ) editFinish(true, "another edit");
    GroupItem *top = view->base;
    //  itsOwnCopy the copy made from the clicked field's definition, so the box opens where the click was; with none handed, or none found on this copy, the first of that name, as before
    GroupItem *field = fieldOfSpec(top, spec);
    if ( !field ) { field = fieldNamed(top, name); spec = 0; }
    if ( !field ) {
        refusedSayF("windowEdit", name, "the laid-out copy of %s in its window has no field of that name; nothing opened", form);
        return false; }
    NSRect f = getFrame(field), t = getFrame(top);
    NSRect r = NSMakeRect(f.origin.x - t.origin.x, [view bounds].size.height - (f.origin.y - t.origin.y) - f.size.height, f.size.width, f.size.height);
    GroupItem *fontNode = nearest(field, top, "font");
    NSFont *font = fontNode ? getFont(fontNode) : nil;
    if ( !font ) font = [NSFont fontWithName:@"Helvetica" size:12];
    NSColor *colour = colourOf(nearest(field, top, "color"));
    if ( !colour ) colour = [NSColor blackColor];
    //  deviceColours kant paints a colour's components straight into the context; the editor's colours are made the same way, or AppKit matches them to the display and the fill reads a shade off (measured: lightGreen r175 g211 b120 read r188 g217 b139)
    auto device = [](NSColor *named) -> NSColor * {
        NSColor *rgb = [named colorUsingColorSpace:[NSColorSpace genericRGBColorSpace]];
        CGFloat r = 0, g = 0, b = 0, a = 1;
        if ( rgb ) [rgb getRed:&r green:&g blue:&b alpha:&a];
        return [NSColor colorWithDeviceRed:r green:g blue:b alpha:a]; };
    //  fillBehind the field's own fill, else the nearest enclosing one, else white: the view under the editor still shows the field's text as it was, so the editor is never clear
    GroupItem *fillSlot = 0;
    for ( GroupItem *at = field; at && !fillSlot; at = at->parent ) {
        fillSlot = at->get((char *)"fill");
        if ( at->groupBody == top->groupBody ) break; }
    NSColor *fill = nil;
    if ( fillSlot ) {
        char *value = fillSlot->getText();
        if ( isGROUP(fillSlot->groupBody->flags.data) )     fill = setColor(fillSlot->getGroup());
        else if ( value && *value == '#' )                  fill = setColor(fillSlot);
        else if ( value && *value )                         fill = getColor(value); }
    if ( !fill ) fill = [NSColor whiteColor];
    //  linesOffTheFrame as the text floor counts them: ascent + descent + leading a line, inside an inset of 4
    CTFontRef ct = (CTFontRef)font;
    double asc = CTFontGetAscent(ct), desc = CTFontGetDescent(ct), lead = CTFontGetLeading(ct), lineH = asc + desc + lead;
    int fit = lineH > 0 ? (int)((f.size.height - 8) / lineH) : 1;
    unsigned int kind = field->groupBody->flags.data;
    //  aNumberOpens a field holding a count or a number opens showing it as the floor draws it
    char *text = (isSTRING(kind) || isTOKEN(kind) || isCOUNT(kind) || isNUMBER(kind)) ? field->getText() : 0;
    NSString *shown = (text && *text) ? [NSString stringWithUTF8String:text] : nil;
    //  insideTheBorder the widths of the field's sides, read as displayBorder reads them: a plain border is all four; naming a side draws only the sides named; a bare name is 1
    auto widthOf = [&](const char *side) -> double {
        GroupItem *part = field->get((char *)side);
        if ( !part ) return 0;
        unsigned int d = part->groupBody->flags.data;
        double w = isCOUNT(d) ? part->getCount() : isNUMBER(d) ? part->getNumber() : !d ? 1 : 0;
        return w > 0 ? w : 0; };
    double bT = widthOf("topBorder"), bB = widthOf("bottomBorder"), bL = widthOf("leftBorder"), bR = widthOf("rightBorder");
    if ( !bT && !bB && !bL && !bR ) bT = bB = bL = bR = widthOf("border");
    bool matched = !getenv("WINDOW_EDIT_NOMATCH");
    if ( !matched ) bT = bB = bL = bR = 0;
    NSRect inside = NSMakeRect(r.origin.x + bL, r.origin.y + bB, r.size.width - bL - bR, r.size.height - bT - bB);
    //  alignOf, valignOf the nearest, as drawText resolves them; anything the floor would refuse is left and top here too
    GroupItem *alignNode = nearest(field, top, "align"), *valignNode = nearest(field, top, "valign");
    char *alignWord = alignNode ? alignNode->getText() : 0, *valignWord = valignNode ? valignNode->getText() : 0;
    NSTextAlignment aligned = NSTextAlignmentLeft;
    if ( alignWord && !strcmp(alignWord, "center") )        aligned = NSTextAlignmentCenter;
    else if ( alignWord && !strcmp(alignWord, "right") )    aligned = NSTextAlignmentRight;
    else if ( alignWord && !strcmp(alignWord, "justify") )  aligned = NSTextAlignmentJustified;
    EditText *editor = [[EditText alloc] initWithFrame:inside];
    editor->lineH = lineH; editor->ascent = asc; editor->descent = desc;
    editor->room = f.size.height - 8;
    editor->valign = (valignWord && !strcmp(valignWord, "center")) ? 1 : (valignWord && !strcmp(valignWord, "bottom")) ? 2 : 0;
    editor->top = 4 - bT;
    editor->origin = NSMakePoint(4 - bL, 4 - bT);
    [editor setRichText:NO];
    [editor setBackgroundColor:device(fill)];
    [editor setDrawsBackground:YES];
    [editor setTextContainerInset:NSZeroSize];
    [[editor textContainer] setLineFragmentPadding:0];
    [[editor textContainer] setWidthTracksTextView:NO];
    [[editor textContainer] setContainerSize:NSMakeSize(f.size.width - 8, 1.0e6)];
    [editor setAllowsUndo:YES];
    NSMutableParagraphStyle *para = [[[NSMutableParagraphStyle alloc] init] autorelease];
    [para setAlignment:aligned];
    NSMutableDictionary *look = [NSMutableDictionary dictionaryWithObjectsAndKeys:font, NSFontAttributeName, device(colour), NSForegroundColorAttributeName, nil];
    if ( matched ) {
        [para setMinimumLineHeight:lineH];
        [para setMaximumLineHeight:lineH];
        [look setObject:[NSNumber numberWithDouble:lead] forKey:NSBaselineOffsetAttributeName]; }
    else {
        editor->top = 4; editor->origin = NSMakePoint(4, 4); editor->valign = 0; }
    [look setObject:para forKey:NSParagraphStyleAttributeName];
    [editor setFont:font];
    [editor setTextColor:device(colour)];
    [editor setDefaultParagraphStyle:para];
    [editor setTypingAttributes:look];
    [editor setString:shown ? shown : @""];
    [[editor textStorage] setAttributes:look range:NSMakeRange(0, [[editor textStorage] length])];
    [editor setTypingAttributes:look];
    [editor setSelectedRange:NSMakeRange([[editor string] length], 0)];
    if ( !gEditWatcher ) gEditWatcher = [[EditWatcher alloc] init];
    [editor setDelegate:gEditWatcher];
    editPlace(editor);
    [view addSubview:editor];
    [[view window] makeFirstResponder:editor];
    gEdit.text = editor;
    gEdit.host = view;
    gEdit.form = strdup(form);
    gEdit.field = strdup(name);
    gEdit.spec = spec;
    gEdit.oneLine = fit < 2;
    printf("=== window edit opened: %s %s, %s (%d fit), text [%s] ===\n", form, name, gEdit.oneLine ? "one line" : "several lines", fit, shown ? text : "");
    fflush(stdout);
    return true;
}

//  windowRelay lay the window's form out again at the window's frame now, and hold and draw the new copy; a window handed a bare copy has no request and keeps what it holds
static void windowRelay(Layout *view)
{
    //  redrawEndsTheEdit a layout makes a new copy, so an open edit in this window ends first, and writes (Clay's lean, 2026-12-02)
    if ( gEdit.text && gEdit.host == view ) editFinish(true, "redraw");
    WindowRecord *w = windowOf(view);
    if ( !w || !w->held[1] ) return;
    NSRect now = formFrame(view);
    GroupItem *laid = windowLayout(w->held[1], &now, w->held[2]);
    if ( !laid ) return;
    //  refetch the layout ran kant, which may open a window: gWindows can have moved
    w = windowOf(view);
    if ( !w ) return;
    w->held[0] = laid;
    view->base = laid;
    [view setNeedsDisplay:YES];
}

//  windowResized Layout.viewDidEndLiveResize calls it: the resize is over, lay out at the new frame
void windowResized(Layout *view)
{
    NSRect now = formFrame(view);
    printf("=== window resized: %s now %gx%g at (%g,%g) ===\n", view->base ? view->base->groupBody->tag : "nothing", now.size.width, now.size.height, now.origin.x, now.origin.y);
    fflush(stdout);
    if ( gEdit.text && gEdit.host == view ) editFinish(true, "resize");
    windowRelay(view);
}

//  windowClosed a close goes to kant's windowShut: keepFrame (G3: the frame is kept for the form's next opening), then the form's selection goes (Tony, 2026-11-23); the window is forgotten and its form no longer held
static void windowClosed(Layout *view)
{
    //  closeCancels a window closing mid-edit cancels the edit: nothing is written (ruling 3)
    if ( gEdit.text && gEdit.host == view ) editFinish(false, "close");
    WindowRecord *w = windowOf(view);
    if ( !w ) return;
    //  popupsCloseWithIt a form's popups close with it, as Cancel: nothing is written (ruling 5). Their views are gathered first, since each close changes gWindows
    std::vector<Layout *> owned;
    for ( WindowRecord &o : gWindows ) if ( o.owner == view ) owned.push_back(o.view);
    for ( Layout *popup : owned ) {
        if ( !windowOf(popup) ) continue;
        printf("=== window closing: %s takes its popup %s with it ===\n", view->base ? view->base->groupBody->tag : "nothing", popup->base ? popup->base->groupBody->tag : "nothing");
        fflush(stdout);
        [[popup window] close]; }
    w = windowOf(view);
    if ( !w ) return;
    if ( [[view window] parentWindow] ) [[[view window] parentWindow] removeChildWindow:[view window]];
    if ( w->held[1] ) {
        NSRect now = formFrame(view);
        GroupItem *keep = utilityAction("windowShut");
        printf("=== window closed: %s kept %gx%g at (%g,%g) ===\n", view->base ? view->base->groupBody->tag : "nothing", now.size.width, now.size.height, now.origin.x, now.origin.y);
        fflush(stdout);
        if ( keep ) runUnder(w->held[2], windowRequest(w->held[1], &now), keep);
        w = windowOf(view);
        if ( !w ) return; }
    w->held[0] = 0;
    w->held[1] = 0;
    w->held[2] = 0;
    view->base = 0;
    gWindows.erase(gWindows.begin() + (w - &gWindows[0]));
}

//  isRequest a request names a form (form:=) and has no width of its own; a laid-out copy's top always has one
static bool isRequest(GroupItem *input)
{
    GroupItem *formF = input ? input->get((char *)"form") : 0;
    return formF && isGROUP(formF->groupBody->flags.data) && !input->get((char *)"width");
}

/***************************************************************************
    makeWindow: everything openWindow does up to the run loop. visible=false
    (windowOffscreen) never orders the window front.

    THE COLLECTOR (F-153, measured 2026-11-22, windows stroke 0).
    GC_set_no_dls(1) was put here to dodge AppKit's framework-load root-set
    storm ("Too many root sets"). It stops the collector registering the data
    segments of images loaded FROM THEN ON; the roots it already holds stay,
    this image's globals among them (windowRootProbe: a block held only by a
    global of ours reads kept under the open window). The comment that stood
    here said the switch blinds the collector to our own data segment; that
    was read, never run, and is not so on this library (bdw-gc 8.3.0).
    The controller is still rooted by hand and the form is still held in an
    uncollectable cell: a Layout is an Objective-C object in malloc memory,
    never scanned, so a form reachable only through view->base would be
    collected under the window (SEQ 589). One word per window, never freed.

    Environment switches, inert when unset, measurement only:
      WINDOW_CLEAR_ROOTS  drop every static root, then root the controller:
                          the state F-153 feared. The probe must then read
                          COLLECTED -- the fleet row's negative control.
      WINDOW_KEEP_DLS     skip GC_set_no_dls. Offscreen, 197 more images
                          load and nothing aborts (2026-11-22); a visible
                          run has not been tried (docs/cleanupList.md).
      WINDOW_IMAGES       print the loaded-image count before and after.
***************************************************************************/
static Layout *makeWindow(GroupItem *input, GroupItem *request, bool visible)
{
    NSRect asked = input ? getFrame(input) : NSZeroRect;
    if ( asked.size.width < 1 || asked.size.height < 1 ) {
        refusedSayF(visible ? "openWindow" : "windowOffscreen", input ? input->groupBody->tag : "nothing",
                "frame is %gx%g; a window needs a laid-out form (what redrawForm or showForm returns)", asked.size.width, asked.size.height);
        return nil; }
    if ( !getenv("WINDOW_KEEP_DLS") ) GC_set_no_dls(1);
    if ( getenv("WINDOW_CLEAR_ROOTS") ) GC_clear_roots();
    GC_add_roots((char *)&GroupControl::groupController,
                 (char *)&GroupControl::groupController + sizeof(GroupControl *));
    GroupItem **heldForm = (GroupItem **)GC_MALLOC_UNCOLLECTABLE(sizeof(GroupItem *) * 3);
    heldForm[0] = input;
    //  ownSearch the search list of the statement that opened the window (show's, or a fixture's own): every later call into kant runs under it (runUnder)
    heldForm[2] = searchSave(0);
    //  ownRequest the window keeps a request of its own: the caller's field may be reused for the next window (showForm's showReq is)
    heldForm[1] = request ? windowRequest(request, 0) : 0;
    GroupItem *titleF = input ? input->get((char *)"title") : 0;
    char *titled = titleF ? titleF->getText() : 0;
    NSApplication *app = [NSApplication sharedApplication];
    [app setActivationPolicy:(visible ? NSApplicationActivationPolicyRegular : NSApplicationActivationPolicyProhibited)];
    NSRect content = getFrame(input);
    NSRect scr = [[NSScreen mainScreen] frame];
    if ( visible )
        printf("incant window: getFrame(form) -> %g x %g at (%g,%g)  [screen %g x %g]\n",
               content.size.width, content.size.height,
               content.origin.x, content.origin.y,
               scr.size.width, scr.size.height);
    content.origin.y = scr.size.height - content.origin.y - content.size.height;
    //  popupChrome a popup's request carries owner (utilities' popup): title bar and close button, no resize (ruling 7). owner holding a form whose window is open makes the popup that window's
    GroupItem *ownerF = request ? request->get((char *)"owner") : 0;
    GroupItem *ownerForm = (ownerF && isGROUP(ownerF->groupBody->flags.data)) ? ownerF->getGroup() : 0;
    WindowRecord *ownerRecord = windowHolding(ownerForm);
    Layout *ownerView = ownerRecord ? ownerRecord->view : nil;
    bool ownerShown = ownerRecord && ownerRecord->shown;
    GroupItem *modalF = input ? input->get((char *)"modal") : 0;
    bool modal = ownerView && modalF && modalF->getNumber() != 0;
    NSWindow *win = [[NSWindow alloc]
        initWithContentRect:content
        styleMask:(NSWindowStyleMaskTitled | NSWindowStyleMaskClosable | (ownerF ? 0 : NSWindowStyleMaskResizable))
        backing:NSBackingStoreBuffered
        defer:(visible ? NO : YES)];
    [win setReleasedWhenClosed:NO];
    //  title W4 (Tony, 2026-11-22): the title is the form's title=; a form naming none is titled incant, as every window was
    [win setTitle:(titled && *titled) ? [NSString stringWithUTF8String:titled] : @"incant"];
    Layout *view = [[Layout alloc] initWithFrame:NSMakeRect(0, 0, content.size.width, content.size.height)];
    view->base = input;
    [win setContentView:view];
    gWindows.push_back({view, heldForm, visible, ownerView, modal});
    if ( ownerF ) {
        //  readFromTheWindow the resize word is the window's own style mask, read back, not what was asked for
        printf("=== popup window: %s %s%s, %s ===\n", input->groupBody->tag, ownerView ? "belongs to " : "has no owner window", ownerView ? ownerView->base->groupBody->tag : "",
               ([win styleMask] & NSWindowStyleMaskResizable) ? "resizable" : "no resize");
        if ( modal ) printf("=== popup window: %s is modal: %s takes no clicks while it is open ===\n", input->groupBody->tag, ownerView->base->groupBody->tag);
        fflush(stdout); }
    //  childAbove a shown popup of a shown window is its child: it stays above its form and moves with it (ruling 5). Unshown windows are tied by the record alone
    if ( ownerView && visible && ownerShown ) [[ownerView window] addChildWindow:win ordered:NSWindowAbove];
    //  closeKeeps a close keeps the window's frame for its form (keepFrame) and forgets the window; the last shown window closing stops the loop (loopCheck)
    [[NSNotificationCenter defaultCenter]
        addObserverForName:NSWindowWillCloseNotification
        object:win queue:nil
        usingBlock:^(NSNotification *note){ windowClosed(view); loopCheck(); }];
    return view;
}

/***************************************************************************
    THE WINDOW AS A DISPLAY (windows stroke 1). Layout.drawRect calls
    windowDrawForm: the third opener beside makeDisplay (a bitmap) and
    openPDF. It takes the context AppKit is drawing the view into, sets the
    floor's three transforms (y down, origin at the top field's x and y),
    puts the context in the top's pointer slot, hands it down, runs kant's
    drawWalk on the top, and clears the slot again -- the context is
    AppKit's and is gone when drawRect returns.
***************************************************************************/
void windowDrawForm(GroupItem *top, double height)
{
    if ( !top ) return;
    CGContextRef ctx = [[NSGraphicsContext currentContext] CGContext];
    GroupItem *utilities = GroupControl::groupController->getRegistry((char *)"Utilities");
    GroupItem *walk = utilities ? utilities->get((char *)"drawWalk") : 0;
    if ( !ctx || !walk ) {
        refusedSayF("windowDrawForm", top->groupBody->tag, "%s", ctx ? "no drawWalk in Utilities" : "no drawing context");
        return; }
    NSRect framed = getFrame(top);
    CGContextSaveGState(ctx);
    CGContextTranslateCTM(ctx, 0, height);
    CGContextScaleCTM(ctx, 1, -1);
    CGContextTranslateCTM(ctx, -framed.origin.x, -framed.origin.y);
    top->setPointer((void *)ctx);
    handDisplay(top, top);
    WindowRecord *drawn = windowHolding(top);
    runUnder(drawn ? drawn->held[2] : 0, top, walk);
    top->groupBody->gPointer = 0;
    top->groupBody->flags.isPointer = 0;
    CGContextRestoreGState(ctx);
}

static WindowRecord *windowHolding(GroupItem *top)
{
    if ( !top ) return 0;
    for ( WindowRecord &w : gWindows )
        if ( w.held[0] && w.held[0]->groupBody == top->groupBody ) return &w;
    //  byItsForm a window opened with a request is also found by the form that request names: the copy it holds changes at every redraw, the definition does not
    for ( WindowRecord &w : gWindows ) {
        GroupItem *formF = w.held[1] ? w.held[1]->get((char *)"form") : 0;
        GroupItem *form = (formF && isGROUP(formF->groupBody->flags.data)) ? formF->getGroup() : 0;
        if ( form && form->groupBody == top->groupBody ) return &w; }
    return 0;
}

/***************************************************************************
    readWindow(request): form:= the top field a window holds. AppKit draws
    that window's view -- its real drawRect -- into a fresh bitmap the size
    of the view, held by the request itself, so pixelAt reads it as it reads
    readPDF's. Nothing is shown.
***************************************************************************/
extern "C" GroupItem *readWindow(GroupItem *request)
{
    if ( !request ) return 0;
    GroupItem *formF = request->get((char *)"form");
    GroupItem *top = (formF && isGROUP(formF->groupBody->flags.data)) ? formF->getGroup() : 0;
    WindowRecord *w = windowHolding(top);
    if ( !w ) {
        refusedSayF("readWindow", request->groupBody->tag, "needs form:= a top field that a window holds");
        return 0; }
    @autoreleasepool {
        NSRect bounds = [w->view bounds];
        int wide = (int)bounds.size.width, high = (int)bounds.size.height;
        CGColorSpaceRef cs  = CGColorSpaceCreateDeviceRGB();
        CGContextRef    ctx = CGBitmapContextCreate(0, wide, high, 8, 0, cs, kCGImageAlphaPremultipliedLast);
        CGColorSpaceRelease(cs);
        if ( !ctx ) {
            refusedSayF("readWindow", request->groupBody->tag, "CGBitmapContextCreate failed");
            return 0; }
        NSGraphicsContext *into = [NSGraphicsContext graphicsContextWithCGContext:ctx flipped:NO];
        [w->view displayRectIgnoringOpacity:bounds inContext:into];
        printf("=== readWindow %s title [%s] size %dx%d ===\n", request->groupBody->tag, [[[w->view window] title] UTF8String], wide, high);
        fflush(stdout);
        request->setPointer((void *)ctx);
    }
    return request;
}

/***************************************************************************
    A CLICK FROM A POINT (windows stroke 2; W2, Tony 2026-11-22).
    windowClickAt turns a point in the view into the field under it on the
    laid-out copy the window holds -- blockContaining, the lowest field whose
    frame contains the point; the top itself when no member does -- and hands
    kant that field: Utilities' clickField selects it and fires, bubbling up
    the copy's parents. A point on no field fires nothing and says so.
    The view's y runs up and the form's runs down, and the copy's frames
    start at the top field's own x and y: both are undone here, once.
    mouseUp is AppKit's door to it. windowClick(request) is the fleet's:
    form:= the copy a window holds, px py a point counted from the view's
    top left as pixelAt counts; it makes a mouse-up event at that point and
    sends it to the view's own mouseUp, so the real road is the one tested.
    THE KEYS HELD AT MOUSE-UP (Tony's ask, 2026-12-19; Chati's trial):
    Utilities' shiftKeyed, controlKeyed and commandKeyed read 1 for a key
    that was down, 0 for one that was not, WHILE THE CLICK'S ACTIONS RUN, and
    read what they held before once the click is done. mouseUp hands the
    event's own keys; windowClick takes shift, control and command as bare
    words on its request and puts them on the event it makes.
    EXPERIMENT SWITCH, inert when unset, measurement only:
      WINDOW_CLICK_NOKEYS  the keys are not handed on (the state before this
                           stroke; the fleet rows' negative control).
***************************************************************************/
static const struct { const char *name; const char *word; NSEventModifierFlags mask; } kClickKeys[3] = {
    { "shiftKeyed",   "shift",   NSEventModifierFlagShift },
    { "controlKeyed", "control", NSEventModifierFlagControl },
    { "commandKeyed", "command", NSEventModifierFlagCommand } };

static void windowClickAt(Layout *view, NSPoint inView, NSEventModifierFlags keys)
{
    GroupItem *top = view->base;
    if ( !top ) return;
    //  underModal a window with a modal popup open takes no clicks: nothing fires, it says so, and a shown popup comes forward (ruling 3; one test here, not AppKit's modal loop)
    for ( WindowRecord &o : gWindows ) {
        if ( o.owner != view || !o.modal ) continue;
        printf("=== windowClick %s: under its modal popup %s, nothing fired ===\n", top->groupBody->tag, o.view->base ? o.view->base->groupBody->tag : "nothing");
        fflush(stdout);
        if ( o.shown ) [[o.view window] makeKeyAndOrderFront:nil];
        return; }
    //  clickEndsTheEdit a click that reaches the form is outside the editor (a click inside goes to the text view): the edit ends and writes, then the click goes on, on the copy laid out by the write
    if ( gEdit.text && gEdit.host == view ) {
        editFinish(true, "click");
        top = view->base;
        if ( !top ) return; }
    NSRect  framed = getFrame(top);
    double  down = [view bounds].size.height - inView.y;
    NSPoint p = NSMakePoint(inView.x + framed.origin.x, down + framed.origin.y);
    GroupItem *hit = contains(top, p) ? blockContaining(top, p) : 0;
    if ( !hit && contains(top, p) ) hit = top;
    printf("=== windowClick %s at (%g,%g): %s ===\n", top->groupBody->tag, inView.x, down, hit ? hit->groupBody->tag : "no field, nothing fired");
    fflush(stdout);
    if ( !hit ) return;
    GroupItem *utilities = GroupControl::groupController->getRegistry((char *)"Utilities");
    GroupItem *clicker = utilities ? utilities->get((char *)"clickField") : 0;
    if ( !clicker ) {
        refusedSayF("windowClick", top->groupBody->tag, "no clickField in Utilities");
        return; }
    WindowRecord *clicked = windowOf(view);
    //  keysForTheClick set for the click's actions, put back after: a click from inside a click's action (the fleet's door) leaves the outer click its own keys
    GroupItem *keyed[3];
    int        keyedWas[3];
    for ( int k = 0; k < 3; k++ ) {
        keyed[k] = getenv("WINDOW_CLICK_NOKEYS") ? 0 : utilities->get((char *)kClickKeys[k].name);
        if ( !keyed[k] ) continue;
        keyedWas[k] = keyed[k]->getCount();
        keyed[k]->setCount((keys & kClickKeys[k].mask) ? 1 : 0); }
    bool wasClicking = gClicking;
    gClicking = true;
    gEditAsked.set = false;
    runUnder(clicked ? clicked->held[2] : 0, hit, clicker);
    gClicking = wasClicking;
    for ( int k = 0; k < 3; k++ )
        if ( keyed[k] ) keyed[k]->setCount(keyedWas[k]);
    //  clickRedraws a window that knows its request lays out again after the click (clickShow's kin), so what the click changed, and the selection, show
    windowRelay(view);
    //  openAfterTheLayout an editor asked for during the click opens now, on the copy the click's layout made
    if ( gEditAsked.set ) {
        gEditAsked.set = false;
        if ( windowOf(view) ) editOpenNow(view, gEditAsked.form, gEditAsked.field, gEditAsked.spec);
        gEditAsked.spec = 0;
        free(gEditAsked.form);
        free(gEditAsked.field); }
}

/***************************************************************************
    THE EDIT KEYS (editing stroke 2, part B; fixit editKeysDead). A Cmd key
    is a key equivalent: AppKit offers it to the key window's views
    (performKeyEquivalent:) and then to the application's menu. incant has
    no menu, and a text view does not take Cmd-A itself, so in an open box
    the edit keys did nothing (Tony, 2026-12-02). The key now comes to the
    window's Layout -- the road a keyboard action in a form will take -- and
    with a box open in that window the Layout does it on the editor:
    Cmd-A select all, Cmd-C copy, Cmd-X cut, Cmd-V paste, Cmd-Z undo,
    Shift-Cmd-Z redo. Copy, cut and paste are plain text. With NO box open a
    key does nothing here and says nothing (not this stroke's).
    A window that is not shown (the fleet) uses a pasteboard of its own
    name, never the user's clipboard.
    EXPERIMENT SWITCHES, inert when unset, measurement only:
      WINDOW_EDIT_NOKEYS  the Layout does not take the key (the state before
                          this stroke; the fleet row's negative control).
      WINDOW_EDIT_NOMATCH the open box is not matched to kant's drawing (THE
                          LOOK: no line height, no raise, over the border,
                          no valign) -- the look rows' negative control.
***************************************************************************/
static bool editCommandKey(Layout *view, NSEvent *event)
{
    if ( !gEdit.text || gEdit.host != view || getenv("WINDOW_EDIT_NOKEYS") ) return false;
    NSEventModifierFlags flags = [event modifierFlags] & NSEventModifierFlagDeviceIndependentFlagsMask;
    if ( !(flags & NSEventModifierFlagCommand) || (flags & (NSEventModifierFlagControl | NSEventModifierFlagOption)) ) return false;
    NSString *typed = [[event charactersIgnoringModifiers] lowercaseString];
    if ( [typed length] != 1 ) return false;
    unichar key = [typed characterAtIndex:0];
    bool shift = (flags & NSEventModifierFlagShift) != 0;
    NSTextView *editor = gEdit.text;
    WindowRecord *w = windowOf(view);
    NSPasteboard *board = (w && w->shown) ? [NSPasteboard generalPasteboard] : [NSPasteboard pasteboardWithName:@"incantFleetPasteboard"];
    NSRange picked = [editor selectedRange];
    const char *did = 0;
    if ( key == 'a' && !shift ) { [editor selectAll:nil]; did = "select all"; }
    else if ( (key == 'c' || key == 'x') && !shift ) {
        if ( picked.length ) {
            [board clearContents];
            [board setString:[[editor string] substringWithRange:picked] forType:NSPasteboardTypeString];
            if ( key == 'x' ) [editor insertText:@"" replacementRange:picked]; }
        did = key == 'c' ? "copy" : "cut"; }
    else if ( key == 'v' && !shift ) {
        NSString *pasted = [board stringForType:NSPasteboardTypeString];
        if ( pasted ) [editor insertText:pasted replacementRange:picked];
        did = "paste"; }
    else if ( key == 'z' ) {
        NSUndoManager *undo = [editor undoManager];
        if ( shift ) { if ( [undo canRedo] ) [undo redo]; did = "redo"; }
        else         { if ( [undo canUndo] ) [undo undo]; did = "undo"; } }
    if ( !did ) return false;
    printf("=== window edit key: %s %s %s, now [%s] ===\n", gEdit.form, gEdit.field, did, [[editor string] UTF8String]);
    fflush(stdout);
    return true;
}

@interface Layout (Events)
- (void)mouseUp:(NSEvent *)event;
- (BOOL)performKeyEquivalent:(NSEvent *)event;
@end
@implementation Layout (Events)
- (void)mouseUp:(NSEvent *)event
{
    windowClickAt(self, [self convertPoint:[event locationInWindow] fromView:nil], [event modifierFlags]);
}
- (BOOL)performKeyEquivalent:(NSEvent *)event
{
    if ( editCommandKey(self, event) ) return YES;
    return [super performKeyEquivalent:event];
}
@end

extern "C" GroupItem *windowClick(GroupItem *request)
{
    if ( !request ) return 0;
    if ( keptForLater(request, 0) ) return request;
    GroupItem *formF = request->get((char *)"form"), *px = request->get((char *)"px"), *py = request->get((char *)"py");
    GroupItem *top = (formF && isGROUP(formF->groupBody->flags.data)) ? formF->getGroup() : 0;
    WindowRecord *w = windowHolding(top);
    if ( !w || !px || !py ) {
        refusedSayF("windowClick", request->groupBody->tag, "needs form:= a top field that a window holds, and px and py");
        return 0; }
    @autoreleasepool {
        NSPoint inView = NSMakePoint(px->getNumber(), [w->view bounds].size.height - py->getNumber());
        NSEventModifierFlags keys = 0;
        for ( int k = 0; k < 3; k++ )
            if ( request->get((char *)kClickKeys[k].word) ) keys |= kClickKeys[k].mask;
        NSEvent *up = [NSEvent mouseEventWithType:NSEventTypeLeftMouseUp
                                         location:[w->view convertPoint:inView toView:nil]
                                    modifierFlags:keys timestamp:0 windowNumber:[[w->view window] windowNumber]
                                          context:nil eventNumber:0 clickCount:1 pressure:0];
        [w->view mouseUp:up];
    }
    return request;
}

/***************************************************************************
    windowHold(request): held:= the copy a window holds now, form:= the
    copy it is to hold from here on (a fresh layout). (Not window:= -- window
    is a form attribute and marks the request at define.) The cell that keeps the
    form alive is rewritten, the view draws the new copy from its next draw,
    and the window is found by the new copy after this.
***************************************************************************/
extern "C" GroupItem *windowHold(GroupItem *request)
{
    if ( !request ) return 0;
    GroupItem *wasF = request->get((char *)"held"), *nowF = request->get((char *)"form");
    GroupItem *was = (wasF && isGROUP(wasF->groupBody->flags.data)) ? wasF->getGroup() : 0;
    GroupItem *now = (nowF && isGROUP(nowF->groupBody->flags.data)) ? nowF->getGroup() : 0;
    WindowRecord *w = windowHolding(was);
    NSRect asked = now ? getFrame(now) : NSZeroRect;
    if ( !w || asked.size.width < 1 || asked.size.height < 1 ) {
        refusedSayF("windowHold", request->groupBody->tag, "needs held:= a top field that a window holds and form:= a laid-out form");
        return 0; }
    w->held[0] = now;
    w->view->base = now;
    [w->view setNeedsDisplay:YES];
    return request;
}

/***************************************************************************
    windowResize(request): form:= the form a window shows (or the copy it
    holds) and frame:= a field holding width and height, and x and y if the
    window is to move. The fleet's resize: the window takes the size, then
    the view's own viewDidEndLiveResize is called, as AppKit calls it when a
    drag ends. windowClose(request): form:= likewise; the window is closed
    as its close button closes it.
***************************************************************************/
static WindowRecord *windowNamed(GroupItem *request, const char *who)
{
    GroupItem *formF = request ? request->get((char *)"form") : 0;
    GroupItem *top = (formF && isGROUP(formF->groupBody->flags.data)) ? formF->getGroup() : 0;
    WindowRecord *w = windowHolding(top);
    if ( !w ) refusedSayF(who, request ? request->groupBody->tag : "nothing", "needs form:= a form a window shows");
    return w;
}

extern "C" GroupItem *windowResize(GroupItem *request)
{
    if ( keptForLater(request, 1) ) return request;
    WindowRecord *w = windowNamed(request, "windowResize");
    if ( !w ) return 0;
    GroupItem *frameF = request->get((char *)"frame");
    GroupItem *frame = (frameF && isGROUP(frameF->groupBody->flags.data)) ? frameF->getGroup() : 0;
    GroupItem *wide = frame ? frame->get((char *)"width") : 0, *high = frame ? frame->get((char *)"height") : 0;
    if ( !wide || !high ) {
        refusedSayF("windowResize", request->groupBody->tag, "needs frame:= a field holding width and height");
        return 0; }
    @autoreleasepool {
        NSWindow *win = [w->view window];
        NSRect now = formFrame(w->view);
        GroupItem *x = frame->get((char *)"x"), *y = frame->get((char *)"y");
        NSRect want = NSMakeRect(x ? x->getNumber() : now.origin.x, y ? y->getNumber() : now.origin.y, wide->getNumber(), high->getNumber());
        want.origin.y = [[NSScreen mainScreen] frame].size.height - want.origin.y - want.size.height;
        [win setFrame:[win frameRectForContentRect:want] display:NO];
        [w->view viewDidEndLiveResize];
    }
    return request;
}

extern "C" GroupItem *windowClose(GroupItem *request)
{
    if ( keptForLater(request, 2) ) return request;
    WindowRecord *w = windowNamed(request, "windowClose");
    if ( !w ) return 0;
    @autoreleasepool { [[w->view window] close]; }
    return request;
}

/***************************************************************************
    windowEdit(request): form:= a form a window shows and field= the name of
    a field in it. Opens the editor on that field (EDITING, above). Called
    by Utilities' editOpen from a click, it waits for the click's layout.
    windowType(request): form:= and text=; the text goes through the open
    editor's own insertText:, at its selection. windowEditKey(request):
    form:= and key= return, escape, selectAll or delete, through the
    editor's own doCommandBySelector: (and space, typed as text). Each refuses by name a form whose
    window has no editor open. Both take `later`, as windowClick does.
***************************************************************************/
extern "C" GroupItem *windowEdit(GroupItem *request)
{
    WindowRecord *w = windowNamed(request, "windowEdit");
    if ( !w ) return 0;
    GroupItem *formF = request->get((char *)"form"), *nameF = request->get((char *)"field");
    char *name = nameF ? nameF->getText() : 0;
    if ( !name || !*name ) {
        refusedSayF("windowEdit", request->groupBody->tag, "needs field= the name of the field to edit");
        return 0; }
    const char *form = formF->getGroup()->groupBody->tag;
    //  insertsRefuse a text holding an insert ({...}: a typeset run, a poured name) shows something other than what it holds; it is not edited yet (ruling 5). on:= is the clicked field, read here and not kept
    GroupItem *onF = request->get((char *)"on");
    GroupItem *on = (onF && isGROUP(onF->groupBody->flags.data)) ? onF->getGroup() : 0;
    unsigned int onKind = on ? on->groupBody->flags.data : 0;
    char *onText = (on && (isSTRING(onKind) || isTOKEN(onKind))) ? on->getText() : 0;
    if ( onText && strchr(onText, '{') ) {
        refusedSayF("windowEdit", name, "in %s its text holds an insert ({...}); insert-bearing text is not edited yet; nothing opened", form);
        return 0; }
    //  clickedSpec the definition's field the clicked copy came from, taken only when it bears the name asked for
    GroupItem *spec = specOf(on);
    if ( spec && strcmp(spec->groupBody->tag, name) ) spec = 0;
    if ( gClicking ) {
        gEditAsked.form = strdup(form);
        gEditAsked.field = strdup(name);
        gEditAsked.spec = spec;
        gEditAsked.set = true;
        return request; }
    @autoreleasepool { if ( !editOpenNow(w->view, form, name, spec) ) return 0; }
    return request;
}

static NSTextView *editorNamed(GroupItem *request, const char *who)
{
    WindowRecord *w = windowNamed(request, who);
    if ( !w ) return nil;
    if ( !gEdit.text || gEdit.host != w->view ) {
        refusedSayF(who, request->groupBody->tag, "no edit is open in that form's window");
        return nil; }
    return gEdit.text;
}

extern "C" GroupItem *windowType(GroupItem *request)
{
    if ( keptForLater(request, 3) ) return request;
    NSTextView *editor = editorNamed(request, "windowType");
    if ( !editor ) return 0;
    GroupItem *textF = request->get((char *)"text");
    char *text = textF ? textF->getText() : 0;
    if ( !text ) {
        refusedSayF("windowType", request->groupBody->tag, "needs text= what to type");
        return 0; }
    @autoreleasepool {
        [editor insertText:[NSString stringWithUTF8String:text] replacementRange:[editor selectedRange]];
        printf("=== windowType %s %s: now [%s] ===\n", gEdit.form, gEdit.field, [[editor string] UTF8String]);
        fflush(stdout); }
    return request;
}

extern "C" GroupItem *windowEditKey(GroupItem *request)
{
    if ( keptForLater(request, 4) ) return request;
    NSTextView *editor = editorNamed(request, "windowEditKey");
    if ( !editor ) return 0;
    GroupItem *keyF = request->get((char *)"key");
    char *key = keyF ? keyF->getText() : 0;
    SEL command = 0;
    if ( key && !strcmp(key, "return") )            command = @selector(insertNewline:);
    else if ( key && !strcmp(key, "escape") )       command = @selector(cancelOperation:);
    else if ( key && !strcmp(key, "selectAll") )    command = @selector(selectAll:);
    else if ( key && !strcmp(key, "delete") )       command = @selector(deleteBackward:);
    //  spaceIsAKey a define drops a text's leading space, so windowType cannot type one; the space bar is its own key here
    else if ( key && !strcmp(key, "space") ) {
        @autoreleasepool {
            [editor insertText:@" " replacementRange:[editor selectedRange]];
            printf("=== windowEditKey %s %s: space, now [%s] ===\n", gEdit.form, gEdit.field, [[editor string] UTF8String]);
            fflush(stdout); }
        return request; }
    if ( !command ) {
        refusedSayF("windowEditKey", request->groupBody->tag, "needs key= return, escape, selectAll, delete or space");
        return 0; }
    @autoreleasepool {
        printf("=== windowEditKey %s %s: %s ===\n", gEdit.form, gEdit.field, key);
        fflush(stdout);
        [editor doCommandBySelector:command]; }
    return request;
}

/***************************************************************************
    windowCmdKey(request): form:= a form a window shows, key= one letter,
    and shift when Shift is held. The fleet's Cmd key: a key-down event with
    Command held is offered as AppKit offers a key equivalent -- to the
    window (its views' performKeyEquivalent:), then to the application's
    menu -- and the line says who took it. An unshown window is never the
    key window, so the application's own sendEvent: would not reach it;
    this is that routing, done by hand, and it is the only part not AppKit's.
***************************************************************************/
extern "C" GroupItem *windowCmdKey(GroupItem *request)
{
    if ( keptForLater(request, 5) ) return request;
    WindowRecord *w = windowNamed(request, "windowCmdKey");
    if ( !w ) return 0;
    GroupItem *keyF = request->get((char *)"key");
    char *key = keyF ? keyF->getText() : 0;
    if ( !key || strlen(key) != 1 ) {
        refusedSayF("windowCmdKey", request->groupBody->tag, "needs key= one letter");
        return 0; }
    @autoreleasepool {
        bool shift = request->get((char *)"shift") != 0;
        NSString *typed = [NSString stringWithUTF8String:key];
        NSEvent *down = [NSEvent keyEventWithType:NSEventTypeKeyDown location:NSZeroPoint
                                    modifierFlags:(NSEventModifierFlagCommand | (shift ? NSEventModifierFlagShift : 0)) timestamp:0
                                     windowNumber:[[w->view window] windowNumber] context:nil
                                       characters:typed charactersIgnoringModifiers:typed isARepeat:NO keyCode:0];
        const char *form = w->view->base ? w->view->base->groupBody->tag : "nothing";
        const char *took = "nothing took it";
        if ( [[w->view window] performKeyEquivalent:down] )                         took = "the window took it";
        else if ( [NSApp mainMenu] && [[NSApp mainMenu] performKeyEquivalent:down] )  took = "the menu took it";
        printf("=== windowCmdKey %s cmd-%s%s: %s ===\n", form, shift ? "shift-" : "", key, took);
        fflush(stdout); }
    return request;
}

/***************************************************************************
    windowRedraw(request): form:= a form a window shows (or the copy it
    holds). The window lays its form out again at the frame it has now and
    draws it, IN PLACE: it is not moved, not raised and not made key, where a
    second show brings it to the front (popups stroke 3: a popup's OK writes
    its form's definition, and that form's window shows the write at once).
    A window handed a bare copy has no request and keeps what it holds.
***************************************************************************/
extern "C" GroupItem *windowRedraw(GroupItem *request)
{
    WindowRecord *w = windowNamed(request, "windowRedraw");
    if ( !w ) return 0;
    Layout *view = w->view;
    printf("=== window redrawn in place: %s ===\n", view->base ? view->base->groupBody->tag : "nothing");
    fflush(stdout);
    windowRelay(view);
    return request;
}

/***************************************************************************
    displayDiff(request): first:= and second:= two fields that each hold a
    bitmap (readPDF's request, readWindow's request, a makeDisplay top).
    Compares them pixel for pixel and prints how many differ, by how much at
    most, and how many differ by more than 16 in some channel -- text drawn
    straight into a bitmap and text drawn through a PDF are antialiased
    apart, so the edges of glyphs differ a little and nothing else should.
***************************************************************************/
extern "C" GroupItem *displayDiff(GroupItem *request)
{
    if ( !request ) return 0;
    GroupItem *f[2] = { request->get((char *)"first"), request->get((char *)"second") };
    CGContextRef c[2] = { 0, 0 };
    for (int i = 0; i < 2; i++) {
        GroupItem *held = (f[i] && isGROUP(f[i]->groupBody->flags.data)) ? f[i]->getGroup() : 0;
        GroupItem *top = held ? displayOf(held) : 0;
        c[i] = top ? (CGContextRef)top->getPointer() : 0; }
    if ( !c[0] || !c[1] ) {
        refusedSayF("displayDiff", request->groupBody->tag, "needs first:= and second:= fields that each hold a bitmap");
        return 0; }
    size_t w = CGBitmapContextGetWidth(c[0]), h = CGBitmapContextGetHeight(c[0]);
    if ( w != CGBitmapContextGetWidth(c[1]) || h != CGBitmapContextGetHeight(c[1]) ) {
        printf("=== displayDiff %s sizes differ: %zux%zu and %zux%zu ===\n", request->groupBody->tag, w, h, CGBitmapContextGetWidth(c[1]), CGBitmapContextGetHeight(c[1]));
        fflush(stdout);
        return request; }
    unsigned char *a = (unsigned char *)CGBitmapContextGetData(c[0]), *b = (unsigned char *)CGBitmapContextGetData(c[1]);
    size_t ra = CGBitmapContextGetBytesPerRow(c[0]), rb = CGBitmapContextGetBytesPerRow(c[1]);
    long differ = 0, far = 0, inked = 0; int most = 0;
    for (size_t y = 0; y < h; y++)
        for (size_t x = 0; x < w; x++) {
            unsigned char *p = a + y * ra + x * 4, *q = b + y * rb + x * 4;
            int d = 0;
            for (int k = 0; k < 4; k++) { int e = abs((int)p[k] - (int)q[k]); if ( e > d ) d = e; }
            if ( p[0] != a[0] || p[1] != a[1] || p[2] != a[2] ) inked++;
            if ( d ) differ++;
            if ( d > 16 ) far++;
            if ( d > most ) most = d; }
    printf("=== displayDiff %s size %zux%zu pixels %zu; unlike the first's corner %ld; differing %ld, by more than 16: %ld, at most %d ===\n",
           request->groupBody->tag, w, h, w * h, inked, differ, far, most);
    fflush(stdout);
    return request;
}

/***************************************************************************
    displayInk(request): form:= a field that holds a bitmap (readWindow's
    request, readPDF's), and x y width height, a rectangle counted from the
    bitmap's top left. Says where the ink is in that rectangle: the box
    (left, right, top, bottom) of the pixels unlike the rectangle's own top
    left pixel by more than 64 in some channel, and how many there are.
    Editing stroke 2 reads a field drawn by kant and the same field with its
    editor open with it: text in the same place has the same box.
***************************************************************************/
extern "C" GroupItem *displayInk(GroupItem *request)
{
    if ( !request ) return 0;
    GroupItem *formF = request->get((char *)"form");
    GroupItem *held = (formF && isGROUP(formF->groupBody->flags.data)) ? formF->getGroup() : 0;
    GroupItem *top = held ? displayOf(held) : 0;
    CGContextRef c = top ? (CGContextRef)top->getPointer() : 0;
    GroupItem *part[4] = { request->get((char *)"x"), request->get((char *)"y"), request->get((char *)"width"), request->get((char *)"height") };
    if ( !c || !part[0] || !part[1] || !part[2] || !part[3] ) {
        refusedSayF("displayInk", request->groupBody->tag, "needs form:= a field that holds a bitmap, and x y width height");
        return 0; }
    long x0 = (long)part[0]->getNumber(), y0 = (long)part[1]->getNumber(), wide = (long)part[2]->getNumber(), high = (long)part[3]->getNumber();
    long w = CGBitmapContextGetWidth(c), h = CGBitmapContextGetHeight(c);
    if ( x0 < 0 || y0 < 0 || wide < 1 || high < 1 || x0 + wide > w || y0 + high > h ) {
        refusedSayF("displayInk", request->groupBody->tag, "the rectangle is not inside the bitmap (%ldx%ld)", w, h);
        return 0; }
    unsigned char *data = (unsigned char *)CGBitmapContextGetData(c);
    size_t row = CGBitmapContextGetBytesPerRow(c);
    unsigned char *base = data + y0 * row + x0 * 4;
    long left = -1, right = -1, upper = -1, lower = -1, inked = 0;
    for (long y = y0; y < y0 + high; y++)
        for (long x = x0; x < x0 + wide; x++) {
            unsigned char *p = data + y * row + x * 4;
            int d = 0;
            for (int k = 0; k < 3; k++) { int e = abs((int)p[k] - (int)base[k]); if ( e > d ) d = e; }
            if ( d <= 64 ) continue;
            inked++;
            if ( left < 0 || x < left ) left = x;
            if ( x > right ) right = x;
            if ( upper < 0 ) upper = y;
            lower = y; }
    printf("=== displayInk %s in %ld,%ld %ldx%ld: ink %ld, x %ld..%ld y %ld..%ld ===\n", request->groupBody->tag, x0, y0, wide, high, inked, left, right, upper, lower);
    fflush(stdout);
    return request;
}

/***************************************************************************
    A SECOND SHOW (Tony, 2026-11-23). Opening a form that a window already
    holds never makes a second window: the window it has is brought to the
    front (out of the dock first, if it was minimized) and laid out again, so
    it shows the form as it is now. Only a REQUEST is matched, by the form it
    names; a bare laid-out copy is a new thing each time and opens a window.
    A form whose window was closed is in no record, so it opens afresh, at
    its kept frame (windowLay reads formFrames).
***************************************************************************/
static bool alreadyOpen(GroupItem *request, bool visible)
{
    GroupItem *formF = request ? request->get((char *)"form") : 0;
    GroupItem *form = (formF && isGROUP(formF->groupBody->flags.data)) ? formF->getGroup() : 0;
    if ( !form ) return false;
    for ( WindowRecord &w : gWindows ) {
        GroupItem *heldF = w.held[1] ? w.held[1]->get((char *)"form") : 0;
        GroupItem *held = (heldF && isGROUP(heldF->groupBody->flags.data)) ? heldF->getGroup() : 0;
        if ( !held || held->groupBody != form->groupBody ) continue;
        Layout *view = w.view;
        bool shown = w.shown;
        printf("=== %s: %s is already open in a window; %s ===\n", visible ? "openWindow" : "windowOffscreen", form->groupBody->tag,
               shown ? "brought to the front" : "no second window");
        fflush(stdout);
        windowRelay(view);
        if ( shown ) {
            NSWindow *win = [view window];
            if ( [win isMiniaturized] ) [win deminiaturize:nil];
            [win makeKeyAndOrderFront:nil];
            [NSApp activateIgnoringOtherApps:YES]; }
        return true; }
    return false;
}

extern "C" GroupItem *windowOffscreen(GroupItem *input)
{
    @autoreleasepool {
        unsigned before = _dyld_image_count();
        GroupItem *request = isRequest(input) ? input : 0;
        if ( alreadyOpen(request, false) ) return input;
        GroupItem *top = request ? windowLayout(request, 0, 0) : input;
        if ( request && !top ) {
            refusedSayF("windowOffscreen", input->groupBody->tag, "its form was not laid out");
            return 0; }
        Layout *view = makeWindow(top, request, false);
        if ( !view ) return 0;
        [NSApp finishLaunching];
        NSEvent *e;
        while ( (e = [NSApp nextEventMatchingMask:NSEventMaskAny untilDate:nil inMode:NSDefaultRunLoopMode dequeue:YES]) ) [NSApp sendEvent:e];
        fprintf(stderr, "=== windowOffscreen: a window %g x %g, not shown ===\n",
                [view frame].size.width, [view frame].size.height);
        if ( getenv("WINDOW_IMAGES") ) fprintf(stderr, "=== windowOffscreen: images loaded %u before, %u after ===\n", before, _dyld_image_count());
    }
    return input;
}

extern "C" GroupItem *openWindow(GroupItem *input)
{
    @autoreleasepool {
        GroupItem *request = isRequest(input) ? input : 0;
        if ( alreadyOpen(request, true) ) return input;
        GroupItem *top = request ? windowLayout(request, 0, 0) : input;
        if ( request && !top ) {
            refusedSayF("openWindow", input->groupBody->tag, "its form was not laid out");
            return 0; }
        Layout *view = makeWindow(top, request, true);
        if ( !view ) return 0;
        NSWindow *win = [view window];
        [win makeKeyAndOrderFront:nil];
        [NSApp activateIgnoringOtherApps:YES];
        [win displayIfNeeded];
        printf("=== openWindow: %s shown; the loop starts when the script ends ===\n", top->groupBody->tag);
        fflush(stdout);
    }
    return input;
}

//  laterDrain the kept requests, in the order they were asked, done inside the running loop
static void laterDrain()
{
    gDraining = true;
    for (size_t i = 0; i < gLater.size(); i++) {
        GroupItem *request = gLater[i].second;
        if ( gLater[i].first == 0 )         windowClick(request);
        else if ( gLater[i].first == 1 )    windowResize(request);
        else if ( gLater[i].first == 3 )    windowType(request);
        else if ( gLater[i].first == 4 )    windowEditKey(request);
        else if ( gLater[i].first == 5 )    windowCmdKey(request);
        else                                windowClose(request); }
    gLater.clear();
    gDraining = false;
    loopCheck();
}

//  twoNames stop's exit is in an extern "C" function and main is not, so a declaration written inside each has that one's linkage: windowsRun is the C name, windowsRunAtEnd the C++ one
extern "C" void windowsRun()
{
    static bool ran;
    if ( ran || (!shownWindows() && gLater.empty()) ) return;
    ran = true;
    @autoreleasepool {
        [NSApplication sharedApplication];
        printf("=== window loop: started, %zu open, %d shown, %zu kept for later ===\n", gWindows.size(), shownWindows(), gLater.size());
        fflush(stdout);
        gLooping = true;
        dispatch_async(dispatch_get_main_queue(), ^{ laterDrain(); });
        [NSApp run];
        gLooping = false;
        printf("=== window loop: ended, %zu open ===\n", gWindows.size());
        fflush(stdout);
    }
}

void windowsRunAtEnd() { windowsRun(); }
//  exitFour the C++ name Layout's windowWillClose can declare inside an Objective-C method: the run's status (ruleActions runExitStatus; SEQ 875)
int windowsExitStatus() { return runExitStatus(); }

//  isWindowForm 1 when the form was written with the window attribute (markWindow set isWindow at its define), else 0. The attribute itself is not kept on the form, and kant has no accessor for the flag; show reads this to decide between a window and the PDF (Tony, 2026-11-22)
extern "C" GroupItem *isWindowForm(GroupItem *input)
{
    GroupItem *answer = new GroupItem((char *)"isWindowForm");
    answer->setCount(input && input->groupBody->flags.isWindow ? 1 : 0);
    return answer;
}
