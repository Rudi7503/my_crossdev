// Check measurements from the two fixed local inputs. No audio files required.
const fs=require('node:fs'),assert=require('node:assert/strict');
function read(name,count){
    const lines=fs.readFileSync('tests/'+name+'.csv','utf8').trim().split(/\r?\n/);
    const columns=lines.shift().split(',');
    assert.equal(lines.length,count,name);
    const rows=new Map();
    for(const line of lines){
        const values=line.split(',');
        assert.equal(columns.length,values.length);
        const row=Object.fromEntries(columns.map((c,i)=>[c,values[i]]));
        const key=[row.source,row.mode,row.start||0].join('/');
        assert(!rows.has(key));
        assert.equal(row.verify,'PASS');
        assert(+row.ms>0);
        rows.set(key,row);
    }
    return rows;
}
const old=read('all-modes-v24-final',36),music=read('all-modes-v25-final',36);
const neutral=read('2bit-v25-fullsnr',10);
const ex24=read('2bit-v25-extra24',10),ex25=read('2bit-v25-extra25',10);
const pure=r=>r.mode.startsWith('2');
const hybrid=r=>['32MS','42MS'].includes(r.mode);
const omit=['ms','realtime','jobs'];
function same(a,b){
    for(const k in a)if(!omit.includes(k))assert.equal(a[k],b[k],a.source+' '+a.mode+' '+k);
}
let unchanged=0;
for(const [key,r] of music){
    const prev=old.get(key);
    assert.equal(r.bytes,prev.bytes);
    assert.equal(r.frames,prev.frames);
    if(!pure(r)&&!hybrid(r)){
        same(r,prev);
        unchanged++;
    }else{
        assert.equal(neutral.get(key).bytes,prev.bytes);
        assert(+r.weighted_dbfs<+prev.weighted_dbfs,key);
        assert(+r.psy_score<+prev.psy_score,key);
    }
}
assert.equal(unchanged,26);
const baseline=read('2bit-v25-base',30);
for(const [key,r] of read('2bit-v25-finalclassic',30))same(r,baseline.get(key));
console.log('PASS 36 fixed modes, 26 unchanged results, 30 classic comparisons');
function compare(name,ref,trial,which){
    const rows=[...trial.entries()].filter(([,r])=>which(r));
    const delta=col=>rows.reduce((sum,[k,r])=>sum+(+r[col]-ref.get(k)[col]),0)/rows.length;
    const fields=['weighted_dbfs','snr_db','nmr_db','worst1_db','psy_score'];
    console.log(name,rows.length,fields.map(k=>k+' '+delta(k).toFixed(3)).join(', '));
}
for(const [label,which] of [['2 bit',pure],['3/2 and 4/2',hybrid]]){
    compare('Music '+label,old,music,which);
    compare('Neutral '+label,old,neutral,which);
    compare('Extra '+label,ex24,ex25,which);
}
