local SimpleComponentEntity = require "Common/SimpleComponentEntity"
local M = class(SimpleComponentEntity)

function M:Init()
end

function M:OnEnter()
    self.pre_proce_type = GameModules.ProceMgr:GetCurrProceType()
    log("M:OnEnter")
    Event.AddSelfListener(self, InternalEvt.CMD_LEVEL_LOADED, self.OnInnerEvtLevelLoaded)
    Event.AddSelfListener(self, NetEvt.NET_CMD_LOGIN_BACK, self.OnInnerEvtLoginBack)
    Event.AddSelfListener(self, InternalEvt.ON_TCP_CONNECT_GAME, self.OnTCPConnectGame)
    self.isLoading = true;
    --GameModules.CtrlMgr:GetCtrl(ECtrlType.Scene):LoadSceneAsync(SceneType.Hall)
    LoadingSceneHelper.LoadScene(SceneType.Hall)
    GameModules.UIMgr:CloseAllBut(UIViewDef.LiveModelTag.viewName)
    --TODO 当前大厅bgm
    --[[local bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    local use_bgm_id = bagpackModel:GetEquipID(EnumDefine.ItemType.HallBGM)    
    local bgm_res = EnumDefine.SoundName.BGLobby
    if use_bgm_id then
        local item_config = Configuration.item_config[use_bgm_id]
        if item_config and item_config.res_name ~= "" then
            bgm_res = item_config.res_name
        end
    end

    if not SoundManager.IsPlayBgMusic(bgm_res) then
        SoundManager.PlayBgMusic(bgm_res)
    end]]
    GameHelper.PlayDefaultBGM()

    UIHelper.ShowView(UIViewDef.Hall)
    local guideModel = GameModules.ModelMgr:GetModel(EModelType.Guide)

    local stage = guideModel:GetGuideStage()
    guideModel:StartGuide()
    CommonHelper.GameLogEvent(EnumDefine.LogEventID.StartGuide)
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    activityModel:activityList()
    --播放视频
    local mahjongStudyModel = GameModules.ModelMgr:GetModel(EModelType.MahjongStudyModel)
    local home_page_data = mahjongStudyModel:GetMainPageData()
    if home_page_data == nil then
        mahjongStudyModel:mjPracticeHome()
    end

end

function M:OnExit()
    log("M:OnExit")
    --self:RemoveAllComponents()
    Event.RemoveSelfListener(self)
end

function M:Release()
end

function M:Update()
    self:UpdateComponents()
end

function M:LateUpdate()
    self:LateUpdateComponents()
end

function M:InitGameComponents()
end

function M:OnInnerEvtLevelLoaded(level)
    self.isLoading = false;
    GameModules.ProceMgr:LoadingComplete();
end

function M:OnInnerEvtLoginBack()
    log("Hall LoginBack")
    
end

function M:OnTCPConnectGame(state)
    if state == EnumDefine.ServerConnectState.START then
        UIHelper.ShowView(UIViewDef.Reconnect)
    else
        UIHelper.HideView(UIViewDef.Reconnect)
    end
end

return M
