local M = class()
local TimerTable = require "Common/TimerTable"
local DirectiveCardBase = require "UIView/Room/Common/DirectiveCardBase"
local cache_vec3 = Vector3.New(0, 0, 0)

--指令状态（挂在头像上的）

function M:ctor(go,idx,uiResLoaderCmptCache,prefabLoader,parent)
    self.go = go
    self.parent = parent
    self.idx = idx
    self.binder = nil
    self.call_back_fun = nil
    self.data = nil
    self.timerTable = nil
    self.delay_timer = nil
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.prefabLoader = prefabLoader
    self.elemsBinder = CommonHelper.GetUIElemBinder(go)
    LocalizationUtil.UpdateFont(self.go,self.elemsBinder)
    self.stateBinder = {}
    local atkBinder = CommonHelper.GetUIElemBinder(self.elemsBinder.lnvasionGo)
    atkBinder.numTxt.text = 0
    local interBinder = CommonHelper.GetUIElemBinder(self.elemsBinder.interferenceGo)
    interBinder.numTxt.text = 0
    local unkonwBinder = CommonHelper.GetUIElemBinder(self.elemsBinder.unknownGo)
    unkonwBinder.numTxt.text = 0
    self.stateBinder[2] = atkBinder
    self.stateBinder[3] = interBinder
    self.stateBinder[4] = unkonwBinder
    self.effect_card_ins = nil --专门用来做表现的卡
    self.play_eff_cor = nil
    self.trigger_eff_cor = nil
    self:Init()
    self:InitEvent()
end

function M:Init()
    self.timerTable = TimerTable.new()
end

function M:InitEvent()    
    local elemsBinder = self.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.go, self.OnClickDirective)
end

function M:BinderEvent(binder,call_back_fun)
    self.binder = binder
    self.call_back_fun = call_back_fun
end

function M:Refresh(data,play_anim_type,broken_data)
    --刷新数据
    self.data = data
    if play_anim_type then
        --加入流程
        self:StopPlayEffCor()
        self.play_eff_cor = coroutine.start(self.PlayEffectCor,self, data,play_anim_type,broken_data)
    else
        self:RefreshDisplay(self.data)
    end
end

function M:PlayEffectCor(data,play_anim_type,broken_data)

    local binder = self.stateBinder[play_anim_type]
    if binder then
        --等牌打完
        coroutine.wait(1.2)

        self.timerTable:Append(function()
            binder.go:SetActive(false)
            binder.go:SetActive(true)
            binder.animator:Play("DirectiveAppearFX",0,0)
        end,0,1)
     
        if broken_data then
            SoundManager.PlayWithPath(EResType.DirectiveWar,"tag_disappear",SoundType.UI)
        else
            SoundManager.PlayWithPath(EResType.DirectiveWar,"tag_appear",SoundType.UI)
        end
        coroutine.wait(0.6)
        self:RefreshDisplay(data)  
        --这里需要一个牌背销毁的表现
        if broken_data then        
            if self.effect_card_ins == nil then
                local go = self:GetCardGo()
                self.effect_card_ins = DirectiveCardBase.new(go,self.uiResLoaderCmptCache,self)
                self.effect_card_ins:SetLocalScale(cache_vec3:Set(0.75,0.75,0.75))
            end

            self.effect_card_ins:SetActive(false)
            --普通卡被破坏
            if broken_data.type == EnumDefine.DirBrokenType.Normal then
                self.effect_card_ins:SetCardDisplay(broken_data.card_data)
            end
            --陷阱卡被破坏
            if broken_data.type == EnumDefine.DirBrokenType.Trap then
                self.effect_card_ins:SetTrapDisplay()
            end
            self.effect_card_ins:SetActive(true)
            coroutine.wait(0.8)
            self.effect_card_ins:PlayAnim(EnumDefine.DirCardAnimType.CardBeBroken)
            self.effect_card_ins:PlayAudioEff("card_broken")
            coroutine.wait(1.5)
            --#
            self.effect_card_ins:SetActive(false)
        end
    end
end

--触发->卡(触发一次少一张卡)
function M:Trigger(look_chair_id,chair_id,trigger_data,new_data)
    local elemsBinder = self.elemsBinder
    if trigger_data == nil then
        return
    end
    self:StopTriggerEffCor()
    self.trigger_eff_cor = coroutine.start(self.TriggerEffectCor,self,look_chair_id,chair_id, trigger_data,new_data)
end

function M:TriggerEffectCor(look_chair_id,chair_id,trigger_data,new_data)
    --等牌出完
    local cfg = Configuration.directive_card_config[trigger_data.card]
    local use_tag = cfg.player_tag
    if look_chair_id ~= chair_id then
        --切换到未知
        if use_tag == 3 then
            use_tag = 4
        end
    end
    local binder = self.stateBinder[use_tag]
    if binder then
        --做动画表
        binder.go:SetActive(false)
        binder.go:SetActive(true)
        binder.animator:Play("DirectiveAppearFX",0,0)
        SoundManager.PlayWithPath(EResType.DirectiveWar,"tag_disappear",SoundType.UI)
    end
    coroutine.wait(0.5)
    self:Refresh(new_data)
end


function M:RefreshDisplay(data)
    local elemsBinder = self.elemsBinder
    if data == nil then
        return
    end
    --剩余的卡
    local left_num = data.hand_cards_num
    if left_num and left_num >= 0 then
        elemsBinder.leftCardNum.text = left_num
        elemsBinder.leftGo:SetActive(true)
    else
        elemsBinder.leftGo:SetActive(false)
    end

    --进攻的卡
    local atkBinder = self.stateBinder[2]
    if data.to_effect_cards then
        local num = #data.to_effect_cards
        if num > 0 then
            atkBinder.numTxt.text = num
            atkBinder.go:SetActive(true)
        else
            atkBinder.numTxt.text = 0
            atkBinder.go:SetActive(false)
        end
    else
        atkBinder.go:SetActive(false)
    end

    --相对于自己未知的卡
    local interBinder = self.stateBinder[3]
    if data.to_effect_unknown_cards then
        local num = #data.to_effect_unknown_cards
        if num > 0 then
            interBinder.numTxt.text = num
            interBinder.go:SetActive(true)
        else
            interBinder.numTxt.text = 0
            interBinder.go:SetActive(false)
        end
    else
        interBinder.go:SetActive(false)
    end

    --未知的卡
    local unknow_num = data.to_effect_unknown_cards_num
    local unKnowBinder = self.stateBinder[4]
    if unknow_num and unknow_num > 0 and not data.is_master then
        unKnowBinder.numTxt.text = unknow_num
        unKnowBinder.go:SetActive(true)
    else
        unKnowBinder.go:SetActive(false)
    end
end

function M:GetCardGo()
    local card_pf = self.prefabLoader:Load(EResType.Room,GameParam.DirectiveCardName)
    local cardGo = FunctionUtil.newObject(card_pf,self.elemsBinder.node.transform)
    return cardGo
end

function M:OnClickDirective()
    if self.call_back_fun then
        self.call_back_fun(self.binder,self.idx)
    end
end

function M:GetData()
    return self.data
end

function M:SetActive(flag)
    self.go:SetActive(flag)
end

function M:SetActiveLight(flag)
    if flag == nil then
        return
    end
    local elemsBinder = self.elemsBinder
    self.timerTable:Append(function()
        elemsBinder.tingLight:SetActive(false)
        elemsBinder.tingLight:SetActive(flag)
    end,0,1)

    if flag then
        SoundManager.PlayWithPath(EResType.DirectiveWar,"tag_ting",SoundType.UI)
    end
end

function M:StopPlayEffCor()
    if self.play_eff_cor then
        coroutine.stop(self.play_eff_cor)
        self.play_eff_cor = nil
    end
end

function M:StopTriggerEffCor()
    if self.trigger_eff_cor then
        coroutine.stop(self.trigger_eff_cor)
        self.trigger_eff_cor = nil
    end
end


function M:StopDelayTimer()
    if self.delay_timer then
        self.delay_timer:Stop()
        self.delay_timer = nil
    end
end

function M:Destroy()
    self:StopDelayTimer()
    if self.timerTable then 
        self.timerTable:Clear()
        self.timerTable = nil
    end
    self:StopTriggerEffCor()
    self:StopPlayEffCor()
end

function M:UpdateLanguage()
    if self.go and self.elemsBinder then
        LocalizationUtil.UpdateFont(self.go,self.elemsBinder)
        if self.effect_card_ins then
            self.effect_card_ins:UpdateLanguage()
        end
    end
end

return M