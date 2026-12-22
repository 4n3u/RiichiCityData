--[[
    UI 操作工具类
]]
UITools = {}
local UITools = UITools
local unpack = unpack

local variablebinder_type = typeof(Variables.VariableBinder)
local get_component_func = UnityEngine.GameObject.GetComponent
local cache_nav

function UITools.AddClick(obj, handler, ...)
    if ... == nil then
        csharp.UIUtility.AddClickEvent(obj, handler, nil)
    else
        local args = {...}
        local function ClickCallBackFun(go)
            handler(go, unpack(args))
        end

        csharp.UIUtility.AddClickEvent(obj, ClickCallBackFun, nil)
    end
end

function UITools.AddSelfClickHandleSafe(self, obj, handler, ...)
    UITools.RemoveSelfClickHandle(self, obj)
    UITools.AddSelfClickHandle(self, obj, handler, ...)
end

function UITools.AddSelfClickHandle(self, obj, handler, ...)
    if self.click_handles == nil then
        self.click_handles = {}
    end

    if self.click_handles[obj] ~= nil then
        logError("AddSelfClick obj %s already exist", obj.name)
        return
    end

    self.click_handles[obj] = handler
    local tmpArgs
    if ... ~= nil then
        tmpArgs = {...}
    end
    local tmpCB = function(go)
        if tmpArgs == nil then
            handler(self, go)
        else
            handler(self, go, unpack(tmpArgs))
        end
    end
    csharp.UIUtility.AddClickEvent(obj, tmpCB, nil)
    UITools.ClearNavButtonSet(obj)
end

function UITools.AddSelfButtonClick(self, buttonAnim, handler, ...)
    if self.button_click_handles == nil then
        self.button_click_handles = {}
    end

    if self.button_click_handles[buttonAnim] ~= nil then
        logError("AddSelfButtonClick obj %s already exist", buttonAnim.gameObject.name)
        return
    end

    self.button_click_handles[buttonAnim] = handler
    local tmpArgs
    if ... ~= nil then
        tmpArgs = {...}
    end
    local tmpCB = function(go)
        if tmpArgs == nil then
            handler(self, go)
        else
            handler(self, go, unpack(tmpArgs))
        end
    end
    buttonAnim.Click = tmpCB
    UITools.ClearNavButtonSet(buttonAnim.gameObject)
end


function UITools.AddSelfPointerDown(self, obj, handler, ...)
    if self.point_handles == nil then
        self.point_handles = {}
    end

    if self.point_handles[obj] ~= nil then
        logError("AddSelfPointHandle obj %s already exist", obj.name)
        return
    end

    self.point_handles[obj] = handler
    local tmpArgs
    if ... ~= nil then
        tmpArgs = {...}
    end
    local tmpDownCB = function(go, eventData)
        if tmpArgs == nil then
            handler(self, true, go, eventData)
        else
            handler(self, true, go, unpack(tmpArgs))
        end
    end

    local cmp = csharp.EventHandlerComp.GetOrAdd(obj)
    cmp.onPointerDown = tmpDownCB
end

function UITools.AddSelfPointerUp(self, obj, handler, ...)
    if self.point_handles == nil then
        self.point_handles = {}
    end

    self.point_handles[obj] = handler
    local tmpArgs
    if ... ~= nil then
        tmpArgs = {...}
    end
    local tmpUpCB = function(go, eventData)
        if tmpArgs == nil then
            handler(self, false, go, eventData)
        else
            handler(self, false, go, unpack(tmpArgs))
        end
    end

    local cmp = csharp.EventHandlerComp.GetOrAdd(obj)
    cmp.onPointerUp = tmpUpCB
end

function UITools.AddSelfPointHandle(self, obj, handler, ...)
    if self.point_handles == nil then
        self.point_handles = {}
    end

    if self.point_handles[obj] ~= nil then
        logError("AddSelfPointHandle obj %s already exist", obj.name)
        return
    end

    self.point_handles[obj] = handler
    local tmpArgs
    if ... ~= nil then
        tmpArgs = {...}
    end
    local tmpDownCB = function(go)
        if tmpArgs == nil then
            handler(self, true, go)
        else
            handler(self, true, go, unpack(tmpArgs))
        end
    end

    local tmpUpCB = function(go)
        if tmpArgs == nil then
            handler(self, false, go)
        else
            handler(self, false, go, unpack(tmpArgs))
        end
    end

    local cmp = csharp.EventHandlerComp.GetOrAdd(obj)
    cmp.onPointerDown = tmpDownCB
    cmp.onPointerUp = tmpUpCB
end

function UITools.RemoveSelfPointHandle(self, obj)
    if obj then
        if self.point_handles == nil then
            return
        end
        self.point_handles[obj] = nil
        local cmp = obj.GetComponent("EventHandlerComp")
        if cmp ~= nil then
            cmp.onPointerDown = nil
            cmp.onPointerUp = nil
        end
    else
        if self.point_handles == nil then
            return
        end
        for go, v in pairs(self.point_handles) do
            local cmp = go.GetComponent("EventHandlerComp")
            if cmp ~= nil then
                cmp.onPointerDown = nil
                cmp.onPointerUp = nil
            end
        end
        self.point_handles = nil
    end
end

function UITools.AddSelfLongPressHandleDir(self, obj, handler, ...)
    if self.long_press_handles == nil then
        self.long_press_handles = {}
    end

    self.long_press_handles[obj] = handler
    local tmpArgs
    if ... ~= nil then
        tmpArgs = {...}
    end
    local tmpDownCB = function(go)
        if tmpArgs == nil then
            handler(self, go)
        else
            handler(self, go, unpack(tmpArgs))
        end
    end
    
    local cmp = csharp.EventHandlerComp.GetOrAdd(obj)
    cmp.onLongPress = tmpDownCB
    return cmp
end

function UITools.AddSelfLongPressHandle(self, obj, handler, ...)
    if self.long_press_handles == nil then
        self.long_press_handles = {}
    end
    if self.long_press_handles[obj] ~= nil then
        logError("AddSelfLongPressHandle obj %s already exist", obj.name)
        return
    end
    return UITools.AddSelfLongPressHandleDir(self, obj, handler, ...)
end

function UITools.AddSelfDoubleClickHandle(self, obj, handler, ...)
    local tmpArgs
    if ... ~= nil then
        tmpArgs = {...}
    end
    local tmpDownCB = function(go)
        if tmpArgs == nil then
            handler(self, go)
        else
            handler(self, go, unpack(tmpArgs))
        end
    end

    local cmp = csharp.EventHandlerComp.GetOrAdd(obj)
    cmp.onDoubleClick = tmpDownCB
end

function UITools.AddSelfOnPointerEnterHandle(self, obj, handler, ...)
    local tmpArgs
    if ... ~= nil then
        tmpArgs = {...}
    end
    local tmpOnPointerEnterCB = function(go)
        if tmpArgs == nil then
            handler(self, go)
        else
            handler(self, go, unpack(tmpArgs))
        end
    end

    local cmp = csharp.EventHandlerComp.GetOrAdd(obj)
    cmp.onPointerEnter = tmpOnPointerEnterCB
end

function UITools.AddSelfOnPointerExitHandle(self, obj, handler, ...)
    local tmpArgs
    if ... ~= nil then
        tmpArgs = {...}
    end
    local tmpOnPointerExitCB = function(go)
        if tmpArgs == nil then
            handler(self, go)
        else
            handler(self, go, unpack(tmpArgs))
        end
    end

    local cmp = csharp.EventHandlerComp.GetOrAdd(obj)
    cmp.onPointerExit = tmpOnPointerExitCB
end

function UITools.AddSelfOnDrag(self, obj, handler, beginDrag, endDrag, ...)
    local tmpArgs
    if ... ~= nil then
        tmpArgs = {...}
    end
    local tmpDragCB
    local tmpBeginDrag
    local tmpEndDrag
    if handler ~= nil then
        tmpDragCB = function(cmp, eventData)
            if tmpArgs == nil then
                handler(self, eventData)
            else
                handler(self, eventData, unpack(tmpArgs))
            end
        end
    end
    if beginDrag ~= nil then
        tmpBeginDrag = function(cmp, eventData)
            if tmpArgs == nil then
                beginDrag(self, eventData)
            else
                beginDrag(self, eventData, unpack(tmpArgs))
            end
        end
    end
    if endDrag ~= nil then
        tmpEndDrag = function(cmp, eventData)
            if tmpArgs == nil then
                endDrag(self, eventData)
            else
                endDrag(self, eventData, unpack(tmpArgs))
            end
        end
    end
    
    local cmp = csharp.EventHandlerComp.GetOrAdd(obj)
    cmp.onDrag = tmpDragCB
    cmp.onEndDrag = tmpEndDrag
    cmp.onBeginDrag = tmpBeginDrag
end


function UITools.RemoveSelfClickHandle(self, obj)
    if obj then
        if self.click_handles then
            if self.click_handles[obj] ~= nil then
                csharp.UIUtility.RemoveClick(obj)
                self.click_handles[obj] = nil
            end
        end
        if self.button_click_handles ~= nil then
            if self.button_click_handles[obj] ~= nil then
                obj.Click = nil
                self.button_click_handles[obj] = nil
            end
        end
    else
        if self.click_handles ~= nil then
            for k, v in pairs(self.click_handles) do
                csharp.UIUtility.RemoveClick(k)
            end
            self.click_handles = nil
        end

        if self.button_click_handles ~= nil then
            for buttonAnim, v in pairs(self.button_click_handles) do
                buttonAnim.Click = nil
            end
            self.button_click_handles = nil
        end
    end

    if self.long_press_handles ~= nil then
        self.long_press_handles = nil
    end
end

function UITools.AddChildClick(parent, child_name, handler, ...)
    if ... == nil then
        csharp.UIUtility.AddChildClickEvent(parent, child_name, handler, nil)
    else
        local args = {...}
        local function ClickCallBackFun(go)
            handler(go, unpack(args))
        end

        csharp.UIUtility.AddChildClickEvent(parent, child_name, ClickCallBackFun, nil)
    end
end

function UITools.AddToggleListener(go, handler)
    csharp.UIUtility.AddToggleEvent(go, handler)
end

function UITools.AddSelfToggleListener(self, go, handler, ...)
    if self.toggle_handles == nil then
        self.toggle_handles = {}
    end

    if self.toggle_handles[go] ~= nil then
        logError("AddSelfToggleListener go %s already exist", go.name)
        return
    end

    self.toggle_handles[go] = handler
    local tmpCB
    if ... == nil then
        tmpCB = function(go2, value)
            handler(self, go2, value)
        end
    else
        local args = {...}
        tmpCB = function(go2, value)
            handler(self, go2, value, unpack(args))
        end
    end

    csharp.UIUtility.AddToggleEvent(go, tmpCB)
end

function UITools.RemoveSelfToggleListener(self)
    if self.toggle_handles == nil then
        return
    end

    self.toggle_handles = nil
end

function UITools.AddSelfSliderListener(self, go, handler, ...)
    if self.slider_handles == nil then
        self.slider_handles = {}
    end

    if self.slider_handles[go] ~= nil then
        logError("AddSelfToggleListener go %s already exist", go.name)
        return
    end

    self.slider_handles[go] = handler
    local tmpCB
    if ... == nil then
        tmpCB = function(go2, value)
            handler(self, go2, value)
        end
    else
        local args = {...}
        tmpCB = function(go2, value)
            handler(self, go2, value, unpack(args))
        end
    end

    csharp.UIUtility.AddSliderEvent(go, tmpCB)
end

function UITools.AddScrollValueChange(go, handler)
    csharp.UIUtility.AddScrollValueChange(go, handler)
end

function UITools.InputEndListener(go, handler, ...)
    if ... == nil then
        csharp.UIUtility.AddInputChangeEvent(go, handler, nil)
    else
        local args = {...}
        local function ClickCallBackFun(go, txt)
            handler(go, txt, unpack(args))
        end

        csharp.UIUtility.AddInputChangeEvent(go, ClickCallBackFun, nil)
    end
end

function UITools.AddInputValueChange(go, handler)
    csharp.UIUtility.AddInputValueChange(go, handler)
end

function UITools.AddSelfInputValueChangeHandle(self, obj, handler, ...)
    if self.input_Value_change_handles == nil then
        self.input_Value_change_handles = {}
    end

    if self.input_Value_change_handles[obj] ~= nil then
        logError("AddSelfInputValueChangeHandle obj %s already exist", obj.name)
        return
    end

    self.input_Value_change_handles[obj] = handler
    local tmpArgs
    if ... ~= nil then
        tmpArgs = {...}
    end
    local tmpCB = function(go, txt)
        if tmpArgs == nil then
            handler(self, go, txt)
        else
            handler(self, go, txt, unpack(tmpArgs))
        end
    end

    csharp.UIUtility.AddInputChangeEvent(obj, tmpCB, nil)
end

function UITools.RemoveSelfInputValueChangeHandle(self)
    if self.input_Value_change_handles == nil then
        return
    end

    self.input_Value_change_handles = {}
end

function UITools.AddDimensionsChange(go, handler, ...)
    if ... == nil then
        UnityEventListener.Get(go).onRectTransformDimensionsChange = handler
    else
        local args = {...}
        local function ClickCallBackFun(go)
            handler(go, unpack(args))
        end

        UnityEventListener.Get(go).onRectTransformDimensionsChange = ClickCallBackFun
    end
end

function UITools.AddDirtyLayoutCallback(graphic, handler)
    graphic:RegisterDirtyLayoutCallback(handler)
end

function UITools.ShowFactorChooseView(factors, cur_factor, on_choose_cb)
    UIHelper.ShowView(UIViewDef.FactorChoose, factors, cur_factor, on_choose_cb)
end

function UITools.IsFactorChooseViewShow()
    return GameModules.UIMgr:IsViewShow(UIViewDef.FactorChoose.viewName)
end

function UITools.HideFactorChooseView()
    UIHelper.HideView(UIViewDef.FactorChoose)
end

local function FindComponent(go, child_name, componentName)
    local child_go = go
    if child_name ~= nil then
        child_go = go.transform:Find(child_name)
        if child_go == nil then
            logError("UITools.FindComponent child_go is nil child_name = %s", child_name)
            return
        end
    end
    return child_go:GetComponent(componentName)
end

function UITools.FindText(go, child_name)
    return FindComponent(go, child_name, "Text")
end

function UITools.SetText(go, child_name, str)
    local txt_comp = UITools.FindText(go, child_name)
    if txt_comp ~= nil then
        txt_comp.text = str
    else
        logError("UITools.SetText txt_comp is nil")
    end
end

function UITools.FindImage(go, child_name)
    return FindComponent(go, child_name, "Image")
end

--置灰所有Graphic组件
function UITools.GrayGraphics(go)
    local all_gaphics = go.transform:GetComponentsInChildren(typeof(UnityEngine.UI.Graphic), true)
    for i = 1, all_gaphics.Length do
        local graphic = all_gaphics[i - 1]
        local gray_comp = csharp.UIUtility.GetOrAddComponent(graphic.transform, typeof(Gray))
        gray_comp:EnableGray()
    end
end

function UITools.DisableAllGrays(go)
    local all_grays = go.transform:GetComponentsInChildren(typeof(Gray), true)
    for i = 1, all_grays.Length do
        local gray = all_grays[i - 1]
        gray:DisableGray()
    end
end

local GuideHighlightMaskComp = require "Common/GuideHighlightMaskComp"
function UITools.SetSquareGuideUI(go, target, canvas)
    -- local guide_highlight_mask = go:GetComponent(typeof(GuideHighlightMask))
    -- --GuideHighlightMask guide = go.GetComponent<GuideHighlightMask>();
    -- if (guide_highlight_mask == nil) then
    --     logError("SetSquareGuideUI::GuideHighlightMask is null")
    --     return
    -- end
    if (FunctionUtil.IsNil(target) or FunctionUtil.IsNil(canvas)) then
        logError("MatchGuideErrror::target || canvas is null")
        return
    end
    local comp = GuideHighlightMaskComp.new()
    comp:SquareExecute(go, target, canvas)
    --guide_highlight_mask.SquareExecute(go, target, canvas);
    return comp
end

function UITools.AddInputChangeEvent(obj, handler, param)
    csharp.UIUtility.AddInputChangeEvent(obj, handler, param)
end

function UITools.RemoveClick(obj)
    csharp.UIUtility.RemoveClick(obj)
end

function UITools.AddSliderListener(obj, handler)
    csharp.UIUtility.AddSliderEvent(obj, handler)
end

function UITools.AddDrags(obj, handler, str)
    csharp.UIUtility.AddDrag(obj, handler, str)
end

function UITools.AddBeginDrags(obj, handler, bol, root)
    csharp.UIUtility.AddBeginDrag(obj, handler, bol, root)
end

function UITools.AddEndDrags(obj, handler)
    csharp.UIUtility.AddEndDrag(obj, handler)
end

--[[
    uiElemsBinder
]]
function UITools.GetVarBinderTab(go)
    local varBinder = get_component_func(go, variablebinder_type)
    if varBinder ~= nil then
        return varBinder:GetLuaTable()
    end
end

--[[
创建全屏的renderteture
]]
function UITools.CreateFullScreenRenderTex()
    local hight = 1080
    local width = 1920
    local screenRatio = DeviceManager.GetScreenRatio()
    local ScreenBound = DeviceManager.GetScreenBound()
    if screenRatio.x > screenRatio.y then
        width = screenRatio.x * 1920
    else
        hight = screenRatio.y * 1080
    end
    local texture = UnityEngine.RenderTexture.New(ScreenBound.size.x, ScreenBound.size.y, 24)
    return texture
end

local color_green = Color.New(0, 1, 0, 1)
local regex_url = [[https?://(?:[!-~]+\.)+[!-~]+]]
function UITools.AddSelfUrlClick(self, text, handler, color, ...)
    if color == nil then
        color = color_green
    end
    UITools.AddSelfHypertextClick(self, text, handler, regex_url, color, ...)
end

local regex_hashtag = [["[\s^][#＃]\w+"]]
function UITools.AddSelfHashtagClick(self, text, handler, color, ...)
    if color == nil then
        color = color_green
    end
    UITools.AddSelfHypertextClick(self, text, handler, regex_hashtag, color, ...)
end

local regex_email = "[\\w-\\.]+@([\\w-]+\\.)+[a-z]{2,3}"
function UITools.AddSelfEmailClick(self, text, handler, color, ...)
    if color == nil then
        color = color_green
    end
    UITools.AddSelfHypertextClick(self, text, handler, regex_email, color, ...)
end

local regex_color = [[<color=#\w>[\s\S]*</color>]]
function UITools.AddSelfColorClick(self, text, handler, color, match_color, ...)
    if color == nil then
        color = color_green
    end
    local regex_str = regex_color
    if match_color ~= nil then
        regex_str = [[<color=#]] .. match_color .. [[>[\s\S]*</color>]]
    end
    UITools.AddSelfHypertextClick(self, text, handler, regex_str, color, ...)
end

function UITools.CleanUrlHands(self,text)
    if self.url_handles == nil then
        return
    end
    if self.url_handles[text] then
        self.url_handles[text] = nil
    end
end

function UITools.AddSelfHypertextClick(self, text, handler, regex_str, color, ...)
    if self.url_handles == nil then
        self.url_handles = {}
    end

    local regex_handles = self.url_handles[text]
    if regex_handles == nil then
        regex_handles = {}
        self.url_handles[text] = regex_handles
    end
    if regex_handles[regex_str] ~= nil then
        logError("AddSelfUrlClick obj %s already exist", text.gameObject.name)
        return
    end

    regex_handles[regex_str] = handler
    local tmpArgs
    if ... ~= nil then
        tmpArgs = {...}
    end
    local tmpCB = function(url)
        if tmpArgs == nil then
            handler(self, url)
        else
            handler(self, url, unpack(tmpArgs))
        end
    end

    text:OnClick(regex_str, color, function(url)
        tmpCB(url)
    end)
end

function UITools.ClearNavButtonSet(obj)
    --PC平台下 按钮的导航要记得关闭
    local platform = csharp.Application.platform
    local RuntimePlatform = csharp.RuntimePlatform
    if platform == RuntimePlatform.WindowsPlayer or platform == RuntimePlatform.OSXPlayer
            or platform == RuntimePlatform.WindowsEditor
            or platform == RuntimePlatform.LinuxPlayer
    then
        local buttonCmp = obj.gameObject:GetComponent("UnityEngine.UI.Button")
        if buttonCmp then
            if nil == cache_nav then
                local navigation = buttonCmp.navigation
                FunctionUtil.SetNavMode(navigation,0)
                cache_nav = navigation
            end
            buttonCmp.navigation = cache_nav
        end
    end
end

