--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2022/3/10 12:22:58
    Comment: game_rank
]]

local UIViewBase = require "Modules/UIView/UIViewBase"
local DOTween = csharp.DOTween
local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    local stageBinder = CommonHelper.GetUIElemBinder(self.uiElemsBinder.stage)
    self.stageBinder = stageBinder
end

function M:OnShow(game_type, stageLevel, player_count,is_tw)
    self.game_type = game_type or 1
    player_count = player_count or 4
    local uiElemsBinder = self.uiElemsBinder
    local stage_config = Configuration.stage_config
    for idx, stage_cfg_item in ipairs(stage_config) do
        
        local  go = FunctionUtil.newObject(uiElemsBinder.content_1, uiElemsBinder.stageDes)
        local go
        if idx == 1 then
            go = self.stageBinder.content_1
        else
            go = FunctionUtil.newObject(self.stageBinder.content_1, self.stageBinder.stageDes)
        end
        local elemsBinder = CommonHelper.GetUIElemBinder(go)
        UIHelper.LoadRankedIcon(elemsBinder.commRankIconStar,idx, player_count,self.uiResLoaderCmptCache,is_tw)
        local init = stage_cfg_item.init
        local upgrage = stage_cfg_item.upgrage
        local is_down = stage_cfg_item.is_down
        if is_tw then
            init = stage_cfg_item.initTai
            upgrage = stage_cfg_item.upgrageTai
            is_down = stage_cfg_item.is_downTai
        else
            if player_count == 3 then
                init = stage_cfg_item.init3
                upgrage = stage_cfg_item.upgrage3
                is_down = stage_cfg_item.is_down3
          
            end
        end
        
        if idx == #stage_config then
            if init == 0 then
                elemsBinder.min.text = "--"
            else
                elemsBinder.min.text = init
            end
            if upgrage == 0 then
                elemsBinder.max.text = "--"
            else
                elemsBinder.max.text = upgrage
            end
        else
            elemsBinder.min.text = init
            elemsBinder.max.text = upgrage
        end
        
        elemsBinder.select:SetActive(is_down == 1)
        elemsBinder.unselect:SetActive(is_down == 0)
        elemsBinder.selectMask.gameObject:SetActive(stageLevel == idx)

        if idx == stageLevel then
            elemsBinder.selectMask.gameObject:SetActive(true)

            --添加呼吸动画
            local seq = DOTween.Sequence()
            local act1 = csharp.Util.DOTweenFloatTo(function(x)
                elemsBinder.selectMask.color = Color.New(1,1,1,x)
            end,1,0,1)
            local act2 = csharp.Util.DOTweenFloatTo(function(x)
                elemsBinder.selectMask.color = Color.New(1,1,1,x)
            end,0,1,1)
            seq:Append(act1)
            seq:Append(act2)
            seq:SetLoops(-1)
        else
            elemsBinder.selectMask.gameObject:SetActive(false)
        end

    end
    --刷标题
    if is_tw then
        uiElemsBinder.title.text = i18NStr.TAI_MAHJONG_RANK_DESCRIPTION
    elseif player_count == 3 then
        uiElemsBinder.title.text = i18NStr.MJ_THREE_STAGE_DESC
    else
        uiElemsBinder.title.text = i18NStr.MJ_FOUR_STAGE_DESC
    end
    if self.uiElemsBinder.contentStarTxt then
        if is_tw then
            self.uiElemsBinder.contentStarTxt.text = i18NStr.TAI_MAHJONG_RANK_HELP_TAB_1_LEGEND
        elseif player_count == 3 then
            self.uiElemsBinder.contentStarTxt.text = i18NStr.HELP_RANKEDMATCH_TAB_DANPOINTS_TEXT1_LEGEND2
        else
            self.uiElemsBinder.contentStarTxt.text = i18NStr.HELP_RANKEDMATCH_TAB_DANPOINTS_TEXT1_LEGEND1
        end
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemBinder.mask, self.OnClickClose)
end

--取消订阅时间
function M:OnUnInitEvent()


end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end


function M:OnClose()

end

--界面销毁
function M:OnDestroy()

end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.stageBinder)
end


return M
