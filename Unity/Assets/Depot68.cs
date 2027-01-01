using UnityEngine;
using static UnityEngine.Mathf;

// depot21.gd uses eight trusses on 3.5 m centres, with every third light out.
// Z is reversed in the Unity export. Use the existing stroke batch for the dust,
// fluorescent tubes and wheel sparks. No new cameras, real-time lights or particles.
public partial class Night52 {
    static readonly Color frost68=new Color(.58f,.88f,.94f);
    void Concourse68(){
        var v=Vector3.up;
        float danger=0;
        foreach(var m in mobs){
            if(m.kind!=3||m.hp<=0)continue;
            var d=m.duel;
            if(d.state==State.Warning&&d.move==Act.Train){
                danger=.43f+.57f*Pow(Sin(d.left*11),2);
                foreach(var lane in d.lanes){
                    var start=lane-Vector3.forward*12.98f*d.dir;
                    for(int i=-1;i<=1;i+=2){
                        Vector3 lamp=start+v*.78f+Vector3.right*(.86f*i);
                        fx64.Glow(lamp,.56f,Red,.58f*danger);
                        fx64.Star(lamp,.097f,Cream,danger);
                    }
                }
            }
            if(d.state==State.Strike&&d.move==Act.Slam){
                float t=Clamp01(1-d.left/d.total);
                for(int j=0;j<20;j++){
                    var a=j*2.4f;
                    Vector3 ray=new Vector3(Cos(a),0,Sin(a));
                    var p=d.origin+ray*d.radius*t+v*(.07f+.41f*t*(1-t));
                    fx64.Line(p,p-ray*(.3f+t*.24f),.029f,Gold,.69f*(1-t),.07f);
                }
            }
        }
        fx64.Glow(new Vector3(80,6.34f,12.58f),1.25f,frost68,.13f);
        fx64.Glow(new Vector3(80,6.34f,12.56f),.23f,Red,.35f+.5f*danger);
        for(int i=0;i<8;i++)for(int s=-1;s<=1;s+=2){
            if((i+s)%3==0)continue;
            Vector3 p=new Vector3(80+4.42f*s,5.17f,12.25f-3.5f*i);
            float light=.93f+.07f*Sin(clock*3+i*8);
            if(i==4&&s==1&&flashes==1)light*=1-.64f*Pow(Max(0,Cos(clock*2.5f)),24);
            var z=Vector3.forward*1.1f;
            fx64.Line(p-z,p+z,.137f,frost68,.49f*light);
            fx64.Glow(p,.79f,frost68,.21f*light);
            var basePoint=p-v*5.11f;
            for(int j=0;j<5;j++){
                float seed=17*i+j*4.77f+s*19;
                var mote=basePoint+new Vector3(Sin(seed+clock*.33f),.18f+Repeat(seed-clock*.106f,4.8f),1.39f*Cos(3*seed+clock*.21f));
                fx64.Line(mote,mote+fx64.up*.028f,.018f,Cream,.25f*light);
            }
            var tint=Color.Lerp(frost68,Red,danger*.72f);
            for(int j=0;j<12;j++){
                var a=j*PI/6;
                var b=a+PI/6;
                var u=new Vector3(1.55f*Cos(a),0,2.52f*Sin(a));
                var w=new Vector3(1.55f*Cos(b),0,2.52f*Sin(b));
                fx64.Quad(basePoint,basePoint,basePoint+u,basePoint+w,tint,.082f*light,0);
            }
        }
        if(Duo68&&mateHp68>0&&result68==0){
            var foot=partner68.transform.position+v*.067f;
            fx64.Loop(foot,.355f,.023f,Jade,.51f,clock*.35f,18,.28f);
            var marker=foot+v*1.86f;
            fx64.Line(marker,marker+fx64.up*.085f,.01f,Jade,.79f,10);
        }
    }
    void WheelSparks68(Transform t){
        for(int s=-1;s<=1;s+=2){
            var p=t.position+t.right*(s*.98f)+Vector3.up*.123f-t.forward*.81f;
            fx64.Glow(p,.26f,Gold,.72f);
            for(int j=0;j<13;j++){
                float seed=j*3.771f+s*t.position.x;
                float age=Repeat(clock*4.4f+seed,1);
                var dir=t.right*s*(.37f+.26f*Sin(seed))-t.forward*(2.54f+Cos(5*seed));
                float lift=.42f+.28f*Cos(2*seed);
                var b=p+dir*age+Vector3.up*(age*(1-age)*lift);
                var a=b-(dir+Vector3.up*(1-2*age)*lift)*.095f;
                fx64.Line(a,b,.017f,Color.Lerp(Cream,Red,age),1-age,.15f);
            }
        }
    }
}
