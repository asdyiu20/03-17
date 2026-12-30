using UnityEngine;
using static UnityEngine.Mathf;

public partial class Night52 {
    int mio,relays;
    float jam,flight;
    GameObject plane;
    static readonly Vector3[] parcels={
        new Vector3(-2.66f,.04f,-1.87f),new Vector3(-11,.06f,42.6f),new Vector3(11,.06f,42.6f),
        new Vector3(4.5f,.04f,-22.95f),new Vector3(-11,.06f,24.6f),new Vector3(11,.06f,24.6f),
        new Vector3(-4.82f,.05f,.38f),new Vector3(63.3f,0,45.42f),new Vector3(66.7f,0,36.87f),new Vector3(64.4f,0,24.92f)};
    static readonly float[] targetBand={.31f,.69f,.46f};
    static readonly string[] paperNames={"Поднять письмо","Красный журавль","Синий журавль","Открыть сундук Мио","Медицинский кейс","Ящик механика","Записка у светофора"};
    static readonly string[] messages={
        "Для старшего брата   /   «Я оставила двух журавлей. Одного там, где мы пили кофе, второго в бюро. Встретимся у табличек в храме».   Мио",
        "Красный журавль    •    +35 душ   /   «В аптеке выключили свет. Посвети фонарём между стеллажами».",
        "Синий журавль    •    +35 душ   /   «В мастерской есть такой же ящик. Ищи с фонарём у верстака».",
        "Крылья Мио    •    +120 душ   /   «Я успела на лодку. Не жди меня здесь. Живи за нас обоих». +6 ОЗ за врага. Вернись к светофору.",
        "Дежурная смена    •    Аптечка   /   На дне записка. «Второй ящик отнесли через дорогу, в СТО».",
        "Касса механика    •    +80 душ   /   В крышку вложен рецепт из аптеки.",
        "Последний журавль    •    +77 душ   /   «Мио, я видел огни твоей лодки». Узелок на память даёт +8 к выносливости."};
    bool Paper(int i)=>(mio&(1<<i))!=0;
    float Needle(int i)=>PingPong(clock*(.63f+i*.13f),1);
    void PaperRoute(bool fresh){
        if(fresh)mio=relays=0;
        jam=flight=0;
        for(int i=0;i<parcels.Length;i++){
            if(i<7?Paper(i):(relays&(1<<(i-7)))!=0)continue;
            var s=new Site{type=12,id=i,p=Flat(parcels[i]),obj=new GameObject("Письма Мио")};
            nodes.Add(s);temporary.Add(s.obj);var t=s.obj.transform;t.position=parcels[i];
            void Box(float x,float y,float z,float w,float h,float d,Color c)=>Detail(t,new Vector3(x,y,z),new Vector3(w,h,d),c);
            if(i>=7){
                Box(0,.84f,0,.68f,1.58f,.29f,new Color(.18f,.31f,.3f));
                Box(0,1.68f,0,.81f,.1f,.49f,Ink);
                Box(0,1.3f,0,.55f,.34f,.33f,Cream);
                for(int j=0;j<13;j++)Box((j-6)*.035f,1.37f,0,.01f,j%3==0?.12f:.064f,.35f,Ink);
                for(int j=0;j<5;j++)Box(0,.29f+.054f*j,0,.4f,.026f,.32f,Ink);
                Box(0,.84f,0,.19f,.11f,.36f,Gold);continue;
            }
            if(i!=6){
                t.rotation=Quaternion.Euler(0,new[]{26,72,-72,180,77,-77}[i],0);
                Box(0,.15f,0,.85f,.28f,.47f,i==2?new Color(.14f,.29f,.42f):new Color(.44f,.19f,.14f));
                Box(0,.213f,0,.86f,.022f,.478f,Gold);
                foreach(int dir in new[]{-1,1})Box(.283f*dir,.15f,0,.06f,.3f,.49f,Ink);
                Box(0,.22f,-.265f,.19f,.034f,.062f,Ink);Box(0,.135f,-.251f,.14f,.076f,.014f,Cream);
            }
            var ink=i==0?Cream:i==1?Red:i==2?new Color(.13f,.61f,1):Gold;
            var bird=new GameObject("折り鶴");bird.transform.SetParent(t,false);
            bird.transform.localPosition=Vector3.up*(i==6?.17f:.42f);
            var mesh=new Mesh{vertices=new[]{new Vector3(0,.1f,.12f),new Vector3(0,.08f,-.105f),new Vector3(0,.19f,-.01f),
                new Vector3(-.056f,.056f,0),new Vector3(.056f,.056f,0),new Vector3(-.291f,.176f,.068f),new Vector3(.291f,.176f,.068f),
                new Vector3(0,.32f,-.151f),new Vector3(0,.227f,.25f),new Vector3(0,.249f,-.238f)},
                triangles=new[]{0,1,3,0,1,4,0,3,5,0,4,6,1,3,5,1,4,6,0,1,2,3,1,7,4,1,7,3,0,8,4,0,8,1,7,9}};
            mesh.colors=new[]{Color.white,Color.gray,Color.white,Color.gray,Color.gray,Color.white,Color.white,Color.white,Color.white,Color.gray};
            bird.AddComponent<MeshFilter>().sharedMesh=mesh;
            bird.AddComponent<MeshRenderer>().sharedMaterial=Signal(ink);
            if(i==4||i==5)s.obj.SetActive(false);
        }
    }
    void Flyover(){
        flight=7;plane=new GameObject("Последний самолёт");temporary.Add(plane);
        var t=plane.transform;t.rotation=Quaternion.Euler(0,90,-9);
        Detail(t,Vector3.zero,new Vector3(.77f,.76f,7),Cream);
        Detail(t,Vector3.up*.39f,new Vector3(9,.14f,1.41f),Muted);
        Detail(t,Vector3.back*2.85f,new Vector3(3.35f,.14f,.76f),Gold);
        Detail(t,new Vector3(0,.64f,-2.86f),new Vector3(.16f,1.22f,1.04f),Red);
        foreach(int j in new[]{-1,1})Detail(t,Vector3.right*(4.51f*j)+Vector3.up*.39f,Vector3.one*.25f,j<0?Red:Jade);
        plane.transform.position=pos+new Vector3(-38,11,0);Sound("wake",.31f);
    }
    void ReadPaper(Site s){
        int i=s.id;
        if(i>=7){
            int k=i-7;
            if(jam>0)return;
            if(Abs(Needle(k)-targetBand[k])>.114f){jam=.78f;Sound("click");return;}
            relays|=1<<k;souls+=25;Sound("fork");
            if(relays==7){Flyover();Tell("Резонанс    /    +20% к пробою стойкости боссов");}
            else Tell("Реле в сети   /   +25 душ. Ищи остальные реле на мостах.");
            s.done=true;near=null;Detail(s.obj.transform,Vector3.up*1.65f,new Vector3(.8f,.08f,.51f),Jade);
            return;
        }
        if(i==6&&!Paper(3)){OpenText(-3,"У светофора   /   «Мио, привяжи золотую птицу здесь. Тогда я пойму, что ты добралась». Ищи письма в чемоданах с журавлями.");return;}
        if(i>=1&&i<=3&&!Paper(0)){Tell("Ищи белую птицу у старта");return;}
        if(i==3&&(mio&6)!=6){Tell("На крышке два углубления для птиц");return;}
        if((i==4||i==5)&&!torch){Tell("Блик в темноте    /    T   Включить фонарик");return;}
        mio|=1<<i;Finish(s);Sound("fork");
        souls+=new[]{0,35,35,120,0,80,77}[i];
        if(i==4)meds++;
        if(i==6)energy=MaxEnergy;
        OpenText(-3,messages[i]+(i==1||i==2?((mio&6)==6?" Оба найдены. Иди к южному храму.":i==1?" Осталось бюро станции.":" Осталась кофейня."):""));
    }
}
