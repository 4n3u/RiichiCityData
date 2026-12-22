--[[
    一些公用的奖励操作封装
]]
RewardHelper = {}
local M = RewardHelper

--[[
    .given_items {
    prop_items 0 : *prop  # 给予的道具 都需要添加到背包中（包括没有激活的炮）
    equip_list_active 1 : *integer # 立刻被使用了的装备，客户端只用它来做展示，不要将它加到背包中
    express_goods 2 : *prop  # 快递的实物
	real_cards_prop 3: *prop # 实物卡id（例如物品表中的京东卡id，客户端表现，不要添加到背包）
}
]]
function M.TakeGiveItems(given_items)
    local show_rewards
    local prop_items = given_items.prop_items
    if prop_items ~= nil then
        GameModules.ModelMgr:GetModel(EModelType.Bag):AddItems(prop_items)
        show_rewards = {}
        for _, prop in ipairs(prop_items) do
            table.insert(show_rewards, prop)
        end
    end

    local equip_list_active = given_items.equip_list_active
    if equip_list_active ~= nil then
        if show_rewards == nil then
            show_rewards = {}
        end
        for _, id in ipairs(equip_list_active) do
            table.insert(show_rewards, {id = id, quantity = 1})
        end
    end

    if show_rewards ~= nil then
        CommonHelper.ShowReward(show_rewards)
    end
    --todo express_goods
end

--[[
    showType:ERewardShowType（default Normal）
]]
function M.TakeProps(props, showType)
    if props == nil then
        return
    end
    GameModules.ModelMgr:GetModel(EModelType.Bag):AddItems(props)
    CommonHelper.ShowReward(props, nil, showType)
end

return M