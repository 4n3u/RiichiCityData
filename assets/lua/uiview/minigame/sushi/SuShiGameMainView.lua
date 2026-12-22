--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2025/08/4 14:31:59
    Comment: 
]]
local UIViewBase  = require "Modules/UIView/UIViewBase"
local SuShi       = require "UIView/MiniGame/Sushi/Sushi"
local CustomerMgr = require "UIView/MiniGame/Sushi/CustomerMgr"
local Drink       = require "UIView/MiniGame/Sushi/Drink"
local Dishwasher  = require "UIView/MiniGame/Sushi/Dishwasher"  
local Plate       = require "UIView/MiniGame/Sushi/Plate"
local Combo       = require "UIView/MiniGame/Sushi/Combo"
local Cashier     = require "UIView/MiniGame/Sushi/Cashier"
local TimerTable  = require "Common/TimerTable"

local M           = class(UIViewBase)


local SuShiGameCtrlType = {
    Pause     = 1,
    KeepGoing = 2,
    ReStart   = 3,
    EndResult = 4,
    ExitGame  = 5,
    TimeOut   = 6,--时间到了，游戏结束
}

local SuShiComponent = {
    Rice        = 1, --米饭
    SeaMoss     = 2, --海苔
    Salmon      = 3, --三文鱼
    Tuna        = 4, --金枪鱼
    Wagyu       = 5, --和牛
    Shrimp      = 6, --甜虾
    GreenPlate  = 7, --白色盘子
    BluePlate   = 8, --黄色盘子
    RedPlate    = 9, --黑色盘子
}

function M:ctor()


end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --顾客管理
    self.sushiGameModel = GameModules.ModelMgr:GetModel(EModelType.SuShiGameModel)
    self.customerMgr = CustomerMgr.new(uiElemsBinder.customerMgr,self.uiResLoaderCmptCache,self)
    self.drink_list  = {}
    self.plate_list  = {}
    --饮料
    for k,go in pairs(uiElemsBinder.drinks or {}) do
        local drink =  Drink.new(go,k + 4,self.uiResLoaderCmptCache,self)
        self.drink_list[k] = drink
    end
    --碟子
    for k,go in pairs(uiElemsBinder.plates or {}) do
        local plate = Plate.new(go,self.uiResLoaderCmptCache,6 + k,self)
        self.plate_list[k] = plate
    end
    -- --洗碗机
    self.dishwasher = Dishwasher.new(uiElemsBinder.dishwasher,self.uiResLoaderCmptCache,self)
    -- --连击
    self.comboCmp = Combo.new(uiElemsBinder.comboNode,self)
    --收银机
    self.cashier  = Cashier.new(uiElemsBinder.cashier,self)
    self.my_user_id = GameModules.ModelMgr:GetModel(EModelType.Login):GetUserID()
    self.is_pc                 = not csharp.Application.isMobilePlatform
    self.makeing_sushi         = nil
    self.select_drink          = nil
    self.select_sushi          = nil
    self.is_game_start         = true
    self.cur_time              = 0
    self.game_time             = 0
    self.seconds               = 0
    self.is_pause              = false
    self.is_out_config         = false
    self.fever_keep_time       = 0
    self.is_in_fever           = false
    self.fever_combo_addition  = 0
    self.fever_normal_addition = 0
    self.combo_pay_addition    = 0
    self.cur_fever_time        = 0
    self.cur_fever_val         = 0
    self.holdNode              = uiElemsBinder.holdNode
    self.acitivtyId            = nil
    self.copyList              = {}
    self.timerTable            = nil
end

function M:OnShow(acitivtyId)
    self.acitivtyId = acitivtyId
    self.timerTable = TimerTable.new()
    self.timerTable:Append(function ()
        self.uiElemsBinder.animator.enabled = false
    end,0.5,1)

    self:InitConst()
    self.customerMgr:OpenDoor()
    UpdateBeat:Add(self.OnUpdate, self)
    self:PlayGameBgm()
end

function M:InitConst()
    local val1 = self.sushiGameModel:GetConstFloatByName("single_game_time")
    self.game_time = val1
    self.fever_keep_time = self.sushiGameModel:GetConstFloatByName("fever_keep")
    self.fever_combo_addition = self.sushiGameModel:GetConstFloatByName("fever_progress_combo")
    self.fever_normal_addition = self.sushiGameModel:GetConstFloatByName("fever_progress_normal")
    self.combo_pay_addition = self.sushiGameModel:GetConstFloatByName("combo_order_addition")

end

function M:PlayGameBgm()
    local bg_name = "bgm_event_gh_game"
    if not SoundManager.IsPlayBgMusic(bg_name) then
        SoundManager.PlayBgMusic(bg_name)
    end    
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickBack)
    UITools.AddSelfClickHandle(self, uiElemsBinder.recycleBtn, self.OnClickRecycle)
    UITools.AddSelfClickHandle(self, uiElemsBinder.formulaBtn, self.OnClickFormula)
    UITools.AddSelfClickHandle(self, uiElemsBinder.currencyBg, self.OnClickCurrencyBg)
    UITools.AddSelfClickHandle(self, uiElemsBinder.selectMask, self.OnClickSelectMask)

    local haitai_go = uiElemsBinder.comps[2]
    local lv = self.sushiGameModel:GetItemLevel(101)
    for idx, go in pairs(uiElemsBinder.comps or {}) do
        UITools.AddSelfClickHandle(self, go, self.OnClickSuShiComp,idx)
        --和牛
        if idx == 5  then
            go:SetActive(lv >= 1 )
        end
        --甜虾
        if idx == 6 then
            go:SetActive(lv >= 2 )
        end
    end

    if lv >= 2 then
        haitai_go.transform.localPosition = Vector3.New(85.8, -157.2, 0)
    elseif lv >= 1 then
        haitai_go.transform.localPosition = Vector3.New(-83.35, -157.2, 0)
    else
        haitai_go.transform.localPosition = Vector3.New(85.8, 3.6, 0)
    end


    Event.AddSelfListener(self,InternalEvt.on_plate_select,self.OnPlateSelect)
    Event.AddSelfListener(self,InternalEvt.on_drink_select,self.OnDrinkSelect)
    Event.AddSelfListener(self,InternalEvt.on_sushi_select,self.OnSuShiSelect)
    Event.AddSelfListener(self,InternalEvt.on_customer_select,self.OnCustomerSelect)
    Event.AddSelfListener(self,InternalEvt.on_update_fever,self.OnUpdateFever)
    Event.AddSelfListener(self,InternalEvt.on_sushi_clean,self.OnSushiClean)
    Event.AddSelfListener(self,InternalEvt.on_clean_plate_done,self.OnCleanPlateDone)
    Event.AddSelfListener(self,InternalEvt.on_customer_pay,self.OnCustomerPay)
    Event.AddSelfListener(self,InternalEvt.on_customer_leave,self.OnCustomerLeave)
    Event.AddSelfListener(self,InternalEvt.on_sushi_game_ctrl,self.OnSuShiGameCtrl)
    Event.AddSelfListener(self,InternalEvt.on_sushi_apply_done,self.OnSushiApplyDone)
    Event.AddSelfListener(self,InternalEvt.on_sushi_obj_select,self.OnSushiObjSelect)
    
    
    
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClickClose()

    if self.is_game_start then 
        UIHelper.ShowView(UIViewDef.SuShiGamePause)
        self:OnSuShiGameCtrl(SuShiGameCtrlType.Pause)
    end
end

function M:OnClose()
    ---@type GHLycorisModel
    local GHLycorisModel = GameModules.ModelMgr:GetModel(EModelType.GHLycorisModel)
    GHLycorisModel:PlayActBgMusic()
end

function M:GetIsInFever()

    return self.is_in_fever
end

function M:OnClickBack()

    UIHelper.ShowView(UIViewDef.SuShiGamePause)
    self:OnSuShiGameCtrl(SuShiGameCtrlType.Pause)
end

function M:OnClickRecycle()
    if self.makeing_sushi == nil then
        return
    end
    SoundManager.PlayWithPath("sushigame","se_gh_game_clean",SoundType.UI)
    --返回盘子
    local plate_type = self.makeing_sushi:GetPlateType()
    if plate_type then
        for k,v in pairs(self.plate_list or {}) do
            if v:GetPlateType() == plate_type then
                v:Append(1)
                break
            end
        end
    end
    self.makeing_sushi:Recycle()
    self.makeing_sushi = nil
    self.select_sushi = nil
end

function M:OnClickCurrencyBg(go)
    
   local pos = go.transform.position
    pos.y = pos.y - 0.05
    -- UIHelper.ShowView(UIViewDef.RTDirectTips, i18NStr["item_des_"..10001], pos)
end

--打开秘方
function M:OnClickFormula()
    self:OnSuShiGameCtrl(SuShiGameCtrlType.Pause)
    UIHelper.ShowView(UIViewDef.SuShiFormula,function ()
        self:OnSuShiGameCtrl(SuShiGameCtrlType.KeepGoing)
    end)
end

function M:OnClickPause()
    UIHelper.ShowView(UIViewDef.SuShiGamePause)
    self:OnSuShiGameCtrl(SuShiGameCtrlType.Pause)
end

function M:OnClickTip()
    
end

function M:OnClickSuShiComp(go,comp)
    local animator = self.uiElemsBinder.anims[comp]
    if self.makeing_sushi == nil then
        local go  = self:GetSushiGo()
        self.makeing_sushi = SuShi.new(go,self.uiResLoaderCmptCache,self)
        self.makeing_sushi:SetLoaclPos(Vector3.New(367,-304,0))
        self.makeing_sushi:SetActive(true)
    end
    local pos = go.transform.position
    local flag,_,cmppos = self.makeing_sushi:AppendReady(comp)
    animator:Play("")
    animator:Play("CompItem_Click")
    if flag then
        if self.copyList[comp] == nil then
           local parent = self.makeing_sushi:GetParent()
           local aimgo = FunctionUtil.newObject(go,parent)
           self.copyList[comp] = aimgo
        end
        local target = self.copyList[comp]
        target.transform.position = pos
        target:SetActive(true)
        target.transform:DOMove(cmppos,0.2):OnComplete(function ()
            target:SetActive(false)
            self.makeing_sushi:AppendDone(comp)
            self.makeing_sushi:AnimProgress()
        end)
    end
end

function M:OnPlateSelect(plate,plate_idx)
    if self.makeing_sushi == nil then
        local go  = self:GetSushiGo()
        self.makeing_sushi = SuShi.new(go,self.uiResLoaderCmptCache,self)
        self.makeing_sushi:SetLoaclPos(Vector3.New(367,-304,0))
        self.makeing_sushi:SetActive(true)
    end

    local flag,_ = self.makeing_sushi:AppendDone(plate_idx)
    if flag then
        plate:Reduce(1)
    end
end

function M:GetSushiGo()
    
    local uiElemsBinder = self.uiElemsBinder
    local go = FunctionUtil.newObject(uiElemsBinder.suShi, uiElemsBinder.center)
    return go
end


function M:OnDrinkSelect(drink)
    if self.select_drink then
        return
    end
    local is_ready = drink:IsReady()
    if not is_ready then
        return
    end
  
    if self.is_in_fever then
        local drink_type = drink:GetDrinkType()
        local customer = self.customerMgr:GetNeedlyDrink(drink_type)
        if customer == nil then
            return
        end
        self.select_drink = drink
        self:OnCustomerSelect(customer,customer:GetSeatIdx())
    else
        self.select_drink = drink
        drink:SetContainer(self.holdNode)
        local uiElemsBinder = self.uiElemsBinder
        uiElemsBinder.selectMask:SetActive(true)

        if self.makeing_sushi then
            self.makeing_sushi:SetContainer(uiElemsBinder.table)
        end
    end
end

function M:OnSushiObjSelect()
    if self.select_drink then
        self:OnClickSelectMask()
    end
end

function M:OnSuShiSelect(sushi)

    
    if self.select_sushi then
        return
    end

    if self.select_drink then
        self:OnClickSelectMask()
        return
    end

    if self.is_in_fever then
        local sushi_type,append_seat = sushi:GetSuShiType()
        local customer = self.customerMgr:GetNeedlySushi(sushi_type,append_seat)
        if customer == nil then
            return
        end
        self.select_sushi = sushi
        self:OnCustomerSelect(customer,customer:GetSeatIdx())
    else
        self.select_sushi = sushi
        local uiElemsBinder = self.uiElemsBinder
        uiElemsBinder.selectMask:SetActive(true)
    end
end

function M:OnCustomerSelect(customer,seat_idx)
    local uiElemsBinder = self.uiElemsBinder
    if customer == nil then
        return
    end

    --提交饮料
    if self.select_drink then
        --有点饮料吗
        local flag = customer:HasDrinkOrder()
        if flag == false then
            return
        end

        local apply = customer:HasDrinkApply()
        if apply then
            return
        end

        local drink_type = self.select_drink:GetDrinkType()
        customer:ApplyDrink(drink_type)
        self.select_drink:ReSetOriginContainer()
        self.select_drink:StartCD()
        self.select_drink = nil
        uiElemsBinder.selectMask:SetActive(false)
        if self.makeing_sushi then
            self.makeing_sushi:ReSetOriginContainer()
         end
        return
    end

    --提交寿司
    if self.select_sushi then
        --上菜
        local flag = customer:HasSuShiOrder()
        if flag == false then
            return
        end
        --已经上了寿司了？
        local apply = customer:HasSushiApply()
        if apply then
            return
        end

        self.select_sushi:SetSeatIdx(seat_idx)
        self.customerMgr:Serve(seat_idx,self.select_sushi)
        customer:ApplySushi(self.select_sushi)
        self.select_sushi:SetContainer(uiElemsBinder.table)
        self.select_sushi = nil
        self.makeing_sushi = nil
        uiElemsBinder.selectMask:SetActive(false)
        return
    end
end

--更新fever值
function M:OnUpdateFever(val)
    local uiElemsBinder = self.uiElemsBinder
    self.cur_fever_val = self.cur_fever_val + val
    uiElemsBinder.fill.fillAmount = self.cur_fever_val / 100
end

function M:OnSushiClean(sushi,auto)
    if sushi == nil then
        return
    end
    --fever是自动的
    if self.is_in_fever and auto == nil then
        return
    end
    local bind_seat_idx = sushi:GetSeatIdx()
    local is_leave = self.customerMgr:GetCutomerLeave(bind_seat_idx)
    -- if not is_leave then
    --     return --离开不离开都可以收走
    -- end
    local plate_type = sushi:GetPlateType()
    sushi:Recycle()
    self.dishwasher:Append(plate_type)
    self.customerMgr:CleanPlate(bind_seat_idx)
end

function M:OnCleanPlateDone(green_num,blue_num,red_num)
    self.plate_list[1]:Append(green_num)
    self.plate_list[2]:Append(blue_num)
    self.plate_list[3]:Append(red_num)
end

function M:OnCustomerPay(pos,order_pos,count,alldone)
    local uiElemsBinder = self.uiElemsBinder
    if alldone then
        local trigger_combo = self.comboCmp:Append(order_pos,1)
        if trigger_combo then
            count = count + self.combo_pay_addition
            if not self.is_in_fever then
                self.cur_fever_val = self.cur_fever_val + self.fever_combo_addition
            end
        else
            if not self.is_in_fever then
                self.cur_fever_val = self.cur_fever_val + self.fever_normal_addition 
            end
        end
        if not self.is_in_fever then
            uiElemsBinder.fill.fillAmount = self.cur_fever_val 
        end
    else
        self.comboCmp:ResetCombo()
    end

    if self.cur_fever_val >= 0.99 then
        self.cur_fever_val = 0
        self.cur_fever_time = 0
        self.is_in_fever = true
        SoundManager.PlayWithPath("sushigame","se_gh_game_fever",SoundType.UI)
        uiElemsBinder.fXroot:SetActive(false)
        uiElemsBinder.fXroot:SetActive(true)
        --添加动画
        uiElemsBinder.stateAnimator:Play("")
        uiElemsBinder.stateAnimator:Play("SushiFaceAnim_Loop")

        -- --把没回收的盘子回收掉
        local plates = self.customerMgr:GetNoRecyclePlates()
        for k,v in pairs(plates or {}) do
            self:OnSushiClean(v,true)
        end
    end
    self.cashier:Append(pos,count)
end

function M:OnCustomerLeave(sushi,seat_idx)
    if self.is_in_fever then
        self:OnSushiClean(sushi,true)
    end
end

function M:OnSushiApplyDone(sushi)
    if self.is_in_fever then
       self:OnSushiClean(sushi,true) 
    end
end

function M:OnSuShiGameCtrl(ctrl_type)

    if ctrl_type == SuShiGameCtrlType.Pause then
        self.is_pause = true
        self.customerMgr:Pause()
        self.dishwasher:Pause()
        self.comboCmp:Pause()
        for k,drink in pairs(self.drink_list or {}) do
           drink:Pause()
        end
    end

    if ctrl_type == SuShiGameCtrlType.KeepGoing then
        self.is_pause = false
        self.customerMgr:KeepGoing()
        self.dishwasher:KeepGoing()
        self.comboCmp:KeepGoing()
        for k,drink in pairs(self.drink_list or {}) do
            drink:KeepGoing()
        end
    end

    --重新开始
    if ctrl_type == SuShiGameCtrlType.ReStart then

    end

    --游戏结束
    if ctrl_type == SuShiGameCtrlType.EndResult then
        self.is_pause = true
        self.customerMgr:Pause()
        self.dishwasher:Pause()
        self.comboCmp:Pause()
        for k,drink in pairs(self.drink_list or {}) do
            drink:KeepGoing()
        end
        local income = self.cashier:GetInCome()
        local comboNum = self.comboCmp:GetComboNum()
        local orderNum = self.customerMgr:GetOrderNum()
        self.sushiGameModel:gameCanteenResult(self.my_user_id,self.acitivtyId,income,self.cur_time,orderNum,comboNum)
        UIHelper.ShowView(UIViewDef.SuShiGameResult,income,self.acitivtyId)
    end

    --退出游戏
    if ctrl_type == SuShiGameCtrlType.ExitGame then
        GameHelper.PlayDefaultBGM()
        self.sushiGameModel:gameCanteenInfo(self.acitivtyId)
        self:Close()
    end

    if ctrl_type == SuShiGameCtrlType.TimeOut then
        self.is_pause = true
        self.customerMgr:Pause()
        self.dishwasher:Pause()
        self.comboCmp:Pause()
        for k,drink in pairs(self.drink_list or {}) do
            drink:KeepGoing()
        end
        local income = self.cashier:GetInCome()
        local comboNum = self.comboCmp:GetComboNum()
        local orderNum = self.customerMgr:GetOrderNum()
        self.sushiGameModel:gameCanteenResult(self.my_user_id,self.acitivtyId,income,self.cur_time,orderNum,comboNum)
        UIHelper.ShowView(UIViewDef.SuShiGameResult,income,self.acitivtyId)
    end
end

function M:OnMouseRightDown()

    self:OnClickSelectMask()
end

function M:OnUpdate()
    if not self.is_game_start then
        return
    end
    if self.is_pause then
        return
    end
    self.cur_time = self.cur_time + Time.deltaTime
    if self.cur_time >= self.game_time then
        self.is_game_start = false
        --游戏结束
        self:OnSuShiGameCtrl(SuShiGameCtrlType.TimeOut)
    else
        local uiElemsBinder = self.uiElemsBinder
        local less = math.floor(self.game_time - self.cur_time)
        uiElemsBinder.openTime.text = DateUtil.FormatServerTime5(less)
    end

    if self.is_in_fever then
        self.cur_fever_time = self.cur_fever_time + Time.deltaTime
        if self.cur_fever_time >= self.fever_keep_time then
            self.is_in_fever = false
            self.cur_fever_time = 0
            self.uiElemsBinder.fXroot:SetActive(false)
            self.uiElemsBinder.stateAnimator:Play("")
            self.uiElemsBinder.stateAnimator:Play("SushiFaceAnim_Default")
        else
            --進度條倒著
            local uiElemsBinder = self.uiElemsBinder
            local less = 1 - (self.cur_fever_time / self.fever_keep_time)
            uiElemsBinder.fill.fillAmount = less
        end
    end

    if self.is_pc then
        if csharp.Input.GetMouseButtonDown(1) then
            self:OnMouseRightDown()
        end
    end

end

--界面销毁
function M:OnDestroy()

    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end

    UpdateBeat:Remove(self.OnUpdate, self)

    self.dishwasher:Destroy()
    self.customerMgr:Destroy()
    self.comboCmp:Destroy()
    self.cashier:Destroy()
    self.dishwasher = nil
    self.customerMgr = nil
    self.comboCmp = nil
    self.cashier = nil

    for _,drink in pairs(self.drink_list or {}) do
        drink:Destroy()
    end
    self.drink_list = {}

    for _,plate in pairs(self.plate_list or {}) do
        plate:Destroy()
    end
    self.plate_list = {}

    if self.makeing_sushi then
        self.makeing_sushi:Destroy()
        self.makeing_sushi = nil
    end
end

function M:OnClickSelectMask()
   local uiElemsBinder = self.uiElemsBinder
   uiElemsBinder.selectMask:SetActive(false)
   if self.select_drink then
      self.select_drink:ReSetOriginContainer()
      self.select_drink =  nil
      if self.makeing_sushi then
         self.makeing_sushi:ReSetOriginContainer()
      end
   end

   if self.select_sushi then
      self.select_sushi:ReSetOriginContainer()
      self.select_sushi = nil
   end
end


function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M