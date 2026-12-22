local BaseCmp = require "UIView/MiniGame/Simulated/BaseCmp"
local M = class(BaseCmp)

local AmusementCfg = {
    [30001] = {
        name = "act_xmas2023_game_play_btn_30001",
        id = 30001,
        icon = "play_001"
    },
    [30002] = {
        name = "act_xmas2023_game_play_btn_30002",
        id = 30002,
        icon = "play_002"
    },
    [30003] = {
        name = "act_xmas2023_game_play_btn_30003",
        id = 30003,
        icon = "play_003"
    },
    [30004] = {
        name = "act_xmas2023_game_play_btn_30004",
        id = 30004,
        icon = "play_004"
    },
    [30005] = {
        name = "act_xmas2023_game_play_btn_30005",
        id = 30005,
        icon = "play_005"
    },
    [30006] = {
        name = "act_xmas2023_game_play_btn_30006",
        id = 30006,
        icon = "play_006"
    },
}

local AttrType = {}
--娱乐
function M:Create(go,parent,ins_type)
    --各种属性
    self.super.Create(self,go,parent,ins_type)
    self.datas = nil
    AttrType = self.parent:GetAttrType()
    self.amusement_eles = {}
    self:InitEvent()
end

function M:InitEvent()
    local elemsBinder = self.elemsBinder
    for idx,go in pairs(elemsBinder.amusements or {}) do
        local ele = CommonHelper.GetUIElemBinder(go)
        table.insert(self.amusement_eles,ele)
        UITools.AddSelfClickHandle(self,ele.applyBtn,self.OnClickPlay,idx)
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
    for idx,ele in pairs(self.amusement_eles or {}) do
        local data = datas[idx]
        if data then
            ele.go:SetActive(true)
            local cfg = AmusementCfg[data.pastimeId]
            if cfg then
                ele.name.text = i18NStr[cfg.name]
                ele.icon.sprite = self.parent:LoadSimulatedIcon(cfg.icon)
                ele.icon:SetNativeSize()
            end
            local attr_act = nil
            local attr_money = nil
            for _,attr in pairs(data.costs or {}) do
                if attr.attrId == AttrType.ActPower then
                    attr_act = attr
                end
                if attr.attrId == AttrType.Money then
                    attr_money = attr
                end
            end
            if attr_act then
                ele.applyTxt.text = attr_act.count
            else
                ele.applyTxt.text = ""
            end
            if attr_money then
                ele.getTxt.text = string.format(i18NStr.act_xmas2023_game_play_tips_002,attr_money.count)
            else
                ele.getTxt.text = string.format(i18NStr.act_xmas2023_game_play_tips_002,0)
            end

        else
            ele.go:SetActive(false)
        end
    end
end

function M:OnClickPlay(go,idx)
    local data = self.datas[idx]
    if data == nil then
        return
    end
    local money = nil
    local act = nil
    for k,v in pairs(data.costs or {}) do
        if v.attrId == AttrType.Money then
            money = v
        end

        if v.attrId == AttrType.ActPower then
            act = v
        end
    end
    if act then
        local act_power = self.parent:GetAttrVal(AttrType.ActPower)
        if act_power < act.count then
            CommonHelper.ShowTips(i18NStr.act_xmas2023_game_play_tips_003)
            return 
        end
    end
    if money then
        local cur_money = self.parent:GetAttrVal(AttrType.Money)
        if cur_money < money.count then
            local attr_name = self.parent:GetAttrName(AttrType.Money)
            local ct = string.format(i18NStr.SHOP_BUY_ITEM_LACK,attr_name)
            CommonHelper.ShowTips(ct)
            return 
        end
    end
    self.parent:DoAmusementCtrl(data.pastimeId)
end

function M:UpdateLanguage()
    
    

end


return M