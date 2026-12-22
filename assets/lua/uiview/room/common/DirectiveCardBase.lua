---@class DirectiveCardBase
local M = class()
local cache_vec3 = Vector3.New(0, 0, 0)
local DOTween = csharp.DOTween
local Ease = csharp.Ease

--指令卡Base
function M:ctor(go,uiResLoaderCmptCache,parent)
    self.go = go
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.parent = parent
    self.config = nil
    self.effect_type = EnumDefine.Card2CardEffectType.Effect
    self.elemsBinder = CommonHelper.GetUIElemBinder(go)
    self.can_use = false
    self:Init()
    self:UpdateLanguage()
    self.orin_worldPos = nil
    self.orinLocalPos = nil
    self.orinLocalRotation = nil
    self.cardIndex = 0
    self.animator = self.elemsBinder.animator
    self.audioSource = self.elemsBinder.audio
 
end

function M:GetGo()
    return self.go
end

function M:Init()

end

function M:SetCardIdx(idx)
    self.cardIndex = idx
end

function M:GetCardIdx()
    return self.cardIndex
end

function M:SetOrinPos(pos)
    self.orinLocalPos = pos
    self.go.transform.localPosition = pos
end

function M:InitOriWorldPos()
    self.orin_worldPos = self.go.transform.position
end

function M:ResetOrinPos()
    self.go.transform.localPosition = self.orinLocalPos
end

function M:SetOrinLocalRotation(angle)
    self.orinLocalRotation = angle
    self.go.transform.localRotation = angle
end

function M:ResetOrinLocalRotation()
    self.go.transform.localRotation = self.orinLocalRotation
end

--正面
function M:SetCardDisplay(data,trap_tag)
    if data == nil then
        return
    end
    self.data = data
    local elemsBinder = self.elemsBinder
    local id = data.card
    local cfg = Configuration.directive_card_config[id]
    self.config = cfg
    if cfg.card_type == 2 then
        self.effect_type = EnumDefine.Card2CardEffectType.ToEffect
    elseif cfg.card_type == 3 then
        self.effect_type = EnumDefine.Card2CardEffectType.ToEffectUnknow
    end
    elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadDirectiveIcon(id)
    elemsBinder.cardName.text = i18NStr["command_card_name_"..id]
    elemsBinder.contentDes.text = i18NStr["command_card_des_"..id]
    if trap_tag then
        elemsBinder.tag.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("DirectiveWar","card_type_bumingganrao")
    else
        elemsBinder.tag.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("DirectiveWar",cfg.tag)
    end
    local tip_count = 0 
    if cfg.use_tips[1] then
        elemsBinder.useTip.text = i18NStr[cfg.use_tips[1]]
        tip_count = tip_count + 1
    else
        elemsBinder.useTip.text = ""
    end
    if cfg.use_tips[2] then
        tip_count = tip_count + 1 
        elemsBinder.useTip2.text = i18NStr[cfg.use_tips[2]]
    else
        elemsBinder.useTip2.text = ""
    end
    if tip_count <= 0 then
        elemsBinder.contentDesRtf.sizeDelta = cache_vec3:Set(347,186,0)
    elseif tip_count == 1 then
        elemsBinder.contentDesRtf.sizeDelta = cache_vec3:Set(347,151,0)
    elseif tip_count == 2 then
        elemsBinder.contentDesRtf.sizeDelta = cache_vec3:Set(347,128,0)
    end
    elemsBinder.back:SetActive(false)
    elemsBinder.front:SetActive(true)
end

--补牌显示
function M:SetReplenishDisplay()
    local elemsBinder = self.elemsBinder
    elemsBinder.back:SetActive(true)
    elemsBinder.front:SetActive(false)
    elemsBinder.tag.gameObject:SetActive(false)
end

function M:SetTrapDisplay()
    local elemsBinder = self.elemsBinder
    elemsBinder.back:SetActive(false)
    elemsBinder.front:SetActive(true)
    self.data = nil
    self.effect_type = EnumDefine.Card2CardEffectType.ToEffectUnknow
    elemsBinder.tag.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("DirectiveWar","card_type_bumingganrao")
    elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadDirectiveIcon(9999)
    elemsBinder.cardName.text = i18NStr.command_card_name_unknown
    elemsBinder.contentDes.text = i18NStr.command_card_des_unknown
    elemsBinder.useTip2.text = ""
    elemsBinder.useTip.text = ""
end

function M:SetGreenHighLight(flag)
    local elemsBinder = self.elemsBinder
    elemsBinder.selectGreen:SetActive(flag)
end

function M:SetGoldHighLight(flag)
    local elemsBinder = self.elemsBinder
    elemsBinder.selectGlod:SetActive(flag)
end

function M:SetActive(flag)
    local go = self.go
    if go == nil then
        return
    end
    self.animator:Play("New State")
    go:SetActive(flag)
end

function M:SetPosition(pos)
    self.go.transform.position = pos
end

function M:SetLocalScale(local_scale)
    self.go.transform.localScale = local_scale
end

function M:SetCanUse(flag)
    local elemsBinder = self.elemsBinder
    self.can_use = flag
    self:SetGreenHighLight(flag)
end

function M:GetCanUse()
    return self.can_use
end

function M:GetData()
    return self.data
end

function M:GetConfig()
    return self.config
end

function M:GetCardId()
    if self.config == nil then
        return 
    end
    return self.config.id
end

function M:GetExInfoCfg()
    local cfg = self.config 
    if cfg == nil then
        return nil
    end
    return cfg.ex_infos
end

function M:GetEffectType()
    return self.effect_type
end

--飞牌动作
function M:DoFlyCardAni(aim_pos,aim_scale,aim_time,delay,call_back)
    delay = delay or 0
    aim_time = aim_time or 0.25
    local seq = DOTween.Sequence()
    seq:SetAutoKill(true)
    local card_go = self.go
    local act1 = card_go.transform:DOMove(aim_pos ,aim_time):SetEase(Ease.InSine)
    local act2 = card_go.transform:DOScale(aim_scale,aim_time):SetEase(Ease.InSine)
    seq:Append(act1)
    seq:Join(act2)
    seq:SetDelay(delay)
    if call_back then
        seq:OnComplete(function ()
            call_back()
        end)
    end
end

--手牌展开补充
function M:DoCardExpand(orgin_pos,time,delay,call_back)
    local to_pos = self.orin_worldPos
    self.go.transform.position = orgin_pos
    local seq = DOTween.Sequence()
    seq:SetDelay(delay)
    local act1 = self.go.transform:DOMove(to_pos,time):SetEase(Ease.InSine)
    seq:Append(act1)
    if call_back then
        seq:OnComplete(function ()
            call_back()
        end)
    end
end

function M:DoCardClose(to_pos,time,delay,call_back)
    self.go.transform.position = self.orin_worldPos
    local seq = DOTween.Sequence()
    seq:SetDelay(delay)
    local act1 = self.go.transform:DOMove(to_pos,time):SetEase(Ease.InSine)
    seq:Append(act1)
    if call_back then
        seq:OnComplete(function ()
            call_back()
        end)
    end
end

function M:GetExpandOpenPos()
    return self.orin_worldPos
end

function M:PlayAnim(aim_name,delay)
    if self.animator == nil then
        return
    end
    local delay = delay or 0
    self.animator:Play(aim_name,0,-delay)
end

function M:PlayOutCardAnim(seat_idx)
    if self.animator == nil then
        return
    end
    local aim_name = ""
    if seat_idx == 1 then
        aim_name = "Go_Expand_LeftDown"
    end
    if seat_idx == 2 then
        aim_name = "Go_Expand_RightDown"
    end
    if seat_idx == 3 then
        aim_name = "Go_Expand_RightUp"
    end
    if seat_idx == 4 then
        aim_name = "Go_Expand_LeftUp"
    end
    self.animator:Update(0)
    self.animator:Play(aim_name)
end

function M:ReSetAnimDone()
    self.animator:Update(9)
end

function M:PlayAudioEff(audio_name)

    if self.audioSource == nil then
        return 
    end
    local audioClip = SoundManager.LoadSoundWithPath(EResType.DirectiveWar, audio_name)
    self.audioSource:Stop()
    self.audioSource.clip = audioClip
    self.audioSource.volume = SoundManager.GetVolume(SoundCtrlType.Audio)
    self.audioSource:Play()
end

function M:UpdateLanguage()
    --刷新多语言
    if self.data then
        self:SetCardDisplay(self.data)
    end
    local elemsBinder = self.elemsBinder
    elemsBinder.replaceTxt.text = i18NStr.command_card_text_replace_6
    LocalizationUtil.UpdateFont(self.go,self.elemsBinder)
end

function M:DestroyGo()
    if self.go then
        csharp.GameObject.DestroyImmediate(self.go)
        self.go = nil
    end
end

function M:Destroy()

end

return M