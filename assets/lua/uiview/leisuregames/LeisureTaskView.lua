--[[
    %@des
]]
--local TimerTable = require "Common/TimerTable"
local SimpleListView = require "UIView.Common.SimpleListView"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
local MultiToggleComp =  require "UIView.Common.MultiToggleComp"
local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)

local tab_clolors = {
    Color.New(88 / 255, 140 / 255, 191 / 255, 1),
    Color.New(1, 1, 1, 1),
}


local task_txt_colors = {
    [1] = Color.New(107 / 255, 74 / 255, 34 / 255, 1),
    [2] = Color.New(46 / 255, 69 / 255, 100 / 255, 1),
    [3] = Color.New(102 / 255, 120 / 255, 145 / 255, 1),
}

local jump_map =
{
    [EnumDefine.LeisureModelType.CasualTotal] = UIViewDef.LeisureBleed,
    [EnumDefine.LeisureModelType.Bleeding] = UIViewDef.LeisureBleed,
    [EnumDefine.LeisureModelType.Seventeen] = UIViewDef.LeisureSeventeen,
    [EnumDefine.LeisureModelType.Taiwan] = UIViewDef.TaiwanMahjongEnter,
    [EnumDefine.LeisureModelType.OneGame] = UIViewDef.ActivityOneRoundFight,
    [EnumDefine.LeisureModelType.Match] = UIViewDef.TournamentOffice,
    --[EnumDefine.LeisureModelType.Command] = UIViewDef.LeisureDirectiveWar,
}


local tranform_map = {
    [1] = EnumDefine.LeisureModelType.CasualTotal,
    [2] = EnumDefine.LeisureModelType.Bleeding,
    [4] = EnumDefine.LeisureModelType.Seventeen,
    [5] = EnumDefine.LeisureModelType.Taiwan,
    [3] = EnumDefine.LeisureModelType.OneGame,
    [6] = EnumDefine.LeisureModelType.Match,
    --[7] = EnumDefine.LeisureModelType.Command,
}


local TabNames = {i18NStr.PERSONAL_RENEWAL_ACHIEVE_NAME_0,i18NStr.PERSONAL_RENEWAL_ACHIEVE_NAME_1,
                      i18NStr.PERSONAL_RENEWAL_ACHIEVE_NAME_4,i18NStr.PERSONAL_RENEWAL_ACHIEVE_NAME_2,
                      i18NStr.PERSONAL_RENEWAL_ACHIEVE_NAME_3,i18NStr.PERSONAL_RENEWAL_ACHIEVE_NAME_5,
                      }--i18NStr.PERSONAL_RENEWAL_ACHIEVE_NAME_6,

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class LeisureTaskViewBinder
---@field closeBtn ButtonAnimation
---@field tabList UnityEngine.RectTransform
---@field tab UnityEngine.GameObject
---@field tabShow UnityEngine.UI.ScrollRect
---@field childTrans UnityEngine.RectTransform
---@field titleTxt UnityEngine.UI.Text
---@field mask UnityEngine.GameObject
---@field content UnityEngine.RectTransform
---@field taskItem UnityEngine.GameObject
---@field animator UnityEngine.Animator
function M:OnBindVariable()
    ---@type LeisureTaskViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    ---@type RedTreeModel
    self.redTreeModel = GameModules.ModelMgr:GetModel(EModelType.RedTreeModel)
    ---@type PlayerModel
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)

    self.taskList = SimpleListView.new(self.uiElemsBinder.content, self.uiElemsBinder.taskItem, self.OnInitTaskItem, self.OnUpdateTaskItem, self)

    local tabCount = #TabNames
    local tabList = {}
    for i=1,tabCount do
        local tabGo
        if i == 1 then
            tabGo = self.uiElemsBinder.tab
        else
            tabGo = FunctionUtil.newObject(self.uiElemsBinder.tab, self.uiElemsBinder.tabList)
        end
        local tabBinder = CommonHelper.GetUIElemBinder(tabGo)
        local rankType = tranform_map[i]
        local redPath = CommonHelper.GetRedFullName({RedEnumDefine.RedName.HallLeisureRewardTab,rankType})
        self:RegisterRed(redPath,tabBinder.commRedPoint)
        table.insert(tabList,tabGo)
    end
    self.tab_comp = MultiToggleComp.new(tabList, self.tabType, tab_clolors, self.OnTabChange, self)
    self.tab_comp:UpdateName(TabNames,tabCount)
end


function M:OnShow(tabType)
    if tabType == nil then
        tabType = 1
    end
    self.tabType = tabType
    self.playerModel:userCasualProgress()
end

--订阅事件
function M:OnInitEvent()
    UITools.AddSelfButtonClick(self,self.uiElemsBinder.closeBtn,self.OnClickClose)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.mask,self.OnClickClose)

    Event.AddSelfListener(self, NetEvt.userCasualProgress, self.OnUserCasualProgress)
    Event.AddSelfListener(self, NetEvt.userCasualReceive, self.OnUserCasualReceive)
end

function M:OnUserCasualProgress()
    self:OnTabChange(self.tabType)
end

function M:OnUserCasualReceive()
    self.playerModel:userCasualProgress()
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnTabChange(index)
    self.tabType = index
    local rankType = tranform_map[self.tabType]
    local taskDatas = self.playerModel:GetLeisureProgressData()
    local showTaskDatas = {}
    for i,taskData in pairs(taskDatas) do
        if taskData.tabId == rankType then
            table.insert(showTaskDatas,taskData)
        end
    end
    local sortTaskData = self:SortTask(showTaskDatas)
    self.taskList:UpdateListData(sortTaskData)
end


function M:SortTask(task_list_data)
    local task_status_sort_num =
    {
        [EnumDefine.TaskStatus.Finish] = 1,
        [EnumDefine.TaskStatus.Doing] = 2,
        [EnumDefine.TaskStatus.Todo] = 3,
        [EnumDefine.TaskStatus.Lock] = 4,
        [EnumDefine.TaskStatus.Received] = 5,
    }
    table.sort(task_list_data,function(a,b)
        if a.status ~= b.status then
            return task_status_sort_num[a.status] < task_status_sort_num[b.status]
        else
            return a.id < b.id
        end
    end)
    return task_list_data
end

function M:OnInitTaskItem(item_info)
    local elemsBinder = item_info.elemsBinder
    elemsBinder.receiveTxt.text = i18NStr.TASK_STATUS_RECEIVE
    elemsBinder.receivedTxt.text = i18NStr.TASK_STATUS_RECEIVED
    elemsBinder.goToTxt.text = i18NStr.TASK_STATUS_GOTO
    UITools.AddSelfButtonClick(self, elemsBinder.receiveBtn, self.OnClickReceiveBtn, item_info)
    UITools.AddSelfButtonClick(self, elemsBinder.goToBtn, self.OnClickGoToBtn, item_info)
end

function M:OnClickReceiveBtn(go, item_info, type)
    local data = item_info.data
    self.playerModel:userCasualReceive(data.id)
end

function M:OnClickGoToBtn(go, item_info,type)
    local data = item_info.data
    local taskType = data.tabId
    local jumpPanelName = jump_map[taskType]
    if jumpPanelName then
        UIHelper.ShowView(jumpPanelName)
        self:Close()
    end
end

function M:OnUpdateTaskItem(item_info, data, data_idx, type)
    local elemsBinder = item_info.elemsBinder
    elemsBinder.taskTxt.text = i18NStr[string.format("task_%s", data.action)]
    elemsBinder.progressTxt.text = string.format("%s/%s", data.times, data.awardTimes)
    local progress =  (data.times / data.awardTimes)
    if progress > 1 then
        progress = 1
    end
    local bg_sprite_name = "task_di1"

    local txt_color
    if data.status == EnumDefine.TaskStatus.Finish then
        bg_sprite_name = "task_di1"
        elemsBinder.receiveBtn.gameObject:SetActive(true)
        elemsBinder.receivedBtn.gameObject:SetActive(false)
        elemsBinder.goToBtn.gameObject:SetActive(false)
        txt_color = task_txt_colors[1]
    elseif data.status == EnumDefine.TaskStatus.Received then
        bg_sprite_name = "task_di2"
        elemsBinder.receiveBtn.gameObject:SetActive(false)
        elemsBinder.receivedBtn.gameObject:SetActive(true)
        elemsBinder.goToBtn.gameObject:SetActive(false)
        txt_color = task_txt_colors[3]
    else
        bg_sprite_name = "task_di2"
        elemsBinder.goToBtn.gameObject:SetActive(true)
        elemsBinder.receiveBtn.gameObject:SetActive(false)
        elemsBinder.receivedBtn.gameObject:SetActive(false)
        txt_color = task_txt_colors[2]
    end
    if elemsBinder.bg then
        elemsBinder.bg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("LeisureGames", bg_sprite_name)
    end
    elemsBinder.taskTxt.color = txt_color
    elemsBinder.progressTxt.color = txt_color
    elemsBinder.progress.rectTransform.sizeDelta = Vector2.New(532 * progress,14)
    local award_len = #data.awards
    for idx = 1, award_len do
        local awardGo = UIHelper.GetChildObj(elemsBinder.awardContent, elemsBinder.goodsItem, idx)
        local awardBinder = CommonHelper.GetUIElemBinder(awardGo)
        ItemHelper.UpdateItemData(awardBinder, data.awards[idx], self.uiResLoaderCmptCache)
        awardBinder.receivedMask:SetActive(data.status == EnumDefine.TaskStatus.Received)
        UITools.RemoveSelfClickHandle(self, awardGo)
        UITools.AddSelfClickHandle(self, awardGo, self.OnClickAward, data.awards[idx])
    end
    UIHelper.HideLeftObj(elemsBinder.awardContent, award_len)
end

function M:OnClickAward(go, data)
    local category = data.category
    if category == nil or category == EnumDefine.Category.Item then
        UIHelper.ShowView(UIViewDef.ItemTips, data, go.transform.position)
    elseif category == EnumDefine.Category.Title then
        local itemID = data.itemID
        if itemID == nil then
            --某些接口命名不统一
            itemID = data.itemId
        end
        UIHelper.ShowView(UIViewDef.TitleTipsPanel, itemID, go.transform.position)
    end
end


function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(0.5)
end

function M:OnClose()
    self.tabType = 1
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    TabNames = {i18NStr.PERSONAL_RENEWAL_ACHIEVE_NAME_0,i18NStr.PERSONAL_RENEWAL_ACHIEVE_NAME_1,
                i18NStr.PERSONAL_RENEWAL_ACHIEVE_NAME_4,i18NStr.PERSONAL_RENEWAL_ACHIEVE_NAME_2,
                i18NStr.PERSONAL_RENEWAL_ACHIEVE_NAME_3,i18NStr.PERSONAL_RENEWAL_ACHIEVE_NAME_5,
                }--i18NStr.PERSONAL_RENEWAL_ACHIEVE_NAME_6,
    if TabNames then
        self.tab_comp:UpdateName(TabNames)
    end
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
    self.uiElemsBinder.titleTxt = i18NStr.ACT_WV_REWARDS_1
end

return M
