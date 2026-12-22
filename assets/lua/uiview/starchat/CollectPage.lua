--收藏
local PageBase   = require "UIView/StarChat/PageBase"
local UIListView = require "UIView/Common/UIListView"
local M          = class(PageBase)


function M:Init()
    local elemsBinder = self.elemsBinder
    self.data = nil
    UITools.AddSelfClickHandle(self,elemsBinder.backBtn,self.OnClickBack) 
    self.d_list_view = UIListView.new(elemsBinder.spaceListView, self.OnInitSpaceItem, self.OnUpdateSpaceItem, self)
    self.d_list_view:SetItemSizeFun(self.OnSetSpaceItemSize)
end

function M:InitEvent()

    Event.AddSelfListener(self, NetEvt.chatRoomLike, self.OnChatRoomLike)
end

function M:SetData(data)
    local elemsBinder = self.elemsBinder
    self.data = data
    self.d_list_view:UpdateListData(data)
    elemsBinder.empty.gameObject:SetActive(#data <= 0)
    elemsBinder.toTopBtn:SetActive(#data > 0)
end

function M:OnClickBack()
    self:SetActive(false)
end

function M:OnClickSpaceItem(go,item_info)
    Event.Brocast(InternalEvt.star_chat_page_open,EnumDefine.StarChatPageType.DynamicPage,item_info.data)
end

function M:OnClickComment(go,item_info)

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
    self.d_list_view:ReloadDatas(data)
end


function M:UpdateLanguage()
    local elemsBinder = self.elemsBinder
    elemsBinder.empty.text  = "暂无点赞动态"
end

function M:Destroy()

end

return M