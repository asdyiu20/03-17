using UnityEngine;
using static UnityEngine.Mathf;

// Only the locomotion strip changes. Attacks and physics keep the original bind indices.
public sealed partial class Archive52 {
    static readonly float[] cycles63={1.26f,1.98f,1.10f,1.44f,1.23f,1.77f};
    public static float StrideLength63(int kind)=>cycles63[kind];
    static float Ramp63(float a,float b,float v)=>SmoothStep(0,1,InverseLerp(a,b,v));

    // Reconstruct a point rigidly attached to a link, as in survivor.gd/skull_track.
    static Vector3[] Track63(Vector4[] bind,Texture2D tex,int link,Vector3 center){
        var ids=new int[4];var basis=new Vector3[4];int n=0;
        for(int i=0;i<bind.Length&&n<4;i++){
            Vector3 p=bind[i];
            if(bind[i].w!=link||(p-center).sqrMagnitude>.26f*.26f)continue;
            Vector3 v=p-basis[0],cross=Vector3.Cross(basis[1]-basis[0],basis[2]-basis[0]);
            if(n==1&&v.magnitude<.075f||n==2&&Vector3.Cross(v,basis[1]-basis[0]).magnitude<.009f||
                n==3&&Abs(Vector3.Dot(v,cross))<.00055f)continue;
            ids[n]=i;basis[n++]=p;
        }
        var result=new Vector3[tex.height];
        if(n<4){for(int i=0;i<result.Length;i++)result[i]=center;return result;}
        var mat=Matrix4x4.identity;
        for(int i=0;i<3;i++)mat.SetColumn(i,basis[i+1]-basis[0]);
        var b=mat.inverse.MultiplyVector(center-basis[0]);
        var weights=new[]{1-b.x-b.y-b.z,b.x,b.y,b.z};
        for(int f=0;f<result.Length;f++)for(int j=0;j<4;j++){
            Color c=tex.GetPixel(ids[j],f);
            result[f]+=new Vector3(c.r,c.g,c.b)*weights[j];
        }
        return result;
    }

    void BakeStride63(Model m,int kind){
        var tex=(Texture2D)m.mat.GetTexture("_Frames");
        var bind=m.weights;
        int w=tex.width;
        var raw=tex.GetRawTextureData();
        var rows=new ushort[w*4*24];
        System.Buffer.BlockCopy(raw,24*w*8,rows,0,rows.Length*2);
        bool rush=kind==1||kind==5,heavy=kind==2||kind==4;
        float duty=rush?.35f:heavy?.565f:kind==3?.455f:.515f;
        float minBend=180,maxBend=0,low=10,high=0;
        var root=Track63(bind,tex,0,new Vector3(0,.903f,0));
        var sole=new float[2];m.feet=new Vector3[48];
        for(int f=0;f<24;f++){
            float phase=Repeat((f-7)/24f,1),wave=Cos(4*PI*(phase-duty*.46f));
            var pelvis=new Vector3(-.018f*Cos(2*PI*(phase-duty*.48f)),
                rush?.824f-.035f*wave:heavy?.841f-.012f*wave:.834f-.018f*wave,0);
            Vector3 shift=pelvis-root[f+24];
            for(int i=0;i<w;i++){
                if(bind[i].w>=2&&bind[i].w<=5)continue;
                int a=(f*w+i)*4;
                rows[a]=FloatToHalf(HalfToFloat(rows[a])+shift.x);
                rows[a+1]=FloatToHalf(HalfToFloat(rows[a+1])+shift.y);
                rows[a+2]=FloatToHalf(HalfToFloat(rows[a+2])+shift.z);
            }
            for(int s=0;s<2;s++){
                int sign=s*2-1;
                float t=Repeat(phase+s*.5f,1),u=InverseLerp(duty,1,t);
                float pace=cycles63[kind],extent=pace*duty*.5f;
                float z=extent-t*pace;
                // Hermite return. Leave the ground at road speed, fold the heel, then lead with the knee.
                if(t>duty)z=Lerp(-extent,extent,u*u*(3-2*u))-pace*(1-duty)*u*(1-u)*(1-2*u);
                if(rush)z-=.134f*Pow(Sin(PI*u),2);
                float lift=Sin(PI*u)*(rush?.191f:heavy?.057f:.089f)*(1+.47f*Sin(2*PI*u));
                float pitch=(rush?47:heavy?16:25)*Ramp63(duty*.63f,duty+.19f,t)*(1-Ramp63(.25f,.76f,u))
                    -7*(1-Ramp63(0,.07f,t)+Ramp63(.78f,1,u));
                var foot=Quaternion.Euler(pitch,sign*4,0);
                Vector3 h0=new Vector3(sign*.105f,.903f,0),k0=new Vector3(h0.x,.483f,.025f),a0=new Vector3(h0.x,.108f,0);
                float floor=0;
                for(int i=0;i<w;i++)if(bind[i].w==4+s&&bind[i].y<.178f)
                    floor=Max(floor,-(foot*((Vector3)bind[i]-a0)).y);
                Vector3 hip=pelvis+new Vector3(h0.x,0,.03f*Clamp(z/extent,-1,1));
                Vector3 ankle=new Vector3(sign*(rush?.104f:heavy?.158f:.132f),floor+.005f+lift,z);
                float aLen=(k0-h0).magnitude,bLen=(a0-k0).magnitude,reach=.974f*(aLen+bLen);
                // Keep planted boots at floor height even on the longest stride.
                float horizontal=(ankle-hip).x,vertical=(ankle-hip).y;
                float limit=Sqrt(Max(0,reach*reach-vertical*vertical-horizontal*horizontal));
                ankle.z=hip.z+Clamp(ankle.z-hip.z,-limit,limit);
                var axis=ankle-hip;float d=axis.magnitude;axis/=d;
                float along=(aLen*aLen-bLen*bLen+d*d)/(2*d);
                var pole=Vector3.ProjectOnPlane(new Vector3(sign*.12f,0,1),axis).normalized;
                var knee=hip+axis*along+pole*Sqrt(Max(0,aLen*aLen-along*along));
                var thigh=Quaternion.FromToRotation(k0-h0,knee-hip);
                var calf=Quaternion.FromToRotation(a0-k0,ankle-knee);
                float bend=Vector3.Angle(knee-hip,ankle-knee);
                minBend=Min(minBend,bend);maxBend=Max(maxBend,bend);
                sole[s]=10;
                for(int i=0;i<w;i++){
                    if(bind[i].w!=2+s&&bind[i].w!=4+s)continue;
                    Vector3 rest=bind[i];
                    // Interpolate rotations around each joint. Blending endpoint positions
                    // collapses a low-poly trouser cuff when the knee closes.
                    var p=rest.y<.24f
                        ?ankle+Quaternion.Slerp(foot,calf,Ramp63(.118f,.194f,rest.y))*(rest-a0)
                        :knee+Quaternion.Slerp(calf,thigh,bind[i].w==4+s
                            ?.13f*Ramp63(.39f,.50f,rest.y)
                            :1-.13f*Ramp63(.59f,.47f,rest.y))*(rest-k0);
                    sole[s]=Min(sole[s],p.y);
                    int a=4*(f*w+i);
                    rows[a]=FloatToHalf(p.x);rows[a+1]=FloatToHalf(p.y);rows[a+2]=FloatToHalf(p.z);
                }
                low=Min(low,sole[s]);high=Max(high,sole[s]);
                var contact=ankle+foot*new Vector3(0,-.078f,.044f);
                contact.y=sole[s];m.feet[f*2+s]=contact;
            }
        }
        System.Buffer.BlockCopy(rows,0,raw,24*w*8,rows.Length*2);
        tex.LoadRawTextureData(raw);tex.Apply(false,false);
        m.skull=Track63(bind,tex,1,new Vector3(0,1.633f,kind==4?.111f:kind==5?.09f:kind==3?.082f:.072f));
        Patina63(m,kind,tex,raw);
        Debug.Log($"STRIDE63 {kind} bend {minBend:F1}..{maxBend:F1} sole {low:F3}..{high:F3} head {m.skull[30]}");
    }
}
