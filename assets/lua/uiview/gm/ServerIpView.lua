--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/6/28 17:42:17
    Comment: 服务器IP修改界面
]]
--local TimerTable = require "Common/TimerTable"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

local server_ips = {
    [1] = {ip = "10.100.4.18:9010", name = "test"},
    [1] = {ip = "18.162.60.102:9010", name = "appstore"},
    [2] = {ip = "10.100.4.18:9010", name = "sql"},
}

function M:ctor()
end

function M:OnInit(viewGo)
    --self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
end

function M:OnShow()
    --self.timerTable = TimerTable.new()
    local uiElemsBinder = self.uiElemsBinder
    local dropdown = uiElemsBinder.dropdown
    local ip_list = dropdown.options
    ip_list:Clear()
    for _, info in ipairs(server_ips) do
        local option_data = UnityEngine.UI.Dropdown.OptionData.New()
        option_data.text = info.name
        ip_list:Add(option_data)
    end

    dropdown.onValueChanged:AddListener(
        function(index)
            local info = server_ips[index + 1]
            Event.Brocast(InternalEvt.on_change_server_ip, info.ip)
            --LoginView.ChangeServer(nil,dropdown.captionText.text)
        end
    )
    Event.Brocast(InternalEvt.on_change_server_ip, server_ips[1].ip)
    UITools.AddSelfClickHandle(self, uiElemsBinder.btnClose, self.OnClickClose)
end

--订阅事件
function M:OnInitEvent()
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
end

--取消订阅时间
function M:OnUnInitEvent()
    --Event.RemoveSelfListener(self)
end

function M:OnClickClose()
    self:Close()
end

function M:OnClose()
end

--界面销毁
function M:OnDestroy()
end

return M
