#!/usr/bin/env python3
"""Build a static, read-only comparison from MO2 names and enabled states."""
import argparse,csv,difflib,hashlib,io,json,re,unicodedata
from collections import defaultdict
from datetime import datetime,timezone
from pathlib import Path

def norm(name):
    s=re.sub(r'\[nodelete\]',' ',unicodedata.normalize('NFKC',name),flags=re.I).strip()
    s=re.sub(r'^\d{3}\s+','',s)
    return ' '.join(re.findall(r'[^\W_]+',s.casefold()))

def parse_local(raw):
    lines=[l for l in raw.decode('utf-8-sig').splitlines() if l[:1] in ('+','-')]
    return [dict(name=l[1:].strip(),enabled=l[0]=='+',priority=i,custom=bool(re.search(r'\[nodelete\]',l,re.I))) for i,l in enumerate(reversed(lines)) if not l.endswith('_separator')]

def parse_rose(raw):
    reader=csv.DictReader(io.StringIO(raw.decode('utf-8-sig'),newline=''))
    assert reader.fieldnames==['#Mod_Priority','#Mod_Status','#Mod_Name'],'Unexpected CSV headers'
    rows=[]
    for r in reader:
        if None in r or any(r[k] is None for k in reader.fieldnames): raise ValueError('Malformed CSV row')
        if r['#Mod_Status'] not in ('+','-'): raise ValueError('Unexpected status')
        n=r['#Mod_Name'].strip()
        if not n.endswith('_separator'): rows.append(dict(name=n,enabled=r['#Mod_Status']=='+',priority=int(r['#Mod_Priority']),custom=bool(re.search(r'\[nodelete\]',n,re.I))))
    return rows

def compare(local,rose):
    groups=defaultdict(lambda:dict(mine=[],rose=[]))
    for side,entries in [('mine',local),('rose',rose)]:
        for e in entries:
            key=norm(e['name'])
            if not key:raise ValueError('Empty name')
            groups[key][side].append(e)
    rows=[]
    for key,s in sorted(groups.items()):
        a,b=s['mine'],s['rose']
        result=('same' if any(e['enabled'] for e in a)==any(e['enabled'] for e in b) else 'status') if a and b else ('mine' if a else 'rose')
        rows.append(dict(key=key,result=result,**s))
    counts={k:sum(r['result']==k for r in rows) for k in ['mine','rose','same','status']}
    counts.update(mineEntries=len(local),roseEntries=len(rose),mineEnabled=sum(r['enabled'] for r in local),roseEnabled=sum(r['enabled'] for r in rose),shared=counts['same']+counts['status'])
    assert sum(len(r['mine']) for r in rows)==len(local)
    assert sum(len(r['rose']) for r in rows)==len(rose)
    assert counts['rose']+counts['shared']==len(rose),'Normalized duplicates in reference'
    return dict(rows=rows,summary=counts)

HTML='''<!doctype html>
<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><meta name="description" content="Searchable NEFARAM comparison: SomeGameStuff versus JoatRose, including custom additions and enabled-state differences."><title>NEFARAM | SomeGameStuff vs JoatRose</title><link rel="stylesheet" href="style.css"><script src="data.js" defer></script><script src="app.js" defer></script></head>
<body><main><header><a class="brand" href="https://github.com/SomeGameStuff/nefaram-files">SOMEGAMESTUFF <span>/ NEFARAM</span></a><span id="date" class="snapshot">Snapshot comparison</span></header>
<section class="hero"><p class="eyebrow">TWO SETUPS. EVERY DIFFERENCE.</p><h1>SomeGameStuff <span>&times;</span> JoatRose</h1><p class="lede">A side-by-side look at our NEFARAM additions. Find what is unique, what is shared, and what we enable differently.</p><p class="profile">My profile <strong id="profile"></strong><span class="dot">&middot;</span>JoatRose's export <strong>Nef_Rose_List.txt</strong></p></section>
<aside class="scope-note"><strong>A custom-additions comparison.</strong> JoatRose supplied 424 <code>[NODELETE]</code> entries, not a complete base modlist. The default compares those with my <code>[NoDelete]</code> entries. Switch to the full profile to look for matches in my base list too. "Only" means no matching name in the selected scope.</aside>
<section aria-label="Comparison totals" class="stats" id="stats"></section>
<section class="workspace" aria-label="Mod comparison"><div class="toolbar"><label class="search"><span class="sr-only">Search mod names</span><input id="search" type="search" placeholder="Search mod names..." autocomplete="off"></label><label>Compare scope<select id="scope"><option value="custom">Custom additions [NoDelete]</option><option value="full">My full profile</option></select></label><label>Enabled state<select id="state"><option value="all">All entries</option><option value="mine">Enabled in my profile</option><option value="rose">Enabled in JoatRose's export</option><option value="either">Enabled on either side</option><option value="disabled">Disabled on either side</option></select></label></div>
<div class="tabs" role="group" aria-label="Difference category"><button data-kind="deltas" aria-pressed="true">All deltas</button><button data-kind="rose" aria-pressed="false">Only JoatRose</button><button data-kind="mine" aria-pressed="false">Only mine</button><button data-kind="status" aria-pressed="false">Status differs</button><button data-kind="same" aria-pressed="false">Shared / same state</button><button data-kind="all" aria-pressed="false">Everything</button></div>
<div class="results-bar"><p id="result-count" role="status" aria-live="polite"></p><button id="csv" class="download">Download filtered CSV &darr;</button></div><div class="table-wrap"><table><thead><tr><th scope="col">Mod / name group</th><th scope="col">My profile</th><th scope="col">JoatRose</th><th scope="col">Difference</th></tr></thead><tbody id="rows"></tbody></table></div><p id="empty" hidden>No entries match these filters. Try a broader search or scope.</p></section>
<details class="method"><summary>How matching works &amp; what this comparison can tell you</summary><div><p>Names are compared after Unicode normalization, case folding, removing <code>[NoDelete]</code>, a leading three-digit organizer slot, and punctuation. Version numbers, body types, and other words remain significant. Original names are retained. Multiple local copies stay visible; a name group is enabled when any copy is enabled.</p><p>The custom scope filters my list to <code>[NoDelete]</code> entries before matching. The full scope includes every non-separator entry in my selected profile. An unmatched custom entry can therefore have a base-list match in the full view. Counts describe normalized name groups; entry totals count actual folders.</p><p>"Shared" means a normalized name match. It does not verify equal contents, versions, optional files, compatibility, or identical behavior. "Only" means no name match was established; renamed, bundled, or differently labelled packages may provide the same feature. JoatRose's file has no versions, links, plugin list, or settings to compare. My listed entries are profile entries, not a separate disk inventory.</p><p>Priority values are source metadata in the downloads. They are not compared as load-order changes: inventories differ and neither input describes plugin override order. Possible renamed matches below are text-similarity suggestions, remain in the deltas, and are never silently merged.</p><p id="source-info"></p></div></details>
<details class="method"><summary>Possible renamed matches / review separately <span id="candidate-count"></span></summary><div><p>Name-similarity suggestions from the full profile. These are <strong>not confirmed matches</strong> and may be different mods or optional patches.</p><ul id="candidates"></ul></div></details>
<footer><p>Snapshot only &middot; Names and profile states &middot; No mod files distributed</p><nav><a href="comparison.json" download>Complete JSON</a><a href="comparison.csv" download>Complete CSV</a><a href="https://github.com/SomeGameStuff/nefaram-files/tree/gh-pages/joatrose">Page source</a></nav></footer><noscript><p>This interactive comparison needs JavaScript. Download the <a href="comparison.csv">CSV</a> or <a href="comparison.json">JSON</a> to read all entries.</p></noscript></main></body></html>
'''
CSS='''
:root{color-scheme:dark;--bg:#0d1118;--panel:#141b25;--border:#293344;--text:#eaf0f8;--muted:#a7b5c8;--rose:#efa8bf;--mine:#8acdde;--green:#9bd3b0;--amber:#edcf8c}*{box-sizing:border-box}body{margin:0;background:radial-gradient(ellipse at 80% 0%,#25304766,transparent 40%),var(--bg);color:var(--text);font:15px/1.6 system-ui,-apple-system,Segoe UI,sans-serif}main{max-width:1380px;margin:auto;padding:30px 46px}a{color:var(--mine);text-underline-offset:4px}header{display:flex;justify-content:space-between;gap:20px;align-items:center;border-bottom:1px solid var(--border);padding-bottom:23px}.brand{font-size:12px;letter-spacing:1.8px;color:var(--text);text-decoration:none;font-weight:700}.brand span,.snapshot{color:var(--muted)}.snapshot{font-size:12px}.hero{padding:58px 0 28px}.eyebrow{font-size:11px;letter-spacing:2.5px;color:var(--rose);font-weight:700}h1{font-size:clamp(32px,4.8vw,63px);letter-spacing:-2px;line-height:1.1;margin:18px 0 22px}h1 span{color:var(--rose);font-weight:300;padding:0 8px}.lede{max-width:700px;font-size:18px;color:var(--muted)}.profile{font-size:12px;color:var(--muted)}.profile strong{color:var(--text);font-weight:500}.dot{padding:0 12px}.scope-note{border-left:3px solid var(--rose);background:#efa8bf08;padding:16px 20px;color:var(--muted);font-size:13px;max-width:1050px}.scope-note strong{color:var(--text)}code{font-size:.9em}.stats{display:grid;grid-template-columns:repeat(4,1fr);gap:12px;margin:28px 0}.stat{padding:20px 22px;border:1px solid var(--border);border-radius:9px;background:var(--panel)}.number{font-size:37px;line-height:1.2;letter-spacing:-1.3px;font-weight:650}.stat .label{font-size:12px;color:var(--muted);margin-top:8px}.stat .sub{font-size:11px;color:var(--muted);margin-top:4px}.stat.rose .number{color:var(--rose)}.stat.mine .number{color:var(--mine)}.stat.status .number{color:var(--amber)}.stat.same .number{color:var(--green)}.workspace{border:1px solid var(--border);border-radius:10px;overflow:hidden;background:#111722}.toolbar{display:flex;gap:14px;padding:20px;align-items:flex-end}.toolbar label{display:flex;flex-direction:column;font-size:11px;color:var(--muted);gap:6px}.toolbar .search{flex:1}input,select,button{font:inherit}input,select{background:#0d131c;color:var(--text);border:1px solid #374459;border-radius:6px;padding:11px 12px;font-size:13px;min-height:44px}select{max-width:100%}input{width:100%}.tabs{display:flex;gap:4px;padding:0 20px 15px;flex-wrap:wrap}button{cursor:pointer}button:focus-visible,a:focus-visible,input:focus-visible,select:focus-visible,summary:focus-visible{outline:3px solid var(--mine);outline-offset:3px}.tabs button{border:1px solid transparent;color:var(--muted);background:transparent;border-radius:5px;padding:9px 12px;font-size:12px}.tabs button[aria-pressed=true]{background:#293449;color:var(--text);border-color:#42506a}.results-bar{display:flex;justify-content:space-between;gap:12px;align-items:center;border-top:1px solid var(--border);padding:6px 22px;color:var(--muted);font-size:12px}.download{background:none;border:0;color:var(--mine);padding:10px 0;font-size:12px}.table-wrap{overflow:auto;max-height:850px}table{width:100%;border-collapse:collapse;text-align:left;table-layout:fixed}th{color:var(--muted);font-size:10px;letter-spacing:1px;text-transform:uppercase;background:#1a2230;position:sticky;top:0;z-index:1}th,td{padding:14px 20px;border-bottom:1px solid #263043}th:first-child{width:35%}th:nth-child(2),th:nth-child(3){width:24%}th:last-child{width:17%}td{font-size:12px;vertical-align:top;overflow-wrap:anywhere}tbody tr:hover{background:#1b2431}.mod-name{font-size:13px;font-weight:550}.copy{display:block;margin:0 0 9px}.raw-name{display:block;color:var(--muted);font-size:11px;margin-top:4px}.badge{display:inline-block;border:1px solid #9bd3b044;background:#9bd3b00b;color:var(--green);border-radius:4px;font-size:10px;line-height:1.5;padding:2px 7px}.badge.disabled{color:#bac3cf;background:#bac3cf09;border-color:#bac3cf33}.absent{color:var(--muted);font-size:11px}.difference{font-size:11px}.difference.rose{color:var(--rose)}.difference.mine{color:var(--mine)}.difference.status{color:var(--amber)}.difference.same{color:var(--green)}#empty{padding:24px;color:var(--muted)}.method{border:1px solid var(--border);border-radius:8px;margin-top:18px;padding:16px 20px;font-size:13px;color:var(--muted)}summary{cursor:pointer;color:var(--text);font-weight:500}.method div{max-width:1000px;padding-top:8px}.method li{margin:10px 0}.method li span{color:var(--mine)}footer{display:flex;justify-content:space-between;gap:20px;font-size:11px;color:var(--muted);padding:30px 0}footer nav{display:flex;gap:20px}#source-info{font-size:11px;overflow-wrap:anywhere}.sr-only{position:absolute;width:1px;height:1px;overflow:hidden;clip-path:inset(50%)}@media(max-width:800px){main{padding:20px}.hero{padding-top:36px}.stats{grid-template-columns:repeat(2,1fr)}.toolbar{flex-wrap:wrap}.toolbar .search{flex-basis:100%}.toolbar label{flex:1;min-width:140px}table{min-width:820px}.results-bar{flex-wrap:wrap}footer{flex-direction:column}header{align-items:flex-start}.snapshot{text-align:right}.stat{padding:16px}h1{letter-spacing:-1px}.dot{padding:0 6px}}
'''
JS=r'''"use strict";
const data=window.COMPARISON;
const el=id=>document.getElementById(id);
const labels={mine:'Only mine',rose:'Only JoatRose',status:'Status differs',same:'Shared / same state'};
let kind='deltas',visible=[];
const text=(tag,value,cls)=>{const e=document.createElement(tag);e.textContent=value;if(cls)e.className=cls;return e;};
const enabled=entries=>entries.some(e=>e.enabled);
const displayName=name=>name.replace(/\[nodelete\]/ig,'').trim().replace(/^\d{3}\s+/,'');
function sides(cell,entries){if(!entries.length){cell.append(text('span','No name match in this scope','absent'));return;}for(const entry of entries){const item=text('span','','copy');item.append(text('span',entry.enabled?'Enabled':'Disabled','badge'+(entry.enabled?'':' disabled')),text('span',entry.name,'raw-name'));cell.append(item);}}
function redraw(){
 const scope=el('scope').value,state=el('state').value,query=el('search').value.trim().toLocaleLowerCase();
 const rows=data.scopes[scope].rows,s=data.scopes[scope].summary;
 el('stats').replaceChildren();
 for(const [key,label,sub] of [['rose','Only JoatRose',`${s.roseEntries} reference entries / ${s.roseEnabled} enabled`],['mine','Only mine',`${s.mineEntries} local entries / ${s.mineEnabled} enabled`],['status','Different enabled state','Matched names with different states'],['same','Shared / same state',`${s.shared} shared name groups in total`]]){const card=text('div','','stat '+key);card.append(text('div',s[key].toLocaleString(),'number'),text('div',label,'label'),text('div',sub,'sub'));el('stats').append(card);}
 visible=rows.filter(r=>{if(kind==='deltas'&&r.result==='same')return false;if(!['all','deltas'].includes(kind)&&r.result!==kind)return false;if(query&&![...r.mine,...r.rose].some(e=>e.name.toLocaleLowerCase().includes(query)))return false;if(state==='mine'&&!enabled(r.mine))return false;if(state==='rose'&&!enabled(r.rose))return false;if(state==='either'&&!enabled([...r.mine,...r.rose]))return false;if(state==='disabled'&&![...r.mine,...r.rose].some(e=>!e.enabled))return false;return true;});
 const fragment=document.createDocumentFragment();
 for(const row of visible){const tr=document.createElement('tr'),name=text('td','');name.append(text('span',displayName((row.rose[0]||row.mine[0]).name),'mod-name'));tr.append(name);for(const side of ['mine','rose']){const td=document.createElement('td');sides(td,row[side]);tr.append(td);}tr.append(text('td',labels[row.result],'difference '+row.result));fragment.append(tr);}
 el('rows').replaceChildren(fragment);el('empty').hidden=visible.length>0;el('result-count').textContent=`${visible.length.toLocaleString()} of ${rows.length.toLocaleString()} name groups / ${scope==='custom'?'custom additions':'full profile'}`;
 const counts={deltas:rows.filter(r=>r.result!=='same').length,all:rows.length,...s};for(const b of document.querySelectorAll('[data-kind]')){const k=b.dataset.kind;b.setAttribute('aria-pressed',String(k===kind));b.textContent=({deltas:'All deltas',all:'Everything',...labels})[k]+` (${counts[k]})`;}
}
function csvCell(value){let s=String(value);if(/^[=+\-@\t\r]/.test(s))s="'"+s;return '"'+s.replaceAll('"','""')+'"';}
function csvFor(rows){return '\uFEFF'+[['Difference','Normalized name','My folder(s)','My state(s)','JoatRose folder(s)','JoatRose state(s)'],...rows.map(r=>[labels[r.result],r.key,r.mine.map(e=>e.name).join(' | '),r.mine.map(e=>e.enabled?'Enabled':'Disabled').join(' | '),r.rose.map(e=>e.name).join(' | '),r.rose.map(e=>e.enabled?'Enabled':'Disabled').join(' | ')])].map(r=>r.map(csvCell).join(',')).join('\r\n');}
el('date').textContent='SNAPSHOT / '+new Date(data.generatedAt).toLocaleDateString(undefined,{year:'numeric',month:'short',day:'numeric',timeZone:'UTC'});el('profile').textContent=data.profile;
el('source-info').textContent=`Sources: ${data.sources.mine.file} (SHA-256 ${data.sources.mine.sha256}); ${data.sources.rose.file} (SHA-256 ${data.sources.rose.sha256}). JoatRose's file was supplied by the requester and is attributed to JoatRose. Captured ${data.generatedAt}.`;
el('candidate-count').textContent=`(${data.candidates.length})`;for(const c of data.candidates){const li=document.createElement('li');li.append(text('strong',c.rose),document.createTextNode(' -> '),text('span',c.mine),document.createTextNode(' / text similarity only'));el('candidates').append(li);}
for(const id of ['scope','state'])el(id).addEventListener('change',redraw);el('search').addEventListener('input',redraw);for(const b of document.querySelectorAll('[data-kind]'))b.addEventListener('click',()=>{kind=b.dataset.kind;redraw();});
el('csv').addEventListener('click',()=>{const url=URL.createObjectURL(new Blob([csvFor(visible)],{type:'text/csv;charset=utf-8'})),a=document.createElement('a');a.href=url;a.download=`nefaram-joatrose-${el('scope').value}-${kind}.csv`;a.click();setTimeout(()=>URL.revokeObjectURL(url),1000);});redraw();
'''
README='''# NEFARAM: SomeGameStuff vs JoatRose

Public, static comparison of mod names and enabled states. Attribution: JoatRose for the requester-supplied `Nef_Rose_List.txt`; SomeGameStuff for the selected profile and original comparison code.

Default: custom `[NoDelete]` entries on both sides. Full view: every non-separator entry in SomeGameStuff's selected profile. Similarity suggestions never count as confirmed matches. Original names and disabled copies remain visible. No mod assets, archives, private paths, or credentials are distributed.

Open `index.html` directly or serve this directory. No remote dependencies, analytics, or build step. JSON contains both scopes and input hashes; CSV contains both scopes. `data.js` embeds the same JSON for file-based browsing.

Rebuild from the source repository:

```powershell
python tools/ModListCompare/compare_joatrose.py --rose '<path-to-Nef_Rose_List.txt>' --mo2 '<MO2-root>' --profile NEF-ORD-Asha-Test
```

The generator is original project code. Mod titles identify packages and do not grant redistribution rights to the packages. A name match does not establish compatibility, equal versions, identical optional files, or plugin load order.
'''

def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('--rose',required=True,type=Path);p.add_argument('--mo2',required=True,type=Path)
    p.add_argument('--profile',default='NEF-ORD-Asha-Test')
    p.add_argument('--out',type=Path,default=Path(__file__).resolve().parents[2]/'sites/joatrose-comparison')
    a=p.parse_args();profile=a.mo2/'profiles'/a.profile/'modlist.txt'
    raw_a,raw_b=profile.read_bytes(),a.rose.read_bytes();mine,rose=parse_local(raw_a),parse_rose(raw_b)
    for entries in [mine,rose]:
        if len({e['name'].casefold() for e in entries})!=len(entries):raise ValueError('Duplicate literal names')
    scopes=dict(custom=compare([e for e in mine if e['custom']],rose),full=compare(mine,rose))
    names={norm(e['name']):e['name'] for e in mine};candidates=[]
    for e in rose:
        key=norm(e['name'])
        if key in names:continue
        for match in difflib.get_close_matches(key,names,n=1,cutoff=.82):
            candidates.append(dict(rose=e['name'],mine=names[match],similarity=round(difflib.SequenceMatcher(None,key,match).ratio(),3)))
    data=dict(schema=1,profile=a.profile,generatedAt=datetime.now(timezone.utc).isoformat(timespec='seconds'),sources=dict(mine=dict(file='modlist.txt',sha256=hashlib.sha256(raw_a).hexdigest()),rose=dict(file=a.rose.name,sha256=hashlib.sha256(raw_b).hexdigest())),scopes=scopes,candidates=candidates)
    outputs={'index.html':HTML,'style.css':CSS,'app.js':JS,'data.js':'window.COMPARISON = '+json.dumps(data,ensure_ascii=True,separators=(',',':'))+';\n','comparison.json':json.dumps(data,ensure_ascii=True,indent=2)+'\n','README.md':README}
    stream=io.StringIO(newline='');w=csv.writer(stream)
    w.writerow(['Scope','Difference','Normalized name','Side','Original folder','Enabled','Source priority'])
    for scope,content in scopes.items():
        for r in content['rows']:
            for side in ['mine','rose']:
                for e in r[side]:
                    values=[scope,r['result'],r['key'],side,e['name'],e['enabled'],e['priority']]
                    w.writerow(["'"+v if isinstance(v,str) and v[:1] in '=+-@\t\r' else v for v in values])
    outputs['comparison.csv']='\ufeff'+stream.getvalue();a.out.mkdir(parents=True,exist_ok=True)
    for name,value in outputs.items():(a.out/name).write_text(value,encoding='utf-8',newline='')
    if profile.read_bytes()!=raw_a or a.rose.read_bytes()!=raw_b:raise RuntimeError('Input changed during generation')
    print(json.dumps({k:v['summary'] for k,v in scopes.items()},indent=2));print(f'Wrote {len(outputs)} public files; {len(candidates)} unconfirmed suggestions. Inputs unchanged.')
if __name__=='__main__':main()
