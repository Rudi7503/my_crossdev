// Run from Projects/ADPCM_Decoder. Exercises the actual browser worker and
// ABX controls with a short local diagnostic, without exporting any audio.
const {chromium}=require('playwright');
const assert=require('node:assert/strict');
const path=require('node:path');
const {pathToFileURL}=require('node:url');
const {verify}=require('./verify-adpx.cjs');

function diagnostic(){
    const n=8192,buffer=Buffer.alloc(44+4*n);
    buffer.write('RIFF');buffer.writeUInt32LE(buffer.length-8,4);
    buffer.write('WAVEfmt ',8);buffer.writeUInt32LE(16,16);
    buffer.writeUInt16LE(1,20);buffer.writeUInt16LE(2,22);
    buffer.writeUInt32LE(44100,24);buffer.writeUInt32LE(176400,28);
    buffer.writeUInt16LE(4,32);buffer.writeUInt16LE(16,34);
    buffer.write('data',36);buffer.writeUInt32LE(4*n,40);
    for(let i=768;i<n;i++){
        const amp=i<4096?26000:310;
        buffer.writeInt16LE(Math.round(amp*Math.cos(.00012*i*i)),44+4*i);
        buffer.writeInt16LE(Math.round(amp*Math.cos(.00012*i*i+.11)),46+4*i);
    }
    return {name:'probe.wav',mimeType:'audio/wav',buffer};
}
async function main(){
    const browser=await chromium.launch({channel:'chrome',headless:true});
    try{
        const page=await browser.newPage(), errors=[];
        page.on('pageerror',err=>errors.push(err.message));
        page.setDefaultTimeout(120000);
        await page.goto(pathToFileURL(path.resolve('Encoder_V24.html')).href);
        await page.selectOption('#cfg-bps','6');
        await page.setInputFiles('#audio-upload',process.argv[2]||diagnostic());
        async function read(count){
            await page.waitForFunction(count=>encodeHistory.length===count&&!activeWorker,count);
            const row=await page.evaluate(()=>{
                const h=encodeHistory[0];
                const pcm=a=>Array.from(a,x=>Math.max(-32768,Math.min(32767,Math.round(x*32768))));
                return {bps:h.bps,channels,arrL:pcm(originalL),arrR:pcm(originalR),sampleRate,count:h.frames,
                    adpxFile:Array.from(h.adpxFile),fpgaL_raw:Array.from(h.lRaw),fpgaR_raw:Array.from(h.rRaw),
                    name:h.name,shape:h.actualShape,refine:h.refine,candidates:h.candidates,ms:h.ms,snr:h.metrics.snr};
            });
            row.adpxFile=Uint8Array.from(row.adpxFile);
            verify(row,row);
            console.log(row.name,row.shape,row.candidates.length,row.count,row.ms.toFixed(2)+' ms',row.snr.toFixed(3)+' dB');
            return row;
        }
        const neutral=await read(1);
        assert.equal(await page.locator('#psy-bands span').count(),32);
        assert(await page.isVisible('#psy'));
        assert(await page.isChecked('#targeted'));
        await page.click('#jump');
        assert(await page.isVisible('#abx'));
        assert.equal(neutral.channels,2);
        assert.equal(neutral.refine,3);
        assert.equal(neutral.shape,0);
        await page.selectOption('#cfg-dns','2048');
        assert.equal((await read(2)).shape,2048);
        assert(await page.isDisabled('#cfg-refine'));
        await page.selectOption('#cfg-dns','4096');
        const auto=await read(3);
        assert.equal(auto.candidates.length,4);
        assert(auto.candidates.some(r=>r.shape===auto.shape&&r.allowed));
        assert.match(await page.innerText('#report'),/Maskierungsfehler/);
        await page.selectOption('#cfg-bps','4');
        await page.check('#auto');
        const ranked=await read(4);
        assert.equal(ranked.candidates.length,12);
        assert(ranked.candidates.every(r=>Number.isFinite(r.masked)));
        await page.getByText('ABX Quelle',{exact:true}).first().click();
        await page.evaluate(()=>{
            guess(1);
            if(blind.answers.length)throw Error('Missing X guard');
            for(let i=0;i<12;i++){
                listen(3);guess(blind.x);
                if(i<11&&el('verdict').textContent.includes('A ='))throw Error('Early reveal');
            }
        });
        assert.match(await page.innerText('#verdict'),/12 von 12 richtig/);
        await page.click('#blind');
        await page.evaluate(()=>{listen(3);guess(blind.x)});
        assert.match(await page.innerText('#verdict'),/1 von 1 richtig/);
        await page.click('#preference');
        assert.equal(await page.locator('.abx-only:visible').count(),0);
        await page.getByText('A näher',{exact:true}).click();
        assert.match(await page.innerText('#verdict'),/zuerst/);
        await page.evaluate(()=>{listen(0);listen(1);listen(2)});
        await page.getByText('Kein Unterschied',{exact:true}).click();
        assert.match(await page.innerText('#verdict'),/A = #/);
        const download=page.waitForEvent('download');
        await page.getByText('Messprotokoll als JSON').click();
        const json=await download;
        assert.equal(json.suggestedFilename(),'ADPX-V24.json');
        const log=JSON.parse(require('node:fs').readFileSync(await json.path(),'utf8'));
        assert.equal(log.filter(r=>r.version===24).length,4);
        assert.equal(log.filter(r=>r.test==='ABX').length,2);
        assert.equal(log.filter(r=>r.test==='AB').length,1);
        assert(log[0].metrics.psy.bands.length===32);
        assert(Number.isFinite(log[0].metrics.psy.score));
        assert.deepEqual(errors,[]);
        console.log('PASS browser controls, bitstreams, ABX logic and JSON');
    }finally{await browser.close()}
}
main().catch(e=>{console.error(e);process.exitCode=1});
