const fs=require('node:fs'),assert=require('node:assert/strict');
function load(name){
    const [header,...lines]=fs.readFileSync('tests/all-modes-'+name+'.csv','utf8').trim().split(/\r?\n/);
    const keys=header.split(',');
    return lines.map(line=>{
        const values=line.split(',');
        assert.equal(values.length,keys.length);
        return Object.fromEntries(keys.map((k,i)=>[k,values[i]!==''&&Number.isFinite(+values[i])?+values[i]:values[i]]));
    });
}
const key=r=>[r.source,r.mode,r.start??0].join('/');
function check(rows,base,n){
    assert.equal(rows.length,n);
    assert.equal(new Set(rows.map(key)).size,n);
    rows.forEach((r,i)=>{
        const b=base[i];
        assert.equal(r.verify,'PASS');assert.equal(b.verify,'PASS');
        assert.equal(key(r),key(b));
        assert.equal(r.bytes,b.bytes);assert.equal(r.frames,b.frames);
        for(const k of ['snr_db','nmr_db','worst1_db','disturbed_pct','ehs_pct','weighted_dbfs','psy_score'])
            assert(Number.isFinite(r[k]),k);
        assert(r.disturbed_pct>=0&&r.disturbed_pct<=100);
        assert(r.worst1_db>=r.nmr_db);
        assert(r.worst_at_s>=0&&r.worst_at_s<r.frames/44100+.001);
        assert.equal(r.icld_db==='',r.channels===1);
    });
}
const all=load('v24-final'),old=load('v23'),neutral=load('v24floor0'),auto=load('v24floor4096');
check(all,old,36);check(neutral,load('v23pass3'),72);check(auto,neutral,72);
all.forEach((r,i)=>{
    const b=old[i];
    assert(r.snr_db>=b.snr_db-.000501&&r.ms_clips<=b.ms_clips);
    assert(r.psy_score<=r.base_score);
    assert.equal(r.channels,b.channels);
});
auto.forEach((r,i)=>{
    const b=neutral[i];
    assert(r.snr_db>=b.snr_db-1.001&&r.ms_clips<=b.ms_clips);
    assert(r.worst1_db<=b.worst1_db+1.001);
    assert([0,512,1024,2048].includes(r.actual_shape));
});
const sum=(a,k)=>a.reduce((s,r)=>s+r[k],0);
const accepted=all.filter(r=>r.repaired>0);
console.log('PASS 36 full and 144 short runs',accepted.length,'refined',sum(all,'repaired'),'sections');
