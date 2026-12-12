import lldb, os, struct, sys
out = open(os.environ["WHO_OUT"], "w")
def P(*a):
    out.write(" ".join(str(x) for x in a) + "\n"); out.flush()
def reg0(frame):
    r = frame.FindRegister("x0")
    return r.GetValueAsUnsigned()
def ev(target, e):
    v = target.EvaluateExpression(e)
    return v.GetValueAsUnsigned() if v.GetError().Success() else None
def go(debugger, command, result, d):
    t = debugger.GetSelectedTarget(); debugger.SetAsync(False)
    bpPop = t.BreakpointCreateByName("popInputField"); bpPop.SetIgnoreCount(150)
    p = t.LaunchSimple([command.strip()], None, os.getcwd())
    th = p.GetSelectedThread()
    P("stopped in", th.GetFrameAtIndex(0).GetFunctionName())
    bpPop.SetIgnoreCount(0)
    bpNew = t.BreakpointCreateByName("gcEngine::operator new")
    allocs = []
    while True:
        p.Continue(); th = p.GetSelectedThread(); f = th.GetFrameAtIndex(0)
        fn = f.GetFunctionName() or ""
        if "operator new" in fn:
            n = reg0(f)
            caller = th.GetFrameAtIndex(1).GetFunctionName() or "?"
            c2 = th.GetFrameAtIndex(2).GetFunctionName() or "?"
            c3 = th.GetFrameAtIndex(3).GetFunctionName() or "?"
            th.StepOut(); a = reg0(p.GetSelectedThread().GetFrameAtIndex(0))
            allocs.append((a, n, caller.split("(")[0] + " < " + c2.split("(")[0] + " < " + c3.split("(")[0]))
        else:
            break
    P("one pass:", len(allocs), "engine allocations,", sum(x[1] for x in allocs), "bytes")
    bpNew.SetEnabled(False); bpPop.SetEnabled(False)
    t.BreakpointCreateByName("stopParsingInput")
    p.Continue()
    P("at end in", p.GetSelectedThread().GetFrameAtIndex(0).GetFunctionName())
    t.EvaluateExpression("(void)GC_gcollect()")
    sizes = {}
    for nm in ("GroupItem", "GroupBody", "GroupList", "RuleStuff"):
        ty = t.FindFirstType(nm); sizes[nm] = ty.GetByteSize()
    P("sizes", sizes)
    def slot(nm, off):
        ty = t.FindFirstType(nm)
        best = None
        for i in range(ty.GetNumberOfFields()):
            fl = ty.GetFieldAtIndex(i)
            if fl.GetOffsetInBytes() <= off < fl.GetOffsetInBytes() + max(fl.GetType().GetByteSize(), 1):
                best = fl.GetName() or "?"
                st = fl.GetType()
                for j in range(st.GetNumberOfFields()):
                    g = st.GetFieldAtIndex(j)
                    if fl.GetOffsetInBytes() + g.GetOffsetInBytes() == off: best += "." + (g.GetName() or "?")
        return best or ("+%d" % off)
    def kind(base):
        sz = ev(t, "(unsigned long)GC_size((void*)%d)" % base)
        cands = [nm for nm, s in sizes.items() if (s + 15) // 16 * 16 == sz or s == sz]
        return sz, cands
    def tagOf(base):
        v = t.EvaluateExpression("(char*)((GroupItem*)%d)->groupBody->tag" % base)
        s = v.GetSummary()
        return s if s else "?"
    kept = []
    for a, n, who in allocs:
        m = ev(t, "(int)GC_is_marked((void*)%d)" % a)
        sz, c = kind(a)
        nm = [k for k, s in sizes.items() if s == n]
        tg = tagOf(a) if nm == ["GroupItem"] else ""
        P("  %s 0x%x %4d %-10s %s  by %s" % ("KEPT " if m else "freed", a, n, ",".join(nm), tg, who))
        if m: kept.append((a, n, nm[0] if nm else "?"))
    P("kept", len(kept), "of", len(allocs), "bytes kept", sum(k[1] for k in kept))
    # memory image
    regs = []
    rl = p.GetMemoryRegions()
    info = lldb.SBMemoryRegionInfo()
    tot = 0
    for i in range(rl.GetSize()):
        rl.GetMemoryRegionAtIndex(i, info)
        if not (info.IsReadable() and info.IsWritable()): continue
        b = info.GetRegionBase(); e = info.GetRegionEnd()
        if e - b > (512 << 20): continue
        err = lldb.SBError(); data = p.ReadMemory(b, e - b, err)
        if err.Success() and data: regs.append((b, data)); tot += len(data)
    P("scanned", len(regs), "writable regions,", tot >> 20, "MB")
    def refs(a, limit=12):
        pat = struct.pack("<Q", a); r = []
        for b, data in regs:
            i = data.find(pat)
            while i >= 0:
                if i % 8 == 0: r.append(b + i)
                if len(r) >= limit: return r
                i = data.find(pat, i + 1)
        return r
    sp = p.GetSelectedThread().GetFrameAtIndex(0).GetSP()
    def describe(addr):
        base = ev(t, "(unsigned long)GC_base((void*)%d)" % addr)
        if base:
            sz, c = kind(base)
            if len(c) == 1:
                d = "%s 0x%x slot %s" % (c[0], base, slot(c[0], addr - base))
                if c[0] == "GroupItem": d += " tag " + tagOf(base)
            else:
                d = "heap block 0x%x size %s (%s) +%d" % (base, sz, "/".join(c) or "not a node class", addr - base)
            return base, d
        sa = t.ResolveLoadAddress(addr)
        sym = sa.GetSymbol().GetName() if sa.GetSymbol().IsValid() else None
        sec = sa.GetSection().GetName() if sa.GetSection().IsValid() else None
        if sym or sec: return None, "ROOT static %s in %s (+%d)" % (sym, sec, addr - sa.GetSymbol().GetStartAddress().GetLoadAddress(t) if sym else 0)
        if 0 <= addr - sp < (8 << 20): return None, "ROOT stack (sp+%d)" % (addr - sp)
        return None, "ROOT? unowned memory 0x%x (malloc or other)" % addr
    def s_(e):
        v = t.EvaluateExpression(e); return v.GetSummary() or str(v.GetValueAsUnsigned())
    start = kept[0][0]
    P("\n=== parent chain from the kept StatemenT 0x%x" % start)
    a = start
    for d in range(12):
        par = ev(t, "(unsigned long)((GroupItem*)%d)->parent" % a)
        gl = ev(t, "(unsigned long)((GroupItem*)%d)->groupBody->groupList" % a)
        pl = ev(t, "(unsigned long)((GroupItem*)%d)->groupBody->propertyList" % a)
        P("  0x%x tag %s body 0x%x isRule %s isLabel %s members %s props %s parent 0x%x" % (a, tagOf(a),
          ev(t, "(unsigned long)((GroupItem*)%d)->groupBody" % a),
          ev(t, "(int)((GroupItem*)%d)->groupBody->flags.isRule" % a), ev(t, "(int)((GroupItem*)%d)->groupBody->flags.isLabel" % a),
          ev(t, "(int)((GroupList*)%d)->listLength" % gl) if gl else "-", ev(t, "(int)((GroupList*)%d)->listLength" % pl) if pl else "-", par or 0))
        for r in refs(a, 8):
            base, dsc = describe(r); P("        pointed at by", dsc)
        if not par:
            P("    ROOT HUNT: holders of 0x%x that are not a child's parent slot" % a)
            lvl=[a]; seenr={a}
            for dd in range(6):
                nx=[]
                for x in lvl:
                    for r in refs(x, 400):
                        base, dsc = describe(r)
                        if "slot parent" in dsc or "InParent" in dsc: continue
                        P("      d%d 0x%x <- %s" % (dd, x, dsc))
                        if base and base not in seenr and len(nx) < 4: seenr.add(base); nx.append(base)
                if not nx: break
                lvl=nx
            break
        a = par
    P("\n=== every other kept object, its direct holders")
    for a, n, nm in kept[1:]:
        P("  %s 0x%x %s" % (nm, a, tagOf(a) if nm == "GroupItem" else ""))
        for r in refs(a, 6):
            base, dsc = describe(r); P("        <-", dsc)
    P("WHO SENTINEL")
def __lldb_init_module(debugger, d):
    debugger.HandleCommand("command script add -f who.go who")
