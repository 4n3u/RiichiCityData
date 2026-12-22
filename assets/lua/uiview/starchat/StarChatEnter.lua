--星辰群聊入口
local M             = class()

function M:ctor(go,uiResLoaderCmptCache,parent)
    self.go                   = go
    self.starChatModel        = GameModules.ModelMgr:GetModel(EModelType.StarChatModel)
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.parent               = parent
    self.elemsBinder          = CommonHelper.GetUIElemBinder(self.go)
    self.display_cor          = nil
    self.last_key             = ""
    self.phone2Spr            = self.elemsBinder.phone2:GetComponent("Image")
    self.pinkImg              = self.elemsBinder.pinkImg
    self.blueSpr  = self.elemsBinder.blueImg.sprite
    self.pinkSpr  = self.elemsBinder.pinkImg.sprite
end

function M:Update(is_play_anim)
    local elemsBinder = self.elemsBinder
    local b_list = self.starChatModel:GetBirthRoleList()
    local n_list = self.starChatModel:GetNoticeRoleList()
    local red_point = self.starChatModel:GetHasMsgNotice()
    if is_play_anim then
        self:SetMsgInfo(b_list,n_list)
    else
        if #n_list > 0 or red_point then
            if #n_list <= 0 and #b_list > 0 and (not red_point) then
                --只有生日
                self.phone2Spr.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("StarChatEnter","icon_iphone_a")
                self.pinkImg.sprite = self.blueSpr
                self.phone2Spr:SetNativeSize()
                elemsBinder.animator:Play("StarChatBtn_None")
            else
                --其他
                self.phone2Spr.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("StarChatEnter","icon_iphone_l")
                self.pinkImg.sprite = self.pinkSpr
                self.phone2Spr:SetNativeSize()
                elemsBinder.animator:Play("StarChatBtn_Tip")
            end
        else
            elemsBinder.animator:Play("StarChatBtn_None")
        end
    end
end

function M:SetMsgInfo(b_list,n_list)
    local elemsBinder = self.elemsBinder
    local has_msg = #n_list > 0 
    local has_bd  = #b_list > 0 
    if has_bd and has_msg then
        self.phone2Spr.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("StarChatEnter","icon_iphone_l")
        self.phone2Spr:SetNativeSize()
        self.pinkImg.sprite = self.pinkSpr
        self:StopDisplayCor()
        self.display_cor = coroutine.start(self.DisplayCor1, self,b_list[1],n_list[1])
    elseif has_bd then
        self.phone2Spr.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("StarChatEnter","icon_iphone_a")
        self.phone2Spr:SetNativeSize()
        self.pinkImg.sprite = self.blueSpr
        self:StopDisplayCor()
        self.display_cor = coroutine.start(self.DisplayCor2, self,b_list[1])
    elseif has_msg then
        self.phone2Spr.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("StarChatEnter","icon_iphone_l")
        self.phone2Spr:SetNativeSize()
        self.pinkImg.sprite = self.pinkSpr
        self:StopDisplayCor()
        self.display_cor = coroutine.start(self.DisplayCor3, self,n_list[1])
    else
        self.phone2Spr.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("StarChatEnter","icon_iphone_l")
        self.pinkImg.sprite = self.pinkSpr
        self.phone2Spr:SetNativeSize()
        self:StopDisplayCor()
        elemsBinder.animator:Play("StarChatBtn_None")
    end
end

function M:DisplayCor1(id1,id2)
    local elemsBinder = self.elemsBinder
    self:SetRoleBirth(id1)
    coroutine.wait(2)
    self:SetRoleNotice(id2)
    coroutine.wait(2)
    elemsBinder.animator:Play("StarChatBtn_Close")
    coroutine.wait(1)
    elemsBinder.animator:Play("StarChatBtn_Tip")
end

function M:DisplayCor2(id1)
    local elemsBinder = self.elemsBinder
    self:SetRoleBirth(id1)
    coroutine.wait(2)
    elemsBinder.animator:Play("StarChatBtn_Close")
    coroutine.wait(1)
    elemsBinder.animator:Play("StarChatBtn_None")
end

function M:DisplayCor3(id1)
    local elemsBinder = self.elemsBinder
    self:SetRoleNotice(id1)
    coroutine.wait(2)
    elemsBinder.animator:Play("StarChatBtn_Close")
    coroutine.wait(1)
    elemsBinder.animator:Play("StarChatBtn_Tip")
end

function M:SetRoleBirth(id)
    local elemsBinder = self.elemsBinder
    elemsBinder.btn.targetGraphic = elemsBinder.pinkImg
    local ad_cfg = self.starChatModel:GetAdCfg(id)
    if ad_cfg then
        elemsBinder.head.sprite = self.uiResLoaderCmptCache:LoadStarLinkHead(ad_cfg.head)
    end
    elemsBinder.msg.text = i18NStr.starlink_tips_2
    elemsBinder.animator:Play("")
    elemsBinder.animator:Play("StarChatBtn_Open")
    self.last_key = "starlink_tips_2"
end

function M:SetRoleNotice(id)
    local elemsBinder = self.elemsBinder
    elemsBinder.btn.targetGraphic = elemsBinder.pinkImg
    local ad_cfg = self.starChatModel:GetAdCfg(id)
    if ad_cfg then
        elemsBinder.head.sprite = self.uiResLoaderCmptCache:LoadStarLinkHead(ad_cfg.head)
    end
    elemsBinder.msg.text = i18NStr.starlink_tips_1
    elemsBinder.animator:Play("")
    elemsBinder.animator:Play("StarChatBtn_Open")
    self.last_key = "starlink_tips_1"
end

function M:SetActive(flag)
    self.go:SetActive(flag)
end


function M:StopCountTimer()
    if self.count_timer then
        self.count_timer:Stop()
        self.count_timer = nil
    end
end

function M:StopDisplayCor()
    if self.display_cor ~= nil then
        coroutine.stop(self.display_cor)
        self.display_cor = nil
    end
end

function M:Destroy()
    self:StopDisplayCor()
end

function M:UpdateLanguage()
   local elemsBinder = self.elemsBinder
   if self.last_key ~= "" then
      elemsBinder.msg.text = i18NStr[self.last_key]
   end
end

return M