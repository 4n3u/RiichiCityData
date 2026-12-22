local M            = class()
local Customer     = require "UIView/MiniGame/Sushi/Customer"
local MaxCount = 3

local CustomerType = {
    Type1 = 1,
    Type2 = 2,
    Type3 = 3,
    Type4 = 4,
    Type5 = 5,
}

local SuShiType = {
    Salmon = 1, --三文鱼寿司
    Tuna   = 2, --金枪鱼寿司
    Wagyu  = 3, --和牛寿司
    Shrimp = 4, --甜虾寿司
}

local DrinkType = {
    Tea   = 5, --茶
    Soda  = 6, --汽水
    juice = 7, --果汁
}

local DrinkIcon = {
    [DrinkType.Tea]   = "icon_drink_c",
    [DrinkType.Soda]  = "icon_drink_kl",
    [DrinkType.juice] = "icon_drink_cz"
}

--不要海苔的
local SuShiIcon1 = {

    [SuShiType.Salmon] = {
        plate = "icon_dz_g",
        icon = "icon_sushi_swy",
    },
    [SuShiType.Tuna] = {
        plate = "icon_dz_b",
        icon = "icon_sushi_jqy"
    },
    [SuShiType.Shrimp] = {
         icon= "icon_sushi_tx",
         plate = "icon_dz_r"
    },
    [SuShiType.Wagyu] = {
        icon = "icon_sushi_hn",
        plate = "icon_dz_r"
    }
}

--要海苔的
local SuShiIcon2 = {

    [SuShiType.Salmon] = {
        plate = "icon_dz_g",
        icon = "icon_sushi_swyht",
    },
    [SuShiType.Tuna] = {
        plate = "icon_dz_b",
        icon = "icon_sushi_jqyht"
    },
    [SuShiType.Shrimp] = {
        icon= "icon_sushi_txht",
        plate = "icon_dz_r"
    },
    [SuShiType.Wagyu] = {
        icon = "icon_sushi_hnht",
        plate = "icon_dz_r"
    }
}


function M:ctor(go,uiResLoaderCmptCache,parent)
    self.go                   = go
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.parent               = parent
    self.elemsBinder          = CommonHelper.GetUIElemBinder(self.go)
    self.sushiGameModel       = GameModules.ModelMgr:GetModel(EModelType.SuShiGameModel)
    self.customers_list       = {}
    self.tempGos              = {}
    self.feverModel           = false
    self.is_pause             = false
    self.seatNode             = nil
    self.shop_level           = 0
    self.min_refresh_time     = 0
    self.max_refresh_time     = 0
    self.seaweed_probability  = 0
    self.order_num            = 0
    self.wait_customer        = false

    self.seats = {
        [1] = {
            role_pos  = nil,
            plate_pos = nil,
            customer  = nil,
            sushi     = nil,
            idx       = 1,
        },
        [2] = {
            role_pos  = nil,
            plate_pos = nil,
            customer  = nil,
            sushi     = nil,
            idx       = 2,
        },
        [3] = {
            role_pos  = nil,
            plate_pos = nil,
            customer  = nil,
            sushi     = nil,
            idx       = 3,
        }
    }
    self.spawn_times = {
        [1] = 0,
        [2] = 0,
        [3] = 0,
    }
    self.cur_times   ={

        [1] = 0,
        [2] = 0,
        [3] = 0,
    }
    self:SetFever(false)
    self:Init()
    self:InitEvent()
end

function M:Init()
    local elemsBinder = self.elemsBinder
    for k,go in pairs(elemsBinder.seats or {}) do
        local ele = CommonHelper.GetUIElemBinder(go)
        local role_pos = ele.rolePos.transform.position
        local plate_pos = ele.platePos.transform.position
        self.seats[k].role_pos = role_pos
        self.seats[k].plate_pos = plate_pos
    end
    self.seatNode = elemsBinder.seatNode.transform

    for k,go in pairs(elemsBinder.customers or {}) do
        self.tempGos[k] = go
    end
    self.shop_level = self.sushiGameModel:GetItemLevel(101)
    math.randomseed(os.time() + 101)
    self.spawn_times[1] = math.random(self.min_refresh_time * 10,self.max_refresh_time * 10) / 10
    math.randomseed(os.time() + 111)
    self.spawn_times[2] = math.random(self.min_refresh_time * 10,self.max_refresh_time * 10) / 10
    math.randomseed(os.time() + 121)
    self.spawn_times[3] = math.random(self.min_refresh_time * 10,self.max_refresh_time * 10) / 10

end

function M:SetFever(flag)
    if flag then
        local tb = self.sushiGameModel:GetConstTableByName("fever_customer_refresh")
        self.min_refresh_time = tb[1]
        self.max_refresh_time = tb[2]
        self.seaweed_probability = self.sushiGameModel:GetConstFloatByName("seaweed_probability") 
    else
        local tb = self.sushiGameModel:GetConstTableByName("customer_refresh")
        self.min_refresh_time = tb[1]
        self.max_refresh_time = tb[2]
        self.seaweed_probability = self.sushiGameModel:GetConstFloatByName("seaweed_probability")
    end
end

function M:InitEvent()
   
    
end

--开业
function M:OpenDoor()
    --游戏开始
    UpdateBeat:Add(self.OnUpdate, self)
end

--欢迎光临
function M:Welcome(idx)
    local seat = self:GetFreeSeat(idx)
    if seat == nil then
        log("没有空位了")
        return
    end
    local customer = self:CreateCustomer()
    local order = self:CreateOrder(idx)
    self.order_num = self.order_num + 1
    customer:SetActive(true)
    customer:InitFace()
    customer:SetPos(seat.role_pos)
    customer:SetSeatIdx(seat.idx)
    customer:SetPlatePos(seat.plate_pos)
    --下单
    customer:StartOrder(order)
    --落座
    self.seats[seat.idx].customer = customer
    SoundManager.PlayWithPath("sushigame","se_gh_game_renew",SoundType.UI)
end

--顾客离开
function M:Leave(idx)
    local seat_data = self.seats[idx]
    seat_data.customer = nil 
    math.randomseed(os.time() * idx)
    local is_fever = self.parent:GetIsInFever()
    self:SetFever(is_fever)
    self.spawn_times[idx] = math.random(self.min_refresh_time * 10,self.max_refresh_time * 10) / 10
    Event.Brocast(InternalEvt.on_customer_leave,seat_data.sushi,idx)
end

--上寿司
function M:Serve(idx,sushi)
    local seat_data = self.seats[idx]
    seat_data.sushi = sushi
end

function M:CleanPlate(idx)
    local seat_data = self.seats[idx]
    seat_data.sushi = nil
end

function M:GetCutomerLeave(seat_idx)
    
    local seat_data = self.seats[seat_idx]
    return seat_data.customer == nil
end


--创建或者获取顾客,不会存在两个形象相同的顾客
function M:CreateCustomer()

    local types_list = {
        [1] = true,
        [2] = true,
        [3] = true,
        [4] = true,
        [5] = true,
    }
    local customer_type = nil

    for k,v in pairs(self.customers_list or {}) do
        local cur_type = v:GetCustomerType()
        if v:GetIsFree() == false then
            --显示当中
            types_list[cur_type] = false
        end
    end
    local can_gens = {}
    for k,v in pairs(types_list or {}) do
        if  v == true then
            table.insert(can_gens,k)
        end
    end
    --可以生成的类型
    local gen_type = can_gens[math.random(1,#can_gens)]
    for k,v in pairs(self.customers_list or {}) do
        if v:GetCustomerType() == gen_type and v:GetIsFree() then
            v:ReSet()
            return v
        end
    end

    local go = self.tempGos[gen_type]
    local container = self.seatNode
    local customerGo = go -- FunctionUtil.newObject(go,container)
    local customerIns = Customer.new(customerGo,gen_type,self.uiResLoaderCmptCache,self)
    table.insert(self.customers_list,customerIns)
    return customerIns
end

function M:GetFreeSeat(idx)

    if idx == nil then
        local free_list = {}
        for k,v in pairs(self.seats or {}) do
            if v.customer == nil and v.sushi == nil then
                table.insert(free_list,v)
            end
        end    
    
        if #free_list <= 0 then
            return
        end
        math.randomseed(os.time() * idx)
        local rd_idx = math.random(1,#free_list)
        return free_list[rd_idx]
    else
        local seat = self.seats[idx]
        if seat.customer == nil and seat.sushi == nil then
            return seat
        end
    end
end

function M:CreateOrder(idx)

    -- 假设当前为0级
    local order_data = {
        sushi       = nil,
        drink       = nil,
        sushi_icon  = nil,
        sushi_plate = nil,
        drink_icon  = nil,
        need_seat  = nil,
        time        = 10,
        drink_price = 0,
        sushi_price = 0
    }
    local rang_cfg = self.sushiGameModel:GetOderRate(self.shop_level)
    local rand_res = {}
    local offset = 0
    for k,v in pairs(rang_cfg or {}) do
        local val = v.rate * 100
        local item = { start_idx = offset, end_idx = val + offset, order = v.shops}
        offset = offset + val
        table.insert(rand_res,item)
    end
    math.randomseed(os.time() * idx)
    local rd_idx = math.random(1,100)
    local target = rand_res[1].order
    for k,v in pairs(rand_res or {}) do
        if rd_idx > v.start_idx and rd_idx <= v.end_idx then
            target = v.order
        end 
    end

    --设置目标订单
    for k,v in pairs(target or {}) do
        local lv = self.sushiGameModel:GetItemLevel(v)
        local price = self.sushiGameModel:GetItemPrice(v,lv)
        if v >= 5 then
            --饮料
            order_data.drink_icon = DrinkIcon[v]
            order_data.drink = v
            order_data.drink_price = price
        else
            local SushiCfg = {}
            local rdx = math.random(1,100)
            if rdx <= (self.seaweed_probability * 100) then
                --加海苔
                order_data.need_seat = true
                SushiCfg = SuShiIcon2
                price = price + 1 --加海苔貴一塊
            else
                --不加海苔
                order_data.need_seat = false
                SushiCfg = SuShiIcon1
            end
            local icon_cfg = SushiCfg[v]
            order_data.sushi = v
            order_data.sushi_icon = icon_cfg.icon
            order_data.sushi_plate = icon_cfg.plate
            order_data.sushi_price = price
        end
    end

    return order_data
end

function M:GetCustomersByType(customer_type)
    local res = {}
    for k,v in pairs(self.customers_list or {}) do
        if v:GetCustomerType() == customer_type then
            table.insert(res,v) 
        end
    end
    return res
end

function M:GetCustomerByIdx(idx)
    local seat_data = self.seats[idx]
    if seat_data == nil then
        return
    end
    return seat_data.customer
end

function M:Pause()
    self.is_pause = true
    for k,v in pairs(self.customers_list or {}) do
        if not v:GetIsFree() then
            v:Pause() 
        end
    end
end

function M:KeepGoing()
    self.is_pause = false
    for k,v in pairs(self.customers_list or {}) do
        if not v:GetIsFree() then
            v:KeepGoing() 
        end
    end
end

function M:OnUpdate()
    if self.is_pause then
        return
    end

    local seat1 = self:GetFreeSeat(1)
    if seat1 then
        self.cur_times[1] = self.cur_times[1] + Time.deltaTime
        if self.cur_times[1] >= self.spawn_times[1] then
            self.cur_times[1] = 0
            self:Welcome(1)
        end
    end

    local seat2 = self:GetFreeSeat(2)
    if seat2 then

        self.cur_times[2] = self.cur_times[2] + Time.deltaTime
        if self.cur_times[2] >= self.spawn_times[2] then
            self.cur_times[2] = 0
            self:Welcome(2)
        end
    end

    local seat3 = self:GetFreeSeat(3)
    if seat3 then
        self.cur_times[3] = self.cur_times[3] + Time.deltaTime
        if self.cur_times[3] >= self.spawn_times[3] then
            self.cur_times[3] = 0
            self:Welcome(3)
        end
    end
end

function M:GetNeedlySushi(sushi_type,append_seat)
    local less_time = 100
    local target = nil
    for k,customer in pairs(self.customers_list or {}) do
        if customer:GetIsFree() == false then
            local order_type,need_seat,apply = customer:GetSushiOrderType()
            if order_type == sushi_type and apply == false and append_seat == need_seat then
                local l_time = customer:GetLessTime()
                if l_time <= less_time then
                    less_time = l_time
                    target = customer
                end
            end
        end
    end 
    return target
end

function M:GetNeedlyDrink(drink_type)
    local less_time = 100
    local target = nil
    for k,customer in pairs(self.customers_list or {}) do
        if customer:GetIsFree() == false then
            local oredr_type,apply = customer:GetDrinkOrderType()
            if  oredr_type == drink_type and apply == false then
                local l_time = customer:GetLessTime()
                if l_time <= less_time then
                    less_time = l_time
                    target = customer
                end
            end
        end
    end 
    return target
end

--回收所有的盘子
function M:GetNoRecyclePlates()
    local list = {}
    for k, v in pairs(self.seats or {}) do
        if v.sushi then
            local customer = v.customer
            if customer == nil then
                table.insert(list,v.sushi)
            else
                if not customer.ready_rec then
                    table.insert(list,v.sushi) 
                end
            end
   
        end     
    end
    return list
end

function M:GetOrderNum()
    return self.order_num
end

function M:Destroy()
    for k,customer in pairs(self.customers_list or {}) do
        customer:Destroy()
    end
    self.customers_list = {}
    UpdateBeat:Remove(self.OnUpdate, self)
end

return M