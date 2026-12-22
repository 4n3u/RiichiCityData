--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/9/29 12:10:08
    Comment: 箭頭像左的tips框
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    ---@type UIResLoaderComponent
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    ---@type PlayerModel
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
end

function M:OnShow(titleId, pos)
    self.titleId = titleId
    self:RefershTitleShow()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.arrowImg.position = pos
    uiElemsBinder.arrowImg.anchoredPosition = Vector2.New(uiElemsBinder.arrowImg.anchoredPosition.x,uiElemsBinder.arrowImg.anchoredPosition.y + 21)
    uiElemsBinder.bgTrans.anchoredPosition = Vector2.New(uiElemsBinder.arrowImg.anchoredPosition.x,uiElemsBinder.arrowImg.anchoredPosition.y + 21)
    --再判断左右是否超框
    local offsetX = self:SetPosXtoScreen()
    uiElemsBinder.bgTrans.anchoredPosition = Vector2.New(uiElemsBinder.arrowImg.anchoredPosition.x + offsetX,uiElemsBinder.arrowImg.anchoredPosition.y + 21)
end

function M:RefershTitleShow()
    local uiElemsBinder = self.uiElemsBinder
    local titleCfg = Configuration.title_config[self.titleId]
    CommonHelper.LoadTitle(uiElemsBinder.titleImg, self.titleId, self.uiResLoaderCmptCache)
    uiElemsBinder.titleNameText.text = titleCfg.name
    uiElemsBinder.titleDesText.text = i18NStr.title_source_common..self.playerModel:GetCurTileDesc(self.titleId,titleCfg.source or "")--(titleCfg.source or "")
end

function M:SetPosXtoScreen()
    local uiElemsBinder = self.uiElemsBinder
    csharp.Util.ForceRebuildLayoutImmediate(uiElemsBinder.bgTrans)
    local scaleFactor = self:GetScaleFactor()
    --uiElemsBinder.bgTrans.pivot = Vector2.New(0.5,0.5)
    --local screenWeight = UnityEngine.Screen.width
    local screenWidth = UnityEngine.Screen.width
    --scaleFactor是屏幕缩放因子，在与UnityEngine.Screen有关计算时需要*因子
    --暂时只处理x方向上的超屏  后续可能会支持上下左右箭头和超屏幕
    local offsetX = 0
    local bgTransPosX = uiElemsBinder.bgTrans.anchoredPosition.x
    local screenPosX = uiElemsBinder.bgTrans.rect.width/2
    local posX1 = (bgTransPosX + screenPosX) * scaleFactor
    local posX2 = (bgTransPosX - screenPosX) * scaleFactor
    if posX1 > screenWidth /2  then
        --若右边已经超出屏幕，需要往左边一定位置
        offsetX = -(posX1 - screenWidth /2) / scaleFactor
    elseif posX2 < (-screenWidth /2)  then
        --若左边已经超出屏幕，需要往右边一定位置
        offsetX = -(posX2 + screenWidth /2) / scaleFactor
    end
    return offsetX
end

function M:GetScaleFactor()
    return math.min(UnityEngine.Screen.width / 1920, UnityEngine.Screen.height / 1080)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.eventReaycastFilter.onPointEvent = function()
        self:Close()
    end
    UITools.AddSelfClickHandle(self, uiElemsBinder.eventMask, self.OnClickClose)
    UITools.AddSelfButtonClick(self, uiElemsBinder.previewBtn,self.OnClickPreview)
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
end

function M:OnClickPreview()
    self:Close()
    CommonHelper.ShowEquiPreview(30000,nil,nil,self.titleId)
end

--取消订阅时间
function M:OnUnInitEvent()
    --Event.RemoveSelfListener(self)
end

function M:OnClose()
    Event.Brocast(NetEvt.onTipsClose)
end

--界面销毁
function M:OnDestroy()
end

function M:OnClickClose()
    self:Close()
end

return M
