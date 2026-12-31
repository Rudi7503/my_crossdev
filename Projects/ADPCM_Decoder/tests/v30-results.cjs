// Validate both the preview build and the separate search experiments.
const fs=require('node:fs'),assert=require('node:assert/strict');
const {source,digest}=require('./adpx-bench.cjs');
const {withSearch}=require('./v30-search.cjs');
const hash=digest(source(30)),trialHash=digest(withSearch(source(30)));
function read(name,n){
    const base='tests/'+name;
    const meta=JSON.parse(fs.readFileSync(base+'.json','utf8'));
    const csv=fs.readFileSync(base+'.csv','utf8').replace(/\r/g,'');
    assert.equal(digest(csv),meta.csvSHA256);
    if(name==='v30-parents')assert.equal(meta.workerSHA256,trialHash);
    else{
        assert.equal(meta.configSHA256,digest(JSON.stringify([meta.base,meta.configs])));
        if(meta.workerSHA256[29])assert.equal(meta.workerSHA256[29],digest(source(29)));
        if(meta.workerSHA256[30])assert.equal(meta.workerSHA256[30],name==='v30-02-search'?trialHash:hash);
    }
    const [head,...lines]=csv.trim().split('\n'),cols=head.split(',');
    assert.equal(lines.length,n);
    return lines.map(line=>{
        const values=line.split(',');
        assert.equal(values.length,cols.length);
        const row=Object.fromEntries(cols.map((k,i)=>[k,values[i]===''||isNaN(values[i])?values[i]:+values[i]]));
        assert.equal(row.verify||row.verified,'PASS');
        assert(row.ms>0);
        if(row.variant?.startsWith('30-')){
            assert.equal(row.no_join+row.no_valid_join+row.proposed,row.tested);
            assert.equal(row.feedback_checks,row.proposed+row.feedback_rejected+row.shape_rejected);
            assert.equal(row.proposed,row.whole_rejected+row.accepted);
            assert.equal(row.accepted,row.repaired);
            assert(row.snr_db>=row.fast_snr&&row.psy_score<=row.fast_score);
        }
        return row;
    });
}
const key=r=>[r.source,r.start,r.mode].join('/');
const sum=(a,f)=>a.reduce((s,r)=>s+r[f],0);
function compare(name,rows,ref,expectSame=false){
    assert.equal(rows.length,ref.length);
    assert.equal(new Set(rows.map(key)).size,rows.length);
    const changed=[];
    rows.forEach((r,i)=>{
        const b=ref[i];
        assert.equal(key(r),key(b));
        for(const k of ['bytes','pcm_sha256','shape','frames'])assert.equal(r[k],b[k]);
        if(r.adpx_sha256!==b.adpx_sha256)changed.push(i);
        if(name!=='allLevels'){
            assert.equal(r.fast_snr,b.fast_snr);assert.equal(r.fast_score,b.fast_score);
        }
    });
    if(expectSame)assert.equal(changed.length,0);
    const delta=k=>((sum(rows,k)-sum(ref,k))/rows.length).toFixed(7);
    console.log(name,rows.length,'different',changed.length,'recovered',sum(rows,'recovered'),
        'accepted',sum(rows,'accepted'),'ms ratio',(sum(rows,'ms')/sum(ref,'ms')).toFixed(4),
        'delta SNR, weighted, model',...['snr_db','weighted_dbfs','psy_score'].map(delta));
}
const short=read('v30-01-joins',432),timing=read('v30-03-timing',324);
const group=(data,i)=>data.filter(r=>r.variant===i);
const previous=group(short,'29-0');
for(const i of [1,2,3])compare('joins'+[0,1,2,4][i],group(short,'30-'+i),previous,i===1);
const base=read('v29-04-2-full',36);
for(const joins of [2,4]){
    const rows=read('v30-01-'+joins+'-full',36);
    assert(rows.every(r=>r.max_joins===joins));
    compare('full'+joins,rows,base);
}
compare('timing1',group(timing,'30-1'),group(timing,'29-0'),true);
compare('timing4',group(timing,'30-2'),group(timing,'29-0'));
const fullSearch=read('v30-02-search',540);
const control=group(fullSearch,'30-0');
compare('research control',control,group(short,'30-3'),true);
compare('repeated timing',group(timing,'30-2'),control,true);
for(const [i,name] of ['allLevels','width32','width64','width128'].entries())
    compare(name,group(fullSearch,'30-'+(i+1)),control);
const trace=read('v30-parents',5);
assert.deepEqual(trace.map(r=>r.width),[255,256,257,512,2048]);
for(const r of trace){
    assert.equal(r.bytes_per_parent,r.width<=256?1:2);
    assert.equal(r.trace_bytes,256*r.width*(1+r.bytes_per_parent));
    assert(r.max_parent<r.width);
    if(r.width>256)assert(r.max_parent>=256);
}
console.log('PASS V30 preview and research results');
