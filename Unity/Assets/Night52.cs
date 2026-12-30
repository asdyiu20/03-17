using System;
using System.Collections.Generic;
using UnityEngine;
using static UnityEngine.Mathf;

// One scene for the station, all four districts and the detached depot.
public partial class Night52 : MonoBehaviour {
    [RuntimeInitializeOnLoadMethod(RuntimeInitializeLoadType.AfterSceneLoad)]
    static void Boot(){if(!FindAnyObjectByType<Night52>())new GameObject("03:17").AddComponent<Night52>();}
    Archive52 arc;
    Camera cam;
    AudioSource sounds,weather;
    GameObject avatar,weapon,turret,echo;
    CharacterController body;
    Transform rig;
    bool torch,mapHeld,showTasks;
    float sensitivity=1f;
    Street55 street;
    GameObject rain;
    void SetUpRain(){
        var seeds=new System.Random(317);
        const int count=2200;
        var verts=new Vector3[count];var ends=new Vector2[count];var order=new int[count];
        for(int i=0;i<count;i+=2){
            verts[i]=verts[i+1]=new Vector3((float)seeds.NextDouble()*22,(float)seeds.NextDouble(),(float)seeds.NextDouble()*22);
            float speed=(float)seeds.NextDouble();
            ends[i]=new Vector2(0,speed);ends[i+1]=new Vector2(1,speed);
            order[i]=i;order[i+1]=i+1;
        }
        var mesh=new Mesh{vertices=verts,uv=ends};
        mesh.SetIndices(order,MeshTopology.Lines,0);
        mesh.bounds=new Bounds(Vector3.zero,Vector3.one*300);
        rain=new GameObject("Дождь");
        rain.AddComponent<MeshFilter>().sharedMesh=mesh;
        rain.AddComponent<MeshRenderer>().sharedMaterial=new Material(Resources.Load<Shader>("Drizzle"));
    }
    readonly System.Random rng=new System.Random(317);
    float yaw,pitch=11,vertical,step,clock,fire,raise,reload,guard=5,slash,safe,boost,stasis,attack,spawnIn,gunClock,life,signalTime,echoLife,echoWait,echoIndex;
    float hp,energy,volume=.42f,baseHealth,damage;
    int hero,souls,kills,meds,ammo,flags,phones,combo,wins,tape;
    int[] ranks=new int[6];
    float[] cd=new float[3];
    bool shortGun,depot,won,blocked,freezeSpent,landed,returnConfirm;
    string notice="";
    enum Page { Select, Play, Pause, Bag, Stats, Tapes, Options, Read, End }
    Page page;
    readonly List<GameObject> temporary=new List<GameObject>();
    readonly List<Vector3> record=new List<Vector3>();
    Vector3[] recording;
    Vector3? anchor;
    Vector3 pos=>rig.position;
    int MaxAmmo=>hero==1?100:shortGun?2:8;
    float MaxEnergy=>100+12*ranks[1];
    float Power=>damage+4*ranks[2];
    int Level=>1+ranks[0]+ranks[1]+ranks[2]+ranks[3]+ranks[4]+ranks[5];
    static Vector3 Flat(Vector3 p)=>new Vector3(p.x,0,p.z);
    static bool Key(KeyCode c)=>Input.GetKeyDown(c);
    void Start(){
        arc=new Archive52();
        cam=Camera.main;
        if(!cam){
            cam=new GameObject("Камера").AddComponent<Camera>();cam.tag="MainCamera";
            cam.gameObject.AddComponent<AudioListener>();
        }
        if(!FindAnyObjectByType<AudioListener>())cam.gameObject.AddComponent<AudioListener>();
        cam.clearFlags=CameraClearFlags.SolidColor;
        cam.backgroundColor=new Color(.087f,.137f,.209f);
        cam.nearClipPlane=.045f;cam.farClipPlane=105;
        SetUpRain();
        street=Street55.Build(arc);
        sounds=gameObject.AddComponent<AudioSource>();weather=gameObject.AddComponent<AudioSource>();
        weather.clip=arc.audio["rain"];weather.loop=true;weather.volume=.12f;weather.Play();
        var floor=new GameObject("Асфальт").AddComponent<BoxCollider>();floor.center=Vector3.down*.5f;floor.size=new Vector3(205,1,190);
        rig=new GameObject("Игрок").transform;
        rig.gameObject.layer=2;
        body=rig.gameObject.AddComponent<CharacterController>();body.radius=.235f;body.height=1.67f;body.center=Vector3.up*.84f;
        body.stepOffset=.32f;body.skinWidth=.025f;
        Physics.SyncTransforms();
        Select(0);
        Menu(Page.Select);
        if(Array.IndexOf(Environment.GetCommandLineArgs(),"-nightTest")>=0)StartCoroutine(Check());
    }
    void Sound(string id,float gain=.4f){if(arc.audio.TryGetValue(id,out var clip))sounds.PlayOneShot(clip,gain);}
    void Tell(string s){notice=s;signalTime=2.7f;}
    void Menu(Page next){
        page=next;returnConfirm=false;mapHeld=false;showTasks=false;
        Cursor.lockState=next==Page.Play?CursorLockMode.Locked:CursorLockMode.None;
        Cursor.visible=next!=Page.Play;
    }
    void Warp(Vector3 p){body.enabled=false;rig.position=p+Vector3.up*.04f;body.enabled=true;vertical=0;yaw=0;pitch=11;}
    void Select(int id){
        if(avatar)Destroy(avatar);
        hero=id;avatar=arc.cast[id].Spawn(Names[id]);avatar.transform.SetParent(rig,false);
        Warp(new Vector3(0,0,-4));shortGun=false;Equip();
        rig.rotation=Quaternion.Euler(0,202,0);
    }
    GameObject Prop(int id){
        var o=Instantiate(arc.props[id]);o.SetActive(true);return o;
    }
    void Equip(){
        if(weapon)Destroy(weapon);
        if(hero!=1){
            weapon=Prop(hero==2?3:shortGun?2:1);
            weapon.transform.SetParent(avatar.transform,false);
        }
        ammo=MaxAmmo;reload=0;
    }
    void Begin(bool fresh){
        huntTarget=null;avatar.SetActive(true);
        visited.Clear();
        if(fresh){pagesFound=0;ranks=new int[6];souls=tape=0;damage=32;baseHealth=100;shortGun=false;looted.Clear();fullRoll=false;foreach(var photo in photos)if(photo)Destroy(photo);}
        foreach(var o in temporary)if(o)Destroy(o);
        temporary.Clear();mobs.Clear();nodes.Clear();record.Clear();
        if(turret)Destroy(turret);if(echo)Destroy(echo);
        Warp(new Vector3(0,0,-4));rig.rotation=Quaternion.identity;
        hp=baseHealth;energy=MaxEnergy;meds=2;flags=phones=kills=wins=combo=0;
        attack=fire=raise=boost=safe=life=echoLife=echoWait=stasis=slash=0;
        freezeSpent=won=depot=blocked=false;cd=new float[3];spawnIn=6;
        Equip();Populate();Menu(Page.Play);Tell("У перехода лежит записка. Подойди и нажми E.");
    }
    bool previewMotion;
    float previewYaw=202,previewDistance=2.42f;
    void SwapPreview(){if(hero!=2){shortGun=!shortGun;Equip();}}
    void Preview(){
        if(Key(KeyCode.LeftArrow))Select((hero+2)%3);
        if(Key(KeyCode.RightArrow))Select((hero+1)%3);
        for(int j=0;j<3;j++)if(Key((KeyCode)((int)KeyCode.Alpha1+j)))Select(j);
        if(Key(KeyCode.Tab))SwapPreview();
        if(Key(KeyCode.F3))previewMotion=!previewMotion;
        if(Key(KeyCode.F2)){fromStart=true;Menu(Page.Options);return;}
        if(Input.GetMouseButton(0)&&Input.mousePosition.x>Screen.width*.5f)previewYaw-=Input.GetAxisRaw("Mouse X")*4;
        previewDistance=Clamp(previewDistance-Input.mouseScrollDelta.y*.16f,.98f,2.52f);
        if(Input.GetMouseButtonDown(1)){previewYaw=202;previewDistance=2.42f;}
        cam.fieldOfView=51;
        cam.transform.position=pos+new Vector3(-.413f*previewDistance,Lerp(1.48f,.92f,(previewDistance-.98f)/1.44f),-previewDistance);
        cam.transform.rotation=Quaternion.identity;
        rig.rotation=Quaternion.Euler(0,previewYaw,0);
        Pose(avatar,previewMotion?176:0,Time.time*(previewMotion?42:12),32,true);
        if(Key(KeyCode.Return)||Key(KeyCode.Space))StartCity(Key(KeyCode.Space));
    }
    Mob huntTarget;
    float huntLeft;
    int huntStage;
    void StartCity(bool timed){
        bool useSecond=shortGun;
        Begin(true);
        if(useSecond){shortGun=true;Equip();}
        if(timed){huntStage=0;NextHunt();}
    }
    void NextHunt(){
        var at=new Vector3(0,0,9);
        for(int i=0;i<24;i++){
            var p=Flat(pos)+Quaternion.Euler(0,yaw+((i%2==0?1:-1)*15*(i/2)),0)*Vector3.forward*10;
            if(Abs(p.x)>82||p.z< -30||p.z>82||Physics.CheckSphere(p+Vector3.up,.5f,1)||!Clear(pos,p))continue;
            at=p;break;
        }
        huntTarget=Spawn(huntStage,at);
        huntLeft=huntStage==0?30:huntStage==1?25:23;
        Tell("Перехват    /    Найди цель с золотой меткой");
    }
    void Hunt(float dt){
        if(huntTarget==null)return;
        if(depot||hp<=0){huntTarget=null;return;}
        if(huntTarget.hp<=0){
            huntTarget=null;
            if(++huntStage==3){souls+=210;Tell("Перехват завершён    /    +210 душ");return;}
            NextHunt();
        }else if((huntLeft-=dt)<=0){huntTarget=null;Tell("Время вышло. Продолжай исследовать город.");}
    }
    void DrawHunt(){
        var p=huntTarget.pos+Vector3.up*2.35f;
        var at=cam.WorldToViewportPoint(p);
        float px=Clamp(640+(at.x-.5f)*Screen.width/GUI.matrix.m00*Sign(at.z),36,1244);
        float py=at.z<=0?341:Clamp(360-(at.y-.5f)*Screen.height/GUI.matrix.m11,114,610);
        RectInk(px-10,py,20,7,Gold);
        Panel(458,24,365,51,true);
        TextAt("ПЕРЕХВАТ   "+(huntStage+1)+" / 3      "+CeilToInt(huntLeft)+" с     "+RoundToInt(Vector3.Distance(pos,huntTarget.pos))+" м",479,35,18,Gold);
    }
    void Update(){
        if(arc==null||!avatar)return;
        AudioListener.volume=volume;
        if(page==Page.Read){if(Key(KeyCode.E)||Key(KeyCode.Escape)||Key(KeyCode.Return))CloseText();return;}
        float dt=Min(.05f,Time.deltaTime);
        if(page==Page.Play){
            bool held=Input.GetKey(KeyCode.M)&&!depot;
            if(held!=mapHeld){
                mapHeld=held;showTasks=false;
                Cursor.lockState=held?CursorLockMode.None:CursorLockMode.Locked;
                Cursor.visible=held;
                return;
            }
            if(mapHeld){if(Key(KeyCode.Tab))showTasks=!showTasks;return;}
        }
        if(page==Page.Select){Preview();return;}
        if(page==Page.End){if(Key(KeyCode.Return))Begin(won);if(Key(KeyCode.Escape))Main();return;}
        if(Key(KeyCode.Escape)){Menu(page==Page.Options ? (fromStart?Page.Select:Page.Pause) : page==Page.Play?Page.Pause:Page.Play);return;}
        if(page==Page.Options)return;
        if(Key(KeyCode.I))Menu(page==Page.Bag?Page.Play:Page.Bag);
        if(Key(KeyCode.L))Menu(page==Page.Stats?Page.Play:Page.Stats);
        if(Key(KeyCode.T)&&page!=Page.Play)Menu(Page.Tapes);
        else if(Key(KeyCode.T))torch=!torch;
        if(page==Page.Tapes&&echoLife<=0)for(int j=0;j<3;j++)if(Key((KeyCode)((int)KeyCode.Alpha1+j)))tape=j;
        if(page!=Page.Play)return;
        clock+=dt;signalTime-=dt;fire-=dt;raise-=dt;slash-=dt;safe-=dt;boost-=dt;stasis-=dt;guard+=dt;
        for(int i=0;i<3;i++)cd[i]=Max(0,cd[i]-dt);
        if(reload>0 && (reload-=dt)<=0)ammo=MaxAmmo;
        if(Key(KeyCode.H))Heal();
        if(Key(KeyCode.Tab)&&hero!=2){shortGun=!shortGun;Equip();Sound("click");}
        if(Key(KeyCode.R)&&hero!=2)Reload();
        if(Key(KeyCode.Q)&&phones==7&&!freezeSpent){stasis=4;freezeSpent=true;Sound("seal");}
        if(Key(KeyCode.Alpha4)&&!depot)PlayEcho();
        if(Key(KeyCode.E)){Interact();if(page!=Page.Play)return;}
        if(Input.GetMouseButtonDown(1))guard=0;
        blocked=hero==2&&Input.GetMouseButton(1)&&energy>0;
        Move(dt);CameraTick();
        if(!cameraOn){
        if(Key(KeyCode.Z))Skill(0);
        if(Key(KeyCode.X))Skill(1);
        if(Key(KeyCode.C))Skill(2);
        if(Key(KeyCode.V)&&fire<=0)Cut(2.15f,Power*2.2f+ranks[3]*8);
        if(hero==2&&Key(KeyCode.R)&&fire<=0)Shoot();
        if(Input.GetMouseButton(0)&&fire<=0&&reload<=0&&!blocked){
            if(hero==2)Cut(2.45f,Power*1.6f);else Shoot();
        }
        }
        UpdateWorld(dt);
        Combat(dt);Hunt(dt);
        if(hp<=0||won)Menu(Page.End);
    }
    void Main(){
        torch=false;previewMotion=false;previewDistance=2.42f;previewYaw=202;huntTarget=null;
        foreach(var o in temporary)if(o)Destroy(o);
        if(turret)Destroy(turret);if(echo)Destroy(echo);
        Select(hero);Menu(Page.Select);
    }
    void Heal(){if(meds>0&&hp<baseHealth){hp=Min(baseHealth,hp+(courier==4?49:44));meds--;Sound("seal");}}
    Transform shade;
    void ContactShadow(){
        if(!shade){
            var o=new GameObject("Тень");
            var mesh=new Mesh();var v=new Vector3[21];var indices=new int[60];
            for(int i=0;i<20;i++){
                float a=i*PI/10;
                v[i+1]=new Vector3(.38f*Cos(a),0,.23f*Sin(a));
                indices[3*i+1]=1+i;indices[3*i+2]=1+(i+1)%20;
            }
            mesh.vertices=v;mesh.triangles=indices;
            o.AddComponent<MeshFilter>().sharedMesh=mesh;
            o.AddComponent<MeshRenderer>().sharedMaterial=Signal(new Color(.047f,.053f,.082f));
            shade=o.transform;
        }
        var ground=Physics.Raycast(pos+Vector3.up*.22f,Vector3.down,out var hit,4,1)?hit.point.y:0;
        shade.position=new Vector3(pos.x,ground+.061f,pos.z);
        shade.localScale=Vector3.one*Clamp(1-.26f*(pos.y-ground),.45f,1);
    }
    void LateUpdate(){
        if(!rain||!rig)return;
        arc.UpdateSigns(cam,pos);ContactShadow();
        bool outside=!depot||page==Page.Select;
        rain.SetActive(outside);
        if(outside&&(page==Page.Select||page==Page.Play&&!mapHeld))street.Wind(page==Page.Select?Time.time:clock);
        weather.volume=outside?.12f:.013f;
        var f=cam.transform.forward;
        Shader.SetGlobalVector("_Flashlight",new Vector4(f.x,f.y,f.z,torch?1:0));
        Shader.SetGlobalFloat("_NightTime",page==Page.Select?Time.time:clock);
    }
    void Reload(){if(ammo<MaxAmmo&&reload<=0){reload=shortGun?1.58f:.95f;Sound("mag");}}
    MaterialPropertyBlock poseData;
    MaterialPropertyBlock Current(MeshRenderer draw){
        if(poseData==null)poseData=new MaterialPropertyBlock();
        draw.GetPropertyBlock(poseData);
        return poseData;
    }
    void Tint(GameObject o,Color tone){
        var draw=o.GetComponent<MeshRenderer>();
        Current(draw).SetColor("_Tint",tone);
        draw.SetPropertyBlock(poseData);
    }
    void Pose(GameObject o,int offset,float frame,int span,bool player=false){
        float t=Repeat(frame,span);
        int a=FloorToInt(t),b=(a+1)%span;
        var draw=o.GetComponent<MeshRenderer>();
        Current(draw).SetVector("_Pose",new Vector4(offset+a,offset+b,t-a,0));
        draw.SetPropertyBlock(poseData);
        if(!player||!weapon)return;
        var hands=arc.cast[hero].hand;
        if(offset+b<hands.Length&&offset+a<hands.Length)
            weapon.transform.localPosition=Vector3.Lerp(hands[offset+a],hands[offset+b],t-a);
        if(hero==2){
            var ready=Quaternion.LookRotation(new Vector3(-.47f,-.56f,-.68f),Vector3.right);
            weapon.transform.localRotation=slash>0?Quaternion.Euler(0,Lerp(82,-80,slash/.43f),0):ready;
        }else weapon.transform.localRotation=Quaternion.Euler(raise>0?0:50,0,0);
    }
    void Move(float dt){
        yaw+=Input.GetAxisRaw("Mouse X")*2.5f*sensitivity;pitch=Clamp(pitch-Input.GetAxisRaw("Mouse Y")*2*sensitivity,-36,58);
        var heading=Quaternion.Euler(0,yaw,0);
        Vector3 input=new Vector3((Input.GetKey(KeyCode.D)?1:0)-(Input.GetKey(KeyCode.A)?1:0),0,(Input.GetKey(KeyCode.W)?1:0)-(Input.GetKey(KeyCode.S)?1:0)).normalized;
        bool moving=input.sqrMagnitude>.01f,aim=Input.GetMouseButton(1)&&hero!=2;
        bool sprint=moving&&Input.GetKey(KeyCode.LeftShift)&&energy>1&&!blocked&&!aim;
        energy=Clamp(energy+dt*(sprint?(fullRoll?-10.5f:-14):15),0,MaxEnergy);
        if(body.isGrounded){vertical=-1;landed=true;}
        if(landed&&Key(KeyCode.Space)&&energy>17){vertical=6.6f;energy-=18;landed=false;}
        vertical-=16*dt;
        float speed=sprint?6:blocked||aim?2.45f:hero==1?3.2f:3.85f;
        body.Move((heading*input*speed+Vector3.up*vertical)*dt);
        var p=pos;
        if(depot){p.x=Clamp(p.x,69.8f,90.2f);p.z=Clamp(p.z,-13,13);}
        else{p.x=Clamp(p.x,-84,89);p.z=Clamp(p.z,-32,84);if(p.x>68&&p.z<16)p.z=16;}
        if(p!=pos)rig.position=p;
        rig.rotation=Quaternion.Slerp(rig.rotation,moving&&!aim&&raise<=0&&slash<=0?Quaternion.LookRotation(heading*input):heading,dt*16);
        Vector3 pivot=pos+Vector3.up*1.46f;
        var view=Quaternion.Euler(pitch,yaw,0);
        Vector3 arm=view*new Vector3(aim?.43f:.56f,.2f,aim?-1.65f:-3.35f);
        if(Physics.SphereCast(pivot,.14f,arm.normalized,out var wall,arm.magnitude,1))arm=arm.normalized*Max(.14f,wall.distance-.07f);
        Vector3 cameraPoint=pivot+arm;
        cameraPoint.y=Max(.28f,cameraPoint.y);
        if(depot){cameraPoint.x=Clamp(cameraPoint.x,69.4f,90.6f);cameraPoint.z=Clamp(cameraPoint.z,-13.47f,13.47f);}
        else{
            cameraPoint.x=Clamp(cameraPoint.x,-85.37f,89.75f);
            cameraPoint.z=Clamp(cameraPoint.z,-33.34f,84.74f);
            // The low shop canopy and lintel are decorative, outside the walking colliders.
            var bounds=new Bounds();
            for(int i=0;i<5;i++){
                float z=-13+9*i;
                if(Abs(z-pos.z)>9||Abs(Abs(pos.x)-11)>8)continue;
                float x=Sign(pos.x)*11;
                var dir=(cameraPoint-pivot).normalized;
                var line=new Ray(pivot,dir);
                for(int part=-1;part<=1;part++){
                    bounds.center=new Vector3(x+part*4.08f,part==0?3.5f:3.05f,z);
                    bounds.size=part==0?new Vector3(8.32f,.92f,9.32f):new Vector3(1.16f,1.38f,2.66f);
                    if(!bounds.Contains(pivot)&&bounds.IntersectRay(line,out float at)&&at<(cameraPoint-pivot).magnitude)
                        cameraPoint=line.GetPoint(Max(0,at-.015f));
                }
            }
        }
        bool close=Vector3.Distance(cameraPoint,pivot)<.87f;
        avatar.SetActive(!close);
        cam.transform.SetPositionAndRotation(close?pivot:cameraPoint,view);cam.fieldOfView=aim?48:64;
        if(moving&&body.isGrounded&&(step-=dt)<=0){step=sprint?.27f:.41f;Sound("wet"+rng.Next(5),.18f);}
        int clip=slash>0&&hero==2?272+32*combo:!body.isGrounded?240:aim||raise>0||blocked?moving?120:88:sprint?176:moving?32:0;
        Pose(avatar,clip,clip>=272?Clamp((.43f-slash)*72,0,30.99f):clock*(sprint?44:moving?29:12),32,true);
    }
}
