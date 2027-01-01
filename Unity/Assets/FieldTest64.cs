using System.Collections;
using UnityEngine;
using static UnityEngine.Mathf;

public partial class Night52 {
    IEnumerator Check64(){
        Application.runInBackground=true;Application.logMessageReceived+=FailTest;
        const float h=1f/60;
        for(int i=0;i<3;i++){
            coach=false;Select(i);Begin(true);Menu(Page.Pause);yield return null;
            rig.rotation=Quaternion.identity;ResetMotion();yaw=pitch=0;
            cam.fieldOfView=48;
            cam.transform.position=pos+new Vector3(3.35f,1.58f,-2.36f);
            cam.transform.LookAt(pos+new Vector3(0,1.12f,1.56f));
            for(int j=0;j<20;j++)Gait(h,0,false,i!=2,false,false,false);
            var foe=Spawn(2,pos+Vector3.forward*(i==2?1.54f:4.34f));
            foe.obj.transform.forward=Vector3.back;SurvivorPose(foe,.1f,false);
            Physics.SyncTransforms();
            if(i==0){
                Skill(0);
                var baseHeading=turret.transform.forward;
                var blocker=new GameObject("Test occluder");var wall=blocker.AddComponent<BoxCollider>();
                blocker.transform.position=pos+new Vector3(.38f,1,2.7f);
                wall.size=new Vector3(1.7f,2,.22f);Physics.SyncTransforms();
                for(int f=0;f<18;f++)Sentry64(h);
                Verify56(foe.hp==foe.max,"turret cover");
                blocker.SetActive(false);Destroy(blocker);Physics.SyncTransforms();
                mount64.localRotation=Quaternion.Euler(0,150,0);Sentry64(h);
                Verify56(foe.hp==foe.max,"no snap shot");
                for(int f=0;f<40&&foe.hp==foe.max;f++)Sentry64(h);
                Verify56(foe.hp<foe.max&&recoil64>0&&Vector3.Dot(baseHeading,turret.transform.forward)>.999f,"mount and recoil");
                Tick64(h);
                yield return Frame("Sentry");
                Debug.Log("SENTRY OK / cover, aim, stationary tripod, recoil");
                for(int f=0;f<105;f++)Tick64(h);
                Verify56(pulses64.Exists(x=>x.type==Flash64.Brass&&x.bounce>0),"brass bounce");
                for(int f=0;f<160;f++)Tick64(h);
                Verify56(pulses64.Count==0,"fragments recycled");
            }
            if(i==1){
                var second=Spawn(2,pos+new Vector3(-2,0,3.8f));
                second.obj.transform.forward=Vector3.back;SurvivorPose(second,.1f,false);
                var palm=Focus64();
                Debug.Log("FOCUS "+palm+" delta "+(palm-pos));
                Verify56(palm.y>.54f&&palm.y<1.84f&&Flat(palm-pos).magnitude<1.22f,"hand");
                Skill(0);
                for(int f=0;f<7;f++)Tick64(h);
                Verify56(fx64.Count>220&&second.hp<second.max&&foe.hp<foe.max,"chain");
                yield return Frame("Chain");
                for(int f=0;f<28;f++)Tick64(h);
                Skill(1);Skill(2);
                for(int f=0;f<12;f++){clock+=h;Tick64(h);}
                Verify56(foe.stun>0&&boost>0&&fx64.Count>540,"bind and resonance");
                yield return Frame("Stasis");
                Debug.Log("WIRED OK / chain, cage and resonance");
            }
            if(i==2){
                Verify56(StartCut(0),"attack");
                for(int f=0;f<12;f++){
                    clock+=h;slash-=h;Gait(h,0,false,false,false,false,false);CutTime(h);Tick64(h);
                }
                Verify56(count64>=2&&fx64.Count>0&&foe.hp<foe.max,"cut trail");
                yield return Frame("Edge");
                float held=slash;
                BladeClock64(h);Verify56(slash==held,"contact pause");
                slash=fire=.111f;pause64=0;Buffer64(h,true,false);
                for(int f=0;f<7;f++){BladeClock64(h);Buffer64(h,false,false);}
                Verify56(slash<=0&&buffer64>0&&StartCut(nextCut)&&combo==1&&buffer64==0,"queued strike");
                slash=fire=.053f;Buffer64(h,false,true);
                Verify56(slash==0&&fire==0,"guard recovery");
                Verify56(StartCut(0,true),"wide");
                slash=cutDuration*.53f;
                Verify56(Quaternion.Angle(SlashHeading64(),cutHeading)>170,"turn on wide attack");
                Debug.Log("BLADE OK / stroke at hit");
            }
            if(i<2){
                Reset64();pitch=-22;boost=0;
                cam.transform.position=pos+new Vector3(2.28f,1.12f,-.42f);
                cam.transform.LookAt(pos+new Vector3(0,1.02f,.15f));
                for(int f=0;f<18;f++)Gait(h,0,false,true,false,false,false);
                Verify56(aimPitch64< -20&&layered64,"upper aim");
                yield return Frame("Pitch"+i);
                pitch=0;reload=.59f;
                for(int f=0;f<16;f++)Gait(h,.035f,false,false,false,false,false);
                var layer=layers64[i];
                int n=0;
                while(n<layer.points.Length&&layer.source.GetPixel(n,0).g>.14f)n++;
                Verify56(n<layer.points.Length&&legs64>.99f,"boot track");
                Color start=layer.points[n];
                yield return Frame("Reload"+i);
                float travel=0;
                for(int f=0;f<24;f++){
                    Gait(h,.035f,false,false,false,false,false);
                    travel=Max(travel,Abs(layer.points[n].b-start.b));
                }
                Verify56(travel>.15f,"moving legs during reload "+travel);
                reload=0;
                for(int f=0;f<15;f++)Gait(h,0,false,false,false,false,false);
                Verify56(!layered64,"reset pose");
                Debug.Log("UPPER OK / "+i+" boot travel "+travel);
                for(int f=0;f<18;f++)Gait(h,0,false,true,false,false,false);
                var goal=foe.pos+Vector3.up;
                cam.transform.position=pos+new Vector3(1.02f,1.52f,-1.8f);cam.transform.LookAt(goal);
                var post=new GameObject("Camera sees target, muzzle obstructed");
                var solid=post.AddComponent<BoxCollider>();solid.size=new Vector3(.21f,1.95f,.065f);
                Vector3 muzzle=i==1?Focus64():weapon.transform.TransformPoint(0,.07f,.213f);
                post.transform.position=Vector3.Lerp(muzzle,goal,.29f);
                Physics.SyncTransforms();
                float hpBefore=foe.hp;
                Verify56(!Physics.Linecast(cam.transform.position,goal,1),"free camera ray");
                Shoot();Verify56(foe.hp==hpBefore,"muzzle behind cover");
                post.SetActive(false);Destroy(post);Physics.SyncTransforms();
                Shoot();Verify56(foe.hp<hpBefore,"clear muzzle");
                Tick64(h);
                Debug.Log("FIRE OK / cover vs open "+i);
            }
        }
        Main();Verify56(pulses64.Count==0&&fx64.Count==0,"effect cleanup");
        Debug.Log("FIELD64 OK");Application.Quit();
    }
}
