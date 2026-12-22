--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/10/26 13:08:00
    Comment: 角色养成
]]
local TimerTable = require "Common/TimerTable"
local SimpleListView = require "UIView/Common/SimpleListView"
local UIViewBase = require "Modules/UIView/UIViewBase"
local PrefabLoader = require "Modules/Resource/PrefabLoader"
local SpineInteractive = require "UIView/Common/SpineInteractive"

local M = class(UIViewBase)
local friendLvRadio = 0.63
local lastLvRadios = {0.755,0.885,1}

function M:ctor()

end

function M:OnInit(viewGo)
    ---@type UIResLoaderComponent
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.spineInteractive = SpineInteractive.new(self)

    local uiElemsBinder = self.uiElemsBinder
    self.charging_list_view = SimpleListView.new(uiElemsBinder.content, uiElemsBinder.giftItem, self.OnInitChargingItem, self.OnUpdateChargingItem, self)
    self.friendLvBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.friendLv)
    self.lvBinder = {}
    self.vowLvBinder = {}
    for k,v in pairs(self.friendLvBinder.lvList) do
        self.lvBinder[k] = CommonHelper.GetUIElemBinder(v.gameObject)
    end
    for k,v in pairs(self.friendLvBinder.vowLvList) do
        self.vowLvBinder[k] = CommonHelper.GetUIElemBinder(v.gameObject)
    end
    self.jueXingBinder = CommonHelper.GetUIElemBinder(self.friendLvBinder.jueXing)
    self.friendShipUpBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.friendShipUP)
    self.friendShipUPLvBinder = {};
    for k,v in pairs(self.friendShipUpBinder.lvList) do
        self.friendShipUPLvBinder[k] = CommonHelper.GetUIElemBinder(v)
    end
    self.role_love_items = {}
    self.role_unlove_items = {}
    self.prefabLoader = PrefabLoader.new()
    self.shopModel = GameModules.ModelMgr:GetModel(EModelType.Shop)
    self.GrowGiftData = nil;
    self.payModel = GameModules.ModelMgr:GetModel(EModelType.Pay)
    self.guideModel = GameModules.ModelMgr:GetModel(EModelType.Guide)
    self.gift_datas = {}
    self.guide_goods_show = true
end

function M:OnShow(role_id,skin_id,model,isJump)

   
    self.timerTable = TimerTable.new()
    self.isJump = isJump
    self.bubblecaches = {};
    self.progressPercent = {}
    local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    ---@type PlayerModel
    self.playerModel = playerModel
    if role_id == nil then
        local useRoleId = self.playerModel:GetCurRoleID()
        self.role_info = self.playerModel:GetRoleInfoById(useRoleId)
    else
        self.role_info = self.playerModel:GetRoleInfoById(role_id)
    end


    local is_unlock_model = self.role_info.exp >= self.role_info.maxExp 
    local is_black_model = self.cur_select_model == EnumDefine.RoleModel.Black
    if is_black_model and is_unlock_model == false then
        self.cur_select_model = 0;
    end

    self.cur_skin_id = self.playerModel:GetRecentlyWearSkin(self.role_info.roleID)
    self.cur_select_model = self.role_info.model
    self:RefreshLoveInfo()
    --if self.role_info.cultivateStatus <= EnumDefine.CultivateStatus.AbleAwaken then
        playerModel:getCultivateInfo(self.role_info.roleID)--需要每次请求 礼包引导状态
    --end
    if self.role_info.cultivateStatus == EnumDefine.CultivateStatus.AbleAwaken then
        playerModel:getAwakenInfo(self.role_info.roleID)
    else
        --playerModel:getCultivateInfo(self.role_info.roleID)
    end
    self:OnChangeRoleTimer();
    self.cur_up_level = 1;
    self:PlayBgMusic();
    self.isAwake = false;
    self:InitRoleImgRes()
    
    GameModules.ModelMgr:GetModel(EModelType.Task):viewAction(EnumDefine.TaskAction.ViewCultivate)

    ---@type RedDotModel
    local redDotModel = GameModules.ModelMgr:GetModel(EModelType.RedDotModel)
    if redDotModel:GetRedDotState(EnumDefine.RedPointEnum.NewbieCharging) then
        redDotModel:clearUserRedDot({EnumDefine.RedPointEnum.NewbieCharging})
        redDotModel:SetRedDot(EnumDefine.RedPointEnum.NewbieCharging,false)
        GameModules.ModelMgr:GetModel(EModelType.Guide):StartSpecialGuide(3002)
    end

    CommonHelper.GameFlowLog("bond_display", self.role_info.roleID)
    CommonHelper.GameFlowLog("aciton_bond_display")
end

--初始化改角色的专属头像和称号的展示
function M:InitRoleImgRes()
    local curRoleConfig = Configuration.role_config[self.role_info.roleID]
    self.curRoleHeadItemId = curRoleConfig.avatarId
    self.curRoleTitleItemId = curRoleConfig.titleId
    self.friendLvBinder.headItemImg.sprite = self.uiResLoaderCmptCache:LoadItem("avatar_frame_"..self.curRoleHeadItemId)
    CommonHelper.LoadTitle(self.friendLvBinder.titleItemImg, self.curRoleTitleItemId, self.uiResLoaderCmptCache)
end

function M:OnRefresh(role_info)
    self.role_info = role_info
    self.select_charing_id = nil
    self.select_charging_data = nil
    self:RefreshLoveInfo()
end

function M:RefreshLoveInfo()
    local  role_id  = self.role_info.roleID
    local role_cfg = Configuration.role_config[role_id]
    if role_cfg then
        self.role_love_items = {}
        self.role_unlove_items = {}
        for k,v in pairs(role_cfg.like_gifts) do
            self.role_love_items[v] = true
        end
        for k, v in ipairs(role_cfg.unlike_gift) do
            self.role_unlove_items[v] = true
        end
    end
    self:UpdateChargingInfo(self.role_info);
end

function M:OnChangeRoleTimer()
    if self.roleGo ~= nil then
        UITools.RemoveSelfClickHandle(self, self.roleGo)
        FunctionUtil.destroy(self.roleGo)
        self.roleGo = nil
    end
    local role_id = self.role_info.roleID
    local skin_id = self.cur_skin_id == nil and 0 or self.cur_skin_id
    local model = self.cur_select_model == nil and 0 or self.cur_select_model --使用的形态
    local resName = CommonHelper.GetSpineResName(role_id,skin_id,model)
    if self.role_info.isOwn and CommonHelper.CheckRoleSpineExist(resName) then--角色未加载完成时显示静态立绘
        self.uiElemsBinder.roleImg.gameObject:SetActive(false)
        self.uiElemsBinder.lockBtn:SetActive(false)

        local role_prfab = self.prefabLoader:Load(EResType.Spine, resName)
        self.roleGo = FunctionUtil.newObject(role_prfab, self.uiElemsBinder.roleNode)
        if skin_id == 1002206 then
            self.roleGo.transform.localPosition = Vector3.New(320, -62, 0)
        end
        if skin_id == 1003604 then
            local elemsBinder = CommonHelper.GetUIElemBinder(self.roleGo)
            self.spineInteractive:SetRobotSkinState(elemsBinder)
        end
    else
        self.uiElemsBinder.roleImg.gameObject:SetActive(true)
        local skin_id = self.cur_skin_id == nil and 0 or self.cur_skin_id 
        local model = self.cur_select_model == nil and 0 or self.cur_select_model --使用的形态
        UIHelper.LoadRoleImg(self.role_info.roleID, skin_id,model, self.uiResLoaderCmptCache, self.uiElemsBinder.roleImg, EnumDefine.ShowRolePanel.Role)
        if self.role_info.isOwn == false then
            self.uiElemsBinder.roleImg.color = Color.New(180/255, 180/255, 180/255)
            self.uiElemsBinder.lockBtn:SetActive(true)
            self.uiElemsBinder.getState.gameObject:SetActive(false)
            self.uiElemsBinder.goToCollect.gameObject:SetActive(false)
            -- --显示立即获取
            if self.role_info.source == EnumDefine.RoleSource.Draw or self.role_info.isCanGet then
                self.uiElemsBinder.goGet.text = i18NStr.CHARACTER_TIPS_BTN_OBTAINNOW--["role_source_" .. self.role_info.source].." >>"
                self.uiElemsBinder.goToCollect.gameObject:SetActive(true)
            else
                self.uiElemsBinder.getState.text = i18NStr["role_source_" .. self.role_info.source]
                self.uiElemsBinder.getState.gameObject:SetActive(true)
            end
        end
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.okBtn, self.OnClickOk)
    UITools.AddSelfClickHandle(self, uiElemsBinder.lockBtn, self.OnGotoUnlock)
    UITools.AddSelfClickHandle(self, uiElemsBinder.goToCollect, self.OnGotoUnlock)
    UITools.AddSelfClickHandle(self, uiElemsBinder.backHall, self.OnBackHall)
    UITools.AddSelfClickHandle(self,uiElemsBinder.tipBtn,self.OnClickTip)
    UITools.AddSelfClickHandle(self,uiElemsBinder.help,self.OnClickRuleTipsBtn)
    UITools.AddSelfClickHandle(self,uiElemsBinder.awake,self.OnJueXing)
    UITools.AddSelfClickHandle(self,uiElemsBinder.closeAlert,self.OnCloseChargingTips)
    UITools.AddSelfClickHandle(self,self.friendLvBinder.headItemImg.gameObject,self.OnClickHeadItemImg)
    UITools.AddSelfClickHandle(self,self.friendLvBinder.titleItemImg.gameObject,self.OnClickTitleItemImg)
    UITools.AddSelfClickHandle(self,uiElemsBinder.buyGiftBtn,self.OnBuyGift)
    UITools.AddSelfClickHandle(self,uiElemsBinder.buyGiftBtn2,self.OnBuyGift2)
    UITools.AddSelfClickHandle(self,uiElemsBinder.oathToBtn,self.OnBuyGift2)
    UITools.AddSelfClickHandle(self, uiElemsBinder.infoBtn, self.OnInfoBtnClick)
    UITools.AddSelfClickHandle(self, uiElemsBinder.skinBtn, self.OnSkinBtnClick)
    --self.friendLvBinder

    UITools.AddSelfClickHandle(self, self.friendShipUpBinder.closeBtn, self.OnClickCloseFriendUp)
    UITools.AddSelfClickHandle(self, self.friendShipUpBinder.takePhoto, self.OnClickTakePhoto)
    

    UITools.AddSelfClickHandle(self, self.friendLvBinder.jueXing, self.OnJueXing)
    
    Event.AddSelfListener(self, NetEvt.getCultivateInfo, self.OnGetCultivateInfo)
    Event.AddSelfListener(self, NetEvt.getAwakenInfo, self.OnGetAwakeInfo)
    Event.AddSelfListener(self, NetEvt.giveCultivateGift, self.OnGiveCultivateGift)
    Event.AddSelfListener(self, NetEvt.getRoleInfo, self.OnGetRoleInfo)
    Event.AddSelfListener(self, NetEvt.buyProduct, self.OnBuyProduct)
    Event.AddSelfListener(self, NetEvt.getWelfareInfo, self.OnGetWelfareInfo)
    Event.AddSelfListener(self, NetEvt.userAwaken, self.OnUserAwaken)
    Event.AddSelfListener(self, NetEvt.updateRoleInfo, self.OnUpdateRoleInfo)
    Event.AddSelfListener(self, NetEvt.roleWearSkin, self.OnUpdateRoleInfo)
    Event.AddSelfListener(self, NetEvt.cmd_pay_success, self.OnGetWelfareInfo)
    Event.AddSelfListener(self, NetEvt.dmmPayCallback, self.OnGetWelfareInfo)
    Event.AddSelfListener(self, NetEvt.openGiftBag, self.OnGetWelfareInfo)
    Event.AddSelfListener(self, InternalEvt.changeRoleModel, self.OnChangeRoleModel)
    ---引导
    Event.AddSelfListener(self, InternalEvt.on_guide_click_event, self.OnGuideClickEvent)
    Event.AddSelfListener(self, InternalEvt.chargingRewardTips, self.OnShowChargingTips)
    Event.AddSelfListener(self, InternalEvt.openChargingAwakeView, self.OnJueXing)
    Event.AddSelfListener(self, InternalEvt.hideGiftBuyState, self.OnHideGiftBtn)
    Event.AddSelfListener(self, InternalEvt.trigger_guide_event, self.OnTriggerGuideEvent)
    Event.AddSelfListener(self, InternalEvt.playChargingBgm, self.PlayBgMusic)
end

function M:OnInfoBtnClick()
    UIHelper.ShowView(UIViewDef.RoleDes, self.role_info,self.role_info.recentSkinId,nil,nil,nil,self.role_info.model)
    self:Close()
   --[[ if UIHelper.IsViewShow(UIViewDef.Role) then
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

function M:OnSkinBtnClick()
    UIHelper.ShowView(UIViewDef.RoleSkin, self.role_info.recentSkinId,self.role_info.roleID,self.role_info.model)
    self:Close()
    --[[if UIHelper.IsViewShow(UIViewDef.Role) then
        local mainRoleView = UIHelper.FindView(UIViewDef.Role)
        mainRoleView:OnChangeSkinBtn(self.role_info.roleID)
        self:Close()
    else
        --额外改变
        self.cur_tab_idx = 1
        csharp.PlayerPrefs.SetInt("play_select_tab_idx", 1)
        UIHelper.ShowView(UIViewDef.Role,self.role_info.roleID)
        local mainRoleView = UIHelper.FindView(UIViewDef.Role)
        mainRoleView:OnChangeSkinBtn(self.role_info.roleID)
        self:Close()
    end]]
end

function M:OnCloseChargingTips( ... )
     self.uiElemsBinder.unlockAlert:SetActive(false)
end

function M:OnClickHeadItemImg()
    UIHelper.ShowView(UIViewDef.ItemTips, {itemID = self.curRoleHeadItemId, num = 1}, self.friendLvBinder.headItemImg.gameObject.transform.position)
end

function M:OnClickTitleItemImg()
    UIHelper.ShowView(UIViewDef.TitleTipsPanel, self.curRoleTitleItemId, self.friendLvBinder.titleItemImg.gameObject.transform.position)
end

function M:OnShowChargingTips(_type)
    if _type ~= 3 and self.cur_up_level ~= nil and self.cur_up_level <= 1 and _type == 1 then
        return
    end
    self.uiElemsBinder.unlockAlert:SetActive(true)
    if _type == 1 then
        local config = Configuration.charging_config[self.cur_up_level]
        local desc = "";
        if self.isDisable then
            desc = desc..(i18NStr[config.reward_list[1]] or "")
        else
            for k,v in pairs(config.reward_list) do
                desc = desc..i18NStr[v].."\n"
            end
        end
        self.uiElemsBinder.alertDesc.text = desc
    elseif _type == 3 then
        if self.cur_up_level == 1 then
            self.uiElemsBinder.alertDesc.text = i18NStr.CHARACTER_BOND_REWARDS_AVATAR
        elseif self.cur_up_level == 2 then
            self.uiElemsBinder.alertDesc.text =  i18NStr.CHARACTER_BOND_REWARDS_TITLE
        end
    else
        if self.isDisable then
            self.uiElemsBinder.alertDesc.text = i18NStr.CHARACTER_BOND_REWARDS_WAKE
        else
            self.uiElemsBinder.alertDesc.text = i18NStr.CHARACTER_BOND_REWARDS_WAKE_ARCHIVE
        end
    end
    SoundManager.Play("role_charging_unlocktips", SoundType.UI)
end

function M:OnUpdateRoleInfo(data, req_data)
    local skinID = req_data.skinID;
    self.cur_skin_id = skinID;
    self:OnChangeRoleTimer();
end

--去解锁
function M:OnGotoUnlock( ... )
    if self.role_info ~= nil then
        if self.role_info.source == EnumDefine.RoleSource.Draw or self.role_info.isCanGet then
            CommonHelper.GameFlowLog("character_no_character_go_btn",self.role_info.roleID)
            ---@type ShopModel
            local shopModel = GameModules.ModelMgr:GetModel(EModelType.Shop)
            shopModel:JumpToHaveRolePool(self.role_info.roleID)
        end
    end
end

function M:OnClickRuleTipsBtn()
    UIHelper.ShowView(UIViewDef.GameHelpDetail,EnumDefine.GameHelpType.RoleCharging,1)
end

function M:OnClickTip()
    local role_id =  self.role_info.roleID
    UIHelper.ShowView(UIViewDef.RoleFavorite,role_id)
end


function M:OnGetAwakeInfo(data)
    local uiElemsBinder = self.uiElemsBinder
    self.is_item_enouth = true
    for _, item_data in ipairs(data) do
        if item_data.ownNum < item_data.NeedNum then
            self.is_item_enouth = false
            break
        end
    end
    --觉醒道具不足
    local bgRes = "chess_develop_btn_wake_1"
    if self.is_item_enouth then
        bgRes = "chess_develop_btn_wake_2"
        if self.role_info.cultivateStatus == EnumDefine.CultivateStatus.AbleAwaken then
            self.uiElemsBinder.successfully_FX:SetActive(true)
        end
    else
        if self.role_info.cultivateStatus == EnumDefine.CultivateStatus.AbleAwaken then
            self.uiElemsBinder.default_FX:SetActive(true)
        end
    end
    if self.role_info.cultivateStatus == EnumDefine.CultivateStatus.AbleAwaken then
        if self.is_item_enouth then
            self.jueXingBinder.unActive:SetActive(false);
            self.jueXingBinder.canActive:SetActive(true);
            self.jueXingBinder.active:SetActive(false);
        else
            self.jueXingBinder.unActive:SetActive(true);
            self.jueXingBinder.canActive:SetActive(false);
            self.jueXingBinder.active:SetActive(false);
        end
    end
    self.uiElemsBinder.awakeIcon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("RoleNewCharging", bgRes)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
    UITools.RemoveSelfClickHandle(self)
end

function M:OnBackHall( ... )
    UIHelper.HideView(UIViewDef.Role)
    self:Close()
end

function M:OnClickCloseFriendUp( ... )
    self.uiElemsBinder.friendShipUP:SetActive(false)
    SoundManager.StopAudioByType(SoundType.RoleAuto)
    local type = self.role_info.cultivateStatus >= EnumDefine.CultivateStatus.FinishedAwaken and 3 or 1
    self:OnShowChargingTips(type,self.cur_up_level)
    --CommonHelper.ShowTips(tip_str, 3)
end

function M:OnClickTakePhoto( ... )
    CommonHelper.CaptureScreenshot()
end

function M:OnHideGiftBtn()
    self.uiElemsBinder.buyGiftBtn:SetActive(false)
    self.uiElemsBinder.buyGiftBtn2:SetActive(false)
    self.uiElemsBinder.oathToBtn:SetActive(false)
    local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    if self.role_info.cultivateStatus == EnumDefine.CultivateStatus.AbleAwaken then
        playerModel:getAwakenInfo(self.role_info.roleID)
    else
        playerModel:getCultivateInfo(self.role_info.roleID)
    end
end

function M:OnTriggerGuideEvent(data)
    local uiElemsBinder = self.uiElemsBinder
    if data.scroll then
        local scrollRect = uiElemsBinder.scrollRect
        if scrollRect then
            local start_val = scrollRect.horizontalNormalizedPosition
            csharp.Util.DOTweenFloatTo(function(x)
                scrollRect.horizontalNormalizedPosition = x
                if x >= 1 then
                    self.guideModel:GoToNextStep()
                end
            end,0,1,2)
        end
    end
    if data.goods_show == true then
        self.guide_goods_show = true
        self.charging_list_view:UpdateListData(self.gift_datas)
    elseif data.goods_show == false then
          self.guide_goods_show = false
    end
end

function M:OnJueXing( ... )
    if self.role_info.cultivateStatus >= EnumDefine.CultivateStatus.FinishedAwaken then

    else
        UIHelper.ShowView(UIViewDef.RoleAwake, self.role_info.roleID,self.cur_skin_id,self.cur_select_model)
    end
end

--誓约直通车
function M:OnBuyGift2()
    local product
    for i,v in pairs(self.cultivate_info.recProducts or {}) do
        if v.type == 2 then
            product = v
        end
    end
    if product ~= nil and product.type ~= nil and product.type > 0 then
        UIHelper.ShowView(UIViewDef.RoleNewChargingGift, self.role_info.roleID,product.type,product.productID)
    end
    CommonHelper.GameFlowLog("bond_direct_awaken_button_click",product.type);
    --UIHelper.ShowView(UIViewDef.RoleNewChargingGift, self.role_info.roleID,1);
end

--觉醒直通车
function M:OnBuyGift()
    local product
    for i,v in pairs(self.cultivate_info.recProducts or {}) do
        if v.type == 1 then
            product = v
        end
    end
    if product ~= nil and product.type ~= nil and product.type > 0 then
        UIHelper.ShowView(UIViewDef.RoleNewChargingGift, self.role_info.roleID,product.type,product.productID);
    end
    CommonHelper.GameFlowLog("bond_direct_awaken_button_click",product.type);
    --UIHelper.ShowView(UIViewDef.RoleNewChargingGift, self.role_info.roleID,1);
end

function M:OnClose()
    self.playerModel:getRoleInfo(0)
    self.select_charing_id = nil
    self.select_charging_data = nil
    self.role_info = nil
    if self.charging_list_view ~= nil then
        self.charging_list_view:Clear()
    end
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    if self.roleGo ~= nil then
        UITools.RemoveSelfClickHandle(self, self.roleGo)
        FunctionUtil.destroy(self.roleGo)
        self.roleGo = nil
    end

    if self.spineInteractive then
        self.spineInteractive:Destroy()
    end
    SoundManager.StopAudioByType(SoundType.RoleAuto)
    self:ReplayBgMusic();
    Event.Brocast(InternalEvt.Play_Role_Anim)
end

--界面销毁
function M:OnDestroy()
    if self.prefabLoader ~= nil then
        self.prefabLoader:UnLoadAll()
        self.prefabLoader = nil
    end
end

function M:OnClickClose()
    self:Close()
end

function M:OnClickOk()
    if self.role_info == nil or self.cultivate_info == nil then
        return
    end
    if self.role_info.isOwn == false then
        CommonHelper.ShowTips(i18NStr.CHARACTER_BOND_AWAKE_REWARDS_TOAST1)
        return;
    end

    --[[if #self.cultivate_info.itemList <= 0 then
        --道具为空去过去界面
        UIHelper.ShowView(UIViewDef.Shop, EnumDefine.storeFirst.owlCoinExchange)
        return
    end]]
    if self.select_charing_id == nil then
        CommonHelper.ShowTips(i18NStr.ROLE_CHARGING_SELECT_EMPTY_TIPS)
        return
    end
    local role_cfg = Configuration.role_config[self.role_info.roleID]
    local specialGiftId = role_cfg.like_gifts[1]
    local item_data = self.select_charging_data
    if self.cultivate_info.leftGive <= 0 and CommonHelper.CheckRoleChargingItemNoLimit(item_data.itemID) == false then
        UIHelper.ShowView(UIViewDef.CommomRoleChargingItemAlert,specialGiftId)
        return;
    end

    if item_data.num <= 0 then
        self.favorateGiftId = item_data.itemID
        UIHelper.ShowView(UIViewDef.NewItemDetail, {itemID = item_data.itemID})
        return
    end
    if item_data == nil then
        return
    end
    self.playerModel:giveCultivateGift(item_data.itemID, self.role_info.roleID,self.cur_select_model)
end

function M:OnClickChargingItem(go, item_info)
    --[[if self.role_info.cultivateStatus ~= EnumDefine.CultivateStatus.AbleCultivate then
        return
    end]]
    if self.select_charing_id == item_info.data.itemID then
        self:OnPressChargingItemPoint(go, item_info)
    end
    self.select_charing_id = item_info.data.itemID
    self.select_charging_data = item_info.data
    self.charging_list_view:ReloadDatas()
end

function M:OnPressChargingItemPoint(go, item_info)
    local pos = go.transform.position
    self.favorateGiftId = item_info.data.itemID
    CommonHelper.ShowNewItemTips(item_info.data.itemID,pos,nil,nil,EnumDefine.UserClickFromType.RoleSendGift)
end

function M:GetFavorateGiftId()
    return self.favorateGiftId
end

function M:OnInitChargingItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.RemoveSelfClickHandle(self, item_info.itemGo)
    UITools.AddSelfClickHandle(self, item_info.itemGo, self.OnClickChargingItem, item_info)
    --UITools.AddSelfLongPressHandleDir(self, item_info.itemGo, self.OnPressChargingItemPoint, item_info)
end
--[[
       struct ItemInfo {
        0 require int itemType;         // 物品类型  参考common模块ItemType定义
        1 require int itemID;           // 物品ID
        2 require string name;          // 物品名称
        3 require int num;              // 物品数量
    };
]]
function M:OnUpdateChargingItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    local item_cfg = Configuration.item_config[data.itemID]
    --elemsBinder.name.text = item_cfg.name
    if self.select_charing_id ~= nil and self.select_charing_id == data.itemID then
        elemsBinder.select:SetActive(true)
    else
        elemsBinder.select:SetActive(false)
    end
    elemsBinder.frame.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.CommonWidget, item_cfg.frame)
    elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
    elemsBinder.lockRoot:SetActive(item_cfg.is_lock == 1)
    elemsBinder.numTxt.text = data.num

    local is_love = self.role_love_items[data.itemID]
    local is_unlove = self.role_unlove_items[data.itemID]
    elemsBinder.love:SetActive(is_love == true)
    elemsBinder.unLove:SetActive(is_unlove == true)
    elemsBinder.unHaveLockRoot:SetActive(data.num <= 0)
end

function M:CheckBuyGiftState()
    self.uiElemsBinder.buyGiftBtn:SetActive(false)
    self.uiElemsBinder.buyGiftBtn2:SetActive(false)
    if #self.cultivate_info.recProducts > 0 then
        self.payModel:getExchangeRate()
        for i,product in pairs(self.cultivate_info.recProducts) do
            CommonHelper.GameFlowLog("bond_direct_awaken_button_display",product.type)
            --csharp.CryptoPrefs.SetInt("saoguang"..self.role_info.roleID..product.type, 0)
            if product.type ~= nil and product.type == 1 then
                self.uiElemsBinder.buyGiftBtn:SetActive(true)
                self.uiElemsBinder.buyGiftTxt.text = i18NStr.CHARACTER_INSTANT_AWAKEN_BUTTON
                if self.role_info and self.role_info.roleID then
                    local isLighted = csharp.CryptoPrefs.GetInt("saoguang"..self.role_info.roleID..product.type, 0)
                    if isLighted == 0 then
                        self.uiElemsBinder.buyGiftAnimator1:Play("RaysFX1_3Nl",0,0)
                        csharp.CryptoPrefs.SetInt("saoguang"..self.role_info.roleID..product.type, 1)
                    end
                end
            elseif product.type ~= nil and product.type == 2 then
                self.uiElemsBinder.buyGiftBtn2:SetActive(true)
                self.uiElemsBinder.buyGiftTxt2.text = i18NStr.CHARACTER_INSTANT_LEVEL_UP_BUTTON
                if self.role_info and self.role_info.roleID then
                    local isLighted = csharp.CryptoPrefs.GetInt("saoguang"..self.role_info.roleID..product.type, 0)
                    if isLighted == 0 then
                        self.uiElemsBinder.buyGiftAnimator2:Play("RaysFX1_3Nl",0,0)
                        csharp.CryptoPrefs.SetInt("saoguang"..self.role_info.roleID..product.type, 1)
                    end
                end
            end
        end
    end
end

function M:CheckShowOthaToBtn()
    self.uiElemsBinder.oathToBtn:SetActive(false)
    if self.cultivate_info and self.cultivate_info.recProducts then
        for i,product in pairs(self.cultivate_info.recProducts) do
            if product.type ~= nil and product.type == 2 then
                self.uiElemsBinder.oathToBtn:SetActive(true)
            end
        end
    end
end

--[[
    charging_tab
]]
function M:UpdateChargingInfo(role_info)
    local chargingElemsBinder = self.chargingElemsBinder
    local charging_config = Configuration.charging_config
    local max_cfg = charging_config[#charging_config]
    local max_exp = max_cfg.exp
    local role_cfg = Configuration.role_config[role_info.roleID]
    self.isDisable = role_cfg.isOpenArchives == 0
    local cultivateStatus = role_info.cultivateStatus
    local curProgressVal = role_info.FeelValue;
    local curOathValue = role_info.oathValue or 0 --5000
    self.jueXingBinder.unActive:SetActive(true);
    self.jueXingBinder.canActive:SetActive(false);
    self.jueXingBinder.active:SetActive(false);
    self.uiElemsBinder.itemList:SetActive(false)
    self.uiElemsBinder.successfully_FX:SetActive(false)
    self.uiElemsBinder.default_FX:SetActive(false)
    self.uiElemsBinder.awake:SetActive(false)
    self.uiElemsBinder.finishAwake:SetActive(false)
    self.uiElemsBinder.friendShipMax:SetActive(false)
    self.uiElemsBinder.friendShipValue.gameObject:SetActive(false)
    self.uiElemsBinder.friendShipTitle.gameObject:SetActive(false)
    self.uiElemsBinder.buyGiftBtn:SetActive(false)
    self.uiElemsBinder.buyGiftBtn2:SetActive(false)
    self.uiElemsBinder.oathToBtn:SetActive(false)
    self.uiElemsBinder.friendShipTitle.text = i18NStr.CHARACTER_BOND_NEXT_LEVEL
    --cultivateStatus = EnumDefine.CultivateStatus.AbleAwaken
    local cur_level,need_exp,remain_exp = self.playerModel:GetFeelLvData(cultivateStatus,curProgressVal,curOathValue);
    Event.Brocast(InternalEvt.Force_Update_FeelValue,{nowLv = cur_level,nowNeedExp = need_exp,nowRemainExp = remain_exp,nowCultivateStatus = cultivateStatus})
    if cultivateStatus == EnumDefine.CultivateStatus.AbleCultivate then
        self.uiElemsBinder.itemList:SetActive(true)
        self.uiElemsBinder.friendShipValue.gameObject:SetActive(true)
        self.uiElemsBinder.friendShipTitle.gameObject:SetActive(true)
        self.uiElemsBinder.progressImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("RoleNewCharging", "chess_develop_intimacy_schedule_0")
    elseif cultivateStatus == EnumDefine.CultivateStatus.AbleAwaken then
        self.jueXingBinder.unActive:SetActive(false);
        self.jueXingBinder.canActive:SetActive(true);
        self.jueXingBinder.active:SetActive(false);
        self.uiElemsBinder.awake:SetActive(true)
        self:CheckShowOthaToBtn()
        self.uiElemsBinder.friendShipMax:SetActive(true)
        local splitter = nil
        local lan = LocalizationUtil.GetLanguage()
        if lan == LanguageType.English then
            splitter = " "
        else
            splitter = ""
        end
        self.uiElemsBinder.friendShipMaxDec.text = i18NStr.CHARACTER_BOND_FAVORABILITY..":"..splitter.."<color=#ed5894>MAX</color>"
        curProgressVal = max_exp
        self.playerModel:getAwakenInfo(role_info.roleID)
        self.uiElemsBinder.progressImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("RoleNewCharging", "chess_develop_intimacy_schedule_1")
        self.uiElemsBinder.awakeDesc.text = i18NStr.CHARACTER_BOND_AWAKE
    elseif cultivateStatus == EnumDefine.CultivateStatus.FinishedAwaken then
        self.uiElemsBinder.itemList:SetActive(true)
        self.jueXingBinder.unActive:SetActive(false);
        self.jueXingBinder.canActive:SetActive(false);
        self.jueXingBinder.active:SetActive(true);
        self.uiElemsBinder.friendShipValue.gameObject:SetActive(true)
        self.uiElemsBinder.friendShipTitle.gameObject:SetActive(true)
        curProgressVal = max_exp
        self.uiElemsBinder.friendShipTitle.text = i18NStr.CHARACTER_BOND_AFFECTIONLEVEL
        self.uiElemsBinder.progressImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("RoleNewCharging", "chess_develop_pledge_schedule_0")
        self.uiElemsBinder.awakeDesc.text = i18NStr.CHARACTER_BOND_AWAKED
    elseif cultivateStatus == EnumDefine.CultivateStatus.FinishedOath then

        self.uiElemsBinder.finishAwake:SetActive(true)
        self.uiElemsBinder.friendShipMax:SetActive(true)
        self.uiElemsBinder.friendShipMaxDec.text = i18NStr.CHARACTER_BOND_AFFECTION_NEXT_LEVEL
        self.uiElemsBinder.progressImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("RoleNewCharging", "chess_develop_pledge_schedule_1")
    else
        self.uiElemsBinder.itemList:SetActive(true)
        self.uiElemsBinder.friendShipValue.gameObject:SetActive(true)
        self.uiElemsBinder.friendShipTitle.gameObject:SetActive(true)
        self.uiElemsBinder.progressImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("RoleNewCharging", "chess_develop_intimacy_schedule_0")
    end
    if remain_exp > need_exp then
        remain_exp = need_exp;
    end
    self.uiElemsBinder.friendShipValue.text = "<color=#ed5894>"..remain_exp.."</color>/"..need_exp;
    
    self.uiElemsBinder.friendShipLv.text = "Lv."..cur_level;

    local width = self.uiElemsBinder.progress.rect.width;
    local lvWid = friendLvRadio*width;
    local charging_config = Configuration.charging_config
    local isEnd = false;
    local dataPercent = 0;
    local curLvInitPercent = 0;
    for lv, config in ipairs(charging_config) do
        local fixLv = cur_level
        if cultivateStatus >= EnumDefine.CultivateStatus.AbleAwaken then
            fixLv = 5
        end
        local percent = lv/#charging_config;
        local _wid = percent * lvWid;
        local lvItem = self.friendLvBinder.lvList[lv];
        local pos = lvItem.localPosition;
        lvItem.localPosition = Vector3(_wid,pos.y,0);
        self.lvBinder[lv].unactiveLevel.text = "Lv."..lv;
        self.lvBinder[lv].activeLevel.text = "Lv."..lv;
        if fixLv >= lv then
            self.lvBinder[lv].unActive:SetActive(false);
            self.lvBinder[lv].active:SetActive(true);
        else
            self.lvBinder[lv].unActive:SetActive(true);
            self.lvBinder[lv].active:SetActive(false);
        end
        local desc = "";
        if self.isDisable then
            desc = desc..(i18NStr[config.reward_list[1]] or "")
        else
            for k,v in pairs(config.reward_list) do
                desc = desc..i18NStr[v].."\n"
            end
        end
        self.lvBinder[lv].rewardDesc.text = desc;
        if curProgressVal >= config.exp then
            dataPercent = percent
            curLvInitPercent = dataPercent;
        elseif isEnd == false then
            isEnd = true
            local min = 0
            if lv > 1 then
                min = charging_config[lv-1].exp;
            end
            local offset = config.exp - min;
            local _val = (curProgressVal-min)/offset/#charging_config;
            curLvInitPercent = dataPercent;
            dataPercent = dataPercent + _val;
        end
    end

    for lv=1,2 do
        local percent = lv/#charging_config
        local lvItem = self.friendLvBinder.vowLvList[lv]
        local pos = lvItem.localPosition
        lvItem.localPosition = Vector3(width * lastLvRadios[lv + 1],pos.y,0)
        self.vowLvBinder[lv].unactiveLevel.text = "Lv."..lv
        self.vowLvBinder[lv].activeLevel.text = "Lv."..lv
        if cultivateStatus >= EnumDefine.CultivateStatus.FinishedAwaken and cur_level >= lv then
            self.vowLvBinder[lv].unActive:SetActive(false)
            self.vowLvBinder[lv].active:SetActive(true)
        else
            self.vowLvBinder[lv].unActive:SetActive(true)
            self.vowLvBinder[lv].active:SetActive(false)
        end
        local desc = lv == 1 and i18NStr.CHARACTER_BOND_REWARDS_AVATAR or i18NStr.CHARACTER_BOND_REWARDS_TITLE
        self.vowLvBinder[lv].rewardDesc.text = desc
    end

    if self.isDisable then
        self.jueXingBinder.rewardDesc.text = i18NStr.CHARACTER_BOND_REWARDS_WAKE
    else
        self.jueXingBinder.rewardDesc.text = i18NStr.CHARACTER_BOND_REWARDS_WAKE_ARCHIVE
    end

    local _pos = self.friendLvBinder.jueXing.transform.localPosition
    self.friendLvBinder.jueXing.transform.localPosition = Vector3(width * lastLvRadios[1],_pos.y,0)
    self.friendLvBinder.progressVal.fillAmount = dataPercent*friendLvRadio
    if cultivateStatus == EnumDefine.CultivateStatus.FinishedAwaken then
        local fillAmount = 0
        if cur_level >= 2 then
            fillAmount = 1
        else
            local maxOffsetValue = lastLvRadios[cur_level + 2] - lastLvRadios[cur_level + 1]
            local offsetValue = remain_exp / need_exp
            local finalFixprecent = lastLvRadios[cur_level + 1] + maxOffsetValue * offsetValue
            fillAmount = finalFixprecent
        end
        self.friendLvBinder.progressVal.fillAmount = fillAmount
    elseif cultivateStatus == EnumDefine.CultivateStatus.FinishedOath then
        self.friendLvBinder.progressVal.fillAmount = 1
    end
    if cur_level > 2 or cultivateStatus >= EnumDefine.CultivateStatus.FinishedAwaken then
        local fixprecent = 1;
        if cultivateStatus < EnumDefine.CultivateStatus.FinishedAwaken and cur_level < #charging_config then
            fixprecent = (self.friendLvBinder.progressRect.rect.width*curLvInitPercent*friendLvRadio)/3203
        end
        self.friendLvBinder.scrollView.horizontalNormalizedPosition = fixprecent;
    end
    if self.isJump then
        self.friendLvBinder.scrollView.horizontalNormalizedPosition = 1
        self.isJump = false
    end
end

function M:SetAwakenAbleFun(fun)
    self.on_awaken_able_fun = fun
end

function M:OnGetCultivateInfo(data)
    --leftGive
    self.cultivate_info = data
    if self.cultivate_info.recProducts ~= nil and #self.cultivate_info.recProducts >= 0 then
        self:CheckBuyGiftState();
        self:CheckShowOthaToBtn()
    end
    if self.role_info.cultivateStatus == EnumDefine.CultivateStatus.AbleAwaken then
        return
    end
    local uiElemsBinder = self.uiElemsBinder
    --显示送礼
    local strTemp = "%s  <color=#50E0F1>%s</color>"
    --<= 0显示红色
    if data.leftGive and data.leftGive <= 0 then
        strTemp = "%s  <color=#f8353a>%s</color>"
    end
    uiElemsBinder.todayRemain.text =string.format(strTemp,i18NStr.ROLE_GIFT_LEFT_NUM,data.leftGive)
    uiElemsBinder.okTxt.text = i18NStr.CHARACTER_BOND_SENDGIFT_BTN
    --1.没有剩余次数
    if data.leftGive <= 0 then
        uiElemsBinder.noGiftNode:SetActive(false)
        if #data.itemList <= 0 then
            uiElemsBinder.noGiftNode:SetActive(true)
        else
            uiElemsBinder.noGiftNode:SetActive(false)
        end
        --uiElemsBinder.okTxt.text = i18NStr.CHARACTER_BOND_SENDGIFT_BTN
        --UITools.GrayGraphics(uiElemsBinder.okBtn)
    else
        --2.没有礼物
        if #data.itemList <= 0 then
            uiElemsBinder.noGiftNode:SetActive(true)
            --uiElemsBinder.okTxt.text = i18NStr.CHARACTER_BOND_SENDGIFT_NOGIFT_BTN
        else
            uiElemsBinder.noGiftNode:SetActive(false)
            --uiElemsBinder.okTxt.text = i18NStr.CHARACTER_BOND_SENDGIFT_BTN
        end
        --UITools.DisableAllGrays(uiElemsBinder.okBtn);
    end
    if self.select_charging_data ~= nil and self.select_charing_id ~= nil then
        local is_null = true
        for k,v in pairs(data.itemList or {}) do
            if v.itemID == self.select_charing_id and v.num > 0 then
                is_null = false
                break
            end
        end
        --查看道具是不是已经使用完了
        if is_null then
            self.select_charing_id = nil
            self.select_charging_data = nil
        end
    end
    --重新排序(sort 排序已经不划算了)
    local item_list = data.itemList
    local specials = {}
    local loves = {}
    local unloves = {}
    local normal = {}
    local notHaveItems = {}
    for k,v in pairs(item_list) do
        if v.num <= 0 then
            table.insert(notHaveItems,v)
        else
            local is_love = self.role_love_items[v.itemID]
            local is_unlove = self.role_unlove_items[v.itemID]
            local frame = Configuration.item_config[v.itemID].frame
            local is_special = EnumDefine.ItemQualitySample[frame] == 5 and (not is_love)
            if is_special then
                table.insert(specials,v)
            elseif is_love then
                table.insert(loves,v)
            elseif is_unlove then
                table.insert(unloves,v)
            else
                table.insert(normal,v)
            end
        end
    end
    self:SortFunc(specials)
    self:SortFunc(loves)
    self:SortFunc(unloves)
    self:SortFunc(normal)
    self:SortFunc(notHaveItems)

    for k,v in pairs(specials) do
        table.insert(loves,v)
    end
    for k,v in pairs(normal) do
        table.insert(loves,v)
    end
    for k,v in pairs(unloves) do
        table.insert(loves,v)
    end
    for k,v in pairs(notHaveItems) do
        table.insert(loves,v)
    end
    if self.select_charing_id == nil and #loves>0 then
        self.select_charing_id = loves[1].itemID
        self.select_charging_data = loves[1]
    elseif self.select_charing_id and #loves > 0 then
        for i,v in pairs(loves) do
            if self.select_charing_id == v.itemID then
                self.select_charging_data = v
                break
            end
        end
    end

    self.gift_datas = loves
    if self.guide_goods_show == true then
        self.charging_list_view:UpdateListData(loves)
    else
        local show_list = {}
        for k,v in pairs(loves or {} ) do
            if v.itemID ~= 11017 then
                table.insert(show_list,v)
            end
        end
        self.charging_list_view:UpdateListData(show_list)
    end

   
end

function M:SortFunc(items)
    
    table.sort(items,function(a,b)
        local cfg_a = Configuration.item_config[a.itemID]
        local cfg_b = Configuration.item_config[b.itemID]
        local q_a = EnumDefine.ItemQualitySample[cfg_a.frame]
        local q_b = EnumDefine.ItemQualitySample[cfg_b.frame]
        local lock_a = cfg_a.is_lock == 1
        local lock_b = cfg_b.is_lock == 1
        if q_a > q_b then
            return true
        elseif q_a < q_b then
            return false
        else
            if lock_a == false and lock_b == true then
                return false
            elseif lock_a == true and lock_b == false then
                return true
            else
                local a_f = a.feelValue
                local b_f = b.feelValue
                if a_f > b_f then
                    return true
                elseif a_f < b_f then
                    return false
                else
                    return a.itemID > b.itemID
                end
            end
        end   
    end)
end

function M:PlayBubble(val,isOath)
    local bubbleText
    local bubble = nil;
    if #self.bubblecaches > 0 then
        bubble = self.bubblecaches[#self.bubblecaches]
        table.remove(self.bubblecaches)
    else
        bubble = FunctionUtil.newObject(self.uiElemsBinder.bubble, self.uiElemsBinder.ccContent)
    end
    local binder = CommonHelper.GetUIElemBinder(bubble)
    bubble:SetActive(true)
    if isOath then
        bubbleText = i18NStr.CHARACTER_BOND_AFFECTION
        binder.bubbleTxt2.gameObject:SetActive(false)
        binder.bubbleTxt.gameObject:SetActive(true)
        binder.iconBg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("MatchingFeel", "chess_develop_Increase_1")
        binder.bubbleTxt.text = string.format("%s +%s",bubbleText,val)
    else
        bubbleText = i18NStr.ROLE_FEELING_TXT
        binder.bubbleTxt2.gameObject:SetActive(true)
        binder.bubbleTxt.gameObject:SetActive(false)
        binder.iconBg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("MatchingFeel", "chess_develop_Increase_0")
        binder.bubbleTxt2.text = string.format("%s +%s",bubbleText,val)
    end
    self.bubble_timer = self.timerTable:Append(function()
        bubble:SetActive(false)
        table.insert(self.bubblecaches,bubble)
    end, 1.3, 1)
end

function M:OnGiveCultivateGift(data, req_data, pre_feel_value,pre_oath_value)
    self.charging_list_view:ReloadDatas()
    self.role_info = self.playerModel:GetRoleInfoById(self.role_info.roleID)
    self:UpdateChargingInfo(self.role_info)
    if pre_oath_value ~= nil and self.role_info.cultivateStatus >= EnumDefine.CultivateStatus.FinishedAwaken then
        local addValue = self.role_info.oathValue - pre_oath_value
        if addValue > 0 then
            SoundManager.Play(EnumDefine.SoundName.FeelBubble, SoundType.UI)
            self:PlayBubble(addValue,true)
            local pre_level,cur_level
            --如果之前小于2000，现在大于等于2000，升级至1级
            --如果之前小于5000，现在大于等于5000，升级至2级
            if pre_oath_value < 2000 and self.role_info.oathValue >= 2000 then
                pre_level = 0
                cur_level = 1
            elseif pre_oath_value < 5000 and self.role_info.oathValue >= 5000 then
                pre_level = 1
                cur_level = 2
            else
                local value
                if pre_oath_value < 2000 then
                    value = 0
                elseif pre_oath_value < 5000 then
                    value = 1
                else
                    value = 2
                end
                pre_level = value
                cur_level = value
            end

            local sound_id = self:GetRolePlaySound(req_data, pre_level,cur_level)
            if cur_level > pre_level then
                self:ShowFriendShipUpView(self.role_info,self.cur_skin_id,self.cur_select_model,cur_level,sound_id,true)
            else
                self:OnPlayRoleSound(req_data.roleID,self.cur_skin_id,req_data.model, sound_id,nil,nil,self.uiElemsBinder)
            end
            return
        end
    end
    
    --检测音效播放
    if pre_feel_value ~= nil then
        local addValue = self.role_info.FeelValue - pre_feel_value;
        SoundManager.Play(EnumDefine.SoundName.FeelBubble, SoundType.UI)
        self:PlayBubble(addValue)
        local charging_config = Configuration.charging_config
        local pre_level
        local cur_level
        for _, cfg_item in pairs(charging_config) do
            if cfg_item.exp <= pre_feel_value then
                pre_level = cfg_item.level
            end
            if cfg_item.exp <= data.feelValue then
                cur_level = cfg_item.level
            end
        end

        local sound_id = self:GetRolePlaySound(req_data, pre_level,cur_level)

        local calLv = pre_level or 0
        cur_level = cur_level or 0
        if cur_level - calLv >= 1 then
            self:ShowFriendShipUpView(self.role_info,self.cur_skin_id,self.cur_select_model,cur_level,sound_id);
        else
            self:OnPlayRoleSound(req_data.roleID,self.cur_skin_id,req_data.model, sound_id,nil,nil,self.uiElemsBinder)
        end
    end

    --如果是当前选中的角色，并且显示的是ChargingView,在判断下是否已经可以进入觉醒界面
    if req_data.roleID == self.role_info.roleID and data.cultivateStatus == EnumDefine.CultivateStatus.AbleAwaken then
        if self.on_awaken_able_fun ~= nil then
            self.on_awaken_able_fun(self.role_info.roleID)
        end
    end

    ---@type RedDotModel
    local redDotModel = GameModules.ModelMgr:GetModel(EModelType.RedDotModel)
    if redDotModel:GetRedDotState(EnumDefine.RedPointEnum.NewbieChargingGift) then
        redDotModel:clearUserRedDot({EnumDefine.RedPointEnum.NewbieChargingGift})
        redDotModel:SetRedDot(EnumDefine.RedPointEnum.NewbieChargingGift,false)
        GameModules.ModelMgr:GetModel(EModelType.Guide):StartSpecialGuide(3003)
    end
end

function M:GetRolePlaySound(req_data, pre_level,cur_level)
    local is_play_sound = false
    local up_level_sound = false
    local sound_id
    local charging_config = Configuration.charging_config
    local role_cfg_item = Configuration.role_config[req_data.roleID]
    --优先播放等级解锁音效
    if pre_level ~= cur_level and cur_level ~= nil then
        local cur_cfg_item = charging_config[cur_level]
        if cur_cfg_item.sound ~= nil and cur_cfg_item.sound ~= "" then
            sound_id = cur_cfg_item.sound
            is_play_sound = true
            up_level_sound = true
        end
    end
    if not is_play_sound then
        for _, unlike_id in ipairs(role_cfg_item.unlike_gift) do
            if req_data.itemID == unlike_id then
                sound_id = 5007
                is_play_sound = true
                break
            end
        end
        for _, like_id in ipairs(role_cfg_item.like_gifts) do
            if req_data.itemID == like_id then
                sound_id = 5009
                is_play_sound = true
                break
            end
        end
        if not is_play_sound then
            --普通礼物
            sound_id = 5008
        end
    end
    return sound_id
end

function M:OnPlayRoleSound(roleID,skin_id,model, sound_id, on_play_end,isPre,binder)
    local uiElemsBinder = binder;--self.friendShipUpBinder
    SoundManager.StopAudioByType(SoundType.RoleAuto)
    local len = SoundManager.PlayWithRole(roleID,skin_id,model, sound_id, SoundType.RoleAuto,isPre)
    if len ~= nil then
        uiElemsBinder.chatMsgRoot:SetActive(true)
        local msg_content = i18NStr["sound_content_" .. sound_id]
        if msg_content == nil then
            --需要根据角色区分
            local str = CommonHelper.GetSoundContentName(roleID,skin_id,model,sound_id)
            msg_content = i18NStr[str]
        end
        if len < 2 then
            len = 2
        end
        uiElemsBinder.msgContent.text = msg_content
        if self.play_sound_timer ~= nil then
            self.play_sound_timer:Stop()
        end
        self.play_sound_timer = self.timerTable:Append(function()
            self.play_sound_timer = nil
            uiElemsBinder.chatMsgRoot:SetActive(false)
            if on_play_end ~= nil then
                on_play_end()
            end
            self.spineInteractive:ResetNormalSkin()
        end, len, 1)
        self.timerTable:Append(function ()
            self.spineInteractive:TriggerSendGift(self.roleGo,roleID,skin_id,model,sound_id)
        end,0,1)

    end 

    return len
end

--显示好感度提升
function M:ShowFriendShipUpView(role_info,skin_id,model,lv,sound_id,isOath)
    local skin_id = self.cur_skin_id == nil and 0 or self.cur_skin_id
    local cur_model = self.cur_select_model == nil and 0 or self.cur_select_model --使用的形态
    UIHelper.ShowView(UIViewDef.RoleFriendShipUp,{role_info = role_info,skin_id = skin_id,model = cur_model,lv = lv,sound_id = sound_id,isOath = isOath})
    return
    --[[self.uiElemsBinder.friendShipUP:SetActive(true)
    self.friendShipUpBinder.roleImg.gameObject:SetActive(true)
    UIHelper.LoadRoleImg(self.role_info.roleID, skin_id,model, self.uiResLoaderCmptCache, self.friendShipUpBinder.roleImg, EnumDefine.ShowRolePanel.Role)
    local role_cfg = Configuration.role_config[self.role_info.roleID]
    self.friendShipUpBinder.roleName.text = self.playerModel:GetRoleRealName(self.role_info)
    self.friendShipUpBinder.roleCV.text = string.format("CV: %s", i18NStr["role_cv_name_" .. role_cfg.id])
    self.cur_up_level = lv;
    local showHeartNum,heartSoundStr
    if isOath then
        self.friendShipUpBinder.titleImg.sprite = LocalizationUtil.GetLanSprite("chess_pic_pledge", "RoleNewCharging", self.uiResLoaderCmptCache)
        showHeartNum = 2
        heartSoundStr = "role_charging_oathheartfill"
    else
        self.friendShipUpBinder.titleImg.sprite = LocalizationUtil.GetLanSprite("chess_pic_intimacy_promote", "RoleNewCharging", self.uiResLoaderCmptCache)
        showHeartNum = 5
        heartSoundStr = "role_charging_up"
    end
    SoundManager.Play("role_charging_scene", SoundType.UI)
    self.timerTable:Append(function ( ... )
        SoundManager.Play(heartSoundStr, SoundType.UIBg)
    end,1,1);
    for i=1,5 do
        local binder = self.friendShipUPLvBinder[i]
        binder.heartGo:SetActive(i <= showHeartNum)
    end
    for k,v in pairs(self.friendShipUPLvBinder) do
         if isOath then
             v.bgImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("RoleNewCharging", "chess_develop_pledge_1")
             v.fillImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("RoleNewCharging", "chess_develop_pledge_0")
         else
             v.bgImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("RoleNewCharging", "chess_develop_intimacy_1")
             v.fillImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("RoleNewCharging", "chess_develop_intimacy_0")
         end
        v.fill:SetActive(false)
        v.lv.color = Color.New(255/255, 111/255, 148/255)
        if k > lv then

        else
            if self.cur_up_level == k then
                self.timerTable:Append(function ( ... )
                    v.fill:SetActive(true)
                    v.fillAnimator:Play("Lv_UP-Fill",0,0)
                    v.lv.color = Color.New(255/255, 255/255, 255/255)
                    SoundManager.Play("role_charging_heartfill", SoundType.UI)
                end,1.8,1);
                if lv > 1 and not isOath then
                    self.timerTable:Append(function ( ... )
                        local play_sound_t = self:OnPlayRoleSound(self.role_info.roleID,skin_id,model,sound_id,nil,nil,self.friendShipUpBinder)
                    end,2.4,1);
                end
            else
                v.fill:SetActive(true)
                v.lv.color = Color.New(255/255, 255/255, 255/255)
            end
        end
        v.lv.text = "Lv."..k
     end]]
end

function M:OnGetRoleInfo(data, req_data)
        
end

function M:OnBuyProduct(data, req_data)
    local role_info = self.role_info
    if role_info.cultivateStatus == EnumDefine.CultivateStatus.AbleAwaken then
        self.playerModel:getAwakenInfo(role_info.roleID)
    else
        self.playerModel:getCultivateInfo(role_info.roleID)
    end
end

function M:OnGetWelfareInfo(data, req_data)
    local role_info = self.role_info
    if role_info.cultivateStatus == EnumDefine.CultivateStatus.AbleAwaken then
        self.playerModel:getAwakenInfo(role_info.roleID)
    else
        self.playerModel:getCultivateInfo(role_info.roleID)
    end
end

function M:OnChangeRoleModel()
    local role_data = self.playerModel:GetRoleInfoById(self.role_info.roleID)
    if role_data and self.role_info.roleID == EnumDefine.SpecialRole.LongGirl then
        self.cur_select_model = role_data.model
    end
end

function M:OnUserAwaken( ... )
    --觉醒完也要刷新下礼物
    self.playerModel:getCultivateInfo(self.role_info.roleID)
    self.role_info = self.playerModel:GetRoleInfoById(self.role_info.roleID)
    self:UpdateChargingInfo(self.role_info)
end

function M:ReplayBgMusic()
     --播放正常bgm
     if UIHelper.IsViewShow(UIViewDef.ComeBackMain) then
        local bg_name = "bgm_activity_room"
        if not SoundManager.IsPlayActBgMusic(bg_name) then
            SoundManager.PlayWithPath(EResType.Audios_comeback, bg_name, SoundType.back, true)
        end  
     else
        GameHelper.PlayDefaultBGM()
     end
end

function M:PlayBgMusic()
    local bg_name = "bgm_role_charging"
    if not SoundManager.IsPlayActBgMusic(bg_name) then
        SoundManager.PlayActBgMusic(bg_name, SoundType.back)
    end  
end


function M:OnGuideClickEvent(event_type)
    if event_type == EnumDefine.GuideEvent.SelectGoods then
        self.select_charing_id = 11017
        for i,v in pairs(self.cultivate_info.itemList) do
            if v.itemID == self.select_charing_id and v.num > 0 then
                self.select_charging_data = v
                break
            end
        end
        if nil == self.select_charging_data then
            self.select_charging_data = self.cultivate_info.itemList[1]
        end
        self.charging_list_view:ReloadDatas()
    elseif event_type == EnumDefine.GuideEvent.SendGift then
        self:OnClickOk()
    end
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    self.uiElemsBinder.unGet.text = i18NStr.CHARACTER_TEXT_NOTOWNED
end

return M
