--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/10/25 17:47:47
    Comment: 角色界面
]]
local TimerTable = require "Common/TimerTable"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local MultiToggleComp = require "UIView/Common/MultiToggleComp"
local SimpleListView = require "UIView/Common/SimpleListView"
local UIViewBase = require "Modules/UIView/UIViewBase"
---@type UIViewBase
local M = class(UIViewBase)
local cache_vec3 = Vector3.New(0, 0, 0)
local tab_clolors = {
    [1] = Color.New(1, 1, 1),
    [2] = Color.New(170 / 255, 168 / 255, 255 / 255),
    [3] = Color.New(234 / 255, 234 / 255, 234 / 255, 51 / 255),
}

local RoleSubViewType = EnumDefine.RoleSubViewType
local UNKNOWN_ROLE_ID = EnumDefine.UnknowID.RoleID
local preSelectTag = nil
local isPlayAnim = false
function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    local uiElemsBinder = self.uiElemsBinder
    self.roleHeadUiElemsBinder = {}
    -- self.chargingElemsBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.chargingTab)
    self.role_list_view = SimpleListView.new(uiElemsBinder.headContent, uiElemsBinder.roleItem, self.OnInitRoleHead, self.OnUpdateRoleHead, self)
    self.tab_toggle = MultiToggleComp.new(uiElemsBinder.tab_list, 1, nil, self.OnTabChange, self)
    -- self.tab_toggle:DisableItem(3)
    -- self.tab_toggle.on_click_disable = self.OnClickDisableTab
    ---@type HallDiyDesignModel
    self.hallDiyDesignModel = GameModules.ModelMgr:GetModel(EModelType.HallDiyDesignModel)
    ---@type RoleSortModel
    self.roleSortModel = GameModules.ModelMgr:GetModel(EModelType.RoleSortModel)
    ---@type RedTreeModel
    self.redTreeModel = GameModules.ModelMgr:GetModel(EModelType.RedTreeModel)
end

function M:OnClickDisableTab(idx)
    CommonHelper.ShowTips(i18NStr.PERSONAL_ACHIEVEMENT_TIPS)
end

function M:OnInitChildView()
    local uiElemsBinder = self.uiElemsBinder
    -- self.roleDesView = self:CreateChildView(nil, UISubViewDef.RoleDes, uiElemsBinder.roleDesRoot)
    -- self.roleSkinView = self:CreateChildView(nil, UISubViewDef.RoleSkin, uiElemsBinder.skinRoot)
    -- self.roleChargingView = self:CreateChildView(nil, UISubViewDef.RoleCharging, uiElemsBinder.chargingRoot)
    -- self.roleAwakeView = self:CreateChildView(nil, UISubViewDef.RoleAwake, uiElemsBinder.awakeRoot)
    -- self.roleSoundView = self:CreateChildView(nil, UISubViewDef.RoleSound, uiElemsBinder.soundRoot)

    -- self.roleSkinView:SetSelectSkinFun(function(skinID, skinData)
    --     self:OnSelectSkin(skinID, skinData)
    -- end)
    -- self.roleChargingView:SetAwakenAbleFun(function(roleID)

    --     self:OnAwakenAble(roleID)
    -- end)

    -- self.roleSoundView:SetPlaySoundFun(function(roleID,skin_id,model, sound_id, on_play_end)
    --     return self:OnPlayRoleSound(roleID,skin_id,model, sound_id, on_play_end,true)
    -- end)
end

function M:OnTabChange( idx ,isNotPlayAnim,forceSelectId)
    self.cur_tab_idx = idx;
    preSelectTag = self.cur_tab_idx;
    if not self.searchData or self.select_role_head_idx == nil then
        self.select_role_head_idx = forceSelectId or 1
    end
    self:RefershFilterRoles(self.tab_datas[idx])
    self:UpdateSelectRole(isNotPlayAnim);
    csharp.PlayerPrefs.SetInt("play_select_tab_idx", self.cur_tab_idx)
end

function M:UpdateSelectRole(isNotPlayAnim)
    self.preivew_skin = nil
    self:UpdateRoleInfo()
    if not isNotPlayAnim then
        self.uiElemsBinder.roleAnimRootAnim:Play("RoleAnimRoot",0,0);
    end
end

function M:GetFilterRoleIndex(data_idx,roleID)
    --select_role_head_idx参数难维护，有筛选的情况下点击头像需要特殊处理
    local real_select_role_head_inx = data_idx
    if self.searchData then
        for i,v in pairs(self.req_role_info.roleList) do
            if roleID == v.roleID then
                real_select_role_head_inx = i
                break
            end
        end
    end
    return real_select_role_head_inx
end

function M:OnClickRoleHead(go, item_info)
    local guideModel =  GameModules.ModelMgr:GetModel(EModelType.Guide)
    if self.from == 1 then
        --guideModel:StartSpecialGuide(1001)--屏蔽引导
    elseif self.from == 2 then
        guideModel:StartSpecialGuide(1003)
    elseif self.from == 3 then
        --guideModel:StartSpecialGuide(1009)--屏蔽引导
    end
    self.from = nil
    --select_role_head_idx参数难维护，有筛选的情况下点击头像需要特殊处理
    local real_select_role_head_inx = self:GetFilterRoleIndex(item_info.data_idx,item_info.data.roleID)

    if self.select_role_head_idx == real_select_role_head_inx then
        --[[--查看是否解锁， 解锁了则直接使用此角色   2026/4/15 删除使用角色逻辑
        self:OnChangeRole()]]
        return
    end

    -- if self.select_role_head_idx ~= item_info.data_idx then
    --     self.uiElemsBinder.chatMsgRoot:SetActive(false)
    -- end

    self.select_role_head_idx = real_select_role_head_inx
    self.role_list_view:ReloadDatas()
    self:UpdateSelectRole()
end

function M:OnClickCancelStar( go, item_info)
    local roleID = item_info.data.roleID;
    self.playerModel:addRoleStar(roleID,false);
end

function M:OnClickStar( go, item_info)
    local roleID = item_info.data.roleID;
    self.playerModel:addRoleStar(roleID,true);
end

function M:OnUpdateRoleList( ret,req_data)
    self.playerModel:getRoleInfo(0)
    --self.role_list_view:ReloadDatas()
end

function M:OnAddRoleStar( ret,req_data)
    --排序
    self.req_role_info.roleList = self.playerModel:GetRoleListData()
    --table.sort(self.req_role_info.roleList, RoleSortFun)
    self.req_role_info.roleList = self.roleSortModel:GetNormalSortRoles(self.req_role_info.roleList)
    if self.cur_select_role ~= nil then
        for k,v in pairs(self.req_role_info.roleList) do
            if v.roleID == self.cur_select_role.roleID then
                self.select_role_head_idx = k;
                break;
            end
        end
    end

    self:FilterRoleData(self.req_role_info.roleList);
    self:RefershFilterRoles(self.tab_datas[self.cur_tab_idx])
end

function M:OnInitRoleHead(item_info)
    local elemsBinder = item_info.elemsBinder
    table.insert(self.roleHeadUiElemsBinder,elemsBinder)
    UITools.AddSelfClickHandle(self, item_info.itemGo, self.OnClickRoleHead, item_info)
    UITools.AddSelfClickHandle(self, elemsBinder.starTag, self.OnClickCancelStar, item_info)
    UITools.AddSelfClickHandle(self, elemsBinder.star, self.OnClickStar, item_info)
    local event_handler = csharp.EventHandlerComp.GetOrAdd(item_info.itemGo)
    -- 拖拽由 EventHandlerComp 转发给 ScrollRect，手动取消松手点击并打断双击。
    event_handler.onBeginDrag = function(_, eventData)
        eventData.eligibleForClick = false
        self.last_role_head_click = nil
    end
    -- 只在点击完成后计入双击，避免拖拽的按下被当成点击。
    event_handler.onPointerClick = function(comp, eventData)
        if not eventData.eligibleForClick or tostring(eventData.button) ~= "Left" then
            return
        end

        local role_id = item_info.data.roleID
        local now = Time.realtimeSinceStartup
        local last_click = self.last_role_head_click
        if last_click and last_click.role_id == role_id and now - last_click.time < comp.DoubleClickTime then
            self.last_role_head_click = nil
            local selected_role = self:GetSelectRoleInfo()
            if selected_role and selected_role.roleID == role_id then
                self:OnChangeRole()
            end
        else
            self.last_role_head_click = {role_id = role_id, time = now}
        end
    end

    --[[Event.AddSelfListener(elemsBinder, InternalEvt.nurturanceRedUpdate,function()
        local role_info = self.req_role_info.roleList[item_info.data_idx]
        local isHaveRoleRecordRed = false
        if role_info then
            isHaveRoleRecordRed = self.playerModel:IsHaveRoleRecordRed(role_info.roleID)
        end
        item_info.elemsBinder.roleRed:SetActive(isHaveRoleRecordRed)
    end)]]
end

function M:OnUpdateRoleHead(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    elemsBinder.starTag:SetActive(false);
    elemsBinder.star:SetActive(false);
    elemsBinder.select:SetActive(false);
    if data.isOwn then
        if data.isStar then
            elemsBinder.starTag:SetActive(true);
        else
            elemsBinder.star:SetActive(true);
        end
    end
    local roleState = self.hallDiyDesignModel:GetEquipRoleRandomInfo(data.roleID)
    elemsBinder.use:SetActive(roleState == 2)
    elemsBinder.radomFlag:SetActive(roleState == 3)

    elemsBinder.awakeFlag:SetActive(data.cultivateStatus >= EnumDefine.CultivateStatus.FinishedAwaken)
    elemsBinder.userDesc.text = i18NStr.CBARACTER_USE_BTN
    elemsBinder.avatar.sprite = UIHelper.LoadBigHead(data.roleID, data.recentSkinId,data.model, self.uiResLoaderCmptCache)
    elemsBinder.unlock:SetActive(not data.isOwn)
    local role_cfg = Configuration.role_config[data.roleID]
    elemsBinder.nickName.text = self.playerModel:GetRoleRealName(data)
    --select_role_head_idx参数难维护，有筛选的情况下点击头像需要特殊处理
    local real_select_role_head_inx = self:GetFilterRoleIndex(data_idx,data.roleID)
    if self.select_role_head_idx == real_select_role_head_inx then
        if elemsBinder.select.activeSelf == false then
            elemsBinder.select:SetActive(true)
        end
    else
        elemsBinder.select:SetActive(false)
    end
    --[[local isHaveRoleRecordRed = self.playerModel:IsHaveRoleRecordRed(data.roleID)
    local isHaveSpecialTaskRed = self.playerModel:IsRoleSpecialTaskRed(data.roleID)
    elemsBinder.roleRed:SetActive(isHaveRoleRecordRed or isHaveSpecialTaskRed)]]
    if data.isOwn then
        local redPath = CommonHelper.GetRedFullName({RedEnumDefine.RedName.HallRoleEnter,data.roleID})
        self:RegisterRed(redPath,item_info.elemsBinder.roleRed)
    end
end


function M:OnShow(select_role_id, select_sub_view, sub_view_params,preivew_skin,from,message)
    self.timerTable = TimerTable.new()
    self.curReqRole = nil
    local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    ---@type PlayerModel
    self.playerModel = playerModel
    self.select_role_id = select_role_id
    if self.select_role_id == nil then
        self.select_role_id  = self.playerModel:GetCurRoleID()
    else
        preSelectTag = nil
    end
    self.playerModel:getSkinInfo(self.select_role_id)
    self.preivew_skin = preivew_skin
    self.sub_view_params = sub_view_params
    self.from = from
    self.select_sub_view = select_sub_view;
    self.tab_datas = {};
    self.uiElemsBinder.roleImg.gameObject:SetActive(false)
    self.isChange = false
    self.uiElemsBinder.changeNameBtn:SetActive(true)
    --为0获取所有角色列表
    self.refershPos = true
    playerModel:getRoleInfo(0)
    --查找下缓存数据，避免界面闪烁
    local cache_role_info = playerModel:GetRoleInfo()
    if cache_role_info ~= nil then
        --缓存的时候选中当前使用的角色
        cache_role_info.useRoleID = playerModel:GetCurRoleID()
        self:OnGetRoleInfo(cache_role_info, {roleID = 0})
    end
    self.cur_tab_idx = 1;
    --默认显示简介界面
    if select_sub_view ~= nil then
        self.cur_sub_view_t = select_sub_view
    else
        self.cur_sub_view_t = RoleSubViewType.RoleDes
    end

    --默认使用的皮肤
    if select_role_id == nil then
        self.use_skin_id = playerModel:GetUseSkinID()
    end

    --当前选中的形态
    self.cur_select_model = playerModel:GetUseModel()

    GameModules.ModelMgr:GetModel(EModelType.Task):viewAction(EnumDefine.TaskAction.RoleIntroduce)
    local sdkModel = GameModules.ModelMgr:GetModel(EModelType.SDK)
    local is_complete_newrole = sdkModel:IsCompleteNewRole()
    if is_complete_newrole ~= true then
        local guideModel =  GameModules.ModelMgr:GetModel(EModelType.Guide)
        guideModel:StartNewRoleGuide()
    end
    if self.countDownTimer ~= nil then
        self.countDownTimer:Stop()
        self.countDownTimer = nil
    end
    self.countDownTimer = self.timerTable:Append(function ( ... )
        self.uiElemsBinder.roleNewPanelAni.enabled = false
    end,1.5,1)
    self.uiElemsBinder.roleAnimRootAnim:Play("RoleAnimRoot",0,0);
    --if message ~= nil then
    --    self:ShowMessage(message)
    --end
    local guideModel =  GameModules.ModelMgr:GetModel(EModelType.Guide)
    --if self.from == 1 then
        --guideModel:StartSpecialGuide(1001)
    --elseif self.from == 2 then
    --    guideModel:StartSpecialGuide(1003)
    --elseif self.from == 3 then
    --    guideModel:StartSpecialGuide(1009)
    --end
    if self.from == 1 then
        self:ShowMessage(i18NStr.NEWCAPTAIN_MISSION_GUIDE1)
    elseif self.from == 2 then
        self:ShowMessage(i18NStr.NEWCAPTAIN_MISSION_GUIDE2)
    elseif self.from == 3 then
        self:ShowMessage(i18NStr.NEWCAPTAIN_MISSION_GUIDE3)
    end

    local isNewGuide = false
    ---@type PlayerModel
    local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    if playerModel:GetGuideState() == 0 then
        isNewGuide = true
    end
    self.uiElemsBinder.designBtn.gameObject:SetActive(not isNewGuide)

    ---@type RedDotModel
    local redDotModel = GameModules.ModelMgr:GetModel(EModelType.RedDotModel)
    if redDotModel:GetRedDotState(EnumDefine.RedPointEnum.NewbieRole) then
        redDotModel:clearUserRedDot({EnumDefine.RedPointEnum.NewbieRole})
        redDotModel:SetRedDot(EnumDefine.RedPointEnum.NewbieRole,false)
        GameModules.ModelMgr:GetModel(EModelType.Guide):StartSpecialGuide(3001)
    end

    CommonHelper.GameFlowLog("aciton_character_display")
end

function M:PlayAnim( ... )
    if self.countDownTimer ~= nil then
        self.countDownTimer:Stop()
        self.countDownTimer = nil
    end
    self.uiElemsBinder.roleNewPanelAni.enabled = true
    self.uiElemsBinder.roleNewPanelAni:Play("RoleNewPanel",0,0)
    self.uiElemsBinder.roleAnimRootAnim:Play("RoleAnimRoot",0,0);
    self.countDownTimer = self.timerTable:Append(function ( ... )
        self.uiElemsBinder.roleNewPanelAni.enabled = false
    end,1.5,1)
end

function M:GetSelectModel()

    return self.cur_select_model
end

function M:OnRefresh(select_role_id, select_sub_view, sub_view_params,preivew_skin)
    for _, role_info in ipairs(self.req_role_info.roleList) do
        if role_info.roleID == select_role_id then
            self.select_role_head_idx = _
            self.select_role_id = nil
            break
        end
    end
    if self.select_role_head_idx ~= nil then
        self.role_list_view:ReloadDatas()
        self:UpdateRoleInfo()
        self.role_list_view:ScrollTo(math.floor(self.select_role_head_idx/4)*2)
    end

    if select_sub_view ~= nil then
        self:ChangeToSubView(select_sub_view, sub_view_params,preivew_skin)
    end
end

function M:OnGuideCickEvent(event_type)
    if event_type == EnumDefine.GuideEvent.OpenCalt then
        self:OnRoleGrowBtn()
    elseif event_type == EnumDefine.GuideEvent.ShowRole then
        self.uiElemsBinder.roleImg.gameObject:SetActive(true)
    elseif event_type == EnumDefine.GuideEvent.ClickNewRole then
        self.playerModel:completeCourse()
        GameModules.ModelMgr:GetModel(EModelType.SDK):SetNewRoleState()
    elseif event_type == EnumDefine.GuideEvent.OpenRoleNameEditor then
        self:OnClickChangeNameBtn();
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.lockBtn, self.OnGotoUnlock)
    UITools.AddSelfClickHandle(self, uiElemsBinder.checkRole, self.OnClickLiHui)
    UITools.AddSelfClickHandle(self,uiElemsBinder.switchModelBtn,self.OnClickSwitchModel)
    UITools.AddSelfClickHandle(self,uiElemsBinder.progressNode,self.OnClickProgressNode)
    UITools.AddSelfClickHandle(self,uiElemsBinder.tipMask,self.OnClickTipMask)
    UITools.AddSelfClickHandle(self, uiElemsBinder.changeNameBtn, self.OnClickChangeNameBtn)

    UITools.AddSelfClickHandle(self, uiElemsBinder.changeSkinBtn, self.OnChangeSkinBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.roleInfoBtn, self.OnRoleInfoBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.roleGrowBtn, self.OnRoleGrowBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.goToCollect, self.OnGotoUnlock)
    UITools.AddSelfClickHandle(self, uiElemsBinder.specialTaskBtn, self.OnClickSpecialTask)
    UITools.AddSelfClickHandle(self, uiElemsBinder.designBtn, self.OnClickDesignBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.roleSortBtn, self.OnClickRoleSortBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.filterBtn, self.OnClickFilterBtn)

    Event.AddSelfListener(self, NetEvt.getRoleInfo, self.OnGetRoleInfo)
    Event.AddSelfListener(self, NetEvt.updateRoleInfo, self.OnUpdateRoleInfo)
    Event.AddSelfListener(self, NetEvt.roleWearSkin, self.UpdateRoleWearSkin)
    Event.AddSelfListener(self, NetEvt.addRoleStar, self.OnAddRoleStar)
    Event.AddSelfListener(self, NetEvt.getSkinInfo, self.OnGetSkinInfo)
    Event.AddSelfListener(self, NetEvt.giveCultivateGift, self.RefershGrowBtn)
    Event.AddSelfListener(self, NetEvt.userHomePage, self.OnUpdateRoleList)

    -- Event.AddSelfListener(self, NetEvt.giveCultivateGift, self.OnGiveCultivateGift)
    -- Event.AddSelfListener(self, NetEvt.buyProduct, self.OnBuyProduct)
    Event.AddSelfListener(self, InternalEvt.updateRoleName, self.UpdateRoleName)
    Event.AddSelfListener(self, InternalEvt.on_guide_click_event,self.OnGuideCickEvent)
    Event.AddSelfListener(self, InternalEvt.sysn_role_model,self.OnClickSwitchModel)
    Event.AddSelfListener(self, InternalEvt.Play_Role_Anim,self.PlayAnim)
    Event.AddSelfListener(self, InternalEvt.nurturanceRedUpdate,self.CheckRecordTabRed)
    Event.AddSelfListener(self, InternalEvt.show_role_search,self.OnShowRoleSearch)
    Event.AddSelfListener(self, NetEvt.roleTaskAward, self.OnRoleTaskAward)
    Event.AddSelfListener(self, NetEvt.updateRoleSort, self.OnUpdateRoleList)
end

function M:OnGetSkinInfo(data, req_data)
    if self.curReqRole ~= nil and self.curReqRole.roleID == req_data.roleID then
        self.playerModel:updateRoleInfo(self.curReqRole.roleID, self.curReqRole.skin,self.curReqRole.model)
        self.curReqRole = nil
        CommonHelper.ShowTips(i18NStr.CHARACTER_LIST_TOAST_SUCCESS)
    end
end

--额外改变外面选择的角色信息，奇葩需求需要  不要咯
function M:ExChangeCurRoleInfo(roleID)
    --[[if roleID then
        local orign_select_role_head_idx = self.select_role_head_idx
        local change_select_role_head_idx = self.select_role_head_idx
        for _, role_info in ipairs(self.req_role_info.roleList) do
            if role_info.roleID == roleID then
                change_select_role_head_idx = _
                break
            end
        end
        if change_select_role_head_idx and change_select_role_head_idx ~= orign_select_role_head_idx then
            self.select_role_head_idx = change_select_role_head_idx
            self.tab_toggle:SetSelect(1)
            self:OnTabChange(1,true,self.select_role_head_idx)
        end
    end]]
end

function M:OnChangeSkinBtn(roleID)
    -- body
    local skin = self.preivew_skin
    if skin == nil then
        skin = self.cur_select_skin
    end
    self:ExChangeCurRoleInfo(roleID)
    local role = self:GetSelectRoleInfo();
    UIHelper.ShowView(UIViewDef.RoleSkin, skin,role.roleID,self.cur_select_model)
end
function M:OnRoleInfoBtn(roleID)
    local skin = self.preivew_skin
    if skin == nil then
        skin = self.cur_select_skin
    end
    self:ExChangeCurRoleInfo(roleID)
    UIHelper.ShowView(UIViewDef.RoleDes, self:GetSelectRoleInfo(),skin,nil,nil,nil,self.cur_select_model)
end

function M:ShowMessage(message)
    self.uiElemsBinder.chatMsgRoot:SetActive(true)
    self.uiElemsBinder.msgContent.text = message
    self.timerTable:Append(function ( ... )
        self.uiElemsBinder.chatMsgRoot:SetActive(false)
    end,5,1);
end

function M:OnRoleGrowBtn(roleID,skinId)
    local skin = skinId and skinId or self.preivew_skin
    if skin == nil then
        skin = self.cur_select_skin
    end
    self:ExChangeCurRoleInfo(roleID)
    local role = self:GetSelectRoleInfo();
    UIHelper.ShowView(UIViewDef.RoleCharging, role.roleID,skin,self.cur_select_model)
end

function M:OnClickLiHui()
    local select_role_info = self:GetSelectRoleInfo()
    local model = self.cur_select_model
    if self.cur_select_skin == 1001202 or self.cur_select_skin == 1001203 then
        model = EnumDefine.RoleModel.Normal
    end
    CommonHelper.GameFlowLog("character_image",0,select_role_info.roleID)
    local resName = CommonHelper.GetSpineResName(select_role_info.roleID,self.cur_select_skin or 0,model)
    if CommonHelper.CheckRoleSpineExist(resName,false) then
        UIHelper.ShowView(UIViewDef.ShowRole, select_role_info.roleID, self.cur_select_skin or 0,model,select_role_info.remark)
    else
        local resourceLoadModel = GameModules.ModelMgr:GetModel(EModelType.ResourceLoadModel)
        resourceLoadModel:LoadSpineRes({resName},function(state)
            if state == true then
                UIHelper.ShowView(UIViewDef.ShowRole, select_role_info.roleID, self.cur_select_skin or 0,model,select_role_info.remark)
            end
        end,true)
    end

end

function M:OnClickSwitchModel()
    if self.select_role_head_idx == nil then
        return
    end
    local role_info = self.req_role_info.roleList[self.select_role_head_idx]
    if role_info.roleID ~= 10012 then
        return
    end

    local matchRoleInfo = self.hallDiyDesignModel:GetEquipRoleInfo()
    local curRoleIsRandom = false
    for i,roleData in pairs(matchRoleInfo.randRoleDatas) do
        if roleData.roleID == 10012 and matchRoleInfo.isRand then
            curRoleIsRandom = true
            break
        end
    end
    if curRoleIsRandom then
        CommonHelper.ShowTips(i18NStr.error_code_910)
        return
    end

    local has_skin = true
    --判断皮肤是否拥有
    if not self.playerModel:IsOwnSkin(role_info.roleID, self.cur_select_skin) and self.cur_select_skin ~= 0 then
        has_skin = false
    end

    local is_use_role = self.playerModel:GetCurRoleID() == role_info.roleID
    local is_use_skin = self.playerModel:GetUseSkinID() == self.cur_select_skin
    if not role_info.isOwn or role_info.exp < role_info.maxExp or has_skin == false then
        --改变立绘形态
        self.cur_select_model = self.cur_select_model == EnumDefine.RoleModel.Normal and EnumDefine.RoleModel.Black or EnumDefine.RoleModel.Normal
        local model = self.cur_select_model
        if self.cur_select_skin == 1001202 or self.cur_select_skin == 1001203 then
            model = EnumDefine.RoleModel.Normal
        end
        UIHelper.LoadRoleImg(role_info.roleID, self.cur_select_skin,model, self.uiResLoaderCmptCache, self.uiElemsBinder.roleImg, EnumDefine.ShowRolePanel.Role)
        self:UpdateBloodSuckerInfo(role_info)
        Event.Brocast(InternalEvt.local_change_role_model,model)
        return
    end
    local change_model = self.cur_select_model == EnumDefine.RoleModel.Normal and EnumDefine.RoleModel.Black or EnumDefine.RoleModel.Normal
    local skin_id = self.cur_select_skin
    if is_use_role == true then
        self.playerModel:updateRoleInfo(role_info.roleID, self.cur_select_skin,change_model)
    else
        self.playerModel:roleWearSkin(role_info.roleID,self.cur_select_skin,change_model)
    end

    --播语音
    -- 白天 -> 黑夜
    SoundManager.StopAudioByType(SoundType.PreVoice)
    SoundManager.StopAudioByType(SoundType.RoleAuto)
    SoundManager.PlayWithRole(role_info.roleID,skin_id,change_model,5001, SoundType.RoleAuto)
end

function M:OnClickProgressNode()
    local uiElemsBinder = self.uiElemsBinder
    UIHelper.ShowView(UIViewDef.LeftDirectTips, i18NStr.ROLE_MODEL_CHANGE_TIP, self.uiElemsBinder.progressNode.transform.position-Vector3(0.05,0,0))
    --uiElemsBinder.tipNode:SetActive(true)

end

function M:OnClickChangeNameBtn()
    if self.curSelectRoleId == nil then
        self.curSelectRoleId  = self.playerModel:GetCurRoleID()
    end
    UIHelper.ShowView(UIViewDef.RoleNewChangeName,self.curSelectRoleId,self.cur_select_skin,self.cur_select_model)
end

function M:OnClickTipMask()
    local uiElemsBinder = self.uiElemsBinder
    --uiElemsBinder.tipNode:SetActive(false)
end

--去解锁
function M:OnGotoUnlock( ... )
    if self.cur_select_role ~= nil then
        if self.cur_select_role.source == EnumDefine.RoleSource.Draw or self.cur_select_role.isCanGet then
            CommonHelper.GameFlowLog("character_no_character_go_btn",self.cur_select_role.roleID)
            ---@type ShopModel
            local shopModel = GameModules.ModelMgr:GetModel(EModelType.Shop)
            shopModel:JumpToHaveRolePool(self.cur_select_role.roleID)
        end
    end
end

--点击装饰方案按钮
function M:OnClickDesignBtn()
    UIHelper.ShowView(UIViewDef.DecoratDesign,4)
end

function M:OnClickRoleSortBtn()
    CommonHelper.GameFlowLog("character_sort_click")
    UIHelper.ShowView(UIViewDef.RoleSort)
end

function M:OnClickFilterBtn()
    CommonHelper.GameFlowLog("character_sort_filter")
    UIHelper.ShowView(UIViewDef.RoleSortSearch,self.searchData)
end

---@class RoleSortSearchData
---@param changzhuToggleValue boolean
---@param xiandingToggleValue boolean
---@param nanToggleValue boolean
---@param nvToggleValue boolean
---@param campListValue boolean[]
---@param inputStr string

---@param searchData RoleSortSearchData
function M:OnShowRoleSearch(searchData)
    self.searchData = searchData
    self:OnUpdateRoleList()
end

function M:OnClickSpecialTask()
    local isHaveRed
    local uiElemsBinder = self.uiElemsBinder
    if self.cur_select_role.roleID == EnumDefine.SpecialRole.EnomiyaMio then
        UIHelper.ShowView(UIViewDef.EnomiyaSpecialTask,self.cur_select_role.roleID)
       --[[ if self.cur_select_role and self.cur_select_role.taskStatus ~= EnumDefine.RoleTaskStatus.Finish  then
            uiElemsBinder.specialTaskRedPoint:SetActive(false)
        end
        self:DisEnomiyaRed(self.cur_select_role)]]
        isHaveRed = true
    elseif self.cur_select_role.roleID == EnumDefine.SpecialRole.LongGirl then
        UIHelper.ShowView(UIViewDef.DragonTask,self.cur_select_role.roleID,self.cur_select_model)
       --[[ if self.cur_select_role and self.cur_select_role.taskStatus ~= EnumDefine.RoleTaskStatus.Finish  then
            uiElemsBinder.specialTaskRedPoint:SetActive(false)
        end
        self:DisEnomiyaRed(self.cur_select_role)]]
        isHaveRed = true
    elseif self.cur_select_role.roleID == EnumDefine.SpecialRole.RuYueLiSha then
        UIHelper.ShowView(UIViewDef.RuYueLiShaTask,self.cur_select_role.roleID,self.cur_select_model)
        --[[if self.cur_select_role and self.cur_select_role.taskStatus ~= EnumDefine.RoleTaskStatus.Finish  then
            uiElemsBinder.specialTaskRedPoint:SetActive(false)
        end
        self:DisEnomiyaRed(self.cur_select_role)]]
        isHaveRed = true
    elseif self.cur_select_role.roleID == EnumDefine.SpecialRole.Gemini then
        UIHelper.ShowView(UIViewDef.GeminiTask,self.cur_select_role.roleID,self.cur_select_model)
        --[[if self.cur_select_role and self.cur_select_role.taskStatus ~= EnumDefine.RoleTaskStatus.Finish  then
            uiElemsBinder.specialTaskRedPoint:SetActive(false)
        end
        self:DisEnomiyaRed(self.cur_select_role)]]
        isHaveRed = true
    elseif self.cur_select_role.roleID == EnumDefine.SpecialRole.WeiLe then
        UIHelper.ShowView(UIViewDef.WeiLeTask,self.cur_select_role.roleID,self.cur_select_model)
       --[[ if self.cur_select_role and self.cur_select_role.taskStatus ~= EnumDefine.RoleTaskStatus.Finish  then
            uiElemsBinder.specialTaskRedPoint:SetActive(false)
        end]]
        isHaveRed = true
    elseif self.cur_select_role.roleID == EnumDefine.SpecialRole.LuoQiYa then
        UIHelper.ShowView(UIViewDef.LuoQiYaTask,self.cur_select_role.roleID,self.cur_select_model)
        isHaveRed = true
    elseif self.cur_select_role.roleID == EnumDefine.SpecialRole.MiXiao then
        UIHelper.ShowView(UIViewDef.BuPoMiXiaoTask,self.cur_select_role.roleID,self.cur_select_model)
        isHaveRed = true
    elseif self.cur_select_role.roleID == EnumDefine.SpecialRole.Kaisi then
        UIHelper.ShowView(UIViewDef.KaisiTask,self.cur_select_role.roleID,self.cur_select_model)
        isHaveRed = true
    end
    if isHaveRed then
        self:DisEnomiyaRed(self.cur_select_role)
    end
end

function M:DisEnomiyaRed(select_role)
    if select_role then
        if select_role.roleID == EnumDefine.SpecialRole.EnomiyaMio or
           select_role.roleID == EnumDefine.SpecialRole.LongGirl or 
           select_role.roleID == EnumDefine.SpecialRole.RuYueLiSha or
           select_role.roleID == EnumDefine.SpecialRole.Gemini or
           select_role.roleID == EnumDefine.SpecialRole.WeiLe or
           select_role.roleID == EnumDefine.SpecialRole.LuoQiYa or
           select_role.roleID == EnumDefine.SpecialRole.MiXiao or
           select_role.roleID == EnumDefine.SpecialRole.Kaisi
        then
            if select_role.taskStatus ~= EnumDefine.RoleTaskStatus.Finish then
                --消除红点
                local redPath = CommonHelper.GetRedFullName({RedEnumDefine.RedName.HallRoleEnter,self.cur_select_role.roleID,RedEnumDefine.RedName.RoleSpecialTask})
                self.redTreeModel:TryClearRedByName(redPath)
            end
        end
    end
end

function M:GetSelectRoleInfo()
    if self.select_role_head_idx == nil then
        return
    end
    return self.req_role_info.roleList[self.select_role_head_idx]
end

function M:UpdateRoleName(roleID,remark)
    for i,role_info in pairs(self.req_role_info.roleList or {}) do
        if roleID == role_info.roleID then
            role_info.remark = remark
            if roleID == EnumDefine.SpecialRole.MiXiao then
                local remarkKey = role_info.skinID == 1005702 and "1005702" or "0"
                if role_info.remarkMap == nil then
                    role_info.remarkMap = {}
                end
                role_info.remarkMap[remarkKey] = remark
            end
            break
        end
    end
    self.uiElemsBinder.roleName.text = remark
    self.role_list_view:ReloadDatas()
end


function M:FilterRoleData(role_list)
    local tabCount = #self.uiElemsBinder.tab_list;
    for i=1,tabCount do
        self.tab_datas[i] = {};
        for k,v in pairs(role_list) do
            if i == 1 then
                self.tab_datas[i] = role_list;
                break;
            elseif i == 2 then
                if v.isOwn then
                    table.insert(self.tab_datas[i],v);
                end
            elseif i == 3 then
                if v.isStar then
                    table.insert(self.tab_datas[i],v);
                end
            end
        end
    end
end


function M:OnGetRoleInfo(req_role_info, req_data)
    if req_data.roleID == 0 then
        --useRoleID useSkinID
        local select_role_id,old_select_role_id
        if self.curSelectRoleId then
            old_select_role_id = self.curSelectRoleId
        elseif self.req_role_info and self.req_role_info.roleList then
            if self.select_role_head_idx ~= nil then
                old_select_role_id = self:GetSelectRoleInfo().roleID
            end
        end

        self.req_role_info = req_role_info
        --排序 现在新增了筛选，顺序随时变化，甚至可能原来的角色会消失
        --table.sort(req_role_info.roleList, RoleSortFun)
        req_role_info.roleList = self.roleSortModel:GetNormalSortRoles(req_role_info.roleList)   --现在发来的角色数据要进行先排序
        --req_role_info.roleList = self.roleSortModel:GetFilterRoleData(req_role_info.roleList,self.searchData) --然后再根据筛选条件筛选

        if old_select_role_id then
            --如果有老的roleid，那么重新查找下新的列表里面该角色的顺序，如果没有了，那就默认位1
            for _, role_info in ipairs(req_role_info.roleList) do
                if role_info.roleID == old_select_role_id then
                    self.select_role_head_idx = _
                    break
                end
            end
        end

        if self.select_role_head_idx ~= nil then
            select_role_id = self:GetSelectRoleInfo().roleID
        end
        --默认选择正在使用的
        local remove_idx
        if self.select_role_head_idx == nil then
            for _, role_info in ipairs(req_role_info.roleList) do
                --test
                --role_info.isOwn = true
                --role_info.cultivateStatus = EnumDefine.CultivateStatus.AbleCultivate
                if Configuration.role_config[role_info.roleID] == nil then
                    remove_idx = _
                end

                if self.select_role_id ~= nil then
                    if role_info.roleID == self.select_role_id then
                        self.select_role_head_idx = _
                        self.select_role_id = nil
                        break
                    end
                else
                    if role_info.roleID == req_role_info.useRoleID then
                        self.select_role_head_idx = _
                        break
                    end
                end
            end
            if self.select_role_head_idx == nil and #req_role_info.roleList > 0 then
                --选择第一个
                self.select_role_head_idx = 1
            end
        end
        if remove_idx ~= nil then
            logWarn("remove_idx %s, %s", remove_idx, req_role_info.roleList[remove_idx])
            table.remove(req_role_info.roleList, remove_idx)
        end
        --添加一个未知的
        -- table.insert(req_role_info.roleList, {roleID = UNKNOWN_ROLE_ID})
        if self.select_role_head_idx ~= nil then
            --有可能排序更新了
            if select_role_id ~= nil then
                for _, role_info in ipairs(req_role_info.roleList) do
                    if role_info.roleID == select_role_id then
                        self.select_role_head_idx = _
                        break
                    end
                end
            end
        end
        self:FilterRoleData(req_role_info.roleList)
        local normalIdx = csharp.PlayerPrefs.GetInt("play_select_tab_idx", 1)
        if self.select_role_head_idx ~= nil and normalIdx == 1 then
            self:RefershFilterRoles(req_role_info.roleList)
            self:UpdateRoleInfo()
        else
            self.tab_toggle:SetSelect(normalIdx)
            self:OnTabChange(normalIdx,true,self.select_role_head_idx)
        end
        if self.refershPos then
            --scrollview 滑到到此处
            self.timerTable:Append(function()
                local index = self.select_role_head_idx%4;
                local toIndex = math.floor(self.select_role_head_idx/4);
                if index == 0 then
                    toIndex = toIndex-1
                end
                if toIndex > 0 then
                    self.role_list_view:ScrollTo(toIndex*4)
                end
            end, 0.1, 1)
        end
        self.refershPos = false
    else
        self.role_list_view:ReloadDatas()
        self:UpdateRoleInfo()
    end
    -- if preSelectTag ~= nil then
    --     self.cur_tab_idx = preSelectTag
    --     preSelectTag = nil
    --     self.tab_toggle:SetSelect(self.cur_tab_idx)
    --     self:OnTabChange(self.cur_tab_idx)
    -- end
end

function M:RefershFilterRoles(orignList)
    local datas = self.roleSortModel:GetFilterRoleData(orignList,self.searchData)
    self.role_list_view:UpdateListData(datas)
    self.uiElemsBinder.filterImg:SetActive(self.searchData ~= nil)
    if #datas <= 0 then
        self.uiElemsBinder.empty:SetActive(true);
        if self.searchData then
            self.uiElemsBinder.emptyDesc.text = i18NStr.CHARACTER_FILTER_RESULT
        else
            self.uiElemsBinder.emptyDesc.text = i18NStr.CHARACTER_LIST_STARRED_NO
        end
    else
        self.uiElemsBinder.empty:SetActive(false);
    end
end

function M:UpdateRoleWearSkin( data, req_data )
    local role_info = self:GetSelectRoleInfo()
    if role_info.roleID == req_data.roleID then
        self.cur_select_skin = req_data.skinID
        self.cur_select_model = req_data.model
        UIHelper.LoadRoleImg(role_info.roleID, self.cur_select_skin,self.cur_select_model, self.uiResLoaderCmptCache, self.uiElemsBinder.roleImg, EnumDefine.ShowRolePanel.Role)
        self.role_list_view:ReloadDatas()
        self:UpdateBloodSuckerInfo(role_info)
        self:TryActiveSpeicalTask()
    end
end

function M:OnUpdateRoleInfo(data, req_data)
    local role_info = self:GetSelectRoleInfo()
    --修改model
    for k,v in pairs(self.req_role_info.roleList or {}) do
        if v.roleID == req_data.roleID and req_data.model then
            v.model = req_data.model
            break
        end
    end
    self.role_list_view:ReloadDatas()
    if role_info.roleID == req_data.roleID and (self.cur_select_skin ~= req_data.skinID or self.cur_select_model ~= req_data.model) then
        local uiElemsBinder = self.uiElemsBinder
        self.cur_select_skin = req_data.skinID
        self.cur_select_model = req_data.model
        UIHelper.LoadRoleImg(role_info.roleID, req_data.skinID,req_data.model, self.uiResLoaderCmptCache, uiElemsBinder.roleImg, EnumDefine.ShowRolePanel.Role)
    end

    local role_info = self.req_role_info.roleList[self.select_role_head_idx]
    self:UpdateBloodSuckerInfo(role_info)
    if self.isChange then
        self.isChange = false
        CommonHelper.ShowTips(i18NStr.CHARACTER_LIST_TOAST_SUCCESS)
    end
end

--刷新吸血鬼信息
function M:UpdateBloodSuckerInfo(role_info)

    local uiElemsBinder = self.uiElemsBinder
    local is_multi_model = role_info.roleID == 10012 and (self.cur_select_skin == 0 or self.cur_select_skin == 1001201)

    if is_multi_model then
        uiElemsBinder.progressNode:SetActive(true)
        uiElemsBinder.switchModelBtn:SetActive(true)
        uiElemsBinder.black:SetActive(self.cur_select_model == EnumDefine.RoleModel.Black)
        uiElemsBinder.white:SetActive(self.cur_select_model == EnumDefine.RoleModel.Normal)
        local is_unlock_model = role_info.exp >= role_info.maxExp
        local is_black_model = self.cur_select_model == EnumDefine.RoleModel.Black

        if self.cur_select_skin == 0 or self.cur_select_skin == nil then
            uiElemsBinder.bloodLock:SetActive(not is_unlock_model and is_black_model and role_info.isOwn)
        elseif self.cur_select_skin == 1001201 then
            if self.playerModel:IsOwnSkin(role_info.roleID, self.cur_select_skin) then
                uiElemsBinder.bloodLock:SetActive(not is_unlock_model and is_black_model and role_info.isOwn)
            else
                uiElemsBinder.bloodLock:SetActive(false)
            end
        elseif self.cur_select_skin == 1001202 or self.cur_select_skin == 1001203  then
            uiElemsBinder.bloodLock:SetActive(false)
        end
        uiElemsBinder.progressNode:SetActive(((not is_unlock_model) or (not role_info.isOwn)))
        uiElemsBinder.progress.fillAmount = role_info.exp / role_info.maxExp
        uiElemsBinder.progressVal.text = string.format("%s/%scc",role_info.exp,role_info.maxExp)
    else
        uiElemsBinder.switchModelBtn:SetActive(false)
        uiElemsBinder.progressNode:SetActive(false)
    end
end

function M:UpdateRoleInfo()
    local uiElemsBinder = self.uiElemsBinder
    if self.select_role_head_idx == nil then
        logError("UpdateSelectRole select_role_head_idx nil")
        return
    end
    self.cur_select_role = self.req_role_info.roleList[self.select_role_head_idx]
    local role_info = self.cur_select_role
    self.curSelectRoleId = role_info.roleID
    self.cur_select_model = role_info.model
    if role_info.roleID == UNKNOWN_ROLE_ID then
        --显示未知
        uiElemsBinder.roleImg.gameObject:SetActive(false)
        uiElemsBinder.unknowImg:SetActive(true)
        return
    end

    local role_cfg = Configuration.role_config[role_info.roleID]
    if role_cfg == nil then
        logError("role_cfg is nil role_info %s", TableUtil.ToString(role_info))
        return
    end


    uiElemsBinder.camp.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("RoleNew", "chess_logo_"..role_cfg.camp)
    uiElemsBinder.camp:SetNativeSize()
    uiElemsBinder.unknowImg:SetActive(false)
    --只记录一次
    local curRoleID = self.playerModel:GetCurRoleID()
    local curSkinID = self.playerModel:GetUseSkinID()

    if role_info.roleID == curRoleID then
        self.cur_select_skin = curSkinID
    elseif self.preivew_skin then
        self.cur_select_skin = self.preivew_skin
    else
        self.cur_select_skin = 0
        --上次穿戴的
        local old_skin_id = self.playerModel:GetRecentlyWearSkin(role_info.roleID)
        if old_skin_id then
            self.cur_select_skin = old_skin_id
        end
    end

    local model =(self.cur_select_skin == 1001202 or self.cur_select_skin == 1001203) and 0 or self.cur_select_model
    UIHelper.LoadRoleImg(role_cfg.id, self.cur_select_skin,model, self.uiResLoaderCmptCache, uiElemsBinder.roleImg, EnumDefine.ShowRolePanel.Role)
    --引导隐藏
    local guideModel =  GameModules.ModelMgr:GetModel(EModelType.Guide)
    if guideModel:GetIsGuide() and guideModel:GetHideRole() then
        uiElemsBinder.roleImg.gameObject:SetActive(false)
    else
        uiElemsBinder.roleImg.gameObject:SetActive(true)
        GameModules.ModelMgr:GetModel(EModelType.Task):viewAction(EnumDefine.TaskActionServer.ViewCharsList);
    end
    uiElemsBinder.roleName.text = self.playerModel:GetRoleRealName(role_info)
    self.uiElemsBinder.changeNameBtn:SetActive(role_info.isOwn)
    uiElemsBinder.roleCV.text = string.format("CV: %s", i18NStr["role_cv_name_" .. role_cfg.id])
    uiElemsBinder.getState.gameObject:SetActive(false)
    uiElemsBinder.goToCollect:SetActive(false)
    if role_info.isOwn then
        uiElemsBinder.roleImg.color = Color.New(1, 1, 1)
        uiElemsBinder.lockBtn:SetActive(false)
        local is_multi_model = role_info.roleID == 10012 and (self.cur_select_skin == 0 or self.cur_select_skin == 1001201)
        if is_multi_model == true then
            local is_unlock_model = role_info.exp >= role_info.maxExp
            local is_black_model = self.cur_select_model == EnumDefine.RoleModel.Black
            if is_black_model and is_unlock_model==false then
                uiElemsBinder.lockBtn:SetActive(true)
                uiElemsBinder.getState.gameObject:SetActive(true)
                uiElemsBinder.getState.text = i18NStr.CHARACTER_OUTFITS_LEFT_GETWAY_BLOOD
            end
        end
    else
        uiElemsBinder.roleImg.color = Color.New(180/255, 180/255, 180/255)
        uiElemsBinder.lockBtn:SetActive(true)
        -- --显示立即获取
        if role_info.source == EnumDefine.RoleSource.Draw or role_info.isCanGet then
            uiElemsBinder.goGet.text = i18NStr.CHARACTER_TIPS_BTN_OBTAINNOW--["role_source_" .. role_info.source].." >>"
            uiElemsBinder.goToCollect:SetActive(true)
        else
            uiElemsBinder.getState.text = i18NStr["role_source_" .. role_info.source]
            uiElemsBinder.getState.gameObject:SetActive(true)
        end
    end
    --Blood 
    --刷新有形态的角色信息 
    self:UpdateBloodSuckerInfo(role_info)
    self:RefershGrowBtn(role_info)
    self:CheckRecordTabRed()
    self:TryActiveSpeicalTask()
end

function M:CheckRecordTabRed()
    local role_info = self.req_role_info.roleList[self.select_role_head_idx]
    --[[local isHaveRoleRecordRed = self.playerModel:IsHaveRoleRecordRed(role_info.roleID)
    self.uiElemsBinder.roleInfoRed:SetActive(isHaveRoleRecordRed)
    local has_red = self.playerModel:IsRoleSpecialTaskRed(role_info.roleID)
    self.uiElemsBinder.specialTaskRedPoint:SetActive(has_red)]]
    local redPath1 = CommonHelper.GetRedFullName({RedEnumDefine.RedName.HallRoleEnter,role_info.roleID,RedEnumDefine.RedName.RoleInfo})
    self:RegisterRed(redPath1,self.uiElemsBinder.roleInfoRed)
    local redPath2 = CommonHelper.GetRedFullName({RedEnumDefine.RedName.HallRoleEnter,role_info.roleID,RedEnumDefine.RedName.RoleSpecialTask})
    self:RegisterRed(redPath2,self.uiElemsBinder.specialTaskRedPoint)
end

function M:OnRoleTaskAward()
    self:TryActiveSpeicalTask()
end

function M:TryActiveSpeicalTask()
    local uiElemsBinder = self.uiElemsBinder
    if self.cur_select_role then
        local status = self.cur_select_role.taskStatus
        local is_act = status ~= nil and (status == EnumDefine.RoleTaskStatus.Lock or status == EnumDefine.RoleTaskStatus.Todo or status == EnumDefine.RoleTaskStatus.Finish)
        uiElemsBinder.specialTaskBtn:SetActive(is_act)
        --这里改变按钮样式
        if self.cur_select_role.roleID == EnumDefine.SpecialRole.LongGirl then
            uiElemsBinder.tasknameImg.sprite = LocalizationUtil.GetLanSprite("chess_title_yuzo","DragonTask",self.uiResLoaderCmptCache)
            uiElemsBinder.specialTaskBtnImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("DragonTask","chess_btn_yuzo")
            uiElemsBinder.tasknameImg:SetNativeSize()
            uiElemsBinder.specialTaskBtnImg:SetNativeSize()
            uiElemsBinder.tasknameImg.transform.localPosition = cache_vec3:Set(0,-61,0)
            uiElemsBinder.shiny_Mask.transform.localScale = Vector3.New(1,1,1)
        elseif self.cur_select_role.roleID == EnumDefine.SpecialRole.EnomiyaMio then
            uiElemsBinder.tasknameImg.sprite = LocalizationUtil.GetLanSprite("chess_title_mio","EnomiyaSpecialTask",self.uiResLoaderCmptCache)
            uiElemsBinder.specialTaskBtnImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("EnomiyaSpecialTask","chess_btn_mio")
            uiElemsBinder.tasknameImg:SetNativeSize()
            uiElemsBinder.specialTaskBtnImg:SetNativeSize()
            uiElemsBinder.tasknameImg.transform.localPosition = cache_vec3:Set(0,-44.5,0)
            uiElemsBinder.shiny_Mask.transform.localScale = Vector3.New(1,1,1)
        elseif self.cur_select_role.roleID == EnumDefine.SpecialRole.RuYueLiSha then
            uiElemsBinder.specialTaskBtnImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("RuYueLiShaTask","chess_btn_symj_icon")
            uiElemsBinder.tasknameImg.sprite = LocalizationUtil.GetLanSprite("chess_btn_symj","RuYueLiShaTask",self.uiResLoaderCmptCache)
            uiElemsBinder.specialTaskBtnImg:SetNativeSize()
            uiElemsBinder.tasknameImg:SetNativeSize()
            uiElemsBinder.tasknameImg.transform.localPosition = cache_vec3:Set(0,-51,0)
            uiElemsBinder.shiny_Mask.transform.localScale = Vector3.New(1.1,1.1,1.1)
        elseif self.cur_select_role.roleID == EnumDefine.SpecialRole.Gemini then
            uiElemsBinder.specialTaskBtnImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("GeminiTask","chess_btn_yhyb_icon")
            uiElemsBinder.tasknameImg.sprite = LocalizationUtil.GetLanSprite("chess_btn_yhyb","GeminiTask",self.uiResLoaderCmptCache)
            uiElemsBinder.specialTaskBtnImg:SetNativeSize()
            uiElemsBinder.tasknameImg:SetNativeSize()
            uiElemsBinder.tasknameImg.transform.localPosition = cache_vec3:Set(0,-51,0)
            uiElemsBinder.shiny_Mask.transform.localScale = Vector3.New(1.1,1.1,1.1)
        elseif self.cur_select_role.roleID == EnumDefine.SpecialRole.WeiLe then
            uiElemsBinder.specialTaskBtnImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("WeiLeTask","chess_btn")
            uiElemsBinder.tasknameImg.sprite = LocalizationUtil.GetLanSprite("chess_btn_rhapsody","WeiLeTask",self.uiResLoaderCmptCache)
            uiElemsBinder.specialTaskBtnImg:SetNativeSize()
            uiElemsBinder.tasknameImg:SetNativeSize()
            uiElemsBinder.tasknameImg.transform.localPosition = cache_vec3:Set(0,-51,0)
            uiElemsBinder.shiny_Mask.transform.localScale = Vector3.New(1.1,1.1,1.1)
        elseif self.cur_select_role.roleID == EnumDefine.SpecialRole.MiXiao then
            uiElemsBinder.specialTaskBtnImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("BuPoMiXiaoTask","bupomixiao_btn_dark")
            uiElemsBinder.tasknameImg.sprite = LocalizationUtil.GetLanSprite("chess_btn_dark","BuPoMiXiaoTask",self.uiResLoaderCmptCache)
            uiElemsBinder.specialTaskBtnImg:SetNativeSize()
            uiElemsBinder.tasknameImg:SetNativeSize()
            uiElemsBinder.tasknameImg.transform.localPosition = cache_vec3:Set(0,-51,0)
            uiElemsBinder.shiny_Mask.transform.localScale = Vector3.New(1.1,1.1,1.1)
        elseif self.cur_select_role.roleID == EnumDefine.SpecialRole.LuoQiYa then
            uiElemsBinder.specialTaskBtnImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("LuoQiYaTask","chess_btn_Lantern_icon")
            uiElemsBinder.tasknameImg.sprite = LocalizationUtil.GetLanSprite("chess_btn_Lantern","LuoQiYaTask",self.uiResLoaderCmptCache)
            uiElemsBinder.specialTaskBtnImg:SetNativeSize()
            uiElemsBinder.tasknameImg:SetNativeSize()
            uiElemsBinder.tasknameImg.transform.localPosition = cache_vec3:Set(0,-51,0)
            uiElemsBinder.shiny_Mask.transform.localScale = Vector3.New(1.1,1.1,1.1)
        elseif self.cur_select_role.roleID == EnumDefine.SpecialRole.Kaisi then
            uiElemsBinder.specialTaskBtnImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("KaisiTask","chess_btn_kaisi_task")
            uiElemsBinder.tasknameImg.sprite = LocalizationUtil.GetLanSprite("chess_btn_kaisi","KaisiTask",self.uiResLoaderCmptCache)
            uiElemsBinder.specialTaskBtnImg:SetNativeSize()
            uiElemsBinder.tasknameImg:SetNativeSize()
            uiElemsBinder.tasknameImg.transform.localPosition = cache_vec3:Set(0,-51,0)
            uiElemsBinder.shiny_Mask.transform.localScale = Vector3.New(1.1,1.1,1.1)
        end
    end
end

function M:RefershGrowBtn(role_info)
    local cur_level,need_exp,remain_exp = self.playerModel:GetFeelLvData(role_info.cultivateStatus,role_info.FeelValue or role_info.feelValue,role_info.oathValue)
    if role_info.cultivateStatus <= EnumDefine.CultivateStatus.AbleCultivate then
        self.uiElemsBinder.roleGrowBtnImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("RoleNew", "chess_icon_bred_0")
        self.uiElemsBinder.roleGrowLv.text = "Lv."..cur_level
    elseif role_info.cultivateStatus <= EnumDefine.CultivateStatus.AbleAwaken then
        self.uiElemsBinder.roleGrowBtnImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("RoleNew", "chess_icon_bred_1")
        self.uiElemsBinder.roleGrowLv.text = ""
    elseif role_info.cultivateStatus <= EnumDefine.CultivateStatus.FinishedOath then
        self.uiElemsBinder.roleGrowBtnImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("RoleNew", "chess_icon_bred_2")
        self.uiElemsBinder.roleGrowLv.text = "Lv."..cur_level
    end
end

function M:OnDoubleClickChangeRole()
    self:OnChangeRole()
end

function M:OnChangeRole()
    if self.select_role_head_idx == nil then
        return
    end
    local role_info = self.req_role_info.roleList[self.select_role_head_idx]
    self.curSelectRoleId = role_info.roleID
    if not role_info.isOwn then
        CommonHelper.ShowTips(i18NStr.CHARACTER_LIST_TOAST_UNRECRUITED)
        return
    end
    local isRoleRandom = self.hallDiyDesignModel:GetMatchRoleIsRandom()
    if isRoleRandom then
        --[[CommonHelper.ShowMessageBoxBtn2(i18NStr.Random_Change_Skip_Tips, nil, function()
            self:OnClickDesignBtn()
        end, i18NStr.COMMON_NAME_QUXIAO, i18NStr.COMMON_NAME_OK)]]
        CommonHelper.ShowTips(i18NStr.error_code_910)
        return
    end
    local curRoleID = self.playerModel:GetCurRoleID()
    local curSkinID = self.playerModel:GetUseSkinID()

    if role_info.roleID == curRoleID and curSkinID == self.cur_select_skin then
        return
    end
    local model = self.cur_select_model
    if self.cur_select_skin == 1001202  or self.cur_select_skin == 1001203 then
        model = EnumDefine.RoleModel.Normal
    end

    if role_info.roleID == 10012 and role_info.exp < role_info.maxExp then
        model = EnumDefine.RoleModel.Normal
    end

    if self.playerModel:CheckRoleSkin(role_info.roleID) == false then
        self.curReqRole = {roleID=role_info.roleID,skin=self.cur_select_skin,model=model}
        self.playerModel:getSkinInfo(role_info.roleID)
        return
    end
    --判断皮肤是否拥有
    if not self.playerModel:IsOwnSkin(role_info.roleID, self.cur_select_skin) and self.cur_select_skin ~= 0 then
        return
    end

    self.playerModel:updateRoleInfo(role_info.roleID, self.cur_select_skin,model)
    self.isChange = true
end



--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
    for i,binder in pairs(self.roleHeadUiElemsBinder) do
        Event.RemoveSelfListener(binder)
    end
end

function M:OnClose()
    self.searchData = nil
    self.cur_sub_view_t = nil
    self.cur_select_skin = nil
    self.cur_select_model = nil
    self.preivew_skin = nil
    self.select_role_head_idx = nil
    self.curSelectRoleId = nil
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    self.use_skin_id = nil
    self.from = nil
    if UIHelper.IsViewShow(UIViewDef.EnomiyaSpecialTask) then
        UIHelper.HideView(UIViewDef.EnomiyaSpecialTask)
    end
    self.roleSortModel:ResetRoleSortFilter()
    Event.Brocast(InternalEvt.on_guide_notice_event,EnumDefine.NoticeGuideEvent.RoleCenterClose)
end

--界面销毁
function M:OnDestroy()
end

function M:OnClickClose()
    self:Close()
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    self.uiElemsBinder.unGet.text = i18NStr.CHARACTER_TEXT_NOTOWNED
end

return M
