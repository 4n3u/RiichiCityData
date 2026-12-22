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
local M = class(UIViewBase)
local cache_vec3 = Vector3.New(0, 0, 0)
local json = require "cjson"

local RoleSubViewType = EnumDefine.RoleSubViewType
local UNKNOWN_ROLE_ID = EnumDefine.UnknowID.RoleID

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    local uiElemsBinder = self.uiElemsBinder
    self.tab_toggle = MultiToggleComp.new(uiElemsBinder.tab_list, 1, nil, self.OnTabChange, self)

end

function M:OnClickDisableTab(idx)
    CommonHelper.ShowTips(i18NStr.CHARACTER_PROFILE_VOICE_UNLOCK_COMINGSOON)
end

function M:OnInitChildView()
    local uiElemsBinder = self.uiElemsBinder
    self.roleDesView = self:CreateChildView(nil, UISubViewDef.RoleDes, uiElemsBinder.roleDesRoot)
    self.roleSoundView = self:CreateChildView(nil, UISubViewDef.RoleSound, uiElemsBinder.soundRoot)
    self.recordView = self:CreateChildView(nil, UISubViewDef.Record, uiElemsBinder.recordRoot)
    self.roleSoundView:SetPlaySoundFun(function(roleID,skin_id,model, sound_id, on_play_end)
        return self:OnPlayRoleSound(roleID,skin_id,model, sound_id, on_play_end,true)
    end)
end

function M:OnShow(role_info,preivew_skin,select_role_id,select_sub_view, sub_view_params,select_model)
    self.timerTable = TimerTable.new()
    local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    ---@type PlayerModel
    self.playerModel = playerModel
    local role_data = self.playerModel:GetRoleInfo();
    if role_data ~= nil then
        self.role_list = role_data.roleList;
    end
    self.cur_role_idx = 1;
    if role_info == nil and select_role_id == nil then
        local useRoleId = self.playerModel:GetCurRoleID()
        role_info = self.playerModel:GetRoleInfoById(useRoleId)
    elseif select_role_id ~= nil then
        role_info = self.playerModel:GetRoleInfoById(select_role_id)
    end
    self.select_role_id = select_role_id
    self.preivew_skin = preivew_skin
    self.sub_view_params = sub_view_params
    self.select_sub_view = select_sub_view
    self.role_info = role_info
    self.tab_datas = {};
    self.uiElemsBinder.roleImg.gameObject:SetActive(false)
    --当前选中的形态
    self.cur_select_model = playerModel:GetUseModel()
    if select_model ~= nil then
        self.cur_select_model = select_model
    end
    if self.preivew_skin == nil then
        self.preivew_skin = 0
    end

    self:CheckRecordTabRed()
    self:CheckRoleIdx()
    self:CheckLeftAndRightArrow()
    --默认显示简介界面
    if select_sub_view ~= nil then
        self.cur_sub_view_t = select_sub_view
    else
        self.cur_sub_view_t = RoleSubViewType.RoleDes
    end
    self.tab_toggle:SetSelect(self.cur_sub_view_t)

    --默认使用的皮肤
    if select_role_id == nil then
        self.use_skin_id = playerModel:GetUseSkinID()
    end
    if self.role_info == nil then
        playerModel:getRoleInfo(select_role_id)
    else
        self:UpdateRoleInfo()
        self:OnTabChange(self.cur_sub_view_t,false)
    end
    GameModules.ModelMgr:GetModel(EModelType.Task):viewAction(EnumDefine.TaskAction.RoleIntroduce)
    GameModules.ModelMgr:GetModel(EModelType.Task):viewAction(EnumDefine.TaskAction.ViewRoleArchive)
    self.uiElemsBinder.changeNameBtn:SetActive(role_info.isOwn)
    CommonHelper.SetTaskViewAction(EnumDefine.TaskAction.ViewRoleArchive)
    CommonHelper.GameFlowLog("aciton_info_display")
    local roleID = self.role_info.roleID or self.select_role_id
    if roleID then
        self.playerModel:getRoleVoiceModel(roleID)
    end
end

function M:GetSelectModel()

    return self.cur_select_model
end

function M:OnRefresh(select_role_id, select_sub_view, sub_view_params,preivew_skin)
    -- for _, role_info in ipairs(self.req_role_info.roleList) do
    --     if role_info.roleID == select_role_id then
    --         self.select_role_head_idx = _
    --         self.select_role_id = nil
    --         break
    --     end
    -- end
    -- if self.select_role_head_idx ~= nil then
    --     self.role_list_view:ReloadDatas()
    --     self:UpdateRoleInfo()
    --     self.role_list_view:ScrollTo(self.select_role_head_idx)
    -- end
    
    -- if select_sub_view ~= nil then
    --     self:ChangeToSubView(select_sub_view, sub_view_params,preivew_skin)
    -- end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.backHall, self.OnBackHall)
    UITools.AddSelfClickHandle(self, uiElemsBinder.lockBtn, self.OnGotoUnlock)
    UITools.AddSelfClickHandle(self, uiElemsBinder.rightArrow, self.OnClickRight)
    UITools.AddSelfClickHandle(self, uiElemsBinder.leftArrow, self.OnClickLeft)
    UITools.AddSelfClickHandle(self,uiElemsBinder.switchModelBtn,self.OnClickSwitchModel)
    UITools.AddSelfClickHandle(self, uiElemsBinder.goToCollect, self.OnGotoUnlock)
    UITools.AddSelfClickHandle(self, uiElemsBinder.changeNameBtn, self.OnClickChangeNameBtn)
    UITools.AddSelfOnDrag(self, self.uiElemsBinder.roleImg.gameObject, self.OnDrag,self.OnBeginDrag,self.OnEndDrag)
    UITools.AddSelfClickHandle(self, uiElemsBinder.chargingBtn, self.OnChargingBtnClick)
    UITools.AddSelfClickHandle(self, uiElemsBinder.skinBtn, self.OnSkinBtnClick)

    Event.AddSelfListener(self, NetEvt.getRoleInfo, self.OnGetRoleInfo)
    --Event.AddSelfListener(self, InternalEvt.nurturanceRedUpdate, self.CheckRecordTabRed)
    Event.AddSelfListener(self, InternalEvt.updateRoleName, self.UpdateRoleName)
end

function M:UpdateRoleName(roleID,remark)
    self.role_info.remark = remark
    self.uiElemsBinder.roleName.text = remark
    self.uiElemsBinder.roleNameRT.text = remark
end

function M:OnChargingBtnClick(skinID)
    UIHelper.ShowView(UIViewDef.RoleCharging, self.role_info.roleID,skinID)
    self:Close()
    --[[if UIHelper.IsViewShow(UIViewDef.Role) then
        local mainRoleView = UIHelper.FindView(UIViewDef.Role)
        mainRoleView:OnRoleGrowBtn(self.role_info.roleID)
        self:Close()
    else
        --额外改变
        self.cur_tab_idx = 1
        csharp.PlayerPrefs.SetInt("play_select_tab_idx", 1)
        UIHelper.ShowView(UIViewDef.Role,self.role_info.roleID)
        local mainRoleView = UIHelper.FindView(UIViewDef.Role)
        mainRoleView:OnRoleGrowBtn(self.role_info.roleID)
        self:Close()
    end]]
end

function M:OnSkinBtnClick()
    UIHelper.ShowView(UIViewDef.RoleSkin, self.role_info.recentSkinId,self.role_info.roleID,self.role_info.model)
    self:Close()
    --[[if UIHelper.IsViewShow(UIViewDef.Role) then
        local mainRoleView = UIHelper.FindView(UIViewDef.Role)
        mainRoleView:OnChangeSkinBtn(self.role_info.roleID)
        self:Close()
    else
        --额外改变
        self.cur_tab_idx = 1
        csharp.PlayerPrefs.SetInt("play_select_tab_idx", 1)
        UIHelper.ShowView(UIViewDef.Role,self.role_info.roleID)
        local mainRoleView = UIHelper.FindView(UIViewDef.Role)
        mainRoleView:OnChangeSkinBtn(self.role_info.roleID)
        self:Close()
    end]]
end

function M:OnBeginDrag( eventData )
    
end

function M:OnDrag(eventData )
    -- body
end

function M:OnEndDrag(eventData )
    if self.role_info and self.role_info.isHide then
        return
    end
    if eventData.position.x > eventData.pressPosition.x then--右
        self:OnClickLeft();
    else
        self:OnClickRight();
    end
end


--检测左右箭头
function M:CheckLeftAndRightArrow( ... )
    if self.role_list ~= nil then
        self.uiElemsBinder.rightArrow:SetActive(false);
        self.uiElemsBinder.leftArrow:SetActive(false);
        if self.role_info and self.role_info.isHide then
            return
        end
        if self.cur_role_idx > 1 then
            self.uiElemsBinder.leftArrow:SetActive(true);
        end
        if self.cur_role_idx < #self.role_list then
            self.uiElemsBinder.rightArrow:SetActive(true);
        end 
    end
end

--[[function M:CheckRecordTabIsDisable()
    local role_cfg = Configuration.role_config[self.role_info.roleID]
    if role_cfg == nil then
        logError("role_cfg is nil role_info %s", TableUtil.ToString(self.role_info))
        return
    end
    local isDisable = role_cfg.isOpenArchives == 0
    if isDisable then
        self.tab_toggle:DisableItem(3)
        self.tab_toggle.on_click_disable = self.OnClickDisableTab
        self.uiElemsBinder.tab3SelectImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("RoleNewInfo", "chess_material_btn_ash")
        self.uiElemsBinder.tab3NoramlImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("RoleNewInfo", "chess_material_btn_ash")
    end
    self:CheckRecordTabRed()
end]]

function M:CheckRecordTabRed()
--[[
    local isHaveRoleRecordRed = self.playerModel:IsHaveRoleRecordRed(self.role_info.roleID)
    self.uiElemsBinder.recordRed:SetActive(isHaveRoleRecordRed)
]]

    local redPath = CommonHelper.GetRedFullName({RedEnumDefine.RedName.HallRoleEnter,self.role_info.roleID,RedEnumDefine.RedName.RoleInfo,RedEnumDefine.RedName.RoleInfoRecord})
    self:RegisterRed(redPath,self.uiElemsBinder.recordRed)
end

function M:CheckRoleIdx( ... )
    if self.role_list ~= nil then
        for k,v in pairs(self.role_list) do
            if self.role_info == nil then
                if self.select_role_id ~= nil then
                    self.role_info = v;
                end
            end
            if self.select_role_id == v.roleID or (self.role_info ~= nil and self.role_info.roleID == v.roleID) then
                self.cur_role_idx = k;
            end
        end
        if self.role_info == nil and self.select_role_id == nil then
            self.role_info = self.role_list[1];
            self.select_role_id = self.role_info.roleID;
            self.cur_role_idx = 1;
        end
    end
end


function M:OnClickRight( ... )
    if self.role_list ~= nil then
        local idx = self.cur_role_idx + 1;
        if idx <= #self.role_list then
            self.cur_role_idx = idx
        end
        self.select_skin_data = nil
        self.role_info = self.role_list[self.cur_role_idx]
        print(json.encode(self.role_info))
        self.cur_select_skin = self.role_info.recentSkinId
        self.cur_select_model = self.role_info.model
        self:UpdateRoleInfo();
        self:OnTabChange(self.cur_tab_idx,false)
        self:CheckLeftAndRightArrow();
        self:CheckRecordTabRed()
    end
end

function M:OnClickLeft( ... )
    if self.role_list ~= nil then
        local idx = self.cur_role_idx - 1;
        if idx >= 1 then
            self.cur_role_idx = idx
        end
        self.select_skin_data = nil
        self.role_info = self.role_list[self.cur_role_idx]
        self.cur_select_skin = self.role_info.recentSkinId
        self.cur_select_model = self.role_info.model
        self:UpdateRoleInfo();
        self:OnTabChange(self.cur_tab_idx,false)
        self:CheckLeftAndRightArrow()
        self:CheckRecordTabRed()
        log("XXX----X11111")
    end
end

function M:OnClickChangeNameBtn()
    UIHelper.ShowView(UIViewDef.RoleNewChangeName,self.role_info.roleID, self.cur_select_skin,self.role_info.model)
end

--去解锁
function M:OnGotoUnlock( ... )
    if self.role_info ~= nil then
        if self.role_info.source == EnumDefine.RoleSource.Draw or self.role_info.isCanGet then
            CommonHelper.GameFlowLog("character_no_character_go_btn",self.role_info.roleID)
            ---@type ShopModel
            local shopModel = GameModules.ModelMgr:GetModel(EModelType.Shop)
            shopModel:JumpToHaveRolePool(self.role_info.roleID)
        end
    end
end

function M:OnBackHall( ... )
    UIHelper.HideView(UIViewDef.Role)
    self:Close()
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    self.playerModel:getRoleInfo(0)
    self.cur_sub_view_t = nil
    self.cur_select_skin = nil
    self.cur_select_model = nil
    self.preivew_skin = nil
    self.select_role_head_idx = nil
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    self.use_skin_id = nil
    Event.Brocast(InternalEvt.Play_Role_Anim)
    SoundManager.StopAudioByType(SoundType.PreVoice)
end

--界面销毁
function M:OnDestroy()
end

function M:OnClickClose()
    self:Close()
end

function M:OnClickGetRole()
    if self.select_role_head_idx == nil then
        --logError("OnClickGetRole select_role_head_idx nil")
        return
    end
    local role_info = self.req_role_info.roleList[self.select_role_head_idx]
    --todo:根据来源跳转至 抽卡、活动
    if role_info.source == EnumDefine.RoleSource.Draw or role_info.source == EnumDefine.RoleSource.LimitDraw then
        UIHelper.ShowView(UIViewDef.Draw)
    elseif role_info.source == EnumDefine.RoleSource.Buy then
        UIHelper.ShowView(UIViewDef.Shop)
    elseif role_info.source == EnumDefine.RoleSource.Activity then
        UIHelper.ShowView(UIViewDef.Activity)
    end
end

function M:OnChangeRoleBtn()

    if self.select_role_head_idx == nil then
        return
    end
    local role_info = self.req_role_info.roleList[self.select_role_head_idx]
    if not role_info.isOwn then
        return
    end

    local curRoleID = self.playerModel:GetCurRoleID()
    local curSkinID = self.playerModel:GetUseSkinID()

    if role_info.roleID == curRoleID and curSkinID == self.cur_select_skin then
        return
    end
    
    --判断皮肤是否拥有
    if not self.playerModel:IsOwnSkin(role_info.roleID, self.cur_select_skin) and self.cur_select_skin ~= 0 then
        return
    end

    local model = self.cur_select_model
    if self.cur_select_skin == 1001202 or self.cur_select_skin == 1001203 then
        model = EnumDefine.RoleModel.Normal
    end

    if role_info.roleID == 10012 and role_info.exp < role_info.maxExp then
        model = EnumDefine.RoleModel.Normal
    end
    self.playerModel:updateRoleInfo(role_info.roleID, self.cur_select_skin,model)
end

function M:OnClickLiHui()
    local select_role_info = self:GetSelectRoleInfo()
    local model = self.cur_select_model
    if self.cur_select_skin == 1001202 or self.cur_select_skin == 1001203 then
        model = EnumDefine.RoleModel.Normal
    end

    UIHelper.ShowView(UIViewDef.ShowRole, select_role_info.roleID, self.cur_select_skin or 0,model,select_role_info.remark)
end


function M:OnClickTip()

    local role_id =  self:GetSelectRoleInfo().roleID
    UIHelper.ShowView(UIViewDef.RoleFavorite,role_id)
end

function M:OnClickSwitchModel()
    if self.role_info == nil then
        return
    end
    local role_info = self.role_info
    local has_skin = true
    --判断皮肤是否拥有
    if not self.playerModel:IsOwnSkin(role_info.roleID, self.cur_select_skin) and self.cur_select_skin ~= 0 then
        has_skin = false
    end

    local is_use_role = self.playerModel:GetCurRoleID() == role_info.roleID 
    local is_use_skin = self.playerModel:GetUseSkinID() == self.cur_select_skin
    --改变立绘形态
    self.cur_select_model = self.cur_select_model == EnumDefine.RoleModel.Normal and EnumDefine.RoleModel.Black or EnumDefine.RoleModel.Normal
    local model = self.cur_select_model
    if self.cur_select_skin == 1001202 or self.cur_select_skin == 1001203 then
        model = EnumDefine.RoleModel.Normal
    end
    self.uiElemsBinder.chatMsgRoot:SetActive(false)
    UIHelper.LoadRoleImg(role_info.roleID, self.cur_select_skin,model, self.uiResLoaderCmptCache, self.uiElemsBinder.roleImg, EnumDefine.ShowRolePanel.Role)
    self:UpdateBloodSuckerInfo(role_info)
    Event.Brocast(InternalEvt.sysn_role_model,model)
end

function M:OnClickProgressNode()
    local uiElemsBinder = self.uiElemsBinder
    UIHelper.ShowView(UIViewDef.LeftDirectTips, i18NStr.ROLE_MODEL_CHANGE_TIP, self.uiElemsBinder.progressNode.transform.position-Vector3(0.05,0,0))

end    -- uiElemsBinder.tipNode:SetActive(true)

function M:OnClickTipMask()
    local uiElemsBinder = self.uiElemsBinder
    -- uiElemsBinder.tipNode:SetActive(false)
end

function M:OnTabChange(idx,isClick)
    local uiElemsBinder = self.uiElemsBinder
    self.cur_tab_idx = idx
    if idx == 1 then
        uiElemsBinder.roleDesRoot:SetActive(true)
        uiElemsBinder.soundRoot:SetActive(false)
        uiElemsBinder.recordRoot:SetActive(false)
        self.roleDesView:Show(self.role_info,self.sub_view_params,self.preivew_skin)
        if isClick ~= false then
            self.uiElemsBinder.roleDesRootAnimator.enabled = true
            self.uiElemsBinder.roleDesRootAnimator:Play("listing_common",0,0)
        end
    elseif idx == 2 then
        uiElemsBinder.roleDesRoot:SetActive(false)
        uiElemsBinder.soundRoot:SetActive(true)
        uiElemsBinder.recordRoot:SetActive(false)
       self.roleSoundView:Show(self.role_info)
    elseif idx == 3 then
        uiElemsBinder.roleDesRoot:SetActive(false)
        uiElemsBinder.soundRoot:SetActive(false)
        uiElemsBinder.recordRoot:SetActive(true)
        self.recordView:Show(self.role_info)
    end
end

function M:ChangeToSubView(sub_view_t, sub_view_params,preivew_skin,from_show)
    if self.cur_sub_view_t ~= nil then
        if self.cur_sub_view_t == RoleSubViewType.RoleAwake or self.cur_sub_view_t  == RoleSubViewType.RoleCharging then
            self.ChildViewList[self.cur_sub_view_t]:Close()
        else
            self.ChildViewList[self.cur_sub_view_t].ViewGo:SetActive(false)
        end
        --跳转修改
        if self.cur_sub_view_t == RoleSubViewType.RoleCharging and from_show == true then
            local role_info = self:GetSelectRoleInfo()
            if role_info and role_info.cultivateStatus == EnumDefine.CultivateStatus.AbleAwaken then
                sub_view_t = RoleSubViewType.RoleAwake
            elseif role_info and role_info.cultivateStatus ~= EnumDefine.CultivateStatus.AbleCultivate then
                sub_view_t = RoleSubViewType.RoleDes
            end
        end
        if self.cur_sub_view_t == RoleSubViewType.RoleAwake and from_show == true then
            local role_info = self:GetSelectRoleInfo()
            if role_info and role_info.cultivateStatus == EnumDefine.CultivateStatus.FinishedAwaken then
                sub_view_t = RoleSubViewType.RoleDes
             elseif role_info.cultivateStatus == EnumDefine.CultivateStatus.AbleCultivate then
                sub_view_t = RoleSubViewType.RoleCharging
            end
        end
    end

    self.cur_sub_view_t = sub_view_t
    self.ChildViewList[sub_view_t].ViewGo:SetActive(true)
    self.ChildViewList[sub_view_t]:Show(self:GetSelectRoleInfo(), sub_view_params,preivew_skin)
end


function M:OnClickRoleDesHeadBg()
    --切换到角色皮肤界面
    self:ChangeToSubView(RoleSubViewType.RoleSkin)
end

function M:OnClickSkinCloseBtn()
    self:ChangeToSubView(RoleSubViewType.RoleDes)
end

function M:OnClickChargingCloseBtn()
    self:ChangeToSubView(RoleSubViewType.RoleDes)
end

function M:OnClickAwakeCloseBtn()
    self:ChangeToSubView(RoleSubViewType.RoleDes)
end

function M:GetSelectRoleInfo()
    if self.select_role_head_idx == nil then
        return
    end
    return self.req_role_info.roleList[self.select_role_head_idx]
end

function M:OnClickRoleHead(go, item_info)
    if self.select_role_head_idx == item_info.data_idx then
        --查看是否解锁， 解锁了则直接使用此角色
        self:OnChangeRoleBtn()
        return
    end
    
    if self.select_role_head_idx ~= item_info.data_idx then
        self.uiElemsBinder.chatMsgRoot:SetActive(false)
    end

    self.select_role_head_idx = item_info.data_idx
    self.role_list_view:ReloadDatas()
    self:UpdateSelectRole()
end

function M:OnInitRoleHead(item_info)
    local elemsBinder = item_info.elemsBinder

    UITools.AddSelfClickHandle(self, item_info.itemGo, self.OnClickRoleHead, item_info)
end

function M:OnUpdateRoleHead(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    if self.select_role_head_idx ~= nil and self.select_role_head_idx == data_idx then
        elemsBinder.select:SetActive(true)
        elemsBinder.scaleRoot.localScale = cache_vec3:Set(1.2, 1.2, 1.2)
    else
        elemsBinder.select:SetActive(false)
        elemsBinder.scaleRoot.localScale = cache_vec3:Set(1, 1, 1)
    end
    if data.roleID == UNKNOWN_ROLE_ID then
        elemsBinder.unknow:SetActive(true)
        elemsBinder.use:SetActive(false)
        elemsBinder.lock_mask:SetActive(false)
    else
        elemsBinder.use:SetActive(data.roleID == self.playerModel:GetCurRoleID())
        elemsBinder.roleHead.sprite = UIHelper.LoadHeadSimple(data.roleID, 0,0, self.uiResLoaderCmptCache)
        elemsBinder.lock_mask:SetActive(not data.isOwn)
    end
end

function M:UpdateSelectRole()
    self.preivew_skin = nil
    self:UpdateRoleInfo()
    local role_info = self:GetSelectRoleInfo()
    if self.cur_sub_view_t ~= nil and role_info.roleID ~= UNKNOWN_ROLE_ID then
        self:ChangeToSubView(RoleSubViewType.RoleDes)
        --self.ChildViewList[self.cur_sub_view_t]:Show(self:GetSelectRoleInfo())
        if self.cur_tab_idx == 2 then
            self.roleSoundView:Show(self:GetSelectRoleInfo())
        end
    end
end

function M:UpdateRoleInfo()
    local uiElemsBinder = self.uiElemsBinder
    if self.role_info == nil then
        logError("UpdateSelectRole nil")
        return
    end

    local role_info = self.role_info
    self.uiElemsBinder.changeNameBtn:SetActive(role_info.isOwn)
    local role_cfg = Configuration.role_config[role_info.roleID]
    if role_cfg == nil then
        logError("role_cfg is nil role_info %s", TableUtil.ToString(role_info))
        return
    end
    if EnumDefine.RoleCampDesc[role_cfg.camp] ~= nil then
        uiElemsBinder.campDesc.text = role_info.roleID.."0"..role_cfg.camp..EnumDefine.RoleCampDesc[role_cfg.camp]
    end
    
    uiElemsBinder.unknowImg:SetActive(false)
    --只记录一次
    local curRoleID = self.playerModel:GetCurRoleID()
    local curSkinID = self.playerModel:GetUseSkinID()
    if self.preivew_skin  ~= nil then
        self.cur_select_skin = self.preivew_skin
    end       
    self.preivew_skin = nil
    local model = (self.cur_select_skin == 1001202 or self.cur_select_skin == 1001203) and 0 or self.cur_select_model
    UIHelper.LoadRoleImg(role_cfg.id, self.cur_select_skin,model, self.uiResLoaderCmptCache, uiElemsBinder.roleImg, EnumDefine.ShowRolePanel.Role)
    --引导隐藏
    local guideModel =  GameModules.ModelMgr:GetModel(EModelType.Guide)
    if guideModel:GetIsGuide() and guideModel:GetHideRole() then
        uiElemsBinder.roleImg.gameObject:SetActive(false)
    else
        uiElemsBinder.roleImg.gameObject:SetActive(true)
    end
    local realName = LuaUtil.ReplaceSpace(self.playerModel:GetRoleRealName(self.role_info))
    uiElemsBinder.roleName.text = realName
    uiElemsBinder.roleCV.text = string.format("CV: %s", i18NStr["role_cv_name_" .. role_cfg.id])

    uiElemsBinder.roleNameRT.text = realName
    uiElemsBinder.roleCVRT.text = string.format("CV: %s", i18NStr["role_cv_name_" .. role_cfg.id])

    uiElemsBinder.camp.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("RoleNew", "chess_logo_"..role_cfg.camp)
    uiElemsBinder.camp:SetNativeSize()

    if role_info.isOwn then
        uiElemsBinder.roleImg.color = Color.New(1, 1, 1)
        uiElemsBinder.lockBtn:SetActive(false)
    else
        uiElemsBinder.roleImg.color = Color.New(180/255, 180/255, 180/255)
        uiElemsBinder.lockBtn:SetActive(true)
        uiElemsBinder.getState.gameObject:SetActive(false)
        uiElemsBinder.goToCollect.gameObject:SetActive(false)
        -- --显示立即获取
        if role_info.source == EnumDefine.RoleSource.Draw or role_info.isCanGet then
            uiElemsBinder.goGet.text = i18NStr.CHARACTER_TIPS_BTN_OBTAINNOW--["role_source_" .. role_info.source].." >>"
            uiElemsBinder.goToCollect.gameObject:SetActive(true)
        else
            uiElemsBinder.getState.text = i18NStr["role_source_" .. role_info.source]
            uiElemsBinder.getState.gameObject:SetActive(true)
        end
    end
    --Blood 
    --刷新有形态的角色信息 
    self:UpdateBloodSuckerInfo(role_info)
end

function M:OnAwakenAble(roleID)
    local role_info = self:GetSelectRoleInfo()
    if roleID == role_info.roleID and self.cur_sub_view_t == RoleSubViewType.RoleCharging then
        self:ChangeToSubView(RoleSubViewType.RoleAwake)
    end
end

function M:OnPlayRoleSound(roleID,skin_id,model, sound_id, on_play_end,isPre)
    local uiElemsBinder = self.uiElemsBinder
    local soundType = isPre == true and SoundType.PreVoice or SoundType.RoleAuto
    SoundManager.StopAudioByType(SoundType.PreVoice)
    SoundManager.StopAudioByType(SoundType.RoleAuto)

    local len = SoundManager.PlayWithRole(roleID,skin_id,model, sound_id, soundType,isPre,nil,true)
    if len ~= nil then
        uiElemsBinder.chatMsgRoot:SetActive(true)
        local msg_content = i18NStr["sound_content_" .. sound_id]
        if msg_content == nil or roleID == EnumDefine.SpecialRole.LongGirl then
            --需要根据角色区分
            local str = CommonHelper.GetSoundContentName(roleID,skin_id,model,sound_id)
            msg_content = i18NStr[str]
        end
        if len < 2 then
            len = 2
        end
        uiElemsBinder.msgContent.text = msg_content
        if self.play_sound_timer ~= nil then
            self.play_sound_timer:Stop()
        end
        self.play_sound_timer = self.timerTable:Append(function()
            self.play_sound_timer = nil
            uiElemsBinder.chatMsgRoot:SetActive(false)
            if on_play_end ~= nil then
                on_play_end()
            end
        end, len, 1)
    end 

    return len
end

--[[
    charging_tab
]]
function M:UpdateChargingInfo(role_info)
    local chargingElemsBinder = self.chargingElemsBinder
    local charging_config = Configuration.charging_config
    local max_cfg = charging_config[#charging_config]
    local max_exp = max_cfg.exp

    local cultivateStatus = role_info.cultivateStatus
    if cultivateStatus == EnumDefine.CultivateStatus.AbleCultivate then
        chargingElemsBinder.yuChengBtn:SetActive(true)
        chargingElemsBinder.complete:SetActive(false)
        local cur_level, next_need_exp = self:UpdateChargingProgress(chargingElemsBinder.charging_list, role_info.FeelValue)
        chargingElemsBinder.chargingLevel.text = cur_level
        chargingElemsBinder.nextCharging.text = next_need_exp
        chargingElemsBinder.chargingTips.text = i18NStr.ROLE_CHARGING_TIPS
        chargingElemsBinder.chargingTips2.text = i18NStr.ROLE_CHARGING_TIPS2
        chargingElemsBinder.chargingEffect:SetActive(false)
        chargingElemsBinder.yuChengImg.sprite = LocalizationUtil.GetLanSprite("personal_btn_yucheng", EnumDefine.AtlasName.Role, self.uiResLoaderCmptCache)
        chargingElemsBinder.yuChengImg:SetNativeSize()
    elseif cultivateStatus == EnumDefine.CultivateStatus.AbleAwaken then
        chargingElemsBinder.yuChengBtn:SetActive(true)
        chargingElemsBinder.complete:SetActive(false)
        chargingElemsBinder.chargingLevel.text = ""
        chargingElemsBinder.nextCharging.text = ""
        chargingElemsBinder.chargingTips.text = i18NStr.ROLE_AWAKEN_ABLE_TIPS
        chargingElemsBinder.chargingTips2.text = ""
        self:UpdateChargingProgress(chargingElemsBinder.charging_list, max_exp)
        chargingElemsBinder.chargingEffect:SetActive(true)
        chargingElemsBinder.yuChengImg.sprite = LocalizationUtil.GetLanSprite("personal_btn_awaken", EnumDefine.AtlasName.Role, self.uiResLoaderCmptCache)
        chargingElemsBinder.yuChengImg:SetNativeSize()
    elseif cultivateStatus == EnumDefine.CultivateStatus.FinishedAwaken then
        chargingElemsBinder.yuChengBtn:SetActive(false)
        chargingElemsBinder.complete:SetActive(true)
        chargingElemsBinder.chargingLevel.text = ""
        chargingElemsBinder.nextCharging.text = ""
        chargingElemsBinder.chargingTips.text = i18NStr.ROLE_FINISH_AWAKE_TIPS
        chargingElemsBinder.chargingTips2.text = ""
        self:UpdateChargingProgress(chargingElemsBinder.charging_list, max_exp)
        chargingElemsBinder.chargingEffect:SetActive(false)
    else
        chargingElemsBinder.yuChengBtn:SetActive(true)
        chargingElemsBinder.complete:SetActive(false)
        chargingElemsBinder.chargingLevel.text = ""
        chargingElemsBinder.nextCharging.text = ""
        chargingElemsBinder.chargingTips.text = ""
        chargingElemsBinder.chargingTips2.text = ""
        chargingElemsBinder.chargingEffect:SetActive(false)
        self:UpdateChargingProgress(chargingElemsBinder.charging_list, 0)
        chargingElemsBinder.yuChengImg.sprite = LocalizationUtil.GetLanSprite("personal_btn_yucheng", EnumDefine.AtlasName.Role, self.uiResLoaderCmptCache)
        chargingElemsBinder.yuChengImg:SetNativeSize()
        --logWarn("unhandle cultivateStatus %s", cultivateStatus)
    end 
end

function M:UpdateChargingProgress(charging_list, FeelValue)
    local charging_config = Configuration.charging_config
    local cur_level = 0
    local next_need_exp = 0
    local split_progress = #charging_list / 1
    local left_v = FeelValue
    for _, img in ipairs(charging_list) do
        local cur_full_v = charging_config[_].exp
        if _ > 1 then
            cur_full_v = charging_config[_].exp - charging_config[_ - 1].exp
        end
        if left_v >= cur_full_v then
            img.fillAmount = 1
            cur_level = _
        else
            img.fillAmount = left_v / cur_full_v
            if next_need_exp == 0 then
                next_need_exp = cur_full_v - left_v
            end
        end
        left_v = left_v - cur_full_v
        if left_v <= 0 then
            left_v = 0
        end
    end
    return cur_level, next_need_exp
end

local role_config = Configuration.role_config
local function RoleSortFun(a, b)
    if a.isOwn ~= b.isOwn then
        if a.isOwn then
            return true
        else
            return false
        end
    else
        local a_cfg = role_config[a.roleID]
        local b_cfg = role_config[b.roleID]
        if a_cfg ~= nil and b_cfg ~= nil then
            return a_cfg.sort < b_cfg.sort
        else
            return a.roleID < b.roleID
        end
        --return a.roleID < b.roleID
    end
end

function M:OnGetRoleInfo(req_role_info, req_data)

    for k,v in pairs(req_role_info.roleList) do
        if v.roleID == req_data.roleID then
            self.role_info = v;
            break;
        end
    end
    self:UpdateRoleInfo();
    self:OnTabChange(self.cur_tab_idx)
    self:CheckRoleIdx();
    self:CheckLeftAndRightArrow();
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
    if self.cur_sub_view_t == RoleSubViewType.RoleSkin then
        self.roleSkinView:OnUpdateRoleInfo(data, req_data)
    end
  
    if role_info.roleID == req_data.roleID and (self.cur_select_skin ~= req_data.skinID or self.cur_select_model ~= req_data.model) then
        local uiElemsBinder = self.uiElemsBinder
        self.cur_select_skin = req_data.skinID
        self.cur_select_model = req_data.model
        UIHelper.LoadRoleImg(role_info.roleID, req_data.skinID,req_data.model, self.uiResLoaderCmptCache, uiElemsBinder.roleImg, EnumDefine.ShowRolePanel.Role)
    end

    if role_info.roleID  == self.playerModel:GetCurRoleID() then
        self.uiElemsBinder.changeRoleBtn:SetState(EnumDefine.ButtonState.Gray)
    else
        self.uiElemsBinder.changeRoleBtn:SetState(EnumDefine.ButtonState.Normal)
    end

    local role_info = self.req_role_info.roleList[self.select_role_head_idx]
    self:UpdateBloodSuckerInfo(role_info)
end

function M:OnUserAwaken(data, req_data)
    self:UpdateChargingInfo(self:GetSelectRoleInfo())
    --播放觉醒特效，跟抽卡一致
    local role_skin_config = Configuration.role_skin_config
    local skin_id = 0
    for _, skin_cfg_item in pairs(role_skin_config) do
        if skin_cfg_item.role_id == req_data.roleID and skin_cfg_item.source == EnumDefine.SkinSource.Awaken then
            skin_id = skin_cfg_item.skin_id
            break
        end
    end
    --最后一个参数，是否是觉醒
    --觉醒进入drawCard界面，展示返回按钮截图按钮，觉醒成功提示，并且不自动退出
    local model = self.cur_select_model
    if skin_id == 1001202 or skin_id == 1001203 then
        model =  EnumDefine.RoleModel.Normal
    end

    local role_info = self:GetSelectRoleInfo()
    if req_data.roleID == 10012 and model == EnumDefine.RoleModel.Black and role_info.exp < role_info.maxExp then
        model =  EnumDefine.RoleModel.Normal
    end

    UIHelper.ShowView(UIViewDef.RoleAwakeAnimator, req_data.roleID,req_data.remark, skin_id,model)
end

function M:OnGiveCultivateGift(data, req_data, pre_feel_value)
    local role_info = self:GetSelectRoleInfo()
    self:UpdateChargingInfo(role_info)
    --检测音效播放
    if pre_feel_value ~= nil then
        local charging_config = Configuration.charging_config
        local pre_level
        local cur_level
        for _, cfg_item in pairs(charging_config) do
            if cfg_item.exp <= pre_feel_value then
                pre_level = cfg_item.level
            end
            if cfg_item.exp <= data.feelValue then
                cur_level = cfg_item.level
            end
        end
        local is_play_sound = false
        local up_level_sound = false
        local sound_id
        local role_cfg_item = Configuration.role_config[req_data.roleID]
        --优先播放等级解锁音效
        if pre_level ~= cur_level and cur_level ~= nil then
            local cur_cfg_item = charging_config[cur_level]
            if cur_cfg_item.sound ~= nil and cur_cfg_item.sound ~= "" then
                sound_id = cur_cfg_item.sound
                is_play_sound = true
                up_level_sound = true
            end
        end
        if not is_play_sound then
            for _, unlike_id in ipairs(role_cfg_item.unlike_gift) do
                if req_data.itemID == unlike_id then
                    sound_id = 5007
                    is_play_sound = true
                    break
                end
            end
            for _, like_id in ipairs(role_cfg_item.like_gifts) do
                if req_data.itemID == like_id then
                    sound_id = 5009
                    is_play_sound = true
                    break
                end
            end
            if not is_play_sound then
                --普通礼物
                sound_id = 5008
            end
        end
        
        local skin_id  = self.playerModel:GetUseSkinID()
        local model = self.playerModel:GetUseModel()

        local play_sound_t = self:OnPlayRoleSound(req_data.roleID,skin_id,model, sound_id,nil)
        local calLv = pre_level or 0
        cur_level = cur_level or 0
    
        
        if cur_level - calLv >= 1 and cur_level > 1 then
            --等级提升音效后 在3s提示文字
            self.timerTable:Append(function()
                local tip_str = string.format(i18NStr.ROLE_CHARGEING_LEVEL_UP_TIPS, cur_level)
                CommonHelper.ShowTips(tip_str, 3)
            end, play_sound_t, 1)
        end
    end
end

function M:OnBuyProduct()
    --刷新下角色
    self.playerModel:getRoleInfo(0, true)
    local role_info = self:GetSelectRoleInfo()
    if self.cur_sub_view_t == RoleSubViewType.RoleSkin and role_info ~= nil then
        --请求下当前的角色
        self.playerModel:getSkinInfo(role_info.roleID)
    end 
end

function M:OnGuideCickEvent(event_type)

    if event_type == EnumDefine.GuideEvent.OpenCalt then
        
    elseif event_type == EnumDefine.GuideEvent.ShowRole then
        self.uiElemsBinder.roleImg.gameObject:SetActive(true)
    end
end

function M:OnUpdateCutout(vec3)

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
        elseif self.cur_select_skin == 1001202 then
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

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.unGet.text = i18NStr.CHARACTER_TEXT_NOTOWNED
    local tab_names = {i18NStr.CHARACTER_PROFILE_INTRODUCTION, i18NStr.CHARACTER_PROFILE_VOICE, i18NStr.CHARACTER_PROFILE_STORY}
    self.tab_toggle:UpdateName(tab_names)
end

return M
