require("FCM_Utilities.lua");
require("FCM_AgentExtensions.lua");
require("FCM_Color.lua");
require("FCM_Printing.lua");
require("FCM_PropertyKeys.lua");
require("FCM_Development_Freecam.lua");
require("FCM_Development_AgentBrowser.lua");
require("FCM_DepthOfFieldAutofocus.lua");
require("FCM_Scene_PrepareLevel.lua");
require("LIP.lua")
local LIP = require("LIP.lua")
require("CutsceneEditor.lua");
require("CutscenePlayer.lua");

--|||||||||||||||||||||||||||||||||||||||||||||| SCRIPT VARIABLES ||||||||||||||||||||||||||||||||||||||||||||||
--|||||||||||||||||||||||||||||||||||||||||||||| SCRIPT VARIABLES ||||||||||||||||||||||||||||||||||||||||||||||
--|||||||||||||||||||||||||||||||||||||||||||||| SCRIPT VARIABLES ||||||||||||||||||||||||||||||||||||||||||||||

--main level variables
local kScript = "DemoScene"; --(the name of the level function which will be called as soon as this scene opens)
local kScene = "adv_beaconTownOutskirts"; --(the name of the scene asset file)
local agent_name_scene = "adv_beaconTownOutskirts.scene"; --(the name of the scene agent object)

--cutscene development variables variables (these are variables required by the development scripts)
Custom_CutsceneDev_SceneObject = kScene; --dont touch (the development scripts need to reference the main level)
Custom_CutsceneDev_SceneObjectAgentName = agent_name_scene; --dont touch (the development scripts also need to reference the name of the scene agent)
Custom_CutsceneDev_UseSeasonOneAPI = false; --dont touch (this is leftover but if the development tools were implemented inside season 1 we need to use the S1 functions because the api changes)
Custom_CutsceneDev_FreecamUseFOVScale = false; --dont touch (changes the camera zooming from modifing the FOV directly, to modifying just the FOV scalar (only useful if for some reason the main field of view property is chorelocked or something like that))

--cutscene variables
local MODE_FREECAM = false; --enable freecam rather than the cutscene camera (better leave this as false and change in the main function itself)
agent_name_cutsceneCamera = "myCutsceneCamera"; --cutscene camera agent name
agent_name_cutsceneCameraParent = "myCutsceneCameraParent"; --cutscene camera parent agent name

--hides the cursor in game
HideCusorInGame = function()
    CursorHide(true); --hide the cursor
    CursorEnable(true); --enable cusor functionality
end

--|||||||||||||||||||||||||||||||||||||||||||||| CUTSCENE SETUP ||||||||||||||||||||||||||||||||||||||||||||||
--|||||||||||||||||||||||||||||||||||||||||||||| CUTSCENE SETUP ||||||||||||||||||||||||||||||||||||||||||||||
--|||||||||||||||||||||||||||||||||||||||||||||| CUTSCENE SETUP ||||||||||||||||||||||||||||||||||||||||||||||




Cutscene_CreateCutsceneCamera = function()
    --generic camera prop (prefab) asset
    local cam_prop = "module_camera.prop";
    
    --set a default position/rotation for the camera. (in theory this doesn't matter, but if the script somehow breaks during update the camera will stay in this position).
    local newPosition = Vector(0,0,0);
    local newRotation = Vector(0,0,0);
    
    --instaniate our cutscene camera object
    cameraAgent = AgentCreate(agent_name_cutsceneCamera, cam_prop, newPosition, newRotation, kScene, false, false);
    local cameraParentAgent = AgentCreate(agent_name_cutsceneCameraParent, "group.prop", newPosition, newRotation, kScene, false, false);

    AgentAttach(cameraAgent, cameraParentAgent);

    --set the clipping planes of the camera (how close the camera can see objects, and how far the camera can see)
    --if the near is set too high we start loosing objects in the foreground.
    --if the far is set to low we will only see part or no skybox at all
    Custom_AgentSetProperty(agent_name_cutsceneCamera, "Clip Plane - Far", 2500, kScene);
    Custom_AgentSetProperty(agent_name_cutsceneCamera, "Clip Plane - Near", 0.05, kScene);


    Custom_AgentSetProperty(agent_name_cutsceneCamera, "Field of View", 50, Custom_CutsceneDev_SceneObject); --FOV correction for S2

    --bulk remove the original cameras that were in the scene
    Custom_RemovingAgentsWithPrefix(kScene, "cam_");

    --push our new current camera to the scene camera layer stack (since we basically removed all of the original cameras just the line before this)
    CameraPush(agent_name_cutsceneCamera);


end

--create our soundtrack for the cutscene

local controller_sound_soundtrack = SoundPlay("Beacontown_126_E.wav");
ControllerSetLooping(controller_sound_soundtrack, true)


--main level script, this function gets called when the scene loads

DemoScene = function()
   
    --loading resources from all episodes of Season 3 (loading cross-season resources this way is not recommended and may break the scene)
    ResourceSetEnable("Project");
    ResourceSetEnable("Minecraft201");
    ResourceSetEnable("Minecraft202");
    ResourceSetEnable("Minecraft203");
    ResourceSetEnable("Minecraft204");
    ResourceSetEnable("Minecraft205"); 
    --toliet = AgentCreate("Toliet", "ui_boot_title.prop", Vector(0, 0, 0), Vector(0,0,0), Custom_CutsceneDev_SceneObject, false, false);
    --ShaderSwapTexture(toliet, "ui_boot_title.d3dtx", "toilethead.d3dtx");
    --AgentCreate("Jane", "sk55_jane.prop", Vector(0, 0, 0), Vector(0,0,0), Custom_CutsceneDev_SceneObject, false, false);
    --AgentSetProperty("Kenny", "Runtime: Visible", true);
    --AgentSetProperty("skM1_jesse201_gauntletPrismarine", "Runtime: Visible", false);
    
    --AgentCreate("Gauntlet", "obj_gauntletPrismarine.prop", Vector(0, 0, 0), Vector(0,0,0), Custom_CutsceneDev_SceneObject, false, false);
    Petra2 = AgentCreate("Petra2", "skM1_petra100.prop", Vector(0, 0, 0), Vector(0,0,0), Custom_CutsceneDev_SceneObject, false, false);
    Parrot = AgentCreate("Parrot", "skM0_parrot.prop", Vector(0, 0, 0), Vector(0,0,0), Custom_CutsceneDev_SceneObject, false, false);
    Jesse2 = AgentCreate("Jesse2", "skM1_jesse201.prop", Vector(0, 0, 0), Vector(0,0,0), Custom_CutsceneDev_SceneObject, false, false);
    
    --MODE_FREECAM = true;

    --if we are not in freecam mode, go ahead and create the cutscene camera
    if (MODE_FREECAM == false) then
        Cutscene_CreateCutsceneCamera(); --create our cutscene camera in the scene
        --create our free camera and our cutscene dev tools
    else
        Custom_CutsceneDev_CreateFreeCamera();
        Custom_CutsceneDev_InitalizeCutsceneTools();
        --add these development update functions, and have them run every frame
        Callback_OnPostUpdate:Add(Custom_CutsceneDev_UpdateFreeCamera);
        Callback_OnPostUpdate:Add(Custom_CutsceneDev_UpdateCutsceneTools_Input);
        Callback_OnPostUpdate:Add(Custom_CutsceneDev_UpdateCutsceneTools_Main);
    end
    
    --PrintSceneListToTXT(kScene, "ObjectList.txt");
    
    --CutsceneEditor("cutscene_s2","skM1_jesse201.prop");
    CutscenePlayer("cutscene_s2", 0, 1, 0);



end

cutscene_end_clip_8 = function()
    SubProject_Switch("Menu", "Menu_main.lua")
end

--open the scene with this script
SceneOpen(kScene, kScript);



--jesse_face_moodHappyDefault
--minecraftGM_headGesture_lookLeft_add
--petra_face_moodHappyDefault
--petra_face_moodHappyX

moods = function()
    mood_clip = 0;
    Callback_OnPostUpdate:Add(moods_update);
end





moods_update = function()
    if player_clip ~= mood_clip then
        mood_clip = player_clip;
        pcall(ControllerKill, mood_jesse)
        pcall(ControllerKill, mood_petra)

        if player_clip == 3 then
            mood_jesse = PlayAnimation("Jesse2", "jesse_face_moodWorryA");
            ControllerSetLooping(mood_jesse , true); 
            ControllerSetContribution(mood_jesse, 0.6);
        elseif player_clip == 4 then
            mood_jesse = PlayAnimation("Jesse2", "jesse_face_moodHappyDefault");
            ControllerSetLooping(mood_jesse , true); 
            ControllerSetContribution(mood_jesse, 0.6);
            mood_petra = PlayAnimation("Petra2", "petra_face_moodConfusedA");
            ControllerSetLooping(mood_petra , true);
            ControllerSetContribution(mood_petra, 0.6);
        elseif player_clip == 6 then
            mood_petra = PlayAnimation("Petra2", "petra_face_moodHappyDefault");
            ControllerSetLooping(mood_petra , true);
            ControllerSetContribution(mood_petra, 0.6); 
        elseif player_clip == 7 then
            mood_jesse = PlayAnimation("Jesse2", "jesse_face_moodHappyDefault");
            ControllerSetLooping(mood_jesse , true); 
            ControllerSetContribution(mood_jesse, 0.6);
        elseif player_clip == 5 then
            mood_jesse = PlayAnimation("Jesse2", "jesse_face_moodConfusedA");
            ControllerSetLooping(mood_jesse , true); 
            ControllerSetContribution(mood_jesse, 0.6);
      
     
        end
    
    end

end





---0 DONE
---1 DONE
---2 DONE
---3 Close up Jesse
jesse_anm_clip_3 = function()
   --clip_3_done = 0;
   --clip_3_time = GetTotalTime() + 5
    jesse_anm_clip_3_controller = PlayAnimation("Jesse2","skM1_mineCraftGMCrouch_lookUp_add");
    ControllerSetLooping(jesse_anm_clip_3_controller, false);
    jesse_eyes_look = PlayAnimation("Jesse2", "jesse_face_eyeDartsA");
    ControllerSetLooping(jesse_eyes_look, true);
    --Callback_OnPostUpdate:Add(anm_clip_3_update);
end

--anm_clip_3_update = function()
 --if clip_3_done == 0 then
    --if GetTotalTime() < clip_3_time then
    --anim_jesse_face_clip_3 = PlayAnimation("Jesse","jesse_face_moodWorryA");
    --ControllerSetLooping(anim_jesse_face_clip_3, false);
    --clip_3_done = 1
    --end
 --end   
--end

---4 --Petra Walk in
petra_anm_clip_4 = function()
 petra_eye_clip_4_controller = PlayAnimation("Petra2","petra_face_eyeDartsA");
 ControllerSetLooping(petra_eye_clip_4_controller, true);
 jesse_look_anm = PlayAnimation("Jesse2", "skM1_mineCraftGMCrouch_lookBehindLeft_add");
 ControllerSetLooping(jesse_look_anm , false); 
end

---5 --Petra Sit
---6 --Petra smile
petra_anm_clip_6 = function()
   clip_6_done = 0;
   clip_6_time = GetTotalTime() + 5
   petra_anm_clip_6_controller = PlayAnimation("Petra2", "skM1_minecraftGM_lookRight_add");
   ControllerSetLooping(petra_anm_clip_6_controller, false);
   Callback_OnPostUpdate:Add(anm_clip_6_update);
end

anm_clip_6_update = function()
 if clip_6_done == 0 then
    if GetTotalTime() < clip_6_time then
    anim_petra_face_clip_6 = PlayAnimation("Petra2","petra_face_moodHappyX");
    ControllerSetLooping(anim_petra_face_clip_6, false);
    clip_6_done = 1
    end
 end   
end

---7 --Jesse and Petra smile
jesse_anm_clip_7 = function()
   clip_7_done = 0;
   clip_7_time = GetTotalTime() + 3

   petra_anm_clip_7_controller = PlayAnimation("Petra2","minecraftGM_headGesture_lookUp_add");
   ControllerSetLooping(petra_anm_clip_7_controller, false);

   jesse_anm_clip_7_controller = PlayAnimation("Jesse2","skM1_minecraftGM_lookLeft_add");
   ControllerSetLooping(jesse_anm_clip_7_controller, false);
   Callback_OnPostUpdate:Add(anm_clip_7_update);
end
anm_clip_7_update = function()
 if clip_7_done == 0 then
    if GetTotalTime() < clip_7_time then
    anim_jesse_face_clip_3 = PlayAnimation("Jesse2","jesse_face_moodHappyX");
    ControllerSetLooping(anim_jesse_face_clip_3, false);
    clip_7_done = 1
    end
 end   
end

---8 --Jesse and Petra look at sky
--jesse_petra_anm_cilp_8 = function()
 --jesse_anm_clip_8 = PlayAnimation("Jesse","skM1_minecraftGM_lookUp");
 --ControllerSetLooping(jesse_anm_clip_8, true);
 --petra_anm_clip_8 = PlayAnimation("Petra2","skM1_minecraftGM_lookUp");
 --ControllerSetLooping(petra_anm_clip_8, true);
--end


---9 --Switch to Menu