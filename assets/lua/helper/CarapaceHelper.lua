--[[    Copyright(c) LanwuGame
    Creator     : lgb
    Date        : 5/23/2020 6:26:23 PM
    Comment: 处理马甲包差异的方法
]]
CarapaceHelper = {}

-- 话费券替换
-- function CarapaceHelper.ReplaceGreenAppText(...)
--     if Channel.current.greenApp then
--         local lables = {...}
--         for _, v in ipairs(lables) do
--             if v then
--                 local content = v.text
--                 v.text = string.gsub(content, "话费券", "奖券")
--             end
--         end
--     end
-- end

-- function CarapaceHelper.ReplaceGreenAppImage(comp, sprite)
--     if Channel.current.greenApp then
--         local sp = sprite or AssetsLoader.LoadSprite("greenapp", "quangreen")
--         if comp then
--             comp.sprite = sp
--         end
--     end
-- end

return CarapaceHelper
