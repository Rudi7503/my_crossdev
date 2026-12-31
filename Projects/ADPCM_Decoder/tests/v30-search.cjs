// Additional V30 research kernels. Keep them out of the selectable builds
// until there is evidence that the extra time is justified.
const assert=require('node:assert/strict');
const {source,digest}=require('./adpx-bench.cjs');
function withSearch(src){
    function change(before,after){
        assert.equal(src.split(before).length,2,before);
        src=src.replace(before,after);
    }
    change('if(three){\n                                const d1=',
           'if(three && !opt.allLevels){\n                                const d1=');
    change('const baseWidth=CLIP(opt.beam||12,1,64), horizon=256;\n        const capacity=64;',
        `const baseWidth=CLIP(opt.beam||12,1,2048), horizon=256;
        const capacity=Math.max(64,baseWidth);`);
    change('parents=new Uint8Array(trace.length)',
        'parents=capacity<=256?new Uint8Array(trace.length):new Uint16Array(trace.length)');
    change('secondBeam:16,tested:', 'secondBeam:opt.secondBeam??16,tested:');
    return src;
}
module.exports={withSearch};
if(require.main===module){
    const fs=require('node:fs');
    const current=process.argv[2]==='30c';
    const output=current?'tests/v30-adaptive-parents':'tests/v30-parents';
    const script=current?source('30c'):withSearch(source(30));
    const marker='parents[offset+k]=to[k].parent;';
    const checked=script.replace(marker,marker+`
                    observe(parents,trace,to[k].parent,parents[offset+k]);`);
    const wide=script.replace('capacity<=256?new Uint8Array(trace.length):new Uint16Array(trace.length)',
        'new Uint32Array(trace.length)');
    const n=48,x=Int16Array.from({length:n},(_,i)=>Math.round(16000*Math.sin(i*i*.51)+12000*Math.cos(i*.5)));
    const ref=new Function('self',wide+'\nreturn search')({});
    const rows=['width,bytes_per_parent,trace_bytes,max_parent,ms,snr_db,peak,verified,code_sha256'];
    for(const beam of [255,256,257,512,2048]){
        let max=-1,bytes=0,total=0;
        const observe=(parents,trace,k,v)=>{
            assert.equal(v,k);max=Math.max(k,max);
            bytes=parents.BYTES_PER_ELEMENT;total=parents.byteLength+trace.byteLength;
        };
        const {search,tables}=new Function('self','observe',checked+'\nreturn {search,tables}')({},observe);
        const opt={sampleRate:44100,beam,dnsFlags:2,weightPre:1,filterIndex:-1,feedbackLookahead:true,allLevels:true};
        if(current)Object.assign(opt,{adaptive:true,diversity:1,variableDepth:true,
            stats:{duplicates:0,grouped:0,depths:{2:0,4:0,6:0,8:0,12:0,16:0,32:0}}});
        const encode=(f,len=n)=>f(x,len,2,opt,()=>{}).next().value;
        encode(search,12);
        const t=performance.now(),a=encode(search),ms=performance.now()-t;
        const b=encode(ref);
        assert.equal(a.start,b.start);assert.deepEqual(a.codes,b.codes);
        assert.equal(bytes,beam<=256?1:2);
        assert.equal(total,beam*256*(1+bytes));
        assert(max>=0&&max<beam);
        if(beam>=512)assert(max>255);
        const tab=tables[2];
        let signal=0,error=0,peak=0,p=x[0],ix=a.start;
        for(let i=0;i<n;i++){
            const t=ix*4+a.codes[i];
            p=Math.max(-32768,Math.min(32767,p+tab.delta[t]));ix=tab.next[t];
            signal+=x[i]**2;error+=(x[i]-p)**2;peak=Math.max(peak,Math.abs(x[i]-p));
        }
        const snr=10*Math.log10(signal/error);
        rows.push([beam,bytes,total,max,ms.toFixed(5),snr.toFixed(6),peak,'PASS',digest(a.codes)].join(','));
        console.log(rows.at(-1));
    }
    const csv=rows.join('\n')+'\n';
    fs.writeFileSync(output+'.csv',csv);
    fs.writeFileSync(output+'.json',JSON.stringify({workerSHA256:digest(script),frames:n,bits:2,
        inputSHA256:digest(Buffer.from(x.buffer)),csvSHA256:digest(csv),timing:'synthetic, instrumented, single run',
        memory:'parent and code trace arrays for one channel'},null,2)+'\n');
}
