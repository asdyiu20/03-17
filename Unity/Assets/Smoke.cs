using System.Collections;
using UnityEngine;

public partial class Night52 {
    bool mapPreview58;
    IEnumerator MenuPreview58(){
        Application.runInBackground=true;coach=false;
        yield return new WaitForSeconds(.65f);
        foreach(var p in new[]{Page.Select,Page.Play,Page.Pause,Page.Bag,Page.Stats,Page.Tapes,Page.Air,Page.Options}){
            if(p==Page.Play){Begin(true);chain=3;chainTime=8;bestChain=kills=3;souls=178;signalTime=0;}
            if(p==Page.Air)OpenAir();else Menu(p);
            yield return new WaitForSeconds(.67f);
            ScreenCapture.CaptureScreenshot(System.IO.Path.Combine(System.IO.Directory.GetCurrentDirectory(),p+"Preview.png"));
            yield return new WaitForSeconds(.47f);
            if(p==Page.Play){
                coach=true;seenLesson=0;Spawn(0,pos+Vector3.forward*7);FirstContact();
                if(sheet==-6&&page==Page.Read){
                    yield return new WaitForSecondsRealtime(.32f);
                    ScreenCapture.CaptureScreenshot(System.IO.Path.Combine(System.IO.Directory.GetCurrentDirectory(),"LessonPreview.png"));
                    yield return new WaitForSecondsRealtime(.32f);CloseText();
                }
                coach=false;
                SetPin(new Vector3(-52,0,15),"Западный порт");mapPreview58=true;
                for(int mode=0;mode<2;mode++){
                    showTasks=mode==1;
                    yield return new WaitForSeconds(.46f);
                    ScreenCapture.CaptureScreenshot(System.IO.Path.Combine(System.IO.Directory.GetCurrentDirectory(),mode==0?"AtlasPreview.png":"JobsPreview.png"));
                    yield return new WaitForSeconds(.43f);
                }
                showTasks=false;zoom59=2;mapCenter=new Vector2(0,0);
                yield return new WaitForSecondsRealtime(.4f);
                ScreenCapture.CaptureScreenshot(System.IO.Path.Combine(System.IO.Directory.GetCurrentDirectory(),"ZoomPreview.png"));
                yield return new WaitForSecondsRealtime(.4f);
                mapPreview58=false;
                OpenText(-5);
                yield return new WaitForSecondsRealtime(.4f);
                ScreenCapture.CaptureScreenshot(System.IO.Path.Combine(System.IO.Directory.GetCurrentDirectory(),"LockerPreview.png"));
                yield return new WaitForSecondsRealtime(.4f);CloseText();
            }
        }
        Main();
        Debug.Log("MENU PREVIEW OK");Application.Quit();
    }
    IEnumerator Frame(string name){
        var path=System.IO.Path.Combine(System.IO.Directory.GetCurrentDirectory(),name+".png");
        Debug.Log("Capturing "+path);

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
    static void FailTest(string line,string stack,LogType kind){
        if(kind==LogType.Exception||kind==LogType.Error||kind==LogType.Assert)Application.Quit(2);
    }
    IEnumerator Check(){
        Application.runInBackground=true;coach=false;
        Debug.Log("Starting native checks");
        Application.logMessageReceived+=FailTest;
        CheckWeight60();CheckDeck60();ContactShadow();
        for(int a=0;a<9;a++){
            var model=arc.cast[a].Spawn("Fall test");
            model.transform.position=Vector3.up*.03f+Vector3.forward*-3;
            int contacts=0;
            var rag=model.AddComponent<Fall57>();rag.StartFall(arc,a,a%2==0?-Vector3.forward:Vector3.forward,p=>contacts++,1.12f,shade);
            for(int j=0;j<52;j++)rag.Tick(.033f);
            if(!rag.Settled||contacts!=1)throw new System.Exception("Physics "+a);
            if(a==3){
                avatar.SetActive(false);
                cam.transform.SetPositionAndRotation(new Vector3(1.7f,1.8f,-5.7f),Quaternion.Euler(38,-54,0));
                yield return Frame("Fall57");
            }
            model.SetActive(false);Destroy(model);
        }
        Debug.Log("FALL OK / 9 bodies");
        Begin(true);
        for(int i=0;i<2;i++){
            var npc=nodes.Find(s=>s.type==4&&s.id==i+1);
            Talk(npc);CloseText();
            var parcel=nodes.Find(s=>s.type==14&&s.id==i);
            Warp(parcel.p+Vector3.forward*.6f);Physics.SyncTransforms();
            if(!Reach(parcel))throw new System.Exception("Errand blocked "+i);
            near=parcel;Interact();Talk(npc);CloseText();
        }
        if(FinishedErrands()!=2||meds!=3||souls!=100)throw new System.Exception("Parcel rewards");
        kills=3;completedCalls=1;RadioTime(.1f);
        Menu(Page.Pause);yield return null;yield return Frame("Pause58");
        Menu(Page.Bag);yield return null;yield return Frame("Bag58");
        Menu(Page.Stats);yield return null;yield return Frame("Stats58");
        Menu(Page.Tapes);yield return null;yield return Frame("Deck58");
        OpenAir();yield return null;yield return Frame("Radio58");
        CommitAir();CommitAir();CommitAir();
        hp=42;AirKill();
        if(hp!=50||chosen[2]!=6||Pending()>=0)throw new System.Exception("Air receiver");
        Begin(true);
        if(chosen[0]!=-1||unlocked[1]||FinishedErrands()!=0)throw new System.Exception("Air reset");
        Debug.Log("AIR OK / 2 errands, 3 stations, bonus, reset");
        CheckPort59();yield return null;
        yield return ShopTest();
        Begin(true);
        foreach(int idx in new[]{3,0,1,2,3,6,4,5,7,8,9}){
            var site=nodes.Find(s=>s.type==12&&s.id==idx);
            near=site;Warp(site.p+Vector3.back*.64f);
            if(Physics.CheckCapsule(pos+Vector3.up*.29f,pos+Vector3.up*1.41f,.23f,1)){
                bool clear=false;
                for(int dir=0;dir<16;dir++){
                    Warp(site.p+Quaternion.Euler(0,22.5f*dir,0)*Vector3.forward*1.46f);
                    if(!Physics.CheckCapsule(pos+Vector3.up*.29f,pos+Vector3.up*1.41f,.23f,1)&&Reach(site)){clear=true;break;}
                }
                if(!clear)throw new System.Exception("Blocked pickup "+idx);
            }
            if(idx>=7){
                clock=0;Interact();
                if(jam<=0||site.done)throw new System.Exception("Early relay");
                jam=0;clock=targetBand[idx-7]/(.63f+(idx-7)*.13f);
            }
            torch=true;Interact();
            if(page==Page.Read)CloseText();
            if(idx==3&&!Paper(0)&&site.done)throw new System.Exception("Mio early claim");
            if(idx!=3&&!site.done)throw new System.Exception("Mio unreachable "+idx);
        }
        if(relays!=7||mio!=127||!plane||souls!=422)throw new System.Exception("Mio rewards "+souls);
        foreach(var set in nodes)if(set.type==13){
            Warp(set.p+Vector3.back);near=set;Interact();
            if(sheet!=-4||Time.timeScale>0)throw new System.Exception("Tuner start");
            needle=targetHz;ResolveSignal(false);
            if(set.id==0)ResolveSignal(true);
            else if(set.id==1){needle=0;ResolveSignal(false);}
            else for(int j=0;j<2;j++){needle=targetHz;ResolveSignal(false);}
            if(page!=Page.Play||!set.done)throw new System.Exception("Tuner exit");
        }
        if(souls!=542||powerRadio!=1)throw new System.Exception("Tuner reward");
        for(int path=0;path<2;path++){
            Begin(true);Warp(batteryAt);if(!Pickup)throw new System.Exception("Battery");
            Carry(path);Warp(feed[path]);
            for(int j=0;j<110;j++)Grid(.05f);
            if(gridReward!=path||souls!=90||carrying)throw new System.Exception("Power");
        }
        Begin(true);
        foreach(var car in arc.cars)if(car.medical){
            var right=car.turn*Vector3.right;var seat=car.point+Vector3.up*1.04f;
            if(!Physics.Raycast(seat+right*2,-right,out var pane,2,1))throw new System.Exception("Window absent "+seat);
            Glass(pane.point);
            if(!car.hit)throw new System.Exception("Window hit "+pane.point);
            Warp(car.point+right*1.45f);Traffic(.02f);Traffic(.02f);
        }
        if(supplies!=4||meds!=6)throw new System.Exception("Supplies "+supplies);
        Debug.Log("CARS OK / "+arc.cars.Count+" vehicles, four single-use kits");
        Debug.Log("AIR OK / sell, loss, tuning, hospital and depot");
        Debug.Log("MIO OK / 7 stops, 3 relays and flyover");
        Main();Select(0);Menu(Page.Select);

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
            Main();Select(i); Menu(Page.Select);
            if(i==0){
                foreach(int f in new[]{0,32,176})
                    if(arc.cast[0].hand[f].x<=0)throw new System.Exception("Wrong handedness");
            }
            yield return new WaitForSeconds(.16f);
            yield return Frame("Hero"+i);
            previewYaw=157;previewDistance=1.56f;
            yield return new WaitForSeconds(.16f);
            yield return Frame("Detail"+i);
            previewDistance=2.42f;
            Begin(true); yield return null; yield return null; yield return Frame("Road"+i);
            if(i==0){
                for(int n=0;n<6;n++){
                    shortGun=n==5;Equip();reload=n==3?.54f:0;melee=n==4?.37f:0;
                    for(int j=0;j<20;j++){
                        Gait(.02f,n==1?.04f:n==2?.11f:0,n==2,n==5,false,false,false);
                        var sample=Current(avatar.GetComponent<MeshRenderer>()).GetVector("_Pose");
                        var grip=arc.cast[0].hand;
                        var expected=avatar.transform.TransformPoint(Wrist64(Vector3.Lerp(grip[(int)sample.x],grip[(int)sample.y],sample.z)));
                        if(Vector3.Distance(weapon.transform.TransformPoint(0,-.021f,-.014f),expected)>.0001f)
                            throw new System.Exception("Grip detached in clip "+n);
                    }
                }
                shortGun=false;Equip();melee=0;
                var label=GameObject.Find("如 月 駅 前 商 店 街");
                if(!label||!label.activeInHierarchy)throw new System.Exception("Sign hidden");
                Vector3 aim=label.transform.position;
                cam.transform.LookAt(aim);
                for(int k=0;k<3;k++){
                    cam.transform.position=Vector3.Lerp(pos+Vector3.up*1.6f,aim,k*.35f);
                    arc.UpdateSigns(cam,pos);
                    if(!label.activeInHierarchy)throw new System.Exception("Sign lost at "+k);
                }
                yield return Frame("Sign57");
                Debug.Log("SIGN OK / near-middle-far + right-hand grip");
            }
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
        Damage(walker,1,0,-1,false,.42f);
        Verify56(walker.stun>=.54f&&walker.wind==0,"low hit cancels strike");
        for(int i=0;i<6;i++)SurvivorPose(walker,.02f,false);
        Verify56(Current(walker.obj.GetComponent<MeshRenderer>()).GetVector("_Pose").x>=120,"leg recoil");
        Debug.Log("RECOIL OK / low hit, stagger and pose");
        Debug.Log("READ / JOURNAL / QUIET STREET OK");
        yield return StreetsCheck();
        StartCity(true);
        for(int i=0;i<3;i++){Damage(huntTarget,9999);Hunt(.01f);if(i<2)Hunt(5.1f);}
        if(huntTarget!=null||souls<210)throw new System.Exception("Intercept");
        StartCity(true);
        Damage(huntTarget,9999);Hunt(.01f);
        int score=souls;
        CashHunt();CashHunt();
        if(Hunting||souls!=score+45)throw new System.Exception("Early payout");
        Debug.Log("INTERCEPT OK / 3 stages and early payout");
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
        var driver=mobs[0];
        Warp(new Vector3(77,0,-9.3f));
        for(int phase=2;phase<=3;phase++){
            Damage(driver,9999);
            if(driver.hp<=0||driver.duel.phase!=phase||driver.duel.move!=Act.Train||driver.duel.lanes.Count!=phase)
                throw new System.Exception("Skipped phase "+phase);
            safe=10;
            for(int j=0;j<90;j++){
                DuelStep(driver,.025f);
                if(j==51&&phase==3){
                    cam.transform.SetPositionAndRotation(new Vector3(80,2.4f,-12.5f),Quaternion.Euler(10,0,0));
                    Tick64(0);yield return Frame("Train57");
                }
            }
        }
        Warp(new Vector3(80,0,-9.3f));ArmDuel(driver,Act.Train);
        if(driver.duel.lanes.Count!=2)throw new System.Exception("Track outside arena");
        foreach(Act act in System.Enum.GetValues(typeof(Act))){
            ArmDuel(driver,act);safe=10;
            for(int j=0;j<110;j++)DuelStep(driver,.025f);
        }
        Debug.Log("DUEL OK / phase gates and 5 moves");
        Damage(driver,9999);
        if(!won)throw new System.Exception("Boss");
        Debug.Log("KISARAGI NATIVE OK");
        yield return null;
        Application.Quit();
    }
}
