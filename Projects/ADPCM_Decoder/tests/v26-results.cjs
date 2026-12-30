// Run from Projects/ADPCM_Decoder. Validate paired logs without reading audio.
const fs=require('node:fs'),assert=require('node:assert/strict');
function load(name,count){
    const lines=fs.readFileSync('tests/'+name+'.csv','utf8').trim().split(/\r?\n/);
    const header=lines.shift().split(',');
    assert.equal(lines.length,count,name);
    const rows=new Map();
    for(const line of lines){
        const values=line.split(',');
        assert.equal(values.length,header.length);
        const row=Object.fromEntries(header.map((k,i)=>[k,values[i]]));
        const key=[row.source,row.mode,row.start||0].join('/');
        assert(!rows.has(key));
        assert.equal(row.verify,'PASS',key);
        assert(+row.ms>0);
        rows.set(key,row);
    }
    return rows;
}
function compare(ref,trial,cols){
    for(const [key,r] of trial){
        const b=ref.get(key);
        assert(b,key);
        for(const column of cols)assert.equal(r[column],b[column],key+' '+column);
    }
}
const prev=load('all-modes-v25-final',36),current=load('all-modes-v26-final',36);
const neutral=load('v26-neutral3-full',6),long=load('v26-long2-full',6);
const part=(rows,filter)=>new Map([...rows].filter(([,r])=>filter(r.mode)));
const pure=m=>['3Mono','3LR','3MS'].includes(m);
const mixed=m=>['32MS','53MS'].includes(m);
const unchanged=part(current,m=>!pure(m)&&!mixed(m));
assert.equal(unchanged.size,26);
for(const test of [current,neutral,long])compare(prev,test,['frames','bytes']);
compare(prev,unchanged,Object.keys([...prev.values()][0]).filter(k=>!['ms','realtime','jobs'].includes(k)));
for(const [key,r] of part(current,pure)){
    const b=prev.get(key);
    for(const field of ['weighted_dbfs','psy_score','nmr_db'])assert(+r[field]<+b[field],key+' '+field);
}
const metrics=['bytes','snr_db','lp_snr_db','weighted_dbfs','nmr_db','worst1_db','psy_score','peak','pre_dbfs','attack_db','pre_rms','clips'];
for(const [a,b] of [['base2','reach48'],['base2','reach96'],['attack4','long2'],['base3','time25'],['final3','time26'],['base2','time2'],['long2','time2long']]){
    compare(load('v26-'+a,18),load('v26-'+b,18),metrics);
}
console.log('PASS 36 fixed modes, 26 unchanged measurements, 12 additional full streams and paired excerpts');
function report(name,x,base=prev){
    const delta=col=>[...x].reduce((sum,[k,r])=>sum+(+r[col]-base.get(k)[col]),0)/x.size;
    console.log(name,x.size,...metrics.slice(1,7).map(col=>col+' '+delta(col).toFixed(4)));
}
report('3 bit music',part(current,pure));
report('3 bit neutral',neutral);
report('3/2 and 5/3',part(current,mixed));
report('2 bit four-step attacks',long);
report('3 bit extra',load('v26-extra3',6),load('v26-extra-base',6));
