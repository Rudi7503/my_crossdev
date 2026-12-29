// All 18 ADPX modes on complete stereo MP3s. No audio written to disk.
// From Projects/ADPCM_Decoder: node tests/all-modes.cjs 21 [file.mp3 ...]
const fs=require('node:fs'),path=require('node:path'),assert=require('node:assert/strict');
const {chromium}=require('playwright');
const {verify}=require('./verify-adpx.cjs');
const [version='21',...files]=process.argv.slice(2);
if(!files.length) files.push('Kakao_bei_Lotte.mp3','Satt_und_stolz.mp3');
const worker=fs.readFileSync('Encoder_V'+version+'.html','utf8').split('type="javascript/worker">')[1].split('</script>')[0];
let output;
const self={postMessage:d=>{if(d.type==='done') output=d}};
new Function('self',worker)(self);
const modes=[];
for(const b of [2,3,4,5,6]) for(const type of ['Mono','LR','MS']) modes.push([b,type]);
for(const b of [32,42,53]) modes.push([b,'MS']);
const log='tests/all-modes-v'+version+'.csv';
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
async function main(){
    const browser=await chromium.launch({channel:'chrome',headless:true});
    try{
        const page=await browser.newPage();
        let rows=['source,mode,channels,frames,bytes,ms,realtime,snr_db,segment_db,lp_snr_db,band_distance_db,peak,ms_clips,verify'];
        for(const file of files){
            const [L,R]=await decode(page,file);
            const mono=Int16Array.from(L,(x,i)=>Math.round((x+R[i])/2));
            const count=L.length;
            for(const [bps,type] of modes){
                const channels=type==='Mono'?1:2;
                const o={arrL:channels===1?mono:L,arrR:channels===1?new Int16Array(0):R,count,channels,
                    sampleRate:44100,bps,useMS:type==='MS',dnsFlags:0,weightPre:1,filterIndex:-1,beam:8,auto:false};
                self.onmessage({data:{...o,count:Math.min(count,44100)}});
                output=null;
                const t=performance.now();
                self.onmessage({data:o});
                const ms=performance.now()-t,d=output;
                assert.equal(d.adpxFile[9],bps);
                assert.equal(d.adpxFile[10],+o.useMS);
                verify(o,d);
                const m=d.metrics;
                const row=[path.basename(file,'.mp3'),bps+type,channels,count,d.adpxFile.length,ms,count/44.1/ms,
                    m.snr,m.segment,m.lpSNR,m.bandDistance,m.maxErr,m.clipped,'PASS']
                    .map(v=>typeof v==='number'&&!Number.isInteger(v)?v.toFixed(3):v).join(',');
                rows.push(row);
                fs.writeFileSync(log,rows.join('\n')+'\n');
                console.log(row);
            }
        }
        assert.equal(rows.length-1,18*files.length);
    }finally{await browser.close()}
}
main().catch(e=>{console.error(e);process.exitCode=1});
