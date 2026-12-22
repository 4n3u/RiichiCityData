--[[
    Copyright(c) HappyWoods
    Creator     : unknown
    Date        : 2023/10/7 11:11:18
    Comment: 
]]
local SimpleListView = require "UIView/Common/SimpleListView"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

local preDataPre = {
    {rank = 1,itemData = {{itemID = 10502, num = 300000}}},
    {rank = 2,itemData = {{itemID = 10502, num = 200000}}},
    {rank = 3,itemData = {{itemID = 10502, num = 140000}}},
    {rank = 4,itemData = {{itemID = 10502, num = 120000}}},
    {rank = "5-8",itemData = {{itemID = 10502, num = 100000}}},
    {rank = "9-16",itemData = {{itemID = 10502, num = 80000}}},
    {rank = "17-32",itemData = {{itemID = 10502, num = 50000}}},
    {rank = "33-64",itemData = {{itemID = 10502, num = 20000}}},
    {rank = "65-256",itemData = {{itemID = 10502, num = 10000}}},
    {rank = "257-400",itemData = {{itemID = 10502, num = 5000}}},
}

local matchDataPre = {
    {rank = 1,itemData = {{itemID = 10007, num = 10}}},
    {rank = 2,itemData = {{itemID = 10007, num = 8}}},
    {rank = 3,itemData = {{itemID = 10007, num = 5}}},
    {rank = 4,itemData = {{itemID = 10007, num = 3}}},
    {rank = "5-8",itemData = {{itemID = 10007, num = 2}}},
    {rank = "9-16",itemData = {{itemID = 10007, num = 1}}},
}

function M:ctor()
end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.list_view = SimpleListView.new(uiElemsBinder.rewardConent, uiElemsBinder.item, self.OnInitItem, self.OnUpdateItem, self)
    ---@type StarActivityModel
    self.starActivityModel = GameModules.ModelMgr:GetModel(EModelType.StarActivityModel)
end

function M:OnShow()
    ---@type TeamMatchPageData
    self.curTeamMatchPageData = self.starActivityModel:GetTeamMatchPage()
    if self.curTeamMatchPageData.stage == 0 then
        self.uiElemsBinder.titleTxt.text = i18NStr.FLKZ_DUEL_REWARD_FIRST
        self.uiElemsBinder.titleText1.text = i18NStr.FLKZ_DUEL_REWARD_TEXT_1
        --预赛
        self.list_view:UpdateListData(preDataPre)
    elseif self.curTeamMatchPageData.stage == 1 then
        self.uiElemsBinder.titleTxt.text = i18NStr.FLKZ_DUEL_REWARD_FINAL
        self.uiElemsBinder.titleText1.text = DateUtil.TransLocalTimeByStr(i18NStr.FLKZ_DUEL_REWARD_FINAL_TIPS)
        --决赛
        self.list_view:UpdateListData(matchDataPre)
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end


function M:OnInitItem(item_info)
    local elemsBinder = item_info.elemsBinder
    --UITools.AddSelfClickHandle(self, elemsBinder.item, self.OnClickItem, item_info)
    item_info.list = SimpleListView.new(elemsBinder.conent, elemsBinder.rewardItem, self.OnInitRewardItem, self.OnUpdateRewardItem, self)
end

function M:OnUpdateItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    elemsBinder.firstGo:SetActive(false)
    if type(data.rank) == "number" then
        if data.rank <= 3 then
            if data.rank == 1 and self.curTeamMatchPageData.stage == 1 then
                elemsBinder.firstGo:SetActive(true)
            end
            elemsBinder.nbBg:SetActive(true)
            elemsBinder.rankBg.gameObject:SetActive(false)
            elemsBinder.specialRank.gameObject:SetActive(true)
            elemsBinder.specialRank.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.LeaderBoard, "rankings_icon_rank"..data.rank)
            elemsBinder.specialRank:SetNativeSize()
        else
            elemsBinder.nbBg:SetActive(false)
            elemsBinder.specialRank.gameObject:SetActive(false)
            elemsBinder.rankBg.gameObject:SetActive(true)
            elemsBinder.rankText.text = data.rank
            if data.rank >= 1000 then
                elemsBinder.rankText.text = "999+"
            end
        end
    else
        elemsBinder.nbBg:SetActive(false)
        elemsBinder.specialRank.gameObject:SetActive(false)
        elemsBinder.rankBg.gameObject:SetActive(true)
        elemsBinder.rankText.text = data.rank
    end

    item_info.list:UpdateListData(data.itemData)
end


function M:OnInitRewardItem(item_info)
    UITools.AddSelfClickHandle(self, item_info.itemGo, self.ClickReward, item_info)
end

function M:OnUpdateRewardItem(item_info, data, data_idx)
    local item_cfg = Configuration.item_config[data.itemID]
    local elemsBinder = item_info.elemsBinder
    if item_cfg ~= nil then
        ItemHelper.UpdateItemData(elemsBinder, data, self.uiResLoaderCmptCache)
    end
end

function M:ClickReward(go,item_info )
    local awardData = item_info.data;
    local pos = go.transform.position;
    pos.y = pos.y - 0.05;
    UIHelper.ShowView(UIViewDef.ItemTips, awardData, pos)
end

--[[function M:OnClickItem(go,item_info)
    local item = item_info
    if item.category ~= EnumDefine.Category.Title then
        UIHelper.ShowView(UIViewDef.ItemTips, item, go.transform.position,true)
    end
end]]

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnClose()
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
end

return M
