// Run from Projects/ADPCM_Decoder. Chrome decodes only local inputs.
// node tests/mp3-bench.cjs [stage] [version] [beam] [auto] [bits] [seconds]
const fs=require('node:fs'),path=require('node:path'),assert=require('node:assert/strict');
const {chromium}=require('playwright');
const [stage,version='21',beam='8',auto='0',bits='4',seconds='1']=process.argv.slice(2);
const source=fs.readFileSync('Encoder_V'+version+'.html','utf8');
const worker=source.split('type="javascript/worker">')[1].split('</script>')[0];
let output;
const self={postMessage:d=>{if(d.type==='done')output=d}};
new Function('self',worker)(self);
const folder=process.env.MP3_DIR||'../../audiodecoder/build';
const names=(process.env.MP3_FILES||'audsong,apollo-cut,audtest,audvbr,audmono,audpulse,audzero').split(',');
async function main(){
    const browser=await chromium.launch({channel:'chrome',headless:true});
    const rows=[];
    try{
        const page=await browser.newPage();
        for(const name of names){
            const data=fs.readFileSync(path.join(folder,name+'.mp3')).toString('base64');
            const clip=await page.evaluate(async({data,seconds})=>{
                const audio=new OfflineAudioContext(2,1,44100);
                const buf=await audio.decodeAudioData(Uint8Array.from(atob(data),c=>c.charCodeAt(0)).buffer);
                const count=Math.min(buf.length,Math.round(seconds*44100));
                const start=Math.floor((buf.length-count)/3);
                const channel=c=>Array.from(buf.getChannelData(c).subarray(start,start+count),
                    v=>Math.max(-32768,Math.min(32767,Math.round(v*32768))));
                return {count,start,channels:buf.numberOfChannels,l:channel(0),r:buf.numberOfChannels===2?channel(1):[]};
            },{data,seconds:+seconds});
            const {count,start,channels}=clip;
            const o={arrL:Int16Array.from(clip.l),arrR:Int16Array.from(clip.r),count,channels,
                sampleRate:44100,bps:+bits,useMS:false,dnsFlags:0,weightPre:1,filterIndex:-1,
                beam:+beam,auto:!!+auto};
            const times=[];
            for(let i=0;i<4;i++){
                const t=performance.now();
                self.onmessage({data:o});
                if(i)times.push(performance.now()-t);
            }
            const ms=times.sort((a,b)=>a-b)[1],d=output;
            verify(o,d);
            const m=d.metrics;
            const row=[stage||'check',name,start,count,channels,bits,beam,auto,d.adpxFile[9]+(channels===1?'M':d.adpxFile[10]?'MS':'LR'),
                ms,count/44.1/ms,m.snr,m.segment,m.lpSNR,m.bandDistance,m.maxErr,d.adpxFile.length]
                .map(v=>typeof v==='number'&&!Number.isInteger(v)?v.toFixed(3):v).join(',');
            console.log(row);rows.push(row);
        }
    }finally{await browser.close()}
    if(stage){
        const file='tests/encoder-mp3.csv';
        if(!fs.existsSync(file))fs.writeFileSync(file,'stage,source,start,frames,ch,bits,beam,auto,mode,ms,realtime,snr_db,segment_db,lp_snr_db,band_distance_db,peak,bytes\n');
        fs.appendFileSync(file,rows.join('\n')+'\n');
    }
}
const {verify}=require('./verify-adpx.cjs');
main().catch(e=>{console.error(e);process.exitCode=1});
