using UnityEngine;
using static UnityEngine.Mathf;

// Describe gait in actor space, before hand, hair and glove surfaces are built.
// Strength is keyed from the rest pose so it cannot change mid-swing.
internal sealed partial class Tailor55 {
    void Rehearse(){
        bool fast=In(frame,176,208);
        if(!fast&&!In(frame,32,64))return;
        float phase=(frame-(fast?176:32))*PI/16;
        float side=Sin(phase-.22f),load=Cos(2*phase-.38f),swing=Cos(phase-.32f);
        bool blade=hero==2;
        float lean=blade?(fast?.225f:.059f):bob?(fast?.117f:.045f):(fast?.069f:.012f);
        float twist=(blade?.088f:bob?.034f:.070f)*(fast?1.26f:1)*swing;
        float drift=side*(blade?-.009f:bob?-.002f:.012f);
        float dip=blade?(fast?.071f:.033f):bob?.012f:0;
        var shoulder=Quaternion.Euler(lean*Rad2Deg,twist*Rad2Deg,(bob?-.88f:blade?2.6f:1.75f)*side);
        var pivot=new Vector3(0,.962f,0);
        float back=Sin(phase-1.07f),drag=fast?.067f:.024f;
        for(int i=0;i<width;i++){
            Vector3 a=rest[i],v=p[i];float y=a.y;
            bool arm=bob?In(i,2645,3123)||In(i,3637,4047):In(i,2025,2268)||In(i,2284,2376)||In(i,2834,3077)||In(i,3093,3185)||blade&&In(i,6926,7326);
            bool hair=bob?In(i,240,1271)||In(i,1524,1586):In(i,433,1216)||(blade?In(i,5314,6370)||In(i,7326,7444):i>=5966);
            float top=arm?1:Sat((y-.85f)*2.85f);
            float weight=Sat((y-.13f)*1.41f);
            float sag=dip+(fast?.012f:.006f)*load;
            if(hair){
                float end=Sat((1.57f-y)*(bob?4.7f:blade?1.32f:2.2f));
                top=1;weight=1;
                v.x+=end*drag*back;v.z-=end*drag*(1+.38f*load);
                v.y+=end*.014f*Sin(2*phase-1.4f);
            }
            if(arm){
                float u=Sat((1.31f-y)*2.23f);
                float forward=a.x<0?swing:-swing;
                if(bob){
                    // Loose wrists on the walk, elbows drawn in when she breaks into a run.
                    v.z+=u*(fast?.047f:.026f)*forward;
                    v.x+=Sign(a.x)*u*(fast?.015f:.009f+.012f*side);
                    v.y+=u*u*(fast?.049f+.037f*forward:.008f*forward);
                }else if(blade&&a.x<0){
                    v.z-=u*(fast?.12f:.064f);v.y+=u*(fast?.078f:.016f);
                }else{
                    v.z+=u*forward*(blade?.079f:a.x<0?-.048f:.044f);
                    v.y+=u*u*(fast?.063f:.016f)*(1+.5f*forward);
                }
            }
            if(!arm&&!hair&&y<.83f){
                float foot=Sat((.83f-y)*1.58f);
                float lift=Sat((v.y-y)*6);
                if(blade){
                    v.z+=foot*(v.z-.04f)*.085f;
                    v.x-=foot*Sign(a.x)*.019f;
                    v.y+=foot*lift*(fast?.029f:.011f);
                }else if(bob){
                    v.x-=foot*Sign(a.x)*.011f;
                    v.y-=foot*lift*(fast?.012f:.005f);
                }
                v.z+=dip*.7f*Bell((y-.49f)/.22f);
            }
            if(top>0)v+=top*(shoulder*(v-pivot)-(v-pivot));
            v.x+=drift*weight;v.y-=sag*weight;
            p[i]=v;
        }
    }
}

public partial class Night52 {
    sealed class Motion {
        int clip=-1,last,source;
        float mix;
        public void Reset(){clip=-1;mix=1;}
        public Vector4 Sample(int offset,float time,int span,float dt,float duration){
            float f=Repeat(time,span);int j=FloorToInt(f);
            int a=offset+j,b=offset+(j+1)%span;
            if(clip!=offset){
                source=last;mix=clip<0||duration<=0?1:0;clip=offset;
            }
            mix=Min(1,mix+dt/Max(.001f,duration));
            if(mix<1){
                a=source;b=offset+RoundToInt(f)%span;
                f=SmoothStep(0,1,mix);
            }else f-=j;
            last=f<.5f?a:b;
            return new Vector4(a,b,f,0);
        }
    }
    readonly Motion bodyMotion=new Motion();
    static readonly float[] WalkRate={2.08f,1.43f,2.38f},RunRate={5.32f,4.87f,5.96f};
    static readonly float[] WalkCycle={1.32f,.927f,1.32f},RunCycle={2.73f,2.35f,2.73f};
    Vector3 travelVelocity;
    float gait,airFrame,idleTime,kick,bank,cadence,lastSpeed,runBlend;
    int previewMode;
    void CyclePreview(){previewMode=(previewMode+1)%3;}
    void ResetMotion(){ResetWeight();travelVelocity=Vector3.zero;bank=kick=cadence=lastSpeed=runBlend=0;bodyMotion.Reset();gait=idleTime=airFrame=0;}
    void PreviewGait(float dt){
        bool run=previewMode==2;
        float meters=previewMode==0?0:dt*(run?RunRate[hero]:WalkRate[hero]);
        Gait(dt,meters,run,false,false,false,false,true);
    }
    void Gait(float dt,float meters,bool run,bool ready,bool sideways,bool reverse,bool airborne,bool preview=false){
        bool travel=meters>.00015f;
        float speed=meters/Max(.0001f,dt);
        float ratio=InverseLerp(hero==1?1.25f:1.78f,hero==1?4.14f:4.38f,speed);
        runBlend=Lerp(runBlend,SmoothStep(0,1,ratio),1-Exp(-dt*20));
        sideBlend=Lerp(sideBlend,sideways?1:0,1-Exp(-dt*19));
        float stride=Lerp(Lerp(WalkCycle[hero],RunCycle[hero],runBlend),hero==1?.72f:.8f,sideBlend);
        float rate=Min(68,32*speed/stride)*(reverse?-1:1);
        cadence=Lerp(cadence,rate,1-Exp(-dt*(speed>lastSpeed?46:62)));
        ShiftWeight(dt,speed,airborne,ready,sideways);
        lastSpeed=speed;
        float advance=cadence*dt/32;
        float end=gait+(airborne?0:advance);
        if(!preview&&travel&&!airborne&&FloorToInt(2*end)!=FloorToInt(2*gait)){
            bool dry=Indoors(pos);
            Sound((dry?"dry":"wet")+rng.Next(5),hero==1?.113f:run?.18f:.143f);
            if(!dry)wet.Footfall(pos,rig.right*(end<.5f||end>=1?1:-1),run?.84f:.52f);
        }
        gait=Repeat(end,1);
        idleTime+=dt*4;
        airFrame=airborne?Min(30.98f,Max(airFrame+dt*31/.79f,vertical<0?16:0)):0;
        int offset=!preview&&slash>0&&hero==2?272+32*combo:airborne?240:ready?travel?sideways?208:120:88:travel?run?176:32:0;
        float f=offset>=272?Clamp((1-slash/cutDuration)*31,0,30.99f):airborne?airFrame:travel?gait*32:idleTime;
        if(!preview&&hero!=2&&!airborne){
            if(reload>0){offset=272;f=Clamp01(1-reload/(shortGun?1.58f:.95f))*30.99f;}
            else if(melee>0){offset=304;f=Clamp01(1-melee/.74f)*30.99f;}
            else if(ready&&shortGun){offset=336;f=gait*32;}
        }
        var sample=bodyMotion.Sample(offset,f,32,dt,offset>=240?.055f:run?.105f:.136f);
        ApplyPose(avatar,sample);
        var local=rig.InverseTransformDirection(travelVelocity);
        bank=Lerp(bank,ready?0:Clamp(-local.x*2,-8,8),1-Exp(-10*dt));
        ApplyWeight(dt,ready);
        kick=Max(0,kick-dt*(shortGun?3.25f:4.65f));
        if(!weapon)return;
        var grip=arc.cast[hero].hand;
        var palm=Vector3.Lerp(grip[(int)sample.x],grip[(int)sample.y],sample.z);
        float wave=Sin(gait*PI*2);
        Quaternion rotation;
        if(hero==2){
            var dir=run?new Vector3(.25f,-.155f+.05f*wave,-1):new Vector3(.47f,-.56f,-.68f);
            if(blocked)dir=new Vector3(-.758f,.86f,.21f);
            float through=SmoothStep(0,1,Clamp01((.91f-slash/cutDuration)*1.38f));
            var arcDir=combo==0?Quaternion.Euler(-22+through*44,Lerp(89,-92,through),20):
                combo==1?Quaternion.Euler(12-through*28,Lerp(-84,90,through),-26):
                Quaternion.Euler(Lerp(-96,54,through),11,0);
            rotation=offset>=272?arcDir:Quaternion.LookRotation(dir,Vector3.right);
        }else{
            float swing=travel?Cos(gait*2*PI-.48f)*(run?24.6f:13.6f):0;
            float loading=Sin(PI*Clamp01(reload/(shortGun?1.58f:.95f)));
            float bash=Sin(PI*Clamp01(melee/.74f));
            float lift=Sin(PI*Pow(1-kick,.56f))*kick;
            rotation=Quaternion.Euler((ready?pitch:(run?59.6f:74.5f)-swing)+17*loading-(shortGun?18:11)*lift,
                (ready?0:3.72f-wave*4.6f)-37*bash+31*loading,26*loading+3*lift);
        }
        weapon.transform.localRotation=hero==2&&offset>=272?rotation:Quaternion.Slerp(weapon.transform.localRotation,rotation,1-Exp(-(ready?37:21)*dt));
        var pivot=hero==2?Vector3.zero:new Vector3(0,-.021f,-.014f);
        weapon.transform.localPosition=palm-weapon.transform.localRotation*Vector3.Scale(pivot,weapon.transform.localScale);
    }
    void ApplyPose(GameObject o,Vector4 pose){
        var draw=o.GetComponent<MeshRenderer>();
        Current(draw).SetVector("_Pose",pose);
        draw.SetPropertyBlock(poseData);
    }
}
