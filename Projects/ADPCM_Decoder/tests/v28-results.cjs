// Validate both complete tracks, the paired timing runs and the profile matrix.
// No local MP3, browser or additional modules needed for this step.
const fs=require('node:fs'),assert=require('node:assert/strict');
function load(name,count){
    const lines=fs.readFileSync('tests/'+name+'.csv','utf8').trim().split(/\r?\n/);
    const keys=lines.shift().split(',');
    assert.equal(lines.length,count,name);
    return lines.map(line=>{
        const values=line.split(',');
        assert.equal(values.length,keys.length);
        const row=Object.fromEntries(keys.map((k,i)=>[k,values[i]]));
        assert.equal(row.verify,'PASS');
        assert(+row.ms>0);
        return row;
    });
}
const key=r=>r.source+'/'+r.mode;
const base=load('all-modes-v27-final',36);
const probes=load('v28-profiles',252);
const sum=(a,f)=>a.reduce((x,r)=>x+(typeof f==='function'?f(r):+r[f]),0);
const mean=(a,f)=>sum(a,f)/a.length;
const fmt=n=>n.toFixed(5);
const one=(rows,predicate)=>{
    const matches=rows.filter(predicate);
    assert.equal(matches.length,1);
    return matches[0];
};
function checkCounts(r){
    assert(+r.accepted<=+r.proposed && +r.proposed<=+r.tested);
    assert(+r.feedback_checks<=+r.tested);
    if(+r.shape)assert.equal(+r.feedback_checks,+r.proposed+(+r.feedback_rejected)+(+r.shape_rejected));
}
assert.equal(new Set(base.map(key)).size,36);
for(const requested of [0,1,2,512,1024,2048,4096]){
    const rows=base.map(x=>one(probes,r=>key(r)===key(x)&&+r.requested===requested));
    for(const r of rows){
        checkCounts(r);
        assert(+r.snr_db>=+r.fast_snr&&+r.psy_score<=+r.fast_score);
        if(requested!==4096)assert.equal(+r.shape,requested);
        else{
            assert([0,512,1024,2048].includes(+r.shape));
            const chosen=one(probes,t=>key(t)===key(r)&&t.requested===r.shape);
            for(const f of ['bytes','snr_db','weighted_dbfs','psy_score'])assert.equal(r[f],chosen[f]);
        }
    }
    console.log('profile',requested,'SNR, weighted, model',...['snr_db','weighted_dbfs','psy_score'].map(f=>fmt(mean(rows,f))));
}
for(const shape of [2048,2]){
    const full=load('all-modes-v28-'+(shape===2?'feedback2':'final'),36);
    const times=load('v28-'+(shape===2?'feedback2-':'')+'timing',108);
    for(const prev of base){
        const r=one(full,t=>key(t)===key(prev));
        checkCounts(r);
        assert.equal(+r.shape,shape);
        for(const f of ['bytes','frames','channels'])assert.equal(r[f],prev[f]);
        assert.equal(r.accepted,r.repaired);
        assert(+r.snr_db>=+r.fast_snr && +r.psy_score<=+r.base_score);
        assert(+r.ms_clips<=+r.fast_clips && +r.peak<=+r.fast_peak);
        assert(+r.fast_ms>0 && +r.polish_ms>=0);
        const [ref,fast,final]=['V27','fast','adaptive'].map(tag=>
            one(times,t=>key(t)===key(prev)&&t.variant===tag&&+t.shape===shape));
        const probe=one(probes,t=>key(t)===key(prev)&&+t.requested===shape);
        for(const t of [ref,fast,final]){
            for(const f of ['frames','start','bytes'])assert.equal(t[f],probe[f]);
        }
        for(const f of ['snr_db','weighted_dbfs','psy_score','clips'])assert.equal(final[f],probe[f]);
        assert(+final.snr_db>=+fast.snr_db && +final.psy_score<=+fast.psy_score);
        assert(+final.peak<=+fast.peak && +final.clips<=+fast.clips);
    }
    console.log('PASS shape',shape,'36 complete pairs, 36 timing triplets');
    const timings=['V27','fast','adaptive'].map(tag=>mean(times.filter(r=>r.variant===tag),'ms'));
    console.log('mean ms',...timings.map(fmt),'time saved (%)',fmt(100*(1-timings[2]/timings[0])));
    console.log('tested, checks, state rejects, cost rejects, proposed, accepted',
        ...['tested','feedback_checks','feedback_rejected','shape_rejected','proposed','accepted'].map(f=>sum(full,f)));
    console.log('vs fast, SNR, weighted, model',fmt(mean(full,r=>r.snr_db-r.fast_snr)),
        fmt(mean(full,r=>r.weighted_dbfs-r.base_weighted_dbfs)),fmt(mean(full,r=>r.psy_score-r.base_score)));
    console.log('vs V27 adaptive without extra shaping, SNR, weighted, model');
    for(const format of ['all','2','3','4','5','6','32','42','53']){
        const inGroup=r=>format==='all'||r.mode.replace(/\D/g,'')===format;
        console.log(format,...['snr_db','weighted_dbfs','psy_score'].map(f=>
            fmt(mean(full.filter(inGroup),f)-mean(base.filter(inGroup),f))));
    }
}
