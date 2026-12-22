--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2026/8/24 16:25:47
    Comment     : 
]]
local UIViewBase   = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.clubModel            = GameModules.ModelMgr:GetModel(EModelType.ClubModel)
    self.redDotModel          = GameModules.ModelMgr:GetModel(EModelType.RedDotModel)
    self.attrEles = {}
    for k, go in pairs(uiElemsBinder.attrs or {}) do
        local ele = CommonHelper.GetUIElemBinder(go)
        table.insert(self.attrEles,ele)
    end
end

function M:OnShow(club_data)
    local uiElemsBinder = self.uiElemsBinder
    self.clubModel:clubMyInfo(false)
    self:RefreshBase(club_data)
    uiElemsBinder.animator:Update(0)
    SoundManager.Play(EnumDefine.SoundName.Reward, SoundType.UIBg, false)
end

function M:RefreshBase(club_data)

    local uiElemsBinder = self.uiElemsBinder
    local levelInfo = club_data.levelInfo
    if levelInfo == nil then
        self:OnClickClose()
        return
    end

    uiElemsBinder.oldLevel.text = levelInfo.beforeLevel
    uiElemsBinder.newLevel.text = levelInfo.level
    local set_list = {}
    if levelInfo.shopUnlocked then
        -- self.attrEles[1].go:SetActive(true)
        table.insert(set_list,self.attrEles[1])
    end

    if levelInfo.badgeUnlock then
        -- self.attrEles[2].go:SetActive(true)
        table.insert(set_list,self.attrEles[2])
    end

    if levelInfo.beforeVicePresidentNum ~= levelInfo.vicePresidentNum then
        -- self.attrEles[3].go:SetActive(true)
        self.attrEles[3].oldVal.text = levelInfo.beforeVicePresidentNum
        self.attrEles[3].newVal.text = levelInfo.vicePresidentNum
        table.insert(set_list,self.attrEles[3])
    end

    if levelInfo.beforeAdminNum ~= levelInfo.adminNum then
        -- self.attrEles[4].go:SetActive(true)
        self.attrEles[4].oldVal.text = levelInfo.beforeAdminNum
        self.attrEles[4].newVal.text = levelInfo.adminNum
        table.insert(set_list,self.attrEles[4])
    end

    if levelInfo.beforeMemberNum ~= levelInfo.memberNum then
        -- self.attrEles[5].go:SetActive(true)
        self.attrEles[5].oldVal.text = levelInfo.beforeMemberNum
        self.attrEles[5].newVal.text = levelInfo.memberNum
        table.insert(set_list,self.attrEles[5])
    end

    for k,ele in ipairs(set_list or {}) do
        ele.go:SetActive(true)
        if ele.root then
            ele.root:Update(-(2.4 + k * 0.2))
        end

        if k % 2 == 0 then
            ele.bg:SetActive(false)
        else
            ele.bg:SetActive(true)
        end
    end
end

function M:OnRefresh(club_data)
    self:RefreshBase(club_data)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end


function M:OnClose()

end

--界面销毁
function M:OnDestroy()
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end


function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder,self.uiResLoaderCmptCache)
    self.attrEles[1].name.text = i18NStr.Club_Level_Up_1
    self.attrEles[2].name.text = i18NStr.Club_Level_Up_2
    self.attrEles[3].name.text = i18NStr.Club_Level_Up_3
    self.attrEles[4].name.text = i18NStr.Club_Level_Up_4
    self.attrEles[5].name.text = i18NStr.Club_Level_Up_5
end

return M

