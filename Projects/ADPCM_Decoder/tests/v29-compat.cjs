// Re-run the existing 252 V28 profile cases without the new prediction.
const assert=require('node:assert/strict'),fs=require('node:fs');
const {source,worker,digest,base}=require('./adpx-bench.cjs');
const {decode,modes}=require('./all-modes.cjs');
const {verify}=require('./verify-adpx.cjs');
const {weighted}=require('./weighted24.cjs');
async function run(){
    const scripts=[source(28),source(29)],enc=scripts.map(worker);
    const rows=['source,mode,start,frames,requested,shape,v28_ms,ms,snr_db,weighted_dbfs,psy_score,bytes,adpx_sha256,verify'];
    const previous=fs.readFileSync('tests/v28-profiles.csv','utf8').trim().split(/\r?\n/);
    const browser=await require('playwright').chromium.launch({channel:'chrome',headless:true});
    try{
        const page=await browser.newPage(),count=8192;
        for(const name of ['Kakao_bei_Lotte','Satt_und_stolz']){
            const [a,b]=await decode(page,name+'.mp3'),start=Math.floor((a.length-count)/3);
            const left=a.slice(start,start+count),right=b.slice(start,start+count);
            const mono=Int16Array.from(left,(v,i)=>Math.round((v+right[i])/2));
            for(const [bps,type] of modes)for(const dnsFlags of [0,1,2,512,1024,2048,4096]){
                const channels=type==='Mono'?1:2;
                const o={...base,channels,arrL:channels===1?mono:left,arrR:channels===2?right:new Int16Array(0),
                    count,bps,useMS:type==='MS',dnsFlags,feedbackLookahead:false};
                const times=[];
                const [a,b]=enc.map(f=>{
                    const t=performance.now(),d=f(o);
                    times.push(performance.now()-t);
                    verify(o,d);
                    return d;
                });
                assert.deepEqual(b.adpxFile,a.adpxFile);
                assert.equal(b.shape,a.shape);
                const keys=[name,bps+type,start,count,dnsFlags,b.shape];
                assert(previous[rows.length].startsWith(keys.join(',')+','));
                const m=b.metrics;
                rows.push([...keys,...times,m.snr,weighted(o,b),m.psy.score,b.adpxFile.length,
                    digest(b.adpxFile),'PASS'].map(x=>typeof x==='number'?+x.toFixed(7):x).join(','));
            }
            console.log(name,rows.length-1,'identical');
        }
        assert.equal(rows.length,253);
        const csv=rows.join('\n')+'\n';
        const meta={rows:252,browser:browser.version(),timing:'functional check only, single pass',
            workerSHA256:{28:digest(scripts[0]),29:digest(scripts[1])},csvSHA256:digest(csv)};
        fs.writeFileSync('tests/v29-compat.csv',csv);
        fs.writeFileSync('tests/v29-compat.json',JSON.stringify(meta,null,2)+'\n');
    }finally{await browser.close()}
}
run().catch(e=>{console.error(e);process.exitCode=1});
