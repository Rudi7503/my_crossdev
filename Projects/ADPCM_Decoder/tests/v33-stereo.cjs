// Run from Projects/ADPCM_Decoder. No external audio required.
const fs=require('node:fs'),assert=require('node:assert/strict');
const {source,worker,digest,base}=require('./adpx-bench.cjs');
const {verify}=require('./verify-adpx.cjs'),{weighted}=require('./weighted24.cjs');
const {experiment,params}=require('./v33-pairs.cjs');
const {modes}=require('./all-modes.cjs');
const original=source('32b'),trial=experiment(original);
const n=4096;
const x=Int16Array.from({length:n},(_,i)=>Math.round(23000*Math.sin(i*i*.00017)+9000*Math.sin(.071*i)));
const y=Int16Array.from(x,(_,i)=>x[(i+n-7)%n]),zero=new Int16Array(n);
function measure(o,d){
    const power=new Float64Array(6);
    for(let i=0;i<o.count;i++){
        const a=o.arrL[i],b=o.arrR[i],l=d.fpgaL_raw[i]*32768,r=d.fpgaR_raw[i]*32768;
        power[0]+=(a+b)**2;power[1]+=(a-b)**2;
        power[2]+=(l+r)**2;power[3]+=(l-r)**2;
        power[4]+=((l+r)-(a+b))**2;power[5]+=((l-r)-(a-b))**2;
    }
    const p=d.metrics.psy.spatial;
    return [p?.icld,p?.icpd,p?.icc,...Array.from(power,v=>v/(4*o.count))];
}
const rows=['signal,variant,requested,auto,actual,choices,bytes,ms,snr,weighted,score,clips,icld_db,icpd_deg,icc,mono_source,side_source,mono_output,side_output,mono_mse,side_mse,adpx_sha256,verify'];
for(const [variant,script] of [['control',original],['pairs',trial]]){
    const run=worker(script);
    for(const [name,arrL,arrR] of [['equal',x,x],['opposite',x,x.map(v=>-v)],['left',x,zero],['right',zero,x],['delay',x,y]]){
        const fixed=new Map();
        const o={...base,...params,count:n,arrL,arrR,channels:2,dnsFlags:2,modelMode:'select'};
        for(const [bps,type] of [...modes.filter(([,t])=>t!=='Mono'),...[3,4,32,42,53].map(b=>[b,'AUTO'])]){
            const opt={...o,bps,useMS:type==='MS'||bps>6,auto:type==='AUTO'};
            run(opt);
            const t=performance.now(),d=run(opt),ms=performance.now()-t;
            verify(opt,d);
            const actual=d.adpxFile[9]+(d.adpxFile[10]?'MS':'LR'),requested=bps+type;
            const hash=digest(d.adpxFile),m=d.metrics;
            if(!opt.auto){
                assert.equal(actual,requested);assert.equal(d.results.length,1);
                fixed.set(actual,hash);
            }else{
                const expected=bps===32?['32MS']:[3,42].includes(bps)?['3LR','3MS','42MS']:['4LR','4MS','53MS'];
                assert.deepEqual(d.results.map(r=>r.bps+(r.ms?'MS':'LR')),expected);
                assert.equal(hash,fixed.get(actual));
                const winner=d.results.filter(r=>r.winner);
                assert.equal(winner.length,1);assert(winner[0].allowed);
                assert.equal(m.model31.score,Math.min(...d.results.filter(r=>r.allowed).map(r=>r.model31.score)));
            }
            rows.push([name,variant,requested,+opt.auto,actual,d.results.length,d.adpxFile.length,ms,m.snr,weighted(o,d),
                m.model31.score,m.clipped,...measure(o,d),hash,'PASS'].map(v=>typeof v==='number'?+v.toFixed(7):v).join(','));
        }
    }
}
const csv=rows.join('\n')+'\n',prefix='tests/v33-stereo';
if(process.argv.includes('--write')){
    fs.writeFileSync(prefix+'.csv',csv);
    fs.writeFileSync(prefix+'.json',JSON.stringify({frames:n,node:process.version,workers:[original,trial].map(digest),
        params,mode:'select',shape:2,timing:'single warmed run, diagnostic only',csvSHA256:digest(csv)},null,2)+'\n');
}
const saved=fs.readFileSync(prefix+'.csv','utf8').replace(/\r/g,'');
const stable=s=>s.trim().split('\n').map(l=>l.split(',').filter((_,i)=>i!==7).join(','));
assert.deepEqual(stable(csv),stable(saved));
console.log('PASS',rows.length-1,'stereo and format checks');
