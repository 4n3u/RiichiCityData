--[[
    %@des
]]
local TimerTable = require "Common/TimerTable"
--local SimpleListView = require "UIView.Common.SimpleListView"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)

function M:ctor()
end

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

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class HallDiyDesignDoubleSkinViewBinder
---@field roleItem UnityEngine.GameObject
---@field cancleBtn UnityEngine.GameObject
---@field sureBtn UnityEngine.GameObject
---@field roleState UnityEngine.GameObject
---@field roleListTitle UnityEngine.UI.Text
---@field skinListView UnityEngine.UI.ListView
---@field skinSwipe UnityEngine.UI.ListView
---@field cancleText UnityEngine.UI.Text
---@field sureText UnityEngine.UI.Text
---@field stateDesc UnityEngine.UI.Text

function M:OnBindVariable()
    ---@type HallDiyDesignSkinViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    local uiElemsBinder = self.uiElemsBinder
    self.skin_list_view = UIListView.new(uiElemsBinder.skinListView, self.OnInitSkin, self.OnUpdateSkin, self)
    self.skin_list_view:SetCenterOnFun(self.uiElemsBinder.skinSwipe, self.OnCenterOn)
    self.skin_list_view:SetOnScrolling(self.OnScrolling)

    ---@type ShopModel
    self.shopModel = GameModules.ModelMgr:GetModel(EModelType.Shop)
    ---@type HallDiyDesignModel
    self.hallDiyDesignModel = GameModules.ModelMgr:GetModel(EModelType.HallDiyDesignModel)
    ---@type PlayerModel
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
end

function M:OnShow(preShowDesignType,isVice)
    self.isVice = isVice
    self.timerTable = TimerTable.new()
    self.curShowDesignType =  self.ParentView.curShowDesignType
    self.preShowDesignType = preShowDesignType
    local curEditorData = self.hallDiyDesignModel:GetCurEditorDesignData()
    self.cacheCurEditorData = TableUtil.DeepCopy(curEditorData)
    local useRoleID = self.hallDiyDesignModel:GetCurEitorRoleID(self.isVice)
    self.playerModel:getSkinInfo(useRoleID)
    self.isChangeRole = false
end


function M:OnRefresh(preShowDesignType,isVice)
    self.isVice = isVice
    self.preShowDesignType = preShowDesignType
    local curEditorData = self.hallDiyDesignModel:GetCurEditorDesignData()
    self.cacheCurEditorData = TableUtil.DeepCopy(curEditorData)
    local useRoleID = self.hallDiyDesignModel:GetCurEitorRoleID(self.isVice)
    self.playerModel:getSkinInfo(useRoleID)
    self.isChangeRole = false
end


--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder

    UITools.AddSelfButtonClick(self,uiElemsBinder.cancleBtn,self.OnClickCancleBtn)
    UITools.AddSelfButtonClick(self,uiElemsBinder.okBtnAnim,self.OnClickOk)

    UITools.AddSelfClickHandle(self,uiElemsBinder.goToCollectBtn,self.OnGotoUnlock)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.changeRoleModelBtn, self.OnChangeRoleModelBtn)

    Event.AddSelfListener(self, NetEvt.getSkinInfo, self.OnGetSkinInfo)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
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
        --UITools.AddSelfDoubleClickHandle(self, itemGo, self.OnDoubleClickSkinItem, item_info)
    end
    return item_info
end

function M:OnUpdateSkin(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    elemsBinder.skinLevelFlag.gameObject:SetActive(false)
    elemsBinder.speciallFlag.gameObject:SetActive(false)
    elemsBinder.lockFlag:SetActive(not data.isOwn)
    local useSkinID = self.hallDiyDesignModel:GetEitorUseSkinID(self.isVice)
    local roleID = self.hallDiyDesignModel:GetCurEitorRoleID(self.isVice)
    local useModel = self.hallDiyDesignModel:GetEitorUseModel(self.isVice)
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
    item_info.itemGo.transform:SetSiblingIndex(1)
    local model = useModel
    if data.skinID == 1001202 or data.skinID == 1001203 then
        model = 0
    end
    elemsBinder.userDesc.text = i18NStr.CBARACTER_USE_BTN
    if data.is_src then
        if get_is_special_role_and_skin(roleID,0) then
            elemsBinder.avatar.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("PersonalEx", "skin_poster_10012")
            elemsBinder.avatar:SetNativeSize()
            elemsBinder.avatar.transform.anchoredPosition = cache_vec2:Set(0, 0)
            elemsBinder.avatar.transform.localScale = cache_vec3:Set(1, 1, 1)
        else
            UIHelper.LoadRoleImg(roleID, 0,model, self.uiResLoaderCmptCache, elemsBinder.avatar, EnumDefine.ShowRolePanel.PersonalPopup)
            local pos = elemsBinder.avatar.transform.anchoredPosition
            elemsBinder.avatar.transform.anchoredPosition = cache_vec2:Set(pos.x * 0.5, pos.y * 0.5 )
            elemsBinder.avatar.transform.localScale = cache_vec3:Set(0.5, 0.5, 0.5)
        end
        elemsBinder.unlock:SetActive(false)
        elemsBinder.timeBg:SetActive(false)
        elemsBinder.use:SetActive(useSkinID == 0)
        return
    end
    if get_is_special_role_and_skin(roleID,data.skinID) then
        elemsBinder.avatar.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("PersonalEx", "skin_poster_10012_1")
        elemsBinder.avatar:SetNativeSize()
        elemsBinder.avatar.transform.anchoredPosition = cache_vec2:Set(0, 0)
        elemsBinder.avatar.transform.localScale = cache_vec3:Set(1, 1, 1)
    else
        UIHelper.LoadRoleImg(roleID, data.skinID,model, self.uiResLoaderCmptCache, elemsBinder.avatar, EnumDefine.ShowRolePanel.PersonalPopup)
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
    elemsBinder.use:SetActive(useSkinID == data.skinID)
    local skinCfg = Configuration.role_skin_config[data.skinID]
    elemsBinder.speciallFlag.sprite = LocalizationUtil.GetLanSprite("icon", "SpecialPackKokuraWed", self.uiResLoaderCmptCache)
    elemsBinder.speciallFlag.gameObject:SetActive(data.skinID == 1002105)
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
                table.insert(objList,{obj=rect,scale=_dis,elemsBinder=data.elemsBinder})
                data.elemsBinder.root.localScale = Vector3(scale,scale,scale)
            end
        end
        table.sort(objList,function ( data1,data2 )
            return data1.scale > data2.scale;
        end)
        local total = #objList
        for k,data in pairs(objList) do
            data.obj:SetSiblingIndex(k)
            if k < total then
                data.elemsBinder.unlock:SetActive(true)
            else
                data.elemsBinder.unlock:SetActive(false)
            end
        end
    end
end


function M:OnScrolling( ... )
    self:CalScroll()
end

function M:OnCenterOn(item_info, idx, pre_item_info)
    local useRoleID = self.hallDiyDesignModel:GetCurEitorRoleID(self.isVice)
    local useRoleModel = self.hallDiyDesignModel:GetEitorUseModel(self.isVice)
    if pre_item_info ~= nil then
        pre_item_info.elemsBinder.select:SetActive(false)
        pre_item_info.elemsBinder.frame:SetActive(true)
    end
    if item_info ~= nil then
        item_info.elemsBinder.select:SetActive(true)
        item_info.elemsBinder.frame:SetActive(false)
        item_info.elemsBinder.root.localScale = cache_vec3:Set(1, 1, 1)
        item_info.elemsBinder.lockFlag:SetActive(not item_info.data.isOwn)
        self.select_skin_data = item_info.data
        self.select_skin_data_idx = idx
        local skinID = self.select_skin_data.skinID
        if item_info.data.is_src then
            self.uiElemsBinder.skinName.text = i18NStr.skin_name_src
        else
            local skin_name = i18NStr["skin_name_" .. skinID]
            self.uiElemsBinder.skinName.text = skin_name
        end
        local role_info = self.playerModel:GetRoleInfoById(useRoleID)
        local isShowRoleState = self.select_skin_data.skinID == 0 or self.select_skin_data.isOwn == true
        self.uiElemsBinder.roleState:SetActive(not isShowRoleState)
        --处理去获得按钮
        self.uiElemsBinder.goToCollectText.text = i18NStr.CHARACTER_TIPS_BTN_OBTAINNOW
        if self.select_skin_data.isOwn then
            self.uiElemsBinder.okBtn:SetActive(true)
            self.uiElemsBinder.goToCollectBtn:SetActive(false)
            self.uiElemsBinder.sureText.text = i18NStr.COMMON_NAME_OK
            self.uiElemsBinder.okBtnAnim:SetState(EnumDefine.ButtonState.Normal)
           --[[ if useSkinID == skinID  then
                self.uiElemsBinder.stateDesc.text = i18NStr.CHARACTER_OUTFITS_WEARING;
                self.uiElemsBinder.okBtnAnim:SetState(EnumDefine.ButtonState.Gray)
            else
                self.uiElemsBinder.okBtnAnim:SetState(EnumDefine.ButtonState.Normal)
            end]]
        else
            self.uiElemsBinder.okBtn:SetActive(true)
            self.uiElemsBinder.okBtnAnim:SetState(EnumDefine.ButtonState.Gray)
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
                    self.uiElemsBinder.stateDesc.text = i18NStr["role_source_" .. role_info.source]
                else
                    self.uiElemsBinder.stateDesc.text = i18NStr["CHARACTER_OUTFITS_RIGHT_GETWAY_" .. item_info.data.source]
                end
            end

            if item_info.data.source == EnumDefine.SkinSource.Awaken
                    or item_info.data.source == EnumDefine.SkinSource.Draw
                    or item_info.data.source == EnumDefine.SkinSource.Exchange
                    or item_info.data.source == EnumDefine.SkinSource.SpecialPack
                    or item_info.data.source == EnumDefine.SkinSource.NewPoolGift
            then
                if item_info.data.source == EnumDefine.SkinSource.Exchange and item_info.data.isCanGet == false then
                    self.uiElemsBinder.goToCollectBtn:SetActive(false)
                elseif item_info.data.source == EnumDefine.SkinSource.NewPoolGift then --特别礼包特殊处理下
                    local has = CommonHelper.IsSpecialPackOpen(EnumDefine.SpecialPackType.NewPoolGift)
                    self.uiElemsBinder.goToCollectBtn:SetActive(has)
                    self.uiElemsBinder.okBtn:SetActive(not has)
                else
                    self.uiElemsBinder.goToCollectBtn:SetActive(true)
                    self.uiElemsBinder.okBtn:SetActive(false)
                end
            elseif (item_info.data.source == EnumDefine.SkinSource.Pass or item_info.data.source == EnumDefine.SkinSource.ClothDraw) then
                self.uiElemsBinder.goToCollectBtn:SetActive(item_info.data.isCanGet)
                self.uiElemsBinder.okBtn:SetActive(not item_info.data.isCanGet)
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
                        self.uiElemsBinder.goToCollectBtn:SetActive(_activityData ~= nil)--存在这个活动时
                        self.uiElemsBinder.okBtn:SetActive(_activityData == nil)
                    end
                else
                    self.uiElemsBinder.goToCollectBtn:SetActive(false)
                end
            end
        end
        if self.isChangeRole then
            --改变编辑缓存
            local isSpecialRole = self.hallDiyDesignModel:IsSpecialModelRole(useRoleID,self.select_skin_data.skinID)
            self.hallDiyDesignModel:ChangeEditorDesignRoleInfo(useRoleID,item_info.data.skinID,not isSpecialRole and 0 or useRoleModel,self.isVice)
            local homeData = self.hallDiyDesignModel:GetCurEditorDesignData()
            Event.Brocast(InternalEvt.OnChangeEditorRoleInfo,homeData,self.isChangeRole,self.isVice)
        end
        self.isChangeRole = true
        --[[if not self.isChangeRole then
            self.timerTable:Append(function()
                self.isChangeRole = true
            end,0.2,1)
        end]]
        self:UpdateBloodSuckerBtn()
    else
        self.uiElemsBinder.changeRoleModelBtn:SetActive(false)
    end
end

function M:UpdateBloodSuckerBtn()
    local uiElemsBinder = self.uiElemsBinder
    local useRoleID = self.hallDiyDesignModel:GetCurEitorRoleID(self.isVice)
    local useRoleModel = self.hallDiyDesignModel:GetEitorUseModel(self.isVice)
    local is_multi_model = useRoleID == 10012 and (self.select_skin_data.skinID == 0 or self.select_skin_data.skinID == 1001201)
    uiElemsBinder.changeRoleModelBtn:SetActive(is_multi_model)
    if is_multi_model then
        uiElemsBinder.changeRoleModelBtnImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("RoleNewSkin",useRoleModel == EnumDefine.RoleModel.Black and "chess_night_switch_btn" or "chess_day_switch_btn" )
        uiElemsBinder.changeRoleModelBtnText.text = i18NStr.MATCHING_VIEW_RULE_CHANGE
        if useRoleModel == EnumDefine.RoleModel.Black then
            local roleInfo = self.playerModel:GetRoleInfoById(useRoleID)
            local is_unlock_model = roleInfo.exp >= roleInfo.maxExp
            if not is_unlock_model then
                --self.uiElemsBinder.okBtn:SetActive(false)
                self.uiElemsBinder.okBtnAnim:SetState(EnumDefine.ButtonState.Gray)
                self.uiElemsBinder.roleState:SetActive(true)
                if self.select_skin_data.isOwn then
                    self.uiElemsBinder.stateDesc.text = i18NStr.ROLE_MODEL_UNLOCK_TIP
                end
            end
        else
            --self.uiElemsBinder.okBtn:SetActive(true)
            --self.uiElemsBinder.roleState:SetActive(false)
        end
    end
end

function M:SelectSkin(skinID)
    local select_skin_idx = 1
    for _, skin_data in ipairs(self.skin_info_list) do
        if skin_data.skinID == skinID then
            select_skin_idx = _
            break
        end
    end
    self.skin_list_view:SmoothScrollTo(select_skin_idx)
end

function M:OnGetSkinInfo(data, req_data)
    local useRoleID = self.hallDiyDesignModel:GetCurEitorRoleID(self.isVice)
    local useSkinID = self.hallDiyDesignModel:GetEitorUseSkinID(self.isVice)
    table.insert(data, 1, {is_src = true, skinID = 0, isOwn = true})

    if req_data.roleID == useRoleID then
        self.skin_info_list = data
        --加上原皮
        --table.insert(data, 1, {is_src = true, skinID = 0, isOwn = true})
        -- table.insert(data, {skinID = UNKNOWN_SKIN_ID})
        --默认选择正在使用的皮肤
        self.select_skin_id = useSkinID
        self.select_role_id = useRoleID
        local select_skin_idx = 1
        if self.select_skin_id ~= 0 then
            for _, skin_data in ipairs(data) do
                if skin_data.skinID == self.select_skin_id then
                    select_skin_idx = _
                    break
                end
            end
        end
        self.skin_list_view:UpdateListData(data)
        --self.skin_list_view:SmoothScrollTo(select_skin_idx)
        self:SelectSkin(self.select_skin_id)
        self.timerTable:Append(function()
            self:CalScroll()
        end, 0.01, 1)
    end
end


function M:OnClickCancleBtn()
    --self.skin_list_view:UpdateListData({})
    if self.cacheCurEditorData then
        self.hallDiyDesignModel:SetCurEditorDesignData(self.cacheCurEditorData)
    end
    local homeData = self.hallDiyDesignModel:GetCurEditorDesignData()
    Event.Brocast(InternalEvt.OnChangeEditorRoleInfo,homeData)
    Event.Brocast(InternalEvt.OnChangeHallBgInfo,homeData)
    self.ParentView:OnRefershViewByDesignType(self.preShowDesignType,self.isVice)
end


function M:OnClickOk()
    if self.select_skin_data and self.select_skin_data.isOwn then
        --self.skin_list_view:UpdateListData({})
        self.isChangeRole = false
        --[[
        local useRoleID = self.hallDiyDesignModel:GetCurEitorRoleID()
        local useRoleModel = self.hallDiyDesignModel:GetEitorUseModel()
        local isSpecialRole = useRoleID == 10012 and (self.select_skin_data.skinID == 0 or self.select_skin_data.skinID == 1001201)
        self.hallDiyDesignModel:ChangeEditorDesignRoleInfo(useRoleID,self.select_skin_data.skinID,not isSpecialRole and 0 or useRoleModel)
        local homeData = self.hallDiyDesignModel:GetCurEditorDesignData()
        Event.Brocast(InternalEvt.OnChangeEditorRoleInfo,homeData,self.isChangeRole)]]
        if self.ParentView.isNewDesign then
            if self.isVice then
                self.ParentView.isNewDesign = false
                self.ParentView:OnRefershViewByDesignType(EnumDefine.HallDiyDesignType.Main,false) --新方案建立完出去操作主雀士
            else
                --这里一定是新建双雀士方案，新建完主雀士，此时要及时给副雀士赋值roleid
                self:InitViceRoleId()
                self.ParentView:OnRefershViewByDesignType(EnumDefine.HallDiyDesignType.Role,not self.isVice)
            end
        else
            self.ParentView:OnRefershViewByDesignType(EnumDefine.HallDiyDesignType.Main,self.isVice)
        end
    end
end

function M:InitViceRoleId()
    local useRoleID = self.hallDiyDesignModel:GetCurEitorRoleID(self.isVice)
    local roleListData = self.hallDiyDesignModel:GetDoubleDesignRoleList()
    local nextRoleId
    for i,v in pairs(roleListData or {}) do
        if v.roleID ~= useRoleID then
            nextRoleId = v.roleID
            break
        end
    end
    if nextRoleId == nil then
        nextRoleId = 10001
    end
    local homeData = self.hallDiyDesignModel:GetCurEditorDesignData()
    homeData.items[2].ItemType = nextRoleId
    homeData.viceRoleID = nextRoleId
    Event.Brocast(InternalEvt.OnChangeEditorRoleInfo,homeData)
end


function M:OnGotoUnlock()
    CommonHelper.ShowConfirm(i18NStr.Lobby_Custom_Edit_Skip_Tips2,function()
        self:OnUnlock()
    end)
end

function M:OnUnlock()
    local notNeedPlayBgm = false
    if self.select_skin_data ~= nil then
        if self.select_skin_data.is_src then
            logError("impossible !!")
        else
            log("the self.select_skin_data.source is %s",self.select_skin_data.source)
            local curRoleID = self.hallDiyDesignModel:GetCurEitorRoleID(self.isVice)
            local curRoleModel = self.hallDiyDesignModel:GetEitorUseModel(self.isVice)
            local role_info = self.playerModel:GetRoleInfoById(curRoleID)
            if self.select_skin_data.source == EnumDefine.SkinSource.Awaken then
                notNeedPlayBgm = true
                UIHelper.ShowView(UIViewDef.RoleCharging, role_info.roleID,role_info.skinId,role_info.model,true)
            elseif self.select_skin_data.source == EnumDefine.SkinSource.Draw then
                notNeedPlayBgm = true
                UIHelper.ShowView(UIViewDef.Draw)
            elseif self.select_skin_data.source == EnumDefine.SkinSource.Exchange and self.select_skin_data.isCanGet == true then
                notNeedPlayBgm = true
                UIHelper.ShowView(UIViewDef.Shop,EnumDefine.storeFirst.skin,0,0,self.select_skin_data.skinID)
            elseif self.select_skin_data.source == EnumDefine.SkinSource.Task and self.select_skin_data.isCanGet == true then
                if curRoleID == EnumDefine.SpecialRole.EnomiyaMio then
                    UIHelper.ShowView(UIViewDef.EnomiyaSpecialTask,curRoleID)
                elseif curRoleID == EnumDefine.SpecialRole.LongGirl then
                    UIHelper.ShowView(UIViewDef.DragonTask,curRoleID,curRoleModel)
                elseif curRoleID == EnumDefine.SpecialRole.RuYueLiSha then
                    UIHelper.ShowView(UIViewDef.RuYueLiShaTask,curRoleID)
                elseif curRoleID == EnumDefine.SpecialRole.WeiLe then
                    UIHelper.ShowView(UIViewDef.WeiLeTask,curRoleID)
                elseif curRoleID == EnumDefine.SpecialRole.LuoQiYa then
                    UIHelper.ShowView(UIViewDef.LuoQiYaTask,curRoleID)
                elseif curRoleID == EnumDefine.SpecialRole.MiXiao then
                    UIHelper.ShowView(UIViewDef.BuPoMiXiaoTask,curRoleID)
                elseif curRoleID == EnumDefine.SpecialRole.Kaisi then
                    UIHelper.ShowView(UIViewDef.KaisiTask,curRoleID)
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
                    notNeedPlayBgm = true
                    ItemHelper.router_234002()
                elseif self.select_skin_data.skinID == 1001405 then
                    notNeedPlayBgm = true
                    ItemHelper.router_275001()
                elseif self.select_skin_data.skinID == 1002107 then
                    notNeedPlayBgm = true
                    ItemHelper.router_311001()
                elseif self.select_skin_data.skinID == 1002206 then
                    notNeedPlayBgm = true
                    ItemHelper.router_361001()
                elseif self.select_skin_data.skinID == 1003406 then
                    notNeedPlayBgm = true
                    ItemHelper.router_448001()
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
                            if _activityType == EnumDefine.ActivityType.NewerSevenDays then
                                UIHelper.ShowView(UIViewDef.NewerTenDaysTask)
                            else
                                UIHelper.ShowView(UIViewDef.Activity,_activityData)
                            end
                        end
                    end
                end
            end
            self:JumpToHall(notNeedPlayBgm)
        end
    end
end

function M:JumpToHall(notNeedPlayBgm)
    self.hallDiyDesignModel:SetPlayDefBgmOnReturn(notNeedPlayBgm)
    UIHelper.HideView(UIViewDef.HallDiyDoubleDesign)
    Event.Brocast(InternalEvt.OnChangeHallInfo)
end


function M:OnChangeRoleModelBtn()
    local useRoleID = self.hallDiyDesignModel:GetCurEitorRoleID(self.isVice)
    if useRoleID ~= 10012 then
        return
    end

    local useRoleModel = self.hallDiyDesignModel:GetEitorUseModel(self.isVice)
    if useRoleModel == EnumDefine.RoleModel.Black then
        useRoleModel = EnumDefine.RoleModel.Normal
    elseif useRoleModel == EnumDefine.RoleModel.Normal then
        useRoleModel = EnumDefine.RoleModel.Black
    end
    self.hallDiyDesignModel:ChangeEditorDesignRoleInfo(useRoleID,nil,useRoleModel,self.isVice)
    self.uiElemsBinder.changeRoleModelBtnImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("RoleNewSkin",useRoleModel == EnumDefine.RoleModel.Black and "chess_night_switch_btn" or "chess_day_switch_btn" )
    local homeData = self.hallDiyDesignModel:GetCurEditorDesignData()
    Event.Brocast(InternalEvt.OnChangeEditorRoleInfo,homeData,true,self.isVice)

    self:UpdateBloodSuckerBtn()
end

function M:OnClose()
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M
