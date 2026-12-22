--[[
    %@des
]]
local TimerTable = require "Common/TimerTable"
local SimpleListView = require "UIView.Common.SimpleListView"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)
local taskActionToRankIcon = {
    [1051] = "ranked_3",
    [1053] = "ranked_5",
    [1055] = "ranked_7",
    [1057] = "ranked_9",
    [1063] = "ranked_11",
}
function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class NewbieAreaMajhongUpgradePractiseViewBinder
---@field img UnityEngine.UI.Image
---@field title UnityEngine.UI.Text
---@field targetText UnityEngine.UI.Text
---@field practice UnityEngine.RectTransform
---@field targets UnityEngine.RectTransform
---@field targetItem UnityEngine.GameObject
---@field practiceitem UnityEngine.GameObject
function M:OnBindVariable()
    ---@type NewbieAreaMajhongUpgradePractiseViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type NewbieAreaModel
    self.newbieAreaModel = GameModules.ModelMgr:GetModel(EModelType.NewbieAreaModel)
    self.taskList1 =  SimpleListView.new(self.uiElemsBinder.practice, self.uiElemsBinder.practiceitem, self.OnInitPracticeItem, self.OnUpdatePracticeItem, self)
    self.taskList2 =  SimpleListView.new(self.uiElemsBinder.targets, self.uiElemsBinder.targetItem, self.OnInitTargetItem, self.OnUpdateTargetItem, self)
    self.timerTable = TimerTable.new()
end

function M:OnShow(idx,isFirstShow)
    self.isFirstShow = isFirstShow
    if self.newbieAreaModel:GetPromoteData() then
        local isPlayItem = self.taskList1.dataCount and self.taskList1.dataCount > 0 ;
        self:RefreshView();
        if isPlayItem then--已有数据才播放
            self:PlayItemAnim();
        end
    else
        self.newbieAreaModel:newerPromoteInfo();
    end
    self:PlayAnim();
    CommonHelper.GameFlowLog("newby_main_mahjong_view",idx-1)
end

function M:PlayAnim()
    self.uiElemsBinder.animRoot:SetActive(true);
    if self.isFirstShow then
        self.uiElemsBinder.animator:Play("NAMUP_Child",0,0);
    else
        self.uiElemsBinder.animator:Play("NAMUP",0,0);
    end
    self.isFirstShow = false;
end

function M:PlayItemAnim()
    local item_go_2_data1 = self.taskList1.item_go_2_data;
    local item_go_2_data2 = self.taskList2.item_go_2_data;
    for i, item_info in pairs(item_go_2_data1) do
        item_info.elemsBinder.root:SetActive(false)
        self.timerTable:Append(function()
            item_info.elemsBinder.root:SetActive(true)
            item_info.elemsBinder.animator:Play("ItemIn2",0,0);
        end,0.1+item_info.data_idx*0.05,1);
    end
    for i, item_info in pairs(item_go_2_data2) do
        item_info.elemsBinder.root:SetActive(false)
        self.timerTable:Append(function()
            item_info.elemsBinder.root:SetActive(true)
            item_info.elemsBinder.animator:Play("ItemIn1",0,0);
        end,0.1+item_info.data_idx*0.05,1);
    end
end

function M:OnInitPracticeItem(item_info,param,index)
    UITools.AddSelfClickHandleSafe(self,item_info.elemsBinder.gobutton,self.OnTaskGo,item_info);
    UITools.AddSelfClickHandleSafe(self,item_info.elemsBinder.claimbutton,self.OnTaskClaim,item_info);
    UITools.AddSelfClickHandleSafe(self,item_info.elemsBinder.frame,self.OnTaskReward,item_info);
    item_info.elemsBinder.root:SetActive(false)
    local currentAni = self.uiElemsBinder.animator:GetCurrentAnimatorStateInfo(0);
    local baseTime = 0.1;
    if currentAni:IsName("NAMUP_Child") then
        baseTime = 0.57;
    end
    self.timerTable:Append(function()
        item_info.elemsBinder.root:SetActive(true)
        item_info.elemsBinder.animator:Play("ItemIn2",0,0);
    end,baseTime+index*0.05,1);
end
---@param data TaskProgress
function M:OnUpdatePracticeItem(item_info, data, data_idx )
    local elemsBinder = item_info.elemsBinder
    elemsBinder.desc.text = i18NStr["newcomer_Mahjong_tab5_mission_"..data_idx]
    elemsBinder.progress.text = data.times.."/"..data.awardTimes
    elemsBinder.claim:SetActive(false)
    elemsBinder.done:SetActive(false)
    elemsBinder.gobutton:SetActive(false)
    elemsBinder.claimbutton:SetActive(false)
    if data.status == EnumDefine.TaskStatus.Finish then
        elemsBinder.claim:SetActive(true)
        elemsBinder.claimbutton:SetActive(true)
    elseif data.status == EnumDefine.TaskStatus.Received then
        elemsBinder.done:SetActive(true)
    else
        elemsBinder.gobutton:SetActive(true)
    end
    local award = data.award[1];
    elemsBinder.num.text = tostring(award.count)
    local cfg = Configuration.item_config[award.itemId];
    elemsBinder.icon.sprite = UIHelper.LoadItemIcon(cfg,1,self.uiResLoaderCmptCache)
    elemsBinder.icon:SetNativeSize()
end

function M:OnInitTargetItem(item_info,param,index)
    UITools.AddSelfClickHandleSafe(self,item_info.elemsBinder.gobutton,self.OnTaskGo,item_info);
    UITools.AddSelfClickHandleSafe(self,item_info.elemsBinder.claimbutton,self.OnTaskClaim,item_info);
    UITools.AddSelfClickHandleSafe(self,item_info.elemsBinder.frame,self.OnTaskReward,item_info);
    item_info.elemsBinder.root:SetActive(false)
    local currentAni = self.uiElemsBinder.animator:GetCurrentAnimatorStateInfo(0);
    local baseTime = 0.1;
    if currentAni:IsName("NAMUP_Child") then
        baseTime = 0.37;
    end
    self.timerTable:Append(function()
        item_info.elemsBinder.root:SetActive(true)
        item_info.elemsBinder.animator:Play("ItemIn1",0,0);
    end,baseTime+index*0.05,1);
end

function M:OnTaskReward(go,item_info)
    ---@type TaskProgress
    local data = item_info.data
    CommonHelper.ShowItemTips(go, data.award[1].itemId,data.award[1].category,data.award[1].count)
end

---@param data TaskProgress
function M:OnUpdateTargetItem(item_info, data, data_idx )
    local elemsBinder = item_info.elemsBinder
    elemsBinder.desc.text = i18NStr["newcomer_Mahjong_tab5_mission_"..(data_idx+2)]
    elemsBinder.claim:SetActive(false)
    elemsBinder.done:SetActive(false)
    elemsBinder.gobutton:SetActive(false)
    elemsBinder.claimbutton:SetActive(false)
    if data.status == EnumDefine.TaskStatus.Finish then
        elemsBinder.claim:SetActive(true)
        elemsBinder.claimbutton:SetActive(true)
    elseif data.status == EnumDefine.TaskStatus.Received then
        elemsBinder.done:SetActive(true)
    else
        elemsBinder.gobutton:SetActive(true)
    end
    local award = data.award[1];
    elemsBinder.num.text = tostring(award.count)
    local cfg = Configuration.item_config[award.itemId];
    elemsBinder.icon.sprite = UIHelper.LoadItemIcon(cfg,1,self.uiResLoaderCmptCache)
    elemsBinder.icon:SetNativeSize()
    elemsBinder.ranked.sprite = self.uiResLoaderCmptCache:LoadSprite(EResType.Icon_RankedIcon, taskActionToRankIcon[data.action])
    elemsBinder.ranked:SetNativeSize()
end

function M:OnTaskGo(go,item_info)
    UIHelper.ShowView(UIViewDef.Matching);
    ---@type TaskProgress
    local data = item_info.data
    CommonHelper.GameFlowLog("newby_main_mahjong_tab4_click",data.id);
end
function M:OnTaskClaim(go,item_info)
    ---@type TaskProgress
    local data = item_info.data
    self.newbieAreaModel:newerPromoteReceive(data.id,0,data.award,4)
end

function M:RefreshView()
    local datas = self.newbieAreaModel:GetPromoteData();
    local data = datas[4];
    local tasks1 = {}
    local tasks2 = {}
    for i, v in pairs(data.tasks) do
        if i <=2 then
            table.insert(tasks1, v)
        else
            table.insert(tasks2, v)
        end
    end
    self.taskList1:UpdateListData(tasks1)
    self.taskList2:UpdateListData(tasks2)
end

--订阅事件
function M:OnInitEvent()
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
    Event.AddSelfListener(self,NetEvt.newerPromoteInfo,self.OnNewerPromoteInfo);
end

function M:OnNewerPromoteInfo(data)
    self:RefreshView();
end


--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    self.timerTable:Clear();
end

--界面销毁
function M:OnDestroy()
    if self.timerTable ~= nil then
        self.timerTable:Clear();
        self.timerTable = nil
    end
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M
