--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2026/12/01
    Comment     : 周关键词统一上下渐变，描边在各预制体中配置为5px白色。
]]
local M = {}
local RGB = {
    victory = {top = {239,158,25},bottom = {242,202,55}},
    effort = {top = {250,125,155},bottom = {255,147,194}},
    active = {top = {125,194,52},bottom = {172,212,53}},
    fallback = {top = {89,170,236},bottom = {109,195,254}},
}
local Colors

local function InitColors()
    --TextUnderLine接收Color32；使用项目已有反射桥做Color→Color32转换。
    require "tolua.reflection"
    local convert = tolua.getmethod(typeof("UnityEngine.Color32"),"op_Implicit",typeof("UnityEngine.Color"))
    Colors = {}
    for category,style in pairs(RGB) do
        local colors = {}
        for key,rgb in pairs(style) do
            colors[key] = convert:Call(Color.New(rgb[1] / 255,rgb[2] / 255,rgb[3] / 255,1))
        end
        Colors[category] = colors
    end
    convert:Destroy()
end

function M.Apply(text,gradient,keyword)
    local category = keyword and keyword.category or nil
    gradient.enabled = category ~= nil
    gradient.useGradientColor = category ~= nil
    text.color = Color.New(1,1,1,1)
    if category then
        if not Colors then
            InitColors()
        end
        local colors = Colors[category]
        gradient.gradientColor1,gradient.gradientColor2 = colors.top,colors.top
        gradient.gradientColor3,gradient.gradientColor4 = colors.bottom,colors.bottom
    end
    text:SetVerticesDirty()
end

return M
