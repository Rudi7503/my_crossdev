// V30 candidates against the same fast rendering as V29.
const {main}=require('./adpx-bench.cjs');
const variant=(joins,extra={})=>[30,2,{feedbackLookahead:true,mix:.5,joins,...extra}];
const previous=[29,2,{feedbackLookahead:true,mix:.5}];
const variants={
    '01-joins':[previous,variant(1),variant(2),variant(4)],
    '01-2-full':[variant(2)],
    '01-4-full':[variant(4)],
    '02-search':[variant(4),variant(4,{allLevels:true}),...[32,64,128].map(secondBeam=>variant(4,{secondBeam}))],
    '03-timing':[previous,variant(1),variant(4)]
};
function prepare(scripts,stage){
    if(stage==='02-search')scripts[30]=require('./v30-search.cjs').withSearch(scripts[30]);
}
main(30,variants,['01-joins','02-search'],prepare).catch(e=>{console.error(e);process.exitCode=1});
