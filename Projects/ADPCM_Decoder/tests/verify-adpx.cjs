const fs=require('node:fs'), assert=require('node:assert/strict');
// Separate LSB-first decoder. Use the tables from the local C player.
const c = fs.readFileSync('ADPCM_Decoder.c','utf8');
const table = name => c.split(' '+name+'[')[1].split('{')[1].split('}')[0].split(',').map(Number);
const steps=table('step_table'), adj=[,,[-1,2],... [3,4,5,6].map(n=>table('index_table_'+n))];
function verify(o,d) {
    const file=d.adpxFile, h=new DataView(file.buffer,file.byteOffset,file.length);
    assert.equal(Buffer.from(file.slice(0,4)).toString(),'ADPX');
    assert.equal(h.getUint32(4,true),o.sampleRate);
    assert.equal(h.getUint32(11,true),o.count);
    assert.equal(file[8],o.channels);
    const mode=file[9], ms=file[10], a=mode>6?Math.floor(mode/10):mode, b=mode>6?mode%10:mode;
    assert.equal(a+(o.channels===2?b:0),o.channels===1?o.bps:o.bps>6?Math.floor(o.bps/10)+o.bps%10:2*o.bps);
    assert.equal(file.length,21+15*Math.ceil(o.count*(a+(o.channels===2?b:0))/120));
    let bit=168, pcm=[h.getInt16(15,true),h.getInt16(18,true)], ix=[file[17],file[20]];
    const clip=x=>Math.max(-32768,Math.min(x,32767));
    function next(ch,n){
        let code=0;
        for(let j=0;j<n;j++,bit++) code|=((file[bit>>3]>>(bit&7))&1)<<j;
        const sign=1<<(n-1), step=steps[ix[ch]];
        let delta=step>>(n-1);
        for(let j=0;j<n-1;j++) if(code&(1<<j)) delta+=step>>(n-2-j);
        ix[ch]=Math.max(0,Math.min(88,ix[ch]+adj[n][code&(sign-1)]));
        return pcm[ch]=clip(pcm[ch]+(code&sign?-delta:delta));
    }
    for(let i=0;i<o.count;i++){
        const x=next(0,a), y=o.channels===2?next(1,b):0;
        assert.equal(d.fpgaL_raw[i]*32768,ms?clip(x+y):x);
        if(o.channels===2) assert.equal(d.fpgaR_raw[i]*32768,ms?clip(x-y):y);
    }
    for(;bit<file.length*8;bit++) assert.equal(file[bit>>3]&(1<<(bit&7)),0);
}
module.exports={verify};
