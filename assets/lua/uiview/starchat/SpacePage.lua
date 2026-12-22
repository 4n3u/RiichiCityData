--通讯录
local UIListView = require "UIView/Common/UIListView"
local PageBase   = require "UIView/StarChat/PageBase"
local SpaceItem  = require "UIView/StarChat/SpaceItem"
local M          = class(PageBase)


function M:Init()
    local elemsBinder = self.elemsBinder
    self.data = nil
    self.is_collect = false
    self.checkBinder = CommonHelper.GetUIElemBinder(elemsBinder.spaceItemCheckGo)
    UITools.AddSelfClickHandle(self,elemsBinder.toTopBtn,self.OnClickToTop) 
    UITools.AddSelfClickHandle(self,elemsBinder.collectsBtn,self.OnClickCollects) 
    self.d_list_view = UIListView.new(elemsBinder.spaceListView, self.OnInitSpaceItem, self.OnUpdateSpaceItem, self)
    self.d_list_view:SetItemSizeFun(self.OnSetSpaceItemSize)
    self.d_list_view:AddDragLoad(self.OnDragLoad, -250, self.OnDragToEnd)
    elemsBinder.collectedActive:SetActive(self.is_collect)
    elemsBinder.collectedNormal:SetActive(not self.is_collect)
end

function M:InitEvent()
    Event.AddSelfListener(self, NetEvt.chatRoomLike, self.OnChatRoomLike)
    Event.AddSelfListener(self, NetEvt.chatRoomBlogs, self.OnChatRoomBlogs)
    Event.AddSelfListener(self, NetEvt.chatRoomComment, self.OnChatRoomComment)
    Event.AddSelfListener(self, NetEvt.chatRoomBlogMarkRead, self.OnStarChatBlogReaded)
end

function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:RequestData()
    if self.is_collect then
        self.starChatModel:chatRoomBlogs(true,nil,0,20)
    else
        self.starChatModel:chatRoomBlogs(false,nil,0,20)
    end
end


function M:SetData(data)
    local elemsBinder = self.elemsBinder
    self.data = data
    self.d_list_view:UpdateListData(data)
    elemsBinder.empty.gameObject:SetActive(#data <= 0)
    elemsBinder.toTopBtn:SetActive(#data > 0)
end

function M:OnChatRoomLike(data,req_data)
    if not self.is_active then
        return
    end
    if self.is_collect then
        self.starChatModel:chatRoomBlogs(true,nil,0,20)
    else
        self.d_list_view:ReloadDatas()
    end
end

function M:OnChatRoomComment()
    if not self.is_active then
        return
    end
    self.d_list_view:ReloadDatas()
end

function M:OnStarChatBlogReaded()
    if not self.is_active then
        return
    end
    self.d_list_view:ReloadDatas()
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

function M:OnDragToEnd()
    if self.end_drag_callback then
        self.end_drag_callback(self.parent)
    end
end


function M:OnClickToTop()
    self.d_list_view:ScrollTo(1)
end

function M:OnClickCollects()
    self.is_collect = not self.is_collect
    local elemsBinder = self.elemsBinder
    elemsBinder.collectedActive:SetActive(self.is_collect)
    elemsBinder.collectedNormal:SetActive(not self.is_collect)
    if self.is_collect then
        self.starChatModel:chatRoomBlogs(true,nil,0,20)
    else
        local data = self.starChatModel:GetBlogList()
        self:SetData(data)
    end
    self:UpdateLanguage()
end

function M:OnClickCollect(go,item_info)
    local data = item_info.data
    if data == nil then
        return
    end
    local isLike = (not data.isLike) and 1 or 2
    self.starChatModel:chatRoomLike(data.blogId,isLike)
end

function M:OnClickSpaceItem(go,item_info)

    Event.Brocast(InternalEvt.star_chat_page_open,EnumDefine.StarChatPageType.DynamicPage,item_info.data)
end

function M:OnClickComment(go,item_info)
    
end

function M:OnChatRoomBlogs(_,req_data)
    if req_data.accountIds == nil then 
        if req_data.isLike  then
            --收藏的博客
            local data = self.starChatModel:GetLikeBlogList()
            self:SetData(data)
         else
             local data = self.starChatModel:GetBlogList()
             self:SetData(data)
         end
    end
end

function M:UpdateLanguage()
    local elemsBinder = self.elemsBinder
    if self.is_collect then
        elemsBinder.empty.text = i18NStr.starLink_text_info_no_like_moment
    else
        elemsBinder.empty.text = i18NStr.starLink_text_info_no_moment
    end
end

function M:Destroy()
    self:OnUnInitEvent()
end



return M