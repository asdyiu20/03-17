using UnityEngine;
using static UnityEngine.Mathf;

// Describe gait in actor space, before hand, hair and glove surfaces are built.
// Strength is keyed from the rest pose so it cannot change mid-swing.
internal sealed partial class Tailor55 {
    void Rehearse(ushort[] points){
        bool fast=In(frame,176,208);
        if(!fast&&!In(frame,32,64))return;
        float phase=(frame-(fast?176:32))*PI/16;
        float side=Sin(phase-.22f),load=Sin(2*phase-.94f),swing=Cos(phase-.32f);
        int start=fast?176:32;
        float lag=fast?.63f:bob?1.26f:.88f;
        int previous=start+(frame-start+31)%32,earlier=start+(frame-start+30)%32;
        Vector3 RawAt(int f,int index){
            int k=(f*width+index)*3;
            return new Vector3(HalfToFloat(points[k]),HalfToFloat(points[k+1]),HalfToFloat(points[k+2]));
        }
        bool blade=hero==2;
        float lean=blade?(fast?.148f:.049f):bob?(fast?.088f:.038f):(fast?.036f:.011f);
        float twist=(fast?.09f:bob?.044f:.061f)*swing;
        float drift=(fast?.015f:bob?.012f:.009f)*Sin(phase+(fast?.39f:0));
        float dip=blade?(fast?.071f:.033f):bob?.012f:0;
        var shoulder=Quaternion.Euler(lean*Rad2Deg,0,(bob?-.88f:blade?2.6f:1.75f)*side);
        var pivot=new Vector3(0,.962f,0);
        float back=Sin(phase-1.07f),drag=fast?.067f:.024f;
        for(int i=0;i<width;i++){
            Vector3 a=rest[i],v=p[i];float y=a.y;
            bool arm=bob?In(i,2645,3123)||In(i,3637,4047):In(i,2025,2268)||In(i,2284,2376)||In(i,2834,3077)||In(i,3093,3185)||blade&&In(i,6926,7326);
            bool hair=bob?In(i,240,1271)||In(i,1524,1586):In(i,433,1216)||(blade?In(i,5314,6370)||In(i,7326,7444):i>=5966);
            float top=arm?1:SmoothStep(0,1,InverseLerp(.84f,1.26f,y));
            float weight=SmoothStep(0,1,InverseLerp(.15f,.83f,y));
            float sag=dip+(fast?.012f:bob?.004f:.006f)*load;
            if(hair){
                float end=Sat((1.57f-y)*(bob?4.7f:blade?1.32f:2.2f));
                top=1;weight=1;
                float wave=phase-3.1f*end+a.x*6;
                float tip=end*end,stream=fast?1:.28f;
                v.x+=end*drag*back*.58f+tip*(.018f+.048f*stream)*Sin(wave);
                v.z-=tip*(blade?.43f*stream+.043f*stream*Sin(2*wave):drag*(.87f+.26f*load));
                v.y+=tip*(blade?.215f*stream*stream+.06f*stream*Cos(wave):.014f*Sin(2*phase-1.4f));
            }
            if(arm){
                float u=Sat((1.31f-y)*2.23f);
                // Interpolate across the loop seam before deriving the palm socket.
                var old=RawAt(previous,i);
                var now=RawAt(frame,i);
                v+=u*(lag>1?Vector3.Lerp(old,RawAt(earlier,i),lag-1)-now:(old-now)*lag);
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
            // Ribs turn against the supporting leg, with the head kept steady.
            float head=arm?0:SmoothStep(0,1,InverseLerp(1.38f,1.65f,y));
            float turn=twist*Lerp(-.48f*weight,1,top)*(1-.84f*head);
            float sn=Sin(turn),cs=Cos(turn),x=v.x;
            v.x=x*cs+v.z*sn+drift*weight*(1-1.35f*top);
            v.z=v.z*cs-x*sn;v.y-=sag*weight;
            p[i]=v;
        }
    }
}

public partial class Night52 {
    sealed class Motion {
        int clip=-1,last,source,fromCycle;
        float mix;
        public void Reset(){clip=-1;mix=1;}
        public Vector4 Sample(int offset,float time,int span,float dt,float duration){
            float f=Repeat(time,span);int j=FloorToInt(f);
            int a=offset+j,b=offset+(j+1)%span;
            if(clip!=offset){
                source=last;
                fromCycle=span==32&&(offset==32||offset==176)&&(clip==32||clip==176)?clip:-1;
                mix=clip<0||duration<=0?1:0;clip=offset;
            }
            mix=Min(1,mix+dt/Max(.001f,duration));
            if(mix<1){
                // Preserve both subframes during a change of pace.
                if(fromCycle>=0){
                    float alpha=SmoothStep(0,1,mix);
                    last=(alpha<.5f?fromCycle:offset)+RoundToInt(f)%span;
                    return new Vector4(fromCycle+j,offset+j,alpha,f-j);
                }
                int foot=RoundToInt(f)%span;
                a=fromCycle>=0?fromCycle+foot:source;b=offset+foot;
                f=SmoothStep(0,1,mix);
            }else f-=j;
            last=f<.5f?a:b;
            return new Vector4(a,b,f,0);
        }
    }
    readonly Motion bodyMotion=new Motion();
    static readonly float[] WalkRate={1.68f,1.04f,1.94f},RunRate={4.68f,4.46f,5.26f},ReadyRate={1.45f,.93f,1.57f};
    float aimBlend,jumpOrigin;
    static readonly float[] WalkCycle={1.32f,.927f,1.32f},RunCycle={2.73f,2.35f,2.73f};
    Vector3 travelVelocity;
    float gait,airFrame,idleTime,kick,bank,cadence,lastSpeed,runBlend;
    int previewMode;
    void CyclePreview(){previewMode=(previewMode+1)%3;}
    void ResetMotion(){ResetWeight();ResetFlow66();travelVelocity=Vector3.zero;bank=kick=cadence=lastSpeed=runBlend=0;bodyMotion.Reset();gait=idleTime=airFrame=0;}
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
        float advance=travel?cadence*dt/32:0;
        float end=gait+(airborne?0:advance);
        if(!preview&&travel&&!airborne&&FloorToInt(2*end)!=FloorToInt(2*gait)){
            bool dry=Indoors(pos)||Covered62(pos);
            Sound((dry?"dry":"wet")+rng.Next(5),hero==1?.113f:run?.18f:.143f);
            if(!dry)wet.Footfall(pos,rig.right*(end<.5f||end>=1?1:-1),run?.84f:.52f);
        }
        gait=Repeat(end,1);
        idleTime+=dt*4;
        // Fit the authored takeoff and descent to the actual jump. The low
        // street jump and a vault have different airtime but share the same poses.
        airFrame=airborne?Min(30.98f,Max(airFrame,15.5f*(1-vertical/Max(1,launchSpeed61)))):0;
        int offset=!preview&&slash>0&&hero==2?272+32*combo:airborne?240:ready?travel?sideways?208:120:88:travel?run?176:32:0;
        float f=offset>=272?Clamp((1-slash/cutDuration)*31,0,30.99f):airborne?airFrame:travel?gait*32:idleTime;
        if(!preview&&hero!=2&&!airborne){
            if(reload>0){offset=272;f=Clamp01(1-reload/(shortGun?1.58f:.95f))*30.99f;}
            else if(melee>0){offset=304;f=Clamp01(1-melee/.74f)*30.99f;}
            else if(ready&&shortGun){offset=336;f=gait*32;}
        }
        var sample=bodyMotion.Sample(offset,f,32,dt,offset>=240?.055f:run?.105f:.136f);
        Flow66(dt,speed);
        PoseHero64(sample,dt,offset,travel,ready,sideways,airborne,preview);
        var local=rig.InverseTransformDirection(travelVelocity);
        bank=Lerp(bank,ready?0:Clamp(-local.x*2,-8,8),1-Exp(-10*dt));
        ApplyWeight(dt,ready);
        kick=Max(0,kick-dt*(shortGun?3.25f:4.65f));
        if(!weapon)return;
        var grip=arc.cast[hero].hand;
        int left=(int)sample.x,right=(int)sample.y;
        var palm=Vector3.Lerp(grip[left],grip[right],sample.z);
        if(sample.w>0)palm=Vector3.Lerp(palm,Vector3.Lerp(grip[Next68(left)],grip[Next68(right)],sample.z),sample.w);
        if(hero==0)palm=Wrist64(palm);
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
            float swing=loadBlend*Cos(gait*2*PI-.48f)*Lerp(9,12,runBlend);
            float loading=Sin(PI*Clamp01(reload/(shortGun?1.58f:.95f)));
            float bash=Sin(PI*Clamp01(melee/.74f));
            float lift=Sin(PI*Pow(1-kick,.56f))*kick;
            rotation=Quaternion.Euler((ready?pitch:(run?74f:79f)-swing)+17*loading-(shortGun?18:11)*lift,
                (ready?0:3.72f-wave*4.6f)-37*bash+31*loading,26*loading+3*lift);
        }
        weapon.transform.localRotation=hero==2&&offset>=272?rotation:Quaternion.Slerp(weapon.transform.localRotation,rotation,1-Exp(-(ready?37:21)*dt));
        var pivot=hero==2?Vector3.zero:new Vector3(0,-.021f,-.014f);
        weapon.transform.localPosition=palm-weapon.transform.localRotation*Vector3.Scale(pivot,weapon.transform.localScale);
    }
    static int Next68(int frame){
        int start=frame>=176?176:32;
        return start+(frame-start+1)%32;
    }
    void ApplyPose(GameObject o,Vector4 pose){
        var draw=o.GetComponent<MeshRenderer>();
        Current(draw).SetVector("_Pose",pose);
        draw.SetPropertyBlock(poseData);
    }
}
