// E11 diagnostic. The extra search affects only the ranking of local
// 2/3-bit paths using second-order feedback. No changes to the HTML build.
const assert=require('node:assert/strict'),fs=require('node:fs');
const {source,digest}=require('./adpx-bench.cjs');

// Cost here is the sum of squared shaped residuals. Every remaining term
// is nonnegative, so a complete greedy continuation supplies a safe bound.
// Dropping paths beyond the beam width is a separate approximation.
function futureCost(x,start,depth,initial,table,steps,limit,report){
    const {size,next,delta}=table;
    let {p,ix,e,e2}=initial,upper=0;
    for(let i=start;i<start+depth;i++){
        const d=Math.min(4096,steps[ix]);
        const target=Math.min(32767,Math.max(-32768,x[i]-Math.min(d,Math.max(-d,.55*e-.12*e2))));
        const row=ix*size;
        let least=Infinity,pick=0,q=p;
        for(let t=row;t<row+size;t++){
            const v=Math.max(-32768,Math.min(32767,p+delta[t])),err=v-target;
            if(err*err<least){least=err*err;pick=t;q=v}
        }
        upper+=least;
        p=q;ix=next[pick];e2=e;e=q-target;
    }
    if(report)report.greedy=upper;
    let layer=[{p:initial.p,ix:initial.ix,e:initial.e,e2:initial.e2,cost:0}];
    for(let i=start;i<start+depth&&layer.length;i++){
        const out=[];
        for(const v of layer){
            const d=Math.min(4096,steps[v.ix]);
            const target=Math.min(32767,Math.max(-32768,x[i]-Math.min(d,Math.max(-d,.55*v.e-.12*v.e2))));
            const row=v.ix*size;
            for(let t=row;t<row+size;t++){
                const q=Math.max(-32768,Math.min(32767,v.p+delta[t]));
                const err=q-target,cost=v.cost+err*err;
                if(cost>=upper){if(report)report.bound++;continue}
                if(i===start+depth-1){upper=cost;continue}
                if(out.length===limit && cost>=out[limit-1].cost){
                    if(report)report.budget++;
                    continue;
                }
                // Compare the entire state used by this two-tap model.
                // Equal PCM alone does not imply equal future cost.
                const same=out.findIndex(r=>r.p===q&&r.ix===next[t]&&r.e===err&&r.e2===v.e);
                if(same>=0){
                    if(out[same].cost<=cost)continue;
                    out.splice(same,1);
                }
                const entry={p:q,ix:next[t],e:err,e2:v.e,cost};
                let pos=out.length;
                while(pos>0&&out[pos-1].cost>cost){out[pos]=out[pos-1];pos--}
                out[pos]=entry;
                if(out.length>limit){out.pop();if(report)report.budget++}
            }
        }
        layer=out;
    }
    return upper;
}
function withHorizon(src){
    function change(a,b){assert.equal(src.split(a).length,2);src=src.replace(a,b)}
    change('    function* search(',futureCost.toString()+'\n    function* search(');
    change('if(back)cfg.ends=ends;', 'if(back){cfg.ends=ends;cfg.peak=peak-start}');
    change('const width=attacks[i]?capacity:(difficult && difficult[i] ? 12 : baseWidth);',
        `const normal=attacks[i]?capacity:(difficult && difficult[i] ? 12 : baseWidth);
                const lead=terminal&&opt.horizon&&mode===2&&bits<=3 ? opt.peak-i:0;
                const extra=lead>0 && [2,4,6,8,12,16,32].includes(lead);
                const width=extra?Math.min(capacity,normal*2):normal;`);
    change('                const offset=(i-base)*capacity;',`                if(extra&&used>normal){
                    const ranked=to.slice(0,used);
                    for(const path of ranked){
                        const cost=futureCost(x,i+1,lead,path,tables[bits],step_table,4);
                        path.rank=path.cost+.92*cost;
                    }
                    ranked.sort((a,b)=>a.rank-b.rank);
                    for(let j=0;j<used;j++)to[j]=ranked[j];
                    used=normal;
                }
                const offset=(i-base)*capacity;`);
    return src;
}
module.exports={withHorizon};
if(require.main===module){
    const script=withHorizon(source('30b'));
    const {tables,step_table}=new Function('self',script+'\nreturn {tables,step_table}')({});
    const rows=['bits,depth,cases,exact_ms,beam_ms,bound_skips,budget_drops,exact_minima,mean_excess,verify'];
    function exhaustive(x,i,p,ix,e,older,tab){
        if(i===x.length)return 0;
        const max=Math.min(step_table[ix],4096);
        const feedback=Math.max(-max,Math.min(max,e*.55-older*.12));
        const goal=Math.max(-32768,Math.min(32767,x[i]-feedback));
        let best=Infinity;
        for(let c=0;c<tab.size;c++){
            const t=ix*tab.size+c;
            const y=Math.min(32767,Math.max(-32768,p+tab.delta[t]));
            best=Math.min(best,(y-goal)**2+exhaustive(x,i+1,y,tab.next[t],y-goal,e,tab));
        }
        return best;
    }
    for(const bits of [2,3])for(const depth of [2,4,6,8,12,16,32]){
        const tab=tables[bits],exact=bits*depth<=12;
        let count=0,same=0,excess=0,exactMs=0,beamMs=0;
        const report={bound:0,budget:0};
        for(let ix=0;ix<=88;ix+=4)for(const p of [-32768,-1110,32767]){
            const e=ix*23-321,e2=p*.125,seed={p,ix,e,e2};
            const x=Int16Array.from({length:depth},(_,k)=>Math.round(32000*Math.sin((k+1)*.8+ix)));
            let t=performance.now();
            const approx=futureCost(x,0,depth,seed,tab,step_table,4,report);
            beamMs+=performance.now()-t;
            assert(Number.isFinite(approx)&&approx>=0&&approx<=report.greedy);
            if(exact){
                t=performance.now();
                const value=exhaustive(x,0,p,ix,e,e2,tab);
                exactMs+=performance.now()-t;
                const unbounded=futureCost(x,0,depth,seed,tab,step_table,Infinity);
                const tol=1e-12*(1+value);
                assert(Math.abs(unbounded-value)<=tol);
                assert(approx>=value-tol);
                if(Math.abs(approx-value)<=tol)same++;
                excess+=Math.max(0,approx-value);
            }
            count++;
        }
        rows.push([bits,depth,count,exact?exactMs.toFixed(5):'',beamMs.toFixed(5),report.bound,report.budget,
            exact?same:'',exact?(excess/count).toFixed(6):'',exact?'EXACT_CHECK':'BOUND_CHECK'].join(','));
    }
    const csv=rows.join('\n')+'\n';
    fs.writeFileSync('tests/v30-horizon.csv',csv);
    fs.writeFileSync('tests/v30-horizon.json',JSON.stringify({workerSHA256:digest(script),csvSHA256:digest(csv),
        timing:'synthetic, individual diagnostic runs',rows:rows.length-1,beam:4},null,2)+'\n');
    console.log(csv);
}
