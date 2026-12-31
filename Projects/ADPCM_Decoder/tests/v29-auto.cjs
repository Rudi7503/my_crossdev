// Validate each automatic choice against the individual bitstreams.
const fs=require('node:fs'),assert=require('node:assert/strict');
const {source,worker,digest,base}=require('./v29-bench.cjs');
const {verify}=require('./verify-adpx.cjs');
const {weighted}=require('./weighted24.cjs');
const {decode,modes}=require('./all-modes.cjs');
const {chromium}=require('playwright');
const script=source(),fixed=worker(script);
const {assessShape,shapeList}=new Function('self',script+'\nreturn {assessShape,shapeList}')({});
const reference={shape:0,bps:4,snr:30,score:1,segment:25,clipped:0,maxErr:100,
    psy:{score:5,tail:3,onset:{count:1,preDbfs:-40}},aligned:5};
const candidate={...reference,shape:2,snr:28.8,psy:{...reference.psy,score:4.7}};
assert(!assessShape(candidate,reference,4096,false).allowed);
assert(assessShape(candidate,reference,4097,false).allowed);
assert(!assessShape({...candidate,bps:6},reference,4097,false).allowed);
assert(!assessShape(reference,reference,8192,false).allowed);
assert(assessShape({...candidate,bps:6},reference,8192,false).warning);
for(const patch of [{clipped:1},{maxErr:126},{segment:23},{score:NaN},{aligned:6},
    {psy:{...candidate.psy,tail:4.1}},{psy:{...candidate.psy,onset:{count:1,preDbfs:-38}}}])
    assert(!assessShape({...candidate,...patch},reference,8192,true).allowed);
assert.throws(()=>shapeList(999));
for(const [needle,replacement] of [
    ['3:[-.11]','3:[1.2]'],
    ['if(r.clipped>neutral.clipped)','if(r.shape)']
]){
    let rejected;
    const self={postMessage(d){if(d.type!=='progress')rejected=d}};
    new Function('self',script.replace(needle,replacement))(self);
    self.onmessage({data:{...base,bps:3,channels:1,arrL:new Int16Array(513),count:513,dnsFlags:needle.startsWith('3')?3:8192}});
    assert.equal(rejected.type,'rejected');assert(!rejected.adpxFile);
}
async function run(){
    const browser=await chromium.launch({channel:'chrome',headless:true});
    const rows=['source,mode,start,frames,requested,shape,snr_db,weighted_dbfs,psy_score,ms,choices,warning,verify'];
    let decoded=0,probes=0;
    try{
        const page=await browser.newPage();
        let out,capture;
        const self={postMessage(d){if(d.type!=='progress')out=d}};
        const inspect=script.replace('trial.shape=shape;','trial.shape=shape;capture(trial);');
        new Function('self','capture',inspect)(self,d=>capture(d));
        for(const name of ['Kakao_bei_Lotte','Satt_und_stolz']){
            const [a,b]=await decode(page,name+'.mp3'),count=8192,start=Math.floor((a.length-count)/3);
            const left=a.slice(start,start+count),right=b.slice(start,start+count);
            const mono=Int16Array.from(left,(v,i)=>Math.round((v+right[i])/2));
            for(const [bps,type] of modes){
                const channels=type==='Mono'?1:2;
                const o={...base,channels,arrL:channels===1?mono:left,arrR:channels===2?right:new Int16Array(0),
                    count,bps,useMS:type==='MS',feedbackLookahead:true,mix:.5};
                const seen=new Map();
                capture=d=>{
                    verify(o,d);decoded++;
                    const hash=digest(d.adpxFile);
                    if(seen.has(d.shape))assert.equal(seen.get(d.shape),hash);
                    seen.set(d.shape,hash);
                };
                for(const dnsFlags of [4096,4097,8192]){
                    out=null;
                    const t=performance.now();
                    self.onmessage({data:{...o,dnsFlags}});
                    const ms=performance.now()-t;
                    assert.deepEqual(out.results.map(c=>c.shape),shapeList(dnsFlags));
                    assert(out.results.every(r=>r.timeMs>0 && r.adaptive && r.shape===r.adaptive.shape));
                    const winner=out.results.filter(r=>r.allowed).sort((a,b)=>a.warning-b.warning||a.rating-b.rating)[0];
                    if(!winner){
                        assert.equal(dnsFlags,8192);assert.equal(out.type,'rejected');assert(!out.adpxFile);
                        rows.push([name,bps+type,start,count,dnsFlags,'none','','','',ms,out.results.length,'','REJECTED'].join(','));
                        continue;
                    }
                    assert.equal(out.type,'done');
                    assert(winner.winner&&winner.shape===out.shape);
                    if(dnsFlags===8192)assert(out.shape>0);
                    const single=fixed({...o,dnsFlags:out.shape});
                    verify(o,single);decoded++;
                    assert.deepEqual(out.adpxFile,single.adpxFile);
                    assert.equal(digest(out.adpxFile),seen.get(out.shape));
                    const m=out.metrics;
                    rows.push([name,bps+type,start,count,dnsFlags,out.shape,m.snr,weighted(o,out),m.psy.score,ms,
                        out.results.length,+winner.warning,'PASS'].map(x=>typeof x==='number'?+x.toFixed(7):x).join(','));
                }
                assert.equal(seen.size,7);
                probes+=seen.size;
            }
            console.log(name,probes,'profile cases',decoded,'decodes');
        }
        const data=rows.join('\n')+'\n';
        const meta={decoded,probes,cases:rows.length-1,workerSHA256:digest(script),csvSHA256:digest(data),
            browser:browser.version(),timing:'functional test including independent verification, not benchmark'};
        assert.equal(probes,252);assert.equal(rows.length,109);
        fs.writeFileSync('tests/v29-auto.csv',data);
        fs.writeFileSync('tests/v29-auto.json',JSON.stringify(meta,null,2)+'\n');
    }finally{await browser.close()}
}
run().catch(e=>{console.error(e);process.exitCode=1});
