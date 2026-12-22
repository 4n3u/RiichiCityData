--[[]]

--[[
    capacity = 0,
    queue = {},
    size_ = 0,
    head = -1,
    rear = -1
]]
Queue = class()

--初始化队列并申请队列大小,capacity传入大小
function Queue:ctor(capacity)
    self.capacity = capacity
    self.queue = {}
    self.size_ = 0
    self.head = -1
    self.rear = -1
    return self --返回自身
end

--将元素加入队列中
function Queue:EnQueue(element)
    if self.size_ == 0 then
        self.head = 0
        self.rear = 1
        self.size_ = 1
        self.queue[self.rear] = element
    else
        if self.capacity ~= nil then
            local temp = (self.rear + 1) % self.capacity
            if temp == self.head then
                logError("Error: capacity is full.")
                return
            else
                self.rear = temp
            end
        else
            self.rear = self.rear + 1
        end

        self.queue[self.rear] = element
        self.size_ = self.size_ + 1
    end
end

--出队，按照先进先出原则并返回出队value
function Queue:DeQueue()
    if self:IsEmpty() then
        --logError("Error: The Queue is empty.")
        return nil
    end
    self.size_ = self.size_ - 1
    if self.capacity ~= nil then
        self.head = (self.head + 1) % self.capacity
    else
        self.head = (self.head + 1)
    end
    
    local value = self.queue[self.head]
    return value
end

--清空队列
function Queue:ClearAll()
    self.queue = {}
    self.size_ = 0
    self.head = -1
    self.rear = -1
end

--判断队列是否为空
function Queue:IsEmpty()
    if self:size() == 0 then
        return true
    end
    return false
end

--返回入队元素数量
function Queue:size()
    return self.size_
end
