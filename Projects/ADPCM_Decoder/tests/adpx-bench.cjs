// Run from Projects/ADPCM_Decoder. The sources are snapshotted once per run.
const assert=require('node:assert/strict'),fs=require('node:fs'),crypto=require('node:crypto');
const {isMainThread,Worker,workerData,parentPort}=require('node:worker_threads');

const {verify}=require('./verify-adpx.cjs'),{weighted}=require('./weighted24.cjs');
const digest=x=>crypto.createHash('sha256').update(x).digest('hex');
// Codes in archived CSVs are immutable. 30 = first V30 experiment,
// 30b = window search, 30c = diversity trial, 30r = published encoder.
// The sole difference between the trial and the final worker is the
// guard for neutral candidates. Avoid storing a second copy of the HTML.
function source(v=29){
    if(v==='30c'){
        const src=source('30r');
        const guard='const trial=encode({...data,bps,useMS,dnsFlags:shape,diversity:shape?data.diversity:0},';
        assert.equal(src.split(guard).length,2);
        return src.replace(guard,'const trial=encode({...data,bps,useMS,dnsFlags:shape},');
    }
    const name='Encoder_V'+(v==='30r'?30:v)+'.html';
    const candidate='experiments/'+name;
    return fs.readFileSync((v>=29||v==='30b')&&fs.existsSync(candidate)?candidate:name,'utf8')
        .replace(/\r/g,'').split('type="javascript/worker">')[1].split('</script>')[0];
}
function worker(script){
    let output;
    const self={postMessage(d){if(d.type==='done')output=d}};
    new Function('self',script)(self);
    return data=>{
        output=null;self.onmessage({data});
        assert(output,'no encoder output');
        return output;
    };
}
const base={sampleRate:44100,weightPre:1,filterIndex:-1,auto:false,adaptive:true,targeted:true,beam:12,refine:3};
const windowColumns='window_back,ends,no_gain,extended,extension_won,other_end,overlaps,refreshed,back16,back32,back64,back128,back256,verify_ms';
const isAdvanced=configs=>configs.some(([v])=>(v==='30c'||v==='30r'||v===31||v===32||v==='32b'));
const hasWindows=configs=>configs.some(([v])=>v==='30b'||(v==='30c'||v==='30r'||v===31||v===32||v==='32b'));
function columns(version){
    const {psyHeader}=require('./all-modes.cjs');
    const header='source,mode,start,frames,variant,requested,shape,bytes,ms,realtime,snr_db,segment_db,lp_snr_db,band_distance_db,peak,ms_clips,verify'+psyHeader+
    ',weighted_dbfs,fast_ms,polish_ms,fast_snr,fast_score,tested,proposed,accepted,feedback_checks,feedback_rejected,shape_rejected,adpx_sha256,pcm_sha256,rss_mib';
    return header+(version>=30?',max_joins,recovered,no_join,no_valid_join,whole_rejected':'');
}
function run({a,b,name,stage,configs,scripts,part,jobs,full,version,screen},write){
    const {modes,psychoFields}=require('./all-modes.cjs');
    const enc=configs.map(([v])=>worker(scripts[v]));
    const count=full?a.length:8192;
    const starts=full?[0]:[0,Math.floor((a.length-count)/3),Math.floor((a.length-count)*2/3)];
    for(const start of starts){
        const left=a.slice(start,start+count),right=b.slice(start,start+count);
        const mono=Int16Array.from(left,(v,i)=>Math.round((v+right[i])/2));
        for(let index=part;index<modes.length;index+=jobs){
            const [bps,type]=modes[index],channels=type==='Mono'?1:2;
            const o={...base,arrL:channels===1?mono:left,arrR:channels===2?right:new Int16Array(0),
                count,channels,bps,useMS:type==='MS'};
            const pcm=digest(Buffer.concat([o.arrL,o.arrR].map(x=>Buffer.from(x.buffer,x.byteOffset,x.byteLength))));
            const opts=configs.map(([,dnsFlags,extra])=>({...o,dnsFlags,...extra}));
            const times=enc.map(()=>[]),out=[];
            const warm=full||screen?1:index===0&&start===0?4:1;
            for(let w=0;w<warm;w++)enc.forEach((f,i)=>f({...opts[i],count:Math.min(count,44100)}));
            for(let j=0;j<(full||screen?1:4);j++)for(let k=0;k<enc.length;k++){
                const i=(j+k)%enc.length,t=performance.now();
                const d=enc[i](opts[i]),ms=performance.now()-t;
                times[i].push(ms);
                if(out[i])assert.deepEqual(d.adpxFile,out[i].adpxFile);
                out[i]=d;
            }
            if(['01-feedback2','02-inline','04-release'].includes(stage)&&bps>=4&&bps<=6)assert.deepEqual(out[0].adpxFile,out[1].adpxFile);
            if(version===30&&configs[0][0]===29){
                assert.deepEqual(out[0].adpxFile,out[1].adpxFile);
                for(const d of out.slice(1)){
                    const a=out[0].metrics.adaptive,b=d.metrics.adaptive;
                    assert.equal(a.snr,b.snr);assert.equal(a.score,b.score);
                }
            }
            if(stage==='02-search'){
                // Candidate 1 changes just the 3-bit forecast. Beam settings
                // affect the second pass only.
                if(bps!==3&&bps!==32&&bps!==53)assert.deepEqual(out[0].adpxFile,out[1].adpxFile);
                for(const d of out.slice(2)){
                    assert.equal(d.metrics.adaptive.snr,out[0].metrics.adaptive.snr);
                    assert.equal(d.metrics.adaptive.score,out[0].metrics.adaptive.score);
                }
            }
            if(version===32){
                for(const [i,d] of out.entries()){
                    const {metrics:m}=d,v=m.adaptive.wavelet;
                    assert.equal(m.model31.version,'ADPX-31.1');
                    if(!opts[i].wavelet||[4,5,6].includes(bps))assert(!v);
                    else{
                        assert.equal(v.filter,opts[i].wavelet);
                        assert.equal(v.noJoin+v.noValidJoin+v.proposed,v.tested);
                        assert.equal(v.accepted,v.reason==='accepted'?v.proposed:0);
                        if(d.shape)assert.equal(v.feedbackChecks,v.feedbackRejected+v.shapeRejected+v.proposed);
                        if(v.accepted)assert(v.after<v.before&&m.model31.score===v.after);
                    }
                    if(out.length>1){
                        const first=out[0].metrics;
                        if(!v?.accepted)assert.deepEqual(d.adpxFile,out[0].adpxFile);
                        else{
                            assert(m.snr>=first.snr&&m.clipped<=first.clipped&&m.maxErr<=first.maxErr);
                            assert(m.model31.score<first.model31.score&&m.psy.score<first.psy.score);
                        }
                    }
                }
            }else if(version===33){
                // Joint search may change every M/S depth. Mono and L/R must stay exact.
                if(!o.useMS)for(const d of out.slice(1))assert.deepEqual(d.adpxFile,out[0].adpxFile);
            }else if(version===31){
                assert.equal(out.length,2);
                for(const [i,d] of out.entries()){
                    if(configs[i][0]!==31)continue;
                    assert.equal(d.modelMode,opts[i].modelMode);
                    const w=d.results.filter(r=>r.winner);
                    assert.equal(w.length,1);assert(w[0].allowed);
                    assert.equal(w[0].model31.score,d.metrics.model31.score);
                    assert.equal(w[0].shape,d.shape);
                    const use31=d.modelMode==='select';
                    for(const r of d.results){
                        assert(Number.isFinite(r.model31.score));
                        assert.equal(r.model31.version,'ADPX-31.1');
                        assert.equal(r.selectionRating,use31?r.model31.score:r.rating);
                    }
                    const eligible=d.results.filter(r=>r.allowed);
                    assert(eligible.every(r=>!w[0].warning||r.warning));
                    assert(eligible.every(r=>r.warning!==w[0].warning||w[0].selectionRating<=r.selectionRating));
                }
                if(stage==='choice'){
                    const facts=d=>d.results.map(r=>[r.shape,r.allowed,r.warning,r.psy.score,r.model31.score]);
                    assert.deepEqual(facts(out[0]),facts(out[1]));
                    if(out[0].shape===out[1].shape)assert.deepEqual(out[0].adpxFile,out[1].adpxFile);
                }else assert.deepEqual(out[0].adpxFile,out[1].adpxFile);
            }else if(isAdvanced(configs)){
                if(stage==='10-states')assert.deepEqual(out[0].adpxFile,out[1].adpxFile);
                if([4,5,6].includes(bps))for(const d of out.slice(1))assert.deepEqual(d.adpxFile,out[0].adpxFile);
            }else if(hasWindows(configs)){
                for(const d of out.slice(1)){
                    const a=out[0].metrics.adaptive,b=d.metrics.adaptive;
                    assert.equal(a.snr,b.snr);assert.equal(a.score,b.score);
                }
                if(stage==='04-windows')assert.deepEqual(out[0].adpxFile,out[1].adpxFile);
            }
            const lines=out.map((d,i)=>{
                const checkStart=performance.now();
                verify(opts[i],d);
                const verifyMs=performance.now()-checkStart;
                assert.equal(d.adpxFile[9],bps);
                assert.equal(d.adpxFile[10],+o.useMS);
                const m=d.metrics,s=m.adaptive;
                assert(s&&Number.isFinite(m.psy.score));
                assert(m.snr>=s.snr&&m.psy.score<=s.score&&m.clipped<=s.clips);
                assert.equal(m.psy.repaired,s.accepted+(s.wavelet?.accepted||0));
                if(d.shape)assert.equal(s.feedbackChecks,s.feedbackRejected+s.shapeRejected+s.proposed);
                if(opts[i].dnsFlags<4096)assert.equal(d.shape,opts[i].dnsFlags);
                const t=times[i].sort((a,b)=>a-b),ms=t.length===1?t[0]:(t[1]+t[2])/2;
                if(configs[i][0]===30||configs[i][0]==='30b'||configs[i][0]==='30c'||configs[i][0]==='30r'){
                    assert.equal(s.maxJoins,opts[i].joins);
                    assert.equal(s.noJoin+s.noValidJoin+s.proposed,s.tested);
                    assert(s.recovered<=s.proposed);
                }
                const row=[name,bps+type,start,count,configs[i][0]+'-'+i,opts[i].dnsFlags,d.shape,d.adpxFile.length,
                    ms,count/44.1/ms,m.snr,m.segment,m.lpSNR,m.bandDistance,m.maxErr,m.clipped,'PASS',
                    ...psychoFields(m.psy),weighted(o,d),s.fastMs,s.polishMs,s.snr,s.score,s.tested,s.proposed,
                    s.accepted,s.feedbackChecks,s.feedbackRejected,s.shapeRejected,digest(d.adpxFile),pcm,
                    process.memoryUsage.rss()/1048576];
                if(version>=30)row.push(s.maxJoins??1,s.recovered??0,s.noJoin??'',s.noValidJoin??'',s.proposed-s.accepted);
                if(hasWindows(configs)){
                    const dist=[16,32,64,128,256].map(n=>s.distances?.[n]||0);
                    if(s.windowBack){
                        assert.equal(dist.reduce((x,y)=>x+y),s.tested);
                        assert(s.noGain<=s.noJoin&&s.extensionWon<=s.extended&&s.otherEnd<=s.proposed);
                        assert(s.overlaps<=s.proposed);
                    }
                    row.push(s.windowBack||0,s.windowEnds||1,s.noGain??'',s.extended||0,s.extensionWon||0,
                        s.otherEnd||0,s.overlaps||0,s.refreshed||0,...dist,verifyMs);
                }
                if(isAdvanced(configs)){
                    const depths=[2,4,6,8,12,16,32].map(h=>s.depths?.[h]||0);
                    row.push(s.diversity||0,s.duplicates||0,s.grouped||0,+!!s.variableDepth,...depths);
                }
                if(version>=31){
                    const v=m.model31;
                    row.push(d.modelMode??'off',v?.score??'',v?.ms??'',d.results.length,d.results.filter(r=>r.allowed).length,
                        v?.parts.tone.points??'',v?.parts.attack?.points??'',v?.parts.space?.points??'');
                }
                if(version===32){
                    const v=s.wavelet;
                    row.push(v?.filter??'off',v?.reason??'off',v?.analysisMs??0,v?.ms??0,v?.tested??0,
                        v?.proposed??0,v?.accepted??0,v?.restored?1:0,v?.reanalyzed??0,v?.before??'',v?.after??'',
                        m.model31.attack.spectra[3]??'',m.model31.attack.mean[0]??'');
                }
                return row.map(v=>typeof v==='number'?+v.toFixed(7):v).join(',');
            });
            write({index:starts.indexOf(start)*modes.length+index,lines});
        }
    }
}
async function main(version,variants,screens=[],prepare=null){
    const {decode}=require('./all-modes.cjs');
    const stage=process.argv[2]||Object.keys(variants)[0],configs=variants[stage];
    assert(Object.hasOwn(variants,stage),'Unknown stage');
    const header=columns(version)+(hasWindows(configs)?','+windowColumns:'')+
        (isAdvanced(configs)?',diversity,duplicates,grouped,variable_depth,d2,d4,d6,d8,d12,d16,d32':'')+
        (version>=31?',model_mode,score31,winner_model_ms,candidates,eligible,tone_points,attack_points,space_points':'')+
        (version===32?',wave_filter,wave_reason,wave_analysis_ms,wave_ms,wave_tested,wave_proposed,wave_accepted,wave_restored,wave_reanalyzed,wave_before,wave_after,bass_energy,pre_energy':'');
    const full=stage.endsWith('-full'),jobs=full?Number(process.env.ADPX_JOBS||4):1;
    assert(Number.isInteger(jobs)&&jobs>=1&&jobs<=8);
    const scripts=Object.fromEntries(configs.map(([v])=>[v,source(v)]));
    if(prepare)prepare(scripts,stage);
    const browser=await require('playwright').chromium.launch({channel:'chrome',headless:true});
    const rows=[],log='tests/v'+version+'-'+stage,details={stage,base,configs,jobs,seed:null,
        node:process.version,browser:browser.version(),platform:process.platform,backend:'JavaScript',
        workerSHA256:Object.fromEntries(Object.entries(scripts).map(([v,s])=>[v,digest(s)])),
        configSHA256:digest(JSON.stringify([base,configs])),timing:full?'warm 44100 frames, single run':screens.includes(stage)?'screen, warm 1x, single run':'warm 4x first, 1x each, median 4 rotated',
        memory:'process RSS after verification, shared across parallel jobs',sources:{}};
    try{
        const page=await browser.newPage();
        for(const name of ['Kakao_bei_Lotte','Satt_und_stolz']){
            const started=performance.now();
            const [a,b]=await decode(page,name+'.mp3');
            const importMs=performance.now()-started;
            details.sources[name]={frames:a.length,importMs,mp3SHA256:digest(fs.readFileSync(name+'.mp3'))};
            const offset=rows.length;
            function receive({index,lines}){rows[offset+index]=lines}
            const args={a,b,name,stage,configs,scripts,jobs,full,version,screen:screens.includes(stage)};
            if(jobs===1)run({...args,part:0},receive);
            else await Promise.all(Array.from({length:jobs},(_,part)=>new Promise((resolve,reject)=>{
                const w=new Worker(__filename,{workerData:{...args,part}});
                w.on('message',receive);w.on('error',reject);w.on('exit',c=>c?reject(Error('worker '+c)):resolve());
            })));
            console.log(name,stage,rows.flat().length,'verified');
        }
        const data=rows.flat();
        assert.equal(data.length,36*(full?1:3)*configs.length);
        const csv=[header,...data].join('\n')+'\n';
        fs.writeFileSync(log+'.csv',csv);
        fs.writeFileSync(log+'.json',JSON.stringify({...details,rows:data.length,csvSHA256:digest(csv)},null,2)+'\n');
    }finally{await browser.close()}
}
module.exports={worker,source,digest,base,main};
if(!isMainThread&&require.main===module)run(workerData,r=>parentPort.postMessage(r));
