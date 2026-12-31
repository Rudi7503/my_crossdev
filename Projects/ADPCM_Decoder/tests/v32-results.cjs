// Offline archive and comparison checks. No browser, hardware or MP3 required.
const fs=require('node:fs'),assert=require('node:assert/strict');
const {source,digest}=require('./adpx-bench.cjs');
const file=f=>fs.readFileSync('tests/'+f,'utf8').replace(/\r/g,'');
const info=f=>JSON.parse(file(f+'.json'));
function read(stage,n){
    const text=file(stage+'.csv'),m=info(stage);
    assert.equal(digest(text),m.csvSHA256,stage);
    if(!stage.startsWith('v31-'))assert.equal(m.rows,n);
    if(m.configs){
        assert.equal(m.configSHA256,digest(JSON.stringify([m.base,m.configs])));
        for(const [id,hash] of Object.entries(m.workerSHA256))assert.equal(hash,digest(source(id)));
    }
    const [head,...lines]=text.trim().split('\n'),cols=head.split(',');
    assert.equal(lines.length,n);
    return lines.map((line,i)=>{
        const fields=line.split(',');assert.equal(fields.length,cols.length);
        const row=Object.fromEntries(cols.map((k,j)=>[k,fields[j]!==''&&!isNaN(fields[j])?+fields[j]:fields[j]]));
        assert.equal(row.verify,'PASS');if(!m.configs)return row;
        const index=i%m.configs.length,[v,shape,opt]=m.configs[index];
        assert.equal(row.variant,v+'-'+index);assert.equal(row.shape,shape);
        for(const k of ['snr_db','psy_score','ms_clips','peak','weighted_dbfs','ms','verify_ms'])
            assert(Number.isFinite(row[k]));
        assert(row.ms>0&&row.verify_ms>0);
        if(!stage.startsWith('v32-'))return row;
        assert.equal(row.repaired,row.accepted+row.wave_accepted);
        assert.equal(row.tested,row.no_join+row.no_valid_join+row.proposed);
        assert.equal(row.snr_db>=row.fast_snr,true);
        assert.equal(row.psy_score<=row.fast_score,true);
        assert.equal(row.feedback_checks,row.proposed+row.feedback_rejected+row.shape_rejected);
        const active=opt.wavelet&&[2,3,32,42,53].includes(parseInt(row.mode,10));
        assert.equal(row.wave_filter,active?opt.wavelet:'off');
        if(active){
            assert(row.wave_tested>0&&row.wave_analysis_ms>0&&row.wave_ms>=row.wave_analysis_ms);
            assert.equal(row.wave_accepted,row.wave_reason==='accepted'?row.wave_proposed:0);
            if(row.wave_accepted)assert(row.wave_accepted<=row.wave_tested&&row.wave_after<=row.wave_before);
        }else assert.equal(row.wave_tested+row.wave_ms+row.wave_proposed,0);
        return row;
    });
}
const key=r=>[r.source,r.mode,r.start].join(':');
const map=rows=>new Map(rows.map(r=>[key(r),r]));
const select=(a,n)=>a.filter(r=>r.variant.endsWith('-'+n));
const score=read('v31-score',54);
assert.equal(info('v31-score').analysis.workerSHA256,digest(source(31)));
const baseline=read('v30-19-release-full',36);
for(const r of baseline){
    const v=score.find(x=>x.adpx_sha256===r.adpx_sha256);
    assert(v&&v.pcm_sha256===r.pcm_sha256&&v.mode===r.mode&&v.source===r.source);
    r.score31=v.score;
}
const screen=read('v32-screen',432),timing=read('v32-timing',324);
const original=select(screen,0),clock=select(timing,0);
const screenMap=map(original),stamp=map(clock);
assert.equal(screenMap.size,108);assert.equal(stamp.size,108);
const deltas=['filter,source,mode,changed,reason,accepted,delta_weighted_db,delta_snr_db,delta_score31,delta_legacy,delta_peak,delta_clips,delta_pre_db,delta_tail_db,delta_bass_db'];
const summary=['filter,group,pairs,changed,lower_weighted,higher_weighted,delta_weighted_db,delta_snr_db,delta_score31,accepted,proposed,v31_ms,v32_ms,overhead_pct'];
const groups=[2,3,4,5,6,32,42,53,'all'];
const part=(rows,g)=>rows.filter(r=>g==='all'||parseInt(r.mode,10)===g);
const sum=(a,k)=>a.reduce((s,r)=>s+r[k],0),avg=(a,k)=>sum(a,k)/a.length;
const line=a=>a.map(v=>typeof v==='number'?+v.toFixed(8):v).join(',');
function paired(a,b){
    for(const k of ['source','mode','start','frames','shape','pcm_sha256','bytes'])
        assert.equal(a[k],b[k],k+' '+key(a));
    const changed=a.adpx_sha256!==b.adpx_sha256;
    assert.equal(changed,!!a.wave_accepted);
    if(changed){
        assert(a.snr_db>=b.snr_db&&a.peak<=b.peak&&a.ms_clips<=b.ms_clips);
        assert(a.score31<=b.score31&&a.psy_score<=b.psy_score&&a.worst1_db<=b.worst1_db+.050001);
        assert.equal(a.wave_before,b.score31);assert.equal(a.wave_after,a.score31);
        if(b.attacks)assert(a.pre_dbfs<=b.pre_dbfs+.100001);
    }else for(const k of ['snr_db','weighted_dbfs','score31','psy_score','peak','ms_clips'])assert.equal(a[k],b[k]);
    return changed;
}
for(const r of [...select(screen,1),...clock])assert(!paired(r,screenMap.get(key(r))));
const off=read('v32-off-full',36),prior=map(baseline);
for(const row of off)assert(!paired(row,prior.get(key(row))));
const probe=read('v31-probe',54);
for(const [i,filter] of ['coif1','db1'].entries()){
    const saved=map(select(screen,i+2)),times=select(timing,i+1);
    for(const r of times){
        paired(r,stamp.get(key(r)));
        const expected=saved.get(key(r));
        for(const k of ['adpx_sha256','wave_accepted','wave_proposed','wave_reason','score31'])
            assert.equal(r[k],expected[k]);
    }
    const rows=read('v32-'+filter+'-full',36),reference=map(baseline);
    assert.equal(map(rows).size,36);
    for(const r of rows){
        const b=reference.get(key(r)),changed=paired(r,b);
        const prev=probe.find(x=>x.adpx_sha256===b.adpx_sha256);
        assert(prev&&r.attacks===prev.events);
        const bass=10*Math.log10(r.bass_energy/32768**2)-prev.bass_dbfs;
        const pre=10*Math.log10(r.pre_energy/32768**2)-prev.pre_dbfs;
        assert(bass<=.050001&&pre<=.050001);
        deltas.push(line([filter,r.source,r.mode,+changed,r.wave_reason,r.wave_accepted,
            ...['weighted_dbfs','snr_db','score31','psy_score','peak','ms_clips','pre_dbfs','worst1_db'].map(k=>r[k]-b[k]),bass]));
    }
    for(const g of groups){
        const a=part(rows,g),b=part(baseline,g),t=part(times,g),c=part(clock,g);
        const d=a.map(r=>r.weighted_dbfs-reference.get(key(r)).weighted_dbfs);
        const speed=avg(t,'ms'),before=avg(c,'ms');
        summary.push(line([filter,g,a.length,a.filter(r=>r.wave_accepted).length,d.filter(x=>x< -1e-6).length,
            d.filter(x=>x>1e-6).length,...['weighted_dbfs','snr_db','score31'].map(k=>avg(a,k)-avg(b,k)),
            sum(a,'wave_accepted'),sum(a,'wave_proposed'),before,speed,100*(speed/before-1)]));
    }
}
const ui=info('v32-ui'),replay=info('v32-replay');
for(const m of [ui,replay])assert.equal(m.workerSHA256,digest(source(32)));
assert.deepEqual(ui.errors,[]);
for(const filter of ['coif1','db1'])assert(ui.history.some(r=>r.wavelet===filter&&r.waveReason));
const check=read('v32-replay',44);
assert.equal(sum(check,'proposals'),replay.verified);
assert.equal(replay.interior+replay.partial,replay.verified);
assert(replay.overlaps&&replay.changedBoundaries);
for(const [name,rows] of [['deltas',deltas],['summary',summary]]){
    const csv=rows.join('\n')+'\n';
    if(process.argv.includes('--write'))fs.writeFileSync('tests/v32-'+name+'.csv',csv);
    else assert.equal(file('v32-'+name+'.csv'),csv);
}
console.log('PASS 432 short outputs, 324 timing rows, 108 full comparisons, replay and UI');
