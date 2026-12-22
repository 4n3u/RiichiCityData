--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/9/24 10:37:41
    Comment: 官方赛列表
]]
local TimerTable = require "Common/TimerTable"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local SimpleListView = require "UIView.Common.SimpleListView"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    --self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    local uiElemsBinder = self.uiElemsBinder
    self.office_list_view = SimpleListView.new(uiElemsBinder.content, uiElemsBinder.item, self.OnInitOfficeItem, self.OnUpdateOfficeItem, self)
end

function M:OnShow()
    self.timerTable = TimerTable.new()
    local matchModel = GameModules.ModelMgr:GetModel(EModelType.Match)
    self.matchModel = matchModel
    local lang = LocalizationUtil.GetLanguageCode() 
    matchModel:readOfficialMatch(lang)
    self:UpdateOfficeData()
    self.sign_office_id = nil
    self.timerTable:Append(self.OnUpdateTimer, 20, -1, self, true)
end

function M:OnRefresh()
    local lang = LocalizationUtil.GetLanguageCode() 
    self.matchModel:readOfficialMatch(lang)
end

--订阅事件
function M:OnInitEvent()
    Event.AddSelfListener(self, NetEvt.readOfficialMatch, self.OnReadOfficeMatch)
    Event.AddSelfListener(self, NetEvt.signOfficialMatch, self.OnSignOfficeMatch)

    Event.AddSelfListener(self, InternalEvt.auto_sign_office_match, self.OnAutoSignOfficeMatch)

    Event.AddSelfListener(self, NetEvt.enterSelfBuild, self.OnEnterSelfBuild)

end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    if self.sign_office_id ~= nil then
        self.matchModel:signOfficialMatch(self.sign_office_id, true)
        self.sign_office_id = nil
    end
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
end

--界面销毁
function M:OnDestroy()
end

function M:OnClickSignIn(go, item_info)
    self.matchModel:signOfficialMatch(item_info.data.officialID, false)
end

function M:OnClickApplied(go, item_info)
    self.matchModel:signOfficialMatch(item_info.data.officialID, true)
end

function M:OnClickItemInfo(go, item_info)
    UIHelper.ShowView(UIViewDef.LeftDirectTips, i18NStr["TOURNAMENT_OFFICE_TIPS_" .. item_info.data_idx], go.transform.position)
end

function M:OnInitOfficeItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.signInBtn, self.OnClickSignIn, item_info)
    UITools.AddSelfClickHandle(self, elemsBinder.appliedBtn, self.OnClickApplied, item_info)
    UITools.AddSelfClickHandle(self, elemsBinder.infoBtn, self.OnClickItemInfo, item_info)
end

function M:OnUpdateOfficeItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    item_info.data = data
    elemsBinder.signInBtn:SetActive(not data.isSign)
    elemsBinder.appliedBtn:SetActive(data.isSign)
    elemsBinder.title_txt.text = data.name
    elemsBinder.fixed_num.text = data.matchJoinNum
    elemsBinder.cur_num.text = data.signNum
    elemsBinder.player_count_txt.text = data.totalJoinNum
    --rule
    local rule = data.rule
    local tips_str = string.format("%s %s", i18NStr.MATCHING_VIEW_PLYAER_4, GameHelper.RoundTypeToName(rule.round))
    tips_str = tips_str .. string.format(" %s", i18NStr["TOURNAMENT_CREATE_CHI_" .. rule.numRedCard])
    elemsBinder.rule_txt.text = tips_str
    local itemElemsBinder = elemsBinder
    itemElemsBinder.prefab_names[1].text = i18NStr.TOURNAMENT_VIEW_OFFICE_FIXED_NAME
    itemElemsBinder.prefab_names[2].text = i18NStr.COMMON_NAME_PERSON
    itemElemsBinder.prefab_names[3].text = i18NStr.TOURNAMENT_VIEW_OFFICE_CUR_NAME
    itemElemsBinder.prefab_names[4].text = i18NStr.COMMON_NAME_PERSON
    itemElemsBinder.prefab_names[5].text = i18NStr.TOURNAMENT_VIEW_OFFICE_SIGNIN
    itemElemsBinder.prefab_names[6].text = i18NStr.TOURNAMENT_VIEW_OFFICE_APPLIED
end

function M:OnReadOfficeMatch()
    self:UpdateOfficeData()
end

function M:OnSignOfficeMatch(rsp_data, req_data)
    local office_list_data = self.matchModel:GetOfficeListData()
    if office_list_data ~= nil then
        for _, data in ipairs(office_list_data) do
            if data.officialID == req_data.officialID then
                data.isSign = not req_data.isCancel
                
                if req_data.isCancel then
                    self.sign_office_id = nil
                    data.signNum = rsp_data.signNum
                    data.totalJoinNum = rsp_data.totalJoinNum
                    --data.totalJoinNum = data.totalJoinNum - 1
                else
                    self.sign_office_id = data.officialID
                    data.signNum = rsp_data.signNum
                    data.totalJoinNum = rsp_data.totalJoinNum
                    --data.signNum = num
                    --data.totalJoinNum = data.totalJoinNum + 1
                end
                
                local item_info = self.office_list_view:GetItemInfoByIdx(_)
                if item_info ~= nil then
                    self:OnUpdateOfficeItem(item_info, data, _)
                    item_info.itemGo:SetActive(false)
                    item_info.itemGo:SetActive(true)
                end
                break
            end
        end
    else
        if not req_data.isCancel then
            self.sign_office_id = req_data.officialID
        else
            self.sign_office_id = nil
        end
    end
end

function M:UpdateOfficeData()
    local office_list_data = self.matchModel:GetOfficeListData()
    if office_list_data ~= nil then
        --部分情况下， 报名后立即刷新列表 会出现不同步情况
        if self.sign_office_id ~= nil then
            for _, data in ipairs(office_list_data) do
                if self.sign_office_id == data.officialID then
                    data.isSign = true
                    break
                end
            end
        end
        self.office_list_view:UpdateListData(office_list_data)
        self.uiElemsBinder.empty_node:SetActive(#office_list_data <= 0)
    end
end

function M:OnAutoSignOfficeMatch(officialID)
    self.matchModel:signOfficialMatch(officialID, false)
end

function M:OnUpdateTimer()
    local lang = LocalizationUtil.GetLanguageCode() 
    self.matchModel:readOfficialMatch(lang)
end

function M:OnEnterSelfBuild()
    
    UIHelper.HideView(UIViewDef.Tournament)
    UIHelper.ShowView(UIViewDef.TournamentBuild)
end

function M:UpdateLanguage()
    --self.super.UpdateLanguage(self)
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.empty_txt.text = i18NStr.TOURNAMENT_VIEW_OFFICE_LIST_EMPTY

    --local itemElemsBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.item)
    
    if self.IsShow then
        if self.office_list_view ~= nil then
            self.office_list_view:ReloadDatas()
            local lang = LocalizationUtil.GetLanguageCode() 
            self.matchModel:readOfficialMatch(lang)
        end
    end
end

return M
