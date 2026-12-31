// Run from Projects/ADPCM_Decoder. Use 04-release for new paired timings.
const bench=require('./adpx-bench.cjs');
const variants={
    '01-feedback2':[[28,2],[29,2,{feedbackLookahead:true}]],
    '02-inline':[[28,2],[29,2,{feedbackLookahead:true}]],
    '03-filters':[[29,2],...[0,.25,.5,.75,1].map(mix=>[29,256,{mix}]),...[3,4,6,8].map(mode=>[29,mode])],
    '04-release':[[28,2],[29,2,{feedbackLookahead:true}]],
    ...Object.fromEntries([0,2,1,256,512,1024,2048,3,4,6,8].map(mode=>['04-'+mode+'-full',[[29,mode,{feedbackLookahead:true,mix:.5}]]])),
    '01-full':[[29,2,{feedbackLookahead:true}]],
};
module.exports=bench;
if(require.main===module)bench.main(29,variants,['03-filters']).catch(e=>{console.error(e);process.exitCode=1});
