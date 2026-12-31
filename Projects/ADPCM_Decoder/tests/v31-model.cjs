// The browser builder puts this function inside the existing encoder worker.
// All analysis uses the reconstructed PCM, never prediction/feedback errors.
function createV31(transform,fftPair,evaluate){
    const version='ADPX-31.1';
    const weights={mask:30,tone:20,attack:15,frequency:15,space:10,tail:5,noise:5};
    // Fixed anchors measured by v31-calibrate.cjs. No song-dependent fitting.
    const anchors={mask:6.058350262,tone:62927.83144,attack:66943.60859,frequency:49319.45237,space:.02687593044,tail:673.7352236,noise:.005126739373};
    function spectral(refs,outs,rate){
        const N=2**Math.max(8,Math.min(12,Math.round(Math.log2(rate*.04)))),H=N/2;
        const re=new Float64Array(N),im=new Float64Array(N),bins=new Float64Array(H+1);
        const win=Float64Array.from(re,(_,i)=>.5-.5*Math.cos(2*Math.PI*i/N));
        // Broad sensitivity band. The independent BS.468 FIR remains outside the model.
        const gain=Float64Array.from(bins,(_,i)=>{
            const hz=i*rate/N;
            return .1+1.9*(hz**2/(hz**2+500**2))/(1+(hz/7500)**4);
        });
        let norm=0,power=0,tone=0,frequency=0,line=0,repeat=0,sustained=0,frames=0;
        let signal=0,error=0,peakHz=null,largest=0;
        for(let c=0;c<refs.length;c++){
            const x=refs[c],y=outs[c],n=x.length;
            let previous=-10,previousShare=0;
            for(let i=0;i<n;i++){signal+=x[i]*x[i];error+=(x[i]-y[i])**2}
            for(let center=0;center<n+H;center+=H){
                const lo=Math.max(0,H-center),hi=Math.min(N,n+H-center);
                re.fill(0);im.fill(0);
                let mass=0,energy=0;
                for(let i=lo;i<hi;i++){
                    const j=center-H+i;
                    re[i]=(x[j]-y[j])*win[i];
                    mass+=win[i]*win[i];energy+=re[i]*re[i];
                }
                if(!mass)continue;
                norm+=mass;power+=energy;frames++;
                if(!energy){previous=-10;previousShare=0;continue}
                transform(re,im);
                // Fold only the one-sided measurement. Keep the two-sided
                // power spectrum for circular autocorrelation below.
                for(let k=0;k<=H;k++){
                    const p=re[k]**2+im[k]**2;
                    re[k]=p;
                    if(k&&k<H)re[N-k]=p;
                    bins[k]=p*(k&&k<H?2:1)/N;
                    frequency+=gain[k]*bins[k];
                }
                let best=0,bin=0;
                for(let k=1;k<=H;k++){
                    if(bins[k]<bins[k-1]||bins[k]<(bins[k+1]||0))continue;
                    const v=(k>1?bins[k-1]:0)+bins[k]+(bins[k+1]||0);
                    if(v>best){best=v;bin=k}
                }
                const enough=hi-lo>=H;
                const share=enough?Math.min(1,best/energy):0;
                const stable=Math.abs(previous-bin)<=1?Math.min(share,previousShare):0;
                previous=bin;previousShare=share;
                im.fill(0);transform(re,im);
                // A local maximum distinguishes cycles from a slowly decaying
                // zero-lag peak. Limit lags to a quarter of the Hann window.
                let corr=0;
                if(enough&&re[0]>0)for(let k=Math.max(2,Math.ceil(rate/5000));k<=N/4;k++)
                    if(re[k]>=re[k-1]&&re[k]>re[k+1])corr=Math.max(corr,re[k]/re[0]);
                const periodic=Math.min(1,Math.max(0,(corr-.35)/.65));
                const evidence=.4*share+.25*stable+.35*periodic;
                tone+=energy*evidence;
                line+=energy*share;sustained+=energy*stable;repeat+=energy*periodic;
                if(best>largest&&share>=.15){largest=best;peakHz=bin*rate/N}
            }
        }
        const share=v=>power?v/power:0;
        return {size:N,frames,frequency:frequency/norm,tone:tone/norm,signal,error,
            concentration:share(line),persistence:share(sustained),periodicity:share(repeat),peakHz};
    }
    function combine(raw){
        let total=0,score=0;
        const parts={};
        for(const [name,w] of Object.entries(weights)){
            const x=raw[name];
            if(x===null)continue;
            if(!Number.isFinite(x)||x<0)throw Error('Ungültiger Modellwert '+name);
            const penalty=50*Math.log10(1+9*x/anchors[name]);
            parts[name]={raw:x,penalty,weight:w};total+=w;
        }
        if(!total)throw Error('Keine gültigen Modellwerte');
        for(const part of Object.values(parts)){
            part.weight=100*part.weight/total;
            part.points=part.penalty*part.weight/100;
            score+=part.points;
        }
        return {version,score,parts};
    }
    function measure(o,d,p){
        const t=performance.now(),rate=o.sampleRate;
        const refs=[o.arrL,o.arrR].slice(0,o.channels).map(x=>x.subarray(0,o.count));
        const outs=[d.fpgaL_raw,d.fpgaR_raw].slice(0,o.channels).map(y=>Int16Array.from(y.subarray(0,o.count),v=>Math.round(v*32768)));
        const fft=fftPair(rate);
        const attack=evaluate(refs,outs,rate,null,fft),spec=spectral(refs,outs,rate);
        const s=p.spatial,exact=spec.error===0;
        if(attack.events!==p.onset.count)throw Error('Abweichende Einsatzpositionen');
        const raw={
            mask:p.masked,tone:spec.tone,attack:attack.weighted,frequency:spec.frequency,
            space:s&&spec.signal?(exact?0:(s.icld/6)**2+(s.icpd/45)**2+(s.icc/.25)**2):null,
            tail:exact?0:10**(p.tail/10),noise:spec.signal?spec.error/spec.signal:null
        };
        return {...combine(raw),spec,attack,windows:{short:fft.short,long:fft.long,
            high:fft.high.hz,bass:fft.bass.hz},ms:performance.now()-t};
    }
    return {measure,spectral,combine,anchors,version};
}
module.exports={createV31};
