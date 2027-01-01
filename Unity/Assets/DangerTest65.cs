using System.Collections;
using UnityEngine;
using static UnityEngine.Mathf;

public partial class Night52 {
    IEnumerator Check65(){
        Application.runInBackground=true;Application.logMessageReceived+=FailTest;
        const float h=1f/60;
        coach=false;Select(0);Begin(true);Menu(Page.Pause);yield return null;
        foreach(int hz in new[]{30,60,120}){
            ResetWeight();safe=0;hp=100;
            Hurt(24,impulse:rig.right);
            var home=pos;
            for(int j=0;j<hz;j++){
                ApplyWeight(1f/hz,false);
                if(j==hz/10)Verify56(avatar.transform.localPosition.y<-.01f,"impact load");
            }
            Verify56(pos==home&&avatar.transform.localPosition.sqrMagnitude<.000001f&&
                Quaternion.Angle(avatar.transform.localRotation,Quaternion.identity)<.1f,"recover without controller drift");
        }
        hp=100;safe=0;
        var unit=Spawn(1,pos+Vector3.forward*3);
        unit.obj.transform.forward=Vector3.back;
        cam.transform.position=unit.pos+new Vector3(2.84f,1.34f,-2.16f);
        cam.transform.LookAt(unit.pos+Vector3.up*1.05f);
        cam.fieldOfView=38;
        SurvivorPose(unit,.12f,false);
        for(int s=-1;s<=1;s+=2){
            Damage(unit,1,head:true,source:unit.pos-s*Vector3.right);
            unit.hurt=.32f;SurvivorPose(unit,.1f,false);
            var head=Skull63(unit);
            var block=Current(unit.obj.GetComponent<MeshRenderer>());
            var pose=block.GetVector("_Pose");var track=arc.cast[4].skull;
            var raw=unit.obj.transform.TransformPoint(Vector3.Lerp(track[(int)pose.x],track[(int)pose.y],pose.z));
            Verify56((head.x-raw.x)*s>.1f&&block.GetTexture("_Frames").height==1,"side recoil");
            Verify56(Contact63(unit,new Ray(head-Vector3.forward*2,Vector3.forward),4,out _,out bool skull)&&skull,"moving skull");
            if(s==1)yield return Frame("Impact65");
            unit.hurt=0;SurvivorPose(unit,.1f,false);
            Verify56(Current(unit.obj.GetComponent<MeshRenderer>()).GetTexture("_Frames").height>1,"restore VAT");
        }
        unit.wind=.3f;Tick64(0);int on=fx64.Count;Damage(unit,1,.5f);Tick64(0);
        Verify56(on>fx64.Count,"interrupted attack clears cue");
        flags=15;kills=6;near=nodes.Find(s=>s.type==5);Warp(near.p+Vector3.back*1.1f);Interact();
        Verify56(depot&&mobs.Count==1,"enter depot");
        var driver=mobs[0];var d=driver.duel;d.phase=3;safe=10;
        Warp(new Vector3(76,0,-8));ArmDuel(driver,Act.Train);
        cam.fieldOfView=53;
        cam.transform.SetPositionAndRotation(new Vector3(78.4f,3.8f,-12.1f),Quaternion.Euler(18,6,0));
        for(int i=0;i<42;i++)DuelStep(driver,h);
        Tick64(0);Verify56(fx64.Count>500&&d.trains.Count==3,"charged lanes");yield return Frame("Signal65");
        while(d.state==State.Warning)DuelStep(driver,h);
        for(int i=0;i<20;i++)DuelStep(driver,h);
        Tick64(0);
        foreach(var car in d.trains){
            var bounds=car.GetComponent<MeshRenderer>().bounds;
            Verify56(Abs(bounds.center.z-car.position.z)<.02f&&Abs(bounds.extents.z-1.46f)<.03f,"collision centre");
            Verify56(car.GetComponent<MeshFilter>().sharedMesh==props64[4],"shared carriage");
        }
        yield return Frame("Express65");
        for(int i=0;i<50;i++)DuelStep(driver,h);
        Verify56(d.hit&&d.trains.Count==0,"train crossed hero and cleared");
        ArmDuel(driver,Act.Slam);for(int j=0;j<25;j++)DuelStep(driver,h);
        cam.transform.position=driver.pos+new Vector3(3.2f,3.42f,-5.7f);
        cam.transform.LookAt(driver.pos+Vector3.up*.83f);
        Tick64(0);yield return Frame("Slam65");
        Verify56(driver.bend65.magnitude>.04f,"anticipation");
        Debug.Log("DANGER65 OK / recoil, contact, interrupt, carriage bounds, strike and release");
        Application.Quit();
    }
}
