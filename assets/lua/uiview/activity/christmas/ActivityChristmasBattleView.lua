--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2022/12/1 11:20:35
    Comment: 圣诞大富翁游戏
]]
local TimerTable = require "Common/TimerTable"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

local cache_vec2 = Vector2.New(0, 0)
local cache_vec3 = Vector3.New(0, 0, 0)
--x:(3000->-3000)
local map_max_x = 3000
local map_min_x = -3000
--(1460->-1460)
local map_max_y = 1460
local map_min_y = -1460
--预留X:858的适配位置
--mappanel: start(-3889, 0)

--地图参数
--总行数 Y轴
local line_padding_with = 144
local line_padding_height = -73
local line_num = 27
--一行的所有格子 X轴
local node_padding_width = 144
local node_padding_height = 73
local node_num = 27
local Mathf = Mathf
local function clamp_map_pos(src_pos)
    if src_pos.x > map_max_x then
        src_pos.x = map_max_x
        src_pos.y = 0
    elseif src_pos.x < map_min_x then
        src_pos.x = map_min_x
        src_pos.y = 0
    else
        --根据x轴计算Y轴
        if src_pos.x == 0 then
            src_pos.y = Mathf.Clamp(src_pos.y, map_min_y, map_max_y)
        elseif src_pos.x > 0 then
            local offset_x = map_max_x - src_pos.x
            --斜率为0.5
            local limit_y = offset_x * 0.5
            src_pos.y = Mathf.Clamp(src_pos.y, -limit_y, limit_y)
        else
            local offset_x = src_pos.x - map_min_x
            --斜率为0.5
            local limit_y = offset_x * 0.5
            src_pos.y = Mathf.Clamp(src_pos.y, -limit_y, limit_y)
        end
    end
    --在显示下拖动范围
    if src_pos.x < -1000 then
        src_pos.x = -1000
    end
    if src_pos.y > 460 then
        src_pos.y = 460
    end
end

-- local map_config = {
--     [1] = {
--         {1, 1}, {1, 2}, {1, 3}, {1, 4}, {1, 5}, {1, 6}, {2, 6}, {3, 6}, {4, 6}, {4, 5}, {4, 4}, {5, 4}, {6, 4}, {7, 4}, {8, 4}, {8, 3}, {8, 2}, {9, 2}, {10, 2}, {11, 2}, {12, 2}
--     }
-- }
local map_config
local map_id_2_build_idx = {
    [1] = 1,
    [2] = 1,
    [3] = 1,
    [4] = 2,
    [5] = 2,
    [6] = 2,
}

function M:ctor()
    
end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.diceBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.dicePanel)
    self.personBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.person)
    self.personBinder.awardBg:SetActive(false)
    map_config = Configuration.christmas_map_config

    local drag_start_pos
    local map_root_trans = uiElemsBinder.mapRoot.transform
    local map_event_comp = csharp.EventHandlerComp.GetOrAdd(uiElemsBinder.mapRoot)
    map_event_comp.onBeginDrag = function(comp, eventData)
        drag_start_pos = eventData.position
        self.is_draging = true
        self.pre_drag_delta = nil
    end
    local Mathf = Mathf
    map_event_comp.onDrag = function(comp, eventData)
        if self.is_moving or self.is_trigger_event or self.is_show_dice then
            return
        end
        local delta = eventData.delta
        local src_pos = map_root_trans.anchoredPosition
        src_pos.x = src_pos.x + delta.x
        src_pos.y = src_pos.y + delta.y
        clamp_map_pos(src_pos)
        --src_pos.x = Mathf.Clamp(src_pos.x, map_min_x, map_max_x)
        --src_pos.y = Mathf.Clamp(src_pos.y, map_min_y, map_max_y)
        map_root_trans.anchoredPosition = src_pos
        self.pre_drag_delta = delta
    end
    map_event_comp.onEndDrag = function(comp, eventData)
        self.is_draging = false
        self.is_smooth_move = true
        self.move_speed = 1--Mathf.Pow(0.135, Time.unscaledDeltaTime)
        self.smooth_move_t = 0
    end
    map_event_comp.onPointerUp = function(comp, eventData)
    end

    LateUpdateBeat:Add(self.LateUpdateFun, self)
end

function M:OnShow(activity_data)
    if activity_data == nil then
        activity_data = GameModules.ModelMgr:GetModel(EModelType.Activity):GetActivityData(EnumDefine.ActivityType.Xmas)
    end
    self.activity_data = activity_data
    self.timerTable = TimerTable.new()
    local uiElemsBinder = self.uiElemsBinder
    local christmasModel = GameModules.ModelMgr:GetModel(EModelType.ChristmasModel)
    self.christmasModel = christmasModel
    local mainpage_info = christmasModel:GetMainPageInfo()
    if mainpage_info ~= nil then
        self:OnXmasMainPageInfo(mainpage_info)
        self:InitMap(mainpage_info.floor)
    end
    christmasModel:xmasFloorInfo(activity_data.activityId)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfButtonClick(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfButtonClick(self, uiElemsBinder.homeBtn, self.OnClickHome)
    UITools.AddSelfButtonClick(self, uiElemsBinder.infoBtn, self.OnClickInfo)
    UITools.AddSelfButtonClick(self, uiElemsBinder.diceBtn, self.OnClickDice)
    UITools.AddSelfButtonClick(self, uiElemsBinder.awardBtn, self.OnClickAwardBtn)

    Event.AddSelfListener(self, NetEvt.xmasMainPageInfo, self.OnXmasMainPageInfo)
    Event.AddSelfListener(self, NetEvt.xmasFloorInfo, self.OnxmasFloorInfo)
    Event.AddSelfListener(self, NetEvt.xmasRollDice, self.OnxmasRollDice)
    Event.AddSelfListener(self, NetEvt.xmasRandomSpinDetail, self.OnxmasRandomSpinDetail)
    Event.AddSelfListener(self, NetEvt.xmasRandomQADetail, self.OnxmasRandomQADetail)
    Event.AddSelfListener(self, NetEvt.xmasSpecialShopInfo, self.OnxmasSpecialShopInfo)
    Event.AddSelfListener(self, NetEvt.cmd_refresh_currency, self.OnCMDRefreshCurrency)
    Event.AddSelfListener(self, NetEvt.xmasFloorAwardInfo, self.OnxmasFloorAwardInfo)
    Event.AddSelfListener(self, NetEvt.xmasReceiveFloorAward , self.OnxmasReceiveFloorAward)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    LateUpdateBeat:Remove(self.LateUpdateFun, self)
    self.is_draging = nil
    self.is_moving = nil
    self.is_smooth_move = nil
    self.is_trigger_event = nil
    self.is_show_dice = nil
    self.is_pass = nil
    self.pre_floor = nil
    self.map_build_nodes = nil
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    self.init_map_floor = nil
    if self.cur_move_sequence ~= nil then
        self.cur_move_sequence:Kill()
        self.cur_move_sequence = nil
    end
    if self.cur_move_tween ~= nil then
        self.cur_move_tween:Kill()
        self.cur_move_tween = nil
    end
    UIHelper.HideView(UIViewDef.ActivityChristmasPatrol)
    UIHelper.HideView(UIViewDef.ActivityChristmasQA)
    UIHelper.HideView(UIViewDef.ActivityChristmasFloorAward)
    UIHelper.HideView(UIViewDef.ActivityChristmasSpin)
    UIHelper.HideView(UIViewDef.ActivityChristmasResult)
end

--界面销毁
function M:OnDestroy()
end

function M:OnClickClose()
    --刷新下主界面信息
    self.christmasModel:xmasMainPageInfo(self.activity_data.activityId)
    self:Close()
end

function M:OnClickHome()
    self:Close()
    UIHelper.HideView(UIViewDef.ActivityChristmasMain)
end

function M:OnClickInfo()
    UIHelper.ShowView(UIViewDef.ActivityChristmasRule, self.activity_data, EnumDefine.xmasRuleType.Action)
end

function M:OnClickDice()
    --在移动、或者触发事件中
    if self.is_moving or self.is_trigger_event or self.is_show_dice then
        return
    end
    local floor_info = self.floor_info
    if floor_info == nil then
        return
    end
    if floor_info.floor == floor_info.highestFloor and floor_info.step >= #floor_info.stepList then
        CommonHelper.ShowTips(i18NStr.AC_CHRISTMAS_ALL_PASS_TIPS)
        return
    end
    if floor_info.fukaseCoins < floor_info.rollDiceCost then
        CommonHelper.ShowTips(i18NStr.AC_CHRISTMAS_COIN_LIMIT)
        return
    end
    if floor_info.rollDiceLeftTimes <= 0 then
        CommonHelper.ShowTips(i18NStr.AC_CHRISTMAS_LEFTTIMES_LIMIT)
        return
    end
    
    self.christmasModel:xmasRollDice(self.activity_data.activityId)
end

function M:OnClickAwardBtn()
    UIHelper.ShowView(UIViewDef.ActivityChristmasFloorAward, self.activity_data)
end

--[[
    初始化地图
]]
local line_2_nodes
local build_type_2_res = {
    [1] = "christmas22_icon_map_balloon01",
    [2] = "christmas22_icon_map_balloon02",
    [3] = "christmas22_icon_map_gift01",
    [4] = "christmas22_icon_map_gift02",
    [5] = "christmas22_icon_map_machine",
    [6] = "christmas22_icon_map_snowman",
    [7] = "christmas22_icon_map_sofa",
    [8] = "christmas22_icon_map_tree",
}
local xmasFloorEvent = EnumDefine.xmasFloorEvent
local event_to_idx = {
    [xmasFloorEvent.award] = 1,
    [xmasFloorEvent.life] = 6,
    [xmasFloorEvent.move] = 2,
    [xmasFloorEvent.alert] = 3,
    [xmasFloorEvent.shop] = 5,
    [xmasFloorEvent.randomSpin] = 4,
    [xmasFloorEvent.randomQA] = 4,
}
function M:InitMap(floor)
    if self.init_map_floor == floor then
        return
    end
    self.init_map_floor = floor

    local map_cfg_item = map_config[floor].map
    local building = map_config[floor].building
    local building_dic = {}
    for _, build_info in ipairs(building) do
        local dic = building_dic[build_info.x]
        if dic == nil then
            dic = {}
            building_dic[build_info.x] = dic
        end
        dic[build_info.y] = build_info
    end
    self.map_cfg_item = map_cfg_item
    local uiElemsBinder = self.uiElemsBinder
    --转换成行形式
    if line_2_nodes == nil then
        line_2_nodes = {}
        for i = 1, line_num do
            line_2_nodes[i] = {}
        end
    end
    --reset
    for i = 1, line_num do
        local line = line_2_nodes[i]
        for j = 1, node_num do
            line[j] = false
        end
    end
    for _, pos in ipairs(map_cfg_item) do
        local line = line_2_nodes[pos[2]]
        if line == nil then
            logError("line is nil %s", pos[2])
        end
        line[pos[1]] = true
    end
    local map_binders = {}
    self.map_binders = map_binders
    local line_go_dic = {}
    for y = 1, line_num do
        local line = line_2_nodes[y]
        local lineGo = UIHelper.GetChildObj(uiElemsBinder.mapPanel.transform, uiElemsBinder.line1, y)
        line_go_dic[y] = lineGo
        lineGo.transform.anchoredPosition = cache_vec2:Set((y - 1) * line_padding_with, (y - 1) * line_padding_height)
        local node_idx = 0
        local binders = {}
        for x = 1, node_num do
            if line[x] then
                node_idx = node_idx + 1
                local nodeGo = UIHelper.GetChildObj(lineGo.transform, uiElemsBinder.node, node_idx)
                --nodeGo.transform:SetSiblingIndex(node_num - node_idx)
                nodeGo.transform:SetAsFirstSibling()
                nodeGo.transform.anchoredPosition = cache_vec2:Set((x - 1) * node_padding_width, (x - 1) * node_padding_height)
                binders[x] = CommonHelper.GetUIElemBinder(nodeGo)
            end
        end
        UIHelper.HideLeftObj(lineGo.transform, node_idx)
        map_binders[y] = binders
    end

    local build_idx = map_id_2_build_idx[floor]
    for i = 1, 2 do
        local build_list = uiElemsBinder["buid_list_" .. i]
        for _, buildGo in ipairs(build_list) do
            buildGo:SetActive(i == build_idx)
        end
    end

    --建筑
    --[[
    local old_map_build_nodes = self.map_build_nodes
    self.map_build_nodes = {}
    local map_build_nodes = self.map_build_nodes
    for y = 1, line_num do
        local lineGo = UIHelper.GetChildObj(uiElemsBinder.buildPanel.transform, uiElemsBinder.buildLine, y)
        local node_idx = 0
        for x = 1, node_num do
            if building_dic[x] ~= nil then
                local build_info = building_dic[x][y]
                if build_info ~= nil and build_info.type ~= nil then
                    node_idx = node_idx + 1
                    local buildGo = UIHelper.GetChildObj(lineGo.transform, uiElemsBinder.buildNode, node_idx)
                    --nodeGo.transform:SetSiblingIndex(node_num - node_idx)
                    buildGo.transform:SetAsFirstSibling()
                    buildGo.transform.anchoredPosition = cache_vec2:Set((x - 1) * node_padding_width, (x - 1) * node_padding_height)
                    buildGo.transform.anchoredPosition = cache_vec2:Set((x - 1) * node_padding_width, (x - 1) * node_padding_height)
                    local binder = CommonHelper.GetUIElemBinder(buildGo)
                    for idx, eventGo in ipairs(binder.event_list) do
                        eventGo:SetActive(idx == build_info.type)
                    end
                end
            end
        end
        UIHelper.HideLeftObj(lineGo.transform, node_idx)
    end
    if old_map_build_nodes ~= nil and #old_map_build_nodes > 0 then
        for _, buildGo in ipairs(old_map_build_nodes) do
            csharp.GameObject.Destroy(buildGo)
        end
    end
    ]]
    -- for i = 1, line_num do
    --     local lineGo = UIHelper.GetChildObj(uiElemsBinder.mapPanel.transform, uiElemsBinder.line1, i)
    --     lineGo.transform.anchoredPosition = cache_vec2:Set((i - 1) * line_padding_with, (i - 1) * line_padding_height)
    --     for j = 1, node_num do
    --         local nodeGo = UIHelper.GetChildObj(lineGo.transform, uiElemsBinder.node, j)
    --         nodeGo.transform:SetAsFirstSibling()
    --         nodeGo.transform.anchoredPosition = cache_vec2:Set((j - 1) * node_padding_width, (j - 1) * node_padding_height)
    --     end
    -- end
end

function M:InitFloorStepInfo(stepList)
    local map_binders = self.map_binders
    local map_cfg_item = self.map_cfg_item
    
    for _, pos in ipairs(map_cfg_item) do
        local binder = map_binders[pos[2]][pos[1]]
        local step_info = stepList[_]
        local event = step_info.event
        local bg_res_name = "christmas22_icon_map_common"
        for _, go in ipairs(binder.event_list) do
            go:SetActive(false)
        end
        binder.mapEnd:SetActive(false)
        if event == xmasFloorEvent.start then
            bg_res_name = "christmas22_icon_map_common"
        elseif event == xmasFloorEvent.finish then
            bg_res_name = "christmas22_icon_map_end"
            binder.mapEnd:SetActive(true)
        elseif event == xmasFloorEvent.award then
            binder.event_list[1]:SetActive(true)
            local award = step_info.award[1]
            binder.moneyNumTxt.text = "x" .. award.count
            if award.itemId == EnumDefine.ItemID.ChristmasLife then
                --只个体力图标不在专门出
                binder.awardIcon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.ActivityChristmasBattle, "christmas22_guard_icon_love")
            else
                local item_cfg = Configuration.item_config[award.itemId]
                binder.awardIcon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
            end
        elseif event == xmasFloorEvent.life then
            binder.event_list[6]:SetActive(true)
        elseif event == xmasFloorEvent.move then   
            binder.event_list[2]:SetActive(true)
            --binder.walkNumTxt.text = "+" .. step_info.stepAdd
            binder.walkImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.ActivityChristmasBattle, "christmas22_icon_map_walk0" .. step_info.stepAdd)
        elseif event == xmasFloorEvent.alert then 
            bg_res_name = "christmas22_icon_map_event"
            binder.event_list[3]:SetActive(true)
        elseif event == xmasFloorEvent.shop then
            bg_res_name = "christmas22_icon_map_event"
            binder.event_list[5]:SetActive(true)
        elseif event == xmasFloorEvent.randomSpin or event == xmasFloorEvent.randomQA then
            bg_res_name = "christmas22_icon_map_event" 
            binder.event_list[4]:SetActive(true)
        end

        binder.bg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.ActivityChristmasBattle, bg_res_name)
        --已经走过的直接隐藏
        if step_info.done then
            for _, go in ipairs(binder.event_list) do
                go:SetActive(false)
            end
        end
    end
end

function M:GetMapNodeBinder(step)
    local pos = self.map_cfg_item[step]
    local binder = self.map_binders[pos[2]][pos[1]]
    return binder
end

--[[
    地图聚焦到玩家
]]
function M:FocusToPlayer(offset_x, offset_y)
    --local pos = self.map_cfg_item[step]
    --local binder = self.map_binders[pos[2]][pos[1]]
    self.is_smooth_move = nil
    local uiElemsBinder = self.uiElemsBinder
    local pos = uiElemsBinder.person.transform.anchoredPosition
    pos.x = -pos.x
    pos.y = -pos.y
    if offset_x ~= nil then
        pos.x = pos.x + offset_x * node_padding_width
    end
    if offset_y ~= nil then
        pos.y = pos.y + offset_y * node_padding_height
    end
    clamp_map_pos(pos)
    uiElemsBinder.mapRoot.transform.anchoredPosition = pos
end

function M:ShowDiceAnim(dice_num)
    SoundManager.PlayWithPath(EResType.Audios_christmas, "touzi", SoundType.UIBg)
    self.is_show_dice = true
    self.uiElemsBinder.dicePanel:SetActive(true)
    local diceBinder = self.diceBinder
    diceBinder.resultRoot:SetActive(false)
    for _, diceGo in ipairs(diceBinder.dice_list) do
        diceGo:SetActive(false)
    end
    diceBinder.resultNum.text = dice_num
    local anim_name = "Anim_Dice_" .. dice_num
    diceBinder.dice_Anim:Play(anim_name)
    diceBinder.dice_Anim:Update(0)
    self.timerTable:Append(function()
        diceBinder.resultRoot:SetActive(true)
    end, 1, 1, nil, true)

    self.timerTable:Append(function()
        self.is_show_dice = false
        self.uiElemsBinder.dicePanel:SetActive(false)
        self:MoveSteps(dice_num)
    end, 1.5, 1, nil, true)
end

function M:MoveWithSequence(step_num, delay)
    self.is_moving = true
    local uiElemsBinder = self.uiElemsBinder
    local person_trans = uiElemsBinder.person.transform
    person_trans:DOKill()
    if self.cur_move_sequence ~= nil then
        self.cur_move_sequence:Kill()
        self.cur_move_sequence = nil
    end
    
    local start_step = self.cur_step
    --限制最大值
    if (start_step + step_num) > #self.floor_info.stepList then
        step_num = #self.floor_info.stepList - self.cur_step
    end

    local binder = self:GetMapNodeBinder(start_step)
    --需要一个个点跳
    local sequence = csharp.DOTween.Sequence()
    local cur_idx = 1

    local path = {}
    local is_play_walk = false
    local roleSpine = uiElemsBinder.roleSpine
    local move_t = 2.8
    for i = 1, step_num do
        binder = self:GetMapNodeBinder(start_step + i)
        local pos = binder.standPos.position
        path[i] = pos
        local tween = person_trans:DOMove(pos, move_t)
        --roleSpine.AnimationState:SetAnimation(0, "walk", true)
        tween:OnComplete(function()
            if cur_idx < step_num then
                cur_idx = cur_idx + 1
            end
            --roleSpine.AnimationState:SetAnimation(0, "Idle", true)
        end)
        --跳完后间隔0.4s
        if i ~= 1 then
            --tween:SetDelay(1)
        end
        tween:OnStart(function()
            if not is_play_walk then
                is_play_walk = true
                roleSpine.AnimationState:SetAnimation(0, "walk", true)
            end
            --判断朝向
            local src_pos = self.map_cfg_item[start_step + cur_idx - 1]
            local dst_pos = self.map_cfg_item[start_step + cur_idx]
            --只有左右朝向
            if src_pos[1] ~= dst_pos[1] then
                if src_pos[1] > dst_pos[1] then
                    --朝后
                    roleSpine.transform.localScale = cache_vec3:Set(-0.2, 0.2, 0.2)
                else
                    roleSpine.transform.localScale = cache_vec3:Set(0.2, 0.2, 0.2)
                end
            end

            --roleSpine.AnimationState:SetAnimation(0, "walk", true)
        end)
        sequence:Append(tween)
        --sequence:SetDelay(0.4)
    end

    local function on_move_end()
        self.is_moving = false
        --play idle
        --roleSpine.AnimationState:SetAnimation(0, "Idle", true)
        roleSpine.timeScale = 1
        local to_floor = self.cur_step + step_num
        self.cur_step = to_floor
        self.floor_info.step = to_floor
        self.cur_move_sequence = nil
        self.cur_move_tween = nil
        self:ShowCurStepInfo()
    end

    --tween:SetUpdate(DG.Tweening.UpdateType.Normal, true)
    --tween:OnWaypointChange()
    sequence:AppendCallback(function()
        roleSpine.AnimationState:SetAnimation(0, "Idle", true)
        roleSpine.AnimationState:Update(0)
    end)
    local path_end_t = move_t * step_num
    if delay ~= nil then
        sequence:SetDelay(delay)
        path_end_t = path_end_t + delay
    else
        roleSpine.AnimationState:SetAnimation(0, "walk", true)
        roleSpine.timeScale = 1
        is_play_walk = true
    end
    self.timerTable:Append(function()
        on_move_end()
    end, path_end_t + 0.5, 1, nil, true)
    
    sequence:PlayForward()
    self.cur_move_sequence = sequence
end

local move_Epsilon = 1
--Mathf.Epsilon
function M:LateUpdateFun()
    if self.is_moving then
        self.is_smooth_move = nil
        self:FocusToPlayer()
    else
        if not self.is_draging and self.is_smooth_move and self.pre_drag_delta ~= nil then
            --local speed = Mathf.Pow(self.move_speed, Time.unscaledDeltaTime)
            -- local smooth_move_t = self.smooth_move_t + Time.unscaledDeltaTime * 1.5
            -- if smooth_move_t > 1 then
            --     smooth_move_t = 1
            -- end
            -- self.smooth_move_t = smooth_move_t
            -- local change_rate = Mathf.Sqrt((1 - Mathf.Pow(smooth_move_t, 4)))
            -- --log("change_rate %s, %s", smooth_move_t, change_rate)
            -- local speed = change_rate
            local change_rate = Mathf.Pow(0.135, Time.unscaledDeltaTime)
            local speed = self.move_speed * change_rate
            speed = speed / 1.8
            self.move_speed = speed
            local delta = self.pre_drag_delta
            local offset_x = delta.x * speed
            if math.abs(offset_x) <= move_Epsilon then
                offset_x = 0
                delta.x = 0
            end
            -- if math.abs(offset_x) > math.abs(delta.x) then
            --     delta.x = 0
            -- else
            --     delta.x = delta.x - offset_x
            --     if math.abs(delta.x) <= move_Epsilon then
            --         delta.x = 0
            --     end
            -- end
            local offset_y = delta.y * speed
            if math.abs(offset_y) <= move_Epsilon then
                offset_y = 0
                delta.y = 0
            end
            -- if math.abs(offset_y) > math.abs(delta.y) then
            --     delta.y = 0
            -- else
            --     delta.y = delta.y - offset_y
            --     if math.abs(delta.y) <= move_Epsilon then
            --         delta.y = 0
            --     end
            -- end
            -- if delta.x == 0 and delta.y == 0 then
            --     self.is_smooth_move = false
            -- end
            if offset_x == 0 and offset_y == 0 then
                self.is_smooth_move = false
            end
            local map_root_trans = self.uiElemsBinder.mapRoot.transform
            local src_pos = map_root_trans.anchoredPosition
            --log("christmas move %s,%s", offset_x, offset_y)
            src_pos.x = src_pos.x + offset_x
            src_pos.y = src_pos.y + offset_y
            clamp_map_pos(src_pos)
            map_root_trans.anchoredPosition = src_pos
        end
    end
end

function M:MoveSteps(step_num, delay)
    -- if true then
    --     self:MoveWithSequence(step_num, delay)
    --     return
    -- end
    self.is_moving = true
    local uiElemsBinder = self.uiElemsBinder
    local person_trans = uiElemsBinder.person.transform
    person_trans:DOKill()
    if self.cur_move_tween ~= nil then
        self.cur_move_tween:Kill()
        self.cur_move_tween = nil
    end
    self:FocusToPlayer()
    local start_step = self.cur_step
    --限制最大值
    if (start_step + step_num) > #self.floor_info.stepList then
        step_num = #self.floor_info.stepList - self.cur_step
    end

    local binder = self:GetMapNodeBinder(start_step)
    --需要一个个点跳
    --local sequence = csharp.DOTween.Sequence()
    local cur_idx = 1

    local path = {}
    local local_path = {}
    local is_play_walk = false
    local roleSpine = uiElemsBinder.roleSpine
    local src_local_position = person_trans.localPosition
    for i = 1, step_num do
        binder = self:GetMapNodeBinder(start_step + i)
        local pos = binder.standPos.position
        path[i] = pos
        person_trans.position = pos
        local_path[i] = person_trans.localPosition
        --[[
        local tween = person_trans:DOMove(pos, 0.46)
        --roleSpine.AnimationState:SetAnimation(0, "walk", true)
        tween:OnComplete(function()
            if cur_idx < step_num then
                cur_idx = cur_idx + 1
            end
            --roleSpine.AnimationState:SetAnimation(0, "Idle", true)
        end)
        --跳完后间隔0.4s
        if i ~= 1 then
            --tween:SetDelay(1)
        end
        tween:OnStart(function()
            if not is_play_walk then
                is_play_walk = true
                roleSpine.AnimationState:SetAnimation(0, "walk", true)
            end
            --判断朝向
            local src_pos = self.map_cfg_item[start_step + cur_idx - 1]
            local dst_pos = self.map_cfg_item[start_step + cur_idx]
            --只有左右朝向
            if src_pos[1] ~= dst_pos[1] then
                if src_pos[1] > dst_pos[1] then
                    --朝后
                    roleSpine.transform.localScale = cache_vec3:Set(-0.2, 0.2, 0.2)
                else
                    roleSpine.transform.localScale = cache_vec3:Set(0.2, 0.2, 0.2)
                end
            end

            --roleSpine.AnimationState:SetAnimation(0, "walk", true)
        end)
        sequence:Append(tween)
        --sequence:SetDelay(0.4)
        ]]
    end
    person_trans.localPosition = src_local_position

    local function adjust_move_dir()
        --判断朝向
        local src_pos = self.map_cfg_item[start_step + cur_idx - 1]
        local dst_pos = self.map_cfg_item[start_step + cur_idx]
        --只有左右朝向
        if src_pos[1] ~= dst_pos[1] then
            if src_pos[1] > dst_pos[1] then
                --朝后
                roleSpine.transform.localScale = cache_vec3:Set(-0.2, 0.2, 0.2)
            else
                roleSpine.transform.localScale = cache_vec3:Set(0.2, 0.2, 0.2)
            end
        else
            if src_pos[2] ~= dst_pos[2] then
                if src_pos[2] > dst_pos[2] then
                    roleSpine.transform.localScale = cache_vec3:Set(-0.2, 0.2, 0.2)
                else
                    --朝后
                    roleSpine.transform.localScale = cache_vec3:Set(0.2, 0.2, 0.2)
                end
            end
        end
    end
    local function on_move_end()
        self.is_moving = false
        --play idle
        --roleSpine.AnimationState:SetAnimation(0, "Idle", true)
        roleSpine.timeScale = 1
        local to_floor = self.cur_step + step_num
        self.cur_step = to_floor
        self.floor_info.step = to_floor
        self.cur_move_sequence = nil
        self.cur_move_tween = nil
        self:ShowCurStepInfo()
        self:FocusToPlayer()
        if self.update_move_timer ~= nil then
            self.update_move_timer:Stop()
            self.update_move_timer = nil
        end
    end

    local per_point_move_t = 1
    local path_count = #path
    local path_move_t = per_point_move_t * path_count
    local walk_anim_spped = 1.5
    local idle_anim_speed = 1
    
    --csharp.PathType.CatmullRom Linear
    --local tween = person_trans:DOPath(path, path_move_t, csharp.PathType.Linear, csharp.PathMode.TopDown2D)
    local tween = person_trans:DOLocalPath(local_path, path_move_t, csharp.PathType.Linear, csharp.PathMode.TopDown2D)
    tween:OnStart(function()
        if not is_play_walk then
            is_play_walk = true
            roleSpine.AnimationState:SetAnimation(0, "walk", true)
            roleSpine.timeScale = walk_anim_spped
        end
        adjust_move_dir()
        self.timerTable:Append(function()
            if cur_idx < step_num then
                cur_idx = cur_idx + 1
            end
            adjust_move_dir()
        end, per_point_move_t, path_count, nil, true)
    end)
    tween:SetEase(csharp.Ease.Linear)
    --tween:SetUpdate(DG.Tweening.UpdateType.Normal, true)
    self.cur_move_tween = tween
    --tween:OnWaypointChange()
    tween:OnComplete(function()
        roleSpine.AnimationState:SetAnimation(0, "Idle", true)
        roleSpine.timeScale = idle_anim_speed
        roleSpine.AnimationState:Update(0)
    end)
    local path_end_t = path_move_t
    if delay ~= nil then
        tween:SetDelay(delay)
        path_end_t = path_end_t + delay
    else
        roleSpine.AnimationState:SetAnimation(0, "walk", true)
        roleSpine.timeScale = walk_anim_spped
        adjust_move_dir()
        is_play_walk = true
    end
    self.timerTable:Append(function()
        on_move_end()
    end, path_end_t + 0.5, 1, nil, true)
    
    --sequence:PlayForward()
    --self.cur_move_sequence = sequence
end

local xmasFloorEvent = EnumDefine.xmasFloorEvent
local event_to_content = {
    [xmasFloorEvent.award] = {
        "ACT_XMAS_BATTLE_CONTENT_3",
        "ACT_XMAS_BATTLE_CONTENT_4",
    },
    [xmasFloorEvent.life] = {
        "ACT_XMAS_BATTLE_CONTENT_3",
        "ACT_XMAS_BATTLE_CONTENT_4",
    },
    [xmasFloorEvent.move] = {
        "ACT_XMAS_BATTLE_CONTENT_5"
    },
    [xmasFloorEvent.alert] = {
        "ACT_XMAS_BATTLE_CONTENT_6",
        "ACT_XMAS_BATTLE_CONTENT_7"
    },
    [xmasFloorEvent.shop] = {
        "ACT_XMAS_BATTLE_CONTENT_10"
    },
    [xmasFloorEvent.randomSpin] = {
        "ACT_XMAS_BATTLE_CONTENT_11"
    },
    [xmasFloorEvent.randomQA] = {
        "ACT_XMAS_BATTLE_CONTENT_8",
        "ACT_XMAS_BATTLE_CONTENT_9"
    }, 
}

function M:ShowEventDialog(event, idx)
    local msg_list = event_to_content[event]
    if #msg_list > 0 then
        if idx == nil then
            idx = math.random(1, #msg_list)
        end
        self.uiElemsBinder.msgTxt.text = i18NStr[msg_list[idx]]
    end
end

function M:ShowCurStepInfo()
    local step_info = self.floor_info.stepList[self.floor_info.step]
    self.is_trigger_event = false
    if not step_info.done then
        --触发事件
        --is_trigger_event:在触发事件中
        local event = step_info.event
        local idx = event_to_idx[event]
        if idx ~= nil then
            local binder = self:GetMapNodeBinder(self.cur_step)
            binder.event_list[idx]:SetActive(false)
        end
        if event == xmasFloorEvent.award then
            --step_info.award[1].count
            --直接头顶飘字
            self:ShowReceiveAward(step_info.award[1])
            self:OnCurEnd()
            self:ShowEventDialog(event)
            self:OnGetAward(step_info.award)
        elseif event == xmasFloorEvent.life then
            --step_info.award[1].count
            --直接头顶飘字
            self:ShowReceiveAward(step_info.award[1])
            self:OnCurEnd()
            self:ShowEventDialog(event)
            self:OnGetAward(step_info.award)
        elseif event == xmasFloorEvent.move then   
            --step_info.stepAdd
            self.is_trigger_event = true
            self.cur_step = self.floor_info.step
            local move_to_step = self.cur_step + step_info.stepAdd
            if move_to_step >= #self.floor_info.stepList then
                self.is_pass = true
            end
            self:MoveSteps(step_info.stepAdd, 1)
            self:ShowEventDialog(event)
        elseif event == xmasFloorEvent.alert then  
            self.is_trigger_event = true
            --弹出巡逻挑战框
            UIHelper.ShowView(UIViewDef.ActivityChristmasPatrol, self.activity_data, step_info, function(is_award)
                if is_award then
                    --获得奖励
                    --扣掉一个心
                    local floor_info = self.christmasModel:GetFloorInfo()
                    floor_info.life = floor_info.life - step_info.needLife
                    self.uiElemsBinder.heartNum.text = floor_info.life
                    self:OnGetAward(step_info.award)
                end
                self.is_trigger_event = false
                self:OnCurEnd()
                if is_award then
                    self:ShowEventDialog(event, 1)
                else
                    self:ShowEventDialog(event, 2)
                end
            end)
        elseif event == xmasFloorEvent.shop then  
            self.is_trigger_event = true
            self.christmasModel:xmasSpecialShopInfo(self.activity_data.activityId)
            self:ShowEventDialog(event)
        elseif event == xmasFloorEvent.randomSpin then
            --转盘
            self.is_trigger_event = true
            self.christmasModel:xmasRandomSpinDetail(self.activity_data.activityId)
            self:ShowEventDialog(event)
        elseif event == xmasFloorEvent.randomQA then
            --问答
            self.is_trigger_event = true
            self.christmasModel:xmasRandomQADetail(self.activity_data.activityId)
        elseif event == xmasFloorEvent.finish then
            self:OnCurEnd()
        end
        if event ~= xmasFloorEvent.finish and event ~= xmasFloorEvent.start then
            SoundManager.PlayWithPath(EResType.Audios_christmas, "get", SoundType.UIBg)
        end
    end
end

--[[
    当前事件处理结束
]]
function M:OnCurEnd()
    local step_info = self.floor_info.stepList[self.floor_info.step]
    step_info.done = true
    --完成后隐藏格子事件
    local binder = self:GetMapNodeBinder(self.floor_info.step)
    for _, eventGo in ipairs(binder.event_list) do
        eventGo:SetActive(false)
    end
    if self.is_pass then
        if self.roll_dice.award ~= nil then
            --展示获得奖励
            --CommonHelper.ShowReward(self.roll_dice.award)
            --结算界面
            UIHelper.ShowView(UIViewDef.ActivityChristmasResult, self.floor_info, self.roll_dice.award, function()
                --点击后再刷新
                self.christmasModel:xmasFloorInfo(self.activity_data.activityId)
            end)
        end
        self.is_pass = false
        --刷新主界面红点
        self.christmasModel:xmasMainPageInfo(self.activity_data.activityId)
        --判断是否通关触发剧情
        --self:TriggerStory()
        --通关楼层提示
        self.uiElemsBinder.msgTxt.text = i18NStr.ACT_XMAS_BATTLE_CONTENT_12
    end
end

function M:TriggerStory()
    if self.floor_info.floor == self.floor_info.highestFloor and self.floor_info.step >= #self.floor_info.stepList then
        --通关所有楼层,触发剧情
        for _, id in ipairs(self.floor_info.unTriggerStories) do
            if id == 2 then
                UIHelper.ShowView(UIViewDef.ActivityChristmasLetter, self.activity_data)
                break
            end
        end
    end
end

function M:ShowReceiveAward(award)
    local personBinder = self.personBinder
    personBinder.awardBg:SetActive(true)
    local item_cfg = Configuration.item_config[award.itemId]
    self.personBinder.icon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
    personBinder.itemName.text = string.format("%sx%s", i18NStr["item_name_" .. award.itemId], award.count)
    self.personBinder.icon:SetNativeSize()
    self.timerTable:Append(function()
        personBinder.awardBg:SetActive(false)
    end, 2, 1, nil, true)
end

function M:OnGetAward(awards)
    --刷新下体力， 客户端自己维护的体力值
    if awards ~= nil then
        for _, award in ipairs(awards) do
            if award.itemId == EnumDefine.ItemID.ChristmasLife then
                local floor_info = self.christmasModel:GetFloorInfo()
                floor_info.life = floor_info.life + award.count
                self.uiElemsBinder.heartNum.text = floor_info.life
            end
        end
    end
end

function M:OnXmasMainPageInfo(data, req_data)
    -- local uiElemsBinder = self.uiElemsBinder
    -- uiElemsBinder.awardReddot:SetActive(data.floorRedPoint)
    -- uiElemsBinder.coinNumTxt.text = data.fukaseCoins
    -- uiElemsBinder.floorNumTxt.text = data.floor
    -- uiElemsBinder.leftNumTxt.text = string.format(i18NStr.AC_CHRISTMAS_LEFTTIMES, data.diceLeftTimes, data.diceLeftTimes)
    -- uiElemsBinder.costCoinNum.text = data.rollDiceCost
end

function M:OnxmasFloorInfo(data, req_data)
    local uiElemsBinder = self.uiElemsBinder
    self.floor_info = data
    self:InitMap(data.floor)
    self:InitFloorStepInfo(data.stepList)
    local binder = self:GetMapNodeBinder(data.step)
    self.uiElemsBinder.person.transform.position = binder.standPos.position
    uiElemsBinder.awardReddot:SetActive(data.floorAwardRedPoint)
    uiElemsBinder.coinNumTxt.text = data.fukaseCoins
    uiElemsBinder.floorNumTxt.text = data.floor
    uiElemsBinder.leftNumTxt.text = string.format(i18NStr.AC_CHRISTMAS_LEFTTIMES, data.rollDiceLeftTimes, data.rollDiceTotalTimes)
    uiElemsBinder.costCoinNum.text = data.rollDiceCost
    uiElemsBinder.heartNum.text = data.life
    self.cur_step = data.step
    self:TriggerStory()

    if self.pre_floor == nil then
        --首次进入，查看之前的事件是否已经执行
        if not data.stepList[data.step].done then
            self:ShowCurStepInfo()
        end
        --第一次进入
        if self.floor_info.floor == self.floor_info.highestFloor and self.floor_info.step >= #self.floor_info.stepList then
            --通关
            uiElemsBinder.msgTxt.text = i18NStr.ACT_XMAS_BATTLE_CONTENT_2
        else
            uiElemsBinder.msgTxt.text = i18NStr.ACT_XMAS_BATTLE_CONTENT_1
        end
        if data.step == 1 then
            self:FocusToPlayer(-2, -2)
        else
            self:FocusToPlayer()
        end
    else
        if self.pre_floor ~= self.floor_info.floor then
            --进入新的楼层
            self:FocusToPlayer(-2, -2)
        end
    end
    self.pre_floor = self.floor_info.floor
    local floor_info = self.floor_info
    if floor_info.floor == floor_info.highestFloor and floor_info.step >= #floor_info.stepList then
        uiElemsBinder.diceBtn.gameObject:SetActive(false)
        uiElemsBinder.costBg:SetActive(false)
        return
    end
end

function M:OnxmasRollDice(data, req_data)
    local floor_info = self.christmasModel:GetFloorInfo()
    floor_info.rollDiceLeftTimes = data.leftTimes
    --floor_info.fukaseCoins = floor_info.fukaseCoins - floor_info.rollDiceCost
    self.uiElemsBinder.coinNumTxt.text = floor_info.fukaseCoins
    self.cur_step = floor_info.step
    self.roll_dice = data
    local move_to_step = self.floor_info.step + data.dicePoints
    if move_to_step >= #self.floor_info.stepList then
        self.is_pass = true
    end
    self:ShowDiceAnim(data.dicePoints)
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.leftNumTxt.text = string.format(i18NStr.AC_CHRISTMAS_LEFTTIMES, floor_info.rollDiceLeftTimes, floor_info.rollDiceTotalTimes)
    --self:MoveSteps(data.dicePoints)
    if data.award ~= nil and #data.award > 0 then
        --新的楼层解锁,主界面的贩卖机入口和活动入口都需要红点
        self.christmasModel:SetShopUnlockReddot(floor_info.floor, true)
    end
end

--[[
    0 require commontars::Category category; // 物品类别
    1 require int                  itemId;   // 物品id
    2 require int                  count;    // 物品数量
]]
function M:OnxmasRandomSpinDetail(data, req_data)
    --data:data
    local step_info = self.floor_info.stepList[self.floor_info.step]
    UIHelper.ShowView(UIViewDef.ActivityChristmasSpin, self.activity_data, data, step_info, function(award)
        self.is_trigger_event = false
        self:OnCurEnd()
        if award ~= nil then
            --更新体力
            local floor_info = self.christmasModel:GetFloorInfo()
            floor_info.life = floor_info.life - step_info.needLife
            self.uiElemsBinder.heartNum.text = floor_info.life
            self:OnGetAward({award})
        end
    end)
end

--[[
    0 require int           question; // 问答-题目编号 从 1开始
    1 require vector<Award> award;    // 答对题目的奖励
]]
function M:OnxmasRandomQADetail(data, req_data)
    local step_info = self.floor_info.stepList[self.floor_info.step]
    UIHelper.ShowView(UIViewDef.ActivityChristmasQA, self.activity_data, data, step_info, function(award)
        self.is_trigger_event = false
        --award在人物头顶显示获得奖励
        local res_name = "christmas22_guard_wrong"
        local sound_name = "cuowu"
        if award ~= nil then
            res_name = "christmas22_guard_correct"
            sound_name = "zhengque"
            self:ShowReceiveAward(award[1])
            self:ShowEventDialog(xmasFloorEvent.randomQA, 1)
            self:OnGetAward(award)
        else
            self:ShowEventDialog(xmasFloorEvent.randomQA, 2)
        end
        SoundManager.PlayWithPath(EResType.Audios_christmas, sound_name, SoundType.RoleAct)
        self:OnCurEnd()
        self.uiElemsBinder.anserResultNode:SetActive(true)
        self.uiElemsBinder.anserResult.sprite = LocalizationUtil.GetLanSprite(res_name, EnumDefine.AtlasName.ActivityChristmasBattle, self.uiResLoaderCmptCache)
        self.timerTable:Append(function()
            self.uiElemsBinder.anserResultNode:SetActive(false)
        end, 1, 1, nil, true)
    end)
end

function M:OnxmasSpecialShopInfo(data, req_data)
    local step_info = self.floor_info.stepList[self.floor_info.step]
    UIHelper.ShowView(UIViewDef.ActivityChristmasPopupShop, self.activity_data, data, function(award)
        self.is_trigger_event = false
        self:OnCurEnd()
        if award ~= nil then
            self:OnGetAward({award})
        end
    end)
end

function M:OnCMDRefreshCurrency()
    if self.floor_info == nil then
        return
    end
    local num = GameModules.ModelMgr:GetModel(EModelType.Bagpack):GetItemNumDir(EnumDefine.ItemID.FukaseCoin)
    if num ~= nil then
        self.floor_info.fukaseCoins = num
    end
    self.uiElemsBinder.coinNumTxt.text = self.floor_info.fukaseCoins
end

--[[
    楼层奖励红点
]]
function M:OnxmasFloorAwardInfo(data, req_data)
    if self.floor_info ~= nil then
        local has_receive_award = false
        --local award
        for _, info in ipairs(data) do
            if info.status == EnumDefine.TaskStatus.Finish then
                has_receive_award = true
                --award = info.award
                break
            end
        end
        -- if award ~= nil then
        --     self:OnGetAward(award)
        -- end
        self.floor_info.floorAwardRedPoint = has_receive_award
        self.uiElemsBinder.awardReddot:SetActive(self.floor_info.floorAwardRedPoint)
    end
end

function M:OnxmasReceiveFloorAward(data, req_data)
    local award_info = self.christmasModel:GetFloorAwardInfo()
    for _, info in ipairs(award_info) do
        if info.floor == req_data.floor then
            self:OnGetAward(info.award)
            break
        end
    end
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.nameTxt.text = i18NStr.ACT_XMAS_STORY_NAME_1
    LocalizationUtil.UpdateUILanguage(uiElemsBinder, self.uiResLoaderCmptCache)
end

return M
