local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

local button_config = {
    gachaBtn = {
        click = "OnClickGachaBtn",
        name = "HALL_BTN_GACHA",
    },
    watchBtn = {
        click = "OnClickWatchBtn",
        name = "HALL_BTN_WATCH",
    },
    logBtn = {
        click = "OnClickLogBtn",
        name = "HALL_BTN_LOG",
    },
    bagpackBtn = {
        click = "OnClickBagpack",
        name = "HALL_BTN_BAGPACK",
    },
    taskBtn = {
        click = "OnClickTaskBtn",
        name = "HALL_BTN_TASK",
    },
    roleBtn = {
        click = "OnClickRoleBtn",
        name = "HALL_BTN_ROLE",
    },
    shopBtn = {
        click = "OnClickShopBtn",
        name = "HALL_BTN_SHOP",
    },
    clubBtn = {
        click = "OnClickClubBtn",
        name = "HALL_BTN_SHOP",
    }
}

local colorWhite = Color.New(1,1, 1, 1)
local colorAlpha = Color.New(1,1, 1, 0.5)

function M:OnInit(go)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    local uiElemsBinder = self.uiElemsBinder
    local button_binders = {}
    self.button_binders = button_binders
    for key, cfg_item in pairs(button_config) do
        button_binders[key] = CommonHelper.GetUIElemBinder(uiElemsBinder[key])
    end
    self.clubModel = GameModules.ModelMgr:GetModel(EModelType.ClubModel)
    ---@type RedTreeModel
    self.redTreeModel = GameModules.ModelMgr:GetModel(EModelType.RedTreeModel)
    self.redDotModel = GameModules.ModelMgr:GetModel(EModelType.RedDotModel)
end

function M:OnInitChildView()
end

function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    for key, cfg_item in pairs(button_config) do
        if cfg_item.click ~= nil then
            local go = uiElemsBinder[key]
            if go == nil then
                logError("add click button is nil %s", key)
            else
                UITools.AddSelfClickHandle(self, uiElemsBinder[key], self[cfg_item.click])
            end
        end
        
    end

    --Event.AddSelfListener(self, NetEvt.userTask, self.OnUserTask)
    Event.AddSelfListener(self, NetEvt.storeRed, self.OnStoreRed)
    Event.AddSelfListener(self, NetEvt.cmd_welfare_rank_up, self.OnStoreRed)
    Event.AddSelfListener(self, NetEvt.drawRed, self.OnDrawRed)
    Event.AddSelfListener(self, NetEvt.clubEntryInfo,self.OnClubEntryInfo)
    Event.AddSelfListener(self, NetEvt.cmd_user_red_dot,self.OnCmdUserRedDot)
    --Event.AddSelfListener(self, InternalEvt.nurturanceRedUpdate, self.CheckRoleRed)
    --Event.AddSelfListener(self, NetEvt.readPaiPuList, self.OnReadPaiPuList)
    --Event.AddSelfListener(self, NetEvt.getRoomData, self.OnGetRoomData)
end

function M:CheckShopDiscount( ... )
    if CommonHelper.Is95Discount() then
        self.uiElemsBinder.shopDiscount:SetActive(true);
    else
        self.uiElemsBinder.shopDiscount:SetActive(false);
    end
end

function M:OnShow()
    self.is_ready_build_match = false
    --self:OnUserTask()
    self:CheckShopDiscount();
    self:CheckRed()
    self:RegisterReds()
    self:OnClubEntryInfo()
    self:CheckClubLevelUpRed()
end

function M:RegisterReds()
    self:RegisterRed(RedEnumDefine.RedName.HallRoleEnter,self.uiElemsBinder.roleBtnReddot)
    self:RegisterRed(RedEnumDefine.RedName.HallFriendEnter,self.uiElemsBinder.friendBtnReddot)
    self:RegisterRed(RedEnumDefine.RedName.HallTaskEnter,self.uiElemsBinder.taskRedPoint)
    self:RegisterRed(RedEnumDefine.RedName.HallShopEnter,self.uiElemsBinder.shopRedPoint)
    self:RegisterRed(RedEnumDefine.RedName.ClubEnter,self.uiElemsBinder.clubReddot)
end

function M:CheckClubLevelUpRed()
    local uiElemsBinder = self.uiElemsBinder
    local club_level_up = self.redDotModel:GetRedDotState(EnumDefine.RedPointEnum.ClubLevelUp)
    uiElemsBinder.clubReddot2:SetActive(club_level_up)
end

function M:CheckRed()
    self:CheckGachaDrawRed()
    --self:CheckRoleRed()
end

function M:CheckGachaDrawRed()
    ---@type ShopModel
    local shopModel = GameModules.ModelMgr:GetModel(EModelType.Shop)
    local redClicked = shopModel:IsNewPoolCheckRed()
    self.uiElemsBinder.gachaBtnReddot:SetActive(not redClicked)
end

--[[function M:CheckRoleRed()
    ---@type PlayerModel
    local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    local isHaveRed = playerModel:IsHaveRoleHeadRecordRed()
    local hasTaskRec = playerModel:CheckRedTypeHaveRed(EnumDefine.NurturanceRedStatus.RoleSpecialTask)
    self.uiElemsBinder.roleBtnReddot:SetActive(isHaveRed or hasTaskRec)
end]]

function M:OnClose()
end

function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnDestroy()
end

function M:OnClickGachaBtn()
    CommonHelper.GameFlowLog("homepage3_bottom_gacha_click");
    UIHelper.ShowView(UIViewDef.Draw)
    CommonHelper.GameLogClickBtn(EnumDefine.LogBtnID.HallDraw)
end

function M:OnClickWatchBtn()
    --local replayModel = GameModules.ModelMgr:GetModel(EModelType.Replay)
    --gamePlay, playerCount, stageType, round
    --replayModel:readOnlineRoom(0, EnumDefine.PlayerCount.Four, EnumDefine.StateType.NewStar, EnumDefine.RoundType.South)
    --replayModel:readOnlineRoom(0, EnumDefine.PlayerCount.Four, EnumDefine.StateType.NewStar, EnumDefine.RoundType.East)
    CommonHelper.GameFlowLog("homepage2_bottom_watch_click");
    UIHelper.ShowView(UIViewDef.Watch)
    CommonHelper.GameLogClickBtn(EnumDefine.LogBtnID.HallWatch)
end

function M:OnClickLogBtn()
    --local replayModel = GameModules.ModelMgr:GetModel(EModelType.Replay)
    --replayModel:readPaiPuList(0, 0, 0)
    CommonHelper.GameFlowLog("homepage3_bottom_log_click");
    UIHelper.ShowView(UIViewDef.Log)
    CommonHelper.GameLogClickBtn(EnumDefine.LogBtnID.HallLog)
end

function M:OnClickBagpack()
    CommonHelper.GameFlowLog("homepage3_bottom_backpack_click");
    UIHelper.ShowView(UIViewDef.Bagpack)
    CommonHelper.GameLogClickBtn(EnumDefine.LogBtnID.HallBagpack)
end

function M:OnClickTaskBtn()
    CommonHelper.GameFlowLog("homepage3_bottom_mission_click");
    UIHelper.ShowView(UIViewDef.Task)
    self.redTreeModel:TryUpdateTypeRed(RedEnumDefine.RedName.HallTaskEnter)
end

function M:OnClickRoleBtn()
    CommonHelper.GameFlowLog("homepage3_bottom_character_click");
    --CommonHelper.ShowTips(i18NStr.PERSONAL_ACHIEVEMENT_TIPS)
    UIHelper.ShowView(UIViewDef.Role);
    self.redTreeModel:TryUpdateTypeRed(RedEnumDefine.RedName.HallRoleEnter)
end

function M:OnClickShopBtn()
    CommonHelper.GameFlowLog("homepage3_bottom_shop_click");
    UIHelper.ShowView(UIViewDef.Shop)
    CommonHelper.GameLogClickBtn(EnumDefine.LogBtnID.HallShop)
    self.redTreeModel:TryUpdateTypeRed(RedEnumDefine.RedName.HallShopEnter)
end


function M:OnClickClubBtn()
    local data = self.clubModel:GetClubJoinInfo()
    if data == nil then
        return
    end
    if data.isUnlocked then
        local club_state = self.redDotModel:GetRedDotState(EnumDefine.RedPointEnum.ClubGuide)
        if not club_state then
            UIHelper.ShowView(UIViewDef.ClubMain)
        end
    else
        CommonHelper.ShowTips(i18NStr.Club_lock_Tips)    
    end
end

function M:OnReadPaiPuList()

end

function M:OnCmdUserRedDot()
    self:CheckClubLevelUpRed()
end

function M:OnClubEntryInfo(_,req_data)
    local uiElemsBinder = self.uiElemsBinder
    local data = self.clubModel:GetClubJoinInfo()
    if data == nil then
        return
    end
    local icon_color = data.isUnlocked and colorWhite or colorAlpha 
    uiElemsBinder.clubIcon.color = icon_color
    uiElemsBinder.clubName.color = icon_color
end

function M:OnGetRoomData(data, req_data)
    local replayModel = GameModules.ModelMgr:GetModel(EModelType.Replay)
    if req_data.isObserve then
        --观战
        replayModel:SetIsWatching(true)
        --ignoreLoading
        local cur_room_data = replayModel:GetCurRoomData()
        GameModules.ProceMgr:ChangeProce(EProceStateType.ReplayRoom, false, cur_room_data.options)
    else
        --牌谱
        replayModel:SetIsWatching(false)
        local pai_pu_data = replayModel:GetPaiPuData(req_data.keyValue)
        if pai_pu_data.options == nil then
            local options = {}
            options.stage_type = pai_pu_data.stageType
            options.round = pai_pu_data.round
            options.player_count = pai_pu_data.playerCount
            pai_pu_data.options = options
        end

        GameModules.ProceMgr:ChangeProce(EProceStateType.ReplayRoom, false, pai_pu_data.options)
    end
end

function M:OnCollectPaiPu()
    
end

function M:OnUserTask()
    local has_award, has_daily_finish, has_growth_finish = GameModules.ModelMgr:GetModel(EModelType.Task):HasFinishTask()
    self.button_binders.taskBtn.reddot:SetActive(has_award)
end

function M:OnStoreRed(data)
    --[[local shopModel = GameModules.ModelMgr:GetModel(EModelType.Shop)
    local local_red = shopModel:GetLocalEnterShopRed()
    if local_red or (data and (data.isDailyNot or data.welfareRed)) then
        self.button_binders.shopBtn.reddot:SetActive(true)
    else
        self.button_binders.shopBtn.reddot:SetActive(false)
    end]]
    self:CheckShopDiscount();
end

--OnDrawRed
function M:OnDrawRed()
    self:CheckGachaDrawRed()
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder, self.uiResLoaderCmptCache)
    local button_binders = self.button_binders
    for key, cfg_item in pairs(button_config) do
        if cfg_item.name ~= nil then
            --button_binders[key].nameTxt.text = i18NStr[cfg_item.name ]
        end
    end
end

function M:GetGuideTarget(name)
    return self.uiElemsBinder[name]
end

return M
