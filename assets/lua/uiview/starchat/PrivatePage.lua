--朋友圈
local PageBase   = require "UIView/StarChat/PageBase"
local UIListView = require "UIView/Common/UIListView"
local M          = class(PageBase)


function M:Init()
    local elemsBinder = self.elemsBinder
    self.data = nil
    self.checkBinder = CommonHelper.GetUIElemBinder(elemsBinder.spaceItemCheckGo)
    UITools.AddSelfClickHandle(self,elemsBinder.backBtn,self.OnClickBack) 
    self.d_list_view = UIListView.new(elemsBinder.spaceListView, self.OnInitSpaceItem, self.OnUpdateSpaceItem, self)
    self.d_list_view:SetItemSizeFun(self.OnSetSpaceItemSize)
end

function M:InitEvent()
    Event.AddSelfListener(self, NetEvt.chatRoomBlogs, self.OnChatRoomBlogs) 
    Event.AddSelfListener(self, NetEvt.chatRoomLike, self.OnChatRoomLike)
end

function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:SetData(data)
    self.data = data
    local accountIds = {data.accountId}
    self.starChatModel:chatRoomBlogs(false,accountIds,0,20) 
end

function M:OnChatRoomBlogs(_,req_datas)
    local elemsBinder = self.elemsBinder
    if req_datas.accountIds == nil then
        return
    end
    local private_blog_list = self.starChatModel:GetPrivateBlogList()
    self.d_list_view:UpdateListData(private_blog_list)
    elemsBinder.empty.gameObject:SetActive(#private_blog_list <= 0)
end

function M:OnClickBack()

    self:SetActive(false)
end

function M:OnClickSpaceItem(go,item_info)
    Event.Brocast(InternalEvt.star_chat_page_open,EnumDefine.StarChatPageType.DynamicPage,item_info.data)
end

function M:OnClickCollect(go,item_info)
    local data = item_info.data
    if data == nil then
        return
    end
    local isLike = (not data.isLike) and 1 or 2
    self.starChatModel:chatRoomLike(data.blogId,isLike)
end

function M:OnChatRoomLike(data,req_data)
    
    if not self.is_active then
        return
    end
    self.d_list_view:ReloadDatas()
end

function M:UpdateLanguage()
    local elemsBinder = self.elemsBinder
    elemsBinder.empty.text  = "暂无动态发布"
end

function M:Destroy()
    self:OnUnInitEvent()
end

return M