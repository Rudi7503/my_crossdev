// Rebuild the standalone browser from V30 and the verified diagnostic code.
// No module loader, network connection or external assets in the resulting file.
const fs=require('node:fs'),assert=require('node:assert/strict');
const read=f=>fs.readFileSync(f,'utf8').replace(/\r/g,'');
function extract(file,from,to){
    const s=read('tests/v31-'+file+'.cjs');
    const start=s.indexOf(from),end=s.indexOf(to,start);
    assert(start>=0&&end>start);
    return s.slice(start,end).trimEnd();
}
const analysis=[
    'const model31=(()=>{',
    extract('resolution','const sizes=','module.exports'),
    extract('attacks','const samples=','module.exports')
        .replace("assert.equal(p.center,start);","if(p.center!==start)throw Error('Ungültige FFT-Position');"),
    extract('model','function createV31','module.exports'),
    'return createV31(transform,fftPair,evaluate);',
    '})();'
].join('\n').replace(/^(.+)/gm,'    $1');
assert(!/\b(require|assert|module)\b/.test(analysis));
let html=read('Encoder_V30.html');
function insert(from,to){
    assert.equal(html.split(from).length,2,from);
    html=html.replace(from,()=>to);
}
html=html.replaceAll('ADPX Studio V30','ADPX Studio V31').replace('ADPX-V30.json','ADPX-V31.json')
    .replaceAll("version:30,revision:'final'","version:31,revision:'31.1',modelMode");
insert('    self.onmessage=({data})=>{',analysis+`

    self.onmessage=({data})=>{
        const modelMode=data.modelMode??'report';
        if(!['off','report','select'].includes(modelMode))throw Error('Ungültige Modellwahl');
        const use31=modelMode==='select';`);
insert('                if(!k)neutral=r;',`                if(modelMode!=='off'){
                    m.model31=model31.measure(data,trial,m.psy);
                    r.model31=m.model31;
                    r.timeMs=performance.now()-start;
                }
                if(!k)neutral=r;`);
insert('                results.push(r);',`                r.selectionRating=use31?r.model31.score:r.rating;
                results.push(r);`);
insert('r.rating<selected.rating','r.selectionRating<selected.selectionRating');
insert('const value=selected.psy.score+.1*Math.log1p(selected.score);',`const value=use31?selected.model31.score:selected.psy.score+.1*Math.log1p(selected.score);
            selected.layoutRating=value;`);
insert('        winner.winner=true;',`        winner.winner=true;
        d.modelMode=modelMode;`);
const marker='                <div class="cfg-row"><div class="cfg-label">Hybrid-Gewichtung:';
insert(marker,`                <div class="cfg-row">
                    <label class="cfg-label" for="cfg-model">Qualitätsmodell</label>
                    <select id="cfg-model" class="mode-select" aria-describedby="model-hint" onchange="triggerReprocess()">
                        <option value="report" selected>V31 messen · wie V30 wählen</option>
                        <option value="select">V31 für Automatik · Versuch</option>
                        <option value="off">Nur V30</option>
                    </select>
                </div>
                <small id="model-hint" aria-live="polite"></small>
`+marker);
insert("        const showMix=dnsFlags===256",`        const modelMode=el('cfg-model').value;
        el('model-hint').textContent=modelMode==='off'?'Bisherige Auswahl ohne zusätzliche Analyse.':
            modelMode==='select'&&(choose||auto)?'V31 vergleicht fertige, zulässige Kandidaten. Schutzgrenzen und die Priorität der SNR-Warnung bleiben erhalten.':
            modelMode==='select'?'Bei festem Profil und festem Format wird nur gemessen. Für die Auswahl eine Automatik aktivieren.':
            'Misst zusätzlich Tonstörungen, Einsätze und Stereofehler. Die Auswahl bleibt unverändert. Die Analyse kostet Zeit.';
        const showMix=dnsFlags===256`);
insert('w.postMessage({arrL,arrR,count,bps,','w.postMessage({arrL,arrR,count,bps,modelMode,');
insert('    function showAnalysis(p){','    function showAnalysis(p,v){');
insert('            showAnalysis(m.psy);','            showAnalysis(m.psy,m.model31);');
insert("        el('psy-values').replaceChildren",`        if(v){
            fields.unshift([v.version+' · kleiner ist besser',f(v.score,3)+' Punkte'],
                ['Zusätzliche Analyse',f(v.ms,1)+' ms']);
            const titles={mask:'Maskierung',tone:'Töne und Periodik',attack:'Einsätze',frequency:'Frequenzgewichtung',
                space:'Stereobild',tail:'Schlechteste Abschnitte',noise:'SNR-Strafe'};
            for(const [key,part] of Object.entries(v.parts))
                fields.push([titles[key]+' · '+f(part.weight,1)+' %',f(part.points,3)+' Punkte']);
            if(v.spec.peakHz!==null)fields.push(['Stärkste schmale Fehlerlinie',f(v.spec.peakHz,0)+' Hz']);
            if(v.attack.events){
                const power=x=>x===null?'–':f(10*Math.log10(Math.max(1e-20,x/32768**2)),2)+' dBFS';
                v.attack.mean.forEach((x,i)=>fields.push([['Vorher · 5 ms','Einsatz · 4 ms','Nachher · 20 ms'][i],power(x)]));
                fields.push(['Bass unter '+f(v.windows.bass,0)+' Hz',power(v.attack.spectra[3])],
                    ['Höhen ab '+f(v.windows.high,0)+' Hz',power(v.attack.spectra[2])]);
            }
        }
        el('psy-values').replaceChildren`);
insert("            const name=[(mode>6?",`            if(modelMode==='select'&&(choose||auto))labels.push('V31-Auswahl');
            const name=[(mode>6?`);
insert("shapingNames[x.shape]+' '+x.snr.toFixed(2)+' dB'+",`shapingNames[x.shape]+' '+x.snr.toFixed(2)+' dB'+
                    (x.model31?' · V31 '+x.model31.score.toFixed(3):'')+`);
const target='Encoder_V31.html';
if(process.argv.includes('--write'))fs.writeFileSync(target,html);
else assert(read(target)===html,'Encoder_V31.html differs from its sources');
console.log('PASS',target,html.length,'characters');
