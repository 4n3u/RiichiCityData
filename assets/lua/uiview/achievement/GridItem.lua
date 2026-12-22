
local M = class()
local cache_vec2 = Vector2.New(0, 0)
function M:ctor(gridx,gridy,posx,posy,be_origin,parent)

    self.gridx     = gridx
    self.gridy     = gridy
    self.posx      = posx
    self.posy      = posy
    self.parent    = parent
    self.is_ocp    = false ---是否被占据
    self.be_origin = be_origin
    self.go        = nil
    self.pos       = Vector3.New(posx,posy,0)
end

function M:GetX()
    return self.gridx
end

function M:GetY()
    return self.gridy
end

function M:GenPointObj()
    --生成一个pint obj
    local temp = self.parent:GetPoint()
    local parent_root = self.parent:GetCanvasContainer()
    local go = FunctionUtil.newObject(temp,parent_root)
    self.go = go
    self.go.transform.position = cache_vec2:Set(self.posx,self.posy)
    self.go:SetActive(true)
end

function M:GetBeOrigin()
    return self.be_origin
end

function M:GetWorldPos()
    -- return self.go.transform.position
    return self.pos
end

function M:GetCheckPointList(level)
    
    local origin_x = self.gridx
    local origin_y = self.gridy
    local offsets = {}
    if level == 1 then
        offsets = {     
            { begany = 0, endy = 4},
            { begany = -1, endy = 5},
            { begany = -2, endy = 6},
            { begany = -1, endy = 5},
            { begany = 0, endy = 4},
        }
    elseif level == 2 then

        offsets = {     
            { begany = 0, endy = 5},
            { begany = -1, endy = 7},
            { begany = -2, endy = 8},
            { begany = -3, endy = 9},
            { begany = -2, endy = 8},
            { begany = -1, endy = 7},
            { begany = 0, endy = 5},
        }
    elseif level == 3 then
        offsets = {     
            { begany = 0, endy = 8},
            { begany = -1, endy = 9},
            { begany = -2, endy = 10},
            { begany = -3, endy = 11},
            { begany = -4, endy = 12},
            { begany = -3, endy = 11},
            { begany = -2, endy = 10},
            { begany = -1, endy = 9},
            { begany = 0, endy = 8},
        }
    end

    for idx,v in pairs(offsets) do
        for oy = v.begany ,v.endy do
            local item = {x = origin_x + (idx - 1),y = origin_y + oy }
        end
    end

end

function M:SetOcpStyle(flag)
    local img = self.go:GetComponent("Image")
    if flag then
        if self.be_origin then
            img.color = Color.New(0,1,0)
        else
            img.color = Color.New(0,0,1)
        end
    else
        img.color = Color.New(1,0,0)
    end
end

function M:GetOcp()
    return self.is_ocp 
end

function M:SetOcp(is_ocp)
    self.is_ocp = is_ocp
end



return M