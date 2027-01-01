require("ChoiceStats.lua")
require("Brightness.lua")
require("SessionProperties.lua")
require("SaveLoad.lua")
require("SceneDelta.lua")
require("RichPresence.lua")
require("Utilities.lua")
require("Subtitle.lua")
require("AspectRatio.lua")
require("ClickText.lua")
require("MenuUtils.lua")
require("MenuCloudSync.lua")
require("Menu_ListMenu.lua")
require("UI_ListButton.lua")
require("UI_Legend.lua")
require("UI_Header.lua")
require("UI_Feed.lua")
require("UI_CarouselElementEpisode.lua")
require("MenuServedContentUtils.lua")
require("UI_Popup.lua")
require("UI_Splash.lua")
require("UI_TextureAd.lua")
require("Menu_DLC.lua")
require("Menu_SaveFileCreator.lua")
require("Menu_Episodes.lua")
require("Menu_Options.lua")
require("Menu_Saves.lua")
require("Menu_Upsell.lua")
require("Menu_AccountLink.lua")
require("Menu_Extras.lua")
require("Menu_VideoMenu.lua")
require("Menu_CrowdPlayMessaging.lua")
require("Menu_Partners.lua")
require("Menu_SeasonPass.lua")
require("Menu_EpisodesPreview.lua")
require("Menu_Languages.lua")
require("MenuSyncFSOverrides.lua")

if IsToolBuild() then
  require("ProjectMenu.lua")
end


Menu_LoadLevel_Copy = function(levelEpisode, level)
  SubProject_Switch(levelEpisode, level .. ".lua")
end





require("Menu_MainBig.lua")
local kNumEpisodes = PropertyGet("ui_episode_info.prop", "Episode Count")
local kScene = "ui_menuMain.scene"
local kKeyArtScene = "adv_keyArt201.scene"
local kKeyArtChore = "ui_keyArt.chore"
local kChoreLength = 0.1
local OpenDebugMenu = function()
  if SceneIsActive(kScene) then
    MenuBoot_CreateDebugMenu()
  end
end
if ResourceExists("DebugLoader.lua") then
  require("DebugLoader.lua")
  require("MenuBootUtils.lua")
  Callback_OnLoadDebugMenu:Add(OpenDebugMenu)
end
local mMenuToJumpTo
local mbCloudSyncing = false
local mbDoCloudSync = true
local mbSyncDynamicAssetsFinished = false
local mbSyncDynamicAssetsSuccess = false
local mFeed
local CreateAssets = function()
  if CreateUIScene(kScene, 100, false, "Menu") then
    Save(kScene)
  end
  if not ResourceExists(kKeyArtScene) and CreateUIScene(kKeyArtScene, 0, false, "Menu") then
    Save(kKeyArtScene)
  end
  if CreateResource(kKeyArtChore, kDirChores, "Menu") then
    ChoreSetLength(kKeyArtChore, kChoreLength)
    Save(kKeyArtChore)
  end
  local choreName = "ui_menuMain_show.chore"
  if CreateResource(choreName, kDirChores, "Menu") then
    ChoreSetLength(choreName, kChoreLength)
    Save(choreName)
  end
end
local bgMain = {isMenuMain = true}
function bgMain:transitionTo(otherBG)
  if not otherBG then
    if mMenuToJumpTo == nil or mMenuToJumpTo == "" then
      ChorePlayAndWait("ui_menuMain_show.chore")
    else
      ChorePlay("ui_menuMain_show.chore")
    end
  elseif otherBG.sharesBGWithMain then
    SceneHide(kScene, false)
  end
  if IsPlatformAppleTV() and not IsToolBuild() then
    PlatformAppleTV_SetMenuSuspendAllowed(true)
  end
end
function bgMain:transitionFrom(otherBG)
  if IsPlatformAppleTV() and not IsToolBuild() then
    PlatformAppleTV_SetMenuSuspendAllowed(false)
  end
  if not otherBG then
    ChorePlayAndWait("ui_menuMain_hide.chore")
  elseif otherBG.sharesBGWithMain then
    SceneHide(kScene, true)
  end
end
function StartKeyArt()
  if IsPlatformSmallScreen() then
    return
  end
  local scene = kKeyArtScene
  if SceneIsActive(scene) then
    SceneHide(scene, false)
  else
    MenuUtils_AddScene(scene)
    SceneHide(scene, false)
  end
  local controller = ChorePlay("ui_keyArt_aspectRatio.chore")
  ControllerPause(controller)
  local theTime = Clamp((RenderGetAspectRatio() - 1.3333334) / 0.44444442, 0, 1)
  ControllerSetTime(controller, theTime)
  ChorePlay(kKeyArtChore)
end
function StopKeyArt()
  local scene = kKeyArtScene
  if SceneIsActive(scene) then
    SceneHide(scene, true)
  end
end
function Menu_Main_Scene()
  local altMain = Menu_Main_Alternate()
  if altMain and altMain == "big" then
    return Menu_MainBig_Scene()
  end
  return kScene
end
function Menu_Main_Alternate()
  if IsPlatformSmallScreen() then
    return "big"
  end
  return nil
end
function Menu_Main_Episodes()
  if not IsLicensed() then
    Menu_Pop()
    Menu_ChoresWait()
    Menu_StartEpisode(1)
  elseif SaveFileImporter_GameHasPreviousGameData() and not SaveFileImporter_SlotContainsPreviousGameData() then
    Menu_SaveFileCreator()
  elseif IsPlatformSmallScreen() then
    Menu_EpisodesPreview()
  else
    Menu_Episodes()
  end
end
function Menu_Main_UnlockFromTrial()
  if not IsLicensed() then
    Menu_DLC("purchaseDemo")
  end
end
function Menu_Main_UnlockFullGame()
  local splashArgs = {
    message = "popupSplash_demoBuy_body",
    texture = "ui_imageDefault.d3dtx",
    buttons = {
      {
        text = "label_buyEpisode1",
        command = "Menu_Main_UnlockFromTrial()",
        eventLog = "Purchase Demo: Purchase"
      },
      {
        text = "label_noThankYou",
        command = "Menu_Pop()",
        eventLog = "Purchase Demo: No Thank You"
      }
    }
  }
  Menu_PopupWindow(splashArgs)
end
function Menu_Main_Exit()
  local doUpsell = not IsLicensed()
  if doUpsell then
    Menu_Upsell()
  else
    UI_Confirm("popup_quit_header", "popup_quit_message", "EngineQuit()")
  end
end
function Menu_Main_WiiU_BeginUpdateEpisodes()
  if IsToolBuild() then
    ResetGame("_boot.lua")
  else
    BeginUpdateEpisodes()
  end
end
function Menu_Main_ContinueWithCloudSync()
  PropertySet(GetPreferences(), "Menu - Cloud Save Locked", false)
end
function Menu_Main_CancelCloudSync()
  PropertySet(GetPreferences(), "Menu - Cloud Save Locked", false)
  mbDoCloudSync = false
  PropertySet(GetPreferences(), "Menu - Enable Cloud Saves", false)
end
function Menu_Main_ReloadAfterCloudSync(bSuccess)
  if not bSuccess then
    return
  end
  local menuAgent = AgentFind("ui_menuMain")
  local menuWidget = menuAgent.widget
  if Menu_GetCurrentMenu() == menuWidget then
    menuWidget:Populate()
  end
  mbCloudSyncing = false
end
function Menu_Main_DisableCloudSync()
  PropertySet(GetPreferences(), "Menu - Enable Cloud Saves", false)
  mbCloudSyncing = false
end
function Menu_Main_CheckAccountLinkPopup()
  local bProcessed = SceneDelta_ProcessDeltaPropFile("dynamicAccountLinkPopup.prop")
end
function Menu_Main_UpdateLegend()
  Legend_Clear()
  Legend_Add("faceButtonDown", "legend_select")
  if mFeed and not mFeed:GetIsPaused() then
    Legend_Add("shoulderButtons", "legend_feed")
  end
  if IsPlatformXboxOne() then
    Legend_Add("faceButtonUp", MenuUtils_LegendStringForProfileUser(Menu_Text("legend_changeProfile")), "PlatformOpenAccountPickerUI()")
  end
end
function Menu_Main()
  local altMain = Menu_Main_Alternate()
  if altMain and altMain == "big" then
    Menu_MainBig()
    return
  end
  StartKeyArt()
  local prefs = GetPreferences()
  if Menu_Languages_PlatformSupportsDownloadableLanguages() then
    Menu_Languages_CheckForceValidLanguage()
    if not PropertyGet(prefs, "Menu - System Language Prompt Complete") then
      Menu_Languages_PromptUserLanguagePopupImage()
    end
    Menu_Language_PromptSelectedLanguageAudioPopup()
    if PropertyGet(prefs, "Menu - Auto Update Selected Languages Enabled") then
      Menu_Languages_UpdateSelectedLanguages(LangGetCurLanguage(), Menu_Languages_GetCurAudioLanguage())
    end
  end
  if IsLicensed() then
    Menu_Main_CheckAccountLinkPopup()
  end
  local slot = SaveLoad_GetSlot()
  EventLog_Stop(slot)
  SaveLoad_SetSlot(slot)
  ChoiceStats_Init()
  SceneHide("ui_menuMain", false)
  local menu = Menu_Create(ListMenu, "ui_menuMain", kScene)
  menu.align = "left"
  menu.background = bgMain
  if IsLicensed() and PlatformIsUserSpaceAvailable() then
    ThreadStart(Menu_Saves_ShowSaveFileWidget)
  end
  function menu:Show()
    Menu.Show(self)
    RichPresence_Set("richPresence_mainMenu", false)
    Menu_Main_UpdateLegend()
  end
  function menu:Populate()
    local btnEpisodes, labelAgent
    if IsLicensed() then
      btnEpisodes = Menu_Add(ListButton, "episodes", "label_episodes", "Menu_Main_Episodes()")
      local bIsNew = false
      local bEpisodeOnSale = false
      local bEpisodeFree = false
      for i = 1, kNumEpisodes do
        local episodeState = Menu_Episodes_GetEpisodeState(i)
        if episodeState == "freeLimited" then
          bEpisodeFree = true
        end
        if episodeState == "onSaleLimited" then
          bEpisodeOnSale = true
        end
        if episodeState ~= "comingSoon" and episodeState ~= "restart" and episodeState ~= "checkOnline" then
          bIsNew = true
        end
      end
      btnEpisodes:SetIsNew(bIsNew or bEpisodeFree or bEpisodeOnSale)
      labelAgent = Clone_Find(btnEpisodes.agent, "label")
      local labelNode = "label_episodes"
      if bEpisodeFree then
        labelNode = "label_episodesFreeEpisode"
      elseif bEpisodeOnSale then
        labelNode = "label_episodesOnSaleEpisode"
      end
      AgentSetProperty(labelAgent, "Text Dialog 2.0 Node Name", labelNode)
    else
      btnEpisodes = Menu_Add(ListButton, "trial", "label_playdemo", "Menu_Main_Episodes()")
    end
    if not IsPlatformSmallScreen() then
      AgentSetProperty(labelAgent, "Text Font", "GameplayDisplayMedium.font")
    end
    
    if IsLicensed() then
      Menu_Add(ListButton, "firstcutscenelevel_2", "Launch S2 Scene", "Menu_LoadLevel_Copy(\"" .. "Minecraft201" .. "\", \"" .. "Scene_S2" .. "\")")
    end

    if IsLicensed() then
      local btnSeasonPass = Menu_Add(ListButton, "season_pass", "label_seasonPasses", "Menu_SeasonPass()")
      btnSeasonPass:SetIsNew(not Menu_DLC_Check(1, "seasonPurchased"))
      local seasonPassLabelAgent = Clone_Find(btnSeasonPass.agent, "label")
      if not IsPlatformSmallScreen() then
        AgentSetProperty(seasonPassLabelAgent, "Text Font", "GameplayDisplayMedium.font")
      end
      if GetPreferences().DLC.SeasonPass["Status - On Sale Limited Time"] then
        AgentSetProperty(seasonPassLabelAgent, "Text Dialog 2.0 Node Name", "label_seasonPassOnSale")
      end
    end
    local btnUnlockFromTrial
    if not IsLicensed() then
      btnUnlockFromTrial = Menu_Add(ListButton, "unlock", "label_unlockfullgame", "Menu_Main_UnlockFullGame()")
    end
    local bExtrasIsNew = (not (not ChoiceStats_IsEmpty() and IsLicensed()) or not ChoiceStats_IsNew()) and Menu_VideoPlayer_CanSupportVideo() and Menu_VideoMenu_HasNewVideo()
    local btnExtras = Menu_Add(ListButton, "extras", "label_extras", "Menu_Extras()")
    btnExtras:SetIsNew(bExtrasIsNew)
    local btnSettings = Menu_Add(ListButton, "settings", "label_settings", "Menu_Options()")
    btnSettings:SetIsNew(false)
    local btnExit
    if IsPlatformXbox360() or IsPlatformPC() or IsPlatformMac() or not IsLicensed() and not IsPlatformPS3() and not IsPlatformPS4() and not IsPlatformVita() then
      btnExit = Menu_Add(ListButton, "exit", MenuUtils_GetExitText(), "Menu_Main_Exit()")
      btnExit:SetIsNew(false)
    end
    mFeed = Menu_Add(Feed, "feed")
    mFeed:CreateArrowAgents(self)
    function mFeed:Place()
      local alignH = IsPlatformSmallScreen() and "center" or "left"
      self:AnchorToAgent(menu.agent, alignH, "inside_bottom")
    end
    local legendWidget = Menu_Add(Legend)
    function legendWidget:Place()
      self:AnchorToAgent(menu.agent, "left", "bottom")
    end
    Menu_Main_UpdateLegend()
  end
  function menu:OnMenuButton(button, event)
    if IsPlatformAndroid() then
      Menu_Main_Exit()
    end
  end
  function menu:onModalPushed()
    Menu.onModalPushed(self)
    if IsPlatformAppleTV() and not IsToolBuild() then
      PlatformAppleTV_SetMenuSuspendAllowed(false)
    end
  end
  function menu:onModalPopped()
    Menu.onModalPopped(self)
    if IsPlatformAppleTV() and not IsToolBuild() then
      PlatformAppleTV_SetMenuSuspendAllowed(true)
    end
    Menu_Main_UpdateLegend()
  end
  Menu_Show(menu)
  if (not IsToolBuild() or PropertyGet(prefs, "Debug Menu - Fake Critical Patch Required")) and IsPlatformTTG() then
    local fileToLookFor = ""
    local requiredFile = PropertyGet(prefs, "Debug Menu - Fake Critical Patch Required") and "fakeFileNameForTesting.txt" or fileToLookFor
    local criticalPatchRequired = requiredFile ~= "" and not ResourceExists(requiredFile)
    if criticalPatchRequired then
      local patchURL = "http://ttg.io/" .. GameGetName() .. "TTGpatch"
      UI_Notify("popup_criticalPatchRequired_header", "popup_criticalPatchRequired_message", "PlatformOpenURL('" .. patchURL .. "')", "label_accept")
    end
  end
  if IsPlatformWiiU() and MenuUtils_IsEpisodesUpdateAvailable() then
    UI_Confirm("popup_newDLCAvailable_header", "popup_newDLCAvailable_message", "Menu_Main_WiiU_BeginUpdateEpisodes()", nil, "label_yes", "label_noThankYou")
  end
  if IsToolBuild() and not MenuCloudSync_IsSupported() then
    PropertySet(prefs, "Menu - Enable Cloud Saves", false)
  end
  if PropertyGet(prefs, "Menu - Enable Cloud Saves") and PropertyGet(prefs, "Menu - Cloud Save Locked") then
    UI_Confirm("popup_cloudSyncLockOut_header", "popup_cloudSyncLockOut_message", "Menu_Main_ContinueWithCloudSync()", "Menu_Main_CancelCloudSync()", "label_continue", "label_disableCloudSave")
    while PropertyGet(prefs, "Menu - Cloud Save Locked") do
      WaitForNextFrame()
    end
  end
  if PropertyGet(prefs, "Menu - Enable Cloud Saves") and mbDoCloudSync then
    mbCloudSyncing = SaveLoad_SyncToCloudSave(false, "Menu_Main_ReloadAfterCloudSync")
  end
end
function Menu_Main_Start()
  if Input_UseTouch() then
    ClickText_Enable(true)
  end
  local prefs = GetPreferences()
  if PropertyExists(prefs, "Menu - User Gamma Setting") and PropertyGet(prefs, "Menu - User Gamma Setting") > 0.1 then
    if PropertyExists(prefs, "Menu - User Gamma Setting Set") and PropertyGet(prefs, "Menu - User Gamma Setting Set") then
      PropertySet(prefs, "Render - Level Intensity", prefs["Menu - User Gamma Setting"])
    else
      PropertyRemove(prefs, "Render - Level Intensity")
    end
    PropertySet(prefs, "Menu - User Gamma Setting", 0)
    SavePrefs()
  end
  if PropertyExists(prefs, "Menu - Cloud Save Slot") then
    local cloudSaveSlot = PropertyGet(prefs, "Menu - Cloud Save Slot")
    if string.find(cloudSaveSlot, GameGetName()) == nil then
      PropertySet(prefs, "Menu - Cloud Save Slot", GameGetName() .. "_saveslot1.bundle")
    end
  end
  CreateEventLogEvent("Is TT User", tostring(IsTTUser()), true)
  CreateEventLogEvent("DLC Available", "Episode1", true)
  CreateEventLogEvent("DLC Purchased", "Episode1", true)
  CreateEventLogEvent("DLC Downloaded", "Episode1", true)
  CreateEventLogEvent("DLC Installed", "Episode1", true)
  local dlcData = PropertyGet(prefs, "DLC")
  for dlcName in dlcData:iterator() do
    local dlcProps = dlcData[dlcName]
    local bAvailable = PropertyGet(dlcProps, "Available")
    local bPurchased = PropertyGet(dlcProps, "Purchased")
    local bDownloaded = PropertyGet(dlcProps, "Downloaded")
    local bInstalled = PropertyGet(dlcProps, "Installed")
    if bAvailable then
      CreateEventLogEvent("DLC Available", dlcName, true)
    end
    if bPurchased then
      CreateEventLogEvent("DLC Purchased", dlcName, true)
    end
    if bDownloaded then
      CreateEventLogEvent("DLC Downloaded", dlcName, true)
    end
    if bInstalled then
      CreateEventLogEvent("DLC Installed", dlcName, true)
    end
  end
  local allInstalledLanguages = LocalizationGetAllInstalledLanguages()
  local availableDisplayLanguages = Menu_Languages_GetAvailableDisplayLanguages()
  local availableAudioLanguages = Menu_Languages_GetAvailableAudioLanguages()
  for i, displayLanguage in ipairs(availableDisplayLanguages) do
    local index = table.find(allInstalledLanguages, displayLanguage)
    if index ~= nil then
      CreateEventLogEvent("Text Language Installed", displayLanguage, true)
    end
  end
  for i, audioLanguage in ipairs(availableAudioLanguages) do
    if Menu_Languages_GetAudioIsInstalled(audioLanguage) then
      CreateEventLogEvent("Audio Language Installed", audioLanguage, true)
    end
  end
  local dimensions
  if IsPlatformWin10() then
    dimensions = GetPlatformWin10Resolution()
  elseif not IsPlatformPC() and not IsPlatformMac() then
    dimensions = RenderGetDeviceResolution()
  else
    dimensions = prefs.Windowed and prefs["Window Size"] or prefs["Fullscreen Size"]
  end
  RenderSetAspectRatio(dimensions.x / dimensions.y)
  RenderDelay(1)
  WaitForNextFrame()
  MenuServedContentUtils_AssertiveSyncDynamicAssets()
  MenuServedContentUtils_ProcessDeltaPropFile("dynamicMainFeatureAdPopup.prop")
  mMenuToJumpTo = SessionProperties_Get("Menu")
  SessionProperties_Set("Menu", "")
  if mMenuToJumpTo == "play" then
    Menu_Main()
    while mbCloudSyncing do
      WaitForNextFrame()
    end
    Menu_Main_Episodes()
  elseif IsLicensed() then
    local bPartialInstallEpisodeName
    for i = 2, kNumEpisodes do
      local dlcName = "Episode" .. i
      local prefs = GetPreferences().DLC[dlcName]
      if prefs then
        local isSimulatedPartialDownload = IsToolBuild() and 0 < PropertyGet(prefs, "Partially Downloaded")
        if isSimulatedPartialDownload or MenuUtils_CanUninstall() and 0 < (DownloadManager_LocalSize("Episode" .. i) or 0) and not Menu_DLC_Check(i, "installed") then
          bPartialInstallEpisodeName = dlcName
          break
        end
      end
    end
    if bPartialInstallEpisodeName then
      Menu_Main()
      local cloudSyncing = mbCloudSyncing
      while mbCloudSyncing do
        WaitForNextFrame()
      end
      if cloudSyncing then
        while SceneIsActive("ui_dialogBox.scene") do
          WaitForNextFrame()
        end
      end
      UI_Notify("popup_partialdownloadHeader", "popup_partialdownloadWarningMessage", "Menu_Episodes('" .. bPartialInstallEpisodeName .. "')")
    else
      Menu_Main()
    end
  else
    Menu_Main()
  end
end
if IsPlatformAppleTV() and not IsToolBuild() then
  for i = 2, kNumEpisodes do
    PlatformAppleTV_RemoveAssetPack("Episode" .. i)
  end
end
if IsToolBuild() then
  CreateAssets()
  Preload_SetSubProjectShaderPack("Menu", FileStripExtension(kScene))
end
if not IsPlatformSmallScreen() then
  ScenePreload(kKeyArtScene, 1, 1, true)
end
SceneOpen(kScene, "Menu_Main_Start")
if IsToolBuild() then
  local pendingCount = 350
  local callCount = 0
  function EffectGetPendingCount()
    callCount = callCount + 1
    pendingCount = pendingCount - 1
    return pendingCount
  end
end
function Menu_LoadEpisode(episode, bAutoLoad)
  local prefs = GetPreferences()
  local cloudSaveSlot = prefs["Menu - Cloud Save Slot"] or GameGetName() .. "_saveslot1.bundle"
  if IsTTUser() and MenuCloudSync_IsSupported() and not prefs["Menu - Enable Cloud Saves"] and not prefs["Menu - Cloud Save Prompt Complete"] and SaveLoad_GetSlot() == cloudSaveSlot then
    local splashLegendOverride
    if IsPlatformXboxOne() then
      splashLegendOverride = {
        {
          button = "faceButtonDown",
          text = "legend_select"
        },
        {
          button = "faceButtonLeft",
          text = MenuUtils_LegendStringForProfileUser(Menu_Text("legend_changeProfile")),
          command = "PlatformOpenAccountPickerUI()"
        }
      }
    end
    local splashArgs = {
      message = "popupSplash_enableCloudSave",
      texture = "ui_imageTelltaleCloudSaving.d3dtx",
      buttons = {
        {
          text = "label_enable",
          command = "Menu_AccountLinkCloudSaveOK(true)",
          eventLog = "Cloud Save Popup: Enable"
        },
        {
          text = "label_disable",
          command = "Menu_AccountLinkCloudSaveOK(false)",
          eventLog = "Cloud Save Popup: Disable"
        }
      },
      legendOverride = splashLegendOverride
    }
    WidgetInputHandler_EnableInput(true)
    Menu_SplashPopup(splashArgs)
    Menu_Wait()
    WidgetInputHandler_EnableInput(false)
  end
  InputMapperDeactivateAll()
  EventLog_Save()
  ForceEventLogFlushPage(GetSessionEventLogName("menu_log"))
  ProcessLogsForUpload(false)
  local episodeFullName = Menu_GetFullEpisodeName(episode)
  if IsPlatformAndroid() then
    Preload_SubProjectShaders(episodeFullName)
    local initialCount = EffectGetPendingCount()
    WaitForNextFrame()
    local currentCount = EffectGetPendingCount()
    if currentCount ~= 0 and initialCount - currentCount < 5 then
      Menu_DLC("preloadShaders")
      Menu_Download(nil, true, true)
      AgentSetProperty("ui_popupDownload_status", "Text Dialog 2.0 Node Name", "label_preparing")
      while currentCount > 0 do
        local percent = (1 - currentCount / initialCount) * 100
        Menu_Download_UpdateDownloadingMessage(percent)
        currentCount = EffectGetPendingCount()
        WaitForNextFrame()
      end
      Menu_Download_HideDownloadingMessage()
      Menu_Pop()
    end
  end
  if bAutoLoad then
    SaveLoad_AutoLoad()
  else
    SubProject_StartEpisode(episodeFullName)
  end
end
function Menu_StartEpisode(episode, skipCrowdPlayCheck)
  if CrowdPlay_IsSupported() and not skipCrowdPlayCheck and Menu_CrowdPlayMessaging_PreBeginPlay(Menu_StartEpisode, episode) == true then
    return
  end
  WidgetInputHandler_EnableInput(false)
  if type(episode) == "string" then
    episode = Menu_GetEpisodeNumber(episode)
  end
  local slot = SaveLoad_GetSlot()
  EventLog_Start(slot)
  EventLog_SetNonPurgable(slot, true)
  CreateEventLogEvent("Begin Episode", episode, true)
  Menu_LoadEpisode(episode, false)
end