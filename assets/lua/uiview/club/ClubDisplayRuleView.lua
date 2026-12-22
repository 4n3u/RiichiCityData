--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2024/08/06 18:20:11
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local SimpleListView = require "UIView.Common.SimpleListView"
local M = class(UIViewBase)

function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder       = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.tab_list_view        = SimpleListView.new(uiElemsBinder.tabList, uiElemsBinder.tab, self.OnInitTabItem, self.OnUpdateTabItem, self)
    self.paramObj             = nil
    self.select_tab_idx       = 1
    self.select_color         = Color.New(88 / 255,140 / 255,191 / 255,1)
    self.default_color        = Color.New(1,1,1,1)
    self.select_callback      = nil
    self.title_tmp_go         = uiElemsBinder.titleTmp
    self.content_tmp_go       = uiElemsBinder.contentTmp
    self.container            = uiElemsBinder.content
    self.header_tmp_go        = uiElemsBinder.headerTmp
    self.award_tmp_go         = uiElemsBinder.awardTmp
    self.rank_tmp_go          = uiElemsBinder.rankTmp
    self.table_tmp_go         = uiElemsBinder.infoTableTmp
    self.title_list           = {}
    self.content_list         = {}
    self.header_list          = {}
    self.rank_list            = {}
    self.award_lists          = {}
    self.rb_list              = {}
end

function M:OnShow(paramObj,select_callback)
    self.paramObj = paramObj
    self.select_callback = select_callback
    self:RefreshDisplay()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
end

--取消订阅时间
function M:OnUnInitEvent()

end

function M:OnClose()

end

--界面销毁
function M:OnDestroy()
end


function M:OnInitTabItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.go, self.OnClickTab, item_info)
end

function M:OnUpdateTabItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    elemsBinder.name_txt.text = data
    if self.select_tab_idx == data_idx then
        elemsBinder.name_txt.color = self.select_color
        elemsBinder.select:SetActive(true)
    else
        elemsBinder.name_txt.color = self.default_color
        elemsBinder.select:SetActive(false)
    end
end

function M:OnClickTab(go,item_info)
    local uiElemsBinder = self.uiElemsBinder
    local data_idx = item_info.data_idx
    self.select_tab_idx = data_idx
    self.tab_list_view:ReloadDatas()
    if self.select_callback then
        self.select_callback(data_idx)
    end
    self:RefreshContent()
    uiElemsBinder.contentView.verticalNormalizedPosition = 1
end

function M:RefreshDisplay()
    local data = self.paramObj
    local uiElemsBinder = self.uiElemsBinder
    if data.title then
        uiElemsBinder.titleTxt.text = data.title
    end
    if data.select_idx then
        self.select_tab_idx = data.select_idx
    end

    if data.select_color then
        self.select_color = data.select_color
    end

    if data.default_color then
        self.default_color = data.default_color
    end

    if data.tabs then
        self.tab_list_view:UpdateListData(data.tabs)
    end
    self.tab_list_view:ScrollTo(self.select_tab_idx)
    self:RefreshContent()
end

function M:RefreshContent()

    for k,v in pairs(self.title_list or {}) do
        v.transform.parent = self.uiElemsBinder.free
        v:SetActive(false)
    end

    for k,v in pairs(self.content_list or {}) do
        v.transform.parent = self.uiElemsBinder.free
        v:SetActive(false)
    end

    for k,v in pairs(self.award_lists or {}) do
        v.transform.parent = self.uiElemsBinder.free
        v:SetActive(false)
    end

    for k,v in pairs(self.header_list or {}) do
        v.transform.parent = self.uiElemsBinder.free
        v:SetActive(false)
    end

    for k,v in pairs(self.rank_list or {}) do
        v.transform.parent = self.uiElemsBinder.free
        v:SetActive(false)
    end

    for k,v in pairs(self.rb_list or {}) do
        v.transform.parent = self.uiElemsBinder.free
        v:SetActive(false)
    end


    local idx = self.select_tab_idx
    local contents = self.paramObj.contents
    if contents == nil then
        return
    end
    local data = contents[idx]
    if data == nil then
        return
    end
    --显示
    local title_idx = 0
    local content_idx = 0
    local header_idx = 0
    local award_idx = 0
    local rank_idx = 0
    local tb_idx = 0
    local last_content_container = nil
    for k,item in ipairs(data or {}) do
        if item.title then
           title_idx = title_idx + 1
           local go = self:GetOrCreateTitle(title_idx)
           local ele = CommonHelper.GetUIElemBinder(go)
           ele.content.text = item.title
           go.transform.parent = self.container
           go:SetActive(true)
        end

        if item.content then
            content_idx = content_idx + 1
            local go = self:GetOrCreateContent(content_idx)
            local ele = CommonHelper.GetUIElemBinder(go)
            ele.content.text = DateUtil.TransLocalTimeByStr(item.content)
            go.transform.parent = self.container
            go:SetActive(true)
            last_content_container = go.transform
        end

        if item.header then
            header_idx = header_idx + 1
            local go = self:GetOrCreateHeader(header_idx)
            local ele = CommonHelper.GetUIElemBinder(go)
            ele.content.text = item.header
            go.transform.parent = self.container
            go:SetActive(true)
        end

        if item.award then
            award_idx = award_idx + 1
            local go = self:GetOrCreateAward(award_idx)
            local ele = CommonHelper.GetUIElemBinder(go)
            ele.content.text = item.award.content
            
            if item.award.content_container then
                go.transform.parent = last_content_container
            else
                go.transform.parent = self.container
            end
            --设置奖励
            go:SetActive(true)
            self:SetItems(ele.items,item.award.items)
            self:SetTItles(ele.titles,item.award.titles)
            self:SetBadge(ele.badges,item.award.badges or {})
            self:SetMedals(ele.medals,item.award.medals or {})
        end

        if item.rank then
            rank_idx = rank_idx + 1
            local go = self:GetOrCreateRank(rank_idx)
            local ele = CommonHelper.GetUIElemBinder(go)
            go.transform.parent = self.container
            ele.rank.gameObject:SetActive(item.rank.idx == 1)
            ele.rank2.gameObject:SetActive(item.rank.idx == 2)
            --设置奖励
            go:SetActive(true)
            self:SetItems(ele.items,item.rank.items)
        end
        
        if item.tb then
            local go = self:GetOrCreateTb(tb_idx)
            tb_idx = tb_idx + 1
            if item.tb.content_container then
                go.transform.parent = last_content_container
            end
        end
    end
end

function M:GetOrCreateTitle(idx)

    local uiElemsBinder = self.uiElemsBinder
    local aim_go = self.title_list[idx]
    if aim_go == nil then
        local uiElemsBinder = self.uiElemsBinder
        aim_go = FunctionUtil.newObject(self.title_tmp_go, self.container)
        table.insert(self.title_list,aim_go)
    end
    return aim_go
end


function M:GetOrCreateContent(idx)
    local uiElemBinder = self.uiElemsBinder
    local aim_go = self.content_list[idx]
    if aim_go == nil then
        local uiElemsBinder = self.uiElemsBinder
        aim_go = FunctionUtil.newObject(self.content_tmp_go, self.container)
        table.insert(self.content_list,aim_go)
    end
    return aim_go
end

function M:GetOrCreateHeader(idx)
    local uiElemBinder = self.uiElemsBinder
    local aim_go = self.header_list[idx]
    if aim_go == nil then
        local uiElemsBinder = self.uiElemsBinder
        aim_go = FunctionUtil.newObject(self.header_tmp_go, self.container)
        table.insert(self.header_list,aim_go)
    end
    return aim_go
end

function M:GetOrCreateAward(idx)
    local uiElemBinder = self.uiElemsBinder
    local aim_go = self.award_lists[idx]
    if aim_go == nil then
        local uiElemsBinder = self.uiElemsBinder
        aim_go = FunctionUtil.newObject(self.award_tmp_go, self.container)
        table.insert(self.award_lists,aim_go)
    end
    return aim_go    
end

function M:GetOrCreateRank(idx)
    local uiElemBinder = self.uiElemsBinder
    local aim_go = self.rank_list[idx]
    if aim_go == nil then
        local uiElemsBinder = self.uiElemsBinder
        aim_go = FunctionUtil.newObject(self.rank_tmp_go, self.container)
        table.insert(self.rank_list,aim_go)
    end
    return aim_go    
end
function M:GetOrCreateTb(idx)
    local uiElemBinder = self.uiElemsBinder
    local aim_go = self.rb_list[idx]
    if aim_go == nil then
        local uiElemsBinder = self.uiElemsBinder
        aim_go = FunctionUtil.newObject(self.table_tmp_go, self.container)
        table.insert(self.rb_list,aim_go)
    end
    return aim_go    
end

function M:SetItems(goList,items)
    for k,go in ipairs(goList or {}) do
      local item = items[k]
      if item then
        go:SetActive(true)
        local ele = CommonHelper.GetUIElemBinder(go)
        local item_cfg = Configuration.item_config[item.itemId]
        if item_cfg then
            if item_cfg.type == EnumDefine.ItemType.AvatarFrame then
                CommonHelper.SetAvatarFrame(item.itemId, ele.avatar)
                ele.icon.gameObject:SetActive(false)
                ele.avatar.gameObject:SetActive(true)
                ele.numTxt.text = ""
            else
                ele.icon.gameObject:SetActive(true)
                ele.avatar.gameObject:SetActive(false)
                ele.icon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
                ele.numTxt.text = item.num
            end
            ele.frame.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.CommonWidget, item_cfg.frame)
            UITools.AddSelfClickHandleSafe(self, ele.go, self.OnClickGoods,item.itemId)
        end
      else
        go:SetActive(false)
      end
    end
end

function M:SetBadge(goList,badges)
    for k,go in ipairs(goList or {}) do
        local item = badges[k]
        if item then
          go:SetActive(true)
          local ele = CommonHelper.GetUIElemBinder(go)
          ele.icon.sprite = self.uiResLoaderCmptCache:LoadClubIcon(item.id)
          ele.limitBg:SetActive(false)
          ele.numTxt.text = ""
          UITools.AddSelfClickHandleSafe(self, ele.go, self.OnClickBadgeInfo,item.id)
        else
          go:SetActive(false)
        end
    end
end

function M:SetMedals(goList,medals)
    for k,go in ipairs(goList or {}) do
        local item = medals[k]
        if item then
          go:SetActive(true)
          local ele = CommonHelper.GetUIElemBinder(go)
          ele.icon.sprite = self.uiResLoaderCmptCache:LoadClubMedal(item.id)
          UITools.AddSelfClickHandleSafe(self, ele.go, self.OnClickMedalInfo,item.id)
          ele.limitBg:SetActive(true)
          ele.limitTxt.text =  i18NStr.Club_Season1_Limit_Item 
          ele.numTxt.text = ""
        else
          go:SetActive(false)
        end
      end

end

function M:SetTItles(goList,titles)
    for k,go in ipairs(goList or {}) do
        local item = titles[k]
        if item then
            go:SetActive(true)
            local ele = CommonHelper.GetUIElemBinder(go)
            ele.title.sprite = self.uiResLoaderCmptCache:LoadTitle(item.id)
            ele.title:SetNativeSize()
            UITools.AddSelfClickHandleSafe(self, ele.go, self.OnClickTitle,item.id)
        else
            go:SetActive(false)
        end
    end
end

function M:OnClickGoods(go,itemId)
    UIHelper.ShowView(UIViewDef.ItemTips, {itemID = itemId, num = 1}, go.transform.position)
end

function M:OnClickMedalInfo(go,id)
    local spr = self.uiResLoaderCmptCache:LoadClubMedal(id)
    UIHelper.ShowView(UIViewDef.ClubTips, go.transform.position,spr,i18NStr["Club_Medal_Name_"..id],i18NStr["Club_Medal_Des_"..id])
end

function M:OnClickBadgeInfo(go,id)
    local spr = self.uiResLoaderCmptCache:LoadClubIcon(id)
    UIHelper.ShowView(UIViewDef.ClubTips,go.transform.position,spr,i18NStr["Club_Badge_Name_"..id],i18NStr["Club_Badge_Des_"..id])
end

function M:OnClickTitle(go,id)
    UIHelper.ShowView(UIViewDef.TitleTipsPanel, id, go.transform.position)
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
    CommonHelper.GameFlowLog("activity_sg_cpm_info_close")
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    local names = {i18NStr.Club_Level,i18NStr.Club_Sheet_Tab1 ,i18NStr.Club_Position_2,i18NStr.Club_Position_3,i18NStr.Club_Sheet_Tab2}
    for k,v in pairs(uiElemsBinder.titles or {}) do
        v.text = names[k]
    end

end

return M