using UnityEditor;
using UnityEditor.SceneManagement;
using UnityEditor.Build.Reporting;
using UnityEngine;

public static class Build52 {
    [MenuItem("Kisaragi/Build and Play (Windows)")]
    static void BuildAndPlay(){
        if(!EditorSceneManager.SaveCurrentModifiedScenesIfUserWantsTo())return;
        var setup=EditorSceneManager.GetSceneManagerSetup();
        try { BuildPlayer(BuildOptions.AutoRunPlayer); }
        finally {
            if(setup.Length>0 && System.Array.TrueForAll(setup,item=>!string.IsNullOrEmpty(item.path)))
                EditorSceneManager.RestoreSceneManagerSetup(setup);
        }
    }
    public static void Build(){ BuildPlayer(BuildOptions.None); }
    static void BuildPlayer(BuildOptions options){
        var scene=EditorSceneManager.NewScene(NewSceneSetup.EmptyScene,NewSceneMode.Single);
        var go=new GameObject("Кисараги");
        go.AddComponent<Night52>();
        const string path="Assets/GeneratedStart52.unity";
        if(!EditorSceneManager.SaveScene(scene,path))throw new System.Exception("Scene");
        System.IO.Directory.CreateDirectory("Builds");
        PlayerSettings.productName="03-17 Kisaragi";
        PlayerSettings.companyName="Night0317";
        PlayerSettings.defaultScreenWidth=1280;PlayerSettings.defaultScreenHeight=720;
        PlayerSettings.fullScreenMode=FullScreenMode.Windowed;
        PlayerSettings.bundleVersion="0.68";
        var report=BuildPipeline.BuildPlayer(new[]{path},"Builds/Kisaragi.exe",BuildTarget.StandaloneWindows64,options);
        if(report.summary.result!=BuildResult.Succeeded)throw new System.Exception("Build failed");
        Debug.Log("KISARAGI BUILD OK");
    }
}
