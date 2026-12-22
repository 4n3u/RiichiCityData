local M            = class()
local NavCmp       = require "UIView/Club/NavCmp"
local MaxNameCount = 8
local MaxDescCount = 38
function M:ctor(go,uiResLoaderCmptCache,parent)
    self.go                   = go
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.parent               = parent
    self.elemsBinder          = CommonHelper.GetUIElemBinder(self.go)
    self.clubModel            = GameModules.ModelMgr:GetModel(EModelType.ClubModel)
    self.tags_eles            = {}
    self.tags                 = {} 
    self.badge_id             = 0
    self.select_tag_ids       = nil
    self.club_name            = ""
    self:Init()
    self:InitEvent()
    self:UpdateLanguage()
    self:InitData()
end

function M:Init()
    local elemsBinder = self.elemsBinder
    for k,go in pairs(elemsBinder.tags or {}) do
        local ele =CommonHelper.GetUIElemBinder(go)
        table.insert(self.tags_eles,ele)
    end
    self.lanNavCmp    = NavCmp.new(elemsBinder.lanNavNode,self.uiResLoaderCmptCache,self)
    self.lanNavCmp:SetNavs({{name = "日本語",val = "ja"},{name = "English",val = "en"},{name = "繁體中文",val = "zh-hk"},{name = "简体中文",val = "zh"},{name = "한국어",val = "ko"}})
end

function M:InitEvent()
    local elemsBinder = self.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.editIconBtn, self.OnClickEditIcon)
    UITools.AddSelfClickHandle(self, elemsBinder.editTagBtn, self.OnClickEditTag)
    UITools.AddSelfClickHandle(self, elemsBinder.okBtn, self.OnClickOK)

    UITools.AddInputValueChange(elemsBinder.nameInput.gameObject,function(value)
        self:OnInputNameValChange()
    end)

    UITools.AddInputValueChange(elemsBinder.desInput.gameObject,function(value)
        self:OnInputNameDesChange()
    end)
    
    elemsBinder.maskEv.onPointEvent = function()
        self:OnClubMaskMgrTrigger()
    end

    Event.AddSelfListener(self, NetEvt.clubMyInfo, self.OnClubMyInfo)
    Event.AddSelfListener(self, NetEvt.clubEditInfo, self.OnClubEditInfo)
end

function M:InitData()

    self.clubModel:clubMyInfo()
end

function M:SetActive(flag)
    self.go:SetActive(flag)
end

function M:IsActive()
    return self.go.activeSelf
end

function M:OnClickEditIcon()

    UIHelper.ShowView(UIViewDef.ClubIconSelect,self.badge_id,function (select_id)
        local elemsBinder = self.elemsBinder
        self.badge_id = select_id
        elemsBinder.clubIcon.sprite = self.uiResLoaderCmptCache:LoadClubIcon(self.badge_id)
    end)
end

function M:OnClickEditTag(go)
    local pos = go.transform.position
    UIHelper.ShowView(UIViewDef.ClubTagSelect,pos,self.select_tag_ids,function (ids)
        for k,ele in pairs(self.tags_eles or {}) do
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

function M:OnInputNameValChange()
    local elemsBinder = self.elemsBinder
    local msg = elemsBinder.nameInput.text
    if msg == "" then
        return
    end
    local lan = LocalizationUtil.GetLanguage()
    local len = utf8.len(msg)
    local num_Limit = MaxNameCount
    if lan == LanguageType.English then
        num_Limit = num_Limit * 2
    end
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

function M:OnClickOK()
    local elemsBinder = self.elemsBinder
    local name  = ""
    if elemsBinder.nameInput.transform.parent.gameObject.activeSelf then
        name  = elemsBinder.nameInput.text
        name = FormatUtil.Trim(name)
        if name == "" then
            CommonHelper.ShowTips(i18NStr.Club_Create_Error_1)
            return
        end
    else
        name = self.club_name
    end

    local desc = elemsBinder.desInput.text 
    local tags = self.select_tag_ids
    local lan = self.lanNavCmp:GetSelectVal()
    self.clubModel:clubEditInfo(name,desc,self.badge_id,tags,lan,nil,nil,nil,1)
end

function M:OnClubEditInfo(data,req_data)
    log("the back data is %s",TableUtil.ToString(data))
end

function M:OnClubMaskMgrTrigger()
    if self.lanNavCmp:IsExpand() then
        self.lanNavCmp:DelayFold()
    end
end

function M:OnClubMyInfo(data,req_data)
    local elemsBinder = self.elemsBinder
    elemsBinder.nameInput.text = data.name
    elemsBinder.desInput.text = data.declaration
    self.clubModel:SortTags(data.tags)
    for k, ele in pairs(self.tags_eles or {}) do
        local tag_data = data.tags[k]
        if tag_data then
            ele.go:SetActive(true)
            ele.name.text = i18NStr["Club_Tags_"..tag_data]
        else
            ele.go:SetActive(false)
        end
    end
    self.club_name = data.name
    self.select_tag_ids = data.tags
    self.badge_id = data.badgeId
    self.lanNavCmp:SetSelectByVal(data.language)
    elemsBinder.clubIcon.sprite = self.uiResLoaderCmptCache:LoadClubIcon(self.badge_id)
end


function M:UpdateLanguage()
    local elemsBinder        = self.elemsBinder
    elemsBinder.name.text    = i18NStr.Club_Join_Show_List_Name_1..":"
    elemsBinder.desc.text    = i18NStr.Club_Create_Title_1..":"
    elemsBinder.tagName.text = i18NStr.Club_Create_Title_3..":"
    elemsBinder.ok_txt.text  = i18NStr.ROLE_CHANGE_ROLE_NAME
    elemsBinder.desInput.placeholder.text = i18NStr.Club_Create_Tips_2
    elemsBinder.nameInput.placeholder.text = i18NStr.Club_Create_Tips_1
    elemsBinder.iconName.text = i18NStr.Club_Badge .. ":"
    elemsBinder.lanSetName.text = i18NStr.Club_Language_Use ..":"
 
end

function M:Destroy()
    self.lanNavCmp:Destroy()
    Event.RemoveSelfListener(self)
end

return M