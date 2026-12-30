using UnityEngine;
using System.IO;
using static UnityEngine.Mathf;

public partial class Night52 {
    Screen58 video;
    Texture2D glow58,print58,glass58,noise58,edge58,disc58;
    readonly Texture2D[] passes=new Texture2D[3];
    float switched;
    int flashes=1;
    float Real=>Time.unscaledTime;
    static Color Fade(Color c,float a){c.a=a;return c;}
    static Texture2D Raster(int w,int h,System.Func<float,float,Color> paint,bool tile=false){
        var tex=new Texture2D(w,h,TextureFormat.RGBA32,false);
        var px=new Color32[w*h];
        for(int i=0;i<px.Length;i++)px[i]=paint((i%w+.5f)/w,(i/w+.5f)/h);
        tex.SetPixels32(px);tex.Apply(false,true);
        tex.wrapMode=tile?TextureWrapMode.Repeat:TextureWrapMode.Clamp;
        return tex;
    }
    void LoadPrint(){
        video=cam.gameObject.AddComponent<Screen58>();
        var random=new System.Random(5803);
        glow58=Raster(128,128,(x,y)=>Fade(Color.white,Max(0,Exp(-5*((x-.5f)*(x-.5f)+(y-.5f)*(y-.5f))*4)-.007f)));
        glass58=Raster(256,128,(x,y)=>{
            float v=Abs(x-.31f*y-.345f);
            return Fade(Color.white,Clamp01(.11f*Exp(-v*8)+.22f*Exp(-v*85)+.09f*Exp(-Abs(v-.032f)*180)));
        });
        edge58=Raster(192,96,(x,y)=>{
            float t=Min(y,1-y);
            float a=Min(x*192+t*96-7,(1-x)*192+t*96-7);
            return Fade(Color.white,Clamp01(a*2));
        });
        disc58=Raster(32,32,(x,y)=>Fade(Color.white,Clamp01((.49f-Sqrt((x-.5f)*(x-.5f)+(y-.5f)*(y-.5f)))*32)));
        print58=Raster(256,256,(x,y)=>{
            float q=(float)random.NextDouble();
            return new Color(.73f,.84f,.89f,.019f*q+.022f*PerlinNoise(x*7,y*21)+.026f*(FloorToInt((x+y)*64)%2));
        },true);
        noise58=Raster(512,256,(x,y)=>{
            float q=(float)random.NextDouble();
            return q>.72f?new Color(.84f,.85f,.86f,(q-.72f)*.38f):new Color(.005f,.017f,.046f,q*.21f+((int)(y*256)%2)*.083f);
        },true);
        noise58.filterMode=FilterMode.Point;
        for(int i=0;i<3;i++){
            string key=new[]{"kurisu","lain","akame"}[i];
            var tex=new Texture2D(2,2,TextureFormat.RGB24,false);
            var file=Path.Combine(Application.streamingAssetsPath,"Kisaragi","Pass-"+key+".bytes");
            if(!tex.LoadImage(File.ReadAllBytes(file),true))throw new InvalidDataException(file);
            tex.wrapMode=TextureWrapMode.Clamp;passes[i]=tex;
        }
    }
    void DisposePrint(){
        foreach(var t in passes)if(t)Destroy(t);
        Destroy(print58);Destroy(noise58);Destroy(glass58);Destroy(disc58);Destroy(edge58);Destroy(glow58);
    }
    void Spot(float x,float y,float width,float height,Color c)=>RectInk(x-width*.5f,y-height*.5f,width,height,c,glow58);
    void Dot(float x,float y,float d,Color c)=>RectInk(x-d*.5f,y-d*.5f,d,d,c,disc58);
    void Shine(float x,float y,float w,Color c,float fade){
        if(flashes==0)return;
        Spot(x,y,w,9,Fade(c,.63f*fade));Spot(x,y,w*.18f,46,Fade(c,.38f*fade));Spot(x,y,w*.082f,9,Fade(White,.82f*fade));
    }
    void TexturePanel(Rect r,float opacity){
        if(Event.current.type!=EventType.Repaint)return;
        GUI.color=Fade(Color.white,opacity);
        GUI.DrawTextureWithTexCoords(r,print58,new Rect(0,0,r.width/216,r.height/216));
        GUI.color=Color.white;
    }
    void BarCode(float x,float y,float w,float h,Color c){
        for(int j=0;j<52;j++){
            float step=w/52;
            RectInk(x+j*step,y,(1+(j*13%3))*.22f*step,j%6<2?h:h*.79f,c);
        }
    }
    void Sweep(Rect r,float phase,float alpha){
        if(flashes==0||Event.current.type!=EventType.Repaint)return;
        GUI.BeginGroup(r);RectInk(-r.width+phase*2*r.width,0,r.width,r.height,Fade(Color.white,alpha),glass58);GUI.EndGroup();
    }
    void Tube(){
        if(Event.current.type!=EventType.Repaint||flashes==0)return;
        var old=GUI.matrix;GUI.matrix=Matrix4x4.identity;
        float w=Screen.width,h=Screen.height,t=Real;
        float age=Real-switched,boot=Clamp01(1-age*4.8f);
        int frame=FloorToInt(t*17);
        GUI.color=Fade(Color.white,.52f);
        GUI.DrawTextureWithTexCoords(new Rect(0,0,w,h),noise58,new Rect(Repeat(frame*.327f,1),Repeat(frame*.147f,1),w/770,h/512));
        GUI.color=Color.white;
        float q=Repeat(t*.128f,1);
        RectInk((-1+q*2)*w,0,w,h,Fade(new Color(.58f,.78f,.98f),.41f),glass58);
        float yy=h*Repeat(t*.076f,1);
        RectInk(0,yy,w,2,Fade(Jade,.055f));
        float skip=Max(boot,Repeat(t,6.1f)<.084f?.38f:0);
        if(skip>0)for(int j=0;j<6;j++){
            float y=h*Repeat(j*.283f+frame*.144f,1),x=w*Repeat(.22f*j+.457f*frame,1);
            RectInk(x,y,w*.39f,j%3+1,Fade(j%2==0?Jade:Red,.28f*skip));
            RectInk(x-12,y+4,w*.19f,3,Fade(White,.19f*skip));
        }
        GUI.matrix=old;
    }
    void Backdrop(){
        var old=GUI.matrix;GUI.matrix=Matrix4x4.identity;
        RectInk(0,0,Screen.width,Screen.height,new Color(.009f,.019f,.04f,.71f));
        GUI.matrix=old;
        Spot(170,546,840,716,Fade(Accent,.083f));
        Spot(998,117,1290,737,new Color(.22f,.45f,.68f,.12f));
    }
    void Stamp(float x,float y,Color c){
        RectInk(x,y,27,24,c,edge58);RectInk(x+4,y+4,19,10,Ink);
        RectInk(x+13,y+4,2,11,c);Dot(x+6,y+19,4,Ink);Dot(x+21,y+19,4,Ink);
        RectInk(x+4,y+25,19,2,c);RectInk(x+4,y+23,3,6,c);RectInk(x+20,y+23,3,6,c);
    }
    void RefreshUI(){
        if(page==Page.Read){if(sheet==-6)LessonCard();else if(sheet==-5)LockerScreen();else if(sheet==-4)Frequency();else if(sheet==-2)StoryBook();else DrawText();}
        else if(page==Page.Play)Hud();
        else if(page==Page.Select)Departure();
        else if(page==Page.Air)RadioPage();
        else Ticket();
    }
}
