local ProceLogin = class()
local is_first_enter = true
-- local req_data_before_login = {
--     "userBaseData",
--     "userMessage",
--     "activityList",
--     --"homeUserData",
-- }
local is_show_login_anim = true
local LogFlow = require "Version/LogFlow"

function ProceLogin:Init()
    log("ProceLogin:Init")
end

function ProceLogin:OnEnter()
    log("ProceLogin:OnEnter")
    GameModules.UIMgr:CloseAll()
    GameModules.UIMgr:ShowMask(true,true)
    local CurScene = GameModules.CtrlMgr:GetCtrl(ECtrlType.Scene):GetCurScene()
    GameModules.ReLogin()
    self.isLoading = true;
    self.needProtocolRecord = {};
    Event.AddSelfListener(self, NetEvt.NET_CMD_LOGIN_BACK, self.LoginBack)
    Event.AddSelfListener(self, InternalEvt.CMD_LEVEL_LOADED, self.OnInnerEvtLevelLoaded)
    Event.AddSelfListener(self, NetEvt.userEquip, self.OnUserEquip)
    Event.AddSelfListener(self, NetEvt.userBaseData, self.OnUserBaseData)
    Event.AddSelfListener(self, NetEvt.homeUserData, self.OnHomeUserData)
    Event.AddSelfListener(self, NetEvt.specialBag, self.OnSpecialBag)
    Event.AddSelfListener(self, NetEvt.getDraw, self.OnGetDraw)
    Event.AddSelfListener(self, NetEvt.getUserAllRoleSkin, self.OnGetUserAllRoleSkin)
    --Event.AddSelfListener(self, NetEvt.activityList , self.OnActivityList)
    --Event.AddSelfListener(self, NetEvt.userMessage, self.OnUserMessage)
    Event.AddSelfListener(self, NetEvt.cmd_official_room_over, self.OnOfficailRoomOver)
    Event.AddSelfListener(self, NetEvt.cmd_timing_room_over, self.OnGrandPrixRoomOver)
    Event.AddSelfListener(self, NetEvt.userHomePage, self.OnUserHomePage)
    Event.AddSelfListener(self, NetEvt.userItemList, self.OnUserItemList)    
    if CurScene ~= SceneType.Main then
        --GameModules.CtrlMgr:GetCtrl(ECtrlType.Scene):LoadScene(SceneType.Main)
        LoadingSceneHelper.LoadScene(SceneType.Main)
    else
        self:OnInnerEvtLevelLoaded(SceneType.Main)
    end
    self:NeedProtocolBeforeLogin();
    -- LGB AnnounceModel.PostNotice(NOTICE_TYPE.LOGIN)

    if is_first_enter then
        is_first_enter = false
    end
    GameModules.ModelMgr:GetModel(EModelType.SDK)
end

--登录前需要的协议数据
function ProceLogin:NeedProtocolBeforeLogin()
    self.needProtocolRecord[NetEvt.userEquip] = false;
    self.needProtocolRecord[NetEvt.userBaseData] = false;
    self.needProtocolRecord[NetEvt.homeUserData] = false;
    self.needProtocolRecord[NetEvt.userHomePage] = false;
    self.needProtocolRecord[NetEvt.userItemList] = false;
    self.needProtocolRecord[NetEvt.specialBag] = false;
    self.needProtocolRecord[NetEvt.getDraw] = false;
    self.needProtocolRecord[NetEvt.getUserAllRoleSkin] = false;
end

function ProceLogin:SetLoginProtocolState(NetType)
    self.needProtocolRecord[NetType] = true;
end

function ProceLogin:CheckAllReqGet()
    for i, v in pairs(self.needProtocolRecord) do
        if v == false then
            return false
        end
    end
    return true
end

function ProceLogin:OnExit()
    log("ProceLogin:OnExit")
    self.officail_room_over = nil
    Event.RemoveSelfListener(self)
    UIHelper.HideView(UIViewDef.LoginAnim)
    UIHelper.HideView(UIViewDef.Login)
end

function ProceLogin:Release()
end

function ProceLogin:LoginBack()
    log("ProceLogin:LoginBack")
    ---@type SDKModel
    local sdkModel = GameModules.ModelMgr:GetModel(EModelType.SDK)
    if sdkModel.accountTimeStart > 0 and sdkModel.accountTimeEnd > 0 then
        GameModules.UIMgr:ShowMask(false)
        UIHelper.HideView(UIViewDef.Waiting)
        UIHelper.ShowView(UIViewDef.AccountDeleteLogin,function()
            GameModules.ModelMgr:GetModel(EModelType.SDK):cancelAccountApply()
            Event.Brocast(InternalEvt.on_login_tween,function()
                self:OnLoginBack()
            end)
        end)
    else
        Event.Brocast(InternalEvt.on_login_tween,function()
            self:OnLoginBack()
        end)
    end
end

function ProceLogin:OnLoginBack()
    ---@type UMSDKModel
    local umSDK = GameModules.ModelMgr:GetModel(EModelType.UMSDKModel)
    umSDK:InitSDK();
    Event.Brocast(InternalEvt.on_login_load_server_data, true)
    --登录时需要请求的信息
    local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    local bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    ---@type ShopModel
    local shopModel = GameModules.ModelMgr:GetModel(EModelType.Shop)
    ---@type ActivityModel
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    self:NeedProtocolBeforeLogin();
    ---@type HallDiyDesignModel
    local hallDiyDesignModel = GameModules.ModelMgr:GetModel(EModelType.HallDiyDesignModel)
    ---@type RedTreeModel
    local redTreeModel = GameModules.ModelMgr:GetModel(EModelType.RedTreeModel)
    redTreeModel:userBadges(true)
    --请求下当前的装扮信息
    hallDiyDesignModel:userHomePage(true)
    bagpackModel:userEquip()
    playerModel:userBaseData(playerModel:GetUserID(), EnumDefine.GamePlayType.Rank, 4)
    playerModel:getRoleInfo(0)
    playerModel:redDot()
    --playerModel:homeUserData()  在userHomePage回调时会申请
    playerModel:getUserAllRoleSkin()
    bagpackModel:ReqAllItems()
    shopModel:getDraw()
    activityModel:specialBag()

    --把用户本地时区的几月几号传给后端

    playerModel:getRoleVoices(true)
    
    --刷新下货币价格，非googleplay和appstore都需要
    if not(csharp.Application.isMobilePlatform and AppInfo.Channel == ChannelName.default) then
        ---@type PayModel
        local payModel = GameModules.ModelMgr:GetModel(EModelType.Pay)
        payModel:getExchangeRate()
    end
    
    -- 跳转大厅流程 等获取角色的基本信息后再进入大厅
    --GameModules.ProceMgr:ChangeProce(EProceStateType.Hall)
     --初始內購商品, 会自动检测未完成的商品
    GameModules.ModelMgr:GetModel(EModelType.Pay):InitIAP()
    local sdkModel = GameModules.ModelMgr:GetModel(EModelType.SDK)
    local is_in_guide = not sdkModel:IsCompleteGuide()
    self.is_in_guide = is_in_guide

    GameModules.ModelMgr:GetModel(EModelType.Guide):SetIsGuide(is_in_guide)
    if is_in_guide then
        --新手引导
        CommonHelper.ActiveWaiting(true)
    else
        CommonHelper.ActiveWaiting(true)
    end
    --[[local archivesModel = GameModules.ModelMgr:GetModel(EModelType.ArchivesModel)
    archivesModel:userRoleCombineInfoAll()]]
    GameModules.ModelMgr:GetModel(EModelType.NormalGame):ReqAutoDiscard(false)
end

function ProceLogin:OnGetServerData()
    if self:CheckAllReqGet() then

      
        CommonHelper.ActiveWaiting(false)
        Event.Brocast(InternalEvt.on_login_load_server_data, false)

        Event.Brocast(InternalEvt.on_login_res_load,function()

            local sdkModel = GameModules.ModelMgr:GetModel(EModelType.SDK)
            local guideModel = GameModules.ModelMgr:GetModel(EModelType.Guide)
            local my_user_id = GameModules.ModelMgr:GetModel(EModelType.Player):GetUserID()
            guideModel:SetUserId(my_user_id)
            local login_data = sdkModel:GetLoginData()
            local cache = sdkModel:GetGuideCache()
            local is_select_tw = login_data.gameFavorTag == 1
    
            ---新版本引导
            guideModel:ContinueGuide(cache.select,cache.subSelect,cache.stage,is_select_tw)
            local last_stage = guideModel:GetLastNewerStage()
            local guide_stage = guideModel:GetGuideStage()
            if guide_stage > last_stage then
                --容错
                cache.stage = 1
                guideModel:ContinueGuide(cache.select,cache.subSelect,cache.stage)
            end
            local is_in_guide = not sdkModel:IsCompleteGuide()
            guideModel:SetIsGuide(is_in_guide)
            local guide_in_table = guideModel:GetIsInTableGuide(cache.select,cache.subSelect,cache.stage)
            if is_in_guide then
                if guide_in_table then --继续引导步骤，用一段剧情衔接
                    CommonHelper.PlayStoryByFileName("story_300119",function ()
                        guideModel:StartGuide()
                    end,true,true)
                else
                    GameModules.ProceMgr:ChangeProce(EProceStateType.Guide)
                end
                return
            end
            --为了兼容显示老玩家显示红点，如果是不进入新手引导，刷新下招募红点
            ---@type PlayerModel
            local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
            playerModel:SetGuideState()
            --跳转大厅流程
            if self.officail_room_over ~= nil then
                if self.officail_room_over.playerCount == 3 then
                    GameModules.ProceMgr:ChangeProce(EProceStateType.Hall, UIViewDef.OfficeMatching3P, {rule = {playerCount = self.officail_room_over.playerCount}})
                else
                    GameModules.ProceMgr:ChangeProce(EProceStateType.Hall, UIViewDef.OfficeMatching, {rule = {playerCount = self.officail_room_over.playerCount}})
                end
            elseif self.grandprix_room_over ~= nil and self.grandprix_room_over.matchID ~= "" then
                GameModules.ProceMgr:ChangeProce(EProceStateType.Hall, UIViewDef.TournamentGrandPrixResult, self.grandprix_room_over)
            else
                GameModules.ProceMgr:ChangeProce(EProceStateType.Hall)
            end
        end)

        local resourceLoadModel = GameModules.ModelMgr:GetModel(EModelType.ResourceLoadModel)
        resourceLoadModel:DeleteURSpine()
    end
end

function ProceLogin:OnUserEquip()
    self:SetLoginProtocolState(NetEvt.userEquip);
    self:OnGetServerData()
end

function ProceLogin:OnUserBaseData()
    self:SetLoginProtocolState(NetEvt.userBaseData);
    self:OnGetServerData()
end

function ProceLogin:OnHomeUserData()
    self:SetLoginProtocolState(NetEvt.homeUserData);
    self:OnGetServerData()
end

function ProceLogin:OnUserItemList()
    self:SetLoginProtocolState(NetEvt.userItemList);
    self:OnGetServerData()
end

function ProceLogin:OnUserHomePage()
    self:SetLoginProtocolState(NetEvt.userHomePage);
    self:OnGetServerData()
end

function ProceLogin:OnSpecialBag()
    self:SetLoginProtocolState(NetEvt.specialBag);
    self:OnGetServerData()
end

function ProceLogin:OnGetDraw()
    self:SetLoginProtocolState(NetEvt.getDraw);
    self:OnGetServerData()
end

function ProceLogin:OnGetUserAllRoleSkin()
    self:SetLoginProtocolState(NetEvt.getUserAllRoleSkin);
    self:OnGetServerData()
end

function ProceLogin:OnInnerEvtLevelLoaded(level)
    GameModules.UIMgr:ShowMask(false)
    if level ~= SceneType.Main then
        return
    end

    --显示登录页面
    if is_show_login_anim and not csharp.Application.isEditor then
        LogFlow.LogFlow("login_richiicity_display");
        UIHelper.ShowView(UIViewDef.LoginAnim)
    else
        UIHelper.ShowView(UIViewDef.Login)
        local force_gallery_id = csharp.PlayerPrefs.GetInt(PrefsKey.gallery_force_show_bg,0);
        if force_gallery_id ~= 0 then
            csharp.PlayerPrefs.SetInt(PrefsKey.gallery_force_isshow..force_gallery_id,1);--标记此画廊已经强制显示过
        end
    end

    --游戏标签
    CommonHelper.RefreshGameTag()
   
    is_show_login_anim = false
    self.isLoading = false;
    GameModules.ProceMgr:LoadingComplete();
    DeviceManager.CheckVideoCodecLevel();
end

function ProceLogin:OnRespNotice(noticeType, notice)
    if noticeType == EnumDefine.NoticeType.LOGIN then
    end
end

function ProceLogin:OnOfficailRoomOver(data)
    self.officail_room_over = data
end

function ProceLogin:OnGrandPrixRoomOver(data)
    self.grandprix_room_over = data
end

return ProceLogin
