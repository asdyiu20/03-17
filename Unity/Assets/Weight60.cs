using UnityEngine;
using static UnityEngine.Mathf;

// actor.gd: follow_through / transfer. The port uses the same fixed-step spring
// in actor space so the hand socket and all clothing follow the same motion.
public partial class Night52 {
    float springSpeed,bend,compression,sideBlend,loadBlend;
    float jumpQueue,edgeGrace,fallTime,launchSpeed61;
    float flinch65,power65;
    Vector3 shove65;
    void ResetWeight(){
        flinch65=0;
        legs64=aimPitch64=0;
        springSpeed=bend=compression=sideBlend=loadBlend=jumpQueue=edgeGrace=fallTime=launchSpeed61=0;
        if(avatar){avatar.transform.localPosition=Vector3.zero;avatar.transform.localRotation=Quaternion.identity;}
    }
    void ShiftWeight(float dt,float speed,bool air,bool ready,bool side){
        float accel=Clamp((speed-lastSpeed)/Max(dt,.0001f),-18,15);
        float demand=air?0:accel*.005f+compression*.161f+runBlend*(hero==1?.038f:.059f);
        for(float left=Min(dt,.1f);left>.00001f;){
            float h=Min(left,.008f);
            springSpeed+=((demand-bend)*252-springSpeed*24)*h;
            bend+=springSpeed*h;
            left-=h;
        }
        compression=Max(0,compression-dt*3.55f);
        float load=SmoothStep(0,1,InverseLerp(.035f,hero==1?.72f:1.04f,speed));
        if(air||ready||side)load=0;
        loadBlend=Lerp(loadBlend,load,1-Exp(-dt*(speed>lastSpeed?22:13)));
    }
    void ApplyWeight(float dt,bool ready){
        float phase=gait*2*PI;
        float dip=.071f*Sin(PI*compression)*compression;
        float roll=Sin(phase)*Lerp(.82f,1.34f,runBlend)*loadBlend;
        // The VAT already has opposing shoulder rotation. Keep the root contribution small.
        // The socket lives under the model. Neither recoil nor stagger moves the controller or reticle.
        flinch65=Max(0,flinch65-dt);
        float u=1-flinch65/.34f;
        float pulse=power65*Recoil65.Ramp(0,.14f,u)*(1-Recoil65.Ramp(.19f,.94f,u));
        var shove=rig.InverseTransformDirection(shove65)*pulse;
        float shot=hero==0?Sin(PI*Pow(Clamp01(1-kick),.56f))*kick:0;
        float rock=shove.z*(hero==1?6.7f:hero==2?4.1f:5.1f)-shot*(shortGun?3.5f:2.28f);
        var tilt=Quaternion.Euler(bend*Rad2Deg*(ready?.32f:.84f)+rock,-shove.x*3.2f,bank+roll-shove.x*5.2f+shot*.85f);
        dip+=pulse*(hero==2?.019f:.032f);
        avatar.transform.localRotation=Quaternion.Slerp(avatar.transform.localRotation,tilt,1-Exp(-dt*20));
        avatar.transform.localPosition=Vector3.down*dip;
    }
    void BufferJump(float dt,bool pressed,bool grounded){
        jumpQueue=pressed?.125f:Max(0,jumpQueue-dt);
        edgeGrace=grounded?.085f:Max(0,edgeGrace-dt);
        if(grounded){vertical=-1;jumpOrigin=pos.y;}
    }
    // street.gd distinguishes a short street jump from a higher vault by a car.
    // Probe the upper surface ahead, never the character's own layer.
    float JumpPeak(Vector3 direction){
        if(pos.y>.16f)return .78f;
        Vector3 ahead=direction.sqrMagnitude>.01f?direction:rig.forward;
        if(Physics.Raycast(pos+ahead*.85f+Vector3.up*2.15f,Vector3.down,out var deck,2.18f,1)
           &&deck.normal.y>.84f&&deck.point.y>.32f&&deck.point.y<=1.62f)return 1.64f;
        return .78f;
    }
    void MoveOnDeck(float dt,Vector3 direction){
        const float gravity=22;
        if(jumpQueue>0&&edgeGrace>0&&energy>=18&&slash<=0&&melee<=0&&reload<=0){
            vertical=launchSpeed61=Sqrt(2*gravity*JumpPeak(direction));
            jumpQueue=edgeGrace=compression=0;energy-=18;blocked=false;guard=5;
        }
        float dy=vertical*dt-.5f*gravity*dt*dt;
        vertical=Max(-22,vertical-gravity*dt);
        var hit=body.Move((travelVelocity+BladeStep61())*dt+Vector3.up*dy);
        if((hit&CollisionFlags.Above)!=0)vertical=Min(0,vertical);
        if((hit&CollisionFlags.Below)==0){fallTime+=dt;return;}
        if(fallTime>.145f&&vertical< -3.2f){
            compression=Clamp01(-vertical/6);
            bool dry=Indoors(pos)||Covered62(pos);
            Sound((dry?"dry":"wet")+rng.Next(5),.18f*compression);
            if(!dry){
                wet.Footfall(pos+rig.forward*.055f,rig.right,1.26f*compression);
                wet.Footfall(pos-rig.forward*.055f,-rig.right,1.08f*compression);
            }
        }
        vertical=-1;fallTime=launchSpeed61=0;
    }
    void BodyImpact(Vector3 at){
        Voice59(at,"fall",.37f);
        if(!Indoors(at)&&!Covered62(at))wet.Footfall(at,Vector3.zero,1.48f);
    }
}

public partial class Night52 {
    void CheckWeight60(){
        foreach(int hz in new[]{30,60,120}){
            float dt=1f/hz;
            ResetWeight();
            BufferJump(dt,true,true);
            Verify56(jumpQueue>0&&edgeGrace>0,"takeoff");
            for(int i=0;i<hz/5;i++)BufferJump(dt,false,false);
            Verify56(jumpQueue==0&&edgeGrace==0,"no mid-air jump");
            BufferJump(dt,true,false);BufferJump(dt,false,true);
            Verify56(jumpQueue>0&&edgeGrace>0,"queued landing jump");
            compression=1;lastSpeed=0;
            for(int i=0;i<hz;i++){
                ShiftWeight(dt,0,false,false,false);ApplyWeight(dt,false);
                if(i==hz/10)Verify56(avatar.transform.localPosition.y<-.02f,"compression");
            }
            Verify56(Abs(bend)<.002f&&compression==0,"spring settles");
        }
        ResetWeight();
        Debug.Log("CONTACT OK / landing, jump buffer and recovery at 30, 60 and 120 Hz");
    }
}

public partial class Night52 {
    void CheckDeck60(){
        var roof=new GameObject("Test car");
        var box=roof.AddComponent<BoxCollider>();
        box.size=new Vector3(2,1.3f,2);
        roof.transform.position=new Vector3(0,.65f,-2.36f);
        const float h=1f/60;
        for(int mode=0;mode<2;mode++){
            roof.SetActive(mode==1);
            Warp(new Vector3(0,0,-4));Physics.SyncTransforms();
            energy=100;
            for(int i=0;i<15;i++)MoveOnDeck(h,Vector3.forward);
            Verify56(body.isGrounded,"test road");
            float peak=0;
            for(int i=0;i<90;i++){
                BufferJump(h,i==0,body.isGrounded);
                travelVelocity=i<42&&mode==1?Vector3.forward*2:Vector3.zero;
                MoveOnDeck(h,Vector3.forward);peak=Max(peak,pos.y);
            }
            Verify56(body.isGrounded&&energy==82,"single takeoff");
            Verify56(mode==0?peak>.7f&&peak<.9f&&pos.y<.09f:peak>1.5f&&Abs(pos.y-1.3f)<.08f,"street / car landing "+pos+" peak "+peak);
        }
        roof.SetActive(false);Destroy(roof);
        Warp(new Vector3(0,0,-4));Physics.SyncTransforms();
        Debug.Log("DECK OK / CharacterController landed on street and 1.30 m roof");
    }
}
