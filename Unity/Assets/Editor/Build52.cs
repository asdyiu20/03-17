using UnityEditor;
using UnityEditor.SceneManagement;
using UnityEditor.Build.Reporting;
using UnityEngine;

public static class Build52 {
    public static void Build(){
        var scene=EditorSceneManager.NewScene(NewSceneSetup.EmptyScene,NewSceneMode.Single);
        var go=new GameObject("Кисараги");
        go.AddComponent<Night52>();
        const string path="Assets/Kisaragi.unity";
        if(!EditorSceneManager.SaveScene(scene,path))throw new System.Exception("Scene");
        EditorBuildSettings.scenes=new[]{new EditorBuildSettingsScene(path,true)};
        PlayerSettings.productName="03-17 Kisaragi";
        PlayerSettings.companyName="Night0317";
        PlayerSettings.defaultScreenWidth=1280;PlayerSettings.defaultScreenHeight=720;
        PlayerSettings.fullScreenMode=FullScreenMode.Windowed;
        PlayerSettings.bundleVersion="0.52";
        var report=BuildPipeline.BuildPlayer(new[]{path},"Builds/Kisaragi.exe",BuildTarget.StandaloneWindows64,BuildOptions.None);
        if(report.summary.result!=BuildResult.Succeeded)throw new System.Exception("Build failed");
        Debug.Log("KISARAGI BUILD OK");
    }
}