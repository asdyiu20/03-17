using UnityEngine;
using static UnityEngine.Mathf;

// Equivalent of the Godot passage slide for actors without a CharacterController.
// Foot-only stops and the player's capsule are on layer 2, scenery is on layer 0.
public partial class Night52 {
    const int solid62=(1<<0)|(1<<2);
    Vector3 Slide62(Vector3 start,Vector3 desired,float radius,bool slide=true){
        var at=start;
        var step=Flat(desired-start);
        for(int i=0;i<2;i++){
            float distance=step.magnitude;
            if(distance<.0001f)break;
            Vector3 direction=step/distance;
            if(!Physics.CapsuleCast(at+Vector3.up*(radius+.145f),at+Vector3.up*1.22f,
                    radius,direction,out var obstacle,distance+.006f,solid62,QueryTriggerInteraction.Ignore)){
                at+=step;break;
            }
            float allowed=Clamp(obstacle.distance-.006f,0,distance);
            at+=direction*allowed;
            if(!slide)break;
            var normal=Flat(obstacle.normal).normalized;
            step=Vector3.ProjectOnPlane(direction*(distance-allowed),normal);
        }
        if(!OnMap62(at,depot))return start;
        at.y=desired.y;
        return at;
    }
    static bool Covered62(Vector3 point){
        // Covered market and emergency entrance in street.gd.
        return Abs(point.x+35)<5.6f&&Abs(point.z-27)<21||
            point.x>38.5f&&point.x<45.15f&&Abs(point.z-26)<8;
    }
}

public sealed partial class WetNight57 {
    static bool OpenCut62(float x,float z)=>Abs(x)<2.62f&&z>30&&z<37;
    // The full-screen wet film otherwise creates a transparent floor over
    // both pits even with the missing road surface and physics fixed.
    bool split62;
    Vector3 roadOrigin62;
    void WetEdge62(Vector3 zero){
        bool cut=Abs(zero.x)<14.62f&&Abs(zero.z-33.5f)<15.5f;
        if(split62==cut&&(!cut||roadOrigin62==zero))return;
        split62=cut;roadOrigin62=zero;
        var points=new System.Collections.Generic.List<Vector3>(16);
        var uv62=new System.Collections.Generic.List<Vector2>(16);
        var tris62=new System.Collections.Generic.List<int>(24);
        var colors=new System.Collections.Generic.List<Color32>(16);
        void Plane(float x0,float x1,float z0,float z1){
            x0=Max(-12,x0);x1=Min(12,x1);z0=Max(-12,z0);z1=Min(12,z1);
            if(x0>=x1||z0>=z1)return;
            int k=points.Count;
            void Corner(float x,float z){
                points.Add(new Vector3(x,.0163f,z));uv62.Add(new Vector2((x+12)/8,(z+12)/8));
                colors.Add(Color.white);
            }
            Corner(x0,z0);Corner(x1,z0);Corner(x0,z1);Corner(x1,z1);
            tris62.Add(k);tris62.Add(k+2);tris62.Add(k+1);
            tris62.Add(k+1);tris62.Add(k+2);tris62.Add(k+3);
        }
        if(cut){
            float left=-2.62f-zero.x,right=2.62f-zero.x,near=30-zero.z,far=37-zero.z;
            Plane(-12,12,-12,near);Plane(-12,12,far,12);
            Plane(-12,left,near,far);Plane(right,12,near,far);
        }else Plane(-12,12,-12,12);
        pavement.Clear();pavement.SetVertices(points);pavement.SetUVs(0,uv62);
        pavement.SetColors(colors);pavement.SetTriangles(tris62,0);
    }
}
