
local M = class()


local Ann35StoryStatus = {
    Invisible = 0, --不可见
    Lock      = 1, --未解锁
    Todo      = 2, --未完成
    Finish    = 3, --已完成
    Receive   = 4, --已领取
}


function M:ctor(go,uiResLoaderCmptCache,parent)
    self.go                   = go
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.parent               = parent
    self.aim_item_id          = 0
    self.data                 = nil
    self.elemsBinder          = CommonHelper.GetUIElemBinder(self.go)
    self:Init()
    self:InitEvent()
end

function M:Init()

end

function M:InitEvent()
    local elemsBinder = self.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.playBtn, self.OnClickPlay)
    UITools.AddSelfClickHandle(self, elemsBinder.frame, self.OnClickGoods)
end

function M:SetPos(pos)
    self.go.transform.position = pos
end

function M:SetData(data)
    self.data = data
    local elemsBinder = self.elemsBinder
    -- 剧情
    local story_cfg = Configuration.GetStoryConfig(data.story)
    if story_cfg then
        elemsBinder.title.text   = i18NStr[story_cfg.title]
        elemsBinder.chapter.text = "Chapter-"..math.floor(data.id)
        elemsBinder.desc.text    = i18NStr[data.story_desc]
        elemsBinder.poster.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Anniversary35rdStory",data.big_icon)
    end
    --道具
    local award = data.awardList[1]
    local item_id = award.itemId
    local item_cfg = Configuration.item_config[item_id]
    if item_cfg then
        elemsBinder.number.text = award.count
        if item_cfg then
            self.aim_item_id = item_id
            elemsBinder.frame:SetActive(true)
            if item_cfg.type == EnumDefine.ItemType.AvatarFrame then
                elemsBinder.avatar:SetActive(true)
                elemsBinder.icon.gameObject:SetActive(false)
                CommonHelper.SetAvatarFrame(item_id,elemsBinder.avatar.transform)
            else
                elemsBinder.avatar:SetActive(false)
                elemsBinder.icon.gameObject:SetActive(true)
                elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
                elemsBinder.icon:SetNativeSize()
            end
            elemsBinder.mask:SetActive(data.status == Ann35StoryStatus.Receive)
        else
            self.aim_item_id = 0
            elemsBinder.frame:SetActive(false)
        end
    end
end

function M:SetActive(flag)
    self.go:SetActive(flag)
end

function M:GetId()
    if self.data == nil then
        return nil
    end
    return self.data.id
end

function M:OnClickPlay(go)
    if self.data == nil then
        return
    end
    CommonHelper.PlayStoryByFileName(self.data.story,function (chapter_id,is_skip)
        self.parent:StoryPlayDone(chapter_id,self.data.id,is_skip)
    end,true)
end

function M:OnClickGoods(go)

    if self.aim_item_id == 0 then
        return
    end

    --可领取
    if self.data.status == Ann35StoryStatus.Finish then
        self.parent:ReceivedAward(self.data.id)
        return 
    end
    local id = self.aim_item_id
    local num = 1
    local pos =  go.transform.position
    pos.y = pos.y - 0.05
    UIHelper.ShowView(UIViewDef.ItemTips, {itemID = id, num = num == nil and 1 or num},pos)
end


function M:UpdateLanguage()
    
end

function M:Destroy()
    


end

return M