// E25 screening. All variants retain the exact integer L+R sum.
const fs=require('node:fs'),assert=require('node:assert/strict');
const {source,worker,digest,base}=require('./adpx-bench.cjs'),{verify}=require('./verify-adpx.cjs');
const {weighted}=require('./weighted24.cjs'),{params}=require('./v33-pairs.cjs');
const {modes,decode}=require('./all-modes.cjs');
const script=source('32b'),run=worker(script);
const {rescore,decoded,preparation}=new Function('self',script+'\nreturn {rescore,decoded,preparation}')({});
const rate=44100,n=8192,hop=512;
function prepare(l,r,method){
    if(method==='original')return [l,r];
    const a=l.slice(),b=r.slice(),side=Int16Array.from(l,(x,i)=>Math.trunc((x-r[i])/2));
    // A centred 161-tap low-pass isolates the upper side band by subtraction.
    const low=method==='treble'?preparation.bandwidth([side],2,rate,8).output[0]:null;
    const gain=[];
    for(let i=0;i<=l.length;i+=hop){
        let mid=0,diff=0;
        for(let j=Math.max(0,i-hop);j<Math.min(l.length,i+hop);j++){
            mid+=(l[j]+r[j])**2;diff+=(l[j]-r[j])**2;
        }
        // Energy ratio is only a masking proxy. Protect wide/opposed channels.
        const ratio=diff/(mid+1);
        gain.push(method==='masked'?.04*Math.max(0,1-ratio/.016):.08*Math.max(0,1-ratio/.5));
    }
    // Forward/backward one-pole smoothing for a zero-phase bass estimate.
    let bass;
    if(method==='bass'){
        bass=Float64Array.from(side);
        const k=1-Math.exp(-2*Math.PI*180/rate);
        for(let i=1;i<bass.length;i++)bass[i]=bass[i-1]+k*(bass[i]-bass[i-1]);
        for(let i=bass.length-2;i>=0;i--)bass[i]=bass[i+1]+k*(bass[i]-bass[i+1]);
    }
    for(let i=0;i<l.length;i++){
        const j=Math.floor(i/hop),w=.5-.5*Math.cos(Math.PI*(i%hop)/hop);
        const s=bass?bass[i]:low?side[i]-low[i]:side[i];
        const d=Math.round(s*(gain[j]+w*(gain[j+1]-gain[j])));
        if(l[i]-d>=-32768&&l[i]-d<=32767&&r[i]+d>=-32768&&r[i]+d<=32767){
            a[i]-=d;b[i]+=d;
        }
        assert.equal(a[i]+b[i],l[i]+r[i]);
    }
    return [a,b];
}
const rows=['source,start,mode,trial,prepare_ms,encode_ms,verify_ms,snr,weighted,score,clips,icld,icpd,icc,mono_mse,side_mse,source_side,input_side,output_side,bytes,adpx_sha256,verify'];
async function main(){
    const browser=await require('playwright').chromium.launch({channel:'chrome',headless:true});
    try{
        const page=await browser.newPage();
        for(const name of ['Kakao_bei_Lotte','Satt_und_stolz']){
            const [a,b]=await decode(page,name+'.mp3');
            for(const start of [0,449621,899242]){
                const l=a.slice(start,start+n),r=b.slice(start,start+n);
                for(const [bps,type] of modes){
                    if(type==='Mono')continue;
                    const o={...base,...params,bps,count:n,arrL:l,arrR:r,channels:2,useMS:type==='MS',dnsFlags:2};
                    run(o);
                    for(const trial of ['original','bass','masked','treble']){
                        const t=performance.now(),[arrL,arrR]=prepare(l,r,trial),t1=performance.now();
                        const d=run({...o,arrL,arrR}),t2=performance.now();
                        verify(o,d);
                        const t3=performance.now(),out=decoded(d,[l,r]),m=d.metrics;
                        rescore(d,o,[l,r],out);
                        const p=m.psy.spatial;
                        let mono=0,side=0,src=0,input=0,output=0;
                        for(let i=0;i<n;i++){
                            const x=out[0][i],y=out[1][i];
                            mono+=(x+y-l[i]-r[i])**2;side+=(x-y-l[i]+r[i])**2;
                            src+=(l[i]-r[i])**2;input+=(arrL[i]-arrR[i])**2;output+=(x-y)**2;
                        }
                        rows.push([name,start,bps+type,trial,t1-t,t2-t1,t3-t2,m.snr,weighted(o,d),m.model31.score,
                            m.clipped,p.icld,p.icpd,p.icc,...[mono,side,src,input,output].map(x=>x/(4*n)),
                            d.adpxFile.length,digest(d.adpxFile),'PASS'].map(x=>typeof x==='number'?+x.toFixed(7):x).join(','));
                    }
                }
            }
            console.log(name,rows.length-1);
        }
    }finally{await browser.close()}
    const csv=rows.join('\n')+'\n';
    fs.writeFileSync('tests/v33-side.csv',csv);
    fs.writeFileSync('tests/v33-side.json',JSON.stringify({params,shape:2,n,rate,node:process.version,browser:browser.version(),
        worker:digest(script),test:digest(fs.readFileSync(__filename,'utf8').replace(/\r/g,'')),
        timing:'single warmed screening, fixed order, separate preparation and verification',csvSHA256:digest(csv)},null,2)+'\n');
}
main().catch(e=>{console.error(e);process.exitCode=1});
