local UIToggleComp = require "UIView/Common/UIToggleComp"
local MultiToggleComp = require "UIView.Common.MultiToggleComp"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

local toggle_colors = {
    [1] = Color.New(1 ,1,1),
    [2] = Color.New(52 / 255,115 / 255,159 / 255),
}

function M:ctor()
end

function M:OnInit(viewGo)
    ---@type PlayerModel
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    local uiElemsBinder = self.uiElemsBinder

    local dongfengToggleValue,banzhuangToggleValue = self.playerModel:GetDongFengToggle()
    local xinxingToggleValue,xiayueToggleValue,yangyanToggleValue,yinheToggleValue = self.playerModel:GetChangCiToggle()
    local toggleAllValue,toggle100Value,toggle500Value = self.playerModel:GetDuiJuToggle()

    self.dongfengToggle = UIToggleComp.new(uiElemsBinder.dongfengList[1], dongfengToggleValue, toggle_colors,function(is_select)
        self:OnDongFengToggleChange(1,is_select)
    end,self)
    self.banzhuangToggle = UIToggleComp.new(uiElemsBinder.dongfengList[2], banzhuangToggleValue, toggle_colors,function(is_select)
        self:OnDongFengToggleChange(2,is_select)
    end,self)
    self.dongfengToggleList = {self.dongfengToggle,self.banzhuangToggle}

    self.xinxingToggle = UIToggleComp.new(uiElemsBinder.changciList[1], xinxingToggleValue, toggle_colors,function(is_select)
        self:OnChangCiToggleChange(1,is_select)
    end,self)
    self.xiayueToggle = UIToggleComp.new(uiElemsBinder.changciList[2], xiayueToggleValue, toggle_colors,function(is_select)
        self:OnChangCiToggleChange(2,is_select)
    end,self)
    self.yangyanToggle = UIToggleComp.new(uiElemsBinder.changciList[3], yangyanToggleValue, toggle_colors,function(is_select)
        self:OnChangCiToggleChange(3,is_select)
    end,self)
    self.yinheToggle = UIToggleComp.new(uiElemsBinder.changciList[4], yinheToggleValue, toggle_colors,function(is_select)
        self:OnChangCiToggleChange(4,is_select)
    end,self)
    self.changciToggleList = {self.xinxingToggle,self.xiayueToggle,self.yangyanToggle,self.yinheToggle}

    self.toggle100 = UIToggleComp.new(uiElemsBinder.duijuList[1], toggle100Value, toggle_colors,function(is_select)
        self:OnDuJuToggleChange(1,is_select)
    end,self)
    self.toggle500 = UIToggleComp.new(uiElemsBinder.duijuList[2], toggle500Value, toggle_colors,function(is_select)
        self:OnDuJuToggleChange(2,is_select)
    end,self)
    self.toggleAll = UIToggleComp.new(uiElemsBinder.duijuList[3], toggleAllValue, toggle_colors,function(is_select)
        self:OnDuJuToggleChange(3,is_select)
    end,self)
    self.toggleList = {self.toggle100,self.toggle500,self.toggleAll}
end

function M:OnDongFengToggleChange(index,isSelect)
    if isSelect then
        return
    end
    local isHaveOpen = false
    for i,toggle in pairs(self.dongfengToggleList) do
        if toggle:IsSelect() then
            isHaveOpen = true
        end
    end
    if not isHaveOpen then
        self.dongfengToggleList[index]:SetSelect(true)
    end
    self:UpdateView()
end

function M:OnChangCiToggleChange(index,isSelect)
    if isSelect then
        return
    end
    local isHaveOpen = false
    for i,toggle in pairs(self.changciToggleList) do
        if toggle:IsSelect() then
            isHaveOpen = true
        end
    end
    if not isHaveOpen then
        self.changciToggleList[index]:SetSelect(true)
    end
    self:UpdateView()
end

function M:OnDuJuToggleChange(index,isSelect)
    if isSelect then
        for i,toggle in pairs(self.toggleList) do
            toggle:SetSelect(false)
        end
        self.toggleList[index]:SetSelect(true)
        return
    else
        local isHaveOpen = false
        for i,toggle in pairs(self.toggleList) do
            if toggle:IsSelect() then
                isHaveOpen = true
            end
        end
        if not isHaveOpen then
            self.toggleList[index]:SetSelect(true)
        end
    end
    self:UpdateView()
end

function M:OnShow(openParam)
    --self.timerTable = TimerTable.new()
    self.openParam = openParam
    self.uiElemsBinder.showRoot:SetActive(false)
    self:UpdateView()
end

function M:UpdateView()
    self.playerModel:userDetailStatsV2Info(self.openParam.userID,self.openParam.gameplay,self.openParam.playerCount)
end

--订阅事件
function M:OnInitEvent()
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
    Event.AddSelfListener(self, NetEvt.userDetailStatsV2Info, self.OnUserDetailStatsV2Info)

    UITools.AddSelfButtonClick(self, self.uiElemsBinder.okbtn, self.OnClickOkBtn)
    UITools.AddSelfButtonClick(self, self.uiElemsBinder.closeBtn, self.OnClickClose)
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

function M:OnClickOkBtn()
    csharp.CryptoPrefs.SetInt(InternalEvt.dongfengToggle, self.dongfengToggleList[1]:IsSelect() and 1 or 0)
    csharp.CryptoPrefs.SetInt(InternalEvt.banzhuangToggle, self.dongfengToggleList[2]:IsSelect() and 1 or 0)

    csharp.CryptoPrefs.SetInt(InternalEvt.xinxingToggle, self.changciToggleList[1]:IsSelect() and 1 or 0)
    csharp.CryptoPrefs.SetInt(InternalEvt.xiayueToggle, self.changciToggleList[2]:IsSelect() and 1 or 0)
    csharp.CryptoPrefs.SetInt(InternalEvt.yangyanToggle, self.changciToggleList[3]:IsSelect() and 1 or 0)
    csharp.CryptoPrefs.SetInt(InternalEvt.yinheToggle, self.changciToggleList[4]:IsSelect() and 1 or 0)

    csharp.CryptoPrefs.SetInt(InternalEvt.toggle100, self.toggleList[1]:IsSelect() and 1 or 0)
    csharp.CryptoPrefs.SetInt(InternalEvt.toggle500, self.toggleList[2]:IsSelect() and 1 or 0)
    csharp.CryptoPrefs.SetInt(InternalEvt.toggleAll, self.toggleList[3]:IsSelect() and 1 or 0)

    Event.Brocast(NetEvt.refershPersonalData)
    self:OnClickClose()
end

---主要是为了更新场次toggle的显示
function M:OnUserDetailStatsV2Info(roomCount)
    self.uiElemsBinder.showRoot:SetActive(true)
    if roomCount > 500 then
        self.uiElemsBinder.duijuList[1]:SetActive(true)
        self.uiElemsBinder.duijuList[2]:SetActive(true)
        self.uiElemsBinder.duijuList[3]:SetActive(true)
    elseif roomCount > 100 then
        self.uiElemsBinder.duijuList[1]:SetActive(true)
        self.uiElemsBinder.duijuList[2]:SetActive(false)
        self.uiElemsBinder.duijuList[3]:SetActive(true)
        if self.toggleList[2]:IsSelect() then
            self.toggleList[2]:SetSelect(false)
            self.toggleList[3]:SetSelect(true)
        end
    else
        self.uiElemsBinder.duijuList[1]:SetActive(false)
        self.uiElemsBinder.duijuList[2]:SetActive(false)
        self.uiElemsBinder.duijuList[3]:SetActive(true)
        self.toggleList[1]:SetSelect(false)
        self.toggleList[2]:SetSelect(false)
        self.toggleList[3]:SetSelect(true)
    end
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M
