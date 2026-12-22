--ins：heart mgr
--受擊數值表現mgr
local HeartTxt   = require "UIView/MiniGame/RogueLike/HeartTxt"
local M          = class()
local cache_vec3 = Vector3.New(0, 0, 0)
local redColor   = Color.New(1,0,0,1)
local whiteColor = Color.New(1,1,1,1)

function M:ctor(go,parent)
    self.go                    = go
    self.parent                = parent
    self.elemsBinder           = CommonHelper.GetUIElemBinder(go)
    self.heart_txt_list        = {}
    self.free_txt_list         = {}

    self.heart_txt_list_red    = {}
    self.free_txt_list_red     = {}

    self.free_heart_go_red     = nil
    self.free_heart_go         = nil
    self.gen_heart_idx         = 0
    self.gameCamera            = nil
    self.uiCamera              = nil
    self:Init()
end

function M:Init()
    local elemsBinder = self.elemsBinder
    self.container = self.go.transform
    self.uiCamera  = GameModules.UIMgr:GetCamera()
end

function M:SetGameCamera(gameCamera)
    self.gameCamera = gameCamera
end

function M:GenRedHeartTxt(pos,heart_val)
    local txt = self.free_txt_list_red[1]
    if txt then
        txt:SetActive(true)
        txt.aim_pos = nil
        txt:SetPos(pos)
        txt:SetVal(heart_val)
        txt:SetColor(redColor,1)
        txt:Active()
        table.insert(self.heart_txt_list_red,txt)
        table.remove(self.free_txt_list_red,1)
    else
        local go = self:GetHeartGo("Red")
        local id = self:GetHeartId()
        local heart_txt = HeartTxt.new(go,id,self)
        heart_txt:SetPos(pos)
        heart_txt:SetVal(heart_val)
        heart_txt:SetColor(redColor,1)
        heart_txt:Active()
        table.insert(self.heart_txt_list_red,heart_txt)
    end
end

function M:GenWhiteHeartTxt(pos,heart_val)

    local txt = self.free_txt_list[1]
    if txt then
        txt:SetActive(true)
        txt.aim_pos = nil
        txt:SetPos(pos)
        txt:SetVal(heart_val)
        txt:SetColor(whiteColor,0)
        txt:Active()
        table.insert(self.heart_txt_list,txt)
        table.remove(self.free_txt_list,1)
    else
        local go = self:GetHeartGo("")
        local id = self:GetHeartId()
        local heart_txt = HeartTxt.new(go,id,self)
        heart_txt:SetPos(pos)
        heart_txt:SetVal(heart_val)
        heart_txt:SetColor(whiteColor,0)
        heart_txt:Active()
        table.insert(self.heart_txt_list,heart_txt)
    end
end

function M:GetHeartGo(suff)
    local aim_go = nil
    if suff == "" then
        if self.free_heart_go == nil then
            local pf_name = "HeartTxtGo"
            local prefab = GameModules.ResMgr:LoadPrefab(EResType.RogueLike,pf_name) 
            self.free_heart_go = prefab
        end
        aim_go = self.free_heart_go
    else
        if self.free_heart_go_red == nil then
            local pf_name = "HeartTxtGo"..suff
            local prefab = GameModules.ResMgr:LoadPrefab(EResType.RogueLike,pf_name) 
            self.free_heart_go_red = prefab
        end
        aim_go =  self.free_heart_go_red
    end
  
    local go = FunctionUtil.newObject(aim_go,self.container)
    return go
end

function M:GetHeartId()
    self.gen_heart_idx = self.gen_heart_idx + 1
    return self.gen_heart_idx
end

function M:Recycle(id,color)

    if color == 0 then
        local item = nil
        for k,v in ipairs(self.heart_txt_list or {}) do
            if v:GetId() == id then
                item = v
                table.remove(self.heart_txt_list,k)
                break
            end
        end
        if item then
            table.insert(self.free_txt_list,item)
        end
    else
        local item = nil
        for k,v in ipairs(self.heart_txt_list_red or {}) do
            if v:GetId() == id then
                item = v
                table.remove(self.heart_txt_list_red,k)
                break
            end
        end
        if item then
            table.insert(self.free_txt_list_red,item)
        end
    end
end

function M:Destroy()

    for k,v in pairs(self.heart_txt_list or {}) do
        v:Destroy()
    end
    for k,v in pairs(self.free_txt_list or {}) do
        v:Destroy()
    end

    for k,v in pairs(self.heart_txt_list_red or {}) do
        v:Destroy()
    end
    for k,v in pairs(self.free_txt_list_red or {}) do
        v:Destroy()
    end

    self.free_txt_list = {}
    self.heart_txt_list = {}
    self.free_txt_list_red = {}
    self.heart_txt_list_red = {}
end

return M