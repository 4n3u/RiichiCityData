local TimerTable = require "Common/TimerTable"

local M = class()

-- 只在渲染这一步用，补偿网络与帧间隔造成的微小提前流逝（避免服务端刚给 10 秒
-- 就因为几十毫秒的处理延迟立刻显示成 9）；不会写回参与后续计算的原始精确值。
-- 这个值要尽量小：对任意 k>=1，"显示成 k"对应的真实剩余时间窗口宽度恒为 1 秒，和 epsilon
-- 无关；只有"显示成 0"因为 rawRemain 不能为负，窗口被截断成 [0, 1-epsilon)，epsilon 越大
-- 这个窗口越窄，tick 采样就越容易跳过它（表现为加时区/基础区从 1 直接跳到结束，中间漏显示
-- 0）。所以只给刚好够盖住开局延迟的容差，不能像之前的 0.2 那么大；另外把 tick 频率提到
-- 0.2 秒一次（见 TICK_INTERVAL）进一步降低采样漏掉这个窗口的概率，两者一起兜底。
local DISPLAY_EPSILON = 0.05

-- 本地刷新频率。显示始终按整秒截断，调高频率不会让数字变花，只是让"0"这种被截断得比较窄
-- 的窗口更不容易被采样漏掉；同时也让整体更新更及时（比如道具动画结束恢复显示时）。
local TICK_INTERVAL = 0.2

-- 创建倒计时显示组件，timeText 显示基础剩余时间，addTimeText 显示道具加时。
--
-- 设计原则：本地永远不做"每 tick -1"这种假设正好流逝了 1 秒的衰减运算，只保留两个服务端权威状态：
-- endTime（本回合绝对结束时间，和 CommonHelper.GetCurrSrvTimePrecise() 同单位）与 addTotal（本回合迄今
-- 累计获得的加时总秒数，精确求和）。每次显示都用 endTime、addTotal 和当前服务器时间现算，
-- 从根上避免 tick 调度抖动、暂停恢复、多次同步互相覆盖造成的漂移。
function M:ctor(timeText, addTimeText)
    self.timeText = timeText
    self.addTimeText = addTimeText
    self.timerTable = TimerTable.new()
    self.endTime = nil
    self.addTotal = 0
    self.paused = false
end

-- 新回合开始：加时区清零，按服务端绝对结束时间重新起算并立即显示。
function M:ResetForNewRound(endTime)
    self.addTotal = 0
    self.endTime = tonumber(endTime)
    self.paused = false
    self:Stop()
    self:Refresh()
    self:EnsureTimer()
end

-- 同一回合内更新服务端最新的绝对结束时间。不管数值是否变化，直接整体覆盖都是安全的
-- （等值覆盖无副作用），因此调用方不需要先判断"end_time 是否变化"。
function M:SyncEndTime(endTime)
    if endTime == nil then
        return
    end
    self.endTime = tonumber(endTime)
    self:Refresh()
    self:EnsureTimer()
end

-- 追加一段加时（道具固定 5 秒、挂机补偿 punish_add_time）。精确累加，不做任何取整或衰减处理，
-- 不依赖当前显示值是否准确——最终显示值始终由 endTime 现算，加时只影响 base/add 的拆分位置。
function M:AddExtraTime(seconds)
    local extra = math.max(0, tonumber(seconds or 0) or 0)
    if extra <= 0 then
        return
    end
    self.addTotal = self.addTotal + extra
    self:Refresh()
    self:EnsureTimer()
end

-- 确保本地刷新计时器正在运行。这个 tick 只负责按 TICK_INTERVAL 节奏刷新显示，不做任何本地衰减运算。
function M:EnsureTimer()
    if self.timer == nil and self.timerTable ~= nil then
        self.timer = self.timerTable:Append(self.OnTick, TICK_INTERVAL, -1, self)
    end
end

-- 暂停本地倒计时显示，主要用于道具动画期间；endTime 不变，真实时间仍在流逝。
function M:Pause()
    self.paused = true
end

-- 恢复本地倒计时显示；直接按 endTime 现算刷新一次，自动跳到暂停期间真实流逝后的正确数值。
function M:Resume()
    self.paused = false
    self:Refresh()
end

-- 停止本地刷新
function M:Stop()
    if self.timer then
        self.timer:Stop()
        self.timer = nil
    end
end

function M:OnTick()
    if self.paused then
        return
    end
    self:Refresh()
    local base, add = self:GetRemainSplit()
    if base <= 0 and add <= 0 then
        self:Stop()
    end
end

-- 计算当前应显示的（基础剩余, 加时剩余）。两者都由 endTime、addTotal 和当前服务器时间现算派生，
-- 不依赖任何本地累积状态，因此相加恒等于总剩余时间，不会出现拆分误差；也天然满足
-- "先扣基础再扣加时"：总剩余 > 加时总量时加时区维持满额、只扣基础区，总剩余 <= 加时总量后
-- 基础区维持 0、只扣加时区。
function M:GetRemainSplit()
    if self.endTime == nil then
        return 0, 0
    end
    -- 用精确（带小数秒）的服务器时间，不能用 CommonHelper.GetCurrSrvTime()——它会 ceil 成整秒，
    -- 和这里毫秒级换算来的 endTime 对齐时会带来最多接近 1 秒的系统性偏差。
    local now = CommonHelper.GetCurrSrvTimePrecise()
    local rawRemain = math.max(0, self.endTime - now)
    -- 用 floor + 小容差，不能用 ceil：ceil 相当于永远向上取整，平均会让显示值比真实剩余
    -- 时间超前接近 1 秒；floor + 容差只在真正的延迟量级内保护起始显示，不会整体多算。
    local displayTotal = math.max(0, math.floor(rawRemain + DISPLAY_EPSILON))
    local addTotalInt = math.max(0, math.floor(self.addTotal + DISPLAY_EPSILON))
    local addShow = math.min(displayTotal, addTotalInt)
    local baseShow = displayTotal - addShow
    return baseShow, addShow
end

-- 刷新 UI 文本。暂停期间不刷新（endTime/addTotal 照常更新，Resume 时按最新数据现算）。
function M:Refresh()
    if self.paused then
        return
    end
    local base, add = self:GetRemainSplit()
    self.timeText.text = tostring(base)
    self.addTimeText.text = add > 0 and ("+" .. add) or ""
end

-- 清理计时器
function M:Release()
    self:Stop()
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
end

return M
