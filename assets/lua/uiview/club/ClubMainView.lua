--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2026/8/24 16:25:47
    Comment     : 
]]
local UIViewBase     = require "Modules/UIView/UIViewBase"
local ClubCreatePage = require "UIView/Club/ClubCreatePage"
local ClubJoinPage   = require "UIView/Club/ClubJoinPage"
local ClubInvitePage = require "UIView/Club/ClubInvitePage"
local ClubRankPage   = require "UIView/Club/ClubRankPage"
local ClubMbRankPage = require "UIView/Club/ClubMbRankPage"
local ClubTaskPage   = require "UIView/Club/ClubTaskPage"
local ClubMemberPage = require "UIView/Club/ClubMemberPage"
local ClubShopPage   = require "UIView/Club/ClubShopPage"
local ClubMsgPage    = require "UIView/Club/ClubMsgPage"
local ClubSeasonPage = require "UIView/Club/ClubSeasonPage"
local ClubSRankPage  = require "UIView/Club/ClubSRankPage"
local ClubSPRankPage = require "UIView/Club/ClubSPRankPage"
local ClubSMRankPage = require "UIView/Club/ClubSMRankPage"

local M               = class(UIViewBase)

local tab_clolors = {
    Color.New(38 / 255, 56 / 255, 94 / 255, 1),
    Color.New(1, 1, 1, 1),
}

local tab_clolors_childs = {
    Color.New(1, 1, 1, 1),
    Color.New(1, 1, 1, 1),
}

local colorBlue = Color.New(14 / 255, 84 / 255, 134 / 255, 1)
local colorWhite = Color.New(1, 1, 1, 1)

local PageType = {
    Join   = 1,
    Create = 2,
    Invite = 3,
    Rank   = 4,
}


local PageType2 = {
   Msg       = 1,
   Member    = 2,
   Task      = 3,
   Shop      = 4,
   Rank      = 5,
   Challenge = 6,
}

local ClubNoticeType = {

    ClubKicked = 1,--被请离
    ClubDisband = 2,--社团解散
    ClubJoined = 3,--入团申请被同意
    ClubLevelUp = 4,--社团升级
    ClubRoleChange = 5,--自己的职位发生变化
    ClubTaskFinish = 6,--社团任务完成
}


function M:ctor()
end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.clubModel            = GameModules.ModelMgr:GetModel(EModelType.ClubModel)
    self.redDotModel          = GameModules.ModelMgr:GetModel(EModelType.RedDotModel)
    self.redTreeModel         = GameModules.ModelMgr:GetModel(EModelType.RedTreeModel)
    self.child_eles           = {}
    self.child_eles2           = {}
    self.tab_eles             = {}
    for k,go in pairs(uiElemsBinder.childBtns or {}) do
        local ele = CommonHelper.GetUIElemBinder(go)
        table.insert(self.child_eles,ele)
    end

    for k,go in pairs(uiElemsBinder.childBtns2 or {}) do
        local ele = CommonHelper.GetUIElemBinder(go)
        table.insert(self.child_eles2,ele)
    end
    
    for k,go in pairs(uiElemsBinder.tabs or {}) do
        local ele = CommonHelper.GetUIElemBinder(go)
        table.insert(self.tab_eles,ele)
    end

    self.cur_select_tab       = 0
    self.container            = uiElemsBinder.center
    self.page_list            = {}
    self.pre_page             = nil
    self.is_join_club         = false
    self.select_child_idx     = 1
    self.select_child_idx2    = 1
    self.pre_select_idx       = nil
end

function M:OnShow()
    self:OnCheckClubLevelUp()
    self:RefreshMenus()
    self:OnTabChange(nil,1)
    self:InitRedPoint()
end

--订阅事件Club
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.helpBtn, self.OnClickHelp)

    uiElemsBinder.maskEv.onPointEvent = function()
        Event.Brocast(InternalEvt.club_mask_event_trigger)
    end

    for k,go in pairs(uiElemsBinder.childBtns or {}) do
        UITools.AddSelfClickHandle(self,go, self.OnClickChildPage,k)
    end

    for k,go in pairs(uiElemsBinder.childBtns2 or {}) do
        UITools.AddSelfClickHandle(self,go, self.OnClickChildPage2,k)
    end

    

    for k,ele in pairs(self.tab_eles or {}) do
        UITools.AddSelfClickHandle(self, ele.go, self.OnTabChange,k)
    end

    Event.AddSelfListener(self, NetEvt.clubEntryInfo,self.OnClubEntryInfo)
    Event.AddSelfListener(self, NetEvt.clubMyInfo,self.OnClubMyInfo)
    Event.AddSelfListener(self, InternalEvt.club_page_exit,self.OnClubPageExit)
    Event.AddSelfListener(self, InternalEvt.club_page_dismiss,self.OnClubPageDismiss)
    Event.AddSelfListener(self, NetEvt.cmd_user_red_dot, self.OnCheckClubLevelUp)
    Event.AddSelfListener(self, NetEvt.cmd_club_notify, self.OnCmdClubNotify)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:RefreshMenus()
    
    local uiElemsBinder = self.uiElemsBinder
    local join_info = self.clubModel:GetClubJoinInfo()
    if join_info.clubId ~= 0 then
        self.is_join_club = true
    end
    local menu_names = {i18NStr.Club_Join,i18NStr.Club_Create,i18NStr.Club_Invite,i18NStr.RANK_DESC}
    if self.is_join_club then
        menu_names = {i18NStr.Club_Info,i18NStr.Club_Member,i18NStr.Club_Task,i18NStr.Club_Shop,i18NStr.RANK_DESC,i18NStr.Club_Card_Season_Display}
    end
    for k, ele in pairs(self.tab_eles or {}) do
        ele.name_txt.text = menu_names[k]
        ele.name_txt.color = tab_clolors[2]
    end

    uiElemsBinder.tabs[5]:SetActive(self.is_join_club)
    uiElemsBinder.tabs[6]:SetActive(self.is_join_club)
    self:OnTabChange(nil,1)
end

function M:InitRedPoint()
     --注册红点
     local uiElemsBinder = self.uiElemsBinder
     self:RegisterRed(RedEnumDefine.RedName.ClubInviteTab,uiElemsBinder.inviteReddot)
     self:RegisterRed(RedEnumDefine.RedName.ClubTaskTab,uiElemsBinder.taskReddot)
     self:RegisterRed(RedEnumDefine.RedName.ClubMemberTab,uiElemsBinder.memberReddot)
     self:RegisterRed(RedEnumDefine.RedName.ClubShopTab,uiElemsBinder.shopReddot)   
end


function M:OnTabChange(go,idx)
    local uiElemsBinder = self.uiElemsBinder
    self.cur_select_tab = idx
    local page = self.page_list[idx]
    if self.is_join_club then
        if page == nil then
            if idx == PageType2.Msg then
                local prefab = GameModules.ResMgr:LoadPrefab(EResType.UI, "ClubMsgPanel")
                local pageGo = FunctionUtil.newObject(prefab, self.container)
                page = ClubMsgPage.new(pageGo,self.uiResLoaderCmptCache,self)
                self.page_list[idx] = page
            end

            if idx == PageType2.Member then
                local prefab = GameModules.ResMgr:LoadPrefab(EResType.UI, "ClubMemberPanel")
                local pageGo = FunctionUtil.newObject(prefab, self.container)
                page = ClubMemberPage.new(pageGo,self.uiResLoaderCmptCache,self)
                self.page_list[idx] = page
            end
            
            if idx == PageType2.Task then
                local prefab = GameModules.ResMgr:LoadPrefab(EResType.UI, "ClubTaskPanel")
                local pageGo = FunctionUtil.newObject(prefab, self.container)
                page = ClubTaskPage.new(pageGo,self.uiResLoaderCmptCache,self)
                self.page_list[idx] = page
            end

            if idx == PageType2.Shop then
                local prefab = GameModules.ResMgr:LoadPrefab(EResType.UI, "ClubShopPanel")
                local pageGo = FunctionUtil.newObject(prefab, self.container)
                page = ClubShopPage.new(pageGo,self.uiResLoaderCmptCache,self)
                self.page_list[idx] = page
                self.redTreeModel:TryClearRedByName(RedEnumDefine.RedName.ClubShopTab)
            end

            if idx == PageType2.Rank then
                local is_active = uiElemsBinder.body.activeSelf
                uiElemsBinder.body:SetActive(not is_active)
                
                if not is_active then
                    page = self:SelectChild(nil,self.select_child_idx)
                    uiElemsBinder.arrow.color = tab_clolors[1]
                    uiElemsBinder.arrow.transform.localRotation = Quaternion.Euler(0,0,0)
                else
                    uiElemsBinder.arrow.transform.localRotation = Quaternion.Euler(0,0,-90)
                end
            end

            if idx == PageType2.Challenge then
                local is_active = uiElemsBinder.body2.activeSelf
                uiElemsBinder.body2:SetActive(not is_active)
                if not is_active then
                    page = self:SelectChild2(nil,self.select_child_idx2)
                    uiElemsBinder.arrow2.color = tab_clolors[1]
                    uiElemsBinder.arrow2.transform.localRotation = Quaternion.Euler(0,0,0)
                else
                    uiElemsBinder.arrow2.transform.localRotation = Quaternion.Euler(0,0,-90)
                end
            end
        end
    else
        if page == nil then
            if idx == PageType.Create then
                local prefab = GameModules.ResMgr:LoadPrefab(EResType.UI, "ClubCreatePanel")
                local pageGo = FunctionUtil.newObject(prefab, self.container)
                page = ClubCreatePage.new(pageGo,self.uiResLoaderCmptCache,self)
                self.page_list[idx] = page
            end
    
            if idx == PageType.Join then
                local prefab = GameModules.ResMgr:LoadPrefab(EResType.UI, "ClubJoinPanel")
                local pageGo = FunctionUtil.newObject(prefab, self.container)
                page = ClubJoinPage.new(pageGo,self.uiResLoaderCmptCache,self)
                self.page_list[idx] = page
            end
    
            if idx == PageType.Invite then
                local prefab = GameModules.ResMgr:LoadPrefab(EResType.UI, "ClubInvitePanel")
                local pageGo = FunctionUtil.newObject(prefab, self.container)
                page = ClubInvitePage.new(pageGo,self.uiResLoaderCmptCache,self)
                self.page_list[idx] = page
            end
            
            if idx == PageType.Rank then
                local prefab = GameModules.ResMgr:LoadPrefab(EResType.UI, "ClubRankPanel")
                local pageGo = FunctionUtil.newObject(prefab, self.container)
                page = ClubRankPage.new(pageGo,self.uiResLoaderCmptCache,self)
                self.page_list[idx] = page
            end
        end
    end

    if page == nil then
        return
    end

    if self.pre_page then
       self.pre_page:SetActive(false) 
    end

    if self.pre_select_idx then
        self.tab_eles[self.pre_select_idx].name_txt.color = tab_clolors[2]
        self.tab_eles[self.pre_select_idx].select:SetActive(false)
    end

    if (self.pre_select_idx == 5 and idx ~= 5)  then
        --折叠起来
        uiElemsBinder.body:SetActive(false)
        uiElemsBinder.arrow.color = tab_clolors[2]
        uiElemsBinder.arrow.transform.localRotation = Quaternion.Euler(0,0,-90)
    end

    if (self.pre_select_idx == 6 and idx ~= 6)  then
        --折叠起来
        uiElemsBinder.body2:SetActive(false)
        uiElemsBinder.arrow2.color = tab_clolors[2]
        uiElemsBinder.arrow2.transform.localRotation = Quaternion.Euler(0,0,-90)
    end

    self.tab_eles[idx].name_txt.color = tab_clolors[1]
    self.tab_eles[idx].select:SetActive(true)
    page:SetActive(true)
    self.pre_select_idx = idx
    self.pre_page = page
    Event.Brocast(InternalEvt.club_tab_change)
end

function M:SelectChild(go,idx)
    for k,ele in pairs(self.child_eles or {}) do
        if k == idx then
            ele.select:SetActive(true)
            ele.name_txt.color = tab_clolors_childs[2]
        else
            ele.select:SetActive(false)
            ele.name_txt.color = tab_clolors_childs[1]
        end
    end
    self.select_child_idx = idx
    local page_idx = idx  + 100
    local page = self.page_list[page_idx]
    if page == nil then
        if  page_idx == 101 then
            local prefab = GameModules.ResMgr:LoadPrefab(EResType.UI, "ClubRankPanel")
            local pageGo = FunctionUtil.newObject(prefab, self.container)
            page = ClubRankPage.new(pageGo,self.uiResLoaderCmptCache,self)
            self.page_list[page_idx] = page
        else
            local prefab = GameModules.ResMgr:LoadPrefab(EResType.UI, "ClubMbRankPanel")
            local pageGo = FunctionUtil.newObject(prefab, self.container)
            page = ClubMbRankPage.new(pageGo,self.uiResLoaderCmptCache,self)
            self.page_list[page_idx] = page
        end
    end

    if go then
        page:SetActive(true)
        if self.pre_page then
            self.pre_page:SetActive(false)
        end
        self.pre_page = page
        return
    end
    return page 
end

function M:SelectChild2(go,idx)
    for k,ele in pairs(self.child_eles2 or {}) do
        if k == idx then
            ele.select:SetActive(true)
            ele.name_txt.color = tab_clolors_childs[2]
        else
            ele.select:SetActive(false)
            ele.name_txt.color = tab_clolors_childs[1]
        end
    end
    self.select_child_idx2 = idx
    local page_idx = idx  + 200
    local page = self.page_list[page_idx]
    if page == nil then
        if page_idx == 201 then
            --赛季信息
            local prefab = GameModules.ResMgr:LoadPrefab(EResType.UI, "ClubSeasonPanel")
            local pageGo = FunctionUtil.newObject(prefab, self.container)
            page = ClubSeasonPage.new(pageGo,self.uiResLoaderCmptCache,self)
            self.page_list[page_idx] = page
        elseif page_idx == 202 then
            --社团排行
            local prefab = GameModules.ResMgr:LoadPrefab(EResType.UI, "ClubSRankPanel")
            local pageGo = FunctionUtil.newObject(prefab, self.container)
            page = ClubSRankPage.new(pageGo,self.uiResLoaderCmptCache,self)
            self.page_list[page_idx] = page
        elseif page_idx == 203 then
            --个人排行
            local prefab = GameModules.ResMgr:LoadPrefab(EResType.UI, "ClubSPRankPanel")
            local pageGo = FunctionUtil.newObject(prefab, self.container)
            page = ClubSPRankPage.new(pageGo,self.uiResLoaderCmptCache,self)
            self.page_list[page_idx] = page
        elseif page_idx == 204 then
            --成员管理
            local prefab = GameModules.ResMgr:LoadPrefab(EResType.UI, "ClubSMRankPanel")
            local pageGo = FunctionUtil.newObject(prefab, self.container)
            page = ClubSMRankPage.new(pageGo,self.uiResLoaderCmptCache,self)
            self.page_list[page_idx] = page
        end
    end

    if go then
        page:SetActive(true)
        if self.pre_page then
            self.pre_page:SetActive(false)
        end
        self.pre_page = page
        return
    end
    return page 
end

function M:OnClickChildPage(go,idx)
    if self.select_child_idx == idx then
        return
    end
    self:SelectChild(go,idx)
end

function M:OnClickChildPage2(go,idx)
    if self.select_child_idx2 == idx then
        return
    end
    self:SelectChild2(go,idx)
end

function M:OnClose()

end

--界面销毁
function M:OnDestroy()
    for k,page in pairs(self.page_list or {}) do
        page:Destroy()
    end
    self.page_list = {}
    self.pre_page = nil
end

function M:OnClubEntryInfo(data,req_data)
    --刷新界面
    self.is_join_club = false
    self:RefreshMenus()
    --清空所有界面
    for k,page in pairs(self.page_list or {}) do
        page:SetActive(false)
        page:Destroy()
    end
    self.page_list = {}
    self.pre_page = nil
    --重新创建
    self.select_child_idx     = 1
    self.pre_select_idx       = nil
    self:OnTabChange(nil,1)
end

function M:OnCheckClubLevelUp()
    local state = self.redDotModel:GetRedDotState(EnumDefine.RedPointEnum.ClubLevelUp)
    if state then
        --判断有没有推送的信息
        local level_up_data = self.clubModel:GetLevelUpInfo()
        if level_up_data then
            UIHelper.ShowView(UIViewDef.ClubLevelUp,level_up_data)
            self.redDotModel:SetRedDot(EnumDefine.RedPointEnum.ClubLevelUp,false)
            self.redDotModel:clearUserRedDot({EnumDefine.RedPointEnum.ClubLevelUp})
        end
    end
end

function M:OnCmdClubNotify(data)
    UIHelper.HideView(UIViewDef.ClubMgr)
    UIHelper.HideView(UIViewDef.ClubReq)
    UIHelper.HideView(UIViewDef.ClubLog)
    UIHelper.HideView(UIViewDef.ClubIconSelect)
    UIHelper.HideView(UIViewDef.ClubTagSelect)
    UIHelper.HideView(UIViewDef.ClubLevelUp)
    UIHelper.HideView(UIViewDef.ClubWelcome)
    UIHelper.HideView(UIViewDef.ClubPosition)
    if data then
        if data.type == 1 then
            --1请离
            CommonHelper.ShowTips(i18NStr.error_code_1400)
            Event.Brocast(InternalEvt.club_page_dismiss)
        end

        if data.type == 2 then
              --2解散
            CommonHelper.ShowTips(i18NStr.error_code_1417)
            Event.Brocast(InternalEvt.club_page_dismiss)
        end

        if data.type == 5 then
            --职位变更
            self.clubModel:clubMyInfo()
        end

        if data.type == 3 then
            --入团申请被同意
            self.clubModel:clubEntryInfo()
        end

        if data.type == 4 then
            --社团升级
            local level_up_data = self.clubModel:GetLevelUpInfo()
            UIHelper.HideView(UIViewDef.ClubLevelUp)
            UIHelper.ShowView(UIViewDef.ClubLevelUp,level_up_data)
            self.redDotModel:SetRedDot(EnumDefine.RedPointEnum.ClubLevelUp,false)
            self.redDotModel:clearUserRedDot({EnumDefine.RedPointEnum.ClubLevelUp})

        end
    end
end

function M:OnClubMyInfo(_,req_data,origin_data)

    local state = self.redDotModel:GetRedDotState(EnumDefine.RedPointEnum.ClubLevelUp)
    if state and (req_data.skipSeenLevel == true or req_data.skipSeenLevel == nil ) then
        UIHelper.ShowView(UIViewDef.ClubLevelUp,origin_data)
        self.redDotModel:SetRedDot(EnumDefine.RedPointEnum.ClubLevelUp,false)
        self.redDotModel:clearUserRedDot({EnumDefine.RedPointEnum.ClubLevelUp})
    end
end

function M:OnClubPageExit()
    self:OnClickClose()
end

function M:OnClubPageDismiss()
    --解散社团或者退出社团
    self.clubModel:clubEntryInfo()
end

function M:JumpTask()
    self:OnTabChange(nil,PageType2.Task)
end

function M:JumpMsg()
    self:OnTabChange(nil,PageType2.Msg)
end


function M:OnClickClose()
    self:Close()
end

function M:OnClickHelp()
    local datas = {
        title = i18NStr.Club_Rule_Tab_1,
        tabs = {i18NStr.Club_Rule_Tab_1,i18NStr.Club_Rule_Tab_2,i18NStr.Club_Rule_Tab_3,i18NStr.Club_Rule_Tab_4},
        contents = {
            {
                {
                    title = i18NStr.Club_Rule_Label_1_1,
                },
                {
                  content = i18NStr.Club_Rule_Text_1_1
                },
                {
                  title = i18NStr.Club_Rule_Label_1_2
                },
                {
                  content = i18NStr.Club_Rule_Text_1_2
                },
                {
                    tb = { content_container = true }
                },
                {
                  title = i18NStr.Club_Rule_Label_1_3
                },
                {
                  content = i18NStr.Club_Rule_Text_1_3
                },
            
                {
                  title = i18NStr.Club_Rule_Label_1_4
                },
                {
                  content = i18NStr.Club_Rule_Text_1_4
                },
            },
            {
                {
                    title = i18NStr.Club_Rule_Label_2_1,
                },
                {
                    content = i18NStr.Club_Rule_Text_2_1
                },
                {
                    title = i18NStr.Club_Rule_Label_2_2,
                },
                {
                    content = i18NStr.Club_Rule_Text_2_2
                },
                {
                    title = i18NStr.Club_Rule_Label_2_3,
                },
                {
                    content = i18NStr.Club_Rule_Text_2_3
                },
                {
                    title = i18NStr.Club_Rule_Label_2_4,
                },
                {
                    content = i18NStr.Club_Rule_Text_2_4
                },
                {
                    title = i18NStr.Club_Rule_Label_2_5,
                },
                {
                    content = i18NStr.Club_Rule_Text_2_5
                },
                {
                    title = i18NStr.Club_Rule_Label_2_6,
                },
                {
                    content = i18NStr.Club_Rule_Text_2_6
                },
                {
                    title = i18NStr.Club_Rule_Label_2_7,
                },
                {
                    content = i18NStr.Club_Rule_Text_2_7
                },
            },
            {
                {
                    title = i18NStr.Club_Rule_Label_3_1,
                },
                {
                    content = i18NStr.Club_Rule_Text_3_1
                },
                {
                    title = i18NStr.Club_Rule_Label_3_2,
                },
                {
                    content = i18NStr.Club_Rule_Text_3_2
                },
                {
                    title = i18NStr.Club_Rule_Label_3_3,
                },
                {
                    content = i18NStr.Club_Rule_Text_3_3
                },
            },
            {
                {
                    title = i18NStr.Club_Rule_Label_4_1
                },
                {
                    content = i18NStr.Club_Rule_Text_4_1
                },
                {
                    award = {content_container = true,titles = {},content = i18NStr.Club_Rule_Text_4_2,items = {{itemId = 10511,num = 200},{itemId = 34012,num = 1}}} 
                },
                {
                    award = {content_container = true,titles = {},content = i18NStr.Club_Rule_Text_4_3,items = {{itemId = 10511,num = 100},{itemId = 34012,num = 1}}} 
                },
                {
                    award = {content_container = true,titles = {},content = i18NStr.Club_Rule_Text_4_4,items = {{itemId = 10511,num = 100},{itemId = 34011,num = 2}}} 
                },
                {
                    award = {content_container = true,titles = {},content = i18NStr.Club_Rule_Text_4_5,items = {{itemId = 10511,num = 50},{itemId = 34011,num = 1}}} 
                },
                {
                    award = {content_container = true,titles = {},content = i18NStr.Club_Rule_Text_4_6,items = {{itemId = 10511,num = 50},{itemId = 34010,num = 1}}} 
                },
                {
                    title = i18NStr.Club_Rule_Label_5_1
                },
                {
                    content = i18NStr.Club_Rule_Text_4_1
                },
                {
                    award = {content_container = true,titles = {},badges = {{id = 1001}},medals = {{id = 10}},content = i18NStr.Club_Rule_Text_5_1,items = {{itemId = 10007,num = 1},{itemId = 32003,num = 2}}} 
                },
                {
                    award = {content_container = true,titles = {},badges = {{id = 1002}},medals = {{id = 30}},content = i18NStr.Club_Rule_Text_5_2,items = {{itemId = 32003,num = 2},{itemId = 34008,num = 2}}} 
                },
                {
                    award = {content_container = true,titles = {},badges = {{id = 1003}},medals = {{id = 100}},content = i18NStr.Club_Rule_Text_5_3,items = {{itemId = 32003,num = 1},{itemId = 34008,num = 2}}} 
                },
                {
                    award = {content_container = true,titles = {},badges = {{id = 1004}},medals = {{id = 300}},content = i18NStr.Club_Rule_Text_5_4,items = {{itemId = 32003,num = 1},{itemId = 34008,num = 1}}} 
                },
            }
        }
    }
    UIHelper.ShowView(UIViewDef.ClubDisplayRule,datas)
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.title.text = i18NStr.Club_Name
    
    local names = {i18NStr.Club_Rank_Tab_1,i18NStr.Club_Rank_Tab_2}
    for k,ele in pairs(self.child_eles or {}) do
        ele.name_txt.text = names[k]
    end

    local names2 = {i18NStr.Club_Season1_Tab1,i18NStr.Club_Season1_Tab2,i18NStr.Club_Season1_Tab3,i18NStr.Club_Season1_Tab4}
    for k,ele in pairs(self.child_eles2 or {}) do
        ele.name_txt.text = names2[k]
    end
end

return M

