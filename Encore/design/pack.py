"""Synchronize the scripts in the existing local place, preserving its authored scene."""
from pathlib import Path
import re, uuid, xml.etree.ElementTree as ET
root=Path(__file__).resolve().parents[1]
file=root/'BARBREAK-Encore.rbxlx'
xml=file.read_text('utf-8')
def bounds(name,kind="ModuleScript"):
    marker='<string name="Name">'+name+'</string>'
    positions=[xml.rindex('<Item ',0,m.start()) for m in re.finditer(re.escape(marker),xml)]
    pos,=[p for p in positions if xml.startswith('<Item class="'+kind+'"',p)]
    return pos,xml.index('</Item>',pos)+7
def identity(path):
    bits=path.name.split('.')
    return bits[0],{'client':'LocalScript','server':'Script'}.get(bits[-2],'ModuleScript')
for module,sibling in [('ShotList','Story'),('Cinema','Illustrate')]:
    if f'<string name="Name">{module}</string>' in xml:continue
    start,end=bounds(sibling)
    item=xml[start:end].replace('>'+sibling+'<','>'+module+'<')
    uid=lambda kind:uuid.uuid5(uuid.NAMESPACE_URL,'barbreak/'+module+'/'+kind)
    item=re.sub(r'referent="[^"]+"','referent="RBX'+uid('ref').hex.upper()+'"',item)
    item=re.sub(r'(<UniqueId name="UniqueId">)[^<]*',lambda m:m[1]+uid('id').hex,item)
    item=re.sub(r'(<string name="ScriptGuid">)[^<]*',lambda m:m[1]+'{'+str(uid('guid')).upper()+'}',item)
    xml=xml[:end]+'\n\t\t\t\t'+item+xml[end:]
for path in sorted((root/'src').rglob("*.luau")):
    name=path.name.split('.')[0]
    start,end=bounds(*identity(path))
    a=xml.index('<ProtectedString name="Source">',start)+len('<ProtectedString name="Source">')
    b=xml.index('</ProtectedString>',a)
    assert start<a<b<end
    text=path.read_text('utf-8-sig')
    # Studio reads only the first CDATA section of a ProtectedString.
    if ']]>' in text:
        raise ValueError(f"{path}: separate adjacent brackets and > with a space for Studio")
    if xml[a:b].strip().removeprefix('<![CDATA[').removesuffix(']]>').strip()==text.strip():continue
    xml=xml[:a]+'<![CDATA['+text+']]>'+xml[b:]
doc=ET.fromstring(xml)
seen={(e.findtext('./Properties/string[@name="Name"]'),e.attrib['class']):e.findtext('./Properties/ProtectedString[@name="Source"]') for e in doc.iter('Item') if e.attrib['class'] in ('ModuleScript','LocalScript','Script')}
for src in (root/'src').rglob('*.luau'):
    assert seen[identity(src)].strip()==src.read_text('utf-8-sig').strip(),src
if file.read_bytes()!=xml.encode():
    tmp=file.with_suffix('.rbxlx.tmp')
    tmp.write_bytes(xml.encode())
    tmp.replace(file)
print(len(seen),"scripts synchronized")
