import re,os,subprocess,json,sys,hashlib
S='/private/tmp/claude-501/s/134990674893/scratchpad'
d=json.load(open(S+'/sl.json')); incl=d['incl']
INC=os.path.expanduser('~/bin/incant')
env=dict(os.environ, INCANT_NOVIEW='1')
def run(path):
    try:
        r=subprocess.run(['perl','-e','alarm 20; exec @ARGV',INC,path],capture_output=True,env=env,timeout=40)
        return r.returncode, r.stdout.decode(errors='replace'), r.stderr.decode(errors='replace')
    except subprocess.TimeoutExpired: return -9,'',''
def norm(s,name):
    s=re.sub(r'0x[0-9a-fA-F]+','0xADDR',s); s=re.sub(r'#\d+','#N',s)
    return s.replace(name,'FILE')
def split(path):
    t=open(path,errors='replace').read().split('\n'); n=len(t)
    for k,l in enumerate(t):
        if re.match(r'^(stop|bail)\(\s*\)\s*;',l): n=k; break
    return t,n
res={}
files=sorted(incl)
for idx,f in enumerate(files):
    t,n=split(f); base=S+'/sl/'+f.replace('/','__')
    # pass 0: original twice
    a=run(f); a2=run(f)
    # pass 1: harvest
    h=[]
    for k,l in enumerate(t):
        if k<n and re.match(r'^include\(',l): h+=['print "ZZHARVEST":;','search list;']
        h.append(l)
    open(base+'.h','w').write('\n'.join(h))
    hr=run(base+'.h'); lists=[]
    ol=hr[1].split('\n')
    for k,l in enumerate(ol):
        if 'ZZHARVEST' in l:
            nx=ol[k+1] if k+1<len(ol) else ''
            m=re.match(r'^Search list:\s*(.*)$',nx)
            lists.append(m.group(1).split() if m else None)
    nin=sum(1 for k,l in enumerate(t) if k<n and re.match(r'^include\(',l))
    ok=len(lists)==nin and all(x is not None for x in lists)
    r={'exit':a[0],'stable':(a[0]==a2[0] and norm(a[1],f)==norm(a2[1],f) and norm(a[2],f)==norm(a2[2],f)),'harvest':ok,'nin':nin}
    if ok:
        m=[]; j=0
        for k,l in enumerate(t):
            m.append(l)
            if k<n and re.match(r'^include\(',l):
                m.append('search reset '+' '.join(lists[j])+';'); j+=1
        open(base+'.m','w').write('\n'.join(m))
        b=run(base+'.m')
        r['mexit']=b[0]
        r['same']=(a[0]==b[0] and norm(a[1],f)==norm(b[1],base+'.m') and norm(a[2],f)==norm(b[2],base+'.m'))
        if not r['same']:
            open(base+'.a.out','w').write(norm(a[1],f)+'\n=====STDERR\n'+norm(a[2],f))
            open(base+'.b.out','w').write(norm(b[1],base+'.m')+'\n=====STDERR\n'+norm(b[2],base+'.m'))
    res[f]=r
    if idx%100==0: print(idx,f,r,flush=True)
json.dump(res,open(S+'/slres.json','w'))
print("DONE",len(res))
