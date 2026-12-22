local M = class()
local DOTween = csharp.DOTween
local TimerTable = require "Common/TimerTable"
function M:ctor(go,customer_type,uiResLoaderCmptCache,parent)
    self.go                   = go
    self.customer_type        = customer_type
    self.parent               = parent
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.elemsBinder          = CommonHelper.GetUIElemBinder(self.go)
    self.sushiGameModel       = GameModules.ModelMgr:GetModel(EModelType.SuShiGameModel)
    self.timerTable           = TimerTable.new()
    self.seat_idx             = nil
    self.plate_pos            = nil
    self.order_data           = nil
    self.drink_apply          = false
    self.sushi_apply          = false
    self.drink_ok             = true
    self.sushi_ok             = true
    self.order_apply_done     = false
    self.is_pause             = false
    self.max_wait_time        = 0
    self.cur_time             = 0
    self.apply_sushi          = nil
    self.green_spr            = nil
    self.yellow_spr           = nil
    self.red_spr              = nil
    self.fill_idx             = 1
    self.countDown            = nil
    self.ready_rec            = false
    self.skeleton             = nil
    self:Init()
    self:InitEvent()
end

function M:Init()
    self.skeleton = self.elemsBinder.skeleton
    local val = self.sushiGameModel:GetConstFloatByName("customer_patient")
    self.max_wait_time = val
    self.green_spr = self.uiResLoaderCmptCache:LoadAtlasSpr("SuShiMiniGameMain","center_bubble-frame_hpslider_fill1")
    self.yellow_spr = self.uiResLoaderCmptCache:LoadAtlasSpr("SuShiMiniGameMain","center_bubble-frame_hpslider_fill2")
    self.red_spr = self.uiResLoaderCmptCache:LoadAtlasSpr("SuShiMiniGameMain","center_bubble-frame_hpslider_fill3")
end

function M:InitEvent()
    local elemsBinder = self.elemsBinder
    UITools.AddSelfClickHandle(self, self.go, self.OnClickCustomer)
end

function M:OnClickCustomer(go)
    if self.order_apply_done then
        return
    end
    Event.Brocast(InternalEvt.on_customer_select,self,self.seat_idx)
end

function M:ReSet()
    self.drink_apply      = false
    self.sushi_apply      = false
    self.sushi_ok         = true
    self.drink_ok         = true
    self.order_apply_done = false
    self.apply_sushi      = nil
    self.cur_time         = 0
    self.fill_idx         = 1
    self.ready_rec        = false
    self.elemsBinder.fill.sprite = self.green_spr
end

function M:SetSeatIdx(idx)
    self.seat_idx = idx
end

function M:GetSeatIdx()
    return self.seat_idx
end

function M:SetPlatePos(pos)
    self.plate_pos = pos
end

--下订单
function M:StartOrder(order_data)
    local elemsBinder = self.elemsBinder
    self.order_data = order_data
    --生成订单
    if order_data.sushi then
        elemsBinder.orderSushi:SetActive(true)
        elemsBinder.suShiPlate.gameObject:SetActive(true)
        elemsBinder.suShiPlate.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("SuShiMiniGameIcon",order_data.sushi_plate)
        elemsBinder.suShi.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("SuShiMiniGameIcon",order_data.sushi_icon)
    else
        elemsBinder.orderSushi:SetActive(false)
    end

    if order_data.drink then
       elemsBinder.orderDrink:SetActive(true) 
       elemsBinder.drink.gameObject:SetActive(true)
       elemsBinder.drink.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("SuShiMiniGameIcon",order_data.drink_icon)
    else
        elemsBinder.orderDrink:SetActive(false) 
    end
    elemsBinder.sushiFace1:SetActive(false)
    elemsBinder.sushiFace2:SetActive(false)
    elemsBinder.drinkFace2:SetActive(false)
    elemsBinder.drinkFace1:SetActive(false)
    UpdateBeat:Add(self.OnUpdate, self)
end


function M:ApplyDrink(drink_type)

    local elemsBinder = self.elemsBinder
    elemsBinder.drink.gameObject:SetActive(false) 
    self.drink_apply = true
    if self.order_data.drink == drink_type then
        self.drink_ok = true
        elemsBinder.drinkFace2:SetActive(true)
        elemsBinder.anim2:Play("")
        elemsBinder.anim2:Play("Common_Ball")
        SoundManager.PlayWithPath("sushigame","se_gh_game_true",SoundType.UI)
    else
        --不匹配
        self.drink_ok = false
        elemsBinder.drinkFace1:SetActive(true)
        elemsBinder.anim2:Play("")
        elemsBinder.anim2:Play("Common_Ball")
        self:FinishOrder()
        SoundManager.PlayWithPath("sushigame","se_gh_game_wrong",SoundType.UI)
        return
    end

    if self.order_data.sushi then
        if self.sushi_apply then
            self:FinishOrder()
        end
    else
        self:FinishOrder()
    end
end

function M:ApplySushi(sushi)
    local elemsBinder = self.elemsBinder
    elemsBinder.suShiPlate.gameObject:SetActive(false)
    self.sushi_apply = true
    self.apply_sushi = sushi
    local sushi_type,append_seat = sushi:GetSuShiType()
    sushi:SetPos(self.plate_pos)
    --座位占用
    self.parent:Serve(self.seat_idx,sushi)
    
    local is_match = false
    if sushi_type == self.order_data.sushi then
        if self.order_data.need_seat then
            if append_seat then
                is_match = true
            else
                is_match = false
            end
        else
            if append_seat then
                is_match = false
            else
                is_match = true
            end
        end
    else
        --不匹配
        is_match = false
    end

    if is_match then
          --匹配
          self.sushi_ok = true
          sushi:Eat()
          elemsBinder.sushiFace2:SetActive(true)
          elemsBinder.anim1:Play("")
          elemsBinder.anim1:Play("Common_Ball")
          SoundManager.PlayWithPath("sushigame","se_gh_game_true",SoundType.UI)
    else
        self.sushi_ok = false
        sushi:Throw()
        elemsBinder.sushiFace1:SetActive(true)
        elemsBinder.anim1:Play("")
        elemsBinder.anim1:Play("Common_Ball")
        self:FinishOrder()
        SoundManager.PlayWithPath("sushigame","se_gh_game_wrong",SoundType.UI)
        return
    end

    if self.order_data.drink == nil then
        self:FinishOrder()
    else
        if self.drink_apply then
            self:FinishOrder()
        else
            self:ApplyDone()
        end
    end
end

function M:SetFaceState()
    local elemsBinder = self.elemsBinder
end

function M:ApplyDone()
    
    if self.countDown then
        self.countDown:Stop()
        self.countDown = nil
    end
    self.ready_rec = true
    self.countDown = self.timerTable:Append(function ()
        Event.Brocast(InternalEvt.on_sushi_apply_done,self.apply_sushi)
        self.apply_sushi = nil
        self.ready_rec = false
    end,0.2,1)
end

--完成订单
function M:FinishOrder()
    --结算
    self.order_apply_done = true
    --1s后离开
    self.ready_rec = true
    self.timerTable:Append(function ()
        self.ready_rec = false
        self:Leave()
    end,1,1)
    local pos = self.elemsBinder.payNode.transform.position
    local order_pos = self.elemsBinder.orderPos.transform.position
    local price = 0 
    if self.drink_ok then
        price = price + self.order_data.drink_price
    end
    if self.sushi_ok then
        price = price + self.order_data.sushi_price
    end

    --判斷訂單是否正確
    local is_ok = true
    if self:HasDrinkOrder() then
        if not self.drink_ok then
            is_ok = false
        end
    end
    if self:HasSuShiOrder() then
        if not self.sushi_ok then
            is_ok = false
        end
    end

    if not is_ok then
        price = 1
    end

    if is_ok then
        self.skeleton.Skeleton:SetSkin("KAIXIN")
        self.skeleton.Skeleton:SetSlotsToSetupPose()
    else
        self.skeleton.Skeleton:SetSkin("WUNAI")
        self.skeleton.Skeleton:SetSlotsToSetupPose()
    end

    Event.Brocast(InternalEvt.on_customer_pay,pos,order_pos,price,is_ok )
end

function M:HasDrinkOrder()
    return self.order_data.drink ~= nil
end

function M:HasSuShiOrder()
    return self.order_data.sushi ~= nil
end

function M:GetSushiOrderType()
    return self.order_data.sushi,self.order_data.need_seat,self.sushi_apply
end

function M:GetDrinkOrderType()
    return self.order_data.drink,self.drink_apply
end

function M:GetLessTime()

    return self.max_wait_time - self.cur_time
end

function M:HasSushiApply()
    return self.sushi_apply
end

function M:HasDrinkApply()
    return self.drink_apply
end

--离开
function M:Leave(time_out)
    if self.countDown then
        self.countDown:Stop()
        self.countDown = nil
    end
    self.parent:Leave(self.seat_idx)
    self.seat_idx = nil
    self:SetActive(false)
    UpdateBeat:Remove(self.OnUpdate, self)
  
    if time_out then
        local order_pos = self.elemsBinder.orderPos.transform.position
        local pos = self.elemsBinder.payNode.transform.position
        local price = 1
        --判斷訂單是否正確
        local is_ok = true
        if self:HasDrinkOrder() then
            if not self.drink_ok then
                is_ok = false
            end
        end
        if self:HasSuShiOrder() then
            if not self.sushi_ok then
                is_ok = false
            end
        end

        if not is_ok then
            price = 1
        end

        if time_out then
            is_ok = false
        end
        
        Event.Brocast(InternalEvt.on_customer_pay,pos,order_pos,price,is_ok)
    end
end


function M:GetCustomerType()
    return self.customer_type
end

function M:SetActive(flag)
    self.go:SetActive(flag)
end

function M:InitFace()
    self.skeleton.Skeleton:SetSkin("IDLE")
    self.skeleton.Skeleton:SetSlotsToSetupPose()
end

function M:SetPos(pos)
    self.go.transform.position = pos
end

function M:SetParent(root)
    self.go.transform.parent = root
end

function M:GetPos()
    return self.go.transform.position  
end

function M:GetIsFree()
    return self.seat_idx == nil
end


function M:OnUpdate()
    
    if self.order_apply_done then
        --订单提交完成。提前离开 
        return
    end

    if self.is_pause then
        return
    end

    local elemsBinder = self.elemsBinder
    self.cur_time = self.cur_time + Time.deltaTime
    if self.cur_time >= self.max_wait_time then
        self:Leave(true)
        self.cur_time = 0
    else
        local precent = self.cur_time / self.max_wait_time
        elemsBinder.fill.fillAmount = 1 - precent
        if 1 - precent <= 0.2 and self.fill_idx == 3 then
            elemsBinder.fill.sprite = self.red_spr
            self.fill_idx = 4
        elseif 1 - precent <= 0.5 and self.fill_idx == 2 then
            elemsBinder.fill.sprite = self.yellow_spr
            self.fill_idx = 3
        elseif self.fill_idx == 1 then
            elemsBinder.fill.sprite = self.green_spr
            self.fill_idx = 2
        end
    end
end

function M:Pause()
    self.is_pause = true
end

function M:KeepGoing()
    self.is_pause = false
end


function M:Destroy()
    UpdateBeat:Remove(self.OnUpdate, self)
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end

    if self.countDown then
        self.countDown:Stop()
        self.countDown = nil
    end
end

return M