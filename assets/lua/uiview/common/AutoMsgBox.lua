--这是一个伪自适应的一个cmp,如果文本长度，超出了max_h,会把这个文本放进scrollroot里面

local M = class()

function M:ctor(go,parent,max_h)
    self.go = go
    self.parent = parent
    self.max_h = max_h or 282
    self.is_active = false
    self.elemsBinder = CommonHelper.GetUIElemBinder(go)
end

function M:SetContent(str)
    local elemsBinder = self.elemsBinder
    elemsBinder.msgContentVr.text = str
    elemsBinder.msgContent.text = str
    csharp.Util.ForceRebuildLayoutImmediate(elemsBinder.msgContentVrRtf)
    --对文本的长度做处理，如果太长了，放进下面的scroll里面
    local origin_rtf = elemsBinder.go.transform
    local scroll_rtf = elemsBinder.contentRootRtf.transform
    --判断文本的长度
    local rect = elemsBinder.msgContentVrRtf.rect
    if rect.height > self.max_h then
        elemsBinder.msgContentRtf.transform.parent = scroll_rtf
        elemsBinder.scrollNode:SetActive(true)
        elemsBinder.scrollRect.verticalNormalizedPosition = 1
    else
        elemsBinder.msgContentRtf.transform.parent = origin_rtf
        elemsBinder.scrollNode:SetActive(false)
    end
end

function M:SetNickName(nick_name)
    local elemsBinder = self.elemsBinder
    elemsBinder.nickName.text = nick_name or ""
end

function M:SetActive(flag)
    local elemsBinder = self.elemsBinder
    elemsBinder.go:SetActive(flag)
    self.is_active = flag
end

function M:GetIsActive()
    return self.is_active
end

function M:GetContent()
    local elemsBinder = self.elemsBinder
    return elemsBinder.msgContent.text
end

function M:GetNickName()
    local elemsBinder = self.elemsBinder
    return elemsBinder.nickName.text
end

function M:Destroy()


end

return M