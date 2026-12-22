local AdBookPage         = require "UIView/StarChat/AdBookPage"
local M                  = class(AdBookPage)
local StarChatPageType   = EnumDefine.StarChatPageType

function M:RequestData()
    self.starChatModel:chatRoomGroupList(nil,0,80) 
end

function M:InitEvent()
    Event.AddSelfListener(self, NetEvt.chatRoomGroupList, self.OnChatRoomGroupList)
    Event.AddSelfListener(self, NetEvt.chatRoomTop, self.OnChatRoomTop)
    
end

function M:SetData(data)
    self.data = data
    self.list_view:UpdateListData(data) 
end



function M:OnUpdateAdItem(item_info, data, data_idx)
    local ele = item_info.elemsBinder
    local gp_cfg = self.starChatModel:GetGroupCfg(data.accountId)
    if gp_cfg then
        ele.name.text =  i18NStr[gp_cfg.name]
        ele.head.sprite = self.uiResLoaderCmptCache:LoadStarLinkHead(gp_cfg.head)
    end
    ele.tag:SetActive(data.isTop)
    ele.unTag:SetActive(not data.isTop)
    ele.redPoint:SetActive(data.redPoint)
    ele.recentMsg.text = self:GetRecentMsg(data)
end

function M:OnChatRoomGroupList(data,req_data)
    local group_list = self.starChatModel:GetGroupList()
    self:SetData(group_list)
end

function M:OnChatRoomTop()
    self.list_view:ReloadDatas()
end

function M:OnClickAdHead(go,item_info)
    local data = item_info.data
    Event.Brocast(InternalEvt.star_chat_page_open,StarChatPageType.InfoPage,data,true)
end


function M:OnClickAdItem(go,item_info)
    local data = item_info.data
    if data.redPoint then
        CommonHelper.GameFlowLog("starLink_collection_trigger",nil,nil,data.currentEventID)
    end
    Event.Brocast(InternalEvt.star_chat_page_open,StarChatPageType.ChatMsgPage,data,true)
end

return M