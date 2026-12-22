--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/10/25 11:55:24
    Comment: 称号修改界面
]]
--local TimerTable = require "Common/TimerTable"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local SimpleListView = require "UIView/Common/SimpleListView"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    local uiElemsBinder = self.uiElemsBinder
    self.list_view = SimpleListView.new(uiElemsBinder.content, uiElemsBinder.titleItem, self.OnInitTitleItem, self.OnUpdateTitleItem, self)
end

function M:OnShow(user_base_data)
    --self.timerTable = TimerTable.new()
    self.select_title_idx = nil
    self.cur_user_base_data = user_base_data
    GameModules.ModelMgr:GetModel(EModelType.Player):getTitleList()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.okBtn, self.OnClickOk)
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)

    Event.AddSelfListener(self, NetEvt.getTitleList, self.OnGetTitleList)
    Event.AddSelfListener(self, NetEvt.updateTitle, self.OnUpdateTitle)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    self.select_title_data = nil
end

--界面销毁
function M:OnDestroy()
end

function M:OnClickClose()
    self:Close()
end

function M:OnClickOk()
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
        CommonHelper.ShowTips(i18NStr["title_name_"..self.select_title_data.titleID]..i18NStr.VIP_EXPIRED);
    end
    
end

function M:OnClickTitle(go, item_info)
    local titleState = item_info.data.titleState
    if titleState == EnumDefine.TitleState.lock then
        CommonHelper.ShowTips(i18NStr.CHANGE_TITLE_NOT_GET)
        return        
    end

    self.select_title_data = item_info.data
    if self.select_title_idx ~= nil then
        local pre_item_info = self.list_view:GetItemInfoByIdx(self.select_title_idx)
        pre_item_info.elemsBinder.selectBg:SetActive(false)
    end
    self.select_title_idx = item_info.data_idx
    item_info.elemsBinder.selectBg:SetActive(true)
end

function M:OnInitTitleItem(item_info)
    UITools.AddSelfClickHandle(self, item_info.itemGo, self.OnClickTitle, item_info)
end

function M:OnUpdateTitleItem(item_info, data, data_idx)

    
    local elemsBinder = item_info.elemsBinder
    elemsBinder.selectBg:SetActive(false)
    if self.select_title_idx ~= nil then
        if data_idx == self.select_title_idx then
            elemsBinder.selectBg:SetActive(true)
        end
    end

    if data.titleID == -1 then
        elemsBinder.unknow_root:SetActive(true)
        elemsBinder.normal_root:SetActive(false)
    else
        elemsBinder.unknow_root:SetActive(false)
        elemsBinder.normal_root:SetActive(true)

        if data.titleState == EnumDefine.TitleState.using then
            elemsBinder.check:SetActive(true)
        else
            elemsBinder.check:SetActive(false)
        end
        local title_cfg_item = Configuration.title_config[data.titleID]
        if title_cfg_item ~= nil then
            elemsBinder.titleDes.text = title_cfg_item.source
        else
            logError("title_cfg_item is nil id = %s", data.titleID)
        end
        elemsBinder.lockImg:SetActive(data.titleState == EnumDefine.TitleState.lock)
        CommonHelper.LoadTitle(elemsBinder.titleImg, data.titleID, self.uiResLoaderCmptCache)
        local serverTime = CommonHelper.GetCurrSrvTime();
        if data.expiredAt ~= nil and data.expiredAt > 0 and serverTime < data.expiredAt then
            local d,h,m = DateUtil.TimeToDMS(data.expiredAt);
            local time = string.format(i18NStr.VIP_TOOL_TIME_REMAIN,d,h,m);
            elemsBinder.titleDes.text = title_cfg_item.source..""..time;
        else
            elemsBinder.titleDes.text = title_cfg_item.source;
        end
    end
    
end

function M:OnGetTitleList(title_list_data)
    self.title_list_data = title_list_data
    --增加一类未知的
    table.insert(title_list_data, {titleID = -1})
    --默认选中当前正在使用的称号
    if self.cur_user_base_data ~= nil then
        for _, title_data in ipairs(title_list_data) do
            if title_data.titleID == self.cur_user_base_data.titleID then
                self.select_title_idx = _
                break
            end
        end
    end
    self.list_view:UpdateListData(title_list_data)
end

function M:OnUpdateTitle(data, req_data)
    CommonHelper.ShowTips(i18NStr.CHANGE_TITLE_SUCCESS)
    if self.title_list_data ~= nil then
        for _, title_info in ipairs(self.title_list_data) do
            if title_info.titleID == req_data.titleID then
                title_info.titleState = EnumDefine.TitleState.using
            else
                if title_info.titleState == EnumDefine.TitleState.using then
                    title_info.titleState = EnumDefine.TitleState.Acquired
                end
            end
        end
        self.list_view:UpdateListData(self.title_list_data)
    end
end

function M:UpdateLanguage()
    --self.super.UpdateLanguage(self)
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.ok_txt.text = i18NStr.TITLE_OK_NAME
end

return M
