--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2022/6/2 10:48:21
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

local gift_price = {
    [1] = 1000,
    [2] = 5000,
    [3] = 10000,
    [4] = 20000
}

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.summerLiveModel = GameModules.ModelMgr:GetModel(EModelType.SummerLiveModel)
end

function M:OnShow(activityId,liveId,totalNum,idx,pos)
    local uiElemsBinder = self.uiElemsBinder
    if idx == 4 then
        pos.x = pos.x - 0.2
    end
    uiElemsBinder.center.transform.position = pos

    local gift_idx = idx
    self.currencyNum = totalNum
    self.selectNum = 1
    self.maxNum = math.floor(self.currencyNum / gift_price[gift_idx])

    if self.maxNum  <= 0 then
        self.maxNum  = 1
    end
    self.giftIdx = gift_idx
    self.liveId = liveId
    self.activityId = activityId

    uiElemsBinder.num.text = gift_price[gift_idx]
    uiElemsBinder.name.text = i18NStr["STAR_GIFT_NAME_"..gift_idx]
    uiElemsBinder.desc.text = i18NStr["STAR_GIFT_DES_"..gift_idx]
    uiElemsBinder.icons[gift_idx]:SetActive(true)
    uiElemsBinder.addNum.text = self.selectNum
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.eventMask,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.sendBtn,self.OnClickSend)
    UITools.AddSelfClickHandle(self,uiElemsBinder.addTenBtn,self.OnClickAddTen)
    UITools.AddSelfClickHandle(self,uiElemsBinder.reducebtn,self.OnClickReduce)
    UITools.AddSelfClickHandle(self,uiElemsBinder.addBtn,self.OnClickAdd)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
end

--界面销毁
function M:OnDestroy()
end

function M:OnClickClose()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.sendGiftAnim:Play("SendGiftPanel_close_Anima")
    self:DelayClose(0.3)
end

function M:OnClickSend()
    local one_price = gift_price[self.giftIdx]
    if self.currencyNum >= one_price * self.selectNum then
        local live_data = self.summerLiveModel:GetSummerLiveData(self.liveId)
        live_data.coinNum = live_data.coinNum - one_price * self.selectNum
        self.summerLiveModel:liveGiveGift(self.activityId,self.liveId,self.giftIdx,self.selectNum)
        self:OnClickClose()
    else
        CommonHelper.ShowTips(i18NStr.STAR_TOKEN_NOT_ENO)
    end
end

function M:OnClickAddTen()
    
    if self.selectNum >= self.maxNum then
        self.selectNum = self.maxNum
        CommonHelper.ShowTips(i18NStr.STAR_TOKEN_NOT_ENO)
    else
        self.selectNum = math.min(self.selectNum + 10,self.maxNum)
    end
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.num.text = gift_price[self.giftIdx] * self.selectNum
    uiElemsBinder.addNum.text = self.selectNum
end


function M:OnClickReduce()
    if self.selectNum <= 1 then
        return 
    end
    self.selectNum = self.selectNum - 1
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.addNum.text = self.selectNum
    uiElemsBinder.num.text = gift_price[self.giftIdx] * self.selectNum
end

function M:OnClickAdd()

   if self.selectNum < self.maxNum then
      self.selectNum = self.selectNum + 1
   else
      CommonHelper.ShowTips(i18NStr.STAR_TOKEN_NOT_ENO)
   end
   local uiElemsBinder = self.uiElemsBinder
   uiElemsBinder.addNum.text = self.selectNum
   uiElemsBinder.num.text = gift_price[self.giftIdx] * self.selectNum
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.sendTxt.text = i18NStr.STAR_LIVE_GIVE
    uiElemsBinder.buyNumName.text = i18NStr.EXCHANGE_BUY_NUM
end

return M
