using UnityEngine;
using static UnityEngine.Mathf;

// actor.gd: flow and expression. Evaluate in model space to preserve weapon sockets.
public partial class Night52 {
    readonly Texture2D[] lids66=new Texture2D[3];
    float blink66,flow66,wind66,sweep66,heading66;
    bool closed66,started66;
    void ResetFlow66(){
        blink66=flow66=wind66=sweep66=0;started66=false;closed66=false;
        if(avatar){
            var draw=avatar.GetComponent<MeshRenderer>();
            var block=Current(draw);
            block.SetTexture("_Face",arc.cast[hero].mat.GetTexture("_Face"));
            draw.SetPropertyBlock(block);
        }
    }
    void Flow66(float dt,float speed){
        float turn=rig.eulerAngles.y;
        float rate=started66&&dt>.0001f?DeltaAngle(heading66,turn)*Deg2Rad/dt:0;
        started66=true;heading66=turn;
        float drive=SmoothStep(0,1,InverseLerp(.15f,5.1f,speed));
        wind66=Lerp(wind66,drive,1-Exp(-dt*(drive>wind66?6.8f:4.7f)));
        sweep66=Lerp(sweep66,Clamp(rate*.051f,-.32f,.32f),1-Exp(-dt*7));
        flow66=Repeat(flow66+dt*(2.37f+wind66*7),PI*4);
        float interval=hero==2?4.47f:hero==1?5.13f:3.63f;
        blink66=Repeat(blink66+dt,interval);
        bool shut=blink66>interval-.127f&&blink66<interval-.028f;
        if(shut==closed66)return;
        if(shut&&!lids66[hero]){
            var tex=new Texture2D(2,2,TextureFormat.RGBA32,false);
            if(!tex.LoadImage(System.Convert.FromBase64String(lidArt66[hero]),true)){Destroy(tex);return;}
            tex.filterMode=FilterMode.Bilinear;tex.wrapMode=TextureWrapMode.Clamp;lids66[hero]=tex;
        }
        closed66=shut;
        var draw=avatar.GetComponent<MeshRenderer>();var block=Current(draw);
        block.SetTexture("_Face",shut?lids66[hero]:arc.cast[hero].mat.GetTexture("_Face"));
        draw.SetPropertyBlock(block);
    }
    void DisposeFlow66(){foreach(var t in lids66)if(t)Destroy(t);}
}
