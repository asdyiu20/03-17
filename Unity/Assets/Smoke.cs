using System.Collections;
using UnityEngine;

public partial class Night52 {
    IEnumerator Frame(string name){
        var path=System.IO.Path.Combine(System.IO.Directory.GetCurrentDirectory(),name+".png");
        Debug.Log("Capturing "+path);
        ScreenCapture.CaptureScreenshot(System.IO.Path.Combine(System.IO.Directory.GetCurrentDirectory(),name+"-UI.png"));
        var rt=RenderTexture.GetTemporary(Screen.width,Screen.height,24);
        var prev=RenderTexture.active;
        cam.targetTexture=rt;
        cam.Render();
        cam.targetTexture=null;
        RenderTexture.active=rt;
        var img=new Texture2D(rt.width,rt.height,TextureFormat.RGB24,false);
        img.ReadPixels(new Rect(0,0,img.width,img.height),0,0);
        img.Apply();
        System.IO.File.WriteAllBytes(path,img.EncodeToPNG());
        Destroy(img);RenderTexture.active=prev;RenderTexture.ReleaseTemporary(rt);
        yield return null;
        yield return null;
    }
    IEnumerator Check(){
        Application.runInBackground=true;
        Debug.Log("Starting native checks");

        yield return null;
        yield return null;
        yield return Frame("Select54");
        yield return null;
        for(int i=0;i<3;i++){
            Select(i); Menu(Page.Select); yield return null; yield return Frame("Hero"+i); Begin(true); yield return null; yield return null; yield return Frame("Road"+i);
            yield return null;
            var target=Spawn(2,pos+Vector3.forward*3);
            Skill(0);Skill(1);Skill(2);
            if(cd[0]<=0||cd[1]<=0||boost<=0||target.hp>=target.max&&i!=2)
                throw new System.Exception("Skill regression "+i);
            Debug.Log("ZXC / "+Names[i]+" OK");
            if(i==0){yield return null;yield return Frame("Play54");}
            yield return null;
        }
        Menu(Page.Bag);yield return Frame("Inventory");Menu(Page.Stats);yield return Frame("Stats");
        StartCity(true);
        for(int i=0;i<3;i++){Damage(huntTarget,9999);Hunt(.01f);}
        if(huntTarget!=null||souls<210)throw new System.Exception("Intercept");
        Debug.Log("INTERCEPT OK");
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