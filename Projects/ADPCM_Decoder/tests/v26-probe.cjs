// Run from Projects/ADPCM_Decoder. Decode local controls, never export audio.
// node tests/v26-probe.cjs STAGE [25|26] [three|two|mixed] [probe|extra|full] [music|snr|classic]
// For the fixed V25 two-bit length experiment set ADPX_WINDOW, ADPX_REACH, ADPX_WIDTH.
const fs=require('node:fs'),path=require('node:path'),assert=require('node:assert/strict');
const {chromium}=require('playwright');
const {verify}=require('./verify-adpx.cjs');
const {weighted}=require('./weighted24.cjs');
const [stage,version='26',group='three',scope='probe',profile='music']=process.argv.slice(2);
assert(stage&&/^[a-z0-9_-]+$/i.test(stage)&&['25','26'].includes(version));
assert(['probe','full','extra'].includes(scope));
assert(['music','snr','classic'].includes(profile));
let worker=fs.readFileSync('Encoder_V'+version+'.html','utf8').split('type="javascript/worker">')[1].split('</script>')[0];
const window=Number(process.env.ADPX_WINDOW||256),reach=Number(process.env.ADPX_REACH||24);
const beam=Number(process.env.ADPX_WIDTH||12);
const twoDepth=Number(process.env.ADPX_DEPTH||2);
assert(twoDepth===2||twoDepth===4&&version==='26');
assert([256,512,1024,4096].includes(window)&&[24,48,96].includes(reach)&&[12,24,32].includes(beam));
assert(['three','two','mixed'].includes(group));
if(window!==256||reach!==24){
    // Isolate both changes in the old worker. The 256-frame refinement grid,
    // start state and packing are independent of the trellis commit window.
    assert(version==='25'&&group==='two');
    for(const [a,b] of [
        ['horizon=256','horizon='+window],
        ['[3,5,8,12,16,24]',JSON.stringify([3,5,8,12,16,24,32,40,48,64,80,96].filter(d=>d<=reach))],
        ['89*25','89*'+(reach+1)],['k*25+j','k*'+(reach+1)+'+j'],
        ['ix*25+h','ix*'+(reach+1)+'+h'],['j<=24','j<='+reach]
    ]){
        assert(worker.includes(a),a);
        worker=worker.replace(a,b);
    }
}
let output;
const self={postMessage:d=>{if(d.type==='done')output=d}};
new Function('self',worker)(self);
const file='tests/v26-'+stage+'.csv';
const full=scope==='full', extra=scope==='extra';
const inputs=extra?['../../audiodecoder/build/apollo-cut.mp3','../../audiodecoder/build/audsong.mp3']:
    ['Kakao_bei_Lotte.mp3','Satt_und_stolz.mp3'];
const modes=group==='three'?['3Mono','3LR','3MS']:group==='two'?['2Mono','2LR','2MS']:['32MS','53MS'];
const rows=['source,mode,start,frames,bytes,ms,realtime,snr_db,weighted_dbfs,nmr_db,worst1_db,psy_score,peak,pre_dbfs,attack_db,pre_rms,clips,verify,lp_snr_db,beam,window,reach,profile,version,two_depth'];
const {decode}=require('./all-modes.cjs');
async function main(){
    const browser=await chromium.launch({channel:'chrome',headless:true});
    try{
        const page=await browser.newPage();
        for(const input of inputs){
            const [a,b]=await decode(page,input);
            const starts=full?[0]:extra?[Math.floor((a.length-44100)/3)]:
                [0,Math.round((input.includes('Satt')?7.63:8.1)*44100),Math.floor((a.length-8192)/3)];
            for(const start of starts){
                const n=full?a.length:extra?44100:8192;
                const L=a.subarray(start,start+n),R=b.subarray(start,start+n);
                const mono=Int16Array.from(L,(x,i)=>Math.round((x+R[i])/2));
                assert.equal(L.length,n);
                for(const mode of modes){
                    const channels=mode.endsWith('Mono')?1:2;
                    const o={arrL:channels===1?mono:L,arrR:channels===2?R:new Int16Array(0),count:n,
                        channels,bps:parseInt(mode,10),useMS:mode.endsWith('MS'),sampleRate:44100,beam,
                        dnsFlags:0,weightPre:1,filterIndex:-1,refine:3,auto:false};
                    o.threeBit=profile;o.twoDepth=twoDepth;
                    self.onmessage({data:{...o,count:Math.min(n,full?44100:4096)}});
                    const times=[];
                    for(let j=0;j<(full?1:3);j++){
                        const t=performance.now();self.onmessage({data:o});times.push(performance.now()-t);
                    }
                    const d=output, ms=times.sort((a,b)=>a-b)[times.length>>1];
                    assert.equal(d.adpxFile[9],o.bps);
                    assert.equal(d.adpxFile[10],+o.useMS);
                    verify(o,d);
                    const m=d.metrics,p=m.psy;
                    let pre=0;
                    if(!start)for(let i=2196;i<2260;i++){
                        pre+=(o.arrL[i]-32768*d.fpgaL_raw[i])**2;
                        if(channels===2)pre+=(R[i]-32768*d.fpgaR_raw[i])**2;
                    }
                    const row=[path.basename(input,'.mp3'),mode,start,n,d.adpxFile.length,ms,n/(44.1*ms),
                        m.snr,weighted(o,d),p.nmr,p.tail,p.score,m.maxErr,p.onset.preDbfs??'',p.onset.attackDb??'',
                        start?'':Math.sqrt(pre/64/channels),m.clipped,'PASS',m.lpSNR,beam,window,reach,profile,version,twoDepth].map(x=>typeof x==='number'?+x.toFixed(6):x).join(',');
                    rows.push(row);
                    if(full)console.log(row);
                    fs.writeFileSync(file,rows.join('\n')+'\n');
                }
            }
        }
        assert.equal(rows.length-1,modes.length*(extra||full?2:6));
        console.log(stage,rows.length-1,'PASS');
    }finally{await browser.close()}
}
main().catch(e=>{console.error(e);process.exitCode=1});
