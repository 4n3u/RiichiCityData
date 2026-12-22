--[[
    %@des
]]
local TimerTable = require "Common/TimerTable"
--local SimpleListView = require "UIView.Common.SimpleListView"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local campMaxIndex = 7;
local curPlayIndex = 0;
local UIViewBase = require "Modules/UIView/UIViewBase"
local Util = csharp.Util
local M = class(UIViewBase)

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class CommonStoryResourceLoadingViewBinder
---@field animator UnityEngine.Animator
---@field loadingSlider UnityEngine.UI.Slider
---@field loadingProgress UnityEngine.UI.Text
function M:OnBindVariable()
    ---@type CommonStoryResourceLoadingViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    ---@type ResourceLoadModel
    self.resourceLoadModel = GameModules.ModelMgr:GetModel(EModelType.ResourceLoadModel)
    self.commomResourceLoadBinder = CommonHelper.GetUIElemBinder(self.uiElemsBinder.commomResourceLoadPanel);
end

function M:OnShow(spines,bases,callback,showType)
    self.timerTable = TimerTable.new()
    self.spines = spines;
    self.bases = bases;
    self.callback = callback;
    self.curLoadStep = 0;
    self.toalStep = 0;
    self.totalSize = 0;
    if #spines > 0 then
        self.toalStep = self.toalStep + 1
    end
    if #bases > 0 then
        self.toalStep = self.toalStep + 1
    end
    self.isRebuildLayout = false;
    self.timerTable:Append(self.OnUpdate,0.1,-1,self);
    self.showType = 2;
    if showType then
        self.showType = showType;
    end
    --if UIHelper.IsViewShow(UIViewDef.ArchivesPlotMain) then
    --    self.showType = 2;
    --end
    if self.showType == 1 then
        self:PlayStoryCamp();
        self.timerTable:Append(self.PlayStoryCamp,3,-1, self)
        self.uiElemsBinder.mask:SetActive(true)
        self.uiElemsBinder.animRoot:SetActive(true)
        self.uiElemsBinder.commomResourceLoadPanel:SetActive(false)
    else
        self.uiElemsBinder.mask:SetActive(false)
        self.uiElemsBinder.animRoot:SetActive(false)
        self.uiElemsBinder.commomResourceLoadPanel:SetActive(true)
    end
    self:StartLoad();
end

function M:PlayStoryCamp()
    self.uiElemsBinder.logoAnim:Play("InsideLogoAnim",0,0);
    curPlayIndex = curPlayIndex + 1;
    if curPlayIndex > campMaxIndex then
        curPlayIndex = 1;
    end
    local team_id = curPlayIndex;
    self.uiElemsBinder.logo.sprite =  self.uiResLoaderCmptCache:LoadAtlasSpr("CampMeleeSingle", "center_logo_"..team_id)
    self.uiElemsBinder.logo:SetNativeSize()
    self.uiElemsBinder.campDesc.text = i18NStr["LOADING_TEAM_INTRODUCE_"..team_id];
    self.uiElemsBinder.campType.text = i18NStr["LOADING_TEAM_NAME_"..team_id];
end

function M:StartLoad()
    if self.curLoadStep >= self.toalStep then
        if self.callback then
            self.callback(true);
            self.callback = nil;
        end
        self:Close();
        return
    end
    if #self.spines > 0 then
        if self.toalStep == 1 then
            self.curLoadStep = 1;
            self.hotDownloadHandler = self.resourceLoadModel:LoadSpineRes(self.spines,function(success)
                if success then
                    if self.callback then
                        self.callback(success);
                        self.callback = nil;
                    end
                end
                self:Close();
            end)
        else
            self.curLoadStep = self.curLoadStep + 1;
            if self.curLoadStep == 1 then
                self.hotDownloadHandler = self.resourceLoadModel:LoadSpineRes(self.spines,function(success)
                    if success then
                        self:StartLoad();
                    end
                end)
            else
                self.hotDownloadHandler = self.resourceLoadModel:LoadBaseRes(self.bases,function(success)
                    if success then
                        self:StartLoad();
                    end
                end,false)
            end
        end
    else
        self.curLoadStep = self.curLoadStep + 1;
        self.hotDownloadHandler = self.resourceLoadModel:LoadBaseRes(self.bases,function(success)
            if success then
                self:StartLoad();
            end
        end,false)
    end
    self:CalculateTotalSize()
end

function M:CalculateTotalSize()
    self.totalSize = 0;
    if self.hotDownloadHandler then
        local count = self.hotDownloadHandler.m_downloadFiles.Count;
        for i = 0, count-1 do
            local file = self.hotDownloadHandler.m_downloadFiles[i];
            self.totalSize = self.totalSize + file.size;
        end
        self.totalSize = Util.ToByteUnitFormat(self.totalSize)
    end
end

function M:OnUpdate()
    if not FunctionUtil.IsNil(self.hotDownloadHandler) then
        local progress = self.hotDownloadHandler:GetPorgress()
        if self.showType == 1 then
            self.uiElemsBinder.loadingProgress.text = i18NStr.Resource_download_state_1.."("..(math.floor(progress*100)).."%)";
            self.uiElemsBinder.loadingSlider.value = progress
        else
            local loginSlider = self.commomResourceLoadBinder.progress
            loginSlider.fillAmount = progress
            local sizeDesc = string.format(" (%.2fM/%sM)",self.totalSize*progress,self.totalSize);
            local stateDesc = i18NStr.Resource_download_state_9;
            if self.toalStep > 1 and self.curLoadStep == 1 then
                stateDesc = i18NStr.Resource_download_state_9;
            end
            self.commomResourceLoadBinder.contentTxt.text = stateDesc..(math.floor(progress*100)).."%"..sizeDesc;
            if self.isRebuildLayout == false then
                csharp.Util.ForceRebuildLayoutImmediate(self.commomResourceLoadBinder.msgBg)
                self.isRebuildLayout = true;
            end
        end
    end
end

--订阅事件
function M:OnInitEvent()
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    self.hotDownloadHandler = nil
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M
