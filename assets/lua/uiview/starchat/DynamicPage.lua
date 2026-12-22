--通讯录
local PageBase         = require "UIView/StarChat/PageBase"  
local CommentOptions   = require "UIView/StarChat/CommentOptions"   
local CommentItem      = require "UIView/StarChat/CommentItem" 
local TimerTable       = require "Common/TimerTable"
local M                = class(PageBase)

function M:Init()
    local elemsBinder = self.elemsBinder
    self.data         = nil
    self.commentItems = {}
    self.comment_gos  = {}
    self.timerTable   = TimerTable.new()
    self.delayTimer   = nil
    self.tmpCommentGo = elemsBinder.commentItem
    self.container    = elemsBinder.content
    self.autoReplayTimer = nil
    
    --获取我的昵称
    local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    local user_base_data = playerModel:GetHomeUserBaseData(4)
    self.my_nick_name = user_base_data.nickname
    local spaceEle   = CommonHelper.GetUIElemBinder(elemsBinder.spaceItem)
    self.spaceEle = spaceEle
    UITools.AddSelfClickHandle(self,spaceEle.collectBtn,self.OnClickCollect) 
    UITools.AddSelfClickHandle(self,spaceEle.poster.gameObject,self.OnClickPoster) 
    self.commentOption = CommentOptions.new(elemsBinder.commentSelect,self.uiResLoaderCmptCache,self)
    UITools.AddSelfClickHandle(self,elemsBinder.backBtn,self.OnClickBack) 
    Event.AddSelfListener(self,InternalEvt.star_chat_select_comment,self.OnStarChatSelectComment)
end

function M:InitEvent()
    Event.AddSelfListener(self, NetEvt.chatRoomComment, self.OnChatRoomComment)
    Event.AddSelfListener(self, NetEvt.chatRoomLike, self.OnChatRoomLike)
end

function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:SetData(data)
    self.data = data
    local elemsBinder = self.elemsBinder
    local spaceEle = self.spaceEle
    local roleId = data.roleId
    local isLike = data.isLike
    local addition = isLike and 1 or 0

    spaceEle.tag:SetActive(false)
    spaceEle.unCollect:SetActive(not isLike)
    spaceEle.collected:SetActive(isLike)
    spaceEle.time.text = DateUtil.FormatServerTime(data.publishTime)
    spaceEle.commentNum.text = data.comment
    spaceEle.collectNum.text = 0
    spaceEle.newTag:SetActive(false)
    --标记已读
    if data.isNew then
        self.starChatModel:chatRoomBlogMarkRead({data.blogId})
    end

    --先回收评论内容
    self.commentOption:SetActive(false)

    --publish
    local ad_cfg = self.starChatModel:GetAdCfg(data.accountId)
    if ad_cfg then
        spaceEle.name.text = i18NStr[ad_cfg.name]
        spaceEle.head.sprite = self.uiResLoaderCmptCache:LoadStarLinkHead(ad_cfg.head)
    end

    local blog_cfg = self.starChatModel:GetBlogCfg(data.blogId)
    if blog_cfg then
        local imgs = blog_cfg.Img.img
        local imgCount = #imgs
        spaceEle.msg.text = i18NStr[blog_cfg.textConnect]

        if blog_cfg.address and blog_cfg.address ~= "" then
            spaceEle.ad:SetActive(true)
            spaceEle.address.text = i18NStr[blog_cfg.address]
        else
            spaceEle.ad:SetActive(false)
        end

        if blog_cfg.likesAccount and #blog_cfg.likesAccount > 0 then
            spaceEle.like:SetActive(true)
            spaceEle.likeFriend.text = self.starChatModel:GetLikeNames(blog_cfg.likesAccount)
        else
            spaceEle.like:SetActive(false)
        end

        spaceEle.collectNum.text = "" -- blog_cfg.likesNum + addition

        if imgCount > 0 then
            spaceEle.poster.gameObject:SetActive(true)
            spaceEle.multTag:SetActive(imgCount >= 2)
            local targetSprite = self.uiResLoaderCmptCache:LoadStarLinkPoster(imgs[1])
            local get_w = targetSprite.rect.width
            local get_h = targetSprite.rect.height
            local rix = get_w / get_h  
            local size_w = (get_w * 300) /get_h
            spaceEle.poster.sprite = targetSprite
            spaceEle.posterRtf.sizeDelta = Vector2.New(size_w,300)
        else
            spaceEle.poster.gameObject:SetActive(false)
        end


        --可选评论
        if data.comment <= 0 then 
            local options = {}
            for k,v in pairs(blog_cfg.playerComment or {}) do
                local item = {choose = v.choose,time = v.next[1].time,next = v.next}
                table.insert(options,item)
            end
            self.commentOption:SetActive(true)
            self.commentOption:SetOptions(options)
        end
        
        --添加一系列配置的评论内容
        for k,v in pairs(blog_cfg.comment or {}) do
            local commentItem = self:PushComment()
            commentItem:SetData(v)
            for _,item in pairs(v.next or {}) do
                commentItem:PushReplay(item.accountID,i18NStr[item.say])
            end
        end


        if data.comment >= 1 then
            local comment_data = nil
            for k,v in pairs(blog_cfg.playerComment or {}) do        
                if k == data.comment then
                    comment_data = {choose = v.choose,next = v.next,time = v.next[1].time}
                    break
                end
            end
            local commentItem = self:PushComment()
            commentItem:SetCommentInfo(self.my_nick_name,i18NStr[comment_data.choose])
            commentItem:SetCommentHead(0)

            --补充一条回复
            for k,v in pairs(comment_data.next or {}) do
                commentItem:PushReplay(v.accountID,i18NStr[v.say])
            end

            --这里需要补充一个后续的，评论
            if blog_cfg.subComment and #blog_cfg.subComment > 0 then
                local delay_push_list = {}
                for k,v in pairs(blog_cfg.subComment or {}) do
                    local sub_commentItem = self:PushComment()
                    sub_commentItem:SetData(v)
                    for _,item in pairs(v.next or {}) do
                        sub_commentItem:PushReplay(item.accountID,i18NStr[item.say])
                    end   
                end
            end
        end
    end
end

function M:OnChatRoomComment(data,req_data)
    if req_data == nil then
        return
    end
    local elemsBinder = self.elemsBinder
    local option_data = req_data.option_data
    local commendItem = self:PushComment()
    self.commentOption:SetActive(false)
    commendItem:SetCommentInfo(self.my_nick_name,i18NStr[option_data.choose])
    commendItem:SetCommentHead(0)
    --自动回复
    self.delayTimer = self.timerTable:Append(function ()
        for k,v in pairs(option_data.next or {}) do
            commendItem:PushReplay(v.accountID,i18NStr[v.say])
        end
        csharp.Util.ForceRebuildLayoutImmediate(elemsBinder.content)
        elemsBinder.scrollView.verticalNormalizedPosition = 0
    end,option_data.time,1)

    --当前的博客
    local blog_cfg = self.starChatModel:GetBlogCfg(self.data.blogId)
    --后续评论
    self:PushDelaySubComments(blog_cfg.subComment,true)
end


function M:PushDelaySubComments(_list,copy)
    if #_list <= 0 then
        return
    end

    local list = {}
    if copy then
        for k,v in pairs(_list or {}) do
            table.insert(list,v)
        end
    end
    local elemsBinder = self.elemsBinder
   self.autoReplayTimer = self.timerTable:Append(function ()
        local item = list[1]
        if item then
            table.remove(list,1)
            local commentItem = self:PushComment()
            commentItem:SetData(item)
            for _,v in pairs(item.next or {}) do
                commentItem:PushReplay(v.accountID,i18NStr[v.say])
            end
        else
            self:StopAutoReplayTimer()
        end
        csharp.Util.ForceRebuildLayoutImmediate(elemsBinder.content)
        elemsBinder.scrollView.verticalNormalizedPosition = 0
    end,1,-1)
end


function M:StopAutoReplayTimer()
    if self.autoReplayTimer then
        self.autoReplayTimer:Stop()
        self.autoReplayTimer = nil
    end
end



function M:OnClickCollect()

    local data = self.data
    if data == nil then
        return
    end
    local isLike = (not data.isLike) and 1 or 2
    self.starChatModel:chatRoomLike(data.blogId,isLike)
end

function M:OnClickPoster()
    local data = self.data
    local blog_cfg = self.starChatModel:GetBlogCfg(data.blogId)
    if blog_cfg then
        local imgs = blog_cfg.Img.img
        UIHelper.ShowView(UIViewDef.StarChatImg,imgs)
    end
end

function M:OnChatRoomLike(_,req_data)
    local spaceEle = self.spaceEle
    local data = self.data
    if data == nil then
        return
    end
    local isLike = data.isLike
    local addition = isLike and 1 or 0
    local blog_cfg = self.starChatModel:GetBlogCfg(data.blogId)
    if blog_cfg then
        spaceEle.collectNum.text = ""-- blog_cfg.likesNum +addition
    end
    spaceEle.unCollect:SetActive(not isLike)
    spaceEle.collected:SetActive(isLike)
end
    
function M:OnClickBack()
    for k,v in pairs(self.commentItems or {}) do
        v:Destroy()
    end
    self.commentItems = {}
    self:SetActive(false)
end

function M:OnClickPhoto()

end

function M:OnStarChatSelectComment(idx,option_data)
    
    local data = self.data
    if data == nil then
        return
    end
    local blogId = data.blogId
    self.starChatModel:chatRoomComment(blogId,idx,option_data)
end

--添加一条评论
function M:PushComment()
    local idx = #self.commentItems + 1
    local go = self:GetOrCreateCommentGo(idx)
    local commentCmp = CommentItem.new(go,self.uiResLoaderCmptCache,self)
    table.insert(self.commentItems,commentCmp)
    commentCmp:SetActive(true)
    return commentCmp
end

function M:GetOrCreateCommentGo(idx) 
    local go = self.comment_gos[idx]
    if go == nil then
        go = FunctionUtil.newObject(self.tmpCommentGo,self.container)
    end
    go:SetActive(true)
    return go
end

function M:UpdateLanguage()
    local elemsBinder = self.elemsBinder
    self.commentOption:UpdateLanguage()
    for k,cmp in pairs(self.commentItems or {}) do
        cmp:UpdateLanguage()
    end
end

function M:OnHide()
    if self.delayTimer then
        self.delayTimer:Stop()
        self.delayTimer = nil
    end
    self:StopAutoReplayTimer()
end

function M:Destroy()
    self.commentOption:Destroy()

    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    self:StopAutoReplayTimer()
    for k,cmp in pairs(self.commentItems or {}) do
        cmp:Destroy()
    end
    self:OnUnInitEvent()
end

return M