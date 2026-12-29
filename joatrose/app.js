"use strict";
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
