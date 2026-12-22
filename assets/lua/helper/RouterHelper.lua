--Router
--Manage all transitions
--路由方法集合
RouterHelper = {}
local M = RouterHelper
local EnterType = {
    Check = 1,  --执行检测
    Jump  = 2,  --执行跳转
}

local RouterWay = {
    Common = 1, --通用跳转
    Task   = 2, --任务跳转
    Goods  = 3, --道具跳转
    Banner = 4, --Banner跳转
}

local function get_aim_act_by_type(act_type)
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetAimActivityByType(act_type)
    return activity_data
end

local function get_aim_act_by_id(act_id)
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetAimActivity(act_id)
    return activity_data
end

local function get_aim_specialbag_by_type(sp_type)
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local pack_data = activityModel:GetSpecialPackByType(sp_type)
    return pack_data
end

local function get_aim_cardpool_by_type(pool_type)
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local shopModel = GameModules.ModelMgr:GetModel(EModelType.Shop)
    local pool_data = shopModel:GetAimPool(pool_type)
    return pool_data
end

local function try_show_router_fail_tip(cfg)
    if cfg.router_fail_tip and cfg.router_fail_tip ~= "" then
        local tip = i18NStr[cfg.router_fail_tip]
        CommonHelper.ShowTips(cfg.router_fail_tip)
    end
end

local function try_get_router_invalid_name(cfg)
    local key = cfg.router_invalid_name 
    if key and key ~= "" then
        return i18NStr[key]
    end
end

local function get_router_config(router_id)
    local cfg = Configuration.router_config[router_id]
    return cfg
end

local function get_trans_params(params)
    local back_params = {}
    for idx,v in ipairs(params or {}) do
        back_params[idx] = v
        if v == "nil" then
            back_params[idx] = nil
        end
        if v == "false" then
            back_params[idx] = false
        end
        if v == "true" then
            back_params[idx] = true
        end
    end
    return back_params
end

-------------------------------------------------外部调用方法------------------------------------------------------------

--跳转！
function M.Router(router_id,router_way,id,coverParams)
    router_way = router_way or RouterWay.Common
    local cfg = get_router_config(router_id)
    if cfg == nil then
        return
    end
    if cfg.router_func == nil or cfg.router_func == "" then
        return
    end 
    local func = M[cfg.router_func]
    local send_params = coverParams == nil and cfg.params or coverParams
    local params = get_trans_params(cfg.params)
    func(EnterType.Jump,router_way,cfg,id,unpack(params))
    if cfg.log and cfg.log ~= "" then
        CommonHelper.GameFlowLog(cfg.log)
    end
end

--Banner路由
function M.RouterBanner(cfg)
    local router_id = cfg.router_id
    if router_id ~= 0 then
        local cover_params = cfg.params
        local params_count = #cover_params
        if params_count == 0 then
            cover_params = nil
        end
        M.Router(router_id,RouterWay.Banner,nil,cover_params)
        return
    end
    if cfg.router_func == nil or cfg.router_func == "" then
        return
    end 
    local func = M[cfg.router_func]
    local send_params = cfg.params

    local params = get_trans_params(cfg.params)
    func(EnterType.Jump,RouterWay.Banner,cfg,nil,unpack(params))
    if cfg.log and cfg.log ~= "" then
        CommonHelper.GameFlowLog(cfg.log)
    end
end

-------------------------------------------通用的跳转方法------------------------------------------------------------
-----router_way 等于不同的值时，id有不同含义，
-----RouterWay.Common  id = router_id
-----RouterWay.Task    id = action_id
-----RouterWay.Goods   id = item_id

--跳转到通用系统界面
function M.router_aim_system(enter_type,router_way,cfg,id,view_name,arg1,arg2,arg3)
    local view_def = UIViewDef[view_name]
    UIHelper.ShowView(view_def,arg1,arg3)        
end

--跳转到活动大厅
function M.router_aim_acthall(enter_type,router_way,cfg,id,act_type)
    local activity_data = get_aim_act_by_type(act_type)
    if enter_type == EnterType.Check then
        local invalid_name = try_get_router_invalid_name(cfg)
        return activity_data ~= nil,invalid_name
    else
        if activity_data then
            UIHelper.ShowView(UIViewDef.Activity,activity_data)
        else
           try_show_router_fail_tip(cfg)
        end
    end
end

--跳转到某活动主页
-- send_act_data：是否代入活动数据
-- view_name：界面名
-- act_type ：活动类型
function M.router_aim_actmain_by_type(enter_type,router_way,cfg,id,view_name,send_act_data,act_type,arg4,arg5)
    local activity_data = get_aim_act_by_type(act_type)
    if enter_type == EnterType.Check then
        local invalid_name = try_get_router_invalid_name(cfg)
        return activity_data ~= nil,invalid_name
    else
        if activity_data then
            local view_def = UIViewDef[view_name]
            if view_def then
                if send_act_data then
                    UIHelper.ShowView(view_def,activity_data,arg4,arg5)
                else
                    UIHelper.ShowView(view_def,arg4,arg5)
                end
            end
        else
           try_show_router_fail_tip(cfg)
        end
    end
end

--跳转到某活动主页
-- send_act_data：是否代入活动数据
-- view_name：界面名
-- act_id ：活动类型
function M.router_aim_actmain_by_id(enter_type,router_way,cfg,id,view_name,send_act_data,act_id,arg4,arg5)
    local activity_data = get_aim_act_by_id(act_id)
    if enter_type == EnterType.Check then
        local invalid_name = try_get_router_invalid_name(cfg)
        return activity_data ~= nil,invalid_name
    else
        if activity_data then
            local view_def = UIViewDef[view_name]
            if view_def then
                if send_act_data then
                    UIHelper.ShowView(view_def,activity_data,arg4,arg5)
                else
                    UIHelper.ShowView(view_def,arg4,arg5)
                end
            end
        else
           try_show_router_fail_tip(cfg)
        end
    end
end

--跳转到某礼包
function M.router_aim_specialpack(enter_type,router_way,cfg,id,flag,pack_type)
    local pack_data = get_aim_specialbag_by_type(pack_type)
    if enter_type == EnterType.Check then
        local invalid_name = try_get_router_invalid_name(cfg)
        return pack_data ~= nil,invalid_name
    else
        if pack_data then
            UIHelper.ShowView(UIViewDef.SpecialPack,flag,pack_type)        
        else
            try_show_router_fail_tip(cfg)
        end
    end
end

--跳转到卡池(由up池自动决定)
function M.router_auto_cardpool(enter_type,router_way,cfg,id)
    if router_way == RouterWay.Goods then
        local shopModel = GameModules.ModelMgr:GetModel(EModelType.Shop)
        if enter_type == EnterType.Check then
            local pool_type = shopModel:GetDrawPoolTypeByItemId(id)
            local invalid_name = try_get_router_invalid_name(cfg)
            return pool_type ~= nil,invalid_name
        else
            local jump_pool = shopModel:GetDrawPoolTypeByItemIdPriorityUp(id)
            if jump_pool == nil then    
                jump_pool = shopModel:CheckItemInDrawPool(EnumDefine.CardPoolType.CommonGril,id)
                if not jump_pool then
                    jump_pool = shopModel:CheckItemInDrawPool(EnumDefine.CardPoolType.CommonMale,id)
                end
                if not jump_pool then
                    jump_pool = shopModel:GetDrawPoolTypeByItemId(id)
                end
            end
            UIHelper.ShowView(UIViewDef.Draw,nil,nil,jump_pool)
        end
    else
        if enter_type == EnterType.Check then
            return true,invalid_name
        else
            local jump_pool = shopModel:GetDrawPoolTypeByItemIdPriorityUp(id)
            if jump_pool == nil then    
                jump_pool = shopModel:CheckItemInDrawPool(EnumDefine.CardPoolType.CommonGril,id)
                if not jump_pool then
                    jump_pool = shopModel:CheckItemInDrawPool(EnumDefine.CardPoolType.CommonMale,id)
                end
                if not jump_pool then
                    jump_pool = shopModel:GetDrawPoolTypeByItemId(id)
                end
            end
            UIHelper.ShowView(UIViewDef.Draw,nil,nil,jump_pool)
        end
    end
end

--跳转到目标卡池
function M.router_aim_cardpool(enter_type,router_way,cfg,id,pool_type)
    local pool_data = get_aim_cardpool_by_type(pool_type)
    if enter_type == EnterType.Check then
        local invalid_name = try_get_router_invalid_name(cfg)
        return pool_data ~= nil,invalid_name
    else
        if pool_data then
            UIHelper.ShowView(UIViewDef.Draw,nil,nil,pool_type)   
        else
            try_show_router_fail_tip(cfg)
        end
    end
end

--跳转到目标商店
function M.router_aim_shop(enter_type,router_way,cfg,id,tab_type,sub_type, welfare_lv, skin_id)
    UIHelper.ShowView(UIViewDef.Shop,tab_type,sub_type,welfare_lv,skin_id)
end

--跳转到货币银行
function M.router_aim_moneybanking(enter_type,router_way,cfg,id,tab)
    UIHelper.ShowView(UIViewDef.MoneyBanking, tab)
end

-------------------------------------------自定义的跳转方法（不那么通用的方法）------------------------------------------------------------

--专项引荐
function M.router_newbe(enter_type,router_way,cfg,itemId)
    --春酒微醺
    local shopModel = GameModules.ModelMgr:GetModel(EModelType.Shop)
    if  itemId == 15058 or itemId == 14090 then
        shopModel:SetJumpToPack(3,1)
    elseif itemId == 15008 or itemId == 14088 then
        shopModel:SetJumpToPack(3,2)
    elseif itemId == 15010 or itemId == 14087 then
        shopModel:SetJumpToPack(3,3)
    elseif itemId == 15059 or itemId == 14089 then
        shopModel:SetJumpToPack(3,4)
    end
    UIHelper.ShowView(UIViewDef.SpecialPack,false,EnumDefine.SpecialPackType.NewPoolGift)
end

--跳转到福利
function M.router_aim_welfare(enter_type,router_way,cfg,id,ami_lv)
    if router_way == RouterWay.Goods then
        if nil == ami_lv then
            --区分跳转到哪个等级
            local params_cfg = {
                [30201] = 3,
                [30202] = 4,
                [30203] = 5,
                [30204] = 6,
                [30205] = 7,
                [15006] = 7,
                [13005] = 6,
                [16015] = 8,
                [30207] = 8,
            }
            ami_lv = params_cfg[id]
        end
    end
    ami_lv = ami_lv or 1
    UIHelper.ShowView(UIViewDef.MoneyBanking, EnumDefine.storeFirst.welfare,ami_lv)
end

return RouterHelper