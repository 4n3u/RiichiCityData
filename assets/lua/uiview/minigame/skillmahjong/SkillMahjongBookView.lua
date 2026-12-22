--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2025/12/05 14:31:59
    Comment: 
]]
local UIViewBase      = require "Modules/UIView/UIViewBase"
local MultiToggleComp = require "UIView.Common.MultiToggleComp"
local SimpleListView = require "UIView.Common.SimpleListView"
local M               = class(UIViewBase)

local tab_clolors = {
    [1] = Color.New(85 / 255,179 / 255,189 / 255,1),
    [2] = Color.New(1,1,1,1)
}

local tab_clolors2 = {
   
    [1] = Color.New(62 / 255,62 / 255,62 / 255,1),
    [2] = Color.New(206 / 255,205 / 255,198 / 255,1)
}

function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder       = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.skillMahjongModel    = GameModules.ModelMgr:GetModel(EModelType.SkillMahjongModel)   
    self.tabs                 = MultiToggleComp.new(uiElemsBinder.tabs, 1, tab_clolors, self.OnTabChange, self)   
    self.classfly_tabs        = MultiToggleComp.new(uiElemsBinder.tabs2, 1, tab_clolors2, self.OnClassFlyTabChange, self)
    self.list_view            = SimpleListView.new(uiElemsBinder.content, uiElemsBinder.gridItem, self.OnInitGridItem, self.OnUpdateGridItem, self)
    self.root_idx             = 1
    self.fillter_type         = 1
    self.select_skill_id      = 0
    self.select_type          = 0
end

function M:OnShow()
    self.skillMahjongModel:balatroGameHandBook()
    self:OnTabChange(1)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    --网络事件
    Event.AddSelfListener(self,NetEvt.balatroGameHandBook,self.OnBalatroGameHandBook) 
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClickClose()
    self:Close()
end

function M:OnTabChange(idx,pre_idx)
    self.root_idx = idx
    self:FilterGridList()
    if idx == 1 then
        self.select_type = 0
    end
    if idx == 2 then
        self.select_type = 1
    end
end

function M:OnClassFlyTabChange(idx,pre_idx)
    self.fillter_type = idx
    self:FilterGridList()
end

function M:OnInitGridItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.go, self.OnClickGridItem, item_info)
end

function M:OnUpdateGridItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    local cfg = Configuration.skill_mahjong_config[data.itemId]
    if data.own then
        elemsBinder.notEmpty:SetActive(true)
        elemsBinder.empty:SetActive(false)
        if cfg then
            elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadSkillMahjongIcon(data.itemId)
            elemsBinder.frame.sprite = self.uiResLoaderCmptCache:LoadSkillMahjongSmallFrame(cfg.rarity)
            elemsBinder.name.text = i18NStr["act_4anniv_game_skill_name"..data.itemId]
        end
    else
        elemsBinder.notEmpty:SetActive(false)
        elemsBinder.empty:SetActive(true)
    end
end

function M:OnClickGridItem(go,item_info)
    local data = item_info.data
    if data == nil then
        return
    end

    if data.itemId <= 0 then
        return
    end
    self.select_skill_id = data.itemId
    self.list_view:ReloadDatas()
    UIHelper.ShowView(UIViewDef.SkillMahjongItemInfo,self.select_type,0,data.itemId,0,nil,data.dValue,data.coins)    
end

function M:OnBalatroGameHandBook(data,req_data)
    local uiElemsBinder = self.uiElemsBinder
    local book_data = self.skillMahjongModel:GetBookData()
    if book_data == nil then
        return
    end
    uiElemsBinder.proccess[1].text = string.format("%s/%s",#book_data.unlockSkills,book_data.allSkillNum)
    uiElemsBinder.proccess[2].text = string.format("%s/%s",#book_data.unlockPropItems,book_data.allPropItemNum)
    self:FilterGridList()
end

function M:FilterGridList()
    local book_data = self.skillMahjongModel:GetBookData()
    if book_data == nil then
        return
    end

    local res_list = {}
    local total_count = self.skillMahjongModel:GetSkillTotalCount(self.fillter_type)
    local target_list_data = book_data.unlockSkills
    if self.root_idx == 2 then
        target_list_data = book_data.unlockPropItems
        total_count = self.skillMahjongModel:GetPropTotalCount(self.fillter_type)
    end
    
    local res_list = {}
    for k,data in pairs(target_list_data or {}) do
        local cfg = Configuration.skill_mahjong_config[data.itemId]
        if cfg then
            if cfg.rarity == self.fillter_type then
                local item = {itemId = data.itemId,own = true,dValue = data.dValue,coins = data.coins,sellCoins = data.sellCoins}
                table.insert(res_list,item)
            end
        end    
    end
    for i = #res_list + 1,total_count do
        local item = {itemId = 0,own = false}
        table.insert(res_list,item)
    end
    self.select_skill_id = 0
    self.list_view:UpdateListData(res_list)
end


function M:OnClose()

end

--界面销毁
function M:OnDestroy()

end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)  
    uiElemsBinder.title.text = i18NStr.act_4anniv_game_btn_013
    self.classfly_tabs:UpdateName({i18NStr.act_4anniv_game_rarity_001,i18NStr.act_4anniv_game_rarity_002,i18NStr.act_4anniv_game_rarity_003,i18NStr.act_4anniv_game_rarity_004})
end

return M