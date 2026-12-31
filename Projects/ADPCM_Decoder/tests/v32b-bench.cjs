// End-to-end V32b, using independent verification and the raw lab as oracle.
const fs=require('node:fs'),assert=require('node:assert/strict');
const {isMainThread,Worker,workerData,parentPort}=require('node:worker_threads');
const {source,worker,digest}=require('./adpx-bench.cjs');
const {modes,decode}=require('./all-modes.cjs');
const {verify}=require('./verify-adpx.cjs'),{weighted}=require('./weighted24.cjs');
const file=f=>fs.readFileSync('tests/v32b-'+f,'utf8').replace(/\r/g,'');
const params=JSON.parse(file('steps.json')).params;
const script=source('32b'),stage=process.argv[2]||workerData?.stage,full=stage==='release';
assert(full||stage==='timing');
const parse=csv=>{
    const [head,...lines]=csv.trim().split('\n'),cols=head.split(',');
    return lines.map(l=>{
        const values=l.split(',');assert.equal(values.length,cols.length);
        return Object.fromEntries(cols.map((k,i)=>[k,values[i]]));
    });
};
const key=r=>[r.source,r.mode,r.start,r.trial].join('/');
const map=new Map((full?['full']:['steps','grid','peaks']).flatMap(name=>parse(file(name+'.csv')))
    .filter(r=>r.segment!=='3').map(r=>[key(r),r]));
const csvLine=row=>row.map(v=>typeof v==='number'?+v.toFixed(8):v??'').join(',');
const columns='source,mode,start,count,variant,selected,ms,realtime,verify_ms,extra_ms,fast_ms,polish_ms,rss_mib,bytes,snr,weighted,legacy,score,events,encoded,careful,trim,spread,fixed,pcm_sha256,adpx_sha256,verify';
const median=values=>{
    const a=values.sort((a,b)=>a-b);
    return (a[Math.floor((a.length-1)/2)]+a[Math.floor(a.length/2)])/2;
};
function inspect({a,b,name,part,jobs}){
    const count=full?a.length:8192;
    const run=worker(script);
    const starts=full?[0]:[0,449621,899242];
    for(const [j,start] of starts.entries()){
        const l=a.slice(start,start+count),r=b.slice(start,start+count),mono=Int16Array.from(l,(x,i)=>Math.round((x+r[i])/2));
        for(let i=part;i<modes.length;i+=jobs){
            const [bps,type]=modes[i],refs=type==='Mono'?[mono]:[l,r],mode=bps+type;
            const o={...params,count,bps,useMS:type==='MS',channels:refs.length,arrL:refs[0],arrR:refs[1]||new Int16Array(0)};
            const pcm=()=>digest(Buffer.concat(refs.map(x=>Buffer.from(x.buffer,x.byteOffset,x.byteLength))));
            const original=map.get([name,mode,start,'original'].join('/'));
            assert.equal(pcm(),original.pcm_sha256);
            const variants=[['off',o],['all',{...o,bandwidth:'careful',peakMode:'both'}]];
            if(full&&bps===2)variants.push(['fixed',{...o,bandwidth:'14'}]);
            const times=variants.map(()=>[]),out=[],extra=variants.map(()=>[]);
            for(let w=0;w<(!full&&!i&&!j?4:1);w++)for(const [,data] of variants)
                run({...data,count:Math.min(count,44100)});
            for(let round=0;round<(full?1:4);round++)for(let k=0;k<variants.length;k++){
                const v=(round+k)%variants.length,t=performance.now(),d=run(variants[v][1]);
                times[v].push(performance.now()-t);
                extra[v].push(d.metrics.preparation?.ms||0);
                if(out[v])assert.deepEqual(d.adpxFile,out[v].adpxFile);
                out[v]=d;
            }
            const lines=[];
            for(const [v,d] of out.entries()){
                const t=performance.now();verify(o,d);
                const verifyMs=performance.now()-t;
                const m=d.metrics,prep=m.preparation,selected=prep?.selected||'original';
                const w=d.results.filter(r=>r.winner);
                assert.equal(w.length,1);assert(w[0].allowed);assert.equal(w[0].method||'original',selected);
                assert.equal(w[0].model31.score,m.model31.score);
                assert.equal(d.shape,2);assert.equal(d.adpxFile[9],bps);assert.equal(d.adpxFile[10],+o.useMS);
                assert.equal(prep?.trials.length||0,[0,3,1][v]);
                if(selected==='original')assert.deepEqual(d.adpxFile,out[0].adpxFile);
                for(const r of d.results){
                    const record=map.get([name,mode,start,r.method||'original'].join('/'));
                    for(const [k,x] of Object.entries({snr:r.snr,legacy:r.psy.score,score:r.model31.score,
                        high:r.model31.attack.spectra[2],frequency:r.model31.spec.frequency,max_error:r.maxErr}))
                        assert(Math.abs(x-record[k])<1e-6,key(record)+' '+k);
                }
                const test=id=>{
                    const row=prep?.trials.find(x=>x.method===id);
                    if(!row)return '';
                    if(row.clips||!row.changes)assert(!d.results.find(x=>x.method===id));
                    return row.reasons.length?row.reasons.join('|'):id===selected?'selected':'eligible';
                };
                const ms=median(times[v]);
                lines.push(csvLine([name,mode,start,count,variants[v][0],selected,ms,1000*count/o.sampleRate/ms,verifyMs,
                    median(extra[v]),m.adaptive.fastMs,m.adaptive.polishMs,process.memoryUsage().rss/1048576,
                    d.adpxFile.length,m.snr,weighted(o,d),m.psy.score,m.model31.score,prep?.original.events,d.results.length-1,
                    ...['careful','trim','spread','14'].map(test),pcm(),digest(d.adpxFile),'PASS']));
            }
            parentPort.postMessage({i:j*18+i,lines});
        }
    }
}
function validate(csv){
    const rows=parse(csv);
    assert.equal(rows.length,full?78:216);
    assert.equal(new Set(rows.map(r=>[r.source,r.mode,r.start,r.variant].join('/'))).size,rows.length);
    for(const row of rows){
        const reference=map.get(key({...row,trial:'original'}));
        const matched=map.get(key({...row,trial:row.selected}));
        for(const k of ['pcm_sha256','bytes','adpx_sha256','verify'])assert.equal(row[k],matched[k]);
        for(const k of ['weighted','snr','legacy','score'])assert(Math.abs(row[k]-matched[k])<1e-6);
        if(row.selected!=='original'){
            assert(+row.score<+reference.score&&+row.legacy<=+reference.legacy&&+row.snr>=+reference.snr);
            assert.equal(row[row.selected==='14'?'fixed':row.selected],'selected');
        }
        if(row.variant==='off')assert.equal(row.selected,'original');
        assert(+row.ms>0&&+row.verify_ms>0&&+row.realtime>0);
    }
    console.log('PASS',stage,rows.length,'rows, accepted',rows.filter(r=>r.selected!=='original').length);
}
async function main(){
    const prefix='tests/v32b-'+stage;
    const dependencies=[digest(script),digest(file('bench.cjs')),digest(file('steps.json'))];
    if(process.argv.includes('--check')){
        const csv=file(stage+'.csv'),m=JSON.parse(file(stage+'.json'));
        assert.equal(digest(csv),m.csvSHA256);assert.deepEqual(dependencies,m.dependencies);
        assert.deepEqual(m.params,params);validate(csv);return;
    }
    const jobs=full?Number(process.env.ADPX_JOBS||6):1;
    assert(Number.isInteger(jobs)&&jobs>=1&&jobs<=8);
    const browser=await require('playwright').chromium.launch({channel:'chrome',headless:true});
    const rows=[],sources={};
    try{
        const page=await browser.newPage();
        for(const name of ['Kakao_bei_Lotte','Satt_und_stolz']){
            const t=performance.now(),[a,b]=await decode(page,name+'.mp3');
            sources[name]={importMs:performance.now()-t,frames:a.length,mp3SHA256:digest(fs.readFileSync(name+'.mp3'))};
            const data=[];
            await Promise.all(Array.from({length:jobs},(_,part)=>new Promise((resolve,reject)=>{
                const w=new Worker(__filename,{workerData:{stage,name,a,b,part,jobs}});
                w.on('message',m=>{data[m.i]=m.lines;console.log(name,m.i,m.lines.length)});
                w.on('error',reject);w.on('exit',c=>c?reject(Error('worker '+c)):resolve());
            })));
            rows.push(...data.flat());console.log(stage,name,rows.length,'verified');
        }
    }finally{await browser.close()}
    const csv=[columns,...rows].join('\n')+'\n';
    validate(csv);
    fs.writeFileSync(prefix+'.csv',csv);
    fs.writeFileSync(prefix+'.json',JSON.stringify({stage,dependencies,params,sources,node:process.version,browser:browser.version(),
        rows:rows.length,jobs,timing:full?'warm 44100 per variant, parallel, single run':'serial rotated 4x median, first 4x warm then 1x per variant',
        csvSHA256:digest(csv)},null,2)+'\n');
}
if(isMainThread)main().catch(e=>{console.error(e);process.exitCode=1});
else inspect(workerData);
