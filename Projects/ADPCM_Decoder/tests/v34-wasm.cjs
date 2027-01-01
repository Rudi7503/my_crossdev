// Reproducible Wasm binary generator. No compiler or external runtime.
// convert(n) reads planar signed i16 L/R at 0/8192 and writes i32 M/S
// at 16384/32768. Vector callers provide a multiple of four samples.
function buildMS(vector){
    const u=n=>n<128?[n]:[128|(n&127),...u(n>>>7)];
    const section=(id,x)=>[id,...u(x.length),...x];
    const get=i=>[0x20,i],constant=x=>[0x41,x];
    const simd=op=>[0xfd,...u(op)];
    const addr=scale=>[...get(1),...constant(scale),0x74];
    const load=offset=>[...addr(1),...(vector?simd(3):[0x2e]),1,...u(offset)];
    function channel(side){
        const op=vector?simd(side?177:174):[side?0x6b:0x6a];
        return [...addr(2),...load(0),...load(8192),...op,...constant(1),
            ...(vector?simd(172):[0x75]),...(vector?simd(11):[0x36]),2,...u(side?32768:16384)];
    }
    const body=[1,1,0x7f,0x02,0x40,0x03,0x40,...get(1),...get(0),0x4f,0x0d,1,
        ...channel(false),...channel(true),...get(1),...constant(vector?4:1),0x6a,0x21,1,
        0x0c,0,0x0b,0x0b,0x0b];
    return Uint8Array.from([0,97,115,109,1,0,0,0,...section(1,[1,96,1,127,0]),...section(3,[1,0]),
        ...section(5,[1,0,1]),...section(7,[2,1,109,2,0,1,102,0,0]),...section(10,[1,...u(body.length),...body])]);
}
function msConverter(mode,modules){
    if(mode==='simd'||mode==='wasm'){
        try{
            const bytes=Uint8Array.from(atob(modules[mode]),c=>c.charCodeAt(0));
            const {m,f}=new WebAssembly.Instance(new WebAssembly.Module(bytes)).exports;
            const left=new Int16Array(m.buffer,0,4096),right=new Int16Array(m.buffer,8192,4096);
            const mid=new Int32Array(m.buffer,16384,4096),side=new Int32Array(m.buffer,32768,4096);
            return {mode,run(l,r,x,y,n){
                for(let i=0;i<n;i+=4096){
                    const count=Math.min(4096,n-i);
                    left.set(l.subarray(i,i+count));right.set(r.subarray(i,i+count));
                    f(mode==='simd'?(count+3)&~3:count);
                    x.set(mid.subarray(0,count),i);y.set(side.subarray(0,count),i);
                }
            }};
        }catch(e){if(mode==='simd')return msConverter('wasm',modules)}
    }
    return {mode:'js',run(l,r,x,y,n){
        for(let i=0;i<n;i++){x[i]=(l[i]+r[i])>>1;y[i]=(l[i]-r[i])>>1}
    }};
}
module.exports={buildMS,msConverter};
