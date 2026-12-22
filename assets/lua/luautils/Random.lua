--[[
    生成不重复的随机数
]]
local Random = class()
function Random:ctor(min, max)
    if min > max then
        min, max = max, min
    end

    self.m_min = min
    self.m_max = max
    self.m_end = max
    self.m_rangeMap = {}
    self.m_rangeMap[self.m_max] = self.m_max
    math.randomseed(os.time())
end

-------------------不重复------------------------------

function Random:getRandom()
    -- --避免时差太小
    local tmp = math.random(self.m_min, self.m_max)
    --log("tmp:%s, %s,%s", tmp, self.m_min, self.m_max)
    local ret = self.m_rangeMap[tmp]
    if ret == nil then
        ret = tmp
    end

    self.m_rangeMap[tmp] = self.m_max
    self.m_max = self.m_max - 1

    return ret
end

return Random
