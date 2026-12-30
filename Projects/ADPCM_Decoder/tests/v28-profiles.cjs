// Short probes across all presets. Use v27-timing.cjs 28 for paired median timings.
const fs=require('node:fs'),assert=require('node:assert/strict');
const {chromium}=require('playwright');
const {verify}=require('./verify-adpx.cjs');
const {decode,modes}=require('./all-modes.cjs');
const {weighted}=require('./weighted24.cjs');
const {worker}=require('./v27-timing.cjs');

async function main(){
    const encode=worker(28),count=8192;
    const rows=['source,mode,start,frames,requested,shape,ms,realtime,bytes,snr_db,weighted_dbfs,nmr_db,psy_score,peak,clips,tested,proposed,accepted,feedback_checks,feedback_rejected,shape_rejected,fast_ms,polish_ms,fast_snr,fast_score,verify'];
    const browser=await chromium.launch({channel:'chrome',headless:true});
    try{
        const page=await browser.newPage();
        for(const name of ['Kakao_bei_Lotte','Satt_und_stolz']){
            const [a,b]=await decode(page,name+'.mp3');
            const start=Math.floor((a.length-count)/3);
            const left=a.slice(start,start+count),right=b.slice(start,start+count);
            const mono=Int16Array.from(left,(v,i)=>Math.round((v+right[i])/2));
            for(const [bps,type] of modes){
                const channels=type==='Mono'?1:2, fixed=new Map();
                for(const dnsFlags of [0,1,2,512,1024,2048,4096]){
                    const o={arrL:channels===1?mono:left,arrR:channels===2?right:new Int16Array(0),
                        count,channels,sampleRate:44100,bps,useMS:type==='MS',dnsFlags,weightPre:1,
                        filterIndex:-1,auto:false,targeted:true,adaptive:true,auditBase:true};
                    encode(o);
                    const t=performance.now(),d=encode(o),ms=performance.now()-t;
                    const m=d.metrics,s=m.adaptive;
                    verify(o,d);
                    if(d.auditBase)verify(o,d.auditBase);
                    assert.equal(s.shape,d.shape);
                    assert(m.snr>=s.snr&&m.psy.score<=s.score&&m.clipped<=s.clips);
                    assert.equal(s.accepted,m.psy.repaired);
                    assert(s.accepted<=s.proposed&&s.proposed<=s.tested);
                    assert(s.feedbackChecks<=s.tested);
                    if(d.shape)assert.equal(s.feedbackChecks,s.feedbackRejected+s.shapeRejected+s.proposed);
                    for(const c of d.results){
                        assert.equal(c.adaptive.shape,c.shape);
                        assert(c.adaptive.tested>0);
                    }
                    if(dnsFlags===4096){
                        assert.deepEqual(d.results.map(c=>c.shape),[0,512,1024,2048]);
                        const best=d.results.filter(c=>c.allowed).sort((a,b)=>a.rating-b.rating)[0];
                        assert.equal(d.shape,best.shape);
                        assert.deepEqual(d.adpxFile,fixed.get(best.shape));
                    }else{
                        assert.equal(d.shape,dnsFlags);
                        fixed.set(d.shape,d.adpxFile);
                    }
                    const data=[name,bps+type,start,count,dnsFlags,d.shape,ms,count/44.1/ms,d.adpxFile.length,
                        m.snr,weighted(o,d),m.psy.nmr,m.psy.score,m.maxErr,m.clipped,s.tested,s.proposed,
                        s.accepted,s.feedbackChecks,s.feedbackRejected,s.shapeRejected,s.fastMs,s.polishMs,s.snr,s.score,'PASS'];
                    rows.push(data.map(x=>typeof x==='number'?+x.toFixed(6):x).join(','));
                }
            }
            console.log(name,'PASS',modes.length,'formats × 7 settings');
        }
        assert.equal(rows.length,253);
        fs.writeFileSync('tests/v28-profiles.csv',rows.join('\n')+'\n');
    }finally{await browser.close()}
}
main().catch(e=>{console.error(e);process.exitCode=1});
