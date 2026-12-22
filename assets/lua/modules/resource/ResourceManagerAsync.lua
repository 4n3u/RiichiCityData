--[[
    异步加载ab资源, 暂时和同步加载有冲突， 只能单独使用与部分大资源的预加载
]]
---@class ResourceManagerAsync
local M = class()
local _instance

function M:ctor()
    --正在加载的资源SS
    self.res_loading_info = {}
    _instance = self
end

function M:Release()
    for k, v in pairs(self.res_loading_info) do
        if v.timer ~= nil then
            v.timer:Stop()
        end
    end
    self.res_loading_info = {}
end

local function IsBundleLoaded(abname)
    return FunctionUtil.IsBundleLoaded(abname)
end

local function check_loading_bundle(res_info)
    if IsBundleLoaded(res_info.bundlename) then
        res_info.timer:Stop()
        if _instance ~= nil then
            _instance.res_loading_info[res_info.bundlename] = nil
        end
        local cb_list = res_info.cb_list
        for _, info in ipairs(cb_list) do
            if info.cb ~= nil then
                info.cb(table.unpack(info.params))
            end
        end
    end
end

function M:LoadSceneBundleAsync(path, assetname, cb, ...)
    local bundlename = string.gsub(string.lower(path), "/", "_")
    bundlename = bundlename .. "_" .. string.lower(assetname) .. "_unity"
    if self:IsBundleLoaded(bundlename) then
        if cb ~= nil then
            cb(...)
        end
        return
    end
   
    local info = {
        cb = cb, 
        params = table.pack(...),
        bundlename = bundlename
    }
    local res_info = self.res_loading_info[bundlename]
    local cb_list
    if res_info ~= nil then
        cb_list = res_info.cb_list
    else
        cb_list = {}
        res_info = {
            path = path,
            assetname = assetname,
            cb_list = cb_list,
            bundlename = bundlename,
        }
        self.res_loading_info[bundlename] = res_info
        --由于不能修改C#热更，暂时使用携程检查加载完成
        local timer = Timer.New(check_loading_bundle, 0, -1, true, res_info)
        res_info.timer = timer
        timer:Start()
        --coroutine.start(check_loading_bundle, res_info)
    end
    table.insert(res_info.cb_list,info)
    csharp.ResourceMgr:LoadBundleAsync(bundlename,GameFrame.ResDownloadType.Base)

    return info
end

function M:IsBundleLoaded(abname)
    return FunctionUtil.IsBundleLoaded(abname)
end

function M:StopLoadingInfo(info)
    local res_info = self.res_loading_info[info.bundlename]
    if res_info ~= nil then
        local cb_list = res_info.cb_list
        for i = #cb_list, 1 do
            if cb_list[i] == info then
                table.remove(cb_list, i)
            end
        end
    end
end

return M