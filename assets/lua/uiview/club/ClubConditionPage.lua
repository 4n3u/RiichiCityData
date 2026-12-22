
local M            = class()
local NavCmp       = require "UIView/Club/NavCmp"
local UIToggleComp = require "UIView.Common.UIToggleComp"

local JoinLimitType = {
    None = 0,
    Any = 1,
    All = 2,
}

local ClubJoinType = {
    Free    = 1, --自由加入
    Approve = 2, --审批加入
}

function M:ctor(go,uiResLoaderCmptCache,parent)
    self.go                   = go
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.parent               = parent
    self.elemsBinder          = CommonHelper.GetUIElemBinder(self.go)
    self.clubModel            = GameModules.ModelMgr:GetModel(EModelType.ClubModel)
    self.joinCmp              = nil
    self.rank4Cmp             = nil
    self.rank3Cmp             = nil
    self.rankTaiCmp           = nil
    self.appToggle            = nil
    self.reqToggle            = nil
    self:Init()
    self:InitEvent()
    self:UpdateLanguage()
    self:InitData()
end

function M:Init()
    local elemsBinder = self.elemsBinder
    self.joinCmp = NavCmp.new(elemsBinder.joinNavCmp,self.uiResLoaderCmptCache,self)
    self.rank4Cmp = NavCmp.new(elemsBinder.rank4Cmp,self.uiResLoaderCmptCache,self,4,false)
    self.rank4Cmp:SetNavCallBack(self,self.OnNav4CallBack)
    self.rank3Cmp = NavCmp.new(elemsBinder.rank3Cmp,self.uiResLoaderCmptCache,self,3,false)
    self.rank3Cmp:SetNavCallBack(self,self.OnNav3CallBack)
    self.rankTaiCmp = NavCmp.new(elemsBinder.rankTaiCmp,self.uiResLoaderCmptCache,self,4,true)
    self.rankTaiCmp:SetNavCallBack(self,self.OnNavTwCallBack)
    self.appToggle = UIToggleComp.new(elemsBinder.appToggle,false,nil,nil)
    self.reqToggle = UIToggleComp.new(elemsBinder.reqToggle,false,nil,nil)
    --初始化

    self.joinCmp:SetNavCallBack(self,self.OnCdNavCallBack)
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

    self.rank4Cmp:SetNavs(stage_list)
    self.rank3Cmp:SetNavs(stage_list)
    self.rankTaiCmp:SetNavs(stage_list)
    self.joinCmp:SetNavs({{name = i18NStr.TOURNAMENT_JOIN_TYPE_1,val = 0},{name = i18NStr.Club_Join_Rank_limit_3,val = 2},{name = i18NStr.Club_Join_Rank_limit_2,val = 1}},1,true)
end

function M:InitEvent()
    local elemsBinder = self.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.okBtn, self.OnClickOk)
    Event.AddSelfListener(self, InternalEvt.club_mask_mgr_trigger, self.OnClubMaskMgrTrigger)
    Event.AddSelfListener(self, InternalEvt.club_nav_expand, self.OnClubNavExpand)
    
    Event.AddSelfListener(self, NetEvt.clubMyInfo, self.OnClubMyInfo)
end

function M:InitData()
    self:OnClubMyInfo()
end

function M:SetActive(flag)
    self.go:SetActive(flag)
end

function M:IsActive()
    return self.go.activeSelf
end

function M:OnClubMaskMgrTrigger()
    if self.joinCmp:IsExpand() then
        self.joinCmp:DelayFold()
    end

    if self.rank4Cmp:IsExpand() then
        self.rank4Cmp:DelayFold()
    end

    if self.rank3Cmp:IsExpand() then
        self.rank3Cmp:DelayFold()
    end

    if self.rankTaiCmp:IsExpand() then
        self.rankTaiCmp:DelayFold()
    end
end

function M:OnClubNavExpand()

    if self.joinCmp:IsExpand() then
        self.joinCmp:Fold()
    end

    if self.rank4Cmp:IsExpand() then
        self.rank4Cmp:Fold()
    end

    if self.rank3Cmp:IsExpand() then
        self.rank3Cmp:Fold()
    end

    if self.rankTaiCmp:IsExpand() then
        self.rankTaiCmp:Fold()
    end
end

function M:OnCdNavCallBack(idx,val)
    

    if val == 0 then
        --无限制
        self.rank4Cmp:SetSelect(1)
        self.rank3Cmp:SetSelect(1)
        self.rankTaiCmp:SetSelect(1)
        self.rank4Cmp:SetNavItemActiveByIdx(1,true)
        self.rank3Cmp:SetNavItemActiveByIdx(1,true)
        self.rankTaiCmp:SetNavItemActiveByIdx(1,true)
    else
        local idx3 = self.rank3Cmp:GetSelectIdx()
        if idx3 <= 1 then
            self.rank3Cmp:SetSelect(2)
        end

        local idx4 = self.rank4Cmp:GetSelectIdx()
        if idx4 <= 1 then
            self.rank4Cmp:SetSelect(2)
        end

        local idx4 = self.rankTaiCmp:GetSelectIdx()
        if idx4 <= 1 then
            self.rankTaiCmp:SetSelect(2)
        end
        self.rank4Cmp:SetNavItemActiveByIdx(1,false)
        self.rank3Cmp:SetNavItemActiveByIdx(1,false)
        self.rankTaiCmp:SetNavItemActiveByIdx(1,false)
    end

    log("the val is %s",idx)
end

function M:OnNav4CallBack(idx,val)
    if val ~= 0 then
        local idx_cd = self.joinCmp:GetSelectIdx()
        if idx_cd == 1 then
            self.joinCmp:SetSelect(2)


              --设置
              self.rank4Cmp:SetNavItemActiveByIdx(1,false)
              self.rank3Cmp:SetNavItemActiveByIdx(1,false)
              self.rankTaiCmp:SetNavItemActiveByIdx(1,false)
  
  
              local idx3 = self.rank3Cmp:GetSelectIdx()
              if idx3 == 1 then
                  self.rank3Cmp:SetSelect(2)
              end
              
              local idxtw = self.rankTaiCmp:GetSelectIdx()
              if idxtw == 1 then
                  self.rankTaiCmp:SetSelect(2)
              end

        end
    else
        local idx3 = self.rank3Cmp:GetSelectIdx()
        local idxtw = self.rankTaiCmp:GetSelectIdx()
        if idx3 == 0 and idxtw == 0 then
            self.joinCmp:SetSelect(1)  
        end
    end
end

function M:OnNav3CallBack(idx,val)
    if val ~= 0 then
        local idx_cd = self.joinCmp:GetSelectIdx()
        if idx_cd == 1 then
           self.joinCmp:SetSelect(2)
           --设置
           self.rank4Cmp:SetNavItemActiveByIdx(1,false)
           self.rank3Cmp:SetNavItemActiveByIdx(1,false)
           self.rankTaiCmp:SetNavItemActiveByIdx(1,false)


           local idx4 = self.rank4Cmp:GetSelectIdx()
           if idx4 == 1 then
               self.rank4Cmp:SetSelect(2)
           end
           
           local idxtw = self.rankTaiCmp:GetSelectIdx()
           if idxtw == 1 then
               self.rankTaiCmp:SetSelect(2)
           end      

        end
    else
        local idx4 = self.rank4Cmp:GetSelectIdx()
        local idxtw = self.rankTaiCmp:GetSelectIdx()
        if idx4 == 0 and idxtw == 0 then
            self.joinCmp:SetSelect(1)  
        end
    end
end

function M:OnNavTwCallBack(idx,val)
    if val ~= 0 then
        local idx_cd = self.joinCmp:GetSelectIdx()
        if idx_cd == 1 then
            self.joinCmp:SetSelect(2)

             --设置
           self.rank4Cmp:SetNavItemActiveByIdx(1,false)
           self.rank3Cmp:SetNavItemActiveByIdx(1,false)
           self.rankTaiCmp:SetNavItemActiveByIdx(1,false)


           local idx4 = self.rank4Cmp:GetSelectIdx()
           if idx4 == 1 then
               self.rank4Cmp:SetSelect(2)
           end
           
           local idx3 = self.rank3Cmp:GetSelectIdx()
           if idx3 == 1 then
               self.rank3Cmp:SetSelect(2)
           end      

        end
    else
        local idx4 = self.rank4Cmp:GetSelectIdx()
        local idx3 = self.rank3Cmp:GetSelectIdx()
        if idx4 == 0 and idx3 == 0 then
            self.joinCmp:SetSelect(1)  
        end
    end
end

function M:OnClickOk()
    
    local joinType = self.appToggle:IsSelect() and ClubJoinType.Approve or ClubJoinType.Free
    local acceptApply = self.reqToggle:IsSelect()
    local joinLimit = {
        mode = self.joinCmp:GetSelectVal(),
        stage4 = self.rank4Cmp:GetSelectVal(),
        stage3 = self.rank3Cmp:GetSelectVal(),
        stageTw = self.rankTaiCmp:GetSelectVal()
    }
    self.clubModel:clubEditInfo(nil,nil,nil,nil,nil,joinLimit,joinType,not acceptApply,2)
end

function M:OnClubMyInfo(_,req_data)
    local data = self.clubModel:GetMyClubData()
    if data == nil then
        return
    end
    local elemsBinder = self.elemsBinder
    self.reqToggle:SetSelect(not data.acceptApply)
    self.appToggle:SetSelect(data.joinType == ClubJoinType.Approve)
    self.joinCmp:SetSelectByVal(data.joinLimit.mode)
    self.rank4Cmp:SetSelectByVal(data.joinLimit.stage4)
    self.rank3Cmp:SetSelectByVal(data.joinLimit.stage3)
    self.rankTaiCmp:SetSelectByVal(data.joinLimit.stageTw)

    if data.joinLimit.mode == JoinLimitType.None then
        self.rank4Cmp:SetNavItemActiveByIdx(1,true)
        self.rank3Cmp:SetNavItemActiveByIdx(1,true)
        self.rankTaiCmp:SetNavItemActiveByIdx(1,true)
    else
        self.rank4Cmp:SetNavItemActiveByIdx(1,false)
        self.rank3Cmp:SetNavItemActiveByIdx(1,false)
        self.rankTaiCmp:SetNavItemActiveByIdx(1,false)
    end

    

end

function M:UpdateLanguage()
    local elemsBinder         = self.elemsBinder
    elemsBinder.joinName.text = i18NStr.Club_Create_Title_2..":"
    elemsBinder.rank4.text    = i18NStr.namecard_module_name_201_1
    elemsBinder.rank3.text    = i18NStr.namecard_module_name_201_2
    elemsBinder.rankTai.text  = i18NStr.TAI_MAHJONG_RANK_2
    elemsBinder.appTxt.text   = i18NStr.Club_Create_Check_1
    elemsBinder.reqTxt.text   = i18NStr.Club_Create_Check_2
    elemsBinder.ok_txt.text   = i18NStr.ROLE_CHANGE_ROLE_NAME
end

function M:Destroy()
    Event.RemoveSelfListener(self)
    self.rank3Cmp:Destroy()
    self.rank4Cmp:Destroy()
    self.joinCmp:Destroy()
end

return M