using System.Collections.Generic;
using UnityEngine;
using static UnityEngine.Mathf;

// Resolve coincident opaque box faces in world space before uploading the
// static batches. No screen-space z bias on actors, decals or hand props.
public sealed partial class Archive52 {
    sealed class Facades62 {
        readonly HashSet<(Vector3,Vector3,Vector3,Vector3)> seen=new HashSet<(Vector3,Vector3,Vector3,Vector3)>();
        readonly Dictionary<Vector3Int,List<Rect>> planes=new Dictionary<Vector3Int,List<Rect>>();
        public int duplicates,separated;
        public bool Place(ref Vector3 center,ref Vector3 x,ref Vector3 y,ref Vector3 z){
            if(!seen.Add((center,x,y,z))){duplicates++;return false;}
            if(Abs(x.y)+Abs(x.z)+Abs(y.x)+Abs(y.z)+Abs(z.x)+Abs(z.y)>.0001f)return true;
            var size=new Vector3(Abs(x.x),Abs(y.y),Abs(z.z));
            if(Min(size.x,Min(size.y,size.z))<.001f)return true;
            var lo=center-size*.5f;var hi=center+size*.5f;
            // Do not move wall foundations or the broad base slabs vertically.
            for(int axis=0;axis<3;axis++){
                int a=(axis+1)%3,b=(axis+2)%3;
                if(size[a]*size[b]<.015f)continue;
                var area=new Rect(lo[a]+.0005f,lo[b]+.0005f,size[a]-.001f,size[b]-.001f);
                for(int sign=-1;sign<=1;sign+=2){
                    float plane=sign<0?lo[axis]:hi[axis];
                    int depth=RoundToInt(plane*1000);
                    var key=new Vector3Int(axis,sign,depth);
                    int n=0;
                    while(planes.TryGetValue(key,out var existing)&&n<6){
                        bool overlap=false;
                        foreach(var other in existing)if(area.Overlaps(other)){overlap=true;break;}
                        if(!overlap)break;
                        n++;key.z=depth+sign*3*n;
                    }
                    if(n>0&&!(axis==1&&plane<=.001f)){
                        if(sign>0)hi[axis]+=.003f*n;
                        else lo[axis]-=.003f*n;
                        separated++;
                    }
                    if(!planes.TryGetValue(key,out var group))planes.Add(key,group=new List<Rect>(2));
                    group.Add(area);
                }
            }
            center=(lo+hi)*.5f;
            x.x=Sign(x.x)*(hi.x-lo.x);y.y=Sign(y.y)*(hi.y-lo.y);z.z=Sign(z.z)*(hi.z-lo.z);
            return true;
        }
    }
}
