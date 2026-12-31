// Run from Projects/ADPCM_Decoder. Retain the original Haar fixtures and
// FFT control byte-for-byte, including the independent calibration seeds.
const fs=require('node:fs'),assert=require('node:assert/strict');
const {source,digest}=require('./adpx-bench.cjs');
const w=require('./v32-wavelets.cjs');
const file=f=>fs.readFileSync('tests/v32-'+f,'utf8').replace(/\r/g,'');
const fixture=file('haar.cjs');
const {engine,signal,rotate,peak,seedOf,n,rates}=new Function('require','module',fixture+
    '\nreturn {engine,signal,rotate,peak,seedOf,n,rates}')(require,{});
const methods=['DWT','SWT','WPT','FFT+SWT'];
function detector(method,filter){
    const fft=method.includes('FFT')?engine('FFT'):null;
    const out=new Float64Array(n),a=new Float64Array(n),b=new Float64Array(method==='WPT'||method==='DWT'?n:0);
    const memory=out.byteLength+a.byteLength+b.byteLength+(fft?.memory||0);
    function run(x,fftCache=null){
        if(method==='SWT'||method==='FFT+SWT'){
            w.swt(x,n,out,a,filter,true);
            if(fft){
                const p=fftCache||fft.run(x);
                for(let i=0;i<n;i++)out[i]=Math.sqrt(p[i]*out[i]);
            }
        }else{
            w.split(x,0,n,a,filter);
            w.split(a,0,n/2,b,filter);
            if(method==='DWT'){
                for(let i=0;i<n;i++)out[i]=a[n/2+(i>>1)]**2/2+b[n/4+(i>>2)]**2/4;
            }else{
                w.split(a,n/2,n/2,b,filter);
                for(let j=0;j<n;j+=n/4)w.split(b,j,n/4,a,filter);
                for(let i=0;i<n/8;i++){
                    let value=0;
                    for(let k=2;k<8;k++)value+=a[i+k*n/8]**2;
                    out.fill(value/8,i*8,i*8+8);
                }
            }
        }
        return out;
    }
    return {memory,run};
}
function elapsed(run,x){
    const times=[];
    for(let i=0;i<5;i++){
        const t=performance.now();
        for(let j=0;j<8;j++)run(x);
        times.push((performance.now()-t)*125);
    }
    return times.sort((a,b)=>a-b)[2];
}
function archive(name,rows,expected){
    const csv=rows.join('\n')+'\n',path='tests/v32-'+name;
    assert.equal(rows.length-1,expected);
    const meta={sha:digest(csv),worker:digest(source(31)),code:['wavelets','haar','compare'].map(f=>digest(file(f+'.cjs'))),
        rows:expected,ids:w.ids,node:process.version,timing:'median 5 x 8 warmed calls. Includes FFT for combined method'};
    if(process.argv.includes('--check')){
        const archived=file(name+'.csv'),stored=JSON.parse(file(name+'.json'));
        assert.equal(digest(archived),stored.sha);
        for(const k of ['worker','code','rows','ids'])assert.deepEqual(meta[k],stored[k]);
        const old=archived.trim().split('\n');assert.equal(rows.length,old.length);assert.equal(old[0],rows[0]);
        for(let i=1;i<rows.length;i++){
            const a=old[i].split(','),b=rows[i].split(',');
            assert.deepEqual(a.slice(0,-2),b.slice(0,-2));assert(+a.at(-2)>0);assert.equal(a.at(-1),'PASS');
        }
    }else{
        fs.writeFileSync(path+'.csv',csv);
        fs.writeFileSync(path+'.json',JSON.stringify(meta,null,2)+'\n');
    }
}
function roundTrip(){
    const log=['filter,taps,frames,case,max_error_pcm,integer_diffs,offset,median_us,verify'];
    const lengths=[1,2,7,8,9,31,32,33,255,256,257,4095,4096,4097];
    for(const id of w.ids){
        const f=w.bank(id);
        for(const n of lengths){
            const plain=Int16Array.from({length:n},(_,i)=>Math.round(32767*Math.sin(i*i*.043)));
            for(const position of ['first','center','last','sweep','max','min']){
                const x=position==='sweep'?plain:new Int16Array(n);
                if(position==='max')x.fill(32767);
                if(position==='min')x.fill(-32768);
                if(['first','center','last'].includes(position))x[position==='first'?0:position==='last'?n-1:n>>1]=32767;
                const before=x.slice(),y=w.roundTrip(x,f);
                assert.deepEqual(before,x);assert.equal(y.length,n);
                const max=Math.max(...y.map((v,i)=>Math.abs(x[i]-v)));
                const diffs=y.filter((v,i)=>Math.round(v)!==x[i]).length;
                const offset=y.indexOf(Math.max(...y))-x.indexOf(Math.max(...x));
                assert(max<1e-5);assert.equal(diffs,0);
                if(['first','center','last'].includes(position))assert.equal(offset,0);
                const us=elapsed(v=>w.roundTrip(v,f),x);
                log.push([id,f.a.length,n,position,max.toExponential(4),diffs,
                    ['first','center','last'].includes(position)?offset:'',us.toFixed(5),'PASS'].join(','));
                const low=new Float64Array(n),out=low.slice();
                w.swt(x,n,out,low,f);
                assert(out.every(Number.isFinite));
                if(position==='first'&&n>=255)assert.equal(out.at(-1),0);
                if(position==='last'&&n>=255)assert.equal(out[0],0);
                if(position==='max'||position==='min')assert(Math.max(...out)<1e-10);
            }
        }
        const src=signal(91,44100,'impulse',7).x;
        const d=detector('DWT',f).run(src),p=detector('WPT',f).run(src);
        if(id!=='bior2.2'){
            const sum=x=>x.reduce((s,v)=>s+v,0);
            assert(Math.abs(sum(d)-sum(p))<1e-6);
        }
        const swt=detector('SWT',f);
        assert.deepEqual(rotate(swt.run(src)),swt.run(rotate(src)));
    }
    archive('roundtrip',log,w.ids.length*lengths.length*6);
    console.log('PASS',log.length-1,'identity and boundary checks');
}
function compare(){
    const rows=['rate,filter,method,threshold_db,control_count,false_alarms,trials,impulse_hits,burst_hits,shifted_hits,changed_hits,mean_shift_db,peak_shift_db,typed_bytes,median_us,verify'];
    for(const rate of rates){
        const fft=engine('FFT');
        function sample(i,kind,scale,training=false){
            const {x,at}=signal(seedOf(training?4001:7229,i,rate),rate,kind,scale);
            const y=kind==='clean'?null:rotate(x);
            return {x,at,y,kind,xPower:fft.run(x).slice(),yPower:y?fft.run(y).slice():null};
        }
        const calibration=Array.from({length:256},(_,i)=>sample(i,'clean',0,true));
        const control=Array.from({length:64},(_,i)=>sample(i,'clean',0));
        const events=control.flatMap((_,i)=>[sample(i,'impulse',[4,6,9,13][i%4]),sample(i,'burst',[1.5,2.25,3,4][i%4])]);
        function check(id,method,{run,memory}){
            const limits=calibration.map(s=>peak(run(s.x,s.xPower)).db).sort((a,b)=>a-b);
            const threshold=limits[Math.ceil(.95*limits.length)-1];
            const falseAlarms=control.filter(s=>peak(run(s.x,s.xPower)).db>threshold).length;
            let changed=0,shifted=0,shift=0,maxShift=0;
            const hits={impulse:0,burst:0},tol=Math.round(.0015*rate);
            for(const s of events){
                const a=peak(run(s.x,s.xPower)),b=peak(run(s.y,s.yPower),1);
                const good=(p,start)=>p.db>threshold&&Math.abs(p.where-start)<=tol;
                const hit=good(a,s.at),moved=good(b,s.at+1);
                hits[s.kind]+=Number(hit);shifted+=Number(moved);changed+=Number(hit!==moved);
                const delta=Math.abs(b.db-a.db);shift+=delta;maxShift=Math.max(maxShift,delta);
            }
            if(method==='SWT'){assert.equal(changed,0);assert.equal(maxShift,0)}
            const us=elapsed(run,events[1].x);
            const values=[rate,id,method,threshold,64,falseAlarms,128,hits.impulse,hits.burst,shifted,changed,
                shift/128,maxShift,memory,us,'PASS'].map(x=>typeof x==='number'?+x.toFixed(7):x);
            if(method==='FFT'){
                const old=file('haar.csv').split('\n').find(x=>x.startsWith(rate+',FFT,')).split(',');
                assert.deepEqual(values.slice(3,14).map(String),old.slice(2,13));
            }
            rows.push(values.join(','));
        }
        check('none','FFT',{run:(x,p)=>p||fft.run(x),memory:fft.memory});
        for(const id of w.ids)for(const m of methods)check(id,m,detector(m,w.bank(id)));
        console.log('PASS',rate,rows.length-1,'results');
    }
    archive('comparison',rows,225);
}
if(require.main===module){roundTrip();compare()}
