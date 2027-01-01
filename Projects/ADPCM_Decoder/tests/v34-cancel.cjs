// Exercise cancellation and import replacement in the actual offline page.
const assert=require('node:assert/strict'),{chromium}=require('playwright');
const {pathToFileURL}=require('node:url');
function signal(n){
    const b=Buffer.alloc(44+4*n);
    b.write('RIFF');b.writeUInt32LE(b.length-8,4);b.write('WAVEfmt ',8);
    b.writeUInt32LE(16,16);b.writeUInt16LE(1,20);b.writeUInt16LE(2,22);
    b.writeUInt32LE(44100,24);b.writeUInt32LE(176400,28);b.writeUInt16LE(4,32);
    b.writeUInt16LE(16,34);b.write('data',36);b.writeUInt32LE(4*n,40);
    for(let i=0;i<2*n;i++)b.writeInt16LE(Math.round(18000*Math.sin(i*.27)),44+2*i);
    return {name:'probe'+n+'.wav',mimeType:'audio/wav',buffer:b};
}
(async()=>{
    const browser=await chromium.launch({channel:'chrome',headless:true});
    try{
        const page=await browser.newPage(),errors=[];
        page.on('pageerror',e=>errors.push(e.message));
        await page.goto(pathToFileURL(require('node:path').resolve('Encoder_V34.html')).href);
        await page.selectOption('#parallel','4');
        await page.selectOption('#backend','simd');
        await page.selectOption('#cfg-dns','4097');
        await page.selectOption('#cfg-bps','3');
        await page.check('#auto');
        const load=async()=>{await page.setInputFiles('#audio-upload',signal(65536));
            await page.waitForFunction(()=>!!activeWorker)};
        await load();
        await page.click('#cancel');
        assert.equal(await page.innerText('#report'),'Abgebrochen');
        await load();
        await page.setInputFiles('#audio-upload',signal(513));
        await page.waitForFunction(()=>!activeWorker&&encodeHistory.length===1);
        const row=await page.evaluate(()=>({n:encodeHistory[0].frames,ids:log.filter(r=>r.version).map(r=>r.job)}));
        assert.equal(row.n,513);assert.equal(row.ids.length,1);
        const job=row.ids[0];
        assert(job.id>=3&&job.workers===4&&job.copies===4&&job.tasks===21&&job.backend==='simd');
        assert.deepEqual(errors,[]);
        console.log('PASS cancellation, replacement, SIMD',job);
    }finally{await browser.close()}
})().catch(e=>{console.error(e);process.exitCode=1});
