--ins TimeProgres 
local TimerTable = require "Common/TimerTable"
local TimeNode   = require "UIView/MiniGame/SkillMahjong/TimeNode"
local DangerNode = require "UIView/MiniGame/SkillMahjong/DangerNode"
local M          = class()

function M:ctor(go,uiResLoaderCmptCache,parent)
    self.go                   = go
    self.parent               = parent
    self.transform            = go.transform
    self.elemsBinder          = CommonHelper.GetUIElemBinder(self.go)
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.skillMahjongModel    = GameModules.ModelMgr:GetModel(EModelType.SkillMahjongModel)
    self.timerTable           = nil
    self.cur_precent          = 0
    self.events               = nil
    self.cur_time             = 0
    self.max_time             = 24 * 60 * 60 
    self.danger_cmp_list      = {}
    self.total_width          = 452
    self:Init()
    self:InitEvent()
    self:UpdateLanguage()
end

function M:Init()
    local elemsBinder = self.elemsBinder
    self.timerTable = TimerTable.new()
end

function M:InitEvent()
    local elemsBinder = self.elemsBinder

end

function M:SetActive(flag)
    self.go:SetActive(false)
end

function M:Destroy() 
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
end

function M:SetPrecent(precent)
    local elemsBinder = self.elemsBinder
    elemsBinder.fill.fillAmount = precent
    local offset_x = self.total_width * precent - 9
    self.cur_precent = precent
    local aim_cmp = nil
    elemsBinder.address.transform.localPosition = Vector3.New(offset_x,11.5,0)
    for k,cmp in pairs(self.danger_cmp_list or {}) do
        if self.cur_precent <= cmp:GetPrecent() then
            aim_cmp = cmp
            break
        end
    end
    if aim_cmp  then
        elemsBinder.dangerBubble.gameObject:SetActive(true)
        local pos =  aim_cmp:GetLocalPos()
        local time = aim_cmp:GetTime()
        local tb = DateUtil.Sec2HMS(time) 
        local time_str = string.format("%02d:%02d",tb.hour,tb.min)
        pos.x = pos.x + 27 / 2
        elemsBinder.dangerBubble.localPosition = pos
        elemsBinder.dangerContent.text = string.format(i18NStr.act_4anniv_game_title_011,time_str)   
    else
        elemsBinder.dangerBubble.gameObject:SetActive(false)
    end

end

function M:SetCurTime(time)
    self.cur_time = time
    local elemsBinder = self.elemsBinder 
    local tb = DateUtil.Sec2HMS(time) 
    elemsBinder.time.text = string.format("%02d:%02d",tb.hour,tb.min)
    self:UpdateCurPrcent()
end

function M:UpdateCurPrcent()
    self:SetPrecent(self.cur_time / self.max_time)
end

function M:SetTimeEvents(events)
    self.events = events
    for k,cmp in pairs(self.danger_cmp_list or {}) do
        cmp:SetActive(false)
    end

    for k,item in pairs(events or {}) do
        local cmp = self:GetOrCreateDangerCmp(k)
        local prcent = item.time / self.max_time
        cmp:SetActive(true)
        cmp:SetPrecent(prcent)
        cmp:SetTime(item.time)
    end
end

function M:GetOrCreateDangerCmp(idx)
    local elemsBinder = self.elemsBinder
    local cmp = self.danger_cmp_list[idx]
    if cmp == nil then
        local go = FunctionUtil.newObject(elemsBinder.dangerTag,  elemsBinder.fIllBgRtf)
        cmp = DangerNode.new(go,self)
        self.danger_cmp_list[idx] = cmp
    end
    return cmp
end

function M:GetPrecent()
    return self.cur_precent
end

function M:UpdateLanguage()
    local elemsBinder = self.elemsBinder
end



return M
