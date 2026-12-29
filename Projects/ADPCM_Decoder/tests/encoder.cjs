// node tests/encoder.cjs [stage] [19|20] [shaping] [beam] [auto]
// Deterministic stereo diagnostic (no audio files needed).
const fs = require('node:fs'), assert = require('node:assert/strict');
const [stage,version='20',shape='0',width='8',automatic='0',duration=''] = process.argv.slice(2);
const html = fs.readFileSync('Encoder_V'+version+'.html','utf8');
const worker = html.split('type="javascript/worker">')[1].split('</script>')[0];
let result;
const self = {postMessage(o){ if(o.type==='done') result=o }};
new Function('self',worker)(self);
function run(opts){
    result=null;
    self.onmessage({data:opts});
    assert(result);
    return result;
}
// Separate LSB-first decoder. Use the tables from the local C player.
const c = fs.readFileSync('ADPCM_Decoder.c','utf8');
const table = name => c.split(' '+name+'[')[1].split('{')[1].split('}')[0].split(',').map(Number);
const steps=table('step_table'), adj=[,,[-1,2],... [3,4,5,6].map(n=>table('index_table_'+n))];
function verify(o,d) {
    const file=d.adpxFile, h=new DataView(file.buffer,file.byteOffset,file.length);
    assert.equal(Buffer.from(file.slice(0,4)).toString(),'ADPX');
    assert.equal(h.getUint32(4,true),o.sampleRate);
    assert.equal(h.getUint32(11,true),o.count);
    assert.equal(file[8],o.channels);
    const mode=file[9], ms=file[10], a=mode>6?Math.floor(mode/10):mode, b=mode>6?mode%10:mode;
    assert.equal(a+(o.channels===2?b:0),o.channels===1?o.bps:o.bps>6?Math.floor(o.bps/10)+o.bps%10:2*o.bps);
    assert.equal(file.length,21+15*Math.ceil(o.count*(a+(o.channels===2?b:0))/120));
    let bit=168, pcm=[h.getInt16(15,true),h.getInt16(18,true)], ix=[file[17],file[20]];
    const clip=x=>Math.max(-32768,Math.min(x,32767));
    function next(ch,n){
        let code=0;
        for(let j=0;j<n;j++,bit++) code|=((file[bit>>3]>>(bit&7))&1)<<j;
        const sign=1<<(n-1), step=steps[ix[ch]];
        let delta=step>>(n-1);
        for(let j=0;j<n-1;j++) if(code&(1<<j)) delta+=step>>(n-2-j);
        ix[ch]=Math.max(0,Math.min(88,ix[ch]+adj[n][code&(sign-1)]));
        return pcm[ch]=clip(pcm[ch]+(code&sign?-delta:delta));
    }
    for(let i=0;i<o.count;i++){
        const x=next(0,a), y=o.channels===2?next(1,b):0;
        assert.equal(d.fpgaL_raw[i]*32768,ms?clip(x+y):x);
        if(o.channels===2) assert.equal(d.fpgaR_raw[i]*32768,ms?clip(x-y):y);
    }
    for(;bit<file.length*8;bit++) assert.equal(file[bit>>3]&(1<<(bit&7)),0);
}
const long=duration==='long', count=long?441000:8193, sampleRate=44100;
function signal(side){
    if(long) return Int16Array.from({length:count},(_,i)=>{
        const x=Math.round(14000*Math.sin(i*.012+(i%44100)**2*.000018)+2100*Math.sin(i*.17));
        return side?Math.round(.8*x+4300*Math.sin(i*.119)):x;
    });
    let seed=13+side;
    return Int16Array.from({length:count},(_,i)=>{
        seed=(Math.imul(seed,1664525)+1013904223)>>>0;
        const sweep=13200*Math.sin(i*.012+i*i*.00014+side*.31);
        const burst=(seed/4294967296-.5)*23000*Math.exp(-(i%593)/47);
        return i>=7600?0:Math.round((sweep+burst+side*2200*Math.sin(i*.13))*(i>5900?.035:1));
    });
}
const defaults={count,sampleRate,channels:2,arrL:signal(0),arrR:signal(1),lookDepth:3,
    filterIndex:-1,weightPre:1,dnsFlags:+shape,beam:+width,auto:!!+automatic};
function stats(o,d){
    let p=0,e=0,peak=0,lp=0;
    for(const [x,y] of [[o.arrL,d.fpgaL_raw],[o.arrR,d.fpgaR_raw]]){
        let prev=0;
        for(let i=0;i<count;i++){
            const err=x[i]-32768*y[i];
            p+=x[i]**2; e+=err**2; lp+=((err+prev)/2)**2;
            peak=Math.max(peak,Math.abs(err)); prev=err;
        }
    }
    return [10*Math.log10(p/e),Math.sqrt(e/(2*count)),Math.sqrt(lp/(2*count)),peak];
}
let rows=[];
for(const bps of (long?[4]:[2,3,4,5,6,32,42,53])){
    const o={...defaults,bps,useMS:bps>6};
    let d=run({...o,count:8193}), times=[];
    for(let j=0;j<3;j++){
        const start=performance.now();
        d=run(o); times.push(performance.now()-start);
    }
    verify(o,d);
    let median=times.sort((a,b)=>a-b)[1];
    rows.push([stage||'check',bps,shape,width,automatic,d.adpxFile[9]+(d.adpxFile[10]?'MS':'LR'),
        median,count/median,sampleRate*median/1000/count,...stats(o,d),d.adpxFile.length]
        .map(x=>typeof x==='number'&&!Number.isInteger(x)?x.toFixed(3):x).join(','));
}
if(version==='20'){
    for(let bps of [2,3,4,5,6,32,42,53]){
        for(let ch of (bps>6?[2]:[1,2])) for(let n of [1,2,7,15,37,129]){
            let o={...defaults,auto:false,bps,channels:ch,count:n,useMS:ch===2&&(bps>6||n%2===1)};
            verify(o,run(o));
        }
    }
}
console.log(rows.join('\n'));
function appendRows(){if(!stage)return;
    const path='tests/encoder-quality.csv';
    if(!fs.existsSync(path)) fs.writeFileSync(path,'stage,requested,shape,beam,auto,actual,ms,kframes_s,seconds_per_audio_s,snr_db,rmse,lowpass_error_rms,peak,bytes\n');
    fs.appendFileSync(path,rows.join('\n')+'\n');
}
// Verify long and short chunks, filter previews and clipping separately
// from the timed benchmark. Tone is a coherent, isolated synthetic probe.
if(version==='20'){
    for(let bps of [2,3,4,5,6,32,42,53]) for(let useMS of (bps>6?[true]:[false,true])){
        const o={...defaults,bps,useMS,count:1025,auto:false};
        verify(o,run(o));
    }
    const ui=html.split('<script>')[1];
    const live=new Function(ui.slice(ui.indexOf('    const iir_coeffs_f'),ui.indexOf('    let analyserNode'))+
        ui.slice(ui.indexOf('    function clip('),ui.indexOf('    function streamAudio('))+';return filterBufferLive')();
    for(let f=-1;f<20;f++){
        const o={...defaults,bps:4,useMS:false,count:113,filterIndex:f,weightPre:.8,beam:4,auto:false};
        const d=run(o);
        verify(o,d);
        let sum=0;
        for(const [x,y] of [[o.arrL,d.fpgaL_raw],[o.arrR,d.fpgaR_raw]]){
            const filtered=live(y,f);
            for(let i=0;i<o.count;i++)sum+=(x[i]-filtered[i]*32768)**2;
        }
        assert.equal(Math.round(sum/(2*o.count)),d.metrics.mseTotalPost,'preview filter '+f);
    }
    for(const level of [0,32767,-32768]){
        const o={...defaults,bps:4,auto:false,useMS:true,count:513,arrL:new Int16Array(513).fill(level),
            arrR:new Int16Array(513).fill(level===0?0:level<0?32767:-32768)};
        verify(o,run(o));
    }
    assert.throws(()=>run({...defaults,bps:332,auto:false}));
}
appendRows();
if(stage==='Tone'){
    const n=4410, w=2*Math.PI*1000/sampleRate;
    const x=Int16Array.from({length:2*n},(_,i)=>Math.round(16384*Math.sin(w*i)));
    console.log('Mono 1 kHz, -6.02 dBFS, DC removed, final 100 ms');
    for(let bps=2;bps<=6;bps++){
        const o={...defaults,bps,count:x.length,channels:1,auto:false,arrL:x,arrR:new Int16Array(0)};
        const d=run(o);
        verify(o,d);
        const pcm=d.fpgaL_raw;
        let a=0,b=0,dc=0;
        for(let i=n;i<2*n;i++){
            a+=pcm[i]*Math.sin(i*w); b+=pcm[i]*Math.cos(i*w); dc+=pcm[i];
        }
        a*=2/n; b*=2/n; dc/=n;
        let noise=0;
        for(let i=n;i<2*n;i++)noise+=(pcm[i]-dc-a*Math.sin(i*w)-b*Math.cos(i*w))**2;
        console.log(bps+' bit THD+N '+(10*Math.log10(2*noise/n/(a*a+b*b))).toFixed(2)+' dB');
    }
}
