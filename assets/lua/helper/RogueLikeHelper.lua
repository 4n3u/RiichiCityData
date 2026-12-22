RogueLikeHelper = {}
local M = RogueLikeHelper
local IS_GM = false

local arm_2_config = {
    [1]  = "rl_revolver_config",
    [2]  = "rl_colored_balls_config",
    [3]  = "rl_demon_breaking_config",
    [4]  = "rl_yuzhi_config",
    [5]  = "rl_kuroko_tai_sword_config",
    [6]  = "rl_lantern_config",
    [7]  = "rl_yubi_config",
    [8]  = "rl_yushou_config",
    [9]  = "rl_boomerang_config",
    [10] = "rl_facemask_config",
    [11] = "rl_magatama_config",
    [12] = "rl_fireworks_config",
    [13] = "rl_bell_config",
    [14] = "rl_fan_config",
    [15] = "rl_charm_config",
    [16] = "rl_staff_config",
}

local name2stuct = {
    ["rl_revolver_config"]          = {key = "level"},
    ["rl_colored_balls_config"]     = {key = "level"},
    ["rl_demon_breaking_config"]    = {key = "level"},
    ["rl_yuzhi_config"]             = {path = "roguelike/rl_yuzhi_config", key = "level"},
    ["rl_kuroko_tai_sword_config"]  = {key = "level"},
    ["rl_lantern_config"]           = { key = "level"},
    ["rl_yubi_config"]              = { key = "level"},
    ["rl_yushou_config"]            = {key = "level"},
    ["rl_boomerang_config"]         = {key = "level"},
    ["rl_facemask_config"]          = { key = "level"},
    ["rl_magatama_config"]          = { key = "level"},
    ["rl_fireworks_config"]         = {key = "level"},
    ["rl_bell_config"]              = { key = "level"},
    ["rl_fan_config"]               = { key = "level"},
    ["rl_charm_config"]             = { key = "level"},
    ["rl_staff_config"]             = { key = "level"},
    ["rl_role_config"]              = { key = "id"},
    ["rl_monster_config"]           = { key = "id",unique_key = true},
    ["rl_level_config"]             = { key = "level",unique_key = true},
    ["rl_exp_config"]               = { key = "level"},
    ["rl_goods_config"]             = { key = "id"},
    ["rl_attr_config"]              = { key = "id",unique_key = true},
    ["rl_igattr_config"]            = { key = "id",unique_key = true},
    ["rl_fall_config"]              = { key = "level",unique_key = true},
    ["rl_armup_config"]             = { key = "id"},
}

local idx_2_attr = {
    [1] = {
        name = "act_3anniv_game_attribute_001",
        desc = "act_3anniv_game_attribute_explain_001",
        key = "heart",
    },
    [2] = {
        name = "act_3anniv_game_attribute_002",
        desc = "act_3anniv_game_attribute_explain_002",
        key = "armor",
    },
    [3] = {
        name = "act_3anniv_game_attribute_003",
        desc = "act_3anniv_game_attribute_explain_003",
        key = "hp",
    },
    [4] = {
        name = "act_3anniv_game_attribute_004",
        desc = "act_3anniv_game_attribute_explain_004",
        key = "recover",
    },
    [5] = {
        name = "act_3anniv_game_attribute_005",
        desc = "act_3anniv_game_attribute_explain_005",
        key = "cd_time",
    },
    [6] = {
        name = "act_3anniv_game_attribute_006",
        desc = "act_3anniv_game_attribute_explain_006",
        key = "atk_range",
    },
    [7] = {
        name = "act_3anniv_game_attribute_007",
        desc = "act_3anniv_game_attribute_explain_007",
        key = "bullet_speed",
    },
    [8] = {
        name = "act_3anniv_game_attribute_008",
        desc = "act_3anniv_game_attribute_explain_008",
        key = "keep_time",
    },
    [9] = {
        name = "act_3anniv_game_attribute_009",
        desc = "act_3anniv_game_attribute_explain_009",
        key = "bullet_num",
    },
    [10] = {
        name = "act_3anniv_game_attribute_010",
        desc = "act_3anniv_game_attribute_explain_010",
        key = "move_speed",
    },
    [11] = {
        name = "act_3anniv_game_attribute_011",
        desc = "act_3anniv_game_attribute_explain_011",
        key = "pick_range",
    },
    [12] = {
        name = "act_3anniv_game_attribute_012",
        desc = "act_3anniv_game_attribute_explain_012",
        key = "exp_add",
    },
    [13] = {
        name = "act_3anniv_game_attribute_013",
        desc = "act_3anniv_game_attribute_explain_013",
        key = "gold_add"
    },
   
    [14] = {
        name = "act_3anniv_game_attribute_015",
        desc = "act_3anniv_game_attribute_explain_015",
        key = "reset"
    },
    [15] = {
        name = "act_3anniv_game_attribute_014",
        desc = "act_3anniv_game_attribute_explain_014",
        key = "mult_add"
    },
}

function M.GetAttrSm(idx)
    return idx_2_attr[idx]
end

--獲取兩點的距離
function M.GetDistance(posa,posb)
    local dis = Vector2.Distance(posa,posb)
    return dis
end

--獲取兩點的方向
function M.GetDir(posa,posb)

    local offset = posa - posb
    return Vector3.Normalize(offset)
end

function M.GetArmCfgBy(arm_type,level)
    local key = arm_2_config[arm_type]
    if key then
        local cfgs = M.GetConfiguration(key)
        if cfgs then
            local cfg = cfgs[level]
            return cfg
        end
    end
end

function M.GetMonsterCfg(monster_id,level)
    local cfgs = M.GetConfiguration("rl_monster_config",monster_id,level)
    local find_cfg = nil
    for k,v in pairs(cfgs or {}) do
        if v.level == level then
            find_cfg = v
            break
        end
    end
    return find_cfg
end

function M.GetGoodsCfg(goods_id)
    local cfg = M.GetConfiguration("rl_goods_config",goods_id)
    return cfg
end

function M.GetRoleCfg(role_id)
    local cfg = M.GetConfiguration("rl_role_config",role_id)
    return cfg 
end

--获取属性配置
function M.GetAttrCfg(id,level)
    local cfg = M.GetConfiguration("rl_attr_config",id)
    for k,v in pairs(cfg or {}) do
        if v.level == level then
            return v
        end
    end    
end

function M.GetAttrCfgInGame(id,level)
    local cfg = M.GetConfiguration("rl_igattr_config",id)
    for k,v in pairs(cfg or {}) do
        if v.level == level then
            return v
        end
    end    
end

function M.GetAttrCfgTypesInGame()
    local types = {}
    local cfgs = M.GetConfiguration("rl_igattr_config")
    for k,list in pairs(cfgs or {}) do
        for _,item in pairs(list or {}) do
            types[item.id] = item.id
        end
    end
    return types
end


--获取属性的最大等级
function M.GetAttrMaxLevel(id)
    local cfg = M.GetConfiguration("rl_attr_config",id)
    return #cfg    
end

function M.GetAttrMaxLevelInGame(id)
    local cfg = M.GetConfiguration("rl_igattr_config",id)
    return #cfg    
end

function M.GetShopAttrClassFly()
    local cfgs = M.GetConfiguration("rl_attr_config")
    local back_list = {}
    for k,list in pairs(cfgs) do
        local item = {
            id = list[1].id,
            list = list
        }
        table.insert(back_list,item)
    end
    return back_list
end

function M.GetGameAttrClassFly()
    local cfgs = M.GetConfiguration("rl_igattr_config")
    local back_list = {}
    for k,list in pairs(cfgs) do
        local item = {
            id = list[1].id,
            list = list
        }
        table.insert(back_list,item)
    end
    return back_list
end

--返回關卡配置
function M.GetLevelCfg(level,difficulty)
    local back_list = {}
    local cfgs = M.GetConfiguration("rl_level_config",level)
    for k,v in pairs(cfgs or {}) do
        if v.difficulty == difficulty then
            table.insert(back_list,v)
        end
    end
    table.sort(back_list,function (a,b)
        return a.time < b.time
    end)
    return back_list
end

--返回关卡的难度分类
function M.GetLevelDiff(level)
    local back_list = {}
    local cfgs = M.GetConfiguration("rl_level_config",level)
    for k,v in pairs(cfgs or {}) do
        back_list[v.difficulty] = true
    end
    return back_list    
end

--返回掉落配置
function M.GetFallCfg(level,difficulty)
    local back_list = {}
    local cfgs = M.GetConfiguration("rl_fall_config",level)
    for k,v in pairs(cfgs or {}) do
        if v.difficulty == difficulty then
            table.insert(back_list,v)
        end
    end

    table.sort(back_list,function(a,b)
        return a.time < b.time
    end)

    return back_list
end

function M.GetExpCfg(level)
    local cfg = M.GetConfiguration("rl_exp_config",level)
    return cfg
end

function M.GetAllExpCfg()
   local cfgs = M.GetConfiguration("rl_exp_config")
   return cfgs
end

function M.GetArmUpCfg()

    local back_res = {}
    for idx,v in pairs(arm_2_config or {}) do
        local cfgs = M.GetConfiguration(v)
        local cfg = cfgs[1]
        local evo = cfg.evolution
        if back_res[evo] == nil then
            back_res[evo] = {}
        end
        table.insert(back_res[evo],idx)
    end
    return back_res
end

--以一個方向，按deg角度返回count個平均分佈的dir
function M.GetDirByDeg(dir,pos,count,deg)
    


end

--獲取單位圓的隨機位置
function M.GetRandomPosInCircle(n)
    n = n or 1
    local time_stamp = csharp.DateTime.UtcNow.Ticks * n
    math.randomseed(time_stamp)
    local angle = math.random() * 2 * math.pi
    local radius = Mathf.Sqrt(math.random(1,10) / 10)
    local x = radius * Mathf.Cos(angle)
    local y = radius * Mathf.Sin(angle)
    return Vector3.New(x,y,0)
end

--以dir为基础，偏移出count个坐标
function M.GetRangeDir(dir,count,_angle)
    local dirs = {}
    table.insert(dirs,dir)
    count = count - 1
    local angle = _angle
    for i = 1,count do
        local radian = (angle * i) * Mathf.Deg2Rad
        local cosTheta = Mathf.Cos(radian)
        local sinTheta = Mathf.Sin(radian)
        local new_dir = Vector3.New(
            cosTheta * dir.x - sinTheta * dir.y,
            sinTheta * dir.x + cosTheta * dir.y,
            0
        )
        table.insert(dirs,new_dir)
    end
    return dirs
end

function M.GetRangeDirMiddle(dir,count,_angle)

    local dirs = {}
    table.insert(dirs,dir)
    count = count - 1
    local angle = _angle
    for i = 1,count do
        local yinzi = i % 2 == 0 and 1 or -1
        local radian = (angle * yinzi * i) * Mathf.Deg2Rad
        local cosTheta = Mathf.Cos(radian)
        local sinTheta = Mathf.Sin(radian)
        local new_dir = Vector3.New(
            cosTheta * dir.x - sinTheta * dir.y,
            sinTheta * dir.x + cosTheta * dir.y,
            0
        )
        table.insert(dirs,new_dir)
    end
    return dirs
    
end


function M.SetGM()
    IS_GM = not IS_GM
    local tip  = IS_GM and "开启外部配置" or "关闭内部配置"
    CommonHelper.ShowTips(tip)
end

--配置讀取
function M.GetConfiguration(name,tag)

    if not IS_GM then
        if tag then
            return Configuration[name][tag]
        else
            return Configuration[name]
        end
    else
        local stringToTable = function(str)
            local _result = loadstring(str)
            return _result();
         end
        --读取本地配置
        local base_path = "F:/HappyWoods/data/Excel2Lua/data_sheet/config/"
        local function make_un_unique_key(tab, key)
            local new_tab = {}
            for _, cfg_item in ipairs(tab) do
                local key_val = cfg_item[key]
                local sub_tab = new_tab[key_val]
                if sub_tab == nil then
                    sub_tab = {}
                    new_tab[key_val] = sub_tab
                end
        
                table.insert(sub_tab, cfg_item)
            end
            return new_tab
        end
        
        local function MakeKey(t, key, new, config_info)
            new = new or {}
            for _, v in ipairs(t) do
                new[v[key]] = v
            end
            return new
        end
        base_path = base_path ..name..".lua"
        local file = io.open(base_path,"r")
        io.input(file)
        local str_tb = io.read("*a")
        local cfg = stringToTable(str_tb)
        local struct = name2stuct[name]
        local new_cfg = {}
        if struct.unique_key then
            new_cfg = make_un_unique_key(cfg, struct.key)
        else
            new_cfg = MakeKey(cfg, struct.key, nil)
        end
        if tag then
            return new_cfg[tag]
        else
            return new_cfg
        end
    end
end

--根据向量，加角度，返回新向量
function M.GetNewDirByAngle(dir,angle)
    local radian = angle * Mathf.Deg2Rad
    local cosTheta = Mathf.Cos(radian)
    local sinTheta = Mathf.Sin(radian)
    local new_dir = Vector3.New(
        cosTheta * dir.x - sinTheta * dir.y,
        sinTheta * dir.x + cosTheta * dir.y,
        0
    )
    return new_dir.normalized
end

function M.GetAngleBy2Dir(from,to)
    local angle = Vector3.Angle(from, to)
    return angle
end

--向量转z角度
function M.GetAngleByDir(dir)
    local deltaX = dir.x
    local deltaY = dir.y
    local angle = Mathf.Atan2(deltaY, deltaX) * Mathf.Rad2Deg
    return angle
end

--获取随机角度
function M.GetRandomRotate(idx)
    idx = idx or 1
    local time_stamp = csharp.DateTime.UtcNow.Ticks * idx
    math.randomseed(time_stamp)
    local angle = math.random(0,360)
    local rotate = Quaternion.Euler(0, 0, angle)
    return rotate
end

--不放回随机
function M.GetRandomUnFallBack(list,random_count)
    local res = {}
    if #list >= random_count then
        for i = 1,random_count do    
            local idx = math.random(#list)
            local value = list[idx]
            table.remove(list, idx)
            table.insert(res,value)
        end
    else
        return list
    end
    return res
end

--0.x正態分佈的概率返回true
function M.GetRandomTrue(val)
    local time_stamp = csharp.DateTime.UtcNow.Ticks
    math.randomseed(time_stamp)
    local rand = math.random(1, 100) / 100
    return rand <= val
end

function M.GetArmNameAndDesc(id)
    local arm_name = ""
    local arm_desc = ""
    local arm_atk = ""
    if id < 10 then
        arm_name = i18NStr["act_3anniv_game_weapon_00"..id]
        arm_desc = i18NStr["act_3anniv_game_weapon_explain_00"..id]
        arm_atk = i18NStr["act_3anniv_game_weapon_tip_00"..id] or ""
    else
        arm_name = i18NStr["act_3anniv_game_weapon_0"..id]
        arm_desc = i18NStr["act_3anniv_game_weapon_explain_0"..id]
        arm_atk = i18NStr["act_3anniv_game_weapon_tip_0"..id] or ""
    end
    return arm_name,arm_desc,arm_atk
end

function M.GetRoleNameAndDescById(id)
    local role_2_name = {
        [1] = {
            name = i18NStr.act_3anniv_game_name_001,
            desc = i18NStr.act_3anniv_game_role_001,
        },
        [2] = {
            name = i18NStr.role_name_10035,
            desc = i18NStr.act_3anniv_game_role_003,
        },
        [3] = {
            name = i18NStr.role_name_10029,
            desc = i18NStr.act_3anniv_game_role_004,
        },
        [4] = {
            name = i18NStr.act_3anniv_game_name_002,
            desc = i18NStr.act_3anniv_game_role_002,
        },
    }
    local item = role_2_name[id]
    return item.name,item.desc
end

function M.GetEvolution(arm_type)
    local cfg = M.GetArmCfgBy(arm_type,1)
    if cfg then
        return cfg.evolution
    end
    return 0
end

--返回武器的關聯屬性，包括進化屬性
function M.GetArmAssociationAttr(arm_type)
    local back_list = {}
    local cfg = M.GetArmCfgBy(arm_type,1)
    if cfg.addition then
        back_list = TableUtil.CloneTable(cfg.addition)
        if cfg.evolution then
            table.insert(back_list,cfg.evolution)
        end
    end
    return back_list
end

function M.GetGoodsNameAndDes(id)
    local name = ""
    local desc = ""
    if id <= 3 then
        name = i18NStr["activity_3anniv_game_item_00"..id]
        desc = i18NStr["activity_3anniv_game_item_explain_00"..id]
    else
        name = i18NStr["activity_3anniv_game_item_00"..(id - 2)]
        desc = i18NStr["activity_3anniv_game_item_explain_00"..(id - 2)]
    end
    return name,desc
end


function M.roundHalfUp(num)
    local intPart, fracPart = math.modf(num) -- 分离整数部分和小数部分
    if fracPart >= 0.5 then -- 如果小数部分大于或等于0.5
        intPart = intPart + 1 -- 整数部分进位
    end
    return intPart
end


return M