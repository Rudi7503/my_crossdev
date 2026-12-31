// Verify saved V30b measurements with Node. No browser or MP3 required.
const fs=require('node:fs'),assert=require('node:assert/strict');
const {source,digest}=require('./adpx-bench.cjs');
const {withHorizon}=require('./v30-horizon.cjs');
const hashes={29:digest(source(29)),30:digest(source(30)),'30b':digest(source('30b'))};
const exploratory=digest(withHorizon(source('30b')));
function read(name,n){
    const base='tests/'+name;
    const info=JSON.parse(fs.readFileSync(base+'.json','utf8'));
    const csv=fs.readFileSync(base+'.csv','utf8').replace(/\r/g,'');
    assert.equal(digest(csv),info.csvSHA256,name);
    assert.equal(info.rows,n);
    if(name==='v30-replay'||name==='v30-horizon'){
        assert.equal(info.workerSHA256,name==='v30-replay'?hashes['30b']:exploratory);
    }else{
        assert.equal(info.configSHA256,digest(JSON.stringify([info.base,info.configs])));
        for(const [v,hash] of Object.entries(info.workerSHA256))
            assert.equal(hash,name.includes('-horizon')?exploratory:hashes[v],name);
    }
    const [head,...lines]=csv.trim().split('\n'),cols=head.split(',');
    assert.equal(lines.length,n);
    return lines.map((line,i)=>{
        const vals=line.split(',');
        assert.equal(vals.length,cols.length);
        const row=Object.fromEntries(cols.map((k,j)=>[k,vals[j]===''||isNaN(vals[j])?vals[j]:+vals[j]]));
        if(name==='v30-horizon'){
            assert.equal(row.verify,row.depth*row.bits<=12?'EXACT_CHECK':'BOUND_CHECK');
            assert(row.bound_skips>0);
            if(row.verify==='EXACT_CHECK')assert(row.exact_minima<=row.cases&&row.mean_excess>=0);
            return row;
        }
        assert.equal(row.verify,'PASS');assert(row.ms>0);
        if(name==='v30-replay')return row;
        const variant=i%info.configs.length,[v,shape,opt]=info.configs[variant];
        assert.equal(row.variant,v+'-'+variant);
        assert.equal(row.shape,shape);
        for(const k of ['snr_db','weighted_dbfs','psy_score','ms_clips','peak'])assert(Number.isFinite(row[k]));
        assert(row.snr_db>=row.fast_snr&&row.psy_score<=row.fast_score);
        assert.equal(row.repaired,row.accepted);
        assert(row.proposed===row.accepted||row.accepted===0);
        if(row.shape)assert.equal(row.feedback_checks,row.feedback_rejected+row.shape_rejected+row.proposed);
        if(v==='30b'){
            assert.equal(row.window_back,opt.windowBack);
            assert.equal(row.ends,opt.windowBack?opt.windowEnds:1);
            assert.equal(row.tested,row.no_join+row.no_valid_join+row.proposed);
            assert.equal(row.proposed,row.accepted+row.whole_rejected);
            assert(row.verify_ms>0&&row.no_gain<=row.no_join);
            assert(row.extended<=row.tested&&row.extension_won<=row.extended);
            if(!opt.extendWindow)assert.equal(row.extended,0);
            if(row.ends===1)assert.equal(row.other_end,0);
            const histogram=[16,32,64,128,256].map(n=>row['back'+n]);
            assert.equal(histogram.reduce((a,b)=>a+b),row.window_back?row.tested:0);
            if(row.window_back&&row.window_back!=='auto')assert.equal(row['back'+row.window_back],row.tested);
        }
        return row;
    });
}
const key=r=>[r.source,r.start,r.mode].join('/');
const sum=(a,k)=>a.reduce((z,r)=>z+r[k],0);
const series=(a,i)=>a.filter(r=>r.variant.endsWith('-'+i));
const f=x=>x.toFixed(7);
const summary=['experiment,source,mode,frames,reference,delta_snr_db,delta_weighted_db,delta_score,delta_peak,delta_clips,delta_accepted,whole_rejected,hash_changed'];
function compare(name,rows,ref,expectSame=false,archive=false){
    assert.equal(rows.length,ref.length);
    assert.equal(new Set(rows.map(key)).size,rows.length);
    let same=0,better=0,worse=0;
    rows.forEach((r,i)=>{
        const b=ref[i];
        for(const k of ['source','mode','start','frames','shape','pcm_sha256','bytes','fast_snr','fast_score'])
            assert.equal(r[k],b[k],name+' '+key(r)+' '+k);
        const changed=r.adpx_sha256!==b.adpx_sha256;
        if(!changed){
            same++;
            for(const k of ['snr_db','weighted_dbfs','psy_score','peak','ms_clips'])assert.equal(r[k],b[k]);
        }
        const diff=r.weighted_dbfs-b.weighted_dbfs;
        if(diff>1e-6)worse++;
        if(diff< -1e-6)better++;
        if(archive)summary.push([name,r.source,r.mode,r.frames,archive,
            f(r.snr_db-b.snr_db),f(diff),f(r.psy_score-b.psy_score),r.peak-b.peak,r.ms_clips-b.ms_clips,
            r.accepted-b.accepted,r.whole_rejected,+changed].join(','));
    });
    if(expectSame)assert.equal(same,rows.length,name);
    const delta=k=>f((sum(rows,k)-sum(ref,k))/rows.length);
    console.log(name,rows.length,'same',same,'weighted wins/losses',better,worse,'accepted',sum(rows,'accepted'),
        'delta SNR, weighted, model',delta('snr_db'),delta('weighted_dbfs'),delta('psy_score'));
}
const windows=read('v30-04-windows',864),ends=read('v30-05-endings',432);
const timing=read('v30-07-timing',324),probes=read('v30-08-horizon',216);
const control=series(windows,0),auto=series(windows,7);
compare('off',series(windows,1),control,true);
for(let i=2;i<=7;i++)compare('back '+series(windows,i)[0].window_back,series(windows,i),control);
compare('repeat auto',series(ends,3),auto,true);
compare('repeat control',series(timing,0),control,true);
compare('repeat timed auto',series(timing,1),auto,true);
compare('repeat timed 16',series(timing,2),series(windows,2),true);
compare('research control',series(probes,0),auto,true);
compare('long forecast',series(probes,1),auto);
const other=r=>![2,3,32,42,53].includes(parseInt(r.mode,10));
compare('unaffected',series(probes,1).filter(other),auto.filter(other),true);
for(const [id,baseline] of [[2,'v30-01-4-full'],[16,'v30-01-4-full'],[3,'v30-06-base3-full'],[0,'v29-04-0-full']]){
    const name='v30-06-'+id+'-full';
    compare(name,read(name,36),read(baseline,36),false,baseline);
}
const future=read('v30-09-horizon-full',36),reference=read('v30-06-2-full',36);
compare('v30-09-horizon-full',future,reference,false,'v30-06-2-full');
compare('unaffected full',future.filter(other),reference.filter(other),true);
const replay=read('v30-replay',33);
const info=JSON.parse(fs.readFileSync('tests/v30-replay.json','utf8'));
assert.equal(info.verified,sum(replay,'proposals'));
assert.equal(info.interior+info.partial,info.verified);
assert.equal(info.overlaps,sum(replay,'overlaps'));
assert.equal(info.otherEnds,sum(replay,'other_end'));
assert.equal(info.extended,sum(replay,'extension_won'));
assert(info.changedBoundaries>0&&info.overlaps>0&&info.otherEnds>0);
const h=read('v30-horizon',14);
assert.equal(sum(h,'cases'),966);
assert.equal(sum(h.filter(r=>r.verify==='EXACT_CHECK'),'cases'),345);
const ui=JSON.parse(fs.readFileSync('tests/v30-window-ui.json','utf8'));
assert.equal(ui.version,'30b');assert.equal(ui.workerSHA256,hashes['30b']);assert.deepEqual(ui.errors,[]);
for(const back of [0,16,'auto'])assert(ui.history.some(r=>r.back===back));
assert(ui.history.some(r=>r.candidates===21&&r.shape>0&&r.back==='auto'));
assert(ui.history.every(r=>r.ms>0&&r.bytes>21&&Number.isFinite(r.snr)&&Number.isFinite(r.model)));
const csv=summary.join('\n')+'\n',output='tests/v30-window-deltas.csv';
if(process.argv.includes('--write'))fs.writeFileSync(output,csv);
else assert.equal(fs.readFileSync(output,'utf8').replace(/\r/g,''),csv);
console.log('PASS 180 full comparisons, 1836 short results, state and forecast checks');
