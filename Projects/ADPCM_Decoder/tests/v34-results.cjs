// Offline comparison of the complete outputs, short screens and browser jobs.
const assert=require('node:assert/strict'),fs=require('node:fs');
const {source,digest}=require('./adpx-bench.cjs');
const read=f=>fs.readFileSync(f,'utf8').replace(/\r/g,'');
const info=f=>JSON.parse(read('tests/'+f+'.json'));
function rows(name,count){
    const csv=read('tests/'+name+'.csv'),m=info(name);
    assert.equal(digest(csv),m.csvSHA256);
    for(const [id,hash] of Object.entries(m.workerSHA256))assert.equal(digest(source(id)),hash);
    const [head,...lines]=csv.trim().split('\n'),cols=head.split(',');
    assert.equal(lines.length,count);
    return lines.map(l=>{
        const values=l.split(',');assert.equal(values.length,cols.length);
        const row=Object.fromEntries(cols.map((k,i)=>[k,values[i]]));
        assert.equal(row.verify,'PASS');assert(+row.ms>0);
        return row;
    });
}
function match(a,b){
    for(const k of ['source','mode','start','frames','shape','pcm_sha256','adpx_sha256','bytes','snr_db','weighted_dbfs','psy_score','ms_clips'])
        assert.equal(a[k],b[k],a.mode+' '+k);
}
const before=rows('v32-off-full',36),after=rows('v34-simd-full',36);
after.forEach((r,i)=>match(before[i],r));
const short=rows('v34-screen',432);
for(let i=0;i<short.length;i+=4)for(let k=1;k<=3;k++)match(short[i],short[i+k]);
assert.equal(new Set(short.map(r=>r.mode)).size,18);
const ui=info('v34-ui'),pool=info('v34-pool');
assert.equal(ui.workerSHA256,digest(source(34)));
assert.equal(pool.worker,ui.workerSHA256);
assert.equal(pool.html,digest(read('Encoder_V34.html')));
assert.deepEqual(ui.errors,[]);assert.deepEqual(pool.errors,[]);
assert.equal(pool.record.length,8);
for(const label of ['layout','shaping','combined','extra']){
    const group=pool.record.filter(r=>r.label===label);
    assert.equal(group.length,2);
    for(const item of group){
        for(const [k,t] of item.timings.entries()){
            assert.equal(t.length,4);assert(t.every(x=>x>0));
            const a=t.slice().sort((x,y)=>x-y);
            assert.equal((a[1]+a[2])/2,item.times[k]);
        }
    }
    const avg=[0,1,2].map(i=>(group[0].times[i]+group[1].times[i])/2);
    console.log(label,avg.map(m=>m.toFixed(2)),(avg[0]/avg[2]).toFixed(2));
}
console.log('PASS 432 short encodes, 36 full titles, UI and pool checks');
