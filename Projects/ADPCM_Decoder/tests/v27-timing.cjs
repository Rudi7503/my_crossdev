// Compare the standard search, fast pass and fast pass + targeted repair.
// Run after the full batch to avoid measuring competing workers.
const fs=require('node:fs'),assert=require('node:assert/strict');
const {chromium}=require('playwright');
const {verify}=require('./verify-adpx.cjs');
const {decode,modes}=require('./all-modes.cjs');
const {weighted}=require('./weighted24.cjs');
function worker(version){
    const src=fs.readFileSync('Encoder_V'+version+'.html','utf8').split('type="javascript/worker">')[1].split('</script>')[0];
    let result;
    const self={postMessage(d){if(d.type==='done')result=d}};
    new Function('self',src)(self);
    return data=>{
        result=null;
        self.onmessage({data});
        return result;
    };
}
async function main(){
    const version=Number(process.argv[2]||27);
    assert([27,28].includes(version));
    const fixed=worker(version-1),adaptive=worker(version), shape=version===28?Number(process.argv[3]||2048):0;
    if(version===28)assert([2,2048].includes(shape));
    const rows=['source,mode,start,frames,variant,ms,realtime,bytes,snr_db,weighted_dbfs,nmr_db,psy_score,peak,clips,tested,accepted,verify'+(shape?',shape':'')];
    const browser=await chromium.launch({channel:'chrome',headless:true});
    try{
        const page=await browser.newPage(),count=8192;
        for(const name of ['Kakao_bei_Lotte','Satt_und_stolz']){
            const [a,b]=await decode(page,name+'.mp3');
            const start=Math.floor((a.length-count)/3);
            const left=a.slice(start,start+count),right=b.slice(start,start+count);
            const mono=Int16Array.from(left,(v,i)=>Math.round((v+right[i])/2));
            for(const [bps,type] of modes){
                const channels=type==='Mono'?1:2;
                const o={arrL:channels===1?mono:left,arrR:channels===2?right:new Int16Array(0),count,channels,
                    sampleRate:44100,bps,useMS:type==='MS',dnsFlags:shape,weightPre:1,filterIndex:-1,
                    beam:12,refine:3,auto:false,targeted:true};
                const variants=[
                    ['V'+(version-1),()=>fixed(o)],
                    ['fast',()=>adaptive({...o,adaptive:true,targeted:false})],
                    ['adaptive',()=>adaptive({...o,adaptive:true})]
                ];
                const times=[[],[],[]],out=[];
                // Prime the two worker functions before the very first case.
                // Additional warmups reduce startup bias for the first mono row.
                for(let i=0;i<(rows.length===1?6:1);i++)for(const [,run] of variants)run();
                // Each variant gets each position once.
                for(let j=0;j<3;j++)for(let k=0;k<3;k++){
                    const i=(j+k)%3;
                    const t=performance.now();
                    out[i]=variants[i][1]();
                    times[i].push(performance.now()-t);
                }
                assert.equal(out[1].metrics.snr,out[2].metrics.adaptive.snr);
                for(let i=0;i<3;i++){
                    const d=out[i],m=d.metrics;
                    verify(o,d);
                    assert.equal(d.shape,shape);
                    assert.equal(d.adpxFile.length,out[0].adpxFile.length);
                    const ms=times[i].sort((a,b)=>a-b)[1];
                    const data=[name,bps+type,start,count,variants[i][0],ms,count/44.1/ms,d.adpxFile.length,
                        m.snr,weighted(o,d),m.psy.nmr,m.psy.score,m.maxErr,m.clipped,
                        m.adaptive?.tested||0,m.adaptive?.accepted||0,'PASS',...(shape?[shape]:[])];
                    rows.push(data.map(x=>typeof x==='number'?+x.toFixed(6):x).join(','));
                }
            }
            console.log(name,'PASS',modes.length,'formats × 3 searches');
        }
        assert.equal(rows.length,109);
        fs.writeFileSync('tests/v'+version+(shape===2?'-feedback2':'')+'-timing.csv',rows.join('\n')+'\n');
    }finally{await browser.close()}
}
module.exports={worker};
if(require.main===module)main().catch(e=>{console.error(e);process.exitCode=1});
