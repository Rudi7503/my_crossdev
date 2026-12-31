// Diagnostic only. Locate events exclusively in the reference, so moving
// noise in the candidate can never move the scoring windows.
const assert=require('node:assert/strict'),fs=require('node:fs');
const {source,digest}=require('./adpx-bench.cjs');
const {rates,analyzer,sizes}=require('./v31-resolution.cjs');
const samples=(rate,ms)=>Math.max(1,Math.round(ms*rate/1000));
function detect(x,rate){
    // V30 reference detector. Keep its threshold and holdoff for paired tests.
    const w=samples(rate,2),starts=[];
    let past=0,until=0;
    for(let i=0;i<x.length;i+=w){
        const end=Math.min(x.length,i+w);
        let energy=0;
        for(let j=i;j<end;j++)energy+=x[j]**2;
        if(i&&i>=until&&energy>8*(past+w*64**2)){
            const threshold=Math.max(3*Math.sqrt(past/w),.25*Math.sqrt(energy/(end-i)));
            let start=i;
            while(start<end&&Math.abs(x[start])<threshold)start++;
            if(start<end){starts.push(start);until=start+3*w}
        }
        past=energy;
    }
    return starts;
}
function windows(n,rate,starts){
    if(!Number.isFinite(rate)||rate<=0||!Number.isInteger(n)||n<1)throw Error('Ungültige Eingabe');
    const before=samples(rate,5),attack=samples(rate,4),end=samples(rate,24);
    let last=-1,stop=0;
    return starts.map((i,k)=>{
        if(!Number.isInteger(i)||i<=last||i>=n)throw Error('Ungültige Einsatzposition');
        const next=starts[k+1]??Infinity;
        const lo=Math.max(0,i-before,stop),mid=Math.min(n,i+attack,next);
        // Attack takes priority over pre-event noise, then the decay tail.
        const hi=Math.max(mid,Math.min(n,i+end,next-before));
        last=i;stop=hi;
        return {lo,start:i,mid,hi};
    });
}
// Fixed physical durations, nearest supported power of two in log space.
function fftPair(rate){
    const select=ms=>sizes.reduce((a,b)=>{
        const ideal=rate*ms/1000;
        return Math.abs(Math.log2(a/ideal))<=Math.abs(Math.log2(b/ideal))?a:b;
    });
    const short=select(6),long=select(80);
    function split(n,hz){
        const scale=Math.asinh(rate/1200);
        const index=Math.max(1,Math.min(n-1,Math.round(n*Math.asinh(hz/600)/scale)));
        return {index,hz:600*Math.sinh(index*scale/n)};
    }
    return {short,long,fast:analyzer(short,32,rate),slow:analyzer(long,64,rate),
        high:split(32,4000),bass:split(64,200)};
}
function evaluate(refs,outs,rate,starts=null,fft=null){
    if(!Number.isFinite(rate)||rate<=0||!refs.length||refs.length!==outs.length||
        (starts!==null&&starts.length!==refs.length))throw Error('Ungültige Kanäle oder Rate');
    const counts=[0,0,0],energy=[0,0,0],spec=[0,0,0,0];
    let events=0,weighted=0,peakError=0;
    const tau=samples(rate,6);
    for(let c=0;c<refs.length;c++){
        const x=refs[c],y=outs[c];
        if(!x.length||x.length!==y.length)throw Error('Ungleiche Länge');
        const onsets=starts===null?detect(x,rate):starts[c];
        for(const {lo,start,mid,hi} of windows(x.length,rate,onsets)){
            events++;
            let power=0,px=0,py=0;
            for(let i=start;i<mid;i++){
                power+=x[i]**2;
                px=Math.max(px,Math.abs(x[i]));py=Math.max(py,Math.abs(y[i]));
            }
            peakError=Math.max(peakError,Math.abs(px-py));
            // Experimental weighting only. It never removes an error.
            const strength=Math.min(1,Math.sqrt(power/(mid-start))/4096);
            for(let i=lo;i<hi;i++){
                const phase=i<start?0:i<mid?1:2;
                const e=(y[i]-x[i])**2;
                counts[phase]++;energy[phase]+=e;
                weighted+=e*(phase===0?2:phase===1?1:1-.75*strength*Math.exp(-(i-mid)/tau));
            }
            if(fft){
                for(const [j,band] of [fft.fast,fft.slow].entries()){
                    const p=band.at(x,y,start);
                    assert.equal(p.center,start);
                    spec[j]+=p.energy.reduce((a,b)=>a+b,0);
                    const bandEnergy=j?p.energy.subarray(0,fft.bass.index):p.energy.subarray(fft.high.index);
                    spec[2+j]+=bandEnergy.reduce((a,b)=>a+b,0);
                }
            }
        }
    }
    const total=counts.reduce((a,b)=>a+b,0);
    return {events,counts,energy,weighted:total?weighted/total:null,peakError:events?peakError:null,
        mean:counts.map((n,k)=>n?energy[k]/n:null),
        spectra:spec.map(v=>events&&fft?v/events:null)};
}
module.exports={detect,windows,evaluate,fftPair};
function test(){
    const rows=['rate,short_fft,long_fft,case,events,pre_samples,attack_samples,post_samples,pre_energy,attack_energy,post_energy,weighted_mse,peak_error,short_mse,long_mse,high_mse,bass_mse,median_us,verify'];
    for(const rate of rates){
        const n=samples(rate,100),at=samples(rate,40),mid=at+samples(rate,4);
        const x=new Int16Array(n),fft=fftPair(rate);
        x[at]=24576;x.fill(8192,at+1,mid);
        assert.deepEqual(detect(x,rate),[at]);
        const data={};
        const run=(label,edits,phase,level=512)=>{
            const y=x.slice();
            for(const i of edits)y[i]+=level;
            const score=()=>evaluate([x],[y],rate,null,fft);
            const s=score();data[label]=s;
            assert.equal(s.events,1);
            for(let j=0;j<3;j++)assert.equal(s.energy[j],j===phase?edits.length*level**2:0);
            assert.deepEqual(s.counts,[samples(rate,5),samples(rate,4),samples(rate,24)-samples(rate,4)]);
            const times=[];
            for(let r=0;r<5;r++){
                const t=performance.now();
                for(let z=0;z<4;z++)score();
                times.push((performance.now()-t)*250);
            }
            times.sort((a,b)=>a-b);
            rows.push([rate,fft.short,fft.long,label,s.events,...s.counts,...s.energy,s.weighted,s.peakError,
                ...s.spectra,times[2],'PASS'].map(v=>typeof v==='number'?+v.toFixed(7):v).join(','));
        };
        run('identity',[],-1);
        run('before5',[at-samples(rate,5)],0);
        run('before1',[at-samples(rate,1)],0);
        run('last_before',[at-1],0);
        run('peak',[at],1);
        run('peak_loss',[at],1,-512);
        run('last_attack',[mid-1],1);
        run('after0',[mid],2);
        run('after6',[mid+samples(rate,6)],2);
        run('after18',[mid+samples(rate,18)],2);
        run('outside_pre',[at-samples(rate,5)-1],-1);
        run('outside_post',[at+samples(rate,24)],-1);
        for(const level of [32,64,128,256])run('pre_'+level,[at-1],0,level);
        assert.equal(data.identity.weighted,0);assert.deepEqual(data.identity.spectra,[0,0,0,0]);
        for(const [total,band] of [[0,2],[1,3]]){
            assert(data.peak.spectra[band]>0&&data.peak.spectra[band]<data.peak.spectra[total]);
        }
        assert.equal(data.peak_loss.peakError,512);assert.equal(data.peak.peakError,512);
        assert.equal(data.before1.weighted,2*data.peak.weighted);
        assert.equal(data.peak_loss.weighted,data.peak.weighted);
        assert(data.after0.weighted<data.after6.weighted&&data.after6.weighted<data.after18.weighted);
        assert(data.after18.weighted<data.peak.weighted);
        assert.equal(data.before5.spectra[0],0);assert(data.before5.spectra[1]>0);
        assert.equal(data.outside_pre.weighted,0);assert.equal(data.outside_post.weighted,0);
        for(const level of [32,64,128])assert.equal(data['pre_'+level*2].weighted,4*data['pre_'+level].weighted);
        const z=new Int16Array(n);
        const none=evaluate([z],[z],rate);
        assert.equal(none.events,0);assert.equal(none.weighted,null);
        assert.deepEqual(none.mean,[null,null,null]);assert.equal(none.peakError,null);
        const edge=evaluate([x],[x],rate,[[0]],fft);
        assert.equal(edge.mean[0],null);
        const last=evaluate([x],[x],rate,[[n-1]],fft);
        assert.equal(last.mean[2],null);
        for(const starts of [[0,1,2,n-1],[0,at,at+1,mid,mid+1,n-1],[at,at+samples(rate,7)]]){
            let end=0;
            for(const w of windows(n,rate,starts)){
                assert(end<=w.lo&&w.lo<=w.start&&w.start<w.mid&&w.mid<=w.hi&&w.hi<=n);end=w.hi;
            }
        }
        assert.throws(()=>windows(n,rate,[at,at]));
        assert.throws(()=>windows(n,rate,[n]));
        assert.throws(()=>evaluate([x],[x.slice(1)],rate));
        const stereo=evaluate([x,x],[x,z],rate),mono=evaluate([x],[z],rate);
        assert.equal(stereo.events,2);assert.equal(stereo.weighted,mono.weighted/2);
    }
    const csv=rows.join('\n')+'\n',path='tests/v31-attacks';
    const meta={stage:'E17',rows:rows.length-1,workerSHA256:digest(source('30r')),
        scriptSHA256:digest(fs.readFileSync(__filename,'utf8').replace(/\r/g,'')),
        analysisSHA256:digest(fs.readFileSync('tests/v31-resolution.cjs','utf8').replace(/\r/g,'')),
        csvSHA256:digest(csv),rates,node:process.version,
        timing:'synthetic diagnostics, median of 5 batches of 4 evaluations incl. detector and FFT'};
    assert.equal(meta.rows,80);
    if(process.argv.includes('--check')){
        const archived=fs.readFileSync(path+'.csv','utf8').replace(/\r/g,'');
        const info=JSON.parse(fs.readFileSync(path+'.json','utf8'));
        assert.equal(digest(archived),info.csvSHA256);
        for(const k of ['stage','rows','workerSHA256','scriptSHA256','analysisSHA256','rates'])assert.deepEqual(meta[k],info[k]);
        const lines=archived.trim().split('\n');
        assert.equal(lines.length,rows.length);assert.equal(lines[0],rows[0]);
        for(let i=1;i<rows.length;i++){
            const fields=lines[i].split(','),test=rows[i].split(',');
            assert.equal(fields.length,test.length);
            assert.deepEqual(fields.slice(0,13),test.slice(0,13));
            for(const j of [13,14,15,16])assert(Math.abs(+fields[j]-test[j])<1.1e-7);
            assert(Number.isFinite(+fields[17])&&+fields[17]>0);
            assert.equal(fields[18],'PASS');
        }
    }else{
        fs.writeFileSync(path+'.csv',csv);
        fs.writeFileSync(path+'.json',JSON.stringify(meta,null,2)+'\n');
    }
    console.log('PASS',meta.rows,'attack placements and levels, edges, stereo and dense attacks');
}
if(require.main===module)test();
