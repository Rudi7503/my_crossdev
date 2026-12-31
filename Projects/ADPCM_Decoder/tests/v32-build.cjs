// Standalone V32. Preserve the verified V31 worker and controls verbatim
// wherever possible. Run with --write to regenerate the browser file.
const fs=require('node:fs'),assert=require('node:assert/strict');
const read=f=>fs.readFileSync(f,'utf8').replace(/\r/g,'');
let html=read('Encoder_V31.html').replaceAll('ADPX Studio V31','ADPX Studio V32').replace('ADPX-V31.json','ADPX-V32.json')
    .replaceAll("version:31,revision:'31.1',modelMode","version:32,revision:'32.1',modelMode,wavelet");
function change(old,s){
    assert.equal(html.split(old).length,2,old);
    html=html.replace(old,()=>s);
}
const kernel=read('tests/v32-wavelets.cjs').split('module.exports=')[0].trimEnd().replace(/^(.+)/gm,'    $1');
change('    function refine(x,y,a,b,l,r,ms,opt,risk=null){',kernel+`
    const wave32=wavelets32();
    const low32=(bits,opt)=>bits===2?opt.twoBit!=='classic':bits===3&&opt.threeBit!=='classic';
    // Snapshot only mutable state. Input and shaping curves are read-only.
    function snapshot32(path){
        if(!path)return null;
        const h=path.checkpoints;
        return {codes:path.codes.slice(),e:h?.e.slice(),e2:h?.e2.slice(),past:h?.past?.slice()};
    }
    function restore32(path,saved){
        if(!saved)return;
        path.codes.set(saved.codes);
        for(const k of ['e','e2','past'])if(saved[k])path.checkpoints[k].set(saved[k]);
    }
    function refine(x,y,a,b,l,r,ms,opt,risk=null){`);
change('            const state=path.checkpoints;',`            const wave=opt.wavePass;
            if(wave&&!low32(bits,opt))return;
            const state=path.checkpoints;`);
change('            const priority=new Float64Array(blocks);',`            const priority=new Float64Array(blocks);
            // The first pass already used the 32-band FFT risk. Re-rank
            // the remaining PCM errors by local stationary detail on top.
            let detail,bank;
            if(wave){
                const started=performance.now();
                bank=wave32.bank(wave);
                const e=Float64Array.from(pcm,(v,i)=>v-src[i]);
                detail=wave32.swt(e,n,new Float64Array(n),new Float64Array(n),bank);
                stats.analysisMs+=performance.now()-started;
                stats.channels++;
            }`);
change('                let error=0,power=0,peak=0,clip=false;',`                let error=0,power=0,peak=0,clip=false,high=0,burst=0;`);
change('                    error+=e;power+=src[i]**2;peak=Math.max(peak,e);',`                    error+=e;power+=src[i]**2;peak=Math.max(peak,e);
                    if(wave){high+=detail[i];burst=Math.max(burst,detail[i])}`);
change('                priority[j]=clip?1e20:adaptive?(1+risk[j])*Math.log1p(local):risk?risk[j]:local;',`                priority[j]=clip?1e20:adaptive?(1+risk[j])*Math.log1p(local):risk?risk[j]:local;
                if(wave&&!clip){
                    const fraction=(high+8*burst)/(error+8*peak+1);
                    priority[j]*=.25+Math.sqrt(fraction);
                }`);
change('                let peak=base,worst=-1;',`                let peak=base,worst=-1;
                // Earlier repairs can change both the block and its halo.
                if(wave){
                    const halo=4*bank.a.length,lo=Math.max(0,base-halo),hi=Math.min(n,end+halo);
                    if(touched.subarray(lo,hi).includes(1)){
                        const x=Float64Array.from(pcm.subarray(lo,hi),(v,i)=>v-src[lo+i]);
                        const q=wave32.swt(x,x.length,new Float64Array(x.length),new Float64Array(x.length),bank);
                        detail.set(q.subarray(base-lo,end-lo),base);
                        stats.reanalyzed++;
                    }
                }`);
change('                    const score=e+overflow*4;',`                    const score=e+overflow*4+(wave?Math.sqrt(detail[i]):0);`);
change('        const changes=refine(x,y,a,b,l,r,ms,opt,risk);',`        const useWave=adaptive&&opt.wavelet&&opt.modelMode!=='off'&&n>=32&&
            (low32(l,opt)||low32(r,opt));
        const first=useWave?snapshot32(a):null,secondPath=useWave&&b!==a?snapshot32(b):null;
        const changes=refine(x,y,a,b,l,r,ms,opt,risk);`);
change('        if(!changes)return trial;\n        // Assess the entire reconstructed signal.',`        if(!changes&&!useWave)return trial;
        // Assess the entire reconstructed signal.`);
const from=html.indexOf('        const candidate=run().trial,q=candidate.metrics.psy;');
const until=html.indexOf('    function pack(',from);
assert(from>0&&until>from);
html=html.slice(0,from)+`        function rejected(base,next){
            const u=base.metrics,v=next.metrics;
            if(adaptive&&v.maxErr>u.maxErr)return 'peak';
            if(v.psy.score>=u.psy.score)return 'legacy';
            if(v.psy.tail>u.psy.tail+.05)return 'tail';
            if(u.psy.onset.count&&v.psy.onset.preDbfs>u.psy.onset.preDbfs+.1)return 'pre';
            if(v.snr<u.snr)return 'snr';
            if(v.clipped>u.clipped)return 'clips';
            return '';
        }
        let base=trial,baseRisk=risk;
        if(changes){
            const next=run();
            if(adaptive)stats.polishMs=performance.now()-started-stats.fastMs;
            if(!rejected(trial,next.trial)){
                base=next.trial;baseRisk=next.risk;
                if(opt.auditBase)base.auditBase=trial;
                if(adaptive){stats.accepted=changes;base.metrics.adaptive=stats}
                base.metrics.psy.repaired=changes;
                base.metrics.psy.before={score:p.score,snr:trial.metrics.snr,nmr:p.nmr,tail:p.tail};
            }else if(useWave){
                restore32(a,first);restore32(b,secondPath);
            }
        }
        if(!useWave)return base;
        const begin=performance.now();
        const extra=stats.wavelet={filter:opt.wavelet,channels:0,analysisMs:0,reanalyzed:0,
            span:256,percent:6,secondBeam:16,tested:0,proposed:0,accepted:0,shape:opt.dnsFlags||0,
            feedbackChecks:0,feedbackRejected:0,shapeRejected:0,duplicates:0,grouped:0,
            depths:{2:0,4:0,6:0,8:0,12:0,16:0,32:0},restored:!!changes&&base===trial};
        // Additional windows are independent of the existing window setting.
        // Never allow a proposal to displace a better complete baseline.
        const cfg={...opt,wavePass:opt.wavelet,windowBack:16,windowEnds:4,joins:4,stats:extra};
        extra.proposed=refine(x,y,a,b,l,r,ms,cfg,baseRisk);
        function finish(value,reason){
            extra.reason=reason;extra.ms=performance.now()-begin;
            return value;
        }
        if(!extra.proposed)return finish(base,'no-change');
        const proposal=run().trial,failed=rejected(base,proposal)||rejected(trial,proposal);
        if(failed)return finish(base,failed);
        const measure=value=>value.metrics.model31??=model31.measure(opt,value,value.metrics.psy);
        const prior=measure(base),updated=measure(proposal);
        extra.before=prior.score;extra.after=updated.score;
        if(updated.score>=prior.score)return finish(base,'model');
        if(prior.attack.events){
            const limit=10**(.05/10);
            if(updated.attack.spectra[3]>prior.attack.spectra[3]*limit)return finish(base,'bass');
            if(updated.attack.mean[0]>prior.attack.mean[0]*limit)return finish(base,'before-attack');
        }
        extra.accepted=extra.proposed;
        proposal.metrics.adaptive=stats;
        proposal.metrics.psy.repaired=stats.accepted+extra.accepted;
        proposal.metrics.psy.before={score:p.score,snr:trial.metrics.snr,nmr:p.nmr,tail:p.tail};
        if(opt.auditBase)proposal.auditBase=trial;
        return finish(proposal,'accepted');
    }
`+html.slice(until);
change("        const modelMode=data.modelMode??'report';",`        const modelMode=data.modelMode??'report';
        if(data.wavelet&&!['coif1','db1'].includes(data.wavelet))throw Error('Ungültiger Wavelet-Filter');`);
change("                    m.model31=model31.measure(data,trial,m.psy);","                    m.model31??=model31.measure(data,trial,m.psy);");
change('                    <small id="search-hint"',`                    <div class="cfg-row">
                        <label class="cfg-label" for="cfg-wavelet">Wavelet-Nachsuche</label>
                        <select id="cfg-wavelet" class="mode-select" aria-describedby="wave-hint" onchange="triggerReprocess()">
                            <option value="" selected>Aus · wie V31</option>
                            <option value="coif1">Coiflet 1 · Versuch</option>
                            <option value="db1">Haar · Versuch</option>
                        </select>
                    </div>
                    <small id="wave-hint" aria-live="polite"></small>
                    <small id="search-hint"`);
change("        const windowAvailable=adaptive&&el('targeted').checked;",`        const windowAvailable=adaptive&&el('targeted').checked;
        el('cfg-wavelet').disabled=!advanced||!windowAvailable||modelMode==='off';
        const wavelet=el('cfg-wavelet').disabled?'':el('cfg-wavelet').value;
        el('wave-hint').textContent=el('cfg-wavelet').disabled?'Benötigt gezielte Nachsuche und V31-Messung.':
            'Zusätzlich 6 % der Abschnitte mit 2 oder 3 Bit untersuchen. Der Quellton bleibt unverändert. Mehr Rechenzeit.';`);
change('count,bps,modelMode,diversity','count,bps,modelMode,wavelet,diversity');
change("            if(modelMode==='select'&&(choose||auto))labels.push",`            if(pass?.wavelet)labels.push('Wavelet '+pass.wavelet.filter+(pass.wavelet.accepted?' ✓':' · bisherige Ausgabe'));
            if(modelMode==='select'&&(choose||auto))labels.push`);
change("                pass&&targeted?'Nachsuche · '",`                pass?.wavelet?'Wavelet · '+pass.wavelet.tested+' geprüft · '+pass.wavelet.accepted+' übernommen · '+pass.wavelet.ms.toFixed(0)+' ms':'',
                pass&&targeted?'Nachsuche · '`);
const target='Encoder_V32.html';
if(process.argv.includes('--write'))fs.writeFileSync(target,html);
else assert(read(target)===html,'Regenerate Encoder_V32.html');
console.log('PASS',target,html.length,'characters');
