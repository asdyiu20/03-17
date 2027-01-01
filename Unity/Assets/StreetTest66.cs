using System.Collections;
using UnityEngine;
using static UnityEngine.Mathf;

public partial class Night52 {
    IEnumerator Check66(){
        Application.runInBackground=true;Application.logMessageReceived+=FailTest;
        const float h=1f/60;
        for(int id=0;id<3;id++){
            coach=false;Select(id);Begin(true);Menu(Page.Pause);yield return null;
            rig.rotation=Quaternion.identity;ResetMotion();
            for(int j=0;j<20;j++)Gait(h,0,false,false,false,false,false);
            var draw=avatar.GetComponent<MeshRenderer>();
            var open=arc.cast[id].mat.GetTexture("_Face");
            blink66=(id==2?4.47f:id==1?5.13f:3.63f)-.104f;
            Gait(h,0,false,false,false,false,false);
            var lid=Current(draw).GetTexture("_Face");
            Verify56(closed66&&lid&&lid!=open&&lid.width==512,"closed eye "+id);
            cam.fieldOfView=28;
            cam.transform.position=pos+new Vector3(.21f,1.56f,1.23f);
            cam.transform.LookAt(pos+Vector3.up*1.52f);
            yield return Frame("Blink"+id);
            for(int j=0;j<8;j++)Gait(h,0,false,false,false,false,false);
            Verify56(!closed66&&Current(draw).GetTexture("_Face")==open,"reopen "+id);
            yield return Frame("Face"+id);
            for(int j=0;j<21;j++){
                rig.rotation=Quaternion.Euler(0,6*j,0);
                Gait(h,5*h,true,false,false,false,false);
            }
            Verify56(Abs(sweep66)>.21f&&wind66>.75f,"turn momentum "+id);
            cam.fieldOfView=50;
            cam.transform.position=pos+rig.rotation*new Vector3(1.7f,1.2f,-1.68f);
            cam.transform.LookAt(pos+Vector3.up*.99f);
            yield return Frame("Turn"+id);
            for(int j=0;j<90;j++)Gait(h,0,false,false,false,false,false);
            Verify56(Abs(sweep66)<.002f&&wind66<.002f,"settle "+id);
        }
        var litter=debris66;
        Verify56(litter!=null&&litter.all.Count>=30,"street objects");
        var cone=litter.all.Find(i=>i.kind==2);
        var can=litter.all.Find(i=>i.kind==0);
        Verify56(cone!=null&&can!=null,"profiles");
        litter.Reset(cone.p-Vector3.forward*.6f);
        litter.Tick(h,cone.p-Vector3.forward*.33f);
        Verify56(cone.age>=0&&cone.v.sqrMagnitude>0,"kick");
        litter.Shot(can.center-Vector3.forward*.45f,can.center+Vector3.forward*.45f);
        Verify56(can.age>=0&&can.v.y>0,"shot impulse");
        for(int j=0;j<160;j++)litter.Tick(h,pos);
        Verify56(cone.age<0&&can.age<0&&cone.tilt>90&&can.tilt==90,"settle litter");
        litter.Reset(pos);Verify56(cone.p==cone.start&&cone.tilt==0,"restart litter");
        Debug.Log("STREET66 OK / three blinks, turn, settle, contact, shot and reset");
        Application.Quit();
    }
}
