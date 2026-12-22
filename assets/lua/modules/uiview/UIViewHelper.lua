

UIViewHelper = {}
local this = UIViewHelper
local unpack = unpack
local maxn = table.maxn
local csharp = csharp
local cahce_view_go_tab = {}

function UIViewHelper.SetLoadViewHandle(loadHandle)
    log("UIViewHelper.SetLoadViewHandle -> %s", type(loadHandle))
    this.loadHandle = loadHandle
end

function UIViewHelper.SetUnLoadViewHandle(unloadHandle)
    this.unloadHandle = unloadHandle
end

function UIViewHelper.LoadView(viewObjName)
    if this.loadHandle then
        return this.loadHandle(nil, EResType.UI, viewObjName)
    else
        logError("UIViewHelper.LoadHandle Is Nil!")
    end

    return nil
end

function UIViewHelper.UnLoadView(viewObjName)
    if this.unloadHandle then
        this.unloadHandle(nil, EResType.UI, viewObjName)
    else
        logError("UIViewHelper.unloadHandle Is Nil!")
    end
end

--[[
    支持预加载
]]
function UIViewHelper.LoadViewGo(viewObjName, parentTrans)
    local tmpGo = cahce_view_go_tab[viewObjName]
    if not FunctionUtil.IsNil(tmpGo) then
        cahce_view_go_tab[viewObjName] = nil
        tmpGo:SetActive(true)
        FunctionUtil.setParent(tmpGo, parentTrans)
    else
        local tmpPrefab = UIViewHelper.LoadView(viewObjName)
        if not tmpPrefab then
            logError("UIViewBase not load prefab -> %s", viewObjName)
            return
        end
        tmpGo = FunctionUtil.newObject(tmpPrefab, parentTrans)
    end
    return tmpGo
end

function UIViewHelper.PreloadViweGo(ui_view_def)
    local viewObjName = ui_view_def.prefabName
    local tmpPrefab = UIViewHelper.LoadView(viewObjName)
    if not tmpPrefab then
        logError("UIViewBase not load prefab -> %s", viewObjName)
        return
    end
    local tmpGo = FunctionUtil.newObject(tmpPrefab)
    tmpGo:SetActive(false)
    cahce_view_go_tab[viewObjName] = tmpGo
end

function UIViewHelper.LoadViewAsync(viewObjNames, onFinish, handler, viewDef, ...)
    local files = csharp.AssetsDownload.GetDownloadBundles(viewObjNames)
    if files == nil or files.Count <= 0 then
        onFinish(handler, viewDef, true, ...)
        return
    end

    local args

    local download_success
    local download_failed
    if ... == nil then
        download_success = function()
            onFinish(handler,viewDef, true)
        end
        download_failed = function()
            onFinish(handler, viewDef, false)
        end
    else
        local args = {...}
        download_success = function()
            onFinish(handler, viewDef, true, unpack(args, 1, maxn(args)))
        end
        download_failed = function()
            onFinish(handler, viewDef, false, unpack(args, 1, maxn(args)))
        end
    end 
    
    local downloadComp = csharp.Download.ResDownloadComp.Get()
    downloadComp.updateVersionFile = true
    --downloadComp:SetConcurrentCount(10)
    --只下载，不解压(在进房的时候解压)
    --downloadComp.isSkipCompress = true
    --downloadComp.onStartDownload = _M.on_start
    --downloadComp.onStartCompress = _M.on_start_compress
    downloadComp.onFinished = download_success
    downloadComp.onDownloadFailed = download_failed
    downloadComp.onVerifyFailed = download_failed
    downloadComp.onCompressFailed = download_failed
    downloadComp:DownloadWithFiles(files)
end

local SortingLayer = UnityEngine.SortingLayer
local ui_layer_id_tab = {
    [UILAYER.UI_FISHCOMBAT] = SortingLayer.NameToID("UI_FISHCOMBAT"),
    [UILAYER.UI_COMBAT] = SortingLayer.NameToID("UI_COMBAT"),
    [UILAYER.OPERATE] = SortingLayer.NameToID("OPERATE"),
    [UILAYER.BOTTOM] = SortingLayer.NameToID("BOTTOM"),
    [UILAYER.DEFUALT] = SortingLayer.NameToID("DEFUALT"),
    [UILAYER.MIDLE] = SortingLayer.NameToID("MIDLE"),
    [UILAYER.FX_MIDLE] = SortingLayer.NameToID("FX_MIDLE"),
    [UILAYER.TOP] = SortingLayer.NameToID("TOP"),
    [UILAYER.NOTICE] = SortingLayer.NameToID("NOTICE"),
    [UILAYER.FX_NOTICE] = SortingLayer.NameToID("FX_NOTICE")
}

function UIViewHelper.UpdateRenderOrderAndLayer(viewGo, uiOrder, uiLayer)
    uiOrder = uiOrder or 0
    uiLayer = uiLayer or 0
    local tmpUILayerID = ui_layer_id_tab[uiLayer] or 0
    local tmpTopOrder = csharp.Util.UpdateRenderOrderAndLayer(viewGo, tmpUILayerID, uiOrder, true)
    csharp.Util.UpdateEffectLoaderLayerAndOrder(viewGo, tmpUILayerID, tmpTopOrder + 1)

    return tmpTopOrder
end

function UIViewHelper.UpdateRenderOrder(viewGo, uiOrder)
    uiOrder = uiOrder or 0
    local tmpTopOrder = csharp.Util.UpdateRenderOrder(viewGo, uiOrder, true)
    csharp.Util.UpdateEffectLoaderOrder(viewGo, tmpTopOrder)

    return tmpTopOrder
end

function UIViewHelper.GetLayerIDByUILayer(uiLayer)
    return ui_layer_id_tab[uiLayer]
end

return UIViewHelper