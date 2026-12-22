--[[
    AdjustAdapter —— Adjust SDK 的版本适配层, 全项目唯一的 Adjust 入口。

    为什么需要它:
        本项目 Lua 走热更、C# 与原生只随整包走, 且不强更、老包永久兼容。
        所以同一份 Lua 必须同时跑在两种包上:
            老包: Adjust v4.33.0, namespace com.adjust.sdk
            新包: Adjust v5.6.0,  namespace AdjustSdk, 只通过 C# 门面 AdjustBridge 访问
        这里按"AdjustBridge 是否存在"分流。老包的 C# 编译在 APK 里永不改变,
        探测必然失败并回退 v4 路径, 所以老用户行为与升级前完全一致。

    这是长期设施, 不是临时方案 —— 老包要永久兼容, 两条分支都会一直存在。
    将来 Adjust 再升级时, 只改这一个文件即可。

    探测为什么是安全的:
        ToLua 的 misc.strict 已被注释 (ToLua/Lua/tolua.lua:45), _G 没有 metatable
        (LuaSrcDir/tolua.c:1238), 所以读一个未注册的裸全局得到 nil 而不会报错。
        但顶层命名空间表 com 在零注册时根本不存在, 索引它会抛错 ——
        所以 v4 分支必须惰性取、且先判 com 本身, 见 v4ns()。
]]

AdjustAdapter = {}
local M = AdjustAdapter

-- 新包: C# 门面存在。裸全局读取, 老包上为 nil 且不会报错。
local function hasBridge()
    return AdjustBridge ~= nil
end

-- 老包: 惰性取 v4 命名空间。必须先判顶层 com, 否则新包上会抛错。
local function v4ns()
    if com == nil then
        return nil
    end
    local adjust = com.adjust
    return adjust and adjust.sdk
end

--[[
    上报一个事件。
    平台过滤仍由调用方 (CommonHelper.AdjustTrackEvent) 负责, 这里只做版本分流。
]]
function M.TrackEvent(eventToken)
    if eventToken == nil or eventToken == "" then
        return
    end

    if hasBridge() then
        AdjustBridge.TrackEvent(eventToken)
        return
    end

    local ns = v4ns()
    if ns == nil then
        return
    end
    local event = ns.AdjustEvent.New(eventToken)
    ns.Adjust.trackEvent(event)
end

--[[
    上报一个带收入的事件。

    与 v4 原逻辑的唯一差异: 原来先无条件 setRevenue(amount, currency) 再判空,
    amount 为 nil 时会在 ToLua 层直接报错; 这里改成先判空后执行。
    对合法输入行为完全一致, 只是把一个必然崩溃的输入变成静默跳过。
]]
function M.TrackEventWithRevenue(eventToken, amount, currency)
    if eventToken == nil or eventToken == "" then
        return
    end
    if amount == nil or currency == nil then
        return
    end

    if hasBridge() then
        AdjustBridge.TrackEventWithRevenue(eventToken, amount, currency)
        return
    end

    local ns = v4ns()
    if ns == nil then
        return
    end
    local event = ns.AdjustEvent.New(eventToken)
    event:setRevenue(amount, currency)
    event:addCallbackParameter("currency", currency)
    event:addCallbackParameter("amount", tostring(amount))
    ns.Adjust.trackEvent(event)
end

--[[
    取 adid, 同步返回, 拿不到时返回 nil。

    v5 的原生接口是异步的, C# 门面把结果缓存成同步可读; 缓存为空时每次调用
    会重新发起一次带超时的请求, 由既有的两处轮询驱动重试:
        LoginView:TryGetAdjustId   (5 次 x 1 秒)
        SDKModel:TryGetAdjustId    (5 次 x 1 秒)
    不要改那两个轮询的结构, 它们正是 v5 异步语义的驱动器。

    两条分支都把空串归一成 nil, 让新旧包发给服务端的字段形态保持一致
    (拿不到时字段缺省, 而不是一个空串)。所有调用点本来就同时处理 nil 和 ""。
]]
function M.GetAdid()
    local adid
    if hasBridge() then
        adid = AdjustBridge.GetAdid()
    else
        local ns = v4ns()
        if ns == nil then
            return nil
        end
        adid = ns.Adjust.getAdid()
    end

    if adid == nil or adid == "" then
        return nil
    end
    return adid
end

return AdjustAdapter
