using UnityEngine;
using static UnityEngine.Mathf;

public partial class Night52 {
    int supplies;
    void Parking(){
        supplies=0;
        foreach(var c in arc.cars){
            c.surface.colors32=c.good;c.hit=c.empty=false;c.alarm=0;
            c.lamps=new GameObject("Аварийка");temporary.Add(c.lamps);
            c.lamps.transform.SetPositionAndRotation(c.point,c.turn);c.lamps.SetActive(false);
            if(c.medical){
                c.cross=new GameObject("Полевой набор");temporary.Add(c.cross);
                c.cross.transform.SetPositionAndRotation(c.point,c.turn);
            }
            foreach(int s in new[]{-1,1}){
                foreach(int dir in new[]{-1,1})
                    Detail(c.lamps.transform,new Vector3(.61f*s,.64f,dir*2.15f),new Vector3(.228f,.087f,.024f),Gold);
                if(!c.medical)continue;
                var t=c.cross.transform;
                Detail(t,new Vector3(.89f*s,.55f,0),new Vector3(.02f,.11f,2),new Color(.12f,.33f,.29f));
                Detail(t,new Vector3(0,.625f,s*2.13f),new Vector3(.43f,.215f,.02f),Ink);
                for(int k=0;k<2;k++){
                    Detail(t,new Vector3(.926f*s,.55f,-.46f),new Vector3(.02f,k==0?.22f:.069f,k==0?.069f:.22f),Jade);
                    Detail(t,new Vector3(0,.625f,s*2.15f),new Vector3(k==0?.16f:.05f,k==0?.05f:.16f,.02f),Jade);
                }
            }
        }
    }
    void Glass(Vector3 hit){
        if(hit.y<.89f||hit.y>1.5f)return;
        foreach(var c in arc.cars){
            var local=Quaternion.Inverse(c.turn)*(hit-c.point);
            if(c.hit||Abs(local.x)>1.12f||local.z< -2.22f||local.z>1.39f)continue;
            c.hit=true;c.alarm=4.6f;c.surface.colors32=c.broken;
            Sound("shards",.27f);
            var pieces=new GameObject("Осколки");
            for(int j=0;j<17;j++){
                var bit=Detail(pieces.transform,hit,new Vector3(.028f,.009f,.056f),j%2==0?Muted:Cream);
                var rigid=bit.AddComponent<Rigidbody>();rigid.useGravity=true;
                rigid.linearVelocity=new Vector3(rng.Next(-20,21)*.1f,rng.Next(6,30)*.1f,rng.Next(-20,21)*.1f);
                rigid.angularVelocity=new Vector3(11,j,5);
            }
            Destroy(pieces,.63f);return;
        }
    }
    Vector3 Lure(Vector3 p,Vector3 original){
        float limit=144;
        if((original-p).sqrMagnitude<5.3f)return original;
        foreach(var c in arc.cars){
            if(c.alarm<=0)continue;
            var diff=p-c.point;
            if(diff.sqrMagnitude>limit)continue;
            Vector3 at=diff.sqrMagnitude<7.1f?p:c.point+diff.normalized*2.65f;
            if(!Clear(p,at))continue;
            limit=diff.sqrMagnitude;original=at;
        }
        return original;
    }
    void Traffic(float dt){
        foreach(var c in arc.cars){
            float d=(pos-c.point).sqrMagnitude;
            if(c.alarm>0){
                float old=c.alarm;c.alarm-=dt;
                c.lamps.SetActive(c.alarm>0&&Repeat(old,.68f)>.36f);
                if(c.alarm>0&&d<27*27&&Floor(old/.68f)!=Floor(c.alarm/.68f))Sound("alarm",.12f/(1+d*.008f));
            }else if(Abs(c.point.z-17.1f)<.05f)c.lamps.SetActive(Repeat(clock*.65f,1)<.34f);
            if(!c.medical||!c.hit||c.empty||d>=5.4f)continue;
            c.empty=true;c.cross.SetActive(false);supplies++;meds++;Sound("click");
            Tell(supplies==3?"Полевой набор    /    +1 аптечка, лечение даёт 65 ОЗ":"Полевой набор   "+Min(3,supplies)+" / 3    •    +1 аптечка");
        }
    }
    void CarHint(){
        if(depot||near!=null||carrying||Pickup)return;
        foreach(var c in arc.cars){
            Vector3 gap=c.point-pos;
            if(!c.medical||c.empty||gap.sqrMagnitude>72||Vector3.Dot(gap.normalized,cam.transform.forward)<.75f)continue;
            Panel(393,574,510,47,true);
            TextAt(c.hit?"Подойди к машине с крестом за аптечкой":"Разбей стекло   /   Сигнализация отвлечёт врагов",412,583,16,Jade,476);
            break;
        }
    }
}

public partial class Night52 {
    void FlashShot(Vector3 at,Vector3 end,bool wide){
        Vector3 axis=(end-at).normalized,right=cam.transform.right,up=cam.transform.up;
        float len=wide?.37f:.22f;
        Trace(at,at+len*.47f*axis,Cream,.058f,.042f);
        for(int i=0;i<4;i++){
            float a=i*PI*.5f+.31f;
            Vector3 off=(up*Cos(a)+right*Sin(a))*len*.23f;
            var fireball=Trace(at+axis*.033f,at+axis*(i==0?len:len*.54f)+off,i==0?Gold:Orange,.046f,.046f);
            fireball.GetComponent<LineRenderer>().endWidth=.002f;
        }
        if(!wide){
            var shell=Detail(new GameObject("Гильза").transform,at-axis*.145f,new Vector3(.012f,.026f,.012f),Gold);
            var obj=shell.transform.parent.gameObject;
            var rb=shell.AddComponent<Rigidbody>();rb.linearVelocity=right*1.52f+up*2.35f-axis*.75f;
            rb.angularVelocity=right*17+up*11;Destroy(obj,.82f);
        }
        if((end-at).sqrMagnitude<29*29){
            for(int i=0;i<3;i++){
                var spark=Trace(end,end-axis*.055f+right*(i-1)*.056f+up*(.039f+i*.052f),Gold,.014f,.073f);
                spark.GetComponent<LineRenderer>().endWidth=.001f;
            }
        }
    }
}
