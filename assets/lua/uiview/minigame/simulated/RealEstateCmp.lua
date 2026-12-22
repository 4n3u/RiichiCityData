local BaseCmp = require "UIView/MiniGame/Simulated/BaseCmp"
local M = class(BaseCmp)

local RealEstateCfg = {
    [70001] = {
        name = "act_xmas2023_game_house_btn_70001",
        id = 70001,
        icon = "house_001"
    },
    [70002] = {
        name = "act_xmas2023_game_house_btn_70002",
        id = 70002,
        icon = "house_002"
    },
    [70003] = {
        name = "act_xmas2023_game_house_btn_70003",
        id = 70003,
        icon = "house_003"
    },
    [70004] = {
        name = "act_xmas2023_game_house_btn_70004",
        id = 70004,
        icon = "house_004"
    },
    [70005] = {
        name = "act_xmas2023_game_house_btn_70005",
        id = 70005,
        icon = "house_005"
    },
}

local AttrType = {}
--房地产
function M:Create(go,parent,ins_type)
    --各种属性
    self.super.Create(self,go,parent,ins_type)
    AttrType = self.parent:GetAttrType()
    self.datas = nil
    self.realestate_eles = {}
    self:InitEvent()
    self:UpdateLanguage()
end

function M:InitEvent()
    local elemsBinder = self.elemsBinder
    for idx,go in pairs(elemsBinder.realestates or {}) do
        local ele = CommonHelper.GetUIElemBinder(go)
        ele.ownTxt.text = i18NStr.act_xmas2023_game_house_tips_001 
        ele.ownTxt.fontSize = 30
        table.insert(self.realestate_eles,ele)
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
    for idx,ele in pairs(self.realestate_eles or {}) do
        local data = self.datas[idx]
        if data then
            ele.go:SetActive(true)
            local cfg = RealEstateCfg[data.houseId]
            if cfg then
                ele.name.text = i18NStr[cfg.name]
                ele.icon.sprite = self.parent:LoadSimulatedIcon(cfg.icon)
                ele.icon:SetNativeSize()
                ele.buyBtn:SetActive(not data.isOwn)
                ele.sellBtn:SetActive(data.isOwn)
                ele.owned:SetActive(data.isOwn)
                if data.isOwn then
                    ele.bg:GetComponent("Image").sprite = self.parent:LoadSprite("MiniGameSimulatedBusiness","common_frame_bg_green")
                else
                    ele.bg:GetComponent("Image").sprite = self.parent:LoadSprite("MiniGameSimulatedBusiness","common_frame_bg")
                end
                ele.buyTxt.text = string.format(i18NStr.act_xmas2023_game_house_btn_006,data.cost.count)
                ele.sellTxt.text = string.format(i18NStr.act_xmas2023_game_house_btn_007,data.gain.count)
            end
        else
            ele.go:SetActive(false)
        end
    end    

    self:RefreshTimes()
end

function M:RefreshTimes()
    local max_count = self.parent:GetMaxRealEstateTimes()
    local left_count = self.parent:GetLessRealEstateTimes()
    self.elemsBinder.usageCount.text = string.format("%s/%s",left_count,max_count)
end



function M:OnClickBuy(go,idx)
    if self.datas == nil then
        return
    end
    local data = self.datas[idx]
    local has_times = self.parent:GetLessRealEstateTimes() > 0 
    if not has_times then
        CommonHelper.ShowTips(i18NStr.act_xmas2023_game_house_tips_004)
        return
    end
    local cur_val = self.parent:GetAttrVal(AttrType.Money)
    local need_val = data.cost.count
    local is_enough = cur_val >= need_val
    if not is_enough then
        CommonHelper.ShowTips(i18NStr.act_xmas2023_game_house_tips_003)
        return
    end
    self.parent:DoHouseCtrl(data.houseId,false)
end

function M:OnClickSell(go,idx)
    local has_times = self.parent:GetLessRealEstateTimes() > 0 
    if not has_times then
        CommonHelper.ShowTips(i18NStr.act_xmas2023_game_house_tips_004)
        return
    end
    local data = self.datas[idx]
    self.parent:DoHouseCtrl(data.houseId,true)
end

function M:UpdateLanguage()

    
end


return M