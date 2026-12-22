local BaseCmp = require "UIView/MiniGame/Simulated/BaseCmp"
local M = class(BaseCmp)

--投资配置
local InvestCfg = {
    [40010] = {
        name = "act_xmas2023_game_invest_40010",
        child = {
            {
                name = "act_xmas2023_game_invest_40011",
            },
            {
                name = "act_xmas2023_game_invest_40012"
            },
        
        },
        icon = "invest_001"
    },
    [40020] = {
        name = "act_xmas2023_game_invest_40020",
        child = {
            {
                name = "act_xmas2023_game_invest_40021",
            },
            {
                name = "act_xmas2023_game_invest_40022"
            },
          
         
        },
        icon = "invest_002"
    },
    [40030] = {
        name = "act_xmas2023_game_invest_40030",
        child = {
            {
                name = "act_xmas2023_game_invest_40031"
            },
            {
                name = "act_xmas2023_game_invest_40032"
            },
           
        },
        icon = "invest_003"
    }
}

local AttrType = {}

--投资实例
function M:Create(go,parent,ins_type)
    --各种属性
    self.super.Create(self,go,parent,ins_type)
    self.investment_eles = {}
    self.datas = nil
    self.be_idx = nil
    AttrType = self.parent:GetAttrType()
    self:InitEvnet()
    self:UpdateLanguage()
end

function M:InitEvnet()
    local elemsBinder = self.elemsBinder
    for idx,go in pairs(elemsBinder.investments) do
        local ele = CommonHelper.GetUIElemBinder(go)
        table.insert(self.investment_eles,ele)
        UITools.AddSelfClickHandle(self,ele.applyBtn1,self.OnClickApply,idx,1)
        UITools.AddSelfClickHandle(self,ele.applyBtn2,self.OnClickApply,idx,2)
        UITools.AddSelfClickHandle(self,go,self.OnClickItem,idx)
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
    for idx,ele in pairs(self.investment_eles or {}) do
        local data = self.datas[idx]
        if data then
            ele.go:SetActive(true)
            local cfg = InvestCfg[data.investId]
            if cfg then
                ele.name.text = i18NStr[cfg.name]
                if cfg.child then
                    ele.applyName1.text = i18NStr[cfg.child[1].name]
                    ele.applyName2.text = i18NStr[cfg.child[2].name]
                end

                local act1 = data.acts[1]
                local act2 = data.acts[2]
                if act1.costs and act1.costs[1] then
                    local cost = act1.costs[1]
                    local name = self.parent:GetAttrName(cost.attrId)
                    ele.cost1.text = string.format(i18NStr.act_xmas2023_game_Invest_cost_ex,cost.count,name)
                end
                if act2.costs and act2.costs[1] then
                    local cost = act2.costs[1]
                    local name = self.parent:GetAttrName(cost.attrId)
                    ele.cost2.text = string.format(i18NStr.act_xmas2023_game_Invest_cost_ex,cost.count,name)
                end
                ele.icon.sprite = self.parent:LoadSimulatedIcon(cfg.icon)
                ele.icon:SetNativeSize()
            end

        else
            ele.go:SetActive(false)
        end
    end
    local cost = self.parent:GetInvestCost()
    if cost then
        self.elemsBinder.actionTip.text = string.format(i18NStr.act_xmas2023_game_Invest_cost,cost.count)
    end
end

function M:OnClickItem(go,idx)
    local ele = self.investment_eles[idx]
    if ele == nil then
        return 
    end
    local state = ele.applyNode.activeSelf
    ele.applyNode:SetActive(not state)
    ele.icon.gameObject:SetActive(state)
    local data = self.datas[idx]
    if self.be_idx and self.be_idx ~= idx then
        local bef_ele = self.investment_eles[self.be_idx]
        bef_ele.applyNode:SetActive(false)
        bef_ele.icon.gameObject:SetActive(true)
    end
    self.be_idx = idx

end

function M:OnClickApply(go,idx,from)
    if self.datas == nil then
        return
    end
    local data = self.datas[idx]
    if data == nil then
        return
    end
    --行动力是否足够
    local cur_act_val = self.parent:GetAttrVal(AttrType.ActPower)
    local need_act = self.parent:GetInvestCost()
    if cur_act_val < need_act.count then
        CommonHelper.ShowTips(i18NStr.act_xmas2023_game_play_tips_003)
        return
    end
    --还能不能投资
    local acts = data.acts
    local aim = acts[from]
    if aim == nil then
      return
    end
    local cost = aim.costs[1]
    if cost then
        local cur_val = self.parent:GetAttrVal(cost.attrId)
        if cur_val < cost.count then 
            local name = self.parent:GetAttrName(cost.attrId)
            local tip = string.format(i18NStr.SHOP_BUY_ITEM_LACK,name)
            CommonHelper.ShowTips(tip)
            return 
        end
        self.parent:DoInvestmentCtrl(data.investId,aim.actId)
    end
end

function M:UpdateLanguage()

    for idx,ele in pairs(self.investment_eles or {}) do
        local cfg = InvestCfg[idx]
        if cfg then
            ele.name.text = cfg.name
        end
    end
end


return M