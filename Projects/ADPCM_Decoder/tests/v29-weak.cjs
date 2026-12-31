// Diagnostic for the cases where no active profile was safe. This dedicated
// test copy adds a 0.125 term to the music search, using a third (zero) tap
// to preserve the error history. This profile is not offered in the encoder.
const fs=require('node:fs'),assert=require('node:assert/strict');
const {weighted}=require('./weighted24.cjs');
const {source,digest,worker,base}=require('./adpx-bench.cjs');
const {verify}=require('./verify-adpx.cjs');
function testScript(){
    return source()
        .replace('music && !mode','music && (!mode||mode===128)')
        .replace('if(tilt && opt.seed){','if(tilt && opt.seed && !mode){')
        .replace('from[0].e=opt.seed.e;', 'if(mode===128)from[0].e3=opt.seed.past[2];from[0].e=opt.seed.e;')
        .replace('3:[-.11]', '128:[0],3:[-.11]')
        .replace('if(![0,1,2,','if(![128,0,1,2,')
        .replace('mode===1?.45:', 'mode===128?.125:mode===1?.45:')
        .replace('return mode===2048||mode===256?', 'return mode===128?0:mode===2048||mode===256?');
}
module.exports={testScript};
async function probe(){
    const {decode,modes}=require('./all-modes.cjs');
    const {chromium}=require('playwright');
    const script=testScript(),enc=worker(script);
    const {assessShape}=new Function('self',script+'\nreturn {assessShape}')({});
    const cases=fs.readFileSync('tests/v29-auto.csv','utf8').trim().split(/\r?\n/).filter(v=>v.endsWith('REJECTED')).map(l=>l.split(',').slice(0,2).join('/'));
    const rows=['source,mode,start,frames,previously_rejected,setting,ms,snr_db,weighted_dbfs,psy_score,peak,allowed,reasons,adpx_sha256,verify'];
    const browser=await chromium.launch({channel:'chrome',headless:true});
    try{
        const page=await browser.newPage();
        for(const name of ['Kakao_bei_Lotte','Satt_und_stolz']){
            const [a,b]=await decode(page,name+'.mp3'),start=449621,count=8192,arrL=a.slice(start,start+count),arrR=b.slice(start,start+count);
            const mono=Int16Array.from(arrL,(v,i)=>Math.round((v+arrR[i])/2));
            for(const [bps,type] of modes){
                const rejected=cases.includes(name+'/'+bps+type);
                const ch=type==='Mono'?1:2;
                const o={...base,channels:ch,arrL:ch===1?mono:arrL,arrR,count,bps,useMS:type==='MS',feedbackLookahead:true};
                const neutral=enc({...o,dnsFlags:0}),n=neutral.results[0];verify(o,neutral);
                const shape=128;
                for(const beam of [6,12,24]){
                    const t=performance.now();
                    const d=enc({...o,dnsFlags:shape,beam,adaptive:beam===6}),ms=performance.now()-t;
                    verify(o,d);assert.equal(d.shape,shape);
                    const x=d.results[0],r=assessShape(x,n,8192,false);
                    rows.push([name,bps+type,start,count,+rejected,beam===6?'adaptive':beam,ms,x.snr,weighted(o,d),x.psy.score,x.maxErr,
                        +r.allowed,r.reasons.join('|'),digest(d.adpxFile),'PASS'].map(x=>typeof x==='number'?+x.toFixed(7):x).join(','));
                }
            }
        }
        assert.equal(rows.length,109);
        const csv=rows.join('\n')+'\n';
        fs.writeFileSync('tests/v29-weak.csv',csv);
        fs.writeFileSync('tests/v29-weak.json',JSON.stringify({rows:108,workerSHA256:digest(script),csvSHA256:digest(csv),
            browser:browser.version(),timing:'diagnostic, single run',feedback:.125},null,2)+'\n');
        console.log('PASS 108 diagnostic probes');
    }finally{await browser.close()}
}
if(require.main===module)probe().catch(e=>{console.error(e);process.exitCode=1});
