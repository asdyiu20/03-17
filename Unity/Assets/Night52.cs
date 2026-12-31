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
    Fall57 fallen;
    GameObject avatar,weapon,turret,echo;
    CharacterController body;
    Transform rig;
    bool reflectWet=false;
    bool torch,mapHeld,showTasks,winded;
    float sensitivity=1f;
    Street55 street;
    WetNight57 wet;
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
    float yaw,pitch=12.8f,vertical,clock,fire,raise,reload,guard=5,slash,safe,boost,stasis,attack,spawnIn,gunClock,life,signalTime,echoLife,echoWait,echoIndex;
    float hp,energy,volume=.48f,baseHealth,damage;
    int hero,souls,kills,meds,ammo,flags,phones,combo,wins,tape;
    int[] ranks=new int[6];
    float[] cd=new float[3];
    bool shortGun,depot,won,blocked,freezeSpent,returnConfirm;
    string notice="";
    enum Page { Select, Play, Pause, Bag, Stats, Tapes, Options, Read, End, Air }
    Page page;
    readonly List<GameObject> temporary=new List<GameObject>();
    readonly List<Vector3> record=new List<Vector3>();
    Vector3[] recording;
    Vector3? anchor;
    Vector3 pos=>rig.position;
    int MaxAmmo=>shortGun?2:hero==1?100:8;
    float MaxEnergy=>100+15*ranks[1]+(Paper(6)?8:0)+(Own(3)?12:0);
    float Power=>damage+5*ranks[2];
    int Level=>1+ranks[0]+ranks[1]+ranks[2]+ranks[3]+ranks[4]+ranks[5];
    static Vector3 Flat(Vector3 p)=>new Vector3(p.x,0,p.z);
    static bool Key(KeyCode c)=>Input.GetKeyDown(c);
    void OnDestroy(){DisposePrint();arc?.Dispose();}
    void Start(){
        arc=new Archive52();
        cam=Camera.main;
        if(!cam){
            cam=new GameObject("Камера").AddComponent<Camera>();cam.tag="MainCamera";
            cam.gameObject.AddComponent<AudioListener>();
        }
        if(!FindAnyObjectByType<AudioListener>())cam.gameObject.AddComponent<AudioListener>();
        cam.clearFlags=CameraClearFlags.SolidColor;
        cam.backgroundColor=new Color(.11f,.161f,.29f);
        cam.nearClipPlane=.045f;cam.farClipPlane=105;
        SetUpRain();
        wet=cam.gameObject.AddComponent<WetNight57>(); wet.Setup(cam,arc);LoadPrint();
        street=Street55.Build(arc);
        sounds=gameObject.AddComponent<AudioSource>();weather=gameObject.AddComponent<AudioSource>();
        SetupMix();weather.clip=arc.audio["rain"];weather.loop=true;weather.volume=.12f;weather.Play();
        var floor=new GameObject("Асфальт").AddComponent<BoxCollider>();floor.center=Vector3.down*.5f;floor.size=new Vector3(205,1,190);
        rig=new GameObject("Игрок").transform;
        rig.gameObject.layer=2;
        body=rig.gameObject.AddComponent<CharacterController>();body.radius=.235f;body.height=1.67f;body.center=Vector3.up*.84f;
        body.stepOffset=.32f;body.skinWidth=.025f;
        Stairs();Physics.SyncTransforms();
        Select(0);
        Menu(Page.Select);
        if(Array.IndexOf(Environment.GetCommandLineArgs(),"-nightTest")>=0)StartCoroutine(Check());
        else if(Array.IndexOf(Environment.GetCommandLineArgs(),"-compare61")>=0)StartCoroutine(CompareFrames61());
        else if(Array.IndexOf(Environment.GetCommandLineArgs(),"-preview59")>=0)StartCoroutine(MenuPreview58());
    }
    float mechanics=.62f,steps=.55f,foes=.58f,shower=.56f;
    AudioSource weapons59,steps59;
    readonly AudioSource[] voices59=new AudioSource[9];
    int voiceIndex;
    void SetupMix(){
        weapons59=gameObject.AddComponent<AudioSource>();steps59=gameObject.AddComponent<AudioSource>();
        for(int i=0;i<voices59.Length;i++){
            var player=voices59[i]=new GameObject("Голос "+i).AddComponent<AudioSource>();
            player.transform.SetParent(transform,false);player.playOnAwake=false;
            player.spatialBlend=.86f;player.dopplerLevel=0;player.minDistance=3;player.maxDistance=29;
            player.rolloffMode=AudioRolloffMode.Linear;
        }
        Mix59();
    }
    void Mix59(){
        AudioListener.volume=volume;weapons59.volume=mechanics;steps59.volume=steps;
        foreach(var voice in voices59)voice.volume=foes;
    }
    void Voice59(Vector3 at,string id,float gain){
        if(!arc.audio.TryGetValue(id,out var clip)||(pos-at).sqrMagnitude>841)return;
        var source=voices59[voiceIndex++%voices59.Length];
        source.Stop();source.transform.position=at+Vector3.up;
        source.PlayOneShot(clip,gain);
    }
    void Sound(string id,float gain=.4f){
        if(!arc.audio.TryGetValue(id,out var clip))return;
        if(id.StartsWith("wet")||id.StartsWith("dry"))steps59.PlayOneShot(clip,gain);
        else if(id=="bash"||id=="gun"||id=="mag"||id=="blast"||id=="sentry"||id=="spark"||id=="shards")weapons59.PlayOneShot(clip,gain);
        else sounds.PlayOneShot(clip,gain);
    }
    void Tell(string s){notice=s;signalTime=2.7f;}
    void Menu(Page next){
        if(page==Page.Read&&next!=Page.Read)Time.timeScale=1;
        switched=Real;bookHeld=false;page=next;returnConfirm=false;mapHeld=false;showTasks=false;
        Cursor.lockState=next==Page.Play?CursorLockMode.Locked:CursorLockMode.None;
        Cursor.visible=next!=Page.Play;
    }
    void Warp(Vector3 p){ResetMotion();body.enabled=false;rig.position=p+Vector3.up*.04f;body.enabled=true;vertical=0;yaw=0;pitch=2.464f;aimBlend=0;jumpOrigin=p.y;}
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
        if(fallen){fallen.ResetBody();fallen=null;}
        ClearStars();starDelay=0;BeginGuide();ResetReceiver();decision=0;huntTarget=null;avatar.SetActive(true);
        winded=false;visited.Clear();
        if(fresh){bellRelic=false;pagesFound=0;ranks=new int[6];souls=tape=0;damage=32;baseHealth=100;shortGun=false;looted.Clear();fullRoll=false;foreach(var photo in photos)if(photo)Destroy(photo);}
        foreach(var o in temporary)if(o)Destroy(o);
        temporary.Clear();mobs.Clear();nodes.Clear();record.Clear();
        if(turret)Destroy(turret);if(echo)Destroy(echo);
        Warp(new Vector3(0,0,-4));rig.rotation=Quaternion.identity;
        hp=baseHealth;energy=MaxEnergy;meds=2;flags=phones=kills=wins=combo=0;
        attack=fire=raise=melee=boost=safe=life=echoLife=echoWait=stasis=slash=0;
        freezeSpent=won=depot=blocked=false;cd=new float[3];spawnIn=6;
        ResetCombat59();Equip();Populate();InitPort(fresh);AddFirstAid();PlaceStories(fresh);PaperRoute(fresh);Airwaves(fresh);Parking();Residents(fresh);Menu(Page.Play);Tell("У перехода лежит записка. Подойди и нажми E.");
    }
    float previewYaw=202,previewDistance=2.42f;
    void SwapPreview(){if(hero!=2){shortGun=!shortGun;Equip();}}
    void Preview(){
        if(Key(KeyCode.LeftArrow))Select((hero+2)%3);
        if(Key(KeyCode.RightArrow))Select((hero+1)%3);
        for(int j=0;j<3;j++)if(Key((KeyCode)((int)KeyCode.Alpha1+j)))Select(j);
        if(Key(KeyCode.Tab))SwapPreview();
        if(Key(KeyCode.F3))CyclePreview();
        if(Key(KeyCode.F2)){fromStart=true;Menu(Page.Options);return;}
        if(Input.GetMouseButton(0)&&Input.mousePosition.x>Screen.width*.5f)previewYaw-=Input.GetAxisRaw("Mouse X")*4;
        previewDistance=Clamp(previewDistance-Input.mouseScrollDelta.y*.16f,.98f,2.52f);
        if(Input.GetMouseButtonDown(1)){previewYaw=202;previewDistance=2.42f;}
        cam.fieldOfView=51;
        cam.transform.position=pos+new Vector3(-.413f*previewDistance,Lerp(1.48f,.92f,(previewDistance-.98f)/1.44f),-previewDistance);
        cam.transform.rotation=Quaternion.identity;
        rig.rotation=Quaternion.Euler(0,previewYaw,0);
        PreviewGait(Time.deltaTime);
        if(Key(KeyCode.Return)||Key(KeyCode.Space))StartCity(Key(KeyCode.Space));
    }
    Mob huntTarget;
    float huntLeft;
    int huntStage;
    float decision;
    bool Hunting=>huntTarget!=null||decision>0;
    static readonly int[] pot={0,45,105,210};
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
        huntTarget.max=Round(huntTarget.max*(huntStage==0?1.35f:huntStage==1?2.1f:1.6f));
        huntTarget.hp=huntTarget.max;
        huntLeft=huntStage==0?30:huntStage==1?25:23;
        Tell("Перехват    /    Найди цель с золотой меткой");
    }
    void Hunt(float dt){
        if(!Hunting)return;
        if(depot||hp<=0){decision=0;huntTarget=null;return;}
        if(decision>0){
            if(Key(KeyCode.P)){CashHunt();return;}
            decision=Max(0,decision-dt);
            if(decision==0)NextHunt();
            return;
        }
        if(huntTarget.hp<=0){
            huntTarget=null;
            if(++huntStage==3)CashHunt();
            else{decision=5;Sound("fork");}
        }else if((huntLeft-=dt)<=0){huntTarget=null;Tell("Время вышло. Продолжай исследовать город.");}
    }
    void CashHunt(){
        if(!Hunting&&huntStage!=3)return;
        decision=0;souls+=pot[huntStage];Sound("seal");
        if(huntStage==3){meds++;for(int i=0;i<3;i++)cd[i]=0;}
        Tell("Перехват    /    +"+pot[huntStage]+" душ"+(huntStage==3?"    •    +1 аптечка    •    Навыки готовы":""));
        huntStage=0;
    }
    void DrawHunt(){
        if(decision>0){
            Panel(402,25,476,62,true);
            Heading("P    Забрать "+pot[huntStage]+" душ     /     Через "+CeilToInt(decision)+" с играем за "+pot[huntStage+1],420,37,18,Gold,440);
            RectInk(411,81,455*decision/5,2,Gold);return;
        }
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
        Mix59();
        if(Key(KeyCode.F8))flashes=1-flashes;
        if(page==Page.Air){KeysAir();return;}
        if(page==Page.Read){
            if(sheet==-6){
                if(Key(KeyCode.K))coach=false;
                if(Key(KeyCode.K)||Key(KeyCode.Return)||Key(KeyCode.KeypadEnter)||Key(KeyCode.Escape)||Input.GetMouseButtonDown(1))CloseText();
                return;
            }
            if(sheet==-5){
                if(Key(KeyCode.Escape)){CloseText();return;}
                for(int i=0;i<3;i++)if(Key(KeyCode.Alpha1+i)||Key(KeyCode.Keypad1+i)){LockerAnswer(i);return;}
                return;
            }
            if(sheet==-4){Broadcast(Min(.05f,Time.unscaledDeltaTime));return;}
            if(sheet==-2){
                if(Key(KeyCode.LeftArrow))chapter=(chapter+5)%6;
                if(Key(KeyCode.RightArrow))chapter=(chapter+1)%6;
                if(Key(KeyCode.K)){coach=!coach;Tell(coach?"Обучение включено":"Обучение отключено");return;}
        if(Key(KeyCode.N)){CloseText();return;}
            }
            if(Key(KeyCode.E)||Key(KeyCode.Escape)||Key(KeyCode.Return))CloseText();return;}
        float dt=Min(.05f,Time.deltaTime);
        if(page==Page.Play){
            if(!depot&&Key(KeyCode.U))bookHeld=!bookHeld;
            if(mapHeld&&Key(KeyCode.Escape))bookHeld=false;
            bool held=(mapPreview58||bookHeld||Input.GetKey(KeyCode.M))&&!depot;
            if(held!=mapHeld){
                mapHeld=held;showTasks=bookHeld;zoom59=0;
                Cursor.lockState=held?CursorLockMode.None:CursorLockMode.Locked;
                Cursor.visible=held;
                return;
            }
            if(mapHeld){Pan59(dt);return;}
        }
        if(page==Page.Select){Preview();return;}
        if(page==Page.End){if(fallen)fallen.Tick(dt);if(Key(KeyCode.Return))Begin(won);if(Key(KeyCode.Escape))Main();return;}
        if(Key(KeyCode.Escape)){Menu(page==Page.Options ? (fromStart?Page.Select:Page.Pause) : page==Page.Play?Page.Pause:Page.Play);return;}
        if(page==Page.Options){if(Key(KeyCode.F4))showRadar=!showRadar;return;}
        if(Key(KeyCode.O)){OpenAir();return;}
        if(page==Page.Pause&&Key(KeyCode.F2)){fromStart=false;Menu(Page.Options);return;}
        if(Key(KeyCode.I))Menu(page==Page.Bag?Page.Play:Page.Bag);
        if(Key(KeyCode.L))Menu(page==Page.Stats?Page.Play:Page.Stats);
        if(Key(KeyCode.T)&&page!=Page.Play)Menu(Page.Tapes);
        else if(Key(KeyCode.T))torch=!torch;
        if(page==Page.Tapes&&echoLife<=0)for(int j=0;j<3;j++)if(Key((KeyCode)((int)KeyCode.Alpha1+j)))tape=j;
        if(page!=Page.Play)return;
        RadioTime(dt);melee-=dt;clock+=dt;signalTime-=dt;fire-=dt;raise-=dt;slash-=dt;safe-=dt;boost-=dt;stasis-=dt;guard+=dt;
        for(int i=0;i<3;i++)cd[i]=Max(0,cd[i]-dt);
        if(reload>0 && (reload-=dt)<=0)ammo=MaxAmmo;
        if(Key(KeyCode.N)){if(Venue(pos)>=0)chapter=Venue(pos);OpenText(-2);return;}
        if(Key(KeyCode.H))Heal();
        if(Key(KeyCode.Tab))Swap59();
        if(Key(KeyCode.R)&&hero!=2)Reload();
        GuideTick(dt);
        if(!depot&&Input.mouseScrollDelta.y!=0)ChooseInteraction(Input.mouseScrollDelta.y>0?-1:1);
        if(Key(KeyCode.Q))UseFrame();
        if(Key(KeyCode.Alpha4)&&!depot&&!cameraOn)PlayEcho();
        if(Key(KeyCode.E)&&!cameraOn&&!Input.GetKey(KeyCode.F)){Interact();if(page!=Page.Play)return;}
        CutTime(dt);if(Input.GetMouseButtonDown(1)&&parryLock<=0&&slash<=0&&vertical<=0&&energy>=12){guard=0;parryLock=.52f;}
        blocked=hero==2&&Input.GetMouseButton(1)&&energy>=12&&slash<=0&&vertical<=0;
        Move(dt);if(slash>0&&hero==2)rig.rotation=cutHeading;CameraTick();
        if(!cameraOn){
        if(Key(KeyCode.Z))Skill(0);
        if(Key(KeyCode.X))Skill(1);
        if(Key(KeyCode.C))Skill(2);
        if(Key(KeyCode.V)&&fire<=0&&reload<=0){if(hero==2)StartCut(2);else Cut(2.15f,Power*(2.35f+.32f*ranks[3]));}
        if(hero==2&&Key(KeyCode.R)&&fire<=0&&!blocked)ThrowStars();
        if(Input.GetMouseButton(0)&&fire<=0&&reload<=0&&!blocked){
            if(hero==2)StartCut(nextCut);else Shoot();
        }
        }
        StarsTick(dt);UpdateWorld(dt);
        Combat(dt);Hunt(dt);FirstContact();
        if(hp<=0&&!won){
            if(weapon)weapon.SetActive(false);
            avatar.SetActive(true);fallen=avatar.AddComponent<Fall57>();
            fallen.StartFall(arc,hero,-rig.forward+travelVelocity*.19f,BodyImpact,1.12f,shade);
        }
        if(hp<=0||won)Menu(Page.End);
    }
    void Main(){
        ClearStars();
        melee=slash=reload=kick=0;torch=false;previewMode=0;previewDistance=2.42f;previewYaw=202;huntTarget=null;
        foreach(var o in temporary)if(o)Destroy(o);
        if(turret)Destroy(turret);if(echo)Destroy(echo);
        Select(hero);Menu(Page.Select);
    }
    void Heal(){if(meds>0&&hp<baseHealth){hp=Min(baseHealth,hp+(Own(1)?10:0)+((supplies>=3?65:45)+(courier==4?5:0)));meds--;Sound("seal");}}
    float melee;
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
            var tones=new Color[21];
            for(int i=0;i<21;i++)tones[i]=new Color(.012f,.014f,.021f,i==0?.97f:0);
            mesh.colors=tones;
            o.AddComponent<MeshRenderer>().sharedMaterial=new Material(Shader.Find("Sprites/Default")){renderQueue=2990};
            shade=o.transform;
        }
        shade.GetComponent<MeshRenderer>().enabled=!fallen;
        var ground=Physics.Raycast(pos+Vector3.up*.22f,Vector3.down,out var hit,4,1)?hit.point.y:0;
        shade.position=new Vector3(pos.x,ground+.061f,pos.z);
        shade.localScale=new Vector3(1.48f,1,1.67f)*Clamp(1-.26f*(pos.y-ground),.45f,1);
    }
    void LateUpdate(){
        if(!rain||!rig)return;
        arc.UpdateSigns(cam,pos);ContactShadow();
        bool outside=page==Page.Select||!Indoors(pos);
        wet.grid=flags&3;wet.enabled=outside;wet.reflect=reflectWet;rain.SetActive(outside);
        if(outside&&(page==Page.Select||page==Page.Play&&!mapHeld))street.Wind(page==Page.Select?Time.time:clock);
        weather.volume=MoveTowards(weather.volume,(outside?.21f:.042f)*shower,.5f*Time.unscaledDeltaTime);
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
    void Pose(GameObject o,int offset,float frame,int span){
        float t=Repeat(frame,span);
        int a=FloorToInt(t),b=(a+1)%span;
        ApplyPose(o,new Vector4(offset+a,offset+b,t-a,0));
    }
    void Move(float dt){
        yaw+=Input.GetAxisRaw("Mouse X")*2.5f*sensitivity;pitch=Clamp(pitch-Input.GetAxisRaw("Mouse Y")*2*sensitivity,-36,58);
        var heading=Quaternion.Euler(0,yaw,0);
        Vector3 input=new Vector3((Input.GetKey(KeyCode.D)?1:0)-(Input.GetKey(KeyCode.A)?1:0),0,(Input.GetKey(KeyCode.W)?1:0)-(Input.GetKey(KeyCode.S)?1:0)).normalized;
        bool moving=input.sqrMagnitude>.01f,aim=Input.GetMouseButton(1)&&hero!=2;
        if(energy<=1)winded=true;
        if(energy>=Min(20,MaxEnergy*.2f))winded=false;
        bool sprint=moving&&Input.GetKey(KeyCode.LeftShift)&&!winded&&!blocked&&!aim&&raise<=0&&slash<=0&&reload<=0&&!Input.GetMouseButton(0);
        energy=Clamp(energy+dt*(sprint?(fullRoll?-9.75f:-13):17+1.8f*ranks[1]),0,MaxEnergy);
        BufferJump(dt,Key(KeyCode.Space),body.isGrounded);
        Vector3 previousPos=pos;
        bool ready=blocked||aim||raise>0||(hero!=2&&Input.GetMouseButton(0)&&reload<=0);
        bool side=ready&&Abs(input.x)>.7f;
        float speed=sprint?RunRate[hero]:ready?ReadyRate[hero]*(side?.83f:1):WalkRate[hero];
        float traction=fallTime>.06f?10:moving?(hero==1?11.9f:14.6f):17;
        travelVelocity=Vector3.MoveTowards(travelVelocity,heading*input*speed,traction*dt);
        MoveOnDeck(dt,heading*input);
        var p=pos;
        if(depot){p.x=Clamp(p.x,69.8f,90.2f);p.z=Clamp(p.z,-13,13);}
        else{p.x=Clamp(p.x,-84,89);p.z=Clamp(p.z,-32,84);if(p.x>68&&p.z<16)p.z=16;}
        if(p!=pos)rig.position=p;
        if(moving||ready)rig.rotation=Quaternion.Slerp(rig.rotation,moving&&!ready&&slash<=0?Quaternion.LookRotation(heading*input):heading,1-Exp(-dt*(ready?18:12)));
        aimBlend=MoveTowards(aimBlend,aim?1:0,5*dt);
        var view=Quaternion.Euler(pitch,yaw,0);
        // Keep the eye on the shoulder and sweep the full boom from the neck.
        float sway=loadBlend*(1-aimBlend)*(ready?0:1),wave=gait*2*PI;
        float bounce=(.005f+.008f*runBlend)*sway*Sin(2*wave)-.027f*compression;
        float rise=fallTime>0?Max(0,pos.y-jumpOrigin):0;
        Vector3 pivot=pos+Vector3.up*(1.21f-.42f*rise+.19f*aimBlend+(depot?.26f:0)+bounce);
        float shoulder=.43f+sway*(.016f+.014f*runBlend)*Sin(wave);
        float length=3.56f-1.52f*aimBlend+.46f*runBlend+(depot?.46f:0);
        bool interior=!depot&&Indoors(pos);
        if(interior)length=Min(length,pos.y>2.8f?1.84f:2.52f);
        // Shorten the boom along its own axis at the ground and ceiling, so
        // looking up or down never pulls the aim point away from the character.
        float slope=Sin(pitch*Deg2Rad);
        if(slope<-.001f)length=Min(length,Max(.05f,(pivot.y-.28f)/-slope));
        if(interior&&slope>.001f)length=Min(length,Max(.21f,((pos.y>2.8f?5.97f:2.97f)-pivot.y)/slope));
        Vector3 arm=view*new Vector3(shoulder,0,-length);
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
                if(pos.y>1.3f||Abs(z-pos.z)>9||Abs(Abs(pos.x)-11)>8)continue;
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
        bool close=Vector3.Distance(cameraPoint,pivot)<(interior?1.28f:.91f);
        avatar.SetActive(!close);
        cam.transform.SetPositionAndRotation(close?pos+Vector3.up*1.49f:cameraPoint,view);
        cam.fieldOfView=close?Lerp(65,48,aimBlend):Lerp(52,42,aimBlend);
        Gait(dt,Flat(pos-previousPos).magnitude,!ready&&Flat(pos-previousPos).magnitude>dt*(WalkRate[hero]+.55f),ready,side,ready&&(side?input.x<0:input.z<0),!body.isGrounded&&(vertical>0||fallTime>.065f));
    }
}
