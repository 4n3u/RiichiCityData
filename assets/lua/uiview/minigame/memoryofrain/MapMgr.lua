local Tiled = require "UIView/MiniGame/MemoryOfRain/Tiled"
local Tool = require "UIView/MiniGame/MemoryOfRain/Tool"
local M = class()
local cache_vec3 = Vector3.New(0, 0, 0)
local TiledCount = 18

local ModelType = {
    Normal = 1,
    Select = 2
}

local ShowType = {
    TheStart = 0,
    Normal = 1,
    Select = 2,
    Disable = 3,
    TheEnd = 4,
}

local TiledType = {
    Start      = 0, --开始
    Award      = 1, --道具奖励
    GoTo       = 2, --信的指引
    Shop       = 3, --小卖部
    Select     = 4, --选择事件
    Draw       = 5, --抽奖事件
    Memories   = 6, --记忆碎片
    End        = 7, --结束
}

--instane:地图管理
function M:ctor(go,uiResLoaderCmptCache,parent)
    self.go = go   
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.parent = parent
    self.theme = 0
    self.elemsBinder = CommonHelper.GetUIElemBinder(go)
    self.dynamic_tileds = {}
    self.model = ModelType.Normal
    self.cur_select_idx = 0
    self.tools = {}
    self:Init()
    self:ReLoadDynamicIdx(1)
end

function M:Init()
    local elemsBinder = self.elemsBinder
    for idx,go in pairs(elemsBinder.tileds or {}) do
        local tiled = Tiled.new(go,self)
        tiled:SetStaticIdx(idx)
        table.insert(self.dynamic_tileds,tiled)
    end
end

function M:ReLoadDynamicIdx(start_idx)
    local offset = 1 - start_idx
    for _,tiled in pairs(self.dynamic_tileds or {}) do
        local static_idx = tiled:GetStaticIdx()
        local new_dynamic_idx = static_idx + offset
        if new_dynamic_idx <= 0 then
            new_dynamic_idx = new_dynamic_idx + TiledCount
        end
        tiled:SetDynamicIdx(new_dynamic_idx)
    end
    --重新排序
    table.sort(self.dynamic_tileds,function (a, b)
        local dy_a = a:GetDynamicIdx()
        local dy_b = b:GetDynamicIdx()
        return dy_b > dy_a
    end)
end

function M:SetTheme(theme)
    if theme == self.theme then
        return
    end
    self.theme = theme
    local spr_name = "tiled_"..theme.."_"
    for idx,tiled in pairs(self.dynamic_tileds or {}) do
        local static_idx = tiled:GetStaticIdx()
        local spr = self:GetTiledSprite(ShowType.Normal,idx)
        tiled:SetTiledDisplay(spr)
    end
    local elemsBinder = self.elemsBinder
    if elemsBinder.bg then
        local bg_name = self.theme == 1 and "background_west-street" or "background_space-gallery"
        elemsBinder.bg.sprite = self.uiResLoaderCmptCache:LoadSingleSprite(EResType.UIBg, bg_name)
    end
    if elemsBinder.mapName2 then
        local map_name = self.theme == 1 and "west_street" or "space_gallery"
        elemsBinder.mapName2.sprite = LocalizationUtil.GetLanSprite(map_name, "MiniGameMemoriesOfRain", self.uiResLoaderCmptCache)
        elemsBinder.mapName2:SetNativeSize()
    end
    elemsBinder.galaxy_vfx:SetActive(self.theme == 2)
    elemsBinder.rain_vfx:SetActive(false)
end

function M:TryPlayRainEff(flag)
    if self.theme == 1 then
        local elemsBinder = self.elemsBinder
        elemsBinder.rain_vfx:SetActive(self.theme == 1 and flag)
    end
end

function M:GetMemoryEff()
    local elemsBinder = self.elemsBinder
    elemsBinder.shiqu_FX:SetActive(false)
    elemsBinder.shiqu_FX:SetActive(true)
end

function M:InitMaps(datas) 
    for k,data in pairs(datas or {}) do
        local idx = data.id
        local tiled = self.dynamic_tileds[idx]
        local spr = self:GetTiledSprite(ShowType.Normal,idx)
        tiled:SetTiledDisplay(spr)
        local tool = self:CreateOneTool(idx)
        local pos = tiled:GetPos()
        tool:SetPos(pos)
        tool:SetData(data)
        self.tools[idx] = tool
    end
end

function M:GetEndTool()
    for k,v in pairs(self.tools or {}) do
        local data = v:GetData()
        if data.type == TiledType.End then
            return v
        end
    end
end

--布置奖励
function M:CreateOneTool(idx)
    local elemsBinder = self.elemsBinder
    local temp_go = elemsBinder.toolIns
    local go = FunctionUtil.newObject(temp_go, elemsBinder.toolsNode.transform)
    local tool = Tool.new(go,idx,self)
    return tool
end

---刷新所有道具
function M:RefreshAllTools(datas)
    for k,data in pairs(datas or {}) do
        local idx = data.id
        local tool = self.tools[idx]
        if tool then 
            tool:SetData(data)
        end
    end
end

function M:SetHoldTiledDisplay(idx)
    local select_spr = self:GetTiledSprite(ShowType.Select,idx)
    local tiled = self.dynamic_tileds[idx]
    tiled:SetTiledDisplay(select_spr)
end

function M:SetNormalTiledDisplay(idx)
    local normal_spr = self:GetTiledSprite(ShowType.Normal,idx)
    local tiled = self.dynamic_tileds[idx]
    tiled:SetTiledDisplay(normal_spr)
end

function M:GetTiled(idx)
    local tiled = self.dynamic_tileds[idx]
    return tiled
end

--获取某个
function M:GetTool(idx)
    local tool = self.tools[idx]
    return tool
end

function M:SetModel(model)
    self.model = model
    if model == ModelType.Normal then
        self.cur_select_idx = 0
    end
end

function M:SelectTiled(static_idx,dynamic_idx,show_eff)
    if self.model == ModelType.Normal then
        return
    end
    if self.cur_select_idx == dynamic_idx then
        --确认
        local tiled = self.dynamic_tileds[dynamic_idx]
        self.parent:JumpToTiled(tiled)
    else
        local select_spr = self:GetTiledSprite(ShowType.Select,static_idx)
        local tiled = self.dynamic_tileds[dynamic_idx]
        tiled:SetTiledDisplay(select_spr)
        if show_eff then
            local elemsBinder = self.elemsBinder
            if elemsBinder.yindao_FX then
                elemsBinder.yindao_FX.transform.position = tiled:GetPos()
                elemsBinder.yindao_FX:SetActive(false)
                elemsBinder.yindao_FX:SetActive(true)
            end
        end
        local old_tiled = self.dynamic_tileds[self.cur_select_idx]
        if old_tiled then
            local normal_spr = self:GetTiledSprite(ShowType.Normal,old_tiled:GetStaticIdx())
            old_tiled:SetTiledDisplay(normal_spr)
        end
    end
    self.cur_select_idx = dynamic_idx
end


function M:GetTiledSprite(show_type,idx)
    local arg = "_normal_"
    if show_type == ShowType.Disable then
        arg = "_gray_"
    elseif show_type == ShowType.Select then
        arg = "_select_"
    elseif show_type == ShowType.TheEnd or idx == 18 then
        local spr_name2 = ""
        if self.theme == 1 then
            spr_name2 = "center_lattice_west-street_lattice_portals"
        else
            spr_name2 = "center_lattice_space-gallery_lattice_portals"
        end
        local spr2 = self.uiResLoaderCmptCache:LoadAtlasSpr("MiniGameMemoriesOfRain",spr_name2)
        return spr2
    end
    local spr_name = "tiled_"..self.theme..arg..idx
    local spr = self.uiResLoaderCmptCache:LoadAtlasSpr("MiniGameMemoriesOfRain",spr_name)
    return spr
end

--考虑role_id 的数量显示
function M:RefreshToolDisplay(role_id,finish)
    for k,v in pairs(self.tools or {}) do
        local data = v:GetData()
        if data then
            if data.type == TiledType.Memories then
                if finish then --收集完的时候，变成猫头鹰币
                    data.convert = TiledType.Award
                    v:SetData(data)
                else
                    data.convert = nil
                    v:SetData(data)
                end
            end
        end
    end
end

function M:SetDisableSelect(flag)
    for k ,v in pairs(self.tools or {}) do
        local idx = v:GetIdx()
        local data = v:GetData()
        if data then
            local tiled = self:GetTiled(idx)
            if data.type == TiledType.GoTo then
                --不可选
                if tiled then
                    if flag then
                        local spr = self:GetTiledSprite(ShowType.Disable,idx)
                        tiled:SetTiledDisplay(spr)
                        tiled:SetDisable(true)
                    else
                        local spr = self:GetTiledSprite(ShowType.Normal,idx)
                        tiled:SetTiledDisplay(spr)
                        tiled:SetDisable(false)
                    end
                end
            end
            --走过的格子不可走
            local tool = self:GetTool(idx)
            if tool then
                if tool:GetDone() then
                    if flag then
                        local spr = self:GetTiledSprite(ShowType.Disable,idx)
                        tiled:SetTiledDisplay(spr)
                        tiled:SetDisable(true)
                    else
                        local spr = self:GetTiledSprite(ShowType.Normal,idx)
                        tiled:SetTiledDisplay(spr)
                        tiled:SetDisable(false)
                    end
                end
            end
        end
    end
end

function M:CleanAllTools()
    for k,v in pairs(self.tools or {}) do
        v:DestroySelf()
    end
    self.tools = {}
end


function M:SetMemoryToolShow(memory_icon_name)
    local spr = self.uiResLoaderCmptCache:LoadAtlasSpr("MiniGameMemoriesOfRain",memory_icon_name)
    for k,tool in pairs(self.tools or {}) do
        local data = tool:GetData()
        if data and data.type == TiledType.Memories then
            tool:SetMemoryIcon(spr)
        end
    end
end

function M:Destroy()
    

end

return M