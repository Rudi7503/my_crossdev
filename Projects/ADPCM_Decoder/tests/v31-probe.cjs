// Rebuild the two archived runs in memory. Only analyze a given ADPX
// byte stream once. Do not write audio, channel arrays or local paths.
const fs=require('node:fs'),assert=require('node:assert/strict');
const {Worker,isMainThread,workerData,parentPort}=require('node:worker_threads');
const {source,worker,digest}=require('./adpx-bench.cjs');
const {verify}=require('./verify-adpx.cjs');
const {fftPair,evaluate}=require('./v31-attacks.cjs');
const rate=44100,pair=fftPair(rate),path='tests/v31-probe';
const file=f=>fs.readFileSync(f,'utf8').replace(/\r/g,'');
const parse=s=>{
    const [header,...lines]=s.trim().split('\n'),cols=header.split(',');
    return lines.map(line=>{
        const values=line.split(',');
        assert.equal(values.length,cols.length);
        return Object.fromEntries(cols.map((k,i)=>[k,values[i]]));
    });
};
function archive(stage){
    const base='tests/v30-'+stage+'-full',meta=JSON.parse(file(base+'.json'));
    const csv=file(base+'.csv'),rows=parse(csv);
    assert.equal(digest(csv),meta.csvSHA256);
    assert.equal(rows.length,36);
    assert.equal(meta.configs.length,1);
    const [v,dnsFlags,params]=meta.configs[0];
    assert.equal(meta.workerSHA256[v],digest(source(v)));
    assert.equal(meta.base.sampleRate,rate);
    return {stage,v,meta,opts:{...meta.base,dnsFlags,...params},rows};
}
const runs=['06-16','19-release'].map(archive);
const cols=['source','mode','version','pcm_sha256','adpx_sha256','events','n_pre','n_attack','n_post',
    'pre_dbfs','attack_dbfs','post_dbfs','event_dbfs','peak_change','short_dbfs','long_dbfs','high_dbfs',
    'bass_dbfs','encode_ms','verify_ms','analysis_ms','verify'];
const keys=['pre_dbfs','attack_dbfs','post_dbfs','event_dbfs','peak_change','short_dbfs','long_dbfs','high_dbfs','bass_dbfs'];
function inspect({name,a,b,part,jobs}){
    const enc=runs.map(r=>worker(source(r.v)));
    const mono=Int16Array.from(a,(v,i)=>Math.round((v+b[i])/2));
    const db=x=>x===null?'':10*Math.log10(Math.max(1e-20,x/32768**2));
    const list=runs.map(r=>r.rows.filter(x=>x.source===name));
    for(let i=part;i<18;i+=jobs){
        const {mode}=list[0][i],channels=mode.endsWith('Mono')?1:2;
        const refs=channels===1?[mono]:[a,b];
        const hash=digest(Buffer.concat(refs.map(x=>Buffer.from(x.buffer,x.byteOffset,x.byteLength))));
        for(const [j,{opts,v}] of runs.entries()){
            const row=list[j][i];
            assert.equal(row.mode,mode);assert.equal(hash,row.pcm_sha256);
            if(j&&row.adpx_sha256===list[0][i].adpx_sha256)continue;
            const o={...opts,channels,arrL:refs[0],arrR:refs[1]||new Int16Array(0),
                count:a.length,bps:parseInt(mode,10),useMS:mode.endsWith('MS')};
            enc[j]({...o,count:44100});
            let t=performance.now();
            const d=enc[j](o),ms=performance.now()-t;
            t=performance.now();verify(o,d);
            const sha=digest(d.adpxFile);
            assert.equal(sha,row.adpx_sha256);
            const check=performance.now()-t;
            t=performance.now();
            const outputs=[d.fpgaL_raw,d.fpgaR_raw].slice(0,channels).map(x=>Int16Array.from(x,v=>v*32768));
            const metric=evaluate(refs,outputs,rate,null,pair),analysis=performance.now()-t;
            assert.equal(metric.events,+row.attacks);
            assert(metric.events>0&&metric.counts.every(n=>n>0));
            const values=[name,mode,v,hash,sha,metric.events,...metric.counts,...metric.mean.map(db),
                db(metric.weighted),metric.peakError,...metric.spectra.map(db),ms,check,analysis,'PASS'];
            parentPort.postMessage(values.map(x=>typeof x==='number'?+x.toFixed(7):x).join(','));
        }
    }
}
const metaInfo=()=>({rate,short:pair.short,long:pair.long,high:pair.high.hz,bass:pair.bass.hz,
    sources:runs.map(r=>({stage:r.stage,workerSHA256:r.meta.workerSHA256[r.v],csvSHA256:r.meta.csvSHA256})),
    code:['v31-probe','v31-attacks','v31-resolution'].map(name=>digest(file('tests/'+name+'.cjs')))});
function check(csv){
    const rows=parse(csv);
    assert.equal(rows.length,54);
    const output=[['source','mode',...keys.map(k=>'delta_'+k)].join(',')];
    const used=new Set();
    for(let i=0;i<36;i++){
        const [old,now]=runs.map(r=>r.rows[i]);
        const values=[old,now].map((r,j)=>{
            assert.equal(r.source,old.source);assert.equal(r.mode,old.mode);
            const row=rows.find(x=>x.source===r.source&&x.mode===r.mode&&x.adpx_sha256===r.adpx_sha256);
            assert(row);used.add(row);
            assert.equal(row.version,runs[r.adpx_sha256===old.adpx_sha256?0:j].v);
            assert.equal(row.pcm_sha256,r.pcm_sha256);assert.equal(row.events,r.attacks);
            assert.equal(row.verify,'PASS');
            for(const k of ['encode_ms','verify_ms','analysis_ms','n_pre','n_attack','n_post'])assert(+row[k]>0);
            for(const k of keys)assert(row[k]&&Number.isFinite(+row[k]));
            return row;
        });
        for(const k of ['n_pre','n_attack','n_post','events'])assert.equal(values[0][k],values[1][k]);
        output.push([old.source,old.mode,...keys.map(k=>(values[1][k]-values[0][k]).toFixed(7))].join(','));
    }
    assert.equal(used.size,54);
    return output.join('\n')+'\n';
}
async function main(){
    if(process.argv.includes('--check')){
        const csv=file(path+'.csv'),meta=JSON.parse(file(path+'.json'));
        assert.equal(meta.csvSHA256,digest(csv));
        assert.deepEqual(meta.analysis,metaInfo());
        assert.equal(file(path+'-deltas.csv'),check(csv));
        console.log('PASS 54 unique streams, 36 matches, reference-only event counts and windows');
        return;
    }
    const jobs=Number(process.env.ADPX_JOBS||6),rows=[];
    assert(Number.isInteger(jobs)&&jobs>=1&&jobs<=8);
    const {decode}=require('./all-modes.cjs');
    const browser=await require('playwright').chromium.launch({channel:'chrome',headless:true});
    const meta={analysis:metaInfo(),node:process.version,browser:browser.version(),jobs,
        timing:'warm 44100 frames, parallel single runs, analysis includes PCM conversion',imports:{}};
    try{
        const page=await browser.newPage();
        for(const name of Object.keys(runs[0].meta.sources)){
            const t=performance.now(),[a,b]=await decode(page,name+'.mp3');
            meta.imports[name]=performance.now()-t;
            await Promise.all(Array.from({length:jobs},(_,part)=>new Promise((resolve,reject)=>{
                const w=new Worker(__filename,{workerData:{name,a,b,part,jobs}});
                w.on('message',r=>rows.push(r));w.on('error',reject);
                w.on('exit',c=>c?reject(Error('worker '+c)):resolve());
            })));
            console.log(name,rows.length,'verified');
        }
    }finally{await browser.close()}
    const csv=[cols.join(','),...rows.sort()].join('\n')+'\n';
    const comparison=check(csv);
    fs.writeFileSync(path+'.csv',csv);
    fs.writeFileSync(path+'.json',JSON.stringify({...meta,csvSHA256:digest(csv)},null,2)+'\n');
    fs.writeFileSync(path+'-deltas.csv',comparison);
}
if(isMainThread)main().catch(e=>{console.error(e);process.exitCode=1});
else inspect(workerData);
