// Stress the real search and bridge code. Check each resulting block by
// replaying both complete streams from sample zero without using checkpoints.
const assert=require('node:assert/strict');
const version=Number(process.argv[2]||29);
assert([29,30].includes(version));
const src=require('./adpx-bench.cjs').source(version);
const {search,jointSearch,refine,step_table,tables,dynamic,fftWeights,bandWeights,blendWeights,extraTaps,stableTaps}=
    new Function('self',src+'\nreturn {search,jointSearch,refine,step_table,tables,dynamic,fftWeights,bandWeights,blendWeights,extraTaps,stableTaps}')({});
const span=256,n=span*80+119,rate=44100;
const L=new Int16Array(n),R=new Int16Array(n);
for(let i=0;i<n;i++){
    const gain=i%1536<90?0.001:1;
    L[i]=Math.round(gain*(18000*Math.sin(i*.107)+8000*Math.cos(i*i*.00007)));
    R[i]=Math.round(gain*(16000*Math.sin(i*.095)+12000*Math.cos(i*i*.00012)));
}
const mid=Int16Array.from(L,(x,i)=>(x+R[i])>>1),side=Int16Array.from(L,(x,i)=>(x-R[i])>>1);
const clip=(x,l,h)=>Math.max(l,Math.min(x,h));
function replay(x,bits,path,mode){
    const coeff=extraTaps[mode],hist=coeff?Array(mode).fill(0):[];
    const w=mode===256?blendWeights(x,n):mode===512?dynamic(x,n):mode===1024?fftWeights(x,n,rate):mode===2048?bandWeights(x,n,rate):null;
    const {size,delta,next}=tables[bits],blocks=[];
    let p=x[0],ix=path.start,prev=0,older=0,raw=0,cost=0;
    for(let i=0;i<n;i++){
        if(i%span===0){
            assert.equal(prev,path.checkpoints.e[i/span]);
            assert.equal(older,path.checkpoints.e2[i/span]);
            if(coeff)assert.deepEqual(hist,Array.from(path.checkpoints.past.subarray(mode*i/span,mode*(i/span+1))));
        }
        const limit=Math.min(4096,step_table[ix]);
        const a=w?w[i]:mode===1?.45:.55,b=mode===2||coeff?-.12:w?.lag2?.[i]??0;
        const extra=coeff?coeff.reduce((s,v,k)=>s+v*hist[k+2],0):0;
        const goal=clip(x[i]-clip(a*prev+b*older+extra,-limit,limit),-32768,32767);
        const t=ix*size+path.codes[i];
        p=clip(p+delta[t],-32768,32767);
        ix=next[t];
        older=prev;prev=p-goal;
        if(coeff){hist.pop();hist.unshift(prev)}
        cost+=prev*prev;
        if(mode===1024){
            const m=w.mask[i],q=p-x[i]+(m>0?raw:-raw);
            cost+=.25*Math.abs(m)*q*q;
        }
        raw=p-x[i];
        if((i+1)%span===0||i===n-1){
            blocks.push({state:[p,ix,prev,older,raw,...hist],cost});
            cost=0;
        }
    }
    return blocks;
}
assert(!stableTaps([NaN]));
assert(!stableTaps([.3]));
for(const taps of Object.values(extraTaps))assert(stableTaps(taps));
let recovered=0;
for(const dnsFlags of [1,2,3,4,6,8,256,512,1024,2048]){
    const stats={span,percent:100,secondBeam:16,tested:0,feedbackChecks:0,feedbackRejected:0,shapeRejected:0};
    const opt={sampleRate:rate,arrL:L,arrR:R,channels:2,count:n,joint:true,adaptive:true,targeted:true,
        weightPre:1,filterIndex:-1,beam:6,dnsFlags,twoDepth:4,stats,joins:version===30?4:1};
    let joins=0,changes=0;
    for(const [l,r] of [[3,2],[5,3],[6,4]]){
        const m=search(mid,n,l,{...opt,partner:side},()=>{});
        const s=search(side,n,r,{...opt,partner:mid,side:true},()=>{});
        const [a,b]=jointSearch(m,s,opt);
        const channels=[[mid,l,a],[side,r,b]];
        const before=channels.map(([x,bits,path])=>replay(x,bits,path,dnsFlags));
        const count=refine(mid,side,a,b,l,r,true,opt,new Float64Array(Math.ceil(n/span)));
        changes+=count;
        recovered+=stats.recovered||0;
        channels.forEach(([x,bits,path],ch)=>{
            const after=replay(x,bits,path,dnsFlags);
            after.forEach(({cost,state},i)=>{
                const original=before[ch][i];
                assert(cost<=original.cost);
                if(i+1<after.length){
                    assert.deepEqual(state,original.state);
                    if(cost<original.cost)joins++;
                }
            });
        });
    }
    assert.equal(stats.feedbackChecks,changes+stats.feedbackRejected+stats.shapeRejected);
    assert(joins>0 && stats.feedbackRejected>0 && stats.shapeRejected>0);
    console.log('PASS',dnsFlags,'changed interior blocks',joins,'rejected state',stats.feedbackRejected,'cost',stats.shapeRejected);
}
if(version===30){assert(recovered>0);console.log('PASS recovered',recovered)}
