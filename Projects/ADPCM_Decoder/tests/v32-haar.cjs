// E21, first analysis-only comparison. Synthetic error signals, no audio I/O.
// All methods estimate local power outside the lowest quarter of the band.
const fs=require('node:fs'),assert=require('node:assert/strict');
const {source,digest}=require('./adpx-bench.cjs');
const {transform}=new Function('self',source(31)+'\nreturn {transform}')({});
const {noise}=require('./v31-calibrate.cjs');
const {rates}=require('./v31-resolution.cjs');
const n=4096,N=64,hop=8;
const pilot=process.argv.includes('--pilot'),calibration=pilot?64:256;
const seedOf=(base,i,rate)=>pilot?base+i:Math.imul(base+i+rate*16,2654435761)>>>0;
const names=['FFT','DWT','SWT','WPT','FFT+SWT'];
function engine(name){
    const out=new Float64Array(n),len=name.includes('FFT')?N:0;
    const re=new Float64Array(len),im=new Float64Array(len);
    const win=Float64Array.from(re,(_,i)=>.5-.5*Math.cos(2*Math.PI*i/N));
    const packet=new Float64Array(name==='WPT'?8:0),tmp=new Float64Array(packet.length);
    const memory=out.byteLength+re.byteLength+im.byteLength+win.byteLength+packet.byteLength+tmp.byteLength;
    function run(x){
        if(x.length!==n)throw Error('Blocklänge');
        if(name.includes('FFT')){
            for(let center=0;center<n;center+=hop){
                for(let i=0;i<N;i++)re[i]=x[(center-N/2+i+n)%n]*win[i];
                im.fill(0);transform(re,im);
                let high=0;
                for(let k=N/8;k<=N/2;k++)high+=(k===N/2?1:2)*(re[k]**2+im[k]**2);
                // Sum of squared periodic Hann weights = 3N/8.
                const value=high/(N*N*3/8);
                for(let i=-hop/2;i<hop/2;i++)out[(center+i+n)%n]=value;
            }
        }
        if(name==='DWT'){
            for(let i=0;i<n;i+=4){
                const a=x[i],b=x[i+1],c=x[i+2],d=x[i+3];
                const coarse=((a+b-c-d)/4)**2;
                out[i]=out[i+1]=coarse+((a-b)/2)**2;
                out[i+2]=out[i+3]=coarse+((c-d)/2)**2;
            }
        }
        if(name==='SWT'||name==='FFT+SWT'){
            // Undecimated Haar, normalized by scale, aligned to the same grid.
            for(let i=0;i<n;i++){
                const a=x[(i+n-1)%n],b=x[i],c=x[(i+1)%n],d=x[(i+2)%n];
                const energy=((a-b)/2)**2+((a+b-c-d)/4)**2;
                out[i]=name==='SWT'?energy:Math.sqrt(out[i]*energy);
            }
        }
        if(name==='WPT'){
            for(let i=0;i<n;i+=8){
                packet.set(x.subarray(i,i+8));
                for(let len=8;len>1;len/=2){
                    for(let j=0;j<8;j+=len)for(let k=0;k<len/2;k++){
                        const a=packet[j+2*k],b=packet[j+2*k+1];
                        tmp[j+k]=(a+b)*Math.SQRT1_2;
                        tmp[j+k+len/2]=(a-b)*Math.SQRT1_2;
                    }
                    packet.set(tmp);
                }
                // Natural tree order. LL* are the two low frequency packets.
                let high=0;
                for(let k=2;k<8;k++)high+=packet[k]**2;
                out.fill(high/8,i,i+8);
            }
        }
        return out;
    }
    return {run,memory};
}
function signal(seed,rate,kind,scale){
    const next=noise(seed),phase=next()*Math.PI,at=1800+Math.floor(600*(next()+1));
    const x=Float64Array.from({length:n},(_,i)=>
        .7*Math.sin(2*Math.PI*i*430/rate+phase)+.35*Math.cos(2*Math.PI*i*830/rate)+next()+next()+next());
    if(kind==='impulse')x[at]+=scale;
    if(kind==='burst'){
        const count=Math.round(rate*.0006);
        for(let i=0;i<count;i++)x[at+i]+=scale*Math.sin((i+1)*Math.PI/(count+1))*(i&1?-1:1);
    }
    return {x,at};
}
function rotate(x){
    const y=x.slice();y[0]=x[n-1];y.set(x.subarray(0,n-1),1);return y;
}
const sum=x=>x.reduce((s,v)=>s+v,0);
function peak(values,offset=0){
    const base=sum(values.subarray(128+offset,1152+offset))/1024;
    let max=0,where=0;
    for(let i=1280+offset;i<n-128+offset;i++)if(values[i]>max){max=values[i];where=i}
    return {db:10*Math.log10(max/base),where};
}
function integrity(){
    const x=signal(17,44100,'impulse',7).x;
    const d=engine('DWT').run(x),s=engine('SWT').run(x),w=engine('WPT').run(x);
    let low=0;
    for(let i=0;i<n;i+=4)low+=sum(x.subarray(i,i+4))**2/4;
    assert(Math.abs(sum(d)+low-sum(x.map(z=>z*z)))<1e-8);
    assert(Math.abs(sum(w)-sum(d))<1e-8);
    for(let i=0;i<n;i+=8)assert(Math.abs(sum(d.subarray(i,i+8))-8*w[i])<1e-10);
    assert.deepEqual(rotate(s),engine('SWT').run(rotate(x)));
    for(const name of names){
        const {run}=engine(name);
        assert(sum(run(new Float64Array(n).fill(1)))<1e-18);
        const ny=Float64Array.from({length:n},(_,i)=>i&1?1:-1);
        assert(Math.abs(sum(run(ny))/n-1)<1e-9);
    }
}
function test(){
    integrity();
    const rows=['rate,method,threshold_db,control_count,false_alarms,trials,impulse_hits,burst_hits,shifted_hits,changed_hits,mean_shift_db,peak_shift_db,typed_bytes,median_us,verify'];
    for(const rate of rates)for(const name of names){
        const {run,memory}=engine(name);
        const limits=[];
        for(let i=0;i<calibration;i++)limits.push(peak(run(signal(seedOf(4001,i,rate),rate,'clean',0).x)).db);
        const threshold=limits.sort((a,b)=>a-b)[Math.ceil(.95*calibration)-1];
        let falseAlarms=0,shift=0,maxShift=0,changed=0,shifted=0;
        const hits={impulse:0,burst:0};
        const tol=Math.round(.0015*rate);
        for(let i=0;i<64;i++){
            const seed=seedOf(7229,i,rate);
            if(peak(run(signal(seed,rate,'clean',0).x)).db>threshold)falseAlarms++;
            for(const kind of ['impulse','burst']){
                const scale=(kind==='impulse'?[4,6,9,13]:[1.5,2.25,3,4])[i%4];
                const {x,at}=signal(seed,rate,kind,scale);
                const a=peak(run(x)),b=peak(run(rotate(x)),pilot?0:1);
                const good=(p,start)=>p.db>threshold&&Math.abs(p.where-start)<=tol;
                const hit=good(a,at),moved=good(b,at+1);
                hits[kind]+=Number(hit);shifted+=Number(moved);changed+=Number(hit!==moved);
                const delta=Math.abs(b.db-a.db);shift+=delta;maxShift=Math.max(maxShift,delta);
            }
        }
        if(!pilot&&name==='SWT'){assert.equal(maxShift,0);assert.equal(changed,0)}
        const probe=signal(17,rate,'burst',3).x,times=[];
        for(let j=0;j<5;j++){
            const start=performance.now();
            for(let k=0;k<8;k++)run(probe);
            times.push((performance.now()-start)*125);
        }
        rows.push([rate,name,threshold,64,falseAlarms,128,hits.impulse,hits.burst,shifted,changed,
            shift/128,maxShift,memory,times.sort((a,b)=>a-b)[2],'PASS']
            .map(x=>typeof x==='number'?+x.toFixed(7):x).join(','));
    }
    const csv=rows.join('\n')+'\n',path='tests/v32-haar'+(pilot?'-pilot':'');
    const meta={rows:rows.length-1,filter:'haar/db1',pilot,calibration,n,N,hop,rates,names,seedCalibration:4001,seedTest:7229,
        workerSHA256:digest(source(31)),scriptSHA256:digest(fs.readFileSync(__filename,'utf8').replace(/\r/g,'')),
        noiseSHA256:digest(noise.toString().replace(/\r/g,'')),csvSHA256:digest(csv),node:process.version,
        timing:'median of 5 batches of 8 blocks after analysis, kernel only'};
    if(process.argv.includes('--check')){
        const archived=fs.readFileSync(path+'.csv','utf8').replace(/\r/g,'');
        const info=JSON.parse(fs.readFileSync(path+'.json','utf8'));
        assert.equal(digest(archived),info.csvSHA256);
        for(const k of Object.keys(meta))if(k!=='node'&&k!=='csvSHA256')assert.deepEqual(info[k],meta[k]);
        const old=archived.trim().split('\n');assert.equal(old.length,rows.length);assert.equal(old[0],rows[0]);
        for(let i=1;i<rows.length;i++){
            const a=old[i].split(','),b=rows[i].split(',');
            assert.deepEqual(a.slice(0,13),b.slice(0,13));assert(+a[13]>0);assert.equal(a[14],'PASS');
        }
    }else{
        fs.writeFileSync(path+'.csv',csv);
        fs.writeFileSync(path+'.json',JSON.stringify(meta,null,2)+'\n');
    }
    console.log('PASS',meta.rows,'method/rate pairs, energy, stationary shift and DC/Nyquist');
}
if(require.main===module)test();
