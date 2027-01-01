using UnityEngine;
using static UnityEngine.Mathf;

public sealed partial class Archive52 {
    Texture2D weave63;
    Texture2D Weave63(){
        if(weave63)return weave63;
        // Fixed in clothing coordinates, so the grain follows the actor under motion.
        const int n=256;
        var pixels=new Color32[n*n];
        for(int j=0;j<n;j++)for(int i=0;i<n;i++){
            float s=Sin(i*7.7f+j*23.1f)*4313;
            float noise=s-Floor(s);
            float patches=PerlinNoise(i*.108f,j*.108f);
            float dirt=Ramp63(.35f,1,Sin(i*.36f+Sin(j*.23f))*Sin(j*.25f+noise*.7f));
            float value=.73f+.23f*noise+.15f*(patches-.5f)-.178f*dirt;
            pixels[j*n+i]=new Color(value,value*.995f,value*(1-.058f*dirt),1);
        }
        weave63=new Texture2D(n,n,TextureFormat.RGBA32,true,true){
            name="Rain-darkened fabric",filterMode=FilterMode.Point,wrapMode=TextureWrapMode.Repeat
        };
        weave63.SetPixels32(pixels);weave63.Apply(true,true);return weave63;
    }

    // Night's textured path reserves these vertex ranges for skin. Keep the
    // tracks in the fabric ranges so the same player works without a shader rebuild.
    static int ClothSlot63(int i){
        int slot=433+i;
        if(slot>=2284)slot+=92;
        if(slot>=3093)slot+=92;
        return slot;
    }
    void Patina63(Model m,int kind,Texture2D tex,byte[] raw){
        int w=tex.width,h=tex.height,stride=ClothSlot63(w-1)+1;
        if(stride>SystemInfo.maxTextureSize)return;
        var padded=new Vector4[stride];
        var track=new byte[stride*h*8];
        for(int first=0;first<w;){
            int slot=ClothSlot63(first),end=first+1;
            while(end<w&&ClothSlot63(end)==slot+end-first)end++;
            System.Array.Copy(m.weights,first,padded,slot,end-first);
            for(int f=0;f<h;f++)System.Buffer.BlockCopy(raw,8*(f*w+first),track,8*(f*stride+slot),8*(end-first));
            first=end;
        }
        var uv=m.mesh.uv;var ids=m.mesh.uv2;var colors=m.mesh.colors32;
        for(int i=0;i<ids.Length;i++){
            int old=(int)ids[i].x;Vector3 p=m.weights[old];
            ids[i].x=ClothSlot63(old);
            uv[i]=new Vector2(.48f+.44f*(p.x+.76f*p.z),.44f*(p.y+.36f*p.z));
            Color c=colors[i];
            float factor=(.72f+.28f*Ramp63(0,.48f,p.y))*1.12f;
            if(kind>=3){
                float streak=Ramp63(.45f,1,Sin(Floor(p.x*61)*.91f+p.y*3+Floor(p.z*44)));
                factor*=1.02f-.154f*streak;
                Color light=kind==5?new Color(.02f,.91f,.85f):new Color(1,.17f,.025f);
                Vector3 lens=kind==4?new Vector3(.008f,1.623f,.228f):new Vector3(.043f,1.622f,.171f);
                float spill=1-Ramp63(0,kind==4?.223f:.09f,Vector3.Distance(new Vector3(Abs(p.x),p.y,p.z),lens));
                c+=light*((1-c.a)*1.48f+spill*spill*.68f);
            }
            colors[i]=new Color(c.r*factor,c.g*factor,c.b*factor,1);
        }
        var result=new Texture2D(stride,h,TextureFormat.RGBAHalf,false,true){filterMode=FilterMode.Point,wrapMode=TextureWrapMode.Clamp};
        result.LoadRawTextureData(track);result.Apply(false,false);
        m.mesh.uv=uv;m.mesh.uv2=ids;m.mesh.colors32=colors;
        m.weights=padded;m.mat.SetFloat("_Mode",3.5f);
        m.mat.SetTexture("_Atlas",Weave63());m.mat.SetTexture("_Frames",result);
        UnityEngine.Object.Destroy(tex);
    }
}
