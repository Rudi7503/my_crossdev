// All 18 formats, two local tracks. Use V24_JOBS=1 for serial timing.
// Pass 25 or 26 to check unchanged modes, 27 for adaptive, or 28 for adaptive with 16-band shaping.
// Pass "28 2" to repeat the V28 run with second-order feedback.
const fs=require('node:fs'),path=require('node:path'),assert=require('node:assert/strict');
const {isMainThread,Worker,workerData,parentPort}=require('node:worker_threads');
const {weighted}=require('./weighted24.cjs');
const {verify}=require('./verify-adpx.cjs');
const {decode,modes,psychoFields,psyHeader}=require('./all-modes.cjs');
const version=isMainThread?(process.argv[2]||'24'):workerData.version;
assert(['24','25','26','27','28'].includes(version));
const adaptive=+version>=27;
const shaping=version==='28'?(isMainThread?Number(process.argv[3]||2048):workerData.shaping):0;
if(version==='28')assert([2,2048].includes(shaping));
const log='tests/all-modes-v'+version+(shaping===2?'-feedback2':'-final')+'.csv';
function batch({left,right,name,part,jobs}){
    const html=fs.readFileSync('Encoder_V'+version+'.html','utf8');
    assert(html.includes('ADPX Studio V'+version));
    const source=html.split('type="javascript/worker">')[1].split('</script>')[0];
    let out;
    const worker={postMessage(d){if(d.type==='done')out=d}};
    new Function("self",source)(worker);
    const mono=Int16Array.from(left,(v,i)=>Math.round((v+right[i])/2));
    const previous=fs.readFileSync(version==='24'?'tests/all-modes-v23.csv':'tests/all-modes-v'+(+version-1)+'-final.csv','utf8').trim().split(/\r?\n/).slice(1).map(l=>l.split(','));
    for(let index=part;index<modes.length;index+=jobs){
        const [bps,type]=modes[index], channels=type==='Mono'?1:2, count=left.length;
        const o={arrL:channels===1?mono:left,arrR:channels===1?new Int16Array(0):right,count,
            channels,sampleRate:44100,bps,useMS:type==='MS',dnsFlags:shaping,weightPre:1,filterIndex:-1,
            beam:12,auto:false,auditBase:true,adaptive};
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
        if(version==='24'){
            assert.equal(b.snr.toFixed(3),Number(old[7]).toFixed(3));
            assert.equal(b.clipped,+old[12]);
        }else if(!adaptive&&!(version==='26'?[3,32,53]:[2,32,42]).includes(bps)){
            assert.equal(+m.snr.toFixed(6),+old[7]);
            assert.equal(m.clipped,+old[12]);
            assert.equal(+p.score.toFixed(6),+old[26]);
        }
        assert(m.snr>=b.snr&&m.clipped<=b.clipped&&p.score<=b.psy.score);
        const a=m.adaptive;
        if(shaping){
            assert.equal(d.shape,shaping);
            assert.equal(a.shape,shaping);
            assert.equal(a.feedbackChecks,a.proposed+a.feedbackRejected+a.shapeRejected);
            assert(a.feedbackChecks<=a.tested);
        }
        if(adaptive){
            assert.equal(a.accepted,p.repaired);
            assert.equal(a.snr,b.snr);
            assert.equal(a.score,b.psy.score);
            assert(a.fastMs>0 && a.polishMs>=0 && a.accepted<=a.proposed && a.proposed<=a.tested);
            assert.equal(a.tested<=a.widths.length*Math.ceil(Math.ceil(count/a.span)*a.percent/100),true);
        }
        const before=weighted(o,base),after=d===base?before:weighted(o,d);
        const row=[name,bps+type,channels,count,d.adpxFile.length,ms,count/44.1/ms,m.snr,m.segment,
            m.lpSNR,m.bandDistance,m.maxErr,m.clipped,'PASS',...psychoFields(p),b.psy.score,b.psy.nmr,
            b.psy.tail,before,after,b.psy.disturbed,jobs,
            ...(adaptive?[a.widths.join('/'),a.span,a.percent,a.secondBeam,a.tested,a.proposed,a.accepted,a.fastMs,a.polishMs,b.snr,b.clipped,b.maxErr]:[]),
            ...(shaping?[a.shape,a.feedbackChecks,a.feedbackRejected,a.shapeRejected]:[])].map(v=>typeof v==='number'?+v.toFixed(6):v).join(',');
        parentPort.postMessage({index,row});
    }
}
async function main(){
    const jobs=+(process.env.V24_JOBS||1);
    assert([1,2,3,4].includes(jobs));
    const browser=await require('playwright').chromium.launch({channel:'chrome',headless:true});
    const rows=['source,mode,channels,frames,bytes,ms,realtime,snr_db,segment_db,lp_snr_db,band_distance_db,peak,ms_clips,verify'+psyHeader+
        ',base_score,base_nmr,base_tail,base_weighted_dbfs,weighted_dbfs,base_disturbed,jobs'+(adaptive?',widths,span,percent,second_beam,tested,proposed,accepted,fast_ms,polish_ms,fast_snr,fast_clips,fast_peak':'')+
        (shaping?',shape,feedback_checks,feedback_rejected,shape_rejected':'')];
    try{
        const page=await browser.newPage();
        for(const file of ['Kakao_bei_Lotte.mp3','Satt_und_stolz.mp3']){
            const [left,right]=await decode(page,file),name=path.basename(file,'.mp3'),start=rows.length;
            await Promise.all(Array.from({length:jobs},(_,part)=>new Promise((resolve,reject)=>{
                const w=new Worker(__filename,{workerData:{left,right,name,part,jobs,version,shaping}});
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
