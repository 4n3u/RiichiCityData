local M         = class()
local MaxChar   = 100


function M:ctor(go,uiResLoaderCmptCache,parent)
    self.go                   = go
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.parent               = parent
    self.elemsBinder          = CommonHelper.GetUIElemBinder(self.go)
    self.msgInput             = nil
    self.send_callback        = nil
    self.editor_able          = false
    self:Init()
    self:InitEvent()
    self:UpdateLanguage()
end

function M:Init()
    
end

function M:SetEmojiAble(able)
    local elemsBinder = self.elemsBinder 
    elemsBinder.emojiBtn:SetActive(able)
end

function M:SetEditorAble(able)
    self.editor_able = able
end

function M:BindSendCallBack(send_callback)
    self.send_callback = send_callback
end


function M:InitEvent()
    local elemsBinder = self.elemsBinder 
    self.msgInput = elemsBinder.msgInput
    UITools.AddSelfClickHandle(self, elemsBinder.emojiBtn, self.OnClickEmoji)
    UITools.AddSelfClickHandle(self, elemsBinder.sendBtn, self.OnClickSend)
    UITools.AddInputValueChange(self.msgInput.gameObject,function(value)
        self:OnInputValChange()
    end)

    elemsBinder.msgInputEv.luaFunc = function()
        self:OnClickSend()
    end

end

function M:OnInputValChange()
    local msg = self.msgInput.text
    if msg == "" then
        return
    end
    msg = self:FilterEmoji(msg)
    if msg == "" then
        return
    end
    self.msgInput.text = msg
    local char_count,char_idx = self:GetStrByte(msg)
    if char_count > MaxChar then
        local tip = ""
        if LocalizationUtil.GetLanguage() == LanguageType.English then
            tip = string.format(i18NStr.ASSISTANT_TYPE_MAX_1,100)
        else
            tip = string.format(i18NStr.ASSISTANT_TYPE_MAX_1,50)
        end
        CommonHelper.ShowTips(tip)
        --截断50个字符
        local result = utf8.sub(msg, 1, char_idx)
        self.msgInput.text = result
        return
    end    
end

function M:SetActive(flag)
    self.go:SetActive(flag)
end

function M:OnClickEmoji(go)
    local position = go.transform.position
    UIHelper.ShowView(UIViewDef.CustomerEmoji,position,function(idx,char,spr)
        self:PushEmoji(idx,char,spr)
    end)
end

function M:OnClickSend()
    if not self.editor_able then
        return
    end
    local msg = self.msgInput.text
    if msg == "" then
        return
    end
    msg = self:FilterEmoji(msg)
    msg = string.gsub(msg,"️","")
    self.msgInput.text = msg
    if msg ~= "" then
        if self.send_callback then
            self.send_callback(self.parent,msg)
        end
        self.msgInput.text = ""
    end
end

function M:GetMsgInputVal()
    if self.msgInput then
        return self.msgInput.text
    end
    return nil
end

function M:PushEmoji(idx,char,spr)

end

--用一个错误的办法去算一个正确的结果
function M:GetStrByte(str1) 
    local count = 0
    local i = 1 
    local char_count = 0
    while true do 
      local c = string.sub(str1,i,i)
      local b = string.byte(c)
      char_count = char_count + 1
     if b > 128 then
        i = i + 3
        count = count + 2
     else
         i = i + 1
         count = count + 1
     end

     if count > MaxChar then
        break
     end

     if i > #str1 then
         break
     end
    end
    return count,char_count
 end

function M:UpdateLanguage()
    local elemsBinder = self.elemsBinder 
    elemsBinder.sendTxt.text = i18NStr.ASSISTANT_SEND_1
    elemsBinder.msgInput.placeholder.text = i18NStr.ASSISTANT_TYPE_TIPS_1
end

function M:Destroy()
    Event.RemoveSelfListener(self)
end

function M:Reset()

end
function M:is_emoji(codepoint)
    return  (codepoint >= 0x1F600 and codepoint <= 0x1F64F) or      -- Emoticons
            (codepoint >= 0x1F300 and codepoint <= 0x1F5FF) or      -- Miscellaneous Symbols and Pictographs
            (codepoint >= 0x1F680 and codepoint <= 0x1F6FF) or      -- Transport and Map Symbols
            (codepoint >= 0x1F700 and codepoint <= 0x1F77F) or      -- Alchemical Symbols
            (codepoint >= 0x1F780 and codepoint <= 0x1F7FF) or      -- Geometric Shapes Extended
            (codepoint >= 0x1F800 and codepoint <= 0x1F8FF) or      -- Supplemental Arrows-C
            (codepoint >= 0x1F900 and codepoint <= 0x1F9FF) or      -- Supplemental Symbols and Pictographs
            (codepoint >= 0x1FA00 and codepoint <= 0x1FA6F) or      -- Chess Symbols
            (codepoint >= 0x2600 and codepoint <= 0x26FF) or        -- Miscellaneous Symbols
            (codepoint >= 0x2700 and codepoint <= 0x27BF)            -- Dingbats
end

function M:FilterEmoji(str)
    local result = {}
    for _, codepoint in org_utf8.codes(str) do
        if not self:is_emoji(codepoint) then
            table.insert(result, org_utf8.char(codepoint))
        end
    end
    return table.concat(result)
end

return M