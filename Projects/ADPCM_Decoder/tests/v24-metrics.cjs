// Deterministic analytical probes. No third-party recordings or hardware needed.
const fs=require('node:fs'),assert=require('node:assert/strict');
const {coefficients,weighted}=require('./weighted24.cjs');
const source=fs.readFileSync('Encoder_V24.html','utf8').split('type="javascript/worker">')[1].split('</script>')[0];
const analyze=new Function('self',source+';return perceptual')({});
const n=32768,rate=44100;
const signal=f=>Int16Array.from({length:n},(_,i)=>Math.round(f(i)));
const floats=x=>Float32Array.from(x,v=>v/32768);
function compare(x,a,y,b){
    const o={count:x.length,sampleRate:rate,channels:y?2:1,arrL:x,arrR:y};
    const d={fpgaL_raw:floats(a),fpgaR_raw:y?floats(b):null};
    const {metrics:p,risk}=analyze(d,o);
    assert.equal(p.bands.length,32);
    assert(p.bands.every(Number.isFinite)&&risk.every(Number.isFinite));
    assert(Number.isFinite(p.score));
    return p;
}
const zero=signal(()=>0);
const pure=signal(i=>9000*Math.sin(i*Math.PI/16));
const equal=compare(pure,pure,pure,pure);
assert.equal(equal.disturbed,0);
assert.equal(equal.ehs,0);
assert.equal(equal.nmr,-120);
assert.equal(equal.spatial.icpd,0);
assert(compare(zero,zero).score<1e-10);
assert.equal(compare(zero,zero).spatial,null);
let seed=18;
const random=signal(()=>{seed=(Math.imul(seed,1664525)+1013904223)>>>0;return 16000*(seed/4294967296-.5)});
const weak=signal(i=>random[i]/128);
const strong=signal(i=>random[i]/8);
const lo=compare(zero,weak),hi=compare(zero,strong);
assert(hi.nmr>lo.nmr+20);
assert(hi.score>lo.score);
const isolated=signal(i=>i>=17100&&i<17164?13000:0);
const at=compare(zero,isolated);
assert(Math.abs(at.at*rate-17132)<512);
assert(at.tail>at.nmr+10);
assert(at.disturbed>0&&at.disturbed<10);
const impulse=signal(i=>i===8192?25000:0);
const pre=signal(i=>impulse[i]+(i<8192&&i>8130?300:0));
const post=signal(i=>impulse[i]+(i>8192&&i<8254?300:0));
const ahead=compare(impulse,pre),after=compare(impulse,post);
assert.equal(ahead.onset.count,1);
assert(ahead.onset.preDbfs>after.onset.preDbfs+30);
assert(after.onset.attackDb>ahead.onset.attackDb+30);
const half=signal(i=>pure[i]*.5),anti=signal(i=>-pure[i]);
const gain=compare(pure,pure,pure,half).spatial;
assert(Math.abs(gain.icld-6.02)<.2);
assert(compare(pure,pure,pure,anti).spatial.icpd>175);
assert(compare(random,random,random,pure).spatial.icc>.2);
const buzz=signal(i=>i%64===0?1024:0);
const rms=Math.sqrt(random.reduce((a,x)=>a+x*x,0)/n);
const hiss=signal(i=>random[i]*128/rms);
const tonal=compare(zero,buzz),noise=compare(zero,hiss);
assert(tonal.ehs>noise.ehs);
const h=coefficients(rate);
function response(f){
    let a=h[0];
    for(let i=1;i<h.length;i++)a+=2*h[i]*Math.cos(2*Math.PI*f*i/rate);
    return 20*Math.log10(Math.abs(a));
}
assert(Math.abs(response(1000))<.5);
assert(Math.abs(response(6300)-12.2)<.5);
assert.equal(weighted({count:n,sampleRate:rate,channels:1,arrL:pure},{fpgaL_raw:floats(pure)}),-120);
console.log(JSON.stringify({nmrWeak:lo.nmr,nmrStrong:hi.nmr,localized:at.at,transient:ahead.onset,
    gainDb:gain.icld,ehsTonal:tonal.ehs,ehsNoise:noise.ehs,fir1k:response(1000),fir6300:response(6300)},null,2));
console.log('PASS model checks');
