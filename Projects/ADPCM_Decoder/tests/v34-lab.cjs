// Independent integer probes for E31/E32. Four adjacent lanes stand for
// four different candidate states. No dependency along the time axis.
// Wasm exports f(count) over 3 i32 arrays A, B and output in one page.
const assert=require('node:assert/strict'),fs=require('node:fs');
const {source,digest}=require('./adpx-bench.cjs');
const tables=new Function('self',source(34)+'\nreturn tables')({});
function build(task,vector){
    const u=n=>n<128?[n]:[128|(n&127),...u(n>>>7)];
    const section=(id,x)=>[id,...u(x.length),...x];
    const v=n=>[253,...u(n)];
    const op=(a,b)=>vector?v(b):[a];
    const pointer=[32,1,65,2,116];
    const load=k=>[...pointer,...op(40,0),2,...u(k)];
    const a=load(0),b=load(16384);
    const add=[...a,...b,...op(106,174)],diff=[...a,...b,...op(107,177)];
    const splat=vector?v(17):[];
    let expr;
    if(task==='step'){
        if(vector)expr=[...add,65,128,128,126,...splat,...v(184),65,255,255,1,...splat,...v(182)];
        else{
            // i32.select implements signed max/min without floating point.
            const lower=[65,128,128,126],upper=[65,255,255,1];
            const clamp=[...add,...lower,...add,...lower,74,27];
            expr=[...clamp,...upper,...clamp,...upper,72,27];
        }
    }else if(task==='cost')expr=[...diff,...diff,...op(108,181)];
    else expr=[...add,65,1,...op(117,172)];
    const body=[1,1,127,2,64,3,64,32,1,32,0,79,13,1,...pointer,...expr,
        ...op(54,11),2,...u(32768),32,1,65,vector?4:1,106,33,1,12,0,11,11,11];
    return Uint8Array.from([0,97,115,109,1,0,0,0,...section(1,[1,96,1,127,0]),...section(3,[1,0]),
        ...section(5,[1,0,1]),...section(7,[2,1,109,2,0,1,102,0,0]),...section(10,[1,...u(body.length),...body])]);
}
const rows=[];
for(const task of ['step','cost','filter']){
    const js=task==='step'?(a,b)=>Math.max(-32768,Math.min(32767,a+b)):
        task==='cost'?(a,b)=>(a-b)**2:(a,b)=>(a+b)>>1;
    const cases=[];
    let pos=0;
    for(const table of tables.slice(2))for(const delta of table.delta){
        const x=[-32768,32767,0,-1,(pos*57&65535)-32768][pos%5];
        cases.push([x,task==='step'?delta:Math.max(-32768,Math.min(32767,delta))]);pos++;
    }
    cases.unshift([-32768,32767],[32767,-32768],[-32768,-65535],[32767,65535].map(x=>task==='step'?x:32767));
    if(task!=='step')cases[2][1]=-32768;
    const methods=['js','wasm','simd'].map(name=>{
        if(name==='js')return {name,run(a,b,y){for(let i=0;i<a.length;i++)y[i]=js(a[i],b[i])}};
        const binary=build(task,name==='simd');
        const {m,f}=new WebAssembly.Instance(new WebAssembly.Module(binary)).exports;
        const l=new Int32Array(m.buffer,0,4096),r=new Int32Array(m.buffer,16384,4096);
        const dst=new Uint32Array(m.buffer,32768,4096);
        return {name,sha:digest(binary),run(a,b,y){
            l.set(a);r.set(b);f(name==='simd'?(a.length+3)&~3:a.length);y.set(dst.subarray(0,a.length));
        }};
    });
    let total=0n;
    for(let i=0;i<cases.length;i+=4093){
        const sub=cases.slice(i,i+4093),a=Int32Array.from(sub,p=>p[0]),b=Int32Array.from(sub,p=>p[1]);
        const expected=Uint32Array.from(sub,([x,y])=>js(x,y));
        for(const m of methods){
            const y=new Uint32Array(a.length);m.run(a,b,y);assert.deepEqual(y,expected);
        }
        if(task==='cost')for(const v of expected)total+=BigInt(v);
    }
    if(task==='cost')assert(total>4294967295n);
    const a=Int32Array.from(cases.slice(0,4093),v=>v[0]),b=Int32Array.from(cases.slice(0,4093),v=>v[1]);
    const y=new Uint32Array(a.length);
    for(let i=0;i<12;i++)for(let j=0;j<3;j++){
        const item=methods[(i+j)%3],t=performance.now();
        for(let k=0;k<100;k++)item.run(a,b,y);
        const ms=(performance.now()-t)/100;
        if(i>=4)(item.times??=[]).push(ms);
    }
    rows.push({task,cases:cases.length,sum:String(total),methods:methods.map(({name,sha,times})=>{
        const sorted=times.slice().sort((a,b)=>a-b);
        return {name,sha,times,median:(sorted[3]+sorted[4])/2};
    })});
}
const file='tests/v34-lab.json';
if(process.argv.includes('--write'))fs.writeFileSync(file,JSON.stringify({rows,node:process.version},null,2)+'\n');
const old=JSON.parse(fs.readFileSync(file));
assert.deepEqual(old.rows.map(r=>[r.sum,r.methods.map(m=>m.sha)]),rows.map(r=>[r.sum,r.methods.map(m=>m.sha)]));
console.log('PASS',rows.map(r=>[r.task,r.cases,r.sum,r.methods.map(m=>m.median.toFixed(5))]));
