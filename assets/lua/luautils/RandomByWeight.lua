--[[根据权重 随机拿数据]]
local M = class()

function M:ctor(data_list, weight_list)
    if #data_list ~= #weight_list then
        logError(" data and weight not eq..")
    end
    self.weight_max = 0
    for i = 1, #weight_list do
        self.weight_max = self.weight_max + weight_list[i]
    end

    self.data_list = data_list
    self.data_count = #data_list
    self.weight_list = weight_list

    self.remove_idx = {}
    math.randomseed(os.time())
end

function M:PopRandomValue()
    if self.data_count <= 0 then
        logError("random count is 0")
        return 0
    end
    local random_weight = math.random(1, self.weight_max)
    local w = 0
    local select_idx
    for i = 1, #self.weight_list do
        if self.remove_idx[i] == nil then
            w = w + self.weight_list[i]
            if random_weight <= w then
                select_idx = i
                break
            end
        end
    end

    if select_idx == nil then
        logError("select_idx is nil?")
        return 0
    end

    self.remove_idx[select_idx] = true
    self.weight_max = self.weight_max - self.weight_list[select_idx]
    self.data_count = self.data_count - 1

    return self.data_list[select_idx]
end

function M:Reset()
    self.remove_idx = {}
    self.data_count = #data_list
    math.randomseed(os.time())
end

return M
