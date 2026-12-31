// Compare the previous fixed 16-sample window to each new strategy.
const {main}=require('./adpx-bench.cjs');
const common={feedbackLookahead:true,mix:.5,joins:4,windowBack:16,windowEnds:4,extendWindow:true};
const before=(shape=2)=>['30b',shape,common];
const trial=(diversity=0,variableDepth=false,shape=2)=>['30c',shape,{...common,diversity,variableDepth}];
const release=(diversity,variableDepth=false,shape=2,windowBack=16)=>
    ['30r',shape,{...common,windowBack,diversity,variableDepth}];
const variants={
    '10-states':[before(),trial(),trial(1),trial(2)],
    '11-depth':[before(),trial(0,true),trial(1,true),trial(2,true)],
    '12-internal':[before(0),trial(1,false,0),trial(2,false,0),trial(0,true,0),trial(2,true,0)],
    '13-states-full':[trial(2)],
    '13-depth-full':[trial(0,true)],
    '13-both-full':[trial(2,true)],
    '13-internal-full':[['30c',0,{...common,windowBack:'auto',diversity:2,variableDepth:true}]],
    '13-order3-full':[['30c',3,{...common,windowBack:'auto',diversity:2,variableDepth:true}]],
    '14-timing':[before(),release(2),release(0,true),release(2,true)],
    '17-release-full':[release(2,true,0,'auto')],
    '18-neutral':[trial(0,true,0),release(2,true,0)],
    '19-release-full':[release(2,true)]
};
main(30,variants,['10-states','11-depth','12-internal','18-neutral']).catch(e=>{console.error(e);process.exitCode=1});
