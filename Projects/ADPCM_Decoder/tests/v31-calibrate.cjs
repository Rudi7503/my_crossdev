// Exercise the exact V30 measurements and V31 scoring on known PCM errors.
const fs=require('node:fs'),assert=require('node:assert/strict');
const {source,digest}=require('./adpx-bench.cjs');
const {createV31}=require('./v31-model.cjs');
const {fftPair,evaluate}=require('./v31-attacks.cjs');
const {transform,perceptual}=new Function('self',source('30r')+'\nreturn {transform,perceptual}')({});
const model=createV31(transform,fftPair,evaluate);
function noise(seed){
    let z=seed;
    return ()=>{z=(Math.imul(z,1664525)+1013904223)>>>0;return z/2147483648-1};
}
function stimulus(rate){
    const n=Math.round(rate*.32),at=Math.round(rate*.08),a=noise(137),b=noise(771);
    const wave=(i,f)=>Math.sin(i*2*Math.PI*f/rate);
    const left=Int16Array.from({length:n},(_,i)=>i<at?0:Math.round(5200*wave(i,370)+3600*a()+2200*wave(i,1030)));
    const right=Int16Array.from(left,(v,i)=>i<at?0:Math.round(.5*v+3400*wave(i,625)+3200*b()));
    return {refs:[left,right],at,n};
}
function residual(n,rate,kind,level,seed=93){
    const next=noise(seed),sequence=Array.from({length:41},next);
    let sum=0;
    const data=Float64Array.from({length:n},(_,i)=>{
        const theta=2*Math.PI*i/rate;
        let v;
        if(kind==='noise')v=next();
        else if(kind==='tone')v=Math.sin(997*theta);
        else if(kind==='whistle')v=Math.sin(4777*theta);
        else if(kind==='harmonics')v=Math.sin(320*theta)+.8*Math.sin(640*theta)+.7*Math.sin(960*theta)+.6*Math.sin(1280*theta);
        else if(kind==='repeat')v=sequence[i%sequence.length];
        else throw Error(kind);
        sum+=v*v;return v;
    });
    const ratio=level*Math.sqrt(n/sum);
    return Int16Array.from(data,v=>Math.round(v*ratio));
}
const add=(refs,errors)=>refs.map((x,c)=>Int16Array.from(x,(v,i)=>{
    const y=v+errors[c][i];assert(y>=-32768&&y<=32767);return y;
}));
function measure(refs,outs,rate){
    const o={arrL:refs[0],arrR:refs[1],count:refs[0].length,channels:refs.length,sampleRate:rate};
    const [fpgaL_raw,fpgaR_raw]=outs.map(x=>Float32Array.from(x,v=>v/32768));
    const d={fpgaL_raw,fpgaR_raw},p=perceptual(d,o).metrics;
    const t=model.measure(o,d,p);
    assert(Number.isFinite(t.score));
    assert(Math.abs(Object.values(t.parts).reduce((a,v)=>a+v.weight,0)-100)<1e-8);
    return {...t,legacy:p.score};
}
function calibrate(){
    const rate=44100,{refs,n}=stimulus(rate);
    const anchor=(kind)=>measure(refs,add(refs,[93,359].map(seed=>residual(n,rate,kind,256,seed))),rate);
    const broad=anchor('noise'),tone=anchor('tone');
    const anchors={};
    for(const k of Object.keys(model.anchors)){
        anchors[k]=+(k==='tone'?tone:broad).parts[k].raw.toPrecision(10);
        assert(anchors[k]>0);
    }
    return anchors;
}
module.exports={model,stimulus,residual,noise,add,measure,calibrate};
if(require.main===module){
    const anchors=calibrate();
    console.log(anchors);
    assert.deepEqual(anchors,model.anchors);
}
