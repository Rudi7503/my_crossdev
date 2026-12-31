// E22 laboratory candidate only. No writes to input PCM or media files.
// Compare each ADPX reconstruction AND the intermediate waveform to the
// unmodified source. No candidate-dependent reference, channel or time shift.
const fs=require('node:fs'),assert=require('node:assert/strict');
const {source,worker,digest,base}=require('./adpx-bench.cjs');
const {verify}=require('./verify-adpx.cjs');
const {weighted}=require('./weighted24.cjs');
const {roundTrip,bank}=require('./v32-wavelets.cjs');
const read=f=>fs.readFileSync(f,'utf8').replace(/\r/g,'');
const script=source(31),filter=bank('coif1'),rate=44100;
const {model31,perceptual}=new Function('self',script+'\nreturn {model31,perceptual}')({});
function soften(x){
    const t=performance.now(),pad=8*filter.a.length;
    let edits=0;
    const out=roundTrip(x,filter,(y,n)=>{
        // Only first-level details, away from the mirrored guards.
        // A 32-coefficient neighborhood estimates simultaneous masking.
        // Skip blocks with isolated peaks or strong lag-one correlation.
        for(let base=n/2+pad/2;base+32<=n/2+(pad+x.length)/2;base+=32){
            let power=0,peak=0,cross=0;
            for(let k=base;k<base+32;k++){
                const v=y[k];power+=v*v;peak=Math.max(peak,v*v);
                if(k>base)cross+=v*y[k-1];
            }
            if(power<32*16**2||peak>power*.28||Math.abs(cross)>.65*power)continue;
            const threshold=power/32*.04;
            for(let k=base;k<base+32;k++){
                const v=y[k],fraction=1-v*v/threshold;
                if(v&&fraction>0){y[k]*=1-.25*fraction*fraction;edits++}
            }
        }
    });
    let changes=0,peak=0,clips=0;
    const pcm=Int16Array.from(out,(v,i)=>{
        const value=Math.round(v);
        if(value<-32768||value>32767)clips++;
        const q=Math.max(-32768,Math.min(32767,value));
        if(q!==x[i])changes++;peak=Math.max(peak,Math.abs(q-x[i]));return q;
    });
    return {pcm,edits,changes,peak,clips,ms:performance.now()-t};
}
const frame=x=>Float32Array.from(x,v=>v/32768);
const raw=(l,r)=>({fpgaL_raw:frame(l),fpgaR_raw:frame(r)});
function score(o,d){
    const p=perceptual(d,o).metrics,v=model31.measure(o,d,p),s=v.spec;
    return {snr:10*Math.log10((s.signal+1)/(s.error+1)),weighted:weighted(o,d),legacy:p.score,score:v.score,
        pre:p.onset.preDbfs,attack:p.onset.attackDb,tonal:v.parts.tone.points};
}
const keys=['snr','weighted','legacy','score','pre','attack','tonal'];
const fields=m=>keys.map(k=>m[k]??'');
const prefix='tests/v32-soften';
const line=a=>a.map(v=>typeof v==='number'?+v.toFixed(7):v).join(',');
const dependencies=()=>[digest(script),digest(read(__filename)),digest(read('tests/v32-wavelets.cjs'))];
const sha=(l,r)=>digest(Buffer.concat([l,r].map(x=>Buffer.from(x.buffer,x.byteOffset,x.byteLength))));
function synthetic(){
    const n=8192,at=4096,result=[];
    for(const kind of ['impulse','tone','harmonics','silence','edge']){
        const x=Int16Array.from({length:n},(_,i)=>{
            const theta=2*Math.PI*i/rate;
            if(kind==='impulse')return i===at?32767:0;
            if(kind==='edge')return i===0?-32768:i===n-1?32767:0;
            if(kind==='tone')return Math.round(16000*Math.sin(6000*theta));
            if(kind==='harmonics')return Math.round(12000*Math.sin(1200*theta)+800*Math.cos(12000*theta)+300*Math.sin(18000*theta));
            return 0;
        });
        const before=x.slice(),v=soften(x);
        assert.deepEqual(x,before);assert.equal(v.pcm.length,n);
        if(['silence','impulse','edge'].includes(kind))assert.equal(v.changes,0);
        result.push({kind,changes:v.changes,peak:v.peak,clips:v.clips});
    }
    return result;
}
function validate(csv){
    const [head,...lines]=csv.trim().split('\n'),cols=head.split(',');
    const rows=lines.map(s=>{
        const values=s.split(',');assert.equal(values.length,cols.length);
        return Object.fromEntries(cols.map((k,i)=>[k,values[i]]));
    });
    assert.equal(rows.length,108);
    assert.equal(new Set(rows.map(r=>[r.source,r.start,r.mode].join('/'))).size,108);
    assert.equal(new Set(rows.map(r=>r.mode)).size,18);
    const screen=read('tests/v32-screen.csv').trim().split('\n');
    const header=screen.shift().split(',');
    for(const r of rows){
        const reference=screen.map(l=>l.split(',')).find(a=>a[0]===r.source&&a[1]===r.mode&&a[2]===r.start&&a[4]==='31-0');
        assert.equal(reference[header.indexOf('pcm_sha256')],r.pcm_sha256);
        assert.equal(reference[header.indexOf('adpx_sha256')],r.original_sha256);
        assert.equal(r.verify,'PASS');assert(+r.encode_ms>0&&+r.original_ms>0&&+r.prepare_ms>0);
        for(const k of ['snr','weighted','legacy','score','tonal'])for(const label of ['original','prepared','trial'])
            assert(r[label+'_'+k]&&Number.isFinite(+r[label+'_'+k]));
        if(+r.changed_samples===0)assert.equal(r.original_sha256,r.trial_sha256);
    }
    console.log('PASS',rows.length,'E22 pairs, both streams independently decoded, source consistency checked');
}
async function main(){
    const diagnostics=synthetic();
    if(process.argv.includes('--check')){
        const meta=JSON.parse(read(prefix+'.json')),csv=read(prefix+'.csv');
        assert.equal(digest(csv),meta.csvSHA256);
        assert.deepEqual(meta.dependencies,dependencies());assert.deepEqual(meta.synthetic,diagnostics);
        validate(csv);return;
    }
    const {decode,modes}=require('./all-modes.cjs');
    const enc=worker(script),browser=await require('playwright').chromium.launch({channel:'chrome',headless:true});
    const rows=[line(['source','mode','start','pcm_sha256','original_sha256','trial_sha256','edits','changed_samples',
        'peak_change','new_clips','prepare_ms','original_ms','encode_ms',
        ...['original','prepared','trial'].flatMap(label=>keys.map(k=>label+'_'+k)),'verify'])];
    const params={...base,count:8192,feedbackLookahead:true,mix:.5,joins:4,windowBack:16,windowEnds:4,
        extendWindow:true,diversity:2,variableDepth:true,dnsFlags:2,modelMode:'report'};
    try{
        const page=await browser.newPage();
        for(const name of ['Kakao_bei_Lotte','Satt_und_stolz']){
            const [a,b]=await decode(page,name+'.mp3');
            for(const start of [0,449621,899242]){
                const L=a.slice(start,start+8192),R=b.slice(start,start+8192);
                const M=Int16Array.from(L,(x,i)=>Math.round((x+R[i])/2));
                for(const [bps,type] of modes){
                    const mono=type==='Mono',l=mono?M:L,r=mono?new Int16Array(0):R;
                    const o={...params,channels:mono?1:2,bps,useMS:type==='MS',arrL:l,arrR:r};
                    const hash=sha(l,r),left=soften(l),right=mono?{pcm:r,edits:0,changes:0,peak:0,ms:0,clips:0}:soften(r);
                    const candidate={...o,arrL:left.pcm,arrR:right.pcm};
                    const pair=[o,candidate],d=[],times=[];
                    for(const input of pair)enc(input);
                    for(const index of rows.length%2?[0,1]:[1,0]){
                        const t=performance.now();
                        d[index]=enc(pair[index]);times[index]=performance.now()-t;
                        verify(o,d[index]);
                    }
                    assert.equal(hash,sha(l,r));assert.equal(d[0].adpxFile.length,d[1].adpxFile.length);
                    const orig=score(o,d[0]),prep=score(o,raw(left.pcm,right.pcm)),trial=score(o,d[1]);
                    assert.equal(orig.score,d[0].metrics.model31.score);
                    rows.push(line([name,bps+type,start,hash,digest(d[0].adpxFile),digest(d[1].adpxFile),
                        left.edits+right.edits,left.changes+right.changes,Math.max(left.peak,right.peak),left.clips+right.clips,
                        left.ms+right.ms,...times,...fields(orig),...fields(prep),...fields(trial),'PASS']));
                }
            }
            console.log(name,rows.length-1,'pairs');
        }
    }finally{await browser.close()}
    const csv=rows.join('\n')+'\n';
    validate(csv);
    fs.writeFileSync(prefix+'.csv',csv);
    fs.writeFileSync(prefix+'.json',JSON.stringify({dependencies:dependencies(),csvSHA256:digest(csv),rows:rows.length-1,
        node:process.version,browser:browser.version(),params,filter:filter.id,synthetic:diagnostics,
        timing:'screen, single warm pair, alternating order, separate preparation and encoding'},null,2)+'\n');
}
module.exports={soften,synthetic};
if(require.main===module)main().catch(e=>{console.error(e);process.exitCode=1});
