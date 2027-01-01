using UnityEngine;
using static UnityEngine.Mathf;

public partial class Night52 {
    // All cars share one painted shell. Local origin is the centre of the strike.
    Transform Carriage(Mob owner){
        var t=new GameObject("Последний рейс").transform;
        t.SetParent(owner.obj.transform,true);owner.duel.markers.Add(t.gameObject);
        Attach64(t,4,arc.paint,b=>{
            var ox=new Color(.39f,.135f,.092f);
            var trim=new Color(.65f,.49f,.31f);
            var steel=new Color(.21f,.226f,.239f);
            var rubber=new Color(.042f,.043f,.058f);
            var glass=new Color(.065f,.105f,.143f);
            var stripe=new Color(.8f,.28f,.135f);
            var warm=new Color(1,.84f,.47f);
            b.Part(0,1.32f,0,2.4f,2.08f,2.68f,ox,0,.13f);
            b.Part(0,2.38f,0,2.29f,.19f,2.75f,steel,0,.087f);
            b.Part(0,2.52f,0,1.54f,.17f,1.7f,Ink,0,.06f);
            b.Part(0,.27f,0,2.14f,.29f,2.7f,Ink);
            for(int s=-1;s<=1;s+=2){
                b.Part(.86f*s,.19f,0,.28f,.37f,2.39f,rubber);
                b.Part(1.204f*s,1.1f,0,.025f,.106f,2.7f,stripe);
                b.Part(1.207f*s,.52f,0,.023f,.044f,2.7f,trim);
                for(int j=-1;j<=1;j++){
                    b.Part(1.205f*s,1.68f,.84f*j,.03f,.89f,.76f,rubber);
                    b.Part(1.226f*s,1.68f,.84f*j,.02f,.78f,.69f,glass);
                    b.Part(1.238f*s,1.92f,.84f*j,.013f,.027f,.68f,steel);
                }
                // Independent windscreens, recessed destination board, grille and lights.
                void P(float x,float y,float off,float w,float h,float depth,Color c,float roll=0,float bevel=0)
                    =>b.Part(x,y,s*(1.34f+off),w,h,depth,c,roll,bevel);
                P(0,1.31f,.012f,.63f,1.94f,.035f,rubber,0,.04f);
                P(0,1.32f,.039f,.552f,1.87f,.035f,ox);
                P(0,1.68f,.063f,.47f,.83f,.023f,glass,0,.034f);
                P(0,2.25f,.066f,.92f,.214f,.044f,rubber,0,.04f);
                for(int j=0;j<9;j++)P(-.35f+j*.087f,2.25f,.094f,.046f,j%3==0?.113f:.068f,.02f,warm);
                P(0,.31f,.038f,2.36f,.15f,.102f,steel,0,.04f);
                P(0,.28f,.072f,.56f,.23f,.128f,rubber,0,.035f);
                P(0,1.1f,.089f,2.39f,.109f,.024f,stripe);
                P(0,1.17f,.092f,2.39f,.021f,.02f,trim);
                for(int r=-1;r<=1;r+=2){
                    P(.755f*r,1.68f,.023f,.858f,.96f,.05f,rubber,0,.063f);
                    P(.755f*r,1.68f,.054f,.773f,.856f,.032f,glass,0,.059f);
                    P(.755f*r,1.98f,.078f,.771f,.03f,.026f,steel);
                    P(.796f*r,1.485f,.086f,.54f,.022f,.023f,steel,r*23);
                    P(.306f*r,1.3f,.077f,.026f,1.852f,.043f,trim);
                    P(.86f*r,.779f,.04f,.474f,.319f,.083f,rubber,0,.066f);
                    P(.86f*r,.779f,.084f,.334f,.208f,.041f,s>0?warm:Red,0,.04f);
                    P(.754f*r,2.245f,.029f,.183f,.065f,.034f,s>0?Gold:Red);
                    P(.797f*r,.496f,.032f,.787f,.036f,.029f,trim);
                    for(int j=0;j<5;j++)P(.465f*r,.68f+j*.052f,.015f,.18f,.024f,.026f,Ink);
                    for(int j=0;j<16;j++){
                        float x=.36f+Repeat(.351f*j,.76f);
                        P(x*r,.54f+Repeat(.153f*j,.43f),.006f,.013f,.024f+Repeat(.05f*j,.131f),.007f,
                            j%2==0?new Color(.304f,.104f,.084f):new Color(.469f,.177f,.106f));
                    }
                }
            }
        });
        t.gameObject.SetActive(false);return t;
    }
    void Headlamps65(Transform t){
        if(!t.gameObject.activeSelf)return;
        WheelSparks68(t);
        var f=t.forward;var r=t.right;
        for(int i=-1;i<=1;i+=2){
            var p=t.position+.86f*i*r+.78f*Vector3.up+1.46f*f;
            fx64.Glow(p,.51f,Gold,.43f);fx64.Glow(p,.2f,Cream,.93f);
            var a=p-Vector3.up*.691f;
            fx64.Quad(a-r*.13f,a+r*.13f,a+f*3.4f+r*.62f,a+f*3.4f-r*.62f,Gold,.33f,0);
            var rear=t.position+.86f*i*r-1.46f*f+.78f*Vector3.up;
            fx64.Glow(rear,.32f,Red,.68f);
            fx64.Line(rear,rear-f*.83f,.046f,Red,.49f,.04f);
        }
    }
}
