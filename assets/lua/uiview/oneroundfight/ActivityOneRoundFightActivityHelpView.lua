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
---@class ActivityOneRoundFightActivityHelpViewBinder
---@field animRoot UnityEngine.GameObject
---@field countText UnityEngine.UI.Text
---@field page1 UnityEngine.GameObject
---@field page2 UnityEngine.GameObject
---@field page3 UnityEngine.GameObject
---@field lastbtn UnityEngine.GameObject
---@field nextbtn UnityEngine.GameObject
---@field closeBtn UnityEngine.GameObject
function M:OnBindVariable()
    ---@type ActivityOneRoundFightActivityHelpViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------
local cache_vec2 = Vector2.New(0, 0)
local cache_vec3 = Vector3.New(0,0,0)


local shopTips={
    [1]={"ONE_ROUND_BONUSCHANCE_RULES_1_VoucherMatch","ONE_ROUND_BONUSCHANCE_RULES_1_CoinMatch"},
    [2]="ONE_ROUND_BONUSCHANCE_RULES_2",
    [3]="ONE_ROUND_BONUSCHANCE_RULES_3",
    [4]="ONE_ROUND_BONUSCHANCE_RULES_4"
}


function M:OnInit(viewGo)
    --self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
end
--showType 1：一番券   2：猫头鹰币
function M:OnShow(showType)
    --self.timerTable = TimerTable.new()
    ---@type OneRoundFightModel
    self.oneRoundFightModel = GameModules.ModelMgr:GetModel(EModelType.OneRoundFightModel)
    self.curPage=1
    self.showType=showType ~=nil and showType or 1
    self.page1=CommonHelper.GetUIElemBinder(self.uiElemsBinder.pages[1])
    self.page2=CommonHelper.GetUIElemBinder(self.uiElemsBinder.pages[2])
    self.page3=CommonHelper.GetUIElemBinder(self.uiElemsBinder.pages[3])
    self.data=self.oneRoundFightModel:GetActivityData(showType)
    ---page1---
    self.page1.coutIcon:SetActive(showType==1)
    self.page1.coutIcon2:SetActive(showType==2)
    self.page1.costNum.text=tostring(showType==1 and 50 or 25000)
    ---page2---
    self.page2.itemIcon:SetActive(showType==1)
    self.page2.itemIcon2:SetActive(showType==2)
    self.page2.rewardNum.text = showType==1 and "x30~80" or "x15000~40000"
    ---page3---
    self:ChangeTipsPage(self.curPage)

end

--订阅事件
function M:OnInitEvent()
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.closeBtn,self.OnClickClose)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.lastbtn,self.OnClickLastPage)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.nextbtn,self.OnClickNextPage)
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

function M:ChangeTipsPage(page)
    local pages=  self.uiElemsBinder.pages
    for k,v in pairs(pages) do
        v:SetActive(k == page)
    end
    if page == 1 then
        self.uiElemsBinder.tipsText.text=self.showType==1 and i18NStr[shopTips[1][1]] or i18NStr[shopTips[1][2]]
    else
        self.uiElemsBinder.tipsText.text=i18NStr[shopTips[page]]
    end
    self.uiElemsBinder.countText.text=string.format(i18NStr.ONE_ROUND_BONUSCHANCE_RULES_BONUS,page,#pages)
end

function M:OnClickClose()
    self:Close();
end

function M:OnClickLastPage()
    self.curPage=self.curPage-1
    if self.curPage <= 0 then
        self.curPage= #self.uiElemsBinder.pages
    end
    self:ChangeTipsPage(self.curPage)

end

function M:OnClickNextPage()
    self.curPage=self.curPage+1
    if self.curPage > #self.uiElemsBinder.pages then
        self.curPage=1
    end
    self:ChangeTipsPage(self.curPage)
end


return M
