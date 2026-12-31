// Offline checks for V30. No source audio or external dependencies needed.
const assert=require('node:assert/strict'),fs=require('node:fs');
const {source,digest}=require('./adpx-bench.cjs'),{spacing}=require('./v30-spacing.cjs');
const worker=source('30c'),hashes={'30r':digest(source('30r')),'30c':digest(worker),'30b':digest(source('30b'))};
const readFile=f=>fs.readFileSync('tests/v30-'+f,'utf8').replace(/\r/g,'');
const info=stage=>JSON.parse(readFile(stage+'.json'));
const sum=(a,k)=>a.reduce((n,r)=>n+r[k],0);
const groups=[2,3,4,5,6,32,42,53,'all'];
const group=(a,g)=>a.filter(r=>g==='all'||parseInt(r.mode,10)===g);
const variant=(a,i)=>a.filter(r=>r.variant.endsWith('-'+i));
const f=x=>x.toFixed(7);
function read(stage,n){
    const meta=info(stage),csv=readFile(stage+'.csv');
    assert.equal(digest(csv),meta.csvSHA256,stage);
    if(stage==='adaptive-parents'){assert.equal(meta.frames,48);assert.equal(meta.bits,2)}
    else assert.equal(meta.rows,n);
    if(!meta.configs)assert.equal(meta.workerSHA256,hashes['30c']);
    else{
        assert.equal(digest(JSON.stringify([meta.base,meta.configs])),meta.configSHA256);
        for(const [id,hash] of Object.entries(meta.workerSHA256))
            assert.equal(hash,stage.includes('-spacing')?digest(spacing(worker)):hashes[id],stage);
    }
    const [head,...lines]=csv.trim().split('\n'),cols=head.split(',');
    assert.equal(lines.length,n);
    return lines.map((line,i)=>{
        const vals=line.split(',');
        assert.equal(cols.length,vals.length);
        const row=Object.fromEntries(cols.map((k,j)=>[k,vals[j]===''||isNaN(vals[j])?vals[j]:+vals[j]]));
        if(!meta.configs)return row;
        const idx=i%meta.configs.length,[version,shape,opt]=meta.configs[idx];
        assert.equal(row.variant,version+'-'+idx);
        assert.equal(row.verify,'PASS');assert.equal(row.shape,shape);
        for(const k of ['ms','snr_db','weighted_dbfs','psy_score','ms_clips','peak'])assert(Number.isFinite(row[k]));
        assert(row.ms>0&&row.verify_ms>0);
        assert.equal(row.tested,row.no_join+row.no_valid_join+row.proposed);
        assert.equal(row.accepted,row.repaired);
        assert.equal(row.whole_rejected+row.accepted,row.proposed);
        assert(row.accepted===0||row.accepted===row.proposed);
        assert(row.psy_score<=row.fast_score&&row.snr_db>=row.fast_snr);
        if(shape)assert.equal(row.feedback_checks,row.proposed+row.feedback_rejected+row.shape_rejected);
        if(stage.startsWith('06-'))return row;
        assert.equal(row.diversity,version==='30r'&&!shape?0:opt.diversity||0);
        assert.equal(row.variable_depth,+!!opt.variableDepth);
        if(!row.diversity)assert.equal(row.duplicates,0);
        if(row.diversity!==2)assert.equal(row.grouped,0);
        const counts=[2,4,6,8,12,16,32].map(h=>row['d'+h]);
        const affected=[2,3,32,42,53].includes(parseInt(row.mode,10));
        if(!row.variable_depth||!affected)assert(counts.every(x=>x===0));
        else assert(row.d2>0);
        if(!affected)assert.equal(row.duplicates+row.grouped,0);
        return row;
    });
}
const deltas=['experiment,reference,source,mode,snr_db,weighted_db,model,peak,clips,accepted,hash_changed'];
const summary=['experiment,reference,group,pairs,delta_snr_db,delta_weighted_db,delta_score,lower_weighted,higher_weighted,lower_score,higher_score,delta_clips,larger_peaks,worst_weighted_db,worst_source,worst_mode,same_bytes'];
function compare(title,a,b,opts={}){
    assert.equal(a.length,b.length);
    assert.equal(new Set(a.map(r=>r.source+'/'+r.mode+'/'+r.start)).size,a.length);
    let same=0;
    a.forEach((r,i)=>{
        const old=b[i];
        for(const k of ['source','start','mode','shape','frames','bytes','pcm_sha256','window_back','max_joins'])
            assert.equal(r[k],old[k],title+' '+k);
        const changed=r.adpx_sha256!==old.adpx_sha256;
        if(!changed){
            same++;
            for(const k of ['weighted_dbfs','snr_db','psy_score','ms_clips','peak'])assert.equal(r[k],old[k]);
        }
        if(opts.identical||[4,5,6].includes(parseInt(r.mode,10)))assert(!changed,title+' '+r.mode);
        if(opts.archive)deltas.push([title,opts.archive,r.source,r.mode,f(r.snr_db-old.snr_db),
            f(r.weighted_dbfs-old.weighted_dbfs),f(r.psy_score-old.psy_score),r.peak-old.peak,
            r.ms_clips-old.ms_clips,r.accepted-old.accepted,+changed].join(','));
    });
    if(opts.archive)for(const g of groups){
        const x=group(a,g),y=group(b,g);
        const delta=k=>x.map((r,i)=>r[k]-y[i][k]);
        const mean=k=>f((sum(x,k)-sum(y,k))/x.length);
        const w=delta('weighted_dbfs'),p=delta('psy_score'),worst=x[w.indexOf(Math.max(...w))];
        summary.push([title,opts.archive,g,x.length,mean('snr_db'),mean('weighted_dbfs'),mean('psy_score'),
            w.filter(v=>v< -1e-6).length,w.filter(v=>v>1e-6).length,p.filter(v=>v< -1e-6).length,p.filter(v=>v>1e-6).length,
            sum(x,'ms_clips')-sum(y,'ms_clips'),delta('peak').filter(v=>v>0).length,f(Math.max(...w)),
            worst.source,worst.mode,x.filter((r,i)=>r.adpx_sha256===y[i].adpx_sha256).length].join(','));
    }
    console.log(title,a.length,'byte-identical',same,'delta SNR, weighted, model',
        ...['snr_db','weighted_dbfs','psy_score'].map(k=>f((sum(a,k)-sum(b,k))/a.length)));
}
const states=read('10-states',432),depth=read('11-depth',432),neutral=read('12-internal',540);
const ref=variant(states,0);
compare('off',variant(states,1),ref,{identical:true});
compare('repeat control',variant(depth,0),ref,{identical:true});
for(const [name,data] of [['states',states],['depth',depth],['internal',neutral]])
    for(let i=1;i<info(name==='states'?'10-states':name==='depth'?'11-depth':'12-internal').configs.length;i++)
        compare(name+i,variant(data,i),variant(data,0));
const variations=read('15-spacing',432);
compare('spacing control',variant(variations,0),variant(depth,3),{identical:true});
for(let i=1;i<=3;i++)compare('spacing'+i,variant(variations,i),variant(variations,0));
const timing=read('14-timing',432);
for(const [i,expected] of [ref,variant(states,3),variant(depth,1),variant(depth,3)].entries())
    compare('timing'+i,variant(timing,i),expected,{identical:true});
const control=read('06-16-full',36);
for(const name of ['states','depth','both','internal','order3']){
    const id=name==='internal'?'06-0-full':name==='order3'?'06-3-full':'06-16-full';
    compare(name,read('13-'+name+'-full',36),id==='06-16-full'?control:read(id,36),{archive:id});
}
const releaseNeutral=read('18-neutral',216);
compare('guard disabled',variant(releaseNeutral,0),variant(neutral,3),{identical:true});
compare('guard active',variant(releaseNeutral,1),variant(neutral,3),{identical:true});
compare('guarded',read('17-release-full',36),read('06-0-full',36),{archive:'06-0-full'});
compare('spacing4',read('16-spacing-full',36),read('13-both-full',36),{archive:'13-both-full'});
const published=read('19-release-full',36);
compare('published',published,read('13-both-full',36),{identical:true});
compare('release',published,control,{archive:'06-16-full'});
// V27/V28 archives predate per-stream hashes. Only compare matching
// titles, modes, frame counts and ADPX sizes. Report their own precision.
const history=['source,mode,baseline,delta_snr_db,delta_weighted_db,delta_score,delta_clips,delta_peak'];
for(const name of ['v27-final','v28-feedback2','v28-final']){
    const [head,...lines]=fs.readFileSync('tests/all-modes-'+name+'.csv','utf8').trim().split(/\r?\n/);
    const cols=head.split(',');
    const rows=lines.map(line=>Object.fromEntries(line.split(',').map((x,i)=>[cols[i],x])));
    assert.equal(rows.length,36);
    for(const r of published){
        const b=rows.find(x=>r.source===x.source&&r.mode===x.mode);
        assert(b&&b.verify==='PASS'&&+b.frames===r.frames&&+b.bytes===r.bytes);
        history.push([r.source,r.mode,name,...['snr_db','weighted_dbfs','psy_score','ms_clips','peak'].map(key=>{
            assert(b[key]&&Number.isFinite(+b[key]));return f(r[key]-b[key]);
        })].join(','));
    }
}
const proof=read('forecast',154),cases=info('forecast');
assert.equal(sum(proof,'states'),cases.states);
const exact=proof.filter(r=>r.verify==='EXACT_CHECK');
assert.equal(sum(exact,'states'),cases.proven);
assert.equal(sum(exact,'exact_minima'),cases.wins);
assert.equal(cases.proven,1155);
assert.equal(cases.states,3234);
const parents=read('adaptive-parents',5);
assert.deepEqual(parents.map(r=>r.width),[255,256,257,512,2048]);
for(const r of parents){
    assert.equal(r.verified,'PASS');assert.equal(r.bytes_per_parent,r.width<=256?1:2);
    assert.equal(r.trace_bytes,256*r.width*(1+r.bytes_per_parent));
    assert(r.max_parent<r.width);if(r.width>256)assert(r.max_parent>255);
}
const replay=read('adaptive-replay',33),p=info('adaptive-replay');
assert(replay.every(r=>r.verify==='PASS'));
assert.equal(p.verified,sum(replay,'proposals'));
assert.equal(p.interior+p.partial,p.verified);assert.equal(p.overlaps,sum(replay,'overlaps'));
assert(p.changedBoundaries&&p.overlaps&&p.otherEnds&&p.extended);
const finalUI=info('release-ui');
assert.equal(finalUI.workerSHA256,hashes['30r']);assert.deepEqual(finalUI.errors,[]);
assert(finalUI.history.some(r=>r.variableDepth&&r.diversity===2&&r.candidates===21));
const ui=info('adaptive-ui');
assert.equal(ui.workerSHA256,hashes['30c']);assert.deepEqual(ui.errors,[]);
assert(ui.history.some(r=>r.variableDepth&&r.diversity===2&&r.candidates===21));
assert(ui.history.some(r=>!r.variableDepth&&r.diversity===0));
for(const [name,lines] of [['adaptive-deltas',deltas],['adaptive-summary',summary],['adaptive-history',history]]){
    const csv=lines.join('\n')+'\n';
    if(process.argv.includes('--write'))fs.writeFileSync('tests/v30-'+name+'.csv',csv);
    else assert.equal(readFile(name+'.csv'),csv);
}
console.log('PASS 2484 short results, 288 full results, forecast and state checks');
