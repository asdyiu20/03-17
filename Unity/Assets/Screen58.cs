using UnityEngine;
using static UnityEngine.Mathf;

// Keep type at native resolution. Only the 3D picture passes through the video buffer.
public sealed class Screen58 : MonoBehaviour {
    public int preset=2;
    public bool panel;
    Material mix;
    Texture2D grain,shade;
    void Awake(){
        mix=new Material(Shader.Find("Sprites/Default"));
        var r=new System.Random(317);
        var dust=new Color32[256*256];
        for(int i=0;i<dust.Length;i++){
            int n=r.Next(100);
            dust[i]=n<55?new Color32(2,5,11,(byte)(n*1.35f)):new Color32(169,182,201,(byte)((n-55)*.76f));
        }
        grain=new Texture2D(256,256,TextureFormat.RGBA32,false){filterMode=FilterMode.Point};
        grain.SetPixels32(dust);grain.Apply(false,true);
        shade=new Texture2D(160,90,TextureFormat.RGBA32,false){wrapMode=TextureWrapMode.Clamp};
        for(int y=0;y<90;y++)for(int x=0;x<160;x++){
            float u=(x-79.5f)/80,v=(y-44.5f)/45;
            shade.SetPixel(x,y,new Color(.014f,.019f,.046f,.435f*SmoothStep(0,1,InverseLerp(.375f,.735f,.5f*Sqrt(u*u+v*v)))));
        }
        shade.Apply(false,true);
    }
    void OnDestroy(){Destroy(grain);Destroy(shade);Destroy(mix);}
    void Layer(Texture tex,Color c,float u=0,float v=0,float w=1,float h=1){
        mix.mainTexture=tex;
        if(!mix.SetPass(0))return;
        GL.Begin(GL.QUADS);GL.Color(c);
        GL.TexCoord2(u,v);GL.Vertex3(0,0,0);
        GL.TexCoord2(u+w,v);GL.Vertex3(1,0,0);
        GL.TexCoord2(u+w,v+h);GL.Vertex3(1,1,0);
        GL.TexCoord2(u,v+h);GL.Vertex3(0,1,0);
        GL.End();
    }
    void OnRenderImage(RenderTexture src,RenderTexture dest){
        if(preset==0||!mix){Graphics.Blit(src,dest);return;}
        int h=Min(src.height,preset==2?432:576);
        int w=RoundToInt(h*src.width/(float)src.height);
        var frame=RenderTexture.GetTemporary(w,h,0,RenderTextureFormat.ARGB32);
        var soft=RenderTexture.GetTemporary(Max(1,w/6),Max(1,h/6),0,RenderTextureFormat.ARGB32);
        try{
            frame.filterMode=FilterMode.Bilinear;
            soft.filterMode=FilterMode.Bilinear;
            Graphics.Blit(src,frame);
            Graphics.Blit(frame,soft);
            RenderTexture.active=frame;
            GL.PushMatrix();GL.LoadOrtho();
            float strength=preset==2?1:.54f;
            float t=Floor(Time.unscaledTime*13);
            Layer(soft,new Color(1,.93f,.95f,.055f*strength));
            Layer(shade,new Color(1,1,1,strength));
            Layer(grain,new Color(1,1,1,.195f*strength),Repeat(t*.13f,1),Repeat(t*.31f,1),w/256f,h/256f);
            GL.PopMatrix();
            frame.filterMode=preset==2?FilterMode.Point:FilterMode.Bilinear;
            Graphics.Blit(frame,dest);
        }finally{
            RenderTexture.ReleaseTemporary(soft);RenderTexture.ReleaseTemporary(frame);
        }
    }
}
