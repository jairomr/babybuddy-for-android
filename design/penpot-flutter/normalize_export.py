"""Compatibility fixes for Penpot to Flutter 0.0.48 against this Penpot API.

Keep raw/penpot_handoff.json unchanged. Source Flex children arrive in painter
order; this version emits them in reverse visual order, ignores wrap and emits
fixed snapshot heights for hug-content containers.
"""
import json
import logging
import re
from pathlib import Path
logging.basicConfig(level=logging.INFO, format='%(levelname)s %(message)s')
ROOT=Path(__file__).parent/'gallery/lib/generated/penpot'
RAW={f['path']:f['source'] for f in json.loads((Path(__file__).parent/'raw/penpot_handoff.json').read_text())['files']}

def split_top(text, sep=','):
    parts=[];start=0;stack=[];quote=None;i=0
    while i<len(text):
        c=text[i]
        if quote:
            if c=='\\':i+=2;continue
            if c==quote:quote=None
        elif text.startswith('//',i):
            j=text.find('\n',i);i=len(text) if j<0 else j;continue
        elif c in "'\"":quote=c
        elif c in '([{':stack.append(c)
        elif c in ')]}':
            if stack:stack.pop()
        elif c==sep and not stack:parts.append(text[start:i]);start=i+1
        i+=1
    if text[start:].strip():parts.append(text[start:])
    return parts

def end_paren(text,start):
    stack=1;quote=None;i=start+1
    while i<len(text):
        c=text[i]
        if quote:
            if c=='\\':i+=2;continue
            if c==quote:quote=None
        elif text.startswith('//',i):
            j=text.find('\n',i);i=len(text) if j<0 else j;continue
        elif c in "'\"":quote=c
        elif c=='(':stack+=1
        elif c==')':
            stack-=1
            if stack==0:return i
        i+=1
    raise ValueError('Unbalanced exported Dart')

def transform(text):
    # Process outer expressions first, recursively handling nested constructors.
    pattern=re.compile(r'\b(Row|Column|Wrap|Container|SizedBox)\(')
    out=[];offset=0
    while m:=pattern.search(text,offset):
        opening=m.end()-1;end=end_paren(text,opening)
        kind=m.group(1);args=split_top(text[opening+1:end])
        args=[transform(a) for a in args]
        if kind in ['Row','Column','Wrap']:
            child_index=next((i for i,a in enumerate(args) if re.match(r'\s*children\s*:',a)),None)
            if child_index is not None:
                a=args[child_index];first=a.index('[');last=a.rindex(']')
                children=split_top(a[first+1:last])
                if kind=='Row':
                    bounded=[]
                    for c in children:
                        expr=re.sub(r'^\s*(?://[^\n]*\n\s*)*','',c)
                        if re.search(r'\b(?:PrimaryButton|SecondaryButton)\(',c) and not expr.startswith(('Expanded(', 'Flexible(')) and not any(n in c for n in ['Row(', 'Column(']):
                            c='\nExpanded(child: '+c+'\n)'
                        bounded.append(c)
                    children=bounded
                args[child_index]=a[:first+1]+','.join(reversed(children))+(',' if children else '')+a[last:]
                if kind=='Row' and children and all('ChoiceChip(' in c for c in children):
                    kind='Wrap'
                    args=[a for a in args if not re.match(r'\s*(crossAxisAlignment|mainAxisAlignment)\s*:',a)]
                    args.append('\nrunSpacing: 8')
            if kind=='Column' and not any('mainAxisSize:' in a[:80] for a in args):args.insert(0,'\nmainAxisSize: MainAxisSize.min')
            if kind=='Row':args=[a.replace('CrossAxisAlignment.stretch','CrossAxisAlignment.center') if re.match(r'\s*crossAxisAlignment\s*:',a) else a for a in args]
        elif kind in ['SizedBox','Container']:
            child=next((a for a in args if re.match(r'\s*child\s*:',a)),None)
            if child and not re.match(r'\s*child\s*:\s*(const\s+)?(?:Stack|DecoratedBox)\(',child):
                # Keep explicit icon/image dimensions; release content heights.
                if not ('Image.asset(' in child and not any(x in child for x in ['Column(', 'Row(', 'Wrap('])):
                    args=[a for a in args if not re.match(r'\s*height\s*:',a)]
        out.extend([text[offset:m.start()],kind+'('+','.join(args)+',)']);offset=end+1
    out.append(text[offset:]);return ''.join(out)

for path in ROOT.rglob('*.dart'):
    if path.name=='selection_design.dart':continue
    source=RAW[path.relative_to(ROOT.parents[2]).as_posix()]
    source=transform(source)
    source=source.replace('const Container(', 'Container(')
    if 'libraries' in path.parts:
        source=source.replace("export 'components/", "export '../../components/")
    # Avoid a collision with Material's built-in ChoiceChip.
    source=re.sub(r'\bChoiceChip\b','DesignChoiceChip',source)
    if path.parent.name=='components' and re.search(r'\bText\(',source):
        source="import '../../../design_text.dart';\n"+re.sub(r'\bText\(', 'DesignText(',source)
    if path.name in ['primary_button.dart','secondary_button.dart']:
        color='Color(0xffffffff)' if path.name=='primary_button.dart' else 'Color(0xff245c51)'
        source=re.sub(r'style: (AppTextStyles\.\w+)',lambda m:m.group(0)+'.copyWith(color: const '+color+')',source)
    path.write_text(source)
logging.info('Normalized exported layout order, wrapping and content heights')
