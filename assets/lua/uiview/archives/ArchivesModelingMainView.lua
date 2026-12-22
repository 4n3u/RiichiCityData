--[[
    %@des
]]
local TimerTable = require "Common/TimerTable"
local SimpleListView = require "UIView.Common.SimpleListView"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class ArchivesModelingMainViewBinder
---@field backMainBtn UnityEngine.GameObject
---@field backBtn UnityEngine.GameObject
---@field mask UnityEngine.GameObject
---@field scrollbar UnityEngine.UI.Scrollbar
---@field content UnityEngine.RectTransform
---@field bg UnityEngine.GameObject
---@field themeItem UnityEngine.GameObject

---@class themeItem
---@field banner UnityEngine.UI.Image
---@field chenckBtn UnityEngine.GameObject
---@field getProgressTxt UnityEngine.UI.Text
---@field itemBtn UnityEngine.GameObject
---@field saleObj UnityEngine.GameObject
---@field animator UnityEngine.Animator
function M:OnBindVariable()
    ---@type ArchivesModelingMainViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------
local aossier_theme_skin=Configuration.aossier_theme_skin
function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    ---@type ArchivesModel
    self.archivesModel=GameModules.ModelMgr:GetModel(EModelType.ArchivesModel)
end

function M:OnShow()
    self.timerTable = TimerTable.new()
    self.uiElemsBinder.themeItem:SetActive(false)
    self.themeList=SimpleListView.new(self.uiElemsBinder.content,self.uiElemsBinder.themeItem,self.OnThemeItemInit,self.OnThemeItemUpdate,self)
    self.themeSkin={}
    local index=1
    for k,v in pairs(aossier_theme_skin) do
        self.themeSkin[index]=v
        index=index+1

    end
    self.themeList:UpdateListData(self.themeSkin)
    self.archivesModel:getAllSkinInfo()
    CommonHelper.GameFlowLog("aciton_dossier_outfit_display")
end

--订阅事件
function M:OnInitEvent()
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.backBtn,self.OnClickClose)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.backMainBtn,self.OnClickBackMain)

    Event.AddSelfListener(self,NetEvt.getAllSkinInfo,self.getAllSkinInfo)
    Event.AddSelfListener(self,NetEvt.RefreshArchivesSkin1,self.RefreshArchivesSkin)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

function M:OnThemeItemInit(item_info)
    local cur_idx=item_info.data_idx;
    ---@type themeItem
    local elemsBinder=item_info.elemsBinder;
    UITools.AddSelfClickHandle(self,elemsBinder.chenckBtn,self.OnClickTheme,item_info)
    UITools.AddSelfClickHandle(self,elemsBinder.itemBtn,self.OnClickTheme,item_info)
end

function M:OnThemeItemUpdate(item_info,data,index)
    local cur_idx=item_info.data_idx;
    ---@type themeItem
    local elemsBinder=item_info.elemsBinder;
    self.timerTable:Append(function()
        elemsBinder.root:SetActive(true)
    end,0.02* cur_idx,1)

    --elemsBinder.animator:Update(-0.6 * cur_idx)


    local themeCfg=data
    UIHelper.LoadThemeBanner(elemsBinder.banner,themeCfg.theme_img,self.uiResLoaderCmptCache)
    elemsBinder.banner:SetNativeSize()
    local progress=0
    local allSkins=0
    local isSale=false
    for k,v in pairs(themeCfg.theme_skin) do
        local skinInfo=self.archivesModel:GetSkinInfo(v)
        if skinInfo then
            if skinInfo.isSale and not isSale then
                isSale=true
            end
            if skinInfo.isHas then
                progress=progress+1
            end
            allSkins=allSkins+1
        end
    end
    elemsBinder.saleObj:SetActive(isSale)
    elemsBinder.getProgressTxt.text=string.format(i18NStr.dossier_outfit_text_get,progress,allSkins)
end

--------------------------------------------事件----------------------------------------------------
function M:OnClickClose()
    self:Close()
    CommonHelper.GameFlowLog("files_theme_home_btn_back_click")
end
function M:OnClickBackMain()
    self:Close()
    UIHelper.HideView(UIViewDef.ArchivesMain)
    UIHelper.HideView(UIViewDef.GameMenu)
    Event.Brocast(InternalEvt.playHallAnimator)
    CommonHelper.GameFlowLog("files_theme_home_btn_home_click")
end

function M:OnClickTheme(go,item_info)
    local idx=item_info.data_idx;
    local data=item_info.data;
    local curTheme=self.themeSkin[idx]
    if UIHelper.IsViewShow(UIViewDef.ArchivesSingleModellingDetail) or UIHelper.IsViewShow(UIViewDef.ArchivesSingleModellingDisplay) then
        return
    end
    UIHelper.ShowView(UIViewDef.ArchivesSingleModellingDisplay,curTheme)
    CommonHelper.GameFlowLog("files_theme_home_list_theme_click",curTheme.theme_id)

end

function M:getAllSkinInfo(data,req_data)
    self.themeList:ReloadDatas()
    Event.Brocast(NetEvt.RefreshArchivesSkin2, data.data, req_data)
end
function M:RefreshArchivesSkin()
    self.archivesModel:getAllSkinInfo()
end


return M
