// Pair by decoded source, format and start frame. All signed deltas are
// candidate minus reference. Weighting is never part of the selection rule.
const fs=require('node:fs'),assert=require('node:assert/strict');
const {source,digest}=require('./adpx-bench.cjs');
const file=f=>fs.readFileSync('tests/'+f,'utf8').replace(/\r/g,'');
const info=f=>JSON.parse(file(f+'.json'));
function read(name){
    const text=file(name+'.csv');
    const [head,...lines]=text.trim().split('\n'),cols=head.split(',');
    if(name.startsWith('v32')){
        const m=info(name);
        assert.equal(digest(text),m.csvSHA256);
        assert.equal(m.rows,lines.length);
        if(name.startsWith('v32b')){
            const worker=['v32b-release','v32b-timing'].includes(name)?'32b':32;
            assert.equal(m.dependencies[0],digest(source(worker)));
            for(const [key,value] of Object.entries(m.sources)){
                const ref=info('v32b-steps').sources[key];
                assert.equal(value.mp3SHA256,ref.mp3SHA256);assert.equal(value.frames,ref.frames);
            }
        }
    }
    return lines.map(line=>{
        const values=line.split(',');assert.equal(values.length,cols.length);
        const row=Object.fromEntries(cols.map((k,i)=>[k,values[i]!==''&&!isNaN(values[i])?+values[i]:values[i]]));
        assert.equal(row.verify,'PASS');return row;
    });
}
const key=r=>[r.source,r.mode,r.start||0].join('/');
const map=rows=>new Map(rows.map(r=>[key(r),r]));
const select=(a,name)=>a.filter(r=>r.trial===name||r.variant===name);
const steps=read('v32b-steps'),clips=read('v32b-peaks'),grid=read('v32b-grid'),full=read('v32b-full');
const off=map(select(steps,'original')),archive=map(select(full,'original'));
const summaries=['stage,trial,group,pairs,changed,weighted_better,weighted_worse,delta_weighted_db,best_db,worst_db,delta_snr_db,delta_model,delta_legacy,delta_height,delta_energy_db,delta_shift,delta_pre_mse,reference_ms,trial_ms,overhead_pct'];
const mean=a=>a.reduce((s,v)=>s+v,0)/a.length;
const line=a=>a.map(v=>typeof v==='number'?+v.toFixed(8):v).join(',');
function summarize(stage,trial,rows,baseline){
    const groups=['all',...new Set(rows.map(r=>parseInt(r.mode,10))),...new Set(rows.map(r=>r.mode))];
    for(const g of groups){
        const a=rows.filter(r=>g==='all'||r.mode===g||parseInt(r.mode,10)===g);
        const ref=r=>baseline.get(key(r));
        for(const r of a){
            const b=ref(r);
            for(const k of ['pcm_sha256','bytes'])assert.equal(r[k],b[k]);
        }
        const peak=a.filter(r=>r.events&&ref(r).events);
        const delta=(k,data=a)=>data.map(r=>r[k]-ref(r)[k]);
        const weighted=delta('weighted');
        const times=stage==='timing'?[mean(a.map(r=>ref(r).ms)),mean(a.map(r=>r.ms))]:[];
        if(times.length)times.push(100*(times[1]/times[0]-1));
        summaries.push(line([stage,trial,g,a.length,a.filter(r=>r.adpx_sha256!==ref(r).adpx_sha256).length,
            weighted.filter(x=>x<0).length,weighted.filter(x=>x>0).length,mean(weighted),Math.min(...weighted),Math.max(...weighted),
            ...['snr','score','legacy'].map(k=>mean(delta(k))),
            ...['peak_height_error','peak_energy_db','peak_shift','peak_pre_mse'].map(k=>peak.length?mean(delta(k,peak)):''),
            ...times.length?times:['','','']]));
    }
}
summarize('steps','variable-depth',select(steps,'original'),map(select(steps,'no-forecast')));
for(const k of ['trim','spread'])summarize('peaks',k,select(clips,k),off);
for(const k of [8,10,12,14,16,18,20,'auto','careful'])summarize('grid',k,select(grid,k),off);
for(const k of ['careful','trim','spread',14])summarize('full',k,select(full,k),archive);
function save(name,lines){
    const text=lines.join('\n')+'\n';
    if(process.argv.includes('--write'))fs.writeFileSync('tests/v32b-'+name+'.csv',text);
    assert.equal(file('v32b-'+name+'.csv')===text,true,name+' out of date');
}
if(!process.argv.includes('--lab')){
    const ui=info('v32b-ui');
    assert.equal(digest(source('32b')),ui.workerSHA256);assert.deepEqual(ui.errors,[]);
    const timing=read('v32b-timing'),release=read('v32b-release');
    const v32=map(read('v32-off-full')),v28=map(read('all-modes-v28-feedback2')),v28b=map(read('all-modes-v28-final'));
    const history=['source,mode,selected,delta_weighted_v32,delta_weighted_v28_feedback2,delta_weighted_v28_16bands,delta_snr_fast,delta_legacy_fast'];
    for(const [stage,rows,lookup] of [['timing',timing,off],['release',release,archive]]){
        const before=map(select(rows,'off'));
        assert.equal(before.size,stage==='timing'?108:36);
        for(const [k,r] of before)assert.equal(lookup.get(k).adpx_sha256,r.adpx_sha256);
        const all=select(rows,'all');
        summarize(stage,'all',all,before);
        if(stage==='timing')continue;
        summarize(stage,'fixed',select(rows,'fixed'),before);
        for(const r of all){
            const k=key(r),old=v32.get(k),f=v28.get(k),bands=v28b.get(k);
            for(const ref of [old,f,bands]){
                assert.equal(ref.frames,r.count);assert.equal(r.bytes,ref.bytes);
            }
            assert.equal(old.pcm_sha256,r.pcm_sha256);
            history.push(line([r.source,r.mode,r.selected,r.weighted-archive.get(k).weighted,r.weighted-f.weighted_dbfs,
                r.weighted-bands.weighted_dbfs,r.snr-old.fast_snr,r.legacy-old.fast_score]));
        }
    }
    save('history',history);
    save('summary',summaries);
}
console.log('PASS',summaries.length-1,'groups');
