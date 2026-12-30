// Independent control, never used for search. FIR fit to the tabulated
// weighting of ITU-R BS.468-4, Table 1. RMS, not an ITU quasi-peak reading.
const curve=[[31.5,-29.9],[63,-23.9],[100,-19.8],[200,-13.8],[400,-7.8],
    [800,-1.9],[1000,0],[2000,5.6],[3150,9],[4000,10.5],[5000,11.7],
    [6300,12.2],[7100,12],[8000,11.4],[9000,10.1],[10000,8.1],[12500,0],
    [14000,-5.3],[16000,-11.7],[20000,-22.2],[31500,-42.7]];
function magnitude(f){
    for(let i=1;i<curve.length;i++){
        const [u,a]=curve[i-1],[v,b]=curve[i];
        if(f<=v)return 10**((a+(b-a)*Math.log(f/u)/Math.log(v/u))/20);
    }
    return 0;
}
function coefficients(rate){
    const taps=new Float64Array(65),m=1024;
    for(let j=0;j<=m;j++){
        const a=magnitude(rate*j/(2*m))/m*((j===0||j===m)?.5:1);
        for(let i=0;i<taps.length;i++)taps[i]+=a*Math.cos(Math.PI*i*j/m);
    }
    return taps;
}
function weighted(o,d){
    const h=coefficients(o.sampleRate),n=o.count,half=h.length-1;
    let sum=0;
    for(let c=0;c<o.channels;c++){
        const x=c?o.arrR:o.arrL,y=c?d.fpgaR_raw:d.fpgaL_raw;
        const err=new Float64Array(n+2*half);
        for(let i=0;i<n;i++)err[i+half]=x[i]-y[i]*32768;
        for(let i=half;i<n+half;i++){
            let z=err[i]*h[0];
            for(let j=1;j<=half;j++)z+=h[j]*(err[i-j]+err[i+j]);
            sum+=z*z;
        }
    }
    return 10*Math.log10(Math.max(1e-12,sum/(n*o.channels*32768**2)));
}
module.exports={weighted,coefficients};
