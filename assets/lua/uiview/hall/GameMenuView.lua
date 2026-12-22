--[[
    %@des
]]
local TimerTable = require "Common/TimerTable"
local SimpleListView = require "UIView/Common/SimpleListView"
local UIViewBase = require "Modules/UIView/UIViewBase"
local BannerCmp  = require "UIView/Common/BannerCmp"
local cache_vec2 = Vector2.New(0, 0)
local cache_vec3 = Vector3.New(0, 0, 0)

local M = class(UIViewBase)

local btn_configs = {
    {
        module = UIViewDef.Notice,
        name="MAIL_TAB_NOTICE",
        icon="icon_announcement",
        event = "homepage3_fold_announcement_click",
        param = {},
    },
    {
        module = UIViewDef.GameHelp,
        name="HELP_TITLE",
        icon="icon_teaching",
        event = "homepage3_fold_help_click",
        param = { EnumDefine.HelpFromType.Hall },
    },
    {
        module = UIViewDef.LeaderBoard,
        name="RANK_DESC",
        icon="icon_ranking",
        event = "common_online_rank_icon_click",
        param = {},
    },
    {
        module = UIViewDef.AchievementMain,
        name="title_tab_5",
        icon="icon_achievement",
        event = "homepage3_fold_achv_click",
        param = {},
    },
    {
        module = UIViewDef.CreditSystemMain,
        name="reputation_title_001",
        icon="icon_reputation",
        event = "homepage3_fold_credit_click",
        param = {},
    },
    {
        module = UIViewDef.Watch,
        name="TOURNAMENT_BUILD_TAB_2",
        icon="icon_watch",
        event = "homepage3_fold_watch_click",
        param = {},
    },
    {
        module = UIViewDef.ArchivesMain,
        name="dossier_title_system",
        icon="icon_archives",
        event = "homepage3_fold_files_click",
        param = {},
    },
    {
        module = UIViewDef.CustomerSystem,
        name="ASSISTANT_ENTRANCE_2",
        icon="left_icon_icon_customer",
        event = "common_online_assistant_icon_click",
        param = {},
    },
}

function M:ctor()

end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class GameMenuViewBinder
---@field closeObj UnityEngine.GameObject
---@field content UnityEngine.RectTransform
---@field iconItem UnityEngine.GameObject
function M:OnBindVariable()
    ---@type GameMenuViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:FilterConfig()
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    local my_user_base_data = self.playerModel:GetMyUserBaseData()
    local list = {};
    for i, v in pairs(btn_configs) do
        if v.module == UIViewDef.CreditSystemMain then
            if my_user_base_data and my_user_base_data.honorOpen then
                table.insert(list, v);
            end
        else
            table.insert(list, v);
        end
    end
    return list;

end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    uiElemsBinder.iconItem:SetActive(false)
    self.game_list_view = SimpleListView.new(uiElemsBinder.content, uiElemsBinder.iconItem, self.OnInitItem, self.OnUpdateItem, self)
    ---@type ActivityModel
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    self.bannerCmp = BannerCmp.new(uiElemsBinder.bannerNode,self.uiResLoaderCmptCache,"BannerHall",546,self)
    self.guideModel = GameModules.ModelMgr:GetModel(EModelType.Guide)
    self.redDotModel = GameModules.ModelMgr:GetModel(EModelType.RedDotModel)


end

function M:OnInitItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, item_info.itemGo, self.OnClickGame, item_info)
end

function M:OnUpdateItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    elemsBinder.nameTxt.text = i18NStr[data.name];
    elemsBinder.iconImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("GameMenu", data.icon)
    elemsBinder.iconImg:SetNativeSize()
    self:CheckReddot(data.module,elemsBinder);
end

function M:OnClickGame(go,item_info)
    if self.isClosing then
        return;
    end
    if item_info.data.call then
        self[item_info.data.call]();
    elseif item_info.data.module then
        UIHelper.ShowView(item_info.data.module,table.unpack(item_info.data.param))
    end

    if item_info.data.module == UIViewDef.CustomerSystem then
        CommonHelper.GameFlowLog(item_info.data.event,3)
    else
        CommonHelper.GameFlowLog(item_info.data.event)
    end
end

function M:OnShow()
    self.isClosing = false
    self.timerTable = TimerTable.new()
    self.uiElemsBinder.animRoot:Play("GameMenuPanel_Open",0,0);
    Event.Brocast(InternalEvt.playHallAnimator,1)
    self.btns = self:FilterConfig()
    self.game_list_view:UpdateListData(self.btns)
    self.newPoolTimerTable = TimerTable.new()
    self:UpdateActivityBanner()
 
    --[[--放在最后
    local pre_proce_type = GameModules.ProceMgr:GetCurrProceType()
    if pre_proce_type ~= EProceStateType.Guide then
        local customerChatRed = self.redDotModel:GetRedDotState(EnumDefine.RedPointEnum.CustomerChatNewer)
        if customerChatRed then
            self.guideModel:StartSpecialGuide(2063)
        
        end
    end]]
end

--订阅事件
function M:OnInitEvent()
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.closeObj, self.OnClickClose)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.maskObj, self.OnClickClose)
    --Banner注册点击事件
    self.bannerCmp:BindClickCallBack(function (idx,banner_data)    
        RouterHelper.RouterBanner(banner_data)
        if banner_data.activityType then
            CommonHelper.GameFlowLog("homepage3_fold_banner_click", banner_data.activityType)
        end
        CommonHelper.GameLogClickBtn(EnumDefine.LogBtnID.HallActivity)
    end)

    Event.AddSelfListener(self, NetEvt.activityList, self.OnActivityList)
    Event.AddSelfListener(self, NetEvt.cmd_user_red_dot, self.OnCheckRedPoint)
    Event.AddSelfListener(self, InternalEvt.nurturanceRedUpdate, self.OnCheckRedPoint)
    Event.AddSelfListener(self, InternalEvt.on_guide_close_game_menu, self.OnClickClose)
    Event.AddSelfListener(self, NetEvt.userRoleCombineInfo, self.OnCheckRedPoint)
    Event.AddSelfListener(self, NetEvt.msg_unread_update, self.OnCheckRedPoint)
end

function M:OnCheckRedPoint()
    if self.game_list_view and self.game_list_view.item_go_2_data then
        for i, v in pairs(self.game_list_view.item_go_2_data) do
            local data = v.data;
            self:CheckReddot(data.module,v.elemsBinder);
        end
    end
end

function M:CheckReddot(module,binder)
--[[    local isShow = false;
    if module == UIViewDef.CreditSystemMain then
        local creditSystemModel = GameModules.ModelMgr:GetModel(EModelType.CreditSystemModel)
        isShow = creditSystemModel:HasRedDot();
    elseif module == UIViewDef.AchievementMain then
        self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
        isShow = self.playerModel:CheckRedTypeHaveRed(EnumDefine.NurturanceRedStatus.AchieveSplAward)
    elseif module == UIViewDef.GameHelp then
        local value = csharp.PlayerPrefs.GetInt("MahjongGlossary_Red", 1)
        isShow = value == 0
    elseif module ==UIViewDef.ArchivesMain then
        ---@type ArchivesModel
        local archivesModel=GameModules.ModelMgr:GetModel(EModelType.ArchivesModel)
        isShow = archivesModel:checkCombineRedDot()
    elseif module == UIViewDef.CustomerSystem then
        local customerSystemModel = GameModules.ModelMgr:GetModel(EModelType.CustomerSystemModel) 
        local unread_count = customerSystemModel:GetUnReadMsgCount()
        --2025/6/10 此版本后暂时屏蔽该红点
        --local customerChatRed = self.redDotModel:GetRedDotState(EnumDefine.RedPointEnum.CustomerChatNewer)
        isShow = unread_count > 0 --or customerChatRed
    end
    binder.redpointObj:SetActive(isShow)]]
    local redName
    if module == UIViewDef.CreditSystemMain then
        redName = RedEnumDefine.RedName.CreditEnter
    elseif module == UIViewDef.AchievementMain then
        redName = RedEnumDefine.RedName.AchievementEnter
    elseif module ==UIViewDef.ArchivesMain then
        redName = RedEnumDefine.RedName.ArchivesEnter
    end
    if redName then
        self:RegisterRed(redName,binder.redpointObj)
    end
end

function M:OnClickDRLinkageBtn()
    ---@type DRLinkageModel
    local DRLinkageModel = GameModules.ModelMgr:GetModel(EModelType.DRLinkageModel)
    local isAimActivtyEnd = DRLinkageModel:CheckIsActivityEnd(2,true,true)
    if not isAimActivtyEnd then
        local aimActivty = self.activityModel:GetAimActivityByType(EnumDefine.ActivityType.DRLinkage)
        if self.activityModel:CheckActIsStart(aimActivty) then
            --CommonHelper.GameFlowLog("activity_school_display")
            UIHelper.ShowView(UIViewDef.DRLinkageMain)
        end
    end
end

function M:OnClickShiningLadder()
    ---@type ShiningLadderModel
    local shiningModel = GameModules.ModelMgr:GetModel(EModelType.ShiningLadderModel)
    if shiningModel:HasEnd() then
        self.activityModel:activityList();
        CommonHelper.ShowTips(i18NStr.ACTIVITY_ARD_END)
        return;
    end
    local lastShowTime = shiningModel:GetLastShowTime();
    if lastShowTime == "0" then
        UIHelper.ShowView(UIViewDef.ShiningLadderWelcome)
    else
        lastShowTime = tonumber(lastShowTime);
        if lastShowTime + 86400 < os.time() then
            UIHelper.ShowView(UIViewDef.ShiningLadderWelcome)
        else
            UIHelper.ShowView(UIViewDef.ShiningLadderMain,true)
        end
    end
end

function M:OnActivityList(data)
    self:UpdateActivityBanner()
end

function M:OnClickClose()
    if self.isClosing then
        return;
    end
    Event.Brocast(InternalEvt.on_guide_notice_event,EnumDefine.NoticeGuideEvent.GameMenuClose)
    self.uiElemsBinder.animRoot:Play("GameMenuPanel_Close",0,0);
    Event.Brocast(InternalEvt.playHallAnimator,2)
    self.isClosing = true;
    self:DelayClose(0.7)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    if self.newPoolTimerTable ~= nil then
        self.newPoolTimerTable:Clear()
        self.newPoolTimerTable = nil
    end
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    self.isClosing = false;
end


function M:UpdateActivityBanner()
    --返回需要展示的Banner
    local show_banners = {}
    local activity_list_data = self.activityModel:GetActivityList()
    if activity_list_data == nil then
        self.bannerCmp:UpdateBannerList({})
        self.activityModel:activityList()
        return
    end
    --获取主界面的banner配置
    local banner_cfgs = BannerHelper.GetHallShowBanner(activity_list_data)
    self.bannerCmp:UpdateBannerList(banner_cfgs)
    
    --如果是新手卡池，那么判断是否需要隐藏了
    for _, activity_data in ipairs(activity_list_data) do
        if activity_data.activityType == EnumDefine.ActivityType.NewbePool then
            self:CheckNewPoolClose(activity_data)
        end
    end
end

function M:CheckNewPoolClose(activity_data)
    if self.newPoolTimerTable ~= nil then
        self.newPoolTimerTable:Clear()
    end
    local duration = activity_data.endTime - activity_data.currentTime
    if activity_data.endTime > 0 and activity_data.currentTime < activity_data.endTime then
        self.newPoolTimerTable:Append(function()
            local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity);
            activityModel:activityList()
        end,duration,1)
    end
end

--界面销毁
function M:OnDestroy()
    self.bannerCmp:Destroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
    self.bannerCmp:UpdateLanguage()
end

return M
