--[[
    Copyright(c) HappyWoods
    Creator     : unknown
    Date        : 2023/7/31 12:06:03
    Comment: 
]]
local TimerTable = require "Common/TimerTable"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

local get_time_step = function(nTime)
    local d, h, m, s
    d = math.floor(nTime / 3600 / 24)
    nTime = nTime - 3600 * 24 * d
    h = math.floor(nTime / 3600)
    nTime = nTime - 3600 * h
    m = math.floor(nTime / 60)
    s = nTime - 60 * m
    return d,h,m,s
end

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type EXTeamRankItemData[]
    self.mainItemData = nil
    self.mainItemBinder = {}
    for index,mainItem in pairs(self.uiElemsBinder.mainRankItemList) do
        self.mainItemBinder[index] = CommonHelper.GetUIElemBinder(mainItem)
    end
    ---@type StarActivityModel
    self.starActivityModel = GameModules.ModelMgr:GetModel(EModelType.StarActivityModel)
end

function M:OnShow()
    self.timerTable = TimerTable.new()
    self.starActivityModel:eXTeamRankPage()
    self.uiElemsBinder.endTimeText.text = ""
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.ruleTipsBtn, self.OnClickRuleTipsBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.homeBtn, self.OnClickHomeBtn)
    for index,binder in pairs(self.mainItemBinder) do
        UITools.AddSelfClickHandle(self, binder.clickGo, self.OnClickMainItem,index)
        UITools.AddSelfClickHandle(self, binder.headGo, self.OnClickMainItemHead,index)
    end
    Event.AddSelfListener(self, NetEvt.eXTeamRankPage, self.eXTeamRankPage)
    Event.AddSelfListener(self, InternalEvt.starActivityRankPlayAnimator, self.OnPlayEnterAnimator)
end

function M:OnPlayEnterAnimator()
    self.uiElemsBinder.animator:Play("StarActivityRankMainPanel_noBG",0,0)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

---@param data EXTeamRankPageData[]
function M:eXTeamRankPage(data)
    local data = self.starActivityModel:GetEXTeamRankPageData()
    self.mainItemData = data.items
    self.countDownLeftTimer = CommonHelper.GetRemainTime(data.refreshAt)
    self:StartCountTimer(data)

    for index,binder in pairs(self.mainItemBinder) do
        local mainItemData = data.items[index]
        binder.rankName.text = self.starActivityModel:GetRankNameByKind(mainItemData.kind,true)
        if mainItemData and mainItemData.roleID ~= nil and mainItemData.roleID ~= "" and mainItemData.roleID ~= 0 then
            binder.notHeadGo:SetActive(false)
            binder.headGo:SetActive(true)
            binder.headImg.sprite = UIHelper.LoadCustomHead(mainItemData.headID,mainItemData.roleID, mainItemData.skinID,mainItemData.model, self.uiResLoaderCmptCache)
            local show_nick_name = CommonHelper.GetPlayerNickNameEx(EnumDefine.LiveType.Rank,mainItemData)
            local playerName = csharp.Util.GetLimitText(binder.nameText,show_nick_name,288, "...")
            UIHelper.SetCommNameTagShow(binder.commNameShow,self.uiResLoaderCmptCache,playerName,mainItemData.userTag,EnumDefine.NameTagLayoutType.Mid)
            --binder.nameText.text = csharp.Util.GetLimitText(binder.nameText,show_nick_name,288, "...")
            binder.rankValueText.text = mainItemData.value
            CommonHelper.SetAvatarFrame(mainItemData.profileFrameID,binder.frame,nil,Vector3.New(1,1,1))
        else
            binder.notText.text = i18NStr.RANK_EMPTY
            binder.notHeadGo:SetActive(true)
            binder.headGo:SetActive(false)
        end
    end
end

function M:OnClickMainItem(go,index)
    local isRaceEnd = self.starActivityModel:CheckIsActivityEnd(1,true)
    if isRaceEnd then
        return
    end
    local mainItemData = self.mainItemData[index]
    --点进排行榜
    UIHelper.ShowView(UIViewDef.StarActivityRankDetail,mainItemData)
end

function M:OnClickMainItemHead(go,index)
    local mainItemData = self.mainItemData[index]
    UIHelper.ShowView(UIViewDef.PersonalPopup, mainItemData.userID,4)
end

function M:StartCountTimer(data)
    if self.countDownTimer then
        self.countDownTimer:Stop()
    else
        self.countDownTimer = TimerTable.new()
    end
    if self.timerTable == nil then
        return
    end
    self.countDownTimer = self.timerTable:Append(function()
        self.countDownLeftTimer = self.countDownLeftTimer - 1
        if  self.countDownLeftTimer <= 0 then
            self.countDownTimer:Stop()
            self.timerTable:Clear()
            self.starActivityModel:eXTeamRankPage()
        else
            --更新界面显示
            local d,h,m = get_time_step(self.countDownLeftTimer)
            if data.settle then
                self.uiElemsBinder.endTimeText.text = string.format(i18NStr.FLKZ_RANKING_RESET_TIME,h,m)
            else
                self.uiElemsBinder.endTimeText.text = string.format(i18NStr.FLKZ_RANKING_SETTLES_TIME,d,h,m)
            end
        end
    end,1,-1,nil,nil,true)
end

function M:OnClickRuleTipsBtn()
    UIHelper.ShowView(UIViewDef.StarActivityRankRule,1)
end

function M:OnClickHomeBtn()
    self:Close()
    self.starActivityModel:CloseAllFLHSPanel()
end

function M:OnClickClose()
    self:Close()
end

function M:OnClose()
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    self.countDownTimer = nil
    Event.Brocast(InternalEvt.starActivityMainPlayAnimator)
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateTxtStyle(rot, sizeDelta)
    for _, elemsBinder in ipairs(self.mainItemBinder) do
        if elemsBinder.rankName ~= nil then
            local name_trans = elemsBinder.rankName.transform
            name_trans.localEulerAngles = rot
            name_trans.sizeDelta = sizeDelta
        end
    end
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
    if LocalizationUtil.GetLanguage() == LanguageType.English then
        self:UpdateTxtStyle(Vector3.New(0, 0, 90), Vector2.New(640.7879, 60))
    else
        self:UpdateTxtStyle(Vector3.New(0, 0, 0), Vector2.New(43.04, 640.7879))
    end
end

return M
