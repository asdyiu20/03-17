using UnityEngine;
using static UnityEngine.Mathf;

public partial class Night52 {
    void MioCase65(Transform root,int id){
        Attach64(root,id==2?6:5,arc.paint,b=>{
            var hide=id==2?new Color(.14f,.29f,.42f):new Color(.443f,.17f,.119f);
            var brass=new Color(.89f,.583f,.246f);var leather=new Color(.144f,.058f,.044f);
            b.Part(0,.162f,0,.852f,.282f,.485f,hide,0,.039f);
            b.Part(0,.301f,0,.858f,.036f,.49f,leather);
            b.Part(0,.327f,0,.865f,.017f,.494f,brass);
            b.Part(0,.388f,0,.854f,.11f,.486f,hide*1.14f,0,.037f);
            for(int s=-1;s<=1;s+=2){
                b.Part(.293f*s,.235f,0,.067f,.465f,.502f,leather,0,.024f);
                for(int j=-1;j<=1;j+=2){
                    b.Part(.293f*s,.304f,.258f*j,.09f,.111f,.024f,brass,0,.01f);
                    b.Part(.293f*s,.316f,.271f*j,.048f,.044f,.009f,Ink);
                    b.Part(.406f*s,.047f,.231f*j,.051f,.073f,.044f,brass);
                    b.Part(.406f*s,.411f,.231f*j,.052f,.055f,.044f,brass);
                    b.Part(.084f*s,.226f,.26f*j,.023f,.031f,.056f,brass);
                }
                b.Part(0,.215f,.289f*s,.194f,.028f,.022f,Ink);
            }
            b.Part(.114f,.101f,-.245f,.134f,.067f,.012f,Cream,8);
            b.Part(.119f,.104f,-.254f,.089f,.016f,.008f,Red,8);
        });
    }
    void PaperLight65(){
        foreach(var s in nodes){
            if(s.type!=12||s.id>=7||!s.obj||!s.obj.activeInHierarchy||(s.p-pos).sqrMagnitude>144)continue;
            var bird=s.obj.transform.GetChild(0);
            float t=clock*2.15f+s.id;
            bird.localPosition=Vector3.up*((s.id==6?.17f:.524f)+.024f*Sin(t));
            bird.localRotation=Quaternion.Euler(3*Cos(t),11*Sin(t*.42f),4*Sin(t));
            var p=bird.position+Vector3.up*.121f;
            fx64.Glow(p-fx64.forward*.12f,.29f,s.id==2?ice64:Gold,.22f+.066f*Sin(t));
        }
    }
}
