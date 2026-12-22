--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2022/7/5 13:21:56
    Comment: 
]]
local TimerTable = require "Common/TimerTable"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)


function M:ctor()
end

function M:OnInit(viewGo)
    --self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
end

function M:OnShow()
    
    local roles = {}
    local defaultRoles = {10001,10002};
    for id,v in pairs(Configuration.role_config or {}) do
        if v.id < 100000 then
            table.insert(roles,id)
        end
    end

    self.timerTable = TimerTable.new()
    LuaUtil.UpdateRandomSeed()
    local random_index = math.random(1,#roles)
    local len = SoundManager.PlayWithRole(roles[random_index],0,0, 6010, SoundType.Voice,nil,nil,2)
    self.timerTable:Append(function()
        self:Close()
        UIHelper.ShowView(UIViewDef.Login)
    end,1.5,1)
    local force_gallery_id = csharp.PlayerPrefs.GetInt(PrefsKey.gallery_force_show_bg,0);
    if force_gallery_id ~= 0 then
        csharp.PlayerPrefs.SetInt(PrefsKey.gallery_force_isshow..force_gallery_id,1);--标记此画廊已经强制显示过
    end
    if len == 0 then
        random_index = math.random(1,#defaultRoles)
        len = SoundManager.PlayWithRole(defaultRoles[random_index],0,0, 6010, SoundType.Voice,nil,nil,2)
    end
end

--订阅事件
function M:OnInitEvent()
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
end

--取消订阅时间
function M:OnUnInitEvent()
    --Event.RemoveSelfListener(self)
end

function M:OnClose()
end

--界面销毁
function M:OnDestroy()
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
end

return M
