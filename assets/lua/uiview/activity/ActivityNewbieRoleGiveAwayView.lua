--[[
    %@des
]]
--local TimerTable = require "Common/TimerTable"
--local SimpleListView = require "UIView.Common.SimpleListView"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local UIViewBase = require "Modules/UIView/UIViewBase"
local rewardItems = {nil,{itemId=13074,count=1},{itemId=11004,count=5},{itemId=12002,count=5},{itemId=12004,count=5},{itemId=12005,count=5},{itemId=10002,count=15000}};
local M = class(UIViewBase)

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class ActivityNewbieRoleGiveAwayViewBinder
---@field goButton UnityEngine.GameObject
---@field openTime UnityEngine.UI.Text
---@field logo UnityEngine.UI.Image
function M:OnBindVariable()
    ---@type ActivityNewbieRoleGiveAwayViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    self.itemBinders = {};
    for i, v in pairs(self.uiElemsBinder.items) do
        self.itemBinders[i] = CommonHelper.GetUIElemBinder(v);
    end
    ---@type NewbieRoleGiveAwayModel
    self.newbieRoleModel = GameModules.ModelMgr:GetModel(EModelType.NewbieRoleGiveAwayModel);
end

function M:OnShow()
    for i, v in pairs(rewardItems) do
        local binder = self.itemBinders[i];
        if v then
            ItemHelper.UpdateItemData(binder,v,self.uiResLoaderCmptCache);
            if i == 2 then
                binder.icon.transform.localScale = Vector3(0.64,0.64,0.64);
            else
                binder.icon.transform.localScale = Vector3(0.45,0.45,0.45);
            end
        end
    end
    self.uiElemsBinder.openTime.text = DateUtil.TransLocalTimeByStr(i18NStr.freechar_activity_subtitle1);
    CommonHelper.GameFlowLog("kongchan_activity")
end

--订阅事件
function M:OnInitEvent()
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
    for i, v in pairs(self.itemBinders) do
        UITools.AddSelfClickHandle(self,v.go,self.OnClickItem,i);
    end
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.goButton,self.OnClickGo);
end

function M:OnClickGo(go)
    UIHelper.ShowView(UIViewDef.NewbieRoleGiveAwayMain)
    CommonHelper.GameFlowLog("kongchan_activity_btn")
end

function M:OnClickItem(go,index)
    local data = rewardItems[index];
    if data then
        local pos = go.transform.position;
        pos.y = pos.y - 0.05;
        UIHelper.ShowView(UIViewDef.ItemTips, data, pos)
    else
        UIHelper.ShowView(UIViewDef.RoleDes,nil,nil,self.newbieRoleModel.exchangeRoleId);
    end
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M
