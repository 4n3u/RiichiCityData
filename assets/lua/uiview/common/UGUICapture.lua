--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2026/12/01
    Comment     : 将完整UGUI节点生成长图，不受原ScrollRect裁剪或滚动位置影响。
]]
local M = {}

function M.Capture(root,hide_paths)
    local clone,camera_go,texture
    local ok,err = pcall(function()
        local source_canvas = root:GetComponentInParent(typeof(UnityEngine.Canvas))
        clone = FunctionUtil.newObject(root.gameObject)
        local rect = clone:GetComponent("RectTransform")
        local width,height = math.floor(root.rect.width + 0.5),math.floor(root.rect.height + 0.5)
        rect.sizeDelta = Vector2.New(width,height)
        rect.pivot = Vector2.New(0.5,0.5)
        rect.localScale = Vector3.New(1,1,1)
        rect.position = Vector3.New(100000,100000,0)
        rect.localEulerAngles = Vector3.New(0,0,0)
        for _,path in ipairs(hide_paths or {}) do
            local child = rect:Find(path)
            if child then child.gameObject:SetActive(false) end
        end
        camera_go = csharp.GameObject.New("UGUICaptureCamera")
        local camera = camera_go:AddComponent(typeof(UnityEngine.Camera))
        camera.enabled = false
        camera.orthographic = true
        camera.orthographicSize = height / 2
        camera.aspect = width / height
        camera.nearClipPlane,camera.farClipPlane = 0.1,1000
        camera.cullingMask = 2 ^ clone.layer
        camera.clearFlags = UnityEngine.CameraClearFlags.SolidColor
        camera.backgroundColor = Color.New(1,1,1,1)
        camera_go.transform.position = Vector3.New(100000,100000,-100)
        local canvas = clone:AddComponent(typeof(UnityEngine.Canvas))
        require "tolua.reflection"
        tolua.loadassembly("UnityEngine.UIModule")
        local mode_type = typeof("UnityEngine.RenderMode")
        local field = tolua.getfield(mode_type,"WorldSpace")
        canvas.renderMode = field:Get(tolua.createinstance(mode_type))
        field:Destroy()
        canvas.worldCamera = camera
        canvas.additionalShaderChannels = source_canvas.additionalShaderChannels
        UnityEngine.Canvas.ForceUpdateCanvases()
        texture = csharp.ScreenCaptureComp.CaptureWithCamera(camera,width,height)
    end)
    if clone then clone:SetActive(false);FunctionUtil.destroy(clone) end
    FunctionUtil.destroy(camera_go)
    if not ok then logError("UGUICapture: %s",err);return nil end
    return texture
end

return M
