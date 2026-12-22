local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)

end


function M:OnShow(title,content, pos ,awards)
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.titleTxt.text = title
    uiElemsBinder.contentTxt.text = content
    uiElemsBinder.arrowImg.position = pos
    uiElemsBinder.arrowImg.anchoredPosition = Vector2.New(uiElemsBinder.arrowImg.anchoredPosition.x,uiElemsBinder.arrowImg.anchoredPosition.y + 30)
    uiElemsBinder.bgTrans.pivot = Vector2.New(0.5,0)
    uiElemsBinder.bgTrans.anchoredPosition = Vector2.New(uiElemsBinder.arrowImg.anchoredPosition.x,uiElemsBinder.arrowImg.anchoredPosition.y + 21)
    csharp.Util.ForceRebuildLayoutImmediate(uiElemsBinder.bgTrans)
    local scaleFactor = math.min(UnityEngine.Screen.width / 1920, UnityEngine.Screen.height / 1080)
    local screenWidth = UnityEngine.Screen.width
    --scaleFactor是屏幕缩放因子，在与UnityEngine.Screen有关计算时需要*因子
    local offsetX = 0
    local bgTransPosX = uiElemsBinder.bgTrans.anchoredPosition.x
    local screenPosX = uiElemsBinder.bgTrans.rect.width/2
    local posX1 = (bgTransPosX + screenPosX) * scaleFactor
    local posX2 = (bgTransPosX - screenPosX) * scaleFactor
    if posX1 > screenWidth /2  then
        --若顶部已经超出屏幕，需要往下移一定高度
        offsetX = -(posX1 - screenWidth /2) / scaleFactor
    elseif posX2 < (-screenWidth /2)  then
        --若底部已经超出屏幕，需要往上移一定高度
        offsetX = -(posX2 + screenWidth /2) / scaleFactor
    end
    uiElemsBinder.bgTrans.anchoredPosition = Vector2.New(uiElemsBinder.bgTrans.anchoredPosition.x + offsetX,uiElemsBinder.bgTrans.anchoredPosition.y)
    uiElemsBinder.contentTxt2.text = i18NStr.Club_Task_Display

    for k,v in pairs(awards or {}) do
        local prefab = FunctionUtil.newObject(self.uiElemsBinder.item,self.uiElemsBinder.itemRewardConent)
        local elemsBinder = CommonHelper.GetUIElemBinder(prefab)
        local cfg = Configuration.item_config[v.itemId]
        if cfg then
            elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadItem(cfg.icon)
            elemsBinder.icon:SetNativeSize()
        end
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.eventReaycastFilter.onPointEvent = function()
        self:Close()
    end
end

--取消订阅时间
function M:OnUnInitEvent()


end

function M:OnClose()

end

--界面销毁
function M:OnDestroy()
end

function M:OnClickClose()
    self:Close()
end

return M
