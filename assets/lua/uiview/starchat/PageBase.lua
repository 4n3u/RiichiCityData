local M  = class()
local StarChatPageType   = EnumDefine.StarChatPageType
function M:ctor(go,uiResLoaderCmptCache,parent)
    self.go                   = go
    self.transform            = go.transform
    self.parent               = parent
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.is_active            = false
    self.elemsBinder          = CommonHelper.GetUIElemBinder(self.go)
    self.starChatModel        = GameModules.ModelMgr:GetModel(EModelType.StarChatModel)
    self.playerModel          = GameModules.ModelMgr:GetModel(EModelType.Player)
    self.freeContainer        = nil
    self.phoneContainer       = nil
    self:Init()
    self:InitEvent()
    self:UpdateLanguage()
end

function M:Init()
    

end

function M:RequestData()
    
end

function M:SetContainer(free_root,phone_root)
    self.freeContainer = free_root
    self.phoneContainer = phone_root
end

function M:InitEvent()
    
end

function M:GetPlayerNickName()
    local nick_name = self.playerModel:GetNickName()
    return nick_name
end

function M:OnSetSpaceItemSize(item_data, data, data_idx)    
    local item_heigh = self:GetSpaceItemSize(data)
    item_data.cachedItemSize = item_heigh
end

function M:GetSpaceItemSize(data)
    local checkBinder = self.checkBinder
    local blog_cfg = self.starChatModel:GetBlogCfg(data.blogId)
    if blog_cfg then
        local imgs = blog_cfg.Img.img
        local imgCount = #imgs
        checkBinder.msg.text = i18NStr[blog_cfg.textConnect]
        if imgCount > 0 then
            checkBinder.poster.gameObject:SetActive(true)
        else
            checkBinder.poster.gameObject:SetActive(false)
        end
    end
    local itemRtf = checkBinder.rtf
    csharp.Util.ForceRebuildLayoutImmediate(itemRtf)
    local rect = itemRtf.rect
    return rect.size.y
end

function M:OnInitSpaceItem(itemGo)
    local item_info = {}
    local elemsBinder = CommonHelper.GetUIElemBinder(itemGo)
    item_info.elemsBinder = elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.go, self.OnClickSpaceItem, item_info)
    UITools.AddSelfClickHandle(self, elemsBinder.head.gameObject, self.OnClickHead, item_info)
    UITools.AddSelfClickHandle(self, elemsBinder.commentBtn, self.OnClickComment, item_info)
    UITools.AddSelfClickHandle(self, elemsBinder.collectBtn, self.OnClickCollect, item_info)
    UITools.AddSelfClickHandle(self, elemsBinder.poster.gameObject, self.OnClickPoster, item_info)
    return item_info
end

function M:OnUpdateSpaceItem(item_info, data, data_idx)
    local ele = item_info.elemsBinder 
    local roleId = data.roleId
    local isLike = data.isLike
    local likeAddition = isLike and 1 or 0
    local commentAddition = data.comment ~= 0 and 1 or 0 --是否已经评论了
    local ad_cfg = self.starChatModel:GetAdCfg(data.accountId)
    if ad_cfg then
        ele.name.text = i18NStr[ad_cfg.name]
        ele.head.sprite = self.uiResLoaderCmptCache:LoadStarLinkHead(ad_cfg.head)
    end
    
    local is_new = data.isNew 
    if is_new == nil then
        is_new = false
    end
    ele.unCollect:SetActive(not isLike)
    ele.collected:SetActive(isLike)
    ele.commentRed:SetActive(commentAddition <= 0)
    ele.time.text = DateUtil.FormatServerTime(data.publishTime)
    ele.newTag:SetActive(is_new)

    local blog_cfg = self.starChatModel:GetBlogCfg(data.blogId)
    if blog_cfg then
        local imgs = blog_cfg.Img.img
        local imgCount = #imgs
        ele.msg.text = i18NStr[blog_cfg.textConnect]

        if blog_cfg.address and blog_cfg.address ~= "" then
            ele.ad:SetActive(true)
            ele.address.text = i18NStr[blog_cfg.address]
        else
            ele.ad:SetActive(false)
        end

        if blog_cfg.likesAccount and #blog_cfg.likesAccount > 0 then
            ele.like:SetActive(true)
            ele.likeFriend.text = self.starChatModel:GetLikeNames(blog_cfg.likesAccount)
        else
            ele.like:SetActive(false)
        end
        ele.collectNum.text = ""
        ele.commentNum.text = self.starChatModel:GetCommendCountByBlogId(data.blogId,data.comment)
        if imgCount > 0 then
            ele.poster.gameObject:SetActive(true)
            ele.multTag:SetActive(imgCount >= 2)
            --图片
            local targetSprite = self.uiResLoaderCmptCache:LoadStarLinkPoster(imgs[1])
            local get_w = targetSprite.rect.width
            local get_h = targetSprite.rect.height
            local rix = get_w / get_h  
            local size_w = (get_w * 300) /get_h
            ele.poster.sprite = targetSprite
            ele.posterRtf.sizeDelta = Vector2.New(size_w,300)
        else
            ele.poster.gameObject:SetActive(false)
        end
    end
end

function M:OnClickPoster(go,item_info)
    
    local data = item_info.data
    if data == nil then
        return
    end
    local blog_cfg = self.starChatModel:GetBlogCfg(data.blogId)
    if blog_cfg then
        local imgs = blog_cfg.Img.img
        UIHelper.ShowView(UIViewDef.StarChatImg,imgs)
    end
end

function M:SetActive(flag)
    self.go:SetActive(flag)
    self.is_active = flag
    if flag then
        self.transform.parent = self.freeContainer
        self.transform.parent = self.phoneContainer
    else
        self:OnHide()
    end
end

function M:OnHide()

end

function M:IsActive()
    return self.is_active
end

function M:GetSprite(spr_name)
    

end

function M:OnClickHead(go,item_info)
    local data = item_info.data
    local send_data =  self.starChatModel:GetAdByAccountId(data.accountId)
    Event.Brocast(InternalEvt.star_chat_page_open,StarChatPageType.InfoPage,send_data,false)
end


function M:UpdateLanguage()
    
end



return  M