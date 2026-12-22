--评论选项

local M          = class()
function M:ctor(go,uiResLoaderCmptCache,parent)
    self.go                   = go
    self.parent               = parent
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.data                 = nil
    self.elemsBinder          = CommonHelper.GetUIElemBinder(self.go)
    self.starChatModel        = GameModules.ModelMgr:GetModel(EModelType.StarChatModel)
    self.replayGo             = self.elemsBinder.replyItem
    self.container            = self.elemsBinder.rtf
    self:Init()
    self:InitEvent()
    self:UpdateLanguage()
end

function M:Init()

end

function M:InitEvent()
    
end

--设置头像，昵称
function M:SetData(data)
    self.data = data
    local elemsBinder = self.elemsBinder
    local ad_cfg = self.starChatModel:GetAdCfg(data.accountID)
    if ad_cfg then
        elemsBinder.name.text = i18NStr[ad_cfg.name]
        elemsBinder.content.text = i18NStr[data.say]
       elemsBinder.head.sprite = self.uiResLoaderCmptCache:LoadStarLinkHead(ad_cfg.head)
    end
end

function M:SetCommentInfo(name,str)
    local elemsBinder = self.elemsBinder
    elemsBinder.content.text = str
    elemsBinder.name.text = name
end

function M:SetCommentHead(head_id)
    local elemsBinder = self.elemsBinder
    if head_id == 0 then
        elemsBinder.head.sprite = self.uiResLoaderCmptCache:LoadStarLinkHead("starLink_head_0")
    end
end

function M:PushReplay(accountId,msg)
    local go = self:GetReplayGo()
    local ele = CommonHelper.GetUIElemBinder(go)
    local ad_cfg = self.starChatModel:GetAdCfg(accountId)
    if ad_cfg then
        ele.head.sprite = self.uiResLoaderCmptCache:LoadStarLinkHead(ad_cfg.head)
    end
    local name  = string.format("<color=#3A749F>%s</color>",i18NStr[ad_cfg.name]) 
    ele.content.text = name.." "..(msg or "")
end

function M:GetReplayGo()
   local go = FunctionUtil.newObject(self.replayGo, self.container)
   return go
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
    csharp.GameObject.DestroyImmediate(self.go)
end



return M