using System.Collections;
using UnityEngine;
using static UnityEngine.Mathf;

public partial class Night52 {
    IEnumerator Check67(){
        Application.runInBackground=true;Application.logMessageReceived+=FailTest;
        const float h=1f/60;
        for(int id=0;id<3;id++){
            coach=false;Select(id);Begin(true);Menu(Page.Pause);yield return null;
            tape=id;ResetMotion();
            for(int j=0;j<=240;j++){
                rig.position=new Vector3(1.63f-.012f*j,.04f,-3.18f);
                clock+=h;Shader.SetGlobalFloat("_NightTime",clock);
                rig.rotation=Quaternion.Euler(0,120-j*.5f,0);
                Gait(h,4*h,true,false,false,false,false);
                TickReel67(h);
            }
            Verify56(count67>=59&&count67<=62,"history window");
            PlayEcho();
            Verify56(!anchor.HasValue&&echo&&image67&&reel67,"street echo");
            Verify56((bool)carried67==(hero!=1),"prop");
            Verify56(Current(image67).GetTexture("_Frames")==reel67,"reel bound");
            TickReel67(.327f);
            Verify56(Abs(echo.transform.position.x-.675f)<.065f,"smooth travel");
            Verify56(Quaternion.Angle(echo.transform.rotation,Quaternion.Euler(0,80,0))<3,"heading");
            var pose=Current(image67).GetVector("_Pose");
            Verify56(pose.x!=pose.y&&pose.z>0&&pose.z<1,"interpolated pose");
            Verify56(trace67&&trace67.enabled&&trace67.GetComponent<MeshFilter>().sharedMesh.vertexCount>1000,"afterimage");
            cam.fieldOfView=51;
            cam.transform.SetPositionAndRotation(new Vector3(-.26f,1.24f,-6.68f),Quaternion.Euler(4,0,0));
            Tick64(0);yield return Frame("Echo"+id);
            Vector3 p=echo.transform.position;
            var a=Spawn(2,p+Vector3.right*.77f);
            var b=Spawn(2,p-Vector3.right*.77f);
            var boss=Spawn(4,p+Vector3.forward*1.6f);
            Physics.SyncTransforms();
            int balance=souls;hp=29;
            PlayEcho();
            Verify56(echoLife==0&&echo==null&&burst67>0&&count67==0,"manual burst");
            Verify56(a.stun>0&&b.stun>0&&boss.hp==boss.max,"ordinary targets only");
            Verify56(a.impact65.x>.9f&&b.impact65.x<-.9f,"radial impact");
            Verify56(souls==balance+25&&hp==(id==1?57:29),"chain reward");
            Verify56(Abs(echoWait-delay67[id]+5)<.001f,"chain recharge");
        }
        Begin(true);Menu(Page.Pause);yield return null;
        Gait(h,0,false,false,false,false,false);
        var trap=nodes.Find(s=>s.type==3);Warp(trap.p+Vector3.back);PlayEcho();
        Verify56(anchor.HasValue&&trap.fuse>0,"ambush");
        stasis=2;TickReel67(1);Verify56(echoLife==4,"stasis");
        stasis=0;TickReel67(3.9f);Verify56(echo.transform.position==trap.p,"anchor");
        TickReel67(.12f);Verify56(!echo&&echoWait>0,"auto burst");
        Debug.Log("ECHO67 OK / poses, timing, props, impacts, chain, stasis, trap");
        Application.Quit();
    }
}
