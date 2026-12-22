local MsgCmp = require "UIView/CustomerSystem/MsgCmp"
local M      = class(MsgCmp)

--消息类型
local MsgType = {
    Normal      = 1, -- 正常聊天
    SystemReply = 2, --系统回复
    SystemTip   = 3, --系统提示
}

function M:Init()
    self.head_spr           = nil
    self.nick_name          = nil
    self.customer_nick_name = nil
    self.customer_head_sprs  = {}
    self.super.Init(self)
end

function M:SetMyChatInfo(nick_name,head_spr)
    self.nick_name = nick_name
    self.head_spr = head_spr
end

function M:GetCustomerHead(header_src)
    if header_src == nil  or header_src == "" then
        return
    end
   local head = self.customer_head_sprs[header_src]
   if head then
      return head
   end
   local head = self.uiResLoaderCmptCache:LoadCustomerHead(header_src)
   self.customer_head_sprs[header_src] = head
   return head
end

function M:GetItemHeight(data)

    local item_height = 0
    if data.type == MsgType.SystemTip then
        item_height = 80
        data.size = {
            eable_limit = false,
            item_height = item_height 
        }
        data.show_msg = data.content
    else
        local checkEle = self.checkEle
        local checkMsgRtf = checkEle.checkMsgRtf
        local msgBgRtf = checkEle.msgBgRtf
        checkEle.checkMsg.text = data.content
        csharp.Util.ForceRebuildLayoutImmediate(checkMsgRtf)
        local checkRect = checkMsgRtf.rect
        local eable_limit = checkRect.size.x >= self.max_width
        checkEle.msgBgEle.enabled = eable_limit
        checkEle.msg.text = data.content
        csharp.Util.ForceRebuildLayoutImmediate(msgBgRtf)
        local msgRect = msgBgRtf.rect
        item_height = msgRect.size.y + self.item_space
        data.size = {
            eable_limit = eable_limit,
            item_height = item_height 
        }
        data.show_msg = data.content
    end
    return item_height
end

function M:OnInitMsgItem(itemGo)
    local item_info             = {}
    local elemsBinder           = CommonHelper.GetUIElemBinder(itemGo)
    local leftBinder            = CommonHelper.GetUIElemBinder(elemsBinder.left)
    local rightBinder           = CommonHelper.GetUIElemBinder(elemsBinder.right)
    local middleBinder          = CommonHelper.GetUIElemBinder(elemsBinder.middle)
    item_info.itemGo            = itemGo
    item_info.elemsBinder       = elemsBinder
    item_info.leftBinder        = leftBinder
    item_info.rightBinder       = rightBinder 
    item_info.middleBinder      = middleBinder
    --右键点击PC
    if self.is_pc then
        local cmpLeft = csharp.EventHandlerComp.GetOrAdd(leftBinder.msgBgRtf.gameObject)
        local cmpRight = csharp.EventHandlerComp.GetOrAdd(rightBinder.msgBgRtf.gameObject)
        cmpLeft.onPointerDown = function(cmp, eventData)
            self:OnPointerDown(eventData,item_info)
        end
        cmpRight.onPointerDown = function(cmp, eventData)
            self:OnPointerDown(eventData,item_info)
        end
    else
        UITools.AddSelfLongPressHandle(self, leftBinder.msgBgRtf.gameObject, self.OnPressMsg, item_info)
        UITools.AddSelfLongPressHandle(self, rightBinder.msgBgRtf.gameObject, self.OnPressMsg, item_info)
    end


     --reg link tag event
    leftBinder.msg.fnOnHrefClick = function(funName,paramStr)
        self:OnClickHrefClick(funName,paramStr)
    end

    rightBinder.msg.fnOnHrefClick = function(funName,paramStr)
        self:OnClickHrefClick(funName,paramStr)
    end
    return item_info
end

function M:OnUpdateMsgItem(item_info, data, data_idx)

    local msg_type = data.type 
    local aimBinder = nil
    local leftBinder = item_info.leftBinder
    local rightBinder = item_info.rightBinder
    local middleBinder = item_info.middleBinder
    local show_nick_name = nil
    local show_head_spr = nil

    if msg_type == MsgType.SystemTip then 
        leftBinder.go:SetActive(false)
        rightBinder.go:SetActive(false)
        middleBinder.go:SetActive(true)    
        aimBinder = middleBinder
    else
        local csr = data.csr[1]
        if csr then
            --对方
            leftBinder.go:SetActive(true)
            rightBinder.go:SetActive(false)
            middleBinder.go:SetActive(false)
            aimBinder = leftBinder
            show_head_spr =  self:GetCustomerHead(csr.avatar)
            show_nick_name = csr.nickname
       else
            rightBinder.go:SetActive(true)
            leftBinder.go:SetActive(false)
            middleBinder.go:SetActive(false)
            aimBinder = rightBinder 
            show_nick_name = self.nick_name
            show_head_spr = self.head_spr
       end
    end

    aimBinder.msg.text = data.show_msg
    if aimBinder.msgEle then
        aimBinder.msgEle.enabled = data.size.eable_limit
    end
    --頭像和暱稱
    if show_head_spr then
        aimBinder.head.sprite = show_head_spr
    end
    if show_nick_name then
        aimBinder.nickName.text = show_nick_name
    end
    --时间
    if aimBinder.time then
        aimBinder.time.text = DateUtil.FormatServerTime(data.createdAt)
    end
end

return M
