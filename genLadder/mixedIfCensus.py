import sys, collections
C=collections.Counter
class N:
    def __init__(s,d,kind,op,tag,lit,loc,dat,ln): s.d=d;s.kind=kind;s.op=op;s.tag=tag;s.lit=lit;s.loc=loc;s.dat=dat;s.len=ln;s.ch=[]
bodies={}; order=[]
stack=[]
for line in open(sys.argv[1]):
    p=line.split()
    if not p or p[0]!='D': continue
    b=p[1]; d=int(p[2]); n=N(d,p[3],p[4],p[5],int(p[7]),int(p[9]),int(p[11]),int(p[13]))
    if d==0:
        bodies[b]=n; order.append(b); stack=[n]; continue
    while stack[-1].d>=d: stack.pop()
    stack[-1].ch.append(n); stack.append(n)
MARKS={'KinD','KnaT','WideN','NoteD'}
CMP={'==','!=','<','>','<=','>='}
ARITH={'+','-','*','/'}
def isins(n): return n.kind=='ins' and n.op!='mdOp'
def mark(n,m): return any(c.tag==m and c.kind=='leaf' for c in n.ch)
def operands(n): return [c for c in n.ch[1:] if not (c.kind=='leaf' and c.tag in MARKS)]
def natExpr(n):
    if not isins(n): return True   # leaf under a marked parent
    return mark(n,'KinD') and n.op in ARITH and all(natExpr(c) for c in operands(n))
def natStore(n): return isins(n) and n.op=='=' and mark(n,'KinD') and all(natExpr(c) for c in operands(n)[1:])
def natCond(n): return isins(n) and n.op in CMP and mark(n,'KinD') and all(natExpr(c) for c in operands(n))
def arms(n):
    l=[c for c in n.ch if c.kind=='list']
    return l[0].ch if l else []
def stmts(n):  # statements of an arm: a block's members, or the single statement
    if isins(n) and n.op in ('seq','bodySeq'): return [c for c in arms(n) if isins(c)]
    return [n]
def natStmt(n):  # today's all-or-nothing rule
    if natStore(n): return True
    if not isins(n): return False
    if n.op in ('seq','bodySeq'): return all(natStmt(c) for c in arms(n) if isins(c)) 
    if n.op in ('ifThen','whileLoop'):
        a=arms(n)
        return natCond(a[0]) and all(natStmt(x) for x in a[1:])
    return False
def condclass(c):
    if natCond(c): return 'native compare'
    if not isins(c): return 'a bare field (its truth)'
    def has(n,ops):
        return isins(n) and (n.op in ops or any(has(x,ops) for x in n.ch))
    if c.op in CMP:
        why=[]
        if has(c,{'call','runRule'}): why.append('call')
        if has(c,{'=['}): why.append('subscript')
        if has(c,{'deref'}): why.append('star')
        if has(c,{'dot'}): why.append('dot')
        return 'compare, not marked: '+('+'.join(why) if why else 'a field that is no sure local')
    if c.op in ('call','runRule'): return 'call'
    if c.op==':=': return ':='
    if c.op=='=[': return 'subscript'
    if c.op in ('&&','||'): return '&& or ||'
    return 'other: '+c.op
top_total=top_nat=0
ifs=[]   # (body, depth, node, toplevel)
leaf_total=C(); 
def walk(body,n,depth,ctx):
    # ctx: 'native' if every enclosing control statement runs natively today
    if not isins(n): return
    if n.op in ('seq','bodySeq'):
        for c in arms(n): walk(body,c,depth,ctx)
        return
    if n.op in ('ifThen','whileLoop'):
        ifs.append((body,depth,n))
        for a in arms(n)[1:]:
            for s in stmts(a): walk(body,s,depth+1,ctx)
        return
    if n.op in ('forLoop','forEach','iterLoop','doLoop','forMembers','forAttributes') or 'for' in n.op.lower() or 'iter' in n.op.lower() or n.op=='doWhile':
        loops[n.op]+=1
        for a in arms(n):
            for s in stmts(a): walk(body,s,depth+1,ctx)
        return
loops=C()
ops_top=C()
for b in order:
    root=bodies[b]
    for s in root.ch:
        if not isins(s): continue
        top_total+=1; ops_top[s.op]+=1
        if natStmt(s): top_nat+=1
        walk(b,s,1,None)
print('top-level statements',top_total,'native by the rule as I model it',top_nat)
print('loops seen (not if/while):',dict(loops))
print('top-level by operator:',ops_top.most_common())
# ---- the ifs
I=[x for x in ifs if x[2].op=='ifThen']; W=[x for x in ifs if x[2].op=='whileLoop']
print('\nifs',len(I),'at top',sum(1 for x in I if x[1]==1),'below',sum(1 for x in I if x[1]>1),'| whiles',len(W),'top',sum(1 for x in W if x[1]==1))
def armstats(n):
    out=C()
    for a in arms(n)[1:]:
        for s in stmts(a):
            if natStore(s): out['native store']+=1
            elif isins(s) and s.op in('ifThen','whileLoop'): out['nested '+s.op]+=1
            elif isins(s): out[s.op]+=1
            else: out['leaf']+=1
    return out
for name,L in (('IF',I),('WHILE',W)):
    cc=C(); natnow=0; condnat_mixed=0; hold=C(); armops=C(); nonnat_cond=C(); armnat_when_cond_not=0; allarm_nat_cond_not=0
    for b,d,n in L:
        c=arms(n)[0]; k=condclass(c); cc[k]+=1
        st=armstats(n)
        if natStmt(n): natnow+=1; hold['native today']+=1; continue
        if k=='native compare':
            condnat_mixed+=1
            bad=[o for o in st if o!='native store']
            hold['condition native; an arm holds: '+', '.join(sorted(bad))]+=1
        else:
            hold['condition: '+k]+=1
            if all(o=='native store' for o in st): allarm_nat_cond_not+=1
        for o,v in st.items(): armops[o]+=v
    print('\n==',name,len(L)); print(' native today',natnow); print(' condition native, arms mixed',condnat_mixed); print(' condition not native, every arm statement a native store',allarm_nat_cond_not)
    print(' condition classes:'); [print('   %4d  %s'%(v,k)) for k,v in cc.most_common()]
    print(' held back by:'); [print('   %4d  %s'%(v,k)) for k,v in hold.most_common()]
    print(' arm statements (of the ones not native today), by kind:'); [print('   %4d  %s'%(v,k)) for k,v in armops.most_common()]
# ---- payoff: leaf statements (non-control) at any depth
def leaves(n,chain,out):
    if not isins(n): return
    if n.op in ('seq','bodySeq'):
        for c in arms(n): leaves(c,chain,out); return
    if n.op in ('ifThen','whileLoop'):
        c=arms(n)[0]
        out.append(('ctl',n,chain,n.op,natCond(c)))
        for a in arms(n)[1:]:
            for s in stmts(a): leaves(s,chain+[n],out)
        return
    out.append(('leaf',n,chain,n.op,natStore(n)))
allL=[]
for b in order:
    for s in bodies[b].ch:
        if isins(s): leaves(s,[],allL)
leafs=[x for x in allL if x[0]=='leaf']; ctls=[x for x in allL if x[0]=='ctl']
def today(chain): return all(natStmt(c) for c in chain[:1]) if chain else True
def d2(chain): return all(natCond(arms(c)[0]) for c in chain)
def d3(chain): return all(c.op=='ifThen' or natCond(arms(c)[0]) for c in chain)
def d3w(chain): return True
print('\nleaf statements (stores, calls, prints, returns; any depth):',len(leafs),' of them marked native stores:',sum(1 for x in leafs if x[4]))
print(' run natively today:',sum(1 for x in leafs if x[4] and today(x[2])))
print(' after item 2 (native condition required, arms mix):',sum(1 for x in leafs if x[4] and d2(x[2])))
print(' after items 2+3 (any if branches natively; while still needs a native condition):',sum(1 for x in leafs if x[4] and d3(x[2])))
print(' after 2+3 and the same for while:',sum(1 for x in leafs if x[4]))
print('control statements (if, while) any depth:',len(ctls),' branch natively today:',sum(1 for x in ctls if natStmt(x[1]) and today(x[2])), ' after 2:',sum(1 for x in ctls if x[4] and d2(x[2])),' after 2+3:',sum(1 for x in ctls if x[1].op=='ifThen' and d3(x[2]) or (x[4] and d3(x[2]))))
# top-level view
tl=[s for b in order for s in bodies[b].ch if isins(s)]
def top2(s):
    if natStmt(s): return True
    return isins(s) and s.op in('ifThen','whileLoop') and natCond(arms(s)[0])
def top3(s): return natStmt(s) or (isins(s) and (s.op=='ifThen' or (s.op=='whileLoop' and natCond(arms(s)[0]))))
print('top-level statements that need no testOP call of their own: today',sum(natStmt(s) for s in tl),'after 2:',sum(top2(s) for s in tl),'after 2+3:',sum(top3(s) for s in tl),'of',len(tl))
# testOP leaf calls by op after 2+3
print('what stays on testOP after 2+3 (leaf statements by operator):',C(x[3] for x in leafs if not x[4]).most_common())
# stop / return inside arms
print('returns inside an if or while arm:',sum(1 for x in leafs if x[3].startswith('return') and x[2]),' top-level returns:',sum(1 for x in leafs if x[3].startswith('return') and not x[2]))
print('break/continue inside arms:',C(x[3] for x in leafs if x[3] in('break','continue','breakLoop','continueLoop','stop')).most_common())
print('all leaf ops:',C(x[3] for x in leafs).most_common())
print('non-native stores (= without a native right side or target):',sum(1 for x in leafs if x[3]=='=' and not x[4]))

print('\n================ second pass')
FOR=lambda n: isins(n) and (n.op.startswith('for') or n.op in('doLoop','iterLoop'))
def leaves2(n,chain,out):
    if not isins(n): return
    if n.op in ('seq','bodySeq'):
        for c in arms(n): leaves2(c,chain,out)
        return
    if n.op in ('ifThen','whileLoop') or FOR(n):
        out.append(('ctl',n,chain))
        body=arms(n)[1:] if n.op in('ifThen','whileLoop') else [a for a in arms(n) if isins(a) and a.op in('seq','bodySeq')] or arms(n)[-1:]
        for a in body:
            for s in stmts(a): leaves2(s,chain+[n],out)
        return
    out.append(('leaf',n,chain))
A=[]
for b in order:
    for s in bodies[b].ch:
        if isins(s): leaves2(s,[],A)
L=[x for x in A if x[0]=='leaf']; K=[x for x in A if x[0]=='ctl']
ifsK=[x for x in K if x[1].op=='ifThen']; whK=[x for x in K if x[1].op=='whileLoop']; foK=[x for x in K if FOR(x[1])]
print('control: ifs',len(ifsK),'whiles',len(whK),'for loops',len(foK),'| leaf statements',len(L),'marked native stores',sum(natStore(x[1]) for x in L))
nc=lambda n: natCond(arms(n)[0])
def r_today(ch): return (not ch) or natStmt(ch[0])
def r2(ch): return all(c.op in('ifThen','whileLoop') and nc(c) for c in ch)
def r23(ch): return all(c.op=='ifThen' or (c.op=='whileLoop' and nc(c)) for c in ch)
def r234(ch): return all(c.op in('ifThen','whileLoop') for c in ch)
for nm,f in (('today',r_today),('item 2',r2),('items 2+3',r23),('2+3 and while',r234),('and the for loops too',lambda ch:True)):
    print(' %-22s native leaf statements %3d of %d | ifs that branch natively %3d of %d | whiles %2d of %d'%(nm,
        sum(natStore(x[1]) and f(x[2]) for x in L),len(L),
        sum((natStmt(x[1]) if nm=='today' else (nc(x[1]) if nm=='item 2' else True)) and f(x[2]) for x in ifsK),len(ifsK),
        sum((natStmt(x[1]) if nm=='today' else (nc(x[1]) if nm in('item 2','items 2+3') else True)) and f(x[2]) for x in whK),len(whK)))
print(' statements inside a for loop (any depth):',sum(any(FOR(c) for c in x[2]) for x in L),'leaf,',sum(any(FOR(c) for c in x[2]) for x in ifsK),'ifs')
# top-level ifs only
T=[x for x in ifsK if not x[2]]
print('top-level ifs',len(T),'native today',sum(natStmt(x[1]) for x in T),'cond native',sum(nc(x[1]) for x in T))
# testOP calls made statically: today one per non-native top-level statement
# the unmarked compares: why
def desc(o):
    if isins(o): return 'expr('+o.op+')'
    if o.lit: return 'literal count/number' if o.dat in(5,9) else 'literal text'
    if o.loc: return 'local'
    return 'declared field'
why=C()
for x in ifsK+whK:
    c=arms(x[1])[0]
    if isins(c) and c.op in CMP and not natCond(c):
        ops=operands(c); why[' vs '.join(sorted(desc(o) for o in ops))]+=1
print('compares not marked, by operands:'); [print('   %4d  %s'%(v,k)) for k,v in why.most_common()]
# depth histogram of ifs
print('if depth (number of enclosing control statements):',sorted(C(len(x[2]) for x in ifsK).items()))
print('else arms: ifs with an else',sum(len(arms(x[1]))==3 for x in ifsK),' block arms',sum(any(isins(a) and a.op in('seq','bodySeq') for a in arms(x[1])[1:]) for x in ifsK))
print('signals inside if arms: ',C(x[1].op for x in L if x[2] and x[1].op in('returnValue','returnSignal','continueSignal','breakSignal')).most_common())

print('leaf statements inside some control statement:',sum(bool(x[2]) for x in L),'of',len(L))
def direct(n):
    out=[]
    for a in arms(n)[1:]:
        out+=stmts(a)
    return out
def anynat(n):
    for s in direct(n):
        if natStore(s): return True
        if isins(s) and s.op=='ifThen' and anynat(s): return True
    return False
sig={'continueSignal','breakSignal'}
T=[x[1] for x in ifsK if not x[2]]
first=[n for n in T if not natStmt(n) and len(arms(n))==2 and any(natStore(s) for s in direct(n)) and not any(isins(s) and s.op in sig for s in direct(n))]
print('FIRST STROKE: top-level ifs, no else, not native today, a native store directly in the arm:',len(first),' with a native condition:',sum(nc(n) for n in first),' native stores in them:',sum(natStore(s) for n in first for s in direct(n)),' testOP statements in them:',sum(not natStore(s) for n in first for s in direct(n)))
print('ifs (any depth, outside for loops) that hold something native at any depth, not native today:',sum(1 for x in ifsK if not natStmt(x[1]) and anynat(x[1]) and not any(FOR(c) for c in x[2])),' ifs that hold nothing native:',sum(1 for x in ifsK if not anynat(x[1])))
print('all-native ifs (natStmt) at any depth:',sum(natStmt(x[1]) for x in ifsK),' of them inside a top-level statement that is native:',sum(natStmt(x[1]) and r_today(x[2]) for x in ifsK))
