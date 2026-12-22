--region *.lua
--Date
--此文件由[BabeLua]插件自动生成
local LuaMemProfile = {}

-- 每一行代码的内存增长次数、大小k
local memStat = {}
local currentMem = 0
-- 是否按行统计，否则只按文件统计
local statLine = true
local function RecordAlloc(event, lineNo)
    local memInc = collectgarbage("count") - currentMem
    -- 没涨内存就不统计
    if (memInc <= 1e-6) then
        return
    end

    -- 2nd from stack top is the func hooked
    local s = debug.getinfo(2, "S").source

    if statLine then
        s = string.format("%s__%d", s, lineNo - 1)
    end
    local item = memStat[s]
    local stack_trace = debug.traceback("stack:", 2)
    stack_trace = string.gsub(stack_trace, "\n\t", "->")
    stack_trace = string.gsub(stack_trace, "\n", ",")
    if (not item) then
        memStat[s] = {s, 1, memInc, stack_trace}
    else
        item[2] = item[2] + 1
        item[3] = item[3] + memInc
        item[4] = stack_trace
    end

    -- 最后再读一次内存，忽略本次统计引起的增长
    currentMem = collectgarbage("count")
end

function LuaMemProfile.StartRecordAlloc(igoreLine)
    if (debug.gethook()) then
        LuaMemProfile.StopRecordAllocAndDumpStat()
        return
    end

    memStat = {}
    currentMem = collectgarbage("count")
    statLine = not igoreLine
    -- hook到每行执行
    debug.sethook(RecordAlloc, "l")
end

function LuaMemProfile.StopRecordAllocAndDumpStat(filename)
    debug.sethook()
    if (not memStat) then
        logError("请先开始录制")
        return
    end

    local sorted = {}
    for k, v in pairs(memStat) do
        table.insert(sorted, v)
    end

    -- 按内存排序
    table.sort(
        sorted,
        function(a, b)
            return a[3] > b[3]
        end
    )

    filename = filename or "memAlloc.csv"
    local file = io.open(filename, "w")
    if (not file) then
        error("can't open file:" .. filename)
        return
    end
    file:write("fileLine \t count \t mem K \t avg K \t callstack\n")
    for k, v in ipairs(sorted) do
        file:write(string.format("%s \t %d \t %f \t %f \t %s\n", v[1], v[2], v[3], v[3] / v[2], v[4]))
    end
    file:close()

    memStat = nil
end

return LuaMemProfile

--endregion
