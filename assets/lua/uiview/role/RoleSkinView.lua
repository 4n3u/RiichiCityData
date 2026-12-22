--[[
    皮肤列表
]]
--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/10/25 17:47:47
    Comment: 角色界面
]]
--local TimerTable = require "Common/TimerTable"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)
local cache_vec3 = Vector3.New(0, 0, 0)
local cache_vec2 = Vector2.New(0, 0)
local UNKNOWN_SKIN_ID = EnumDefine.UnknowID.SkinID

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
end

function M:OnShow(role_info, select_skin_id)
    --self.timerTable = TimerTable.new()
    local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    self.playerModel = playerModel

    playerModel:getSkinInfo(role_info.roleID)
    self.role_info = role_info
    self.select_skin_id = select_skin_id
end

function M:OnRefresh(role_info, select_skin_id)
    self.playerModel:getSkinInfo(role_info.roleID)
    self.role_info = role_info
    self.select_skin_id = select_skin_id
end

--订阅事件
function M:OnInitEvent()
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
    local uiElemsBinder = self.uiElemsBinder

    UITools.AddSelfButtonClick(self,uiElemsBinder.okBtn,self.OnClickOk)

    Event.AddSelfListener(self, NetEvt.getSkinInfo, self.OnGetSkinInfo)
    Event.AddSelfListener(self, NetEvt.getRoleAndSkin, self.OnGetRoleAndSkin)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
    -- UITools.RemoveSelfClickHandle(self)
end

function M:OnClose()
    self.select_skin_data = nil
    self.select_skin_data_idx = nil
end

--界面销毁
function M:OnDestroy()
end

function M:OnClickOk()
    if self.select_skin_data == nil then
        return
    end
    if self.select_skin_data.skinID == UNKNOWN_SKIN_ID then
        return
    end

    ---需要的觉醒的不跳转到商城
    if not self.select_skin_data.isOwn  then
        if (self.select_skin_data.source == EnumDefine.SkinSource.Exchange or self.select_skin_data.source == EnumDefine.SkinSource.Buy) and self.select_skin_data.isCanGet  then
            UIHelper.ShowView(UIViewDef.Shop, EnumDefine.storeFirst.skin,nil,nil,self.select_skin_data.skinID)
        end
        return
    end

    if not self.role_info.isOwn then
        return
    end

    if self.role_info.roleID == self.playerModel:GetCurRoleID() and self.select_skin_data.skinID == self.playerModel:GetUseSkinID() then
        return
    end
    local model = self.ParentView:GetSelectModel()
    if self.select_skin_data.skinID == 1001202 then
        model = EnumDefine.RoleModel.Normal
    end
    
    if model == EnumDefine.RoleModel.Black and self.role_info.exp < self.role_info.maxExp then
        model = EnumDefine.RoleModel.Normal
    end

    self.playerModel:updateRoleInfo(self.role_info.roleID, self.select_skin_data.skinID,model)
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
    UITools.AddSelfDoubleClickHandle(self, itemGo, self.OnDoubleClickSkinItem, item_info)
    return item_info
end

function M:OnUpdateSkin(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    local useSkinID = self.playerModel:GetUseSkinID()
    local roleID = self.playerModel:GetCurRoleID()
    if self.select_skin_data_idx == data_idx then
        item_info.elemsBinder.select:SetActive(true)
        elemsBinder.scallRoot.localScale = cache_vec3:Set(1.2, 1.2, 1.2)
    else
        item_info.elemsBinder.select:SetActive(false)
        elemsBinder.scallRoot.localScale = cache_vec3:Set(1, 1, 1)
    end
    
    if data.skinID == UNKNOWN_SKIN_ID then
        elemsBinder.skinTypeTxt.text = i18NStr.SKIN_UNKNOW_TIPS
        elemsBinder.unlockTxt.text = ""
        elemsBinder.use:SetActive(false)
        elemsBinder.roleImg.sprite = UIHelper.LoadRoleImg(self.role_info.roleID, -1,nil, self.uiResLoaderCmptCache)
        elemsBinder.roleImg:SetNativeSize()
        elemsBinder.roleImg.transform.anchoredPosition = cache_vec2:Set(8, -130)
        elemsBinder.roleImg.transform.localScale = cache_vec3:Set(0.4, 0.4, 0.4)
        elemsBinder.lockRoot:SetActive(false)
        elemsBinder.unknowRoot:SetActive(true)
        elemsBinder.unknow.sprite = LocalizationUtil.GetLanSprite("personal_icon_comingsoon", EnumDefine.AtlasName.PersonalInfo, self.uiResLoaderCmptCache)
        return
    end

    local model = self.role_info.model
    if data.skinID == 1001202 or data.skinID == 1001203 then
        model = 0
    end

    elemsBinder.unknowRoot:SetActive(false)
    if data.is_src then
       if get_is_special_role_and_skin(self.role_info.roleID,0) then
          elemsBinder.roleImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("PersonalEx", "skin_poster_10012")
          elemsBinder.roleImg:SetNativeSize()
          elemsBinder.roleImg.transform.anchoredPosition = cache_vec2:Set(0, 0)
          elemsBinder.roleImg.transform.localScale = cache_vec3:Set(0.9, 0.9, 0.9)
        else
            UIHelper.LoadRoleImg(self.role_info.roleID, 0,model, self.uiResLoaderCmptCache, elemsBinder.roleImg, EnumDefine.ShowRolePanel.PersonalPopup)
            local pos = elemsBinder.roleImg.transform.anchoredPosition 
            elemsBinder.roleImg.transform.anchoredPosition = cache_vec2:Set(pos.x * 0.5, pos.y * 0.5 - 70)
            elemsBinder.roleImg.transform.localScale = cache_vec3:Set(0.5, 0.5, 0.5)
       end
        elemsBinder.lockRoot:SetActive(false)
        elemsBinder.skinTypeTxt.text = i18NStr.skin_name_src
        elemsBinder.unlockTxt.text = ""
        elemsBinder.use:SetActive(useSkinID == 0 and roleID == self.role_info.roleID)
        return
    end
    local skin_cfg = Configuration.role_skin_config[data.skinID]
  
    if get_is_special_role_and_skin(self.role_info.roleID,data.skinID) then
        elemsBinder.roleImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("PersonalEx", "skin_poster_10012_1")
        elemsBinder.roleImg:SetNativeSize()
        elemsBinder.roleImg.transform.anchoredPosition = cache_vec2:Set(0, 0)
        elemsBinder.roleImg.transform.localScale = cache_vec3:Set(0.9, 0.9, 0.9)
    else
        UIHelper.LoadRoleImg(self.role_info.roleID, data.skinID,model, self.uiResLoaderCmptCache, elemsBinder.roleImg, EnumDefine.ShowRolePanel.PersonalPopup)
        local pos = elemsBinder.roleImg.transform.anchoredPosition 
        elemsBinder.roleImg.transform.anchoredPosition = cache_vec2:Set(pos.x * 0.5, pos.y * 0.5 - 70)
        elemsBinder.roleImg.transform.localScale = cache_vec3:Set(0.5, 0.5, 0.5)
    end
   
    
    elemsBinder.lockRoot:SetActive(not data.isOwn)
    elemsBinder.use:SetActive(useSkinID == data.skinID and roleID == self.role_info.roleID)
    elemsBinder.unlockTxt.text = i18NStr["skin_source_" .. data.source]
    elemsBinder.skinTypeTxt.text = i18NStr["skin_name_" .. data.skinID]
end 

function M:OnCenterOn(item_info, idx, pre_item_info)
    if pre_item_info ~= nil then
        pre_item_info.elemsBinder.select:SetActive(false)
        pre_item_info.elemsBinder.scallRoot.localScale = cache_vec3:Set(1, 1, 1)
    end
    if item_info ~= nil then
        item_info.elemsBinder.select:SetActive(true)
        item_info.elemsBinder.scallRoot.localScale = cache_vec3:Set(1.2, 1.2, 1.2)
        self.select_skin_data = item_info.data
        self.select_skin_data_idx = idx
        if self.on_select_skin_func ~= nil then
            self.on_select_skin_func(item_info.data.skinID, item_info.data)
        end
        local skinID = self.select_skin_data.skinID
        self.uiElemsBinder.okTxt.text = "OK"

        --abc
        local useSkinID = self.playerModel:GetUseSkinID()
        local roleID = self.playerModel:GetCurRoleID()

        --如果这个皮肤可以通过购买的方式获得，则显示跳转购买按钮
        if (skinID == UNKNOWN_SKIN_ID or (useSkinID == skinID and roleID == self.role_info.roleID) or (not self.role_info.isOwn)) and item_info.data.source ~= EnumDefine.SkinSource.Exchange then
            self.uiElemsBinder.okBtn:SetState(EnumDefine.ButtonState.Gray)
        else
            --not self.role_info.isOwn 
            if not self.select_skin_data.isOwn then
                if item_info.data.source == EnumDefine.SkinSource.Exchange then
                    --去商城购买
                    self.uiElemsBinder.okTxt.text = i18NStr.ROLE_GET_NOW
                    self.uiElemsBinder.okBtn:SetState(EnumDefine.ButtonState.Normal)
                else
                    self.uiElemsBinder.okBtn:SetState(EnumDefine.ButtonState.Gray)
                end
                if not item_info.data.isCanGet then
                    self.uiElemsBinder.okBtn:SetState(EnumDefine.ButtonState.Gray)
                end
            else
                if self.role_info.isOwn and useSkinID ~= skinID then
                    self.uiElemsBinder.okBtn:SetState(EnumDefine.ButtonState.Normal)
                else
                    self.uiElemsBinder.okBtn:SetState(EnumDefine.ButtonState.Gray)
                end            
            end
            
        end
    end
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

function M:OnUpdateRoleInfo(data, req_data)
    if req_data.roleID == self.role_info.roleID then
        self.skin_list_view:ReloadDatas()
    end
    
    --刷新按钮
    local skinID = self.select_skin_data.skinID
    local useSkinID = self.playerModel:GetUseSkinID()
    local roleID = self.playerModel:GetCurRoleID()
    if skinID == UNKNOWN_SKIN_ID or (useSkinID == skinID and roleID == self.role_info.roleID) then

        self.uiElemsBinder.okBtn:SetState(EnumDefine.ButtonState.Gray)
    else

        if not self.select_skin_data.isOwn then
            if  self.select_skin_data.data.source == EnumDefine.SkinSource.Exchange then
                --去商城购买
                self.uiElemsBinder.okTxt.text = i18NStr.ROLE_GET_NOW
                self.uiElemsBinder.okBtn:SetState(EnumDefine.ButtonState.Normal)
            else
                self.uiElemsBinder.okBtn:SetState(EnumDefine.ButtonState.Gray)
            end
        else
            self.uiElemsBinder.okBtn:SetState(EnumDefine.ButtonState.Normal)
        end
    end
    --self.skin_list_view:SmoothScrollTo(self.select_skin_data_idx)
end

function M:OnGetSkinInfo(data, req_data)
    if req_data.roleID == self.role_info.roleID then
        self.skin_info_list = data
        --加上原皮
        table.insert(data, 1, {is_src = true, skinID = 0, isOwn = true})
        table.insert(data, {skinID = UNKNOWN_SKIN_ID})
        log("the data is ------------------------------ %s",TableUtil.ToString(data))
        --默认选择正在使用的皮肤
        --local select_skin_idx
        --local cur_user_skin_id = self.playerModel:GetUseSkinID()
        -- if cur_user_skin_id ~= 0 then
        --     for _, skin_data in ipairs(data) do
        --         if skin_data.skinID == cur_user_skin_id then
        --             select_skin_idx = _
        --             break
        --         end
        --     end
        -- end
        self.skin_list_view:UpdateListData(data)
        -- if select_skin_idx ~= nil then
        --     self.skin_list_view:SmoothScrollTo(select_skin_idx)
        -- else
        --     self.skin_list_view:SmoothScrollTo(1)
        -- end
        local cur_user_skin_id = self.playerModel:GetUseSkinID()
        if self.select_skin_id ~= nil then
            cur_user_skin_id = self.select_skin_id
            self.select_skin_id = nil
        end
        self:SelectSkin(cur_user_skin_id)


        ---设置旧皮肤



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
    uiElemsBinder.change_skin.text = i18NStr.ROLE_SKIN_TAB_1
end

return M
