// Recompute all short comparisons without Playwright or any source audio.
const fs=require('node:fs'),assert=require('node:assert/strict');
const {source,digest}=require('./adpx-bench.cjs');
const file=f=>fs.readFileSync('tests/v31-'+f,'utf8').replace(/\r/g,'');
const read=f=>JSON.parse(file(f+'.json'));
const parse=data=>{
    const [head,...lines]=data.trim().split('\n'),cols=head.split(',');
    return lines.map(line=>{
        const values=line.split(',');
        assert.equal(values.length,cols.length);
        return Object.fromEntries(cols.map((k,i)=>[k,values[i]===''||isNaN(values[i])?values[i]:+values[i]]));
    });
};
function pair(stage){
    const meta=read(stage),csv=file(stage+'.csv');
    assert.equal(digest(csv),meta.csvSHA256);
    assert.equal(digest(JSON.stringify([meta.base,meta.configs])),meta.configSHA256);
    for(const [id,hash] of Object.entries(meta.workerSHA256))assert.equal(hash,digest(source(id)));
    const rows=parse(csv);
    assert.equal(rows.length,216);assert.equal(meta.rows,216);
    assert.equal(meta.jobs,1);
    const pairs=[];
    for(let i=0;i<rows.length;i+=2){
        const a=rows[i],b=rows[i+1];
        for(const k of ['source','mode','start','frames','bytes','pcm_sha256','requested'])assert.equal(a[k],b[k]);
        for(const [j,row] of [a,b].entries()){
            assert.equal(row.variant,meta.configs[j][0]+'-'+j);
            assert.equal(row.verify,'PASS');assert.equal(row.frames,8192);
            assert.equal(row.tested,row.no_join+row.no_valid_join+row.proposed);
            assert(row.ms>0&&row.verify_ms>0&&row.eligible>=1);
            if(row.model_mode!=='off')assert(Number.isFinite(row.score31)&&row.winner_model_ms>=0);
            else assert.equal(row.score31,'');
        }
        if(stage==='choice'){
            assert.equal(a.requested,4097);assert.equal(a.model_mode,'report');assert.equal(b.model_mode,'select');
            assert.equal(a.candidates,7);assert.equal(b.candidates,7);assert.equal(a.eligible,b.eligible);
            assert(b.score31<=a.score31+1e-6);
        }else{
            assert.equal(a.model_mode,'off');assert.equal(b.model_mode,'report');
            assert.equal(a.shape,2);assert.equal(b.shape,2);
            assert.equal(a.adpx_sha256,b.adpx_sha256);
        }
        if(a.shape===b.shape)assert.equal(a.adpx_sha256,b.adpx_sha256);
        if(a.adpx_sha256===b.adpx_sha256){
            for(const k of ['psy_score','snr_db','weighted_dbfs','ms_clips','peak'])assert.equal(a[k],b[k]);
            if(stage==='choice')assert.equal(a.score31,b.score31);
        }
        pairs.push({a,b});
    }
    assert.equal(new Set(pairs.map(({a})=>[a.source,a.mode,a.start].join('/'))).size,108);
    assert.equal(new Set(pairs.map(({a})=>a.mode)).size,18);
    return pairs;
}
const timings=pair('timing'),choices=pair('choice');
for(const [i,{a}] of choices.entries())assert.equal(a.pcm_sha256,timings[i].a.pcm_sha256);
const lines=['group,pairs,timing_v30_ms,timing_v31_ms,overhead_pct,changed_shape,changed_bytes,lower_weighted,higher_weighted,delta_weighted_db,delta_snr_db,delta_legacy,delta_model31,delta_clips,larger_peaks'];
const group=(pairs,g)=>pairs.filter(({a})=>g==='all'||parseInt(a.mode,10)===g);
for(const g of [2,3,4,5,6,32,42,53,'all']){
    const t=group(timings,g),c=group(choices,g);
    const mean=(arr,fn)=>arr.reduce((s,v)=>s+fn(v),0)/arr.length;
    const time=who=>mean(t,v=>v[who].ms);
    const delta=key=>mean(c,({a,b})=>b[key]-a[key]);
    const count=fn=>c.filter(({a,b})=>fn(a,b)).length;
    const row=[g,c.length,time('a'),time('b'),100*(time('b')/time('a')-1),
        count((a,b)=>a.shape!==b.shape),count((a,b)=>a.adpx_sha256!==b.adpx_sha256),
        count((a,b)=>b.weighted_dbfs<a.weighted_dbfs-1e-6),count((a,b)=>b.weighted_dbfs>a.weighted_dbfs+1e-6),
        ...['weighted_dbfs','snr_db','psy_score','score31'].map(delta),
        Math.round(c.length*delta('ms_clips')),count((a,b)=>b.peak>a.peak)];
    lines.push(row.map(x=>typeof x==='number'?+x.toFixed(7):x).join(','));
}
const csv=lines.join('\n')+'\n';
if(process.argv.includes('--write'))fs.writeFileSync('tests/v31-summary.csv',csv);
else assert.equal(file('summary.csv'),csv);
const ui=read('ui');
assert.equal(ui.workerSHA256,digest(source(31)));assert.deepEqual(ui.errors,[]);
for(const mode of ['report','select','off'])
    assert(ui.history.some(r=>r.modelMode===mode&&r.candidates===21&&(mode==='off'?r.score31===undefined:Number.isFinite(r.score31))));
console.log(lines.at(-1));
console.log('PASS 108 timing pairs, 108 profile comparisons, browser and JSON modes');
