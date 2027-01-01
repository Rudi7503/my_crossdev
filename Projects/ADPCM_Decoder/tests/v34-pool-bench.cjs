// End-to-end file:// benchmark. Instantiate a new pool for each measured
// job. Clock includes blob, startup, PCM copies, transfers and reduction.
const fs=require('node:fs'),assert=require('node:assert/strict');
const {chromium}=require('playwright'),{pathToFileURL}=require('node:url');
const {source,worker,digest,base}=require('./adpx-bench.cjs'),{verify}=require('./verify-adpx.cjs');
const {decode}=require('./all-modes.cjs'),{params}=require('./v33-pairs.cjs');
const {weighted}=require('./weighted24.cjs');
const record=[],control=worker(source('32b'));
async function main(){
    const browser=await chromium.launch({channel:'chrome',headless:true});
    const errors=[];
    try{
        const page=await browser.newPage();
        page.on('pageerror',e=>errors.push(e.message));
        await page.goto(pathToFileURL(require('node:path').resolve('Encoder_V34.html')).href);
        const run=async(o,limit,budget=512)=>{
            const d=await page.evaluate(({o,limit,budget})=>new Promise((resolve,reject)=>{
                const data={...o,arrL:Int16Array.from(o.arrL),arrR:Int16Array.from(o.arrR)};
                const start=performance.now();
                const job=encoderJob(URL.createObjectURL(new Blob([el('worker-script').textContent],{type:'text/javascript'})),limit,budget);
                job.onerror=e=>{job.terminate();reject(Error(e.message))};
                job.onmessage=({data:d})=>{
                    if(d.type==='progress')return;
                    const ms=performance.now()-start;
                    job.terminate();
                    if(d.type!=='done')return reject(Error(d.message));
                    resolve({adpxFile:Array.from(d.adpxFile),fpgaL_raw:Array.from(d.fpgaL_raw),fpgaR_raw:Array.from(d.fpgaR_raw),
                        ms,job:d.job,snr:d.metrics.snr,shape:d.shape,results:d.results});
                };
                job.postMessage(data,[data.arrL.buffer,data.arrR.buffer]);
            }),{o:{...o,arrL:Array.from(o.arrL),arrR:Array.from(o.arrR)},limit,budget});
            d.adpxFile=Uint8Array.from(d.adpxFile);verify(o,d);
            return d;
        };
        const decisions=d=>d.results.map(x=>[x.bps,x.ms,x.shape,x.allowed,!!x.winner,x.reasons,x.snr,x.psy.score,x.model31?.score]);
        for(const name of ['Kakao_bei_Lotte','Satt_und_stolz']){
            const [l,r]=await decode(page,name+'.mp3');
            const cases=[
                ['layout',{auto:true,dnsFlags:2,bps:3}],
                ['shaping',{auto:false,dnsFlags:4097,bps:32,useMS:true}],
                ['combined',{auto:true,dnsFlags:8192,bps:4,modelMode:'select'}],
                ['extra',{auto:true,dnsFlags:2,bps:3,bandwidth:'careful',peakMode:'both',wavelet:'db1'}]
            ];
            for(const [label,config] of cases){
                const count=label==='combined'?4096:8192;
                const o={...base,...params,...config,count,arrL:l.slice(449621,449621+count),arrR:r.slice(449621,449621+count),channels:2};
                const reference=control(o);
                verify(o,reference);
                // Compare exact floats within Chrome. Verify bytes and discrete
                // decisions independently across V8 builds (Node vs Chrome).
                const chrome=await run(o,1);
                const discrete=d=>decisions(d).map(x=>x.slice(0,6));
                assert.deepEqual(chrome.adpxFile,reference.adpxFile);
                assert.deepEqual(discrete(chrome),discrete(reference));
                const variants=[1,2,4],timings=variants.map(()=>[]);
                for(let round=-1;round<4;round++)for(let j=0;j<3;j++){
                    const i=(j+(round%2?1:0))%3,limit=variants[i];
                    const data=round<0?{...o,backend:['js','wasm','simd'][i]}:o;
                    const d=await run(data,limit);
                    assert.equal(d.job.workers,Math.min(limit,d.job.tasks));
                    assert.equal(d.job.backend,data.backend||'js');
                    assert.deepEqual(d.adpxFile,reference.adpxFile);
                    assert.deepEqual(decisions(d),decisions(chrome));
                    assert.equal(d.snr,chrome.snr);
                    if(round>=0)timings[i].push(d.ms);
                }
                const times=timings.map(a=>{const b=a.slice().sort((x,y)=>x-y);return (b[1]+b[2])/2});
                record.push({name,label,count,config,limits:variants,workers:variants.map(v=>Math.min(v,reference.results.filter(r=>!r.method).length)),
                    timings,times,sha256:digest(reference.adpxFile),bytes:reference.adpxFile.length,
                    snr:reference.metrics.snr,weighted:weighted(o,reference),score:reference.metrics.model31.score});
                console.log(name,label,times.map(v=>v.toFixed(1)));
                if(label==='layout'){
                    const capped=await run(o,4,32);
                    assert.equal(capped.job.workers,1);assert.deepEqual(capped.adpxFile,reference.adpxFile);
                }
            }
        }
        assert.deepEqual(errors,[]);
        fs.writeFileSync('tests/v34-pool.json',JSON.stringify({browser:browser.version(),params,errors,
            worker:digest(source(34)),html:digest(fs.readFileSync('Encoder_V34.html','utf8').replace(/\r/g,'')),
            warm:'One per limit, JS/wasm/SIMD, then four JS runs per limit',record},null,2)+'\n');
    }finally{await browser.close()}
}
main().catch(e=>{console.error(e);process.exitCode=1});
