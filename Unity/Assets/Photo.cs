using UnityEngine;
using System.Collections;

public partial class Night52 {
    readonly Vector3[] landmarks={new Vector3(0,8.94f,31.85f),new Vector3(0,3.54f,-19.5f),new Vector3(44.06f,7.2f,26)};
    readonly Vector3[] angles={new Vector3(0,0,18),new Vector3(0,0,-10),new Vector3(34,0,26)};
    readonly string[] subject={"Электричка","Ворота храма","Красный крест"};
    readonly Texture2D[] photos=new Texture2D[3];
    int courier,focus=-1;
    bool cameraOn,fullRoll;
    readonly string[] route={"Рэн   /   Магазин пластинок","Ая   /   Приёмный покой","Исао   /   Крытый рынок","Рэн   /   Магазин пластинок","Плеер Рэна   /   +5 ОЗ за аптечку"};
    readonly string[] speech={
        "Рэн   /   Мать спрятала голос брата на кассете. Отнесёшь Ае?",
        "Ая   /   Он очнулся. Найди его отца, Исао. Он на западном рынке.",
        "Исао   /   Два стука по батарее — значит, дома. Передай Рэну, что я иду.",
        "Рэн   /   Два раза… Я уже забыл этот звук. Плеер оставь себе."
    };
    void Talk(Site s){
        if(courier==4||s.id!=courier%3){Tell(route[courier]);return;}
        Tell(speech[courier++]);signalTime=6;
        souls+=courier==4?90:35;
        if(courier==4)meds++;
        Sound("click");
    }
    void CameraTick(){
        bool was=cameraOn;
        cameraOn=Input.GetKey(KeyCode.F)&&!depot;
        if(was&&!cameraOn&&focus>=0&&!depot&&!photos[focus])StartCoroutine(Photo(focus));
        focus=-1;
        if(!cameraOn)return;
        for(int i=0;i<3;i++){
            var v=cam.WorldToViewportPoint(landmarks[i]);
            if(v.z>0&&Vector3.Distance(pos,angles[i])<7&&Mathf.Abs(v.x-.5f)<.1f&&Mathf.Abs(v.y-.5f)<.15f){focus=i;break;}
        }
    }
    IEnumerator Photo(int i){
        yield return new WaitForEndOfFrame();
        int w=Screen.width/2,h=Screen.height/2;
        var t=new Texture2D(w,h,TextureFormat.RGB24,false);
        t.ReadPixels(new Rect(w/2,h/2,w,h),0,0);
        t.Apply(false,true);photos[i]=t;
        fullRoll=photos[0]&&photos[1]&&photos[2];Sound("click");
        Tell(fullRoll?"Плёнка собрана   /   Бег расходует на 25% меньше сил":subject[i]+"   /   Кадр в инвентаре");
    }
    void Viewfinder(){
        RectInk(318,179,644,2,Cream);RectInk(318,539,644,2,Cream);
        RectInk(318,179,2,360,Cream);RectInk(960,179,2,360,Cream);
        Panel(322,565,638,48,true);
        TextAt(focus>=0?"Отпусти F   /   "+subject[focus]:"Наведи на электричку, ворота храма или крест больницы",343,572,17,Gold);
    }
}