// Assemble one offline HTML file from the verified V32b code.
const fs=require('node:fs'),assert=require('node:assert/strict');
const read=f=>fs.readFileSync(f,'utf8').replace(/\r/g,'');
const {buildMS,msConverter}=require('./v34-wasm.cjs');
const modules=Object.fromEntries(['wasm','simd'].map(k=>[k,Buffer.from(buildMS(k==='simd')).toString('base64')]));
let html=read('Encoder_V32b.html');
function replace(a,b){
    assert.equal(html.split(a).length,2,a);
    html=html.replace(a,()=>b);
}
function range(a,b){
    const i=html.indexOf(a),j=html.indexOf(b,i);
    assert(i>=0&&j>i,a);return html.slice(i,j);
}
const start='    self.onmessage=({data})=>{';
const modes=range('        const total=data.bps','        let d=null, best=');
const rules=range('    function assessShape','    const model31=');
const loop=range('        let d=null, best=', '        if(methods.length)({d,winner}');
const tail=range('        if(methods.length)({d,winner}', '    };\n</script>');
const layouts='function layouts(data){\n'+modes+'        return modes;\n    }';
const collection=loop.replace(',shapes=shapeList(policy)','')
    .replace(range('                if(extraTaps[shape]','                if(!k)neutral=r;'),
        '                const {trial,r}=await take();\n')
    .replace('self.postMessage','send');
assert(!collection.includes('encode('));
replace(modes,'        const modes=layouts(data);\n');
replace(range('        if(ms) for(let i=0;i<n;i++){\n            x[i]=(arrL','        // Identical stereo channels'),
    '        if(ms)converter.run(arrL,arrR,x,y,n);\n');
replace('                if(!k)neutral=r;',`                if(task){
                    self.postMessage({trial,r,backend:converter.mode},[trial.adpxFile.buffer,trial.fpgaL_raw.buffer,trial.fpgaR_raw.buffer]);
                    return;
                }
                if(!k)neutral=r;`);
replace('        d.modelMode=modelMode;','        d.backend=converter.mode;\n        d.modelMode=modelMode;');
replace(start,`    ${msConverter.toString()}
    const modules34=${JSON.stringify(modules)};
    let converter,source34;
    ${layouts}
    self.onmessage=({data})=>{
        if(data.init){source34=data.init;return}
        const {task,finish}=data;
        if(task)data={...source34,...task,auto:false,bandwidth:'',peakMode:''};
        if(finish)data=source34;
        if(!converter||converter.request!==data.backend){
            converter=msConverter(data.backend,modules34);converter.request=data.backend;
        }`);
replace('        const modes=layouts(data);',`        if(finish){
            let {d,winner,results}=finish;
${tail}            d.backend=converter.mode;
            return;
        }
        const modes=layouts(data);`.replace('            d.backend=converter.mode;\n',''));
replace('    let activeWorker=null, blind=null, preSource=null;',`    ${layouts}
${rules}
    async function collect(data,modes,shapes,take,finish,send){
        const use31=data.modelMode==='select';
${collection}        finish(d,winner,results);
    }
${read('tests/v34-pool.cjs').trimEnd()}
    let activeWorker=null, blind=null, preSource=null;`);
const marker='                <div class="cfg-row"><div class="cfg-label">Stereo-Automatik';
replace(marker,`                <div class="cfg-row">
                    <label class="cfg-label" for="parallel">Rechenworker</label>
                    <select class="mode-select" id="parallel" onchange="triggerReprocess()">
                        <option value="0">Automatisch · bis 4</option>
                        ${Array.from({length:8},(_,i)=>'<option value="'+(i+1)+'">'+(i+1)+'</option>').join('')}
                    </select>
                    <label for="memory">Budget</label>
                    <select id="memory" class="mode-select" onchange="triggerReprocess()">
                        <option>256</option><option selected>512</option><option>1024</option><option>2048</option>
                    </select> MiB
                </div>
                <div class="cfg-row">
                    <label class="cfg-label" for="backend">M/S-Umrechnung</label>
                    <select class="mode-select" id="backend" onchange="triggerReprocess()">
                        <option value="js">JavaScript</option>
                        <option value="wasm">WebAssembly</option>
                        <option value="simd">WebAssembly SIMD</option>
                    </select>
                </div>
                <small>Automatik reserviert nach Möglichkeit einen Kern. Nur unabhängige Kandidaten laufen parallel. Das Speicherbudget ist eine Schätzung für die Worker.</small>
`+marker);
replace('const w=activeWorker=new Worker(url); URL.revokeObjectURL(url);',`const limit=+el('parallel').value||Math.max(1,Math.min(4,(navigator.hardwareConcurrency||2)-1));
        const w=activeWorker=encoderJob(url,limit,+el('memory').value);`);
replace('w.postMessage({arrL,arrR,count,bps,','w.postMessage({backend:el("backend").value,arrL,arrR,count,bps,');
replace("                'SNR '+m.snr",`                'Auftrag '+d.job.id+' · '+d.job.workers+' Worker · '+d.job.tasks+' Kandidaten · M/S '+d.job.backend+
                    (d.job.requested!==d.job.backend?' (Rückfall)':'')+' · geschätzt '+d.job.perLane+' MiB je Worker',
                'SNR '+m.snr`);
html=html.replaceAll('ADPX Studio V32b','ADPX Studio V34').replaceAll("version:32,revision:'32.2'","version:34,revision:'34.1',job:d.job").replace('ADPX-V32b.json','ADPX-V34.json');
const f='Encoder_V34.html';
if(process.argv.includes('--write'))fs.writeFileSync(f,html);
assert(read(f)===html);
for(const part of html.matchAll(/<script[^>]*>([\s\S]*?)<\/script>/g))new Function(part[1]);
console.log('PASS',f);
