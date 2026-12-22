--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2024/12/11 10:48:42
    Comment: 
]]

local UIViewBase = require "Modules/UIView/UIViewBase"
local SimpleListView = require "UIView.Common.SimpleListView"
local M = class(UIViewBase)

local idx_2_roleid = {
    [1] = 1,
    [2] = 3,
    [3] = 2,
    [4] = 4,
}

function M:ctor()

end

function M:OnInit(viewGo)

    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.attrBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.attrNode)
    self.roleBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.roleNode)
    self.mapBinder  = CommonHelper.GetUIElemBinder(uiElemsBinder.mapNode)
    self.dreamFoxModel = GameModules.ModelMgr:GetModel(EModelType.DreamFoxModel)
    self.roleEles = {}
    self.diffEles = {}
    for k,go in pairs(self.mapBinder.diffs or {}) do
        local ele = CommonHelper.GetUIElemBinder(go)
        table.insert(self.diffEles,ele)
    end

    for k,go in pairs(self.roleBinder.roles or {}) do
        local ele = CommonHelper.GetUIElemBinder(go)
        table.insert(self.roleEles,ele)
    end
    self.attr_list_view = SimpleListView.new(self.attrBinder.layout, self.attrBinder.item1, self.InitAttrItem, self.OnUpdateAttrItem, self)
    self.select_role_cfg = RogueLikeHelper.GetRoleCfg(1)
    self.select_role_idx = 1
    self.select_map_idx = 1
    self.select_diff_idx = 1
    self.shop_addition_list = {}
    self.role_locked = false
    self.map_locked = false
    self.diff_locked = false
    self.level = 1
    self.truely_game = false
end

function M:OnShow(level,truely_game)
    self.level = level
    self.truely_game = truely_game
    local list = {}

    --购买的加成信息
    local game_data = self.dreamFoxModel:GetGameInfoData()
    if game_data == nil then
        return
    end

    self.shop_addition_list = {}
    for k,v in pairs(game_data.attrList or {}) do
        local cfg = RogueLikeHelper.GetAttrCfg(v.id,v.level) 
        if cfg then
            local item = {
                id = v.id,
                level = v.level,
                addition = cfg.addition
            }
            self.shop_addition_list[v.id] = item
        end
    end
    for i = 1,11 do
        table.insert(list,i)
    end
    
    
    if self.truely_game then

        self.select_map_idx = 1
        local level_info = self.dreamFoxModel:GetDreamFoxPlotInfos()
        if level_info then
        
            local is_lock = false
            local info = level_info[7]
            if info.status <= EnumDefine.DreamFoxPlotStatu.Doing then
                is_lock = true
            end

            if not is_lock then
                self.select_map_idx = 2
            end
        
            local info = level_info[25]
            if info.status <= EnumDefine.DreamFoxPlotStatu.Doing then
                is_lock = true
            end
            if not is_lock then
                self.select_map_idx = 3
            end
        end
    end
    
    
    self.attr_list_view:UpdateListData(list)
    self:RefreshRoleDispaly()
    self:RefreshMapDisplay()
    self:RefreshDiffDisplay()
    self:RefreshRoleState()




end

--订阅事件
function M:OnInitEvent()

    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.startBtn, self.OnClickStart)
    --屬性
    local attrBinder = self.attrBinder
    UITools.AddSelfClickHandle(self, attrBinder.upBtn, self.OnClickUp)
    --角色
    for k,ele in pairs(self.roleEles or {}) do
        local role_id = idx_2_roleid[k]
        ele.rolePoster.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("RogueLikeReady","role_"..role_id)
        ele.rolePoster:SetNativeSize()
        UITools.AddSelfClickHandle(self, ele.go, self.OnClickRole,k)
    end
    --地圖
    local mapBinder = self.mapBinder
    for k, ele in pairs(self.diffEles or {}) do
        UITools.AddSelfClickHandle(self, ele.go, self.OnClickDiff,k)
    end

    UITools.AddSelfClickHandle(self, mapBinder.leftBtn, self.OnClickMap,1)
    UITools.AddSelfClickHandle(self, mapBinder.rightBtn, self.OnClickMap,2)

end

--取消订阅时间
function M:OnUnInitEvent()

end

function M:OnClickUp()
  
    UIHelper.ShowView(UIViewDef.RogueLikeGameShop,self.shop_addition_list,function (back_attr)
        --更新屬性
        self.shop_addition_list = back_attr
        self.attr_list_view:ReloadDatas()
    end)
end

function M:GetAddition(id)
    local item = self.shop_addition_list[id]
    if item == nil then--可领取
        return 0
    end
    return item.addition
end

function M:InitAttrItem()
    
end

function M:OnUpdateAttrItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadRogueLikeAttrIcon(data)
    if data_idx % 2 == 0 then
        elemsBinder.bg:SetActive(false)
    else
        elemsBinder.bg:SetActive(true)
    end
    local sm = RogueLikeHelper.GetAttrSm(data)
    if sm then
        elemsBinder.attrName.text = i18NStr[sm.name]
        if self.role_locked then
            elemsBinder.attrVal.text = "+0%"
        else
            local val = self.select_role_cfg[sm.key]
            --达摩之立，加的是n种属性
            if data == 1 then
                --伤害
                local add = self:GetAddition(data)
                local add2 = self:GetAddition(15)
                elemsBinder.attrVal.text = string.format("+%s",  (val + add + add2)*100).."%"
            elseif data == 7 then --飞弹速度
                local add = self:GetAddition(data)
                local add2 = self:GetAddition(15)
                elemsBinder.attrVal.text = string.format("+%s",(val + add + add2)*100).."%"
            elseif data == 8 then --持续时间
                local add = self:GetAddition(data)
                local add2 = self:GetAddition(15)
                elemsBinder.attrVal.text = string.format("+%s",(val + add + add2)*100).."%"
            elseif data == 6 then --攻击范围
                local add = self:GetAddition(data)
                local add2 = self:GetAddition(15)
                elemsBinder.attrVal.text = string.format("+%s",(val + add + add2)* 100).."%"
            else
                local add = self:GetAddition(data)
                if data == 3 then
                    val = val + val * (add)
                    elemsBinder.attrVal.text = val

                elseif data == 2 then
                    val = val +  add
                    elemsBinder.attrVal.text = val
                elseif data == 4 then
                    val = val + add
                    elemsBinder.attrVal.text = val
                elseif data == 9 then
                    elemsBinder.attrVal.text = string.format("+%s",add)
                else
                    elemsBinder.attrVal.text = string.format("+%s", ((val + add) * 100)).."%"
                end
            end
        end
    end
end

function M:RefreshRoleDispaly()
    local role_id = idx_2_roleid[self.select_role_idx]
    local roleBinder = self.roleBinder
    for k, ele in pairs(self.roleEles or {}) do
        if k == self.select_role_idx then
           ele.select:SetActive(true) 
        else
            ele.select:SetActive(false)
        end
    end

    local game_info = self.dreamFoxModel:GetGameInfoData()
    if game_info == nil then
        return
    end
    local unlockRoles = game_info.unlockRoles
    local is_lock = true
    for k,v in pairs(unlockRoles or {}) do
        if v == role_id then
            is_lock = false
            break
        end
    end
    
    if is_lock then

        roleBinder.openNode:SetActive(false)
        roleBinder.lockedNode:SetActive(true)
        --解锁
        local role_cfg = RogueLikeHelper.GetRoleCfg(role_id)
        if role_cfg then
            if role_cfg.unlock and role_cfg.unlock.stage then    
                local unlock_cd = role_cfg.unlock
                local tip1 = ""
                local tip2 = ""
                if role_id == 3 then
                    tip1 = string.format(i18NStr.act_3anniv_game_tips_014,5)
                    local map_name =  i18NStr["act_3anniv_game_map_00"..1]
                    tip2 = string.format(i18NStr.act_3anniv_game_tips_016,map_name)
                end

                if role_id == 2 then
                    tip1 = string.format(i18NStr.act_3anniv_game_tips_014,6)
                    local map_name =  i18NStr["act_3anniv_game_map_00"..2]
                    tip2 = string.format(i18NStr.act_3anniv_game_tips_016,map_name)
                end

                if role_id == 4 then
                    tip1 = string.format(i18NStr.act_3anniv_game_tips_014,7)
                    local map_name =  i18NStr["act_3anniv_game_map_00"..3]
                    tip2 = string.format(i18NStr.act_3anniv_game_tips_016,map_name)
                end
                roleBinder.unlockedTxt.text = tip1
                roleBinder.unlockedTxt2.text = tip2
            end
        end        
        self.role_locked = true
        roleBinder.roleDir:SetActive(false)
        roleBinder.rolePoster.gameObject:SetActive(false)
        self.attr_list_view:ReloadDatas()
    else
        self.role_locked = false
        roleBinder.roleDir:SetActive(true)
        roleBinder.rolePoster.gameObject:SetActive(true)
        roleBinder.openNode:SetActive(true)
        roleBinder.lockedNode:SetActive(false)
        local role_cfg = RogueLikeHelper.GetRoleCfg(role_id)
        if role_cfg then
            roleBinder.rolePoster.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("RogueLikeReady","role_"..role_id)
            roleBinder.rolePoster:SetNativeSize()
            local role_name,role_des = RogueLikeHelper.GetRoleNameAndDescById(role_id)
            roleBinder.roleTitle.text = role_name
            roleBinder.armIcon.sprite = self.uiResLoaderCmptCache:LoadRogueLikeArmIcon(role_cfg.default_arm)
            --白子
            roleBinder.roleDesc.text = role_des
            local arm_name,arm_desc,arm_atk = RogueLikeHelper.GetArmNameAndDesc(role_cfg.default_arm)
            roleBinder.armName.text = arm_name
            roleBinder.des1.text = arm_desc
            roleBinder.des2.text = arm_atk
            self.select_role_cfg = role_cfg
            self.attr_list_view:ReloadDatas()
        end
    end
end

function M:RefreshRoleState()

    local game_info = self.dreamFoxModel:GetGameInfoData()
    if game_info == nil then
        return
    end
    local unlockRoles = game_info.unlockRoles
     --角色
     for idx,ele in pairs(self.roleEles or {}) do
        local is_lock = true
        local role_id  = idx_2_roleid[idx]
        for k,v in pairs(unlockRoles or {}) do
            if v == role_id then
                is_lock = false
                break
            end
        end

        ele.rolePoster.gameObject:SetActive(not is_lock)
        ele.locked:SetActive(is_lock)
    end
end

function M:RefreshMapDisplay()

    local mapBinder = self.mapBinder
    for k,go in pairs(mapBinder.maps or {}) do
        if k == self.select_map_idx then
            go:SetActive(true)
        else
            go:SetActive(false)
        end
    end

    mapBinder.leftBtn:SetActive(self.select_map_idx > 1)
    mapBinder.rightBtn:SetActive(self.select_map_idx < 3)
    mapBinder.mapName.text = i18NStr["act_3anniv_game_map_00"..self.select_map_idx]
    local level_info = self.dreamFoxModel:GetDreamFoxPlotInfos()

    if level_info == nil then
        return 
    end
    local enter_level = self.level
    if self.truely_game then
        enter_level = self.select_map_idx + 7
    end
    local is_lock = false
    if enter_level == 8 then
        is_lock = false
    end
    
    local stage = 0
    if enter_level == 9 then
        stage = 2
        local info = level_info[7]
        if info.status <= EnumDefine.DreamFoxPlotStatu.Doing then
            is_lock = true
        end
    end
    if enter_level == 10 then
        stage = 7
        local info = level_info[25]
        if info.status <= EnumDefine.DreamFoxPlotStatu.Doing then
            is_lock = true
        end
    end

    if is_lock then
        self.map_locked = true
        mapBinder.locked:SetActive(true)
        mapBinder.lockedTxt.text = string.format(i18NStr.act_3anniv_game_tips_015,stage)
    else
        self.map_locked = false
        mapBinder.locked:SetActive(false)
    end
end


function M:RefreshDiffDisplay()
    local enter_level = self.level
    if self.truely_game then
        enter_level = self.select_map_idx + 7
    end
    local diffs = RogueLikeHelper.GetLevelDiff(enter_level)
    for k, ele in pairs(self.diffEles or {}) do
        if diffs[k] then
            ele.go:SetActive(true)
            local un_locked = self:GetIsUnLockedDiff(enter_level,k)
            if self.map_locked then
                un_locked = false
            end
            ele.name.gameObject:SetActive(un_locked)
            ele.locked:SetActive(not un_locked)
        else
            ele.go:SetActive(false)
        end
    end
    for k, ele in pairs(self.diffEles or {}) do
        if k == self.select_diff_idx then
            ele.select:SetActive(true)
        else
            ele.select:SetActive(false)
        end
    end

    local un_locked = self:GetIsUnLockedDiff(enter_level,self.select_diff_idx)

    if un_locked then
        self.diff_locked = false
    else
        self.diff_locked = true
    end
end

function M:GetIsUnLockedDiff(level,diff)


    local game_info = self.dreamFoxModel:GetGameInfoData()
    if game_info == nil then
        return true
    end

    if diff == 1 then
        return true
    end

    local check_data = nil
    local levelList = game_info.levelList
    local is_lock = true
    for k,v in pairs(levelList or {}) do
        if v.id == level then
            check_data = v
            break
        end
    end

    if check_data == nil then
        return false
    end

    for k,v in pairs(check_data.difficultyInfo or {}) do
        if diff - 1 == tonumber(k) then
            return true
        end
    end
    return false
end

function M:OnClickRole(go,idx)
    self.select_role_idx = idx

    local enter_level = self.level
    if self.truely_game then
        enter_level = self.select_map_idx + 7
    end
    local role_id = idx_2_roleid[self.select_role_idx]
    CommonHelper.GameFlowLog("activity_3rd_game_persona_click",role_id,enter_level)
    self:RefreshRoleDispaly()
end

function M:OnClickDiff(go,idx)
    self.select_diff_idx = idx
    self:RefreshDiffDisplay()
    CommonHelper.GameFlowLog("activity_3rd_game_map_level_click",self.select_diff_idx)
end

function M:OnClickMap(go,idx)
    local mapBinder = self.mapBinder
    if idx == 1 then
       --左
       self.select_map_idx = self.select_map_idx - 1
       if self.select_map_idx <= 1 then
          self.select_map_idx = 1
       end
    else
        --右
        self.select_map_idx = self.select_map_idx + 1
        if self.select_map_idx >= 3 then
            self.select_map_idx = 3
        end
    end

    self.select_diff_idx = 1
    self:RefreshMapDisplay()
    self:RefreshDiffDisplay()
end

function M:OnClickClose()
    self:Close()
end

function M:OnClickStart()

    if self.role_locked then
        return
    end

    if self.map_locked then
        return
    end

    if self.diff_locked then
        return
    end

    local enter_level = self.level
    if self.truely_game then
        enter_level = self.select_map_idx + 7
    end

    CommonHelper.GameFlowLog("activity_3rd_game_click")
    local role_id = idx_2_roleid[self.select_role_idx]
    UIHelper.ShowView(UIViewDef.RogueLikeGameMain,role_id,enter_level,self.select_map_idx,self.select_diff_idx,self.shop_addition_list,function ()
        UIHelper.ShowView(UIViewDef.DreamFoxMain)
        UIHelper.ShowView(UIViewDef.RogueLikeGameEnter)
    end)
end

function M:OnClose()


end

--界面销毁
function M:OnDestroy()

end

function M:UpdateLanguage()

    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.startTxt.text = i18NStr.activity_3anniv_game_btn_003
    uiElemsBinder.startTxt.text = i18NStr.activity_3anniv_game_btn_003
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)

    local attrBinder = self.attrBinder
    attrBinder.title.text = i18NStr.act_3anniv_game_tips_044
    attrBinder.attrUpTxt.text = i18NStr.act_3anniv_game_btn_010

    local roleBinder = self.roleBinder
    roleBinder.title.text = i18NStr.act_3anniv_game_tips_010
    roleBinder.unlockTxt.text = i18NStr.act_3anniv_game_tips_013

    local mapBinder = self.mapBinder
    mapBinder.title.text = i18NStr.act_3anniv_game_tips_011

    local diff_names = {
        [1] = i18NStr.act_3anniv_game_tips_017,
        [2] = i18NStr.act_3anniv_game_tips_018,
        [3] = i18NStr.act_3anniv_game_tips_019,
        [4] = i18NStr.act_3anniv_game_tips_020
    }

    for idx,ele in pairs(self.diffEles or {}) do
        ele.name.text = diff_names[idx]
    end
end


return M
