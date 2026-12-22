--[[
    %@des
]]
--local TimerTable = require "Common/TimerTable"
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
---@class ArchivesSingleModellingDisplay
---@field mask UnityEngine.GameObject
---@field bg UnityEngine.GameObject
---@field modellingDesTxt UnityEngine.UI.Text
---@field modellingNameTxt UnityEngine.UI.Text
---@field themeProgressTxt UnityEngine.UI.Text
---@field banner UnityEngine.UI.Image
---@field modellingList UnityEngine.GameObject
---@field backBtn UnityEngine.GameObject
---@field backMainBtn UnityEngine.GameObject
---@field scrollbar UnityEngine.GameObject
---@field modellingItem UnityEngine.GameObject
---@field sellObj UnityEngine.GameObject
---@field modellingList UnityEngine.GameObject
---@field teamContent UnityEngine.RectTransform
---@field animRoot UnityEngine.Animator

---@class ModellingItem
---@field select UnityEngine.GameObject
---@field lockObj UnityEngine.GameObject
---@field themeNameTxt UnityEngine.UI.Text
---@field modellingNameTxt UnityEngine.UI.Text
---@field avatar UnityEngine.UI.Image
---@field skinLevelFlag UnityEngine.UI.Image
---@field skinBtn UnityEngine.GameObject
---@field saleObj UnityEngine.GameObject
function M:OnBindVariable()
    ---@type ArchivesSingleModellingDisplay
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

-- 定义状态优先级
local statusPriority = {
    [true] = 1,  -- 上架中
    [false] = 2,  -- 未上架
}

--吸血鬼预览图不一样，特殊显示
local get_is_special_role_and_skin = function(role_id,skin_id)
    if role_id == 10012 then
        if skin_id == 0 or skin_id == 1001201 then
            return true
        end
        return false
    end
    return false
end

local cache_vec2 = Vector2.New(0, 0)
local cache_vec3 = Vector3.New(0, 0, 0)

local role_skin=Configuration.role_skin_config
function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    ---@type ArchivesModel
    self.archivesModel=GameModules.ModelMgr:GetModel(EModelType.ArchivesModel)
end

function M:OnShow(themeCfg)
    --self.timerTable = TimerTable.new()
    self.isClosing=false
    self.uiElemsBinder.modellingItem:SetActive(false)
    self.themeCfg=themeCfg
    UIHelper.LoadThemeBanner(self.uiElemsBinder.banner,themeCfg.theme_img,self.uiResLoaderCmptCache)
    self.uiElemsBinder.modellingDesTxt.text=i18NStr[themeCfg.theme_desc]
    self.uiElemsBinder.modellingNameTxt.text=i18NStr[themeCfg.theme_name]
    self.modellingList=SimpleListView.new(self.uiElemsBinder.teamContent,self.uiElemsBinder.modellingItem,self.OnModellingInit,self.OnModellingUpdate,self)
    self.cur_select_skin=0


    local fitterSkins={}
    local index=1
    for k,v in pairs(self.themeCfg.theme_skin) do
        local skin=self.archivesModel:GetSkinInfo(v)
        if skin then
            fitterSkins[index]={index=index,skinId=v}
            --table.insert(fitterSkins,v)
            index=index+1
        end
    end

    table.sort(fitterSkins,function(a, b)
        local aSkin=self.archivesModel:GetSkinInfo(a.skinId)
        local bSkin=self.archivesModel:GetSkinInfo(b.skinId)
        -- 先排上架   再排顺序
        local flaga = aSkin.isSale or aSkin.isCanGet 
        local flagb = bSkin.isSale or bSkin.isCanGet
        local statusComparison = statusPriority[flaga] - statusPriority[flagb]
        if statusComparison == 0 then
            -- 如果状态相同，则比较id
            return a.index < b.index
        else
            return statusComparison < 0
        end
    end)


    self.modellingList:UpdateListData(fitterSkins)
    self.modellingList:ScrollTo(1)
    self:RefreshArchivesSkin()


end

--订阅事件
function M:OnInitEvent()
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.backBtn,self.OnClickClose)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.backMainBtn,self.OnClickBackMain)
    Event.AddSelfListener(self,NetEvt.RefreshArchivesSkin2,self.RefreshArchivesSkin)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    self.isClosing=false
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

function M:OnModellingInit(item_info)
    local cur_idx=item_info.data_idx;
    ---@type ModellingItem
    local elemsBinder=item_info.elemsBinder;
    UITools.RemoveSelfClickHandle(self,elemsBinder.skinBtn)
    UITools.AddSelfClickHandle(self,elemsBinder.skinBtn,self.OnClickRole,item_info)

end

function M:OnModellingUpdate(item_info,data,index)
    local cur_idx=item_info.data_idx;
    ---@type ModellingItem
    local elemsBinder=item_info.elemsBinder;
    local skinId=data.skinId
    local skinCfg=role_skin[skinId]
    if skinCfg ==nil then
        logError("skin is nil !! skilId:%s",skinId)
        return
    end

    --elemsBinder.avatar.sprite = UIHelper.LoadRoleImg(skinCfg.role_id, skinCfg.skin_id,nil, self.uiResLoaderCmptCache)
    --elemsBinder.avatar:SetNativeSize()
    --elemsBinder.avatar.transform.anchoredPosition = cache_vec2:Set(8, 30)
    --elemsBinder.avatar.transform.localScale = cache_vec3:Set(0.4, 0.4, 0.4)

    if get_is_special_role_and_skin(skinCfg.role_id,skinCfg.skin_id) then
        elemsBinder.avatar.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("PersonalEx", "skin_poster_10012_1")
        elemsBinder.avatar:SetNativeSize()
        elemsBinder.avatar.transform.anchoredPosition = cache_vec2:Set(0, 0)
        elemsBinder.avatar.transform.localScale = cache_vec3:Set(1, 1, 1)
    else
        UIHelper.LoadRoleImg(skinCfg.role_id, skinCfg.skin_id,nil, self.uiResLoaderCmptCache, elemsBinder.avatar, EnumDefine.ShowRolePanel.PersonalPopup)
        local pos = elemsBinder.avatar.transform.anchoredPosition
        elemsBinder.avatar.transform.anchoredPosition = cache_vec2:Set(pos.x * 0.5, pos.y * 0.5 )
        elemsBinder.avatar.transform.localScale = cache_vec3:Set(0.62, 0.62, 0.62)
        --elemsBinder.avatar:SetNativeSize()
    end

    if  skinCfg.skin_level and skinCfg.skin_level > 0 then
        elemsBinder.skinLevelFlag.gameObject:SetActive(true)
        elemsBinder.skinLevelFlag.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.Shop, "shop_skin_level_" .. skinCfg.skin_level)
        elemsBinder.skinLevelFlag:SetNativeSize()
    else
        elemsBinder.skinLevelFlag.gameObject:SetActive(false)
    end
    local skinInfo= self.archivesModel:GetSkinInfo(skinId)
    elemsBinder.lockObj:SetActive(not skinInfo.isHas)
    elemsBinder.select:SetActive(false)
    local specail_get = false
    if skinInfo.isCanGet then
        specail_get = true
    end 
    elemsBinder.saleObj:SetActive(skinInfo and (specail_get or skinInfo.isSale))
    elemsBinder.themeNameTxt.text=i18NStr["skin_name_" .. skinId]
    local role_name = i18NStr["role_name_" .. skinInfo.roleID]
    elemsBinder.modellingNameTxt.text=role_name

end

-----------------------事件-------------------------------------------------

function M:OnClickClose()
    if self.isClosing then
        return;
    end
    self.isClosing=true
    self.uiElemsBinder.animRoot:Play("ASMD_Exit",0,0);
    self:DelayClose(0.3)
    CommonHelper.GameFlowLog("files_theme_detail_btn_back_click")
end
function M:OnClickBackMain()
    if self.isClosing then
        return;
    end
    self:Close()
    UIHelper.HideView(UIViewDef.ArchivesMain)
    UIHelper.HideView(UIViewDef.ArchivesModelingMain)
    UIHelper.HideView(UIViewDef.GameMenu)
    Event.Brocast(InternalEvt.playHallAnimator)
    CommonHelper.GameFlowLog("files_theme_detail_btn_home_click")
end

function M:OnClickRole(go,item_info)
    if self.isClosing then
        return;
    end
    local skinId=item_info.data.skinId

    local skinInfo= self.archivesModel:GetSkinInfo(skinId)
    if not skinInfo.isHas then
       -- return
    end
    if self.cur_select_skin == skinId then
        --return
    end
    self.cur_select_skin=skinId
    self.modellingList:ReloadDatas()
    UIHelper.ShowView(UIViewDef.ArchivesSingleModellingDetail,skinId,self.themeCfg)
    CommonHelper.GameFlowLog("files_theme_detail_list_skin_click",skinId)

end

function M:RefreshArchivesSkin()
    local isSale=false
    local progress=0
    local allSkins=0
    for k,v in pairs(self.themeCfg.theme_skin) do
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

    self.uiElemsBinder.themeProgressTxt.text=string.format(i18NStr.dossier_outfit_text_get,progress,allSkins)
    self.uiElemsBinder.sellObj:SetActive(isSale)
    self.modellingList:ReloadDatas()
end


return M
