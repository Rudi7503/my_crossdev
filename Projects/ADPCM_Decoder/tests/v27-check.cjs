// Run from Projects/ADPCM_Decoder. Compare packed files, not just SNR.
const fs=require('node:fs'),assert=require('node:assert/strict');
const {verify}=require('./verify-adpx.cjs');
const {modes}=require('./all-modes.cjs');
let checked=0;
function load(version){
    const src=fs.readFileSync('Encoder_V'+version+'.html','utf8').split('type="javascript/worker">')[1].split('</script>')[0];
    let out;
    const worker={postMessage(d){if(d.type==='done')out=d}};
    new Function('self',src)(worker);
    return o=>{
        out=null;
        worker.onmessage({data:o});
        verify(o,out);
        assert(Number.isFinite(out.metrics.psy.score));
        checked++;
        return out;
    };
}
const version=Number(process.argv[2]||27);
assert([27,28].includes(version));
const before=load(version-1),encode=load(version);
const n=256*17+1,L=new Int16Array(n),R=new Int16Array(n);
for(let i=128;i<n;i++){
    L[i]=i<240?i%5-2:Math.round(23000*Math.sin(i*i*.00017));
    R[i]=i<700?-L[i]:Math.round(L[i]*.83+5000*Math.sin(i*.33));
    if(i%256===255){L[i]=-32768;R[i]=32767}
    if(i%256===0){L[i]=32767;R[i]=32767}
}
const opts={arrL:L,arrR:R,count:n,sampleRate:44100,beam:12,auto:false,
    dnsFlags:0,weightPre:1,filterIndex:-1,refine:3,targeted:true};
let accepted=0;
function compare(o){
    const baseline=before(o),regular=encode(o);
    assert.deepEqual(regular.adpxFile,baseline.adpxFile);
    const fast=encode({...o,adaptive:true,targeted:false});
    const result=encode({...o,adaptive:true,auditBase:true});
    const m=result.metrics,s=m.adaptive;
    assert.equal(fast.metrics.adaptive.tested,0);
    assert.equal(s.snr,fast.metrics.snr);
    assert.equal(s.score,fast.metrics.psy.score);
    assert.equal(s.clips,fast.metrics.clipped);
    assert(s.accepted<=s.proposed && s.proposed<=s.tested);
    assert(s.tested<=s.widths.length*Math.ceil(Math.ceil(o.count/256)*.06));
    assert.deepEqual((result.auditBase||result).adpxFile,fast.adpxFile);
    assert.equal(result.adpxFile.length,regular.adpxFile.length);
    assert(m.snr>=s.snr&&m.psy.score<=s.score);
    assert(m.clipped<=s.clips&&m.maxErr<=fast.metrics.maxErr);
    assert(m.psy.tail<=fast.metrics.psy.tail+.05);
    if(m.psy.onset.count)assert(m.psy.onset.preDbfs<=fast.metrics.psy.onset.preDbfs+.1);
    assert.deepEqual(encode({...o,adaptive:true}).adpxFile,result.adpxFile);
    if(version===28 && !o.dnsFlags)assert.deepEqual(before({...o,adaptive:true}).adpxFile,result.adpxFile);
    accepted+=s.accepted;
}
for(const [bps,type] of modes){
    const o={...opts,bps,channels:type==='Mono'?1:2,useMS:type==='MS'};
    compare(o);
}
console.log('PASS unchanged V'+(version-1)+' path, adaptive guard and repeatability for 18 formats, accepted',accepted);
for(const count of [1,2,31,32,33,255,256,257,511,512,513,769]){
    const o={...opts,count,bps:3,channels:2,useMS:false,arrR:L};
    const duplicate=encode({...o,adaptive:true});
    assert.deepEqual(duplicate.fpgaL_raw,duplicate.fpgaR_raw);
    assert.equal(duplicate.metrics.adaptive.widths.length,1);
    if(count<32)assert.equal(duplicate.metrics.adaptive.tested,0);
    const auto=encode({...o,adaptive:true,auto:true,arrR:R});
    assert.equal(auto.results.length,3);
    assert(auto.metrics.adaptive);
}
for(const extra of [{dnsFlags:1},{dnsFlags:512},{dnsFlags:2048},{filterIndex:0,weightPre:.65}]){
    const o={...opts,channels:2,count:513,bps:42,useMS:true,...extra};
    const a=encode({...o,adaptive:true});
    if(version===28&&extra.dnsFlags){
        compare(o);
        assert.equal(a.metrics.adaptive.shape,extra.dnsFlags);
        continue;
    }
    assert.equal(a.metrics.adaptive,undefined);
    assert.deepEqual(a.adpxFile,before(o).adpxFile);
}
if(version===28){
    const silence=new Int16Array(513);
    for(const dnsFlags of [1,2,512,1024,2048]){
        for(const [bps,type] of modes){
            const o={...opts,bps,dnsFlags,count:513,channels:type==='Mono'?1:2,useMS:type==='MS'};
            assert.deepEqual(encode(o).adpxFile,before(o).adpxFile);
            const fast=encode({...o,adaptive:true,targeted:false});
            const polished=encode({...o,adaptive:true,auditBase:true});
            assert.deepEqual((polished.auditBase||polished).adpxFile,fast.adpxFile);
            assert.equal(polished.metrics.adaptive.shape,dnsFlags);
        }
        const silent=encode({...opts,channels:2,bps:5,count:513,arrL:silence,arrR:silence,dnsFlags,adaptive:true});
        assert.equal(silent.metrics.adaptive.tested,0);
        const mono={...opts,dnsFlags,channels:1,count:513,bps:2,adaptive:true};
        const long=encode({...mono,twoDepth:4});
        assert.equal(long.shape,dnsFlags);
        assert.equal(long.metrics.adaptive.shape,dnsFlags);
    }
    console.log('PASS 5 shaping profiles × 18 modes, regular byte identity and adaptive fast pass');
}
console.log('PASS short and duplicate channels, stereo selection, filter and feedback settings,',checked,'independently decoded streams');
