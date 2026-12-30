using System.Collections;
using UnityEngine;

public partial class Night52 {
    void Verify56(bool valid,string label){
        if(!valid)throw new System.Exception("Street check failed / "+label);
    }
    IEnumerator StreetsCheck(){
        // Run only under -nightTest. Test the same interactions as the E key.
        Main();
        Select(2);Menu(Page.Select);previewMode=1;yield return new WaitForSeconds(.32f);
        yield return Frame("StepPreview");
        previewMode=2;yield return new WaitForSeconds(.29f);yield return Frame("SprintPreview");
        previewMode=0;
        Begin(true);
        Verify56(calls.Count==9&&this.people.Count==12,"population");
        var local=nodes.Find(s=>s.type==8);
        Warp(local.p);near=local;Interact();
        Verify56(page==Page.Read&&Time.timeScale==0,"rumour");
        CloseText();Warp(new Vector3(0,0,-4));
        var pass=calls.Find(c=>c.id==0);
        var resident=pass.walker;resident.idle=12;
        var start=pass.site.p;
        for(int i=0;i<32;i++)ResidentTick(resident,.032f);
        Verify56((pass.site.p-start).sqrMagnitude>.04f,"walker did not move");
        Warp(pass.site.p+Vector3.back*2.83f);signalTime=0;
        yield return null;yield return null;
        yield return Frame("Crossing56");
        var pursuer=Spawn(1,pass.site.p+Vector3.right*1.6f);
        resident.scan=0;ResidentTick(resident,.05f);
        Verify56(resident.danger,"missed pursuer");
        var panicFrom=pass.site.p;
        for(int i=0;i<54;i++)ResidentTick(resident,.04f);
        Verify56((pass.site.p-panicFrom).sqrMagnitude>.25f&&!Physics.CheckSphere(pass.site.p+Vector3.up*.62f,.22f,1),"blocked escape");
        Warp(pass.site.p+Vector3.back*1.5f);
        near=pass.site;Interact();
        Verify56(!pass.site.done,"rescued too early");
        Damage(pursuer,999);
        near=pass.site;Interact();
        int prize=souls;
        Respond(pass);
        Verify56(resident.helped&&helpedCount==1&&souls==prize&&meds==3,"rescue reward");
        for(int i=0;i<45;i++)ResidentTick(resident,.05f);
        Verify56(resident.leaving,"thank and retreat");
        Debug.Log("Rescue OK / walk, flee, shelter, single reward and leave");
        var aid=calls.Find(c=>c.kind==Errand.Medicine);
        Warp(aid.site.p+Vector3.back);StepCall(aid,.1f);
        Verify56(aid.seen&&aid.left<35,"medical timer");
        near=aid.site;Interact();
        Verify56(aid.site.done&&meds==4,"medical supplies");
        var radio=calls.Find(c=>c.kind==Errand.Radio);
        Warp(radio.site.p+Vector3.back);near=radio.site;Interact();
        Verify56(radio.started,"radio start");
        StepCall(radio,3);Warp(radio.site.p+Vector3.back*5);StepCall(radio,2);
        Verify56(Mathf.Abs(radio.progress-2)<.01f,"radio decay");
        Warp(radio.site.p+Vector3.back);StepCall(radio,4.1f);
        Verify56(radio.site.done,"radio reward");
        var gen=calls.Find(c=>c.kind==Errand.Power);
        Warp(gen.site.p+Vector3.back);near=gen.site;Interact();
        Verify56(gen.started,"generator start");
        StepCall(gen,3.1f);
        foreach(var m in mobs)Damage(m,999);
        hp=42;near=gen.site;Interact();
        Verify56(gen.site.done&&hp==77,"generator reward");
        var race=calls.Find(c=>c.kind==Errand.Relay);
        Warp(race.site.p+Vector3.back);StepCall(race,.02f);near=race.site;Interact();
        StepCall(race,16);Verify56(!race.started&&race.site.p.z==16,"relay reset");
        var last=race.site.p;
        near=race.site;Interact();
        foreach(var gate in race.path){
            Verify56(!Physics.SphereCast(last+Vector3.up*.69f,.235f,(gate-last).normalized,out var _,Vector3.Distance(last,gate),1),"blocked gate "+gate);
            Warp(gate);StepCall(race,1.9f);last=gate;
        }
        Verify56(race.site.done&&completedCalls==5,"relay and totals");
        Begin(false);
        Verify56(calls.Count==4&&helpedCount==1&&completedCalls==5,"retry duplicates");
        Begin(true);aid=calls.Find(c=>c.kind==Errand.Medicine);
        Warp(aid.site.p+Vector3.back);StepCall(aid,36);
        Verify56(aid.site.done&&completedCalls==0&&meds==2,"timeout");
        Debug.Log("Signal checks OK / medicine, radio, generator, relay, retry, timeout");
    }
}
