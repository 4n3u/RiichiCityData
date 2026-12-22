local M             = class()
local DOTween       = csharp.DOTween
local MenuPage      = require "UIView/KindFungus/MenuPage"
local KnowledgePage = require "UIView/KindFungus/KnowledgePage"
local LevelPage     = require "UIView/KindFungus/LevelPage"
local ObjectPage    = require "UIView/KindFungus/ObjectPage"
local AdPage        = require "UIView/KindFungus/AdPage"
local ChatPage      = require "UIView/KindFungus/ChatPage"
local InfoPage      = require "UIView/KindFungus/InfoPage"
local LockPage      = require "UIView/KindFungus/LockPage"
local CallPage      = require "UIView/KindFungus/CallPage"

InternalEvt.on_phone_jump_page = "on_phone_jump_page"
InternalEvt.on_phone_close = "on_phone_close"

local PageType = {

    Level  = 1,
    Object = 2,
    Known  = 3,   
    Photo  = 4,
    Chat   = 5,
    Game   = 6,
    New    = 7,
    AdBook = 8,
    Info   = 9,
    Lock   = 10,
}

function M:ctor(go,parent,uiResLoaderCmptCache)
    self.go                   = go
    self.parent               = parent
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.elemsBinder          = CommonHelper.GetUIElemBinder(self.go)
    self.menuPage             = nil
    self.knowledgePage        = nil
    self.levelPage            = nil
    self.objectPage           = nil
    self.adPage               = nil
    self.chatPage             = nil
    self.infoPage             = nil
    self.lockPage             = nil
    self.callPage             = nil
    self.lowContainer         = nil
    self.highContainer        = nil
    self.page_can_close       = false
    self.phone_can_close      = false
    self.cfg                  = nil
    self:Init()
    self:InitEvent()
end

function M:InitEvent()
    local elemsBinder = self.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.closeBtn, self.OnClickClose)
    Event.AddSelfListener(self, InternalEvt.on_phone_jump_page, self.OnPhoneJumpPage)
end

function M:Init()
    local elemsBinder  = self.elemsBinder 
    self.menuPage      = MenuPage.new(elemsBinder.menuPage,self,self.uiResLoaderCmptCache,elemsBinder.maskRtf,elemsBinder.freeContainer)
    self.knowledgePage = KnowledgePage.new(elemsBinder.knowPage,self,self.uiResLoaderCmptCache,elemsBinder.maskRtf,elemsBinder.freeContainer)
    self.levelPage     = LevelPage.new(elemsBinder.levelPage,self,self.uiResLoaderCmptCache,elemsBinder.maskRtf,elemsBinder.freeContainer)
    self.objectPage    = ObjectPage.new(elemsBinder.objectPage,self,self.uiResLoaderCmptCache,elemsBinder.maskRtf,elemsBinder.freeContainer)
    self.adPage        = AdPage.new(elemsBinder.adBookPage,self,self.uiResLoaderCmptCache,elemsBinder.maskRtf,elemsBinder.freeContainer)
    self.chatPage      = ChatPage.new(elemsBinder.chatMsgPage,self,self.uiResLoaderCmptCache,elemsBinder.maskRtf,elemsBinder.freeContainer)
    self.infoPage      = InfoPage.new(elemsBinder.infoPage,self,self.uiResLoaderCmptCache,elemsBinder.maskRtf,elemsBinder.freeContainer)
    self.lockPage      = LockPage.new(elemsBinder.lockPage,self,self.uiResLoaderCmptCache,elemsBinder.maskRtf,elemsBinder.freeContainer)
    self.callPage      = CallPage.new(elemsBinder.callPage,self,self.uiResLoaderCmptCache,elemsBinder.maskRtf,elemsBinder.freeContainer)

    self.menuPage:SetActive(true)
    self.knowledgePage:SetActive(false)
    self.levelPage:SetActive(false)
    self.objectPage:SetActive(false)
    self.adPage:SetActive(false)
    self.chatPage:SetActive(false)
    self.infoPage:SetActive(false)
    self.lockPage:SetActive(false)
    self.callPage:SetActive(false)
end


function M:SetAdCfg(cfg)
    self.adPage:SetAdCfg(cfg)
    self.chatPage:SetAdCfg(cfg)
end


function M:SetLowContainer(container)
    self.lowContainer = container.transform
end

function M:SetHighContainer(container)
    self.highContainer = container.transform
end

function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClickClose()
    self.go:SetActive(false)
    Event.Brocast(InternalEvt.on_phone_close)
end

function M:SetStarLinkActive(flag)
    local elemsBinder  = self.elemsBinder 
    self.menuPage:SetStarChatActive(flag)
    elemsBinder.mask:SetActive(flag)
    
end

function M:OnPhoneJumpPage(type,data)
    if type == PageType.Level then
        self.levelPage:SetActive(true)
        self.levelPage:SetData(data)
    elseif type == PageType.Object then
        self.objectPage:SetActive(true)
        self.objectPage:SetData(data)
    elseif type == PageType.Known then
        self.knowledgePage:SetActive(true)
    elseif type == PageType.AdBook then
        self.adPage:SetActive(true)
        self.adPage:SetData()
    elseif type == PageType.Chat then
        self.chatPage:SetActive(true)
        self.chatPage:SetData(data.accountID)
    elseif type == PageType.Info then
        self.infoPage:SetActive(true)
        self.infoPage:SetData(data)
    elseif type == PageType.Lock then
        self.lockPage:SetActive(true)
    end
end

function M:SetActive(flag)
    self.go:SetActive(flag)
end

function M:ShowPage(view_name,accountID,link)

    if view_name == "KnowledgePage" or view_name == "KnowPage" then
        self.knowledgePage:SetActive(true)
        return
    end

    if view_name == "AdBookPage" then
        self.adPage:SetActive(true)
        return
    end

    if view_name == "ChatPage" then
        self.chatPage:SetActive(true)
        self.chatPage:SetData(accountID,link)
        self.adPage:PushAdCfg(accountID,link)
        return
    end
    
    if view_name == "CallPage" then
        self.callPage:SetActive(true)
        local cfg = self.adPage:GetAdCfg(accountID)
        self.callPage:SetData(cfg)
        self.callPage:SetState(1)
        return
    end

    if view_name == "CallPage2" then
        self.callPage:SetActive(true)
        local cfg = self.adPage:GetAdCfg(accountID)
        self.callPage:SetData(cfg)
        self.callPage:SetState(2)
    end

    if view_name == "LockPage" then
        self.lockPage:SetActive(true)
        return
    end

    if view_name == "InfoPage" then
        local cfg = self.adPage:GetAdCfg(accountID)
        self.infoPage:SetActive(true)
        self.infoPage:SetData(cfg)
        return
    end

    if view_name == "MenuPage" then
        self.adPage:SetActive(false)
        self.knowledgePage:SetActive(false)
        self.chatPage:SetActive(false)
        self.callPage:SetActive(false)
        self.lockPage:SetActive(false)
        self.infoPage:SetActive(false)
        self.menuPage:SetActive(true)
        return
    end
end

function M:PopUp(flag)
    if flag then
        self.go.transform.parent = self.highContainer
    else
        self.go.transform.parent = self.lowContainer
    end
end

function M:Menu()
    

end

function M:ChatWith(link_file_name)
    
end

function M:GetPageCanClose()
    return self.page_can_close
end

function M:SetPageCanClose(flag)
    self.page_can_close = flag

    self.knowledgePage:SetPageCanClose(flag)
    self.levelPage:SetPageCanClose(flag)
    self.objectPage:SetPageCanClose(flag)
    self.adPage:SetPageCanClose(flag)
    self.chatPage:SetPageCanClose(flag)
    self.infoPage:SetPageCanClose(flag)
    self.lockPage:SetPageCanClose(flag)
    self.callPage:SetPageCanClose(flag)
end

function M:GetPhoneCanClose()
    return self.phone_can_close
end

function M:SetOffset(cfg)
    local elemsBinder  = self.elemsBinder 
    elemsBinder.phoneRoot.transform.localPosition = Vector3.New(cfg.x,cfg.y,0)
end

function M:SetPhoneCanClose(flag)
    local elemsBinder  = self.elemsBinder 
    self.phone_can_close = flag
    elemsBinder.closeBtn:SetActive(not flag)
end

function M:Destroy()
    self.levelPage:Destroy()
    self.objectPage:Destroy()
    self.menuPage:Destroy()
    self.adPage:Destroy()
    self.infoPage:Destroy()
    self.lockPage:Destroy()
    self.callPage:Destroy()
    self.chatPage:Destroy()
    self:OnUnInitEvent()
end

return M