local M = class()
local cache_vec3 = Vector3.New(0, 0, 0)
local Speed = 900
local itemH = 250
--instane:奖励轨道
function M:ctor(go,uiResLoaderCmptCache,parent)
    self.go = go
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.parent = parent
    self.datas = nil
    self.is_start = false
    self.total_height = 1000
    self.stop_dis = 0
    self.cur_dis = 0
    self.elemsBinder = CommonHelper.GetUIElemBinder(go)
    self.trackNode1 = self.elemsBinder.goodsNode1
    self.trackNode2 = self.elemsBinder.goodsNode2
    self.call_back = nil
    UpdateBeat:Add(self.OnUpdate, self)
end

function M:SetDatas(datas)
    local elemsBinder = self.elemsBinder
    for idx,img in pairs(elemsBinder.goods or {}) do
        local id = datas[idx]
        if id == nil then
            id = datas[1]
        end
        local item_cfg = Configuration.item_config[id]
        if item_cfg then
            img.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
            img:SetNativeSize()
        end
    end
end

function M:OnUpdate()

    if self.is_start then
        local pos1 = self.trackNode1.anchoredPosition
        local pos2 = self.trackNode2.anchoredPosition
        local cur_speed = Speed
        local precent = self.cur_dis / self.stop_dis
        cur_speed = cur_speed * self:SpeedSlowFuc(precent)
        local run_dis = cur_speed * Time.deltaTime
        pos1.y = pos1.y - run_dis
        pos2.y = pos2.y - run_dis

        if self.is_start then
            self.cur_dis = self.cur_dis + run_dis
            if self.cur_dis >= self.stop_dis then
                self.is_start = false
                if self.call_back then
                    self.call_back(self.track_idx)
                end
            end
        end

        if pos1.y <= -1000 then
            pos1.y = 1000
        end
        if pos2.y <= -1000 then
            pos2.y = 1000
        end
        self.trackNode1.anchoredPosition = pos1
        self.trackNode2.anchoredPosition = pos2  
    end
end

--减速函数
function M:SpeedSlowFuc(timeFraction)
    return -2 * timeFraction + 2 + 0.4
end

function M:Stop(idx,call_back)
    --决定停止了，计算出，停止的总距离
    local offset = nil
    local dis_cir = 0 --一个周期的距离
    if idx > 5 then
       local cur_pos = self.trackNode2.anchoredPosition
       if cur_pos.y > 0 then
          dis_cir = 1000 + math.abs(cur_pos.y) 
       else
          dis_cir = 1000 - math.abs(cur_pos.y) 
       end
       idx = idx - 4 + 1
    else
        local cur_pos = self.trackNode1.anchoredPosition
        if cur_pos.y > 0 then
            dis_cir = 1000 + math.abs(cur_pos.y)
        else
            dis_cir = 1000 - math.abs(cur_pos.y)
        end
        idx = idx + 1
    end
    -- dis_cir = dis_cir + 1000 * math.random(1,3)
    local dis_cir = dis_cir + idx * itemH 
    self.cur_dis = 0
    self.stop_dis = dis_cir
    self.is_start = true
    self.call_back = call_back
end

function M:Destroy()
    UpdateBeat:Remove(self.OnUpdate, self)
end

return M