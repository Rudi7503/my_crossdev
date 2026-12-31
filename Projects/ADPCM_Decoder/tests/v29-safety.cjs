// Silence, impulses, saturation, short packets and stereo corner cases.
const assert=require('node:assert/strict');
const {source,worker,base:defaults}=require('./v29-bench.cjs');
const version=process.argv[2]||'29';
assert(['29','30b','30c','30r','31','32','32b'].includes(version));
const wave=version==='32'||version==='32b';
const base=['30c','30r','31','32','32b'].includes(version)?{...defaults,wavelet:wave?'coif1':'',windowBack:16,joins:4,variableDepth:true,diversity:2}:version==='30b'?{...defaults,windowBack:'auto',joins:4}:defaults;
const {modes}=require('./all-modes.cjs');
const {verify}=require('./verify-adpx.cjs');
const encode=worker(source(version)),profiles=[0,1,2,3,4,6,8,256,512,1024,2048];
const L=new Int16Array(1025),R=new Int16Array(1025);
for(let i=0;i<L.length;i++){
    L[i]=i%256===255?-32768:i%256===0?32767:i<20?i%3-1:Math.round(23000*Math.sin(i*i*.00017));
    R[i]=i<513?Math.min(32767,-L[i]):Math.round(24000*Math.cos(i*.37));
}
let countCases=0;
function check(o,repeat=false){
    const d=encode(o);
    verify(o,d);
    if(version==='31'||wave){
        const t=d.metrics.model31;
        assert.equal(t.version,'ADPX-31.1');
        assert.equal(t.attack.events,d.metrics.psy.onset.count);
        assert.equal(!!t.parts.attack,!!t.attack.events);
        if(o.channels===1)assert(!t.parts.space);
        assert(Number.isFinite(t.score)&&t.score>=0);
        assert(Math.abs(Object.values(t.parts).reduce((a,p)=>a+p.weight,0)-100)<1e-8);
    }
    assert.equal(d.shape,o.dnsFlags);
    assert(Number.isFinite(d.metrics.snr)&&Number.isFinite(d.metrics.psy.score));
    if(repeat)assert.deepEqual(encode(o).adpxFile,d.adpxFile);
    if(o.channels===2&&o.arrL===o.arrR&&!o.useMS)assert.deepEqual(d.fpgaL_raw,d.fpgaR_raw);
    countCases++;
    return d;
}
for(const [bps,type] of modes){
    const channels=type==='Mono'?1:2;
    const frameBits=channels===1?bps:bps<7?2*bps:Math.floor(bps/10)+bps%10;
    const boundary=Math.ceil(120/frameBits);
    const o={...base,bps,channels,arrL:L,arrR:R,useMS:type==='MS',twoDepth:4,feedbackLookahead:true};
    const sizes=[1,2,boundary-1,boundary,boundary+1,31,32,33,255,256,257,511,512,513,769];
    sizes.forEach((count,i)=>check({...o,count,dnsFlags:profiles[i%profiles.length]}));
    for(const dnsFlags of profiles){
        const d=check({...o,count:513,dnsFlags,auditBase:true},true);
        const first=check({...o,count:513,dnsFlags,targeted:false});
        assert.deepEqual((d.auditBase||d).adpxFile,first.adpxFile);
        assert(d.metrics.maxErr<=first.metrics.maxErr&&d.metrics.clipped<=first.metrics.clipped);
    }
}
const zero=new Int16Array(L.length);
const pulse=zero.slice();pulse[256]=32767;pulse[768]=-32768;
for(const dnsFlags of profiles){
    const o={...base,channels:2,count:L.length,bps:3,useMS:false,dnsFlags};
    for(const [arrL,arrR] of [[zero,zero],[pulse,zero],[L,L],[L,zero],[R,L]])
        check({...o,arrL,arrR});
    const d=check({...o,arrL:L,arrR:R,filterIndex:0,weightPre:.65});
    assert.equal(d.metrics.adaptive,undefined);
    const z=check({...o,arrL:zero,arrR:zero,bps:6});
    assert(z.fpgaL_raw.every(v=>v===0));
}
for(const mix of [0,.25,.5,.75,1]){
    for(const sampleRate of [16000,22050,32000,44100,48000])
        check({...base,channels:2,count:513,bps:32,useMS:true,arrL:L,arrR:R,dnsFlags:256,sampleRate,mix});
}
for(const mix of [NaN,-.01,1.1])
    assert.throws(()=>encode({...base,channels:1,arrL:L,count:L.length,bps:3,dnsFlags:256,mix}));
if(version!=='29'){
    const o={...base,channels:2,count:1025,bps:32,useMS:true,arrL:L,arrR:R,dnsFlags:3};
    for(const windowBack of [16,32,64,128,256,'auto']){
        for(const windowEnds of [1,2,4]){
            const {metrics:{adaptive:r}}=check({...o,windowBack,windowEnds},true);
            assert.equal(r.windowBack,windowBack);assert.equal(r.windowEnds,windowEnds);
            assert.equal(r.noJoin+r.noValidJoin+r.proposed,r.tested);
        }
    }
    if(['30c','30r','31','32','32b'].includes(version))assert.throws(()=>encode({...o,diversity:3}),/Ungültige/);
    if(wave){
        assert.throws(()=>encode({...o,wavelet:'invalid'}),/Ungültiger/);
        for(const extra of [{modelMode:'off'},{targeted:false},{adaptive:false}]){
            const data={...o,...extra};
            const a=encode(data),b=encode({...data,wavelet:''});
            assert.deepEqual(a.adpxFile,b.adpxFile);
            assert(!a.metrics.adaptive?.wavelet);
        }
    }
    if(version==='31'||wave)assert.throws(()=>encode({...o,modelMode:'invalid'}),/Ungültige/);
    for(const patch of [{windowBack:8},{windowBack:-1},{windowEnds:3},{joins:3}])
        assert.throws(()=>encode({...o,...patch}),/Ungültige/);
}
console.log('PASS',countCases,'independently decoded boundary, stereo, filter and safety cases');
