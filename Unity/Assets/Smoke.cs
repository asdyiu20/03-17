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
        // Capture the same in-game meshes side by side, without interface overlays.
        var castShot=new GameObject("Cast preview");
        avatar.SetActive(false);shade.gameObject.SetActive(false);
        for(int i=0;i<3;i++){
            var model=arc.cast[i].Spawn(Names[i]);
            model.transform.SetParent(castShot.transform,false);
            model.transform.position=pos+new Vector3((i-1)*.84f,.021f,0);
            model.transform.rotation=Quaternion.Euler(0,180+18*(i-1),0);
            Pose(model,0,9+i*5,32);
            var shadow=Instantiate(shade.gameObject,castShot.transform);
            shadow.transform.position=model.transform.position;shadow.SetActive(true);
        }
        cam.transform.position=pos+new Vector3(0,.907f,-2.12f);
        foreach(var label in arc.city.GetComponentsInChildren<TextMesh>())label.gameObject.SetActive(false);
        yield return Frame("Kisaragi-055-Cast");
        castShot.SetActive(false);Destroy(castShot);shade.gameObject.SetActive(true);avatar.SetActive(true);
        yield return Frame("Select56");
        foreach(bool sprint in new[]{false,true}){
            foreach(var sign in arc.city.GetComponentsInChildren<TextMesh>())sign.gameObject.SetActive(false);
            var row=new GameObject("Street tests");
            avatar.SetActive(false);shade.gameObject.SetActive(false);
            for(int i=0;i<3;i++){
                var model=arc.cast[i].Spawn(Names[i]);
                model.transform.SetParent(row.transform,false);
                model.transform.position=pos+new Vector3((i-1)*1.13f,.021f,0);
                model.transform.rotation=Quaternion.Euler(0,122,0);
                Pose(model,sprint?176:32,sprint?13:15,32);
            }
            cam.transform.position=pos+new Vector3(0,.907f,-2.16f);
            yield return Frame(sprint?"Run56":"Walk56");
            row.SetActive(false);Destroy(row);
        }
        foreach(var sign in arc.city.GetComponentsInChildren<TextMesh>())sign.gameObject.SetActive(false);
        var people=new GameObject("Crowd tests");
        for(int i=0;i<5;i++){
            var model=arc.cast[9+i%3].Spawn("Passerby");
            model.transform.SetParent(people.transform,false);
            model.transform.position=pos+new Vector3((i-2)*.94f,.021f,0);
            model.transform.rotation=Quaternion.Euler(0,i==4?180:125,0);
            Pose(model,i*24,4,24);
        }
        cam.transform.position=pos+new Vector3(0,.903f,-3.02f);
        yield return Frame("Locals56");people.SetActive(false);Destroy(people);
        avatar.SetActive(true);shade.gameObject.SetActive(true);
        yield return null;
        for(int i=0;i<3;i++){
            Main();Select(i); Menu(Page.Select); yield return new WaitForSeconds(.16f); yield return Frame("Hero"+i); previewYaw=157;previewDistance=1.56f;yield return new WaitForSeconds(.16f);yield return Frame("Detail"+i);previewDistance=2.42f; Begin(true); yield return null; yield return null; yield return Frame("Road"+i);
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
        Begin(true);
        foreach(var note in nodes)if(note.type==6){
            Warp(note.p+Vector3.back*.9f);
            if(!Reach(note))throw new System.Exception("Unreachable page "+note.id);
            near=note;Interact();float before=clock;
            if(note.id==1){yield return null;yield return Frame("Reading");}
            if(page!=Page.Read||Time.timeScale!=0||clock!=before)throw new System.Exception("Reading not paused");
            CloseText();
            if(Time.timeScale!=1)throw new System.Exception("Resume");
        }
        if(pagesFound!=15)throw new System.Exception("Journal");
        Menu(Page.Bag);yield return null;yield return Frame("Journal");
        OpenText(2);CloseText();
        if(page!=Page.Bag)throw new System.Exception("Re-read");
        Menu(Page.Play);
        var witness=nodes.Find(s=>s.type==4&&s.id==0);
        Warp(witness.p);Talk(witness);
        if(page!=Page.Read||Time.timeScale!=0)throw new System.Exception("Dialogue");
        CloseText();
        Begin(true);
        spawnIn=0;Patrols(.01f);
        if(mobs.Count==0)throw new System.Exception("No patrol on main road");
        foreach(var enemy in mobs)Damage(enemy,9999);
        int beforeCount=mobs.Count;
        for(int j=0;j<90;j++){clock+=1;Patrols(1);}
        if(mobs.Count!=beforeCount)throw new System.Exception("Reinforcements at rest");
        var walker=Spawn(0,pos+Vector3.forward*3);
        if(Unaware(walker,3,.1f,pos))throw new System.Exception("Enemy did not notice player");
        if(!Unaware(walker,19,4,pos))throw new System.Exception("Enemy would not disengage");
        Debug.Log("READ / JOURNAL / QUIET STREET OK");
        yield return StreetsCheck();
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