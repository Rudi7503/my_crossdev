// All 18 formats, two local tracks. Use V24_JOBS=1 for serial timing.
const fs=require('node:fs'),path=require('node:path'),assert=require('node:assert/strict');
const {isMainThread,Worker,workerData,parentPort}=require('node:worker_threads');
const {weighted}=require('./weighted24.cjs');
const {verify}=require('./verify-adpx.cjs');
const {decode,modes,psychoFields,psyHeader}=require('./all-modes.cjs');
const log='tests/all-modes-v24-final.csv';
function batch({left,right,name,part,jobs}){
    const source=fs.readFileSync('Encoder_V24.html','utf8').split('type="javascript/worker">')[1].split('</script>')[0];
    let out;
    const worker={postMessage(d){if(d.type==='done')out=d}};
    new Function("self",source)(worker);
    const mono=Int16Array.from(left,(v,i)=>Math.round((v+right[i])/2));
    const previous=fs.readFileSync('tests/all-modes-v23.csv','utf8').trim().split(/\r?\n/).slice(1).map(l=>l.split(','));
    for(let index=part;index<modes.length;index+=jobs){
        const [bps,type]=modes[index], channels=type==='Mono'?1:2, count=left.length;
        const o={arrL:channels===1?mono:left,arrR:channels===1?new Int16Array(0):right,count,
            channels,sampleRate:44100,bps,useMS:type==='MS',dnsFlags:0,weightPre:1,filterIndex:-1,
            beam:12,auto:false,auditBase:true};
        worker.onmessage({data:{...o,count:44100}});
        const t=performance.now();
        worker.onmessage({data:o});
        const ms=performance.now()-t;
        const d=out,base=d.auditBase||d,m=d.metrics,p=m.psy,b=base.metrics;
        verify(o,d);
        if(base!==d)verify(o,base);
        assert.equal(d.adpxFile[9],bps);
        assert.equal(d.adpxFile[10],+o.useMS);
        const old=previous.find(r=>r[0]===name&&r[1]===bps+type);
        assert.equal(d.adpxFile.length,+old[4]);
        assert.equal(b.snr.toFixed(3),Number(old[7]).toFixed(3));
        assert.equal(b.clipped,+old[12]);
        assert(m.snr>=b.snr&&m.clipped<=b.clipped&&p.score<=b.psy.score);
        const before=weighted(o,base),after=d===base?before:weighted(o,d);
        const row=[name,bps+type,channels,count,d.adpxFile.length,ms,count/44.1/ms,m.snr,m.segment,
            m.lpSNR,m.bandDistance,m.maxErr,m.clipped,'PASS',...psychoFields(p),b.psy.score,b.psy.nmr,
            b.psy.tail,before,after,b.psy.disturbed,jobs].map(v=>typeof v==='number'?+v.toFixed(6):v).join(',');
        parentPort.postMessage({index,row});
    }
}
async function main(){
    const jobs=+(process.env.V24_JOBS||1);
    assert([1,2,3,4].includes(jobs));
    const browser=await require('playwright').chromium.launch({channel:'chrome',headless:true});
    const rows=['source,mode,channels,frames,bytes,ms,realtime,snr_db,segment_db,lp_snr_db,band_distance_db,peak,ms_clips,verify'+psyHeader+
        ',base_score,base_nmr,base_tail,base_weighted_dbfs,weighted_dbfs,base_disturbed,jobs'];
    try{
        const page=await browser.newPage();
        for(const file of ['Kakao_bei_Lotte.mp3','Satt_und_stolz.mp3']){
            const [left,right]=await decode(page,file),name=path.basename(file,'.mp3'),start=rows.length;
            await Promise.all(Array.from({length:jobs},(_,part)=>new Promise((resolve,reject)=>{
                const w=new Worker(__filename,{workerData:{left,right,name,part,jobs}});
                w.on('error',reject);
                w.on('message',({index,row})=>{
                    rows[start+index]=row;
                    fs.writeFileSync(log,rows.filter(Boolean).join('\n')+'\n');
                    console.log(name,modes[index].join(''),rows.filter(Boolean).length-1);
                });
                w.on('exit',code=>code?reject(Error('worker '+code)):resolve());
            })));
        }
        assert.equal(rows.filter(Boolean).length,37);
    }finally{await browser.close()}
}
if(isMainThread)main().catch(e=>{console.error(e);process.exitCode=1});
else batch(workerData);
