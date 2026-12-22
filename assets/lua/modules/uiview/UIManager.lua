--[[
    Copyright(c) LanwuGame
    Creator     : liaoguobiao
    Date        : 4/27/2020
    Comment: UI管理类 控制UI节点、层级、显隐等
]]
require "Modules/UIView/UIViewHelper"
require "UIView/Components/UIComponentType"
InternalEvt.on_global_point_down = "on_global_point_down"
InternalEvt.on_global_point_up = "on_global_point_up"

InternalEvt.on_view_close = "on_view_close"
InternalEvt.trigger_time_event = "trigger_time_event"
InternalEvt.matchingViewClose = "matchingViewClose"
InternalEvt.hallBgChange = "hallBgChange"
InternalEvt.on_view_show = "on_view_show"
InternalEvt.on_ready_view_show = "on_ready_view_show"

---@class UIManager
local UIManager = class()
local csharp = csharp

---- -32768, 32767
local start_order = -32767
local order_between_view = 50
local needCheckUpdateTime = {3600};--需要触发额外事件的时间
local CLICK_EFF_MAX_NUM = 3 --同时存在的点击特效上限
local CLICK_EFF_RANDOM_ROT = { [27010] = true } --每次点击随机旋转的点击特效
local CLICK_EFF_SEQ_NUM = { [27010] = 3 } --按res_name_01、_02...顺序循环播放的点击特效及资源个数
function UIManager:Init()
    log("UIManager:Init")
    self.updateInterval = 1;
    self.accum = 0;
    self.frames = 0;
    self.timeLeft = 1;
    self.uiLayerTab = {}
    self.ui_layer_order_tab = {
        [UILAYER.UI_FISHCOMBAT] = start_order,
        [UILAYER.UI_COMBAT] = start_order,
        [UILAYER.OPERATE] = start_order,
        [UILAYER.BOTTOM] = start_order,
        [UILAYER.DEFUALT] = start_order,
        [UILAYER.MIDLE] = start_order,
        [UILAYER.FX_MIDLE] = start_order,
        [UILAYER.TOP] = start_order,
        [UILAYER.NOTICE] = start_order,
        [UILAYER.FX_NOTICE] = start_order
    }

    self.luaViewName2View = {}
    self.uiLayer2ShowingViews = {}
    --正在异步加载的View
    self.asyncLoadViews = {}
    ---正在显示的view队列
    self.viewsQueue = {}
    self.preUpdateTimes = {};
    for i, v in pairs(needCheckUpdateTime) do
        self.preUpdateTimes[v] = 0;
    end
    self.enableTimeCheck = false;

    local tmpUIRootTrans = csharp.GameObject.Find("UIRoot").transform
    self.uiCameraGo = tmpUIRootTrans:Find("camera").gameObject
    self.uiCamera = self.uiCameraGo:GetComponent("Camera")
    self.maksPanelGo = tmpUIRootTrans:Find("Canvas/FX_NOTICE/MaskPanel").gameObject
    local MaskImg = self.maksPanelGo.transform:Find("Image");
    if MaskImg then
        MaskImg = MaskImg:GetComponent("Image");
        MaskImg.color = Color.New(0,0,0,0)
        self.MaskImg = MaskImg
    end
    self.maksPanelGo:SetActive(false)
    self.spineNode = tmpUIRootTrans:Find("Spine").gameObject
    self.spineCameraGo = tmpUIRootTrans:Find("Spine/SpineCamera").gameObject
    self.spineCamera = self.spineCameraGo:GetComponent("Camera")

    for key, layer in pairs(UILAYER) do
        local tmpTrans = tmpUIRootTrans:Find("Canvas/" .. key)
        if tmpTrans ~= nil then
            self.uiLayerTab[layer] = tmpTrans
            if self.canvas_size == nil then
                local rectTrans = tmpTrans:GetComponent("RectTransform")
                self.canvas_size = rectTrans.sizeDelta
            end
        else
            logError("UIManager:Init layer %s not find", key)
        end
    end

    self.default_ui_trans = self.uiLayerTab[UILAYER.DEFUALT]
    DeviceManager.Init()

    if (csharp.Application.platform == csharp.RuntimePlatform.Android) then
        local phoneName = UnityEngine.SystemInfo.deviceModel
        if (string.find(phoneName, "vivo", 1)) then
            DeviceConfig.CANVASSIZE_X = DeviceConfig.CANVASSIZE_X * 1.5
            DeviceConfig.CANVASSIZE_Y = DeviceConfig.CANVASSIZE_Y * 1.5
        end
    end

    local eventGo = csharp.GameObject.New("GlobalEventGo")
    eventGo.transform.parent = tmpUIRootTrans
    local globalPointHandlerComp = csharp.GlobalPointHanderComp.GetOrAdd(eventGo)
    globalPointHandlerComp.luaTable = self
    globalPointHandlerComp.onPointerDown = self.OnPointerDown
    globalPointHandlerComp.onPointerUp = self.OnPointerUp

    Event.AddSelfListener(self, InternalEvt.on_view_close, self.OnViewClose)
end

function UIManager:EnableTimeCheck()
    self.timeCheckOpen = true
end

function UIManager:DisableTimeCheck()
    self.timeCheckOpen = false
end

function UIManager:CheckTimeTrigger()
    if self.timeCheckOpen then
        local curTime = Time.realtimeSinceStartup
        for _, v in pairs(needCheckUpdateTime) do
            if self.preUpdateTimes[v] == 0 or curTime - self.preUpdateTimes[v] >= v then
                self.preUpdateTimes[v] = curTime
                Event.Brocast(InternalEvt.trigger_time_event, v);
            end
        end
        DeviceManager.CheckDeviceRefreshRate();
    end
end

function UIManager:OnPointerDown()
    local is_touch_ui = csharp.Util.IsPointerOverUIObject()
    --log("OnPointerDown %s", is_touch_ui)
    local proceType = GameModules.ProceMgr:GetCurrProceType()
    --DR游戏不需要点击效果
    local dr_game_show = UIHelper.IsViewShow(UIViewDef.DRDiscussionMain)
    if proceType ~= EProceStateType.NormalRoom and proceType ~= EProceStateType.ReplayRoom and (not dr_game_show) then
        --遊戲中需要去掉一些點擊效果
        local is_play_click_eff = true
        local selectGo = csharp.EventSystem.current.currentSelectedGameObject
        if not FunctionUtil.IsNil(selectGo) then
            if selectGo.tag == "UnPlayClickEffect" then
                is_play_click_eff = false
            end
        end
        if is_play_click_eff then
            self:PlayClickEffect()
        end
    end
    Event.Brocast(InternalEvt.on_global_point_down, is_touch_ui)
end

function UIManager:OnPointerUp()
    Event.Brocast(InternalEvt.on_global_point_up)
end

function UIManager:PlayClickEffect()
    ---@type HallDiyDesignModel
    local hallDiyDesignModel = GameModules.ModelMgr:GetModel(EModelType.HallDiyDesignModel)
    local clickEffId = hallDiyDesignModel:GetCurClickEffId()
    if clickEffId ~= self.cur_click_eff_id or self.click_objs == nil then
        if self.click_objs then
            for _, obj in pairs(self.click_objs) do
                FunctionUtil.destroy(obj)
            end
        end
        --多个特效并存，到达上限后复用最早的那个；CLICK_EFF_SEQ_NUM中的特效按顺序循环
        self.click_objs = {}
        self.click_index = 0
        self.cur_click_eff_id = clickEffId
        local itemCfg = Configuration.item_config[clickEffId]
        local effName = "e2d_click"
        if itemCfg and itemCfg.res_name and itemCfg.res_name ~= "" then
            effName = itemCfg.res_name
        end
        local seqNum = CLICK_EFF_SEQ_NUM[clickEffId]
        if seqNum then
            self.click_eff_names = {}
            for i = 1, seqNum do
                self.click_eff_names[i] = string.format("%s_%02d", effName, i)
            end
        else
            self.click_eff_names = { effName }
        end
    end
    self.click_index = self.click_index % CLICK_EFF_MAX_NUM + 1
    local index = self.click_index
    local click_obj = self.click_objs[index]
    if click_obj == nil then
        local effName = self.click_eff_names[(index - 1) % #self.click_eff_names + 1]
        local prefab = GameModules.ResMgr:LoadPrefab(EResType.Effect, effName)
        local p = self.uiLayerTab[UILAYER.FX_NOTICE]
        click_obj = FunctionUtil.newObject(prefab, p)
        self.click_objs[index] = click_obj
    end
    click_obj:SetActive(false)
    local click_obj_trans = click_obj.transform
    local mousePosition = csharp.Input.mousePosition
    click_obj_trans.position = self.uiCamera:ScreenToWorldPoint(mousePosition)
    --ScreenToWorldPoint的z取的是相机平面，需要拉回到UI层平面，否则会被相机近裁剪面裁掉
    local localPos = click_obj_trans.localPosition
    click_obj_trans.localPosition = Vector3.New(localPos.x, localPos.y, 0)
    if CLICK_EFF_RANDOM_ROT[clickEffId] then
        click_obj_trans.localEulerAngles = Vector3.New(0, 0, math.random(0, 359))
    end
    click_obj:SetActive(true)
end

function UIManager:HideClickEffect()
    if self.click_objs ~= nil then
        for _, obj in pairs(self.click_objs) do
            obj:SetActive(false)
        end
    end
end

function UIManager:Update()
    if csharp.Application.isMobilePlatform == false then
        if (csharp.Input.GetKey(csharp.KeyCode.LeftAlt) or csharp.Input.GetKey(csharp.KeyCode.RightAlt)) and csharp.Input.GetKeyDown(csharp.KeyCode.Return) then
            local curFullScreen = LocalizationUtil.GetFullScreen()
            local fullScreenNum = curFullScreen == 0 and 1 or 0
            LocalizationUtil.SetFullScreen(fullScreenNum == 1)
            Event.Brocast(InternalEvt.on_full_screen)
        end
        if csharp.Input.GetKeyDown(csharp.KeyCode.Escape) then
            if #self.viewsQueue > 0 then
                local topView = nil
                for i = #self.viewsQueue, 1, -1 do
                    local info = self.viewsQueue[i]
                    local view = info.view
                    if not info.def.ignoreEsc and view:IsShowed() then
                        if not info.def.banEsc then
                            topView = view
                        end
                        break
                    end
                end

                if topView ~= nil and topView.OnClickClose ~= nil then
                    local guideModel = GameModules.ModelMgr:GetModel(EModelType.Guide)
                    if not guideModel:GetIsGuide() then
                        topView:OnClickClose()
                    end
                end
            end
        end
    end
    self:CheckTimeTrigger();
    --if csharp.Application.isMobilePlatform == true then
    --    local delta = Time.unscaledDeltaTime;
    --    self.timeLeft = self.timeLeft - delta;
    --    self.accum = self.accum + 1.0 / delta;
    --    self.frames = self.frames+1;
    --
    --    if self.timeLeft <= 0 then
    --        local fps = self.accum / self.frames;
    --        print("当前帧率:" , fps);
    --        self.timeLeft = self.updateInterval;
    --        self.accum = 0;
    --        self.frames = 0;
    --    end
    --end
end

function UIManager:Release()

end

function UIManager:GetNodeTransByLayer(layer)
    return self.uiLayerTab[layer]
end

function UIManager:GetCamera()
    return self.uiCamera
end

function UIManager:GetSpineNode()
    return self.spineNode
end

--[[
    spineCamera上的RenderTexture
]]
function UIManager:GetSpineCamraRT()
    if self.spineCameraRT == nil then
        local ScreenBound = DeviceManager.GetScreenBound()
        self.spineCameraRT = csharp.RenderTexture.New(ScreenBound.size.x, ScreenBound.size.y, 24)
        self.spineCamera.targetTexture = self.spineCameraRT
    end

    return self.spineCameraRT
end

function UIManager:ShowSpineNode(b)
    self.spineNode:SetActive(b)
end

--[[
    def: UIHelper文件里面定义的UIViewDef
]]
function UIManager:ShowViewAsync(def, ...)
    local viewName = def.viewName
    local viewPath = def.viewPath
    if viewName == nil or viewPath == nil then
        logError("ShowViewAsync viewName or viewPath = is nil %s:%s", viewName, viewPath)
        return
    end 

    local tmpLuaView = self.luaViewName2View[viewName]
    if tmpLuaView == nil then
        local tmpFullName = viewPath.."/"..viewName
        local tmpViewType = require(tmpFullName)

        if tmpViewType == nil then
            logError("UIManager:ShowViewAsync NotFound! viewPath = %s", tmpFullName)
        end

        tmpLuaView = tmpViewType.new()
        if def.viewLayer ~= nil then
            tmpLuaView:SetUILayer(def.viewLayer)
        end
        local tmpParentTrans = self.uiLayerTab[def.viewLayer or UILAYER.DEFUALT]
        tmpLuaView:SetParent(tmpParentTrans or self.default_ui_trans)
        self.luaViewName2View[viewName] = tmpLuaView
    end

    if not tmpLuaView then
        return
    end

    --动态层级必须先于窗口加载、层级登记及排序确定。
    if tmpLuaView.GetShowLayer then
        local layer = tmpLuaView:GetShowLayer()
        tmpLuaView:SetUILayer(layer)
        tmpLuaView:SetParent(self.uiLayerTab[layer])
    end

    if def.weekly_pop_layer then
        tmpLuaView:SetUILayer(def.weekly_pop_layer)
        tmpLuaView:SetParent(self.uiLayerTab[def.weekly_pop_layer])
    end

    local prefabName = def.prefabName
    if prefabName ~= nil then
        tmpLuaView:SetPrefabName(prefabName)
    end
    tmpLuaView:SetViewName(viewName)
    tmpLuaView:SetIsFullScreen(def.fullScreen)
    -- local prefabPaths
    -- local prefabName = def.prefabName
    -- if prefabName ~= nil then
    --     prefabPaths = {}
    --     prefabPaths[1] = EResType.UI .. "/" .. prefabName
    --     tmpLuaView:SetPrefabName(prefabName)
    -- end
    -- if def.viewLayer ~= nil then
    --     tmpLuaView:SetUILayer(def.viewLayer)
    -- end

    -- local childDefs = UIPreloadDef[def]
    -- if childDefs ~= nil then
    --     for _, def in ipairs(childDefs) do
    --         if def ~= nil and def.prefabName ~= nil then
    --             if prefabPaths == nil then
    --                 prefabPaths = {}
    --             end
    --             table.insert(prefabPaths, EResType.UI .. "/" .. def.prefabName)
    --         end
    --     end
    -- end
    -- if prefabPaths == nil then
    --     self:OnLoadFinish(def, true, ...)
    -- else
    --     self.asyncLoadViews[def] = def
    --     self.maksPanelGo:SetActive(true)
    --     UIViewHelper.LoadViewAsync(prefabPaths, self.OnLoadFinish, self, def, ...)
    -- end

    self:ShowView(def, ...)
end

-- function UIManager:OnLoadFinish(def, result, ...)
--     self.maksPanelGo:SetActive(false)
--     if result then
--         if self.asyncLoadViews[def] ~= nil then
--             self.asyncLoadViews[def] = nil
--             self:ShowView(def, ...)
--         end
--     else
--         self.asyncLoadViews[def] = nil
--         logError("load result is false. %s", result)
--     end
-- end

--[[
    def: UIHelper文件里面定义的UIViewDef,
    外部不要调用，请直接使用 ShowViewAsync
]]
function UIManager:ShowView(def, ...)
    local viewName = def.viewName
    local viewPath = def.viewPath
    if viewName == nil or viewPath == nil then
        logError("viewName or viewPath = is nil %s:%s", viewName, viewPath)
        return
    end 

    

    local tmpLuaView = self.luaViewName2View[viewName]

    if tmpLuaView == nil then
        logError("will not come in ?")
        return
    end

    if not tmpLuaView then
        return
    end

    local tmpLayer = tmpLuaView.ViewLayer or UILAYER.DEFUALT
    local tmpShowingViews = self.uiLayer2ShowingViews[tmpLayer]

    if not tmpShowingViews then
        tmpShowingViews = {}
        self.uiLayer2ShowingViews[tmpLayer] = tmpShowingViews
    end

    -- 有些ui可能是自己close的、所以在打开同类型的view、先检查是否列表是否要清空及重置排序号
    for i = #tmpShowingViews , 1 , -1 do
        if not tmpShowingViews[i].IsShow then
            table.remove(tmpShowingViews, i)
        end
    end

    if #tmpShowingViews == 0 then
        self.ui_layer_order_tab[tmpLayer] = start_order
    end

    if not tmpLuaView.IsShow then
        table.insert(tmpShowingViews, tmpLuaView)
    end
    
    local tmpCurrOrder = self.ui_layer_order_tab[tmpLayer] + order_between_view
    self.ui_layer_order_tab[tmpLayer] = tmpCurrOrder
    tmpLuaView:SetSortOrder(tmpCurrOrder)

    --region 已经显示的移除旧索引
    local removeIndex = nil
    for i, v in ipairs(self.viewsQueue) do
        if v.def == def then
            removeIndex = i
            break
        end
    end
    if removeIndex ~= nil then
        table.remove(self.viewsQueue, removeIndex)
    end
    --endregion
    ---加入队列
    table.insert(self.viewsQueue, { def = def, view = tmpLuaView })

    if tmpLuaView.Show ~= nil then
        tmpLuaView:Show(...)
    end
end

function UIManager:IsNearTopView(name)
    local count = 0
    for i = #self.viewsQueue, 1, -1 do
        local info = self.viewsQueue[i]
        local viewName = info.def.viewName
        if viewName == UIViewDef.MatchingStatus.viewName or viewName == UIViewDef.GameLogoTag.viewName or viewName == UIViewDef.LiveModelTag.viewName or viewName == UIViewDef.GMNew.viewName then
        else
            count = count + 1
        end
        if viewName == name then
            break
        end
    end
    return count == 1
end


function UIManager:AddLayerOrder( tmpLayer )
    if tmpLayer ~= nil then
        local tmpCurrOrder = self.ui_layer_order_tab[tmpLayer] + order_between_view
        return tmpCurrOrder
    end
    return start_order
end

function UIManager:ActiveView(viewName,state)
    local tmpLuaView = self.luaViewName2View[viewName]
    if tmpLuaView == nil then
        return
    end
    if tmpLuaView.ActiveView ~= nil then
        tmpLuaView:ActiveView(state);
    end
end

function UIManager:CloseView(viewName)
    local tmpLuaView = self.luaViewName2View[viewName]

    if tmpLuaView == nil then
        return
    end

    local def = UIViewDef[viewName]
    if def ~= nil and self.asyncLoadViews[def] ~= nil then
        self.asyncLoadViews[def] = nil
        if not next(self.asyncLoadViews) then
            self.maksPanelGo:SetActive(false)
        end
        return
    end

    local tmpLayer = tmpLuaView.ViewLayer or UILAYER.DEFUALT
    local tmpShowingViews = self.uiLayer2ShowingViews[tmpLayer]

    if tmpShowingViews then
        for i = #tmpShowingViews , 1 , -1 do
            if tmpShowingViews[i] == tmpLuaView then
                table.remove(tmpShowingViews, i)
            end
        end

        if #tmpShowingViews == 0 then
            self.ui_layer_order_tab[tmpLayer] = start_order
        end
    end

    if tmpLuaView.Close ~= nil then
        tmpLuaView:Close()
    end
end

function UIManager:CloseAll()
    for _, v in pairs(self.luaViewName2View) do
        v:Close()
    end
    self.asyncLoadViews = {}
    self.maksPanelGo:SetActive(false)
end

function UIManager:CloseAllBut(exceptViewName,exceptViewName2,exceptViewName3)
    for k, v in pairs(self.luaViewName2View) do
        if k ~= exceptViewName and k ~= exceptViewName2 and k ~= UIViewDef.GMNew.viewName and k ~= exceptViewName3 then
            v:Close()
        end
    end
    self.asyncLoadViews = {}

    local def = UIViewDef[exceptViewName]
    local exceptDef
    if def ~= nil and self.asyncLoadViews[exceptViewName] ~= nil then
        exceptDef = def
    end

    if exceptDef ~= nil then
        self.asyncLoadViews[exceptDef] = exceptDef
    else
        self.maksPanelGo:SetActive(false)
    end

    if exceptViewName2 ~= nil then
        def = UIViewDef[exceptViewName2]
        exceptDef = nil;
        if def ~= nil and self.asyncLoadViews[exceptViewName2] ~= nil then
            exceptDef = def
        end

        if exceptDef ~= nil then
            self.asyncLoadViews[exceptDef] = exceptDef
        else
            self.maksPanelGo:SetActive(false)
        end
    end
    
    if exceptViewName3 ~= nil then 
        def = UIViewDef[exceptViewName3]
        exceptDef = nil;
        if def ~= nil and self.asyncLoadViews[exceptViewName3] ~= nil then
            exceptDef = def
        end
        if exceptDef ~= nil then
            self.asyncLoadViews[exceptDef] = exceptDef
        else
            self.maksPanelGo:SetActive(false)
        end
    end
end

function UIManager:FindView(viewName)
    local tmpLuaView = self.luaViewName2View[viewName]

    return tmpLuaView
end

function UIManager:IsViewShow(viewName)
    local tmpLuaView = self.luaViewName2View[viewName]

    if tmpLuaView then
        return tmpLuaView:IsShowed()
    end

    return false
end

function UIManager:ShowMask(b,isblack)
    self.maksPanelGo:SetActive(b)
    if isblack and self.MaskImg then
        self.MaskImg.color = Color.New(0,0,0,1)
    else
        if self.MaskImg then
            self.MaskImg.color = Color.New(0,0,0,0)
        end
    end
end

function UIManager:OnUpdateLanguage()
    for _, v in pairs(self.luaViewName2View) do
        if v:IsShowed() then
            v:OnUpdateLanguage()
        end
    end
end

function UIManager:GetShowedView()
    return self.luaViewName2View
end

function UIManager:OnViewClose(viewName)
    local closeView = self.luaViewName2View[viewName]
    if closeView == nil then
        return
    end
    local removeIndex = nil
    for i, v in ipairs(self.viewsQueue) do
        if v.view == closeView then
            removeIndex = i
            break
        end
    end
    if removeIndex ~= nil then
        table.remove(self.viewsQueue, removeIndex)
    end
end

function UIManager:GetStartOrder()
    return start_order
end

return UIManager