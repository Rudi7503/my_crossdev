// Shape and loudness of known errors. Re-run with --check to verify the archive.
const assert=require('node:assert/strict'),fs=require('node:fs');
const {source,digest}=require('./adpx-bench.cjs');
const {calibrate,model,stimulus,residual,measure,add}=require('./v31-calibrate.cjs');
const {rates}=require('./v31-resolution.cjs');
const file=f=>fs.readFileSync(f,'utf8').replace(/\r/g,'');
const worker=source(31);
const embedded=new Function('self',worker+'\nreturn {model31,perceptual}')({});
const close=(x,y)=>assert(Math.abs(x-y)<1e-7*Math.max(1,Math.abs(y)),x+' vs '+y);
for(const [k,v] of Object.entries(calibrate()))close(model.anchors[k],v);
assert.deepEqual(model.anchors,embedded.model31.anchors);
const keys=Object.keys(model.anchors);
const rows=[['rate','case','rms','score','legacy',...keys,'concentration','persistence','periodicity','peak_hz','ms','verify'].join(',')];
let winners=0;
for(const rate of rates){
    const {refs,n,at}=stimulus(rate);
    function run(label,x,y){
        const reference=measure(x,y,rate);
        const o={arrL:x[0],arrR:x[1],channels:x.length,count:x[0].length,sampleRate:rate};
        const [fpgaL_raw,fpgaR_raw]=y.map(a=>Float32Array.from(a,v=>v/32768));
        const d={fpgaL_raw,fpgaR_raw},legacy=embedded.perceptual(d,o).metrics;
        const t=embedded.model31.measure(o,d,legacy);
        close(t.score,reference.score);close(legacy.score,reference.legacy);
        assert.deepEqual(t.parts,reference.parts);
        assert.deepEqual(t.attack,reference.attack);
        assert.deepEqual(t.spec,reference.spec);
        const {error,concentration,persistence,periodicity,peakHz}=t.spec;
        const rms=Math.sqrt(error/o.count/o.channels);
        rows.push([rate,label,rms,t.score,legacy.score,...keys.map(k=>t.parts[k]?.points??''),
            concentration,persistence,periodicity,peakHz??'',t.ms,'PASS']
            .map(v=>typeof v==='number'?+v.toFixed(7):v).join(','));
        return {...t,rms};
    }
    const identity=run('identity',refs,refs);
    assert.equal(identity.score,0);
    const mono=run('mono',[refs[0]],[refs[0]]);
    assert.equal(mono.score,0);assert(!mono.parts.space);
    const silent=[new Int16Array(n)];
    const zero=run('silence',silent,silent);
    assert.equal(zero.score,0);assert(!zero.parts.noise&&!zero.parts.attack&&!zero.parts.space);
    const hiss=run('silent_noise',silent,[residual(n,rate,'noise',64)]);
    assert(hiss.score>0&&!hiss.parts.noise);
    let last=0,broad;
    for(const level of [16,32,64,128,256,512,1024]){
        const e=[93,359].map(seed=>residual(n,rate,'noise',level,seed));
        const s=run('noise_'+level,refs,add(refs,e));
        assert(s.score>last);last=s.score;if(level===256)broad=s;
    }
    for(const kind of ['tone','whistle','harmonics','repeat']){
        const e=[93,359].map(seed=>residual(n,rate,kind,256,seed));
        const s=run(kind,refs,add(refs,e));
        assert(Math.abs(s.rms-broad.rms)<.1);
        assert(s.parts.tone.points>4*broad.parts.tone.points);
        assert(s.spec.periodicity>.7&&s.spec.persistence>broad.spec.persistence);
        if(kind==='tone'||kind==='whistle'){
            assert(Math.abs(s.spec.peakHz-(kind==='tone'?997:4777))<=rate/s.spec.size);
            assert(s.spec.persistence>.8);
        }
        if(s.score>broad.score)winners++;
    }
    const shifted=refs.map(x=>x.slice());
    const location=at-Math.round(.001*rate);
    shifted[0][location]=2048;
    const pre=run('before_attack',refs,shifted);
    const hit=refs.map(x=>x.slice());hit[0][at]+=2048;
    const during=run('attack',refs,hit);
    assert(pre.score>0&&pre.parts.attack.points>during.parts.attack.points);
    assert(pre.attack.energy[0]>0&&pre.attack.energy[1]===0);
    const swap=run('swap',refs,[refs[1],refs[0]]);
    const stereo=run('decorrelate',refs,[refs[0],residual(n,rate,'noise',4096,597)]);
    assert(swap.parts.space.points>broad.parts.space.points&&stereo.parts.space.points>broad.parts.space.points);
    const signal=refs[0].slice(at,at+1024);
    const noEvent=run('no_attack',[signal],[signal]);
    assert(!noEvent.parts.attack&&noEvent.score===0);
}
assert.equal(rows.length-1,100);
assert.throws(()=>model.combine({...model.anchors,mask:NaN}));
assert.throws(()=>model.combine(Object.fromEntries(keys.map(k=>[k,null]))));
close(model.combine(model.anchors).score,50);
const csv=rows.join('\n')+'\n',path='tests/v31-cases';
const info={version:model.version,anchors:model.anchors,workerSHA256:digest(worker),
    scripts:['cases','calibrate','model'].map(name=>digest(file('tests/v31-'+name+'.cjs'))),
    rows:rows.length-1,higherOverall:winners,tonalComparisons:20,csvSHA256:digest(csv),
    node:process.version,timing:'single evaluation after reference measurement, excludes legacy model'};
if(process.argv.includes('--check')){
    const archive=file(path+'.csv'),m=JSON.parse(file(path+'.json'));
    assert.equal(digest(archive),m.csvSHA256);
    for(const k of ['version','anchors','workerSHA256','scripts','rows','higherOverall','tonalComparisons'])assert.deepEqual(m[k],info[k]);
    const old=archive.trim().split('\n');
    assert.equal(rows.length,old.length);
    assert.equal(old[0],rows[0]);
    for(let i=1;i<rows.length;i++){
        const a=old[i].split(','),b=rows[i].split(',');
        assert.equal(a.length,b.length);assert.equal(a[1],b[1]);
        for(let j=0;j<a.length-2;j++)if(j!==1){
            if(b[j]==='')assert.equal(a[j],'');else close(+a[j],+b[j]);
        }
        assert(+a.at(-2)>0);assert.equal(a.at(-1),'PASS');
    }
}else{
    fs.writeFileSync(path+'.csv',csv);
    fs.writeFileSync(path+'.json',JSON.stringify(info,null,2)+'\n');
}
console.log('PASS',info.rows,'signals, 20/20 tone penalties and',winners+'/20 overall above equal-power noise');
