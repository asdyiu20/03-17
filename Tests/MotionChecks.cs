using System;
using System.IO;
using System.Reflection;

// This test exercises the compiled game assembly. No editor or GPU required.
static class MotionChecks {
    static float Field(object o,string name){return (float)o.GetType().GetField(name).GetValue(o);}
    static void Check(bool ok){if(!ok)throw new Exception("motion mismatch");}
    static void Main(string[] args){
        var game=Assembly.LoadFrom(Path.GetFullPath(args[0])).GetType("Night52");
        var type=game.GetNestedType("Motion",BindingFlags.NonPublic);
        var next=game.GetMethod("Next68",BindingFlags.Static|BindingFlags.NonPublic);
        var play=type.GetMethod("Sample");
        foreach(int hz in new[]{30,60,120}){
            foreach(int start in new[]{32,176}){
                int end=start==32?176:32;
                var m=Activator.CreateInstance(type,true);
                float dt=1f/hz;
                play.Invoke(m,new object[]{start,31.25f,32,dt,.105f});
                object p=play.Invoke(m,new object[]{end,31.875f,32,dt,.105f});
                Check(Field(p,"x")==start+31&&Field(p,"y")==end+31);
                Check(Field(p,"z")>0&&Field(p,"z")<1&&Field(p,"w")==.875f);
                Check((int)next.Invoke(null,new object[]{start+31})==start);
                for(int i=1;i<=hz;i++){
                    p=play.Invoke(m,new object[]{end,31.875f+i*dt*32,32,dt,.105f});
                    Check(Field(p,"z")>=0&&Field(p,"z")<=1);
                }
                Check(Field(p,"x")==end+31&&Field(p,"y")==end&&Field(p,"w")==0);
            }
            Console.WriteLine("OK walk/run, run/walk, seam and socket at "+hz+" Hz");
        }
    }
}
