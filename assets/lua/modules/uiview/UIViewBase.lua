--[[
    Copyright(c) LanwuGame
    Creator     : liaoguobiao
    Date        : 4/27/2020
    Comment: UI视图基类 负责加载、显示、隐藏及管理子UI
    uiElemsBinder上的默认配置  cutout_list 配置所有刘海屏根节点
]]
local UIViewHelper = require "Modules/UIView/UIViewHelper"

local canvas_type = typeof(UnityEngine.Canvas)
local graphic_raycaster_type = typeof(UnityEngine.UI.GraphicRaycaster)
local variablebinder_type = typeof(Variables.VariableBinder)
local get_component_func = UnityEngine.GameObject.GetComponent
local add_component_func = UnityEngine.GameObject.AddComponent
local FunctionUtil = FunctionUtil
local cache_vec2 = Vector2.New(0, 0)

---@class UIViewBase
local UIViewBase = class()

function UIViewBase:ctor()
    self.IsInit = false
    self.IsShow = false
    self.IsDestoryOnClose = true --是否关闭时销毁
    self.IsViewGoFromLoad = false --UIObj是否从加载而来 若非 那此UI销毁时不删除UIObj
    self.ViewLayer = UILAYER.DEFUALT --视图所属层级
    self.ChildView = {}
    self.is_cut_out = false --是否进行了偏移
    self.ChildViewList = {}
end

function UIViewBase:SetParent(parentTrans)
    self.ParentTrans = parentTrans
end

function UIViewBase:SetPrefabName(prefabName)
    self.ObjName = prefabName
end

function UIViewBase:SetUILayer(l)
    self.ViewLayer = l
end

function UIViewBase:GetUILayer()
    return self.ViewLayer
end

--[[
    UIViewDef的viewName
]]
function UIViewBase:SetViewName(name)
    self.viewName = name
end

function UIViewBase:GetViewName()
    return self.viewName
end

function UIViewBase:SetIsFullScreen(fullScreen)
    self.fullScreen = fullScreen
end

function UIViewBase:GetIsFullScreen()
    return self.fullScreen
end

function UIViewBase:Init(viewGo)
    if self.isInit or FunctionUtil.IsNil(viewGo) then
        return
    end

    local varBinder = get_component_func(viewGo, variablebinder_type)
    if varBinder ~= nil then
        self.uiElemsBinder = varBinder:GetLuaTable()
    end

    self.IsInit = true
    self.ViewGo = viewGo
    self.rootAnim = nil;
    self:OnInit(viewGo)
    self:OnInitChildView()
    self:SetDisplayCutout()
    LocalizationUtil.UpdateFont(self.ViewGo,self.uiElemsBinder)
end

function UIViewBase:Load()
    local tmpObjName = self.ObjName

    if tmpObjName == nil then
        logError("UIViewBase.ObjName == nil")
        return
    end

    -- local tmpPrefab = UIViewHelper.LoadView(tmpObjName)
    -- if not tmpPrefab then
    --     logError("UIViewBase not load prefab -> " .. tmpObjName)
    --     return
    -- end
    -- local tmpGo = FunctionUtil.newObject(tmpPrefab, self.ParentTrans)

    local tmpGo = UIViewHelper.LoadViewGo(tmpObjName, self.ParentTrans)
    if self.child_def  == nil or (self.child_def ~= nil and self.child_def.needCanvas ~= false) then
        local tmpCanvasComp = get_component_func(tmpGo, canvas_type)
        if tmpCanvasComp == nil then
            tmpCanvasComp = add_component_func(tmpGo, canvas_type)
            add_component_func(tmpGo, graphic_raycaster_type)
        end
        tmpCanvasComp.overrideSorting = true
        self.viewCanvas = tmpCanvasComp
    end
    self:Init(tmpGo)
    self.IsViewGoFromLoad = true
end

function UIViewBase:SetSortOrder(order)
    self.viewOrder = order or 0

    if self.IsShow then
        self:SortView()
    end
end

function UIViewBase:GetSortOrder()
    return self.viewOrder or 0
end

function UIViewBase:GetViewTopOrder()
    return self.viewTopOrder or 0
end

function UIViewBase:SortView(isSetLayer)
    if isSetLayer then
        self.viewTopOrder = UIViewHelper.UpdateRenderOrderAndLayer(self.ViewGo, self.viewOrder, self.ViewLayer)
    else
        -- if self.ParentView == nil then
        --     self.viewOrder = GameModules.UIMgr:AddLayerOrder(self.ViewLayer)
        -- end
        self.viewTopOrder = UIViewHelper.UpdateRenderOrder(self.ViewGo, self.viewOrder)
    end
end

function UIViewBase:ForceRefreshLayer( ... )
    self.viewOrder = GameModules.UIMgr:AddLayerOrder(self.ViewLayer)
    self.viewTopOrder = UIViewHelper.UpdateRenderOrder(self.ViewGo, self.viewOrder)
end

function UIViewBase:Show(...)
    if self.IsShow then
        self:OnRefresh(...)
        return
    end

    if self.is_play_close_anim then
        if self.close_anim_timer ~= nil then
            self.close_anim_timer:Stop()
            self:OnCloseAnimEnd()
        end
    end

    local tmpIsNew = not self.IsInit

    if not self.IsInit then
        self:Load()
    end

    self:OnInitEvent()
    local tmpViewGo = self.ViewGo

    if not FunctionUtil.IsNil(tmpViewGo) then
        tmpViewGo:SetActive(true)
    end

    if self.ParentView and self.IsViewGoFromLoad then
        self:SetSortOrder(self.ParentView:GetViewTopOrder())
    end

    if self.IsViewGoFromLoad then
        self:SortView(tmpIsNew)
    end

    self:UpdateLanguage()
    self.IsShow = true
    self:OnShow(...)
    -- if ... == nil then
    --     self:OnShow()
    -- else
    --     local args = {...}
    --     self:OnShow(unpack(args))
    -- end
    Event.Brocast(InternalEvt.on_view_show, self.viewName,self.fullScreen)
    if self.viewComponents then
        for _, v in pairs(self.viewComponents) do
            if v.OnShow then
                v:OnShow(...)
            end
        end
    end

end

function UIViewBase:IsShowed()
    return self.IsShow
end

function UIViewBase:Close()
    if not self.IsShow then
        return
    end
    if self.close_anim_timer ~= nil then
        self.close_anim_timer:Stop()
        self.close_anim_timer = nil
    end
    self:OnCloseAnimEnd()
end

function UIViewBase:DelayClose(delay_t)
    if delay_t ~= nil and delay_t > 0 then
        self.IsShow = false
        self.is_play_close_anim = true
        self.close_anim_timer = Timer.New(self.OnCloseAnimEnd, delay_t, 1, true, self)
        self.close_anim_timer:Start()
    else
        self:OnCloseAnimEnd()
    end
end

function UIViewBase:OnCloseAnimEnd()
    self.close_anim_timer = nil
    self.is_play_close_anim = nil
    self:OnUnInitEvent()

    if not FunctionUtil.IsNil(self.ViewGo) then
        self.ViewGo:SetActive(false)
    end

    self.IsShow = false
    
    if self.viewComponents then
        for _, v in pairs(self.viewComponents) do
            if v.OnClose then
                v:OnClose()
            end
        end
    end

    self:CloseAllChildView()
  
    self:OnClose()

    if self.IsViewGoFromLoad and self.IsDestoryOnClose then
        self:Destory()
    end

    Event.Brocast(InternalEvt.on_view_close, self.viewName,self.fullScreen)
end

function UIViewBase:ActiveView(state)
    if not FunctionUtil.IsNil(self.ViewGo) then
        if self.rootAnim == nil then
            self.rootAnim = self.ViewGo:GetComponent(typeof(UnityEngine.Animator));
        end
        if self.rootAnim then
            self.rootAnim.enabled = state;
        end
        self.ViewGo.transform.localPosition = Vector3.New(state and 0 or 10000, 0, 0)
    end
end

function UIViewBase:Destory()
    if not FunctionUtil.IsNil(self.ViewGo) then
        csharp.GameObject.Destroy(self.ViewGo)
        self.ViewGo = nil
        UIViewHelper.UnLoadView(self.ObjName)
    end

    self.ParentView = nil
    --self.ChildView = {}
    self:OnDestroy()
    self.IsInit = false
    self.IsShow = false
    self.uiElemsBinder = nil
    
    if self.viewComponents then
        for _, v in pairs(self.viewComponents) do
            if v.OnDestroy then
                v:OnDestroy()
            end
        end
    end
    --界面内的红点注册清理掉
    if self.m_redCmps then
        for _, v in pairs(self.m_redCmps) do
            if v.Destroy then
                v:Destroy()
            end
        end
        self.m_redCmps = nil
    end
    --若子界面有红点，注册也得清理掉
    for k,childView in ipairs(self.ChildViewList or {}) do
        if childView.m_redCmps then
            for _, v in pairs(childView.m_redCmps) do
                if v.Destroy then
                    v:Destroy()
                end
            end
            childView.m_redCmps = nil
        end
        --暂时只清除到第二层子界面
        for k,childView2 in pairs(childView.ChildView or {}) do
            if childView2.m_redCmps then
                for _, v in pairs(childView2.m_redCmps) do
                    if v.Destroy then
                        v:Destroy()
                    end
                end
                childView2.m_redCmps = nil
            end
        end
    end
end

function UIViewBase:SetParentView(parentView)
    self.ParentView = parentView
end

function UIViewBase:CreateChildView(parentTrans, def, viewGo)
    local viewName = def.viewName
    local viewPath = def.viewPath
    local viewScriptName = def.viewScriptName;
    if viewScriptName == nil then
        viewScriptName = viewName;
    end
    if viewName == nil or viewPath == nil then
        logError("CreateChildView viewName or path is nil %s:%s", viewName, viewPath)
        return
    end

    local tmpChildView = self.ChildView[viewName]

    if tmpChildView == nil then
        local tmpFullName = viewPath.."/"..viewScriptName
        local tmpViewType = require(tmpFullName)

        if tmpViewType == nil then
            logError("UIViewBase:CreateChildView NotFound! viewPath = %s", tmpFullName)
            return
        end
        tmpChildView = tmpViewType.new()
        self.ChildView[viewName] = tmpChildView
        tmpChildView.child_view_idx = #self.ChildViewList + 1
        table.insert(self.ChildViewList, tmpChildView)
    end
    tmpChildView.child_def = def;
    tmpChildView:SetParentView(self)
    tmpChildView:SetParent(parentTrans or self.ViewGo.transform)
    if def.prefabName ~= nil then
        tmpChildView:SetPrefabName(def.prefabName)
    end
    tmpChildView:SetViewName(def.viewName)
    tmpChildView:SetIsFullScreen(def.fullScreen)
    if def.viewLayer ~= nil then
        tmpChildView:SetUILayer(def.viewLayer)
    end
    
    tmpChildView:Init(viewGo)

    if viewGo then
        viewGo:SetActive(false)
    end

    return tmpChildView
end

function UIViewBase:GetChildView(viewName)
    local tmpChildView = self.ChildView[viewName]

    return tmpChildView
end

function UIViewBase:GetAllChildView()
    return self.ChildView
end

function UIViewBase:ShowAllChildView(...)
    for k,v in ipairs(self.ChildViewList) do
        v:Show(...)
    end
end

function UIViewBase:CloseAllChildView()
    for k,v in ipairs(self.ChildViewList) do
        v.IsInit = false
        v.IsDestoryOnClose = true
        --self.IsViewGoFromLoad = true 
        v:Close()
    end
end

function UIViewBase:ShowChildView(parentTrans, def, ...)
    local viewName = def.viewName
    local viewPath = def.viewPath
    if viewName == nil or viewPath == nil then
        logError("CreateChildView viewName or path is nil %s:%s", viewName, viewPath)
        return
    end

    local tmpChildView = self.ChildView[viewName]


    if tmpChildView == nil then
        local tmpFullName = viewPath.."/"..viewName
        local tmpViewType = require(tmpFullName)

        if tmpViewType == nil then
            logError("UIViewBase:CreateChildView NotFound! viewPath = %s", tmpFullName)
            return
        end

        tmpChildView = tmpViewType.new()
        self.ChildView[viewName] = tmpChildView
        tmpChildView.child_view_idx = #self.ChildViewList + 1
        table.insert(self.ChildViewList, tmpChildView)
    end

    tmpChildView:SetParentView(self)
    tmpChildView:SetParent(parentTrans)
    if def.prefabName ~= nil then
        tmpChildView:SetPrefabName(def.prefabName)
    end
    if def.viewLayer ~= nil then
        tmpChildView:SetUILayer(def.viewLayer)
    end

    if not tmpChildView.IsInit then
        local tmpGo = UIViewHelper.LoadViewGo(def.prefabName, parentTrans)
        tmpChildView:Init(tmpGo)
        tmpChildView.IsViewGoFromLoad = true
    end
    tmpChildView:Show(...)

    return tmpChildView
end

function UIViewBase:CloseChildView(def)
    local childView = self:GetChildView(def.viewName)
    if childView ~= nil then
        childView:Close()
    end
end

function UIViewBase:GetViewPanelName()
    if not self.ObjName and self.ParentView then
        return self.ParentView:GetViewPanelName()
    end

    return self.ObjName
end

function UIViewBase:RegisterRed(path,redGo)
    if path == nil or path == "" then
        logError("RegisterRed failed! path is nil!")
        return
    end
    if self.m_redCmps == nil then
        ---@type CommonRedPoint[]
        self.m_redCmps = {}
    end
    if self.m_redCmps[path] then
        --针对循环列表的红点，虽然已经注册过了，但是下次更新的时候，这个红点的redGo引用可能已经变了
        --所以如果已经注册过了，还是需要更新下redGo
        self.m_redCmps[path]:UpdateRedGo(redGo)
    else
        --有种情况，该界面内的某一个红点会被不同的path反复注册，注册的redGo都是同一个，此时需要删除之前的这个红点注册
        --同一个红点只能被一个path注册
        for m_path,redCmp in pairs(self.m_redCmps) do
            if redCmp:IsSameGameObject(redGo) then
                redCmp:Destroy()
                self.m_redCmps[m_path] = nil
            end
        end

        local CommonRedPoint = require "UIView/Common/CommonRedPoint"
        local redCmp = CommonRedPoint.new(path,redGo,self,self.uiResLoaderCmptCache)
        self.m_redCmps[path] = redCmp
    end
end


function UIViewBase:SetDisplayCutout()
    if DeviceConfig.IS_WINDOW_CUTOUT then
        self.is_cut_out = true
        local cutout_list = self.uiElemsBinder.cutout_list
        local cutout_value_x = DeviceConfig.DISPLAY_CUTOUT_VALUE.x
        if self.uiElemsBinder.cuout_offset ~= nil then
            local cuout_offset = self.uiElemsBinder.cuout_offset 
            cutout_value_x = cutout_value_x + cuout_offset
        end

        if cutout_list ~= nil then
            for _, rect_trans in ipairs(cutout_list) do
                local pos = rect_trans.anchoredPosition
                rect_trans.anchoredPosition = cache_vec2:Set(pos.x + cutout_value_x, pos.y)
            end
        end
        local cutout_list_right = self.uiElemsBinder.cutout_list_right
        if cutout_list_right ~= nil then
            for _, rect_trans in ipairs(cutout_list_right) do
                local pos = rect_trans.anchoredPosition
                rect_trans.anchoredPosition = cache_vec2:Set(pos.x - cutout_value_x, pos.y)
            end
        end
        self:OnUpdateCutout(DeviceConfig.DISPLAY_CUTOUT_VALUE)
    end
end

--@EC model

function UIViewBase:GetComponent(tableType)
    if not tableType then
        logError("UIViewBase:GetComponent tableType is Nil!")
        return nil
    end

    if not self.viewComponents then
        self.viewComponents = {}
    end

    local tmpComponent = self.viewComponents[tableType]

    if not tmpComponent then
        local tmpTableType = require(tableType)

        if not tmpTableType then
            logError("UIViewBase:GetComponent not found lua module!")
            return nil
        end

        tmpComponent = tmpTableType.new()
        self.viewComponents[tableType] = tmpComponent

        if tmpComponent.OnInit then
            tmpComponent:OnInit(self)
        end
    end

    return tmpComponent
end

--@endregion


--@region override
function UIViewBase:OnInit(go)
end

function UIViewBase:OnInitChildView()  
end

function UIViewBase:OnInitEvent()
end

function UIViewBase:OnShow()  
end

--[[
    只有已經打開的界面在調用Show后才會觸發
]]
function UIViewBase:OnRefresh()
end

function UIViewBase:OnClose()
    
end

function UIViewBase:OnUnInitEvent()
end

function UIViewBase:OnDestroy()
    
end

function UIViewBase:OnUpdateCutout(vec3)
end

--不需要继承，UIManager直接调用
function UIViewBase:OnUpdateLanguage()
    local fixFonts = {};
    for _, child_view in ipairs(self.ChildViewList) do
        if child_view:IsShowed() then
            LocalizationUtil.UpdateFont(child_view.ViewGo,child_view.uiElemsBinder)
            child_view:UpdateLanguage()
            if child_view.uiElemsBinder.fixFonts ~= nil then
                for k,v in pairs(child_view.uiElemsBinder.fixFonts) do
                    table.insert(fixFonts,v);
                end
            end
        end
    end
    if #fixFonts > 0 then
        self.uiElemsBinder.fixFonts = fixFonts;
    end
    LocalizationUtil.UpdateFont(self.ViewGo,self.uiElemsBinder)
    self:UpdateLanguage()
end

function UIViewBase:UpdateLanguage()
    --LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end
--@endregion

return UIViewBase