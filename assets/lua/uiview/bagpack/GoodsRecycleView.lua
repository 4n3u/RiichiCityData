--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2022/9/29 14:20:57
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    self.item_data = nil
    self.select_num = 1
end

function M:OnShow(item_data)
    self.item_data = item_data
    self:RefreshInfo()
end

--订阅事件
function M:OnInitEvent()

    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfButtonClick(self, uiElemsBinder.reducebtn, self.OnClickReduce)
    UITools.AddSelfButtonClick(self, uiElemsBinder.addBtn, self.OnClickAdd)
    UITools.AddSelfButtonClick(self, uiElemsBinder.maxBtn, self.OnClickMax)
    UITools.AddSelfButtonClick(self, uiElemsBinder.okbtn, self.OnClickOK)

    uiElemsBinder.inputFieldEv.luaFunc = function()
        self:OnInputChange()
    end
    -- __NET_EVENT
    Event.AddSelfListener(self, NetEvt.recycleGift, self.OnRecycleGift)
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

function M:RefreshInfo()
    local data = self.item_data
    local item_cfg = Configuration.item_config[data.itemID] 
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.nameTxt.text = item_cfg.name
    uiElemsBinder.itemDes.text = item_cfg.des
    uiElemsBinder.hasNum.text = data.num
    uiElemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
    self:RefreshRecycleNum()
    --设置quality背景图
    CommonHelper.SetQualitySprite(uiElemsBinder.quality,item_cfg,self.uiResLoaderCmptCache)
end

--刷新一些动的UI
function M:RefreshRecycleNum()

    local data = self.item_data
    local recycle_price = data.recycleNum  --回收单价
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.inputField.text = self.select_num
    uiElemsBinder.priceTxt.text = recycle_price * self.select_num 
    local has_num = self.item_data.num
    local add_state = self.select_num >= has_num and EnumDefine.ButtonState.Gray or EnumDefine.ButtonState.Normal
    local re_state = self.select_num <= 1 and EnumDefine.ButtonState.Gray or EnumDefine.ButtonState.Normal
    local add_color = self.select_num >= has_num and  Color.New(1,1,1,0.5) or Color.New(1,1,1,1)
    local re_color = self.select_num <= 1 and Color.New(1,1,1,0.5) or Color.New(1,1,1,1)
    uiElemsBinder.addBtn:SetState(add_state)
    uiElemsBinder.reducebtn:SetState(re_state)
    uiElemsBinder.maxBtn:SetState(add_state)
    uiElemsBinder.addIcon.color = add_color
    uiElemsBinder.reduceIcon.color = re_color    
end

function M:OnInputChange()
    local uiElemsBinder = self.uiElemsBinder
    local val = uiElemsBinder.inputField.text
    if  val ~= "" then
        local num = tonumber(val)
        if num <= 0 then
            self.select_num = 1
        elseif  num > self.item_data.num then
            self.select_num = self.item_data.num 
        else
            self.select_num = num
        end
    else
        self.select_num = 1
    end
    self:RefreshRecycleNum()
end


function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnClickReduce()

    if self.select_num <= 1 then
        return
    end
    self.select_num = self.select_num - 1
    self:RefreshRecycleNum()
end

function M:OnClickAdd()

    local max = self.item_data.num
    if self.select_num >= max then
        return
    end
    self.select_num = self.select_num + 1
    self:RefreshRecycleNum()
end

function M:OnClickMax()
    local max = self.item_data.num
    self.select_num = max
    self:RefreshRecycleNum()
end

function M:OnClickOK()
    
    local id = self.item_data.itemID
    local num = self.select_num
    local item = {{itemID = id,num = num}}
    self.bagpackModel:recycleGift(item,false)
end

function M:OnRecycleGift(data,req_data)
    self:Close()
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.titleTxt.text = i18NStr.BAG_REC_CF
    uiElemsBinder.okTxt.text =i18NStr.RECOVER_BTN_NAME
    uiElemsBinder.recNumName.text = i18NStr.BAG_REC_NUM
    uiElemsBinder.hasName.text = i18NStr.EXCHANGE_HAS_NAME
end

return M
