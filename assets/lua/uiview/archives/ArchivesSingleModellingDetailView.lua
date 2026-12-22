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
---@class ArchivesSingleModellingDetailBinder
---@field mask UnityEngine.GameObject
---@field bg UnityEngine.GameObject
---@field camp_logo UnityEngine.GameObject
---@field role UnityEngine.UI.Image
---@field modelingNameTxt UnityEngine.UI.Text
---@field modelingDesTxt UnityEngine.UI.Text
---@field portraitBtn UnityEngine.GameObject
---@field animaBtn UnityEngine.GameObject
---@field not_Available UnityEngine.GameObject
---@field already_owned UnityEngine.GameObject
---@field getButton UnityEngine.GameObject
---@field noStockTips UnityEngine.UI.Text
---@field backBtn UnityEngine.GameObject
---@field backMainBtn UnityEngine.GameObject
---@field modellingList UnityEngine.GameObject
---@field modellingItem UnityEngine.GameObject
---@field teamContent UnityEngine.RectTransform
---@field themeLogo UnityEngine.UI.Image
---@field themeNameTxt UnityEngine.UI.Text
---@field themeNameTxt2 UnityEngine.UI.Text
function M:OnBindVariable()
    ---@type ArchivesSingleModellingDetailBinder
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
    ---@type PlayerModel
    self.playerModel=GameModules.ModelMgr:GetModel(EModelType.Player)
    ---@type ShopModel
    self.shopModel = GameModules.ModelMgr:GetModel(EModelType.Shop)
end

function M:OnShow(skinId,themeCfg)
    --self.timerTable = TimerTable.new()
    self.isClosing=false
    self.themeCfg=themeCfg
    self.uiElemsBinder.modellingItem:SetActive(false)
    local theme_name = i18NStr[themeCfg.theme_name]
    if skinId == 1004902 or skinId == 1001306 or skinId == 1002404 or skinId == 1006502 or skinId == 1005103 or skinId == 2001302 then
        theme_name = i18NStr.SKIN_THEME_TAG_28_1
    end
    self.uiElemsBinder.themeNameTxt2.text = theme_name
    self.cur_select_skin=skinId
    self:ShowSkin(skinId)
    self.modellingList=SimpleListView.new(self.uiElemsBinder.teamContent,self.uiElemsBinder.modellingItem,self.OnModellingInit,self.OnModellingUpdate,self)
    self.fitterSkins={}
    local index=1
    for k,v in pairs(self.themeCfg.theme_skin) do
        local skin=self.archivesModel:GetSkinInfo(v)
        if skin then
            self.fitterSkins[index]={index=index,skinId=v}
            index=index+1
        end
    end

    table.sort(self.fitterSkins,function(a, b)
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

    self.modellingList:UpdateListData(self.fitterSkins)
    local showIndex=1
    for k,v in pairs(self.fitterSkins) do
        if v.skinId == skinId then
            showIndex=k
            break
        end
    end
    self.modellingList:ScrollTo(showIndex)
end

--订阅事件
function M:OnInitEvent()
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.backBtn,self.OnClickClose)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.backMainBtn,self.OnClickBackMain)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.animaBtn,self.OnClickAnima)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.portraitBtn,self.OnClickPortraitBtn)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.already_owned,self.OnClickAlready)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.not_Available,self.OnClickNotAvailable)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.getButton,self.OnClickGetBtn)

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
    elemsBinder.select:SetActive(self.cur_select_skin == skinId)

   
    elemsBinder.saleObj:SetActive(skinInfo and (skinInfo.isSale or skinInfo.isCanGet))
    local skin_name = CommonHelper.GetRealSkinName(skinId)
    elemsBinder.themeNameTxt.text=skin_name
    local role_name = i18NStr["role_name_" .. skinInfo.roleID]
    elemsBinder.modellingNameTxt.text=role_name
end

function M:ShowSkin(skinId)

    --print("展示皮肤："..tostring(skinId))
    self.skinCfg=role_skin[skinId]

    local roleCfg=Configuration.role_config[self.skinCfg.role_id]
    for k,v in pairs(Configuration.aossier_team_config) do
        if v.camp_id== roleCfg.camp then
            self.uiElemsBinder.camp_logo.sprite=self.uiResLoaderCmptCache:LoadSprite(EResType.camplogo, v.camp_logo);
        end

    end
    --local teamCfg=Configuration.aossier_team_config[roleCfg.camp]
   -- self.uiElemsBinder.camp_logo.sprite=self.uiResLoaderCmptCache:LoadSprite(EResType.camplogo, teamCfg.camp_logo);
    --logError("teamCfg.camp_logo:"..tostring(teamCfg.camp_logo))

    self.uiElemsBinder.modelingDesTxt.text=i18NStr["SKIN_DESC_"..skinId]
    --UIHelper.LoadRoleImg(self.skinCfg.role_id, skinId,nil, self.uiResLoaderCmptCache, self.uiElemsBinder.role, EnumDefine.ShowRolePanel.Role)
    UIHelper.LoadRoleImg(self.skinCfg.role_id, skinId,nil, self.uiResLoaderCmptCache, self.uiElemsBinder.role, EnumDefine.ShowRolePanel.Role)


    local skinInfo= self.archivesModel:GetSkinInfo(skinId)
    self.select_skin_data=skinInfo
    self.role_info=self.playerModel:GetRoleInfoById(skinInfo.roleID)
    local hasSkin=skinInfo.isHas
    local inScale=skinInfo.isSale

    if hasSkin then
        --self.uiElemsBinder.not_Available:SetActive(false)
        --self.uiElemsBinder.getButton:SetActive(false)
        self.uiElemsBinder.already_owned:SetActive(true)
    else
        --self.uiElemsBinder.not_Available:SetActive(not inScale)
        --self.uiElemsBinder.getButton:SetActive(inScale)
        self.uiElemsBinder.already_owned:SetActive(false)
    end

    self.uiElemsBinder.not_Available:SetActive(false)
    self.uiElemsBinder.getButton:SetActive(false)
    --判断皮肤的获取途径
    if skinInfo.source == EnumDefine.SkinSource.Awaken
            or skinInfo.source == EnumDefine.SkinSource.Draw
            or skinInfo.source == EnumDefine.SkinSource.Exchange
            or skinInfo.source == EnumDefine.SkinSource.SpecialPack
            or skinInfo.source == EnumDefine.SkinSource.NewPoolGift
    then
        if skinInfo.source == EnumDefine.SkinSource.Exchange and skinInfo.isCanGet == false then
            self.uiElemsBinder.not_Available:SetActive(true)
        elseif skinInfo.source == EnumDefine.SkinSource.NewPoolGift then --特别礼包特殊处理下
            local has = CommonHelper.IsSpecialPackOpen(EnumDefine.SpecialPackType.NewPoolGift)
            if has then
                self.uiElemsBinder.getButton:SetActive(true)
            else
                self.uiElemsBinder.not_Available:SetActive(true)
            end
        else
            self.uiElemsBinder.getButton:SetActive(true)
        end
    elseif (skinInfo.source == EnumDefine.SkinSource.Pass or skinInfo.source == EnumDefine.SkinSource.ClothDraw) then
        if skinInfo.isCanGet and not hasSkin  then
            self.uiElemsBinder.getButton:SetActive(true)
        else
            self.uiElemsBinder.not_Available:SetActive(true)
        end
    else
        if skinInfo.source == EnumDefine.SkinSource.Activity then
            local skin_cfg = Configuration.role_skin_config[skinInfo.skinId or skinInfo.skinID]
            if skin_cfg.activity_list[1] ~= nil then
                local _activityData;
                local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
                local _activityType = skin_cfg.activity_list[1];
                for k, v in pairs(skin_cfg.activity_list) do
                    local activityType = tonumber(v)
                    --新皮肤
                    local activityData = activityModel:GetAimActivityByType(activityType)
                    if activityData ~= nil then
                        _activityType = activityType
                        _activityData = activityData
                    end
                end
                --新皮肤
                if _activityData ~= nil then--存在这个活动时
                    self.uiElemsBinder.getButton:SetActive(true)
                else
                    self.uiElemsBinder.not_Available:SetActive(true)
                end
            end
        else
            self.uiElemsBinder.not_Available:SetActive(true)
        end
    end

    log("the skinInfo is %s",TableUtil.ToString(skinInfo))
    self.uiElemsBinder.themeNameTxt.text=i18NStr["skin_name_" .. skinId]
    self.uiElemsBinder.modelingNameTxt.text= i18NStr["role_name_" .. skinInfo.roleID]
    self.uiElemsBinder.noStockTips.text=""
   -- logError(string.format("isOwn:%s  LeftTime:%s   isCanGet:%s ",skinInfo.isOwn,skinInfo.LeftTime,skinInfo.isCanGet))
    if skinInfo.isHas == false and skinInfo.LeftTime ~= nil and skinInfo.LeftTime > 0 and skinInfo.isCanGet == true then

        local time=  DateUtil.Sec2DHMS(skinInfo.LeftTime)
        if time.day > 0 then
            --显示天数
            self.uiElemsBinder.noStockTips.text = string.format(i18NStr.SHOP_SKIN_LESS_1,time.day,time.hour);
        else
            --显示小时
            self.uiElemsBinder.noStockTips.text = string.format(i18NStr.SHOP_SKIN_LESS_2,time.hour,time.min);
        end
    end

    CommonHelper.GameFlowLog("files_theme_skin_display",skinId)


end

-----------------------事件-------------------------------------------------

function M:OnClickClose()
    if self.isClosing then
        return;
    end
    self.isClosing=true
    self.uiElemsBinder.animRoot:Play("ASMDP_Exit",0,0);
    self:DelayClose(0.3)
    CommonHelper.GameFlowLog("files_theme_skin_btn_back_ckick",self.skinCfg.skin_id)
end
function M:OnClickBackMain()
    if self.isClosing then
        return;
    end
    self:Close()
    UIHelper.HideView(UIViewDef.ArchivesMain)
    UIHelper.HideView(UIViewDef.ArchivesModelingMain)
    UIHelper.HideView(UIViewDef.ArchivesSingleModellingDisplay)
    UIHelper.HideView(UIViewDef.GameMenu)
    Event.Brocast(InternalEvt.playHallAnimator)
    CommonHelper.GameFlowLog("files_theme_skin_btn_home_ckick",self.skinCfg.skin_id)
end
function M:OnClickAnima()
    if self.isClosing then
        return;
    end
    local role_id = self.skinCfg.role_id
    local skin_id = self.skinCfg.skin_id
    CommonHelper.ShowSkillPreview(role_id,skin_id)
    CommonHelper.GameFlowLog("files_theme_skin_btn_anime_ckick",skin_id)
end

function M:OnClickPortraitBtn()
    if self.isClosing then
        return;
    end
    local role_id = self.skinCfg.role_id
    local skin_id = self.skinCfg.skin_id

    UIHelper.ShowView(UIViewDef.ShowRole, role_id, skin_id)
    CommonHelper.GameFlowLog("files_theme_skin_btn_view_ckick",skin_id)

end
function M:OnClickAlready()
    if self.isClosing then
        return;
    end
    --提示已拥有
    CommonHelper.ShowTxtTips(i18NStr.dossier_outfit_btn_click_tips_1)
end

function M:OnClickNotAvailable()
    if self.isClosing then
        return;
    end
    --提示未上架
    CommonHelper.ShowTxtTips(i18NStr.dossier_outfit_btn_click_tips_2)
end


function M:OnClickRole(go,item_info)
    if self.isClosing then
        return;
    end
    local skinId=item_info.data.skinId
    local isUnLock=true
    if not isUnLock then
        return
    end
    if self.cur_select_skin == skinId then
        return
    end
    self.cur_select_skin=skinId
    self.modellingList:ReloadDatas()
    self:ShowSkin(skinId)

end

function M:OnClickGetBtn( ... )
    if self.isClosing then
        return;
    end
    CommonHelper.GameFlowLog("files_theme_skin_btn_buy_skin_ckick",self.skinCfg.skin_id)
    --logError("前往获取")
    ---整段逻辑都是从 RoleNewSkin 的 OnGotoUnlock 方法中复制的，
    if self.select_skin_data ~= nil then
        ---@type ShopModel
        local shopModel = GameModules.ModelMgr:GetModel(EModelType.Shop)
        if self.select_skin_data.is_src then
            if self.role_info.source == EnumDefine.RoleSource.Draw or self.role_info.isCanGet then
                --UIHelper.ShowView(UIViewDef.Draw)
                shopModel:JumpToHaveRolePool(self.role_info.roleID)
            end
        else

            log("the self.select_skin_data.source is %s",self.select_skin_data.source)

            if self.select_skin_data.source == EnumDefine.SkinSource.Awaken then
                if self.role_info.isOwn == true then
                    --self:OnChargingBtnClick(self.select_skin_data.skinID) --self.role_info.roleID,
                    --UIHelper.ShowView(UIViewDef.RoleCharging,self.role_info.roleID,self.select_skin_data.skinID,0)
                    --策划又不要了 -.-
                    --Event.Brocast(InternalEvt.openChargingAwakeView)
                else
                    --CommonHelper.ShowTips(i18NStr.CHARACTER_LIST_TOAST_UNRECRUITED)
                    -- --显示立即获取
                    if self.role_info.source == EnumDefine.RoleSource.Draw or self.role_info.isCanGet then
                        self:JumpToHaveRolePool1()
                    else
                        UIHelper.ShowView(UIViewDef.CommonConfirm,i18NStr.CHARACTER_OUTFITS_UNAWAKE_POPUP2,nil,nil,nil,i18NStr.ACHIEVE_BAT_011,nil,nil,true,i18NStr.ACHIEVE_TITLE_TIP)
                    end
                end
            elseif self.select_skin_data.source == EnumDefine.SkinSource.Draw then
                UIHelper.ShowView(UIViewDef.Draw)
            elseif self.select_skin_data.source == EnumDefine.SkinSource.Exchange and self.select_skin_data.isCanGet == true then
                UIHelper.ShowView(UIViewDef.Shop,EnumDefine.storeFirst.skin,0,0,self.select_skin_data.skinID)
            elseif self.select_skin_data.source == EnumDefine.SkinSource.Task and self.select_skin_data.isCanGet == true then
                if self.role_info.roleID == EnumDefine.SpecialRole.EnomiyaMio and self.role_info.isOwn then
                    UIHelper.ShowView(UIViewDef.EnomiyaSpecialTask,self.role_info.roleID)
                elseif self.role_info.roleID == EnumDefine.SpecialRole.LongGirl and self.role_info.isOwn then
                    UIHelper.ShowView(UIViewDef.DragonTask,self.role_info.roleID,self.cur_select_model)
                elseif self.role_info.roleID == EnumDefine.SpecialRole.RuYueLiSha  and self.role_info.isOwn then
                    UIHelper.ShowView(UIViewDef.RuYueLiShaTask,self.role_info.roleID)
                elseif self.role_info.roleID == EnumDefine.SpecialRole.Gemini  and self.role_info.isOwn then
                    UIHelper.ShowView(UIViewDef.GeminiTask,self.role_info.roleID,self.cur_select_model)
                elseif self.role_info.roleID == EnumDefine.SpecialRole.WeiLe  and self.role_info.isOwn then
                    UIHelper.ShowView(UIViewDef.WeiLeTask,self.role_info.roleID,self.cur_select_model)
                elseif self.role_info.roleID == EnumDefine.SpecialRole.LuoQiYa  and self.role_info.isOwn then
                    UIHelper.ShowView(UIViewDef.LuoQiYaTask,self.role_info.roleID,self.cur_select_model)
                elseif self.role_info.roleID == EnumDefine.SpecialRole.MiXiao  and self.role_info.isOwn then
                    UIHelper.ShowView(UIViewDef.BuPoMiXiaoTask,self.role_info.roleID,self.cur_select_model)
                elseif self.role_info.roleID == EnumDefine.SpecialRole.Kaisi  and self.role_info.isOwn then
                    UIHelper.ShowView(UIViewDef.KaisiTask,self.role_info.roleID,self.cur_select_model)
                else
                    --CommonHelper.ShowTips(i18NStr.CHARACTER_LIST_TOAST_UNRECRUITED)
                    if self.shopModel:FindRoleInUpPool(self.role_info.roleID) ~= nil then
                        self:JumpToHaveRolePool1()
                    else
                        UIHelper.ShowView(UIViewDef.CommonConfirm,i18NStr.CHARACTER_OUTFITS_UNAWAKE_POPUP2,nil,nil,nil,i18NStr.ACHIEVE_BAT_011,nil,nil,true,i18NStr.ACHIEVE_TITLE_TIP)
                    end
                end
            elseif self.select_skin_data.source == EnumDefine.SkinSource.SpecialPack then
                if self.select_skin_data.isCanGet then
                    if self.select_skin_data.skinID == 1000105 or self.select_skin_data.skinID == 1000205 then
                        if self.select_skin_data.skinID == 1000105 then
                            UIHelper.ShowView(UIViewDef.SpecialPack, false, EnumDefine.SpecialPackType.NewGiftQM)
                        elseif self.select_skin_data.skinID == 1000205 then
                            UIHelper.ShowView(UIViewDef.SpecialPack, false, EnumDefine.SpecialPackType.NewGiftHN)
                        end
                    elseif self.select_skin_data.skinID == 1000104 then
                        UIHelper.ShowView(UIViewDef.SpecialPack, false, EnumDefine.SpecialPackType.WeddingDress)
                    end
                else
                    CommonHelper.ShowTips(i18NStr.ACTIVITY_ARD_END)
                end
            elseif self.select_skin_data.source == EnumDefine.SkinSource.NewPoolGift then
                local has = CommonHelper.IsSpecialPackOpen(EnumDefine.SpecialPackType.NewPoolGift)
                if has then
                    --专项引荐获取
                    UIHelper.ShowView(UIViewDef.SpecialPack,false,EnumDefine.SpecialPackType.NewPoolGift,self.select_skin_data.skinID)
                end
            elseif self.select_skin_data.source == EnumDefine.SkinSource.Pass then
                ItemHelper.router_294001()
            elseif self.select_skin_data.source == EnumDefine.SkinSource.ClothDraw then
                if self.select_skin_data.skinID == 1000905 then
                    ItemHelper.router_234002()
                elseif self.select_skin_data.skinID == 1001405 then
                    ItemHelper.router_275001()
                elseif self.select_skin_data.skinID == 1002107 then
                    ItemHelper.router_311001()
                elseif self.select_skin_data.skinID == 1002206 then
                    ItemHelper.router_361001()
                elseif self.select_skin_data.skinID == 1003406 then
                    ItemHelper.router_448001()
                elseif self.select_skin_data.skinID == 1005005 then
                    ItemHelper.router_517001()
                end
            elseif self.select_skin_data.source == EnumDefine.SkinSource.ShopGrocery then
                UIHelper.ShowView(UIViewDef.Shop, EnumDefine.storeFirst.sundryExchange)
            else
                if self.select_skin_data.source == EnumDefine.SkinSource.Activity then
                    local skin_cfg = Configuration.role_skin_config[self.select_skin_data.skinID]
                    if skin_cfg.activity_list[1] ~= nil then
                        local _activityData;
                        local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
                        local _activityType = skin_cfg.activity_list[1];
                        for k, v in pairs(skin_cfg.activity_list) do
                            local activityType = tonumber(v)
                            --新皮肤
                            local activityData = activityModel:GetAimActivityByType(activityType)
                            if activityData ~= nil then
                                _activityType = activityType
                                _activityData = activityData
                            end
                        end
                        if _activityData ~= nil then--存在这个活动时
                            if activityType == EnumDefine.ActivityType.NewerSevenDays then
                                UIHelper.ShowView(UIViewDef.NewerTenDaysTask)
                            else
                                UIHelper.ShowView(UIViewDef.Activity,_activityData)
                            end
                            self:OnClickBackMain()
                        end
                    end
                end
            end
        end
    end
end

function M:JumpToHaveRolePool1()
    CommonHelper.GameFlowLog("character_outfit_unawake_go_popup_display",self.role_info.roleID)
    UIHelper.ShowView(UIViewDef.CommonConfirm,i18NStr.CHARACTER_OUTFITS_UNAWAKE_POPUP1,function()
        CommonHelper.GameFlowLog("character_outfit_unawake_go_popup_btn_click", self.role_info.roleID)
        self.shopModel:JumpToHaveRolePool(self.role_info.roleID)
    end,nil,nil,i18NStr.BAG_TO_GET,nil,nil,true,i18NStr.ACHIEVE_TITLE_TIP)
end


function M:RefreshArchivesSkin()
    self.modellingList:ReloadDatas()
    self:ShowSkin(self.cur_select_skin)
end
return M
