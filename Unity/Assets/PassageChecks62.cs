using UnityEngine;
using System.Collections;
using static UnityEngine.Mathf;

public partial class Night52 {
    IEnumerator CheckPassages62(){
        Application.runInBackground=true;
        Application.logMessageReceived+=FailTest;
        coach=false;Select(0);Begin(true);Menu(Page.Pause);
        yield return null;
        int stops=0,sweeps=0;
        void Require(bool good,string message){
            if(!good)throw new System.Exception("CHECK62 "+message+" / "+pos);
        }
        void Place(float x,float z,float y=0){
            Warp(new Vector3(x,y,z));Physics.SyncTransforms();
            for(int i=0;i<20;i++)MoveOnDeck(1f/60,Vector3.zero);
            Require(body.isGrounded,"no floor");
        }
        void Lens(){
            var neck=pos+Vector3.up*1.21f;
            for(int i=0;i<24;i++)for(int j=-1;j<3;j++){
                Vector3 target=neck+Quaternion.Euler(j*25,i*15,0)*new Vector3(.43f,0,-4.02f);
                var p=CameraStop62(neck,target);
                Require(OnMap62(p,depot)&&p.y>=.235f,"outside lens "+p);
                Require(!Physics.Linecast(neck,p,1,QueryTriggerInteraction.Ignore),"wall through lens "+p);
                sweeps++;
            }
        }
        void Rush(float x,float z,Vector3 dir){
            Place(x,z);
            for(int j=0;j<68;j++){
                var before=pos;
                travelVelocity=dir*5.26f;
                BufferJump(1f/30,j==5,body.isGrounded);
                MoveOnDeck(1f/30,dir);
                Require(OnMap62(pos,depot),"escaped "+dir);
                KeepInside62(before);
            }
            Lens();stops++;
        }
        Require(!OnMap62(new Vector3(58,0,-12),false)&&!OnMap62(new Vector3(-62,0,65),false),"void");
        Require(Covered62(new Vector3(-35,0,27))&&Covered62(new Vector3(41,0,25))&&!Covered62(new Vector3(64,0,28)),"roof mask");
        var barrier=new GameObject("Test / thin wall").AddComponent<BoxCollider>();
        barrier.center=new Vector3(0,1,-1.7f);barrier.size=new Vector3(5,2,.08f);
        Physics.SyncTransforms();
        var origin=new Vector3(0,0,-3);
        var dash=Slide62(origin,new Vector3(0,0,1),.34f,false);
        var walk=Slide62(origin,new Vector3(1,0,1),.22f);
        Require(dash.z< -2&&walk.z< -1.95f&&walk.x>.8f,"boss rush or wall slide");
        barrier.enabled=false;Destroy(barrier.gameObject);
        Debug.Log("CHECK62 / rush stopped at "+dash+" wall slide "+walk);
        Rush(-83,12,Vector3.left);
        Rush(0,-29,Vector3.back);
        Rush(0,59,Vector3.forward);
        Rush(87,31,Vector3.right);
        Rush(76,80,Vector3.forward);
        Rush(55,20,Vector3.back);
        Rush(50,66,Vector3.left);
        Place(0,29);
        for(int i=0;i<104;i++)body.Move(new Vector3(0,-.045f,.084f));
        Require(pos.z>37&&pos.y<.14f,"plank crossing");
        Place(0,33.5f);
        for(int i=0;i<24;i++)body.Move(new Vector3(.07f,-.04f,0));
        Require(pos.x<.68f,"trench lip");
        Place(0,32.02f);
        for(int i=0;i<55;i++)body.Move(new Vector3(.075f,-.04f,0));
        Require(pos.x>3,"side walk");
        for(int i=0;i<6;i++) {Place(shops[i].x,shops[i].z);Lens();}
        Place(0,-4);KeepInside62(pos);
        var anchor=pos;
        body.enabled=false;rig.position=new Vector3(102,-3,94);body.enabled=true;
        KeepInside62(rig.position);
        Require(Vector3.Distance(anchor,pos)<.09f,"restore last contact");
        foreach(var p in new[]{new Vector3(0,0,29),new Vector3(-83,0,10),new Vector3(0,0,-17),new Vector3(41,0,25),new Vector3(-11,0,14)}){
            Place(p.x,p.z);Lens();
            var neck=pos+Vector3.up*1.21f;
            var eye=CameraStop62(neck,neck+new Vector3(.43f,.57f,-3.56f));
            cam.transform.SetPositionAndRotation(eye,Quaternion.Euler(8,0,0));
            avatar.SetActive((eye-neck).magnitude>1.28f);
            yield return null;
            yield return Frame("Check62_"+(int)p.x+"_"+(int)p.z);
        }
        depot=true;Rush(80,-9,Vector3.back);Rush(80,10,Vector3.forward);
        Debug.Log("BOUNDARY OK / "+stops+" runs / "+sweeps+" camera sweeps / plank and recovery");
        Application.Quit();
    }
}
