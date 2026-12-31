// No music or browser required. All measurements use artificial test signals.
const assert=require('node:assert/strict'),fs=require('node:fs');
const {source,worker,digest,base}=require('./adpx-bench.cjs'),{verify}=require('./verify-adpx.cjs');
const script=source('32b'),encode=worker(script),old=worker(source(32));
const api=new Function('self',script+'\nreturn preparation;')({});
const rates=[16000,22050,32000,44100,48000],center=2048,n=4097,rows=[];
const prefix='tests/v32b-signals',reading=f=>fs.readFileSync(f,'utf8').replace(/\r/g,'');
const lengths=[1,2,31,32,33,255,256,257,511,512,513,4097];
const pulse=new Int16Array(n);pulse[center]=32767;
const output=prepare=>prepare().output[0];
function inspect(rate,mode,prepare){
    const y=output(prepare),times=[];
    for(let i=0;i<4;i++){
        const t=performance.now(),again=output(prepare);
        times.push(performance.now()-t);assert.deepEqual(again,y);
    }
    const a=api.local([pulse],[y],api.events([pulse]),rate);
    assert.equal(a.shift,0);
    for(let i=0;i<=center;i++)assert.equal(y[center-i],y[center+i]);
    times.sort((a,b)=>a-b);
    rows.push([rate,mode,y[center],a.energy,a.pre,a.shift,(times[1]+times[2])/2]);
}
let checks=0;
for(const rate of rates){
    const opt=b=>api.options(b,rate);
    assert.deepEqual(opt(6),[]);
    assert.deepEqual(opt(32),opt(2));assert.deepEqual(opt(42),opt(2));assert.deepEqual(opt(53),opt(3));
    const filters=new Set([2,3,4,5].flatMap(opt));
    for(const k of [8,10,12,14,16,18,20]){
        if(!filters.has(k)){
            assert.throws(()=>api.bandwidth([pulse],k===20?3:2,rate,k),/Grenzfrequenz/);
            continue;
        }
        const b=k===20?3:2;
        assert(k*1000+3*rate/160<rate/2);
        const h=api.taps(k,rate);
        const response=f=>h.reduce((a,x,i)=>a+(i?2:1)*x*Math.cos(2*Math.PI*f*i/rate),0);
        assert(Math.abs(response(0)-1)<1e-12);
        assert(Math.abs(response(k*1000)-.5)<.0001);
        assert(Math.abs(response(k*1000+3*rate/160))<.001);
        assert(Math.abs(response(k*1000-3*rate/160)-1)<.001);
        const edge=new Int16Array(n);edge[0]=-32768;
        const y=api.bandwidth([edge],b,rate,k).output[0];
        assert(y.subarray(81).every(v=>v===0));
        inspect(rate,k,()=>api.bandwidth([pulse],b,rate,k));
    }
    for(const length of lengths){
        for(const v of [0,-32768,-1,1,32767]){
            const x=new Int16Array(length).fill(v);
            for(const mode of [0,'auto','careful',...opt(2)]){
                const result=api.bandwidth([x,x],2,rate,mode);
                assert(!result.clips&&!result.changes);
                assert.deepEqual(result.output,[x,x]);
                assert(x.every(z=>z===v));checks++;
            }
        }
    }
}
const tone=f=>Int16Array.from(pulse,(_,i)=>Math.round(10000*Math.cos(2*Math.PI*f*i/44100)));
const lo=tone(1000),hi=tone(17000);
for(const mode of ['auto','careful']){
    const plan=x=>api.plan(x,2,44100,mode);
    assert.equal(plan([lo])[3],mode==='auto'?8:14);
    assert.equal(plan([lo,hi])[3],18);
    assert.deepEqual(plan([hi,lo]),plan([lo,hi]));
    const sweep=lo.slice();sweep.set(hi.subarray(center),center);
    const y=api.bandwidth([sweep,sweep],2,44100,mode);
    assert(y.transitions>0);
    assert.deepEqual(y.output[0],y.output[1]);
    // Verify the exact cosine interpolation at interior and boundary samples.
    const planAt=plan([sweep]),cache=new Map();
    for(const k of new Set(planAt))cache.set(k,api.bandwidth([sweep],2,44100,k).output[0]);
    for(let i=0;i<sweep.length;i++){
        const j=i>>9,a=cache.get(planAt[j])[i],b=cache.get(planAt[j+1])[i];
        const mix=.5-.5*Math.cos(Math.PI*(i%512)/512);
        assert(Math.abs(y.output[0][i]-(a+(b-a)*mix))<=1.00001);
    }
}
assert.deepEqual(api.bandwidth([lo],6,44100,'careful').output,[lo]);
assert.throws(()=>api.options(2,NaN));
assert.throws(()=>api.peaks([lo],'bad'));
assert.equal(api.events([lo]).length,0);
for(const magnitude of [-32768,32767]){
    const x=new Int16Array(40),right=new Int16Array(40);
    for(const i of [1,20,38]){x[i]=magnitude;right[i]=-Math.trunc(magnitude/2)}
    const originals=[x.slice(),right.slice()],refs=[x,right];
    const marks=api.events(refs);
    assert.deepEqual(marks.map(p=>p.i),[1,20,38]);
    for(const method of ['trim','spread']){
        const {output:y,clips}=api.peaks(refs,method,marks);
        assert.equal(clips,0);assert.deepEqual(refs,originals);
        for(const {i} of marks)for(const c of [0,1]){
            assert(Math.abs(y[c][i])<Math.abs(refs[c][i]));
            if(method==='spread')assert.equal(y[c][i-1]+y[c][i]+y[c][i+1],refs[c][i]);
        }
        assert.equal(api.local(refs,y,marks,44100).maxShift,0);
    }
}
const dangerous=Int16Array.from([0,32766,32767,0,0,0,0,0,0,0,0]);
assert.equal(api.peaks([dangerous],'spread').skipped,1);
for(const mode of ['trim','spread'])inspect(44100,mode,()=>api.peaks([pulse],mode));
assert.equal(pulse[center],32767);
const data={...base,count:n,arrL:pulse,arrR:lo,bps:2,channels:2,dnsFlags:2,variableDepth:true,
    feedbackLookahead:true,modelMode:'report',joins:4,windowBack:16,diversity:2};
const options={bandwidth:'careful',peakMode:'both'};
for(const invalid of [{bandwidth:'bad'},{peakMode:'bad'}])assert.throws(()=>encode({...data,...invalid}),/Ungültige/);
let cases=0;
for(const more of [{},{modelMode:'off'},{modelMode:'select',auto:true,dnsFlags:8192},{wavelet:'db1'},
    {filterIndex:0,weightPre:.65},{count:1},{count:31},{bps:6},{sampleRate:16000},{bps:32,useMS:true}]){
    const o={...data,...more},before=old(o),off=encode(o),d=encode({...o,...options});
    for(const x of [before,off,d])verify(o,x);
    assert.deepEqual(off.adpxFile,before.adpxFile);
    assert(!off.metrics.preparation);
    if(o.modelMode==='off')assert(!d.metrics.preparation);
    else assert.equal(d.metrics.preparation.trials.length,3);
    if(!d.metrics.preparation||d.metrics.preparation.selected==='original')assert.deepEqual(d.adpxFile,off.adpxFile);
    assert.equal(d.results.filter(r=>r.winner).length,1);
    assert.equal(d.shape,off.shape);assert.equal(d.adpxFile[9],off.adpxFile[9]);
    assert.equal(d.adpxFile.length,off.adpxFile.length);
    cases++;
}
// Positive controls chosen solely to exercise each acceptance branch.
// These do not enter the music statistics or the decision thresholds.
const tested=[];
for(const [method,bps,f] of [['careful',3,12],['trim',2,14],['spread',6,27]]){
    const x=Int16Array.from({length:1536},(_,i)=>Math.round(5600*Math.sin(i*(f+1)*.056)+280*Math.cos(2.15*i)));
    if(method==='trim')x[610]=31700;
    if(method==='spread')x[627]=28270;
    const o={...base,count:x.length,arrL:x,arrR:new Int16Array(0),channels:1,bps,modelMode:'report',dnsFlags:2,
        feedbackLookahead:true,variableDepth:true};
    const copy=x.slice(),input=method==='careful'?api.bandwidth([x],bps,o.sampleRate,method):api.peaks([x],method);
    const prepared={...o,arrL:input.output[0]};
    const reference=old(o),raw=old(prepared);
    const t=performance.now();
    const d=encode({...o,bandwidth:method==='careful'?method:'',peakMode:method==='trim'?'both':method==='spread'?method:''});
    const ms=performance.now()-t;
    verify(o,d);verify(o,reference);verify(prepared,raw);
    assert.deepEqual(x,copy);
    assert.equal(d.metrics.preparation.selected,method);
    assert.deepEqual(d.adpxFile,raw.adpxFile);
    assert.notDeepEqual(d.adpxFile,reference.adpxFile);
    assert(d.results.find(r=>r.winner).method===method);
    const out=Int16Array.from(d.fpgaL_raw,v=>v*32768);
    const mse=out.reduce((s,v,i)=>s+(v-copy[i])**2,0),power=copy.reduce((s,v)=>s+v*v,0);
    assert.equal(d.metrics.snr,10*Math.log10((power+1)/(mse+1)));
    assert.equal(d.metrics.mseTotalPre,Math.round(mse/copy.length));
    assert.equal(d.metrics.maxErr,Math.max(...Array.from(out,(v,i)=>Math.abs(v-copy[i]))));
    assert(d.metrics.snr>=reference.metrics.snr&&d.metrics.model31.score<reference.metrics.model31.score);
    tested.push({method,bps,snr:d.metrics.snr,prior:reference.metrics.snr,ms,sha256:digest(d.adpxFile)});
}
const csv=['rate,mode,pulse_peak,energy_error_db,pre_mse,shift,ms',...rows.map(r=>r.join(','))].join('\n')+'\n';
const meta={tested,cases,checks,rates,lengths,worker:digest(script),test:digest(reading(__filename)),node:process.version,
    timing:'4097 samples, mono impulse, one warmup, median of four',csvSHA256:digest(csv)};
if(process.argv.includes('--write')){
    fs.writeFileSync(prefix+'.csv',csv);
    fs.writeFileSync(prefix+'.json',JSON.stringify(meta,null,2)+'\n');
}
const saved=reading(prefix+'.csv'),m=JSON.parse(reading(prefix+'.json'));
assert.equal(digest(saved),m.csvSHA256);
assert.equal(m.worker,meta.worker);assert.equal(m.test,meta.test);
assert.deepEqual(m.tested.map(r=>r.sha256),tested.map(r=>r.sha256));
const stable=x=>x.trim().split('\n').slice(1).map(l=>l.split(',').slice(0,-1).map(v=>isNaN(v)?v:+Number(v).toFixed(6)));
assert.deepEqual(stable(csv),stable(saved));
console.log('PASS',checks,'constant signals,',rows.length,'impulse trials,',cases,'combined worker cases,',tested.length,'positive controls');
