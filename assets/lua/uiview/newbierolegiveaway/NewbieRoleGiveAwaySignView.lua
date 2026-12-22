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

local M = class(UIViewBase)

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class NewbieRoleGiveAwaySignViewBinder
---@field logo UnityEngine.UI.Image
---@field timeLeft UnityEngine.UI.Text
---@field gobutton UnityEngine.GameObject
---@field closebutton UnityEngine.GameObject
---@field goimg UnityEngine.UI.Image

function M:OnBindVariable()
    ---@type NewbieRoleGiveAwaySignViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type NewbieRoleGiveAwayModel
    self.newbieRoleModel = GameModules.ModelMgr:GetModel(EModelType.NewbieRoleGiveAwayModel);
    self.rewardBinder = {};
    for i, v in pairs(self.uiElemsBinder.rewardList) do
        self.rewardBinder[i] = CommonHelper.GetUIElemBinder(v);
    end
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
end

function M:OnShow()
    --self.timerTable = TimerTable.new()
    self.newbieRoleModel:giftRoleSignActivity()
    if UIHelper.IsViewShow(UIViewDef.NewbieRoleGiveAwayMain) then
        self.uiElemsBinder.gobutton:SetActive(false)
    else
        self.uiElemsBinder.gobutton:SetActive(true)
    end
    CommonHelper.GameFlowLog("kongchan_main_checkin_popup")
end

--订阅事件
function M:OnInitEvent()
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.closebutton,self.OnClickClose)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.mask,self.OnClickClose)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.gobutton,self.OnGoBtn)
    for i, v in pairs(self.rewardBinder) do
        UITools.AddSelfClickHandle(self,v.go,self.OnClickItem,i);
    end
    Event.AddSelfListener(self,NetEvt.giftRoleSignActivity,self.OnGiftRoleSignActivity)
    Event.AddSelfListener(self,NetEvt.cmd_activity_award,self.OnCMDActivityAward)
end

function M:OnClickItem(go,index)
    local data = self.signTask[index];
    if data then
        local pos = go.transform.position;
        pos.y = pos.y - 0.05;
        UIHelper.ShowView(UIViewDef.ItemTips, data.award[1], pos)
    end
end

function M:OnCMDActivityAward(data)
    CommonHelper.ShowReward(data.itemList);
end


---@param data CommonActivityInfo
function M:OnGiftRoleSignActivity(data)
    self.signTask = data.signTask
    for i, v in pairs(data.signTask) do
        local binder = self.rewardBinder[i]
        if v.status == EnumDefine.TaskStatus.Received then
            binder.done:SetActive(true)
        else
            binder.done:SetActive(false)
        end
        local award = v.award[1];
        binder.count.text = award.count;
        if award.category == EnumDefine.Category.Item then
            local config = Configuration.item_config[award.itemId]
            if config then
                binder.icon.sprite = self.uiResLoaderCmptCache:LoadItem(config.icon)
            end
        elseif award.category == EnumDefine.Category.Title then
            local titleConfig = Configuration.title_config[award.itemId]
            if titleConfig then
                binder.icon.sprite = self.uiResLoaderCmptCache:LoadTitle(award.itemId)
            end
        end
        binder.icon:SetNativeSize();
    end
    local leftTime = CommonHelper.GetRemainTime(data.endTime);
    self.uiElemsBinder.timeLeft.text = CommonHelper.GetLeftTime(leftTime)
end


function M:OnClickClose()
    self:Close()
end

function M:OnGoBtn()
    self:Close();
    UIHelper.ShowView(UIViewDef.NewbieRoleGiveAwayMain)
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
