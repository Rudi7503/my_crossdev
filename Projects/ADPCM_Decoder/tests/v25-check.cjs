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
const version=Number(process.argv[2]||25);
assert([25,26].includes(version));
const previous=load(version-1),encode=load(version);
const field=version===25?'twoBit':'threeBit',bits=version===25?2:3;
const modified=bits===2?[2,32,42]:[3,32,53];
const n=256*17+1,L=new Int16Array(n),R=new Int16Array(n);
for(let i=128;i<n;i++){
    L[i]=i<240?i%5-2:Math.round(23000*Math.sin(i*i*.00017));
    R[i]=i<700?-L[i]:Math.round(L[i]*.83+5000*Math.sin(i*.33));
    if(i%256===255){L[i]=-32768;R[i]=32767}
    if(i%256===0){L[i]=32767;R[i]=32767}
}
const opts={arrL:L,arrR:R,count:n,sampleRate:44100,beam:12,auto:false,
    dnsFlags:0,weightPre:1,filterIndex:-1,refine:3,targeted:true};
for(const [bps,type] of modes){
    const o={...opts,bps,channels:type==='Mono'?1:2,useMS:type==='MS'};
    const earlier=previous(o),current=encode(o);
    assert.equal(current.adpxFile.length,earlier.adpxFile.length);
    if(!modified.includes(bps)){
        assert.deepEqual(current.adpxFile,earlier.adpxFile);
        continue;
    }
    assert.deepEqual(encode({...o,[field]:'classic'}).adpxFile,earlier.adpxFile);
    assert.deepEqual(encode({...o,[field]:'music'}).adpxFile,current.adpxFile);
    const snr={...o,[field]:'snr'};
    assert.deepEqual(encode(snr).adpxFile,encode(snr).adpxFile);
    assert.notDeepEqual(current.adpxFile,earlier.adpxFile);
}
console.log('PASS 13 unchanged modes, 5 previous-version comparisons, deterministic music and SNR profiles');
for(const count of [1,2,3,23,24,25,127,255,256,257,511,512,513]){
    const o={...opts,count,bps:bits,channels:2,useMS:false,beam:4};
    const duplicate=encode({...o,arrR:L});
    assert.deepEqual(duplicate.fpgaL_raw,duplicate.fpgaR_raw);
    const shaped={...o,auto:true,dnsFlags:4096};
    const d=encode(shaped);
    assert.equal(d.results.length,bits===2?8:12);
    assert(d.results.some(c=>c.shape===d.shape&&+c.ms===d.adpxFile[10]&&c.allowed));
    assert.deepEqual(encode({...shaped,[field]:'classic'}).adpxFile,previous(shaped).adpxFile);
}
console.log('PASS short and identical inputs, saturation, block boundaries, stereo and shaping automation');
for(const dnsFlags of [0,1,2,512,1024,2048]){
    const o={...opts,count:769,bps:bits,channels:2,useMS:true,beam:4,dnsFlags,
        filterIndex:0,weightPre:.65};
    assert.deepEqual(encode({...o,[field]:'classic'}).adpxFile,previous(o).adpxFile);
    encode(o);
}
if(version===26){
    let different=0;
    for(const bps of [2,32,42]){
        for(const count of [1,3,4,5,129,255,256,257,513,1025,n]){
            const o={...opts,count,bps,channels:2,useMS:bps>6,beam:4};
            const normal=encode(o);
            const longer=encode({...o,twoDepth:4});
            assert.equal(normal.adpxFile.length,longer.adpxFile.length);
            if(!normal.adpxFile.every((v,i)=>v===longer.adpxFile[i]))different++;
            assert.deepEqual(encode({...o,twoDepth:4}).adpxFile,longer.adpxFile);
            for(const extra of [{twoBit:'classic'},{dnsFlags:1}]){
                const first=encode({...o,...extra}),second=encode({...o,...extra,twoDepth:4});
                assert.deepEqual(first.adpxFile,second.adpxFile);
            }
        }
    }
    assert(different>0);
    console.log('PASS optional four-step attack search, changed streams',different);
}
console.log('PASS filter and shaping checks,',checked,'independently decoded streams');
