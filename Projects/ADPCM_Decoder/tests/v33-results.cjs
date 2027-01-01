const fs=require('node:fs'),assert=require('node:assert/strict');
const {source,digest}=require('./adpx-bench.cjs'),{experiment}=require('./v33-pairs.cjs');
const read=f=>fs.readFileSync('tests/'+f,'utf8').replace(/\r/g,'');
function load(name){
    const text=read(name+'.csv'),m=JSON.parse(read(name+'.json'));
    assert.equal(digest(text),m.csvSHA256);
    if(name==='v33-pairs'){
        assert.equal(digest(experiment(source('32b'))),m.workerSHA256['32b']);
        assert.equal(digest(source(32)),m.workerSHA256[32]);
    }
    const [head,...lines]=text.trim().split('\n'),cols=head.split(',');
    return lines.map(line=>{
        const cells=line.split(',');assert.equal(cells.length,cols.length);
        const row=Object.fromEntries(cols.map((k,i)=>[k,cells[i]!==''&&!isNaN(cells[i])?+cells[i]:cells[i]]));
        assert.equal(row.verify,'PASS');return row;
    });
}
const key=r=>[r.source,r.start,r.mode].join('/');
const full=load('v32-off-full'),short=load('v33-pairs');
assert.equal(full.length,36);assert.equal(short.length,216);
const orig=new Map(load('v32b-steps').filter(r=>r.trial==='original').map(r=>[key(r),r]));
const delta=['source,start,mode,changed,ms_before,ms_after,delta_weighted_db,delta_snr_db,delta_model,delta_clips,delta_icld_db,delta_icpd_deg,delta_icc'];
const line=a=>a.map(v=>typeof v==='number'?+v.toFixed(7):v).join(',');
const sum=(a,f)=>a.reduce((s,r)=>s+f(r),0);
const trials=[];
for(let i=0;i<short.length;i+=2){
    const a=short[i],b=short[i+1];
    assert.equal(key(a),key(b));assert.equal(a.variant,'32-0');assert.equal(b.variant,'32b-1');
    assert.equal(a.adpx_sha256,orig.get(key(a)).adpx_sha256);
    assert.equal(a.pcm_sha256,orig.get(key(a)).pcm_sha256);
    for(const k of ['pcm_sha256','shape','frames','bytes'])assert.equal(a[k],b[k]);
    const changed=a.adpx_sha256!==b.adpx_sha256;
    if(!a.mode.endsWith('MS'))assert(!changed);
    const diff=['weighted_dbfs','snr_db','score31','ms_clips','icld_db','icpd_deg','icc'].map(k=>a[k]===''?'':b[k]-a[k]);
    trials.push({a,b,changed,diff});
    delta.push(line([a.source,a.start,a.mode,+changed,a.ms,b.ms,...diff]));
}
for(const mode of ['MS','2MS','3MS','4MS','5MS','6MS','32MS','42MS','53MS']){
    const r=trials.filter(t=>mode==='MS'?t.a.mode.endsWith(mode):t.a.mode===mode);
    console.log(mode,r.length,r.filter(t=>t.changed).length,r.filter(t=>t.diff[0]<0).length,
        line([100*(sum(r,t=>t.b.ms)/sum(r,t=>t.a.ms)-1),...r[0].diff.map((_,i)=>sum(r,t=>t.diff[i])/r.length)]));
}
const layouts=['source,frame_bits,mode,bytes,weighted_dbfs,snr_db,score31,clips,icld_db,icpd_deg,icc,lowest_weighted,lowest_model'];
for(const name of new Set(full.map(r=>r.source)))for(const [bits,modes] of [[5,['32MS']],[6,['3LR','3MS','42MS']],[8,['4LR','4MS','53MS']]]){
    const group=modes.map(mode=>full.find(r=>r.mode===mode&&r.source===name));
    for(const r of group){
        assert.equal(r.bytes,21+15*Math.ceil(r.frames*bits/120));
        assert.equal(r.pcm_sha256,group[0].pcm_sha256);
        assert.equal(r.shape,2);
        const best=k=>bits===5?'':+(r[k]===Math.min(...group.map(a=>a[k])));
        layouts.push(line([name,bits,r.mode,r.bytes,r.weighted_dbfs,r.snr_db,r.score31,r.ms_clips,r.icld_db,r.icpd_deg,r.icc,
            best('weighted_dbfs'),best('score31')]));
    }
}
for(const [name,rows] of [['deltas',delta],['layouts',layouts]]){
    const file='v33-'+name+'.csv',text=rows.join('\n')+'\n';
    if(process.argv.includes('--write'))fs.writeFileSync('tests/'+file,text);
    assert.equal(text,read(file));
}
const stereo=load('v33-stereo');
assert.equal(stereo.length,180);
for(const signal of ['equal','opposite','left','right','delay']){
    const group=stereo.filter(r=>r.signal===signal&&r.variant==='pairs'&&!r.auto);
    console.log(signal,group.length,Math.max(...group.map(r=>r.icpd_deg)),Math.max(...group.map(r=>r.icc)),
        Math.max(...group.map(r=>r.mono_output)),Math.max(...group.map(r=>r.side_output)));
}
const results=['trial,group,count,changed,lower_weighted,delta_weighted_db,worst_weighted_db,delta_snr_db,delta_score,delta_clips,delta_icld_db,delta_icpd_deg,delta_icc'];
function report(name,a,b){
    assert.equal(a.length,b.length);
    for(const mode of ['all','MS','LR',...new Set(a.map(r=>r.mode))]){
        const rows=[];
        for(let i=0;i<a.length;i++){
            const x=a[i],y=b[i];
            assert.equal(key(x),key(y));assert.equal(x.bytes,y.bytes);
            if(mode!=='all'&&mode!==x.mode&&!(['MS','LR'].includes(mode)&&x.mode.endsWith(mode)))continue;
            const metrics=r=>r.weighted_dbfs===undefined?[r.weighted,r.snr,r.score,r.clips,r.icld,r.icpd,r.icc]:
                [r.weighted_dbfs,r.snr_db,r.score31,r.ms_clips,r.icld_db,r.icpd_deg,r.icc];
            const before=metrics(x),after=metrics(y);
            rows.push({changed:x.adpx_sha256!==y.adpx_sha256,d:after.map((v,j)=>v-before[j])});
        }
        if(!rows.length)continue;
        const average=i=>sum(rows,r=>r.d[i])/rows.length;
        results.push(line([name,mode,rows.length,rows.filter(r=>r.changed).length,rows.filter(r=>r.d[0]<0).length,
            average(0),Math.max(...rows.map(r=>r.d[0])),...[1,2,3,4,5,6].map(average)]));
    }
}
const tested=load('v33-pairs-full');
assert.equal(tested.length,36);
assert.equal(JSON.parse(read('v33-pairs-full.json')).workerSHA256['32b'],digest(experiment(source('32b'))));
for(const [i,r] of tested.entries()){
    assert.equal(key(r),key(full[i]));assert.equal(r.pcm_sha256,full[i].pcm_sha256);
    if(!r.mode.endsWith('MS'))assert.equal(r.adpx_sha256,full[i].adpx_sha256);
}
report('pairs-full',full.filter(r=>r.mode.endsWith('MS')),tested.filter(r=>r.mode.endsWith('MS')));
const side=load('v33-side'),meta=JSON.parse(read('v33-side.json'));
assert.equal(meta.worker,digest(source('32b')));assert.equal(meta.test,digest(read('v33-side.cjs')));
assert.equal(side.length,312);
const controls=side.filter(r=>r.trial==='original');
for(const row of controls)assert.equal(row.adpx_sha256,orig.get(key(row)).adpx_sha256);
for(const method of ['bass','masked','treble'])report(method,controls,side.filter(r=>r.trial===method));
const summary=results.join('\n')+'\n';
if(process.argv.includes('--write'))fs.writeFileSync('tests/v33-summary.csv',summary);
assert.equal(read('v33-summary.csv'),summary);
console.log(results.filter(r=>r.split(',')[1]==='all').join('\n'));
