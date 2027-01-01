// Test signed extremes, shifts, vector tails and more than one 4096-frame page.
const assert=require('node:assert/strict'),fs=require('node:fs');
const {buildMS,msConverter}=require('./v34-wasm.cjs'),{source,digest}=require('./adpx-bench.cjs');
const modules=Object.fromEntries(['wasm','simd'].map(name=>[name,Buffer.from(buildMS(name==='simd')).toString('base64')]));
const reference=msConverter('js',modules);
const embedded=new Function('self',source(34)+'\nreturn modules34')({});
assert.deepEqual(embedded,modules);
assert.equal(msConverter('simd',{...modules,simd:'broken'}).mode,'wasm');
assert.equal(msConverter('simd',{}).mode,'js');
assert.equal(msConverter('wasm',{}).mode,'js');
let seed=17;
const next=()=>((seed=Math.imul(seed,1664525)+1013904223)|0)>>16;
const values=[-32768,-32767,-2,-1,0,1,2,32766,32767];
const lengths=[1,2,3,4,5,7,8,9,81,255,256,257,4095,4096,4097,4098,4099,8193,1357056];
const data=[];
const clocks=[];
for(const n of lengths){
    const l=Int16Array.from({length:n},(_,i)=>i<81?values[i%9]:next());
    const r=Int16Array.from(l,(_,i)=>i<81?values[Math.floor(i/9)]:next());
    const mid=new Int16Array(n),side=new Int16Array(n);
    reference.run(l,r,mid,side,n);
    const runs=['js','wasm','simd'].map(mode=>{
        const init=performance.now(),kernel=msConverter(mode,modules),startup=performance.now()-init;
        assert.equal(kernel.mode,mode);
        const x=new Int16Array(n+3).fill(222),y=x.slice();
        const run=()=>kernel.run(l,r,x,y,n);
        run();
        assert.deepEqual(x.subarray(0,n),mid);assert.deepEqual(y.subarray(0,n),side);
        assert(x.subarray(n).every(v=>v===222)&&y.subarray(n).every(v=>v===222));
        return {mode,startup,run,times:[]};
    });
    if(n===1357056||n===8193){
        const loops=n===8193?100:1;
        for(let i=0;i<16;i++)for(let j=0;j<3;j++){
            const item=runs[(i+j)%3],t=performance.now();
            for(let k=0;k<loops;k++)item.run();
            if(i>=4)item.times.push((performance.now()-t)/loops);
        }
        for(const {mode,startup,times} of runs){
            const a=times.slice().sort((x,y)=>x-y);
            clocks.push({n,mode,startup,loops,times,median:(a[5]+a[6])/2});
        }
    }
    data.push({n,mid:digest(Buffer.from(mid.buffer)),side:digest(Buffer.from(side.buffer))});
}
const file='tests/v34-kernels.json';
if(process.argv.includes('--write'))fs.writeFileSync(file,JSON.stringify({node:process.version,clocks,data,modules},null,2)+'\n');
const saved=JSON.parse(fs.readFileSync(file));
assert.deepEqual(saved.data,data);assert.deepEqual(saved.modules,modules);
console.log('PASS',data.length,'lengths, exact M/S, tails and fallback',clocks.map(t=>t.median.toFixed(4)));
