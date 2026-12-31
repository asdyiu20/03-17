using System.Collections;
using UnityEngine;

// Fixed release-check cameras. Coordinates are mirrored in Z from the Godot export.
public partial class Night52 {
    IEnumerator CompareFrames61(){
        Application.runInBackground=true;
        coach=false;Select(0);Begin(true);Menu(Page.Pause);
        yield return null;
        var start=new Vector3(0,0,-4);
        foreach(var at in new[]{start,new Vector3(0,0,13),new Vector3(-66,0,12)}){
            Warp(at);rig.position=at;rig.rotation=Quaternion.identity;
            cam.fieldOfView=52;cam.transform.SetPositionAndRotation(at+new Vector3(.43f,1.363f,-3.556f),Quaternion.Euler(2.464f,0,0));
            for(int i=0;i<12;i++)Gait(1f/60,0,false,false,false,false,false,true);
            yield return null;
            yield return Frame(at==start?"Street":at.x<0?"Port":"North");
        }
        Warp(start);rig.position=start;
        cam.transform.position=start+new Vector3(3.2f,1.04f,-1.1f);cam.transform.LookAt(start+Vector3.up*.88f);
        yield return null;
        foreach(bool sprint in new[]{false,true}){
            for(int i=0;i<65;i++){
                Gait(1f/60,(sprint?RunRate[0]:WalkRate[0])/60,sprint,false,false,false,false,true);
                if(i>=32&&i%8==0)yield return Frame((sprint?"Run":"Walk")+i);
            }
        }
        Debug.Log("REFERENCE CAPTURES OK");Application.Quit();
    }
}
