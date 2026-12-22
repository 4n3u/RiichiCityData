--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2022/7/26 17:27:18
    Comment: 通用的规则描述框(多用于活动说明)
]]

local UIViewBase = require "Modules/UIView/UIViewBase"
local M          = class(UIViewBase)

local ab_2_point = {

    ["1_2"] = {min = 1,max = 2},
    ["2_3"] = {min = 3,max= 3},
    ["3_4"] = {min = 4,max = 4},
    ["4_5"] = {min = 5,max = 5},
    ["5_6"] = {min = 6,max = 6},
    ["6_7"] = {min = 5,max = 5},
    ["7_8"] = {min = 4,max = 4},
    ["8_9"] = {min = 3,max = 3},
    ["9_10"] = {min = 1,max = 2},
}

function M:ctor()


end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    local uiElemsBinder = self.uiElemsBinder
    self.IsRolling = false
    self.pingPongTime = 0
    self.speed =  150
    self.minAngle = -64
    self.maxAngle = 64
    self.randomStart = false
    self.arrowPoint = uiElemsBinder.arrowPoint
    self.arrow = uiElemsBinder.arrow
    self.pointAngles = {}
    self.playerTurn = false
    self.player_hp_eles = {}
    self.other_hp_eles = {}
    self.fill_pg_val = 0
    self.play_touzi_cor = nil
    self.player_hp = 3
    self.other_hp = 3

    for k,go in pairs(uiElemsBinder.playerHps or {}) do
        local ele =  CommonHelper.GetUIElemBinder(go)
        table.insert(self.player_hp_eles,ele)
    end

    for k,go in pairs(uiElemsBinder.otherHps or {}) do
        local ele =  CommonHelper.GetUIElemBinder(go)
        table.insert(self.other_hp_eles,ele)
    end
end

function M:OnShow()
    local uiElemsBinder = self.uiElemsBinder
    -- activity_urstyling6_game_text_001

    self:CachePointAngles()
    UpdateBeat:Add(self.OnUpdate, self)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn2, self.OnClickClose2)
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.rollBtn, self.OnClcikRoll)

    Event.AddSelfListener(self, InternalEvt.on_cxl_ur_game_point_ctrl, self.OnCxlURGamePointCtrl)
    Event.AddSelfListener(self, InternalEvt.on_cxl_ur_game_page_ctrl, self.OnCxlURGamePageCtrl)
    Event.AddSelfListener(self, InternalEvt.on_cxl_ur_game_win_ctrl, self.OnCxlURGameWinCtrl)
    Event.AddSelfListener(self, InternalEvt.on_cxl_ur_game_qte_trigger, self.OnCxlURGameQteTrigger)
    Event.AddSelfListener(self, InternalEvt.on_cxl_ur_game_hp_unpdate, self.OnCxlUrGameHpUnpdate)
    Event.AddSelfListener(self, InternalEvt.on_cxl_ur_game_fill_update, self.OnCxlUrGameFillUpdate)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    if self.play_touzi_cor ~= nil then
        coroutine.stop(self.play_touzi_cor)
        self.play_touzi_cor = nil
    end
    UpdateBeat:Remove(self.OnUpdate, self)
end

function M:OnUpdate()
    
    if not self.IsRolling then
        return
    end
    self.pingPongTime = self.pingPongTime + self.speed * Time.deltaTime
    local angle = self.minAngle + Mathf.PingPong(self.pingPongTime, self.maxAngle - self.minAngle)
    self.arrowPoint.localRotation = Quaternion.Euler(0, 0, angle)
end

function M:OnCxlURGamePointCtrl(idx,point,animation)
    local uiElemsBinder = self.uiElemsBinder
    if idx == 0 then
        uiElemsBinder.rollBox.sprite = self:GetPointSpr(point)
        self:PlaySound("se_skin_1005005_touzi")
    end

    if idx == 1 then
        uiElemsBinder.otherRoll.gameObject:SetActive(true)
        uiElemsBinder.otherRoll.sprite = self:GetPointSpr(point)
    end

    if idx == -1 then
        uiElemsBinder.otherRoll.gameObject:SetActive(false)
        uiElemsBinder.playerRoll.gameObject:SetActive(false)
    end
end

function M:OnCxlURGameWinCtrl(idx)
    local uiElemsBinder = self.uiElemsBinder
    if idx == 0 then
        --平局
        uiElemsBinder.winTagPlayer:SetActive(false)
        uiElemsBinder.winTagOther:SetActive(false)
    end

    if idx == 1 then
        --其他赢
        uiElemsBinder.winTagPlayer:SetActive(false)
        uiElemsBinder.winTagOther:SetActive(true)
        self:PlaySound("se_skin_1005005_sheng")
    end

    if idx == 2 then
       --玩家赢
       uiElemsBinder.winTagPlayer:SetActive(true)
       uiElemsBinder.winTagOther:SetActive(false)
       self:PlaySound("se_skin_1005005_sheng")         
    end
end

function M:OnCxlURGamePageCtrl(page_idx,flag)
    local uiElemsBinder = self.uiElemsBinder
    local page_go = nil
    if page_idx == 1 then
        page_go = uiElemsBinder.page1
    end
    if page_idx == 2 then
        page_go = uiElemsBinder.page2
    end
    if page_idx == 3 then
        page_go = uiElemsBinder.page3
    end
    page_go:SetActive(flag)
end

function M:OnCxlURGameQteTrigger(idx)
    local uiElemsBinder = self.uiElemsBinder
    if idx == 1 then
        --开始qte
        self.playerTurn = true
        self.pingPongTime = self.randomStart and  math.random(0, (self.maxAngle - self.minAngle) * 2) or 0
        self.IsRolling = true
        uiElemsBinder.rB:SetActive(true)
        --筛子开始滚动
        if self.play_touzi_cor ~= nil then
            coroutine.stop(self.play_touzi_cor)
            self.play_touzi_cor = nil
        end
        self.is_play = true
    end

    if idx == 0 then
        --开始qte
        uiElemsBinder.page3:SetActive(false)
        uiElemsBinder.rB:SetActive(false)
    end
end


function M:PlayTouZiCor()

    while self.is_play do
        local point = math.random(1,6)
        self.uiElemsBinder.rollBox.sprite = self:GetPointSpr(point)
        coroutine.wait(0.1)
    end
end

function M:OnCxlUrGameHpUnpdate(player_hp,other_hp)

    if self.player_hp ~= player_hp then
        local ele = self.player_hp_eles[self.player_hp]
        if ele then
            ele.animator:Play("Lose")
            self:PlaySound("se_skin_1005005_kouxue")
        end
        self.player_hp = player_hp
    end


    if self.other_hp ~= other_hp then
        local ele = self.other_hp_eles[self.other_hp]
        if ele then
            ele.animator:Play("Lose")
            self:PlaySound("se_skin_1005005_kouxue")
        end
        self.other_hp = other_hp
    end
end

function M:OnCxlUrGameFillUpdate(val)
    local uiElemsBinder = self.uiElemsBinder
    self.fill_pg_val = self.fill_pg_val + val
    uiElemsBinder.pgFill.fillAmount = self.fill_pg_val
end

function M:OnClcikRoll()

    if not self.playerTurn then
        return
    end
    
    local uiElemsBinder = self.uiElemsBinder
    if self.IsRolling then
        self.playerTurn = false
        local arrowAngle = self:GetArrowAngle()
        local pointA,pointB = self:GetSegment(arrowAngle)
        self.IsRolling = false
        local key = string.format("%s_%s",pointA,pointB)
        local key2 = string.format("%s_%s",pointB,pointA)
        local point = 1
        local val = ab_2_point[key] or ab_2_point[key2]
        if val then
            point = math.random(val.min,val.max)
        end

        local max_p = math.max(pointA,pointB)
        uiElemsBinder.steps[max_p]:SetActive(false)
        uiElemsBinder.steps[max_p]:SetActive(true)

        self.is_play = false
        uiElemsBinder.fX:SetActive(false)
        uiElemsBinder.fX:SetActive(true)
        uiElemsBinder.page3:SetActive(true)
        uiElemsBinder.rollBox.sprite = self:GetPointSpr(point)
        uiElemsBinder.playerRoll.gameObject:SetActive(true)
        uiElemsBinder.playerRoll.sprite = self:GetPointSpr(point)
        Event.Brocast(InternalEvt.on_cxl_ur_game_point_ctrl,3,point)
        self:PlaySound("se_skin_1005005_touzi")
        if point == 6 then 
            self:PlaySound("se_skin_1005005_datouzhi")
        else
            self:PlaySound("se_skin_1005005_putongtouzhi")
        end
    end
end

function M:GetPointSpr(point)
    local spr = self.uiResLoaderCmptCache:LoadAtlasSpr("CxlURMiniGame","center_icon_tz"..point)
    return spr
end


function M:GetArrowAngle()
    local dir = self.arrow.position - self.arrowPoint.position
    if (dir.sqrMagnitude > 0.0001) then
        return self:GetAngleFromPivot(self.arrow.position)
     end
    local z = self.arrowPoint.localEulerAngles.z
    return z > 180 and z - 360 or z
end


function M:GetAngleFromPivot(worldPos)

    local space = self.arrowPoint.parent
    local point = space:InverseTransformPoint(worldPos) - space:InverseTransformPoint(self.arrowPoint.position)
    return self:SignedAngle(Vector2.up, point)
end

function M:SignedAngle(from,to)
    local cross = from.x * to.y - from.y * to.x
    local dot   = from.x * to.x + from.y * to.y
    return Mathf.Atan2(cross, dot) * Mathf.Rad2Deg
end

function M:CachePointAngles()
    local uiElemsBinder = self.uiElemsBinder
    for k, v in ipairs(uiElemsBinder.steps or {}) do
         local angle = self:GetAngleFromPivot(v.transform.position)
         table.insert(self.pointAngles,angle)
    end
    log("self.pointAngles is %s",TableUtil.ToString(self.pointAngles))
end

function M:GetSegment(angle)
    local pointA = -1
    local pointB = -1

    local res_list = {}
    for k= 1,#self.pointAngles - 1 do
        if self.pointAngles[k] >= angle and angle >= self.pointAngles[k + 1] then
            pointA = k
            pointB = k + 1
            break
        end
    end
    return pointA,pointB
end

function M:OnClickClose()
    if not self.playerTurn then
        return
    end
    Event.Brocast(InternalEvt.on_cxl_ur_game_exit)
end

function M:OnClickClose2()
    Event.Brocast(InternalEvt.on_cxl_ur_game_exit)
end

function M:PlaySound(audio_name)
    local len = SoundManager.PlayWithRole(10050,1005002,0, audio_name, SoundType.RoleAct)
    return len
end

function M:DoDelayCose()
    
    local uiElemsBinder = self.uiElemsBinder
    if uiElemsBinder.page1.activeSelf then
        uiElemsBinder.animator1:Play("Exit")
    end
    if uiElemsBinder.page2.activeSelf then
        uiElemsBinder.animator2:Play("Exit")
    end
    self:DelayClose(GameParam.NormalPopDelayTime)
end

--界面销毁
function M:OnDestroy()
end


function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
end

return M
