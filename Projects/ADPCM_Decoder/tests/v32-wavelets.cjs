// Orthonormal synthesis low-pass taps and the paired 5/3 filters.
// Numerical reference and conventions (including Coiflet scaling):
// https://github.com/PyWavelets/pywt/blob/main/pywt/_extensions/c/wavelets_coeffs.template.h
// https://github.com/PyWavelets/pywt/blob/main/pywt/_extensions/c/wavelets.c
// All kernels here operate on forward dot products, not convolution order.
function wavelets32(){
    const t=Math.SQRT1_2;
    const filters={
        db1:[0.7071067811865476,0.7071067811865476],
        db2:[0.48296291314453416,0.8365163037378079,0.2241438680420134,-0.12940952255126037],
        db3:[0.33267055295008263,0.8068915093110925,0.45987750211849154,-0.13501102001025458,-0.08544127388202666,0.03522629188570953],
        db4:[0.2303778133088965,0.7148465705529157,0.6308807679298589,-0.027983769416859854,-0.18703481171909309,0.030841381835560764,0.0328830116668852,-0.010597401785069032],
        db6:[0.11154074335010947,0.49462389039845306,0.7511339080210954,0.31525035170919763,-0.22626469396543983,-0.12976686756726194,0.09750160558732304,0.027522865530305727,-0.03158203931748603,0.0005538422011614961,0.004777257510945511,-0.0010773010853084796],
        db8:[0.05441584224310401,0.31287159091429995,0.6756307362972898,0.5853546836542067,-0.015829105256349306,-0.2840155429615469,0.0004724845739132828,0.12874742662047847,-0.017369301001807547,-0.044088253930794755,0.013981027917398282,0.008746094047405777,-0.004870352993451574,-0.00039174037337694705,0.0006754494064505693,-0.00011747678412476953],
        sym4:[0.0322231006040427,-0.012603967262037833,-0.09921954357684722,0.29785779560527736,0.8037387518059161,0.49761866763201545,-0.02963552764599851,-0.07576571478927333],
        sym6:[-0.007800708325034148,0.0017677118642428036,0.04472490177066578,-0.021060292512300564,-0.07263752278646252,0.3379294217276218,0.787641141030194,0.4910559419267466,-0.048311742585633,-0.11799011114819057,0.0034907120842174702,0.015404109327027373],
        coif1:[-0.07273261951252645,0.3378976624574818,0.8525720202116004,0.3848648468648578,-0.07273261951252645,-0.015655728135791993],
        coif2:[0.01638733646320364,-0.04146493678687178,-0.0673725547237256,0.3861100668227629,0.8127236354494135,0.4170051844232391,-0.07648859907828076,-0.05943441864643109,0.02368017194684777,0.005611434819368834,-0.0018232088709110323,-0.000720549445520347],
        'bior2.2':[-t/4,t/2,1.5*t,t/2,-t/4,0]
    };
    function bank(id){
        if(!Object.hasOwn(filters,id))throw Error('Unbekannter Wavelet-Filter');
        const a=filters[id],b=id==='bior2.2'?[0,t/2,t,t/2,0,0]:a;
        const mirror=x=>x.slice().reverse().map((v,i)=>i%2?-v:v);
        return {id,a,h:mirror(b),dual:b,high:mirror(a),delay:a.length/2-1};
    }
    // Half-sample symmetry, also valid for one-sample inputs.
    function reflect(i,n){
        if(i>=0&&i<n)return i;
        i=(i%(2*n)+2*n)%(2*n);
        return i<n?i:2*n-1-i;
    }
    // Periodic two-channel transform on an even subarray. Synthesis uses
    // the dual taps and the same index origin, cancelling analysis delay.
    function split(x,start,n,y,f,inverse=false){
        const {a,h,dual,high,delay}=f,m=n/2;
        if(n%2||x===y)throw Error('Ungültiger Wavelet-Block');
        if(inverse)y.fill(0,start,start+n);
        for(let i=0;i<m;i++){
            const l=start+i,r=l+m;
            let u=0,v=0,j=2*i-delay;
            while(j<0)j+=n;
            for(let k=0;k<a.length;k++){
                if(j===n)j=0;
                if(inverse)y[start+j]+=x[l]*dual[k]+x[r]*high[k];
                else{const q=x[start+j];u+=q*a[k];v+=q*h[k]}
                j++;
            }
            if(!inverse){y[l]=u;y[r]=v}
        }
    }
    // No decimation. First detail uses adjacent samples, second detail
    // uses every other low-pass coefficient. Align both by energy centroid.
    function swt(x,n,out,low,f,periodic=false){
        const {a,h}=f;
        const mid=w=>w.reduce((s,v,i)=>s+i*v*v,0)/w.reduce((s,v)=>s+v*v,0);
        const first=Math.round(mid(h)),second=Math.floor(mid(a)+2*mid(h)+1e-8);
        const index=i=>periodic?(i+n)%n:reflect(i,n);
        for(let i=0;i<n;i++){
            let d=0,u=0;
            for(let k=0;k<a.length;k++){
                const v=x[i+k<n?i+k:index(i+k)];
                d+=h[k]*v;u+=a[k]*v;
            }
            low[i]=u;
            if(periodic)out[(i+first)%n]=d*d/2;
            else if(i+first<n)out[i+first]=d*d/2;
        }
        // Outside a finite recording reflect the original waveform before
        // filtering. Never wrap the last transient onto the first sample.
        function extended(i){
            if(i>=0&&i<n)return low[i];
            if(periodic)return low[(i+n)%n];
            let u=0;
            for(let k=0;k<a.length;k++)u+=a[k]*x[reflect(i+k,n)];
            return u;
        }
        if(!periodic)for(let i=0;i<Math.min(n,first);i++){
            let d=0;
            for(let k=0;k<h.length;k++)d+=h[k]*x[reflect(i-first+k,n)];
            out[i]=d*d/2;
        }
        for(let i=0;i<n;i++){
            let d=0,j=i-second;
            for(let k=0;k<h.length;k++,j+=2)d+=h[k]*(j>=0&&j<n?low[j]:extended(j));
            out[i]+=d*d/4;
        }
        return out;
    }
    // A mirrored guard larger than three stages of filter support keeps the
    // periodic seam out of the samples returned to the caller.
    function roundTrip(x,f,edit=null){
        if(!x.length)throw Error('Leeres PCM');
        const pad=8*f.a.length,n=Math.ceil((x.length+2*pad)/8)*8;
        const y=Float64Array.from({length:n},(_,i)=>x[reflect(i-pad,x.length)]),buf=new Float64Array(n);
        for(let m=n;m>=n/4;m/=2){split(y,0,m,buf,f);y.set(buf.subarray(0,m))}
        if(edit)edit(y,n);
        for(let m=n/4;m<=n;m*=2){split(y,0,m,buf,f,true);y.set(buf.subarray(0,m))}
        return y.slice(pad,pad+x.length);
    }
    return {bank,split,swt,roundTrip,reflect,ids:Object.keys(filters)};
}
module.exports=wavelets32();
