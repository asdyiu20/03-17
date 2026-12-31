using System;
using System.Collections.Generic;
using UnityEngine;
using static UnityEngine.Mathf;

// Work in the actor's own pose space. Only the baked half-float tracks are
// uploaded. Falling actors temporarily use the joint solver in Fall57.
internal sealed partial class Tailor55 {
    readonly int hero, width;
    readonly bool bob;
    readonly Vector3[] p,rest,work;
    readonly List<Vector2> tracks,uv;
    readonly List<Color32> color;
    readonly List<int> faces=new List<int>();
    readonly List<int>[] adjacent;
    readonly float[] soften,relief;
    readonly Vector3[] offset;
    int frame,next,span;
    int Palm(int side)=>bob?(side==0?3005:3929):(side==0?2284:3093);
    static bool In(int i,int a,int end)=>i>=a&&i<end;
    bool OldHand(int i)=>In(i,Palm(0),Palm(0)+(bob?118:92))||In(i,Palm(1),Palm(1)+(bob?118:92))
         ||(!bob&&(In(i,4422,4518)||In(i,4558,4654)));
    public Tailor55(int k,int w,Vector2[] ids,Vector2[] srcUV,Color32[] src,int[] tris){
        hero=k;bob=k==1;width=w;
        if(w!=new[]{6218,5272,7558}[k])throw new System.IO.InvalidDataException("Unknown actor topology");
        rest=new Vector3[w];p=new Vector3[w+1536];work=new Vector3[w];
        adjacent=new List<int>[w];soften=new float[w];relief=new float[w];offset=new Vector3[w];
        tracks=new List<Vector2>(ids);uv=new List<Vector2>(srcUV);color=new List<Color32>(src);
        for(int i=0;i<w;i++)adjacent[i]=new List<int>(6);
        for(int j=0;j<tris.Length;j+=3){
            if(OldHand((int)ids[tris[j]].x))continue;
            for(int t=0;t<3;t++){
                int a=(int)ids[tris[j+t]].x,b=(int)ids[tris[j+(t+1)%3]].x;
                if(!adjacent[a].Contains(b))adjacent[a].Add(b);
                if(!adjacent[b].Contains(a))adjacent[b].Add(a);
                faces.Add(tris[j+t]);
            }
        }
    }
    static float Bell(float t)=>Exp(-t*t);
    static float Sat(float t)=>Clamp01(t);
    // Keep the glove, cuff and grip outside the skirt at the end of the arm swing.
    public static float Clearance(int hero)=>hero==2?.073f:hero==0?.021f:0;
    void Cut(){
        Array.Copy(p,rest,width);
        for(int i=0;i<width;i++){
            Vector3 a=rest[i];float y=a.y,x=a.x,z=a.z;
            bool leg=bob?In(i,2266,2422)||In(i,3258,3414):In(i,1903,2025)||In(i,2712,2834);
            bool arm=bob?In(i,2645,2917)||In(i,3637,3909):In(i,2025,2176)||In(i,2834,2985);
            bool top=bob?In(i,1658,2170)||In(i,5000,5168):In(i,1216,1426)||In(i,1575,1843);
            bool skirt=hero==2&&In(i,4654,4834)||bob&&In(i,1658,2170)&&y<1;
            bool hair=bob?In(i,240,1271):In(i,433,1216);
            bool head=i<(bob?240:361);
            if(head)soften[i]=.14f+Bell((y-1.465f)/.036f)*.14f;
            if(leg){
                float local=x-Sign(x)*(.117f-.03f*Sat((y-.4f)/.46f));
                offset[i]=new Vector3(local,0,z-.01f)*(.098f*Bell((y-.363f)/.071f)-.055f*Bell((y-.48f)/.04f));
                offset[i].z+=.009f*Bell((y-.508f)/.045f)*Sat(z*20);
                soften[i]=.10f+.26f*Bell((y-.49f)/.082f);
                relief[i]=.045f*Bell((y-.531f)/.05f)-.054f*Bell((y-.45f)/.03f);
            }
            if(arm){
                soften[i]=.13f+.19f*Bell((y-1.075f)/.081f);
                if(!bob){
                    float tuck=Sin(80*y+29*z+8*x)*(.32f+.68f*Bell((y-1.05f)/.11f));
                    relief[i]=.19f*tuck;
                    offset[i]=new Vector3(Sign(x)*.0035f*tuck,0,Sign(z)*.004f*tuck);
                }
            }
            if(skirt){
                float angle=Atan2(x,z);
                float low=Sat((1.02f-y)/(bob?.38f:.24f));
                float fold=Sin((bob?11:13)*angle+low*1.3f)+.4f*Cos(6*angle-low);
                offset[i]=new Vector3(Sin(angle),0,Cos(angle))*(fold*.014f+.008f)*low;
                offset[i].y=low*low*.012f*Sin(4*angle+1.6f);
                relief[i]=low*fold*.24f;
            }else if(top){
                float seam=Sin(77*y-19*Abs(x)+7*z)+.48f*Sin(123*y+28*x);
                float t=seam*(.12f+.88f*Bell((y-1.052f)/.1f)+.35f*Bell((y-.83f)/.12f));
                relief[i]=.18f*t;
                offset[i]=new Vector3(x,0,z).normalized*(.0068f*t);
                soften[i]=.062f;
            }
            if(bob&&In(i,2170,2266))offset[i]=new Vector3(x,0,z)*.082f;
            if(!bob&&(In(i,2025,2268)||In(i,2284,2376)||In(i,2834,3077)||In(i,3093,3185)
                ||hero==2&&In(i,6926,7326))){
                offset[i].x+=Sign(x)*Clearance(hero)*Sat((1.30f-y)/.42f);
            }
            if(hair){
                float loft=Sat((y-1.43f)/.14f);
                offset[i]=new Vector3(x-.005f,Max(0,y-1.54f),Min(0,z-.04f))*(bob?.14f:.105f)*loft;
                relief[i]=.13f*Bell((y-1.597f-.014f*Sin(37*x))/.025f);
            }
        }
        for(int j=0;j<tracks.Count;j++){
            int i=(int)tracks[j].x;
            Color c=color[j];
            if(hero==2&&In(i,4654,4882)){
                float v=Sat((1-rest[i].y)*4);
                c=Color.Lerp(new Color(.115f,.102f,.147f),new Color(.174f,.157f,.222f),v);
                if(i>=4762)c*=.65f;
                uv[j]=new Vector2(-1,0);
            }
            if(hero==2&&In(i,5314,6370)){
                c+=new Color(.041f,.047f,.084f);
                c*=.81f+.25f*Cos((i-5314)%6*1.0472f)+.44f*Bell((rest[i].y-1.37f)/.061f);
                uv[j]=new Vector2(-1,0);
            }
            if(hero==0&&i>=5966)c*=1.09f;
            c*=1+relief[i];c.a=1;color[j]=c;
        }
    }
    Vector3 Avg(int start,int count){
        Vector3 s=Vector3.zero;for(int j=0;j<count;j++)s+=p[start+j];return s/count;
    }
    void Shape(){
        for(int i=0;i<width;i++){
            var near=adjacent[i];var v=p[i];
            if(soften[i]>0&&near.Count>2){
                Vector3 m=Vector3.zero;float total=0;
                foreach(int n in near){
                    float weight=1/(.012f+(rest[n]-rest[i]).magnitude);
                    m+=p[n]*weight;total+=weight;
                }
                v=Vector3.Lerp(v,m/total,soften[i]);
            }
            work[i]=v+offset[i];
        }
        Array.Copy(work,p,width);
    }
    void Vertex(Vector3 v,Color c){
        if(frame==0){tracks.Add(new Vector2(next,0));uv.Add(new Vector2(-1,0));c.a=1;color.Add(c);}
        p[next++]=v;
    }
    void Link(int n){
        if(frame!=0)return;
        int b=tracks.Count-n;
        for(int j=0;j<n;j++){
            int u=b+j,v=b+(j+1)%n;
            faces.Add(u-n);faces.Add(v-n);faces.Add(u);
            faces.Add(v-n);faces.Add(v);faces.Add(u);
        }
    }
    void Ring(Vector3 center,Vector3 u,Vector3 v,Color c,int count,bool join){
        for(int j=0;j<count;j++){
            float a=j*(2*PI/count);
            Vertex(center+Cos(a)*u+Sin(a)*v,c*(.90f+.115f*Cos(a-.76f)));
        }
        if(join)Link(count);
    }
    static readonly float[] Lengths={.061f,.067f,.061f,.048f};
    static readonly float[] Palms={.002f,.021f,.031f,.033f,.027f,.002f};
    void Hand(int side){
        int root=Palm(side),start=root+(bob?48:24),step=bob?15:14;
        Vector3 wrist=Avg(root+(bob?32:18),bob?8:6);
        Vector3 end=Avg(root,bob?8:6);
        Vector3 axis=(end-wrist).normalized;
        Vector3 across=Vector3.ProjectOnPlane(Avg(start,step)-Avg(start+step*3,step),axis).normalized;
        Vector3 bend=Vector3.Cross(axis,across)*(side==0?1:-1);
        bool held=side==0&&!bob;
        Color skin=new Color(.94f,.804f,.734f);
        Color glove=hero==0?new Color(.20f,.149f,.153f):new Color(.195f,.105f,.138f);
        float size=bob?.91f:1;
        var knuckle=wrist+axis*.074f*size;
        for(int r=0;r<6;r++){
            float t=(r-1)*.25f;
            Ring(Vector3.LerpUnclamped(wrist,knuckle,t),across*Palms[r]*size,bend*Palms[r]*(r<=1?.9f:.58f),bob?skin:glove,8,r>0);
        }
        for(int d=0;d<5;d++){
            bool thumb=d==4;
            Vector3 origin=thumb?wrist+axis*.027f+across*.021f:knuckle+across*((1.5f-d)*.0152f*size)-axis*(.009f+.002f*d);
            float len=(thumb?.052f:Lengths[d])*size;
            float curl=held?(d==0?1.18f:2.55f):(.42f+d*.17f);
            for(int r=0;r<=4;r++){
                float t=r*.25f;
                float angle=thumb?1.26f*t-.4f:curl*(.06f+t*.96f);
                Vector3 dir=thumb?(across*Cos(angle+.4f)+axis*Sin(angle+.4f)+bend*.83f).normalized:
                    (axis*Cos(angle)+bend*Sin(angle)+across*(1.5f-d)*.045f).normalized;
                if(r>0)origin+=dir*len*.25f;
                float radius=(r==4?.0025f:(thumb?.0105f:.00825f)*(1-.21f*t))*size;
                Vector3 u=thumb?Vector3.Cross(dir,bend).normalized:across;
                Ring(origin,u*radius,Vector3.Cross(dir,u)*radius,(!bob&&r<2?glove:skin)*(1-.09f*(r%2)),5,r>0);
            }
        }
    }
    // Build tapered ridges on top of existing moving locks, inheriting their swing.
    void Hair(){
        int count=bob?11:9;
        Color baseColor=hero==0?new Color(.38f,.152f,.10f):bob?new Color(.34f,.117f,.147f):new Color(.102f,.10f,.18f);
        for(int j=0;j<count;j++){
            int stride=bob?3:hero==0?4:6;
            int first=bob?560+36*j:hero==0?5966+28*j:5410+96*j;
            int rows=bob?6:7;
            float side=2f*j/(count-1)-1;
            for(int r=0;r<rows;r++){
                float t=r/(float)(rows-1);
                int ix=first+stride*(hero==2?2*r+2:r);
                var center=Avg(ix,stride);
                Vector3 normal=hero==2?new Vector3(side*.85f,0,-1).normalized:
                    new Vector3(rest[ix].x-.004f,0,rest[ix].z-.04f).normalized;
                Vector3 tangent=Vector3.Cross(normal,Vector3.up);
                float body=Sin(PI*t);
                float lift=body*(bob?.006f:.013f)+.002f;
                center+=normal*lift+tangent*Sin(t*5+j*3)*body*.009f;
                center.y-=t*t*(bob?.014f:.018f)*(1+.85f*Cos(j*2.7f));
                float breadth=.0006f+Pow(Max(0,body),.61f)*(bob?.019f:.023f);
                float glint=Bell((t-.36f-.045f*Sin(j*2))/.077f);
                Color baseTone=baseColor*(.75f+.14f*Cos(3*j)+glint*.32f);
                Ring(center,tangent*breadth,normal*breadth*.47f,baseTone,4,r>0);
            }
        }
    }
    public void Bake(ref int w,int frames,byte[] raw,ModelTarget dst){
        // Keep the frame width below the 8192 limit of older graphics cards.
        var points=new ushort[width*frames*3];
        Buffer.BlockCopy(raw,0,points,0,raw.Length);
        dst.displacement=new Vector3[frames];
        ushort[] packed=null;
        for(frame=0;frame<frames;frame++){
            int k=frame*width*3;
            for(int i=0;i<width;i++)
                p[i]=new Vector3(HalfToFloat(points[k++]),HalfToFloat(points[k++]),HalfToFloat(points[k++]));
            if(frame==0)Cut();
            Shape();next=width;
            var palm=Avg(Palm(0),bob?48:24);
            Rehearse(points);
            dst.displacement[frame]=Avg(Palm(0),bob?48:24)-palm;
            Hand(0);Hand(1);Hair();
            if(frame==0){span=next;packed=new ushort[span*frames*4];}
            if(span!=next||span>8192)throw new System.IO.InvalidDataException("Invalid actor stride");
            k=frame*span*4;
            for(int i=0;i<span;i++){
                var v=p[i];
                // Bring shoulders and hips in slightly, give each silhouette its own proportions.
                float scale=hero==0?.943f:bob?.986f:.907f;
                float taper=Sat((v.y-1.316f)*11);
                float sx=scale+(1-scale)*taper;
                float sy=hero==0?1.012f:bob?.959f:1.021f;
                packed[k++]=FloatToHalf(-v.x*sx);
                packed[k++]=FloatToHalf(v.y*sy);
                packed[k++]=FloatToHalf(v.z*(bob?1:.967f));k++;
            }
        }
        dst.pixels=new byte[packed.Length*2];
        Buffer.BlockCopy(packed,0,dst.pixels,0,dst.pixels.Length);
        w=span;
        dst.mesh=new Mesh{vertices=new Vector3[tracks.Count],colors32=color.ToArray(),uv=uv.ToArray(),uv2=tracks.ToArray(),triangles=faces.ToArray(),bounds=new Bounds(Vector3.up,Vector3.one*5)};
        Debug.Log("Actor "+hero+": "+(faces.Count/3)+" triangles, "+frames+" frames, width "+span);
    }
    public class ModelTarget {public Vector3[] displacement;public byte[] pixels;public Mesh mesh;}
}
