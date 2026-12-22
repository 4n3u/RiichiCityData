--[[
    %@des
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local M          = class(UIViewBase)

function M:ctor()

end

--------------------------------------------------------------------
function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.player_count = 4
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.topShowBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.rTPanel)
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    self.redDotModel = GameModules.ModelMgr:GetModel(EModelType.RedDotModel)
    self.four_stage  = 0
    self.three_stage = 0
    self.ready_trigger = false
end

function M:OnShow()
    local uiElemsBinder = self.uiElemsBinder
    local user_base_data = self.playerModel:GetHomeUserBaseData(4)
    if user_base_data ~= nil then
        self.four_stage = user_base_data.stageLevel
    end
    user_base_data = self.playerModel:GetHomeUserBaseData(3)
    if user_base_data ~= nil then
        self.three_stage = user_base_data.stageLevel
    end
    self:RefreshInfo()
    UIHelper.LoadRankedIcon(uiElemsBinder.rankedIcon,self.four_stage, self.player_count,self.uiResLoaderCmptCache)



end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    local topBidner = self.topShowBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.playerCount, self.OnClickPlayerCount)
    UITools.AddSelfClickHandle(self, topBidner.stageBg, self.OnClickStageBg)
    Event.AddSelfListener(self, NetEvt.stageRank, self.OnStageRank)
    Event.AddSelfListener(self, InternalEvt.on_guide_trigger_end, self.OnGuideTriggerEnd)
    
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end


function M:OnClose()

    if self.ready_trigger then
        Event.Brocast(InternalEvt.promotion_close_callback)
    end
end

function M:OnStageRank()
    
end
function M:OnGuideTriggerEnd(stage)
    local state2 = self.redDotModel:GetRedDotState(EnumDefine.RedPointEnum.NewerStageSelectPoint)
    if stage == 4000 and state2 then
        self.ready_trigger = true
    end
end

function M:OnClickClose()
    self:Close()
end

function M:OnClickPlayerCount()
    local uiElemsBinder = self.uiElemsBinder
    self.player_count = self.player_count == 4 and 3 or 4
    uiElemsBinder.personNumText.text = self.player_count == 4 and i18NStr.RANK_4Players2 or i18NStr.RANK_3Players2
    self:RefreshInfo()
    CommonHelper.GameFlowLog("match_dan_display",self.player_count)
end

function M:RefreshInfo()
    local uiElemsBinder = self.uiElemsBinder
    local aim_go = nil
    local aim_lv = 0
    if self.player_count == 4 then
        aim_lv = math.min(21,self.four_stage)
        aim_go = uiElemsBinder.ranks[aim_lv]
        UIHelper.LoadRankedIcon(uiElemsBinder.rankedIcon,self.four_stage, self.player_count,self.uiResLoaderCmptCache)
    else
        aim_lv =  math.min(21,self.three_stage)
        UIHelper.LoadRankedIcon(uiElemsBinder.rankedIcon,self.three_stage, self.player_count,self.uiResLoaderCmptCache)
        aim_go = uiElemsBinder.ranks[aim_lv]
    end

    local user_base_data = self.playerModel:GetHomeUserBaseData(self.player_count)
    if user_base_data.stageNextPt == 0 then
        uiElemsBinder.stageProgressTxt.text = user_base_data.stagePt
    else
        uiElemsBinder.stageProgressTxt.text = string.format("%s<color=#37487E><size=19>/%s</size></color>", user_base_data.stagePt, user_base_data.stageNextPt)
    end
    if user_base_data.stageNextPt == 0 then
        uiElemsBinder.stageProgress.value = 1
    else
        uiElemsBinder.stageProgress.value = user_base_data.stagePt / user_base_data.stageNextPt
    end
    uiElemsBinder.bubbleNode:SetActive(true)
    local pos = aim_go.transform.position
    pos.y = pos.y + 0.2
    uiElemsBinder.bubbleNode.transform.position = pos
    local offset = 0
    if aim_lv <= 10 then   
        offset = 0
    elseif aim_lv > 10 and aim_lv <=13 then
        offset = 0.33
    elseif aim_lv > 13 and aim_lv <= 17 then
        offset = 0.66
    else
        offset = 1
    end
    uiElemsBinder.scrollView.horizontalNormalizedPosition = offset

    local suffix = self.player_count == 3 and "_3p" or ""
    for k,go in pairs(uiElemsBinder.ranks or {}) do
        local img = go:GetComponent("Image")
        if img then
            img.sprite =  self.uiResLoaderCmptCache:LoadSprite(EResType.Icon_RankedIcon, "ranked_" .. k .. suffix) 
            img:SetNativeSize()
            go.transform.localScale = Vector3.New(0.6,0.6,0.6)
        end
    end
end

function M:OnClickStageBg()
    if self.player_count == 3 then
        UIHelper.ShowView(UIViewDef.GameStageDesc,EnumDefine.GamePlayType.Match, self.three_stage, 3)
    else
        UIHelper.ShowView(UIViewDef.GameStageDesc,EnumDefine.GamePlayType.Match, self.four_stage, 4)
    end
end

--界面销毁
function M:OnDestroy()

end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.title.text = i18NStr.rank_tier_entry
    uiElemsBinder.personNumText.text = i18NStr.RANK_4Players2
    uiElemsBinder.desc.text = i18NStr.rank_tier_note
    uiElemsBinder.tipTxt.text = i18NStr.rank_tier_you
    local names = {
        i18NStr.rank_tier_text_1,
        i18NStr.rank_tier_text_2,
        i18NStr.rank_tier_text_3,
        i18NStr.rank_tier_text_4
    }
    for k,txt in pairs(uiElemsBinder.texts or {}) do    
        txt.text = names[k]
    end
end

return M
