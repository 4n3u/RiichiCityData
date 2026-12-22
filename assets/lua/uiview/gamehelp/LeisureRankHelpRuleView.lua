--[[
    Copyright(c) HappyWoods
    Creator     : unknown
    Date        : 2023/3/7 18:07:38
    Comment: 
]]

local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

function M:ctor()
end

local LeisureTypeTrans = {
    [1]= 1,
    [2]= 2,
    [3]= 3,
    [4]= 4,
    [5]= 5,
    [6]= 6,
}

local AllRankValueCfg = {
    [1] = 0,
    [2] = 400,
    [3] = 1400,
    [4] = 2800,
    [5] = 4500,
    [6] = 7000,
    [7] = 10000,
    [8] = 15000,
    [9] = 24000,
    [10] = 34000,
}

local RankValueCfgs = {
    [1] = {
        [1] = 0,
        [2] = 200,
        [3] = 1000,
        [4] = 2700,
        [5] = 5500,
        [6] = 9000,
    },
    [2] = {
        [1] = 0,
        [2] = 200,
        [3] = 1000,
        [4] = 2700,
        [5] = 5500,
        [6] = 9000,
    },
    [3] = {
        [1] = 0,
        [2] = 200,
        [3] = 1000,
        [4] = 2700,
        [5] = 5500,
        [6] = 9000,
    },
    [4] = {
        [1] = 0,
        [2] = 200,
        [3] = 1000,
        [4] = 2700,
        [5] = 5500,
        [6] = 9000,
    },
    [5] = {
        [1] = 0,
        [2] = 200,
        [3] = 1000,
        [4] = 2700,
        [5] = 5500,
        [6] = 9000,
    },
    [6] = {
        [1] = 0,
        [2] = 200,
        [3] = 1000,
        [4] = 2700,
        [5] = 5500,
        [6] = 9000,
    },
}

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.childBinders = {}
    for _, panelGo in ipairs(uiElemsBinder.panels) do
        self.childBinders[_] = CommonHelper.GetUIElemBinder(panelGo)
    end

    self.allRankListBinders = {}
    for i,go in pairs(self.childBinders[2].rankList or {}) do
        self.allRankListBinders[i] = CommonHelper.GetUIElemBinder(go)
    end
    self.rankGoBinders = {}
    self.rankListBinders = {}
    for i,go in pairs(self.childBinders[3].rankGoList or {}) do
        local rankGoBinder = CommonHelper.GetUIElemBinder(go)
        self.rankGoBinders[i] = rankGoBinder
        if self.rankListBinders[i] == nil then
            self.rankListBinders[i] = {}
        end
        for k,go2 in pairs(rankGoBinder.rankList or {}) do
            self.rankListBinders[i][k] = CommonHelper.GetUIElemBinder(go2)
        end
    end

    self.stageBinders = {}
    for i,go in pairs(self.childBinders[4].stageList) do
        self.stageBinders[i] = CommonHelper.GetUIElemBinder(go)
    end

    self:RefershView()
end

function M:OnShow(select_index)
    self.select_idx = select_index or 1

end

function M:RefershView()
    for level,rankItemBinder in pairs(self.allRankListBinders or {}) do
        rankItemBinder.rankIcon.sprite = self.uiResLoaderCmptCache:LoadSprite("Icon/LeisureRankedIcon", "ranked_"..level)
        rankItemBinder.rankIcon:SetNativeSize()
        rankItemBinder.rankName.text = i18NStr["Casual_Game_Level_"..(level)]
        local rankValue = AllRankValueCfg[level]
        rankItemBinder.rankValue.text = rankValue
    end

    for index,rankBinder in pairs(self.rankListBinders or {}) do
        local legendTabType = LeisureTypeTrans[index]
        for level,rankItemBinder in pairs(rankBinder or {}) do
            local rankIconPath = string.format("LeisureRank_%s_%s",legendTabType,level)
            rankItemBinder.rankIcon.sprite = self.uiResLoaderCmptCache:LoadSprite("Icon/LeisureRankedIcon", rankIconPath)
            rankItemBinder.rankIcon:SetNativeSize()
            rankItemBinder.rankName.text = i18NStr["Casual_Game_Level_Voice_"..(level)]
            local rankValue = RankValueCfgs[legendTabType][level]
            rankItemBinder.rankValue.text = rankValue
        end

    end
end

--订阅事件
function M:OnInitEvent()

end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end


function M:OnTabChange(idx, pre_select_idx)
    if not self.uiElemsBinder then
        return
    end
    self.select_idx = idx

    for i = 1,#self.uiElemsBinder.panels do
        if idx ~= i then
            self.uiElemsBinder.panels[i]:SetActive(false)
        end
    end
    self.uiElemsBinder.panels[idx]:SetActive(true)
end

function M:UpdateLanguage()
    for i,v in pairs(self.childBinders) do
        LocalizationUtil.UpdateUILanguage(v)
    end
    for i,binder in pairs(self.rankGoBinders) do
        LocalizationUtil.UpdateUILanguage(binder)
    end
    for i,binder in pairs(self.stageBinders) do
        LocalizationUtil.UpdateUILanguage(binder)
    end
end

return M
