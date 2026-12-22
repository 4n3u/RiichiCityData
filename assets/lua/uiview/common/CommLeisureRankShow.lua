---
--- 通用休闲场段位显示组件
--- Created by dylan.shou.
--- DateTime: 2025/7/8 14:30
---
---@class CommLeisureRankShow
local M          = class()


function M:ctor(go,leisureType,parent,uiResLoaderCmptCache)
    self.go                      = go
    self.parent                  = parent
    self.uiResLoaderCmptCache    = uiResLoaderCmptCache
    self.leisureType             = leisureType
    self.elemsBinder             = CommonHelper.GetUIElemBinder(self.go)
    ---@type PlayerModel
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    if self.leisureType == EnumDefine.LeisureModelType.CasualTotal then
        self.maxLevel = 10
    else
        self.maxLevel = 6
    end
    self:InitEvent()
    self:OnLeisureRankChange()
end

function M:InitEvent()
    UITools.AddSelfClickHandleSafe(self, self.elemsBinder.itemClick, self.OnItemClick)

    Event.AddSelfListener(self, InternalEvt.on_leisurerank_chaneg, self.OnLeisureRankChange)
    Event.AddSelfListener(self, NetEvt.userBaseData, self.OnLeisureRankChange)
end

function M:OnItemClick()
    if self.leisureType == EnumDefine.LeisureModelType.CasualTotal then
        UIHelper.ShowView(UIViewDef.GameHelpDetail,EnumDefine.GameHelpType.LeisureRankRule,2)
    else
        UIHelper.ShowView(UIViewDef.GameHelpDetail,EnumDefine.GameHelpType.LeisureRankRule,3)
    end
end

--绑定点击事件
function M:OnLeisureRankChange()
    if self.go == nil or self.elemsBinder == nil then
        return
    end
    local leisureGameModeType = self.playerModel:TranslateLeisureGameType(self.leisureType)
    local leisureLevel = self.playerModel:GetLeisureRankType(leisureGameModeType)
    UIHelper.LoadLeisureRankedIcon(self.elemsBinder.rankIcon,leisureGameModeType, leisureLevel,self.uiResLoaderCmptCache)
    local curValue,maxValue,preMaxValue = self.playerModel:GetLeisureRankValue(leisureGameModeType)

    if leisureLevel >= self.maxLevel then --最高段位进度条都是满值
        self.elemsBinder.slider.value = 1
        self.elemsBinder.stageProgressTxt.text = curValue
    else
        self.elemsBinder.stageProgressTxt.text = string.format("%s<color=#37487E><size=19>/%s</size></color>",
                curValue, maxValue)
        if maxValue and maxValue > 0 then
            self.elemsBinder.slider.value = (curValue - preMaxValue) / (maxValue - preMaxValue)
        else
            self.elemsBinder.slider.value = 0
        end
    end
end

function M:Destroy()
    Event.RemoveSelfListener(self)
    self.go                      = nil
    self.parent                  = nil
    self.uiResLoaderCmptCache    = nil
    self.leisureType             = nil
    self.elemsBinder             = nil
end

return M