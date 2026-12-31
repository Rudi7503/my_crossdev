const {main}=require('./adpx-bench.cjs');
const params={feedbackLookahead:true,mix:.5,joins:4,windowBack:16,windowEnds:4,extendWindow:true,
    diversity:2,variableDepth:true,modelMode:'report'};
const before=[31,2,params],v=(wavelet,shape=2)=>[32,shape,{...params,wavelet}];
const variants={
    screen:[before,v(''),v('coif1'),v('db1')],
    'off-full':[v('')],
    'coif1-full':[v('coif1')],
    'db1-full':[v('db1')],
    timing:[before,v('coif1'),v('db1')]
};
main(32,variants,['screen']).catch(e=>{console.error(e);process.exitCode=1});
