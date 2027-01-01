using UnityEngine;
using static UnityEngine.Mathf;

public partial class Night52 {
    readonly AudioSource[] steps63=new AudioSource[4];
    void Step63(Mob m,int side){
        float distance=(m.pos-pos).sqrMagnitude;
        if(distance>100||!m.shadow||!m.obj.activeInHierarchy)return;
        var sole=arc.cast[m.kind+3].feet[2*(7+12*side)+side];
        sole.y=0;
        var at=m.obj.transform.TransformPoint(sole);
        bool dry=Indoors(at)||Covered62(at);
        if(!dry&&wet&&distance<64)wet.Footfall(at,Vector3.zero,m.big?.93f:m.kind==2?.75f:.51f);
        // Keep footsteps out of the voice pool. A crowd cannot interrupt an attack cue.
        var id=(dry?"dry":"wet")+((++m.stepCue+m.kind)%5);
        if(!arc.audio.TryGetValue(id,out var clip))return;
        for(int i=0;i<steps63.Length;i++){
            var source=steps63[i];
            if(!source){
                source=steps63[i]=new GameObject("Steps "+i).AddComponent<AudioSource>();
                source.spatialBlend=1;source.dopplerLevel=0;source.minDistance=1.6f;source.maxDistance=11;
                source.rolloffMode=AudioRolloffMode.Linear;
            }
            if(source.isPlaying)continue;
            source.transform.position=at;
            source.pitch=(m.big?.76f:m.kind==2?.84f:m.kind==1?1.06f:.97f)+(side==0?.021f:-.021f);
            source.volume=foes*steps;
            source.PlayOneShot(clip,(m.big?.42f:m.kind==2?.31f:.23f)*(Clear(pos,at)?1:.28f));
            break;
        }
    }
    void FootShade63(Mob m,bool walking){
        if(m.shoes==null)return;
        walking&=(m.pos-pos).sqrMagnitude<196;
        int f=FloorToInt(m.stride);
        var track=arc.cast[m.kind+3].feet;
        for(int i=0;i<2;i++){
            var shoe=m.shoes[i];
            Vector3 p=Vector3.Lerp(track[2*f+i],track[2*((f+1)%24)+i],m.stride-f);
            float contact=1-InverseLerp(.01f,.11f,p.y);
            bool show=walking&&contact>.05f;
            if(shoe.gameObject.activeSelf!=show)shoe.gameObject.SetActive(show);
            if(!show)continue;
            shoe.localPosition=new Vector3(p.x,.056f,p.z);
            shoe.localScale=new Vector3(.38f,1,1.05f)*contact;
        }
    }
}
