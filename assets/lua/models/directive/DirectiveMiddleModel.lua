--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2024/3/13 12:42:59
    Comment:    指令战中间记录
]]

local M = class()

--网络消息
local RSP = {}

--此模块使用到的事件定义

local _instance
--初始化
function M:Init()
    _instance = self
    --一些中间变量
    self.room_head_info = nil
    self.directive_group_info = nil
    self.space_card_info = nil
    self.card_spawn_info = nil
    self.room_anim_dir_info = nil
end

--清理
function M:Release()
    _instance = nil
end

--公用方法
--%@modle_public_fun

function M:SetRoomHeadInfo(info)
    self.room_head_info = info
end

function M:SetDirectiveGroupInfo(info)
    self.directive_group_info = info
end

function M:SetSpaceCardInfo(info)
    self.space_card_info = info
end

function M:SetCardSpawnInfo(info)
    self.card_spawn_info = info
end

function M:SetRoomAnimDirInfo(info)
    self.room_anim_dir_info = info
end

function M:GetRoomHeadInfo()
    return self.room_head_info
end

function M:GetDirectiveGroupInfo()
    return self.directive_group_info
end

function M:GetSpaceCardInfo()
    return self.space_card_info
end

function M:GetCardSpawnInfo()
    return self.card_spawn_info
end

function M:GetRoomAimDirInfo()
    return self.room_anim_dir_info
end

--endregion--------------------------------------REQ---------------------------


--region-----------------------------------------RSP----------------------------

--endregion--------------------------------------RSP----------------------------
return M

