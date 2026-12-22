--[[
    %@des
]]
local TimerTable = require "Common/TimerTable"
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
---@class NewbieRoleGiveAwayDrawViewBinder
---@field logo UnityEngine.UI.Image
---@field xwCount UnityEngine.GameObject
---@field costTips UnityEngine.UI.Text
---@field okText UnityEngine.UI.Text
---@field againText UnityEngine.UI.Text
---@field againButton UnityEngine.GameObject
---@field oKButton UnityEngine.GameObject
function M:OnBindVariable()
    ---@type NewbieRoleGiveAwayDrawViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    self.drawBinders = {};
    for i, v in pairs(self.uiElemsBinder.rewards) do
        self.drawBinders[i] = CommonHelper.GetUIElemBinder(v);
    end
    ---@type BagpackModel
    self.bagPackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack);
    ---@type PlayerModel
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player);
    ---@type NewbieRoleGiveAwayModel
    self.newbieRoleModel = GameModules.ModelMgr:GetModel(EModelType.NewbieRoleGiveAwayModel);
end

function M:OnShow(data)
    self.timerTable = TimerTable.new()
    self.drawType = 1;
    if #data > 1 then
        self.drawType = 2;
    end
    self.isOpenAnim = csharp.PlayerPrefs.GetInt(PrefsKey.rolegiveaway_openanim,1);
    self:PlayEffect();
    ---@type GiftRoleDraw[]
    self.curDrawData = data;
    self:UpdateCoinData();
    if #data > 1 then
        self.uiElemsBinder.costTotal.text = 50;
    else
        self.uiElemsBinder.costTotal.text = 10;
    end
    self:ShowRole();
    self:ShowDrawInfo();
end

function M:PlayEffect()
    if self.drawType == 1 then
        if self.isOpenAnim == 1 then
            self.uiElemsBinder.animator:Play("NewbieRoleGiveAwayDraw1",0,0);
        else
            self.uiElemsBinder.animator:Play("NewbieRoleGiveAwayDraw1_Skip",0,0);
        end
    else
        if self.isOpenAnim == 1 then
            self.uiElemsBinder.animator:Play("NewbieRoleGiveAwayDraw5",0,0);
        else
            self.uiElemsBinder.animator:Play("NewbieRoleGiveAwayDraw5_Skip",0,0);
        end
    end
    if self.isOpenAnim == 1 then
        SoundManager.Play("act_rolegiveaway_draw",SoundType.UI,false);
        self.timerTable:Append(function()
            SoundManager.Play(EnumDefine.SoundName.GameResultSingle, SoundType.UI,false)
        end,3.5,1);
    else
        SoundManager.Play(EnumDefine.SoundName.GameResultSingle, SoundType.UI,false)
    end
    self.uiElemsBinder.animator:Update(0);
end

function M:ShowRole()

end

function M:ShowDrawInfo()
    for i, v in pairs(self.drawBinders) do
        if self.curDrawData[i] then
            local data = self.curDrawData[i]
            self.uiElemsBinder.rewards[i]:SetActive(true)
            local item_cfg = Configuration.item_config[data.awards[1].itemId]
            v.xwCount.text = data.awards[1].count
            v.icon.sprite = UIHelper.LoadItemIcon(item_cfg,1,self.uiResLoaderCmptCache)
            v.icon:SetNativeSize();
            local lv = self.newbieRoleModel:getEventLevel(data.id);
            v.eventBg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("NewbieRoleGiveAwayDraw", "eventBg_"..lv)
            v.eventBg:SetNativeSize();
            v.eventLv.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("NewbieRoleGiveAwayDraw", "eventLevel_"..lv)
            v.eventLv:SetNativeSize();
            v.eventName.text = i18NStr["freechar_memory_title_"..data.id];
            v.icon_new:SetActive(data.isNew==true);
            v.animRoot:Update(0);
        else
            self.uiElemsBinder.rewards[i]:SetActive(false)
        end
    end
end

--订阅事件
function M:OnInitEvent()
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.oKButton,self.OnClickClose)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.againButton,self.OnAgainDraw)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.dbButton,self.OnClickCurrency)
    Event.AddSelfListener(self,NetEvt.cmd_refresh_currency,self.OnCMDRefreshCurrency)
    Event.AddSelfListener(self,NetEvt.userItemList,self.OnCMDRefreshCurrency)
    Event.AddSelfListener(self,NetEvt.giftRoleDraw,self.OnGiftDraw)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.skip, self.OnSkipEffect)
    for i, v in pairs(self.drawBinders) do
        UITools.AddSelfClickHandle(self,v.eventBg.gameObject,self.OnClickEvent,i)
    end
end

function M:OnClickCurrency(go)
    local pos = go.transform.position
    pos.y = pos.y - 0.05
    pos.x = pos.x - 0.15;
    UIHelper.ShowView(UIViewDef.RTDirectTips, i18NStr["item_des_"..EnumDefine.ItemID.RoleGiveAwayGM], pos)
end

function M:OnSkipEffect()
    if self.drawType == 1 then
        self.uiElemsBinder.animator:Play("NewbieRoleGiveAwayDraw1_Skip",0,1);
    else
        self.uiElemsBinder.animator:Play("NewbieRoleGiveAwayDraw5_Skip",0,1);
    end
    SoundManager.StopAudioByName("act_rolegiveaway_draw");
    SoundManager.Play(EnumDefine.SoundName.GameResultSingle, SoundType.UI,false)
    self.timerTable:Clear();
    Event.Brocast(InternalEvt.roleGivaAwaySkipEffect)
end

function M:OnClickEvent(go,index)
    local data = self.curDrawData[index];
    UIHelper.ShowView(UIViewDef.NewbieRoleGiveAwayEvents,data.id)
end

function M:OnCMDRefreshCurrency(data)
    self:UpdateCoinData();
end

function M:UpdateCoinData()
    self.curGMCount = self.bagPackModel:GetItemNum(EnumDefine.ItemID.RoleGiveAwayGM)
    self.curJJCount = self.bagPackModel:GetItemNum(EnumDefine.ItemID.RoleGiveAwayJJ)
    self.uiElemsBinder.xwCount.text = self.curGMCount;
    self:RefreshJJInfo();
end

function M:RefreshJJInfo()
    local isOwn = self.playerModel:CheckRoleIsOwn(self.newbieRoleModel.exchangeRoleId)
    if isOwn then
        self.uiElemsBinder.costTips.text = string.format(i18NStr.freechar_result_3,self.curJJCount)
    else
        if self.curJJCount >= self.newbieRoleModel.curExchangeRoleCost then
            self.uiElemsBinder.costTips.text = string.format(i18NStr.freechar_result_2,self.curJJCount)
        else
            self.uiElemsBinder.costTips.text = string.format(i18NStr.freechar_result_1,self.newbieRoleModel.curExchangeRoleCost-self.curJJCount)
        end
    end
end

function M:OnAgainDraw()
    if self.isOpenAnim == 1 then
        local type = self.drawType == 2 and 1 or 0;
        Event.Brocast(InternalEvt.roleGivaAwayAgainDraw,type)
        self:Close();
    else
        if self.drawType == 1 then
            self:OnClickDrawOneButton();
        else
            self:OnClickDrawFiveButton();
        end
    end

end

function M:OnClickDrawFiveButton()
    CommonHelper.GameFlowLog("kongchan_main_draw5")
    if self.curGMCount >= self.newbieRoleModel.oneDrawCost*5 then
        self.newbieRoleModel:giftRoleDraw(1,1)
    else
        CommonHelper.ShowTips(i18NStr.freechar_insufficient_tips)
    end
end

function M:OnClickDrawOneButton()
    CommonHelper.GameFlowLog("kongchan_main_draw1")
    if self.curGMCount >= self.newbieRoleModel.oneDrawCost then
        self.newbieRoleModel:giftRoleDraw(0,1)
    else
        CommonHelper.ShowTips(i18NStr.freechar_insufficient_tips)
    end
end

function M:OnGiftDraw(data,req_data)
    if req_data.from ~= 1 then
        return;
    end
    self.curDrawData = data
    self:PlayEffect();
    self:UpdateCoinData();
    self:ShowDrawInfo();
    self.bagPackModel:userItemList(EnumDefine.ItemType.Currency, {EnumDefine.ItemID.RoleGiveAwayJJ, EnumDefine.ItemID.RoleGiveAwayGM})
end

function M:OnClickClose()
    self:Close()
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    if self.timerTable then
        self.timerTable:Clear();
        self.timerTable = nil
    end
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M
