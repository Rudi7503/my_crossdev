// The report mode keeps the previous selection. The experimental mode
// reranks only candidates that passed exactly the same eligibility checks.
const {main}=require('./adpx-bench.cjs');
const params={feedbackLookahead:true,mix:.5,joins:4,windowBack:16,windowEnds:4,extendWindow:true,
    diversity:2,variableDepth:true};
const variants={
    timing:[['30r',2,params],[31,2,{...params,modelMode:'report'}]],
    choice:['report','select'].map(modelMode=>[31,4097,{...params,modelMode}])
};
main(31,variants,['choice']).catch(e=>{console.error(e);process.exitCode=1});
