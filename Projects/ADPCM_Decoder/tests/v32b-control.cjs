// Inserted inside the encoder worker. The original source, noise shaping,
// channel layout and payload budget remain fixed throughout the comparison.
const preparation=createPreparation(transform);
function requestedTrials(data){
    const band=data.bandwidth||'',peak=data.peakMode||'';
    if(!['','careful','14'].includes(band)||!['','trim','spread','both'].includes(peak))
        throw Error('Ungültige Vorverarbeitung');
    if(data.modelMode==='off')return [];
    return [band,...(peak==='both'?['trim','spread']:[peak])].filter(Boolean);
}
function decoded(d,refs){
    return [d.fpgaL_raw,d.fpgaR_raw].slice(0,refs.length).map(x=>Int16Array.from(x,v=>v*32768));
}
// Only the search sees the prepared target. Recompute the final error,
// filter simulation and both hearing models on the unmodified timeline.
function rescore(d,o,refs,out){
    const m=d.metrics;
    let pre=0,post=0,power=0,maxErr=0;
    for(let c=0;c<refs.length;c++){
        const f=state(),x=refs[c],y=out[c];
        for(let i=0;i<o.count;i++){
            const diff=x[i]-apply_filter_single_sim(y[i],o.filterIndex,f);
            power+=x[i]**2;pre+=(x[i]-y[i])**2;post+=diff**2;
            maxErr=Math.max(maxErr,Math.abs(diff));
        }
    }
    const p=perceptual(d,o).metrics;
    p.repaired=m.psy.repaired;
    if(m.adaptive)m.adaptive.preparedTarget=true;
    Object.assign(m,{maxErr,snr:10*Math.log10((power+1)/(pre+1)),psy:p,masked:p.masked,
        mseTotalPre:Math.round(pre/o.count/o.channels),mseTotalPost:Math.round(post/o.count/o.channels)});
    m.model31=model31.measure(o,d,p);
    return assess(d,o);
}
function comparePreparation(a,b,local,original){
    const reasons=[];
    if(!(a.model31.score<b.model31.score))reasons.push('V31');
    if(!(a.psy.score<=b.psy.score))reasons.push('Hörmodell V28');
    if(!(a.snr>=b.snr))reasons.push('SNR');
    if(a.maxErr>b.maxErr)reasons.push('Spitzenfehler');
    if(a.clipped>b.clipped)reasons.push('Clipping');
    if(a.psy.tail>b.psy.tail+.05)reasons.push('schlechtestes Prozent');
    if(b.psy.onset.count&&a.psy.onset.preDbfs>b.psy.onset.preDbfs+.1)reasons.push('Vorgeräusch');
    if(a.model31.attack.spectra[2]>b.model31.attack.spectra[2])reasons.push('Höhenfehler');
    if(a.model31.spec.frequency>b.model31.spec.frequency)reasons.push('Spektralfehler');
    if(original.events){
        if(local.height>original.height)reasons.push('Impulshöhe');
        if(local.energy>original.energy)reasons.push('Impulsenergie');
        if(local.shift>original.shift||local.moved>original.moved)reasons.push('Impulszeit');
        if(local.pre>original.pre)reasons.push('Fehler vor Spitzen');
    }
    return reasons;
}
function compete(data,baseline,winner,results,methods,progress){
    const {bps,ms,shape}=winner,{channels,count,sampleRate:rate}=data;
    const o={...data,bps,useMS:ms,dnsFlags:shape,diversity:shape?data.diversity:0};
    const refs=[o.arrL,o.arrR].slice(0,channels).map(x=>x.subarray(0,count));
    const neutral=results.find(r=>r.bps===bps&&r.ms===ms&&!r.shape)||winner;
    const started=performance.now(),marks=preparation.events(refs);
    const original=preparation.local(refs,decoded(baseline,refs),marks,rate);
    const log={original,selected:'original',trials:[]};
    let best=winner,d=baseline;
    for(const [i,method] of methods.entries()){
        const t=performance.now(),test={method,reasons:[]};
        log.trials.push(test);
        if(method==='14'&&(bps!==2||!preparation.options(bps,rate).includes(14))){
            test.reasons.push('14 kHz nur für 2 Bit bei passender Abtastrate');continue;
        }
        const prep=['trim','spread'].includes(method)?preparation.peaks(refs,method,marks):
            preparation.bandwidth(refs,bps,rate,method==='14'?14:method);
        const {output,...stats}=prep;
        Object.assign(test,stats,{prepareMs:performance.now()-t});
        if(!prep.changes||prep.clips){
            test.reasons.push(prep.clips?'Clipping beim Filtern':'PCM unverändert');continue;
        }
        test.input=preparation.local(refs,output,marks,rate);
        const candidate=encode({...o,arrL:output[0],arrR:output[1]||o.arrR},v=>progress((i+v)/methods.length));
        if(candidate.adpxFile.length!==baseline.adpxFile.length)throw Error('Abweichende Dateigröße');
        candidate.shape=shape;
        const out=decoded(candidate,refs),score=rescore(candidate,o,refs,out),m=candidate.metrics;
        test.output=preparation.local(refs,out,marks,rate);
        const r={bps,ms,shape,score,method,snr:m.snr,segment:m.segment,maxErr:m.maxErr,aligned:m.aligned,
            masked:m.masked,clipped:m.clipped,psy:m.psy,adaptive:m.adaptive,model31:m.model31,timeMs:performance.now()-t};
        Object.assign(r,assessShape(r,neutral,data.dnsFlags||0,data.filterIndex>=0&&data.weightPre<1));
        const reasons=comparePreparation(r,winner,test.output,original);
        if(!winner.warning&&r.warning)reasons.push('SNR-Warnung');
        if(data.filterIndex>=0&&data.weightPre<1&&r.aligned>winner.aligned)reasons.push('Post-Fehler');
        test.reasons=r.reasons=[...new Set([...r.reasons,...reasons])];
        r.allowed=!r.reasons.length;
        r.selectionRating=r.model31.score;
        results.push(r);
        if(r.allowed&&r.model31.score<best.model31.score){
            d=candidate;best=r;log.selected=method;
        }
    }
    if(best!==winner){
        winner.layoutWinner=false;best.layoutWinner=true;
        best.layoutRating=best.model31.score;
    }
    log.ms=performance.now()-started;
    d.metrics.preparation=log;
    return {d,winner:best};
}
