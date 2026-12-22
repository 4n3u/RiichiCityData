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
    --self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    self.callback = nil
end

function M:OnShow(content, pos, isLeft,callback)
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.contentTxt.text = content
    uiElemsBinder.arrowImg.position = pos
    self.callback = callback
    self:SetDirection(isLeft)
    local offsetY = self:SetPosYtoScreen()
    --再判断左右是否超框
    local scaleFactor = self:GetScaleFactor()
    local posX,isChangeDir
    if isLeft then
        posX = (uiElemsBinder.bgTrans.anchoredPosition.x - uiElemsBinder.bgTrans.rect.width) * scaleFactor
        if posX < -UnityEngine.Screen.width/2 then
            isChangeDir = true
        end
    else
        posX = (uiElemsBinder.bgTrans.anchoredPosition.x + uiElemsBinder.bgTrans.rect.width) * scaleFactor
        if posX > UnityEngine.Screen.width/2 then
            isChangeDir = true
        end
    end
    if isChangeDir then
        --变换方向
        self:SetDirection(not isLeft,true)
    end
    uiElemsBinder.bgTrans.anchoredPosition = Vector2.New(uiElemsBinder.bgTrans.anchoredPosition.x,uiElemsBinder.bgTrans.anchoredPosition.y + offsetY)
end

function M:SetDirection(isLeft,isChangeDir)
    local arrowPosX,bgPosX
    arrowPosX = 30
    bgPosX = 21
    if isChangeDir then --如果是判断后发现需要自动换方向，那么参数需要变化
        if isLeft then
            arrowPosX = arrowPosX + 30
        else
            arrowPosX = arrowPosX - 30
        end
    end
    local uiElemsBinder = self.uiElemsBinder
    if isLeft then
        uiElemsBinder.arrowImg.anchoredPosition = Vector2.New(uiElemsBinder.arrowImg.anchoredPosition.x-arrowPosX,uiElemsBinder.arrowImg.anchoredPosition.y)
        uiElemsBinder.arrowImg.transform.localScale = Vector3.New(-1, 1, 1)
        uiElemsBinder.bgTrans.pivot = Vector2.New(1,0.5)
        uiElemsBinder.bgTrans.anchoredPosition = Vector2.New(uiElemsBinder.arrowImg.anchoredPosition.x-bgPosX,uiElemsBinder.arrowImg.anchoredPosition.y)
    else
        uiElemsBinder.arrowImg.anchoredPosition = Vector2.New(uiElemsBinder.arrowImg.anchoredPosition.x+arrowPosX,uiElemsBinder.arrowImg.anchoredPosition.y)
        uiElemsBinder.arrowImg.transform.localScale = Vector3.New(1, 1, 1)
        uiElemsBinder.bgTrans.pivot = Vector2.New(0,0.5)
        uiElemsBinder.bgTrans.anchoredPosition = Vector2.New(uiElemsBinder.arrowImg.anchoredPosition.x+bgPosX,uiElemsBinder.arrowImg.anchoredPosition.y)
    end
end

function M:SetPosYtoScreen()
    local uiElemsBinder = self.uiElemsBinder
    csharp.Util.ForceRebuildLayoutImmediate(uiElemsBinder.bgTrans)
    local scaleFactor = self:GetScaleFactor()
    --uiElemsBinder.bgTrans.pivot = Vector2.New(0.5,0.5)
    --local screenWeight = UnityEngine.Screen.width
    local screenHeight = UnityEngine.Screen.height
    --scaleFactor是屏幕缩放因子，在与UnityEngine.Screen有关计算时需要*因子
    --暂时只处理y方向上的超屏  后续可能会支持上下左右箭头和超屏幕
    local offsetY = 0
    local bgTransPosY = uiElemsBinder.bgTrans.anchoredPosition.y
    local screenPosY = uiElemsBinder.bgTrans.rect.height/2
    local posY1 = (bgTransPosY + screenPosY) * scaleFactor
    local posY2 = (bgTransPosY - screenPosY) * scaleFactor
    if posY1 > screenHeight/2  then
        --若顶部已经超出屏幕，需要往下移一定高度
        offsetY = -(posY1 - screenHeight/2) / scaleFactor
    elseif posY2 < (-screenHeight/2)  then
        --若底部已经超出屏幕，需要往上移一定高度
        offsetY = -(posY2 + screenHeight/2) / scaleFactor
    end
    return offsetY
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
    uiElemsBinder.contentTxt.fnOnHrefClick = function(funName,paramStr)
        if self.callback then
            self.callback(funName,paramStr)
            self:Close()
        end
    end
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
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
