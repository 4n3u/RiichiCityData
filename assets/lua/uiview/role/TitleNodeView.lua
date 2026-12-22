--[[
    Copyright(c) HappyWoods
    Creator     : unknown
    Date        : 2023/3/30 17:01:36
    Comment:
]]
local DropDownListComp = require "UIView/Common/DropDownListComp"
local UIToggleComp =  require "UIView.Common.UIToggleComp"
local SimpleListView = require "UIView/Common/SimpleListView"
local UIViewBase = require "Modules/UIView/UIViewBase"
local MultiToggleComp = require "UIView.Common.MultiToggleComp"
local TimerTable = require "Common/TimerTable"
local M = class(UIViewBase)
local space = 0.015
local lightColor = Color.New(1, 1, 1, 1)
local greyColor = Color.New(154 / 255,144 / 255, 144 / 255, 1)
local clickInfo = nil
local tab_idx_tab_type = {
    [1] = EnumDefine.TitleTabType.All,
    [2] = EnumDefine.TitleTabType.Battle,
    [3] = EnumDefine.TitleTabType.Nurturance,
    [4] = EnumDefine.TitleTabType.Recharge,
    [5] = EnumDefine.TitleTabType.Activity,
    [6] = EnumDefine.TitleTabType.Achievement,
}

local tab_idx_tab_name = {
    [1] = i18NStr.title_tab_0,
    [2] = i18NStr.title_tab_1,
    [3] = i18NStr.title_tab_2,
    [4] = i18NStr.title_tab_3,
    [5] = i18NStr.title_tab_4,
    [6] = i18NStr.title_tab_5,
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

--[[
local function SortTitle(a, b)
    local aValue = 0
    local bValue = 0
    if a.titleState ~= EnumDefine.TitleState.lock then
        aValue = aValue - 1000
    end
    if b.titleState ~= EnumDefine.TitleState.lock then
        bValue = bValue - 1000
    end
    if a.titleState == EnumDefine.TitleState.lock and b.titleState == EnumDefine.TitleState.lock then
        local aTitlCfgItem = Configuration.title_config[a.titleID]
        local bTitlCfgItem = Configuration.title_config[b.titleID]
        aValue = aValue - aTitlCfgItem.sort
        bValue = bValue - bTitlCfgItem.sort
    end
    if aValue ~= bValue then
        return aValue < bValue
    end
    return false
end
]]

function M:ctor()

end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    local uiElemsBinder = self.uiElemsBinder
    ---@type PlayerModel
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    ---@type RedTreeModel
    self.redTreeModel = GameModules.ModelMgr:GetModel(EModelType.RedTreeModel)
    ---@type BagpackModel
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    ---@type HallDiyDesignModel
    self.hallDiyDesignModel = GameModules.ModelMgr:GetModel(EModelType.HallDiyDesignModel)
    self.title_list = SimpleListView.new(uiElemsBinder.content, uiElemsBinder.titleItem, self.OnInitTitleItem, self.OnUpdateTitleItem, self)
    self.classFlyBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.classFlyNode)
    self.classfly_nav = DropDownListComp.new(self.classFlyBinder.navItem, 1, nil, self.OnClassFlySelect, self)
    self.onlyShowHave = csharp.CryptoPrefs.GetInt(InternalEvt.titleNodeOnlyShow, 0) == 1 and true or false
    self.onlyShowHaveToggle =  UIToggleComp.new(uiElemsBinder.showOwnToggle, self.onlyShowHave, nil, function(is_select,idx)
        self.onlyShowHave = is_select
        csharp.CryptoPrefs.SetInt(InternalEvt.titleNodeOnlyShow,is_select and 1 or 0)
        self:OnClassFlySelect(self.select_nav_idx)
    end,self)
    self.tabs = MultiToggleComp.new(uiElemsBinder.tabs, 1, tab_clolors, self.OnTabChange, self)

    self.isTongBu = self.hallDiyDesignModel:GetTongBuBtnState()
    self.tongBuToggle =  UIToggleComp.new(uiElemsBinder.tongBuToggle, self.isTongBu, nil, function(is_select,idx)
        self:OnTongBuSelect(is_select)
    end,self)
end

function M:OnShow(user_base_data)
    self.timerTable = TimerTable.new()
    self.isMatchTabIndex = 1
    self.tabs:SetSelect(self.isMatchTabIndex)
    self.isShowAnimator = true
    self.cur_user_base_data = user_base_data
    self.needJump = true
    GameModules.ModelMgr:GetModel(EModelType.Player):getTitleList()
    self:UpdateNavNames()
    csharp.CryptoPrefs.SetInt(InternalEvt.titleGetRed, 0)
    Event.Brocast(NetEvt.cmd_add_title)
    self.uiElemsBinder.titleImg.gameObject:SetActive(false)
    self.playerModel:ClickNurturanceRed(EnumDefine.NurturanceRedStatus.ATSystem,2)

   self:OnInitTitleInfo()
end

function M:OnInitTitleInfo()
    self.equipTitleInfo = self.hallDiyDesignModel:GetEquipTitleInfo()
    self.equipTitleMap = {}
    if self.equipTitleInfo.isRand then
        local radomMap = {}
        for i,itemId in pairs(self.equipTitleInfo.randItemIDs) do
            radomMap[itemId] = true
        end
        self.equipTitleMap = radomMap
    end
end

function M:OnRefresh()
    self:OnClassFlySelect(self.select_nav_idx)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    --UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    --UITools.AddSelfButtonClick(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.equipBtn, self.OnClickEquipBtn)
    --UITools.AddSelfClickHandle(self, uiElemsBinder.unEquipBtn, self.OnClickUnEquipBtn)
    UITools.AddSelfClickHandle(self,uiElemsBinder.viewBtn,self.OnClickViewBtn)
    UITools.AddSelfClickHandle(self,uiElemsBinder.jumpBtn,self.OnClickJump)
    UITools.AddSelfClickHandle(self, uiElemsBinder.changeDesignBtn, self.OnClickChangeDesignBtn)
    Event.AddSelfListener(self, NetEvt.getTitleList, self.OnGetTitleList)
    Event.AddSelfListener(self, NetEvt.updateTitle, self.OnUpdateTitle)

    Event.AddSelfListener(self, InternalEvt.titleRedUpdate, self.OnNurturanceHeadRedUpdate)
    Event.AddSelfListener(self, InternalEvt.clearNurturanceRedUpdate, self.OnClearNurturanceRedUpdate)
    Event.AddSelfListener(self, NetEvt.userHomePage, self.OnReloadTitle)
    Event.AddSelfListener(self, NetEvt.updateGameSuit, self.OnReloadTitle2)
end

function M:OnNurturanceHeadRedUpdate()
    GameModules.ModelMgr:GetModel(EModelType.Player):getTitleList()
end

function M:OnClearNurturanceRedUpdate()
    self:OnClassFlySelect(self.select_nav_idx)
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
    self.select_title_data = nil
end

--界面销毁
function M:OnDestroy()
end

function M:OnTabChange(idx, pre_select_idx)
    self.isMatchTabIndex = idx
    self:OnClassFlySelect(self.select_nav_idx,true)
end

function M:ActiveAnimator(num)
    self.isShowAnimator = true
    self.timerTable:Clear()
    self.timerTable:Append(function()
        self.isShowAnimator = false
    end,space * 20,1)
end

function M:IsTitleHaveRed(titleID)
    return self.playerModel:GetRoleNurturanceRed(EnumDefine.NurturanceRedStatus.Title,titleID)
end

function M:OnGetTitleList(title_list_data)
    self.title_list_data = {}
    --table.sort(self.title_list_data,SortTitle)
    self.titleTypeData = {}
    self.titleTypeRedMap = {}
    for index, title_data in ipairs(title_list_data) do
        if title_data.type then
            self.titleTypeRedMap[title_data.titleID] = title_data.type
            if self.titleTypeData[title_data.type] == nil then
                self.titleTypeData[title_data.type] = {}
            end
            if not (title_data.titleState == EnumDefine.TitleState.lock and title_data.ownerDisplay) then
                table.insert(self.titleTypeData[title_data.type],title_data)
                table.insert(self.title_list_data,title_data)
            end
        end
    end
    --[[self.allTitleData = {}
    for k,datas in ipairs(self.titleTypeData or {}) do
        for i,data in ipairs(datas or {}) do
            table.insert(self.allTitleData,data)
        end
    end
    table.sort(self.allTitleData,SortTitle)]]

    ---后端反馈不需要前端排序，先注掉
    --[[for typetitleData, in pairs(self.titleTypeData)do
        if #titleData > 1 then
            table.sort(titleData,function(a, b)
                local aValue = 0
                local bValue = 0
                if a.titleState ~= EnumDefine.TitleState.lock then
                    aValue = aValue - 1000
                end
                if b.titleState ~= EnumDefine.TitleState.lock then
                    bValue = bValue - 1000
                end
                if a.titleState == EnumDefine.TitleState.lock and b.titleState == EnumDefine.TitleState.lock then
                    local aTitlCfgItem = Configuration.title_config[a.titleID]
                    local bTitlCfgItem = Configuration.title_config[b.titleID]
                    aValue = aValue - aTitlCfgItem.sort
                    bValue = bValue - bTitlCfgItem.sort
                end
                if aValue ~= bValue then
                    return aValue < bValue
                end
                return false
            end)
        end
    end]]
    self.select_nav_idx = self.select_nav_idx or 1
    local datas = self:GetListByLabel(tab_idx_tab_type[self.select_nav_idx])
    if nil == self.select_title_data then
        self.select_title_data = datas[1]
    else
        local isChanged = false
        for i,data in pairs(datas) do
            if data.titleID == self.select_title_data.titleID then
                self.select_title_data = data
                isChanged = true
                break
            end
        end
        if not isChanged then
            self.select_title_data = datas[1]
        end
    end
    self:UpdateView()
end

function M:UpdateView()
    self:OnClassFlySelect(self.select_nav_idx)
    if self.needJump then
        self.timerTable:Append(function()
            self:JumpToCurTitle()
        end,0.4,1)
        self.needJump = false
    end
end

function M:RefreshTitleInfo()
    local uiElemsBinder = self.uiElemsBinder
    local data = self.select_title_data
    if data == nil then
        uiElemsBinder.not_empty:SetActive(false)
        return
    end
    self.uiElemsBinder.titleImg.gameObject:SetActive(true)
    CommonHelper.LoadTitle(uiElemsBinder.titleImg, data.titleID, self.uiResLoaderCmptCache)
    uiElemsBinder.not_empty:SetActive(true)
    local title_cfg_item = Configuration.title_config[data.titleID]
    if title_cfg_item ~= nil then
        self.uiElemsBinder.titleDesc.text = self.playerModel:GetCurTileDesc(data.titleID,title_cfg_item.source) --title_cfg_item.source
    else
        logError("title_cfg_item is nil id = %s", data.titleID)
    end
    local title_name = i18NStr["title_name_"..self.select_title_data.titleID]
    if title_name and title_name ~= "" then
        local key_str = "称号・"
        if LocalizationUtil.GetLanguage() == LanguageType.ChineseTraditional then
            key_str = "稱號·"
        elseif LocalizationUtil.GetLanguage() == LanguageType.English then
            key_str = "Title -"
        elseif LocalizationUtil.GetLanguage() == LanguageType.Korean then
            key_str = "칭호・"
        elseif LocalizationUtil.GetLanguage() == LanguageType.ChineseSimplified then
            key_str = "称号·"
        end
        local res_name = string.gsub(title_name,key_str,"")
        if LocalizationUtil.GetLanguage() == LanguageType.English then
            res_name = string.gsub(res_name,"-","",1)
        end
        uiElemsBinder.titleName.text = res_name
    else
        uiElemsBinder.titleName.text = ""
    end
    self.uiElemsBinder.titleGetWay.text = ""
    if data.titleState == EnumDefine.TitleState.lock then
        self.uiElemsBinder.remainTimeText.text = "<color=#84A6C3>" .. i18NStr.title_display_owned_not .. "</color>"
    else
        local serverTime = CommonHelper.GetCurrSrvTime();
        --[[if data.expiredAt ~= nil and data.expiredAt > 0 and serverTime < data.expiredAt then
            local d,h,m = DateUtil.TimeToDMS(data.expiredAt);
            local time = string.format(i18NStr.VIP_TOOL_TIME_REMAIN,d,h,m);
            self.uiElemsBinder.titleGetWay.text = i18NStr.title_display_time_obtain.."" ..time
        else
            self.uiElemsBinder.titleGetWay.text = i18NStr.title_display_time_obtain..""
        end]]
        local timeStr = ""
        local date = DateUtil.FormatUnixTime2Date(data.createAt);
        local time = string.format("%s.%s.%s",date.year,date.month,date.day);
        timeStr = i18NStr.title_display_time_obtain..time
        local timeStr2 = ""
        if data.expiredAt ~= nil and data.expiredAt > 0 and serverTime < data.expiredAt then
            local d,h,m = DateUtil.TimeToDMS(data.expiredAt);
            local time1 = string.format(i18NStr.VIP_TOOL_TIME_REMAIN,d,h,m);
            timeStr2 = timeStr2 .. time1
        end
        if "" == timeStr2 then
            uiElemsBinder.remainTimeText.text = timeStr
        else
            uiElemsBinder.remainTimeText.text = timeStr .. "\n"..timeStr2
        end
    end
    local titleState = data.titleState
    uiElemsBinder.changeDesignBtn:SetActive(false)
    if self.isMatchTabIndex == 2 then
        if self.equipTitleInfo.isRand then
            self.uiElemsBinder.equipBtn.gameObject:SetActive(false)
            self.uiElemsBinder.unEquipBtn.gameObject:SetActive(false)
            if data.titleState ==  EnumDefine.TitleState.lock then
                local get_ways = title_cfg_item.getways
                local can_jump = ItemHelper.CheckItemGetWay(get_ways)
                uiElemsBinder.jumpBtn:SetActive(can_jump)
            else
                uiElemsBinder.changeDesignBtn:SetActive(true)
            end
            return
        else
            if self.equipTitleInfo.itemID == self.select_title_data.titleID then
                titleState = EnumDefine.TitleState.using
            elseif data.titleState == EnumDefine.TitleState.using then
                titleState = EnumDefine.TitleState.Acquired
            end
        end
    end
    if titleState == EnumDefine.TitleState.using then
        self.uiElemsBinder.equipBtn.gameObject:SetActive(false)
        self.uiElemsBinder.unEquipBtn.gameObject:SetActive(true)
        uiElemsBinder.jumpBtn:SetActive(false)
    elseif titleState ==  EnumDefine.TitleState.lock then
        self.uiElemsBinder.equipBtn.gameObject:SetActive(false)
        self.uiElemsBinder.unEquipBtn.gameObject:SetActive(false)
        local get_ways = title_cfg_item.getways
        local can_jump = ItemHelper.CheckItemGetWay(get_ways)
        uiElemsBinder.jumpBtn:SetActive(can_jump)
    else
        self.uiElemsBinder.equipBtn.gameObject:SetActive(true)
        self.uiElemsBinder.unEquipBtn.gameObject:SetActive(false)
        uiElemsBinder.jumpBtn:SetActive(false)
    end
end

function M:OnUpdateTitle(data, req_data)
    CommonHelper.ShowTips(i18NStr.title_tips_success_equip)
    --self:UpdateView()
    self.isNotActive = true
    self.playerModel:getTitleList()
end

function M:OnReloadTitle2(req_data)
    self:OnInitTitleInfo()
    self.isNotActive = true
    self.playerModel:getTitleList()
    if req_data and req_data.titleId and self.isTongBu then
        self.playerModel:SetMyUserBaseDatatitleID(req_data.titleId,true)
    end
end

function M:OnReloadTitle(showTips)
    if showTips == true then
        CommonHelper.ShowTips(i18NStr.title_tips_success_equip)
    end
    self:OnInitTitleInfo()
    self.title_list:ReloadDatas()
    self:RefreshTitleInfo()
end

function M:OnInitTitleItem(item_info)
    UITools.AddSelfClickHandle(self, item_info.itemGo, self.OnClickTitle, item_info)
end

function M:OnClickTitle(go, item_info)
    local elemsBinder = item_info.elemsBinder
    elemsBinder.reddot:SetActive(false)
    --self.playerModel:ClickNurturanceRed(EnumDefine.NurturanceRedStatus.Title,item_info.data.titleID)
    local redPath = CommonHelper.GetRedFullName({RedEnumDefine.RedName.DesignTitle,item_info.data.titleID})
    self.redTreeModel:TryClearRedByName(redPath)

    local cur_time = os.time()
    if clickInfo ~= nil and clickInfo.titleID == item_info.data.titleID and cur_time - clickInfo.time <= 0 then
        --判定为是双击事件
        self:OnDoubleClickFrameItem(go,item_info)
        clickInfo = nil
        return
    else
        clickInfo = {}
        clickInfo.titleID = item_info.data.titleID
        clickInfo.time = cur_time
    end
    self.select_title_data = item_info.data
    self.isShowAnimator = false
    self.title_list:ReloadDatas()
    self:RefreshTitleInfo()
    Event.Brocast(InternalEvt.nurturanceRedUpdate)
end

function M:OnDoubleClickFrameItem()
    if self.select_title_data == nil then
        return
    end
    -- 是否拥有
    local isOwn = self.select_title_data.titleState ~= EnumDefine.TitleState.lock
    local isUse = self.select_title_data.titleState == EnumDefine.TitleState.using
    if self.isMatchTabIndex == 2 then
        isUse = self.select_title_data.titleID == self.equipTitleInfo.itemID
    end
    if isOwn then
        if isUse == false then
            self:OnClickEquipBtn()
        end
    else
        CommonHelper.ShowTips(i18NStr.AVATAR_FRAME_NOT_YET)
    end
end

function M:OnUpdateTitleItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    --[[local isTitleHaveRed = self:IsTitleHaveRed(data.titleID)
    elemsBinder.reddot:SetActive(isTitleHaveRed)]]

    local redPath = CommonHelper.GetRedFullName({RedEnumDefine.RedName.DesignTitle,data.titleID})
    self:RegisterRed(redPath,elemsBinder.reddot)

    elemsBinder.selectImg:SetActive(false)
    if self.select_title_data ~= nil then
        if data.titleID == self.select_title_data.titleID then
            elemsBinder.selectImg:SetActive(true)
        end
    end

    if self.isMatchTabIndex == 1 then
        elemsBinder.radomFlag:SetActive(false)
        elemsBinder.selectingImg:SetActive(data.titleState == EnumDefine.TitleState.using)
    else
        if self.equipTitleInfo.isRand then
            elemsBinder.selectingImg:SetActive(false)
            if self.equipTitleMap[data.titleID] then
                elemsBinder.radomFlag:SetActive(true)
            else
                elemsBinder.radomFlag:SetActive(false)
            end
        else
            elemsBinder.radomFlag:SetActive(false)
            elemsBinder.selectingImg:SetActive(self.equipTitleInfo.itemID == data.titleID)
        end
    end

    elemsBinder.lockImg:SetActive(data.titleState == EnumDefine.TitleState.lock)
    elemsBinder.unHave:SetActive(data.titleState == EnumDefine.TitleState.lock)
    CommonHelper.LoadTitle(elemsBinder.titleImg, data.titleID, self.uiResLoaderCmptCache)
    --elemsBinder.titleImg.color = data.titleState == EnumDefine.TitleState.lock and greyColor or lightColor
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

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnClickEquipBtn()
    --self:xxxx()
    if self.select_title_data == nil then
        CommonHelper.ShowTips(i18NStr.CHANGE_TITLE_NOT_SELECT)
        return
    end
    if self.select_title_data.titleID == -1 then
        return
    end

    local isUseing
    if self.isMatchTabIndex == 2 then
        isUseing = self.equipTitleInfo.itemID == self.select_title_data.titleID
    else
        isUseing = self.select_title_data.titleState == EnumDefine.TitleState.using
    end
    if isUseing then
        return
    end

    if self.select_title_data.titleState ==  EnumDefine.TitleState.lock then
        CommonHelper.ShowTips(i18NStr.CHANGE_TITLE_NOT_GET)
        return
    end

    --如果当前是对局内，那么判断是否是随机中，随机中不让切换
    if self.isMatchTabIndex == 2 and self.equipTitleInfo.isRand then
        --CommonHelper.ShowTips(i18NStr.error_code_910)
        CommonHelper.ShowMessageBoxBtn2(i18NStr.Random_Change_Skip_Tips, nil, function()
            UIHelper.ShowView(UIViewDef.DecoratDesign)
            UIHelper.HideView(UIViewDef.AvatarAndTitle)
        end, i18NStr.COMMON_NAME_QUXIAO, i18NStr.COMMON_NAME_OK)
        return
    end

    if self.isMatchTabIndex == 2 then
        if self.select_title_data.expiredAt == nil or self.select_title_data.expiredAt <= 0 or CommonHelper.GetRemainTime(self.select_title_data.expiredAt)>0 then
            self.bagpackModel:updateGameSuit(EnumDefine.Category.Title,self.select_title_data.titleID,nil,self.isTongBu)
        else
            CommonHelper.ShowTips(i18NStr["title_name_"..self.select_title_data.titleID]..i18NStr.VIP_EXPIRED)
            GameModules.ModelMgr:GetModel(EModelType.Player):getTitleList()
        end
    else
        if self.select_title_data.expiredAt == nil or self.select_title_data.expiredAt <= 0 or CommonHelper.GetRemainTime(self.select_title_data.expiredAt)>0 then
            GameModules.ModelMgr:GetModel(EModelType.Player):updateTitle(self.select_title_data.titleID,self.isTongBu)
        else
            CommonHelper.ShowTips(i18NStr["title_name_"..self.select_title_data.titleID]..i18NStr.VIP_EXPIRED)
            GameModules.ModelMgr:GetModel(EModelType.Player):getTitleList()
        end
    end
end

function M:OnClickUnEquipBtn()
    GameModules.ModelMgr:GetModel(EModelType.Player):updateTitle(0,self.isTongBu)
end

function M:OnClickViewBtn()
    CommonHelper.ShowEquiPreview(30000,nil,nil,self.select_title_data.titleID)
end

function M:OnClickChangeDesignBtn()
    --装饰品骚逻辑!!
    UIHelper.ShowView(UIViewDef.DecoratDesign,1)
    UIHelper.HideView(UIViewDef.AvatarAndTitle)
end

function M:OnClickJump()
    if not self.select_title_data then
        return
    end
    local titleId = self.select_title_data.titleID
    local config = Configuration.title_config[titleId]
    if config then
        local getway = config.getways[1]
        ItemHelper.ItemGetWayJump(getway,titleId,config.getwayParam)
    end
end

function M:SetCurSelectData()
    local curUseTitleId
    if self.isMatchTabIndex == 2 then
        curUseTitleId = self.equipTitleInfo.randItemIDs[1]
    else
        for i,data in pairs(self.title_datas) do
            if data.titleState == EnumDefine.TitleState.using then
                curUseTitleId = data.titleID
                break
            end
        end
    end
    for i,data in pairs(self.title_datas) do
        if data.titleID == curUseTitleId then
            self.select_title_data = data
        end
    end
end


function M:OnTongBuSelect(is_select)
    if self.equipTitleInfo.isRand then
        self.tongBuToggle:SetSelect(self.isTongBu)
        CommonHelper.ShowTips(i18NStr.Outside_Inside_Synchronous_Switch_Error_2)
    else
        self.isTongBu = is_select
        self.hallDiyDesignModel:SetTongBuBtnState(self.isTongBu)
        self.hallDiyDesignModel:editUserSyncSwitch(self.hallDiyDesignModel:GetTongBuBtnState(true),self.isTongBu)
    end
end

function M:OnClassFlySelect(idx,needJump)
    local isRstart = idx ~= self.select_nav_idx
    self.select_nav_idx = idx
    local datas = self:GetListByLabel(tab_idx_tab_type[self.select_nav_idx])
    self.title_datas = datas
    if isRstart or self.select_title_data == nil then
        self.select_title_data = datas[1]
    end
    if #self.title_datas > 0 then
        self.uiElemsBinder.empty_node:SetActive(false)
    else
        self.uiElemsBinder.empty_node:SetActive(true)
        self.select_title_data = nil
    end
    self:SetCurSelectData()
    if not self.isNotActive then
        self:ActiveAnimator(#self.title_datas)
    else
        self.isNotActive = false
    end
    self.title_list:UpdateListData(self.title_datas)
    self:RefreshTitleInfo()
    self:UpdateNavSelect()

    if needJump then
        self:JumpToCurTitle()
    end
end

function M:JumpToCurTitle()
    local jumpIndex = 0
    for i,title_data in pairs(self.title_datas) do
        if self.isMatchTabIndex == 1 then
            if title_data.titleState == EnumDefine.TitleState.using then
                jumpIndex = i
                break
            end
        else
            if self.equipTitleInfo.isRand then
                if self.equipTitleMap[title_data.titleID] then
                    jumpIndex = i
                    break
                end
            else
                if self.equipTitleInfo.itemID == title_data.titleID then
                    jumpIndex = i
                    break
                end
            end
        end
    end
    if jumpIndex > 0 then
        self.title_list:ScrollTo(jumpIndex)
    end
end

function M:GetListByLabel(tab_type)
    local list = {}
    if tab_type == EnumDefine.TitleTabType.All then
        list = self.title_list_data
    else
        list = self.titleTypeData[tab_type] or {}
    end
    if self.onlyShowHave then
        local finalData = {}
        for i,v in pairs(list) do
            if v.titleState ~= EnumDefine.TitleState.lock then
                table.insert(finalData,v)
            end
        end
        return finalData
    else
        return list
    end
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
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.changeDesignTxt.text = i18NStr.Change_Skip_Button
    local names = {
        [1] = i18NStr.title_tab_0,
        [2] = i18NStr.title_tab_1,
        [3] = i18NStr.title_tab_2,
        [4] = i18NStr.title_tab_3,
        [5] = i18NStr.title_tab_4,
        [6] = i18NStr.title_tab_5,
    }
    self.classfly_nav:UpdateNames(names)
    tab_idx_tab_name = names
    local names = {i18NStr.Outside_The_Game,i18NStr.Inside_The_Game}
    self.tabs:UpdateName(names)
end

return M
