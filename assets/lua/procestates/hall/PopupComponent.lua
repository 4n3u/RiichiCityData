--[[
--  File Name: MutexViewSelector:lua
--  Description:  大厅弹出组件、
--  Revisions:
--]]
local TimerTable = require "Common/TimerTable"
local PopupComponent = class()

local EHallPopupType = EnumDefine.EHallPopupType
local EHallPopupStatus = EnumDefine.EHallPopupStatus

function PopupComponent:Init()
    Event.AddSelfListener(self, NetEvt.c2s_req_gift, self.OnNetEvt_c2s_req_gift)
    Event.AddSelfListener(self, NetEvt.s2c_gift_notice, self.OnNetEvtGiftNotice)
    Event.AddSelfListener(self, NetEvt.c2s_req_multi_sign_in_list, self.OnNetEvtSignInList)

    self.hallModelCache = GameModules.ModelMgr:GetModel(EModelType.Hall)
    self.timerTable = TimerTable.new()
    self:StartPopupSequence()
end

function PopupComponent:Release()
    Event.RemoveSelfListener(self)

    self.timerTable:Clear()
end


-- 设置弹出参数
function PopupComponent:SetPopupParam(popupType, ...)
    local tmpViewInfo = self.popupType2ViewInfo[popupType]
    tmpViewInfo.params = {...}
end

-- 弹出序列
function PopupComponent:StartPopupSequence()
    self.popupType2ViewInfo = {
        [EHallPopupType.RokieGift] = {viewDef = UIViewDef.RokieGift},
        [EHallPopupType.Signin] = {viewDef = UIViewDef.SignIn},
    }

    -- 弹出队列 --
    local tmpModelMgr = GameModules.ModelMgr
    tmpModelMgr:GetModel(EModelType.Gift):req_gift(const.gift.pos.register) -- 礼包
    tmpModelMgr:GetModel(EModelType.SignIn):req_multi_sign_in_list() -- 请求签到数据

    self.timerTable:Append(self.OnTimerCheckPopupNext, 0.5, -1, self)
end

-- 礼包响应
function PopupComponent:OnNetEvt_c2s_req_gift(pos, count)
    if count == 0 then
        -- if pos == const.gift.pos.register then
            self.hallModelCache:SetPopupTypeStatus(EHallPopupType.RokieGift, EHallPopupStatus.Finish)
        -- end
    end
end

-- 礼包推送
function PopupComponent:OnNetEvtGiftNotice(giftPos)
    if giftPos == const.gift.pos.register then
        self.hallModelCache:SetPopupTypeStatus(EHallPopupType.RokieGift, EHallPopupStatus.Ready)
    end
end

-- 签到
function PopupComponent:OnNetEvtSignInList()
    local tmpIsSignIned = GameModules.ModelMgr:GetModel(EModelType.SignIn):IsSignInedToday()
    local tmpPopupStatus = (tmpIsSignIned and EHallPopupStatus.Finish or EHallPopupStatus.Ready)
    self.hallModelCache:SetPopupTypeStatus(EHallPopupType.Signin, tmpPopupStatus)
end

-- 检测是否弹出下一类型（后续增加弹出类型不需要关注）
function PopupComponent:OnTimerCheckPopupNext()
    local tmpCurrPopupType = self.hallModelCache:GetCurrPopupType()

    if tmpCurrPopupType == EHallPopupType.None then
        return
    end

    local tmpPopupStatus = self.hallModelCache:GetPopupTypeStatus(tmpCurrPopupType)
    local tmpViewInfo = self.popupType2ViewInfo[tmpCurrPopupType]

    if tmpViewInfo == nil or tmpViewInfo.viewDef == nil then
        logError("PopupComponent:OnTimerCheckPopupNext viewInfo or viewDef is nil!")
        return
    end

    if tmpPopupStatus == EHallPopupStatus.Ready then -- 准备就绪状态
        if tmpViewInfo.params ~= nil then
            local param_num = table.maxn(tmpViewInfo.params)
            local param1, param2, param3, param4, param5, param6 = unpack(tmpViewInfo.params, 1, param_num)
            UIHelper.ShowView(tmpViewInfo.viewDef, param1, param2, param3, param4, param5, param6)
        else
            UIHelper.ShowView(tmpViewInfo.viewDef)
        end
        self.hallModelCache:SetPopupTypeStatus(tmpCurrPopupType, EHallPopupStatus.Showing)
    elseif tmpPopupStatus == EHallPopupStatus.Showing then -- 显示状态
        if not UIHelper.IsViewShow(tmpViewInfo.viewDef) then -- 如果UI已经关闭了 将状态设为完成
            self.hallModelCache:SetPopupTypeStatus(tmpCurrPopupType, EHallPopupStatus.Finish)
        end
    end
end

return PopupComponent