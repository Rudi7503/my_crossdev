// V31 E16: centered, energy-normalized error analysis. Reuse the
// existing JavaScript FFT and frequency mapping from V30.
const fs=require('node:fs'),assert=require('node:assert/strict');
const {source,digest}=require('./adpx-bench.cjs');
const worker=source('30r');
const {transform}=new Function('self',worker+'\nreturn {transform}')({});
const sizes=[128,256,512,1024,2048,4096],counts=[32,48,64];
const rates=[16000,22050,32000,44100,48000];
function analyzer(size,bands,rate){
    if(!sizes.includes(size)||!counts.includes(bands)||!Number.isFinite(rate)||rate<=0)
        throw Error('Ungültige FFT-Konfiguration');
    const half=size/2,re=new Float64Array(size),im=new Float64Array(size);
    const window=Float64Array.from(re,(_,i)=>.5-.5*Math.cos(2*Math.PI*i/size));
    const map=Uint8Array.from({length:half+1},(_,i)=>
        Math.min(bands-1,Math.floor(bands*Math.asinh(i*rate/size/600)/Math.asinh(rate/1200))));
    // Reference minus reconstruction. At the edges, divide by the energy
    // of the valid window samples only. No circular wrap or frame shifts.
    function at(reference,reconstruction,center){
        if(!reference.length||reference.length!==reconstruction.length||
            !Number.isInteger(center)||center<0||center>=reference.length)throw Error('Ungültiges Zeitfenster');
        const base=center-half;
        const lo=Math.max(0,-base),hi=Math.min(size,reference.length-base);
        let norm=0,power=0;
        re.fill(0);im.fill(0);
        for(let i=lo;i<hi;i++){
            const x=base+i,v=(reference[x]-reconstruction[x])*window[i];
            re[i]=v;norm+=window[i]*window[i];power+=v*v;
        }
        transform(re,im);
        const energy=new Float64Array(bands);
        for(let i=0;i<=half;i++){
            // Only positive frequencies below Nyquist have a mirror.
            const factor=i===0||i===half?1:2;
            energy[map[i]]+=factor*(re[i]*re[i]+im[i]*im[i])/(size*norm);
        }
        return {center,timeMs:center*1000/rate,energy,meanSquare:power/norm};
    }
    return {at,occupied:new Set(map).size};
}
module.exports={analyzer,sizes,counts,rates};
const sum=a=>a.reduce((s,v)=>s+v,0);
function distributionDistance(a,b){
    const x=sum(a),y=sum(b);
    assert(x>0&&y>0);
    return a.reduce((s,v,i)=>s+Math.abs(v/x-b[i]/y),0)/2;
}
function test(){
    const rows=['rate,fft,bands,occupied_bands,bin_hz,window_ms,impulse_half_power_ms,lead_2ms_pct,lead_5ms_pct,bass_separation,peak_energy_error,median_us,verify'];
    const n=12289,center=6144;
    const silent=new Float64Array(n),pulse=silent.slice();pulse[center]=1;
    const noise=Float64Array.from(silent,(_,i)=>((i*7919)%257)/128-1);
    const dc=new Float64Array(n).fill(1),nyquist=Float64Array.from(dc,(_,i)=>i&1?-1:1);
    const phases=[0,Math.PI/4,Math.PI/2,3*Math.PI/4];
    for(const rate of rates){
        const tones=phases.map(phi=>[110,165].map(hz=>
            Float64Array.from(silent,(_,i)=>Math.sin(2*Math.PI*hz*(i-center)/rate+phi))));
        for(const size of sizes)for(const bands of counts){
            const {at,occupied}=analyzer(size,bands,rate);
            let worst=0;
            function checked(a,b,c=center){
                const result=at(a,b,c);
                assert.equal(result.center,c);assert.equal(result.timeMs,c*1000/rate);
                const err=Math.abs(sum(result.energy)-result.meanSquare);
                assert(err<1e-10);worst=Math.max(worst,err);
                return result;
            }
            assert.equal(sum(checked(noise,noise).energy),0);
            for(const i of [0,1,center,n-2,n-1]){
                for(const input of [dc,nyquist]){
                    const measured=sum(checked(input,silent,i).energy);
                    assert(Math.abs(measured-1)<1e-10);
                }
                checked(noise,silent,i);
            }
            assert.equal(sum(checked(pulse,silent,0).energy),0);
            const peak=sum(checked(pulse,silent).energy);
            const relative=ms=>{
                const shift=Math.round(ms*rate/1000);
                const x=sum(checked(pulse,silent,center-shift).energy);
                const y=sum(checked(pulse,silent,center+shift).energy);
                assert(Math.abs(x-y)<1e-12);
                return x/peak;
            };
            const separation=sum(tones.map(([a,b])=>
                distributionDistance(checked(a,silent).energy,checked(b,silent).energy)))/phases.length;
            // Width in samples between the two half-power points of Hann².
            const halfWidth=size/Math.PI*Math.acos(2**(-.25));
            for(const d of [Math.floor(halfWidth),Math.ceil(halfWidth)]){
                const ratio=sum(checked(pulse,silent,center+d).energy)/peak;
                assert.equal(ratio>=.5,d<=halfWidth);
            }
            const times=[];
            for(let j=0;j<5;j++){
                const t=performance.now();
                for(let k=0;k<16;k++)at(noise,silent,center+3*k);
                times.push((performance.now()-t)*1000/16);
            }
            times.sort((a,b)=>a-b);
            rows.push([rate,size,bands,occupied,rate/size,size*1000/rate,2*halfWidth*1000/rate,
                100*relative(2),100*relative(5),separation,worst.toExponential(6),times[2],'PASS']
                .map(v=>typeof v==='number'?+v.toFixed(7):v).join(','));
        }
    }
    const csv=rows.join('\n')+'\n';
    assert.equal(rows.length-1,90);
    const metadata={stage:'E16',workerSHA256:digest(worker),
        scriptSHA256:digest(fs.readFileSync(__filename,'utf8').replace(/\r/g,'')),csvSHA256:digest(csv),
        rows:rows.length-1,node:process.version,rates,sizes,counts,center,frequencies:[110,165],phases:phases.length,
        timing:'synthetic diagnostics, median of 5 batches of 16 frames'};
    if(process.argv.includes('--check')){
        const archived=fs.readFileSync('tests/v31-resolution.csv','utf8').replace(/\r/g,'');
        const info=JSON.parse(fs.readFileSync('tests/v31-resolution.json','utf8'));
        assert.equal(digest(archived),info.csvSHA256);
        for(const key of ['stage','workerSHA256','scriptSHA256','rows','rates','sizes','counts','center','frequencies','phases'])
            assert.deepEqual(metadata[key],info[key],key);
        const saved=archived.trim().split('\n');
        assert.equal(saved.length,rows.length);
        assert.equal(saved[0],rows[0]);
        for(let i=1;i<rows.length;i++){
            const fields=saved[i].split(','),computed=rows[i].split(',');
            assert.equal(fields.length,computed.length);
            assert.equal(fields[12],'PASS');
            assert(Number.isFinite(+fields[11])&&+fields[11]>0);
            // Timing is machine-dependent. Allow roundoff in the energy error.
            for(let j=0;j<10;j++)assert(Math.abs(+fields[j]-computed[j])<1.1e-7);
            assert(+fields[10]>=0&&+fields[10]<1e-10);
        }
    }else{
        fs.writeFileSync('tests/v31-resolution.csv',csv);
        fs.writeFileSync('tests/v31-resolution.json',JSON.stringify(metadata,null,2)+'\n');
    }
    console.log('PASS',rows.length-1,'centered FFT configurations');
}
if(require.main===module)test();
