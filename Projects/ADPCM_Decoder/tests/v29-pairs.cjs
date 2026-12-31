// Instrument just the test copy. Compare every simulated branch against
// independent integer ADPX transitions derived from the player tables.
const fs=require('node:fs'),assert=require('node:assert/strict');
const {source,worker,base}=require('./v29-bench.cjs');
const {verify}=require('./verify-adpx.cjs');
const {modes}=require('./all-modes.cjs');
const c=fs.readFileSync('ADPCM_Decoder.c','utf8');
const table=name=>c.split(' '+name+'[')[1].split('{')[1].split('}')[0].split(',').map(Number);
const steps=table('step_table'),adj=[,,[-1,2],table('index_table_3')];
const clip=(x,l,h)=>Math.max(l,Math.min(x,h));
function advance(bits,p,ix,code){
    const sign=1<<(bits-1),step=steps[ix];
    let d=step>>(bits-1);
    for(let j=0;j<bits-1;j++)if(code&(1<<j))d+=step>>(bits-2-j);
    return [clip(p+(code&sign?-d:d),-32768,32767),clip(ix+adj[bits][code&(sign-1)],0,88)];
}
// Run the exact hot loop from search() with injected starting states.
// A second, unpruned copy visits all 16 or 64 continuations.
const src=source(),seen=[];
let body=src.slice(src.indexOf('// Pair forecast.'),src.indexOf('forecast+=.92'));
assert(body.includes('const target1=')&&body.includes('const target2='));
body=body.replaceAll('next[t]','ix')
    .replace('if(three){','if(three&&!exhaustive){')
    .replace('if(c1>=best)','if(!exhaustive&&c1>=best)')
    .replace('const rail=','const rail=exhaustive||')
    .replace('best=Math.min(best,value);',
        'seen.push({c0:u-lo,c,q,r,j:next[u],a:target1,b:target2,residual:e1,cost:c1,value});best=Math.min(best,value);');
const pair=new Function('self','seen',src+`
return (bits,p,ix,err,older,raw,future,second,mode,weights,ahead,exhaustive)=>{
    const {size,delta,next}=tables[bits],half=size>>1,three=bits===3;
    const taps=extraTaps[mode],past=taps?Array.from({length:mode},(_,i)=>older+11*i):null;
    const tail1=taps?tail(taps,past,1):0,tail2=taps?tail(taps,past,2):0;
    const prev={e:older,e2:0,raw:0},x=[p-raw],i=0;
    const f1=lagOne(mode,weights,ahead+1),f2=lagOne(mode,weights,ahead+2);
    const g1=lagTwo(mode,weights,ahead+1),g2=lagTwo(mode,weights,ahead+2);
    const maskAhead=mode===1024,predictFeedback=true,tilt=0,compensation=0,longAttack=false;
    const reach=step_table.map((_,k)=>delta[k*size+half-1]);
    ${body}
    return best;
}`)({},seen);
let visited=0,all=0,different=0;
for(const bits of [2,3])for(const mode of [1,2,3,4,6,8,256,512,1024,2048]){
    const size=1<<bits,w=new Float32Array(400);
    w.lag2=new Float32Array(w.length);w.mask=new Float32Array(w.length);
    for(let i=0;i<w.length;i++){
        w[i]=Math.sin(i*.27)*.42;w.lag2[i]=Math.cos(i*.29)*.16;w.mask[i]=Math.sin(i*.5);
    }
    for(let ix=0;ix<=88;ix++)for(const p of [-32768,32767,-4011,0,810]){
        const at=ix+256,e=(ix%2?1:-1)*ix*136.5,older=p*.23,raw=p-6;
        const x1=clip(Math.round(p+steps[ix]*Math.sin(ix*.07)*2),-32768,32767);
        const x2=clip(Math.round(p+steps[ix]*Math.cos(ix*.33)*3),-32768,32767);
        function predict(x,idx,h1,h2,i){
            const a=mode===1?.45:mode<=8?.55:w[i],b=mode>=2&&mode<=8?-.12:mode===2048||mode===256?w.lag2[i]:0;
            const taps=[-.11,-.055,-.015,.019,.008,.005];
            let rest=0;
            if(mode<=8)for(let k=0;k<mode-2;k++)rest+=taps[k]*(older+11*(k+2-(i-at)));
            const lim=Math.min(4096,steps[idx]);
            return clip(x-clip(a*h1+b*h2+rest,-lim,lim),-32768,32767);
        }
        const mask=(i,z,v)=>mode===1024?.25*Math.abs(w.mask[i])*(z+(w.mask[i]>0?v:-v))**2:0;
        const candidates=[];
        for(let c0=0;c0<size;c0++){
            const [q,j]=advance(bits,p,ix,c0),a=predict(x1,ix,e,older,at+1);
            const residual=q-a,cost=residual**2+mask(at+1,q-x1,raw);
            for(let c=0;c<size;c++){
                const [r]=advance(bits,q,j,c),b=predict(x2,j,residual,e,at+2);
                candidates.push({c0,c,q,r,j,a,b,residual,cost,value:cost+(r-b)**2+mask(at+2,r-x2,q-x1)});
            }
        }
        const min=rows=>Math.min(...rows.map(z=>z.value));
        for(const exhaustive of [true,false]){
            seen.length=0;
            const args=[bits,p,ix,e,older,raw,x1,x2,mode,mode<=8?null:w,at,exhaustive];
            const actual=pair(...args);
            if(exhaustive)assert.equal(new Set(seen.map(z=>z.c0*size+z.c)).size,size*size);
            for(const z of seen){
                const ref=candidates[z.c0*size+z.c];
                for(const k of Object.keys(ref))assert(Math.abs(z[k]-ref[k])<=1e-12*(1+Math.abs(ref[k])),k);
            }
            const available=new Set(seen.map(z=>z.c0));
            const best=min(candidates.filter(z=>available.has(z.c0)));
            assert(Math.abs(best-actual)<=1e-12*(1+best));
            if(!exhaustive && min(candidates)+1e-6<actual)different++;
            visited+=seen.length;all+=+exhaustive;
        }
    }
}
console.log('PASS',all,'exhaustive cases,',visited,'checked pairs,',different,'restricted minima above exhaustive');
const old=worker(source(28)),current=worker(src);
const n=1025,L=Int16Array.from({length:n},(_,i)=>Math.round(31000*Math.sin(i*i*.00017)));
const R=Int16Array.from(L,(x,i)=>i%256?Math.round(.7*x):32767);
let same=0;
for(const [bps,type] of modes)for(const dnsFlags of [0,1,2,512,1024,2048]){
    const o={...base,arrL:L,arrR:R,count:n,channels:type==='Mono'?1:2,bps,useMS:type==='MS',dnsFlags};
    const d=current({...o,feedbackLookahead:false});
    verify(o,d);assert.deepEqual(d.adpxFile,old(o).adpxFile);same++;
}
console.log('PASS V28 byte identity when feedback prediction disabled,',same,'tests');
