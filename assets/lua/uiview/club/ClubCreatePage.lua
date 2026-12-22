
local M            = class()
local NavCmp       = require "UIView/Club/NavCmp"
local UIToggleComp = require "UIView.Common.UIToggleComp"

local ColorSelect = Color.New(58 / 255, 191 / 255, 230 / 255, 1)
local ColorNormal = Color.New(45 / 255, 107 / 255, 152 / 255, 1)
local MaxNameCount = 8
local MaxDescCount = 38
function M:ctor(go,uiResLoaderCmptCache,parent)
    self.go                   = go
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.parent               = parent
    self.elemsBinder          = CommonHelper.GetUIElemBinder(self.go)
    self.clubModel            = GameModules.ModelMgr:GetModel(EModelType.ClubModel)
    self.bagModel             = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    self.cdNavCmp             = nil
    self.rk4NavCmp            = nil
    self.rk3NavCmp            = nil
    self.rkTaiNavCmp          = nil
    self.lanNavCmp            = nil
    self.appToggle            = nil
    self.reqToggle            = nil
    self.badgeId              = 1
    self.tag_eles             = {}
    self.select_tag_ids       = nil
    self:Init()
    self:InitEvent()
    self:UpdateLanguage()
end

function M:Init()
    local elemsBinder = self.elemsBinder
    self.cdNavCmp      = NavCmp.new(elemsBinder.joinNavCmp,self.uiResLoaderCmptCache,self)
    self.cdNavCmp:SetNavCallBack(self,self.OnCdNavCallBack)
    self.rk4NavCmp    = NavCmp.new(elemsBinder.rank4Cmp,self.uiResLoaderCmptCache,self,4,false)
    self.rk4NavCmp:SetNavCallBack(self,self.OnNav4CallBack)
    self.rk3NavCmp    = NavCmp.new(elemsBinder.rank3Cmp,self.uiResLoaderCmptCache,self,3,false)
    self.rk3NavCmp:SetNavCallBack(self,self.OnNav3CallBack)
    self.rkTaiNavCmp  = NavCmp.new(elemsBinder.rankTaiCmp,self.uiResLoaderCmptCache,self,4,true)
    self.rkTaiNavCmp:SetNavCallBack(self,self.OnNavTwCallBack)
    self.lanNavCmp    = NavCmp.new(elemsBinder.lanNavNode,self.uiResLoaderCmptCache,self)
    self.appToggle    = UIToggleComp.new(elemsBinder.appToggle,false,nil,nil)
    self.reqToggle    = UIToggleComp.new(elemsBinder.reqToggle,false,nil,nil)
    self.lanNavCmp:SetNavs({{name = "日本語",val = "ja"},{name = "English",val = "en"},{name = "繁體中文",val = "zh-hk"},{name = "简体中文",val = "zh"},{name = "한국어",val = "ko"}})

    local stage_list = {}
    for i = 0,21 do
        local name = i18NStr["STAGE_NAME_"..i]
        if i == 0 then
            name = i18NStr.TOURNAMENT_JOIN_TYPE_1
            local item = {name = name,val = i}
            table.insert(stage_list,item)
        elseif i > 1 then
            local item = {name = name,val = i}
            table.insert(stage_list,item)
        end
    end

    for k, go in pairs(elemsBinder.tags or {}) do
        local ele = CommonHelper.GetUIElemBinder(go)
        table.insert(self.tag_eles,ele)
    end

    self.rk4NavCmp:SetNavs(stage_list)
    self.rk3NavCmp:SetNavs(stage_list)
    self.rkTaiNavCmp:SetNavs(stage_list)
    self.cdNavCmp:SetNavs({{name = i18NStr.TOURNAMENT_JOIN_TYPE_1,val = 0},{name = i18NStr.Club_Join_Rank_limit_3,val = 2},{name = i18NStr.Club_Join_Rank_limit_2,val = 1}},3,true)
    
    local club_info = self.clubModel:GetClubJoinInfo()
    if club_info == nil then
        return
    end
    elemsBinder.costTxt2.text = string.format("%s or",club_info.createItemNum)
end

function M:InitEvent()
    local elemsBinder = self.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.createBtn, self.OnClickCreate)
    UITools.AddSelfClickHandle(self, elemsBinder.editTagBtn, self.OnClickEditTag)
    UITools.AddSelfClickHandle(self, elemsBinder.editIconBtn, self.OnClickEditIcon)

    UITools.AddInputValueChange(elemsBinder.nameInput.gameObject,function(value)
        self:OnInputNameValChange()
    end)

    UITools.AddInputValueChange(elemsBinder.desInput.gameObject,function(value)
        self:OnInputNameDesChange()
    end)

    elemsBinder.maskEv.onPointEvent = function()
        self:OnClubMaskMgrTrigger()
    end
    Event.AddSelfListener(self, InternalEvt.club_tab_change, self.OnClubNavExpand)
    Event.AddSelfListener(self, InternalEvt.club_nav_expand, self.OnClubNavExpand)
    Event.AddSelfListener(self, NetEvt.clubCreate, self.OnClubCreate)
end

function M:SetActive(flag)
    self.go:SetActive(flag)
end

function M:IsActive()
    return self.go.activeSelf
end

function M:OnCdNavCallBack(idx,val)
    
    if val == 0 then
        --无限制
        self.rk3NavCmp:SetSelect(1)
        self.rk4NavCmp:SetSelect(1)
        self.rkTaiNavCmp:SetSelect(1)

        self.rk3NavCmp:SetNavItemActiveByIdx(1,true)
        self.rk4NavCmp:SetNavItemActiveByIdx(1,true)
        self.rkTaiNavCmp:SetNavItemActiveByIdx(1,true)
    else
        local idx3 = self.rk3NavCmp:GetSelectIdx()
        if idx3 <= 1 then
            self.rk3NavCmp:SetSelect(2)
        end

        local idx4 = self.rk4NavCmp:GetSelectIdx()
        if idx4 <= 1 then
            self.rk4NavCmp:SetSelect(2)
        end

        local idx4 = self.rkTaiNavCmp:GetSelectIdx()
        if idx4 <= 1 then
            self.rkTaiNavCmp:SetSelect(2)
        end

        self.rk3NavCmp:SetNavItemActiveByIdx(1,false)
        self.rk4NavCmp:SetNavItemActiveByIdx(1,false)
        self.rkTaiNavCmp:SetNavItemActiveByIdx(1,false)
        
    end
end

function M:OnNav4CallBack(idx,val)
    if val ~= 0 then
        local idx_cd = self.cdNavCmp:GetSelectIdx()
        if idx_cd == 1 then
            self.cdNavCmp:SetSelect(2)
            --设置
            self.rk3NavCmp:SetNavItemActiveByIdx(1,false)
            self.rk4NavCmp:SetNavItemActiveByIdx(1,false)
            self.rkTaiNavCmp:SetNavItemActiveByIdx(1,false)


            local idx3 = self.rk3NavCmp:GetSelectIdx()
            if idx3 == 1 then
                self.rk3NavCmp:SetSelect(2)
            end
            
            local idxtw = self.rkTaiNavCmp:GetSelectIdx()
            if idxtw == 1 then
                self.rkTaiNavCmp:SetSelect(2)
            end
        end
    else
        local idx3 = self.rk3NavCmp:GetSelectIdx()
        local idxtw = self.rkTaiNavCmp:GetSelectIdx()
        if idx3 == 0 and idxtw == 0 then
            self.cdNavCmp:SetSelect(1)  
        end
    end
end

function M:OnNav3CallBack(idx,val)
    if val ~= 0 then
        local idx_cd = self.cdNavCmp:GetSelectIdx()
        if idx_cd == 1 then
            self.cdNavCmp:SetSelect(2)
            self.rk3NavCmp:SetNavItemActiveByIdx(1,false)
            self.rk4NavCmp:SetNavItemActiveByIdx(1,false)
            self.rkTaiNavCmp:SetNavItemActiveByIdx(1,false)

            local idx4 = self.rk4NavCmp:GetSelectIdx()
            if idx4 == 1 then
                self.rk4NavCmp:SetSelect(2)
            end
            
            local idxtw = self.rkTaiNavCmp:GetSelectIdx()
            if idxtw == 1 then
                self.rkTaiNavCmp:SetSelect(2)
            end

        end
    else
        local idx4 = self.rk4NavCmp:GetSelectIdx()
        local idxtw = self.rkTaiNavCmp:GetSelectIdx()
        if idx4 == 0 and idxtw == 0 then
            self.cdNavCmp:SetSelect(1)  
        end
    end
end

function M:OnNavTwCallBack(idx,val)
    if val ~= 0 then
        local idx_cd = self.cdNavCmp:GetSelectIdx()
        if idx_cd == 1 then
            self.cdNavCmp:SetSelect(2)
            self.rk3NavCmp:SetNavItemActiveByIdx(1,false)
            self.rk4NavCmp:SetNavItemActiveByIdx(1,false)
            self.rkTaiNavCmp:SetNavItemActiveByIdx(1,false)

            local idx4 = self.rk4NavCmp:GetSelectIdx()
            if idx4 == 1 then
                self.rk4NavCmp:SetSelect(2)
            end
            
            local idx3 = self.rk3NavCmp:GetSelectIdx()
            if idx3 == 1 then
                self.rk3NavCmp:SetSelect(2)
            end
        end
    else
        local idx3 = self.rk3NavCmp:GetSelectIdx()
        local idx4 = self.rk4NavCmp:GetSelectIdx()
        if idx3 == 0 and idx4 == 0 then
            self.cdNavCmp:SetSelect(1)  
        end
    end
end

function M:OnClickCreate()
    
    local club_info = self.clubModel:GetClubJoinInfo()
    if club_info == nil then
        return
    end

    local elemsBinder = self.elemsBinder
    local name = elemsBinder.nameInput.text
    name = FormatUtil.Trim(name)

    if name == "" then
        CommonHelper.ShowTips(i18NStr.Club_Create_Error_2)
        return
    end

    local desc = elemsBinder.desInput.text
    local lan = self.lanNavCmp:GetSelectVal()
    local joinType = self.appToggle:IsSelect() and 2 or 1
    local acceptApply = self.reqToggle:IsSelect()
    local joinLimit = {
        mode = self.cdNavCmp:GetSelectVal(),
        stage4 = self.rk4NavCmp:GetSelectVal(),
        stage3 = self.rk3NavCmp:GetSelectVal(),
        stageTw = self.rkTaiNavCmp:GetSelectVal()
    }

    local tip = string.format(i18NStr.Club_Create_Confirm_Tips_2,name)
    UIHelper.ShowView(UIViewDef.ClubCreateConfirm,tip,club_info.createItemNum,1,function (way,itemId)
        
        if way == 1 then
            --用一番
            local has_count = self.bagModel:GetTicketNum()
            local is_enought =  has_count >= (club_info.createItemNum or 500)
            if not is_enought then
                local msg = i18NStr.Club_Create_Confirm_Tips_1
                CommonHelper.ShowConfirm(msg,function ()
                    UIHelper.ShowView(UIViewDef.MoneyBanking, EnumDefine.storeFirst.fangCouponRecharge)
                end)
                return
            end
            self.clubModel:clubCreate(name,desc,self.badgeId,self.select_tag_ids,lan,joinType,not acceptApply,joinLimit,itemId)
        end

        if way == 2 then
            --用创建卡
            local has_count = self.bagModel:GetItemNum(EnumDefine.ItemID.ClubCreate) 
            if has_count <= 0 then
                local msg = i18NStr.Club_Create_Confirm_Tips_3
                CommonHelper.ShowConfirm(msg,function ()
                    UIHelper.ShowView(UIViewDef.Shop,EnumDefine.storeFirst.sundryExchange)
                end)
                return
            end
            self.clubModel:clubCreate(name,desc,self.badgeId,self.select_tag_ids,lan,joinType,not acceptApply,joinLimit,itemId)
        end
    end)

end

function M:OnClickEditTag(go)
    local pos = go.transform.position
    UIHelper.ShowView(UIViewDef.ClubTagSelect,pos,self.select_tag_ids,function (ids)
        for k,ele in pairs(self.tag_eles or {}) do
            local id = ids[k]
            if id then
               ele.go:SetActive(true) 
               ele.name.text = i18NStr["Club_Tags_"..id]
            else
                ele.go:SetActive(false)
            end
        end
        self.select_tag_ids = ids
    end)
end

function M:OnClickEditIcon()
    UIHelper.ShowView(UIViewDef.ClubIconSelect,self.badgeId,function (select_id)
        local elemsBinder = self.elemsBinder
        self.badgeId = select_id
        elemsBinder.clubIcon.sprite = self.uiResLoaderCmptCache:LoadClubIcon(self.badgeId)
    end)
end

function M:OnInputNameValChange()
    local elemsBinder = self.elemsBinder
    local msg = elemsBinder.nameInput.text
    if msg == "" then
        return
    end

    local num_Limit = MaxNameCount
    local lan = LocalizationUtil.GetLanguage()
    if lan == LanguageType.English then
        num_Limit = num_Limit * 2 
    end

    local len = utf8.len(msg)
    if len > num_Limit then
        local result = utf8.sub(msg, 1, num_Limit + 1)
        elemsBinder.nameInput.text = result
        return
    end
end

function M:OnInputNameDesChange()
    local elemsBinder = self.elemsBinder
    local msg = elemsBinder.desInput.text
    if msg == "" then
        return
    end
    local num_Limit = MaxDescCount
    local lan = LocalizationUtil.GetLanguage()
    if lan == LanguageType.English then
        num_Limit = num_Limit * 2 
    end
    local len = utf8.len(msg)
    if len > num_Limit then
        local result = utf8.sub(msg, 1, num_Limit + 1)
        elemsBinder.desInput.text = result
        return
    end
end


function M:OnClubMaskMgrTrigger()
    if self.cdNavCmp:IsExpand() then
        self.cdNavCmp:DelayFold()
    end

    if self.rk4NavCmp:IsExpand() then
        self.rk4NavCmp:DelayFold()
    end

    if self.rk3NavCmp:IsExpand() then
        self.rk3NavCmp:DelayFold()
    end

    if self.rkTaiNavCmp:IsExpand() then
        self.rkTaiNavCmp:DelayFold()
    end

    if self.lanNavCmp:IsExpand() then
        self.lanNavCmp:DelayFold()
    end
end

function M:OnClubNavExpand()
    if self.cdNavCmp:IsExpand() then
        self.cdNavCmp:Fold()
    end

    if self.rk4NavCmp:IsExpand() then
        self.rk4NavCmp:Fold()
    end

    if self.rk3NavCmp:IsExpand() then
        self.rk3NavCmp:Fold()
    end

    if self.rkTaiNavCmp:IsExpand() then
        self.rkTaiNavCmp:Fold()
    end

    if self.lanNavCmp:IsExpand() then
        self.lanNavCmp:Fold()
    end
end

function M:OnClubCreate(data,req_data)
    CommonHelper.ShowTips(i18NStr.Club_Create_Sucess)
    Event.Brocast(InternalEvt.club_page_dismiss)
end

function M:UpdateLanguage()
    local elemsBinder = self.elemsBinder
    elemsBinder.title.text       = i18NStr.Club_Info
    elemsBinder.rankTai.text     = i18NStr.TAI_MAHJONG_RANK_2
    elemsBinder.rank3.text       = i18NStr.PERSONAL_RENEWAL_ACHIEVE_3P
    elemsBinder.rank4.text       = i18NStr.PERSONAL_RENEWAL_ACHIEVE_4P
    elemsBinder.joinCdTxt.text   = i18NStr.Club_Create_Title_2
    elemsBinder.clubDescTxt.text = i18NStr.Club_Create_Title_1
    elemsBinder.clubNameTxt.text = i18NStr.Club_Join_Show_List_Name_1
    elemsBinder.appTxt.text      = i18NStr.Club_Create_Check_1 
    elemsBinder.reqTxt.text      = i18NStr.Club_Create_Check_2
    elemsBinder.lanTxt.text      = i18NStr.Club_Language_Use
    elemsBinder.costTxt.text     = i18NStr.Club_Create_Cost
    elemsBinder.clubTagTxt.text  = i18NStr.Club_Create_Title_3
    elemsBinder.createTxt.text   = i18NStr.Club_Create
    elemsBinder.desInput.placeholder.text = i18NStr.Club_Create_Tips_2
    elemsBinder.nameInput.placeholder.text = i18NStr.Club_Create_Tips_1
end

function M:Destroy()
    Event.RemoveSelfListener(self)
    self.cdNavCmp:Destroy()
    self.lanNavCmp:Destroy()
    self.rkTaiNavCmp:Destroy()
    self.rk3NavCmp:Destroy()
    self.rk4NavCmp:Destroy()
    
end

return M