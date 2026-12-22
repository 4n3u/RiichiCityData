
local BaseCmp = require "UIView/MiniGame/Simulated/BaseCmp"
local M = class(BaseCmp)

--竞赛类型
local FortuneType = {
    MahjongContest   = 1, --雀庄竞赛
    MotorboatContest = 2, --汽艇竞赛
    HorseContest     = 3 --赛马
}

local FortuneCfg = {
    [60001] = {
        name = "act_xmas2023_game_luck_btn_60001",
        id = 60001,
        icon = "luck_001"
    },
    [60002] = {
        name = "act_xmas2023_game_luck_btn_60002",
        id = 60002,
        icon = "luck_002"
    },
    [60003] = {
        name = "act_xmas2023_game_luck_btn_60003",
        id = 60003,
        icon = "luck_003"
    }
}

local AttrType = nil

--运势
function M:Create(go,parent,ins_type)
    --各种属性
    self.super.Create(self,go,parent,ins_type)
    AttrType = self.parent:GetAttrType()
    self.fortune_eles = {}
    self.datas = nil
    self:InitEvent()
    self:UpdateLanguage()
end

function M:InitEvent()
    local elemsBinder = self.elemsBinder
    for idx,go in pairs(elemsBinder.fortunes or {}) do
        local ele = CommonHelper.GetUIElemBinder(go)
        ele.joinTxt.text = i18NStr.act_xmas2023_game_luck_btn_004
        table.insert(self.fortune_eles,ele)
        UITools.AddSelfClickHandle(self,ele.joinBtn,self.OnClickJoin,idx)
    end    
end

function M:Init(datas)
    self.super.Init(self)
    self.datas = datas
    self:Refresh()
end

function M:Refresh()
    if self.datas == nil then
        return
    end
    for idx,ele in pairs(self.fortune_eles or {}) do
        local data = self.datas[idx]
        ele.joinTxt.text = i18NStr.act_xmas2023_game_luck_btn_004
        if data then
            ele.go:SetActive(true)
            local cfg = FortuneCfg[data.luckId]
            if cfg then
                ele.name.text = i18NStr[cfg.name]
                ele.icon.sprite = self.parent:LoadSimulatedIcon(cfg.icon)
                ele.icon:SetNativeSize()
                local des_str = i18NStr.act_xmas2023_game_luck_tips_001
                local show_des = string.format(des_str,data.cost.count,data.gain.count)
                ele.descTxt.text = show_des
                local lan_type = LocalizationUtil.GetLanguage()
                if lan_type == LanguageType.Korean then
                    ele.descTxt.fontSize = 20
                elseif lan_type == LanguageType.Japanese then
                    ele.descTxt.fontSize = 22
                else
                    ele.descTxt.fontSize = 27
                end
            end
    
        else
            ele.go:SetActive(false)
        end
    end
    self:RefreshTimes()
end

function M:RefreshTimes()
    local max_count = self.parent:GetMaxFortuneTimes()
    local left_count = self.parent:GetLessFortuneTimes()
    self.elemsBinder.usageCount.text = string.format("%s/%s",left_count,max_count)
end

function M:OnClickJoin(go,idx)

    local data = self.datas[idx]
    if data == nil then
        return
    end
    local can_join = self.parent:GetLessFortuneTimes() > 0 
    if not can_join then
        CommonHelper.ShowTips(i18NStr.act_xmas2023_game_luck_tips_004)
        return 
    end
    local cost = data.cost
    if cost then
        local cur_val = self.parent:GetAttrVal(cost.attrId)
        if cur_val < cost.count then
            local name = self.parent:GetAttrName(cost.attrId)
            local tip = string.format(i18NStr.SHOP_BUY_ITEM_LACK,name)
            CommonHelper.ShowTips(tip)
            return
        end
    end
    self.parent:DoFortuneCtrl(data.luckId)
end

function M:UpdateLanguage()
 

end

return M