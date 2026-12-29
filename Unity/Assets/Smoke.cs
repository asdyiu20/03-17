using System.Collections;
using UnityEngine;

public partial class Night52 {
    IEnumerator Check(){
        yield return null;
        yield return null;
        ScreenCapture.CaptureScreenshot("Select52.png");
        yield return null;
        for(int i=0;i<3;i++){
            Select(i); Begin(true);
            yield return null;
            var target=Spawn(2,pos+Vector3.forward*3);
            Skill(0);Skill(1);Skill(2);
            if(cd[0]<=0||cd[1]<=0||boost<=0||target.hp>=target.max&&i!=2)
                throw new System.Exception("Skill regression "+i);
            Debug.Log("ZXC / "+Names[i]+" OK");
            if(i==0){yield return null;ScreenCapture.CaptureScreenshot("Play52.png");}
            yield return null;
        }
        Begin(true);
        foreach(var site in nodes)if(site.type==2){
            bool ok=false;
            for(int j=0;j<8;j++){
                Vector3 p=site.p+Quaternion.Euler(0,45*j,0)*Vector3.forward*1.6f;
                if(Physics.CheckSphere(p+Vector3.up,.25f,1))continue;
                Warp(p);
                if(Reach(site)){ok=true;break;}
            }
            if(!ok)throw new System.Exception("Panel "+site.id+" unreachable");
        }
        var trap=nodes.Find(s=>s.type==3);
        Warp(trap.p+Vector3.back*3);
        PlayEcho();
        if(anchor==null||trap.fuse<=0)throw new System.Exception("Ambush");
        flags=15;kills=6;near=nodes.Find(s=>s.type==5);Warp(near.p+Vector3.back*1.1f);Interact();
        if(!depot||mobs.Count!=1||mobs[0].kind!=3)throw new System.Exception("Depot");
        Damage(mobs[0],9999);
        if(!won)throw new System.Exception("Boss");
        Debug.Log("KISARAGI NATIVE OK");
        yield return null;
        Application.Quit();
    }
}