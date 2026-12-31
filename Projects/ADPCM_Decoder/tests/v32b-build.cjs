// V32b is a standalone HTML file. V32 remains the reference.
const fs=require('node:fs'),assert=require('node:assert/strict');
const read=f=>fs.readFileSync(f,'utf8').replace(/\r/g,'');
let html=read('Encoder_V32.html').replaceAll('ADPX Studio V32','ADPX Studio V32b').replace('ADPX-V32.json','ADPX-V32b.json')
    .replaceAll("version:32,revision:'32.1',modelMode","version:32,revision:'32.2',bandwidth,peakMode,modelMode");
function change(old,s){
    assert.equal(html.split(old).length,2,old);
    html=html.replace(old,()=>s);
}
const kernel=read('tests/v32b-signal.cjs').split('module.exports=')[0]+read('tests/v32b-control.cjs');
const start='    self.onmessage=({data})=>{';
change(start,kernel.trimEnd().replace(/^(.+)/gm,'    $1')+'\n'+start+`
        const methods=requestedTrials(data);
        const first=1/(1+methods.length);`);
change('v=>progress((j+(k+v)/shapes.length)/modes.length)', 'v=>progress(first*(j+(k+v)/shapes.length)/modes.length)');
change('        winner.winner=true;',`        if(methods.length)({d,winner}=compete(data,d,winner,results,methods,v=>progress(first+(1-first)*v)));
        winner.winner=true;`);
const marker='                <div class="cfg-row" id="window-row" hidden>';
change(marker,`                <div class="cfg-row">
                    <label class="cfg-label" for="cfg-bandwidth">Bandbreite</label>
                    <select class="mode-select" id="cfg-bandwidth" aria-describedby="prep-hint" onchange="triggerReprocess()">
                        <option value="" selected>Volle Bandbreite</option>
                        <option value="careful">Adaptiv testen</option>
                        <option value="14">14 kHz testen · 2 Bit</option>
                    </select>
                </div>
                <div class="cfg-row">
                    <label class="cfg-label" for="cfg-peaks">Einzelne Spitzen</label>
                    <select class="mode-select" id="cfg-peaks" aria-describedby="prep-hint" onchange="triggerReprocess()">
                        <option value="" selected>Unverändert</option>
                        <option value="trim">Absenken testen</option>
                        <option value="spread">Verteilen testen</option>
                        <option value="both">Beide getrennt testen</option>
                    </select>
                </div>
                <small id="prep-hint" aria-live="polite"></small>
`+marker);
const hint="        const windowAvailable=adaptive&&el('targeted').checked;";
change(hint,`        const band=el('cfg-bandwidth'),peaks=el('cfg-peaks');
        const allBits=bps>6?Math.floor(bps/10):bps;
        const minimum=(10+2*allBits)*1000;
        const unavailable=minimum+3*sampleRate/160>=sampleRate/2;
        band.disabled=modelMode==='off'||bps===6||unavailable;
        band.options[2].disabled=bps!==2||unavailable;
        peaks.disabled=modelMode==='off';
        const bandwidth=band.disabled||band.selectedOptions[0].disabled?'':band.value;
        const peakMode=peaks.disabled?'':peaks.value;
        const additional=Number(!!bandwidth)+(peakMode==='both'?2:Number(!!peakMode));
        el('prep-hint').textContent=peaks.disabled?'Versuche benötigen die V31-Messung.':
            (band.disabled?'Volle Bandbreite für dieses Format bei dieser Abtastrate. ':
            band.value&&!bandwidth?'14 kHz hier nicht verfügbar. Volle Bandbreite bleibt aktiv. ':'')+
            (additional?'Bis zu '+additional+' zusätzliche Durchläufe. Jeder Versuch tritt einzeln gegen die bisherige Kodierung an. Bei Detailverlust bleibt sie erhalten.':
            'Versuche sind aus. Die Referenz bleibt immer das Original.');
`+hint);
change('w.postMessage({arrL,arrR,count,bps,modelMode','w.postMessage({arrL,arrR,count,bps,bandwidth,peakMode,modelMode');
const labels='            const labels=[], pass=m.adaptive;';
change(labels,labels+`
            const names={original:'ohne Eingriff',careful:'adaptive Bandbreite',14:'14 kHz',trim:'Spitzen abgesenkt',spread:'Spitzen verteilt'};
            const prep=m.preparation;
            if(prep)labels.push('Versuch · '+names[prep.selected]);`);
const line="                pass?'Schnell · '";
change(line,`                prep?'Vorverarbeitung · '+prep.original.events+' Spitzen · '+prep.ms.toFixed(0)+' ms zusätzlich · '+prep.trials.map(t=>{
                    const r=d.results.find(c=>c.method===t.method);
                    return names[t.method]+(r?' (V31 '+r.model31.score.toFixed(3)+', SNR '+r.snr.toFixed(2)+' dB)':'')+
                        (t.reasons.length?' verworfen wegen '+t.reasons.join(', '):t.method===prep.selected?' übernommen':' ohne Vorteil');
                }).join(' · '):'',
                pass?.preparedTarget?'Die internen Suchwerte beziehen sich auf das vorbereitete Signal. Die Endbewertung vergleicht mit dem Original.':'',
`+line);
change("                    shapingNames[x.shape]+' '+x.snr", "                    (x.method?names[x.method]+' · ':'')+shapingNames[x.shape]+' '+x.snr");
const output='Encoder_V32b.html';
if(process.argv.includes('--write'))fs.writeFileSync(output,html);
assert.equal(read(output)===html,true,'Run node tests/v32b-build.cjs --write');
console.log('PASS',output);
