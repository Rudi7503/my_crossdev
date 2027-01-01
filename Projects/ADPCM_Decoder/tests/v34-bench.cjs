const {main}=require('./adpx-bench.cjs'),{params}=require('./v33-pairs.cjs');
const variant=backend=>[34,2,{...params,backend}];
main(34,{screen:[['32b',2,params],...['js','wasm','simd'].map(variant)],'simd-full':[variant('simd')]},['screen'])
    .catch(e=>{console.error(e);process.exitCode=1});
