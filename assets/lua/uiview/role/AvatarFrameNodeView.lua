--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2022/5/5 17:16:33
    Comment:
]]
local DropDownListComp = require "UIView/Common/DropDownListComp"
local UIViewBase = require "Modules/UIView/UIViewBase"
local MultiToggleComp = require "UIView.Common.MultiToggleComp"
local UIToggleComp =  require "UIView.Common.UIToggleComp"
local SimpleListView = require "UIView.Common.SimpleListView"
local TimerTable = require "Common/TimerTable"
local UIListView = require "UIView/Common/UIListView"
local VamAvatar   = require "UIView/Avatar/VamAvatar"
local M = class(UIViewBase)
local space = 0.015
local clickInfo = nil

local tab_idx_tab_type = {
    [1] = EnumDefine.AvatarTabType.All,
    [2] = EnumDefine.AvatarTabType.Draw,
    [3] = EnumDefine.AvatarTabType.Nurturancered,
    [4] = EnumDefine.AvatarTabType.Shop,
    [5] = EnumDefine.AvatarTabType.Activity,
    [6] = EnumDefine.AvatarTabType.Official,
}

local tab_idx_tab_name = {
    [1] = i18NStr.AVATAR_TAB_0,
    [2] = i18NStr.AVATAR_TAB_2,
    [3] = i18NStr.TABNAME_BOND,
    [4] = i18NStr.AVATAR_TAB_3,
    [5] = i18NStr.AVATAR_TAB_1,
    [6] = i18NStr.AVATAR_TAB_4,
}

local tab_clolors = {
    Color.New(1,1,1, 1),
    Color.New(209/255,225/255,246/255,1),
}

local function get_tab_idx_by_tab_type(tab_type)
    for idx, t in ipairs(tab_idx_tab_type) do
        if t == tab_type then
            return idx
        end
    end
    logError("get_tab_idx_by_tab_type not exist tab_type %s", tab_type)
    return 1
end

function M:ctor()

end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    local uiElemsBinder = self.uiElemsBinder
    self.select_item_idx = 1
    self.frame_list = UIListView.new(self.uiElemsBinder.gridView, self.OnInitFrameItem, self.OnUpdateFrameItem, self)
    --self.frame_list = SimpleListView.new(uiElemsBinder.frameContent, uiElemsBinder.frameItem, self.OnInitFrameItem, self.OnUpdateFrameItem, self)
    ---@type PlayerModel
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    ---@type RedTreeModel
    self.redTreeModel = GameModules.ModelMgr:GetModel(EModelType.RedTreeModel)
    ---@type BagpackModel
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    ---@type HallDiyDesignModel
    self.hallDiyDesignModel = GameModules.ModelMgr:GetModel(EModelType.HallDiyDesignModel)
    self.is_frist = true
    self.classFlyBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.classFlyNode)
    self.classfly_nav = DropDownListComp.new(self.classFlyBinder.navItem, 1, nil, self.OnClassFlySelect, self)
    self.onlyShowHave = csharp.CryptoPrefs.GetInt(InternalEvt.farmeNodeOnlyShow, 0) == 1 and true or false
    self.onlyShowHaveToggle =  UIToggleComp.new(uiElemsBinder.showOwnToggle, self.onlyShowHave, nil, function(is_select,idx)
        self.onlyShowHave = is_select
        csharp.CryptoPrefs.SetInt(InternalEvt.farmeNodeOnlyShow,is_select and 1 or 0)
        self:OnClassFlySelect(self.select_nav_idx)
    end,self)
    self.isTongBu = self.hallDiyDesignModel:GetTongBuBtnState(true)
    self.tongBuToggle =  UIToggleComp.new(uiElemsBinder.tongBuToggle, self.isTongBu, nil, function(is_select,idx)
        self:OnTongBuSelect(is_select)
    end,self)
    self.tabs = MultiToggleComp.new(uiElemsBinder.tabs, 1, tab_clolors, self.OnTabChange, self)
    self.cache_avatar_list = {}
end

function M:OnShow(tab_type)
    if tab_type == nil then
        tab_type = EnumDefine.AvatarTabType.All
    end
    self.isMatchTabIndex = 1
    self.tabs:SetSelect(self.isMatchTabIndex)
    self.timerTable = TimerTable.new()
    self.select_nav_idx = get_tab_idx_by_tab_type(tab_type)
    self.frame_datas = self.bagpackModel:GetAvatarFrameDatas() or {}
    --[[self:ActiveAnimator(#self.frame_datas)
    self.frame_list:UpdateListData(self.frame_datas)]]
    self:RefreshFrameInfo()
    self:ActiveAnimator(#self.frame_datas)
    self.bagpackModel:userProfileFrame()
    self:UpdateNavNames()
    --[[if #self.frame_datas > 0 then
        self:OnClassFlySelect(self.select_nav_idx)
    end]]
    local is_view_ald = self.playerModel:GetIsViewAvatarState()
    if is_view_ald == false then
        self.playerModel:SetViewAvatarStateDone()
        Event.Brocast(InternalEvt.viewAvatarFrame,true)
    end
    self.playerModel:ClickNurturanceRed(EnumDefine.NurturanceRedStatus.ATSystem,1)
    clickInfo = nil

    self:OnInitEquipAvatarFrameInfo()
end

function M:OnInitEquipAvatarFrameInfo()
    self.equipAvatarFrameInfo = self.hallDiyDesignModel:GetEquipAvatarFrameInfo()
    self.equipAvatarFrameMap = {}
    if self.equipAvatarFrameInfo.isRand then
        local radomMap = {}
        for i,itemId in pairs(self.equipAvatarFrameInfo.randItemIDs) do
            radomMap[itemId] = true
        end
        self.equipAvatarFrameMap = radomMap
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    --UITools.AddSelfClickHandle(self,uiElemsBinder.closeBtn,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.okbtn,self.OnClickOkBtn)
    UITools.AddSelfClickHandle(self,uiElemsBinder.jumpBtn,self.OnClickJump)
    UITools.AddSelfClickHandle(self,uiElemsBinder.viewBtn,self.OnClickViewBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.changeDesignBtn, self.OnClickChangeDesignBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.vamFrameSetBtn, self.OnClickVamFrameSetBtn)

    Event.AddSelfListener(self, NetEvt.userProfileFrame, self.OnUserAvatarFrame)
    Event.AddSelfListener(self, NetEvt.equipAvatarFrame,self.OnequipAvatarFrame)
    Event.AddSelfListener(self, NetEvt.userDraw, self.OnUserDraw)
    Event.AddSelfListener(self, NetEvt.receiveWelfareAward, self.OnReceiveWelfareAward)
    Event.AddSelfListener(self, NetEvt.buyProduct, self.OnBuyProduct)

    Event.AddSelfListener(self, InternalEvt.clearNurturanceRedUpdate, self.OnClearNurturanceRedUpdate)
    Event.AddSelfListener(self, InternalEvt.VamAvatar_Refersh, self.OnRefesrhVamFrame)
    Event.AddSelfListener(self, NetEvt.userHomePage, self.OnReloadHeadList)
    Event.AddSelfListener(self, NetEvt.updateGameSuit, self.OnReloadHeadList2)
    --Event.AddSelfListener(self, InternalEvt.nurturanceRedUpdate, self.OnNurturanceHeadRedUpdate) InternalEvt.clearNurturanceRedUpdate
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    self.select_nav_idx = nil
end

--界面销毁
function M:OnDestroy()
end

function M:OnClickClose()

    self:Close()
end


function M:OnTabChange(idx, pre_select_idx)
    self.isMatchTabIndex = idx
    self:OnClassFlySelect(self.select_nav_idx)
end

function M:ActiveAnimator(num)
    self.isShowAnimator = true
    self.timerTable:Clear()
    self.timerTable:Append(function()
        self.isShowAnimator = false
    end,space * 20,1)
end

function M:OnClearNurturanceRedUpdate()
    self:OnClassFlySelect(self.select_nav_idx)
end

function M:OnRefesrhVamFrame()
    self.frame_list:ReloadDatas()
    self:RefreshFrameInfo()
end

function M:OnClickOkBtn()

    local select_item = self:GetCurSelectItem()
    if select_item == nil then
        return
    end
    --如果当前是对局内，那么判断是否是随机中，随机中不让切换
    if self.isMatchTabIndex == 2 and self.equipAvatarFrameInfo.isRand then
        CommonHelper.ShowMessageBoxBtn2(i18NStr.Random_Change_Skip_Tips, nil, function()
            UIHelper.ShowView(UIViewDef.DecoratDesign)
        end, i18NStr.COMMON_NAME_QUXIAO, i18NStr.COMMON_NAME_OK)
        return
    end

    if select_item.expiredAt == nil or select_item.expiredAt <= 0 or CommonHelper.GetRemainTime(select_item.expiredAt)>0 then
        if self.isMatchTabIndex == 2 then
            self.bagpackModel:updateGameSuit(EnumDefine.Category.Item,nil,select_item.itemID,self.isTongBu)
        else
            self.playerModel:equipAvatarFrame(select_item.itemID ,self.isTongBu)
        end
    else
        local config = Configuration.item_config[select_item.itemID]
        CommonHelper.ShowTips(config.name..i18NStr.VIP_EXPIRED);
    end
end

function M:OnClickJump()
    local select_item = self:GetCurSelectItem()
    if select_item == nil then
        return
    end
    local config = Configuration.item_config[select_item.itemID]
    if config then
        local getway = config.getways[1]
        ItemHelper.ItemGetWayJump(getway,select_item.itemID,config.getwayParam)
    end
end

function M:OnClickViewBtn()
    local data = self.frame_list:GetItemInfoByDataIdx(self.select_item_idx)
    CommonHelper.ShowEquiPreview(data.data.itemID)
end

function M:OnClickVamFrameSetBtn()
    UIHelper.ShowView(UIViewDef.VamFrameSet)
end

function M:OnClickChangeDesignBtn()
    --装饰品骚逻辑!!
    UIHelper.ShowView(UIViewDef.DecoratDesign,1)
    UIHelper.HideView(UIViewDef.AvatarAndTitle)
end

function M:OnInitFrameItem(itemGo)
    local item_info = {}
    local elemsBinder = CommonHelper.GetUIElemBinder(itemGo)
    item_info.elemsBinder = elemsBinder
    item_info.itemGo = itemGo
    UITools.AddSelfClickHandle(self, elemsBinder.clickGo, self.OnClickFrameItem, item_info)
    return item_info
    -- UITools.AddSelfDoubleClickHandle(self, elemsBinder.clickGo, self.OnDoubleClickFrameItem, item_info)
end


function M:OnUpdateFrameItem(item_info, data, data_idx)
    local elemsBinder  = item_info.elemsBinder
   --[[ local isHeadFrameHaveRed = self:IsHeadFrameHaveRed(data.itemID)
    elemsBinder.reddot:SetActive(isHeadFrameHaveRed)]]

    local redPath = CommonHelper.GetRedFullName({RedEnumDefine.RedName.DesignFrame,data.itemID})
    self:RegisterRed(redPath,elemsBinder.reddot)

    elemsBinder.normal:SetActive(false)
    elemsBinder.useText.text = i18NStr.CBARACTER_USE_BTN
    if self.select_item_idx == item_info.data_idx  then
        elemsBinder.select:SetActive(true)
    else
        elemsBinder.select:SetActive(false)
    end
    --log("OnUpdateFrameItem "..data_idx);
    --是否拥有
    local is_has = data.num > 0 and data.isExpired==false
    local is_use = data.isEquip   --是否使用
    local is_day = false  --is Limit Day

    if is_has then
        elemsBinder.lockMask:SetActive(false)
        elemsBinder.lockIcon:SetActive(false)
    else
        elemsBinder.lockMask:SetActive(true)
        elemsBinder.lockIcon:SetActive(true)
    end

    if self.isMatchTabIndex == 1 then
        elemsBinder.radomFlag:SetActive(false)
        elemsBinder.use:SetActive(is_use)
    else
        if self.equipAvatarFrameInfo.isRand then
            elemsBinder.use:SetActive(false)
            if self.equipAvatarFrameMap[data.itemID] then
                elemsBinder.radomFlag:SetActive(true)
            else
                elemsBinder.radomFlag:SetActive(false)
            end
        else
            elemsBinder.radomFlag:SetActive(false)
            elemsBinder.use:SetActive(self.equipAvatarFrameInfo.itemId == data.itemID)
        end
    end

    if is_day then
        elemsBinder.day:SetActive(true)
    else
        elemsBinder.day:SetActive(false)
    end
    local frame_id = data.itemID

    local cache_go = self.cache_avatar_list[frame_id]
    local parent = elemsBinder.avatar.transform
    if parent.childCount > 0 then
        local old_go = parent:GetChild(0)
        if old_go then
            old_go.transform.parent = self.uiElemsBinder.avatarNode.transform 
            old_go.gameObject:SetActive(false)
        end
    end
   
    if cache_go then
        cache_go.transform.parent = elemsBinder.avatar.transform
        cache_go.transform.localPosition = Vector3.New(0,0,0)
        cache_go:SetActive(true)
        elemsBinder.bind_cache_avatar_id = frame_id

       --[[ if frame_id == 30428 then   ---吸血鬼头像框额外加载状态 此功能太繁琐 砍了，可能会再提起
            local vamAvatarOutValue = CommonHelper.GetVamAvatarState()
            local ins = VamAvatar.new(cache_go,30428)
            local p = (vamAvatarOutValue-1) * 0.5
            ins:RefreshDisplay(p)
            ins:Destroy()
        end]]
    else
        local go = CommonHelper.SetAvatarFrame(frame_id,elemsBinder.avatar.transform)
        self.cache_avatar_list[frame_id] = go
    end


    if self.isShowAnimator then
        item_info.itemGo:SetActive(false)
        self.timerTable:Append(function()
            item_info.itemGo:SetActive(true)
            elemsBinder.animator:Play("TitleItem")
        end,space,1)
    else
        item_info.itemGo:SetActive(true)
    end
end

function M:OnClickFrameItem(go,item_info)
    local elemsBinder = CommonHelper.GetUIElemBinder(go)
    elemsBinder.reddot:SetActive(false)
    --self.playerModel:ClickNurturanceRed(EnumDefine.NurturanceRedStatus.HeadFarme,item_info.data.itemID)
    local redPath = CommonHelper.GetRedFullName({RedEnumDefine.RedName.DesignFrame,item_info.data.itemID})
    self.redTreeModel:TryClearRedByName(redPath)
    local cur_time = os.time()
    if clickInfo ~= nil and clickInfo.itemID == item_info.data.itemID and cur_time - clickInfo.time <= 0 then
        --判定为是双击事件
        self:OnDoubleClickFrameItem(go,item_info)
        clickInfo = nil
        return
    else
        clickInfo = {}
        clickInfo.itemID = item_info.data.itemID
        clickInfo.time = cur_time
    end
    self.select_item_idx = item_info.data_idx
    self.isShowAnimator = false

    self.frame_list:ReloadDatas() 

    self:RefreshFrameInfo()
    Event.Brocast(InternalEvt.nurturanceRedUpdate)
end

function M:OnDoubleClickFrameItem(go,item_info)
    local select_item = self:GetCurSelectItem()
    if select_item == nil then
        return
    end
    -- 是否拥有
    local isOwn = select_item.num > 0
    local isUse = select_item.isEquip
    if self.isMatchTabIndex == 2 then
        isUse = select_item.itemID == self.equipAvatarFrameInfo.itemId
    end
    if isOwn then
        --如果当前是对局内，那么判断是否是随机中，随机中不让切换
        if self.isMatchTabIndex == 2 and self.equipAvatarFrameInfo.isRand then
            CommonHelper.ShowMessageBoxBtn2(i18NStr.Random_Change_Skip_Tips, nil, function()
                UIHelper.ShowView(UIViewDef.DecoratDesign)
                UIHelper.HideView(UIViewDef.AvatarAndTitle)
            end, i18NStr.COMMON_NAME_QUXIAO, i18NStr.COMMON_NAME_OK)
            return
        end
        if isUse == false then
            if self.isMatchTabIndex == 2 then
                self.bagpackModel:updateGameSuit(EnumDefine.Category.Item,nil,select_item.itemID,self.isTongBu)
            else
                self.playerModel:equipAvatarFrame(select_item.itemID ,self.isTongBu)
            end
        end
    else
        CommonHelper.ShowTips(i18NStr.AVATAR_FRAME_NOT_YET)
    end
end

function M:OnRefresh()
    self:OnClassFlySelect(self.select_nav_idx)
end

function M:RefreshFrameInfo()
    local uiElemsBinder = self.uiElemsBinder
    local skin_id = self.playerModel:GetHallSkinID()
    local role_id = self.playerModel:GetHallRoleID()
    local model = self.playerModel:GetHallModel()
    local userHeadId = self.playerModel:GetUserHeadID()
    if self.isMatchTabIndex == 1 then
        uiElemsBinder.headImg.sprite = UIHelper.LoadCustomHead(userHeadId,role_id,skin_id,model, self.uiResLoaderCmptCache)
    elseif self.isMatchTabIndex == 2 then
        local duiju_role_id = self.playerModel:GetCurRoleID()
        local duiju_skin_id = self.playerModel:GetUseSkinID()
        local duiju_model = self.playerModel:GetUseModel()
        uiElemsBinder.headImg.sprite = UIHelper.LoadCustomHead(0,duiju_role_id,duiju_skin_id,duiju_model, self.uiResLoaderCmptCache)
    end
    local select_item = self:GetCurSelectItem()
    if select_item == nil then
        -- CommonHelper.SetAvatarFrame(0,uiElemsBinder.frameRtf,nil,cache_vec3)
        uiElemsBinder.not_empty:SetActive(false)
        return
    end
    uiElemsBinder.not_empty:SetActive(true)
    local is_has = select_item.num > 0  and select_item.isExpired==false
    local frame_id = select_item.itemID
    local is_equip = select_item.isEquip
    CommonHelper.SetAvatarFrame(frame_id,uiElemsBinder.frameRtf)

    local frame_config = Configuration.item_config[frame_id]

    local frame_name =  i18NStr["item_name_"..frame_id]

    if frame_name and frame_name ~= "" then
        local key_str = "アイコンフレーム・"
        if LocalizationUtil.GetLanguage() == LanguageType.ChineseTraditional then
            key_str = "頭像框・"
        elseif LocalizationUtil.GetLanguage() == LanguageType.English then
            key_str = "Avatar Frame"
        elseif LocalizationUtil.GetLanguage() == LanguageType.Korean then
            key_str = "아이콘 프레임・"
        elseif LocalizationUtil.GetLanguage() == LanguageType.ChineseSimplified then
            key_str = "头像框・"
        end

        local res_name = string.gsub(frame_name,key_str,"")
        if LocalizationUtil.GetLanguage() == LanguageType.English then
            res_name = string.gsub(res_name,"-","",1)
        end
        uiElemsBinder.frameName.text = res_name
    else
        uiElemsBinder.frameName.text = ""
    end

    uiElemsBinder.frameDesc.text = i18NStr["item_des_"..frame_id]

    local getwayStr = ""
    if frame_config.getways[1] then
        getwayStr = i18NStr["item_get_ways_".. frame_config.getways[1]]
    end
    uiElemsBinder.frameGetWay.text = ""
    local getwayStr2 = ""
    local serverTime = CommonHelper.GetCurrSrvTime();
    if select_item.expiredAt ~= nil and select_item.expiredAt > 0 and serverTime < select_item.expiredAt then
        local d,h,m = DateUtil.TimeToDMS(select_item.expiredAt);
        local time = string.format(i18NStr.VIP_TOOL_TIME_REMAIN,d,h,m);
        getwayStr2 = time
    else

    end
    if "" == getwayStr2 then
        uiElemsBinder.remainTimeText.text = getwayStr
    else
        uiElemsBinder.remainTimeText.text = getwayStr .. "\n" .. getwayStr2
    end
    uiElemsBinder.frameDesc.text = i18NStr["item_des_"..frame_id];

    uiElemsBinder.vamFrameSetBtn:SetActive(false)
    --uiElemsBinder.vamFrameSetBtn:SetActive(is_has and frame_id == 30428)   此功能太繁琐 砍了，可能会再提起
    uiElemsBinder.changeDesignBtn:SetActive(false)
    if self.isMatchTabIndex == 2 and is_has then
        if self.equipAvatarFrameInfo.isRand then
            uiElemsBinder.okbtn:SetActive(false)
            uiElemsBinder.aldbtn:SetActive(false)
            uiElemsBinder.changeDesignBtn:SetActive(true)
            if not is_equip and not is_has then
                local get_ways = frame_config.getways
                local can_jump = ItemHelper.CheckItemGetWay(get_ways,frame_id)
                uiElemsBinder.jumpBtn:SetActive(can_jump)
            end
            return
        else
            is_equip = self.equipAvatarFrameInfo.itemId == select_item.itemID
        end
    end

    if is_equip then
        uiElemsBinder.okbtn:SetActive(false)
        uiElemsBinder.jumpBtn:SetActive(false)
        uiElemsBinder.aldbtn:SetActive(true)
    elseif is_has then
        uiElemsBinder.okbtn:SetActive(true)
        uiElemsBinder.jumpBtn:SetActive(false)
        uiElemsBinder.aldbtn:SetActive(false)
    else
        uiElemsBinder.okbtn:SetActive(false)
        uiElemsBinder.aldbtn:SetActive(false)
        local get_ways = frame_config.getways
        local can_jump = ItemHelper.CheckItemGetWay(get_ways,frame_id)
        uiElemsBinder.jumpBtn:SetActive(can_jump)
    end
end

function M:GetCurSelectItem()
    if self.frame_datas == nil or self.select_item_idx == nil then
        return nil
    end
    return self.frame_datas[self.select_item_idx]
end

function M:OnUserAvatarFrame(data,req_data)
    local datas = self:GetListByLabel(tab_idx_tab_type[self.select_nav_idx])
    self.frame_datas =  datas

    if self.is_frist == true then
        self.select_item_idx = self:GetCurUseFrameIdx()
    end

    if self.frame_datas then
        --self.isShowAnimator = true

        self.frame_list:UpdateListData(self.frame_datas)
       --[[ self.timerTable:Append(function()
            self.isShowAnimator = false
        end,space * #self.frame_datas,1)]]
        if self.is_frist and #self.frame_datas > 12 then
            self.frame_list:ScrollTo(self.select_item_idx)
            self.is_frist = false
        end
    end

    if #self.frame_datas > 0 then
        self.uiElemsBinder.empty_node:SetActive(false)
    else
        self.uiElemsBinder.empty_node:SetActive(true)
    end
    self:RefreshFrameInfo()
    --self:RefreshTabs()
end

function M:OnequipAvatarFrame(data,req_data)
    CommonHelper.ShowTips(i18NStr.AVATAR_TIPS_SUCCESS_EQUIP)
    self.bagpackModel:userProfileFrame()
end

function M:OnBuyProduct(data,req_data)
    self.bagpackModel:userProfileFrame()
end

function M:IsHeadFrameHaveRed(headFrameID)
    return self.playerModel:GetRoleNurturanceRed(EnumDefine.NurturanceRedStatus.HeadFarme,headFrameID)
end

function M:GetListByLabel(tab_type)
    local datas = self.bagpackModel:GetAvatarFrameDatas()
    local list = {}
    if tab_type == EnumDefine.AvatarTabType.All then
        list =  datas
    else
        for k,v in ipairs(datas or {}) do
            if v.label == tab_type then
                table.insert(list,v)
            end
        end
    end

    if list == nil then
        list = {}
    end
    --使用服务器排序
    -- table.sort(list,function(a,b)
    --     local has_a = a.num > 0
    --     local has_b = b.num > 0

    --     if has_a == true and has_b == true then
    --         return a.itemID < b.itemID
    --     elseif has_a == true and has_b == false then
    --         return true
    --     elseif has_a == false and has_b == true then
    --         return false
    --     elseif has_a == false and has_b == false then
    --         return a.itemID < b.itemID
    --     end
    -- end)
    if self.onlyShowHave then
        local finalData = {}
        for i,v in pairs(list) do
            if v.num > 0 then
                table.insert(finalData,v)
            end
        end
        return finalData
    else
        return list
    end
end

function M:OnReloadHeadList2(req_data)
    self:OnInitEquipAvatarFrameInfo()
    self.bagpackModel:userProfileFrame()

    if req_data and req_data.profileFrameId and self.isTongBu then
        self.playerModel:SetMyUserBaseDataProfileFrameID(req_data.profileFrameId,true)
    end
end

function M:OnReloadHeadList(showTips)
    if showTips == true then
        CommonHelper.ShowTips(i18NStr.AVATAR_TIPS_SUCCESS_EQUIP)
    end
    self:OnInitEquipAvatarFrameInfo()
    self.frame_list:ReloadDatas()
    self:RefreshFrameInfo()
end

function M:OnUserDraw(data,req_data)
    self.bagpackModel:userProfileFrame()
end

function M:OnReceiveWelfareAward(data,req_data)
    self.bagpackModel:userProfileFrame()
end

function M:RefreshTabs()

    local tab_status = { }
    for idx, tab_type in ipairs(tab_idx_tab_type) do
        tab_status[idx] = false
    end
    local datas = self.bagpackModel:GetAvatarFrameDatas()
    if datas == nil then
        return
    end

    for k,v in pairs(datas) do
        if v then
            tab_status[get_tab_idx_by_tab_type(v.label)] = true
        end
    end

    --刷新tabs
    for k,v in pairs(tab_status) do
        self.uiElemsBinder.tab_list[k].gameObject:SetActive(v)
    end
end

--返回当前使用的头像框idx
function M:GetCurUseFrameIdx()
    local curUseFrameIdx
    if self.isMatchTabIndex == 2 then
        curUseFrameIdx = self.equipAvatarFrameInfo.randItemIDs[1]
    else
        local user_base_data = self.playerModel:GetMyUserBaseData()
        curUseFrameIdx = user_base_data.profileFrameID
    end
    for idx,v in ipairs(self.frame_datas or {}) do
        if v and v.itemID == curUseFrameIdx then
            return idx
        end
    end
    return 1
end

function M:OnTongBuSelect(is_select)
    if self.equipAvatarFrameInfo.isRand then
        CommonHelper.ShowTips(i18NStr.Outside_Inside_Synchronous_Switch_Error_1)
        self.tongBuToggle:SetSelect(self.isTongBu)
    else
        self.isTongBu = is_select
        self.hallDiyDesignModel:SetTongBuBtnState(self.isTongBu,true)
        self.hallDiyDesignModel:editUserSyncSwitch(self.isTongBu,self.hallDiyDesignModel:GetTongBuBtnState())
    end
end

function M:OnClassFlySelect(idx)
    self.select_nav_idx = idx
    local datas = self:GetListByLabel(tab_idx_tab_type[self.select_nav_idx])
    self.frame_datas = datas
    self.select_item_idx = self:GetCurUseFrameIdx()
    self:ActiveAnimator(#self.frame_datas)
    self.frame_list:UpdateListData(self.frame_datas)
    if  #self.frame_datas > 12 then
        self.frame_list:ScrollTo(self.select_item_idx)
    end

    if #self.frame_datas > 0 then
        self.uiElemsBinder.empty_node:SetActive(false)
    else
        self.uiElemsBinder.empty_node:SetActive(true)
    end
    self:RefreshFrameInfo()
    self:UpdateNavSelect()
end

function M:UpdateNavSelect()
    for k,v in pairs(self.classFlyBinder.navselects or {}) do
        v:SetActive(k ==self.select_nav_idx)
    end
end

function M:UpdateNavNames()
    self.classfly_nav:UpdateNames(tab_idx_tab_name)
end

function M:RefreshClassFly(need_class,nav_classfly)
    if need_class == nil then
        return
    end
    for k,v in pairs(self.classFlyBinder.navselects or {}) do
        local sp_type = nav_classfly[k]
        if sp_type == 0 or need_class[sp_type] == true then
            v.transform.parent.gameObject:SetActive(true)
        else
            v.transform.parent.gameObject:SetActive(false)
        end
    end
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    if tab_idx_tab_name then
        local names = {
            [1] = i18NStr.AVATAR_TAB_0,
            [2] = i18NStr.AVATAR_TAB_2,
            [3] = i18NStr.TABNAME_BOND,
            [4] = i18NStr.AVATAR_TAB_3,
            [5] = i18NStr.AVATAR_TAB_1,
            [6] = i18NStr.AVATAR_TAB_4,
        }
        tab_idx_tab_name = names
        self.classfly_nav:UpdateNames(names)
    end
    uiElemsBinder.okTxt.text = i18NStr.AVATAR_FRAME_EQUIP
    uiElemsBinder.jumTxt.text = i18NStr.AVATAR_FRAME_GO_TO
    uiElemsBinder.aldTxt.text = i18NStr.AVATAR_FRAME_EQUIP_ALD
    uiElemsBinder.empty_txt.text = i18NStr.MATCH_WORKING.."!"
    uiElemsBinder.changeDesignTxt.text = i18NStr.Change_Skip_Button
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    local names = {i18NStr.Outside_The_Game,i18NStr.Inside_The_Game}
    self.tabs:UpdateName(names)
end



return M
