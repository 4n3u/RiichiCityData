--[[
    %@des
]]
local SimpleListView = require "UIView/Common/SimpleListView"
local UIViewBase = require "Modules/UIView/UIViewBase"

local cache_vec2 = Vector2.New(0, 0)
local M = class(UIViewBase)

function M:ctor()
end

local RankTypeData = {
    [1] = EnumDefine.LeisureModelType.MatchWin,
    [2] = EnumDefine.LeisureModelType.CasualTotal,
    [3] = EnumDefine.LeisureModelType.Bleeding,
    [4] = EnumDefine.LeisureModelType.Seventeen,
    [5] = EnumDefine.LeisureModelType.Taiwan,
    [6] = EnumDefine.LeisureModelType.OneGame,
    [7] = EnumDefine.LeisureModelType.Match,
    --[8] = EnumDefine.LeisureModelType.Command,
}

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class RecordChooseViewBinder
---@field closeBtn ButtonAnimation
---@field titleTxt UnityEngine.UI.Text
---@field okTxt UnityEngine.UI.Text
---@field okbtn ButtonAnimation
---@field canclebtn ButtonAnimation
---@field cancleTxt UnityEngine.UI.Text
---@field curRoleListContent UnityEngine.RectTransform
---@field selectRoleListContent UnityEngine.RectTransform
---@field headItem UnityEngine.GameObject
---@field headItem2 UnityEngine.GameObject
---@field text1 UnityEngine.UI.Text
---@field text2 UnityEngine.UI.Text
---@field tipsText UnityEngine.UI.Text
---@field mask UnityEngine.GameObject
---@field roleChooseSkinPopPanel UnityEngine.GameObject
---@field animator UnityEngine.Animator
function M:OnBindVariable()
    ---@type RecordChooseViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type PlayerModel
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    ---@type table 已拥有的角色list
    self.havedFrameList = nil
    ---@type table 最新选择的角色idMap
    ---@type table 最新选择的角色数量
    self.selectedFrameNum = 0
    self.selectedFrameIdMap = nil
    self.curFrameListContenView = SimpleListView.new(self.uiElemsBinder.curRoleListContent, self.uiElemsBinder.headItem, self.OnInitCurRoleHead, self.OnUpdateCurRoleHead, self)
    self.selectFrameListContenView = SimpleListView.new(self.uiElemsBinder.selectRoleListContent, self.uiElemsBinder.headItem2, self.OnInitSelectRoleHead, self.OnUpdateSelectRoleHead, self)
end

---@param curUserBriefData UserBrief
function M:OnShow(curUserBriefData)
    if nil == curUserBriefData then
        logError("curUserBriefData is nil !!")
        return
    end
    self.curUserBriefData = curUserBriefData
    self.selectedFrameNum = 0
    self.havedFrameList = {}
    self.selectedFrameIdMap = {}
    self.curSelectShowRoleList = {}


    self.casualLevels = self.curUserBriefData.casualLevels
    self.curPersonalRankType = self.curUserBriefData.levelShow[1]
    self.curFrameListContenView:UpdateListData({self.curPersonalRankType})


    for i=1,#RankTypeData do
        local rankType = RankTypeData[i]
        table.insert(self.havedFrameList,rankType)
    end
    self.selectFrameListContenView:UpdateListData(self.havedFrameList)

    local name_trans = self.uiElemsBinder.text1.transform
    local name_trans2 = self.uiElemsBinder.text2.transform
    if LocalizationUtil.GetLanguage() == LanguageType.English then
        name_trans.localEulerAngles = Vector3.New(0, 0, 90)
        name_trans.sizeDelta = Vector2.New(176, 95.0157)

        name_trans2.localEulerAngles = Vector3.New(0, 0, 90)
        name_trans2.sizeDelta = Vector2.New(350, 95.0157)
    else
        name_trans.localEulerAngles = Vector3.New(0, 0, 0)
        name_trans.sizeDelta = Vector2.New(95.0157, 176)

        name_trans2.localEulerAngles = Vector3.New(0, 0, 0)
        name_trans2.sizeDelta = Vector2.New(95.0157, 350)
    end
end


--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
    UITools.AddSelfButtonClick(self,uiElemsBinder.closeBtn,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.mask,self.OnClickClose)
    UITools.AddSelfButtonClick(self,uiElemsBinder.okbtn,self.OnClickOkBtn)
    UITools.AddSelfButtonClick(self,uiElemsBinder.canclebtn,self.OnClickCancleBtn)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end


--region 事件方法
function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnClickOkBtn()
    self.playerModel:updateUserLevelShow({self.curPersonalRankType})
    self:Close()
end

function M:OnClickCancleBtn()
    self:Close()
end
--endregion

function M:LoadRankShowIcon(levelShowType,frameIcon,rankedText)
    local levelShowType = levelShowType
    if levelShowType == EnumDefine.LeisureModelType.MatchWin then
        local championNum = self.curUserBriefData.championNum or 0
        rankedText.text = string.format(i18NStr.PERSONAL_RENEWAL_ACHIEVE_TIMES,championNum)
        frameIcon.sprite = self.uiResLoaderCmptCache:LoadSprite("Icon/LeisureRankedIcon", "ranked_match")
        frameIcon:SetNativeSize()
    else
        local gamePlayType = self.playerModel:TranslateLeisureGameType(levelShowType)
        local casualLevel = self.curUserBriefData.casualLevels[tostring(gamePlayType)]
        if casualLevel then
            rankedText.text = casualLevel.pt..i18NStr.SATGE_RANK_PT
            UIHelper.LoadLeisureRankedIcon(frameIcon,gamePlayType,casualLevel.level,self.uiResLoaderCmptCache)
        end
    end
end


---上半部分头像
function M:OnInitCurRoleHead(item_info,aaa)
    UITools.AddSelfClickHandle(self, item_info.itemGo, self.OnClickTopFrameHead, item_info)
end

function M:OnClickTopFrameHead(go, item_info)
    --CommonHelper.ShowTips("点了没用")
end

function M:OnUpdateCurRoleHead(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    local levelShowType = data
    self:LoadRankShowIcon(levelShowType,elemsBinder.frameIcon,elemsBinder.ptValueText)
end

---下半部分
function M:OnInitSelectRoleHead(item_info)
    --local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, item_info.itemGo, self.OnClickDownFrame, item_info)
end

function M:OnUpdateSelectRoleHead(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    local levelShowType = data
    self:LoadRankShowIcon(levelShowType,elemsBinder.frameIcon,elemsBinder.ptValueText)
    elemsBinder.selectFlag:SetActive(levelShowType == self.curPersonalRankType)
end

function M:OnClickDownFrame(go, item_info)
    local rankType = item_info.data
    if self.curPersonalRankType == rankType then
        return
    end
    self.curPersonalRankType = rankType
    self.curFrameListContenView:UpdateListData({self.curPersonalRankType})
    self.selectFrameListContenView:ReloadDatas()
end


function M:OnClose()
    self.havedFrameList = nil
    self.selectedFrameIdMap = nil
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M
