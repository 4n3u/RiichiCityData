local BaseCmp = require "UIView/MiniGame/Simulated/BaseCmp"
local M = class(BaseCmp)
local AttrType = {}

local TravelCfg = {
    [80001] = {
        name = "act_xmas2023_game_travel_btn_80001",
        id = 80001,
        icon = "travel_001"
    },
    [80002] = {
        name = "act_xmas2023_game_travel_btn_80002",
        id = 80002,
        icon = "travel_002"
    },
    [80003] = {
        name = "act_xmas2023_game_travel_btn_80003",
        id = 80003,
        icon = "travel_003"
    },
    [80004] = {
        name = "act_xmas2023_game_travel_btn_80004",
        id = 80004,
        icon = "travel_004"
    },
    [80005] = {
        name = "act_xmas2023_game_travel_btn_80005",
        id = 80005,
        icon = "travel_005"
    },
}

--出行
function M:Create(go,parent,ins_type)
    --各种属性
    self.super.Create(self,go,parent,ins_type)
    AttrType = self.parent:GetAttrType()
    self.travel_eles = {}
    self:InitEvent()
end

function M:InitEvent()
    local elemsBinder = self.elemsBinder
    for idx,go in pairs(elemsBinder.travels or {}) do
        local ele = CommonHelper.GetUIElemBinder(go)
        table.insert(self.travel_eles,ele)
        ele.ownTxt.text = i18NStr.act_xmas2023_game_house_tips_001
        ele.ownTxt.fontSize = 30
        UITools.AddSelfClickHandle(self,ele.buyBtn,self.OnClickBuy,idx)
        UITools.AddSelfClickHandle(self,ele.sellBtn,self.OnClickSell,idx)
    end
end

function M:Init(datas) 
    self.super.Init(self)
    self:Refresh(datas)
end

function M:Refresh(datas)
    if datas == nil then
        return
    end
    self.datas = datas
    for idx,ele in pairs(self.travel_eles or {}) do
        local data = self.datas[idx]
        if data then
            ele.go:SetActive(true)
            local cfg = TravelCfg[data.vehicleId]
            if cfg then
                ele.name.text = i18NStr[cfg.name]
                ele.icon.sprite = self.parent:LoadSimulatedIcon(cfg.icon)
                ele.icon:SetNativeSize()
            end
            if data.isOwn then
                ele.bg:GetComponent("Image").sprite = self.parent:LoadSprite("MiniGameSimulatedBusiness","common_frame_bg_green")
            else
                ele.bg:GetComponent("Image").sprite = self.parent:LoadSprite("MiniGameSimulatedBusiness","common_frame_bg")
            end
            ele.buyBtn:SetActive(not data.isOwn)
            ele.sellBtn:SetActive(data.isOwn)
            ele.owned:SetActive(data.isOwn)
            ele.buyTxt.text = string.format(i18NStr.act_xmas2023_game_house_btn_006,data.cost.count)
            ele.sellTxt.text = string.format(i18NStr.act_xmas2023_game_house_btn_007,data.gain.count)
        else
            ele.go:SetActive(false)
        end
    end
    self:RefreshTimes()
end

function M:RefreshTimes()
    local max_count = self.parent:GetMaxTravelTimes()
    local left_count = self.parent:GetLessTravelTimes()
    self.elemsBinder.usageCount.text = string.format("%s/%s",left_count,max_count)
end


function M:OnClickBuy(go,idx)

    local can_buy = self.parent:GetLessTravelTimes() > 0 
    if not can_buy then
        CommonHelper.ShowTips(i18NStr.act_xmas2023_game_travel_tips_001)
        return 
    end
    local data = self.datas[idx]
    local cur_money = self.parent:GetAttrVal(AttrType.Money)
    local need_money = data.cost.count
    local is_enough = cur_money >= need_money
    if not is_enough then
        CommonHelper.ShowTips(i18NStr.act_xmas2023_game_house_tips_003)
        return
    end
    self.parent:DoTravelCtrl(data.vehicleId,false)
end

function M:OnClickSell(go,idx)
    local can_sell = self.parent:GetLessTravelTimes() > 0
    if not can_sell then
        CommonHelper.ShowTips(i18NStr.act_xmas2023_game_travel_tips_001)
        return 
    end
    local data = self.datas[idx]
    self.parent:DoTravelCtrl(data.vehicleId,true)
end

function M:UpdateLanguage()


end


return M