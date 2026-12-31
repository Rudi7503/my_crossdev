// Instrument a test copy only. Neither checkpoints nor the production
// shapedBlock helper supply the starting state of the reference decoder.
const assert=require('node:assert/strict'),fs=require('node:fs');
const {source,digest}=require('./adpx-bench.cjs');
const version=process.argv[2]||'30b';
assert(['30b','30c','32'].includes(version));
const wave=version==='32',current=wave||version==='30c',output=wave?'tests/v32-replay':current?'tests/v30-adaptive-replay':'tests/v30-replay';
const original=source(version);
const tested=original
    .replace('path.codes.set(proposal,start);','audit(false,ch,other,side,start,stop,boundary,seed,item,opt);path.codes.set(proposal,start);')
    .replace('refresh(start,boundary,seed);','refresh(start,boundary,seed);audit(true,ch,other,side,start,stop,boundary,seed,item,opt);');
const {search,jointSearch,refine,step_table,tables,extraTaps}=new Function('self','audit',
    tested+'\nreturn {search,jointSearch,refine,step_table,tables,extraTaps}')({},audit);
const clip=x=>Math.min(32767,Math.max(-32768,x));
let before=null,verified=0,interior=0,partial=0,changedBoundaries=0;
function audit(applied,ch,other,side,start,stop,boundary,seed,item,opt){
    const {path,src,bits,index,pcm}=ch;
    const mode=opt.dnsFlags,tab=tables[bits],taps=extraTaps[mode],w=path.checkpoints?.weights;
    const past=taps?Array(mode).fill(0):[];
    let p=src[0],ix=path.start,e=0,e2=0,raw=0,cost=0,loss=0,clips=0;
    let anchor,exit;
    const anchors=[];
    // Reconstruct from sample zero on both sides of each individual write.
    for(let i=0;i<opt.count;i++){
        if(i===start){
            assert.equal(p,seed.p);assert.equal(ix,seed.ix);assert.equal(raw,seed.raw);
            if(mode){
                assert.equal(e,seed.e);assert.equal(e2,seed.e2);
                if(taps)assert.deepEqual(past,Array.from(seed.past));
            }
            anchor=[p,ix,raw,e,e2,...past];
        }
        if(i%256===0){
            const j=i/256;
            anchors.push([p,ix,raw,e,e2,...past]);
            assert.equal(index[j],ix);
            if(mode){
                const cp=path.checkpoints;
                assert.equal(cp.e[j],e);assert.equal(cp.e2[j],e2);
                if(taps)assert.deepEqual(Array.from(cp.past.subarray(j*mode,(j+1)*mode)),past);
            }
        }
        const a=w?w[i]:mode===1?.45:mode?.55:0,b=mode===2||taps?-.12:w?.lag2?.[i]??0;
        const rest=taps?taps.reduce((s,v,k)=>s+v*past[k+2],0):0;
        const lim=Math.min(4096,step_table[ix]);
        const target=clip(src[i]-Math.max(-lim,Math.min(lim,a*e+b*e2+rest)));
        const t=ix*tab.size+path.codes[i];
        p=clip(p+tab.delta[t]);ix=tab.next[t];
        assert.equal(p,pcm[i]);
        e2=e;e=p-target;
        if(taps){past.pop();past.unshift(e)}
        if(i>=start&&i<boundary){
            cost+=e*e;
            if(mode===1024){
                const m=w.mask[i],q=p-src[i]+(m>0?raw:-raw);
                cost+=.25*Math.abs(m)*q*q;
            }
            const otherP=other.pcm[i],l=p+otherP,r=side?otherP-p:p-otherP;
            loss+=(clip(l)-opt.arrL[i])**2+(clip(r)-opt.arrR[i])**2;
            clips+=+(clip(l)!==l)+(clip(r)!==r);
        }
        raw=p-src[i];
        if(i+1===boundary)exit=[p,ix,raw,e,e2,...past];
    }
    if(!applied){
        assert(!before);
        before={codes:path.codes.slice(),pcm:pcm.slice(),anchor,exit,cost,loss,clips,anchors};
        return;
    }
    assert.deepEqual(anchor,before.anchor);
    assert.deepEqual(path.codes.subarray(0,start),before.codes.subarray(0,start));
    assert.deepEqual(path.codes.subarray(stop),before.codes.subarray(stop));
    assert.deepEqual(pcm.subarray(stop),before.pcm.subarray(stop));
    if(boundary<opt.count){assert.deepEqual(exit,before.exit);interior++}
    else partial++;
    if(mode)assert(cost<=before.cost);
    assert.equal(before.loss-loss,item.score);
    assert(loss<before.loss&&clips<=before.clips);
    for(let j=0;j<anchors.length;j++){
        if(j*256<=start||j*256>=boundary)assert.deepEqual(anchors[j],before.anchors[j]);
        else if(anchors[j].some((x,i)=>x!==before.anchors[j][i]))changedBoundaries++;
    }
    verified++;before=null;
}
const rows=['shape,mid,side,frames,back,ms,windows,proposals,other_end,extended,extension_won,overlaps,refreshed,state_rejected,cost_rejected,verify'];
let overlaps=0,otherEnds=0,extended=0;
for(const mode of [0,1,2,3,4,6,8,256,512,1024,2048]){
    const n=256*32+119;
    const L=Int16Array.from({length:n},(_,i)=>clip(Math.round(18000*Math.sin(i*.107)+14000*Math.cos(i*i*.00007))));
    const R=Int16Array.from({length:n},(_,i)=>clip(Math.round(16000*Math.sin(i*.095)+15000*Math.cos(i*i*.00012))));
    for(let i=255;i<n;i+=997){L[i]=32767;R[i]=-32768}
    const mid=Int16Array.from(L,(x,i)=>(x+R[i])>>1),side=Int16Array.from(L,(x,i)=>(x-R[i])>>1);
    const prev=verified;
    for(const [l,r,windowBack] of (wave?[[3,2,16],[2,2,16],[3,3,16],[5,3,16]]:[[3,2,'auto'],[5,3,64],[6,4,256]])){
        const stats={channels:0,reanalyzed:0,analysisMs:0,duplicates:0,grouped:0,depths:{2:0,4:0,6:0,8:0,12:0,16:0,32:0},span:256,percent:100,secondBeam:16,tested:0,feedbackChecks:0,feedbackRejected:0,shapeRejected:0};
        const opt={wavePass:wave?(l===2?'db1':'coif1'):null,sampleRate:44100,arrL:L,arrR:R,channels:2,count:n,joint:true,adaptive:true,targeted:true,
            weightPre:1,filterIndex:-1,beam:6,dnsFlags:mode,twoDepth:4,stats,joins:4,windowBack,diversity:current?2:0,variableDepth:current};
        const t=performance.now();
        const m=search(mid,n,l,{...opt,partner:side},()=>{}),s=search(side,n,r,{...opt,partner:mid,side:true},()=>{});
        const [a,b]=jointSearch(m,s,opt);
        const start=verified;
        const count=refine(mid,side,a,b,l,r,true,opt,new Float64Array(Math.ceil(n/256)));
        const ms=performance.now()-t;
        assert.equal(verified-start,count);
        assert.equal(stats.tested,stats.noJoin+stats.noValidJoin+count);
        if(mode)assert.equal(stats.feedbackChecks,count+stats.feedbackRejected+stats.shapeRejected);
        overlaps+=stats.overlaps;otherEnds+=stats.otherEnd;extended+=stats.extensionWon;
        rows.push([mode,l,r,n,windowBack,ms.toFixed(5),stats.tested,count,stats.otherEnd,stats.extended,
            stats.extensionWon,stats.overlaps,stats.refreshed,stats.feedbackRejected,stats.shapeRejected,'PASS'].join(','));
    }
    assert(verified>prev);
    console.log('PASS',mode,verified-prev,'proposals');
}
console.log({verified,interior,partial,overlaps,otherEnds,extended,changedBoundaries});
assert(!before && overlaps && otherEnds && extended && changedBoundaries && interior && partial);
const csv=rows.join('\n')+'\n';
fs.writeFileSync(output+'.csv',csv);
fs.writeFileSync(output+'.json',JSON.stringify({workerSHA256:digest(original),csvSHA256:digest(csv),
    verified,interior,partial,overlaps,otherEnds,extended,changedBoundaries,rows:rows.length-1,
    timing:'instrumented with full replays, stress checks only'},null,2)+'\n');
