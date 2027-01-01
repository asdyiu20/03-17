using System.Collections.Generic;
using UnityEngine;
using static UnityEngine.Mathf;

public partial class Night52 {
    sealed class Star59{
        public Transform blade;
        public Vector3 direction;
        public float left=17;
    }
    readonly List<Star59> stars=new List<Star59>(3);
    float starDelay;
    void ClearStars(){
        foreach(var star in stars)if(star.blade)Destroy(star.blade.gameObject);
        stars.Clear();
    }
    void ThrowStars(){
        if(hero!=2||blocked||starDelay>0||cameraOn||page!=Page.Play)return;
        var ray=cam.ViewportPointToRay(new Vector3(.5f,.5f,0));
        float distance=Physics.Raycast(ray,out var hit,22,1)?hit.distance:22;
        var shoulder=pos+Vector3.up*1.29f;
        Vector3 hand=shoulder+cam.transform.right*.24f+ray.direction*.24f;
        if(Physics.Linecast(shoulder,hand,1))return;
        Vector3 line=ray.GetPoint(distance)-hand;
        if(Vector3.Dot(line,ray.direction)<.01f)return;
        starDelay=2.4f;raise=.32f;fire=.23f;rig.rotation=Quaternion.Euler(0,yaw,0);
        Sound("click",.28f);
        for(int i=-1;i<=1;i++){
            var star=new Star59{blade=new GameObject("Сюрикен").transform,direction=Quaternion.Euler(0,i*6.016f,0)*line.normalized};
            var t=star.blade;t.position=hand;t.rotation=Quaternion.LookRotation(star.direction)*Quaternion.Euler(0,0,i*23+14);
            for(int j=0;j<4;j++){
                var turn=Quaternion.Euler(0,90*j,0);
                Detail(t,turn*new Vector3(.029f,0,.076f),new Vector3(.056f,.022f,.16f),Cream).transform.localRotation=turn*Quaternion.Euler(0,-18,0);
            }
            Detail(t,Vector3.zero,new Vector3(.09f,.033f,.09f),Red);
            stars.Add(star);
        }
    }
    void StarsTick(float dt){
        starDelay=Max(0,starDelay-dt);
        for(int i=stars.Count-1;i>=0;i--){
            var star=stars[i];var blade=star.blade;
            var a=blade.position;var dir=star.direction;
            float span=Min(star.left,dt*26);
            bool wall=Physics.Raycast(a,dir,out var obstacle,span,1);
            if(wall)span=obstacle.distance;
            Mob target=null;bool head=false;
            foreach(var m in mobs){
                if(m.hp<=0)continue;
                if(!Contact63(m,new Ray(a,dir),span,out float d,out bool skull))continue;
                span=d;head=skull;target=m;
            }
            blade.position=a+dir*span;
            blade.Rotate(0,dt*1890,0);
            star.left-=span;
            if(target==null&&!wall&&star.left>.001f)continue;
            if(target!=null){Damage(target,Power*(head?1.15f:.72f),.08f,5,head);Sound("shards",.12f);}
            else if(wall&&!depot)Glass(blade.position);
            Destroy(blade.gameObject);stars.RemoveAt(i);
        }
    }
}

public partial class Night52 {
    bool charm59,wideCut,riposte,impactDue;
    float counterDelay,parryLock,chainWindow,cutDuration=.43f;
    float buffer64,pause64;
    void BladeClock64(float dt){
        float stop=hero==2&&slash>0?Min(dt,pause64):0;
        pause64-=stop;fire-=dt-stop;slash-=dt-stop;
    }
    void Buffer64(float dt,bool attackPressed,bool guardHeld){
        buffer64=Max(0,buffer64-dt);
        if(hero!=2||cameraOn||vertical>0){buffer64=0;return;}
        if(guardHeld){
            buffer64=0;
            if(slash>0&&slash<=cutDuration*.18f){
                slash=fire=pause64=0;rig.rotation=cutHeading;
            }
        }else if(attackPressed&&slash>0&&slash<.14f)buffer64=.165f;
    }
    Quaternion SlashHeading64(){
        float u=1-slash/cutDuration;
        float spin=SmoothStep(0,1,InverseLerp(.15f,.79f,u));
        return wideCut?cutHeading*Quaternion.Euler(0,360*spin,0):cutHeading;
    }
    int nextCut;
    Quaternion cutHeading;
    readonly int[] magazine59=new int[2];
    void ResetCombat59(){
        pause64=buffer64=0;
        nextCut=0;chainWindow=counterDelay=parryLock=0;guard=5;
        wideCut=riposte=impactDue=false;charm59=looted.Count>=3;
        magazine59[0]=hero==1?100:8;magazine59[1]=2;
    }
    void Swap59(){
        if(hero==2||fire>.03f||reload>0||melee>0||vertical>0)return;
        magazine59[shortGun?1:0]=ammo;shortGun=!shortGun;Equip();
        ammo=magazine59[shortGun?1:0];fire=.32f;raise=0;Sound("click");
        Tell(hero==1?(shortGun?"Веер    /    9 м":"Луч    /    15 м"):(shortGun?"Обрез    /    12 калибр":"Пистолет    /    .45"));
    }
    bool StartCut(int which,bool wide=false){
        float cost=wide?21:which==2?15:which==1?10:9;
        if(slash>0||vertical>0||energy<cost||hp<=0)return false;
        buffer64=pause64=0;
        wideCut=wide;riposte=!wide&&counterDelay>0;
        if(riposte)counterDelay=0;
        blocked=false;guard=5;combo=which;energy-=cost;
        cutDuration=(wide?.62f:which==2?.6f:which==1?.40f:.41f)*(boost>0?.72f:1);
        slash=fire=cutDuration;impactDue=true;
        nextCut=wide?0:(which+1)%3;chainWindow=slash+.55f;
        cutHeading=Quaternion.Euler(0,yaw,0);rig.rotation=cutHeading;
        Sound("bash",.23f);return true;
    }
    // blade29.gd: carry the hips forward during the commitment, never through an opponent.
    Vector3 BladeStep61(){
        if(hero!=2||slash<=0||wideCut||!impactDue||fallTime>.06f)return Vector3.zero;
        var forward=cutHeading*Vector3.forward;
        foreach(var m in mobs){
            var gap=m.pos-pos;
            if(m.hp>0&&gap.sqrMagnitude<1.5625f&&Vector3.Dot(gap,forward)>0)return Vector3.zero;
        }
        float u=1-slash/cutDuration;
        return forward*((combo==0?1.43f:combo==1?1.12f:1.94f)*Sin(PI*Clamp01((u-.1f)/.4f)));
    }
    void CutTime(float dt){
        if(hero!=2)return;
        counterDelay-=dt;parryLock-=dt;
        if((chainWindow-=dt)<=0)nextCut=0;
        if(!impactDue||slash>cutDuration*.55f)return;
        impactDue=false;
        float hit=Power*(wideCut?2.5f*(1+.12f*ranks[4]):combo==2?2.35f+.32f*ranks[3]:combo==1?1.52f:1.32f)*(riposte?1.65f:1);
        foreach(var m in mobs){
            Vector3 gap=m.pos-pos;
            if(m.hp<=0||Abs(gap.y)>1.25f||Flat(gap).magnitude>(wideCut?2.65f:2.12f)+(m.big?.68f:0))continue;
            if(!wideCut&&Vector3.Dot(Flat(gap).normalized,cutHeading*Vector3.forward)<(combo==2?.57f:.21f))continue;
            if(!Clear(pos,m.pos))continue;
            Damage(m,hit,wideCut||combo==2?.46f:0,riposte?4:wideCut?3:combo);
            pause64=combo==2?.061f:.038f;
            Emit64(Flash64.Steel,m.pos+Vector3.up,Vector3.zero,.16f);
        }
        if(wideCut)Ring(pos,2.65f,Red);
    }
    void Deflect59(Mob attacker){
        guard=5;safe=.18f;counterDelay=1.15f;energy=Min(MaxEnergy,energy+15);
        if(!attacker.big){attacker.wind=0;attacker.stun=Max(attacker.stun,1.05f);}
        var at=pos+Vector3.up*1.3f+rig.forward*.51f;
        Emit64(Flash64.Steel,at,Vector3.zero,.21f);
        Sound("seal");Tell("Парирование    /    ЛКМ    Контрудар");
    }
    void Fan59(){
        Vector3 from=Focus64();
        var forward=Flat(cam.transform.forward).normalized;
        float limit=Cos((Input.GetMouseButton(1)?22:34)*Deg2Rad);
        foreach(var m in mobs){
            var dest=m.pos+Vector3.up*1.06f;
            Vector3 gap=dest-from;
            if(m.hp<=0||gap.magnitude>9||Vector3.Dot(Flat(gap).normalized,forward)<limit||Physics.Linecast(from,dest,1))continue;
            m.mark=6;
            Damage(m,Power*Lerp(2.45f,1.12f,SmoothStep(0,1,InverseLerp(1.7f,9,gap.magnitude))),.46f);
            Emit64(Flash64.Seal,from,dest,.29f);
        }
        for(int i=-2;i<=2;i++){
            Vector3 dir=Quaternion.Euler(0,i*(Input.GetMouseButton(1)?11:17),0)*cam.transform.forward;
            float len=Physics.Raycast(from,dir,out var wall,4,1)?wall.distance:4;
            Emit64(Flash64.Seal,from,from+dir*len,.17f);
        }
        Sound("spark",.23f);
    }
    bool Upgrade59(int i){
        if(i<0||i>=ranks.Length||ranks[i]>=10||hp<=0||won)return false;
        int cost=55+35*ranks[i];
        if(souls<cost)return false;
        souls-=cost;ranks[i]++;if(i==0)baseHealth+=25;
        hp=baseHealth;energy=MaxEnergy;Sound("click");return true;
    }
}
