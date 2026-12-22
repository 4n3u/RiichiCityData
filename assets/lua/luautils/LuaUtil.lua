LuaUtil = {}

--[[    UI粒子缩放
]]
local designWidth = 1920 --开发时分辨率宽
local designHeight = 1080 --开发时分辨率高
local designScale = designWidth / designHeight
local scaleRate = csharp.Screen.width / csharp.Screen.height
local rateW = designWidth / csharp.Screen.width
local rateH = designHeight / csharp.Screen.height

function LuaUtil.ScaleUIParticle(go, is_only_ipad)
    if scaleRate < designScale then
        --主要是适配IPAD
        local scaleFactor = scaleRate / designScale
        UIUtility.ScaleParticles(go, scaleFactor)
    elseif scaleRate > designScale then
        if is_only_ipad then
            return
        end

        local canvas_size = UIManager.GetCanvasSize()
        --logWarn("SCAL X = %s, Y = %s", canvas_size.x / designWidth, canvas_size.y / designHeight)
        UIUtility.ScaleParticlesWithSize(go, canvas_size.x / designWidth, 1, canvas_size.y / designHeight)
    end
end

-- 客户端座位映射表，服务器ID对应客户的座位顺序表
local seatMapping = {
    [1] = {1, 2, 3, 4},
    [2] = {1, 2, 3, 4},
    [3] = {4, 3, 2, 1},
    [4] = {4, 3, 2, 1}
}

function LuaUtil.GetSeatMapping(my_chairid)
    return seatMapping[my_chairid]
end

function LuaUtil.GetSeatIDByChairID(my_chairid, chair_id)
    local mapping = seatMapping[my_chairid]
    if mapping == nil then
        return -1
    end
    for i, v in ipairs(mapping) do
        if chair_id == v then
            return i
        end
    end
end

function LuaUtil.GetChairIDBySeatID(my_chairid, seat_id)
    local mapping = seatMapping[my_chairid]
    if mapping == nil then
        return -1
    end

    for i, v in ipairs(mapping) do
        if seat_id == i then
            return v
        end
    end
end

function LuaUtil.GetOrAddComponent(trans, type)
    return csharp.UIUtility.GetOrAddComponent(trans, type)
end

--suffix1:万 (w)  suffix2：亿(y)
function LuaUtil.GetNumberShowStr(n, suffix1, suffix2)
    if n < 10000 then
        return tostring(n)
    end

    if suffix1 == nil then
        suffix1 = "万"
    end

    --小鱼100W显示2位小数
    if n >= 10000 and n < 1000000 then
        local num = n / 10000
        local t1, t2 = math.modf(num)
        --小数点后面为0
        if t2 <= 0 then
            return string.format("%d%s", num, suffix1)
        end
        --小数最后一位是否为0
        --float精度问题
        local num2 = math.floor(t2 * 100 + 0.5)
        local t3, t4 = math.modf(num2 / 10)
        if t4 <= 0 then
            return string.format("%0.1f%s", num, suffix1)
        end

        return string.format("%0.2f%s", num, suffix1)
    end

    --超过【百万】后，则显示为XXX万（去除小数点）
    if n >= 1000000 and n < 100000000 then
        return string.format("%d%s", n / 10000, suffix1)
    end

    if suffix2 == nil then
        suffix2 = "亿"
    end

    --超过【亿】后，X.XX亿（小数点后保留两位，向下取整）
    if n >= 100000000 and n < 10000000000 then
        local num = n / 100000000
        local t1, t2 = math.modf(num)
        --小数点后面为0
        if t2 <= 0 then
            return string.format("%d%s", num, suffix2)
        end

        --小数最后一位是否为0
        --精度问题
        local num2 = math.floor(t2 * 100 + 0.5)
        local t3, t4 = math.modf(num2 / 10)
        if t4 <= 0 then
            return string.format("%0.1f%s", num, suffix2)
        end

        return string.format("%0.2f%s", num, suffix2)
    end

    --超过【百亿】后，XXXX亿（去除小数点）
    if n >= 10000000000 then
        return string.format("%d%s", n / 100000000, suffix2)
    end

    return "?"
end

function LuaUtil.Pos2DTo3D(camera2D, camera3D, pos2D, z)
    local outpos2D = camera2D:WorldToScreenPoint(pos2D)
    outpos2D.z = z
    local outPs = camera3D:ScreenToWorldPoint(outpos2D)
    return outPs
end

function LuaUtil.Pos3DTo2D(camera3D, camera2D, pos3D, z)
    local outpos2D = camera3D:WorldToScreenPoint(pos3D)
    outpos2D.z = z
    local outPs = camera2D:ScreenToWorldPoint(outpos2D)
    return outPs
end

--把屏幕外坐标转换成屏幕内坐标
function LuaUtil.ChangeToScreenPos(camera, pos)
    local screenpos = camera:WorldToScreenPoint(pos)
    local ScreenBound = DeviceManager.GetScreenBound()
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
function LuaUtil.RandomScreenPos(camera, num)
    local ScreenBound = DeviceManager.GetScreenBound()
    local posx = {}
    local posy = {}
    local pos = {}
    for i = 1, num do
        posx[i] = math.random(math.floor(ScreenBound.right * 1 / 8), math.floor(ScreenBound.right * 7 / 8))
        posy[i] = math.random(math.floor(ScreenBound.top * 1 / 8), math.floor(ScreenBound.top * 7 / 8))
    end
    for i = 1, num do
        local Vec = camera:ScreenToWorldPoint(Vector3(posx[i], posy[i], 0))
        table.insert(pos, Vec)
    end
    return pos
end

function LuaUtil.GetTypeByReflect(string_type)
    require "tolua.reflection"
    tolua.loadassembly("UnityEngine.UI")
    return tolua.findtype(string_type)
end

function LuaUtil.RaycastColiider(camera3d, layerNames)
    local hit = RaycastHit.New()
    local screenPos

    local camera3d = camera3d
    local layerNames = layerNames

    if csharp.Application.isMobilePlatform then
        if Input.touchCount <= 0 then
            return
        end
        screenPos = csharp.Input.GetTouch(0).position
    else
        screenPos = csharp.Input.mousePosition
    end

    local flag, hit =
    UnityEngine.Physics.Raycast(camera3d:ScreenPointToRay(screenPos), nil, 5000, LayerMask.GetMask(layerNames))

    if flag then
        return hit.collider.gameObject
    end
end

function LuaUtil.GetFishNetGoldCount(data)
    if data.fishes then
        local amount = 0
        for k, v in pairs(data.fishes) do
            amount = amount + (v.score * data.factor)
        end
        if data.add_gold then
            amount = amount + data.add_gold
        end
        return amount
    else
        return 0
    end
end

-- 打乱数组元素
function LuaUtil.messup(t)
    for i = #t, 2, -1 do
        local j = math.random(i - 1)
        t[i], t[j] = t[j], t[i]
    end
    return t
end

--获取一个n, m之间的随机序列,c:序列总数
function LuaUtil.GetRandList(n, m, c)
    local map = {}
    local list = {}
    for i = 1, c do
        local r = math.random(n, m)
    end
end

--更新随机种子
function LuaUtil.UpdateRandomSeed()
    math.randomseed(os.time())
    --math.randomseed(tostring(os.time()):reverse():sub(1, 6))
end

function LuaUtil.GetFilePath(filename)
    return string.match(filename, "^(.*)/") -- 捕获最后一个 "/" 之前的部分 就是我们最终要的目录部分
	--return string.match(filename, "(.+)/") --*nix system
	--return string.match(filename, “(.+)\\[^\\]*%.%w+$”) — windows
end

--获取文件名
function LuaUtil.GetFileName(filename)
    local split_arr = string.split(filename, '/')
    return split_arr[#split_arr]
	--return string.match(filename, "/(.*)$") -- *nix system
	--return string.match(filename, “.+\\([^\\]*%.%w+)$”) — *nix system
end


function LuaUtil.GetDirectorDuration(go)
    local director = go:GetComponentInChildren(typeof(UnityEngine.Playables.PlayableDirector))
    if director ~= nil then
        return director.duration
    end
    return 0
end


function LuaUtil.RandomStr(len)
    math.randomseed(Time.realtimeSinceStartup)
    local rankStr = ""
    for i=1,len do
        local randNum = math.random(1,3)
        if randNum==1  then
            randNum=string.char(math.random(0,26)+65)
        elseif randNum==2 then
            randNum=string.char(math.random(0, 26) + 97)
        else
            randNum=math.random(0,9)
        end
        rankStr=rankStr..randNum
    end
    return rankStr
end

function LuaUtil.CheckEmail(email_str)
    if not email_str then
        return false
    end

    if (email_str:match("[A-Za-z0-9%.%%%+%-]+@[A-Za-z0-9%.%%%+%-]+%.%w%w%w?%w?")) then
        return true
    else
        return false
    end
end

function LuaUtil.ReplaceSpace(s)
    if LocalizationUtil.GetLanguage() == LanguageType.English then
        return (string.gsub(s, " ", "\u{00A0}"))
    else
        return s
    end
end

--替换换行字符串
function LuaUtil.ReplaceSpaceComplete(s)
    return (string.gsub(s, " ", "\u{00A0}"))
end

--是否含有中文字符串
function LuaUtil.HasChineseStr(str)
 
    local l = #string.gsub(str, "[^\128-\191]", "")
    return l ~= 0
end

function LuaUtil.NumToStr(num)
    local n1, n2 = math.modf(num)
    if n2 == 0 then
        return tostring(n1)
    end
    return tostring(num)
end

--[[
    类型C# String.Format支持{0}， {1}形式的参数
]]
function LuaUtil.StringFormat(s, ...)
    if ... == nil then
        return s
    end
    local params = {...}
    for k, v in ipairs(params) do
        local pattern = string.format("{%s}", k - 1)
        s = string.gsub(s, pattern, v, 1)
    end
    return s
end

function LuaUtil.StringFormat2(s, params)
    if params == nil then
        return s
    end
    for k, v in ipairs(params) do
        local pattern = string.format("{%s}", k - 1)
        s = string.gsub(s, pattern, v, 1)
    end
    return s
end

return LuaUtil
