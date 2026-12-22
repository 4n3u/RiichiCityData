--ins：arm mgr
--武器管理
local Revolver       = require "UIView/MiniGame/RogueLike/Revolver"
local ColoredBalls   = require "UIView/MiniGame/RogueLike/ColoredBalls"
local DemonBreaking  = require "UIView/MiniGame/RogueLike/DemonBreaking"
local Yuzhi          = require "UIView/MiniGame/RogueLike/YuZhi"
local KurokoTaiSword = require "UIView/MiniGame/RogueLike/KurokoTaiSword"
local Lantern        = require "UIView/MiniGame/RogueLike/Lantern"
local YuBi           = require "UIView/MiniGame/RogueLike/YuBi"
local YuShou         = require "UIView/MiniGame/RogueLike/YuShou"
local Boomerang      = require "UIView/MiniGame/RogueLike/Boomerang"
local FaceMask       = require "UIView/MiniGame/RogueLike/FaceMask"
local Magatama       = require "UIView/MiniGame/RogueLike/Magatama"
local Fireworks      = require "UIView/MiniGame/RogueLike/Fireworks"
local Bell           = require "UIView/MiniGame/RogueLike/Bell"
local Fan            = require "UIView/MiniGame/RogueLike/Fan"
local Charm          = require "UIView/MiniGame/RogueLike/Charm"
local Staff          = require "UIView/MiniGame/RogueLike/Staff"
local M              = class()

local cache_vec3 = Vector3.New(0, 0, 0)

--武器类型
local ArmType = {
    Revolver       = 1, --左轮手枪
    ColoredBalls   = 2, --彩球
    DemonBreaking  = 3, --破魔矢
    Yuzhi          = 4, --玉枝
    KurokoTaiSword = 5, --黑子太刀
    Lantern        = 6, --灯笼
    Yubi           = 7, --御幣
    Yushou         = 8, --御守
    Boomerang      = 9, --回旋镖类
    FaceMask       = 10,--面具
    Magatama       = 11,--勾玉
    Fireworks      = 12,--烟花
    Bell           = 13,--铃铛
    Fan            = 14,--扇子
    Charm          = 15,--符咒
    Staff          = 16,--法杖
}

local INS_CLASS = {
    [ArmType.Revolver]       = Revolver,
    [ArmType.ColoredBalls]   = ColoredBalls,
    [ArmType.DemonBreaking]  = DemonBreaking,
    [ArmType.Yuzhi]          = Yuzhi,
    [ArmType.KurokoTaiSword] = KurokoTaiSword,
    [ArmType.Lantern]        = Lantern,
    [ArmType.Yubi]           = YuBi,
    [ArmType.Yushou]         = YuShou,
    [ArmType.Boomerang]      = Boomerang,
    [ArmType.FaceMask]       = FaceMask,
    [ArmType.Magatama]       = Magatama,
    [ArmType.Fireworks]      = Fireworks,
    [ArmType.Bell]           = Bell,
    [ArmType.Fan]            = Fan,
    [ArmType.Charm]          = Charm,
    [ArmType.Staff]          = Staff,
}

function M:ctor(go,uiResLoaderCmptCache,parent)
    self.go                    = go
    self.uiResLoaderCmptCache  = uiResLoaderCmptCache
    self.parent                = parent
    self.elemsBinder           = CommonHelper.GetUIElemBinder(go)
    self.container             = nil
    self.player                = nil
    self.monsterMgr            = nil
    self.gameMap               = nil
    self.arm_list              = {}
    self.arm_temp_gos          = {}
    self.is_pause              = false
    self:Init()
end

function M:Init()
    local elemsBinder = self.elemsBinder
    self.container = elemsBinder.go.transform
    --依附的物体
    self.arm_temp_gos            = {
        [ArmType.Revolver]       = elemsBinder.revolver,
        [ArmType.ColoredBalls]   = elemsBinder.coloredBalls,
        [ArmType.DemonBreaking]  = elemsBinder.demonBreaking,
        [ArmType.Yuzhi]          = elemsBinder.yuZhi,
        [ArmType.KurokoTaiSword] = elemsBinder.kurokoTaiSword,
        [ArmType.Lantern]        = elemsBinder.lantern,
        [ArmType.Yubi]           = elemsBinder.yuBi,
        [ArmType.Yushou]         = elemsBinder.yuShou,
        [ArmType.Boomerang]      = elemsBinder.boomerang,
        [ArmType.FaceMask]       = elemsBinder.faceMask,
        [ArmType.Magatama]       = elemsBinder.magatama,
        [ArmType.Fireworks]      = elemsBinder.fireworks,
        [ArmType.Bell]           = elemsBinder.bell,
        [ArmType.Fan]            = elemsBinder.fan,
        [ArmType.Charm]          = elemsBinder.charm,
        [ArmType.Staff]          = elemsBinder.staff, 
    }
end

function M:SetPlayer(player)
    self.player = player
end

function M:SetGameMap(game_map)
    self.gameMap = game_map
end

function M:SetMonsterMgr(monster_mgr)
    self.monsterMgr = monster_mgr
end

function M:GetArmList()
    return self.arm_list
end

function M:GetArmByType(arm_type)
    for k,v in pairs(self.arm_list or {}) do
        if v:GetArmType() == arm_type then
           return v 
        end
    end
end

function M:RefreshArmEvo(attrs)
    for k,arm in pairs(self.arm_list or {}) do
        local evo = arm:GetEvolution()
        local level = arm:GetLevel()
        if level == 5 then
            local can_evo = false
            for k,v in pairs(attrs or {}) do
                if v.id == evo then
                    can_evo = true
                    break
                end
            end
            --超进化
            if can_evo then
                arm:LevelUp() 
            end
        end
    end
end

--创建武器
function M:CreateArm(arm_type,level)

    level = level or 1
    local tmp_go = self.arm_temp_gos[arm_type]
    if tmp_go == nil then
        return
    end
    local go = FunctionUtil.newObject(tmp_go,self.container)
    local ins_class = INS_CLASS[arm_type]
    if ins_class then
       local arm = ins_class.new(go,arm_type,level,self.uiResLoaderCmptCache,self)
       table.insert(self.arm_list,arm)
       arm.default_level = level
       arm:BindPlayer(self.player)
       arm:BindGameMap(self.gameMap)
       arm:BindMonsterMgr(self.monsterMgr)
       arm:RefreshPro()
       arm:Init()
       arm:SetIsActive(true) --激活武器
       return arm  
    end
end

function M:GetRandomArm()

    local base_equip = {}
    if #self.arm_list >= 4 then
        for k,v in pairs(self.arm_list or {}) do
            if v:GetLevel() < 5 then
                table.insert(base_equip,{val = v:GetArmType(),type = 1,is_new = false,level = v:GetLevel(),evo = v:GetEvolution()})
            end
        end
        local back_list = RogueLikeHelper.GetRandomUnFallBack(base_equip,3)
        return back_list
    end
    
    local equip = {}
    for k,v in pairs(self.arm_list or {}) do
        local arm_type = v:GetArmType()
        local arm_level = v:GetLevel()
        if arm_level >= 5 then
            equip[arm_type] = true
        end
    end
    local not_equip_list = {}
    for i = 1,16 do
        if not equip[i] then
            local is_new = true
            local level = 0
            local evo = RogueLikeHelper.GetEvolution(i)
            local arm = self:GetArmByType(i) 
            if arm then
                is_new = false
                level = arm:GetLevel()
            end
            table.insert(not_equip_list,{val = i,type = 1,is_new = is_new,level = level, evo = evo })
        end
    end
    local back_list = RogueLikeHelper.GetRandomUnFallBack(not_equip_list,3)
    return back_list
end

function M:GetTotalArm()
    local res = {}
    for k,arm in pairs(self.arm_list or {}) do
        local id = arm:GetArmType()
        local level = arm:GetLevel()
        local evo = arm:GetEvolution()
        local item = {
            id = id,
            type = 1,
            level = level,
            evo = evo
        }
        table.insert(res,item)
    end
    return res
end


function M:Pause()
    self.is_pause = true
    for k,v in pairs(self.arm_list or {}) do
        v:Pause()
    end
end

function M:KeepGoing()
    self.is_pause = false
    for k,v in pairs(self.arm_list or {}) do
        v:KeepGoing()
    end
end

function M:StartGame()

end

function M:Restart()
    self.is_pause = false
    local default_arm_type = nil
    local df_level = nil
    for k,v in pairs(self.arm_list or {}) do
        if k == 1 then
            default_arm_type = v:GetArmType()    
            df_level = v.default_level      
        end
        v:Destroy()
    end
    self.arm_list = {}
    self:CreateArm(default_arm_type,df_level)
end

function M:RefreshAllArmPro()
    for k,v in pairs(self.arm_list or {}) do
        v:RefreshPro()
    end
end

function M:GetLevelArms(level)

    local back = {}
    for k,v in pairs(self.arm_list or {}) do
        if v:GetLevel() == level then
            table.insert(back,v)
        end
    end
    return back
end

function M:Destroy()
    for k,v in pairs(self.arm_list or {}) do
        v:Destroy()
    end
    self.arm_list = {}
end




return M