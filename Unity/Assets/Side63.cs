using UnityEngine;
using System.Collections;
using static UnityEngine.Mathf;
public partial class Night52 {
    IEnumerator SideCheck63(){
        Application.runInBackground=true;
        Application.logMessageReceived+=FailTest;
        Menu(Page.Pause);yield return null;
        cam.cullingMask=1<<12;
        cam.backgroundColor=new Color(.33f,.38f,.44f);
        cam.orthographic=true;cam.orthographicSize=1.12f;
        cam.transform.SetPositionAndRotation(new Vector3(0,1.02f,-6),Quaternion.identity);
        var screen=cam.GetComponent<Screen58>();if(screen)screen.preset=0;
        var actors=new GameObject[3];
        for(int batch=0;batch<2;batch++){
            for(int i=0;i<3;i++){
                var m=arc.cast[i+3+batch*3];
                var obj=actors[i]=m.Spawn("Test");
                obj.layer=12;
                obj.transform.SetPositionAndRotation(new Vector3((i-1)*1.31f,0,0),Quaternion.Euler(0,90,0));
                int kind=i+batch*3;
                var enemy=new Mob{obj=obj,kind=kind};
                for(int f=0;f<24;f++){
                    ApplyPose(obj,new Vector4(f+24,24+(f+1)%24,.42f,0));
                    Vector3 skull=Skull63(enemy);
                    Ray front=new Ray(skull+Vector3.right*3,Vector3.left);
                    Verify56(Contact63(enemy,front,4,out float hit,out bool head)&&head,"moving skull "+kind+"/"+f);
                    Verify56(!Contact63(enemy,front,hit-.01f,out _,out _),"wall before skull");
                    Ray chest=new Ray(enemy.pos+Vector3.up+Vector3.right*3,Vector3.left);
                    Verify56(Contact63(enemy,chest,4,out _,out bool crit)&&!crit,"chest "+kind+"/"+f);
                    Verify56(!Contact63(enemy,new Ray(skull+Vector3.up*.27f+Vector3.right*3,Vector3.left),4,out _,out _),"above head");
                }
                enemy.stride=3;Travel63(enemy,.02f,enemy.pos);
                Verify56(enemy.stride==3,"blocked stride");
                Travel63(enemy,.02f,enemy.pos-Vector3.right*Archive52.StrideLength63(kind)*.25f);
                Verify56(Abs(enemy.stride-9)<.001f,"quarter stride");
                Debug.Log("CONTACT63 OK "+kind);
            }
            for(int f=0;f<24;f+=3){
                foreach(var obj in actors)ApplyPose(obj,new Vector4(f+24,24+(f+1)%24,0,0));
                yield return Frame((batch==0?"Side":"Boss")+f);
            }
            foreach(var obj in actors)obj.SetActive(false);
        }
        Debug.Log("GAIT63 OK");Application.Quit();
    }
}
