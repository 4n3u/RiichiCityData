

local M = class()

local Ann35StoryStatus = {
    Invisible = 0, --不可见
    Lock      = 1, --未解锁
    Todo      = 2, --未完成
    Finish    = 3, --已完成
    Receive   = 4, --已领取
}


function M:ctor(go,uiResLoaderCmptCache,parent)
    self.go                   = go
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.parent               = parent
    self.handler              = nil
    self.data                 = nil
    self.chapter              = 0
    self.elemsBinder          = CommonHelper.GetUIElemBinder(self.go)
    self.bind_call_func       = nil
    self:Init()
    self:InitEvent()
end

function M:Init()
    
end

function M:InitEvent()
    UITools.AddSelfClickHandle(self, self.go, self.OnClickGo)
end

function M:BindCallFunc(handler,bind_call_func)
    self.handler = handler
    self.bind_call_func = bind_call_func
end

function M:SetChapter(chapter)
    self.chapter = chapter
end

function M:SetData(data)
    local elemsBinder = self.elemsBinder
    self.data = data
    elemsBinder.locked:SetActive(data.status == Ann35StoryStatus.Lock)
    local cur_time = CommonHelper.GetCurrSrvTime() 
    if data.openAt > cur_time then
        elemsBinder.openTime.gameObject:SetActive(true)
        local open_str = DateUtil.FormatServerTime(data.openAt)
        elemsBinder.openTime.text = string.format("%s%s","",open_str)
    else
        elemsBinder.openTime.gameObject:SetActive(false)
    end 
    
    if data.status == Ann35StoryStatus.Finish or data.status == Ann35StoryStatus.Receive then
        elemsBinder.bubble:SetActive(true)
        elemsBinder.bubble2:SetActive(false)
    elseif data.status == Ann35StoryStatus.Todo then
        elemsBinder.bubble:SetActive(false)
        elemsBinder.bubble2:SetActive(true)
    else
        elemsBinder.bubble:SetActive(false)
        elemsBinder.bubble2:SetActive(false)
    end

    elemsBinder.chapter.text = "Chapter "..math.floor(self.chapter)
    elemsBinder.poster.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Anniversary35rdStory",data.small_icon)
end


function M:SetPos(pos)
    self.go.transform.position = pos
end

function M:GetPos()
    return self.go.transform.position
end


function M:SetActive(flag)
    self.go:SetActive(flag)
end

function M:OnClickGo()
    if self.bind_call_func then
        self.bind_call_func(self.handler,self,self.go.transform.position,self.chapter)
    end
end


function M:UpdateLanguage()
    
end

function M:Destroy()
    


end

return M