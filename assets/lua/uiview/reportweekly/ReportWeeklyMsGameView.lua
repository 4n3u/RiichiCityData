--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2026/11/26
    Comment     : 周报Ms游戏界面
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local TimerTable = require "Common/TimerTable"
local M          = class(UIViewBase)
local MaxHp = 100
local HitDuration,FloatDuration = 0.3,0.65
local MaxFloatTexts,FloatGap = 4,12
local FloatMoveX,FloatMoveY = 60,60
local RoleNames = {"jk","maid","teacher"}
local cache_vec2 = Vector2.New(0,0)
local cache_vec3 = Vector3.New(0,0,0)

local function KillTween(tween)
    if tween then
        tween:Kill()
    end
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.reportWeeklyModel = GameModules.ModelMgr:GetModel(EModelType.ReportWeeklyModel)
    self.timerTable = TimerTable.new()
    self.poster_rtf = self.uiElemsBinder.rolePoster.rectTransform
    local pos,scale = self.poster_rtf.anchoredPosition,self.poster_rtf.localScale
    self.poster_pos = Vector2.New(pos.x,pos.y)
    self.poster_scale = Vector3.New(scale.x,scale.y,scale.z)
    self.hit_img = self.uiElemsBinder.hitEffGo:GetComponent("Image")
    self.float_items = {}
    self.float_cursor = 0
    self.session_id = 0
    self.hit_serial = 0
    self.hp_serial = 0
    self.is_show = false
    self.is_destroyed = false
    self.uiElemsBinder.tagEffectTxt.gameObject:SetActive(false)
    self.hit_img.raycastTarget = false
    self.uiElemsBinder.hitHpTag.raycastTarget = false
    self.uiElemsBinder.hitPgTxt.raycastTarget = false
    self.uiElemsBinder.fill.raycastTarget = false
end

function M:OnShow(role_idx)
    self:StopEffects()
    self.role_idx = RoleNames[role_idx] and role_idx or 1
    self.sprites = {}
    for idx = 1,3 do
        self.sprites[idx] = self.uiResLoaderCmptCache:LoadAtlasSpr("ReportWeeklyMsGame",
            "center_image_" .. RoleNames[self.role_idx] .. "_" .. idx)
    end
    self.normal_hp_icon = self.uiResLoaderCmptCache:LoadAtlasSpr("ReportWeeklyMsGame","center_hpslider_icon_hp_normal")
    self.zero_hp_icon = self.uiResLoaderCmptCache:LoadAtlasSpr("ReportWeeklyMsGame","center_hpslider_icon_hp_zero")
    self.hp,self.display_hp,self.hit_count = MaxHp,MaxHp,0
    self.hit_times = {}
    self.settlement_result = nil
    self.finish_effect_done = false
    self.phase = "playing"
    self.is_show = true
    self.uiElemsBinder.rolePoster.raycastTarget = true
    self:SetPosterFrame(1)
    self:RefreshHp()
    self:UpdateLanguage()
    if role_idx == 2 then
        local newpos = Vector3.New(-40,45,0)
        self.poster_pos = newpos
        self.uiElemsBinder.rolePoster.transform.localPosition = newpos
    end

end

function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.closeBtn,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.mask,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.rolePoster.gameObject,self.OnClickHit)
end

function M:OnUnInitEvent()
    UITools.RemoveSelfClickHandle(self)
    Event.RemoveSelfListener(self)
end

function M:OnClickClose()
    if not self.is_show or self.is_destroyed then
        return
    end
    self.is_show = false
    self:StopEffects()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:IsSessionActive(session_id)
    return self.is_show and not self.is_destroyed and self.session_id == session_id
end

function M:SetPosterFrame(idx)
    self.uiElemsBinder.rolePoster.sprite = self.sprites[idx]
    self.uiElemsBinder.rolePoster:SetNativeSize()
end

function M:RefreshHp()
    local ele = self.uiElemsBinder
    ele.hitPgTxt.text = string.format("%d/%d",self.hp,MaxHp)
    ele.fill.fillAmount = self.display_hp / MaxHp
    ele.hitHpTag.sprite = self.hp == 0 and self.zero_hp_icon or self.normal_hp_icon
    ele.zeroHpBg:SetActive(self.hp == 0)
end

function M:OnClickHit()
    if self.is_show and not self.is_destroyed and self.phase == "settlement_failed" then
        self.phase = "finishing"
        self:SettleGame(self.session_id)
        return
    end
    if not self.is_show or self.is_destroyed or self.phase ~= "playing" then
        return
    end
    SoundManager.Play("se_hit_frank",SoundType.UI,false)
    local now = Time.realtimeSinceStartup
    --CPS按最近1秒内的有效点击计算，包含本次点击。
    while self.hit_times[1] and now - self.hit_times[1] >= 1 do
        table.remove(self.hit_times,1)
    end
    self.hit_times[#self.hit_times + 1] = now
    local damage = #self.hit_times > 6 and 3 or 2
    self.hp = math.max(0,self.hp - damage)
    self.hit_count = self.hit_count + 1
    if self.hp == 0 then
        self.phase = "finishing"
    end
    self:RefreshHp()
    self:PlayHpTween()
    self:PlayHit()
    self:PlayFloatText()
    if self.hp == 0 then
        self:SettleGame(self.session_id)
    end
end

function M:PlayHpTween()
    KillTween(self.hp_tween)
    self.hp_serial = self.hp_serial + 1
    local serial,session = self.hp_serial,self.session_id
    self.hp_tween = csharp.Util.DOTweenFloatTo(function(value)
        if self:IsSessionActive(session) and self.hp_serial == serial then
            self.display_hp = value
            self.uiElemsBinder.fill.fillAmount = value / MaxHp
        end
    end,self.display_hp,self.hp,0.12)
    self.hp_tween:SetEase(csharp.Ease.OutCubic)
    self.hp_tween:SetUpdate(true)
end

function M:PlayHit()
    KillTween(self.hit_tween)
    self.hit_serial = self.hit_serial + 1
    local serial,session = self.hit_serial,self.session_id
    local ele = self.uiElemsBinder
    self:SetPosterFrame(2)
    ele.hitEffGo:SetActive(true)
    ele.starEffectGo:SetActive(false)
    ele.starEffectGo:SetActive(true)
    self.hit_img.color = Color.New(1,1,1,1)
    self.hit_tween = csharp.Util.DOTweenFloatTo(function(progress)
        if not self:IsSessionActive(session) or self.hit_serial ~= serial then
            return
        end
        local shake = math.sin(progress * math.pi * 8) * 8 * (1 - progress)
        self.poster_rtf.anchoredPosition = cache_vec2:Set(self.poster_pos.x + shake,self.poster_pos.y)
        local scale = 1 - math.sin(progress * math.pi) * 0.06
        self.poster_rtf.localScale = cache_vec3:Set(self.poster_scale.x * scale,self.poster_scale.y * scale,self.poster_scale.z)
        self.hit_img.color = Color.New(1,1,1,1 - progress)
    end,0,1,HitDuration)
    self.hit_tween:SetEase(csharp.Ease.Linear)
    self.hit_tween:SetUpdate(true)
    self.hit_tween:OnComplete(function()
        if not self:IsSessionActive(session) or self.hit_serial ~= serial then
            return
        end
        self:ResetHitVisual()
        self:SetPosterFrame(self.hp == 0 and 3 or 1)
        if self.hp == 0 then
            self.timerTable:Append(function()
                if self:IsSessionActive(session) then
                    self.finish_effect_done = true
                    self:ShowSettlement(session)
                end
            end,0.35)
        end
    end)
end

--所有文字同速右上飘，出生时错开包围盒后，缩小过程不会再次相交。
function M:GetFloatPosition(item)
    local rect = self.poster_rtf.rect
    local origin = self.poster_rtf:TransformPoint(Vector3.New((0.85 - self.poster_rtf.pivot.x) * rect.width,
        (0.75 - self.poster_rtf.pivot.y) * rect.height,0))
    item.rtf.position = origin
    local pos,parent_rect = item.rtf.anchoredPosition,item.rtf.parent.rect
    local width,height = item.width,item.height
    local max_x = math.min(pos.x + 220,parent_rect.width * 0.5 - math.max(width * 0.5,width * 0.325 + FloatMoveX) - FloatGap)
    local max_y = math.min(pos.y + 100,parent_rect.height * 0.5 - math.max(height * 0.5,height * 0.325 + FloatMoveY) - FloatGap)
    local min_x,min_y = math.min(pos.x - 20,max_x),math.min(pos.y - 60,max_y)
    for removed = 0,MaxFloatTexts - 1 do
        for attempt = 1,16 do
            local x = min_x + (max_x - min_x) * math.random()
            local y = min_y + (max_y - min_y) * math.random()
            local overlaps = false
            for _,other in ipairs(self.float_items) do
                if other ~= item and other.go.activeSelf then
                    local other_pos,scale = other.rtf.anchoredPosition,other.rtf.localScale
                    if math.abs(x - other_pos.x) < (width + other.width * scale.x) * 0.5 + FloatGap and
                        math.abs(y - other_pos.y) < (height + other.height * scale.y) * 0.5 + FloatGap then
                        overlaps = true
                        break
                    end
                end
            end
            if not overlaps then
                return x,y
            end
        end
        --随机位置都被占用时，先回收最早的一条，再继续取点。
        local oldest
        for _,other in ipairs(self.float_items) do
            if other ~= item and other.go.activeSelf and (not oldest or other.order < oldest.order) then
                oldest = other
            end
        end
        if oldest then
            KillTween(oldest.tween)
            oldest.go:SetActive(false)
        end
    end
end

function M:PlayFloatText()
    self.float_cursor = self.float_cursor % MaxFloatTexts + 1
    local item = self.float_items[self.float_cursor]
    if item == nil then
        local template = self.uiElemsBinder.tagEffectTxt
        local go = FunctionUtil.newObject(template.gameObject,template.rectTransform.parent)
        local txt = go:GetComponent("Text")
        item = {go = go,txt = txt,rtf = txt.rectTransform,version = 0}
        txt.raycastTarget = false
        self.float_items[self.float_cursor] = item
    end
    KillTween(item.tween)
    item.version = item.version + 1
    local version,session = item.version,self.session_id
    local color = self.uiElemsBinder.tagEffectTxt.color
    item.txt.text = self.uiElemsBinder.tagEffectTxt.text
    item.width = math.max(item.rtf.rect.width,item.txt.preferredWidth)
    item.height = math.max(item.rtf.rect.height,item.txt.preferredHeight)
    item.order = self.hit_count
    item.txt.color = Color.New(color.r,color.g,color.b,1)
    item.go:SetActive(true)
    item.rtf.anchorMin = cache_vec2:Set(0.5,0.5)
    item.rtf.anchorMax = cache_vec2:Set(0.5,0.5)
    item.rtf.localScale = cache_vec3:Set(1,1,1)
    local x,y = self:GetFloatPosition(item)
    item.rtf.anchoredPosition = cache_vec2:Set(x,y)
    item.rtf:SetAsLastSibling()
    item.tween = csharp.Util.DOTweenFloatTo(function(progress)
        if not self:IsSessionActive(session) or item.version ~= version then
            return
        end
        item.rtf.anchoredPosition = cache_vec2:Set(x + FloatMoveX * progress,y + FloatMoveY * progress)
        local scale = 1 - 0.35 * progress
        item.rtf.localScale = cache_vec3:Set(scale,scale,1)
        item.txt.color = Color.New(color.r,color.g,color.b,1 - progress)
    end,0,1,FloatDuration)
    item.tween:SetEase(csharp.Ease.Linear)
    item.tween:SetUpdate(true)
    item.tween:OnComplete(function()
        if self:IsSessionActive(session) and item.version == version then
            item.go:SetActive(false)
        end
    end)
end

function M:SettleGame(session)
    if self.phase ~= "finishing" then
        return
    end
    self.phase = "settling"
    self.reportWeeklyModel:SettleMsGame(self.role_idx,self.hit_count,function(result)
        if not self:IsSessionActive(session) or self.phase ~= "settling" then
            return
        end
        if result.rewardPending then
            --错误提示由HTTP公共流程处理，再点角色可重试结算，不重置血条。
            self.phase = "settlement_failed"
            return
        end
        self.settlement_result = result
        self:ShowSettlement(session)
    end)
end

function M:ShowSettlement(session)
    if not self.finish_effect_done or not self.settlement_result or self.phase ~= "settling" then
        return
    end
    self.phase = "reward"
    local result = self.settlement_result
    local opened = false
    local function open_end()
        if opened or not self:IsSessionActive(session) then
            return
        end
        opened = true
        local role_idx = self.role_idx
        self:Close()
        UIHelper.ShowView(UIViewDef.ReportWeeklyMsEnd,role_idx,result.totalTimes,result.firstReward)
    end
    if #result.rewards > 0 then
        CommonHelper.ShowReward(result.rewards,open_end)
    else
        open_end()
    end
end

function M:ResetHitVisual()
    self.poster_rtf.anchoredPosition = self.poster_pos
    self.poster_rtf.localScale = self.poster_scale
    self.uiElemsBinder.hitEffGo:SetActive(false)
    self.uiElemsBinder.starEffectGo:SetActive(false)
end

function M:StopEffects()
    self.session_id = self.session_id + 1
    KillTween(self.hit_tween)
    KillTween(self.hp_tween)
    self.hit_tween,self.hp_tween = nil,nil
    self.timerTable:Clear()
    for _,item in ipairs(self.float_items) do
        KillTween(item.tween)
        item.tween = nil
        item.version = item.version + 1
        if not self.is_destroyed then
            item.go:SetActive(false)
        end
    end
    --UIViewBase可能先销毁根节点，再调用OnDestroy；此时只清理回调，不再写UI。
    if not self.is_destroyed then
        self:ResetHitVisual()
    end
end

function M:OnClose()
    self.is_show = false
    self.phase = "closed"
    self:StopEffects()
    self.sprites = nil
end

function M:OnDestroy()
    if self.is_destroyed then
        return
    end
    self.is_show = false
    self.is_destroyed = true
    self:StopEffects()
    for _,item in ipairs(self.float_items) do
        FunctionUtil.destroy(item.go)
    end
    self.float_items = {}
    self.reportWeeklyModel = nil
    self.sprites = nil
    self.uiResLoaderCmptCache = nil
end

function M:UpdateLanguage()
    self.uiElemsBinder.tagEffectTxt.text = i18NStr.weekly_report_canan_game_6
end

return M
