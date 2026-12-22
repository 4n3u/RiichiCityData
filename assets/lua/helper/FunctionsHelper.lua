--[[    Copyright(c) LanwuGame
    Creator     : lgb
    Date        : 5/23/2020 6:26:23 PM
    Comment: 对常用方法的处理
]]
FunctionsHelper = {}
local M = FunctionsHelper

--把屏幕外坐标转换成屏幕内坐标
function FunctionsHelper.ChangeToScreenPos(camera, pos)
    local ScreenBound = DeviceManager.GetScreenBound()
    local screenpos = camera:WorldToScreenPoint(pos)
    local posx = screenpos.x
    local posy = screenpos.y
    if screenpos.x > ScreenBound.right * 7 / 8 then
        posx = ScreenBound.right * 7 / 8
    elseif screenpos.x < ScreenBound.left then
        posx = ScreenBound.left + ScreenBound.right * 1 / 8
    end
    if screenpos.y > ScreenBound.top * 7 / 8 then
        posy = ScreenBound.top * 7 / 8
    elseif screenpos.y < ScreenBound.bottom then
        posy = ScreenBound.bottom + ScreenBound.top * 1 / 8
    end
    
    return camera:ScreenToWorldPoint(Vector3(posx, posy, screenpos.z))
end

--屏幕内随机坐标
function FunctionsHelper.RandomScreenPos(camera, num)
    local ScreenBound = DeviceManager.GetScreenBound()
    local posx = {}
    local posy = {}
    local pos = {}
    math.randomseed(tostring(os.time()):reverse():sub(1, 7))
    for i = 1, num * 2 do
        if i <= num then
            posx[i] = math.random(math.floor(ScreenBound.right * 1 / 8), math.floor(ScreenBound.right * 7 / 8))
        else
            posy[i - num] = math.random(math.floor(ScreenBound.top * 1 / 8), math.floor(ScreenBound.top * 7 / 8))
        end
    end
    for i = 1, num do
        local Vec = camera:ScreenToWorldPoint(Vector3(posx[i], posy[i], 0))
        table.insert(pos, Vec)
    end
    return pos
end

-- 拉伸ui
function FunctionsHelper.StrenchUI(obj, ignore)
    local ScreenBound = DeviceManager.GetScreenBound()
    if obj and obj.transform then
        local screenRatio = ScreenBound.screenRatio
        -- log("sreench ui %s, %s", screenRatio.x, screenRatio.y)
        if screenRatio.x > screenRatio.y then
            if ignore == "x" then
                return
            end

            obj.transform.localScale = Vector3(screenRatio.x, 1, 1)
        else
            if ignore == "y" then
                return
            end

            obj.transform.localScale = Vector3(1, screenRatio.y, 1)
        end
    end
end

--拉伸ui Plane
function FunctionsHelper.StrenchUIPlane(obj)
    local ScreenBound = DeviceManager.GetScreenBound()
    if obj and obj.transform then
        local screenRatio = ScreenBound.screenRatio
        if screenRatio.x > screenRatio.y then
            obj.transform.localScale = Vector3(screenRatio.x, screenRatio.x, 1)
        else
            obj.transform.localScale = Vector3(screenRatio.y, screenRatio.y, 1)
        end
    end
end

--设置物品图片 -- id 为物品id
function FunctionsHelper.SetItemIconById(image, id, sprLoader)
    if sprLoader == nil or sprLoader.Load == nil then
        logError("SetItemIconById sprLoader is nil!")
        return
    end

    local itemData = Configuration.item[id]

    if (itemData and itemData.icon) then
        image.sprite = sprLoader:Load("sprite", itemData.icon)
    end
end

--UIView 设置物品图片 -- id 为物品id
function FunctionsHelper.UIViewSetItemIconById(viewTable, image, id)
    local itemData = Configuration.item[id]
    if (itemData and itemData.icon) then
        image.sprite = GameModules.ResMgr:UILoadSprite(viewTable, EResType.Icon_Item, itemData.icon)
    end
end

-- 下载图片
function FunctionsHelper.LoadImage(url, img, default)
    log("下载图片%s", url)
    local co
    if url == nil or url == "" then
        img.sprite = default
    else
        if not img then
            return
        end

        co = HttpUtil.downImage(
                url,
                function(tex)
                    if FunctionUtil.IsNil(img) or FunctionUtil.IsNil(img.gameObject) then
                        return
                    end
                    if tex and img then
                        if type(tex) == "table" and next(tex) == nil then
                            return
                        end
                        local sprite = Util.Texture2Sprite(tex)
                        img.sprite = sprite
                    else
                        img.sprite = default
                    end
                end
        )
    end
    return co
end

--创建RawImage
function FunctionsHelper.CreateRawImage(oCamera, oRawImg)
    if not oCamera or not oRawImg then
        return
    end
    local camera = oCamera.transform:GetComponent("Camera")
    local rawImg = oRawImg.transform:GetComponent("RawImage")
    rawImg.gameObject:SetActive(true)

    local nHeight = 1080
    local nWidth = 1920
    local screenRatio = DeviceManager.GetScreenRatio()
    if screenRatio.x > screenRatio.y then
        nWidth = screenRatio.x * 1920
    else
        nHeight = screenRatio.y * 1080
    end
    camera.targetTexture = UnityEngine.RenderTexture.New(nWidth, nHeight, 0)
    rawImg.texture = camera.targetTexture
    oRawImg:GetComponent("RectTransform").sizeDelta = Vector3(nWidth, nHeight, 0)
end

---一些公用的初始方法
function FunctionsHelper.OnInitItem(self, itemGo)
    local item_info = {}
    local elemsBinder = CommonHelper.GetUIElemBinder(itemGo)
    item_info.itemGo = itemGo
    item_info.elemsBinder = elemsBinder
    return item_info
end

function M.ScrollRectScrollTo(scroll_rect, idx, count)
    if count <= 0 then
    end
    idx = idx - 1
    if idx < 0 then
        idx = 0
    end
    if idx > count then
        idx = count
    end
    if scroll_rect == nil then
        logError("SimpleListView ScrollTo scrollrect is nil")
        return
    end
    local normal_pos = idx / count
    if scroll_rect.vertical then
        scroll_rect.verticalNormalizedPosition = 1 - normal_pos
        --local pos = scroll_rect.normalizedPosition
        --scroll_rect.normalizedPosition = cache_vec2:Set(normal_pos, pos.y)
    end
    if scroll_rect.horizontal then
        scroll_rect.horizontalNormalizedPosition = 0
    end
end

return FunctionsHelper