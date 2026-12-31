// Separate in-memory sweep. A multiplier of 1 is the HTML worker.
const assert=require('node:assert/strict');
const {main}=require('./adpx-bench.cjs');
function spacing(src){
    const original='diversity===2?tolerance[next[t]]:0';
    assert.equal(src.split(original).length,2);
    return src.replace(original,'diversity===2?tolerance[next[t]]*opt.distanceFactor:0');
}
module.exports={spacing};
if(require.main===module){
    const variant=distanceFactor=>['30c',2,{feedbackLookahead:true,mix:.5,joins:4,windowBack:16,
        windowEnds:4,extendWindow:true,diversity:2,variableDepth:true,distanceFactor}];
    const variants={'15-spacing':[1,1.5,2.5,4].map(variant),'16-spacing-full':[variant(4)]};
    main(30,variants,['15-spacing'],scripts=>{
        scripts['30c']=spacing(scripts['30c']);
    }).catch(e=>{console.error(e);process.exitCode=1});
}
