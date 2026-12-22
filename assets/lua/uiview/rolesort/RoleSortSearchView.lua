--[[
    %@des
]]
local UIToggleComp = require "UIView/Common/UIToggleComp"
local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class RoleSortSearchViewBinder
---@field okBtn UnityEngine.GameObject
---@field resetBtn UnityEngine.GameObject
---@field mask UnityEngine.GameObject
---@field animator UnityEngine.Animator
---@field showRoot UnityEngine.GameObject
function M:OnBindVariable()
    ---@type RoleSortSearchViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

local toggle_colors = {
    [1] = Color.New(1 ,1,1),
    [2] = Color.New(52 / 255,115 / 255,159 / 255),
}

function M:OnInit(viewGo)
    ---@type PlayerModel
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    ---@type RoleSortModel
    self.roleSortModel = GameModules.ModelMgr:GetModel(EModelType.RoleSortModel)
    local uiElemsBinder = self.uiElemsBinder

    local changzhuToggleValue,xiandingToggleValue,nanToggleValue,nvToggleValue,campListValue = self:GetToggleValues()
    self.changzhuToggle = UIToggleComp.new(uiElemsBinder.changzhuList[1], changzhuToggleValue, toggle_colors,function(is_select)
        if self:CheckOnlySelect(is_select,self.changzhuToggle,self.xiandingToggle) then
            return
        end
        self:OnToggleSelect(is_select,self.changzhuToggle,PrefsKey.role_sort_changezhu)
    end,self)
    self.xiandingToggle = UIToggleComp.new(uiElemsBinder.changzhuList[2], xiandingToggleValue, toggle_colors,function(is_select)
        if self:CheckOnlySelect(is_select,self.xiandingToggle,self.changzhuToggle) then
            return
        end
        self:OnToggleSelect(is_select,self.xiandingToggle,PrefsKey.role_sort_xianding)
    end,self)

    self.nvToggle = UIToggleComp.new(uiElemsBinder.xingbieList[1], nvToggleValue, toggle_colors,function(is_select)
        if self:CheckOnlySelect(is_select,self.nvToggle,self.nanToggle) then
            return
        end
        self:OnToggleSelect(is_select,self.nvToggle,PrefsKey.role_sort_nv)
    end,self)
    self.nanToggle = UIToggleComp.new(uiElemsBinder.xingbieList[2], nanToggleValue, toggle_colors,function(is_select)
        if self:CheckOnlySelect(is_select,self.nanToggle,self.nvToggle) then
            return
        end
        self:OnToggleSelect(is_select,self.nanToggle,PrefsKey.role_sort_nan)
    end,self)

    self.campListToggle = {}
    for i=1,8 do
        self.campListToggle[i] = UIToggleComp.new(uiElemsBinder.zhenyingList[i], campListValue[i], toggle_colors,function(is_select)
            if self:CheckCampToggleSelectNum() then
                self.campListToggle[i]:SetSelect(not is_select)
                return
            end
            self:OnToggleSelect(is_select,self.campListToggle[i],PrefsKey["role_sort_camp"..i])
        end,self)
    end
end

function M:CheckOnlySelect(is_select,selfToogle,exraToogle)
    if not is_select and not exraToogle:IsSelect() then
        selfToogle:SetSelect(not is_select)
        return true
    end
end

function M:CheckCampToggleSelectNum()
    local selectNum = 0
    for i,toggle in pairs(self.campListToggle) do
        if toggle:IsSelect() then
            selectNum = selectNum + 1
        end
    end
    return selectNum <= 0
end

function M:SetRoleToggle(toggle,value)
    toggle:SetSelect(value == 1)
end


function M:OnToggleSelect(is_select,toggle,prefsKey)
    if not toggle or not prefsKey then
        return
    end
    toggle:SetSelect(is_select)
end

function M:OnShow(openParam)
    --self.timerTable = TimerTable.new()
    self.openParam = openParam
    --self.uiElemsBinder.showRoot:SetActive(false)
    self.uiElemsBinder.inputField.placeholder.text = i18NStr.CHARACTER_FILTER_TEXT1
    if self.openParam and self.openParam.inputStr and self.openParam.inputStr ~= "" then
        self.uiElemsBinder.inputField.text = self.openParam.inputStr
    else
        self.uiElemsBinder.inputField.text = ""
    end
end


function M:UpdateView()
    local changzhuToggleValue,xiandingToggleValue,nanToggleValue,nvToggleValue,campListValue = self:GetToggleValues()
    self.changzhuToggle:SetSelect(changzhuToggleValue)
    self.xiandingToggle:SetSelect(xiandingToggleValue)
    self.nanToggle:SetSelect(nanToggleValue)
    self.nvToggle:SetSelect(nvToggleValue)
    for i=1,8 do
        self.campListToggle[i]:SetSelect(campListValue[i])
    end
end

--订阅事件
function M:OnInitEvent()
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.okBtn, self.OnClickOkBtn)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.resetBtn, self.OnClickResetBtn)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.mask, self.OnClickClose)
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

function M:OnClickResetBtn()
    self:SetRoleToggle(self.changzhuToggle,1)
    self:SetRoleToggle(self.xiandingToggle,1)

    self:SetRoleToggle(self.nanToggle,1)
    self:SetRoleToggle(self.nvToggle,1)

    self:SetRoleToggle(self.campListToggle[1],1)
    self:SetRoleToggle(self.campListToggle[2],1)
    self:SetRoleToggle(self.campListToggle[3],1)
    self:SetRoleToggle(self.campListToggle[4],1)
    self:SetRoleToggle(self.campListToggle[5],1)
    self:SetRoleToggle(self.campListToggle[6],1)
    self:SetRoleToggle(self.campListToggle[7],1)
    self:SetRoleToggle(self.campListToggle[8],1)

    self.uiElemsBinder.inputField.text = ""
end

function M:OnClickOkBtn()
    csharp.CryptoPrefs.SetInt(PrefsKey.role_sort_changezhu, self.changzhuToggle:IsSelect() and 1 or 0)
    csharp.CryptoPrefs.SetInt(PrefsKey.role_sort_xianding, self.xiandingToggle:IsSelect() and 1 or 0)

    csharp.CryptoPrefs.SetInt(PrefsKey.role_sort_nan, self.nanToggle:IsSelect() and 1 or 0)
    csharp.CryptoPrefs.SetInt(PrefsKey.role_sort_nv, self.nvToggle:IsSelect() and 1 or 0)

    csharp.CryptoPrefs.SetInt(PrefsKey.role_sort_camp1, self.campListToggle[1]:IsSelect() and 1 or 0)
    csharp.CryptoPrefs.SetInt(PrefsKey.role_sort_camp2, self.campListToggle[2]:IsSelect() and 1 or 0)
    csharp.CryptoPrefs.SetInt(PrefsKey.role_sort_camp3, self.campListToggle[3]:IsSelect() and 1 or 0)
    csharp.CryptoPrefs.SetInt(PrefsKey.role_sort_camp4, self.campListToggle[4]:IsSelect() and 1 or 0)
    csharp.CryptoPrefs.SetInt(PrefsKey.role_sort_camp5, self.campListToggle[5]:IsSelect() and 1 or 0)
    csharp.CryptoPrefs.SetInt(PrefsKey.role_sort_camp6, self.campListToggle[6]:IsSelect() and 1 or 0)
    csharp.CryptoPrefs.SetInt(PrefsKey.role_sort_camp7, self.campListToggle[7]:IsSelect() and 1 or 0)
    csharp.CryptoPrefs.SetInt(PrefsKey.role_sort_camp8, self.campListToggle[8]:IsSelect() and 1 or 0)


    local changzhuToggleValue,xiandingToggleValue,nanToggleValue,nvToggleValue,campListValue = self:GetToggleValues()
    local searchData = {}
    searchData.changzhuToggleValue = changzhuToggleValue
    searchData.xiandingToggleValue = xiandingToggleValue
    searchData.nanToggleValue = nanToggleValue
    searchData.nvToggleValue = nvToggleValue
    searchData.campListValue = campListValue
    local inputStr = self.uiElemsBinder.inputField.text
    --去掉名字前後空格
    if inputStr ~= nil then
        inputStr = FormatUtil.Trim(inputStr)
    end
    if inputStr == nil then
        inputStr = ""
    end
    searchData.matchRoles = self.roleSortModel:MatchRoleNames(inputStr)

    --这里判定如果都是true，而且输入的查找也是空，那么直接判定位没有任何筛选
    local isNotFilter = false
    if inputStr == "" and searchData.changzhuToggleValue and searchData.xiandingToggleValue and searchData.nanToggleValue and searchData.nvToggleValue then
        local haveFalse = false
        for i,v in pairs(searchData.campListValue or {}) do
            if v == false then
                haveFalse = true
                break
            end
        end
        if not haveFalse then
            isNotFilter = true
        end
    end
    searchData.inputStr = inputStr
    if isNotFilter then
        searchData = nil
    end
    Event.Brocast(InternalEvt.show_role_search,searchData)
    CommonHelper.GameFlowLog("character_sort_filter_finish")
    self:OnClickClose()
end


function M:GetRoleToggle(prefsKey,defoutValue)
    defoutValue = defoutValue or 1
    local value = csharp.CryptoPrefs.GetInt(prefsKey, defoutValue)
    return value == 1
end

function M:GetToggleValues()
    local changzhuToggleValue = self:GetRoleToggle(PrefsKey.role_sort_changezhu,1)
    local xiandingToggleValue = self:GetRoleToggle(PrefsKey.role_sort_xianding,1)
    local nanToggleValue = self:GetRoleToggle(PrefsKey.role_sort_nan,1)
    local nvToggleValue = self:GetRoleToggle(PrefsKey.role_sort_nv,1)

    local campListValue = {}
    campListValue[1] = self:GetRoleToggle(PrefsKey.role_sort_camp1,1)
    campListValue[2] = self:GetRoleToggle(PrefsKey.role_sort_camp2,1)
    campListValue[3] = self:GetRoleToggle(PrefsKey.role_sort_camp3,1)
    campListValue[4] = self:GetRoleToggle(PrefsKey.role_sort_camp4,1)
    campListValue[5] = self:GetRoleToggle(PrefsKey.role_sort_camp5,1)
    campListValue[6] = self:GetRoleToggle(PrefsKey.role_sort_camp6,1)
    campListValue[7] = self:GetRoleToggle(PrefsKey.role_sort_camp7,1)
    campListValue[8] = self:GetRoleToggle(PrefsKey.role_sort_camp8,1)

    return changzhuToggleValue,xiandingToggleValue,nanToggleValue,nvToggleValue,campListValue
end


function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M
