--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2023/6/5 10:26:33
    Comment: 
]]
local TimerTable           = require "Common/TimerTable"
local UIViewBase           = require "Modules/UIView/UIViewBase"
local AchievementItem      = require "UIView/Achievement/AchievementItem"
local GridItem             = require "UIView/Achievement/GridItem"
local json                 = require "cjson"
local MultiToggleComp      = require "UIView.Common.MultiToggleComp"
local UIToggleComp         = require "UIView.Common.UIToggleComp"
local M                    = class(UIViewBase)
local cache_vec3           = Vector3.New(0, 0, 0)
local cache_vec2           = Vector2.New(0, 0)
local RectTransformUtility = UnityEngine.RectTransformUtility
local tab_clolors = {
    [1] = Color.New(1, 1, 1),
    [2] = Color.New(28 / 255, 110 / 255, 157 / 255),
}

local max_x_point = 40
local max_y_point = 40

function M:ctor()
end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.achievementModel     = GameModules.ModelMgr:GetModel(EModelType.AchievementModel)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.my_user_id           = GameModules.ModelMgr:GetModel(EModelType.Login):GetUserID()
    self.plan_tabs            = MultiToggleComp.new(uiElemsBinder.tabs, 1, tab_clolors, nil, self)
    self.plan_tabs:DisableEditor(true)
    self.ctrl_ele    = CommonHelper.GetUIElemBinder(uiElemsBinder.ctrlItem)
    self.canvas_list = {} --放进canvas的成就
    self.holder_list = {
        [1] = {},
        [2] = {},
        [3] = {}
    } --待定的list,分3个
    self.cur_ctrl_item    = nil -- 当前操作的item
    self.holder_container = {} --集合
    self.editor_container = nil
    self.uiCamera         = nil --ui相机
    self.cur_plan_idx     = 1
    self.bef_canvas_cfg   = nil
    self.canvas_polygon   = nil
    self.is_enable_rect   = true
    self.rect_comp        = nil
    self.is_change        = false
    self.is_over_lap_some = false
    self.fall_down_mask   = nil
    self.timerTable       = nil
    self.is_adsorption    = true
    self.adsorptionToggle = nil
end

function M:OnShow(plan_idx)
    local uiElemsBinder   = self.uiElemsBinder
    self.uiCamera         = GameModules.UIMgr:GetCamera()
    self.rect_comp        = uiElemsBinder.holderRect
    self.canvas_polygon   = uiElemsBinder.canvasPolygon
    self.canvas_container = uiElemsBinder.canvasRtf
    self.holder_container = uiElemsBinder.holderList
    self.fall_down_mask   = uiElemsBinder.fallDownMask
    self.timerTable       = TimerTable.new()
    self.cur_plan_idx     = (plan_idx == nil or plan_idx == 0) and 1 or plan_idx
    self.plan_tabs:SetSelect(self.cur_plan_idx)
    self:GenGrids()
    local catch_data = self.achievementModel:GetAchSaveData()
    if catch_data then
        self:OnAchieveBadgeInfo()
    else
        self.achievementModel:achieveBadgeInfo()
    end
end

function M:GenGrids()
    self.grids = {}
    local spacex = 31.98
    local spacey = 18.4
    local offset = false
    local startX = -642
    local startY = 365
    for x = 0, max_x_point do
        offset = not offset
        for y = 0,max_y_point do
            local be_origin = false
            if offset then
                if y % 2 == 0 then
                    be_origin = true
                end
            else
                if y % 2 ~= 0 then
                    be_origin = true
                end
            end
            local lpos = Vector3.New(startX + x * spacex ,startY - y * spacey,0)
            local world_pos = self.canvas_container:TransformPoint(lpos)
            local grid = GridItem.new(x,y,world_pos.x,world_pos.y,be_origin,self)
            if self.grids[x] == nil  then
                self.grids[x] = {}
            end
            self.grids[x][y] = grid
        end
    end
end

function M:GetNearGrid(ins)
    local min_dis = 100
    local word_pos = ins:GetWorldPos()
    local aim_grid = nil
    for x = 0, max_x_point do
        for y = 0,max_y_point do
            local grid = self.grids[x][y]
            local grid_pos = grid:GetWorldPos()
            local dis = Vector3.Distance(word_pos, grid_pos)
            if min_dis >= dis and self:GetCanFallAround(ins,grid) then
                min_dis = dis
                aim_grid = grid
            end
        end
    end

    if aim_grid then
        word_pos = aim_grid:GetWorldPos()
        self.fall_down_mask.transform.position = word_pos
        return word_pos
    end
    return word_pos
end

--是否可以降落这个徽章
function M:GetCanFallAround(ins,grid)
    local level = ins:GetLevel()
    local need_check_cord = grid:GetCheckPointList(level)
    local can_fall = true
    for k,point in pairs(need_check_cord or {}) do
        if point.x > max_x_point or point.x < 0 then
            can_fall = false
            break
        elseif point.y < 0 or point.y > max_y_point then
            can_fall = false
            break
        else
            local aim_grid = self.grids[point.x][point.y]
            if aim_grid then
                if aim_grid:GetOcp() or aim_grid:GetIsInCanvas() == false then
                    can_fall = false
                    break
                end
            end
        end
    end
    return can_fall
end

function M:GetPoint()

    return self.uiElemsBinder.point
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.closeBtn,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.homeBtn,self.OnClickHome)
    UITools.AddSelfClickHandle(self,uiElemsBinder.saveBtn,self.OnClickSave)
    UITools.AddSelfButtonClick(self,uiElemsBinder.useBtn,self.OnClickUse)
    UITools.AddSelfClickHandle(self,uiElemsBinder.resetBtn,self.OnClickReset)
    UITools.AddSelfClickHandle(self,uiElemsBinder.selectBtn,self.OnClickSelect)
    --吸附 toggle 
   self.adsorptionToggle = UIToggleComp.new(uiElemsBinder.adsorptionToggle, true, nil, function(is_select,idx)
        self.is_adsorption = is_select
        self.achievementModel:achieveBadgeUpdateAuto(is_select and 1 or 2)
    end,self)


    uiElemsBinder.ignoreMask.onPointEvent = function()
        self:OnDoneCtrlItem()
    end

    --按钮s
    for idx,go  in pairs(uiElemsBinder.btns) do
        UITools.AddSelfClickHandle(self,go,self.OnClickPlan,idx)
    end

    --操作
    UITools.AddSelfClickHandle(self,self.ctrl_ele.delete,self.OnClickCtrlDelete)
    UITools.AddSelfClickHandle(self,self.ctrl_ele.ok,self.OnClickCtrlOk)
    Event.AddSelfListener(self, InternalEvt.achieveBadgeInfo, self.OnAchieveBadgeInfo)
    Event.AddSelfListener(self, InternalEvt.achieveSaveBadgeInfo, self.OnAchieveSaveBadgeInfo)
    Event.AddSelfListener(self,InternalEvt.achieveBadgeUpdateAuto,self.OnAchieveBadgeUpdateAuto)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:GetCanvasContainer()
    return self.canvas_container
end

function M:GetHolderContainer(plan_idx)
    return self.holder_container[plan_idx]
end

function M:GetCurHolderList()

    return self.holder_list[self.cur_plan_idx]
end

function M:GetHolderList(idx)

    return self.holder_list[idx]
end

function M:TryEnterCanvas(pos,item_ins)
    local is_enter = self:CheckInCanvas(item_ins)
    if is_enter then
        if self:CheckIsInCanvas(item_ins) == false then
            self:RemoveFromHolder(item_ins)
            table.insert(self.canvas_list ,item_ins)
        end
    end
    self:CheckIsOverlab()
    return is_enter
end

function M:CheckInCanvas(item_ins)
    local is_in = true
    local points = item_ins:GetPoints()
    for i = 0,points.Length - 1 do
        local point = points[i]
        local world_pos = item_ins:ToWorldPos(point)
        if not self.canvas_polygon:OverlapPoint(world_pos) then
            is_in = false
            break
        end
    end
    return is_in
end

function M:CheckCenterInCanvas(item_ins)
    local is_in = true
    local world_pos = item_ins:GetWorldPos()
    if not self.canvas_polygon:OverlapPoint(world_pos) then
        is_in = false
    end
    return is_in
end

function M:CheckIsInCanvas(item)
    for k,v in pairs(self.canvas_list or {}) do
        if v:GetId() == item:GetId() then
            return true
        end
    end
    return false
end

function M:GetCanvasContainerChildCount()
    return self.canvas_container.childCount
end

function M:RemoveFromCanvas(ins)
    for idx,v in pairs(self.canvas_list or {}) do
        if v:GetId() == ins:GetId() then
            table.remove(self.canvas_list,idx)
            break
        end
    end
    self:CheckIsOverlab()
end

function M:RemoveFromHolder(ins)

    local holder_list = self:GetHolderList(ins:GetPlanIdx())
    for idx,v in pairs(holder_list or {}) do
        if v:GetId() == ins:GetId() then
            table.remove(holder_list,idx)
            break
        end
    end
    self:TryChangeAnim()
end

function M:AddToHolder(ins,dont_check)

    local  idx = ins:GetPlanIdx()
    local holder_list = self:GetHolderList(ins:GetPlanIdx())
    table.insert(holder_list,ins)
    if dont_check == nil then
        self:CheckIsOverlab()
    end
    self:TryChangeAnim()
end

function M:GetIsAdsorption()
    return self.is_adsorption
end

--延遲检测是否有两两重叠
function M:DelayCheckIsOverlab(t)
    t = t or 0.1
    self.timerTable:Append(function ()
        self:CheckIsOverlab()
    end,t,1)
end

--检测是否有两两重叠
function M:CheckIsOverlab()

    local is_lag = false
    --先清空ocp 数据
    for _,item in pairs(self.canvas_list) do
        item:CleanOverlapsState()
    end

    if #self.canvas_list > 1 then
        for _,item in pairs(self.canvas_list ) do
            for _,check in pairs(self.canvas_list) do
                if item:GetId() ~= check:GetId() then
                    local points = check:GetPoints()
                    local is_overlaps = false
                    for i = 0,points.Length - 1 do
                        local pos = points[i]
                        local world_pos = check:ToWorldPos(pos)
    
                        if item:CheckOverlaps(world_pos) then
                            is_overlaps = true
                            is_lag = true
                            item:SetOverlapsDisplay(true)
                            check:SetOverlapsDisplay(true)
                            break
                        end
                    end
    
                    if is_overlaps == false then
                        if item:GetIsOverlapsOther() == false then
                            item:SetOverlapsDisplay(false)
                        end
                        if check:GetIsOverlapsOther() == false then
                            check:SetOverlapsDisplay(false)
                        end
                    end
                end
            end
        end
    else
      local item = self.canvas_list[1]
      if item then
         item:SetOverlapsDisplay(false)
      end
    end
    self.is_over_lap_some = is_lag
    return is_lag
end

function M:CheckIsOverlabWithMe(check)
    
    local gloab_overlaps = false
    for k,item in pairs(self.canvas_list or {}) do
        local points = check:GetPoints()
        local is_overlaps = false
        if item:GetId() ~= check:GetId() then
            for i = 0,points.Length - 1 do
                local pos = points[i]
                local world_pos = check:ToWorldPos(pos)
                if item:CheckOverlaps(world_pos) then
                    is_overlaps = true
                    gloab_overlaps = true
                else
                    if item:GetIsOverlapsOther() == false then
                        item:SetDragDisable(false)
                    end
                end
            end
            if is_overlaps then
                if item:GetIsOverlapsOther() == false then
                    item:SetDragDisable(true)
                end
            else
                if item:GetIsOverlapsOther() == false then
                    item:SetDragDisable(false)
                end 
            end
        end
    end
    return gloab_overlaps
end

function M:GetSaveConfigs()
    local save_cfg = {}
    for _,item in pairs(self.canvas_list or {}) do
        local cfg = item:GetConfig()
        table.insert(save_cfg,cfg)
    end
    return save_cfg 
end

function M:GenAchievementFromCfg(cfgs)
    for k,cfg in pairs(cfgs or {}) do
        local go = FunctionUtil.newObject( self.uiElemsBinder.achItem,self.canvas_container)
        local ach_ins = AchievementItem.new(go,cfg.achieveId,cfg.level,self.cur_plan_idx,true,self)
        ach_ins:SetLocalPos(cfg.xAxis,cfg.yAxis)
        ach_ins:SetInCanvas(true)
        ach_ins:RefreshSize()
        table.insert(self.canvas_list,ach_ins)
    end
end

function M:SetCtrlItem(item_ins)
    self.ctrl_ele.go:SetActive(true)
    self.ctrl_ele.go.transform.position = item_ins:GetWorldPos()
    self.cur_ctrl_item = item_ins
    --这里做大小变换
    local size = item_ins:GetSize()
    self.ctrl_ele.rtf.sizeDelta = Vector2.New(size.x,size.y)
end

function M:CleanCtrlItem()
    self.ctrl_ele.go:SetActive(false)
    self.cur_ctrl_item = nil
end

function M:SetRectState(idx,state)
    self.uiElemsBinder.holderRects[idx].enabled = state
end

function M:SetIsChange(flag)
    self.is_change = flag
end

function M:GetIsChange()
    return self.is_change
end

function M:CleanCurCanvas()
    for k,v in pairs(self.canvas_list or {}) do
        v:DestroySelf()
    end
    self.canvas_list = {}
    self:CleanCtrlItem()
end

function M:LoadAchievementIcon(id)
    local spr = self.uiResLoaderCmptCache:LoadAchievementIcon(id)
    return spr
end


function M:RefreshHolderListShow()
    for idx,v in pairs(self.uiElemsBinder.holderAims) do
        if idx == self.cur_plan_idx then
            v.gameObject:SetActive(true)
        else
            v.gameObject:SetActive(false)
        end
    end

    for idx,v in pairs(self.uiElemsBinder.bgAims) do
        if idx == self.cur_plan_idx then
            v.gameObject:SetActive(true)
        else
            v.gameObject:SetActive(false)
        end
    end
end

-----------------------------------------UI事件------------------------------------

function M:OnClose()
    for _,v in pairs(self.canvas_list or {}) do
        v:DestroySelf()
    end
    for _,list in pairs(self.holder_list or {}) do
        for k,v in pairs(list or {}) do
            v:DestroySelf()
        end
    end

    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    self.canvas_list = {}
    self.holder_list = {}
end

--界面销毁
function M:OnDestroy()

end

function M:OnClickCtrlDelete()
    if self.cur_ctrl_item then
        self.cur_ctrl_item:OnClickRemove()
        self.cur_ctrl_item = nil
        self:CleanCtrlItem()
    end
    self:TryChangeAnim()
end

function M:OnClickCtrlOk()
    self:CleanCtrlItem()    
end

function M:FollowAimItem(pos)
    if self.cur_ctrl_item then
        self.ctrl_ele.go.transform.position = pos
    end
end

function M:OnClickPlan(go,idx)
    if self.cur_plan_idx ~= idx then
        if self:GetIsChange() == false then
            local pre_idx = self.cur_plan_idx
            self.cur_plan_idx = idx
            self.plan_tabs:SetSelect(idx)
            self:CleanCurCanvas()
            self:OnAchieveBadgeInfo()
        else
            local tip = i18NStr.ACHIEVE_TIP_SAVE_01
            UIHelper.ShowView(UIViewDef.CommonConfirm,tip,function()
                --确定
                self:OnClickSave(nil,nil,function()
            
                       --还要选中
                       self.cur_plan_idx = idx
                       self.plan_tabs:SetSelect(idx)
                       self:CleanCurCanvas()
                       self:OnAchieveBadgeInfo()   
                end)
        
            end,function()            
                --取消
                self:SetIsChange(false)
                self.cur_plan_idx = idx
                self.plan_tabs:SetSelect(idx)
                self:CleanCurCanvas()
                --holderlist 也要清掉
                self:OnAchieveBadgeInfo()
            end)
        end
    end
end

function M:OnClickClose()

    if self:GetIsChange() == false then
        self:Close()
    else
        local tip = i18NStr.ACHIEVE_TIP_SAVE_01
        UIHelper.ShowView(UIViewDef.CommonConfirm,tip,function()
            --确定
            self:OnClickSave(nil,nil,function()
            
                self:Close()
            end)
        end,function()            
            --取消
            self:Close()
        end)
    end
end

function M:OnClickHome()

    if self:GetIsChange() == false then
        self:Close()
        UIHelper.HideView(UIViewDef.AchievementMain)
        UIHelper.HideView(UIViewDef.PersonalCenter)
    else
        local tip = i18NStr.ACHIEVE_TIP_SAVE_01
        UIHelper.ShowView(UIViewDef.CommonConfirm,tip,function()
            --确定
            self:OnClickSave(nil,nil,function()
                self:Close()
                UIHelper.HideView(UIViewDef.AchievementMain)
                UIHelper.HideView(UIViewDef.PersonalCenter)
            end)
        end,function()            
            --取消
            self:Close()
            UIHelper.HideView(UIViewDef.AchievementMain)
            UIHelper.HideView(UIViewDef.PersonalCenter)
        end)
    end
end

function M:GetCurEditorIds()
    local cur_list = {}
    for k,v in pairs(self.canvas_list or {}) do
        local id = v:GetId()
        local level = v:GetLevel()
        cur_list[id] = {id = id, level = level} 
    end

    local holder_list = self:GetCurHolderList()
    for k,v in pairs(holder_list or {}) do
        local id = v:GetId()
        local level = v:GetLevel()
        cur_list[id] = {id = id,level = level}
    end
    return cur_list
end

function M:OnClickReset()
    if #self.canvas_list > 0 then
        local tip = i18NStr.ACHIEVE_TIP_RESE_01
        CommonHelper.ShowConfirm(tip,function()
            for k,v in pairs(self.canvas_list or {}) do
                v:MoveToHolder()
            end
            self.canvas_list = {}
            CommonHelper.ShowTips(i18NStr.ACHIEVE_TIP_RESE_02)
            self:CheckIsOverlab()
            self.ctrl_ele.go:SetActive(false)
            self:TryChangeAnim()
        end)
    end
end

function M:OnClickSelect()
    local uiElemsBinder = self.uiElemsBinder
    local cur_list = self:GetCurEditorIds()
    UIHelper.ShowView(UIViewDef.AchievementSelect,cur_list,function(select_ids)
        for i = #self.canvas_list,1,-1 do
            local id = self.canvas_list[i]:GetId()
            if select_ids[id] == nil then --被移除了
                self.canvas_list[i]:DestroySelf()
                table.remove(self.canvas_list,i)
                --当前操控的
                if self.cur_ctrl_item and self.cur_ctrl_item.id == id then
                    self.ctrl_ele.go:SetActive(false)
                    self.cur_ctrl_item = nil
                end
                self.is_change = true
            else
                select_ids[id].model = 1
            end
           
        end
        local holder_list = self:GetCurHolderList()
        for i = #holder_list ,1 ,-1 do
            local id = holder_list[i]:GetId()
            if select_ids[id] == nil then --被移除了
                holder_list[i]:DestroySelf()
                table.remove(holder_list,i)
            else
                select_ids[id].model = 2
            end
        end
        --叠加到现在的编辑列表中去
      
        for idx,v in pairs(select_ids or {}) do
            if v.model == nil then
                local go = FunctionUtil.newObject( uiElemsBinder.achItem,self.holder_container[self.cur_plan_idx])
                local ach_ins = AchievementItem.new(go,v.id,v.level,self.cur_plan_idx,true,self)
                ach_ins:SetHolderEdit(true)
                table.insert(holder_list,ach_ins)
            end
        end
        self:RefreshHolderListShow()
        self:TryChangeAnim()
    end)
end

function M:TryChangeAnim()
    local uiElemsBinder = self.uiElemsBinder
    local holder_list = self:GetCurHolderList()
    if #holder_list > 0 then
        uiElemsBinder.bgAims[self.cur_plan_idx]:Play("BottomBar_Open")
        uiElemsBinder.holderAims[self.cur_plan_idx]:Play("BottomBar_Open")
    else
        uiElemsBinder.holderAims[self.cur_plan_idx]:Play("BottomBar_Close")
        uiElemsBinder.bgAims[self.cur_plan_idx]:Play("BottomBar_Close")
    end
end

function M:OnClickUse()
    if self.cur_plan_idx then
        self:OnClickSave(nil,true) 
    end
end

function M:OnClickSave(go,is_use_ctrl,call_back)
    --是否有重叠
    local is_use = false
    local needUseTip = false
    if is_use_ctrl then
        is_use = true
        needUseTip = true
    else
        local save_data = self.achievementModel:GetAchSaveDataByPlanIdx(self.cur_plan_idx)
        if save_data then
            is_use = save_data.isUse
        end
        needUseTip = false
    end
    local is_overlaps = self.is_over_lap_some
    if is_overlaps then
        CommonHelper.ShowTips(i18NStr.ACHIEVE_TIP_SAVE_03)
        return 
    end

    --判断是否在外面
    local is_all_ok = true
    for _,item in pairs(self.canvas_list or {}) do
        if not self:CheckCenterInCanvas(item) then
            is_all_ok = false
            break
        end
    end
    if not is_all_ok then
        CommonHelper.ShowTips(i18NStr.ACHIEVE_TIP_SAVE_03)
        return
    end


    local save_cfg = self:GetSaveConfigs()
    if save_cfg then
        if #save_cfg <= 0 then
            save_cfg = json.EMPTY_ARRAY
        end

        self.achievementModel:achieveSaveBadgeInfo(self.cur_plan_idx,is_use,save_cfg,needUseTip)
        CommonHelper.SetTaskViewAction(EnumDefine.TaskAction.SaveAchievement)
        GameModules.ModelMgr:GetModel(EModelType.Task):viewAction(EnumDefine.TaskAction.SaveAchievement)
        if call_back then
            call_back()
        end
    end
end

function M:OnDoneCtrlItem()
    if self.cur_ctrl_item then
        self.cur_ctrl_item = nil
        self.ctrl_ele.go:SetActive(false)
    end
end

---------------------------------------NETEVENT---------------------------

function M:OnAchieveBadgeInfo(data,req_data)
    local save_data = self.achievementModel:GetAchSaveDataByPlanIdx(self.cur_plan_idx)
    local isAuto = self.achievementModel:GetIsAuto()
    self.adsorptionToggle:SetSelect(isAuto == 1)
    self.is_adsorption = isAuto == 1
    if save_data == nil or save_data.posList == nil then
        self:RefreshUseBtnShow()
        return 
    end
    self:RefreshUseBtnShow()
    self:GenAchievementFromCfg(save_data.posList)
    self:RefreshHolderListShow()
end

function M:RefreshUseBtnShow()
    local save_data = self.achievementModel:GetAchSaveDataByPlanIdx(self.cur_plan_idx)
    if save_data == nil or save_data.posList == nil then
        self.uiElemsBinder.useBtn:SetState(EnumDefine.ButtonState.Normal)
        self.uiElemsBinder.iconNotUse:SetActive(true)
        self.uiElemsBinder.iconUse:SetActive(false)
        self.uiElemsBinder.useTxt.text = i18NStr.ACHIEVE_BAT_008
    else
        local state = save_data.isUse and EnumDefine.ButtonState.Gray or EnumDefine.ButtonState.Normal
        self.uiElemsBinder.useBtn:SetState(state)
        self.uiElemsBinder.iconNotUse:SetActive(save_data.isUse ~= true )
        self.uiElemsBinder.iconUse:SetActive(save_data.isUse == true )
        self.uiElemsBinder.useTxt.text = save_data.isUse and i18NStr.ACHIEVE_BAT_013 or i18NStr.ACHIEVE_BAT_008
    end
end

function M:OnAchieveSaveBadgeInfo(data,req_data)
    self:SetIsChange(false)
    self.cur_ctrl_item = nil
    self.ctrl_ele.go:SetActive(false)
    self:RefreshUseBtnShow()
end

function M:OnAchieveBadgeUpdateAuto()

end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.selectTxt.text = i18NStr.ACHIEVE_BAT_006
    uiElemsBinder.saveTxt.text = i18NStr.ACHIEVE_BAT_007
    uiElemsBinder.resetTxt.text = i18NStr.ACHIEVE_BAT_005
    uiElemsBinder.title.text = i18NStr.ACHIEVE_BAT_001
    uiElemsBinder.adsorptionText.text = i18NStr.ACHIEVE_EXP_005
end

return M
