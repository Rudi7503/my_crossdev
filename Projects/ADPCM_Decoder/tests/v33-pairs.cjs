// V33 experiment. Apply only to the in-memory worker, never edit V32b.
const assert=require('node:assert/strict');
const {main}=require('./adpx-bench.cjs');
const params={feedbackLookahead:true,mix:.5,joins:4,windowBack:16,windowEnds:4,extendWindow:true,
    diversity:2,variableDepth:true,modelMode:'report'};
function experiment(script){
    const from=script.indexOf('                let limit=4;');
    const to=script.indexOf('                for(let j=0;j<Math.min(limit,active);j++){',from);
    assert(from>0&&to>from);
    return script.slice(0,from)+`                // Watch for high side energy and near-silent channels.
                let limit=4;
                for(let i=base;i<end;i++){
                    const left=opt.arrL[i],right=opt.arrR[i];
                    const peak=Math.max(Math.abs(left),Math.abs(right));
                    if(peak>30000){limit=8;break}
                    if(peak>2048&&(Math.abs(left-right)>peak||
                        Math.min(Math.abs(left),Math.abs(right))*8<peak)){
                        limit=bits<=3?8:6;
                    }
                }
`+script.slice(to);
}
const before=[32,2,params],after=['32b',2,params];
if(require.main===module)main(33,{pairs:[before,after],'pairs-full':[after]},[],
    scripts=>{scripts['32b']=experiment(scripts['32b'])}).catch(e=>{console.error(e);process.exitCode=1});
module.exports={experiment,params};
