local UpdateManager = GameFrame.UpdateManager.Instance
local File = System.IO.File
local Util = csharp.Util
local HotResDownloader = GameFrame.Download.HotResDownloader
local Directory = System.IO.Directory
local waitLoadTag = "00";
local resourceLoadTypes = {
    {resType=EnumDefine.ResourceLoadType.roleSpine,resFilter={}},
    {resType=EnumDefine.ResourceLoadType.roleAudio,resFilter={"^audios_","^atlas_gif_"}},
    {resType=EnumDefine.ResourceLoadType.bagOutfit,resFilter={"^hallbg_","^desktexture_","^audio_bgm_hall_","^audio_bgm_lizhi_","^audio_bgm_rank_","^startupbg_gallery_bg_","^deskedge_"}},
    {resType=EnumDefine.ResourceLoadType.story,resFilter={"^storyimg_","^storyroleposter_","^storyrole_"}},
}
---true 代表要读配置里面的资源名称，否则直接是ID
local ItemLoadType={
    [EnumDefine.ItemType.LZBGM]={"audio_",true},
    [EnumDefine.ItemType.RankBGM]={"audio_",true},
    [EnumDefine.ItemType.Tablecloth]={"desktexture_",false},
    [EnumDefine.ItemType.TableEdge]={"deskedge_",false},
    [EnumDefine.ItemType.Gallery]={"startupbg_gallery_bg_",false},
    [EnumDefine.ItemType.HallBGM]={"audio_",true},
    [EnumDefine.ItemType.HallBg]={"hallbg_",true},
}

---@class resourceLoadModules
---@field totalSize number
---@field fileList GameFrame.FileEntity[]
---@field isLoading boolean
---@field isPause boolean
---@field isWaiting boolean
---@field isFinish boolean
---@field hotDownloadHandler GameFrame.Download.HotResDownloader

---@class ResourceLoadModel
local M = class()
InternalEvt.load_preload_spine = "load_preload_spine"
InternalEvt.load_preload_base = "load_preload_base"
InternalEvt.load_state_change = "load_state_change"
InternalEvt.load_ = "load_state_change"
--网络消息
local RSP = {}
local _instance
--初始化
function M:Init()
    _instance = self
    Event.AddSelfListener(self, NetEvt.updateRoleInfo, self.OnUpdateRoleInfo)
    Event.AddSelfListener(self, NetEvt.cmd_add_skin, self.OnAddSkin)
    Event.AddSelfListener(self, NetEvt.cmd_add_role, self.OnAddRole)
    Event.AddSelfListener(self, InternalEvt.load_preload_spine, self.LoadSpineRes)
    Event.AddSelfListener(self, InternalEvt.load_preload_base, self.LoadBaseRes)
    self.role_load_dic = {};
    self.loading_res_record = {};
    self.genericListType = nil;
    self.dynamicDic = nil
    self.remoteDic = nil;
    self.dynamicSpineDic = nil
    self.remoteSpineDic = nil;
    ---@type ShopModel
    self.shopModel = GameModules.ModelMgr:GetModel(EModelType.Shop)
    ---@type ActivityModel
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    self.curDownloadType = nil;
    self:AnalysisVersionConfig();
    self:InitResourceLoadModules();
end

function M:NeedLoadByType(type)
    return ItemLoadType[type] ~= nil;
end

function M:InitResourceLoadModules()
    local configs = resourceLoadTypes
    -- 1. 初始化模块容器
    ---@type resourceLoadModules[]
    self.resourceLoadModules = {}
    for i = 2, #configs do
        local cfg = configs[i]
        self.resourceLoadModules[cfg.resType] = {
            totalSize = 0,
            fileList = self:CreateList(), -- 初始化为空列表
            isLoading = false,
            isPause = false,
            isWaiting = false,
            isFinish = false,
            hotDownloadHandler=nil,
        }
    end
    if CommonHelper.CanPreloadSpine() == false then
        return
    end

    if not self.dynamicDic then return end

    local iter = self.dynamicDic:GetEnumerator()
    while iter:MoveNext() do
        local bundleName = iter.Current.Key
        local file = iter.Current.Value
        -- 只处理标记为待加载的资源
        if file.check == waitLoadTag then
            -- 内部遍历匹配规则
            for i = 1, #configs do
                local cfg = configs[i]
                local isMatch = false

                -- 遍历该模块的所有 Filter
                for _, filter in ipairs(cfg.resFilter) do
                    if string.find(bundleName, filter) then
                        isMatch = true
                        break
                    end
                end

                if isMatch then
                    local module = self.resourceLoadModules[cfg.resType]
                    local get,_file = self.remoteDic:TryGetValue(bundleName,nil);
                    if get then
                        module.fileList:Add(_file);
                        module.totalSize = module.totalSize + _file.size;
                    end
                    -- 匹配到一个模块后通常不需要再匹配其他模块，直接跳出
                    break
                end
            end
        end
    end
end

function M:ContinueDownload(type)
    ---@type resourceLoadModules
    local data = self.resourceLoadModules[type]
    if data and data.isPause and not FunctionUtil.IsNil(data.hotDownloadHandler) then
        self:SetCurDownloadType(type);
        data.hotDownloadHandler:Continue()
        data.isPause = false
        data.isLoading = true
        data.isWaiting = false
    end
end

function M:SetCurDownloadType(type)
    self.curDownloadType = type;
end

--检测是否有等待的资源加载
function M:CheckWaitingLoadQueue()
    local configs = resourceLoadTypes;
    for i, v in pairs(configs) do
        local type = v.resType;
        if type == EnumDefine.ResourceLoadType.roleSpine then
            if GameModules.ResLoadInBackstageMgr.isLoadFinish == false and GameModules.ResLoadInBackstageMgr.isWaiting then
                if GameModules.ResLoadInBackstageMgr.isStartDownload then
                    GameModules.ResLoadInBackstageMgr:ContinueDownload();
                else
                    GameModules.ResLoadInBackstageMgr:StartDownload();
                end
                Event.Brocast(InternalEvt.load_state_change,type);
                return;
            end
        else
            local data = self:GetResourceModuleLoadInfo(type);
            if data.isFinish == false and data.isWaiting then
                if data.isLoading then
                    self:ContinueDownload(type);
                else
                    self:StartDownload(type);
                end
                Event.Brocast(InternalEvt.load_state_change,type);
                return;
            end
        end
    end
end

function M:StopCurDownload()
    local type = self.curDownloadType;
    local configs = resourceLoadTypes;
    for i, v in pairs(configs) do
        local type = v.resType;
        if type == EnumDefine.ResourceLoadType.roleSpine then
            GameModules.ResLoadInBackstageMgr:StopDownload();
        else
            self:StopDownload(type);
        end
    end
    self.curDownloadType = type;
end

function M:StartOneDownload()
    local type = self.curDownloadType;
    if type then
        if type == EnumDefine.ResourceLoadType.roleSpine then
            if GameModules.ResLoadInBackstageMgr.isStartDownload and GameModules.ResLoadInBackstageMgr.isLoading == false then
                GameModules.ResLoadInBackstageMgr:ContinueDownload();
            end
        else
            ---@type resourceLoadModules
            local data = self.resourceLoadModules[type]
            if data and data.isLoading and data.isPause then
                self:ContinueDownload(type)
            end
        end
    end
end

function M:StopDownload(type)
    self:SetCurDownloadType(type);
    ---@type resourceLoadModules
    local data = self.resourceLoadModules[type]
    if data and not FunctionUtil.IsNil(data.hotDownloadHandler) then
        data.hotDownloadHandler:Stop()
        data.isPause = true;
        data.isWaiting = false;
    end
end

function M:StartDownload(type)
    ---@type resourceLoadModules
    local data = self.resourceLoadModules[type]
    if data.totalSize > 0 then
        local isEnough = true;
        if GameFrame.DiskSpaceChecker then
            isEnough = GameFrame.DiskSpaceChecker.IsDiskSpaceLow(data.totalSize,Util.DataPath)==false;
        end
        if isEnough == false then
            CommonHelper.GameFlowLog("resource_settings_full_install_insufficient_space_toast");
            CommonHelper.ShowTips(i18NStr.Resource_download_tab_space);
            return;
        end
        data.isLoading = true;
        data.isWaiting = false;
        local hotDownloadHandler = HotResDownloader.Get()
        local method = tolua.getmethod(typeof(GameFrame.ResourceManager), "SetDownloadRetryCount")
        if method then
            hotDownloadHandler:SetDownloadFiles(data.fileList, csharp.ResourceMgr.hotUrl, Util.DataPath,GameFrame.ResDownloadType.Base,false,100000)
        else
            hotDownloadHandler:SetDownloadFiles(data.fileList, csharp.ResourceMgr.hotUrl, Util.DataPath,GameFrame.ResDownloadType.Base,false);
        end
        data.hotDownloadHandler = hotDownloadHandler
        self:SetCurDownloadType(type);
        hotDownloadHandler:StartWithCB(function(isSuccess)
            data.isFinish = true;
            self:SetCurDownloadType(nil);
            if data.hotDownloadHandler ~= nil then
                FunctionUtil.destroy(data.hotDownloadHandler)
                data.hotDownloadHandler = nil;
            end
            self:CheckWaitingLoadQueue();
        end);
    end
end

function M:GetCurDownloadType()
    return self.curDownloadType;
end

function M:GetCurDownloadState()
    local isLoading = false
    local isPause = true
    if self.curDownloadType then
        if self.curDownloadType == EnumDefine.ResourceLoadType.roleSpine then
            isLoading = GameModules.ResLoadInBackstageMgr.isStartDownload
            isPause = GameModules.ResLoadInBackstageMgr.isLoading == false;
        else
            local module = self.resourceLoadModules[self.curDownloadType]
            isLoading = module.isLoading
            isPause = module.isPause
        end
    end
    return isLoading,isPause
end

function M:GetDowmloadSize()
    local curSize= 0
    local totalSize = 0
    if self.curDownloadType then
        if self.curDownloadType == EnumDefine.ResourceLoadType.roleSpine then
            totalSize = GameModules.ResLoadInBackstageMgr.updateTotalSize
            if GameModules.ResLoadInBackstageMgr.isLoadFinish then
                curSize = GameModules.ResLoadInBackstageMgr.updateTotalSize
            elseif not FunctionUtil.IsNil(GameModules.ResLoadInBackstageMgr.hotDownloadHandler)  then
                curSize = GameModules.ResLoadInBackstageMgr.hotDownloadHandler:GetPorgress()*GameModules.ResLoadInBackstageMgr.updateTotalSize
            end
        else
            if self.resourceLoadModules then
                local module = self.resourceLoadModules[self.curDownloadType]
                totalSize = module.totalSize;
                if module.isFinish then
                    curSize = module.totalSize
                elseif not FunctionUtil.IsNil(module.hotDownloadHandler) then
                    curSize = module.hotDownloadHandler:GetPorgress()*module.totalSize
                end
            end
        end
    end
    return curSize,totalSize;
end

function M:RefreshResourceLoadModulesSize()
    if self.resourceLoadModules then
        for i, module in pairs(self.resourceLoadModules) do
            module.totalSize = 0
            for _, file in ipairs(module.fileList) do
                if file.check == waitLoadTag then
                    module.totalSize = module.totalSize + file.size
                end
            end
        end
    end
end

function M:AnalysisVersionConfig()
    if CommonHelper.CanPreloadSpine() == false then
        return
    end
    --local BaseDataPath = Util.DataPath.."/Base/dynamic_resources.txt";
    --local content;
    --if not File.Exists(BaseDataPath) then
    --    self.dynamicDic = {}
    --    content = Json.encode(self.dynamicDic);
    --    File.WriteAllText(BaseDataPath, content)
    --else
    --    local dynamicDataContent = File.ReadAllText(BaseDataPath)
    --    self.dynamicDic = Json.decode(dynamicDataContent)
    --end
    require 'tolua.reflection'
    tolua.loadassembly("Assembly-CSharp")
    local bitor = System.Reflection.BindingFlags.NonPublic | System.Reflection.BindingFlags.Instance;
    local resMgr = csharp.ResourceMgr-- 获取 ResourceManager 实例的方式
    local resource_type = typeof(GameFrame.ResourceManager);
    local remotefieldInfo = tolua.getfield(resource_type, "remoteEntities", bitor);
    if remotefieldInfo then
        local remoteRes = remotefieldInfo:Get(resMgr)
        local get,file = remoteRes:TryGetValue("Base",nil);
        self.remoteDic = file;
        get,file = remoteRes:TryGetValue("Spine",nil);
        self.remoteSpineDic = file;
    end
    local localfieldInfo = tolua.getfield(resource_type, "localEntities", bitor);
    if localfieldInfo then
        local dynamicRes = localfieldInfo:Get(resMgr)
        local get,file = dynamicRes:TryGetValue("Base",nil);
        self.dynamicDic = file;
        
        get,file = dynamicRes:TryGetValue("Spine",nil);
        self.dynamicSpineDic = file;
    end
end

function M:TryGetDownloadItem(bundle_name)
    if not self.dynamicDic then
        return nil;
    end
    local get,item = self.dynamicDic:TryGetValue(bundle_name,nil);
    return item;
end

function M:IsExistRes(type,res_name)
    local res = {string.lower(type),"_",res_name,".zip"};
    local bundle_name = table.concat(res);
    log("IsExistRes %s",bundle_name);
    if not self.dynamicDic then
        return true;
    end
    local get,item = self.dynamicDic:TryGetValue(bundle_name,nil);
    return get;
end

function M:CreateList()
    if self.genericListType == nil then
        local fileEntityType = System.Type.GetType("GameFrame.FileEntity, Assembly-CSharp")
        -- 2. 获取泛型 List<> 类型
        local listType = typeof(System.Collections.Generic.List)
        -- 3. 创建泛型类型 List<FileEntity>
        self.genericListType = listType:MakeGenericType(fileEntityType)
    end
    -- 4. 创建实例
    local list = self.genericListType:InvokeMember("", System.Reflection.BindingFlags.CreateInstance, nil, nil, {})
    return list;
end

function M:CheckResNeedLoadByType(type,name,callback,showUI)
    if CommonHelper.CanPreloadSpine() == false then
        return false;
    end
    local res_list = {};
    local res_name;
    res_name = string.lower(type .. "/" .. name);
    res_list = {res_name};

    if res_name and self:CheckResNeedLoad(res_name) then
        self:LoadBaseRes(res_list,function(success)
            if callback then
                callback(success);
            end
        end,showUI);
        return true;
    end
    return false;
end

function M:CheckSpineResNeedLoad(bundle_name)
    if CommonHelper.CanPreloadSpine() == false then
        return false;
    end
    bundle_name = "spine_"..bundle_name;
    bundle_name = string.lower(bundle_name);
    local res_list = FunctionUtil.GetSortedDependencies(bundle_name,GameFrame.ResDownloadType.Spine);
    local count = res_list.Length;
    local needLoadRes = {};
    for j = 0, count-1 do
        local sub_res = res_list[j]..".zip";

        local local_get,local_item = self.dynamicSpineDic:TryGetValue(sub_res,nil);
        local remote_get,remote_item = self.remoteSpineDic:TryGetValue(sub_res,nil);
        --log("CheckSpineResNeedLoadSub %s %s",sub_res,remote_item,local_item);
        if remote_item ~= nil and (local_item == nil or local_item.check ~= remote_item.check) then
            table.insert(needLoadRes,remote_item);
        end
    end
    return #needLoadRes > 0,needLoadRes;
end

function M:CheckResNeedLoad(bundle_name)
    if CommonHelper.CanPreloadSpine() == false then
        return false;
    end
    bundle_name = string.lower(bundle_name)..".zip";
    bundle_name = string.gsub(bundle_name, "/", "_")
    local item = self:TryGetDownloadItem(bundle_name)
   if item and item.check ~= waitLoadTag then
       return false;
   end
    return true;
end

function M:CheckResNeedLoadByItemList(item_configs,callback,showUI)
    if CommonHelper.CanPreloadSpine() == false then
        return false;
    end
    local res_list = {};
    local res_name;
    for i, item_config in pairs(item_configs) do
        if item_config.type == EnumDefine.ItemType.HallBg then
            if not GameHelper.IsLive2dBg(item_config.id) then
                res_name = string.lower(EnumDefine.AtlasName.HallBg.."/"..item_config.res_name);
                local night_name = res_name.."_night"
                table.insert(res_list,night_name)
            end
        elseif item_config.type == EnumDefine.ItemType.HallBGM or item_config.type == EnumDefine.ItemType.RankBGM or item_config.type == EnumDefine.ItemType.LZBGM  then
            res_name = string.lower(EResType.Audio .. "/" .. item_config.res_name);
        elseif  item_config.type == EnumDefine.ItemType.Gallery then
            res_name = string.lower(EResType.StartUpBg.."/"..string.format("gallery_bg_%s", item_config.id));
        elseif item_config.type == EnumDefine.ItemType.TableEdge then
            res_name = string.lower(EResType.DeskEdge.."/"..item_config.res_name);
        elseif item_config.type == EnumDefine.ItemType.Tablecloth then
            res_name = string.lower(EResType.DeskTexture.."/"..item_config.res_name);
        end
        if res_name and self:CheckResNeedLoad(res_name) then
            table.insert(res_list,res_name);
        end
    end
    if #res_list > 0 then
        self:LoadBaseRes(res_list,function(success)
            if callback then
                callback(success);
            end
        end,showUI);
        return true;
    end
    return false;
end

function M:CheckResNeedLoadByItemConfig(item_config,callback,showUI)
    if CommonHelper.CanPreloadSpine() == false then
        return false;
    end
    local res_list = {};
    local res_name;
    if item_config.type == EnumDefine.ItemType.HallBg then
        if not GameHelper.IsLive2dBg(item_config.id) then
            res_name = string.lower(EnumDefine.AtlasName.HallBg.."/"..item_config.res_name);
            local night_name = res_name.."_night"
            res_list = {res_name,night_name};
        end
    elseif item_config.type == EnumDefine.ItemType.HallBGM or item_config.type == EnumDefine.ItemType.RankBGM or item_config.type == EnumDefine.ItemType.LZBGM  then
         res_name = string.lower(EResType.Audio .. "/" .. item_config.res_name);
         res_list = {res_name};
    elseif  item_config.type == EnumDefine.ItemType.Gallery then
         res_name = string.lower(EResType.StartUpBg.."/"..string.format("gallery_bg_%s", item_config.id));
         res_list = {res_name};
    elseif item_config.type == EnumDefine.ItemType.TableEdge then
         res_name = string.lower(EResType.DeskEdge.."/"..item_config.res_name);
         res_list = {res_name};
    elseif item_config.type == EnumDefine.ItemType.Tablecloth then
        res_name = string.lower(EResType.DeskTexture.."/"..item_config.res_name);
        res_list = {res_name};
    end

    if res_name and self:CheckResNeedLoad(res_name) then
        self:LoadBaseRes(res_list,function(success)
            if callback then
                callback(success);
            end
        end,showUI);
        return true;
    end
    return false;
end

function M:CheckNewSpecialPackLoad(callBack)
    if CommonHelper.CanPreloadSpine() == false then
        if callBack then
            callBack(true);
        end
        return false;
    end
    --特别推荐图集
    ---@type SpecialBag[]
    local special_list = self.activityModel:CheckNewAddSpecialPacks();
    local res_name = "";
    local resList = {};
    for i, v in pairs(special_list) do
        local cfg = Configuration.special_pack_config[v.bagType];
        if cfg and cfg.prefabName then
            local atlasName = string.gsub(cfg.prefabName, "Panel$", "")
            res_name = string.lower("atlas_"..atlasName);
            if self:CheckResNeedLoad(res_name) then
                table.insert(resList,res_name)
            end
        end
    end
    local needLoad = false;
    for i, v in pairs(resList) do
        if self:CheckResNeedLoad(v) then
            needLoad = true;
        end
    end
    if needLoad then
        self:LoadBaseRes(resList,callBack,true)
    else
        if callBack then
            callBack(true);
        end
    end
    return needLoad;
end

function M:CheckNewDrawCardLoad(callBack)
    if CommonHelper.CanPreloadSpine() == false then
        if callBack then
            callBack(true);
        end
        return false;
    end
    local res_name = "";
    local resList = {};
    ---@type PoolInfo[]
    local draw_list = self.shopModel:CheckNewAddPool();
    for i, v in pairs(draw_list) do
        local cfg = Configuration.draw_pool_config[v.pool];
        if cfg then
            res_name = string.lower("cardpools_"..cfg.root);
            if self:CheckResNeedLoad(res_name) then
                table.insert(resList,res_name)
            end
            local tab_name = string.lower("cardpools_"..cfg.tab);
            if self:CheckResNeedLoad(tab_name) then
                table.insert(resList,tab_name)
            end
            local res_list = FunctionUtil.GetSortedDependencies(res_name)
            local count = res_list.Length;
            for j = 0, count-1 do
                local sub_res = res_list[j];
                local patternRes = string.match(sub_res,"^atlas_draw(.+)$")
                if patternRes then
                    if self:CheckResNeedLoad(sub_res) then
                        table.insert(resList,sub_res)
                    end
                end
            end
        end
    end
    local needLoad = false;
    for i, v in pairs(resList) do
        if self:CheckResNeedLoad(v) then
            needLoad = true;
        end
    end
    if needLoad then
        self:LoadBaseRes(resList,callBack,true)
    else
        if callBack then
            callBack(true);
        end
    end
    return needLoad;
end

---@return resourceLoadModules
function M:GetResourceModuleLoadInfo(type)
    return self.resourceLoadModules[type];
end

function M:LoadBaseRes(res_names,callback,isShowUI,timeout)
    if CommonHelper.CanPreloadSpine() == false then
        return
    end
    local loadsRes = self:CreateList();
    local updateSize = 0;
    local isLoading = false;
    for i, v in pairs(res_names) do
        v = v..".zip";
        v = string.gsub(v, "/", "_")
        log("LoadBaseRes %s",v)
        local file = self:TryGetDownloadItem(v);
        if file and file.check == waitLoadTag and self.loading_res_record[v] == nil then
            local get,_file = self.remoteDic:TryGetValue(v,nil);
            if _file then
                self.loading_res_record[v] = true;
                loadsRes:Add(_file);
                log("LoadBaseResReal %s",v);
                updateSize = updateSize + tonumber(_file.size);
            end
        else
            if self.loading_res_record[v] ~= nil then
                isLoading = true;
            end
        end
    end
    if updateSize > 0 then
        local isEnough = true;
        if GameFrame.DiskSpaceChecker then
            isEnough = GameFrame.DiskSpaceChecker.IsDiskSpaceLow(updateSize,Util.DataPath)==false;
        end
        if isEnough == false then
            CommonHelper.GameFlowLog("resource_settings_full_install_insufficient_space_toast");
            CommonHelper.ShowConfirm(i18NStr.Resource_download_tab_space);
            return;
        end
        local hotDownloadHandler = self:CreateDownloadThread(loadsRes,callback,timeout);
        if isShowUI == true then
            UIHelper.ShowView(UIViewDef.CommonResourceLoad,hotDownloadHandler)
        end
        return hotDownloadHandler;
    else
        if isLoading == false and callback then
            callback(true);
            callback = nil;
        end
    end

end

function M:CreateDownloadThread(res_list,callback,timeout,type)
    if type == nil then
        type = GameFrame.ResDownloadType.Base;
    end
    if timeout == nil then
        timeout = 10000;
    end
    local hotDownloadHandler = HotResDownloader.Get()
    local method = tolua.getmethod(typeof(GameFrame.ResourceManager), "SetDownloadRetryCount")
    if method then
        hotDownloadHandler:SetDownloadFiles(res_list, csharp.ResourceMgr.hotUrl, Util.DataPath,type,false,timeout)
    else
        hotDownloadHandler:SetDownloadFiles(res_list, csharp.ResourceMgr.hotUrl, Util.DataPath,type,false);
    end
    hotDownloadHandler:StartWithCB(function(isSuccess)
        if isSuccess then
            --self:UpdateDynamicConfig(res_list);
        else
            logError("Resource Load Error")
            CommonHelper.ShowTips(i18NStr.Resource_download_actionbar_warning)
        end
        if callback then
            callback(isSuccess)
        end
        UIHelper.HideView(UIViewDef.CommonResourceLoad);
        if not FunctionUtil.IsNil(hotDownloadHandler) then
            FunctionUtil.destroy(hotDownloadHandler.gameObject);
        end
    end);
    return hotDownloadHandler;
end

function M:UpdateDynamicConfig(res_list)
    local count = res_list.Count;
    for i = 0, count-1 do
        local file = res_list[i];
        self.dynamicDic[file.fileName] = nil;
    end
    local BaseDataPath = Util.DataPath.."/Base/dynamic_resources.txt";
    local content = Json.encode(self.dynamicDic);
    if File.Exists(BaseDataPath) then
        File.Delete(BaseDataPath);
    end

    File.WriteAllText(BaseDataPath, content)
end

function M:DeleteURSpine()
    
    local path1 = Util.DataPath.."/Base/atlas_urdrawarx"
    if File.Exists(path1) then
        File.Delete(path1);
    end

    local path2 = Util.DataPath.."/Base/ui_activityarxurdrawmainpanel"
    if File.Exists(path2) then
        File.Delete(path2);
    end
end

function M:OnAddSkin(data)
    local ids = data.ids;
    local needLoadSpines = {};
    local needLoadBases = {};
    for i, skinId in pairs(ids) do
        local cfg = Configuration.role_skin_config[skinId];
        local roleId = cfg.role_id;
        local skin_spine = CommonHelper.GetSpineResName(roleId,skinId,0);
        --皮肤live2D
        table.insert(needLoadSpines,tostring(skin_spine));
        --必杀技
        local skill_spine = CommonHelper.GetSkillSpineResName(roleId,skinId,0);
        table.insert(needLoadSpines,skill_spine);
        if roleId == EnumDefine.SpecialRole.AURORA then
            local special_skill_spine = CommonHelper.GetSkillSpineResName(roleId,skinId,1);
            table.insert(needLoadSpines,special_skill_spine);
        end
        if EnumDefine.Skin2HallBg[skinId] ~= nil then
            local hallbglist =  EnumDefine.Skin2HallBg[skinId].cover_bg_list;
            if hallbglist then
                for _i, name in pairs(hallbglist) do
                    local hallBgName = "hallbg_"..name;
                    table.insert(needLoadBases,hallBgName);
                end
            end
        end 
    end
    self:LoadSpineRes(needLoadSpines)
    self:LoadBaseRes(needLoadBases)
end

--{"itemType":0,"itemID":11003,"name":"","num":12,"isEquip":false,"recycleNum":0,"isExpired":false,"expiredAt":0,"label":0,"source":0,"giftContent":null,"feelValue":0,"isCanEquip":false,"isLock":false,"createTime":0,"limitedStartTime":0,"limitedEndTime":0,"versionTail":0}
function M:OnAddItemLoad(items)
    local loadBases = {};
    for i, v in pairs(items) do
        local cfg = ItemLoadType[v.itemType];
        if cfg then
            if cfg[2] == true then
                local config = Configuration.item_config[v.itemID];
                if config then
                    table.insert(loadBases,cfg[1]..config.res_name);
                end
            else
                table.insert(loadBases,cfg[1]..v.itemID);
            end
        end
    end
    if #loadBases > 0 then
        self:LoadBaseRes(loadBases);
    end
end

function M:OnAddRole(data)
    local ids = data.ids;
    local needLoadSpines = {};
    local needLoadBases = {};
    for i, roleId in pairs(ids) do
        --皮肤live2D
        local skin_spine = CommonHelper.GetSpineResName(roleId,0,0);
        table.insert(needLoadSpines,tostring(skin_spine));
        --必杀技
        local skill_spine = CommonHelper.GetSkillSpineResName(roleId,0,0);
        table.insert(needLoadSpines,skill_spine);
        if roleId == EnumDefine.SpecialRole.AURORA then
            local special_skill_spine = CommonHelper.GetSkillSpineResName(roleId,0,1);
            table.insert(needLoadSpines,special_skill_spine);
        end
        --语音
        local path = SoundManager.GetRoleAudioPathAndName(roleId,0, 0,EMjActionType.ActionChiHu,0);
        local res_name = "audios_"..path;
        table.insert(needLoadBases,res_name)
        --表情
        res_name = "atlas_gif_"..roleId;
        table.insert(needLoadBases,res_name)
        self:LoadSpineRes(needLoadSpines)
        self:LoadBaseRes(needLoadBases)
    end
end

function M:OnUpdateRoleInfo(data, req_data)
    local role_id = req_data.roleID;
    local skin_id = req_data.skinID;
    local model_id = req_data.model;
    local res_name = CommonHelper.GetSpineResName(role_id, skin_id, model_id);
    self:LoadSpineRes({ res_name });
end

function M:CheckNeedLoadSpines(res_names)
    if CommonHelper.CanPreloadSpine() == false then
        return false
    end
    local loadsRes = {};
    for i, v in pairs(res_names) do
        if CommonHelper.CheckRoleSpineExist(v,false) == false then
            return true;
        end
    end
    return false;
end

function M:CheckRoleSpineExist(res_name,nowLoad)
    local needLoad,list = self:CheckSpineResNeedLoad(res_name)
    if needLoad == true and nowLoad then
        self:LoadSpineRes(list,nil,nil,true);
    end
    return needLoad == false;
end

function M:LoadSpineRes(res_names,callBack,isShowUI,isList)
    if CommonHelper.CanPreloadSpine() == false then
        return
    end
    local needLoadRes = {};
    local hasLoad = {};
    if isList then
        for j, item in pairs(res_names) do
            if hasLoad[item.fileName] == nil then
                hasLoad[item.fileName] = true;
                table.insert(needLoadRes, item);
            end
        end
    else
        for i, v in pairs(res_names) do
            local needLoad,list = self:CheckSpineResNeedLoad(v);
            if needLoad then
                for j, item in pairs(list) do
                    --log("LoadSpineRes %s ",item.fileName)
                    if hasLoad[item.fileName] == nil then
                        hasLoad[item.fileName] = true;
                        log("LoadSpineRealRes %s ",item.fileName)
                        table.insert(needLoadRes, item);
                    end
                end
            end
        end
    end
    
    if #needLoadRes == 0 then
        if callBack then
            callBack(true);
        end
        return;
    end
    local loadsRes = self:CreateList();
    local updateSize = 0;
    local isLoading = false;
    for i, _file in pairs(needLoadRes) do
        local fileName = _file.fileName;
        if self.loading_res_record[fileName] == nil then
            self.loading_res_record[fileName] = true;
            loadsRes:Add(_file);
            --log("LoadSpineResReal %s",fileName);
            updateSize = updateSize + tonumber(_file.size);
        else
            if self.loading_res_record[fileName] ~= nil then
                isLoading = true;
            end
        end
    end
    if updateSize > 0 then
        local isEnough = true;
        if GameFrame.DiskSpaceChecker then
            isEnough = GameFrame.DiskSpaceChecker.IsDiskSpaceLow(updateSize,Util.DataPath)==false;
        end
        if isEnough == false then
            CommonHelper.GameFlowLog("resource_settings_full_install_insufficient_space_toast");
            CommonHelper.ShowConfirm(i18NStr.Resource_download_tab_space);
            return;
        end
        local hotDownloadHandler = self:CreateDownloadThread(loadsRes,callBack,nil,GameFrame.ResDownloadType.Spine);
        if isShowUI == true then
            UIHelper.ShowView(UIViewDef.CommonResourceLoad,hotDownloadHandler)
        end
        return hotDownloadHandler;
    else
        if isLoading == false and callBack then
            callBack(true);
            callBack = nil;
        end
    end
end

function M:CheckDownFinish()
    if self.role_load_dic ~= nil then
        local totalCount = #self.role_load_dic;
        for i = totalCount, 1, -1 do
            local download = self.role_load_dic[i];
            if download ~= nil and download.CurrentSize == download.AllSize then
                FunctionUtil.destroy(download.gameObject);
                table.remove(self.role_load_dic, i);
            end
        end
    end
end

--清理
function M:Release()
    _instance = nil
    Event.RemoveSelfListener(self)
end

return M
