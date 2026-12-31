// E23/E24 screening. Keep files in memory. All post-codec scores use the
// unmodified source PCM. Original control settings match the V32 screen.
const fs=require('node:fs'),assert=require('node:assert/strict');
const {isMainThread,Worker,workerData,parentPort}=require('node:worker_threads');
const {source,worker,digest,base}=require('./adpx-bench.cjs');
const {verify}=require('./verify-adpx.cjs'),{weighted}=require('./weighted24.cjs');
const {createPreparation}=require('./v32b-signal.cjs');
const script=source(32);
const {transform,model31,perceptual}=new Function('self',script+'\nreturn {transform,model31,perceptual}')({});
const api=createPreparation(transform),rate=44100;
const params={...base,feedbackLookahead:true,mix:.5,joins:4,windowBack:16,windowEnds:4,
    extendWindow:true,diversity:2,variableDepth:true,dnsFlags:2,modelMode:'report'};
const file=p=>fs.readFileSync(p,'utf8').replace(/\r/g,'');
const sha=x=>digest(Buffer.concat(x.map(a=>Buffer.from(a.buffer,a.byteOffset,a.byteLength))));
const line=a=>a.map(v=>typeof v==='number'?+v.toFixed(8):v??'').join(',');
const parse=csv=>{
    const [head,...lines]=csv.trim().split('\n'),cols=head.split(',');
    return lines.map(l=>{
        const values=l.split(',');assert.equal(values.length,cols.length);
        return Object.fromEntries(cols.map((k,i)=>[k,values[i]]));
    });
};
function score(o,refs,marks,y,d){
    const raw=d||{fpgaL_raw:Float32Array.from(y[0],x=>x/32768),fpgaR_raw:o.channels===1?new Float32Array(0):Float32Array.from(y[1],x=>x/32768)};
    const legacy=perceptual(raw,o).metrics,v=model31.measure(o,raw,legacy);
    const local=api.local(refs,y,marks,rate);
    return [10*Math.log10((v.spec.signal+1)/(v.spec.error+1)),weighted(o,raw),legacy.score,v.score,
        v.parts.tone.points,v.spec.frequency,v.attack.spectra[2],legacy.onset.preDbfs,legacy.tail,
        local.height,local.energy,local.shift,local.moved,local.pre];
}
const keys=['snr','weighted','legacy','score','tone','frequency','high','pre_dbfs','tail',
    'peak_height_error','peak_energy_db','peak_shift','moved','peak_pre_mse'];
const columns=['source','mode','segment','start','trial','events','changes','clips_input','clips_decoded','max_error',
    'transitions','schedule','prepare_ms','encode_ms','fast_ms','polish_ms','rss_mib','verify_ms','pcm_sha256','adpx_sha256','bytes',...keys.map(k=>'input_'+k),...keys,'verify'];
function inspect({stage,name,a,b,part,jobs}){
    const enc=worker(script),{modes}=require('./all-modes.cjs');
    const n=stage==='full'?a.length:8192;
    let hotspot=0,largest=-1;
    for(let i=0;i<a.length;i++){
        const v=Math.max(Math.abs(a[i]),Math.abs(b[i]));
        if(v>largest){largest=v;hotspot=i}
    }
    const hot=Math.max(0,Math.min(a.length-n,hotspot-n/2));
    const segments=stage==='full'?[0]:stage==='steps'||stage==='peaks'?[0,449621,899242,hot]:[0,449621,899242];
    for(const [j,start] of segments.entries()){
        const l=a.slice(start,start+n),r=b.slice(start,start+n),mono=Int16Array.from(l,(x,i)=>Math.round((x+r[i])/2));
        for(let i=part;i<modes.length;i+=jobs){
            const [bps,type]=modes[i],refs=type==='Mono'?[mono]:[l,r],marks=api.events(refs),hash=sha(refs);
            const o={...params,count:n,channels:refs.length,arrL:refs[0],arrR:refs[1]||new Int16Array(0),bps,useMS:type==='MS'};
            const variants=stage==='full'?['original','careful','trim','spread',...(bps===2?[14]:[])]:stage==='steps'?['no-forecast','original']:stage==='peaks'?['trim','spread']:
                [...api.options(bps,rate),'auto','careful'];
            enc({...o,count:Math.min(44100,n)});
            const results=[];
            const tested=new Map();
            for(const trial of variants){
                const t=performance.now();
                const prep=stage==='steps'||trial==='original'?{output:refs,changes:0,clips:0}:
                    ['trim','spread'].includes(trial)?api.peaks(refs,trial):
                    api.bandwidth(refs,bps,rate,trial);
                const prepMs=performance.now()-t;
                const actual={...o,arrL:prep.output[0],arrR:prep.output[1]||o.arrR,variableDepth:trial!=='no-forecast'};
                const t1=performance.now(),d=enc(actual),encodeMs=performance.now()-t1;
                const t2=performance.now();verify(o,d);
                const verifyMs=performance.now()-t2;
                assert.equal(sha(refs),hash);
                const out=[d.fpgaL_raw,d.fpgaR_raw].slice(0,refs.length).map(x=>Int16Array.from(x,v=>v*32768));
                const packed=digest(d.adpxFile);
                if(!prep.changes&&![2,3,32,42,53].includes(bps)&&tested.size&&stage==='steps')
                    assert.equal(packed,tested.get('no-forecast'));
                let peak=0;
                for(let c=0;c<refs.length;c++)for(let k=0;k<n;k++)peak=Math.max(peak,Math.abs(out[c][k]-refs[c][k]));
                tested.set(trial,packed);
                const fields=score(o,refs,marks,out,d);
                const hist=Object.entries(prep.histogram||{}).map(([k,v])=>k+'='+v).join('|');
                const {fastMs,polishMs}=d.metrics.adaptive;
                if(!prep.changes)assert.equal(fields[3],d.metrics.model31.score);
                results.push(line([name,bps+type,j,start,trial,marks.length,prep.changes,prep.clips,d.metrics.clipped,peak,
                    prep.transitions||0,hist,prepMs,encodeMs,fastMs,polishMs,process.memoryUsage().rss/1048576,verifyMs,hash,packed,d.adpxFile.length,...score(o,refs,marks,prep.output),...fields,'PASS']));
            }
            parentPort.postMessage({i:j*18+i,results});
        }
    }
}
const key=r=>r.source+'/'+r.mode+'/'+r.segment;
function validate(stage,csv){
    const rows=parse(csv);
    const full=stage==='full';
    const before=full?rows:stage==='steps'?rows:parse(file('tests/v32b-steps.csv'));
    const control=new Map(before.filter(r=>r.trial==='original').map(r=>[key(r),r]));
    assert.equal(control.size,full?36:144);assert.equal(new Set(rows.map(r=>r.mode)).size,18);
    const screen=full?parse(file('tests/v32-off-full.csv')):parse(file('tests/v32-screen.csv')).filter(r=>r.variant==='32-1');
    assert.equal(screen.length,full?36:108);
    for(const b of screen){
        const c=control.get([b.source,b.mode,[0,449621,899242].indexOf(+b.start)].join('/'));
        assert.equal(c.pcm_sha256,b.pcm_sha256);assert.equal(c.adpx_sha256,b.adpx_sha256);
    }
    const expected=full?150:stage==='steps'||stage==='peaks'?288:606;
    assert.equal(rows.length,expected);
    assert.equal(new Set(rows.map(r=>key(r)+'/'+r.trial)).size,expected);
    for(const r of rows){
        const original=control.get(key(r));
        for(const k of ['pcm_sha256','events','start','bytes'])assert.equal(r[k],original[k]);
        assert.equal(r.verify,'PASS');assert(+r.encode_ms>0&&+r.verify_ms>0);
        if(stage==='grid')assert(['auto','careful'].includes(r.trial)||api.options(parseInt(r.mode,10),rate).includes(+r.trial));
        if(full)assert(['original','careful','trim','spread'].includes(r.trial)||(r.trial==='14'&&parseInt(r.mode,10)===2));
        if(r.trial!=='no-forecast'&&!+r.changes)assert.equal(r.adpx_sha256,original.adpx_sha256);
        for(const k of ['weighted','snr','legacy','score','tone','input_snr','input_weighted','input_score'])
            assert(r[k]&&Number.isFinite(+r[k]));
        if(+r.events)for(const k of keys.slice(-5))assert(r[k]!==''&&Number.isFinite(+r[k]));
    }
    console.log('PASS',stage,rows.length,'rows, all 18 modes, aligned controls');
}
async function main(){
    const stage=process.argv[2];assert(['steps','peaks','grid','full'].includes(stage));
    const prefix='tests/v32b-'+stage;
    const dependencies=[digest(script),...[__filename,'tests/v32b-signal.cjs','tests/weighted24.cjs','tests/verify-adpx.cjs'].map(p=>digest(file(p)))];
    if(process.argv.includes('--check')){
        const csv=file(prefix+'.csv'),m=JSON.parse(file(prefix+'.json'));
        assert.equal(digest(csv),m.csvSHA256);assert.deepEqual(dependencies,m.dependencies);
        assert.deepEqual(params,m.params);validate(stage,csv);return;
    }
    const jobs=Number(process.env.ADPX_JOBS||5);
    assert(Number.isInteger(jobs)&&jobs>=1&&jobs<=8);
    const browser=await require('playwright').chromium.launch({channel:'chrome',headless:true});
    const {decode}=require('./all-modes.cjs'),rows=[],sources={};
    try{
        const page=await browser.newPage();
        for(const name of ['Kakao_bei_Lotte','Satt_und_stolz']){
            const t=performance.now(),[a,b]=await decode(page,name+'.mp3');
            sources[name]={importMs:performance.now()-t,frames:a.length,mp3SHA256:digest(fs.readFileSync(name+'.mp3'))};
            const data=[];
            await Promise.all(Array.from({length:jobs},(_,part)=>new Promise((resolve,reject)=>{
                const w=new Worker(__filename,{workerData:{stage,name,a,b,part,jobs}});
                w.on('message',m=>{
                    data[m.i]=m.results;
                    if(stage==='full')console.log(name,m.i,m.results.length);
                });w.on('error',reject);w.on('exit',c=>c?reject(Error('worker '+c)):resolve());
            })));
            rows.push(...data.flat());console.log(stage,name,rows.length,'verified');
        }
    }finally{await browser.close()}
    const csv=[line(columns),...rows].join('\n')+'\n';
    validate(stage,csv);
    fs.writeFileSync(prefix+'.csv',csv);
    fs.writeFileSync(prefix+'.json',JSON.stringify({stage,dependencies,params,sources,node:process.version,browser:browser.version(),
        rows:rows.length,jobs,timing:'parallel, one warmup per mode and excerpt, single pass, analysis separate',csvSHA256:digest(csv)},null,2)+'\n');
}
if(isMainThread)main().catch(e=>{console.error(e);process.exitCode=1});
else inspect(workerData);
