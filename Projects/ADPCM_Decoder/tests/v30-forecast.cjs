// Independent transitions based on the C player tables, for horizons up
// to 4096 continuations. The production beam is checked against both a
// complete search and a greedy feasible continuation.
const fs=require('node:fs'),assert=require('node:assert/strict');
const {source,digest}=require('./adpx-bench.cjs');
const script=source('30c');
const {tables,makeForecast,forecastSchedule,equivalentPath}=new Function('self',script+
    '\nreturn {tables,makeForecast,forecastSchedule,equivalentPath}')({});
const c=fs.readFileSync('ADPCM_Decoder.c','utf8');
const read=name=>c.split(' '+name+'[')[1].split('{')[1].split('}')[0].split(',').map(Number);
const steps=read('step_table'),indices=[,,[-1,2],read('index_table_3')];
const clip=x=>Math.max(-32768,Math.min(32767,x));
const offsets=[-.11,-.055,-.015,.019,.008,.005];
const profiles=[0,1,2,3,4,6,8,256,512,1024,2048],depths=[2,4,6,8,12,16,32];
const rows=['bits,shape,depth,states,continuations,exact_minima,mean_excess,reference_ms,beam_ms,verify'];
let states=0,proven=0,wins=0;
for(const bits of [2,3])for(const mode of profiles){
    const mask=1<<(bits-1),size=mask*2,lag=mode>=3&&mode<=8?mode:0,offset=258;
    const curve=mode>=256?new Float32Array(400):null;
    if(curve){
        curve.mask=new Float32Array(400);curve.lag2=new Float32Array(400);
        for(let i=0;i<400;i++){
            curve[i]=.41*Math.sin(i*.25);curve.mask[i]=.83*Math.cos(i*.151);
            curve.lag2[i]=(mode===256||mode===2048)?-.14*Math.sin(i*.112):0;
        }
    }
    const x=new Int16Array(39);
    function reference(i,stop,p,ix,h,raw){
        if(i===stop)return 0;
        const w=curve?curve[offset+i]:mode===1?.45:mode?.55:0;
        const v=curve?curve.lag2[offset+i]:mode>=2?-.12:0;
        let extra=0;
        for(let t=2;t<lag;t++)extra+=offsets[t-2]*h[t];
        const max=Math.min(4096,steps[ix]);
        const target=clip(x[i]-Math.min(max,Math.max(-max,w*h[0]+v*h[1]+extra)));
        let best=Infinity;
        for(let code=0;code<size;code++){
            const magnitude=code&(mask-1);
            let d=steps[ix]>>(bits-1);
            for(let k=0;k<bits-1;k++)if(code&(1<<k))d+=steps[ix]>>(bits-2-k);
            const q=clip(p+(code&mask?-d:d)),err=q-target;
            const next=Math.max(0,Math.min(88,ix+indices[bits][magnitude]));
            let cost=err*err;
            if(!mode){
                const m=bits===3?.16*h[1]+.42*h[2]:0;
                cost+=.9*((err+raw-m)**2+1.5*Math.max(0,Math.abs(err)-4096)**2);
            }
            if(mode===1024){
                const m=curve.mask[i+offset],r=q-x[i]+(m>0?raw:-raw);
                cost+=.25*Math.abs(m)*r*r;
            }
            best=Math.min(best,cost+reference(i+1,stop,q,next,[err,...h],q-x[i]));
        }
        return best;
    }
    for(const depth of depths){
        const exact=bits*depth<=12;
        const setup=w=>makeForecast(x,tables[bits],mode,curve,offset,mode?0:.90,bits===3,w);
        const prod=setup(4),greedy=setup(1);
        // Before the last transition there are at most size**(depth-1) paths.
        const wide=exact?setup(size**(depth-1)):null;
        let n=0,same=0,excess=0,refMs=0,prodMs=0;
        for(const ix of [0,1,19,45,67,86,88])for(const p of [-32768,150,32767]){
            const h=Array.from({length:8},(_,i)=>(i+1)*29.75-ix*9);
            const state={p,ix,raw:p*.125,e:h[0],e2:h[1],e3:h[2],past:lag?Float64Array.from(h.slice(0,lag)):null};
            const before=structuredClone(state);
            for(let i=0;i<x.length;i++)x[i]=Math.round(32000*Math.sin(i*.671+ix));
            const t=performance.now(),got=prod(state,3,depth);
            prodMs+=performance.now()-t;
            assert.equal(prod(state,3,depth),got);
            assert.deepEqual(before,state);
            assert(Number.isFinite(got)&&got>=0&&got<=greedy(state,3,depth));
            if(exact){
                const start=performance.now(),want=reference(3,3+depth,p,ix,h,state.raw);
                refMs+=performance.now()-start;
                const tolerance=1e-12*(1+want);
                assert(Math.abs(wide(state,3,depth)-want)<=tolerance);
                assert(got+tolerance>=want);
                if(Math.abs(got-want)<=tolerance){same++;wins++}
                excess+=Math.max(0,got-want);proven++;
            }
            n++;states++;
        }
        rows.push([bits,mode,depth,n,exact?size**depth:'',exact?same:'',exact?(excess/n).toFixed(7):'',
            exact?refMs.toFixed(5):'',prodMs.toFixed(5),exact?'EXACT_CHECK':'BOUND_CHECK'].join(','));
    }
}
// Same PCM may hide a different step, lag or an older nonzero error.
const prev={e:2,e2:3,past:[2,3,4,5]},v={p:400,ix:27,e:1,e2:2,e3:3,past:[1,2,3,4]};
for(const tolerance of [0,20]){
    const match=other=>equivalentPath(other,400,27,1,prev,[-.11,-.055],tolerance);
    assert(match(v));
    for(const changed of [{ix:26},{e:1.01},{e2:2.01},{e3:3.01},{past:[1,2,3,4.01]}])
        assert(!match({...v,...changed}));
    assert.equal(match({...v,p:401}),tolerance>0);
}
const observed=new Set();
for(const jump of [196,220,300,400,512,720,1024]){
    const src=new Int16Array(258);
    for(let i=0;i<220;i++)src[i]=(i%2)*38;
    src.fill(jump+38,220);
    const plan=forecastSchedule(src,src.length);
    plan.forEach((v,i)=>{if(v){observed.add(v);assert.equal(i+v,220)}});
}
assert.deepEqual([...observed].sort((a,b)=>a-b),depths.slice(1));
assert(forecastSchedule(new Int16Array(257),257).every(x=>!x));
const csv=rows.join('\n')+'\n';
fs.writeFileSync('tests/v30-forecast.csv',csv);
fs.writeFileSync('tests/v30-forecast.json',JSON.stringify({states,proven,wins,rows:rows.length-1,beam:4,
    timing:'synthetic, individual diagnostic runs',workerSHA256:digest(script),csvSHA256:digest(csv)},null,2)+'\n');
console.log({states,proven,wins});
