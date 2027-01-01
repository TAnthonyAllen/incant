#include <Cocoa/Cocoa.h>
#include <string.h>
#include <stdio.h>
#include "OCroutines.h"
#include "StringRoutines.h"
#include "GroupItem.h"
#include "GroupRules.h"
#include "GroupControl.h"
#include "GroupBody.h"
#include "Layout.h"
#include "Stylish.h"
#include "GroupDraw.h"

void castShadow(GroupItem *field)
{
	
	GroupItem   *top = displayOf(field);
	CGContextRef ctx = top ? (CGContextRef)top->getPointer() : 0;
	if (!ctx) return;
	CGColorRef shade = CGColorCreateGenericRGB(0, 0, 0, 0.3);
	CGContextSetShadowWithColor(ctx, CGSizeMake(2, -2), 3, shade);
	CGColorRelease(shade);
	
}

extern "C" GroupItem *closePDF(GroupItem *request)
{
	
	if (!request) return 0;
	GroupItem *formF = request->get("form");
	GroupItem *top = (formF && isGROUP(formF->groupBody->flags.data)) ? formF->getGroup() : 0;
	CGContextRef ctx = top ? (CGContextRef)top->getPointer() : 0;
	if (!ctx) {
	::refusedSay("closePDF", request->groupBody->tag, "its form holds no open PDF");
	return 0; }
	CGPDFContextEndPage(ctx);
	CGPDFContextClose(ctx);
	CGContextRelease(ctx);
	//  noDangling the slot is cleared, so a later read finds no context rather than a released one
	top->groupBody->gPointer = 0;
	top->groupBody->flags.isPointer = 0;
	
	return request;
}

/*****************************************************************************
    displayBorder -- forms step 3. Strokes the field's border into the display
    its top handed down, built as displayFillRT is: one argument, the field's
    own drawing attributes read here in C++.

    WIDTH: border, topBorder, bottomBorder, leftBorder, rightBorder; a bare
    name is width 1, =n is width n. Naming any side draws only the sides
    named; a plain border draws all four. Any other value is refused by name:
    a border's value is its width (Tony, forms step 3 R1).
    COLOUR: strokeColor, the field's own first, then its style's, else black.
    PLACE: width sits INSIDE the frame -- each line is inset by half its width,
    so a field's drawing never spills onto a neighbour (R2).
    ROUNDED (step 9, SEQ 621): a plain border on a rounded field strokes the
    rounded outline, radius from roundedOf. Named sides on a rounded field are
    drawn straight, as before: that case is open (Tony, 2026-11-04).
    ROUNDED IS A BORDER (Tony, 2027-01-01): a field that names rounded and no
    border is stroked as a bare border is, one point wide, round the corners.
*****************************************************************************/
extern "C" GroupItem *displayBorder(GroupItem *field)
{
GroupItem 	*comp = 0;
NSColor 	*colour = 0;
char 		*value = 0;
	if ( !field )
		return 0;
	// ownThenStyle the field's own strokeColor first, then its style's; none at all is black (forms step 3 R1)
	comp = field->get("strokeColor");
	if ( comp )
		{
		value = comp->getText();
		if ( isGROUP(comp->groupBody->flags.data) )
			colour = ::setColor(comp->getGroup());
		else
		if ( *value == '#' )
			colour = ::setColor(comp);
		else	colour = getColor(value);
		if ( !colour )
			{
			 { char why[512]; ::snprintf(why,sizeof(why),"%s names no colour that could be realised",comp->groupBody->tag); ::refusedSay("displayBorder", field->groupBody->tag, why); } 
			return 0;
			}
		}
	
	NSRect       framed = ::getFrame(field);
	GroupItem   *top    = displayOf(field);
	CGContextRef ctx    = top ? (CGContextRef)top->getPointer() : 0;
	if (!ctx) {
	::refusedSay("displayBorder", field->groupBody->tag, "no display; call makeDisplay first");
	return 0; }
	const char *bad = 0;
	auto widthOf = [&](const char *name, CGFloat *w) -> int {
	GroupItem *side = field->get((char*)name);
	if (!side) return 0;
	unsigned int d = side->groupBody->flags.data;
	if (isCOUNT(d))         *w = side->getCount();
	else if (isNUMBER(d))   *w = side->getNumber();
	else if (!d)            *w = 1;
	else { bad = name; return -1; }
	return *w > 0 ? 1 : 0; };
	CGFloat wAll = 0, wT = 0, wB = 0, wL = 0, wR = 0;
	int all = widthOf("border", &wAll);
	int t = widthOf("topBorder", &wT), b = widthOf("bottomBorder", &wB);
	int l = widthOf("leftBorder", &wL), r = widthOf("rightBorder", &wR);
	if (bad) {
	{ char why[512]; ::snprintf(why,sizeof(why),"%s's value is not a width",bad); ::refusedSay("displayBorder", field->groupBody->tag, why); }
	return 0; }
	int plain = 0;
	if (!t && !b && !l && !r) {
	//  roundedIsABorder rounded alone draws the line too, one point wide as a bare border does (Tony, 2027-01-01); border=N beside it gives the width, and a border written 0 still draws none
	if (all <= 0) {
	if (field->get((char*)"border") || roundedAsk(field, 1) <= 0) return field;
	all = 1;
	wAll = 1; }
	plain = 1;
	t = b = l = r = 1;
	wT = wB = wL = wR = wAll; }
	//  asFillDoes a named colour's components go in as displayFillRT hands its own; no colour named is black
	CGFloat cr = 0, cg = 0, cb = 0, ca = 1;
	if (comp) [colour getRed:&cr green:&cg blue:&cb alpha:&ca];
	//  shadowWholeBorder a border that carries the field's shadow is drawn inside one saved state; every return below restores it
	int     shaded = shadowPart(field) == 2;
	CGFloat alpha  = opacityOf(field);
	int     saved  = shaded || alpha < 1;
	if (saved)  CGContextSaveGState(ctx);
	if (alpha < 1) CGContextSetAlpha(ctx, alpha);
	if (shaded) castShadow(field);
	CGContextSetRGBStrokeColor(ctx, cr, cg, cb, ca);
	CGContextSetLineCap(ctx, kCGLineCapButt);
	CGFloat x0 = framed.origin.x, y0 = framed.origin.y;
	CGFloat x1 = x0 + framed.size.width, y1 = y0 + framed.size.height;
	//  roundedPlainOnly a plain border on a rounded field follows the corners, inside the frame; named sides stay straight (open, Tony 2026-11-04)
	CGFloat radius = plain ? roundedOf(field) : 0;
	if (radius > framed.size.width / 2)     radius = framed.size.width / 2;
	if (radius > framed.size.height / 2)    radius = framed.size.height / 2;
	if (radius > 0 && framed.size.width > wAll && framed.size.height > wAll) {
	CGRect  box   = CGRectMake(x0 + wAll / 2, y0 + wAll / 2, framed.size.width - wAll, framed.size.height - wAll);
	CGFloat inner = radius - wAll / 2;
	if (inner < 0) inner = 0;
	CGPathRef path = CGPathCreateWithRoundedRect(box, inner, inner, NULL);
	CGContextSetLineWidth(ctx, wAll);
	CGContextAddPath(ctx, path);
	CGContextStrokePath(ctx);
	CGPathRelease(path);
	if (saved) CGContextRestoreGState(ctx);
	return field; }
	//  insideTheFrame each side's line is inset by half its width, and runs the frame's whole length (R2)
	auto side = [&](CGFloat w, CGFloat ax, CGFloat ay, CGFloat bx, CGFloat by) {
	CGContextSetLineWidth(ctx, w);
	CGContextBeginPath(ctx);
	CGContextMoveToPoint(ctx, ax, ay);
	CGContextAddLineToPoint(ctx, bx, by);
	CGContextStrokePath(ctx); };
	if (t > 0) side(wT, x0, y0 + wT / 2, x1, y0 + wT / 2);
	if (b > 0) side(wB, x0, y1 - wB / 2, x1, y1 - wB / 2);
	if (l > 0) side(wL, x0 + wL / 2, y0, x0 + wL / 2, y1);
	if (r > 0) side(wR, x1 - wR / 2, y0, x1 - wR / 2, y1);
	if (saved) CGContextRestoreGState(ctx);
	
	return field;
}

extern "C" GroupItem *displayFillRT(GroupItem *field)
{
GroupItem 	*comp = 0;
NSColor 	*colour = 0;
char 		*value = 0;
	if ( !field )
		return 0;
	// ownFill the field's own fill first, never a parent's: fill is not inherited (SEQ 549 R0, R1)
	comp = field->get("fill");
	if ( !comp )
		{
		 ::refusedSay("displayFill", field->groupBody->tag, "it names no fill"); 
		return 0;
		}
	// heldNotName := draws the field it holds; a # value is parsed where it sits; any other value is a name, looked up at draw (Tony, SEQ 535 R1, SEQ 549 R0)
	value = comp->getText();
	if ( isGROUP(comp->groupBody->flags.data) )
		colour = ::setColor(comp->getGroup());
	else
	if ( *value == '#' )
		colour = ::setColor(comp);
	else	colour = getColor(value);
	if ( !colour )
		{
		 { char why[512]; ::snprintf(why,sizeof(why),"%s names no colour that could be realised",comp->groupBody->tag); ::refusedSay("displayFill", field->groupBody->tag, why); } 
		return 0;
		}
	
	NSRect       framed = ::getFrame(field);
	GroupItem   *top    = displayOf(field);
	CGContextRef ctx    = top ? (CGContextRef)top->getPointer() : 0;
	if (!ctx) {
	::refusedSay("displayFill", field->groupBody->tag, "no display; call makeDisplay first");
	return 0; }
	CGFloat r = 0, g = 0, b = 0, a = 0;
	[colour getRed:&r green:&g blue:&b alpha:&a];
	CGContextSetRGBFillColor(ctx, r, g, b, a);
	CGRect  box    = CGRectMake(framed.origin.x, framed.origin.y, framed.size.width, framed.size.height);
	CGFloat radius = roundedOf(field);
	int     shaded = shadowPart(field) == 1;
	CGFloat alpha  = opacityOf(field);
	int     saved  = shaded || alpha < 1;
	if (saved)  CGContextSaveGState(ctx);
	if (alpha < 1) CGContextSetAlpha(ctx, alpha);
	if (shaded) castShadow(field);
	//  halfTheShortSide a radius past half the short side is drawn at half: Core Graphics asserts on a larger one
	if (radius > box.size.width / 2)    radius = box.size.width / 2;
	if (radius > box.size.height / 2)   radius = box.size.height / 2;
	if (radius > 0) {
	CGPathRef path = CGPathCreateWithRoundedRect(box, radius, radius, NULL);
	CGContextAddPath(ctx, path);
	CGContextFillPath(ctx);
	CGPathRelease(path); }
	else CGContextFillRect(ctx, box);
	if (saved) CGContextRestoreGState(ctx);
	
	return field;
}

/*****************************************************************************
    displayImage -- forms step 8, the first image (Tony, 2026-11-10, SEQ 609).
    Draws an image file in a field's frame, into the display its top handed
    down. ONE argument, a request kant's drawImage fills afresh on every call
    (utilities): field:= the field (frame and display), source:= the field
    whose own string is the file's path (the image attribute), fit:= the fit
    rule. The only fit is fill, and none named is fill: the image is scaled to
    cover the frame keeping its shape, centred, and cropped at the frame.
    Refuses by name and draws nothing: no field or source, no display, a file
    that cannot be read as an image, a fit that is not fill.
    A line per call on stdout says what was used -- the file, the image's
    pixel size, the fit, and the rectangle drawn -- so a row compares values.
    THE KEPT PICTURE (SEQ 851, 2026-12-07): a file is decoded once a run and
    kept by its path, so two fields naming one file share it. Each call asks
    the disk for the file's number, size and change time; any of the three
    differing, or the file gone, drops the kept one and reads the file again.
    INCANT_PICTURE_SAID set says each read on stderr; INCANT_PICTURE_NOT_KEPT
    set keeps nothing (the row's control).
*****************************************************************************/
extern "C" GroupItem *displayImage(GroupItem *request)
{
	
	if (!request) return 0;
	GroupItem *fieldSlot = request->get("field"), *sourceSlot = request->get("source");
	GroupItem *field  = (fieldSlot && isGROUP(fieldSlot->groupBody->flags.data)) ? fieldSlot->getGroup() : 0;
	GroupItem *source = (sourceSlot && isGROUP(sourceSlot->groupBody->flags.data)) ? sourceSlot->getGroup() : 0;
	if (!field || !source) {
	::refusedSay("displayImage", request->groupBody->tag, "needs field:= and source:=");
	return 0; }
	GroupItem   *top = displayOf(field);
	CGContextRef ctx = top ? (CGContextRef)top->getPointer() : 0;
	if (!ctx) {
	::refusedSay("displayImage", field->groupBody->tag, "no display; call makeDisplay first");
	return 0; }
	//  fitOf fill is the one fit; a slot holding no group means fill; any other name is refused, nothing drawn (R5)
	GroupItem *fitSlot = request->get("fit");
	GroupItem *fitNode = (fitSlot && isGROUP(fitSlot->groupBody->flags.data)) ? fitSlot->getGroup() : 0;
	if (fitNode) {
	char *named = fitNode->getText();
	if (!named || ::strcmp(named,"fill")) {
	{ char why[512]; ::snprintf(why,sizeof(why),"its fit=%s is not fill, the only fit",named ? named : ""); ::refusedSay("displayImage", field->groupBody->tag, why); }
	return 0; } }
	unsigned int kind = source->groupBody->flags.data;
	char *path = (isSTRING(kind) || isTOKEN(kind)) ? source->getText() : 0;
	//  keptPicture a picture is decoded once and kept by path; a file whose number, size or change time differs is read again
	static NSMutableDictionary *keptImages = nil, *keptStamps = nil;
	if (!keptImages) { keptImages = [[NSMutableDictionary alloc] init]; keptStamps = [[NSMutableDictionary alloc] init]; }
	NSString  *key   = (path && *path) ? [NSString stringWithUTF8String:path] : nil;
	NSDictionary *onDisk = key ? [[NSFileManager defaultManager] attributesOfItemAtPath:key error:NULL] : nil;
	NSString  *stamp = onDisk
	? [NSString stringWithFormat:@"%lu %llu %.7f", (unsigned long)[onDisk fileSystemFileNumber], (unsigned long long)[onDisk fileSize], [[onDisk fileModificationDate] timeIntervalSinceReferenceDate]] : nil;
	NSImage   *loaded = nil;
	if (stamp && [[keptStamps objectForKey:key] isEqualToString:stamp]) loaded = [[keptImages objectForKey:key] retain];
	else {
	if (key) { [keptImages removeObjectForKey:key]; [keptStamps removeObjectForKey:key]; }
	loaded = key ? [[NSImage alloc] initWithContentsOfFile:key] : nil;
	if (loaded && stamp && !::getenv("INCANT_PICTURE_NOT_KEPT")) { [keptImages setObject:loaded forKey:key]; [keptStamps setObject:stamp forKey:key]; }
	if (::getenv("INCANT_PICTURE_SAID")) ::fprintf(stderr,"=== displayImage read %s from its file ===\n", path ? path : "(no path)"); }
	CGImageRef image  = loaded ? [loaded CGImageForProposedRect:NULL context:nil hints:nil] : 0;
	if (!image) {
	{ char why[512]; ::snprintf(why,sizeof(why),"cannot read an image from %s",path ? path : "(no path)"); ::refusedSay("displayImage", field->groupBody->tag, why); }
	if (loaded) [loaded release];
	return 0; }
	NSRect  framed = ::getFrame(field);
	CGFloat iw = CGImageGetWidth(image), ih = CGImageGetHeight(image);
	//  fillFit the larger of the two ratios covers the frame; the overhang is split evenly and cropped
	CGFloat wr = framed.size.width / iw, hr = framed.size.height / ih, scale = wr > hr ? wr : hr;
	CGFloat dw = iw * scale, dh = ih * scale;
	CGFloat dx = framed.origin.x + (framed.size.width - dw) / 2, dy = framed.origin.y + (framed.size.height - dh) / 2;
	CGContextSaveGState(ctx);
	CGContextClipToRect(ctx, CGRectMake(framed.origin.x, framed.origin.y, framed.size.width, framed.size.height));
	//  uprightImage the top's context is flipped (y down); this turns the image the right way up, and only it
	CGContextTranslateCTM(ctx, dx, dy + dh);
	CGContextScaleCTM(ctx, 1, -1);
	CGContextDrawImage(ctx, CGRectMake(0, 0, dw, dh), image);
	CGContextRestoreGState(ctx);
	::printf("=== displayImage %s file %s pixels %gx%g fit fill drawn %gx%g at %g,%g ===\n",
	field->groupBody->tag, path, (double)iw, (double)ih, (double)dw, (double)dh, (double)dx, (double)dy);
	::fflush(stdout);
	[loaded release];
	
	return request;
}

/*****************************************************************************
    DS-6 — THE MINIMAL DISPLAY. 2026-08-06.

    Two of the GD ruling's four things, and only two: A BITMAP CONTEXT and a
    CURRENT-STYLE SLOT. The pen and the measure method are explicitly OUT --
    they belong to drawText's day, and naming them here as absent is what keeps
    this a seed of the ruled design rather than a rival to it.

    IT LIVES ON A GroupItem, WHICH IS WHY THERE ARE NO STATICS. The
    CGBitmapContext goes in the node's object slot -- the same slot getTextView
    already uses for its editor and setColor uses for its realised NSColor -- so
    "the display" is an ordinary field you can pass, attach and look up. No
    global current-display, nothing to reset between runs, and the display is
    findable by every mechanism a GroupItem is findable by.

    THE CURRENT-STYLE SLOT IS THE NODE'S `style` ATTRIBUTE, and per FR-2a it
    NAMES A STYLE GroupItem THAT HOLDS COMPONENTS AS ATTRIBUTES -- `fillColor`,
    `strokeColor`, and whatever later commands need. A draw method reads a
    NAMED COMPONENT (styleComponent below), never the style's own text.

    ⚠ SG, 2026-08-06: THIS REPLACED A DEGENERATE SLOT, and the reason is the
    whole point of converting before `line` rather than after. The first cut had
    the style attribute's text name a colour DIRECTLY -- so the style WAS one
    colour. That is sufficient for fill, which needs exactly one, and it is why
    the fill specimen could be small. It cannot express a second component, so
    `line` (which needs a stroke colour) would have forced an ad-hoc
    `strokeColor` attribute beside it and shipped a SECOND styling convention --
    DS-6's rival-design failure, arriving one command after the fence was aimed
    at it. One command is a conversion; three is a migration.

    The colour is parsed when it is drawn, with nothing kept (Tony, SEQ 535 R1): a
    component holding a field reads that field; a quoted component names one.

    COORDINATES (step 1 toward the first PDF, Tony, 2026-11-07): the top field
    opens the one context and sets it, once, to draw in the form's own
    coordinates: y down from the top, the origin at the top field's x and y. So
    every field fills its own frame as it stands and lands at page coordinates;
    no field below the top knows about the flip. The top then hands the context
    down: each descendant gets a `display` PROPERTY holding the top field, and
    displayOf finds the context through it. A property, not an attribute, so the
    form's definition is unchanged (Tony, SEQ ___ R0). Not the pointer slot:
    gPointer shares its union with gText, so a context there would destroy a
    child's text.
*****************************************************************************/
/*  displayOf the field whose pointer slot holds the drawing context: the field
    itself if it opened one, else the top field its `display` property holds.  */
GroupItem *displayOf(GroupItem *field)
{
GroupItem 	*hold = 0;
	if ( field->groupBody->flags.isPointer )
		return field;
	hold = field->getProperty("display");
	if ( hold && isGROUP(hold->groupBody->flags.data) )
		return hold->getGroup();
	return 0;
}

/*****************************************************************************
    displayPath -- a form draws a path (Tony's ruling of 2026-12-22 15:38;
    Topics/drawing item 5). ONE argument, a request kant's drawPath fills
    afresh on every call (utilities): field:= the field (its display),
    points:= a list of numbers, x then y, in page coordinates, already
    resolved in kant from the template the field names; fill:= and stroke:=
    the template's FilL and StrokE, each read as displayFillRT reads a fill.
    The floor only replays: move to the first point, a line to each of the
    rest, close, fill and/or stroke (width 1). open, when it holds a count
    that is not 0 (the template's EndPatH), leaves the STROKE unclosed: the
    line from the last point back to the first is not drawn; the fill closes
    all the same. Refuses by name and draws
    nothing: no field or points, no display, fewer than three points, neither
    a fill nor a stroke, a colour that cannot be realised.
    A line per call on stdout says what was used, so a row compares values.
*****************************************************************************/
extern "C" GroupItem *displayPath(GroupItem *request)
{
	
	if (!request) return 0;
	auto held = [](GroupItem *slot) -> GroupItem* { return (slot && isGROUP(slot->groupBody->flags.data)) ? slot->getGroup() : 0; };
	GroupItem *field = held(request->get("field")), *points = held(request->get("points"));
	if (!field || !points) {
	::refusedSay("displayPath", request->groupBody->tag, "needs field:= and points:=");
	return 0; }
	GroupItem   *top = displayOf(field);
	CGContextRef ctx = top ? (CGContextRef)top->getPointer() : 0;
	if (!ctx) {
	::refusedSay("displayPath", field->groupBody->tag, "no display; call makeDisplay first");
	return 0; }
	enum { maxNumbers = 4096 };
	static double at[maxNumbers];
	int count = 0, dropped = 0;
	for (GroupItem *node = points->groupBody->groupList ? points->nextGroup(0) : 0; node; node = node->nextInParent) {
	unsigned int d = node->groupBody->flags.data;
	if (!isCOUNT(d) && !isNUMBER(d)) continue;
	if (count >= maxNumbers) { dropped++; continue; }
	at[count++] = isCOUNT(d) ? (double)node->getCount() : node->getNumber(); }
	int pairs = count / 2;
	if (pairs < 3 || dropped) {
	{ char why[512]; ::snprintf(why,sizeof(why),dropped ? "its path has more than %d points" : "its path has %d points; a closed path needs three",dropped ? maxNumbers / 2 : pairs); ::refusedSay("displayPath", field->groupBody->tag, why); }
	return 0; }
	//  asFillDoes a slot's colour is read as displayFillRT reads a fill: := the field held, a # value where it sits, any other value a name
	int refused = 0;
	auto colourOf = [&](const char *slot, const char *word) -> NSColor* {
	GroupItem *comp = held(request->get((char*)slot));
	if (!comp) return 0;
	NSColor *colour = 0;
	if (isGROUP(comp->groupBody->flags.data)) colour = ::setColor(comp->getGroup());
	else { char *value = comp->getText(); colour = (value && *value == '#') ? ::setColor(comp) : ::getColor(value); }
	if (!colour) {
	char why[512]; ::snprintf(why,sizeof(why),"its path's %s names no colour that could be realised",word);
	::refusedSay("displayPath", field->groupBody->tag, why);
	refused = 1; }
	return colour; };
	NSColor *fill = colourOf("fill","FilL"), *stroke = colourOf("stroke","StrokE");
	if (refused) return 0;
	if (!fill && !stroke) {
	::refusedSay("displayPath", field->groupBody->tag, "its path names neither FilL nor StrokE");
	return 0; }
	CGMutablePathRef path = CGPathCreateMutable();
	CGPathMoveToPoint(path, NULL, at[0], at[1]);
	for (int k = 1; k < pairs; k++) CGPathAddLineToPoint(path, NULL, at[2 * k], at[2 * k + 1]);
	//  endPath an open path's stroke stops at the last point; the fill below closes it for itself
	GroupItem *openSlot = request->get("open");
	int open = openSlot && isCOUNT(openSlot->groupBody->flags.data) && openSlot->getCount() != 0;
	if (!open) CGPathCloseSubpath(path);
	CGContextSaveGState(ctx);
	CGFloat r = 0, g = 0, b = 0, a = 0;
	if (fill) {
	[fill getRed:&r green:&g blue:&b alpha:&a];
	CGContextSetRGBFillColor(ctx, r, g, b, a);
	CGContextAddPath(ctx, path);
	CGContextFillPath(ctx); }
	if (stroke) {
	[stroke getRed:&r green:&g blue:&b alpha:&a];
	CGContextSetRGBStrokeColor(ctx, r, g, b, a);
	CGContextSetLineWidth(ctx, 1);
	CGContextAddPath(ctx, path);
	CGContextStrokePath(ctx); }
	CGContextRestoreGState(ctx);
	CGPathRelease(path);
	::printf("=== displayPath %s points %d fill %s stroke %s first %g,%g last %g,%g ===\n",
	field->groupBody->tag, pairs, fill ? "yes" : "no", stroke ? (open ? "open" : "yes") : "no", at[0], at[1], at[2 * pairs - 2], at[2 * pairs - 1]);
	::fflush(stdout);
	
	return request;
}

/*****************************************************************************
    drawSpans -- the text floor (forms step 5; typesetting T1, 2026-11-12,
    Clay's pre-pass design). Draws a field's text in its frame, into the
    display its top handed down. ONE argument, a request kant's drawText fills
    afresh on every call (utilities): field:= the field (frame and display),
    source:= the field whose own string is the text, spans:= the span list
    kant's typeset built from that text, runs = how many runs it opened, and
    font:= color:= align:= valign:= italic:= bold:= as kant resolved them for the
    field. A slot written `= 0` holds no group and means none: the font is
    then Helvetica 12, the colour black.
    THE FLOOR RESOLVES NOTHING AND PARSES NOTHING. The span list is
    paragraphs, each a list of spans; a span is its text plus the font,
    colour, italic and bold kant resolved for it (a slot at 0 means the field's)
    and space: 0 for none, 1 for a gap after it, 2 for a line break after
    it, or a holder to a width in points (a style's space); and indent, the
    spaces the text puts before the span when it starts a line. The source
    is read only to refuse.

    WRAP at word boundaries, wrapped lines not indented; a line that does not
    fit the frame's height is not drawn, so the last line drawn ends on a
    space; a single word wider than the frame is kept whole and clipped at the
    frame edge (R1). Either case warns once, naming the field. The inset is a
    fixed 4 points (R3). align: left, center, right or justify; justify leaves
    a paragraph's last line left. valign: top, center or bottom; the block of
    lines that fit is counted first, then moved down as one inside the inset.
    One line's height stands between two paragraphs, or paragraphGap:= points
    in its place when the request holds it (2026-12-31); none before the first
    paragraph a call draws and none after the last. Not for a literal text.
    A line per call on stdout says what was used -- font, colour, lines drawn,
    characters drawn, and what follows the last drawn word -- so a row
    compares values (H4).
    lineHeight:= (pour lines stroke 1, 2026-12-26) is the distance from one
    baseline to the next, in points, in place of the font's own; the first
    line stays where the font's ascent puts it.
    MEASURE: measure = a width in points (0 draws). Nothing is painted and no
    display is needed: the same line loop counts the lines the text breaks
    into at that width and writes back needs = the height in whole points a
    frame must have for all of them to be drawn, and lineCount. Its stdout
    line is measureSpans.
    LITERAL: literal = 1 (pour lines stroke 2, the ruling of 2026-12-26). The
    text is drawn as written: kant hands it over unread, with no span list,
    and the floor cuts it at line ends only. A line is never wrapped, indented
    or trimmed, so indents, runs of spaces, tabs and braces are the text's
    own; a blank line is a line; a line end at the very end ends its line and
    starts none. A line wider than the frame is cut at the frame and warned
    by field and line number. The paragraph table and its limit of 48 are not
    used. A measure counts the same lines. Both stdout lines end in literal.
    ONWARD (the alongside pour, 2026-12-29; Tony's ruling of 10:03). A text
    that goes on in another field is one span list read by two calls. Each
    call answers where it stopped: remains = 1 when text is left, and then
    stopPara and stopAt, a paragraph of the span list and a character in it.
    The next call is handed those as fromPara and fromAt and starts there,
    at the top of its own frame, in its own font. A measure takes high =,
    a height in points, and then stops where a frame that high would. hushed
    = 1 leaves out the does-not-fit warning: the text goes on elsewhere.
    Not for a literal text.
*****************************************************************************/
extern "C" GroupItem *drawSpans(GroupItem *request)
{
	
	if (!request) return 0;
	//  heldBy follows a slot through holders to the first node that is not one; a slot holding no group gives null
	auto heldBy = [](GroupItem *slot) -> GroupItem* {
	GroupItem *node = slot;
	int hops = 0;
	while (node && isGROUP(node->groupBody->flags.data) && hops < 4) { node = node->getGroup(); hops++; }
	return hops ? node : 0; };
	GroupItem *fieldSlot = request->get("field"), *sourceSlot = request->get("source");
	GroupItem *field  = (fieldSlot && isGROUP(fieldSlot->groupBody->flags.data)) ? fieldSlot->getGroup() : 0;
	GroupItem *source = (sourceSlot && isGROUP(sourceSlot->groupBody->flags.data)) ? sourceSlot->getGroup() : 0;
	if (!field || !source) {
	::refusedSay("drawSpans", request->groupBody->tag, "needs field:= and source:=");
	return 0; }
	unsigned int kind = source->groupBody->flags.data;
	//  oneLevel the text is the source's own string; a source that holds a group is a group inside a group
	if (isGROUP(kind)) {
	::refusedSay("drawSpans", field->groupBody->tag, "its text is a group holding a group; one level only");
	return 0; }
	//  aNumberShows a field holding a count or a number is drawn as print prints it, its percent sign with it, and measured the same; whether it holds one is asked of its KIND, never of its count, since a string has a count too, its length (Tony, 2026-12-31 15:47 and 16:00)
	int numeric = isCOUNT(kind) || isNUMBER(kind);
	if (!isSTRING(kind) && !isTOKEN(kind) && !numeric) return request;
	//  topText a top's pointer slot shares its union with the text slot, so a top that holds a display and a string has lost the string
	if (source->groupBody->flags.isPointer) {
	::refusedSay("drawSpans", source->groupBody->tag, "a top keeps its display in its text slot; put the text on a child");
	return 0; }
	//  measureAsked measure = a width in points: the line loop below counts and paints nothing, and its answer is written back into needs and lineCount
	auto pointsOf = [](GroupItem *node) -> double {
	if (!node) return 0;
	unsigned int d = node->groupBody->flags.data;
	return isCOUNT(d) ? (double)node->getCount() : isNUMBER(d) ? node->getNumber() : 0; };
	double measureWide = pointsOf(request->get("measure"));
	int measuring = measureWide > 0;
	GroupItem *needsSlot = request->get("needs"), *countSlot = request->get("lineCount");
	//  onwardAsked where to start and what to answer (the alongside pour): a slot that is absent or holds no count reads 0, and nothing is written back to a slot that is absent
	double measureHigh = pointsOf(request->get("high"));
	int fromPara = (int)pointsOf(request->get("fromPara")), quiet = pointsOf(request->get("hushed")) != 0;
	long fromAt = (long)pointsOf(request->get("fromAt")), stopAt = 0;
	int stopPara = 0;
	if (measuring) { if (needsSlot) needsSlot->setCount(0); if (countSlot) countSlot->setCount(0); }
	//  literalAsked literal = 1 (pour lines stroke 2, Tony's ruling of 2026-12-26 16:34): the text is drawn as written. kant did not read it; the floor cuts it at line ends and reads nothing else
	GroupItem *literalSlot = request->get("literal");
	int literal = (literalSlot && isCOUNT(literalSlot->groupBody->flags.data) && literalSlot->getCount() != 0);
	char *text = source->getText();
	//  itsOwnCopy getText prints a number into malloc memory; the floor keeps its own copy for this call and frees that one
	char printedNumber[48];
	if (numeric && text) {
	snprintf(printedNumber, sizeof printedNumber, "%s", text);
	free(text);
	text = printedNumber; }
	if (!text || !*text) return request;
	CGContextRef ctx = 0;
	if (!measuring) {
	GroupItem *top = displayOf(field);
	ctx = top ? (CGContextRef)top->getPointer() : 0;
	if (!ctx) {
	::refusedSay("drawSpans", field->groupBody->tag, "no display; call makeDisplay first");
	return 0; } }
	GroupItem *fontNode = heldBy(request->get("font")), *colorNode = heldBy(request->get("color"));
	NSFont *font = fontNode ? ::getFont(fontNode) : 0;
	if (!font) font = [NSFont fontWithName:@"Helvetica" size:12];
	//  asFillDoes a colour entry is read as displayFillRT reads one; none named is black (R2)
	NSColor *colour = 0;
	if (colorNode) {
	char *value = colorNode->getText();
	colour = (value && *value == '#') ? ::setColor(colorNode) : ::getColor(value); }
	CGFloat cr = 0, cg = 0, cb = 0, ca = 1;
	if (colour) [colour getRed:&cr green:&cg blue:&cb alpha:&ca];
	//  alignOf left, center, right or justify as kant resolved it; none is left; any other value is refused by name and drawn left (R0, R3)
	GroupItem  *alignNode = heldBy(request->get("align"));
	const char *align = "left";
	if (alignNode) {
	char *named = alignNode->getText();
	if (named && (!::strcmp(named,"left") || !::strcmp(named,"center") || !::strcmp(named,"right") || !::strcmp(named,"justify")))
	align = named;
	else { char why[512]; ::snprintf(why,sizeof(why),"its align=%s is not left, center, right or justify; drawn left",named ? named : ""); ::refusedSay("drawSpans", field->groupBody->tag, why); } }
	int alignKind = !::strcmp(align,"center") ? 1 : !::strcmp(align,"right") ? 2 : !::strcmp(align,"justify") ? 3 : 0;
	//  valignOf top, center or bottom as kant resolved it; none is top; any other value is refused by name and drawn top (SEQ 605 R1)
	GroupItem  *valignNode = heldBy(request->get("valign"));
	const char *valign = "top";
	if (valignNode) {
	char *named = valignNode->getText();
	if (named && (!::strcmp(named,"top") || !::strcmp(named,"center") || !::strcmp(named,"bottom")))
	valign = named;
	else { char why[512]; ::snprintf(why,sizeof(why),"its valign=%s is not top, center or bottom; drawn top",named ? named : ""); ::refusedSay("drawSpans", field->groupBody->tag, why); } }
	int valignKind = !::strcmp(valign,"center") ? 1 : !::strcmp(valign,"bottom") ? 2 : 0;
	CTFontRef ct = (CTFontRef)font;
	//  italicTrait italic is a text property kant resolved (SEQ 624): the nearest field naming it decides; italic=off is off, anything else is on. The family's italic face, by trait; a family with none warns by name and draws upright
	GroupItem *italicNode = heldBy(request->get("italic"));
	int italic = 0;
	CTFontRef slanted = 0;
	if (italicNode) {
	unsigned int d = italicNode->groupBody->flags.data;
	char *word = (isSTRING(d) || isTOKEN(d)) ? italicNode->getText() : 0;
	italic = !(word && !::strcmp(word,"off")); }
	if (italic) {
	slanted = CTFontCreateCopyWithSymbolicTraits(ct, 0, NULL, kCTFontItalicTrait, kCTFontItalicTrait);
	if (slanted) ct = slanted;
	else {
	italic = 0;
	::fprintf(stderr,"drawSpans: WARNING %s -- its font has no italic face; drawn upright\n", field->groupBody->tag); } }
	//  boldTrait bold is a style word as italic is (Tony, 2026-12-29): the nearest field naming it decides; bold=off takes the trait off even a bold font, anything else puts it on; unsaid (-1) the font stands as it is. A family with no bold face warns by name and is drawn as it is
	auto saysOn = [&](GroupItem *node) -> int {
	if (!node) return -1;
	unsigned int d = node->groupBody->flags.data;
	char *word = (isSTRING(d) || isTOKEN(d)) ? node->getText() : 0;
	return !(word && !::strcmp(word,"off")); };
	int boldSaid = saysOn(heldBy(request->get("bold")));
	CTFontRef heavy = 0;
	if (boldSaid >= 0) {
	heavy = CTFontCreateCopyWithSymbolicTraits(ct, 0, NULL, boldSaid ? kCTFontBoldTrait : 0, kCTFontBoldTrait);
	if (heavy) ct = heavy;
	else { if (boldSaid) ::fprintf(stderr,"drawSpans: WARNING %s -- its font has no bold face; drawn as it is\n", field->groupBody->tag); boldSaid = -1; } }
	//  spansOnly typesetting T1 (2026-11-12): kant's typeset split the text into paragraphs and spans and resolved each span's style; the floor
	//  joins a paragraph's spans into one attributed string, a space after each span that carries one, and breaks and paints it
	//  fixedRoom a plain array: 48 paragraphs; text past that is dropped with a warning (this generated file carries no container header)
	enum { maxParas = 48 };
	struct Para { NSString *str; NSMutableAttributedString *as; CTTypesetterRef ts; int styled; };
	static Para paras[maxParas];
	int nParas = 0, dropped = 0;
	GroupItem *spanList = heldBy(request->get("spans"));
	GroupItem *runsSlot = request->get("runs");
	int runCount = (runsSlot && isCOUNT(runsSlot->groupBody->flags.data)) ? (int)runsSlot->getCount() : 0;
	//  heldOrNone a span's style slot holds the field kant resolved, or 0 for none
	auto slotOf = [&](GroupItem *span, const char *name) -> GroupItem* { return heldBy(span->get((char*)name)); };
	CGColorSpaceRef runSpace = CGColorSpaceCreateDeviceRGB();
	CGFloat baseComps[4] = {cr, cg, cb, ca};
	CGColorRef baseColour = CGColorCreate(runSpace, baseComps);
	//  literalHasNoSpans a literal text is never joined from spans, whatever the request holds
	for (GroupItem *paraNode = (!literal && spanList && spanList->groupBody->groupList) ? spanList->nextGroup(0) : 0; paraNode; paraNode = paraNode->nextInParent) {
	if (!paraNode->groupBody->groupList) continue;
	if (nParas >= maxParas) { dropped = 1; break; }
	Para pa; pa.ts = 0; pa.styled = 0;
	for (GroupItem *span = paraNode->nextGroup(0); span; span = span->nextInParent)
	if (slotOf(span,"font") || slotOf(span,"color") || slotOf(span,"italic") || slotOf(span,"bold")) pa.styled = 1;
	//  ownColour a paragraph holding a styled span carries the field's colour as its own attribute: drawing a coloured span leaves the context's fill colour changed, and text that takes its colour from the context would then be drawn in the span's
	NSDictionary *plain = pa.styled ? @{ (id)kCTFontAttributeName: (id)ct, (id)kCTForegroundColorAttributeName: (id)baseColour }
	: @{ (id)kCTFontAttributeName: (id)ct, (id)kCTForegroundColorFromContextAttributeName: @YES };
	pa.as = [[NSMutableAttributedString alloc] init];
	for (GroupItem *span = paraNode->nextGroup(0); span; span = span->nextInParent) {
	unsigned int sd = span->groupBody->flags.data;
	char *piece = (isSTRING(sd) || isTOKEN(sd)) ? span->getText() : 0;
	if (!piece || !*piece) continue;
	NSString *pieceStr = [NSString stringWithUTF8String:piece];
	if (!pieceStr) continue;
	NSMutableDictionary *attrs = [NSMutableDictionary dictionaryWithDictionary:plain];
	GroupItem *spanFontNode = slotOf(span,"font"), *spanColorNode = slotOf(span,"color"), *spanItalic = slotOf(span,"italic");
	int wantBold = saysOn(slotOf(span,"bold"));
	if (wantBold < 0) wantBold = boldSaid;
	if (spanFontNode || spanItalic || wantBold >= 0) {
	//  spanFace the span's font, or the field's upright one; italic as the span says, else as the field does; bold the same way, after it, in the face and size it stands in
	CTFontRef face = spanFontNode ? (CTFontRef)::getFont(spanFontNode) : 0;
	if (!face) face = (CTFontRef)font;
	int wantItalic = italic;
	if (spanItalic) {
	unsigned int d = spanItalic->groupBody->flags.data;
	char *word = (isSTRING(d) || isTOKEN(d)) ? spanItalic->getText() : 0;
	wantItalic = !(word && !::strcmp(word,"off")); }
	CTFontRef made = wantItalic ? CTFontCreateCopyWithSymbolicTraits(face, 0, NULL, kCTFontItalicTrait, kCTFontItalicTrait)
	: CTFontCreateCopyWithSymbolicTraits(face, 0, NULL, 0, kCTFontItalicTrait);
	if (made) { attrs[(id)kCTFontAttributeName] = (id)made; CFRelease(made); }
	else {
	attrs[(id)kCTFontAttributeName] = (id)face;
	if (wantItalic) ::fprintf(stderr,"drawSpans: WARNING %s -- the font of a run has no italic face; drawn upright\n", field->groupBody->tag); }
	if (wantBold >= 0) {
	CTFontRef stood = (CTFontRef)attrs[(id)kCTFontAttributeName];
	CTFontRef thick = CTFontCreateCopyWithSymbolicTraits(stood, 0, NULL, wantBold ? kCTFontBoldTrait : 0, kCTFontBoldTrait);
	if (thick) { attrs[(id)kCTFontAttributeName] = (id)thick; CFRelease(thick); }
	else if (wantBold) ::fprintf(stderr,"drawSpans: WARNING %s -- the font of a run has no bold face; drawn as it is\n", field->groupBody->tag); } }
	if (spanColorNode) {
	char *value = spanColorNode->getText();
	NSColor *rc = (value && *value == '#') ? ::setColor(spanColorNode) : ::getColor(value);
	if (rc) {
	CGFloat comps[4] = {0, 0, 0, 1};
	[rc getRed:&comps[0] green:&comps[1] blue:&comps[2] alpha:&comps[3]];
	CGColorRef cgc = CGColorCreate(runSpace, comps);
	[attrs removeObjectForKey:(id)kCTForegroundColorFromContextAttributeName];
	attrs[(id)kCTForegroundColorAttributeName] = (id)cgc;
	CGColorRelease(cgc); } }
	//  lineIndent indent = n: the span starts a line that the text indents by n spaces. They are drawn as no-break spaces in the span's own style: a line's leading plain spaces are skipped (noIndent), these are not, and they are a space wide
	GroupItem *indentSlot = span->get("indent");
	int indent = (indentSlot && isCOUNT(indentSlot->groupBody->flags.data)) ? (int)indentSlot->getCount() : 0;
	if (indent > 0) {
	if (indent > 120) indent = 120;
	unichar pad[120];
	for (int k = 0; k < indent; k++) pad[k] = 0x00A0;
	NSString *padStr = [NSString stringWithCharacters:pad length:indent];
	NSAttributedString *padPart = [[NSAttributedString alloc] initWithString:padStr attributes:attrs];
	[pa.as appendAttributedString:padPart];
	[padPart release]; }
	NSAttributedString *part = [[NSAttributedString alloc] initWithString:pieceStr attributes:attrs];
	[pa.as appendAttributedString:part];
	[part release];
	//  spaceAfter the gap after a span is one space in the span's own style; a style's space (points, or a percent of that space) is reached by kerning it
	GroupItem *spaceSlot = span->get("space");
	if (spaceSlot && span->nextInParent) {
	GroupItem *wide = heldBy(spaceSlot);
	int gap = wide ? 1 : (isCOUNT(spaceSlot->groupBody->flags.data) && spaceSlot->getCount() != 0);
	//  lineBreakAfter space = 2: one line end followed the span in the text, and the line ends there (editing stroke 2, 2026-12-02). The break is a line-end character in the paragraph's own string, which the typesetter breaks at
	if (gap && !wide && spaceSlot->getCount() == 2) {
	NSAttributedString *breakPart = [[NSAttributedString alloc] initWithString:@"\n" attributes:attrs];
	[pa.as appendAttributedString:breakPart];
	[breakPart release];
	gap = 0; }
	if (gap) {
	if (wide && (isCOUNT(wide->groupBody->flags.data) || isNUMBER(wide->groupBody->flags.data))) {
	CTFontRef gapFont = (CTFontRef)attrs[(id)kCTFontAttributeName];
	UniChar sp = ' '; CGGlyph glyph = 0; CGSize adv = CGSizeZero;
	CTFontGetGlyphsForCharacters(gapFont, &sp, &glyph, 1);
	CTFontGetAdvancesForGlyphs(gapFont, kCTFontOrientationHorizontal, &glyph, &adv, 1);
	double want = isCOUNT(wide->groupBody->flags.data) ? (double)wide->getCount() : wide->getNumber();
	//  spaceUnits spelled like the form attribute (Tony, 2026-11-12): a bare number is points, N% is a percent of the font's own space width; none set is that width, 100%
	if (wide->groupBody->flags.isPercent) want = adv.width * want / 100.0;
	attrs[(id)kCTKernAttributeName] = @(want - adv.width); }
	NSAttributedString *gapPart = [[NSAttributedString alloc] initWithString:@" " attributes:attrs];
	[pa.as appendAttributedString:gapPart];
	[gapPart release]; } } }
	if (![pa.as length]) { [pa.as release]; continue; }
	pa.str = [pa.as string];
	pa.ts = CTTypesetterCreateWithAttributedString((CFAttributedStringRef)pa.as);
	paras[nParas++] = pa; }
	CGColorRelease(baseColour);
	CGColorSpaceRelease(runSpace);
	if (dropped) ::fprintf(stderr,"drawSpans: WARNING %s -- more than 48 paragraphs; the rest are not drawn\n", field->groupBody->tag);
	if (!nParas && !literal) { if (slanted) CFRelease(slanted); if (heavy) CFRelease(heavy); return request; }
	//  unboundedWhenMeasuring a measure has the asked width and no foot, so every line is counted
	NSRect  framed = measuring ? NSMakeRect(0, 0, measureWide, measureHigh > 0 ? measureHigh : 10000000) : ::getFrame(field);
	CGFloat inset = 4;
	CGFloat x0 = framed.origin.x + inset, width = framed.size.width - 2 * inset;
	CGFloat bottom = framed.origin.y + framed.size.height - inset;
	CGFloat asc = CTFontGetAscent(ct), desc = CTFontGetDescent(ct), lineH = asc + desc + CTFontGetLeading(ct);
	//  lineHeightSet baseline to baseline in points, as the field or a field above it says (a style's arrives merged); none is the font's own
	GroupItem *lineNode = heldBy(request->get("lineHeight"));
	CGFloat lineSet = pointsOf(lineNode);
	if (lineNode && lineSet <= 0) {
	::refusedSay("drawSpans", field->groupBody->tag, "its lineHeight is not a number of points above 0; the font's own is used");
	lineSet = 0; }
	if (lineSet > 0) lineH = lineSet;
	//  paragraphGapSet points between two paragraphs, in place of the whole line that stands there (Tony, 2026-12-31 15:17); unsaid it is that line, and 0 is said
	GroupItem *gapNode = heldBy(request->get("paragraphGap"));
	CGFloat gapSet = pointsOf(gapNode);
	int gapSaid = gapNode != 0;
	if (gapSaid && (gapSet < 0 || !(isCOUNT(gapNode->groupBody->flags.data) || isNUMBER(gapNode->groupBody->flags.data)))) {
	::refusedSay("drawSpans", field->groupBody->tag, "its paragraphGap is not a number of points, 0 or more; a whole line is used");
	gapSaid = 0; }
	CGFloat baseline = framed.origin.y + inset + asc, foot = 0;
	int lines = 0, tooWide = 0, clipped = 0;
	long drawn = 0, total = 0;
	for (int p = 0; p < nParas; p++) total += [paras[p].str length];
	//  startPartWay the characters before the start are another field's: they are not drawn here and not counted here
	if (fromPara < 0 || literal) fromPara = 0;
	if (fromPara > nParas) fromPara = nParas;
	if (fromAt < 0 || literal) fromAt = 0;
	if (fromPara < nParas && fromAt > (long)[paras[fromPara].str length]) fromAt = [paras[fromPara].str length];
	for (int p = 0; p < fromPara; p++) total -= [paras[p].str length];
	if (fromPara < nParas) total -= fromAt;
	//  literalCut one line for each line end; a line end at the very end of the text ends its line and starts none, so a blank last line is two line ends
	NSString *literalText = literal ? [NSString stringWithUTF8String:text] : nil;
	NSMutableArray *literalLines = literalText ? [NSMutableArray arrayWithArray:[literalText componentsSeparatedByString:@"\n"]] : nil;
	if ([literalLines count] > 1 && ![[literalLines lastObject] length]) [literalLines removeLastObject];
	if (literal) total = [literalText length];
	//  lineBreak the characters of the line that starts here: a word boundary that fits the width, or a whole word with no space to break at
	auto lineBreak = [&](Para &pa, CFIndex from) -> CFIndex {
	CFIndex len = [pa.str length];
	CFIndex n = CTTypesetterSuggestLineBreak(pa.ts, from, width);
	if (n < 1) n = 1;
	//  endsAtABreak a line that ends at a line-end character is whole: it is not stretched to the next space
	if ([pa.str characterAtIndex:from + n - 1] == '\n') return n;
	BOOL spaced = NO;
	for (CFIndex i = from; i < from + n; i++) if ([pa.str characterAtIndex:i] == ' ') { spaced = YES; break; }
	if (!spaced && from + n < len && [pa.str characterAtIndex:from + n - 1] != '-') {
	CFIndex e = from + n;
	while (e < len && [pa.str characterAtIndex:e] != ' ') e++;
	n = e - from; }
	return n; };
	//  blockFirst center and bottom count the lines that fit, then move the whole block down inside the inset; the same lines fit after the move.
	//  A blank line stands between two paragraphs and counts as a line of the block
	if (valignKind && !measuring) {
	int fit = 0, full = 0;
	CGFloat line0 = baseline, gaps = 0;
	for (int p = fromPara; p < nParas && !full; p++) {
	Para &pa = paras[p];
	CFIndex len = [pa.str length], at = (p == fromPara) ? fromAt : 0;
	int inPara = at > 0;
	if (p && fit) { if (gapSaid) { line0 += gapSet; gaps += gapSet; } else { line0 += lineH; fit++; } }
	while (at < len) {
	if (inPara) while (at < len && [pa.str characterAtIndex:at] == ' ') at++;
	if (at >= len) break;
	if (line0 + desc > bottom) { full = 1; break; }
	at += lineBreak(pa, at);
	fit++; inPara++;
	line0 += lineH; } }
	//  literalBlock a literal text's block is its lines that fit, blank ones counted
	for (NSUInteger i = 0; i < [literalLines count] && line0 + desc <= bottom; i++) { fit++; line0 += lineH; }
	if (fit) {
	CGFloat spare = (framed.size.height - 2 * inset) - ((fit - 1) * lineH + gaps + asc + desc);
	if (spare > 0) baseline += (valignKind == 1) ? spare / 2 : spare; } }
	if (ctx) {
	CGContextSaveGState(ctx);
	//  clipAtFrame a word wider than the frame is cut at the frame's edge, never beyond it (R1)
	CGContextClipToRect(ctx, CGRectMake(framed.origin.x, framed.origin.y, framed.size.width, framed.size.height));
	CGContextSetRGBFillColor(ctx, cr, cg, cb, ca);
	//  textShadow a field that names shadow and draws no fill and no border shadows its text (SEQ 622 R3); the restore below ends it
	if (shadowPart(field) == 3) castShadow(field);
	//  textOpacity the field's own opacity, as its fill and border take it; the restore below ends it
	CGFloat alpha = opacityOf(field);
	if (alpha < 1) CGContextSetAlpha(ctx, alpha);
	//  uprightGlyphs the top's context is flipped (y down); this turns the glyphs the right way up, and only them
	CGContextSetTextMatrix(ctx, CGAffineTransformMakeScale(1, -1)); }
	//  afterLastWord what follows the last word drawn: a space, the end of the text, more of the same word, or a paragraph not begun
	const char *next = "end";
	int parasDrawn = 0;
	for (int p = fromPara; p < nParas && !clipped; p++) {
	Para &pa = paras[p];
	CFIndex first = (p == fromPara) ? fromAt : 0;
	CFIndex len = [pa.str length], start = first;
	//  midParagraph a start inside a paragraph is the start of a wrapped line
	int inPara = first > 0;
	//  blankLineBetween one line's height stands between two paragraphs
	if (p && lines) baseline += gapSaid ? gapSet : lineH;
	while (start < len) {
	//  noIndent a wrapped line starts at its first character that is not a space
	if (inPara) while (start < len && [pa.str characterAtIndex:start] == ' ') start++;
	if (start >= len) break;
	//  wholeLines a line that does not fit the frame's height is not drawn
	if (baseline + desc > bottom) { clipped = 1; break; }
	CFIndex n = lineBreak(pa, start);
	CTLineRef line = CTTypesetterCreateLine(pa.ts, CFRangeMake(start, n));
	//  tallRun a line holding a run in a taller font is moved down by the difference, so it does not sit on the line above.
	//  setLinesStay with lineHeight written the baselines are exactly that far apart and a taller run moves nothing (Tony, 2026-12-26 16:34)
	CGFloat lineAsc = 0, lineDesc = 0, lineLead = 0;
	double lineWide = CTLineGetTypographicBounds(line, &lineAsc, &lineDesc, &lineLead);
	if (pa.styled && lineAsc > asc && lineSet <= 0) {
	baseline += lineAsc - asc;
	if (baseline + desc > bottom) { CFRelease(line); clipped = 1; break; } }
	if (lineWide - CTLineGetTrailingWhitespaceWidth(line) > width) tooWide = 1;
	//  alignLine within the inset: center and right flush the line; justify stretches every line but its paragraph's last (R1)
	CGFloat offset = 0;
	CFIndex rest = start + n;
	while (rest < len && [pa.str characterAtIndex:rest] == ' ') rest++;
	//  brokenLineNotStretched a line ended by a line break is left as a paragraph's last line is: not justified
	if (alignKind == 3 && rest < len && [pa.str characterAtIndex:start + n - 1] != '\n') {
	CTLineRef justified = CTLineCreateJustifiedLine(line, 1.0, width);
	if (justified) { CFRelease(line); line = justified; } }
	else if (alignKind == 1 || alignKind == 2) {
	offset = CTLineGetPenOffsetForFlush(line, alignKind == 1 ? 0.5 : 1.0, width);
	if (offset < 0) offset = 0; }
	if (ctx) {
	CGContextSetTextPosition(ctx, x0 + offset, baseline);
	CTLineDraw(line, ctx); }
	CFRelease(line);
	lines++; inPara++;
	start += n;
	//  footOfTheLine the fit test above, turned round: a frame this high from its top is the least that draws this line
	foot = baseline + desc + inset - framed.origin.y;
	baseline += lineH;
	}
	drawn += start - first;
	if (start > first) parasDrawn++;
	if (start < len) {
	clipped = 1;
	stopPara = p; stopAt = start;
	//  a paragraph none of which was drawn: the text stopped at the blank line before it
	if (!start) next = "paragraph";
	else {
	CFIndex k = start - 1;
	while (k >= 0 && [pa.str characterAtIndex:k] == ' ') k--;
	next = ([pa.str characterAtIndex:k + 1] == ' ') ? "space" : "word";
	//  afterABreak the text stopped at a line break: what follows is a line not begun
	if ([pa.str characterAtIndex:start - 1] == '\n') next = "line"; } }
	}
	//  literalLines each line is one typeset line in the field's font, never wrapped and never indented or trimmed: indents, runs of spaces, tabs and braces are the text's own.
	//  A blank line is a line. A line wider than the frame is cut by the frame's clip and counted for the warning below
	int wideLines = 0, firstWide = 0;
	if (literal) {
	NSDictionary *plain = @{ (id)kCTFontAttributeName: (id)ct, (id)kCTForegroundColorFromContextAttributeName: @YES };
	long at = 0;
	NSUInteger count = [literalLines count];
	for (NSUInteger i = 0; i < count; i++) {
	NSString *one = [literalLines objectAtIndex:i];
	if (baseline + desc > bottom) { clipped = 1; next = "line"; break; }
	if ([one length]) {
	NSAttributedString *as = [[NSAttributedString alloc] initWithString:one attributes:plain];
	CTLineRef line = CTLineCreateWithAttributedString((CFAttributedStringRef)as);
	double lineWide = CTLineGetTypographicBounds(line, NULL, NULL, NULL);
	if (lineWide - CTLineGetTrailingWhitespaceWidth(line) > width) { if (!wideLines) firstWide = (int)i + 1; wideLines++; }
	CGFloat offset = 0;
	if (alignKind == 1 || alignKind == 2) {
	offset = CTLineGetPenOffsetForFlush(line, alignKind == 1 ? 0.5 : 1.0, width);
	if (offset < 0) offset = 0; }
	if (ctx) {
	CGContextSetTextPosition(ctx, x0 + offset, baseline);
	CTLineDraw(line, ctx); }
	CFRelease(line);
	[as release]; }
	lines++;
	at += [one length] + 1;
	drawn = at > total ? total : at;
	foot = baseline + desc + inset - framed.origin.y;
	baseline += lineH; } }
	if (ctx) CGContextRestoreGState(ctx);
	int paraCount = nParas;
	for (int p = 0; p < nParas; p++) { CFRelease(paras[p].ts); [paras[p].as release]; }
	//  whereItStopped answered by a draw and by a measure alike, so the field that goes on starts where this one ended
	{ GroupItem *moreSlot = request->get("remains"), *paraSlot = request->get("stopPara"), *atSlot = request->get("stopAt");
	if (moreSlot) moreSlot->setCount((clipped && !literal) ? 1 : 0);
	if (paraSlot) paraSlot->setCount(stopPara);
	if (atSlot)   atSlot->setCount(stopAt); }
	char onward[96] = "";
	if (fromPara || fromAt) ::snprintf(onward, sizeof onward, " from %d %ld", fromPara, fromAt);
	//  measureAnswer the height is in whole points, rounded up, so one point less cuts the last line
	if (measuring) {
	int needs = (int)ceil(foot);
	if (needsSlot) needsSlot->setCount(needs);
	if (countSlot) countSlot->setCount(lines);
	char within[96] = "";
	if (measureHigh > 0) ::snprintf(within, sizeof within, " high %g stop %d %ld", measureHigh, stopPara, stopAt);
	::printf("=== measureSpans %s width %g lines %d characters %ld of %ld needs %d%s%s%s ===\n", field->groupBody->tag, measureWide, lines, drawn, total, needs, literal ? " literal" : "", onward, within);
	::fflush(stdout);
	if (slanted) CFRelease(slanted); if (heavy) CFRelease(heavy);
	return request; }
	//  literalWide a literal line never wraps: the first one cut by the frame is named by its number, with how many there are
	if (wideLines)
	::fprintf(stderr,"drawSpans: WARNING %s -- line %d is wider than its frame and is cut at the frame; a literal line does not wrap (%d such)\n", field->groupBody->tag, firstWide, wideLines);
	if ((drawn < total && !quiet) || tooWide)
	::fprintf(stderr,"drawSpans: WARNING %s -- %s; %ld of %ld characters drawn\n", field->groupBody->tag,
	tooWide ? "a word wider than its frame is clipped at the frame" : "its text does not fit its frame", drawn, total);
	int bold = (CTFontGetSymbolicTraits(ct) & kCTFontBoldTrait) ? 1 : 0;
	CFStringRef family = CTFontCopyFamilyName(ct);
	//  italicSuffix the trace says italic only when the drawn face has the trait, so every other line reads as it did
	int slant = (CTFontGetSymbolicTraits(ct) & kCTFontItalicTrait) ? 1 : 0;
	//  typesetSuffix paragraphs and runs are said only when the text has more than one paragraph or any run, so every other line reads as it did
	char typeset[64] = "";
	if (literal) ::snprintf(typeset, sizeof typeset, " literal");
	else if (paraCount > 1 || runCount) ::snprintf(typeset, sizeof typeset, " paragraphs %d of %d runs %d", parasDrawn, paraCount, runCount);
	::printf("=== drawSpans %s font %s %g %d color r%d g%d b%d lines %d drawn %ld of %ld next %s valign %s align %s%s%s%s ===\n",
	field->groupBody->tag, [(NSString*)family UTF8String], (double)CTFontGetSize(ct), bold,
	(int)lrint(cr * 255), (int)lrint(cg * 255), (int)lrint(cb * 255), lines, drawn, total, next, valign, align, slant ? " italic" : "", typeset, onward);
	::fflush(stdout);
	CFRelease(family);
	if (slanted) CFRelease(slanted); if (heavy) CFRelease(heavy);
	
	return request;
}

/*******************************************************************************
	blockContaining now lives in Stylish.twk (2026-07-02 dedup — was defined
    twice, causing a duplicate-symbol link error; Stylish's version is current).
*******************************************************************************/
/****************************************************************************
	Get the frame struct for the group passed in.
****************************************************************************/
extern "C" NSRect getFrame(GroupItem *item)
{
GroupItem 	*x = item->getLabelGroup("x");
GroupItem 	*y = item->getLabelGroup("y");
GroupItem 	*width = item->getLabelGroup("width");
GroupItem 	*height = item->getLabelGroup("height");
NSRect 		framed;
	framed.origin.x = x ? x->getNumber() : 0.0;
	framed.origin.y = y ? y->getNumber() : 0.0;
	framed.size.width = width ? width->getNumber() : 0.0;
	framed.size.height = height ? height->getNumber() : 0.0;
	return framed;
}

/*  handDisplay the top hands its context down: every descendant's `display`
    property holds the top field (an existing one is re-aimed, not doubled).  */
void handDisplay(GroupItem *field, GroupItem *top)
{
GroupItem 	*item = 0;
GroupItem 	*hold = 0;
	if ( !field->groupBody->flags.hasMembers )
		return;
	while ( item = field->nextMember(item) )
		{
		hold = item->getProperty("display");
		if ( !hold )
			{
			hold = new GroupItem("display");
			item->addProperty(hold);
			}
		hold->setGroup(top);
		if ( item->groupBody->flags.hasMembers )
			::handDisplay(item,top);
		}
}

extern "C" GroupItem *makeDisplay(GroupItem *field)
{
	
	/*  getFrame IS CALLED INSIDE THE PASSTHROUGH, with the raw NSRect rather
	than the incant `Frame` alias. Declaring it at incant level and using it
	only in here gets it PRUNED -- tok cannot see into a passthrough, decides
	the declaration is dead, and emits nothing for it, leaving this block
	referencing an undeclared identifier. tok warns
	"Declarations ignored because not used", which is bear-trap #13 and is
	load-bearing rather than cosmetic; it fired on exactly this code.  */
	NSRect framed = ::getFrame(field);
	int w = (int)framed.size.width, h = (int)framed.size.height;
	if (w < 1 || h < 1) {
	{ char why[512]; ::snprintf(why,sizeof(why),"frame is %dx%d; needs width and height attributes",w, h); ::refusedSay("makeDisplay", field->groupBody->tag, why); }
	return 0; }
	CGColorSpaceRef  cs  = CGColorSpaceCreateDeviceRGB();
	CGContextRef     ctx = CGBitmapContextCreate(0, w, h, 8, 0, cs,
	kCGImageAlphaPremultipliedLast);
	CGColorSpaceRelease(cs);
	if (!ctx) {
	::refusedSay("makeDisplay", field->groupBody->tag, "CGBitmapContextCreate failed");
	return 0; }
	/*  THE POINTER SLOT, NOT THE OBJECT SLOT. getObject/setObject are typed
	NSObject* and a CGContextRef is not one -- it is a CF type, so the
	object slot rejects it at compile time. The pointer slot is the
	tree's existing home for a non-NSObject payload; it is what
	makeStyleFor uses to hang a Stylish on a GroupItem.  */
	/*  flipOnce top-left, y down, origin at the top field: set here and nowhere else  */
	CGContextTranslateCTM(ctx, 0, h);
	CGContextScaleCTM(ctx, 1, -1);
	CGContextTranslateCTM(ctx, -framed.origin.x, -framed.origin.y);
	field->setPointer((void*)ctx);
	
	::handDisplay(field,field);
	return field;
}

/*****************************************************************************
    castShadow -- shadow, a field attribute (Tony, 2026-11-11, SEQ 622 R3). A
    field that names shadow draws ONE of its parts with a shadow: its fill if
    it has one (its own or its style's), else its border, else its text. The
    values are the old Stylish defaults: 2 points right, 2 down, blur 3, black
    at 30%. No attribute changes them yet; no form asks.
    shadowPart says which part (0 none, 1 fill, 2 border, 3 text). castShadow
    sets the shadow in the field's context; the caller saves the graphics
    state before and restores it after, so the shadow ends with that part.
    The offset is in the context's base space, which the top's flip does not
    turn: y is up there, so 2 down is -2.
*****************************************************************************/
/*****************************************************************************
    opacityOf -- opacity, a box property (Tony, 2026-11-11, SEQ 623). A number
    from 0 (clear) to 1 (opaque) that the field's own fill, border and text
    are drawn at. Read from the field's own attribute first, then its style's;
    it does not reach the field's children. None named is 1. A value that is
    not a number from 0 to 1 refuses by name and draws opaque. Each floor
    method sets it inside its own saved state (CGContextSetAlpha), so it ends
    with that field's part. An image is not covered yet.
*****************************************************************************/
double opacityOf(GroupItem *field)
{
GroupItem 	*comp = 0;
GroupItem 	*style = 0;
GroupItem 	*node = 0;
double 		alpha = 1.0;
	if ( !field )
		return 1.0;
	comp = field->get("opacity");
	if ( !comp )
		return 1.0;
	
	unsigned int d = comp->groupBody->flags.data;
	if (isCOUNT(d))         alpha = comp->getCount();
	else if (isNUMBER(d))   alpha = comp->getNumber();
	else                    alpha = -1;
	if (alpha < 0 || alpha > 1) {
	::refusedSay("opacityOf", field->groupBody->tag, "opacity's value is not a number from 0 to 1; drawn opaque");
	alpha = 1.0; }
	
	return alpha;
}

/*****************************************************************************
    openPDF / closePDF / readPDF -- forms step 4, the first PDF. One request
    field each. The request names the file (`path`) and, for openPDF, the form
    (`form:=` its top field) and the page (`width`, `height`, points).

    openPDF opens a PDF context and treats it exactly as makeDisplay treats a
    bitmap: the same flip (y down, origin at the top's x and y), the context in
    the TOP field's pointer slot, handed down to every descendant (Tony, step 4
    R0: step 1's finding covers the children's slots only). So drawWalk and
    the fill and border floors draw into it unchanged. closePDF ends the page,
    closes the file, and clears the top's slot so nothing reads a released
    context. readPDF draws page 1 into a fresh bitmap held by the request
    itself, the page's own size, so pixelAt reads it as it reads the display.
*****************************************************************************/
extern "C" GroupItem *openPDF(GroupItem *request)
{
	
	if (!request) return 0;
	GroupItem *pathF = request->get("path"), *formF = request->get("form");
	GroupItem *wF = request->get("width"), *hF = request->get("height");
	GroupItem *top = (formF && isGROUP(formF->groupBody->flags.data)) ? formF->getGroup() : 0;
	char *path = pathF ? pathF->getText() : 0;
	double w = wF ? wF->getNumber() : 0, h = hF ? hF->getNumber() : 0;
	if (!path || !*path || !top || w < 1 || h < 1) {
	::refusedSay("openPDF", request->groupBody->tag, "needs path, form:= its top field, and width and height");
	return 0; }
	CFURLRef url = CFURLCreateFromFileSystemRepresentation(0, (const UInt8*)path, ::strlen(path), false);
	CGRect   box = CGRectMake(0, 0, w, h);
	CGContextRef ctx = url ? CGPDFContextCreateWithURL(url, &box, 0) : 0;
	if (url) CFRelease(url);
	if (!ctx) {
	{ char why[512]; ::snprintf(why,sizeof(why),"could not create %s",path); ::refusedSay("openPDF", request->groupBody->tag, why); }
	return 0; }
	CGPDFContextBeginPage(ctx, 0);
	NSRect framed = ::getFrame(top);
	CGContextTranslateCTM(ctx, 0, h);
	CGContextScaleCTM(ctx, 1, -1);
	CGContextTranslateCTM(ctx, -framed.origin.x, -framed.origin.y);
	top->setPointer((void*)ctx);
	handDisplay(top, top);
	
	return request;
}

/*****************************************************************************
    pixelAt — THE POP'S EYES. Reads one pixel back out of the bitmap and
    prints its RGBA, so the interpreted half of DS-4 is verified BY PIXEL and
    not by exit 0. Reads px/py attributes off the field.

    Presence-with-value (H4): it prints the four components every time it is
    called, so a check compares numbers rather than noting that no error
    appeared.
*****************************************************************************/
extern "C" GroupItem *pixelAt(GroupItem *field)
{
	
	/*  px/py are fetched IN HERE for bear-trap #13's reason -- declared at
	incant level and referenced only inside a passthrough, tok prunes them.
	It pruned exactly one of the pair on the previous pass, which is the
	nastiest form of this trap: the survivor makes the block look wired.  */
	GroupItem   *px = field->get("px");
	GroupItem   *py = field->get("py");
	GroupItem   *top = displayOf(field);
	CGContextRef ctx = top ? (CGContextRef)top->getPointer() : 0;
	if (!ctx) { ::fprintf(stderr,"pixelAt: no display on %s\n", field->groupBody->tag); return 0; }
	unsigned char *data = (unsigned char*)CGBitmapContextGetData(ctx);
	size_t rowBytes = CGBitmapContextGetBytesPerRow(ctx);
	size_t h        = CGBitmapContextGetHeight(ctx);
	size_t w        = CGBitmapContextGetWidth(ctx);
	int    ix = px ? (int)px->getNumber() : 0;
	int    iy = py ? (int)py->getNumber() : 0;
	//  bothAxes x past the width would read the next row's pixel: refused as y is (forms step 4 R1)
	if (!data || ix < 0 || iy < 0 || (size_t)iy >= h || (size_t)ix >= w) {
	::fprintf(stderr,"pixelAt: %s (%d,%d) OUT OF RANGE\n", field->groupBody->tag, ix, iy);
	return 0; }
	unsigned char *p = data + (size_t)iy * rowBytes + (size_t)ix * 4;
	::printf("=== pixelAt %s (%d,%d) = r%d g%d b%d a%d ===\n",
	field->groupBody->tag, ix, iy, p[0], p[1], p[2], p[3]);
	::fflush(stdout);
	
	return field;
}

extern "C" GroupItem *readPDF(GroupItem *request)
{
	
	if (!request) return 0;
	GroupItem *pathF = request->get("path");
	char *path = pathF ? pathF->getText() : 0;
	if (!path || !*path) {
	::refusedSay("readPDF", request->groupBody->tag, "needs path");
	return 0; }
	CFURLRef url = CFURLCreateFromFileSystemRepresentation(0, (const UInt8*)path, ::strlen(path), false);
	CGPDFDocumentRef doc = url ? CGPDFDocumentCreateWithURL(url) : 0;
	if (url) CFRelease(url);
	CGPDFPageRef page = doc ? CGPDFDocumentGetPage(doc, 1) : 0;
	if (!page) {
	{ char why[512]; ::snprintf(why,sizeof(why),"no readable page 1 in %s",path); ::refusedSay("readPDF", request->groupBody->tag, why); }
	if (doc) CGPDFDocumentRelease(doc);
	return 0; }
	CGRect box = CGPDFPageGetBoxRect(page, kCGPDFMediaBox);
	int w = (int)box.size.width, h = (int)box.size.height;
	CGColorSpaceRef cs  = CGColorSpaceCreateDeviceRGB();
	CGContextRef    ctx = CGBitmapContextCreate(0, w, h, 8, 0, cs, kCGImageAlphaPremultipliedLast);
	CGColorSpaceRelease(cs);
	if (!ctx) {
	::refusedSay("readPDF", request->groupBody->tag, "CGBitmapContextCreate failed");
	CGPDFDocumentRelease(doc);
	return 0; }
	CGContextDrawPDFPage(ctx, page);
	::printf("=== readPDF %s pages %d size %dx%d ===\n", request->groupBody->tag, (int)CGPDFDocumentGetNumberOfPages(doc), w, h);
	::fflush(stdout);
	CGPDFDocumentRelease(doc);
	request->setPointer((void*)ctx);
	
	return request;
}

/*****************************************************************************
	refusedSay -- THE ENGINE'S ONE SAY for a refusal raised below kant, in the
    drawing floor (this file) and the window host (guiHost.mm). Tony's ruling of
    2026-12-20 16:21, stroke 2 (SEQ 927). It prints
        REFUSED <field> -- <why> (<action>)
    the pattern of refuse() and of the refusals written in kant, and notes it
    as refuse() does (refusalNote), so the run ends at exit 4. It does NOT arm
    the unwind: a line that refuses a value and draws on (drawn left, drawn
    square, drawn opaque) goes on drawing, and still counts.
*****************************************************************************/
extern "C" void refusedSay(char *action, char *field, char *why)
{
char 	*tail = 0;
	if ( !field )
		field = "(none)";
	tail = ::concat(5," -- ",why," (",action,")");
	::fprintf(stderr,"REFUSED %s%s\n",field,tail);
	::refusalNote("REFUSED ",field,tail);
}

/*****************************************************************************
    roundedOf -- forms step 9 (Tony, 2026-11-11, SEQ 621 R2). The corner radius
    a field asks for, in points; 0 is square. rounded is read from the field's
    own attribute first, then from its style's (style:=). rounded=n is the radius; a bare rounded takes the default
    radius, which lives in the default style (defaultStyle, in
    IncantForms/Controls/styles). Not inherited from the enclosing field, as
    fill is not. A value that is not a number refuses by name and draws square.
*****************************************************************************/
double roundedAsk(GroupItem *field, int quiet)
{
GroupItem 	*comp = 0;
GroupItem 	*style = 0;
GroupItem 	*node = 0;
double 		radius = 0.0;
	if ( !field )
		return 0.0;
	comp = field->get("rounded");
	if ( !comp )
		return 0.0;
	if ( !comp->groupBody->flags.data )
		{
		node = GroupControl::groupController->locate("defaultStyle");
		comp = 0;
		if ( node )
			comp = node->get("rounded");
		if ( !comp )
			{
			if ( !quiet )
				{
				::fprintf(stderr,"roundedOf: %s asks a bare rounded and no defaultStyle with a rounded resolves -- drawn square\n",field->groupBody->tag);
				}
			return 0.0;
			}
		}
	
	unsigned int d = comp->groupBody->flags.data;
	if (isCOUNT(d))         radius = comp->getCount();
	else if (isNUMBER(d))   radius = comp->getNumber();
	else {
	if (!quiet) ::refusedSay("roundedOf", field->groupBody->tag, "rounded's value is not a radius; drawn square");
	radius = 0.0; }
	if (radius < 0) radius = 0.0;
	
	return radius;
}

// saysOnce roundedOf is the asking that says a refusal; displayBorder asks quietly (roundedAsk, quiet), so a radius that cannot be read is said once, by the fill, as before
double roundedOf(GroupItem *field)
{
	return ::roundedAsk(field,0);
}

int shadowPart(GroupItem *field)
{
	if ( !field )
		return 0;
	if ( !field->get("shadow") )
		return 0;
	if ( field->get("fill") )
		return 1;
	if ( field->get("border") )
		return 2;
	if ( field->get("topBorder") )
		return 2;
	if ( field->get("bottomBorder") )
		return 2;
	if ( field->get("leftBorder") )
		return 2;
	if ( field->get("rightBorder") )
		return 2;
	return 3;
}

extern "C" GroupItem *styleComponent(GroupItem *field, char *component)
{
GroupItem 	*node = ::styleOf(field);
	if ( !node )
		return 0;
	return node->get(component);
}

/*****************************************************************************
    displayFillRT — THE SPECIMEN, and the runtime half of it.

    Fills the field's own frame rect with its own `fill`, or else with the
    fillColor of the style it names. Nothing else: no pen, no text, no path, no clip.

    NAMED displayFill AND NOT `fill`, AND THAT IS BEAR-TRAP #17 AND NOT TASTE.
    `fill()` is in ~/data/support/Include/OCframe -- the shared cross-project
    TAWK keyword/alias table -- so a bare `fill` would be silently claimed by
    the alias table the moment both were live in one pass, mis-generating into
    an Apple selector with no diagnostic until the C++ compile.
*****************************************************************************/
/*  NOT CALLED since F-156 (2026-11-14): a style is merged into its field at layout (setFrame's mergeStyles), so the floor reads
    a field's own attributes only. styleOf and styleComponent stay defined because styleComponent is an extern mirrored in
    groups.ext, which a branch does not change; docs/cleanupList.md has them.
    styleOf the style a field holds. style:= is the only spelling (Tony, 2026-11-11, SEQ 624 R0): a style written
    as a quoted name, or as any value that is not a held field, is refused by name and the field has no style.  */
GroupItem *styleOf(GroupItem *field)
{
GroupItem 	*style = 0;
	if ( !field )
		return 0;
	style = field->get("style");
	if ( !style )
		return 0;
	if ( isGROUP(style->groupBody->flags.data) )
		return style->getGroup();
	 ::refusedSay("styleOf", field->groupBody->tag, "its style is not held; write style:=name (a quoted or copied style name is retired)"); 
	return 0;
}

/*****************************************************************************
	Print utilities
*****************************************************************************/
char *toString(NSPoint p)
{
char 	*text = 0;
	text = ::concat(3,::toStringFromDouble(p.x),",",::toStringFromDouble(p.y));
	return text;
}

char *toString(NSRect f)
{
char 	*text = 0;
	text = ::concat(5,::toString(f.origin),",",::toStringFromDouble(f.size.width),",",::toStringFromDouble(f.size.height));
	return text;
}
/*	Warning: the following methods were referenced but not declared
	getColor(char*)
*/
// Ignoring declaration of unused variable style in method: shadowPart(GroupItem*)
