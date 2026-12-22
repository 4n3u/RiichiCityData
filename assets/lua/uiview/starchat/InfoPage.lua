--个人主页
local SimpleListView = require "UIView.Common.SimpleListView"
local PageBase       = require "UIView/StarChat/PageBase"
local M              = class(PageBase)
local BdayActive     = Color.New(245 / 255,110 / 255,150 / 255,1)
local BdayNormal     = Color.New(163 / 255,190 / 255,204 / 255,1)


function M:Init()
    self.data = nil
    self.head_spr_name = nil
    self.is_group = false
    self.is_top_editor = false
    local elemsBinder = self.elemsBinder
    self.story_list_view = SimpleListView.new(elemsBinder.content, elemsBinder.storyItem, self.OnInitStoryItem, self.OnUpdateStoryItem, self)
    self.group_list_view = SimpleListView.new(elemsBinder.content2, elemsBinder.groupItem, self.OnInitGroupItem, self.OnUpdateGroupItem, self)
end

function M:InitEvent()
    local elemsBinder = self.elemsBinder
    UITools.AddSelfClickHandle(self,elemsBinder.backBtn,self.OnClickBack) 
    UITools.AddSelfClickHandle(self,elemsBinder.photoBtn,self.OnClickPhoto)
    UITools.AddSelfClickHandle(self,elemsBinder.collectTag,self.OnClickCollectTag)
    UITools.AddSelfClickHandle(self,elemsBinder.head.gameObject,self.OnClickHead)
    Event.AddSelfListener(self, NetEvt.chatRoomTop, self.OnChatRoomTop)
    Event.AddSelfListener(self, NetEvt.chatRoomStories, self.OnChatRoomStories)
    
end

function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnInitStoryItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.playBtn, self.OnClickPlay, item_info)
    UITools.AddSelfClickHandle(self, elemsBinder.mask, self.OnClickStoryMask, item_info)
end

function M:OnUpdateStoryItem(item_info, data, data_idx)
    local ele = item_info.elemsBinder
    local file_name = "story_"..data
    local is_unlock = self.starChatModel:IsUnlockStory(data)
    local story_cfg = Configuration.GetStoryConfig(file_name)
    if story_cfg then
        local title = story_cfg.title
        ele.title.text = i18NStr[title]
    else
        ele.title.text = data
    end
    ele.chapter.text = string.format("%02d",data_idx)
    if is_unlock then
        ele.mask:SetActive(false)
    else
        ele.mask:SetActive(true)
        ele.unLockTxt.text = i18NStr[story_cfg.lock or ""]
    end
end

function M:OnClickPlay(go,item_info)
    local data = item_info.data
    local file_name = "story_"..data
    CommonHelper.PlayStoryByFileName(file_name,nil,true)
end

function M:OnClickStoryMask(go,item_info)
    local data = item_info.data
    local file_name = "story_"..data
    local story_cfg = Configuration.GetStoryConfig(file_name)
    if story_cfg then
        local msg = i18NStr[story_cfg.lock or ""]
        CommonHelper.ShowTips(msg)
    end
end

function M:OnInitGroupItem(item_info)
    
end

function M:OnUpdateGroupItem(item_info, data, data_idx)
    
    local ele = item_info.elemsBinder
    ele.name.text = i18NStr[data.name]
    ele.head.sprite = self.uiResLoaderCmptCache:LoadStarLinkHead(data.head)  
end

function M:OnClickBack()
    CommonHelper.GameFlowLog("starLink_account_btn_back_click",nil,nil,self.data.accountId)
    self:SetActive(false)
end

function M:OnClickPhoto()

    Event.Brocast(InternalEvt.star_chat_page_open,EnumDefine.StarChatPageType.PrivatePage,self.data)
end

function M:SetData(data,is_group)
    local elemsBinder = self.elemsBinder
    self.is_group = is_group
    self.data = data
    self.is_top_editor = false
    CommonHelper.GameFlowLog("starLink_account_display",nil,nil,data.accountId)
    elemsBinder.scrollView.verticalNormalizedPosition = 1
    if is_group then
        --群聊
        elemsBinder.storyNode:SetActive(false)
        elemsBinder.groupNode:SetActive(true)
        elemsBinder.extNode:SetActive(false)

        local group_cfg = self.starChatModel:GetGroupCfg(data.accountId)
        if group_cfg then
            elemsBinder.topActive:SetActive(data.isTop)
            elemsBinder.topNormal:SetActive(not data.isTop)
            elemsBinder.name.text = i18NStr[group_cfg.name]
            elemsBinder.birthDayNode:SetActive(false)
            elemsBinder.storyNode:SetActive(false)
            elemsBinder.groupNode:SetActive(true)
            elemsBinder.head.sprite = self.uiResLoaderCmptCache:LoadStarLinkHead(group_cfg.head)
            elemsBinder.poster.sprite = self.uiResLoaderCmptCache:LoadStarLinkBg(group_cfg.bg)
            elemsBinder.desc.text = i18NStr[group_cfg.sign]
            local roles = group_cfg.accountID

            local list_data = {}
            for k,v in pairs(roles or {}) do
                local ad_cfg = self.starChatModel:GetAdCfg(v)
                if ad_cfg then
                    local item = {name = ad_cfg.name,head = ad_cfg.head}
                    table.insert(list_data,item)
                end
            end

            self.group_list_view:UpdateListData(list_data)
            self.head_spr_name = group_cfg.head
        end

    else
        elemsBinder.storyNode:SetActive(true)
        elemsBinder.groupNode:SetActive(false)
        elemsBinder.topActive:SetActive(data.isTop)
        elemsBinder.topNormal:SetActive(not data.isTop)
        elemsBinder.extNode:SetActive(true)
        
        local ad_cfg = self.starChatModel:GetAdCfg(data.accountId)
        if ad_cfg then
            elemsBinder.name.text = i18NStr[ad_cfg.name]
            local roleInfo = data.role
            local roleId = data.roleId
            local bday,in_today,in_this_week = self.starChatModel:GetBirthday(roleId)
            if in_today then
                elemsBinder.birthDayNode:SetActive(true)
                elemsBinder.birthDayNormal:SetActive(false)
                elemsBinder.birthDayActive:SetActive(true)
                elemsBinder.bTime.color = BdayActive
            elseif in_this_week then
                elemsBinder.birthDayNode:SetActive(true)
                elemsBinder.birthDayNormal:SetActive(true)
                elemsBinder.birthDayActive:SetActive(false)
                elemsBinder.bTime.color = BdayNormal
            else
                elemsBinder.birthDayNode:SetActive(false)
            end
            local feelLevel = self.starChatModel:GetCurFeelLevel(roleInfo.feelValue,roleInfo.isAwaken,roleInfo.oathValue)
            elemsBinder.feelNormal:SetActive(not roleInfo.isAwaken)
            elemsBinder.feelAwake:SetActive(roleInfo.isAwaken)
            elemsBinder.feelVal.text = feelLevel
            elemsBinder.bTime.text = bday
            elemsBinder.desc.text = i18NStr[ad_cfg.sign]
            elemsBinder.head.sprite = self.uiResLoaderCmptCache:LoadStarLinkHead(ad_cfg.head)
            elemsBinder.poster.sprite = self.uiResLoaderCmptCache:LoadStarLinkBg(ad_cfg.bg)
            self.head_spr_name = ad_cfg.head
            local role_cfg = Configuration.role_config[ad_cfg.roleID]
            if role_cfg then
                elemsBinder.tag.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("StarChatInfo","center_piyolist_item1_chess_logo_"..role_cfg.camp)
                elemsBinder.tag:SetNativeSize()
            end
            --故事列表
            self.story_list_view:UpdateListData(ad_cfg.story)
            csharp.Util.ForceRebuildLayoutImmediate(elemsBinder.storyNodeRtf)
        end
    end
    self.starChatModel:chatRoomStories(data.accountId)
end

function M:GetOuterUV(sprite)
    
    local texturePixelRect = sprite.textureRect
    local texWidth = sprite.texture.width
    local texHeight = sprite.texture.height
    local uvLeft = texturePixelRect.x / texWidth
    local uvRight = (texturePixelRect.x + texturePixelRect.width) / texWidth
    local uvTop = (texHeight - texturePixelRect.y) / texHeight
    local uvBottom = (texHeight - (texturePixelRect.y + texturePixelRect.height)) / texHeight
    return Vector4.New(uvLeft, uvBottom, uvRight, uvTop)
end

function M:ConvertOuterUVToUVSize(outerUV)
    local uvWidth = outerUV.z - outerUV.x;
    local uvHeight = outerUV.w - outerUV.y;
    return Vector4.New(outerUV.x, outerUV.y, uvWidth, uvHeight)
end

function M:OnClickCollectTag()
    local data = self.data
    if data == nil then
        return
    end
    if not data.isTop then
        CommonHelper.GameFlowLog("starLink_account_btn_top_click",nil,nil,self.data.accountId)
    else
        CommonHelper.GameFlowLog("starLink_account_btn_top_cancel_click",nil,nil,self.data.accountId)
    end
    self.starChatModel:chatRoomTop(data.accountId,not data.isTop)
end

function M:OnClickHead(go)
    UIHelper.ShowView(UIViewDef.StarChatImg,{self.head_spr_name},true)
end

function M:OnChatRoomTop(_,req_data)
    local elemsBinder = self.elemsBinder
    if req_data then
        local isTop = req_data.isTop
        elemsBinder.topActive:SetActive(isTop)
        elemsBinder.topNormal:SetActive(not isTop)
        self.data.isTop = isTop
        local msg = i18NStr.starLink_text_info_untop
        if isTop then
            msg = i18NStr.starLink_text_info_top
            --取消置顶
        end
        CommonHelper.ShowTips(msg)
        self.is_top_editor  = true
    end
   
end

function M:OnChatRoomStories(_,req_data)
    self.story_list_view:ReloadDatas()
end

function M:UpdateLanguage()
    local elemsBinder = self.elemsBinder
    elemsBinder.storyTitle.text = i18NStr.starlink_text_story_menu
    elemsBinder.groupTitle.text = i18NStr.starlink_text_member_menu
end

function M:OnHide()
    if self.is_top_editor then
        self.starChatModel:chatRoomChatList(nil,0,80,self.data.accountId)    
    end
end

function M:Destroy()
    self:OnUnInitEvent()
end

return M