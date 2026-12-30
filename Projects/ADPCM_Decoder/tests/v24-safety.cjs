// From Projects/ADPCM_Decoder. Independent decoder checks for local re-search,
// continuous state at 256-frame boundaries and automatic shaping constraints.
const fs=require('node:fs'),assert=require('node:assert/strict');
const {verify}=require('./verify-adpx.cjs');
const source=fs.readFileSync('Encoder_V24.html','utf8').split('type="javascript/worker">')[1].split('</script>')[0];
let output;
const worker={postMessage(d){if(d.type==='done')output=d}};
new Function('self',source)(worker);
function run(opts){
    output=null;
    worker.onmessage({data:opts});
    verify(opts,output);
    const m=output.metrics;
    assert(Number.isFinite(m.snr));
    assert(Number.isFinite(m.stereoLoss));
    return output;
}
const count=256*37+7, arrL=new Int16Array(count), arrR=new Int16Array(count);
let seed=23;
for(let i=256;i<count;i++){
    seed=(Math.imul(seed,1664525)+1013904223)>>>0;
    const wave=18000*Math.cos(.00017*i*i);
    arrL[i]=Math.round(wave+(seed/4294967296-.5)*27000);
    arrR[i]=i<count/2?-arrL[i]:Math.round(wave*.99);
    if(i%256===255){arrL[i]=-32768;arrR[i]=32767}
    if(i%256===0){arrL[i]=32767;arrR[i]=32767}
}
const opts={arrL,arrR,count,channels:2,sampleRate:44100,beam:12,auto:false,
    dnsFlags:0,weightPre:1,filterIndex:-1};
let trials=0, changed=0;
for(const bps of [2,3,4,5,6,32,42,53]){
    for(const mode of (bps>6?['MS']:['Mono','LR','MS'])){
        const o={...opts,bps,useMS:mode==='MS',channels:mode==='Mono'?1:2};
        const before=run({...o,refine:0}), after=run({...o,refine:5});
        assert.equal(before.adpxFile.length,after.adpxFile.length);
        assert(after.metrics.snr>=before.metrics.snr);
        assert(after.metrics.clipped<=before.metrics.clipped);
        if(after.metrics.refined||after.metrics.psy.repaired){
            assert(after.metrics.snr>before.metrics.snr);
            changed+=after.metrics.refined+after.metrics.psy.repaired;
        }
        const again=run({...o,refine:5});
        assert.deepEqual(again.adpxFile,after.adpxFile);
        trials++;
    }
}
assert.equal(trials,18);
assert(changed>0,'Expected at least one successful rejoin');
console.log('PASS',trials,'formats, deterministic re-encoding, improved channel sections',changed);
for(const n of [1,2,127,128,255,256,257,511,512,513,1025]){
    const o={...opts,count:n,dnsFlags:4096,bps:4,auto:true,beam:4};
    const d=run(o);
    assert.equal(d.results.length,12);
    for(const r of d.results)assert(Number.isFinite(r.masked));
    const selected=d.results.find(r=>r.bps===d.adpxFile[9]&&+r.ms===d.adpxFile[10]&&r.shape===d.shape);
    assert(selected.allowed);
    const neutral=d.results.find(r=>r.bps===selected.bps&&r.ms===selected.ms&&!r.shape);
    assert(selected.snr>=neutral.snr-1);
    assert(selected.clipped<=neutral.clipped);
}
console.log('PASS automatic 32-band scoring, short buffers and 12 candidates per run');
