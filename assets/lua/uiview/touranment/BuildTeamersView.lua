--[[
    %@des
]]
--local TimerTable = require "Common/TimerTable"
--local SimpleListView = require "UIView.Common.SimpleListView"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class BuildTeamersViewBinder
---@field listView UnityEngine.UI.ListView
---@field mask UnityEngine.GameObject
---@field title UnityEngine.UI.Text
---@field animator UnityEngine.Animator
function M:OnBindVariable()
    ---@type BuildTeamersViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type MatchModel
    self.matchModel = GameModules.ModelMgr:GetModel(EModelType.Match)

    self.rank_list_view = UIListView.new(self.uiElemsBinder.listView, self.OnInitRankItem, self.OnUpdateRankItem, self)
    self.rankType = nil
end

function M:OnShow(classifyID, userID ,matchID, teamID,rankType)
    --self.timerTable = TimerTable.new()
    local matchID = matchID
    self.rankType = rankType
    if nil == matchID then
        local cur_enter_build_data = self.matchModel:GetCurBuildData()
        matchID = cur_enter_build_data.matchID
    end
    self.matchModel:selfTeamDetail(classifyID, userID ,matchID, teamID)
end

--订阅事件
function M:OnInitEvent()
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.mask, self.OnClickClose)

    Event.AddSelfListener(self, NetEvt.selfTeamDetail, self.OnRefershData)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnRefershData(datas)
    self.rank_list_view:UpdateListData(datas.userList)
end


function M:OnInitRankItem(itemGo)
    local item_info = {}
    local elemsBinder = CommonHelper.GetUIElemBinder(itemGo)
    item_info.elemsBinder = elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.body, self.OnClickItemInfo, item_info)
    return item_info
end

function M:OnClickItemInfo(go,item_info)
    UIHelper.ShowView(UIViewDef.PersonalPopup, item_info.data.userID,4)
end

---@param data
function M:OnUpdateRankItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    elemsBinder.teamName.text = data_idx == 1 and i18NStr.CUSTOM_TEAM_MANAGE_CAPTIAN or  i18NStr.CUSTOM_TEAM_MANAGE_MEMBER
    if data_idx % 2 == 0 then
        elemsBinder.bg.gameObject:SetActive(false)
    else
        elemsBinder.bg.gameObject:SetActive(true)
    end
    elemsBinder.headImg.sprite = UIHelper.LoadCustomHead(data.headID,data.roleID, data.skinID,data.model, self.uiResLoaderCmptCache)
    CommonHelper.SetAvatarFrame(data.profileFrameId,elemsBinder.frame)
    --elemsBinder.nameTxt.text = CommonHelper.GetPlayerNickNameEx(EnumDefine.LiveType.Rank,data)
    local playerName = CommonHelper.GetPlayerNickNameEx(EnumDefine.LiveType.Rank,data)
    UIHelper.SetCommNameTagShow(elemsBinder.commNameShow,self.uiResLoaderCmptCache,playerName,data.userTag,EnumDefine.NameTagLayoutType.Left)
    if self.rankType == 4 or self.rankType == 2 then
        elemsBinder.val.text = data.rankScore
    else
        elemsBinder.val.text = data.rankScore / 10
    end

    UIHelper.LoadRankedIcon(elemsBinder.titleIcon4,data.stageLevelMap["3"], 3,self.uiResLoaderCmptCache)
    UIHelper.LoadRankedIcon(elemsBinder.titleIcon3,data.stageLevelMap["4"], 4,self.uiResLoaderCmptCache)
    --[[if self.isShowAnimator and self.animatorPlayNum and self.animatorPlayNum <= 5 then
        elemsBinder.itemRootRect.gameObject:SetActive(false)
        self.timerTable:Append(function()
            if nil == elemsBinder.animation then
                return
            end
            elemsBinder.animation.enabled = true
            elemsBinder.itemRootRect.gameObject:SetActive(true)
            elemsBinder.animation:Play("ItemRoot",0,0)
        end,self.animatorDelayTime,1)
        self.animatorDelayTime = self.animatorDelayTime + 0.02
        self.animatorPlayNum = self.animatorPlayNum + 1
    else
        elemsBinder.itemRootRect.gameObject:SetActive(true)
    end]]
end

function M:OnClose()
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M
