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
    const tag=process.env.ADPX_VERSION||'24',pool=tag==='34',prep=pool||tag==='32b',wave=prep||tag==='32',model=wave||tag==='31',latest=model||tag==='30',windows=latest||tag==='30b';
    const version=pool?34:prep?32:model?Number(tag):windows||tag==='30a'?30:Number(tag);
    assert([24,25,26,27,28,29,30,31,32,34].includes(version));
    const browser=await chromium.launch({channel:'chrome',headless:true});
    try{
        const page=await browser.newPage(), errors=[];
        page.on('pageerror',err=>errors.push(err.message));
        page.setDefaultTimeout(120000);
        const filename='Encoder_V'+tag+'.html';
        const candidate=path.resolve('experiments','Encoder_V'+(tag==='30a'?'30':tag)+'.html');
        await page.goto(pathToFileURL(!latest&&version>=29&&require('node:fs').existsSync(candidate)?candidate:path.resolve(filename)).href);
        await page.selectOption('#cfg-bps','6');
        await page.setInputFiles('#audio-upload',process.argv[2]||diagnostic());
        async function read(count){
            await page.waitForFunction(count=>encodeHistory.length===count&&!activeWorker,count);
            const row=await page.evaluate(()=>{
                const h=encodeHistory[0];
                const pcm=a=>Array.from(a,x=>Math.max(-32768,Math.min(32767,Math.round(x*32768))));
                return {bps:h.bps,channels,arrL:pcm(originalL),arrR:pcm(originalR),sampleRate,count:h.frames,
                    adpxFile:Array.from(h.adpxFile),fpgaL_raw:Array.from(h.lRaw),fpgaR_raw:Array.from(h.rRaw),
                    name:h.name,predicted:h.predicted,mix:h.mix,pass:h.metrics.adaptive,adaptive:h.adaptive,targeted:h.targeted,twoBit:h.twoBit,threeBit:h.threeBit,twoDepth:h.twoDepth,shape:h.actualShape,refine:h.refine,candidates:h.candidates,ms:h.ms,snr:h.metrics.snr};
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
        if(prep){
            assert(await page.isDisabled('#cfg-bandwidth'));
            assert.equal(await page.inputValue('#cfg-peaks'),'');
        }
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
        if(version>=25){
            assert(await page.isDisabled('#cfg-two'));
            await page.uncheck('#auto');
            await page.selectOption('#cfg-dns','0');
            await page.selectOption('#cfg-bps','2');
            assert(await page.isEnabled('#cfg-two'));
            const music=await read(5);
            assert.equal(music.twoBit,'music');
            if(prep){
                assert.equal(await page.inputValue('#cfg-bandwidth'),'');
                await page.selectOption('#cfg-bandwidth','14');
                const fixed=await read(5);
                assert.match(await page.innerText('#report'),/Vorverarbeitung · .*14 kHz/);
                if(!fixed.candidates.some(r=>r.method&&r.winner))assert.deepEqual(fixed.adpxFile,music.adpxFile);
                await page.selectOption('#cfg-bandwidth','');
                assert.deepEqual((await read(5)).adpxFile,music.adpxFile);
            }
            assert.match(music.name,/Klang/);
            if(version>=26){
                assert(await page.isDisabled('#cfg-three'));
                assert.equal(music.twoDepth,2);
                await page.selectOption('#cfg-depth','4');
                const extended=await read(5);
                assert.equal(extended.twoDepth,4);
                assert.match(extended.name,/4 Schritte/);
            }
            for(const profile of ['snr','classic']){
                await page.selectOption('#cfg-two',profile);
                const row=await read(5);
                assert.equal(row.twoBit,profile);
                assert.notDeepEqual(row.adpxFile,music.adpxFile);
            }
            if(version>=26)assert(await page.isDisabled('#cfg-depth'));
            await page.selectOption('#cfg-bps','3');
            if(version>=26){
                assert(await page.isEnabled('#cfg-three'));
                const music3=await read(5);
                assert.equal(music3.threeBit,'music');
                assert.equal(music3.twoDepth,null);
                for(const profile of ['snr','classic']){
                    await page.selectOption('#cfg-three',profile);
                    const row=await read(5);
                    assert.equal(row.threeBit,profile);
                    assert.notDeepEqual(row.adpxFile,music3.adpxFile);
                }
                await page.selectOption('#cfg-three','music');
            }
            assert(await page.isDisabled('#cfg-two'));
            await page.check('#auto');
            assert(await page.isEnabled('#cfg-two'));
            await page.uncheck('#auto');
            await page.selectOption('#cfg-bps','32');
            assert(await page.isEnabled('#cfg-two'));
            await page.selectOption('#cfg-two','music');
            await page.selectOption('#cfg-dns','1');
            const side=await read(5);
            assert.match(side.name,/3\/2 Bit M\/S .*ohne Zusatzgewichtung/);
            assert.equal(side.twoBit,'music');
            if(version>=26){
                assert.equal(side.threeBit,'music');
                assert.equal(side.twoDepth,version>=28?4:null);
                assert.equal(await page.isDisabled('#cfg-depth'),version<28);
                await page.selectOption('#cfg-bps','53');
                assert(await page.isDisabled('#cfg-two'));
                assert(await page.isEnabled('#cfg-three'));
                assert.equal((await read(5)).threeBit,'music');
            }
        }
        if(version>=27){
            await page.selectOption('#cfg-lookahead','adaptive');
            if(version===27){
                assert.match(await page.innerText('#adaptive-hint'),/pausiert/);
                assert.equal((await read(5)).adaptive,false);
            }else{
                for(const shape of [1,2,512,1024,2048,4096]){
                    if(shape!==1)await page.selectOption('#cfg-dns',String(shape));
                    const row=await read(5);
                    assert(row.adaptive && row.targeted && row.pass.tested>0);
                    assert.equal(row.pass.shape,row.shape);
                    if(shape!==4096){
                        assert.equal(row.shape,shape);
                        assert.match(await page.innerText('#report'),/wegen Filterzustand/);
                    }else assert.equal(row.candidates.length,4);
                    assert(row.candidates.every(c=>c.adaptive.tested>0&&c.adaptive.shape===c.shape));
                }
                await page.selectOption('#cfg-bps','4');
                await page.check('#auto');
                const both=await read(5);
                assert.equal(both.candidates.length,12);
                assert(both.candidates.every(c=>c.adaptive.tested>0));
                await page.uncheck('#auto');
                await page.selectOption('#cfg-bps','53');
                await page.selectOption('#cfg-dns','1024');
                if(version>=29){
                    assert(await page.isEnabled('#predict-feedback'));
                    await page.check('#predict-feedback');
                    if(version>=30){
                        assert(await page.isVisible('#join-row'));
                        await page.selectOption('#cfg-joins','4');
                    }
                    if(windows){
                        assert(await page.isVisible('#window-row'));
                        assert.equal(await page.inputValue('#cfg-window'),'0');
                        const control=await read(5);
                        await page.selectOption('#cfg-window','16');
                        const short=await read(5);
                        assert.equal(short.pass.windowBack,16);
                        assert.equal(short.pass.distances[16],short.pass.tested);
                        assert.match(short.name,/Fenster −16/);
                        await page.selectOption('#cfg-window','0');
                        assert.deepEqual((await read(5)).adpxFile,control.adpxFile);
                        if(latest){
                            assert(await page.isVisible('#adaptive-search'));
                            assert(await page.isEnabled('#cfg-variable'));
                            await page.check('#cfg-diverse');
                            await page.check('#cfg-variable');
                            const advanced=await read(5);
                            assert.equal(advanced.pass.diversity,2);
                            assert(advanced.pass.variableDepth);
                            assert(advanced.pass.depths[2]>0);
                            assert.match(advanced.name,/Pfadvielfalt.*variable Tiefe/);
                            if(prep){
                                await page.selectOption('#cfg-bandwidth','careful');
                                await page.selectOption('#cfg-peaks','both');
                                const test=await read(5);
                                assert.equal(test.shape,advanced.shape);
                                assert.equal(test.candidates.filter(r=>r.winner).length,1);
                                assert.match(await page.innerText('#report'),/adaptive Bandbreite.*Spitzen abgesenkt.*Spitzen verteilt/);
                                if(!test.candidates.some(r=>r.winner&&r.method))assert.deepEqual(test.adpxFile,advanced.adpxFile);
                                await page.selectOption('#cfg-peaks','');
                                await page.selectOption('#cfg-bandwidth','');
                                assert.deepEqual((await read(5)).adpxFile,advanced.adpxFile);
                            }
                            if(wave){
                                assert.equal(await page.inputValue('#cfg-wavelet'),'');
                                for(const id of ['coif1','db1']){
                                    await page.selectOption('#cfg-wavelet',id);
                                    const searched=await read(5);
                                    assert.equal(searched.pass.wavelet.filter,id);
                                    assert(searched.pass.wavelet.tested>0);
                                    assert.match(await page.innerText('#report'),/Wavelet ·/);
                                    if(!searched.pass.wavelet.accepted)assert.deepEqual(searched.adpxFile,advanced.adpxFile);
                                }
                                await page.selectOption('#cfg-wavelet','');
                                assert.deepEqual((await read(5)).adpxFile,advanced.adpxFile);
                            }
                            await page.uncheck('#cfg-variable');
                            await page.uncheck('#cfg-diverse');
                            assert.deepEqual((await read(5)).adpxFile,control.adpxFile);
                            await page.check('#cfg-diverse');
                            await page.check('#cfg-variable');
                        }
                        await page.selectOption('#cfg-window','auto');
                        assert(await page.isVisible('#window-hint'));
                    }
                    for(const shape of [256,3,4,6,8,4097,8192]){
                        await page.selectOption('#cfg-dns',String(shape));
                        if(shape===256){
                            await page.selectOption('#cfg-mix','0.25');
                            assert(await page.isVisible('#mix-row'));
                        }
                        const r=await read(5);
                        assert(r.adaptive&&r.candidates.filter(c=>c.winner).length===1);
                        if(version>=30&&r.shape){
                            assert.equal(r.pass.maxJoins,4);
                            if(windows){
                                assert.equal(r.pass.windowBack,'auto');assert.equal(r.pass.windowEnds,4);
                                assert.equal(Object.values(r.pass.distances).reduce((a,b)=>a+b),r.pass.tested);
                            }
                            assert.equal(r.pass.tested,r.pass.noJoin+r.pass.noValidJoin+r.pass.proposed);
                        }
                        if(shape<4096){
                            assert.equal(r.shape,shape);
                            assert(r.predicted);
                        }else{
                            assert.equal(r.candidates.length,7);
                            assert(r.candidates.every(c=>Array.isArray(c.reasons)&&c.timeMs>0));
                            if(shape===8192)assert(r.shape>0&&r.predicted);
                        }
                        if(shape===256)assert.equal(r.mix,.25);
                    }
                    await page.selectOption('#cfg-bps','4');
                    await page.check('#auto');
                    const active=await read(5);
                    assert.equal(active.candidates.length,21);
                    if(latest){
                        assert(active.candidates.every(c=>c.adaptive.diversity===(c.shape?2:0)));
                        assert(active.candidates.every(c=>c.adaptive.variableDepth));
                    }
                    if(model){
                        assert.equal(await page.inputValue('#cfg-model'),'report');
                        assert.match(await page.innerText('#psy-values'),/ADPX-31.1/);
                        assert(active.candidates.every(c=>c.model31.version==='ADPX-31.1'&&c.selectionRating===c.rating));
                        await page.selectOption('#cfg-model','select');
                        const chosen=await read(5);
                        assert(chosen.shape>0&&chosen.candidates.length===21);
                        assert(chosen.candidates.every(c=>c.model31.score===c.selectionRating));
                        const order=chosen.candidates.filter(c=>c.allowed)
                            .sort((a,b)=>a.warning-b.warning||a.selectionRating-b.selectionRating);
                        assert(order[0].winner);
                        assert.match(chosen.name,/V31-Auswahl/);
                        await page.selectOption('#cfg-model','off');
                        const legacy=await read(5);
                        assert(legacy.candidates.every(c=>!c.model31));
                        if(wave)assert(await page.isDisabled('#cfg-wavelet'));
                        if(prep){
                            assert(await page.isDisabled('#cfg-bandwidth'));
                            assert(await page.isDisabled('#cfg-peaks'));
                        }
                        assert.deepEqual(legacy.adpxFile,active.adpxFile);
                        assert.doesNotMatch(await page.innerText('#psy-values'),/ADPX-31.1/);
                        await page.selectOption('#cfg-model','report');
                    }
                    assert(active.shape>0&&active.candidates.every(c=>c.shape||!c.allowed));
                    await page.uncheck('#auto');
                    await page.selectOption('#cfg-bps','53');
                    await page.uncheck('#predict-feedback');
                    if(latest)assert(await page.isDisabled('#cfg-variable'));
                    await page.selectOption('#cfg-dns','1024');
                    assert(await page.isHidden('#mix-row'));
                }
                await page.selectOption('#cfg-filter','0');
                await page.selectOption('#cfg-weight','0.7');
                const post=await read(5);
                assert.equal(post.adaptive,false);
                if(latest)assert(await page.isHidden('#adaptive-search'));
                assert.equal(post.shape,1024);
                assert.match(await page.innerText('#adaptive-hint'),/pausiert/);
                await page.selectOption('#cfg-weight','1.0');
                assert((await read(5)).adaptive);
                await page.selectOption('#cfg-filter','-1');
            }
            await page.selectOption('#cfg-dns','0');
            const final=await read(5);
            assert(final.adaptive && final.targeted && final.pass.tested>0);
            assert.deepEqual(final.pass.widths,[6,6]);
            assert(await page.isHidden('#cfg-refine'));
            assert.match(await page.innerText('#report'),/Nachsuche .*übernommen/);
            await page.uncheck('#targeted');
            const fast=await read(5);
            assert(fast.adaptive&&!fast.targeted);
            assert.equal(fast.snr,final.pass.snr);
            assert.equal(fast.pass.tested,0);
            await page.selectOption('#cfg-bps','6');
            await page.check('#targeted');
            assert.deepEqual((await read(5)).pass.widths,[8,8]);
            await page.selectOption('#cfg-lookahead','12');
            assert(await page.isVisible('#cfg-refine'));
            assert.equal((await read(5)).adaptive,false);
        }
        if(windows)assert(await page.isHidden('#window-row'));
        const download=page.waitForEvent('download');
        await page.getByText('Messprotokoll als JSON').click();
        const json=await download;
        assert.equal(json.suggestedFilename(),'ADPX-V'+(tag==='30a'?'30':tag)+'.json');
        const log=JSON.parse(require('node:fs').readFileSync(await json.path(),'utf8'));
        const runs=log.filter(r=>r.version===version);
        if(version>=27){
            assert(runs.some(r=>r.adaptive&&r.metrics.adaptive.tested>0));
            assert(runs.some(r=>r.adaptive&&!r.targeted&&!r.metrics.adaptive.tested));
        }
        if(version>=28){
            assert(runs.some(r=>r.adaptive&&r.actualShape===2048&&r.metrics.adaptive.shape===2048));
            assert(runs.some(r=>r.adaptive&&r.candidates.length===12&&r.candidates.every(c=>c.adaptive)));
        }
        if(version>=29){
            assert(runs.some(r=>r.dnsFlags===8192&&r.actualShape>0&&r.candidates.length===21));
            assert(runs.some(r=>r.actualShape===256&&r.mix===.25&&r.predicted));
        }
        if(windows){
            assert(runs.every(r=>r.revision===(pool?'34.1':prep?'32.2':wave?'32.1':model?'31.1':latest?'final':'b')));
            if(latest)assert(runs.some(r=>r.diversity===2&&r.variableDepth&&r.metrics.adaptive.depths[2]>0));
            assert(runs.some(r=>r.windowBack===16&&r.metrics.adaptive?.windowBack===16));
            assert(runs.some(r=>r.windowBack==='auto'&&r.metrics.adaptive?.windowBack==='auto'));
            assert(runs.some(r=>r.windowBack===0&&!r.adaptive));
        }
        if(model){
            assert(runs.some(r=>r.modelMode==='off'&&!r.metrics.model31));
            assert(runs.some(r=>r.modelMode==='select'&&r.candidates.length===21));
            assert(runs.filter(r=>r.modelMode!=='off').every(r=>{
                const v=r.metrics.model31;
                return v.version==='ADPX-31.1'&&v.ms>=0&&v.score===r.candidates.find(c=>c.winner).model31.score;
            }));
        }
        if(pool){
            assert(runs.every(r=>r.job.workers>=1&&r.job.workers<=r.job.limit));
            assert(runs.some(r=>r.job.tasks===21));
        }
        if(prep){
            assert(runs.some(r=>r.bandwidth==='14'&&r.metrics.preparation.trials.length===1));
            assert(runs.some(r=>r.bandwidth==='careful'&&r.peakMode==='both'&&r.metrics.preparation.trials.length===3));
            assert(runs.filter(r=>!r.bandwidth&&!r.peakMode).every(r=>!r.metrics.preparation));
        }
        if(wave)for(const id of ['db1','coif1'])
            assert(runs.some(r=>r.wavelet===id&&r.metrics.adaptive?.wavelet?.filter===id));
        if(version===24)assert.equal(runs.length,4);
        else if(version===25)assert.deepEqual(runs.filter(r=>r.bps===2).map(r=>r.twoBit),['music','snr','classic']);
        else{
            assert(runs.some(r=>r.twoDepth===4&&r.bps===2));
            assert(runs.some(r=>r.bps===32&&r.threeBit==='music'&&r.twoBit==='music'));
            for(const profile of ['music','snr','classic'])assert(runs.some(r=>r.bps===3&&r.threeBit===profile));
        }
        assert.equal(log.filter(r=>r.test==='ABX').length,2);
        assert.equal(log.filter(r=>r.test==='AB').length,1);
        assert(log[0].metrics.psy.bands.length===32);
        assert(Number.isFinite(log[0].metrics.psy.score));
        assert.deepEqual(errors,[]);
        if(windows&&!process.argv[2]){
            const {source,digest}=require('./adpx-bench.cjs');
            const history=runs.filter(r=>r.adaptive&&r.targeted&&r.metrics.adaptive).map(r=>({
                job:r.job,bps:r.bps,shape:r.actualShape,back:r.windowBack,joins:r.joins,candidates:r.candidates.length,
                bandwidth:r.bandwidth,peakMode:r.peakMode,selected:r.metrics.preparation?.selected,
                wavelet:r.wavelet,waveReason:r.metrics.adaptive.wavelet?.reason,modelMode:r.modelMode,score31:r.metrics.model31?.score,diversity:r.diversity,variableDepth:r.variableDepth,ms:r.ms,snr:r.metrics.snr,model:r.metrics.psy.score,bytes:r.bytes
            }));
            const data={version:tag,browser:browser.version(),workerSHA256:digest(source(prep?tag:model?Number(tag):latest?'30r':tag)),
                timing:'browser functional test with synthetic audio',history,errors};
            require('node:fs').writeFileSync(pool?'tests/v34-ui.json':prep?'tests/v32b-ui.json':wave?'tests/v32-ui.json':model?'tests/v31-ui.json':latest?'tests/v30-release-ui.json':'tests/v30-window-ui.json',JSON.stringify(data,null,2)+'\n');
        }
        console.log('PASS browser controls, bitstreams, ABX logic and JSON');
    }finally{await browser.close()}
}
main().catch(e=>{console.error(e);process.exitCode=1});
