// Run from Projects/ADPCM_Decoder. Keep V30's original logs immutable.
const {main}=require('./adpx-bench.cjs');
const common={feedbackLookahead:true,mix:.5,joins:4};
const fixed=[30,2,common];
const windowed=(windowBack='auto',windowEnds=4,extendWindow=true,shape=2)=>
    ['30b',shape,{...common,windowBack,windowEnds,extendWindow}];
const variants={
    '04-windows':[fixed,windowed(0),...[16,32,64,128,256,'auto'].map(n=>windowed(n))],
    '05-endings':[windowed('auto',1,false),windowed('auto',4,false),windowed('auto',1),windowed()],
    '06-2-full':[windowed()],
    '06-base3-full':[[30,3,common]],
    '06-3-full':[windowed('auto',4,true,3)],
    '06-0-full':[windowed('auto',4,true,0)],
    '06-16-full':[windowed(16)],
    '07-timing':[fixed,windowed(),windowed(16)],
    '09-horizon-full':[['30b',2,{...windowed()[2],horizon:true}]],
    '08-horizon':[windowed(),['30b',2,{...windowed()[2],horizon:true}]],
};
function prepare(scripts,stage){
    if(stage==='08-horizon'||stage==='09-horizon-full')scripts['30b']=require('./v30-horizon.cjs').withHorizon(scripts['30b']);
}
main(30,variants,['04-windows','05-endings','08-horizon'],prepare).catch(e=>{console.error(e);process.exitCode=1});
