// All 18 ADPX modes on complete stereo MP3s. No audio written to disk.
// From Projects/ADPCM_Decoder: node tests/all-modes.cjs 24 [file.mp3 ...]
const fs=require('node:fs'),path=require('node:path'),assert=require('node:assert/strict');
const {chromium}=require('playwright');
const {verify}=require('./verify-adpx.cjs');
const {weighted}=require('./weighted24.cjs');
const modes=[];
for(const b of [2,3,4,5,6]) for(const type of ['Mono','LR','MS']) modes.push([b,type]);
for(const b of [32,42,53]) modes.push([b,'MS']);
async function decode(page,file){
    const data=fs.readFileSync(file).toString('base64');
    const pcm=await page.evaluate(async data=>{
        const audio=new OfflineAudioContext(2,1,44100);
        const buf=await audio.decodeAudioData(Uint8Array.from(atob(data),c=>c.charCodeAt(0)).buffer);
        if(buf.numberOfChannels!==2)throw Error('Stereo MP3 required');
        function channel(c){
            const samples=Int16Array.from(buf.getChannelData(c),x=>Math.max(-32768,Math.min(32767,Math.round(x*32768))));
            const bytes=new Uint8Array(samples.buffer);
            let text='';
            for(let i=0;i<bytes.length;i+=32768) text+=String.fromCharCode(...bytes.subarray(i,i+32768));
            return btoa(text);
        }
        return [channel(0),channel(1)];
    },data);
    return pcm.map(base64=>{
        const b=Buffer.from(base64,'base64');
        return new Int16Array(b.buffer,b.byteOffset,b.byteLength/2);
    });
}
function psychoFields(p){
    return [p.nmr,p.tail,p.disturbed,p.at,p.ehs,p.onset.count,p.onset.preDbfs??'',p.onset.attackDb??'',
        p.spatial?.icld??'',p.spatial?.icpd??'',p.spatial?.icc??'',p.masked,p.score??'',p.repaired??0];
}
const psyHeader=',nmr_db,worst1_db,disturbed_pct,worst_at_s,ehs_pct,attacks,pre_dbfs,attack_db,icld_db,icpd_deg,icc,mask32,psy_score,repaired';
async function main(){
    const [version='24',...files]=process.argv.slice(2);
    if(!files.length) files.push('Kakao_bei_Lotte.mp3','Satt_und_stolz.mp3');
    const worker=fs.readFileSync('Encoder_V'+version+'.html','utf8').split('type="javascript/worker">')[1].split('</script>')[0];
    let output;
    const self={postMessage:d=>{if(d.type==='done') output=d}};
    new Function('self',worker)(self);
    // Set ADPX_STAGE for one-second measurements (median of 3) in a separate CSV.
    // ADPX_PROBE=1 selects two 8192-frame excerpts from each default recording.
    const stage=process.env.ADPX_STAGE,adaptive=process.env.ADPX_ADAPTIVE==='1';
    if(adaptive)assert(stage&&['27','28'].includes(version));
    const probe=process.env.ADPX_PROBE==='1', shape=Number(process.env.ADPX_SHAPE||0);
    const refine=Number(process.env.ADPX_REFINE??3);
    if(probe||shape||refine!==3) assert(stage,'Separate log required');
    assert([0,1,3,5].includes(refine));
    assert([0,1,2,512,1024,2048,4096].includes(shape));
    if(stage&&(!/^[a-z0-9_-]+$/i.test(stage)||/^v[0-9]+$/i.test(stage)))throw Error('Invalid stage');
    // Short comparisons can override the width without changing the full-run defaults.
    const beam=stage&&process.env.ADPX_BEAM?Number(process.env.ADPX_BEAM):(+version>=22?12:8);
    assert([4,8,12,16,32,64].includes(beam));
    const log='tests/all-modes-'+(stage||'v'+version)+'.csv';
    const browser=await chromium.launch({channel:'chrome',headless:true});
    try{
        const page=await browser.newPage();
        let rows=['source,mode,channels,frames,bytes,ms,realtime,snr_db,segment_db,lp_snr_db,band_distance_db,peak,ms_clips,verify'+(probe?',start,shape,actual_shape,pre_rms,masked,refined':'')+(+version>=24?psyHeader+',weighted_dbfs':'')+(adaptive?',tested,proposed,accepted,fast_snr,fast_score,fast_ms,polish_ms':'')];
        for(const file of files){
            const [left,right]=await decode(page,file);
            for(const offset of (probe?[0,Math.round((file.includes('Satt')?7.63:8.1)*44100)]:[0])){
                let L=left, R=right;
                if(probe){
                    L=left.slice(offset,offset+8192); R=right.slice(offset,offset+8192);
                    assert.equal(L.length,8192);
                }else if(stage){
                    // Same one-second slice for every candidate, including V21.
                    assert(L.length>=44100,'Short source for one-second stage');
                    const start=Math.floor((L.length-44100)/3);
                    L=L.slice(start,start+44100); R=R.slice(start,start+44100);
                }
                const mono=Int16Array.from(L,(x,i)=>Math.round((x+R[i])/2));
                const count=L.length;
                for(const [bps,type] of modes){
                    const channels=type==='Mono'?1:2;
                    const o={arrL:channels===1?mono:L,arrR:channels===1?new Int16Array(0):R,count,channels,
                        sampleRate:44100,bps,useMS:type==='MS',dnsFlags:shape,refine,weightPre:1,filterIndex:-1,beam,auto:false,adaptive};
                    self.onmessage({data:{...o,count:Math.min(count,stage?8192:44100)}});
                    output=null;
                    const times=[];
                    for(let j=0;j<(stage?3:1);j++){
                        const t=performance.now();
                        self.onmessage({data:o});
                        times.push(performance.now()-t);
                    }
                    const ms=times.sort((a,b)=>a-b)[times.length>>1],d=output;
                    assert.equal(d.adpxFile[9],bps);
                    assert.equal(d.adpxFile[10],+o.useMS);
                    verify(o,d);
                    const m=d.metrics;
                    if(shape===4096){
                        assert.equal(d.results.length,4);
                        const winner=d.results.find(r=>r.shape===d.shape);
                        assert(winner.allowed && Number.isFinite(m.masked));
                        assert(m.snr>=d.results[0].snr-1);
                        assert(m.clipped<=d.results[0].clipped);
                    }
                    let pre=0;
                    if(probe&&!offset) for(let i=2196;i<2260;i++){
                        pre+=(d.fpgaL_raw[i]*32768-o.arrL[i])**2;
                        if(channels===2)pre+=(d.fpgaR_raw[i]*32768-o.arrR[i])**2;
                    }
                    const row=[path.basename(file,'.mp3'),bps+type,channels,count,d.adpxFile.length,ms,count/44.1/ms,
                        m.snr,m.segment,m.lpSNR,m.bandDistance,m.maxErr,m.clipped,'PASS',...(probe?[offset,shape,d.shape??shape,offset?'':Math.sqrt(pre/(64*channels)),m.masked??'',m.refined??0]:[]),...(+version>=24?[...psychoFields(m.psy),weighted(o,d)]:[]),...(adaptive?[m.adaptive.tested,m.adaptive.proposed,m.adaptive.accepted,m.adaptive.snr,m.adaptive.score,m.adaptive.fastMs,m.adaptive.polishMs]:[])]
                        .map(v=>typeof v==='number'&&!Number.isInteger(v)?v.toFixed(3):v).join(',');
                    rows.push(row);
                    fs.writeFileSync(log,rows.join('\n')+'\n');
                    console.log(row);
                }
            }
        }
        assert.equal(rows.length-1,18*files.length*(probe?2:1));
    }finally{await browser.close()}
}
module.exports={decode,modes,psychoFields,psyHeader};
if(require.main===module)main().catch(e=>{console.error(e);process.exitCode=1});
