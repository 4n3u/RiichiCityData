--[[
    %@des
]]
local TimerTable = require "Common/TimerTable"
local SimpleListView = require "UIView/Common/SimpleListView"
local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class BartendingGameMainViewBinder
---@field ruleBtn UnityEngine.GameObject
---@field tipBtn UnityEngine.GameObject
---@field closeBtn UnityEngine.GameObject
---@field currencyBtn UnityEngine.GameObject
---@field addBtn UnityEngine.GameObject
---@field refershTimeBtn UnityEngine.GameObject
---@field gameBagBtn UnityEngine.GameObject
---@field gameBagBtnRed UnityEngine.GameObject
---@field startBtn UnityEngine.GameObject
---@field refershBtn UnityEngine.GameObject
---@field baseItem UnityEngine.GameObject
---@field exraItem UnityEngine.GameObject
---@field customerItem UnityEngine.GameObject
---@field baseConent UnityEngine.RectTransform
---@field exraConent UnityEngine.RectTransform
---@field customerContent UnityEngine.RectTransform
---@field refershTimeText UnityEngine.UI.Text
---@field gameBagText UnityEngine.UI.Text
---@field startBtnText UnityEngine.UI.Text
---@field currencyNum UnityEngine.UI.Text
---@field currencyViewIcon UnityEngine.UI.Image

function M:OnBindVariable()
    ---@type BartendingGameMainViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    ---@type UIResLoaderComponent
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type BartendingModel
    self.BartendingModel = GameModules.ModelMgr:GetModel(EModelType.BartendingModel)
    ---@type ActivityModel
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    ---@type BagpackModel
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)

    self.task_listView = SimpleListView.new(self.uiElemsBinder.customerContent,self.uiElemsBinder.customerItem, self.OnInitTaskItem, self.OnUpdateTaskItem, self)
    self.base_mat_list = SimpleListView.new(self.uiElemsBinder.baseConent,self.uiElemsBinder.baseItem, self.OnInitMainMatItem, self.OnUpdateMainMatItem, self)
    self.exra_mat_list = SimpleListView.new(self.uiElemsBinder.exraConent,self.uiElemsBinder.exraItem, self.OnInitExtraMatItem, self.OnUpdateExtraMatItem, self)

    self.curSelectMainMap = {}
    self.curSelectExtraList = {}
end

function M:OnShow()
    self.timerTable = TimerTable.new()
    self.BartendingModel:bunnyGirlWineTasks()
    self:OnRefershWineItems()
    self:RefreshCurrency()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.ruleBtn, self.OnClickRuleBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.currencyBtn, self.OnClickCurrencyBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.tipBtn, self.OnClickTipBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.gameBagBtn, self.OnClickGameBagBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.refershTimeBtn, self.OnClickRefershTimeBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.refershBtn, self.OnClickRefershBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.startBtn, self.OnClickStartBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.backBtn, self.OnClickBackBtn)

    Event.AddSelfListener(self, NetEvt.cmd_refresh_currency, self.RefreshCurrency)
    Event.AddSelfListener(self, NetEvt.bunnyGirlBartending, self.OnBunnyGirlBartending)
    Event.AddSelfListener(self, NetEvt.bunnyGirlWineTasks, self.OnBunnyGirlWineTasks)
    Event.AddSelfListener(self, NetEvt.bunnyGirlRefreshWineTasks, self.OnBunnyGirlRefreshWineTasks)
    Event.AddSelfListener(self, NetEvt.bunnyGirlReceiveWineTask, self.OnBunnyGirlReceiveWineTask)

end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:RefreshCurrency()
    local currNum=self.bagpackModel:GetItemNum(EnumDefine.ItemID.BartendCoin)
    self.uiElemsBinder.currencyNum.text=FormatUtil.FormatAmout7(currNum)
end


function M:OnRefershTask()
    local bunnyGirlWineTaskData = self.BartendingModel:GetBunnyGirlWineTaskDatas()
    self.uiElemsBinder.refershTimeText.text = string.format("(%s/%s)", bunnyGirlWineTaskData.refreshCnt, 3)
    self.task_listView:UpdateListData(bunnyGirlWineTaskData.data)

    self.uiElemsBinder.tipsText.text = string.format(i18NStr.activity_bunny_tip_011, bunnyGirlWineTaskData.receiveCnt)
end

function M:OnRefershWineItems()
    if self.baseMatIdsList == nil then
        local bartending_config = Configuration.bartending_config
        self.baseMatIdsList = {}
        self.exraMatIdsList = {}
        for i,v in pairs(bartending_config) do
            if v.type == 2 then
                table.insert(self.baseMatIdsList,v.id)
            elseif v.type == 3 then
                table.insert(self.exraMatIdsList,v.id)
            end
        end
    end
    table.sort(self.baseMatIdsList,function(a, b)
        return a < b
    end)
    table.sort(self.exraMatIdsList,function(a, b)
        return a < b
    end)
    self.base_mat_list:UpdateListData(self.baseMatIdsList)
    self.exra_mat_list:UpdateListData(self.exraMatIdsList)
end

function M:OnBunnyGirlWineTasks()
    self:OnRefershTask()
end

function M:OnBunnyGirlRefreshWineTasks()
    self:OnRefershTask()
end

---@param itemData BunnyGirlWineTaskData
function M:OnUpdateTaskItem(item_info, itemData, data_idx)
    local elemsBinder = item_info.elemsBinder
    ---@type BunnyGirlWineTaskData
    local data = itemData
    elemsBinder.roleHeadImg.sprite = UIHelper.LoadHeadSimple(data.roleId, 0,0, self.uiResLoaderCmptCache)
    local bgStr = data.isCanDo and "left_zuo_item1_di1" or "left_zuo_item1_di2"
    local btnStr = data.isCanDo and "left_zuo_item1_jiedaibutton_image" or "leftbottom_jiuguibutton_di"
    elemsBinder.bg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("BartendingGameMain", bgStr)
    elemsBinder.getBtnImage.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("BartendingGameMain", btnStr)
    local wineStr = "icon_jiweijiu_".. data.unlockId
    elemsBinder.itemIcon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("BartendingGameBag", wineStr)
    elemsBinder.goToBtnText.text = string.format(i18NStr.activity_bunny_btn_010,data.reciviedCnt)
end

function M:OnInitTaskItem(itemInfo)
    local elemsBinder = itemInfo.elemsBinder
    UITools.AddSelfClickHandleSafe(self, elemsBinder.goToBtn, self.OnClickGoToBtn, itemInfo)
end


function M:OnClickGoToBtn(go,item_info)
    CommonHelper.GameFlowLog("activity_bunny_reception_start")
    ---@type BunnyGirlWineTaskData
    local data = item_info.data
    local bunnyGirlWineTasksData = self.BartendingModel:GetBunnyGirlWineTaskDatas()
    if bunnyGirlWineTasksData.receiveCnt <= 0 then
        CommonHelper.ShowTips(i18NStr.activity_bunny_tip_020)
        return
    end
    if data.isCanDo == false then
        CommonHelper.ShowTips(i18NStr.activity_bunny_tip_021)
        return
    end

    if self.isInStory then
        return
    end
    self.isInStory = true
    self.BartendingModel:bunnyGirlReceiveWineTask(data.roleId)
end

function M:OnBunnyGirlReceiveWineTask(req_data,ret_data)
    local storyId = req_data.data
    local storyName = self.BartendingModel:GetStroyNameById(storyId)
    if storyName then
        self.uiElemsBinder.panelAnimator:Play("BGMP_Return",0,0)
        self.timerTable:Append(function()
            CommonHelper.PlayStoryByFileName(storyName,function(chapter_id, is_skip)
                local doneType = is_skip and 2 or 3
                self.BartendingModel:bunnyGirlViewStory(storyId, doneType,true)
                self.isInStory = false
                self.uiElemsBinder.panelAnimator:Play("BGMP_Into",0,0)
            end,true)
        end,0.3,1)
    end
end


function M:OnClickMainItemClick(go,item_info)
    local wineId = item_info.data
    if self.curSelectMainMap[wineId] then
        self.curSelectMainMap[wineId] = nil
    else
        self.curSelectMainMap = {}
        self.curSelectMainMap[wineId] = true
    end
    self.base_mat_list:ReloadDatas()
    --self:OnUpdateMainMatItem(item_info,item_info.data)
end

function M:OnInitMainMatItem(itemInfo)
    local elemsBinder = itemInfo.elemsBinder
    UITools.AddSelfClickHandleSafe(self, elemsBinder.itemClick, self.OnClickMainItemClick, itemInfo)
end

function M:OnUpdateMainMatItem(item_info,data)
    local elemsBinder = item_info.elemsBinder
    local bartendId = item_info.data
    local wineStr = "icon_jidi_".. bartendId
    elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("BartendingGameBag", wineStr)
    elemsBinder.icon:SetNativeSize()
    elemsBinder.itemName.text = i18NStr["activity_bunny_name_"..bartendId]
    local bgStr = self.curSelectMainMap[bartendId] and "right_you_xuanzhong" or "right_you_dikuang"
    elemsBinder.bg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("BartendingGameMain", bgStr)
end

function M:OnClickExtraItemClick(go,item_info)
    local wineId = item_info.data
    for index,selectWineId in pairs(self.curSelectExtraList) do
        if selectWineId == wineId then
            table.remove(self.curSelectExtraList,index)
            self:OnUpdateExtraMatItem(item_info,item_info.data)
            return
        end
    end
    if #self.curSelectExtraList >= 2 then
        table.remove(self.curSelectExtraList,1)
    end
    table.insert(self.curSelectExtraList,wineId)
    self.exra_mat_list:ReloadDatas()
end

function M:OnInitExtraMatItem(itemInfo)
    local elemsBinder = itemInfo.elemsBinder
    UITools.AddSelfClickHandleSafe(self, elemsBinder.itemClick, self.OnClickExtraItemClick, itemInfo)
end

function M:OnUpdateExtraMatItem(item_info)
    local elemsBinder = item_info.elemsBinder
    local bartendId = item_info.data
    local wineStr = "icon_fuliao_".. bartendId
    elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("BartendingGameBag", wineStr)
    elemsBinder.icon:SetNativeSize()
    elemsBinder.itemName.text = i18NStr["activity_bunny_name_"..bartendId]
    local isSelected
    for i,v in pairs(self.curSelectExtraList or {}) do
        if v == bartendId then
            isSelected = true
            break
        end
    end
    local bgStr = isSelected and "right_you_xuanzhong" or "right_you_dikuang"
    elemsBinder.bg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("BartendingGameMain", bgStr)
end

function M:OnClickStartBtn()
    CommonHelper.GameFlowLog("activity_bunny_Modulation_start")
    local baseList = {}
    local otherList = self.curSelectExtraList
    for i,id in pairs(self.curSelectMainMap or {}) do
        table.insert(baseList,i)
    end
    if #baseList < 1 or #otherList < 2 then
        CommonHelper.ShowTips(i18NStr.activity_bunny_tip_022)
        return
    end
    self.BartendingModel:bunnyGirlBartending(baseList[1],otherList)
    self:OnClickRefershBtn()
end

function M:OnBunnyGirlBartending(req_wineId)
    local wineId = req_wineId
    UIHelper.ShowView(UIViewDef.BartendingGame,wineId)
end

function M:OnClickRefershBtn()
    self.curSelectMainMap = {}
    self.curSelectExtraList = {}
    self:OnRefershWineItems()
end

function M:OnClickRefershTimeBtn()
    local data = self.BartendingModel:GetBunnyGirlWineTaskDatas()
    if data.refreshCnt <= 0 then
        CommonHelper.ShowTips(i18NStr.activity_bunny_tip_024)
        return
    end
    self.BartendingModel:bunnyGirlRefreshWineTasks()
end

function M:OnClickGameBagBtn()
    CommonHelper.GameFlowLog("activity_bunny_cabinet_start")
    UIHelper.ShowView(UIViewDef.BartendingGameBag)
end

function M:OnClickCurrencyBtn(go)
    local pos = go.transform.position
    pos.y = pos.y - 0.05
    UIHelper.ShowView(UIViewDef.RTDirectTips, i18NStr["item_des_"..EnumDefine.ItemID.BartendCoin], pos)
end

function M:OnClickRuleBtn()
    UIHelper.ShowView(UIViewDef.BartendingRule)
end

function M:OnClickTipBtn()
    CommonHelper.GameFlowLog("activity_bunny_info_display")
    UIHelper.ShowView(UIViewDef.BartendingGuide)
end

function M:OnClickBackBtn()
    CommonHelper.GameFlowLog("activity_bunny_story_display")
    UIHelper.ShowView(UIViewDef.BartendingBack)
end

function M:OnClickClose()
    self:Close()
end

function M:OnClose()
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    self.isInStory = false
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M
