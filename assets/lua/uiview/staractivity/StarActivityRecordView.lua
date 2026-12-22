--[[
    Copyright(c) HappyWoods
    Creator     :
    Date        :
    Comment:
]]

local UIListView = require "UIView/Common/UIListView"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

local score_positive_color = Color.New(1, 228 / 255, 131 / 255)
local score_negative_color = Color.New(116 / 255, 222 / 255, 252 / 255)

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    local uiElemsBinder = self.uiElemsBinder
    ---@type TeamMatchPageData
    self.curTeamMatchPageData = nil
    self.detail_list_view = UIListView.new(uiElemsBinder.listView, self.OnInitDetailItem, self.OnUpdateDetailItem, self)
    ---@type StarActivityModel
    self.starActivityModel = GameModules.ModelMgr:GetModel(EModelType.StarActivityModel)
end

function M:OnShow(userID)
    ---@type TeamMatchPageData
    self.curTeamMatchPageData = self.starActivityModel:GetTeamMatchPage()
    self.starActivityModel:teamMatchRecord(userID,self.curTeamMatchPageData.classifyId)
end

--订阅事件
function M:OnInitEvent()
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.mask, self.OnClickClose)
    Event.AddSelfListener(self, NetEvt.teamMatchRecord, self.OnTeamMatchRecord)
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

function M:OnInitDetailItem(itemGo)
    local item_info = {}
    local elemsBinder = CommonHelper.GetUIElemBinder(itemGo)
    item_info.elemsBinder = elemsBinder

    return item_info
end

function M:OnUpdateDetailItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    local user_count = #data.players
    for i = 1, user_count do
        local playerName
        if data.players[i].identity == 1 then
            playerName = CommonHelper.GetCPUName(data.players[i].roleID,true);
        else
            playerName = CommonHelper.GetPlayerNickNameEx(EnumDefine.LiveType.Rank,data.players[i])
        end
        UIHelper.SetCommNameTagShow(elemsBinder.namesGo[i],self.uiResLoaderCmptCache,playerName,data.players[i].userTag,EnumDefine.NameTagLayoutType.Mid)

        local score = data.players[i].score
        if score >= 0 then
            elemsBinder.scores[i].text = string.format("+%s", score / 10)
            elemsBinder.scores[i].color = score_positive_color
        else
            elemsBinder.scores[i].text = string.format("%s", score / 10)
            elemsBinder.scores[i].color = score_negative_color
        end
    end
   --[[ for i = user_count + 1, 4 do
        elemsBinder.names[i].text = ""
        elemsBinder.scores[i].text = ""
    end]]
    elemsBinder.time_txt.text = DateUtil.FormatServerTime(data.endTime)
end

function M:OnTeamMatchRecord(data)
    local data = self.starActivityModel:GetTeamMatchRecordData()
    if nil == data or #data <= 0 then
        self.uiElemsBinder.emptyNode:SetActive(true)
    else
        self.uiElemsBinder.emptyNode:SetActive(false)
    end
    self.detail_list_view:UpdateListData(data)
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
end

return M
