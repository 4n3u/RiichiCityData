--[[
    Copyright(c) HappyWoods
    Creator     : unknown
    Date        : 2023/3/30 17:01:36
    Comment: 
]]
local SimpleListView = require "UIView/Common/SimpleListView"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

local lightColor = Color.New(1, 1, 1, 1)
local greyColor = Color.New(154 / 255,144 / 255, 144 / 255, 1)

function M:ctor()

end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    local uiElemsBinder = self.uiElemsBinder
    ---@type PlayerModel
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    self.titleListViews = {}
    for i,titleItemGo in pairs(self.uiElemsBinder.item_list) do
        local titleItemBinder = CommonHelper.GetUIElemBinder(titleItemGo)
        titleItemBinder.isExpend = true
        titleItemBinder.detailShow:SetActive(true)
        titleItemBinder.titleArrow.localRotation = Quaternion.Euler(0, 0, 0);
        UITools.AddSelfClickHandle(self, titleItemBinder.titleClick, function()
            if titleItemBinder.isExpend then
                titleItemBinder.isExpend = false
                titleItemBinder.detailShow:SetActive(false)
                titleItemBinder.titleArrow.localRotation = Quaternion.Euler(0, 0, -90);
            else
                titleItemBinder.isExpend = true
                titleItemBinder.detailShow:SetActive(true)
                titleItemBinder.titleArrow.localRotation = Quaternion.Euler(0, 0, 0);
            end
        end)
        self.titleListViews[i] = SimpleListView.new(titleItemBinder.content, titleItemBinder.titleItem, self.OnInitTitleItem, self.OnUpdateTitleItem, self)
    end
end

function M:OnShow(user_base_data)
    self.cur_user_base_data = user_base_data
    GameModules.ModelMgr:GetModel(EModelType.Player):getTitleList()

    csharp.CryptoPrefs.SetInt(InternalEvt.titleGetRed, 0)
    Event.Brocast(NetEvt.cmd_add_title)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfButtonClick(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfButtonClick(self, uiElemsBinder.equipBtn, self.OnClickEquipBtn)
    UITools.AddSelfButtonClick(self, uiElemsBinder.unEquipBtn, self.OnClickUnEquipBtn)
    --self.uiElemsBinder.titleDes
    --OnClickEquipBtn
    Event.AddSelfListener(self, NetEvt.getTitleList, self.OnGetTitleList)
    Event.AddSelfListener(self, NetEvt.updateTitle, self.OnUpdateTitle)
    Event.AddSelfListener(self, InternalEvt.nurturanceRedUpdate, self.RefershRed)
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

function M:RefershRed()
    for type,titleRedGo in pairs(self.uiElemsBinder.item_red_list)do
        local isTitleTabHaveRed = self:IsTitleTabHaveRed(type)
        titleRedGo:SetActive(isTitleTabHaveRed)
    end
end

function M:IsTitleTabHaveRed(type)
    for type,titleData in pairs(self.titleTypeData[type])do
        local isTitleHaveRed = self:IsTitleHaveRed(titleData.titleID)
        if isTitleHaveRed then
            return true
        end
    end
    return false
end

function M:IsTitleHaveRed(titleID)
    return self.playerModel:GetRoleNurturanceRed(EnumDefine.NurturanceRedStatus.Title,titleID)
end

function M:OnGetTitleList(title_list_data)
    self.title_list_data = title_list_data
    self.titleTypeData = {}
    self.titleTypeRedMap = {}
    local selecTitleIdx = nil
    for index, title_data in ipairs(title_list_data) do
        if self.cur_user_base_data ~= nil and title_data.titleID == self.cur_user_base_data.titleID then
            selecTitleIdx = index
        end
        if title_data.type then
            self.titleTypeRedMap[title_data.titleID] = title_data.type
            if self.titleTypeData[title_data.type] == nil then
                self.titleTypeData[title_data.type] = {}
            end
            if not (title_data.titleState == EnumDefine.TitleState.lock and title_data.ownerDisplay) then
                table.insert(self.titleTypeData[title_data.type],title_data)
            end
        end
    end

    ---后端反馈不需要前端排序，先注掉
    --[[for type,titleData in pairs(self.titleTypeData)do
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
    if selecTitleIdx and title_list_data[selecTitleIdx].titleID ~= 0 then
        self.select_title_data = title_list_data[selecTitleIdx]
    else
        self.select_title_data = self.titleTypeData[1][1]
    end

    self:UpdateView()
end

function M:UpdateView()
    for type,titleData in pairs(self.titleTypeData)do
        if self.titleListViews[type] then
            self.titleListViews[type]:UpdateListData(titleData)
        end
    end
    for type,titleItemGo in pairs(self.uiElemsBinder.item_list) do
        local titleItemBinder = CommonHelper.GetUIElemBinder(titleItemGo)
        local haveNum = 0
        local maxNum = 0
        for i,data in pairs(self.titleTypeData[type] or {})do
            if data.titleState ~=  EnumDefine.TitleState.lock then
                haveNum = haveNum + 1
            end
            maxNum = maxNum + 1
        end
        titleItemBinder.titleTxt.text = i18NStr.title_display_owned .. haveNum.. "/" .. maxNum
    end
    self:UpdateCurSelectShow()
    self:RefershRed()
end

function M:OnUpdateTitle(data, req_data)
    if req_data.titleID == 0 then
        CommonHelper.ShowTips(i18NStr.title_tips_success_remove)
    else
        CommonHelper.ShowTips(i18NStr.title_tips_success_equip)
    end

    for type,titleData in pairs(self.titleTypeData)do
        if self.titleListViews[type] then
            for _,titleInfo in pairs(titleData) do
                if titleInfo.titleID == req_data.titleID then
                    titleInfo.titleState = EnumDefine.TitleState.using
                else
                    if titleInfo.titleState == EnumDefine.TitleState.using then
                        titleInfo.titleState = EnumDefine.TitleState.Acquired
                    end
                end
            end
            self.titleListViews[type]:UpdateListData(titleData)
        end
    end
    self:UpdateCurSelectShow()
end

function M:UpdateCurSelectShow()
    local data = self.select_title_data
    local title_cfg_item = Configuration.title_config[data.titleID]
    if title_cfg_item ~= nil then
        self.uiElemsBinder.titleDes.text = title_cfg_item.source
    else
        logError("title_cfg_item is nil id = %s", data.titleID)
    end

    if data.titleState == EnumDefine.TitleState.lock then
        self.uiElemsBinder.getTime.text = "<color=#84A6C3>" .. i18NStr.title_display_owned_not .. "</color>"
    else
        local serverTime = CommonHelper.GetCurrSrvTime();
        if data.expiredAt ~= nil and data.expiredAt > 0 and serverTime < data.expiredAt then
            local d,h,m = DateUtil.TimeToDMS(data.expiredAt);
            local time = string.format(i18NStr.VIP_TOOL_TIME_REMAIN,d,h,m);
            self.uiElemsBinder.getTime.text = i18NStr.title_display_time_obtain.."" ..time
        else
            self.uiElemsBinder.getTime.text = i18NStr.title_display_time_obtain..""
        end

        local timeStr = ""
        local date = DateUtil.FormatUnixTime2Date(data.createAt);
        local time = string.format("%s.%s.%s",date.year,date.month,date.day);
        timeStr = i18NStr.title_display_time_obtain..time
        if data.expiredAt ~= nil and data.expiredAt > 0 and serverTime < data.expiredAt then
            local d,h,m = DateUtil.TimeToDMS(data.expiredAt);
            local time1 = string.format(i18NStr.VIP_TOOL_TIME_REMAIN,d,h,m);
            timeStr = timeStr .. time1
        end
        self.uiElemsBinder.getTime.text = timeStr
    end

    if data.titleState == EnumDefine.TitleState.using then
        self.uiElemsBinder.equipBtn.gameObject:SetActive(false)
        self.uiElemsBinder.unEquipBtn.gameObject:SetActive(true)
    elseif data.titleState ==  EnumDefine.TitleState.lock then
        self.uiElemsBinder.equipBtn.gameObject:SetActive(false)
        self.uiElemsBinder.unEquipBtn.gameObject:SetActive(false)
    else
        self.uiElemsBinder.equipBtn.gameObject:SetActive(true)
        self.uiElemsBinder.unEquipBtn.gameObject:SetActive(false)
    end
end

function M:OnInitTitleItem(item_info)
    UITools.AddSelfClickHandle(self, item_info.itemGo, self.OnClickTitle, item_info)
end

function M:OnClickTitle(go, item_info)
    local elemsBinder = item_info.elemsBinder
    elemsBinder.reddot:SetActive(false)
    self.playerModel:ClickNurturanceRed(EnumDefine.NurturanceRedStatus.Title,item_info.data.titleID)
    self.select_title_data = item_info.data
    self:UpdateView()
    Event.Brocast(InternalEvt.nurturanceRedUpdate)
end

function M:OnUpdateTitleItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    local isTitleHaveRed = self:IsTitleHaveRed(data.titleID)
    elemsBinder.reddot:SetActive(isTitleHaveRed)
    elemsBinder.selectImg:SetActive(false)
    if self.select_title_data ~= nil then
        if data.titleID == self.select_title_data.titleID then
            elemsBinder.selectImg:SetActive(true)
        end
    end

    if data.titleState == EnumDefine.TitleState.using then
        elemsBinder.selectingImg:SetActive(true)
    else
        elemsBinder.selectingImg:SetActive(false)
    end

    elemsBinder.lockImg:SetActive(data.titleState == EnumDefine.TitleState.lock)
    CommonHelper.LoadTitle(elemsBinder.titleImg, data.titleID, self.uiResLoaderCmptCache)
    --elemsBinder.titleImg.color = data.titleState == EnumDefine.TitleState.lock and greyColor or lightColor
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
    if self.select_title_data.titleState ==  EnumDefine.TitleState.using then
        return
    end
    if self.select_title_data.titleState ==  EnumDefine.TitleState.lock then
        CommonHelper.ShowTips(i18NStr.CHANGE_TITLE_NOT_GET)
        return
    end
    if self.select_title_data.expiredAt == nil or self.select_title_data.expiredAt <= 0 or CommonHelper.GetRemainTime(self.select_title_data.expiredAt)>0 then
        GameModules.ModelMgr:GetModel(EModelType.Player):updateTitle(self.select_title_data.titleID)
    else
        CommonHelper.ShowTips(i18NStr["title_name_"..self.select_title_data.titleID]..i18NStr.VIP_EXPIRED)
        GameModules.ModelMgr:GetModel(EModelType.Player):getTitleList()
    end
end

function M:OnClickUnEquipBtn()
    GameModules.ModelMgr:GetModel(EModelType.Player):updateTitle(0)
    --self:xxxx()
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.lan_Text[1].text = i18NStr.title_title_name
    uiElemsBinder.lan_Text[2].text = i18NStr.title_option_remove
    uiElemsBinder.lan_Text[3].text = i18NStr.title_option_equip
end

return M
