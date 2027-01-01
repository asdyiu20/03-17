using UnityEngine;
using static UnityEngine.Mathf;

// Only one translucent copy, updated at the recording rate. Reuse the character's
// index mapping so the bangs, skirt and sleeves follow the same recorded motion.
public sealed class TapeTrace67 : MonoBehaviour {
    Mesh mesh;
    Material ink;
    Texture2D lines;
    Vector2[] ids,uv;
    Vector3[] points;
    int previous=-1;
    public void Init(Mesh original,Color tint){
        ids=original.uv2;uv=new Vector2[ids.Length];points=new Vector3[ids.Length];
        mesh=new Mesh{name="Tape dropout"};
        mesh.MarkDynamic();mesh.vertices=points;mesh.triangles=original.triangles;mesh.bounds=original.bounds;
        lines=new Texture2D(1,8,TextureFormat.RGBA32,false){filterMode=FilterMode.Point,wrapMode=TextureWrapMode.Repeat};
        for(int i=0;i<8;i++)lines.SetPixel(0,i,new Color(1,1,1,i==0?.33f:i<4?.103f:.008f));
        lines.Apply(false,true);
        ink=new Material(Shader.Find("Sprites/Default")){mainTexture=lines,color=tint,renderQueue=3019};
        gameObject.AddComponent<MeshFilter>().sharedMesh=mesh;
        var draw=gameObject.AddComponent<MeshRenderer>();draw.sharedMaterial=ink;
        draw.shadowCastingMode=UnityEngine.Rendering.ShadowCastingMode.Off;draw.receiveShadows=false;
    }
    public void Show(Texture2D reel,int row,float elapsed){
        ink.mainTextureOffset=new Vector2(0,elapsed*2);
        if(row==previous)return;
        previous=row;
        var data=reel.GetPixelData<Color>(0);
        int start=row*reel.width;
        for(int j=0;j<ids.Length;j++){
            Color v=data[start+(int)ids[j].x];
            points[j]=new Vector3(v.r,v.g,v.b);
            uv[j]=new Vector2(.5f,v.g*23);
        }
        mesh.vertices=points;mesh.uv=uv;
    }
    void OnDestroy(){Destroy(mesh);Destroy(lines);Destroy(ink);}
}

public partial class Night52 {
    TapeTrace67 trace67;
    void BuildTrace67(){
        var o=new GameObject("Afterimage");
        o.transform.SetParent(echo.transform,false);
        trace67=o.AddComponent<TapeTrace67>();
        trace67.Init(arc.cast[hero].mesh,tones67[track67]);
    }
    void Trail67(int a,float elapsed){
        int row=a;
        while(row!=first67&&history67[a].time-history67[row].time<.105f)
            row=(row+Rows67-1)%Rows67;
        var frame=history67[row];
        Vector3 p=anchor??frame.point;
        // A slight chromatic offset remains even while the trap holds the image.
        trace67.transform.SetPositionAndRotation(p-cam.transform.right*.038f,frame.turn);
        trace67.Show(reel67,row,elapsed);
    }
}
