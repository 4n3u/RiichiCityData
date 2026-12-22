local TimerTable = require "Common/TimerTable"
local M          = class()
local cache_vec3 = Vector3.New(0, 0, 0)
local MaxShowTime = 5
local MinPopTime  = 7
local MaxPopTime  = 12

local Idx2RoleSpr = {
    [1] = "role_1",
    [2] = "role_3",
    [3] = "role_2",
    [4] = "role_4",
    [5] = "role_5",
}

local Idx2RoleId = {
    [1] = 20007,
    [2] = 10037,
    [3] = 10038,
    [4] = 10039,
    [5] = 10001
}

local BubbleType = {
    Show = 1,
    Idle = 2,
    Move = 3,
}

function M:ctor(go,uiResLoaderCmptCache,parent)
    self.go                   = go
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.parent               = parent
    self.elemsBinder          = CommonHelper.GetUIElemBinder(go)
    self.bubbleBinder         = nil
    self.roles                = {}
    self.select_idx           = 1
    self.datas                = nil
    self.timerTable           = nil
    self.next_play_timer      = nil
    self.is_show_role         = false
    self.cur_bubble_type      = nil
    self.bubble_configs       = nil
    self.count_down_timer     = nil
    self.bef_open_time        = 0
    self:Init()
end

function M:Init()
    self.timerTable   = TimerTable.new()
    local elemsBinder = self.elemsBinder
    self.bubbleBinder = CommonHelper.GetUIElemBinder(elemsBinder.bubbleBox)
    for idx,go in pairs(elemsBinder.roles or {}) do
        local ele = CommonHelper.GetUIElemBinder(go)
        self.roles[idx] = ele
        UITools.AddSelfClickHandle(self,go,self.OnSelectRole,idx)
    end
    elemsBinder.rayMask.onPointEvent = function()
        self:OnClickRoleShow()
    end
    UITools.AddSelfClickHandle(self,elemsBinder.curRole,self.OnClickRoleShow)
end

function M:OnClickRoleShow()
    local elemsBinder = self.elemsBinder
    local cur_time = os.time()
    if cur_time - self.bef_open_time >= 1 then
        self.bef_open_time = os.time()
        self.is_show_role = not self.is_show_role
        elemsBinder.select:SetActive(self.is_show_role)
        if self.is_show_role then
            elemsBinder.rolesGo:SetActive(true)
            elemsBinder.animator:Play("")
            elemsBinder.animator:Play("RoleNodeLeftAnim1_Open")
            SoundManager.PlayWithPath("actsg", "se_list_open", SoundType.UIBg)
            CommonHelper.GameFlowLog("activity_sg_grid_btn_partner_list_display")
        else
            elemsBinder.animator:Play("")
            elemsBinder.animator:Play("RoleNodeLeftAnim1_Close")
            self.timerTable:Append(function()
                elemsBinder.rolesGo:SetActive(false)
            end,0.5,1)
            SoundManager.PlayWithPath("actsg", "se_list_close", SoundType.UIBg)
        end
    end
end

function M:SetDisplay(datas,eventID)
    eventID = (eventID == nil or eventID == 0) and 209 or eventID
    self.datas = datas
    for idx,ele in pairs(self.roles or {}) do
        local item = datas[idx]
        if item then
            ele.go:SetActive(true)
            local sprite_name = Idx2RoleSpr[item]
            ele.head.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ActivitySgWalking",sprite_name)
            ele.head:SetNativeSize()
        else
            ele.go:SetActive(false)
        end
    end
    --获取配置信息
    local configs = Configuration.sg_partner_event_config
    local cfg = configs[eventID]
    if cfg then
        self.bubble_configs = cfg
    end
end

function M:OnSelectRole(go,idx)
    self.select_idx = idx
    local roleNum = self.datas[self.select_idx]
    local roleId = Idx2RoleId[roleNum]
    self:RefreshRoleSelect()
    self:OnClickRoleShow()
    Event.Brocast(InternalEvt.on_sg_changerole,roleNum,roleId)
end

function M:SetCurRole(idx)
    for _,v in pairs(self.datas or {}) do
        if v == idx then
            self.select_idx = _
            break
        end
    end
   
    self:RefreshRoleSelect()
end

function M:RefreshRoleSelect()
    local elemsBinder = self.elemsBinder
    local role = self.datas[self.select_idx]
    local sprite_name = Idx2RoleSpr[role]
    elemsBinder.head.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ActivitySgWalking",sprite_name)
    elemsBinder.head:SetNativeSize()
    --播放登场气泡
    self:PlayShowBubble()
end

function M:PlayShowBubble()
    self.cur_bubble_type = BubbleType.Show
    self:SetBubbleMsg()
end

function M:SetIdleBulle()
    self.cur_bubble_type = BubbleType.Idle
end

function M:PlayMoveBubble()
    self.cur_bubble_type = BubbleType.Move
    self:SetBubbleMsg()
end

function M:SetActive(flag)
    self.go:SetActive(flag)
end

function M:GetSelectRoleId()
    local role = self.datas[self.select_idx]
    return Idx2RoleId[role]
end


function M:GetBubbleConfig()
    return self.bubble_configs
end

function M:SetBubbleMsg()
    self:StopCountDownTimer()
    self:StopNextPlayTimer()
    local bubbleBinder = self.bubbleBinder
    local msgs = {}
    local msg = ""
    local roleNum = self.datas[self.select_idx]
    if self.cur_bubble_type == BubbleType.Show then
        msgs = self.bubble_configs.appearingSay
    end
    if self.cur_bubble_type == BubbleType.Idle then
        msgs = self.bubble_configs.idleSay
    end

    if self.cur_bubble_type == BubbleType.Move then
        msgs = self.bubble_configs.moveSay
    end
    local idx = math.random(1,#msgs)
    if idx > 0  then
        local key = msgs[idx].."_"..roleNum
        local msg = i18NStr[key]
        bubbleBinder.go:SetActive(true)
        bubbleBinder.content.text = msg
    else
        bubbleBinder.go:SetActive(false)
    end 

    if self.cur_bubble_type == BubbleType.Show then
        self.cur_bubble_type = BubbleType.Idle
    end

    self.count_down_timer = self.timerTable:Append(function()
        bubbleBinder.go:SetActive(false)
        local delay_time = math.random(MinPopTime,MaxPopTime)
        self.next_play_timer = self.timerTable:Append(function()
            self:SetBubbleMsg()
        end,delay_time,1)
    end,MaxShowTime,1) 
end

function M:Destroy()
  
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    self:StopCountDownTimer()
    self:StopNextPlayTimer()
end

function M:StopCountDownTimer()
    if self.count_down_timer then
        self.count_down_timer:Stop()
        self.count_down_timer = nil
    end
end

function M:StopNextPlayTimer()
    if self.next_play_timer then
        self.next_play_timer:Stop()
        self.next_play_timer = nil
    end
end

function M:UpdateLanguage()

end

return M