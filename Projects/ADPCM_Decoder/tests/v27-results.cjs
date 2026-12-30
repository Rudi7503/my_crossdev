// Run from Projects/ADPCM_Decoder. Validate paired logs without MP3 access.
const fs=require('node:fs'),assert=require('node:assert/strict');
function load(name,count){
    const lines=fs.readFileSync('tests/'+name+'.csv','utf8').trim().split(/\r?\n/);
    const fields=lines.shift().split(',');
    assert.equal(lines.length,count,name);
    const rows=lines.map(line=>{
        const values=line.split(',');
        assert.equal(values.length,fields.length);
        const row=Object.fromEntries(fields.map((f,i)=>[f,values[i]]));
        assert.equal(row.verify,'PASS');
        assert(+row.ms>0);
        return row;
    });
    const keys=rows.map(r=>[r.source,r.mode,r.variant||'',r.start||0].join('/'));
    assert.equal(new Set(keys).size,count);
    return rows;
}
const old=load('all-modes-v26-final',36),full=load('all-modes-v27-final',36);
const time=load('v27-timing',108);
const match=(r,data)=>data.find(b=>b.source===r.source&&b.mode===r.mode);
const sum=(data,k)=>data.reduce((z,r)=>z+Number(r[k]),0);
const change=(key,oldKey=key,data=old)=>full.reduce((z,r)=>z+(r[key]-match(r,data)[oldKey]),0)/full.length;
for(const r of full){
    const prev=match(r,old);
    assert.equal(r.bytes,prev.bytes);
    assert.equal(r.frames,prev.frames);
    assert(+r.accepted<=+r.proposed&&+r.proposed<=+r.tested);
    assert.equal(+r.accepted,+r.repaired);
    assert(+r.snr_db>=+r.fast_snr&&+r.psy_score<=+r.base_score);
    assert(+r.ms_clips<=+r.fast_clips&&+r.peak<=+r.fast_peak);
    assert(+r.fast_ms>0&&+r.polish_ms>=0);
    const group=time.filter(t=>t.mode===r.mode&&t.source===r.source);
    assert.equal(group.length,3);
    const [ref,fast,final]=['V26','fast','adaptive'].map(tag=>group.find(g=>g.variant===tag));
    assert.equal(ref.bytes,fast.bytes);
    assert.equal(ref.bytes,final.bytes);
    assert(+final.snr_db>=+fast.snr_db&&+final.psy_score<=+fast.psy_score);
    assert(+final.clips<=+fast.clips&&+final.peak<=+fast.peak);
}
console.log('PASS 36 complete pairs and 36 timing triplets');
console.log('tested / proposed / accepted',...['tested','proposed','accepted'].map(k=>sum(full,k)));
console.log('delta vs V26, SNR / weighted / NMR / model',...['snr_db','weighted_dbfs','nmr_db','psy_score'].map(k=>change(k).toFixed(4)));
console.log('delta vs fast, SNR / weighted',change('snr_db','fast_snr',full).toFixed(5),change('weighted_dbfs','base_weighted_dbfs',full).toFixed(5));
for(const variant of ['V26','fast','adaptive']){
    const rows=time.filter(r=>r.variant===variant);
    console.log(variant,(sum(rows,'ms')/rows.length).toFixed(1),'ms per excerpt');
}
