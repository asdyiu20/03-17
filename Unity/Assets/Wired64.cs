using UnityEngine;
using static UnityEngine.Mathf;

// wired_fx.gd. Track the exported palm rather than a fixed point on the chest.
public partial class Night52 {
    Vector3 Focus64(){
        var frames=arc.cast[1].hand;
        var pose=Current(avatar.GetComponent<MeshRenderer>()).GetVector("_Pose");
        int a=(int)pose.x,b=(int)pose.y;
        if(a>=frames.Length||b>=frames.Length)return pos+rig.right*.29f+Vector3.up*1.1f;
        return avatar.transform.TransformPoint(Wrist64(Vector3.Lerp(frames[a],frames[b],pose.z)))+rig.forward*.09f;
    }
    void Spell64(Stroke64 shot){
        var s=fx64;float t=shot.age/shot.life,fade=1-t;
        Vector3 p=shot.a,q=shot.b,Y=Vector3.up;
        if(shot.type==Flash64.Circle){
            float radius=6*(1-Pow(fade,3));
            s.Loop(p,radius,.078f,seal64,fade,0,64);
            s.Loop(p,radius*.91f,.04f,ice64,fade,clock*.6f,36,.12f);
            for(int j=0;j<32;j++){
                var dir=new Vector3(Cos(j*PI/16),0,Sin(j*PI/16));var edge=p+dir*radius;
                s.Line(edge,edge+Y*(.14f+.61f*(j%3)*fade),.032f,seal64,fade,.25f);
                s.Line(edge,edge-dir*.34f,.038f,ice64,fade);
            }
            return;
        }
        if(shot.type==Flash64.Surge){
            for(int j=0;j<3;j++)s.Loop(p+Y*(t*1.65f+.19f*j),.27f+Sin(PI*t)*.52f,.038f,
                j==1?gold64:hot64,fade,2*t+j,16,.17f);
            return;
        }
        bool chain=shot.type==Flash64.Chain,seal=shot.type==Flash64.Seal;
        if(shot.type==Flash64.Beam&&shot.size>0)p=Focus64();
        var axis=q-p;var dirX=Vector3.Cross(axis,Y).normalized;
        int n=Clamp(CeilToInt(axis.magnitude*2.2f),5,30);
        float amp=Min(.25f,axis.magnitude*.065f)*(chain?.9f:seal?.47f:.24f);
        Color ink=seal?seal64:ice64;
        var prev=p;float w=(chain?.045f:seal?.022f:.029f)*(1-.55f*t);
        for(int i=1;i<=n;i++){
            float u=(float)i/n,seed=i*37.31f+shot.seed+Floor(t*5)*71.71f;
            Vector3 next=p+axis*u+amp*Sin(u*PI)*(dirX*Sin(seed)+Y*Cos(seed*3.4f));
            s.Light(prev,next,w,ink,1-t*t);prev=next;
        }
        if(chain)s.Loop(q,.14f+.48f*Sqrt(t),.036f,ink,fade,clock*3,12,.16f,true);
        if(seal)s.Loop(p,.13f+.38f*t,.035f,ink,fade,clock*2,12,.24f,true);
        q-=s.forward*.04f;
        s.Glow(q,(chain?.57f:.29f)*fade,ink,.74f*fade);
        for(int i=0;i<(chain?9:5);i++){
            var side=s.right*Cos(i*2.39f)+s.up*Sin(i*2.39f);
            var at=q+side*(.06f+Sqrt(t)*(.25f+.09f*(i%4)))*(chain?1:.52f)-Y*t*t*.23f;
            s.Line(at,at+side*.093f*fade,.018f,ink,fade,.1f);
        }
    }
    void Field64(){
        var s=fx64;Vector3 Y=Vector3.up;
        if(!cameraOn){
            var hand=Focus64();
            var ink=boost>0?gold64:shortGun?seal64:ice64;
            s.Glow(hand,.142f,ink,.64f);
            s.Star(hand,.028f,Color.white,.93f);
            for(int j=0;j<3;j++){
                float a=3*clock+2*PI*j/3;
                var q=hand+s.right*(.086f*Cos(a))+s.up*(.089f*Sin(a));
                s.Star(q,.012f,ink,.95f);
            }
            if(reload>0)s.Loop(hand,.127f,.013f,ink,.91f,clock*3,10,.21f,true);
        }
        foreach(var m in mobs){
            if(m.hp<=0||(pos-m.pos).sqrMagnitude>900)continue;
            if(m.mark>0){
                Vector3 marker=Skull63(m)+Y*(m.big?.68f:.47f);
                float alpha=Min(1,m.mark*2);
                for(int d=-1;d<=1;d+=2){
                    Vector3 x=(s.right+s.up*d)*.072f;
                    s.Light(marker-x,marker+x,.018f,hot64,alpha);
                }
                s.Loop(marker,.14f,.014f,hot64,alpha,clock*1.5f,12,.21f,true);
            }
            float remaining=Min(m.stun,m.bind64);
            if(remaining<=0)continue;
            float radius=m.big?.69f:.49f,height=m.big?2.54f:1.94f,a=Min(1,remaining*3.5f);
            s.Loop(m.pos+Y*.07f,radius,.044f,seal64,.9f*a,clock*.7f,16,.14f);
            s.Loop(m.pos+Y*(height*.65f+.12f*Sin(4*clock)),radius,.021f,seal64,.92f*a,-clock*.7f,12,.27f);
            for(int j=0;j<6;j++){
                float angle=clock*.7f+j*PI/3;
                Vector3 b=m.pos+new Vector3(Cos(angle),0,Sin(angle))*radius;
                s.Line(b+Y*.08f,b+Y*height,.018f,seal64,.61f*a);
                s.Star(b+Y*(height*Repeat(clock*.39f+.36f*j,1)),.039f,ice64,a);
            }
        }
        if(boost<=0)return;
        float gain=Min(1,boost*2);
        s.Loop(pos+Y*.078f,.58f,.039f,hot64,gain,clock*2,12,.23f);
        for(int i=0;i<3;i++){
            Vector3 prev=pos;
            for(int j=0;j<12;j++){
                float f=j/11f,angle=clock*4.8f+i*2*PI/3+f*1.76f;
                Vector3 b=pos+new Vector3(Cos(angle)*.48f,.15f+.98f*f+.077f*Sin(clock*5+i),Sin(angle)*.48f);
                if(j>0)s.Line(prev,b,.029f,hot64,f*gain*.73f);
                prev=b;
            }
            s.Star(prev,.033f,gold64,gain);
        }
    }
}
