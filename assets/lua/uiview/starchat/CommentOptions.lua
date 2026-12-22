--评论选项

local M          = class()
function M:ctor(go,uiResLoaderCmptCache,parent)
    self.go                   = go
    self.parent               = parent
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.options_gos          = {}
    self.tmpOptionGo          = nil
    self.container            = nil
    self.options              = {}
    self.elemsBinder          = CommonHelper.GetUIElemBinder(self.go)
    self.my_nick_name         = nil
    self:Init()
    self:InitEvent()
    self:UpdateLanguage()
end

function M:Init()
    local elemsBinder = self.elemsBinder
    self.tmpOptionGo = elemsBinder.optionsItem
    self.container = elemsBinder.commentBubble
    elemsBinder.name.text = "..."
end

function M:InitEvent()
    
end

function M:SetOptions(options)
    self.options = options
    local elemsBinder = self.elemsBinder
    for k,go in pairs(self.options_gos or {}) do
        go:SetActive(false)
    end
    for k,v in pairs(options or {}) do
        local go = self:GetOrCreateOptionGo(k)
        go:SetActive(true)
        local ele = CommonHelper.GetUIElemBinder(go)
        ele.title.text = i18NStr[v.choose]
        UITools.RemoveSelfClickHandle(self, ele.go)
        UITools.AddSelfClickHandle(self, ele.go, self.OnClickOptions,k,v)
    end
    elemsBinder.head.sprite = self.uiResLoaderCmptCache:LoadStarLinkHead("starLink_head_0")
end

function M:GetOrCreateOptionGo(idx)
    local go = self.options_gos[idx]
    if go == nil then
        go = FunctionUtil.newObject(self.tmpOptionGo,self.container)
        self.options_gos[idx] = go
    end
    go:SetActive(true)
    return go
end

function M:OnClickOptions(go,idx,data)
    Event.Brocast(InternalEvt.star_chat_select_comment,idx,data)
end

function M:SetActive(flag)
    self.go:SetActive(flag)
    self.is_active = flag
end

function M:IsActive()
    return self.is_active
end

function M:UpdateLanguage()

end

function M:Destroy()

end



return M