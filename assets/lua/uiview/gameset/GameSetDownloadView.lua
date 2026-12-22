--[[
    %@des
]]
--local TimerTable = require "Common/TimerTable"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)
local resourceLoadTypes = {
    EnumDefine.ResourceLoadType.roleSpine,
    EnumDefine.ResourceLoadType.roleAudio,
    EnumDefine.ResourceLoadType.bagOutfit,
    EnumDefine.ResourceLoadType.story,
}

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class GameSetDownloadViewBinder
---@field scrollView UnityEngine.UI.ScrollRect
---@field slider UnityEngine.UI.Slider
function M:OnBindVariable()
    ---@type GameSetDownloadViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    --self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    self.loadBinders = {};
    for i, v in pairs(self.uiElemsBinder.load_items) do
        self.loadBinders[i] = CommonHelper.GetUIElemBinder(v);
        if AppInfo.HotUpdateMode ~= 1 and i ~= 1 then--一般模式隐藏加载
            v:SetActive(false);
        end
    end
    ---@type ResourceLoadModel
    self.resourceLoadModel = GameModules.ModelMgr:GetModel(EModelType.ResourceLoadModel);
end

function M:GetCurrentLoadType()
    for i, v in pairs(resourceLoadTypes) do
        if v == EnumDefine.ResourceLoadType.roleSpine then
            if GameModules.ResLoadInBackstageMgr.isLoading then
                return v;
            end
        else
            local data = self.resourceLoadModel:GetResourceModuleLoadInfo(v)
            if data.isLoading and data.isPause == false  then
                return v;
            end
        end
    end
end

function M:OnShow()
    --self.timerTable = TimerTable.new()
    GameModules.ResLoadInBackstageMgr:CheckResourceLoad(self.OnUpdatePorgress,self.OnLoadFinish,self);
    --self.resourceLoadModel:RefreshResourceLoadModulesSize();
    self:RefreshRoleSpineViewInfo();
    self:RefreshBaseResourceViewInfo();
    self:StopTimer();
    self.progress_timer = Timer.New(self.UpdateProgressTimer, 0.2, -1, false,self);
    self.progress_timer:Start();
end

function M:StopTimer()
    if self.progress_timer ~= nil then
        self.progress_timer:Stop()
        self.progress_timer = nil
    end
end

----基础资源下载模块--------------------
function M:RefreshBaseResourceViewInfo()
    for i, v in pairs(resourceLoadTypes) do
        if v ~= EnumDefine.ResourceLoadType.roleSpine then
            self:RefreshBaseResourceItemViewInfo(i);
        end
    end
end

function M:UpdateProgressTimer()
    for i, v in pairs(resourceLoadTypes) do
        if i ~= EnumDefine.ResourceLoadType.roleSpine then
            self:OnResourceModuleUpdatePorgress(i);
        end
    end
end

function M:RefreshBaseResourceItemViewInfo(index)
    local data = self.resourceLoadModel:GetResourceModuleLoadInfo(resourceLoadTypes[index]);
    local uiElemsBinder = self.loadBinders[index];
    uiElemsBinder.startDownloadBtn:SetActive(false)
    uiElemsBinder.stopDownloadBtn:SetActive(false)
    uiElemsBinder.slider.gameObject:SetActive(false)
    uiElemsBinder.deleteRes:SetActive(false)
    uiElemsBinder.downloadState.gameObject:SetActive(false)
    uiElemsBinder.downloadFinish.gameObject:SetActive(false)
    uiElemsBinder.downloadProgress.gameObject:SetActive(false)
    uiElemsBinder.downloadSize.gameObject:SetActive(false)
    if data.totalSize <= 0 or data.isFinish then--没有需要下载的资源
        uiElemsBinder.downloadFinish.gameObject:SetActive(true)
    else
        if data.isLoading then
            uiElemsBinder.downloadSize.text = "";
            uiElemsBinder.slider.gameObject:SetActive(true)
            uiElemsBinder.downloadProgress.gameObject:SetActive(true)
            if data.isPause == false then
                uiElemsBinder.startDownloadBtn:SetActive(false)
                uiElemsBinder.stopDownloadBtn:SetActive(true)
            else
                uiElemsBinder.startDownloadBtn:SetActive(true)
                if data.isWaiting then
                    uiElemsBinder.messageBindTxt.text = i18NStr.Resource_download_tab_wait
                else
                    uiElemsBinder.messageBindTxt.text = i18NStr.Resource_download_tab_resume
                end

                uiElemsBinder.stopDownloadBtn:SetActive(false)
                uiElemsBinder.downloadState.gameObject:SetActive(false)
                uiElemsBinder.downloadState.text = i18NStr.Resource_download_tab_pause
            end
            self:OnResourceModuleUpdatePorgress(resourceLoadTypes[index]);
        else
            uiElemsBinder.downloadSize.gameObject:SetActive(true)
            uiElemsBinder.startDownloadBtn:SetActive(true)
            if data.isWaiting then
                uiElemsBinder.messageBindTxt.text = i18NStr.Resource_download_tab_wait
            else
                uiElemsBinder.messageBindTxt.text = i18NStr.Resource_download_tab_start
            end
            local totalSize = csharp.Util.ToByteUnitFormat(data.totalSize)
            uiElemsBinder.downloadSize.text = string.format(i18NStr.Resource_download_estimated.."M", totalSize);
        end
    end
end

function M:OnResourceModuleUpdatePorgress(type)
    local data = self.resourceLoadModel:GetResourceModuleLoadInfo(type);
    local uiElemsBinder = self.loadBinders[type];
    if uiElemsBinder and data.isLoading then
        if data.isFinish then
            self:RefreshBaseResourceItemViewInfo(type);
            data.isLoading = false;
        else
            local progress = data.hotDownloadHandler:GetPorgress();
            uiElemsBinder.downloadProgress.gameObject:SetActive(true)
            uiElemsBinder.slider.value = progress;
            local totalSize = csharp.Util.ToByteUnitFormat(data.totalSize)
            local preValue = math.ceil(100 * (totalSize * progress) / totalSize)
            uiElemsBinder.downloadProgress.text = preValue.."%"..string.format(" (%.2fM/%sM)", totalSize * progress, totalSize)
        end
    end
end


function M:OnResourceMoudleStartDownloadBtn(go,type)
    local data = self.resourceLoadModel:GetResourceModuleLoadInfo(type);
    local curLoadType = self:GetCurrentLoadType();
    if curLoadType ~= nil then
        data.isWaiting = not data.isWaiting;
        self:RefreshBaseResourceItemViewInfo(type)
        return;
    end
    if data.isPause then
        self.resourceLoadModel:ContinueDownload(type)
        self:RefreshBaseResourceItemViewInfo(type);
    else
        local progress = 0;
        if not FunctionUtil.IsNil(data.hotDownloadHandler) then
            progress = data.hotDownloadHandler:GetPorgress();
        end
        local total_size = data.totalSize;
        local remain = math.ceil((1-progress)*total_size);
        local loadSize = csharp.Util.ToByteUnitFormat(remain);
        CommonHelper.GameFlowLog("resource_settings_full_install_download");
        CommonHelper.ShowMessageBoxBtn2(string.format(i18NStr.Resource_download_tab_confirm_instructions_1,loadSize.."M"),function()
            CommonHelper.GameFlowLog("resource_settings_full_install_check_cancel");
        end,function()
            self.resourceLoadModel:StartDownload(type);
            self:RefreshBaseResourceItemViewInfo(type);
            CommonHelper.GameFlowLog("resource_settings_full_install_check_yes");
        end)
    end
end

function M:OnResourceMoudleStopDownloadBtn(go,type)
    self.resourceLoadModel:StopDownload(type)
    self:RefreshBaseResourceItemViewInfo(type);
    self.resourceLoadModel:CheckWaitingLoadQueue();
end

function M:OnResourceMoudleDeleteRes(go,type)

end

function M:OnResourceMoudleTipsBtn(go,type)
    local desc = string.format("Resource_download_tab_ways_%s_tips", type)
    UIHelper.ShowView(UIViewDef.LeftDirectTips, i18NStr[desc], go.transform.position)
end
--------------------------------------

function M:RefreshRoleSpineViewInfo()
    if UnityEngine.Application.internetReachability == UnityEngine.NetworkReachability.ReachableViaLocalAreaNetwork then
        self.uiElemsBinder.titleName1.text = i18NStr.Resource_download_tab_title.."("..i18NStr.Resource_download_tab_net_1..")"
    else
        self.uiElemsBinder.titleName1.text = i18NStr.Resource_download_tab_title.."("..i18NStr.Resource_download_tab_net_2..")"
    end

    self.uiElemsBinder.startDownloadBtn:SetActive(false)
    self.uiElemsBinder.stopDownloadBtn:SetActive(false)
    self.uiElemsBinder.slider.gameObject:SetActive(false)
    self.uiElemsBinder.deleteRes:SetActive(false)
    self.uiElemsBinder.downloadState.gameObject:SetActive(false)
    self.uiElemsBinder.downloadFinish.gameObject:SetActive(false)
    self.uiElemsBinder.downloadProgress.gameObject:SetActive(false)
    self.uiElemsBinder.downloadSize.gameObject:SetActive(false)
    if GameModules.ResLoadInBackstageMgr.updateTotalSize <= 0 or GameModules.ResLoadInBackstageMgr.isLoadFinish then--没有需要下载的资源
        self.uiElemsBinder.downloadFinish.gameObject:SetActive(true)
    else
        if GameModules.ResLoadInBackstageMgr.isStartDownload then
            self.uiElemsBinder.downloadSize.text = "";
            self.uiElemsBinder.slider.gameObject:SetActive(true)
            self.uiElemsBinder.downloadProgress.gameObject:SetActive(true)
            if GameModules.ResLoadInBackstageMgr.isLoading then
                self.uiElemsBinder.startDownloadBtn:SetActive(false)
                self.uiElemsBinder.stopDownloadBtn:SetActive(true)
            else
                self.uiElemsBinder.startDownloadBtn:SetActive(true)
                if GameModules.ResLoadInBackstageMgr.isWaiting then
                    self.uiElemsBinder.messageBindTxt.text = i18NStr.Resource_download_tab_wait
                else
                    self.uiElemsBinder.messageBindTxt.text = i18NStr.Resource_download_tab_resume
                end

                self.uiElemsBinder.stopDownloadBtn:SetActive(false)
              --  self.uiElemsBinder.deleteRes:SetActive(true)
                self.uiElemsBinder.downloadState.gameObject:SetActive(false)
                self.uiElemsBinder.downloadState.text = i18NStr.Resource_download_tab_pause
            end
            self:OnUpdatePorgress(GameModules.ResLoadInBackstageMgr:GetPorgress(),GameModules.ResLoadInBackstageMgr.updateTotalSize);
        else
            self.uiElemsBinder.downloadSize.gameObject:SetActive(true)
            self.uiElemsBinder.startDownloadBtn:SetActive(true)
            if GameModules.ResLoadInBackstageMgr.isWaiting then
                self.uiElemsBinder.messageBindTxt.text = i18NStr.Resource_download_tab_wait
            else
                self.uiElemsBinder.messageBindTxt.text = i18NStr.Resource_download_tab_start
            end
            local totalSize = csharp.Util.ToByteUnitFormat(GameModules.ResLoadInBackstageMgr.updateTotalSize)
            self.uiElemsBinder.downloadSize.text = string.format(i18NStr.Resource_download_estimated.."M", totalSize);
        end
    end
end

function M:OnUpdatePorgress(progress,size)
    if self.uiElemsBinder then
        self.uiElemsBinder.downloadProgress.gameObject:SetActive(true)
        self.uiElemsBinder.slider.value = progress;
        local totalSize = csharp.Util.ToByteUnitFormat(size)
        local preValue = math.ceil(100 * (totalSize * progress) / totalSize)
        self.uiElemsBinder.downloadProgress.text = preValue.."%"..string.format(" (%.2fM/%sM)", totalSize * progress, totalSize)
    end
end

function M:OnLoadFinish(isSuccess)
    if self.uiElemsBinder then
        if isSuccess then
            self:RefreshRoleSpineViewInfo();
        else
            self:OnShow();
        end
    end
end

--订阅事件
function M:OnInitEvent()
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.startDownloadBtn, self.OnStartDownloadBtn)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.stopDownloadBtn, self.OnStopDownloadBtn)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.deleteRes, self.OnDeleteRes)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.TipsBtn, self.OnTipsBtn)
    for i, v in pairs(self.loadBinders) do
        if i ~= 1 then
            UITools.AddSelfClickHandle(self, v.startDownloadBtn, self.OnResourceMoudleStartDownloadBtn,i)
            UITools.AddSelfClickHandle(self, v.stopDownloadBtn, self.OnResourceMoudleStopDownloadBtn,i)
            UITools.AddSelfClickHandle(self, v.deleteRes, self.OnResourceMoudleDeleteRes,i)
            UITools.AddSelfClickHandle(self, v.tipsBtn, self.OnResourceMoudleTipsBtn,i)
        end
    end
    Event.AddSelfListener(self,InternalEvt.load_state_change,self.OnDownloadStateChange)
end

function M:OnDownloadStateChange(type)
    if type == EnumDefine.ResourceLoadType.roleSpine then
        self:RefreshRoleSpineViewInfo()
    else
        self:RefreshBaseResourceItemViewInfo(type)
    end
end

function M:OnStartDownloadBtn()
    local curLoadType = self:GetCurrentLoadType();
    if curLoadType ~= nil then
        GameModules.ResLoadInBackstageMgr.isWaiting = not GameModules.ResLoadInBackstageMgr.isWaiting
        self:RefreshRoleSpineViewInfo();
        return;
    end
    local progress = GameModules.ResLoadInBackstageMgr:GetPorgress();
    local total_size = GameModules.ResLoadInBackstageMgr.updateTotalSize;
    local remain = math.ceil((1-progress)*total_size);
    local loadSize = csharp.Util.ToByteUnitFormat(remain);
    if GameModules.ResLoadInBackstageMgr.isStartDownload then
        GameModules.ResLoadInBackstageMgr:ContinueDownload()
        self:RefreshRoleSpineViewInfo();
    else
        CommonHelper.GameFlowLog("resource_settings_full_install_download");
        CommonHelper.ShowMessageBoxBtn2(string.format(i18NStr.Resource_download_tab_confirm_instructions_1,loadSize.."M"),function()
            CommonHelper.GameFlowLog("resource_settings_full_install_check_cancel");
        end,function()
            GameModules.ResLoadInBackstageMgr:StartDownload()
            self:RefreshRoleSpineViewInfo();
            CommonHelper.GameFlowLog("resource_settings_full_install_check_yes");
        end)
    end
end

function M:OnStopDownloadBtn()
    GameModules.ResLoadInBackstageMgr:StopDownload()
    self:RefreshRoleSpineViewInfo();
    self.resourceLoadModel:CheckWaitingLoadQueue();
end

function M:OnDeleteRes()

end

function M:OnTipsBtn(go)
    UIHelper.ShowView(UIViewDef.LeftDirectTips, i18NStr.Resource_download_tab_instructions, go.transform.position)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    self:StopTimer();
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M
