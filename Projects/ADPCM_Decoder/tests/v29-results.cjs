// Validate archived paired measurements and reproduce the per-layout choices.
// From Projects/ADPCM_Decoder. No MP3, Playwright, or recompression required.
const fs=require('node:fs'),assert=require('node:assert/strict');
const {source,digest}=require('./adpx-bench.cjs');
const {assessShape,shapeList}=new Function('self',source()+'\nreturn {assessShape,shapeList}')({});
function load(stage,n){
    const base='tests/'+stage,raw=fs.readFileSync(base+'.csv','utf8').replace(/\r/g,'');
    if(stage.startsWith('v29-')){
        const info=JSON.parse(fs.readFileSync(base+'.json','utf8'));
        assert.equal(digest(raw),info.csvSHA256,stage);
        if(stage==='v29-weak'){
            assert.equal(info.rows,n);
            const modified=require('./v29-weak.cjs').testScript();
            assert.equal(info.workerSHA256,digest(modified));
        }else if(stage==='v29-compat'){
            assert.equal(info.rows,n);
            for(const v of [28,29])assert.equal(info.workerSHA256[v],digest(source(v)));
        }else if(stage==='v29-auto'){
            assert.equal(info.workerSHA256,digest(source()));
            assert.equal(info.probes,252);assert.equal(info.cases,n);
        }else{
            assert.equal(info.rows,n);
            assert.equal(info.configSHA256,digest(JSON.stringify([info.base,info.configs])));
        }
        if(stage.startsWith('v29-04-'))assert.equal(info.workerSHA256[29],digest(source()));
    }
    const [header,...lines]=raw.trimEnd().split('\n'),keys=header.split(',');
    assert.equal(lines.length,n,stage);
    return lines.map(line=>{
        const values=line.split(',');
        assert.equal(keys.length,values.length,stage);
        const row=Object.fromEntries(keys.map((k,i)=>[k,values[i]===''||isNaN(values[i])?values[i]:+values[i]]));
        assert(row.verify==='PASS'||(stage==='v29-auto'&&row.verify==='REJECTED'&&row.requested===8192));
        if(row.verify==='PASS')assert(row.ms>0);
        return row;
    });
}
const key=r=>[r.source,r.mode,r.start||0].join('/');
const avg=(rows,k)=>rows.reduce((z,r)=>z+(typeof k==='function'?k(r):r[k]),0)/rows.length;
const fmt=x=>x.toFixed(5);
function compare(data,ref,groups=false){
    const old=new Map(ref.map(r=>[key(r),r]));
    assert.equal(old.size,ref.length);assert.equal(data.length,ref.length);
    assert.equal(new Set(data.map(key)).size,data.length);
    for(const r of data){
        const prev=old.get(key(r));
        assert.equal(prev.frames,r.frames);assert.equal(prev.bytes,r.bytes);
        if(prev.pcm_sha256)assert.equal(prev.pcm_sha256,r.pcm_sha256);
    }
    for(const group of groups?['all','2','3','4','5','6','32','42','53']:['all']){
        const rows=data.filter(r=>group==='all'||r.mode.replace(/\D/g,'')===group);
        const before=rows.map(r=>old.get(key(r)));
        console.log(group,rows.length,...['snr_db','weighted_dbfs','psy_score'].map(k=>fmt(avg(rows,k)-avg(before,k))),
            'lower error',rows.filter(r=>r.weighted_dbfs<old.get(key(r)).weighted_dbfs-1e-6).length);
    }
}
const initial=load('v29-01-feedback2',216),inline=load('v29-02-inline',216);
const final=load('v29-04-release',216);
const filtered=load('v29-03-filters',1080),ref=load('all-modes-v28-feedback2',36);
const direct=load('v29-auto',108);
const weak=load('v29-weak',108);
for(const row of weak){
    const original=direct.find(r=>r.requested===8192&&key(r)===key(row));
    assert.equal(row.previously_rejected,+(original.verify==='REJECTED'));
    assert.equal(row.allowed,+!row.reasons);
}
const compatible=load('v29-compat',252),archive=load('v28-profiles',252);
compatible.forEach((r,i)=>{
    const old=archive[i];
    assert.equal(key(r),key(old));
    for(const k of ['requested','shape','frames','bytes','snr_db','weighted_dbfs','psy_score'])
        assert(Math.abs(r[k]-old[k])<=1e-6,k);
});
for(const data of [initial,inline,final]){
    assert(data.every((r,i)=>r.adpx_sha256===initial[i].adpx_sha256));
    const a=data.filter(r=>r.variant==='28-0'),b=data.filter(r=>r.variant==='29-1');
    console.log('short paired median means, ms and overhead %',fmt(avg(a,'ms')),fmt(avg(b,'ms')),fmt(100*(avg(b,'ms')/avg(a,'ms')-1)));
}
const ab=final.filter(r=>r.variant==='29-1');
assert(filtered.filter(r=>r.variant==='29-0').every((r,i)=>r.adpx_sha256===ab[i].adpx_sha256));
assert.equal(direct.filter(r=>r.requested===8192&&r.shape===0).length,0);
const all=new Map();
for(const shape of [0,1,2,256,512,1024,2048,3,4,6,8]){
    const data=load('v29-04-'+shape+'-full',36);
    all.set(shape,data);
    assert.equal(new Set(data.map(key)).size,36);
    data.forEach((r,i)=>{
        assert.equal(r.shape,shape);
        assert.equal(key(r),key(ref[i]));assert.equal(r.bytes,ref[i].bytes);
        assert.equal(r.pcm_sha256,all.get(0)[i].pcm_sha256);
        assert(r.snr_db>=r.fast_snr&&r.psy_score<=r.fast_score);
        assert.equal(r.accepted,r.repaired);
        if(shape)assert.equal(r.feedback_checks,r.feedback_rejected+r.shape_rejected+r.proposed);
    });
}
const base=load('all-modes-v27-final',36);
for(let i=0;i<36;i++){
    const a=all.get(0)[i],b=base[i];
    assert.equal(key(a),key(b));
    for(const k of ['snr_db','psy_score','weighted_dbfs','peak','ms_clips','bytes','accepted'])
        assert(Math.abs(a[k]-b[k])<=1e-6,k);
    if([4,5,6].includes(parseInt(a.mode,10))){
        for(const k of ['snr_db','psy_score','weighted_dbfs','peak','ms_clips','bytes','accepted'])
            assert(Math.abs(all.get(2)[i][k]-ref[i][k])<=1e-6,k);
    }
}
const first=load('v29-01-full',36);
assert(all.get(2).every((r,i)=>r.adpx_sha256===first[i].adpx_sha256));
console.log('Full feedback2 vs V28, SNR, weighted, model');
compare(all.get(2),ref,true);
console.log('Other filters vs V29 feedback2');
for(const [shape,data] of all){
    console.log('shape',shape);
    compare(data,all.get(2));
}
function checkCSV(name,lines){
    const text=lines.join('\n')+'\n',path='tests/v29-'+name+'.csv';
    if(process.argv.includes('--write'))fs.writeFileSync(path,text);
    else assert.equal(fs.readFileSync(path,'utf8').replace(/\r/g,''),text);
}
// Report per-layout extremes and wins. Times from parallel jobs remain in
// the raw logs. Only the paired feedback2 trial has calibrated timing.
const totals=['shape,reference,mode,pairs,delta_snr_db,delta_weighted_db,worst_weighted_db,worst_title,weighted_wins,delta_score,worst_score,score_wins,delta_clips,accepted,short_time_ratio'];
for(const [shape,data] of all){
    for(const [label,control] of [['v28-feedback2',ref],['neutral',base]]){
        for(const mode of new Set(control.map(r=>r.mode))){
            const rows=data.filter(r=>r.mode===mode),old=control.filter(r=>r.mode===mode);
            assert.equal(rows.length,2);
            const delta=k=>rows.map((r,i)=>r[k]-old[i][k]);
            const w=delta('weighted_dbfs'),p=delta('psy_score');
            const ms=v=>avg(final.filter(r=>r.variant===v&&r.mode===mode),'ms');
            totals.push([shape,label,mode,rows.length,fmt(avg(delta('snr_db'),x=>x)),fmt(avg(w,x=>x)),
                fmt(Math.max(...w)),rows[w.indexOf(Math.max(...w))].source,w.filter(x=>x< -1e-6).length,
                fmt(avg(p,x=>x)),fmt(Math.max(...p)),p.filter(x=>x< -1e-6).length,
                delta('ms_clips').reduce((a,b)=>a+b),rows[0].accepted+rows[1].accepted,
                shape===2&&label==='v28-feedback2'?fmt(ms('29-1')/ms('28-0')):''].join(','));
        }
    }
}
checkCSV('summary',totals);
function metrics(r){
    return {shape:r.shape,bps:parseInt(r.mode,10),snr:r.snr_db,score:0,clipped:r.ms_clips,
        segment:r.segment_db,maxErr:r.peak,psy:{score:r.psy_score,tail:r.worst1_db,
            onset:{count:r.attacks,preDbfs:r.pre_dbfs}}};
}
const choices=['source,mode,policy,snr_limit,penalty,shape,snr_db,weighted_dbfs,psy_score,warning,feedback2_reasons'];
// Replay with the same neutral layout. Other than the two parameters under
// test, all guard checks are those of the production worker.
const policies=[
    ['old',4096,1,.08],['profiles',4097,1,.08],['limit125',4097,1.25,.08],
    ['limit150',4097,1.50,.08],['extended',4097,1.25,.025],['active',8192,1.25,.025]
];
for(const [name,policy,limit,penalty] of policies){
    const winners=[],counts={};
    for(let i=0;i<36;i++){
        const neutral=metrics(all.get(0)[i]);
        const candidates=shapeList(policy).map(shape=>{
            const row=all.get(shape)[i],r=metrics(row);
            const prod=assessShape(r,neutral,policy,false);
            const hard=prod.reasons.filter(reason=>reason!=='SNR');
            const cutoff=[4,5].includes(r.bps)&&r.psy.score<neutral.psy.score?limit:1;
            const warning=prod.loss>cutoff;
            if(warning&&policy!==8192)hard.push('SNR');
            const rating=r.psy.score+penalty*prod.loss;
            if(['extended','active','old'].includes(name)){
                assert.equal(prod.allowed,hard.length===0);assert.equal(prod.rating,rating);
            }
            return {row,rating,warning,reasons:hard};
        });
        const top=candidates.filter(r=>!r.reasons.length).sort((a,b)=>a.warning-b.warning||a.rating-b.rating)[0];
        const control=all.get(0)[i],w=top?.row;
        if(w)winners.push(w);
        if(policy===8192)assert(w?.shape!==0);
        counts[w?.shape??'rejected']=(counts[w?.shape??'rejected']||0)+1;
        choices.push([control.source,control.mode,name,limit,penalty,w?.shape??'none',w?.snr_db??'',
            w?.weighted_dbfs??'',w?.psy_score??'',+!!top?.warning,
            candidates.find(t=>t.row.shape===2)?.reasons.join('|')??'excluded'].join(','));
    }
    console.log('policy',name,counts);
    if(winners.length===36)compare(winners,all.get(0));
}
checkCSV('selection',choices);
console.log('PASS 396 full streams, 36 first renders, profile and timing logs, 216 selection comparisons');
