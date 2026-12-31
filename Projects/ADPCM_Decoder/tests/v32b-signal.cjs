// Time-aligned preparation. Pure JavaScript, 16-bit PCM units.
// For stereo a single control signal is used by both channels.
function createPreparation(transform){
    const cuts={2:[8,10,12,14,16,18],3:[12,14,16,18,20],4:[16,18,20],5:[18,20],6:[]};
    const half=80,hop=512;
    const minBits=b=>b>6?b%10:b;
    function options(bps,rate){
        if(!Number.isFinite(rate)||rate<=0||!cuts[minBits(bps)])throw Error('Ungültige Bandbreite');
        // Reserve three FFT-bin widths on either side of the FIR midpoint.
        return cuts[minBits(bps)].filter(k=>1000*k+3*rate/(2*half)<rate/2);
    }
    const reflect=(i,n)=>{
        if(i>=0&&i<n)return i;
        i=(i%(2*n)+2*n)%(2*n);
        return i<n?i:2*n-1-i;
    };
    function taps(khz,rate){
        const h=new Float64Array(half+1),f=khz*1000/rate;
        h[0]=2*f;
        let sum=h[0];
        for(let i=1;i<=half;i++){
            const t=Math.PI*i/half;
            h[i]=Math.sin(2*Math.PI*f*i)/(Math.PI*i)*(.42+.5*Math.cos(t)+.08*Math.cos(2*t));
            sum+=2*h[i];
        }
        for(let i=0;i<=half;i++)h[i]/=sum;
        return h;
    }
    function filtered(x,i,h){
        if(!h)return x[i];
        let value=h[0]*x[i];
        if(i>=half&&i+half<x.length){
            for(let k=1;k<=half;k++)value+=h[k]*(x[i-k]+x[i+k]);
        }else for(let k=1;k<=half;k++)value+=h[k]*(x[reflect(i-k,x.length)]+x[reflect(i+k,x.length)]);
        return value;
    }
    function plan(refs,bps,rate,mode){
        // The conservative floor protects the more precise mid channel of hybrids.
        const floor=mode==='careful'?10+2*(bps>6?Math.floor(bps/10):bps):0;
        const choices=options(bps,rate).filter(k=>k>=floor),n=refs[0].length;
        if(mode==='careful')mode='auto';
        if(!choices.length&&mode==='auto')return [0];
        if(mode!=='auto'){
            if(mode!==0&&!choices.includes(mode))throw Error('Grenzfrequenz nicht verfügbar');
            return [mode];
        }
        const N=hop*2,re=new Float64Array(N),im=new Float64Array(N);
        const win=Float64Array.from(re,(_,i)=>.5-.5*Math.cos(2*Math.PI*i/N));
        const budget=[0,0,.0025,.001,.0004,.00015][minBits(bps)];
        const schedule=[];
        for(let center=0;center<n+hop;center+=hop){
            let required=0;
            for(const x of refs){
                for(let i=0;i<N;i++)re[i]=x[reflect(center-hop+i,n)]*win[i];
                im.fill(0);transform(re,im);
                let total=0,tail=0;
                for(let i=0;i<=hop;i++){
                    re[i]=(re[i]**2+im[i]**2)*((i===0||i===hop)?1:2);
                    total+=re[i];
                }
                if(total<64*N*N)continue;
                // Require a quiet stop band including the transition region.
                let bin=hop,selected=Infinity;
                for(let j=choices.length-1;j>=0;j--){
                    const cutoff=choices[j]*1000-3*rate/(2*half);
                    while(bin>=0&&bin*rate/N>=cutoff)tail+=re[bin--];
                    if(tail<=total*budget)selected=choices[j];else break;
                }
                required=Math.max(required,selected);
            }
            schedule.push(Number.isFinite(required)?required:0);
        }
        return schedule;
    }
    function bandwidth(refs,bps,rate,mode){
        const schedule=plan(refs,bps,rate,mode);
        const kernels=new Map(schedule.map(k=>[k,null]));
        for(const k of kernels.keys())if(k)kernels.set(k,taps(k,rate));
        let transitions=0,changes=0,clips=0;
        const histogram={};
        const output=refs.map(x=>new Int16Array(x.length));
        for(let base=0;base<refs[0].length;base+=hop){
            const index=schedule.length===1?0:base/hop;
            const a=schedule[index],b=schedule[index+1]??a;
            const l=kernels.get(a),r=kernels.get(b);
            histogram[a]=(histogram[a]||0)+1;
            if(a!==b)transitions++;
            for(let i=base;i<Math.min(base+hop,refs[0].length);i++){
                const mix=a===b?0:.5-.5*Math.cos(Math.PI*(i-base)/hop);
                for(let c=0;c<refs.length;c++){
                    const x=refs[c],v=filtered(x,i,l);
                    const y=Math.round(mix?v+mix*(filtered(x,i,r)-v):v);
                    if(y<-32768||y>32767)clips++;
                    const q=Math.max(-32768,Math.min(32767,y));
                    output[c][i]=q;if(q!==x[i])changes++;
                }
            }
        }
        return {output,changes,clips,histogram,transitions};
    }
    // A peak must be prominent in its own channel. Mark only isolated
    // extrema and take the strongest eligible stereo sample in a 5-sample group.
    function events(refs){
        const list=[],n=refs[0].length;
        for(let i=1;i+1<n;i++){
            let magnitude=0,channel=0;
            for(let c=0;c<refs.length;c++){
                const x=refs[c],a=Math.abs(x[i]);
                if(a<23000||a<=magnitude||a<=Math.abs(x[i-1])||a<=Math.abs(x[i+1]))continue;
                if((i>1&&a<Math.abs(x[i-2]))||(i+2<n&&a<Math.abs(x[i+2])))continue;
                let local=0,count=0;
                for(let j=Math.max(0,i-8);j<Math.min(n,i+9);j++)if(j!==i){local+=x[j]**2;count++}
                if(a*a<=1.69*(local/count+1))continue;
                magnitude=a;channel=c;
            }
            if(!magnitude)continue;
            const last=list.at(-1);
            if(last&&i-last.i<5){
                if(last.magnitude>=magnitude)continue;
                list.pop();
            }
            list.push({i,magnitude,channel});
        }
        return list;
    }
    function peaks(refs,method,marks=events(refs)){
        if(!['trim','spread'].includes(method))throw Error('Unbekannte Spitzenbehandlung');
        const output=refs.map(x=>x.slice());
        let changes=0,skipped=0;
        for(const {i,magnitude} of marks){
            const fraction=Math.min(.015,.05*(magnitude-23000)/magnitude);
            const delta=refs.map(x=>Math.round(x[i]*fraction));
            const share=delta.map(v=>Math.trunc(v/2));
            if(method==='spread'&&refs.some((x,c)=>
                Math.abs(x[i-1]+share[c])>=magnitude||Math.abs(x[i+1]+delta[c]-share[c])>=magnitude)){
                skipped++;continue;
            }
            for(let c=0;c<refs.length;c++){
                const y=output[c],d=delta[c];
                if(!d)continue;
                y[i]-=d;changes++;
                if(method==='spread'){
                    y[i-1]+=share[c];y[i+1]+=d-share[c];
                    changes+=Number(share[c]!==0)+Number(d!==share[c]);
                }
            }
        }
        return {output,changes,clips:0,skipped};
    }
    function local(refs,outs,marks,rate){
        let e=0,height=0,shift=0,moved=0,pre=0,preCount=0,maxShift=0;
        const before=Math.max(1,Math.round(.002*rate));
        for(const {i,magnitude,channel} of marks){
            const x=refs[channel],y=outs[channel];
            let power=0,target=0,peak=Math.abs(y[i]),pos=i;
            for(let j=Math.max(i-2,0);j<=Math.min(i+2,x.length-1);j++){
                power+=x[j]**2;target+=y[j]**2;
                if(Math.abs(y[j])>peak){peak=Math.abs(y[j]);pos=j}
            }
            for(let j=Math.max(0,i-before);j<i;j++){pre+=(x[j]-y[j])**2;preCount++}
            height+=Math.abs(peak-magnitude);
            shift+=Math.abs(i-pos);if(pos!==i)moved++;
            maxShift=Math.max(maxShift,Math.abs(i-pos));
            e+=Math.abs(10*Math.log10((target+1)/(power+1)));
        }
        const n=marks.length;
        return {events:n,height:n?height/n:null,shift:n?shift/n:null,moved,maxShift,
            energy:n?e/n:null,pre:preCount?pre/preCount:null};
    }
    return {options,taps,plan,bandwidth,events,peaks,local};
}
module.exports={createPreparation};
