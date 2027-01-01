using UnityEngine;
using static UnityEngine.Mathf;

public partial class Night52 {
    Transform mount64,receiver64,barrel64;
    float recoil64,sweep64,lock64;
    Vector3 lastAim64;
    void Deploy64(Vector3 p){
        turret=Prop(0);
        turret.transform.SetPositionAndRotation(p,Quaternion.Euler(0,rig.eulerAngles.y,0));
        if(shade){
            var contact=Instantiate(shade,turret.transform,false);
            contact.gameObject.SetActive(true);contact.GetComponent<MeshRenderer>().enabled=true;
            contact.localPosition=Vector3.up*.053f;contact.localScale=new Vector3(1.86f,1,2.4f);
        }
        mount64=turret.transform.Find("Mount");
        receiver64=mount64.Find("Receiver");barrel64=receiver64.Find("Barrel");
        life=9;gunClock=recoil64=sweep64=lock64=0;
    }
    void Sentry64(float dt){
        if((life-=dt)<=0){Destroy(turret);turret=null;return;}
        sweep64+=dt;gunClock-=dt;lock64-=dt;
        Vector3 p=mount64.position;
        Mob target=null;float best=225;
        foreach(var m in mobs){
            float d=Flat(m.pos-p).sqrMagnitude;
            if(m.hp<=0||d>=best)continue;
            var center=m.pos+Vector3.up*(m.big?1.71f:1.06f);
            if(Physics.Linecast(p,center,1,QueryTriggerInteraction.Ignore))continue;
            best=d;target=m;lastAim64=center;lock64=.20f;
        }
        var ray=turret.transform.InverseTransformDirection(lastAim64-p);
        float yawGoal=lock64>0?Atan2(ray.x,ray.z)*Rad2Deg:23.5f*Sin(sweep64*1.25f);
        float pitchGoal=lock64>0?Clamp(-Atan2(ray.y,Flat(ray).magnitude)*Rad2Deg,-30,26):-1.72f;
        mount64.localRotation=Quaternion.RotateTowards(mount64.localRotation,Quaternion.Euler(0,yawGoal,0),dt*630);
        receiver64.localRotation=Quaternion.RotateTowards(receiver64.localRotation,Quaternion.Euler(pitchGoal,0,0),dt*344);
        recoil64=Max(0,recoil64-6*dt);
        barrel64.localPosition=Vector3.back*(.07f*recoil64*recoil64);
        if(target==null||gunClock>0)return;
        Vector3 delta=lastAim64-p;
        if(Vector3.Dot(receiver64.forward,delta.normalized)<.985f)return;
        var muzzle=barrel64.TransformPoint(0,0,.895f);
        if(Physics.Linecast(p,muzzle,1)||Physics.Linecast(muzzle,lastAim64,1))return;
        recoil64=1;gunClock=boost>0?.115f:.245f;
        barrel64.localPosition=Vector3.back*.07f;
        Shot64(muzzle,lastAim64,false,true,true);
        Damage(target,(target.big?.42f:1)*Power*.61f*(1+.12f*ranks[4]),source:turret.transform.position);
        Voice59(p,"sentry",.24f);
    }
}
