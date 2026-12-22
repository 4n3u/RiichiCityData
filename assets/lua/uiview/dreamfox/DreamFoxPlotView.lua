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

local cache_vec3 = Vector3.New(0, 0, 0)

local PlotNodeNum = 33

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class DreamFoxPlotViewBinder
---@field ruleBtn UnityEngine.GameObject
---@field tipsBtn UnityEngine.GameObject
---@field closeBtn UnityEngine.GameObject
---@field slider UnityEngine.UI.Slider

function M:OnBindVariable()
    ---@type DreamFoxPlotViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type DreamFoxModel
    self.dreamFoxModel =  GameModules.ModelMgr:GetModel(EModelType.DreamFoxModel)

    self.itemBinders = {}
    for i,itemGo in pairs(self.uiElemsBinder.itemList) do
        local binder = CommonHelper.GetUIElemBinder(itemGo)
        self.itemBinders[i] = binder
    end
    for id, binder in pairs(self.itemBinders) do
        self:InitItem(id,binder)
    end

    self:InitNodePosMap()
    self:InitNodeConentPosMap()
end

function M:OnShow()
    self.dreamFoxModel:anniversary3LevelInfo()
    self.timerTable = TimerTable.new()


    --self:RefershPlotConent()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.ruleBtn, self.OnClickRuleBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.tipsBtn, self.OnClickTipsBtn)

    Event.AddSelfListener(self, NetEvt.anniversary3LevelInfo, self.RefershPlotConent)

    Event.AddSelfListener(self, NetEvt.anniversary3DoneLevel, self.OnDreamFoxUpdateConent)
    Event.AddSelfListener(self, NetEvt.anniversary3ReceiveTaskAward, self.OnDreamFoxUpdateConent)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnDreamFoxUpdateConent()
    --self.isNotRefershPos = true
    self.dreamFoxModel:anniversary3LevelInfo()
end

function M:RefershPlotConent()
    --local curDatas = self:GetDreamFoxPlotInfosTest()
    local curDatas = self.dreamFoxModel:GetDreamFoxPlotInfos()
    self.curDatas = curDatas

    --特殊处理  若是第一个序章都没有开始的情况下，直接点开第一个剧情
    if self.curDatas and self.curDatas[1] and self.curDatas[1].status == EnumDefine.DreamFoxPlotStatu.Doing then
        self:OnClickPlayBtn(nil,1)
        return
    end

    local lockedIndex = 1
    local rewardIndex

    for id=1,PlotNodeNum do
        local plotData = curDatas[id]
        local binder = self.itemBinders[id]
        local isShow = true
        if plotData == nil then
            isShow = false
        elseif plotData.status == EnumDefine.DreamFoxPlotStatu.Black then
            local plotCfg = self.dreamFoxModel:GetPlotCfg(id)
            local isAllPreHaveLock = true
            for _,preFixId in pairs(plotCfg.preFixIds) do
                local preFixPlotData = curDatas[preFixId]
                --前置节点若是全部处于已解锁状态，那么显示黑色
                if preFixPlotData == nil or preFixPlotData.status <= EnumDefine.DreamFoxPlotStatu.Lock then
                    isAllPreHaveLock = false
                    break
                end
            end
            isShow = isAllPreHaveLock
        end
        if plotData and plotData.status > EnumDefine.DreamFoxPlotStatu.Lock then
            if id == 32 then
                local plotData19 = curDatas[19]
                if plotData19.status <= EnumDefine.DreamFoxPlotStatu.Lock then
                    lockedIndex = id
                end
            elseif id == 33 then
                local plotData19 = curDatas[23]
                if plotData19.status <= EnumDefine.DreamFoxPlotStatu.Lock then
                    lockedIndex = id
                end
            else
                lockedIndex = id
            end
        end
        --找到有可能存在的战斗关卡奖励结点
        if isShow and plotData and not rewardIndex then
            local plotCfg = self.dreamFoxModel:GetPlotCfg(id)
            if plotCfg.plotType == EnumDefine.DreamFoxPlotType.Battle and plotData.status == EnumDefine.DreamFoxPlotStatu.Done then
                rewardIndex = id
            end
        end
        self:UpdateItem(plotData,id,binder,isShow)
    end
    self.uiElemsBinder.scrollbarGo:SetActive(lockedIndex >= 4)
    local conentWeight = self.nodeConentPosMap[lockedIndex or 1]
    self.uiElemsBinder.contentRect.sizeDelta = Vector2.New(conentWeight,1080)
    --csharp.Util.ForceRebuildLayoutImmediate(self.uiElemsBinder.contentRect)
    if self.isNotRefershPos then
        self.isNotRefershPos = nil
        return
    end
    local jumpIndex = rewardIndex or lockedIndex
    local jumpConentWeight = self.nodeConentPosMap[jumpIndex or 1]
    self.uiElemsBinder.scrollView.horizontalNormalizedPosition = jumpConentWeight / conentWeight
end

function M:InitNodePosMap()
    self.nodePosMap = {
        [1] = 0,[2] = 0.03,[2] = 0.06,[3] = 0.09,[4] = 0.12,[5] = 0.14,[6] = 0.16,[7] = 0.18,[8] = 0.2,[9] = 0.05,
        [10] = 0,[11] = 0.03,[12] = 0.06,[13] = 0.09,[14] = 0.05,[15] = 0.05,[16] = 0.05,[17] = 0.05,[18] = 0.05,[19] = 0.05,
        [20] = 0,[21] = 0.03,[22] = 0.06,[23] = 0.09,[24] = 0.05,[25] = 0.05,[26] = 0.05,[27] = 0.05,[28] = 0.05,[29] = 0.05,
        [30] = 0,[31] = 0.03,[32] = 0.06,[33] = 0.09
    }
end

function M:InitNodeConentPosMap()
    self.nodeConentPosMap = {
        [1] = 1920,[2] = 1920,[2] = 1920,[3] = 2230,[4] = 2492,[5] = 2733,[6] = 2994,[7] = 3275.3,[8] = 3539.9,[9] = 3824.6,
        [10] = 4434.2,[11] = 4968.1,[12] = 5485.2,[13] = 4968.1,[14] = 5485.2,[15] = 5879.3,[16] = 6407.6,[17] = 6407.6,[18] = 7014.1,[19] = 7371.9,
        [20] = 7908.6,[21] = 7908.6,[22] = 7908.6,[23] = 8434.1,[24] = 8768.2,[25] = 8977,[26] = 9505.9,[27] = 10123.9,[28] = 10123.9,[29] = 10647.3,
        [30] = 11184.6,[31] = 11184.6,[32] = 7900.9,[33] = 7900.9
    }
end


function M:InitItem(id,plotBinder)
    local plotCfg = self.dreamFoxModel:GetPlotCfg(id)
    local plotType = plotCfg.plotType
    local binder
    if plotType == EnumDefine.DreamFoxPlotType.End or plotType == EnumDefine.DreamFoxPlotType.Normal then
        binder = CommonHelper.GetUIElemBinder(plotBinder.plotCoverShow)
        UITools.AddSelfClickHandle(self, binder.playBtn, self.OnClickPlayBtn,id)
        UITools.AddSelfClickHandle(self, binder.rePlayBtn, self.OnClickRePlayBtn,id)
        UITools.AddSelfClickHandle(self, binder.detailsBtn, self.OnClickDetailsBtn,id)
        UITools.AddSelfClickHandle(self, binder.lockBtn, self.OnClickLockBtn,id)
        UITools.AddSelfClickHandle(self, binder.plotCoverImg.gameObject, self.OnClickPlotCover,id)
    elseif plotType == EnumDefine.DreamFoxPlotType.Battle then
        binder = CommonHelper.GetUIElemBinder(plotBinder.plotBattleShow)
        UITools.AddSelfClickHandle(self, binder.playBtn, self.OnClickPlayBtn,id)
        UITools.AddSelfClickHandle(self, binder.rePlayBtn, self.OnClickRePlayBtn,id)
        UITools.AddSelfClickHandle(self, binder.lockBtn, self.OnClickLockBtn,id)
        UITools.AddSelfClickHandle(self, binder.plotBattleImg.gameObject, self.OnClickPlotCover,id)
    elseif plotType == EnumDefine.DreamFoxPlotType.Fire then
        binder = CommonHelper.GetUIElemBinder(plotBinder.plotFireShow)
        UITools.AddSelfClickHandle(self, binder.playBtn, self.OnClickPlayBtn,id)
        UITools.AddSelfClickHandle(self, binder.rePlayBtn, self.OnClickRePlayBtn,id)
        UITools.AddSelfClickHandle(self, binder.lockBtn, self.OnClickLockBtn,id)
        UITools.AddSelfClickHandle(self, binder.plotFireImg.gameObject, self.OnClickPlotCover,id)
    end
    if binder then
        LocalizationUtil.UpdateUILanguage(binder)
    end
end

---@param data DreamFoxPlotInfo
function M:UpdateItem(data,id,plotBinder,isShow)
    if not isShow then
        plotBinder.plotCoverShow.transform.parent.gameObject:SetActive(false)
        return
    end
    plotBinder.plotCoverShow.transform.parent.gameObject:SetActive(true)
    if plotBinder.exraLine then
        local data
        if id == 12 then
            data = self.curDatas[13]
        elseif id == 33 then
            data = self.curDatas[23]
        end
        if data.status >= EnumDefine.DreamFoxPlotStatu.Doing then
            plotBinder.exraLine:SetActive(true)
        else
            plotBinder.exraLine:SetActive(false)
        end
    end
    local plotCfg = self.dreamFoxModel:GetPlotCfg(id)
    local plotType = plotCfg.plotType
    if data == nil or data.status == EnumDefine.DreamFoxPlotStatu.Black then
        plotBinder.plotCoverShow:SetActive(false)
        plotBinder.plotBattleShow:SetActive(false)
        if plotType == EnumDefine.DreamFoxPlotType.Fire then
            plotBinder.plotUnLockShow:SetActive(false)
            plotBinder.plotFireShow:SetActive(true)
            local binder = CommonHelper.GetUIElemBinder(plotBinder.plotFireShow)
            binder.plotFireMask:SetActive(true)
        else
            plotBinder.plotFireShow:SetActive(false)
            plotBinder.plotUnLockShow:SetActive(true)
        end
        return
    end

    plotBinder.plotUnLockShow:SetActive(false)
    local binder
    if plotType == EnumDefine.DreamFoxPlotType.End or plotType == EnumDefine.DreamFoxPlotType.Normal then
        plotBinder.plotCoverShow:SetActive(true)
        binder = CommonHelper.GetUIElemBinder(plotBinder.plotCoverShow)
        binder.playBtn:SetActive(data.status == EnumDefine.DreamFoxPlotStatu.Doing and plotType ~= EnumDefine.DreamFoxPlotType.End)
        binder.detailsBtn:SetActive(plotType == EnumDefine.DreamFoxPlotType.End)
        binder.rePlayBtn:SetActive(data.status == EnumDefine.DreamFoxPlotStatu.Done and plotType == EnumDefine.DreamFoxPlotType.Normal)
        binder.lockBtn:SetActive(data.status <= EnumDefine.DreamFoxPlotStatu.Lock)

        if plotType == EnumDefine.DreamFoxPlotType.End then
            binder.plotCoverImg.sprite = LocalizationUtil.GetLanSprite(plotCfg.plotCoverImgStr, "DreamFox", self.uiResLoaderCmptCache)
        else
            binder.plotCoverImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("DreamFox", plotCfg.plotCoverImgStr)
            if LocalizationUtil.GetLanguage() == LanguageType.English then
                binder.normalImgLayout.localPosition = Vector3.New(39.5,0,0)
            else
                binder.normalImgLayout.localPosition = Vector3.New(-20.2,0,0)
            end
        end
        binder.plotCoverNameText.text = i18NStr[plotCfg.plotName]
        if plotCfg.plotDesc and plotCfg.plotDesc ~= "" then
            binder.plotCoverDescText.text = i18NStr[plotCfg.plotDesc]
        end
        binder.plotCoverLockMask:SetActive(data.status == EnumDefine.DreamFoxPlotStatu.Lock)
        if data.status == EnumDefine.DreamFoxPlotStatu.Lock then
            binder.plotCoverLockText.text = string.format(i18NStr.act_3anniv_time_lock,DateUtil.FormatServerTime(data.openAt))
        end
    elseif plotType == EnumDefine.DreamFoxPlotType.Battle then
        plotBinder.plotBattleShow:SetActive(true)
        binder = CommonHelper.GetUIElemBinder(plotBinder.plotBattleShow)
        binder.rePlayBtn:SetActive(false)
        binder.lockBtn:SetActive(data.status <= EnumDefine.DreamFoxPlotStatu.Lock)
        binder.playBtn:SetActive(data.status == EnumDefine.DreamFoxPlotStatu.Doing)
        binder.plotBattleNameText.text = i18NStr[plotCfg.plotName]

        binder.lockFlag:SetActive(data.status <= EnumDefine.DreamFoxPlotStatu.Doing)
        binder.rewardFlag:SetActive(data.status == EnumDefine.DreamFoxPlotStatu.Done)
        if binder.rewardBg then
            binder.rewardBg:SetActive(data.status == EnumDefine.DreamFoxPlotStatu.Done)
        end
        binder.getedFlag:SetActive(data.status == EnumDefine.DreamFoxPlotStatu.Rewarded)
        binder.numberImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("DreamFoxPlot", "plot_battle_"..plotCfg.stageLevel)
        binder.numberImg:SetNativeSize()
        if data.awardList and data.awardList[1] and data.awardList[1].itemId then
            local category = data.awardList[1].category
            if category == EnumDefine.Category.Title then
                binder.iocn.sprite = self.uiResLoaderCmptCache:LoadTitle(data.awardList[1].itemId)
                binder.iocn:SetNativeSize()
                binder.iocn.transform.localScale = cache_vec3:Set(0.55, 0.55, 0.55)
            else
                local item_cfg = Configuration.item_config[data.awardList[1].itemId]
                binder.iocn.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
                binder.iocn:SetNativeSize()
                binder.iocn.transform.localScale = cache_vec3:Set(0.65, 0.65, 0.65)
            end
        end
    elseif plotType == EnumDefine.DreamFoxPlotType.Fire then
        plotBinder.plotFireShow:SetActive(true)
        binder = CommonHelper.GetUIElemBinder(plotBinder.plotFireShow)
        binder.rePlayBtn:SetActive(data.status == EnumDefine.DreamFoxPlotStatu.Done)
        binder.lockBtn:SetActive(data.status <= EnumDefine.DreamFoxPlotStatu.Lock)
        binder.playBtn:SetActive(data.status == EnumDefine.DreamFoxPlotStatu.Doing)
        binder.plotFireMask:SetActive(data.status <= EnumDefine.DreamFoxPlotStatu.Lock)
    end
end

function M:OnClickPlayBtn(go,id)
    local plotData = self.curDatas[id]
    local plotCfg = self.dreamFoxModel:GetPlotCfg(id)
    if plotData and plotCfg and plotData.status >= EnumDefine.DreamFoxPlotStatu.Doing then
        local plotType = plotCfg.plotType
        local storyId = plotCfg.storyId
        if storyId and storyId > 0 then
            local story_name = "story_" .. storyId
            local story_config = Configuration.GetStoryConfig(story_name)
            local chapter_id = story_config.chapter_id
            CommonHelper.PlayStoryByFileName(story_name,function (chapterId,is_skip)
                local skipType = is_skip and 2 or 3
                local lockPlotId = self.dreamFoxModel:GetPlotLockIdCache()
                if plotData.status >= EnumDefine.DreamFoxPlotStatu.Done then
                    if lockPlotId then
                        self.dreamFoxModel:anniversary3DoneLevel(id,lockPlotId,chapter_id,8010,skipType)
                        self.dreamFoxModel:SetPlotLockIdCache()
                    end
                else
                    self.dreamFoxModel:anniversary3DoneLevel(id,lockPlotId,chapter_id,8010,skipType)
                    self.dreamFoxModel:SetPlotLockIdCache()
                end
                if id == 30 then
                    --如果是看的后日谈，那么领取特别奖励
                    if not self.dreamFoxModel.isReceveEndReward then
                        self.dreamFoxModel.isReceveEndReward = true
                        self.dreamFoxModel:anniversary3ReceiveLevelDone()
                    end
                end
            end,true)
        else
            self:OnClickPlotCover(go,id)
        end
    end
end

function M:OnClickRePlayBtn(go,id)
    self:OnClickPlayBtn(go,id)
end

function M:OnClickDetailsBtn(go,id)
    UIHelper.ShowView(UIViewDef.DreamFoxEndPic,id)
end

function M:OnClickLockBtn(go,id)
    --CommonHelper.ShowTips("未解锁多语言xx")
end

function M:OnClickPlotCover(go,id)
    local plotData = self.curDatas[id]
    local plotCfg = self.dreamFoxModel:GetPlotCfg(id)
    if plotData and plotCfg then
        local plotType = plotCfg.plotType
        if plotData.status <= EnumDefine.DreamFoxPlotStatu.Lock then
            --CommonHelper.ShowTips("未解锁多语言xx")
            if plotType == EnumDefine.DreamFoxPlotType.Fire then
                if id <= 17 then
                    CommonHelper.ShowTips(string.format(i18NStr.act_3anniv_tips_002,"Stage-5"))
                else
                    CommonHelper.ShowTips(string.format(i18NStr.act_3anniv_tips_002,"Stage-6"))
                end
            end
            return
        end
        if plotType == EnumDefine.DreamFoxPlotType.End or plotType == EnumDefine.DreamFoxPlotType.Normal then
            if plotType == EnumDefine.DreamFoxPlotType.End then --结局的话只有两种状态，
                self:OnClickDetailsBtn(go,id)
            else
                self:OnClickPlayBtn(go,id)
            end
        elseif plotType == EnumDefine.DreamFoxPlotType.Battle then
            if plotData.status == EnumDefine.DreamFoxPlotStatu.Doing then
                CommonHelper.GameFlowLog("activity_3rd_story_fight_click",plotCfg.stageLevel)
                UIHelper.ShowView(UIViewDef.DreamFoxTips,plotData)
            elseif plotData.status == EnumDefine.DreamFoxPlotStatu.Done then
                self.dreamFoxModel:anniversary3ReceiveTaskAward(plotData.id,1,plotData.awardList)
            elseif plotData.status == EnumDefine.DreamFoxPlotStatu.Rewarded then
                if plotCfg.id == 15 or plotCfg.id == 19 then
                    CommonHelper.GameFlowLog("activity_3rd_story_fight_click",plotCfg.stageLevel)
                    UIHelper.ShowView(UIViewDef.DreamFoxTips,plotData)
                end
            end
        elseif plotType == EnumDefine.DreamFoxPlotType.Fire then
            self:OnClickPlayBtn(go,id)
        end
    end
end

function M:OnClickClose()
    self.dreamFoxModel:anniversary3Info()
    self:Close()
end

function M:OnClickRuleBtn()
    UIHelper.ShowView(UIViewDef.RogueLikeGameGuide)
end

function M:OnClickTipsBtn()
    UIHelper.ShowView(UIViewDef.DreamFoxRule)
end

function M:OnClose()
end

--界面销毁
function M:OnDestroy()
end


function M:GetDreamFoxPlotInfosTest()
    local data = {
        [1] = {
            id = 1,
            type = 1,
            status = 2,
            openAt = 0,
            awardList = {}
        },
        [2] = {
            id = 2,
            type = 1,
            status = 2,
            openAt = 0,
            awardList = {}
        },
        [3] = {
            id = 3,
            type = 1,
            status = 2,
            openAt = 0,
            awardList = {}
        },
        [4] = {
            id = 4,
            type = 1,
            status = 2,
            openAt = 0,
            awardList = {}
        },
        [5] = {
            id = 5,
            type = 2,
            status = 3,
            openAt = 0,
            awardList = {}
        },
        [6] = {
            id = 6,
            type = 1,
            status = 2,
            openAt = 0,
            awardList = {}
        },
        [7] = {
            id = 7,
            type = 2,
            status = 3,
            openAt = 0,
            awardList = {}
        },
        [8] = {
            id = 8,
            type = 1,
            status = 2,
            openAt = 0,
            awardList = {}
        },
        [9] = {
            id = 9,
            type = 2,
            status = 3,
            openAt = 0,
            awardList = {}
        },
        [10] = {
            id = 10,
            type = 1,
            status = 2,
            openAt = 0,
            awardList = {}
        },
        [11] = {
            id = 11,
            type = 1,
            status = -1,
            openAt = 0,
            awardList = {}
        },
        [12] = {
            id = 12,
            type = 1,
            status = -1,
            openAt = 0,
            awardList = {}
        },
        [13] = {
            id = 13,
            type = 2,
            status = 3,
            openAt = 0,
            awardList = {}
        },
        [14] = {
            id = 14,
            type = 1,
            status = 2,
            openAt = 0,
            awardList = {}
        },
        [15] = {
            id = 15,
            type = 2,
            status = 1,
            openAt = 0,
            awardList = {}
        },
        [16] = {
            id = 16,
            type = 3,
            status = 2,
            openAt = 0,
            awardList = {}
        },
        [17] = {
            id = 17,
            type = 3,
            status = 2,
            openAt = 0,
            awardList = {}
        },
        [18] = {
            id = 18,
            type = 1,
            status = 2,
            openAt = 0,
            awardList = {}
        },
        [19] = {
            id = 19,
            type = 2,
            status = 2,
            openAt = 0,
            awardList = {}
        },
        [20] = {
            id = 20,
            type = 3,
            status = 2,
            openAt = 0,
            awardList = {}
        },
        [21] = {
            id = 21,
            type = 3,
            status = 2,
            openAt = 0,
            awardList = {}
        },
        [22] = {
            id = 22,
            type = 3,
            status = 2,
            openAt = 0,
            awardList = {}
        },
        [23] = {
            id = 23,
            type = 1,
            status = 2,
            openAt = 0,
            awardList = {}
        },
        [24] = {
            id = 24,
            type = 1,
            status = 2,
            openAt = 0,
            awardList = {}
        },
        [25] = {
            id = 25,
            type = 2,
            status = 2,
            openAt = 0,
            awardList = {}
        },
        [26] = {
            id = 26,
            type = 1,
            status = 2,
            openAt = 0,
            awardList = {}
        },
        [27] = {
            id = 27,
            type = 1,
            status = 1,
            openAt = 0,
            awardList = {}
        },
        [28] = {
            id = 28,
            type = 1,
            status = -1,
            openAt = 0,
            awardList = {}
        },
        [29] = {
            id = 29,
            type = 1,
            status = -1,
            openAt = 0,
            awardList = {}
        },
        [30] = {
            id = 30,
            type = 1,
            status = -1,
            openAt = 0,
            awardList = {}
        },
        [31] = {
            id = 31,
            type = 1,
            status = -1,
            openAt = 0,
            awardList = {}
        },
        [32] = {
            id = 32,
            type = 1,
            status = -1,
            openAt = 0,
            awardList = {}
        },
        [33] = {
            id = 33,
            type = 1,
            status = -1,
            openAt = 0,
            awardList = {}
        },
    }
    return data
end


function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M
