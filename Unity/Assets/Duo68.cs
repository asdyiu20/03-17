using System.IO;
using UnityEngine;
using static UnityEngine.Mathf;

// Depot raid. The host owns the driver's phases, armour, lanes, collision and
// match result. Players animate locally and report their own weapon contacts.
public partial class Night52 {
    Mob driver68;
    Mob EnterDepot68(){
        foreach(var m in mobs)Destroy(m.obj);
        mobs.Clear();foreach(var site in nodes)Finish(site);
        population.gameObject.SetActive(false);focusCall=null;
        if(echo)Destroy(echo);if(turret)Destroy(turret);
        carrying=false;battery.SetActive(false);zone.SetActive(false);if(plane)plane.SetActive(false);
        echoLife=0;near=lockedSite=null;choices.Clear();ClearStars();Reset64();depot=true;
        Warp(new Vector3(80,0,-9.3f));Tell("Машинист   /   Перепрыгивай ударную волну");
        return Spawn(3,new Vector3(80,0,5));
    }
    GameObject partner68,prop68;
    GameObject sentry68;
    Transform mount68,receiver68,barrel68;
    Overlay64 mateSkin68;
    Vector4 upper68,lower68,wind68;
    Vector3 mate68,boss68;
    Quaternion facing68,bossFacing68;
    float mateHp68,down68,outHit68,outHurt68,credit68,hitAt68;
    int outMove68,held68,result68;
    bool touched68,head68,ended68;
    byte effect68;
    Vector3 source68,target68;
    bool receiving68;
    void BeginDuo68(int other){
        lobby68=false;StartCity(false);
        driver68=EnterDepot68();
        driver68.hp=driver68.max=3540;driver68.delay=2.3f;
        Warp(new Vector3(link68.Host?78:82,0,-8));
        mate68=new Vector3(link68.Host?82:78,0,-8);
        boss68=driver68.pos;bossFacing68=driver68.obj.transform.rotation;
        partner68=arc.cast[other].Spawn(Names[other]+" / 02");
        partner68.transform.position=mate68;facing68=Quaternion.identity;
        mateSkin68=new Overlay64((Texture2D)arc.cast[other].mat.GetTexture("_Frames"),other);
        upper68=lower68=wind68=Vector4.zero;
        held68=result68=0;ended68=false;prop68=null;effect68=0;
        mateHp68=baseHealth=hp=100;outHit68=outHurt68=down68=0;credit68=270;hitAt68=Real;
        safe=2;meds=3;gridReward=-1;damage=43;stasis=0;
        Tell("Парный рейс   /   Выживи 8 секунд, чтобы напарник вернулся");
    }
    void Result68(){
        if(ended68)return;
        ended68=true;driver68.duel.Clear();
        if(result68==1){driver68.obj.SetActive(false);Sound("seal");}
        else Sound("fall");
        Cursor.lockState=CursorLockMode.None;Cursor.visible=true;
    }
    void Down68(){
        if(down68>0)return;
        down68=8;hp=0;avatar.SetActive(false);
        if(turret)Destroy(turret);
        ClearStars();ResetCombat59();reload=fire=slash=0;
        if(!Visitor68&&mateHp68<=0)result68=2;
    }
    Vector3 Aim68(Mob m){
        if(!Duo68||mateHp68<=0)return pos;
        return down68>0||m.duel.serial%2==1?mate68:pos;
    }
    void StrikeMate68(Mob m,float u){
        if(!Duo68||touched68||mateHp68<=0)return;
        var d=m.duel;float damageTaken=0;
        float dist=Flat(mate68-m.pos).magnitude;
        if(d.move==Act.Train){
            foreach(var t in d.trains)
                if(Abs(mate68.x-t.position.x)<1.33f&&Abs(mate68.z-t.position.z)<1.46f)damageTaken=48;
        }else if(d.move==Act.Rush&&dist<1.18f)damageTaken=46;
        else if(d.move==Act.Slam&&dist<d.radius&&u==0)damageTaken=d.phase>1?65:57;
        else if(d.move==Act.Wave&&mate68.y<=.36f&&Abs(dist-Lerp(1.17f,d.radius,u))<.47f)damageTaken=37;
        if(damageTaken>0&&Clear(m.pos,mate68)){touched68=true;outHurt68=damageTaken;}
    }
    static void Put68(BinaryWriter w,Vector3 p){w.Write(p.x);w.Write(p.y);w.Write(p.z);}
    static void Put68(BinaryWriter w,Quaternion q){w.Write(q.x);w.Write(q.y);w.Write(q.z);w.Write(q.w);}
    static float Number68(BinaryReader r,float lo,float hi){
        float n=r.ReadSingle();if(!(n>=lo&&n<=hi))throw new InvalidDataException();return n;
    }
    static Vector3 Point68(BinaryReader r,float limit=128){
        return new Vector3(Number68(r,-limit,limit),Number68(r,-limit,limit),Number68(r,-limit,limit));
    }
    static Quaternion Turn68(BinaryReader r){
        return new Quaternion(Number68(r,-1.01f,1.01f),Number68(r,-1.01f,1.01f),
            Number68(r,-1.01f,1.01f),Number68(r,-1.01f,1.01f)).normalized;
    }
    static void WritePose68(BinaryWriter w,Vector4 p){
        w.Write((ushort)p.x);w.Write((ushort)p.y);w.Write(Clamp01(p.z));
    }
    static Vector4 Pose68(BinaryReader r,int rows){
        int x=r.ReadUInt16(),y=r.ReadUInt16();
        if(x>=rows||y>=rows)throw new InvalidDataException();
        return new Vector4(x,y,Number68(r,0,1),0);
    }
    void Write68(BinaryWriter w){
        Put68(w,avatar.transform.position);Put68(w,avatar.transform.rotation);w.Write(hp);
        WritePose68(w,upper68);w.Write(upper68.w);WritePose68(w,lower68);w.Write(legs64);w.Write(aimPitch64);
        Put68(w,(Vector3)wind68);w.Write(wind68.w);
        int prop=hero==1||!weapon?0:hero==2?3:shortGun?2:1;
        w.Write((byte)prop);
        if(prop>0){Put68(w,weapon.transform.localPosition);Put68(w,weapon.transform.localRotation);}
        // The mirrored sentry is visual only. Only its owner evaluates its shots.
        w.Write(turret!=null);
        if(turret){
            Put68(w,turret.transform.position);w.Write(turret.transform.eulerAngles.y);
            w.Write(mount64.localEulerAngles.y);w.Write(receiver64.localEulerAngles.x);w.Write(recoil64);
        }
        // At most one visual cue per packet. Maximum encoded size is 275 bytes.
        w.Write(effect68);
        if(effect68!=0){Put68(w,source68);Put68(w,target68);effect68=0;}
        if(Visitor68){
            w.Write(outHit68);w.Write(outMove68);w.Write(head68);return;
        }
        var m=driver68;var d=m.duel;
        w.Write(result68);w.Write(outHurt68);Put68(w,m.pos);Put68(w,m.obj.transform.rotation);
        w.Write(Max(0,m.hp));w.Write(d.phase);w.Write((int)d.state);w.Write((int)d.move);
        w.Write(d.left);w.Write(d.total);w.Write(d.radius);w.Write(d.dir);w.Write(d.armour);
        Put68(w,d.origin);Put68(w,d.target);
        w.Write(d.lanes.Count);foreach(var p in d.lanes)w.Write(p.x);
    }
    void Read68(BinaryReader r){
        var at=Point68(r);
        if(Abs(at.x-80)>14||Abs(at.z)>19||Abs(at.y)>6)throw new InvalidDataException();
        mate68=at;facing68=Turn68(r);mateHp68=Number68(r,0,200);
        int rows=mateSkin68.source.height;
        var u=Pose68(r,rows);u.w=Number68(r,0,1);var l=Pose68(r,rows);
        if(u.w>0&&(u.x<32||u.y<32))throw new InvalidDataException();
        float blend=Number68(r,0,1),aim=Number68(r,-65,65);
        Vector4 wind=Point68(r,10000000);wind.w=Number68(r,-1,1);
        wind.x=Clamp(wind.x,-2,2);wind.y=Clamp(wind.y,-2,2);
        mateSkin68.Bake(u,l,blend,aim*Deg2Rad,wind);
        var draw=partner68.GetComponent<MeshRenderer>();var block=Current(draw);
        block.SetTexture("_Frames",mateSkin68.row);block.SetVector("_Pose",Vector4.zero);draw.SetPropertyBlock(block);
        int item=r.ReadByte();if(item>3)throw new InvalidDataException();
        if(item!=held68){
            if(prop68)Destroy(prop68);held68=item;
            if(item!=0){prop68=Prop(item);prop68.transform.SetParent(partner68.transform,false);}
        }
        if(item>0){prop68.transform.localPosition=Point68(r,4);prop68.transform.localRotation=Turn68(r);}
        if(r.ReadBoolean()){
            var turretAt=Point68(r);
            float yaw=Number68(r,-1,361),pan=Number68(r,-1,361),tilt=Number68(r,-1,361);
            float kick=Number68(r,0,2);
            if(!sentry68){
                sentry68=Prop(0);mount68=sentry68.transform.Find("Mount");
                receiver68=mount68.Find("Receiver");barrel68=receiver68.Find("Barrel");
            }
            sentry68.transform.SetPositionAndRotation(turretAt,Quaternion.Euler(0,yaw,0));
            mount68.localRotation=Quaternion.Euler(0,pan,0);receiver68.localRotation=Quaternion.Euler(tilt,0,0);
            barrel68.localPosition=Vector3.back*(.07f*kick*kick);
        }else if(sentry68){Destroy(sentry68);sentry68=null;}
        int cue=r.ReadByte();
        if(cue!=0){
            var origin=Point68(r);var goal=Point68(r);
            var kind=(Flash64)(cue-1);
            if(kind!=Flash64.Beam&&kind!=Flash64.Chain&&kind!=Flash64.Shot&&kind!=Flash64.Steel)
                throw new InvalidDataException();
            receiving68=true;
            try{
                if(kind==Flash64.Shot){goal=goal.normalized;Voice59(origin,"gun",.16f);}
                Emit64(kind,origin,goal,kind==Flash64.Shot?.07f:kind==Flash64.Beam?.12f:.21f,kind==Flash64.Beam?0:1);
            }finally{receiving68=false;}
        }
        if(!Visitor68){
            float amount=Number68(r,0,450);int move=r.ReadInt32();bool head=r.ReadBoolean();
            credit68=Min(270,credit68+(Real-hitAt68)*185);hitAt68=Real;
            if(amount>0&&mateHp68>0&&result68==0&&Clear(mate68,driver68.pos)){
                amount=Min(credit68,amount);credit68-=amount;
                if(amount>0)Damage(driver68,amount,0,Clamp(move,-1,4),head,source:mate68);
            }
            if(hp<=0&&mateHp68<=0&&result68==0)result68=2;
            return;
        }
        int end=r.ReadInt32();if(end<0||end>2)throw new InvalidDataException();result68=end;
        float hit=Number68(r,0,65);boss68=Point68(r);bossFacing68=Turn68(r);
        var m=driver68;var d=m.duel;
        m.hp=Number68(r,0,3540);d.phase=Clamp(r.ReadInt32(),1,3);
        var state=(State)Clamp(r.ReadInt32(),0,4);var act=(Act)Clamp(r.ReadInt32(),0,3);
        if(state!=d.state||act!=d.move){
            if(state==State.Warning)Voice59(m.pos,"mask",.3f);
            if(state==State.Strike)Voice59(m.pos,"bash",.38f);
        }
        d.state=state;d.move=act;
        d.left=Number68(r,-120,10);d.total=Number68(r,0,10);d.radius=Number68(r,0,16);
        d.dir=Number68(r,-1,1);d.armour=Number68(r,0,5000);
        d.origin=Point68(r);d.target=Point68(r);
        int count=r.ReadInt32();if(count<0||count>3)throw new InvalidDataException();
        if(count!=d.trains.Count){
            d.Clear();for(int i=0;i<count;i++){d.trains.Add(Carriage(m));d.lanes.Add(Vector3.zero);}
        }
        for(int i=0;i<count;i++)d.lanes[i]=new Vector3(Number68(r,72,88),0,0);
        if(hit>0&&down68<=0&&result68==0)Hurt(hit,act==Act.Rush?m:null,act==Act.Train?Vector3.forward*d.dir:pos-boss68);
    }
    void Partner68(float h){
        var tr=partner68.transform;float f=1-Exp(-24*h);
        tr.SetPositionAndRotation(Vector3.Lerp(tr.position,mate68,f),Quaternion.Slerp(tr.rotation,facing68,f));
        partner68.SetActive(mateHp68>0);
    }
    void Mirror68(float h){
        var m=driver68;var d=m.duel;var from=m.pos;
        m.obj.transform.SetPositionAndRotation(Vector3.Lerp(from,boss68,1-Exp(-34*h)),bossFacing68);
        if(d.state==State.Hunt)Travel63(m,h,from);
        else{FootShade63(m,false);BossPose65(m,h);}
        if(d.state==State.Strike&&d.move==Act.Train){
            float z=Lerp(-13.4f,13.4f,1-d.left/Max(.001f,d.total))*d.dir;
            for(int j=0;j<d.trains.Count;j++){
                var t=d.trains[j];t.gameObject.SetActive(true);
                t.SetPositionAndRotation(d.lanes[j]+Vector3.forward*z,Quaternion.Euler(0,d.dir>0?0:180,0));
            }
        }
        if(turret&&down68<=0)Sentry64(h);
    }
}
