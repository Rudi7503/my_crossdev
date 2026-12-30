// Run from Projects/ADPCM_Decoder. Decode local controls, never export audio.
// node tests/v25-two.cjs stage [version] [full|probe|extra] [profile]
const fs=require('node:fs'),path=require('node:path'),assert=require('node:assert/strict');
const {chromium}=require('playwright');
const {verify}=require('./verify-adpx.cjs');
const {weighted}=require('./weighted24.cjs');
const [stage,version='25',scope='probe',profile='default']=process.argv.slice(2);
assert(stage&&/^[a-z0-9_-]+$/i.test(stage)&&['24','25'].includes(version));
assert(['probe','full','extra'].includes(scope));
assert(['default','snr','classic','music'].includes(profile));
const worker=fs.readFileSync('Encoder_V'+version+'.html','utf8').split('type="javascript/worker">')[1].split('</script>')[0];
let output;
const self={postMessage:d=>{if(d.type==='done')output=d}};
new Function('self',worker)(self);
const file='tests/2bit-v25-'+stage+'.csv';
const full=scope==='full', extra=scope==='extra';
const inputs=extra?['../../audiodecoder/build/apollo-cut.mp3','../../audiodecoder/build/audsong.mp3']:
    ['Kakao_bei_Lotte.mp3','Satt_und_stolz.mp3'];
const modes=['2Mono','2LR','2MS','32MS','42MS'];
const rows=['source,mode,start,frames,bytes,ms,realtime,snr_db,weighted_dbfs,nmr_db,worst1_db,psy_score,peak,pre_dbfs,attack_db,pre_rms,clips,verify'];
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
                    const channels=mode==='2Mono'?1:2;
                    const o={arrL:channels===1?mono:L,arrR:channels===2?R:new Int16Array(0),count:n,
                        channels,bps:parseInt(mode,10),useMS:mode.endsWith('MS'),sampleRate:44100,beam:12,
                        dnsFlags:0,weightPre:1,filterIndex:-1,refine:3,auto:false};
                    if(profile!=='default')o.twoBit=profile;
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
                        start?'':Math.sqrt(pre/64/channels),m.clipped,'PASS'].map(x=>typeof x==='number'?+x.toFixed(6):x).join(',');
                    rows.push(row);
                    if(full)console.log(row);
                    fs.writeFileSync(file,rows.join('\n')+'\n');
                }
            }
        }
        assert.equal(rows.length-1,extra||full?10:30);
        console.log(stage,rows.length-1,'PASS');
    }finally{await browser.close()}
}
main().catch(e=>{console.error(e);process.exitCode=1});
