// One owner per import/encode. Copy the input at most once to each lane.
// Results are consumed in reference order, with at most one pending per lane.
let nextJob=0;
function encoderJob(url,limit,budget){
    const id=++nextJob,lanes=[],started=performance.now();
    const meta={id,limit,budget,workers:1,backend:'js',copies:0};
    let stopped=false;
    const job={terminate,postMessage};
    function terminate(){
        stopped=true;
        for(const lane of lanes)lane.worker.terminate();
        URL.revokeObjectURL(url);
    }
    function send(data){
        if(stopped)return;
        if(data.type!=='progress'){
            meta.elapsed=performance.now()-started;
            data.job=meta;
        }
        job.onmessage({data});
    }
    function fail(e){
        if(!stopped)job.onerror({message:e.message||String(e)});
    }
    function create(){
        const worker=new Worker(url),lane={worker,progress:0};
        lanes.push(lane);
        worker.onerror=fail;
        worker.onmessageerror=()=>fail(Error('Worker-Daten nicht lesbar'));
        return lane;
    }
    function postMessage(data,transfer){
        const modes=layouts(data),shapes=shapeList(data.dnsFlags||0);
        const tasks=modes.flatMap(([bps,useMS])=>shapes.map(dnsFlags=>({bps,useMS,dnsFlags})));
        const perLane=32+Math.ceil(data.count*data.channels*128/1048576);
        const capacity=Math.max(1,Math.floor(budget/perLane));
        const count=Math.max(1,Math.min(limit,capacity,tasks.length));
        Object.assign(meta,{workers:count,perLane,tasks:tasks.length,requested:data.backend||'js'});
        try{
            if(count===1){
                const lane=create();
                lane.worker.onmessage=({data:d})=>{if(d.backend)meta.backend=d.backend;send(d)};
                lane.worker.postMessage(data,transfer);
                return;
            }
            for(let i=0;i<count;i++){
                const lane=create();
                lane.worker.postMessage({init:data});
                meta.copies++;
            }
            const remaining=data.modelMode==='off'?0:Number(!!data.bandwidth)+(data.peakMode==='both'?2:Number(!!data.peakMode));
            const first=1/(remaining+1);
            let consumed=0;
            function submit(i){
                if(i>=tasks.length||stopped)return;
                const lane=lanes[i%count];
                lane.pending=new Promise(resolve=>{
                    lane.worker.onmessage=({data:d})=>{
                        if(stopped)return;
                        if(d.type==='progress'){
                            lane.progress=d.percent/100;
                            send({type:'progress',percent:100*first*(consumed+lanes.reduce((s,l)=>s+l.progress,0))/tasks.length});
                        }else if(d.type==='rejected')send(d);
                        else {lane.progress=1;meta.backend=d.backend;resolve(d)}
                    };
                    lane.worker.postMessage({task:tasks[i]});
                });
            }
            for(let i=0;i<count;i++)submit(i);
            async function take(){
                const lane=lanes[consumed%count],result=await lane.pending;
                if(stopped)throw Error('Abbruch');
                lane.pending=null;lane.progress=0;
                consumed++;
                submit(consumed-1+count);
                return result;
            }
            function finish(d,winner,results){
                for(const lane of lanes.slice(1))lane.worker.terminate();
                const worker=lanes[0].worker;
                worker.onmessage=e=>send(e.data);
                worker.postMessage({finish:{d,winner,results}},[d.adpxFile.buffer,d.fpgaL_raw.buffer,d.fpgaR_raw.buffer]);
            }
            collect(data,modes,shapes,take,finish,send).catch(fail);
        }catch(e){fail(e)}
    }
    return job;
}
