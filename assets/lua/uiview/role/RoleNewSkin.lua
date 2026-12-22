--[[
    皮肤列表
]]
--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/10/25 17:47:47
    Comment: 角色界面
]]
local TimerTable = require "Common/TimerTable"
--local DoTweenTable = require "Common/DOTweenTable"
local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)
local cache_vec3 = Vector3.New(0, 0, 0)
local cache_vec2 = Vector2.New(0, 0)
local UNKNOWN_SKIN_ID = EnumDefine.UnknowID.SkinID
local Application = UnityEngine.Application
local RuntimePlatform = UnityEngine.RuntimePlatform
local isPcPlatform = Application.platform == RuntimePlatform.WindowsPlayer or Application.isEditor or Application.platform == RuntimePlatform.OSXPlayer or Application.platform == RuntimePlatform.LinuxPlayer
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


function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    local uiElemsBinder = self.uiElemsBinder
    self.skin_list_view = UIListView.new(uiElemsBinder.skinListView, self.OnInitSkin, self.OnUpdateSkin, self)
    self.skin_list_view:SetCenterOnFun(uiElemsBinder.skinSwipe, self.OnCenterOn)
    self.skin_list_view:SetOnScrolling(self.OnScrolling);
    ---@type ShopModel
    self.shopModel = GameModules.ModelMgr:GetModel(EModelType.Shop)
    ---@type HallDiyDesignModel
    self.hallDiyDesignModel = GameModules.ModelMgr:GetModel(EModelType.HallDiyDesignModel)
    ---@type ShiningLadderModel
    self.celebrityModel=GameModules.ModelMgr:GetModel(EModelType.ShiningLadderModel)
end

function M:OnShow(select_skin_id,select_role_id,select_model)
    self.timerTable = TimerTable.new()
    self.uiElemsBinder.roleImg.gameObject:SetActive(false)
    local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    ---@type PlayerModel
    self.playerModel = playerModel
    if select_role_id == nil then
        self.select_role_id = self.playerModel:GetCurRoleID()
        self.role_info = self.playerModel:GetRoleInfoById(self.select_role_id)
    else
        self.role_info = self.playerModel:GetRoleInfoById(select_role_id)
    end
    self.select_role_id = select_role_id
    if select_model == nil then
        self.cur_select_model = self:GetCurRoleModel()
    else
        self.cur_select_model = select_model
    end
    self.isChange = false
    self.curUpdateRoleType = 0;
    self.select_skin_id = select_skin_id
    local role_data = self.playerModel:GetRoleInfo();
    if role_data ~= nil then
        self.role_list = role_data.roleList;
        if self.role_info == nil and self.select_role_id ~= nil then
            for k,v in pairs(self.role_list) do
                if v.roleID == self.select_role_id then
                    self.role_info = v;
                    break;
                end
            end
        end
    else
        self.roleList = nil;
        self.playerModel:getRoleInfo(0)
    end
    if self.role_info ~= nil then
        playerModel:getSkinInfo(self.role_info.roleID)
    else
        playerModel:getSkinInfo(self.select_role_id)
    end
    self.skin_list = {};
    self.cur_role_idx = 1;
    self.cur_skin_idx = 1;
    self:CheckRoleIdx();
    self:CheckLeftAndRightArrow();
    self.uiElemsBinder.changeNameBtn:SetActive(self.role_info and self.role_info.isOwn or false)
    local guideModel =  GameModules.ModelMgr:GetModel(EModelType.Guide)
    if guideModel:GetIsGuide() then

    else
        GameModules.ModelMgr:GetModel(EModelType.Task):viewAction(EnumDefine.TaskActionServer.ViewCharsOutfit);
    end
    CommonHelper.GameFlowLog("aciton_outfit_display")
end

function M:CheckRoleIdx( ... )
    if self.role_list ~= nil then
        for k,v in pairs(self.role_list) do
            if self.role_info == nil then
                if self.select_role_id ~= nil then
                    self.role_info = v;
                end
            end
            if self.select_role_id == v.roleID or (self.role_info ~= nil and self.role_info.roleID == v.roleID) then
                self.cur_role_idx = k;
            end
        end
        if self.role_info == nil and self.select_role_id == nil then
            self.role_info = self.role_list[1];
            self.select_role_id = self.role_info.roleID;
            self.cur_role_idx = 1;
        end
    end
end

function M:OnRefresh(select_skin_id, role_id)
    self.cur_select_model = self:GetCurRoleModel(role_id)
    self.role_info = self.playerModel:GetRoleInfoById(role_id)
    self.playerModel:getSkinInfo(role_id)
    self.select_skin_id = select_skin_id
end


function M:OnRefresh2(role_info, select_skin_id)

    self.cur_select_model = self:GetCurRoleModel(role_info.roleID)
    self.playerModel:getSkinInfo(role_info.roleID)
    self.role_info = role_info
    self.select_skin_id = select_skin_id
end

--订阅事件
function M:OnInitEvent()
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
    local uiElemsBinder = self.uiElemsBinder

    UITools.AddSelfClickHandle(self,uiElemsBinder.closeBtn,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.okBtn,self.OnClickOk)
    UITools.AddSelfClickHandle(self,uiElemsBinder.changeSkin,self.OnChangeSkin)
    UITools.AddSelfClickHandle(self,uiElemsBinder.changeSkinAndRole,self.OnChangeSkinAndRole)
    UITools.AddSelfClickHandle(self,uiElemsBinder.goToChangeRoleBtn,self.OnGoToChangeRoleBtn)

    UITools.AddSelfClickHandle(self, uiElemsBinder.lockBtn, self.OnGotoUnlock)
    UITools.AddSelfClickHandle(self, uiElemsBinder.checkRole, self.OnClickLiHui)
    UITools.AddSelfClickHandle(self, uiElemsBinder.skillPreviewBtn, self.OnClickPreview)
    UITools.AddSelfClickHandle(self, uiElemsBinder.goToCollect, self.OnGotoUnlock)
    UITools.AddSelfClickHandle(self, uiElemsBinder.changeNameBtn, self.OnClickChangeNameBtn)
    
    --UITools.AddSelfClickHandle(self, uiElemsBinder.roleNameInfo, self.OnClickLiHui)
    UITools.AddSelfClickHandle(self, uiElemsBinder.backHall, self.OnBackHall)
    UITools.AddSelfClickHandle(self, uiElemsBinder.chargingBtn, self.OnChargingBtnClick)
    UITools.AddSelfClickHandle(self, uiElemsBinder.infoBtn, self.OnInfoBtnClick)
    UITools.AddSelfClickHandle(self, uiElemsBinder.rightArrow, self.OnClickRight)
    UITools.AddSelfClickHandle(self, uiElemsBinder.leftArrow, self.OnClickLeft)
    UITools.AddSelfClickHandle(self, uiElemsBinder.switchModelBtn, self.OnClickSwitchModel)
    UITools.AddSelfOnDrag(self, self.uiElemsBinder.roleImg.gameObject, self.OnDrag,self.OnBeginDrag,self.OnEndDrag)
    

    Event.AddSelfListener(self, NetEvt.getSkinInfo, self.OnGetSkinInfo)
    Event.AddSelfListener(self, NetEvt.getRoleAndSkin, self.OnGetRoleAndSkin)
    Event.AddSelfListener(self, NetEvt.getRoleInfo, self.OnGetRoleInfo)
    Event.AddSelfListener(self, NetEvt.updateRoleInfo, self.OnUpdateRoleInfo)
    Event.AddSelfListener(self, NetEvt.roleWearSkin, self.UpdateRoleWearSkin)
    Event.AddSelfListener(self, NetEvt.buyProduct, self.OnBuyProduct)
    Event.AddSelfListener(self, InternalEvt.updateRoleName, self.UpdateRoleName)
    Event.AddSelfListener(self, InternalEvt.changeRoleModel, self.OnChangeRoleModel)
    --Event.AddSelfListener(self, NetEvt.userHomePage, self.OnUpdateSkinView)
end

function M:OnClickLiHui()
    local select_role_info = self.role_info
    local model = self.cur_select_model

    if self.select_skin_data == nil then
        return
    end

    if self.select_skin_data.skinID == 1001202 or self.select_skin_data.skinID == 1001203 then
        model = EnumDefine.RoleModel.Normal
    end

    local resName = CommonHelper.GetSpineResName(select_role_info.roleID,self.select_skin_data.skinID or 0,model)

    log("resName %s",resName)
    if CommonHelper.CheckRoleSpineExist(resName,false) then
        UIHelper.ShowView(UIViewDef.ShowRole, select_role_info.roleID, self.select_skin_data.skinID or 0,model,select_role_info.remark)
    else
        local resourceLoadModel = GameModules.ModelMgr:GetModel(EModelType.ResourceLoadModel)
        resourceLoadModel:LoadSpineRes({resName},function(state)
            if state == true then
                UIHelper.ShowView(UIViewDef.ShowRole, select_role_info.roleID,self.select_skin_data.skinID or 0,model,select_role_info.remark)
            end
        end,true)
    end
end

function M:OnBuyProduct()
    --刷新下角色
    self.playerModel:getRoleInfo(0, true)
    local role_info = self.role_info
    self.playerModel:getSkinInfo(self.role_info.roleID)
end

function M:UpdateRoleName(roleID,remark)
    if roleID == self.role_info.roleID then
        self.uiElemsBinder.roleName.text = remark
    end
end

function M:OnInfoBtnClick()
    UIHelper.ShowView(UIViewDef.RoleDes, self.role_info,self.role_info.recentSkinId,nil,nil,nil,self.role_info.model)
    self:Close()
--[[
    if UIHelper.IsViewShow(UIViewDef.Role) then
        local mainRoleView = UIHelper.FindView(UIViewDef.Role)
        mainRoleView:OnRoleInfoBtn(self.role_info.roleID)
        self:Close()
    else
        --额外改变
        self.cur_tab_idx = 1
        csharp.PlayerPrefs.SetInt("play_select_tab_idx", 1)
        UIHelper.ShowView(UIViewDef.Role,self.role_info.roleID)
        local mainRoleView = UIHelper.FindView(UIViewDef.Role)
        mainRoleView:OnRoleInfoBtn(self.role_info.roleID)
        self:Close()
    end]]
end

function M:OnChargingBtnClick(skinID)
    UIHelper.ShowView(UIViewDef.RoleCharging, self.role_info.roleID,skinID)
    self:Close()
    --[[if UIHelper.IsViewShow(UIViewDef.Role) then
        local mainRoleView = UIHelper.FindView(UIViewDef.Role)
        mainRoleView:OnRoleGrowBtn(self.role_info.roleID,skinID)
        self:Close()
    else
        --额外改变
        self.cur_tab_idx = 1
        csharp.PlayerPrefs.SetInt("play_select_tab_idx", 1)
        UIHelper.ShowView(UIViewDef.Role,self.role_info.roleID)
        local mainRoleView = UIHelper.FindView(UIViewDef.Role)
        mainRoleView:OnRoleGrowBtn(self.role_info.roleID)
        self:Close()
    end]]
end

function M:OnClickChangeNameBtn()
    UIHelper.ShowView(UIViewDef.RoleNewChangeName,self.role_info.roleID,self.select_skin_data.skinID,self.role_info.model)
end

function M:OnGotoUnlock( ... )
    if self.select_skin_data ~= nil then
        ---@type ShopModel
        local shopModel = GameModules.ModelMgr:GetModel(EModelType.Shop)
        if self.select_skin_data.is_src then
            if self.role_info.source == EnumDefine.RoleSource.Draw or self.role_info.isCanGet then
                --UIHelper.ShowView(UIViewDef.Draw)
                CommonHelper.GameFlowLog("character_no_character_go_btn",self.role_info.roleID)
                shopModel:JumpToHaveRolePool(self.role_info.roleID)
            end
        else

            log("the self.select_skin_data.source is %s",self.select_skin_data.source)
            if self.select_skin_data.isOptionalSelling then--如果是新手自选皮肤
                UIHelper.ShowView(UIViewDef.Shop, EnumDefine.storeFirst.skinFeatured,nil,nil,self.select_skin_data.skinID)
                return;
            end
            if self.select_skin_data.source == EnumDefine.SkinSource.Awaken then
                if self.role_info.isOwn == true then
                    self:OnChargingBtnClick(self.select_skin_data.skinID) --self.role_info.roleID,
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
                            self:OnBackHall();
                        end
                    end
                end
            end
        end
    end
end

function M:OnChangeSkin( ... )
    if self.select_skin_data == nil then
        return
    end
    if self.select_skin_data.skinID == UNKNOWN_SKIN_ID then
        return
    end

    if not self.role_info.isOwn then
        CommonHelper.ShowTips(i18NStr.CHARACTER_LIST_TOAST_UNRECRUITED)
        return
    end

    if self.select_skin_data.skinID == self.playerModel:GetRecentlyWearSkin(self.role_info.roleID) then
        return
    end

    if not self.playerModel:IsOwnSkin(self.role_info.roleID, self.select_skin_data.skinID) and self.select_skin_data.skinID ~= 0 then
        return
    end
    local model = self.cur_select_model
    if self.select_skin_data.skinID == 1001202 or self.select_skin_data.skinID == 1001203 then
        model = EnumDefine.RoleModel.Normal
    end
    
    if model == EnumDefine.RoleModel.Black and self.role_info.exp < self.role_info.maxExp then
        model = EnumDefine.RoleModel.Normal
    end
    self.playerModel:roleWearSkin(self.role_info.roleID,self.select_skin_data.skinID,model)
    self.isChange = true
end

function M:OnGoToChangeRoleBtn()
    UIHelper.ShowView(UIViewDef.DecoratDesign,4)
end

function M:OnChangeSkinAndRole( ... )
    if self.select_skin_data == nil then
        return
    end
    if self.select_skin_data.skinID == UNKNOWN_SKIN_ID then
        return
    end

    if not self.role_info.isOwn then
        CommonHelper.ShowTips(i18NStr.CHARACTER_LIST_TOAST_UNRECRUITED)
        return
    end

    if self.role_info.isHide then
        CommonHelper.ShowTips(i18NStr.CHARACTER_DISPLAY_ERROR)
        return
    end

    if self.select_skin_data.skinID == self.playerModel:GetRecentlyWearSkin(self.role_info.roleID) then
        return
    end

    if not self.playerModel:IsOwnSkin(self.role_info.roleID, self.select_skin_data.skinID) and self.select_skin_data.skinID ~= 0 then
        return
    end
    local model = self.cur_select_model
    if self.select_skin_data.skinID == 1001202 or self.select_skin_data.skinID == 1001203 then
        model = EnumDefine.RoleModel.Normal
    end

    if model == EnumDefine.RoleModel.Black and self.role_info.exp < self.role_info.maxExp then
        model = EnumDefine.RoleModel.Normal
    end

    self.playerModel:updateRoleInfo(self.role_info.roleID, self.select_skin_data.skinID,model)
    self.curUpdateRoleType = 2
    self.isChange = true
end

function M:OnClickOk()
    if self.select_skin_data == nil then
        return
    end
    if self.select_skin_data.skinID == UNKNOWN_SKIN_ID then
        return
    end

    if not self.role_info.isOwn then
        --CommonHelper.ShowTips(i18NStr.CHARACTER_LIST_TOAST_UNRECRUITED)
        if self.role_info.source == EnumDefine.RoleSource.Draw or self.role_info.isCanGet then
           self:JumpToHaveRolePool2()
        else
            UIHelper.ShowView(UIViewDef.CommonConfirm,i18NStr.CHARACTER_OUTFITS_DONTHAVE_POPUP2,nil,nil,nil,i18NStr.ACHIEVE_BAT_011,nil,nil,true,i18NStr.ACHIEVE_TITLE_TIP)
        end
        return
    end

    if self.select_skin_data.skinID == self.playerModel:GetRecentlyWearSkin(self.role_info.roleID) then
        return
    end

    if not self.playerModel:IsOwnSkin(self.role_info.roleID, self.select_skin_data.skinID) and self.select_skin_data.skinID ~= 0 then
        return
    end
    local model = self.cur_select_model
    if self.select_skin_data.skinID == 1001202 or self.select_skin_data.skinID == 1001203 then
        model = EnumDefine.RoleModel.Normal
    end
    
    if model == EnumDefine.RoleModel.Black and self.role_info.exp < self.role_info.maxExp then
        model = EnumDefine.RoleModel.Normal
    end


    if self.role_info.roleID == self.playerModel:GetCurRoleID() then
        self.playerModel:updateRoleInfo(self.role_info.roleID, self.select_skin_data.skinID,model)
        self.isChange = true
        self.curUpdateRoleType = 1
    else
        self.playerModel:roleWearSkin(self.role_info.roleID,self.select_skin_data.skinID,model)
        self.isChange = true
    end
end

function M:JumpToHaveRolePool1()
    CommonHelper.GameFlowLog("character_outfit_unawake_go_popup_display",self.role_info.roleID)
    UIHelper.ShowView(UIViewDef.CommonConfirm,i18NStr.CHARACTER_OUTFITS_UNAWAKE_POPUP1,function()
        CommonHelper.GameFlowLog("character_outfit_unawake_go_popup_btn_click", self.role_info.roleID)
        self.shopModel:JumpToHaveRolePool(self.role_info.roleID)
    end,nil,nil,i18NStr.BAG_TO_GET,nil,nil,true,i18NStr.ACHIEVE_TITLE_TIP)
end

function M:JumpToHaveRolePool2()
    CommonHelper.GameFlowLog("character_outfit_no_character_have_outfit_go_popup_display",self.role_info.roleID,self.select_skin_data.skinID)
    UIHelper.ShowView(UIViewDef.CommonConfirm,i18NStr.CHARACTER_OUTFITS_DONTHAVE_POPUP1,function()
        CommonHelper.GameFlowLog("character_outfit_no_character_have_outfit_go_popup_btn_click", self.role_info.roleID,self.select_skin_data.skinID)
        self.shopModel:JumpToHaveRolePool(self.role_info.roleID)
    end,nil,nil,i18NStr.BAG_TO_GET,nil,nil,true,i18NStr.ACHIEVE_TITLE_TIP)
end

function M:OnBeginDrag( eventData )
    
end

function M:OnDrag(eventData )
    -- body
end

function M:OnEndDrag(eventData )
    if self.role_info and self.role_info.isHide then
        return
    end
    if eventData.position.x > eventData.pressPosition.x then--右
        self:OnClickLeft();
    else
        self:OnClickRight();
    end
end

local role_config = Configuration.role_config
local function RoleSortFun(a, b)
    if a.isOwn ~= b.isOwn then
        if a.isOwn then
            return true
        else
            return false
        end
    else
        local a_cfg = role_config[a.roleID]
        local b_cfg = role_config[b.roleID]
        if a_cfg ~= nil and b_cfg ~= nil then
            return a_cfg.sort < b_cfg.sort
        else
            return a.roleID < b.roleID
        end
        --return a.roleID < b.roleID

    end
end


function M:OnGetRoleInfo(req_role_info, req_data)
     --排序
    table.sort(req_role_info.roleList, RoleSortFun)
    --默认选择正在使用的
    local remove_idx
    if self.select_role_head_idx == nil then
        for _, role_info in ipairs(req_role_info.roleList) do
            if Configuration.role_config[role_info.roleID] == nil then
                remove_idx = _
            end
        end
    end
    if remove_idx ~= nil then
        table.remove(req_role_info.roleList, remove_idx)
    end
    self.role_list = req_role_info.roleList;
    if self.role_info == nil and self.select_role_id ~= nil then
        for k,v in pairs(self.role_list) do
            if v.roleID == self.select_role_id then
                self.role_info = v;
                break;
            end
        end
    end
    self.cur_select_model = self:GetCurRoleModel()
    self:CheckRoleIdx();
    self:CheckLeftAndRightArrow();
end


function M:OnBackHall( ... )
    UIHelper.HideView(UIViewDef.Role)
    self:Close()
end

--检测左右箭头
function M:CheckLeftAndRightArrow( ... )
    if self.role_list ~= nil then
        self.uiElemsBinder.rightArrow:SetActive(false);
        self.uiElemsBinder.leftArrow:SetActive(false);
        if self.role_info and self.role_info.isHide then
            return
        end
        if self.cur_role_idx > 1 then
            self.uiElemsBinder.leftArrow:SetActive(true);
        end
        if self.cur_role_idx < #self.role_list then
            self.uiElemsBinder.rightArrow:SetActive(true);
        end 
    end
end

function M:OnClickRight( ... )
    if self.role_list ~= nil then
        local idx = self.cur_role_idx + 1;
        if idx <= #self.role_list then
            self.cur_role_idx = idx
        end
        self.select_skin_data = nil
        self.role_info = self.role_list[self.cur_role_idx]
        self:OnRefresh2(self.role_info);
        self:CheckLeftAndRightArrow();
    end
end

function M:OnClickLeft( ... )
    if self.role_list ~= nil then
        local idx = self.cur_role_idx - 1;
        if idx >= 1 then
            self.cur_role_idx = idx
        end
        self.select_skin_data = nil
        self.role_info = self.role_list[self.cur_role_idx]
        self:OnRefresh2(self.role_info)
        self:CheckLeftAndRightArrow()
    end
end

function M:OnClickPreview()
    local select_role_info = self.role_info
    if self.select_role_info then
        return
    end
    local model = self.cur_select_model
    local role_id = select_role_info.roleID
    local skin_id = self.select_skin_data.skinID
    CommonHelper.ShowSkillPreview(role_id,skin_id,model)
    CommonHelper.GameFlowLog("character_outfit_animation_click",skin_id,role_id)
end

function M:OnClickClose()
    self:Close()
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    self.playerModel:getRoleInfo(0)
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    self.select_skin_data = nil
    self.select_skin_data_idx = nil
    Event.Brocast(InternalEvt.Play_Role_Anim)
end

--界面销毁
function M:OnDestroy()
end

function M:OnClickSkinItem(go, item_info)
    self.skin_list_view:SmoothScrollTo(item_info.data_idx)
end

function M:OnDoubleClickSkinItem(go, item_info)
    self.select_skin_data = item_info.data
    self:OnClickOk()
end

function M:OnInitSkin(itemGo)
    local item_info = {}
    local elemsBinder = CommonHelper.GetUIElemBinder(itemGo)
    
    item_info.elemsBinder = elemsBinder
    item_info.itemGo = itemGo
    UITools.AddSelfClickHandle(self, itemGo, self.OnClickSkinItem, item_info)
    if isPcPlatform == true then
        UITools.AddSelfDoubleClickHandle(self, itemGo, self.OnDoubleClickSkinItem, item_info)
    end
    return item_info
end

function M:OnUpdateSkin(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    elemsBinder.skinLevelFlag.gameObject:SetActive(false)
    elemsBinder.speciallFlag.gameObject:SetActive(false)
    elemsBinder.randomFlag.gameObject:SetActive(false)
    local useSkinID = self.playerModel:GetUseSkinID()
    local roleID = self.playerModel:GetCurRoleID()
    if self.select_skin_data_idx == data_idx then
        item_info.elemsBinder.select:SetActive(true)
        elemsBinder.root.localScale = cache_vec3:Set(1, 1, 1)
    else
        item_info.elemsBinder.select:SetActive(false)
        elemsBinder.root.localScale = cache_vec3:Set(0.9, 0.9, 0.9)
    end
    
    if data.skinID == UNKNOWN_SKIN_ID then
       -- elemsBinder.skinTypeTxt.text = i18NStr.SKIN_UNKNOW_TIPS
       -- elemsBinder.unlockTxt.text = ""
        elemsBinder.use:SetActive(false)
        elemsBinder.avatar.sprite = UIHelper.LoadRoleImg(self.role_info.roleID, -1,nil, self.uiResLoaderCmptCache)
        elemsBinder.avatar:SetNativeSize()
        elemsBinder.avatar.transform.anchoredPosition = cache_vec2:Set(8, -130)
        elemsBinder.avatar.transform.localScale = cache_vec3:Set(0.4, 0.4, 0.4)
        elemsBinder.lockRoot:SetActive(false)
        elemsBinder.timeBg:SetActive(false)
        --elemsBinder.unknowRoot:SetActive(true)
        --elemsBinder.unknow.sprite = LocalizationUtil.GetLanSprite("personal_icon_comingsoon", EnumDefine.AtlasName.PersonalInfo, self.uiResLoaderCmptCache)
        return
    end
    local matchRoleInfo = self.hallDiyDesignModel:GetEquipRoleInfo()
    --item_info.itemGo.transform:SetSiblingIndex(1)
    local model = self.role_info.model
    if data.skinID == 1001202 or data.skinID == 1001203 then
        model = 0
    end
    if item_info.siblingIndex then
        item_info.itemGo.transform:SetSiblingIndex(item_info.siblingIndex)
        elemsBinder.unlockImg.color = item_info.color;
        elemsBinder.root.localScale = item_info.localScale;
    end
    --elemsBinder.unknowRoot:SetActive(false)
    elemsBinder.userDesc.text = i18NStr.CBARACTER_USE_BTN
    elemsBinder.randomFlagDesc.text = i18NStr.RANDOM_LOGO_DISPLAY
    if data.is_src then
       if get_is_special_role_and_skin(self.role_info.roleID,0) then
          elemsBinder.avatar.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("PersonalEx", "skin_poster_10012")
          elemsBinder.avatar:SetNativeSize()
          elemsBinder.avatar.transform.anchoredPosition = cache_vec2:Set(0, 0)
          elemsBinder.avatar.transform.localScale = cache_vec3:Set(1, 1, 1)
        else
            UIHelper.LoadRoleImg(self.role_info.roleID, 0,model, self.uiResLoaderCmptCache, elemsBinder.avatar, EnumDefine.ShowRolePanel.PersonalPopup)
            local pos = elemsBinder.avatar.transform.anchoredPosition 
            elemsBinder.avatar.transform.anchoredPosition = cache_vec2:Set(pos.x * 0.5, pos.y * 0.5 )
            elemsBinder.avatar.transform.localScale = cache_vec3:Set(0.5, 0.5, 0.5)
       end
        elemsBinder.unlock:SetActive(false)
        elemsBinder.timeBg:SetActive(false)
        if item_info.showUnlock then
            elemsBinder.unlock:SetActive(true)
        end
        if matchRoleInfo.isRand then
            elemsBinder.use:SetActive(false)
            elemsBinder.randomFlag:SetActive(self.hallDiyDesignModel:IsMatchRoleRandoming(self.role_info.roleID,data.skinID))
        else
            elemsBinder.use:SetActive(useSkinID == 0 and roleID == self.role_info.roleID)
        end
        CommonHelper.CheckPassRewardFlagBySkinId(0,elemsBinder.passRwardFlag,elemsBinder.passLevel,elemsBinder.passFlag,self.uiResLoaderCmptCache)
        return
    end
    if get_is_special_role_and_skin(self.role_info.roleID,data.skinID) then
        elemsBinder.avatar.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("PersonalEx", "skin_poster_10012_1")
        elemsBinder.avatar:SetNativeSize()
        elemsBinder.avatar.transform.anchoredPosition = cache_vec2:Set(0, 0)
        elemsBinder.avatar.transform.localScale = cache_vec3:Set(1, 1, 1)
    else
        UIHelper.LoadRoleImg(self.role_info.roleID, data.skinID,model, self.uiResLoaderCmptCache, elemsBinder.avatar, EnumDefine.ShowRolePanel.PersonalPopup)
        local pos = elemsBinder.avatar.transform.anchoredPosition 
        elemsBinder.avatar.transform.anchoredPosition = cache_vec2:Set(pos.x * 0.5, pos.y * 0.5 )
        elemsBinder.avatar.transform.localScale = cache_vec3:Set(0.5, 0.5, 0.5)
    end
    if data.isOwn == false and data.expirationTime ~= nil and data.expirationTime > 0 and data.isCanGet == true then
        elemsBinder.timeBg:SetActive(true)
        local d,h,m,s = DateUtil.TimeToDMS(data.expirationTime);
        if d > 0 then
            --显示天数
            elemsBinder.timeDesc.text = string.format(i18NStr.SHOP_SKIN_LESS_1,d,h);
        else
            --显示小时
            elemsBinder.timeDesc.text = string.format(i18NStr.SHOP_SKIN_LESS_2,h,m);
        end
    else
        elemsBinder.timeBg:SetActive(false)
    end
    
    elemsBinder.unlock:SetActive(not data.isOwn)
    if item_info.showUnlock then
        elemsBinder.unlock:SetActive(true)
    end
    if matchRoleInfo.isRand then
        elemsBinder.use:SetActive(false)
        elemsBinder.randomFlag:SetActive(self.hallDiyDesignModel:IsMatchRoleRandoming(self.role_info.roleID,data.skinID))
    else
        elemsBinder.use:SetActive(useSkinID == data.skinID and roleID == self.role_info.roleID)
    end

    local skinCfg = Configuration.role_skin_config[data.skinID]
    elemsBinder.speciallFlag.sprite = LocalizationUtil.GetLanSprite("icon", "SpecialPackKokuraWed", self.uiResLoaderCmptCache)
    elemsBinder.speciallFlag.gameObject:SetActive(self.celebrityModel:CheckShiningLadderSkin(data.skinID))
    if skinCfg and skinCfg.skin_level and skinCfg.skin_level > 0 then
        elemsBinder.skinLevelFlag.gameObject:SetActive(true)
        elemsBinder.skinLevelFlag.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.Shop, "shop_skin_level_" .. skinCfg.skin_level)
        elemsBinder.skinLevelFlag:SetNativeSize()
    else
        elemsBinder.skinLevelFlag.gameObject:SetActive(false)
    end

    CommonHelper.CheckPassRewardFlagBySkinId(data.skinID,elemsBinder.passRwardFlag,elemsBinder.passLevel,elemsBinder.passFlag,self.uiResLoaderCmptCache)
end

function M:CalScroll()
    if self.skin_list_view ~= nil and self.skin_list_view.item_go_2_data ~= nil then
        local total = 0
        local objList = {};
        local maxDis = 536
        for obj,data in pairs(self.skin_list_view.item_go_2_data) do
            if obj ~= nil then
                total = total + 1;
                local rect = obj.transform;
                local _dis = math.abs(rect.localPosition.x)
                local scale = Mathf.Lerp(1, 0.60, _dis/maxDis);
                local alpha = Mathf.Lerp(0, 1, _dis/180);
                local color = data.elemsBinder.unlockImg.color
                color.a = alpha;
                data.elemsBinder.unlockImg.color = color
                table.insert(objList,{obj=rect,scale=_dis,elemsBinder=data.elemsBinder,data=data})
                data.elemsBinder.root.localScale = Vector3(scale,scale,scale)
                data.color = color
                data.localScale = Vector3(scale,scale,scale)
            end
        end
        table.sort(objList,function ( data1,data2 )
            return data1.scale > data2.scale;
        end)
        local total = #objList
        for k,data in pairs(objList) do
            data.obj:SetSiblingIndex(k)
            data.data.siblingIndex = k
            if k < total then
                data.elemsBinder.unlock:SetActive(true)
                data.data.showUnlock = true
            else
                data.elemsBinder.unlock:SetActive(false)
                data.data.showUnlock = false
            end
        end
    end
end

function M:OnScrolling( ... )
    self:CalScroll()
end 

function M:OnCenterOn(item_info, idx, pre_item_info)
    if pre_item_info ~= nil then
        pre_item_info.elemsBinder.select:SetActive(false)
        pre_item_info.elemsBinder.frame:SetActive(true)
    end
    if item_info ~= nil then
        item_info.elemsBinder.select:SetActive(true)
        item_info.elemsBinder.frame:SetActive(false)
        item_info.elemsBinder.root.localScale = cache_vec3:Set(1, 1, 1)
        self.select_skin_data = item_info.data
        self.select_skin_data_idx = idx
        if self.on_select_skin_func ~= nil then
            self.on_select_skin_func(item_info.data.skinID, item_info.data)
        end
        local skinID = self.select_skin_data.skinID
        if item_info.data.is_src then
            self.uiElemsBinder.skinName.text = i18NStr.skin_name_src
        else
            local skin_name = i18NStr["skin_name_" .. skinID]
            self.uiElemsBinder.skinName.text = skin_name
        end

        local useSkinID = self.playerModel:GetUseSkinID()
        local useRoleID = self.playerModel:GetCurRoleID()
        local roleID = self.role_info.roleID
        local role_cfg = Configuration.role_config[roleID]
        if role_cfg ~= nil then
            self.uiElemsBinder.roleName.text = self.playerModel:GetRoleRealName(self.role_info, skinID)
            self.uiElemsBinder.roleCV.text = string.format("CV: %s", i18NStr["role_cv_name_" .. role_cfg.id])
        end
        self.uiElemsBinder.camp.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("RoleNew", "chess_logo_"..role_cfg.camp)
        self.uiElemsBinder.camp:SetNativeSize()
        
        local role_data = self.playerModel:GetRoleInfoById(role_cfg.id)
        if role_data then
            self.cur_select_model = role_data.model
        end

        if skinID == 1001202 or skinID == 1001203 then
            self.cur_select_model = EnumDefine.RoleModel.Normal
        end

        local model = self.cur_select_model
        CommonHelper.GameFlowLog("character_outfit_display",skinID,role_cfg.id)
        UIHelper.LoadRoleImg(role_cfg.id, skinID,model, self.uiResLoaderCmptCache, self.uiElemsBinder.roleImg, EnumDefine.ShowRolePanel.Role)
        self.uiElemsBinder.roleImg.gameObject:SetActive(true)
        self.uiElemsBinder.unknowImg:SetActive(false)
        self.uiElemsBinder.okBtnAnim:SetState(EnumDefine.ButtonState.Normal)
        self.uiElemsBinder.goToChangeRoleBtn:SetActive(false)
        if (self.select_skin_data.skinID ~= 0 and self.select_skin_data.isOwn) or (self.select_skin_data.skinID == 0 and self.role_info.isOwn)  then
            self.uiElemsBinder.roleImg.color = Color.New(1, 1, 1)
            self.uiElemsBinder.lockBtn:SetActive(false)
            local matchRoleInfo = self.hallDiyDesignModel:GetEquipRoleInfo()
            local curRoleIsRandom = false
            local matchRoleIsRandom = matchRoleInfo.isRand
            for i,roleData in pairs(matchRoleInfo.randRoleDatas) do
                if roleData.roleID == self.role_info.roleID then
                    curRoleIsRandom = true
                    break
                end
            end
            if matchRoleIsRandom and curRoleIsRandom then
                self.uiElemsBinder.goToChangeRoleBtn:SetActive(true)
                self.uiElemsBinder.roleState:SetActive(false)
                self.uiElemsBinder.okBtn:SetActive(false)
                self.uiElemsBinder.changeSkin:SetActive(false)
                self.uiElemsBinder.changeSkinAndRole:SetActive(false)
                self.uiElemsBinder.okTips.gameObject:SetActive(false)
            else
                local old_skin_id = self.playerModel:GetRecentlyWearSkin(self.role_info.roleID)
                if old_skin_id == skinID  then
                    self.uiElemsBinder.roleState:SetActive(true)
                    self.uiElemsBinder.okBtn:SetActive(false)
                    self.uiElemsBinder.changeSkin:SetActive(false)
                    self.uiElemsBinder.changeSkinAndRole:SetActive(false)
                    self.uiElemsBinder.okTips.gameObject:SetActive(false)
                    self.uiElemsBinder.stateDesc.text = i18NStr.CHARACTER_OUTFITS_WEARING;
                else
                    self.uiElemsBinder.roleState:SetActive(false)
                    self.uiElemsBinder.okBtn:SetActive(true)
                    self.uiElemsBinder.okTips.gameObject:SetActive(true)
                    if self.role_info.isOwn then
                        self.uiElemsBinder.okBtnAnim:SetState(EnumDefine.ButtonState.Normal)
                        if useRoleID ~= self.role_info.roleID then
                            self.uiElemsBinder.okBtn:SetActive(false)
                            self.uiElemsBinder.changeSkin:SetActive(true)
                            local isRoleRadom = self.hallDiyDesignModel:IsEquipRoleRandom()
                            self.uiElemsBinder.changeSkinAndRole:SetActive(not isRoleRadom and not curRoleIsRandom)
                        else
                            self.uiElemsBinder.okBtn:SetActive(true)
                            self.uiElemsBinder.changeSkin:SetActive(false)
                            self.uiElemsBinder.changeSkinAndRole:SetActive(false)
                        end
                    else
                        self.uiElemsBinder.okBtnAnim:SetState(EnumDefine.ButtonState.Gray)
                    end
                end
            end
        else
           self.uiElemsBinder.roleImg.color = Color.New(180/255, 180/255, 180/255)
           self.uiElemsBinder.lockBtn:SetActive(true)
           self.uiElemsBinder.roleState:SetActive(true)
           self.uiElemsBinder.okBtn:SetActive(false)
           self.uiElemsBinder.changeSkin:SetActive(false)
           self.uiElemsBinder.changeSkinAndRole:SetActive(false)
           
           self.uiElemsBinder.okTips.gameObject:SetActive(false)
           if item_info.data.source == EnumDefine.SkinSource.Activity then
                local skin_cfg = Configuration.role_skin_config[skinID]
                local activityName = "";
                if skin_cfg.activity_list ~= nil and skin_cfg.activity_list[1] ~= nil then
                    local activityData;
                    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
                    local _activityType = skin_cfg.activity_list[1];
                    for k, v in pairs(skin_cfg.activity_list) do
                        local activityType = tonumber(v)
                        --新皮肤
                        activityData = activityModel:GetAimActivityByType(activityType)
                        if activityData ~= nil then
                            _activityType = activityType
                        end
                    end
                    activityName = i18NStr["ACTIVITY_NAME_".._activityType]
                end
                self.uiElemsBinder.stateDesc.text = string.format(i18NStr["CHARACTER_OUTFITS_RIGHT_GETWAY_" .. item_info.data.source],activityName)
           else
               if item_info.data.source == nil then
                   self.uiElemsBinder.stateDesc.text = i18NStr["role_source_" .. self.role_info.source]
               else
                   self.uiElemsBinder.stateDesc.text = i18NStr["CHARACTER_OUTFITS_RIGHT_GETWAY_" .. item_info.data.source]
               end
           end
           self.uiElemsBinder.getState.gameObject:SetActive(false)
           self.uiElemsBinder.goToCollect.gameObject:SetActive(false)
            -- --显示立即获取
            if item_info.data.is_src then
                if self.role_info.source == EnumDefine.RoleSource.Draw or self.role_info.isCanGet then
                    self.uiElemsBinder.goGet.text = i18NStr.CHARACTER_TIPS_BTN_OBTAINNOW--["role_source_" .. self.role_info.source].." >>"
                    self.uiElemsBinder.goToCollect.gameObject:SetActive(true)
                else
                    self.uiElemsBinder.getState.text = i18NStr["role_source_" .. self.role_info.source]
                    self.uiElemsBinder.getState.gameObject:SetActive(true)
                end
            else
                if item_info.data.source == EnumDefine.SkinSource.Awaken
                        or item_info.data.source == EnumDefine.SkinSource.Draw
                        or item_info.data.source == EnumDefine.SkinSource.Exchange
                        or item_info.data.source == EnumDefine.SkinSource.SpecialPack
                        or item_info.data.source == EnumDefine.SkinSource.NewPoolGift
                then

                    if item_info.data.source == EnumDefine.SkinSource.Exchange and item_info.data.isCanGet == false then
                        self.uiElemsBinder.getState.text = i18NStr["skin_source_" .. item_info.data.source]
                        self.uiElemsBinder.getState.gameObject:SetActive(true)
                    elseif item_info.data.source == EnumDefine.SkinSource.NewPoolGift then --特别礼包特殊处理下
                        local has = CommonHelper.IsSpecialPackOpen(EnumDefine.SpecialPackType.NewPoolGift)
                        if has then
                            self.uiElemsBinder.goGet.text = i18NStr.CHARACTER_TIPS_BTN_OBTAINNOW--["skin_source_" .. item_info.data.source].." >>"
                            self.uiElemsBinder.goToCollect.gameObject:SetActive(true)
                        else
                            self.uiElemsBinder.getState.text = i18NStr["skin_source_" .. 9]
                            self.uiElemsBinder.getState.gameObject:SetActive(true)
                            self.uiElemsBinder.goToCollect.gameObject:SetActive(false)
                        end
                    else
                        self.uiElemsBinder.goGet.text = i18NStr.CHARACTER_TIPS_BTN_OBTAINNOW--["skin_source_" .. item_info.data.source].." >>"
                        self.uiElemsBinder.goToCollect.gameObject:SetActive(true)
                    end
                elseif (item_info.data.source == EnumDefine.SkinSource.Pass or item_info.data.source == EnumDefine.SkinSource.ClothDraw) then
                    if item_info.data.isCanGet  then
                        self.uiElemsBinder.goGet.text = i18NStr.CHARACTER_TIPS_BTN_OBTAINNOW
                        self.uiElemsBinder.goToCollect.gameObject:SetActive(true)
                    else
                        self.uiElemsBinder.getState.text = i18NStr["skin_source_" .. item_info.data.source]
                        self.uiElemsBinder.getState.gameObject:SetActive(true)
                    end
                elseif item_info.data.source == EnumDefine.SkinSource.Login then
                    self.uiElemsBinder.getState.text = i18NStr.CHARACTER_OUTFITS_LEFT_GETWAY_EVENT
                    self.uiElemsBinder.getState.gameObject:SetActive(true)
                else
                    if item_info.data.source == EnumDefine.SkinSource.Activity then
                        local skin_cfg = Configuration.role_skin_config[skinID]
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
                                self.uiElemsBinder.goGet.text = i18NStr.CHARACTER_TIPS_BTN_OBTAINNOW--["skin_source_" .. item_info.data.source].." >>"
                                self.uiElemsBinder.goToCollect.gameObject:SetActive(true)
                            else
                                self.uiElemsBinder.getState.text = i18NStr["skin_source_" .. item_info.data.source]
                                self.uiElemsBinder.getState.gameObject:SetActive(true)
                            end
                        end
                    else
                        self.uiElemsBinder.getState.text = i18NStr["skin_source_" .. item_info.data.source]
                        self.uiElemsBinder.getState.gameObject:SetActive(true)
                    end
                end
                --新手自选皮肤
                if item_info.data.isOptionalSelling then
                    self.uiElemsBinder.goGet.text = i18NStr.CHARACTER_TIPS_BTN_OBTAINNOW
                    self.uiElemsBinder.goToCollect.gameObject:SetActive(true)
                    self.uiElemsBinder.getState.gameObject:SetActive(false)
                end
            end
        end
        self:UpdateBloodSuckerInfo(self.role_info);
    end
end

function M:OnUpdateSkinView()
    self.playerModel:getSkinInfo(self.role_info.roleID)
end

function M:OnChangeRoleModel()
    local role_data = self.playerModel:GetRoleInfoById(self.role_info.roleID)
    if role_data and self.role_info.roleID == EnumDefine.SpecialRole.LongGirl then
        self.cur_select_model = role_data.model
    end
end

function M:GetCurRoleModel(role_id)
    local curRoleModel = self.cur_select_model or 0
    local curRoleId = role_id or self.select_role_id
    if curRoleId then
        local roleInfo = self.playerModel:GetRoleInfoById(curRoleId)
        curRoleModel = roleInfo.model
    end
    return curRoleModel
end


function M:SelectSkin(skinID)
    local select_skin_idx
    for _, skin_data in ipairs(self.skin_info_list) do
        if skin_data.skinID == skinID then
            select_skin_idx = _
            break
        end
    end
    if select_skin_idx ~= nil then
        self.skin_list_view:SmoothScrollTo(select_skin_idx)
    else
        local old_skin_id = self.playerModel:GetRecentlyWearSkin(self.role_info.roleID)
        if old_skin_id then
            for _, skin_data in ipairs(self.skin_info_list) do
                if skin_data.skinID == old_skin_id then
                    select_skin_idx = _
                    break
                end
            end
            self.skin_list_view:SmoothScrollTo(select_skin_idx)
        else
            self.skin_list_view:SmoothScrollTo(1)
        end
    end
end

function M:UpdateRoleWearSkin( data, req_data )
    local list_data = self.skin_list_view.list_data;
    if list_data ~= nil then
        for k,v in pairs(list_data) do
            if v.skinID == req_data.skinID then
                v.isOwn = true;
                break;
            end
        end
        local item = self.skin_list_view:GetItemInfoByDataIdx(self.select_skin_data_idx)
        if item ~= nil then
            self.cur_select_model = req_data.model
            self.skin_list_view:RefreshData()
            self:OnCenterOn(item,self.select_skin_data_idx);
            self.timerTable:Append(function()
                self:CalScroll()
            end, 0.01, 1)
        end
    end
    if self.isChange then
        self.isChange = false
        CommonHelper.ShowTips(i18NStr.CHARACTER_OUTFITS_TOAST)
    end
end

function M:OnUpdateRoleInfo(data, req_data)
    -- if req_data.roleID == self.role_info.roleID then
    --     self.skin_list_view:ReloadDatas()
    -- end
    if self.select_skin_data_idx == nil then
        self.select_skin_data_idx = 1
    end
    local item = self.skin_list_view:GetItemInfoByDataIdx(self.select_skin_data_idx)
    if item ~= nil then
        self.cur_select_model = req_data.model
        -- self:OnUpdateSkin(item,item.data,self.select_skin_data_idx);
        self.skin_list_view:RefreshData()
        self:OnCenterOn(item,self.select_skin_data_idx);
        self.timerTable:Append(function()
            self:CalScroll()
        end, 0.01, 1)
        if self.isChange then
            self.isChange = false
            if self.curUpdateRoleType == 1 then
                CommonHelper.ShowTips(i18NStr.CHARACTER_OUTFITS_TOAST)
            elseif self.curUpdateRoleType == 2 then
                CommonHelper.ShowTips(i18NStr.CHARACTER_OUTFITS_BTN_EQUIP_USE_TOAST)
            else
                CommonHelper.ShowTips(i18NStr.CHARACTER_LIST_TOAST_SUCCESS)
            end
            self.curUpdateRoleType = 0
        end
    end
end

function M:OnGetSkinInfo(data, req_data)
    table.insert(data, 1, {is_src = true, skinID = 0, isOwn = true})
    self.skin_list[req_data.roleID] = data
    if req_data.roleID == self.role_info.roleID then
        self.skin_info_list = data
        --加上原皮
        --table.insert(data, 1, {is_src = true, skinID = 0, isOwn = true})
       -- table.insert(data, {skinID = UNKNOWN_SKIN_ID})
        --默认选择正在使用的皮肤
        local select_skin_idx
        local cur_user_skin_id = self.select_skin_id
        if cur_user_skin_id == nil then
           cur_user_skin_id = self.select_skin_data ~= nil and self.select_skin_data.skinID or self.playerModel:GetRecentlyWearSkin(self.role_info.roleID)
        end
        self.select_role_id = nil;
        if cur_user_skin_id ~= 0 then
            for _, skin_data in ipairs(data) do
                if skin_data.skinID == cur_user_skin_id then
                    select_skin_idx = _
                    break
                end
            end
        end
        self.skin_list_view:UpdateListData(data)
        if select_skin_idx ~= nil then
            self.skin_list_view:SmoothScrollTo(select_skin_idx)
        else
            self.skin_list_view:SmoothScrollTo(1)
        end
        self.select_skin_id = nil
        self:SelectSkin(cur_user_skin_id)
        self.timerTable:Append(function()
            self:CalScroll()
        end, 0.01, 1)
    end
end

function M:OnClickSwitchModel()
    if self.select_skin_data == nil then
        return
    end
    local matchRoleInfo = self.hallDiyDesignModel:GetEquipRoleInfo()
    local curRoleIsRandom = false
    for i,roleData in pairs(matchRoleInfo.randRoleDatas) do
        if roleData.roleID == 10012 and matchRoleInfo.isRand then
            curRoleIsRandom = true
            break
        end
    end
    if curRoleIsRandom then
        CommonHelper.ShowTips(i18NStr.error_code_910)
        return
    end

    local role_info = self.role_info
    local has_skin = true
    --判断皮肤是否拥有
    if not self.playerModel:IsOwnSkin(role_info.roleID, self.select_skin_data.skinID) and self.select_skin_data.skinID ~= 0 then
        has_skin = false
    end

    local is_use_role = self.playerModel:GetCurRoleID() == role_info.roleID
    local is_use_skin = self.playerModel:GetUseSkinID() == self.select_skin_data.skinID

     if not role_info.isOwn or role_info.exp < role_info.maxExp or has_skin == false then
        --改变立绘形态
        self.cur_select_model = self.cur_select_model == EnumDefine.RoleModel.Normal and EnumDefine.RoleModel.Black or EnumDefine.RoleModel.Normal
        local model = self.cur_select_model
        if self.select_skin_data.skinID == 1001202 or self.select_skin_data.skinID == 1001203 then
            model = EnumDefine.RoleModel.Normal
        end
        UIHelper.LoadRoleImg(role_info.roleID, self.select_skin_data.skinID,model, self.uiResLoaderCmptCache, self.uiElemsBinder.roleImg, EnumDefine.ShowRolePanel.Role)
        self:UpdateBloodSuckerInfo(role_info)
        Event.Brocast(InternalEvt.local_change_role_model,model)
        return
    end
    
    local change_model = self.cur_select_model == EnumDefine.RoleModel.Normal and EnumDefine.RoleModel.Black or EnumDefine.RoleModel.Normal
    local skin_id = self.select_skin_data.skinID
    if is_use_role == true then
        self.playerModel:updateRoleInfo(role_info.roleID, self.select_skin_data.skinID,change_model)
        self.curUpdateRoleType = 1
    else
        self.playerModel:roleWearSkin(role_info.roleID,self.select_skin_data.skinID,change_model)
        self.curUpdateRoleType = 1
    end
    self.isChange = true
    --播语音
    -- 白天 -> 黑夜
    SoundManager.StopAudioByType(SoundType.PreVoice)
    SoundManager.StopAudioByType(SoundType.RoleAuto)
    SoundManager.PlayWithRole(role_info.roleID,skin_id,change_model,5001, SoundType.RoleAuto)

end


--刷新吸血鬼信息
function M:UpdateBloodSuckerInfo(role_info)
    local uiElemsBinder = self.uiElemsBinder
    local is_multi_model = role_info.roleID == 10012 and (self.select_skin_data.skinID == 0 or self.select_skin_data.skinID == 1001201)
    if is_multi_model then
        uiElemsBinder.progressNode:SetActive(true)
        uiElemsBinder.switchModelBtn:SetActive(true)
        uiElemsBinder.black:SetActive(self.cur_select_model == EnumDefine.RoleModel.Black)
        uiElemsBinder.white:SetActive(self.cur_select_model == EnumDefine.RoleModel.Normal)
        local is_unlock_model = role_info.exp >= role_info.maxExp 
        local is_black_model = self.cur_select_model == EnumDefine.RoleModel.Black

        if self.select_skin_data.skinID == 0 or self.select_skin_data.skinID == nil then
            uiElemsBinder.bloodLock:SetActive(not is_unlock_model and is_black_model and role_info.isOwn)
        elseif self.select_skin_data.skinID == 1001201 then
            if self.playerModel:IsOwnSkin(role_info.roleID, self.select_skin_data.skinID) then
                uiElemsBinder.bloodLock:SetActive(not is_unlock_model and is_black_model and role_info.isOwn)
            else
                uiElemsBinder.bloodLock:SetActive(false)
            end
        elseif self.select_skin_data.skinID == 1001202 or self.select_skin_data.skinID == 1001203 then
            uiElemsBinder.bloodLock:SetActive(false)
        end
        uiElemsBinder.progressNode:SetActive(((not is_unlock_model) or (not role_info.isOwn)))
        uiElemsBinder.progress.fillAmount = role_info.exp / role_info.maxExp
        uiElemsBinder.progressVal.text = string.format("%s/%scc",role_info.exp,role_info.maxExp)
    else
        uiElemsBinder.switchModelBtn:SetActive(false)
        uiElemsBinder.progressNode:SetActive(false)
    end
end


function M:OnGetRoleAndSkin(data, req_data)
    if req_data.roleID == self.role_info.roleID then
        self:OnGetSkinInfo(data.skinList, req_data)
    end
end

function M:SetSelectSkinFun(cb_fun)
    self.on_select_skin_func = cb_fun
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    self.uiElemsBinder.unGet.text = i18NStr.CHARACTER_TEXT_NOTOWNED
    self.uiElemsBinder.skillPreviewTxt.text = i18NStr.CHARACTER_ANIMATION
end

return M
