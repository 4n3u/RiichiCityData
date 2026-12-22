local UIListView = require "UIView/Common/CustomerListView"
local M          = class()
local regColor   = Color.New(52 / 255, 142 / 255, 255 / 255, 1)

function M:ctor(go,uiResLoaderCmptCache,item_space,max_width,parent)
    self.go                   = go
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.parent               = parent
    self.msg_list_view        = nil
    self.datas                = {}
    self.elemsBinder          = CommonHelper.GetUIElemBinder(self.go)
    self.checkEle             = nil
    self.item_space           = item_space
    self.max_width            = max_width
    self.load_callback        = nil
    self.send_callback        = nil
    self.keyword_callback     = nil
    self.rightclick_callback  = nil
    self.end_drag_callback    = nil
    self.editor_able          = false
    self.is_pc                = false
    self.questionEle          = nil
    self:Init()
    self:InitEvent()
    self:UpdateLanguage()
end

function M:Init()
    local elemsBinder = self.elemsBinder
    self.checkEle = CommonHelper.GetUIElemBinder(elemsBinder.checkNode)
    if elemsBinder.checkQuestionNode then
        self.questionEle = CommonHelper.GetUIElemBinder(elemsBinder.checkQuestionNode)
    end
    self.msg_list_view = UIListView.new(elemsBinder.msgListView, self.OnInitMsgItem, self.OnUpdateMsgItem, self)
    self.msg_list_view:SetItemSizeFun(self.OnSetMsgItemSize)
    self.msg_list_view:AddDragLoad(self.OnDragLoad, -250, self.OnDragToEnd)
    self.is_pc = not csharp.Application.isMobilePlatform
end

function M:SetEditorAble(able)
    self.editor_able = able
end

function M:BindLoadCallBack(load_callback)
    self.load_callback = load_callback
end

function M:BindEndDragCallBack(end_drag_callback)
    self.end_drag_callback = end_drag_callback
end

function M:BindKeyWordCallBack(keyword_callback)
    self.keyword_callback = keyword_callback
end

function M:BindRightClickCallBack(rightclick_callback)
    self.rightclick_callback = rightclick_callback
end

function M:InitEvent()
    
end

function M:SetActive(flag)
    self.go:SetActive(flag)
end

function M:SetMsgDatas(datas,use_aim)
    self.datas = datas
    self.msg_list_view:UpdateListData(self.datas)
    if use_aim then
        local cur_val = self.msg_list_view:GetScrollOffset()
        local aim_val = self.msg_list_view:GetScrollOffsetByDataIdx(#datas - 1)
        if aim_val then
            csharp.Util.DOTweenFloatTo(function(x)
              self.msg_list_view:SetScrollOffset(x)
            end,cur_val,aim_val ,0.2)
        else
            self.msg_list_view:ScrollTo(#datas)
        end
    else
        self.msg_list_view:ScrollTo(#datas)
    end
end

function M:LoadMsg(datas,pageCount)

    self.datas = datas
    self.msg_list_view:UpdateListData(self.datas)
    self.msg_list_view:ScrollTo(pageCount)
end

function M:GetItemHeight(data)

    local item_height = 0
    --信息组装
    if data.questions and #data.questions > 0 then
        --问题部分
        local questionEle = self.questionEle
        questionEle.headerContent.text = data.content
        questionEle.bottomContent.text = data.suffixContent
        local bgRtf = questionEle.bgRtf
        local layoutRtf = questionEle.layoutRtf
        --遍历
        local show_msg = data.content
        local end_msg = data.suffixContent
        local questions = "\n"       
        for idx,v in pairs(data.questions or {}) do
            local go = UIHelper.GetChildObj(questionEle.layout.transform, questionEle.quesion, idx)
            local textCmp = go:GetComponent("Text")
            textCmp.text = v.content
            questions = questions..v.content.."\n"
        end
        show_msg = show_msg .. questions .. end_msg
        UIHelper.HideLeftObj(questionEle.layout.transform, #data.questions)
        csharp.Util.ForceRebuildLayoutImmediate(bgRtf)
        local rect = bgRtf.rect
        item_height = rect.size.y + self.item_space
        data.size = {
            eable_limit = false,
            item_height = item_height 
        }
        data.is_qesition = true
        data.show_msg = show_msg
    else
        local checkEle = self.checkEle
        local checkMsgRtf = checkEle.checkMsgRtf
        local msgBgRtf = checkEle.msgBgRtf
        local show_msg = data.content
        checkEle.checkMsg.text = show_msg
        csharp.Util.ForceRebuildLayoutImmediate(checkMsgRtf)
        local checkRect = checkMsgRtf.rect
        local eable_limit = checkRect.size.x >= self.max_width
        checkEle.msgBgEle.enabled = eable_limit
        checkEle.msg.text = show_msg
        csharp.Util.ForceRebuildLayoutImmediate(msgBgRtf)
        local msgRect = msgBgRtf.rect
        item_height = msgRect.size.y + self.item_space
        data.size = {
            eable_limit = eable_limit,
            item_height = item_height 
        }
        data.show_msg = show_msg
        data.is_qesition = false
    end
    return item_height
end

function M:OnSetMsgItemSize(item_data, data, data_idx)
    --获取size
    local item_height = self:GetItemHeight(data)
    item_data.cachedItemSize = item_height
end

function M:OnInitMsgItem(itemGo)
    local item_info             = {}
    local elemsBinder           = CommonHelper.GetUIElemBinder(itemGo)
    local leftBinder            = CommonHelper.GetUIElemBinder(elemsBinder.left)
    local rightBinder           = CommonHelper.GetUIElemBinder(elemsBinder.right)
    local questionBinder        = nil  
    item_info.itemGo            = itemGo
    item_info.elemsBinder       = elemsBinder
    item_info.leftBinder        = leftBinder
    item_info.rightBinder       = rightBinder 
    if leftBinder.questionNode then
        questionBinder = CommonHelper.GetUIElemBinder(leftBinder.questionNode)
        item_info.questionBinder = questionBinder
    end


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

        if questionBinder then
            local quesLeft = csharp.EventHandlerComp.GetOrAdd(questionBinder.bgRtf.gameObject)
            quesLeft.onPointerDown = function(cmp, eventData)
                self:OnPointerDown(eventData,item_info)
            end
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
    local questionBinder = item_info.questionBinder
    if data.isSelf then
        rightBinder.go:SetActive(true)
        leftBinder.go:SetActive(false)
        aimBinder = rightBinder
    else 
        leftBinder.go:SetActive(true)
        if data.is_qesition then
            questionBinder.go:SetActive(true)
            leftBinder.msgBg:SetActive(false)
        else
            questionBinder.go:SetActive(false)
            leftBinder.msgBg:SetActive(true)
        end
        rightBinder.go:SetActive(false)
        aimBinder = leftBinder
    end

    aimBinder.time.text = DateUtil.FormatServerTime(data.createdAt)
    aimBinder.msgEle.enabled = data.size.eable_limit

    --注册问题
    if not data.isSelf then
        if data.is_qesition then
            questionBinder.headerContent.text = data.content
            for idx,v in pairs(data.questions or {}) do
                local go = UIHelper.GetChildObj(questionBinder.layout.transform, questionBinder.quesion, idx)
                local textCmp = go:GetComponent("Text")
                textCmp.text = v.content
                UITools.RemoveSelfClickHandle(self, go.gameObject)
                UITools.AddSelfClickHandle(self, go.gameObject, self.OnClickRegTxt,item_info,idx)
            end
            UIHelper.HideLeftObj(questionBinder.layout.transform, #data.questions)
            questionBinder.bottomContent.text = data.suffixContent
        else
            aimBinder.msg.text = data.show_msg
        end
    else
        aimBinder.msg.text = data.show_msg
    end
end

function M:OnDragLoad()
    --开始加载----
    if not self.editor_able then
        return
    end
    local count = #self.datas
    local last_data = self.datas[1]
    if self.load_callback then
        self.load_callback(self.parent,count,last_data.id)
    end
end

function M:OnPointerDown(eventData,item_info)
    if self.rightclick_callback and tostring(eventData.button) == "Right" then
        local data = item_info.data
        self.rightclick_callback(self.parent,eventData.position,data.show_msg)
    end
end

function M:OnDragToEnd()
    if self.end_drag_callback then
        self.end_drag_callback(self.parent)
    end
end

function M:OnClickRegTxt(go,item_info,idx)

    if not self.editor_able then
        return
    end
    if item_info == nil then
        return
    end
    local data = item_info.data
    if data == nil then
        return
    end
    local questions = data.questions
    local arg = questions[idx]
    if self.keyword_callback then
        self.keyword_callback(self.parent,arg.content,data,arg.id)
    end
end

function M:OnClickHrefClick(funName,paramStr)
    -- <color=#feb947>牌</color>包括<color=#2B91FF><link=Url,https://www.baidu.com>百度</link></color>
    -- <color=#feb947>牌</color>包括<color=#2B91FF><link=System,6>队长组手</link></color>
    -- <color=#feb947>牌</color>包括<color=#2B91FF><link=Email,2577388057@qq.com>2577388057@qq.com</link></color>
    if funName == "Url" then
        CommonHelper.OpenURL(paramStr)
    elseif funName == "Email" then
        csharp.NativeBridge.CopyTextToClipboard(paramStr)
        CommonHelper.ShowTips(i18NStr.CONTACT_COPY_TIPS)
        local has_discord1 = string.match(paramStr, "discord") 
        local has_discord2 = string.match(paramStr, "Discord") 
        if has_discord1 or has_discord2 then
            CommonHelper.GameFlowLog("common_online_assistant_jump_copy_click",2)
        else
            CommonHelper.GameFlowLog("common_online_assistant_jump_copy_click",1)
        end
        
    elseif funName == "System" then
        --Temporary processing, then go to RouterHelper
        if paramStr then
            local id = tonumber(paramStr)
            if id == 5 then --福利
                UIHelper.ShowView(UIViewDef.MoneyBanking, EnumDefine.storeFirst.welfare)
                CommonHelper.GameFlowLog("common_online_assistant_jump_system_click",1)
            end
            if id == 6 then --队长组手
                UIHelper.ShowView(UIViewDef.CustomerService)
                CommonHelper.GameFlowLog("common_online_assistant_jump_system_click",2)
            end
        end
    end
end

function M:OnPressMsg(go,item_info)
    if not self.editor_able then
        return
    end
    local data = item_info.data
    if data == nil then
        return
    end
    local msg = data.show_msg
    csharp.NativeBridge.CopyTextToClipboard(msg)
    CommonHelper.ShowTips(i18NStr.CONTACT_COPY_TIPS)
end

function M:UpdateLanguage()
    
end

function M:Destroy()

end

return M