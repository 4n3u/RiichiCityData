local TimerTable = require "Common/TimerTable"
local M = class()
function M:ctor(go, content,pos,screenW,screenH,channel_idx,speed,my_user_id,root)
    self.Go = go
    self.timerTable = TimerTable.new()
    self.elemsBinder = CommonHelper.GetUIElemBinder(go)
    self.elemsBinder.barrageTxt.text = content.word
    csharp.Util.ForceRebuildLayoutImmediate(self.elemsBinder.barrageRtf)
    self.curWidth =  self.elemsBinder.barrageRtf.rect.width
    self.originPos = pos
    self.elemsBinder.barrageRtf.anchoredPosition = pos
    self.speed = speed 
    self.screenW = screenW
    self.screenH = screenH
    self.channelIdx = channel_idx
    self.elemsBinder.barrageRtf.gameObject:SetActive(true)
    self.root = root
    self.my_user_id = my_user_id
    self.content_user_id = content.userId

    --是否是自己发的弹幕
    if self.content_user_id == self.my_user_id then
        self.elemsBinder.outLine:SetActive(true)
    else
        self.elemsBinder.outLine:SetActive(false)
    end
end

function M:StartRoll()

    self:StopTimer()
    self.timerTable = TimerTable.new()

    if self.elemsBinder.barrageRtf.gameObject.activeSelf == false then
        self.elemsBinder.barrageRtf.gameObject:SetActive(true)
    end

    self.timerTable:Append(function()
        local ele = self.elemsBinder
        local old_pos = ele.barrageRtf.anchoredPosition
        old_pos.x = old_pos.x - self.speed
        local new_pos = old_pos
        ele.barrageRtf.anchoredPosition = new_pos
        if new_pos.x <= - self.curWidth then
            local repos,content = self.root:ReEnterChannelPos(self.channelIdx)
            self.originPos = repos
            self.elemsBinder.barrageTxt.text = content.word
            csharp.Util.ForceRebuildLayoutImmediate(self.elemsBinder.barrageRtf)
            self.content_user_id = content.userId
            self.curWidth =  self.elemsBinder.barrageRtf.rect.width
            ele.barrageRtf.anchoredPosition = repos

            --是否是自己发的弹幕
            if self.content_user_id == self.my_user_id then
                self.elemsBinder.outLine:SetActive(true)
            else
                self.elemsBinder.outLine:SetActive(false)
            end
        end
    end,0,-1)
end


function M:StopTimer()
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
end

function M:Destory()
    self.Go:SetActive(false)
    self:StopTimer()
end

function M:GetSpeedByContentLen()

    local speed = self.curWidth / 50
    return speed
end

function M:GetPos()
    local ele = self.elemsBinder
    local pos = ele.barrageRtf.anchoredPosition
    return pos
end


function M:GetWidth()
    return self.curWidth
end

function M:GetChannelIdx()
    return self.channelIdx
end

return M