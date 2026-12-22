--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2022/5/5 17:16:33
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local MultiToggleComp = require "UIView.Common.MultiToggleComp"

local M = class(UIViewBase)

local TabType = {
    CustomAvatar = 1,
    Avatar = 2,
    Title = 3,
}

local tab_clolors = {
    [1] = Color.New(54 / 255, 92 / 255, 134 / 255),
    [2] = Color.New(1, 1, 1),
    [3] = Color.New(234 / 255, 234 / 255, 234 / 255, 51 / 255),
}

function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.tabs = MultiToggleComp.new(uiElemsBinder.tabs, 1, tab_clolors, self.OnTabChange, self)
    self.cur_select_tab = nil
    self.avatarView = nil
    ---@type PlayerModel
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    ---@type HallDiyDesignModel
    self.hallDiyDesignModel = GameModules.ModelMgr:GetModel(EModelType.HallDiyDesignModel)
    ---@type RedTreeModel
    self.redTreeModel = GameModules.ModelMgr:GetModel(EModelType.RedTreeModel)
end

function M:OnShow(tab_type)
    local tab = tab_type or TabType.CustomAvatar
    self.tabs:SetSelect(tab)
    self:OnTabChange(tab)
    self:RefershRed()
    self.hallDiyDesignModel:userHomePage(nil,true)
end

function M:OnInitChildView()
    local uiElemsBinder = self.uiElemsBinder
    self.avatarView = self:CreateChildView(nil, UISubViewDef.AvatarFrameNode, uiElemsBinder.avatarNode)
    self.titleView = self:CreateChildView(nil, UISubViewDef.TitleNode, uiElemsBinder.titleNode)
    self.customAvatarView = self:CreateChildView(nil, UISubViewDef.CustomAvatarNode, uiElemsBinder.customAvatarNode)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.closeBtn,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.mask,self.OnClickClose)

    Event.AddSelfListener(self, InternalEvt.nurturanceRedUpdate, self.RefershRed)
end

function M:RefershRed()
    --[[self.uiElemsBinder.headRed:SetActive(self.playerModel:IsHaveHeadFrameRed())
    self.uiElemsBinder.titleRed:SetActive(self.playerModel:IsHaveTitleRed())
    self.uiElemsBinder.customHeadRed:SetActive(self.playerModel:IsHaveCustomAvatarRed())]]

    self:RegisterRed(RedEnumDefine.RedName.DesignFrame,self.uiElemsBinder.headRed)
    self:RegisterRed(RedEnumDefine.RedName.DesignHead,self.uiElemsBinder.customHeadRed)
    self:RegisterRed(RedEnumDefine.RedName.DesignTitle,self.uiElemsBinder.titleRed)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    self.cur_select_tab = nil
end

--界面销毁
function M:OnDestroy()
end

function M:OnClickClose()
    self:ClearTypeRed()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnTabChange(idx, pre_select_idx)
    self.uiElemsBinder.tabs[idx].transform:SetAsLastSibling()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.avatarNode:SetActive(idx == TabType.Avatar)
    uiElemsBinder.titleNode:SetActive(idx == TabType.Title)
    uiElemsBinder.customAvatarNode:SetActive(idx == TabType.CustomAvatar)
    self.avatarView.classfly_nav:OnClickEventMask()
    self.titleView.classfly_nav:OnClickEventMask()
    self.customAvatarView.classfly_nav:OnClickEventMask()
    if idx == TabType.Avatar then
        self.avatarView:Show()
    elseif idx == TabType.CustomAvatar then
        self.customAvatarView:Show()
    elseif idx == TabType.Title then
        self.titleView:Show()
    end
    self:ClearTypeRed()
    self.cur_select_tab = idx
end

function M:ClearTypeRed()
    if self.cur_select_tab then
        local clearType,redName
        if self.cur_select_tab == TabType.Avatar then
            clearType = RedEnumDefine.RedNodeType.HallRoleFarme
            redName = RedEnumDefine.RedName.DesignFrame
        elseif self.cur_select_tab == TabType.CustomAvatar then
            clearType = RedEnumDefine.RedNodeType.HallRoleHead
            redName = RedEnumDefine.RedName.DesignHead
        elseif self.cur_select_tab == TabType.Title then
            clearType = RedEnumDefine.RedNodeType.HallRoleTitle
            redName = RedEnumDefine.RedName.DesignTitle
        end
        local isActive = self.redTreeModel:IsRedNodeActice(redName)
        if isActive then
            self.redTreeModel:TryClearAllChildRedByType({clearType})
        end
    end
end

function M:UpdateLanguage()
    local names = {i18NStr.avatar_tab_0,i18NStr.avatar_frame_name,i18NStr.title_title_name}
    self.tabs:UpdateName(names)
    if LocalizationUtil.GetLanguage() == LanguageType.English then
        self.tabs:UpdateTxtStyle(Vector3.New(0, 0, -90), Vector2.New(200, 40))
    else
        self.tabs:UpdateTxtStyle(Vector3.New(0, 0, 0), Vector2.New(40, 200))
    end
end



return M
