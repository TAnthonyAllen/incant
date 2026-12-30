"""Optional build step for this trusted specimen only. Do not feed untrusted text to define."""
from pathlib import Path
import re, textwrap
d = Path(__file__).parent
lines = (d/'drawText.words').read_text().expandtabs(4).splitlines()
out = ['register(Specimen);','define']
stack = []
for i,line in enumerate(lines,1):
    t = line.strip()
    if not t: continue
    depth = len(line)-len(line.lstrip())
    while stack and depth<=stack[-1]: stack.pop()
    indent = '    '*(len(stack)+1)
    if re.fullmatch(r'[A-Za-z][A-Za-z0-9]*', t):
        stack.append(depth)
        out.append(indent+t+' sourceLine='+str(i)+(' sourceFile="drawText.words"' if i==1 else ''))
    else:
        # The scanner sees a double slash even in quotes. Show a paragraph mark instead.
        t = t.replace('// ', '¶ ')
        extra = max(0, (depth-stack[-1]-4)//4)
        chunks = textwrap.wrap(t,width=52,replace_whitespace=False,break_on_hyphens=False)
        for k,chunk in enumerate(chunks):
            q = "'" if "'" not in chunk else '"'
            if q in chunk or '//' in chunk: raise ValueError(i)
            name = 'L'+str(i)+('p'+str(k+1) if k else '')
            out.append(indent+name+'='+q+'  '*extra+chunk+q+' labCodeLine;')
(d/'words').write_text('\n'.join(out+['    ;','bail();','']))
