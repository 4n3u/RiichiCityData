--[[    远程的图片资源下载管理
    下载下来后会有缓存
]]
RemoteResLoadMgr = {}
local this = RemoteResLoadMgr
local unpack = unpack

--记录所有资源下载时间
local res_download_time_tab = {}
local res_download_time_key = "res_download_time_key"
--为了方便后面图片的热更新，记录下当前图片的更新时间
local DynamicResUpdateTime = {
--["dynamic_tex#dynamic_texture#laba_rule_des_4_2.jpg"] = os.time({year = 2019, month = 8, day = 7, hour = 0, min = 0, sec = 0}),
}

function RemoteResLoadMgr.Init()
    local json_data = CryptoPrefs.GetString(res_download_time_key, "")
    if json_data == "" then
        res_download_time_tab = {}
    else
        logWarn("RemoteResloadMgr init json_data = %s", json_data)
        res_download_time_tab = Json.decode(json_data)
        for _, save_time in pairs(res_download_time_tab) do
            res_download_time_tab[_] = tonumber(save_time)
        end
    end

end

local function SaveDownloadTime()
    local json_str = Json.encode(res_download_time_tab)
    CryptoPrefs.SetString(res_download_time_key, json_str)
end

--[[    检测是否有更新
    return true 有更新 需要重新下载
]]
local function CheckUpdateTime(save_path_key)
    -- body
    local need_update = false
    local update_time = DynamicResUpdateTime[save_path_key]
    if update_time ~= nil then
        local download_time = res_download_time_tab[save_path_key]
        if download_time == nil then
            --出错了? 强制刷新
            need_update = true
            logWarn("CheckUpdateTime download_time is nil sava_path = %s", save_path_key)
        else
            if download_time < update_time then
                need_update = true
                logWarn("CheckUpdateTime need_update download_time = %s, update_time = %s", download_time, update_time)
            end
        end
    end

    return need_update
end
--
--[[正在下载中的图片
 url -> handles
]]
local loading_img_tab = {}



local function downImageCor(url, backFunc, loading_info)
    -- log("downImage url: "..url)
    if url and url ~= "" then
        local www = UnityEngine.WWW(System.Uri.EscapeUriString(url))
        coroutine.www(www)
        if www.error == nil and www.texture then
            --backFunc(www.texture)
            --Util.GeTexByData(www.bytes)
            backFunc(www.bytes, loading_info)
        else
            logError("load url = %s error = %s", url, www.error)
        end
    end
end

local function downImage(url, backFunc, loading_info)
    local co = coroutine.start(downImageCor, url, backFunc, loading_info)
    return co
end

local mask_bg_color = Color(0, 0, 0, 0.5)

function RemoteResLoadMgr.LoadImage(url, call_back_fun, ...)
    --先从缓存里面找
    local split_arr = string.split(url, '/')
    local len = #split_arr
    local cache_name = split_arr[len]
    local cache_dir = split_arr[len - 1]
    Util.CreateDir(string.format("%s/dynamic_tex/%s/", Util.DataPath, cache_dir))
    local save_path = "dynamic_tex/" .. cache_dir .. "/" .. cache_name
    local save_path_key = "dynamic_tex#" .. cache_dir .. "#" .. cache_name
    local bytes = Util.LoadData(save_path)
    if bytes ~= nil then
        -- 检测是否有更新
        if not CheckUpdateTime(save_path_key) then
            --直接load
            local tex = Util.GeTexByData(bytes)
            if call_back_fun ~= nil then
                logWarn("RemoteResLoadMgr.LoadImage load direct = %s", url)
                call_back_fun(tex, ...)
                return
            end
        end
    end

    --第一个传的必定是RawImage
    local args = { ... }
    local loading_eff
    local pre_color
    if ... ~= nil then
        local img_comp = args[1]
        pre_color = img_comp.color
        --设置为黑色 半透明背景
        img_comp.color = mask_bg_color
        local loading_eff_prefab = AssetsLoader.LoadPrefab(PrefabPathName.Share, "RemoteLoadingEff")
        loading_eff = FunctionUtil.newObject(loading_eff_prefab, img_comp.transform)
        local canvas = img_comp.transform:GetComponentInParent(typeof(UnityEngine.Canvas))
        Util.AdjustRenderOrder(loading_eff, canvas.sortingOrder + 1, true)
        --有的界面需要调整位置
        if args[2] ~= nil then
            args[2](loading_eff)
        end
    end

    local handle_info = {
        call_back_fun = call_back_fun,
        loading_eff = loading_eff,
        args = args,
        pre_color = pre_color
    }

    local loading_info = loading_img_tab[url]
    if loading_info ~= nil then
        --已经有在loading中的了
        table.insert(loading_info.handles, handle_info)
        return loading_info
    end

    loading_info = {}
    loading_img_tab[url] = loading_info
    loading_info.handles = {}
    loading_info.url = url
    loading_info.cache_name = cache_name
    loading_info.save_path = save_path
    loading_info.save_path_key = save_path_key
    loading_info.handles[1] = handle_info

    log("start  load img url = %s", url)

    downImage(url, function(down_bytes, info)
        log("load img comp url = %s", info.url)
        local tex = Util.GeTexByData(down_bytes)
        this.SaveImage(tex, info.save_path)
        --记录下下载时间
        res_download_time_tab[info.save_path_key] = os.time()
        SaveDownloadTime()

        loading_img_tab[info.url] = nil
        for _, handle in pairs(info.handles) do
            if handle.loading_eff ~= nil and not FunctionUtil.IsNil(handle.loading_eff) then
                --destroy(handle.loading_eff)
                if not FunctionUtil.IsNil(handle.loading_eff) then
                    GameObject.Destroy(handle.loading_eff)
                end
                --handle.loading_eff = nil
            end

            if handle.pre_color ~= nil and not FunctionUtil.IsNil(handle.args[1]) then
                handle.args[1].color = handle.pre_color
            end
            if handle.call_back_fun ~= nil then
                handle.call_back_fun(tex, unpack(handle.args, 1, table.maxn(handle.args)))
            end

        end
    end, loading_info)

    return loading_info
end

--[[    移除正在加载中的回调.
    在界面销毁后，对应的图片还没有加载完成
]]
function RemoteResLoadMgr.RemoveLoadImage(url, call_back_fun)
    local loading_info = loading_img_tab[url]
    if loading_info ~= nil then
        for _, handle in ipairs(loading_info.handles) do
            if handle.call_back_fun == call_back_fun then
                table.remove(loading_info.handles, _)
                return
            end
        end
    end
end

function RemoteResLoadMgr.SaveImage(tex, save_path)
    Util.SaveTexture2D(tex, save_path)
end

--[[    下载动态图片， 后续都是用这个接口
]]
--[[    http://cdn.haofeigame.com/Buyu/dynamic_res/dynamic_texture/
]]
-- local dynamic_img_url = "http://cdn.haofeigame.com/Buyu/dynamic_res/dynamic_texture/"
-- local loading_dyamic_img_tab = {}
-- function RemoteResLoadMgr.LoadDynamicImg(img_name, call_back_fun, ...)
--     local url = dynamic_img_url .. img_name
--     local loading_info = this.LoadImage(url, call_back_fun, ...)
--     if loading_info ~= nil then
--         --为空表示在本地已经立即加载了
--         return {[1] = loading_info, [2] = call_back_fun}
--     end
-- end
-- --[[
--     同时会加载多个
-- ]]
-- function RemoteResLoadMgr.LoadDynamicImgByList(img_name, call_back_fun, loading_list, ...)
--     local loading_info = this.LoadDynamicImg(img_name, call_back_fun, ...)
--     if loading_info ~= nil then
--         if loading_list == nil then
--             loading_list = {}
--         end
--         table.insert(loading_list, loading_info)
--     end 
--     return loading_list
-- end
function RemoteResLoadMgr.RemoveDynamicImg(dynamic_img_info)
    if dynamic_img_info ~= nil then
        local loading_info = dynamic_img_info[1]
        if loading_info ~= nil and loading_info.handles then
            for _, handle in ipairs(loading_info.handles) do
                if handle.call_back_fun == dynamic_img_info[2] then
                    table.remove(loading_info.handles, _)
                    return
                end
            end
        end

    end
end

function RemoteResLoadMgr.RemoveDynamicImgs(infos)
    if infos ~= nil then
        for _, info in pairs(infos) do
            this.RemoveDynamicImg(info)
        end
    end
end

local dynamic_res_url = "http://cdnqa.hnfeisheng.com/Buyu/dynamic_res/"
--分不同模块存不同的文件夹下
DynamicResPath = {
    Default = "dynamic_texture",
    GrowUp = "growup",
    Guild = "guild",
    QQGift = "qqgift",
    RobTreasure = "robtreasure"
}


function RemoteResLoadMgr.LoadImgByResPath(res_path, img_name, call_back_fun, ...)
    local url = dynamic_res_url .. res_path .. "/" .. img_name
    local loading_info = this.LoadImage(url, call_back_fun, ...)
    if loading_info ~= nil then
        --为空表示在本地已经立即加载了
        return {[1] = loading_info, [2] = call_back_fun }
    end
end

--[[    同时加载多个使用此接口
]]
function RemoteResLoadMgr.LoadImgByResPathAndList(res_path, img_name, loading_list, call_back_fun, ...)
    local url = dynamic_res_url .. res_path .. "/" .. img_name
    local loading_info = this.LoadImgByResPath(res_path, img_name, call_back_fun, ...)
    if loading_info ~= nil then
        if loading_list == nil then
            loading_list = {}
        end
        table.insert(loading_list, loading_info)
    end

    return loading_list
end


return RemoteResLoadMgr