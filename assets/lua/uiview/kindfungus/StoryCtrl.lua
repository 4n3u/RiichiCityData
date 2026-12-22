local M = class()

function M:ctor(root,uiResLoaderCmptCache,parent)
    self.root = root
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.parent = parent
    self.director = nil
    self.elemsBinder = nil
    self.go = nil
    self.is_end = false
    self.set_ui_display = nil
    self.chapter_id = nil
end

function M:SetDirector(director)
    self.director = director
end

function M:SetChapterId(id)
    self.chapter_id = id
end

function M:InitCtrl(ctrl_name)
    ctrl_name = ctrl_name or "DefaultCtrl"
    local ctrl_go = GameModules.ResMgr:LoadPrefab(EResType.UI,ctrl_name) 
    if ctrl_go == nil then
       return 
    end
    self.go = FunctionUtil.newObject(ctrl_go,self.root.transform)
    self.elemsBinder = CommonHelper.GetUIElemBinder(self.go)
    self.go:SetActive(true)
    LocalizationUtil.UpdateFont(self.go,self.elemsBinder)
    self:InitEvent()
    self:UpdateLanguage()
end

function M:InitEvent()
    local elemsBinder = self.elemsBinder
    if elemsBinder == nil then
        return
    end
    
    if elemsBinder.skipBtn then
        UITools.AddSelfClickHandle(self, elemsBinder.skipBtn, self.OnClickSkip)
    end

    if elemsBinder.menuBtn then
        UITools.AddSelfClickHandle(self, elemsBinder.menuBtn, self.OnClickMenu) 
    end

    if elemsBinder.logBtn then
        UITools.AddSelfClickHandle(self, elemsBinder.logBtn, self.OnClickLog)
    end

    if elemsBinder.autoPlayBtn then
       UITools.AddSelfClickHandle(self, elemsBinder.autoPlayBtn, self.OnClickAutoPlay)
    end

    if elemsBinder.uiBtn then
        UITools.AddSelfClickHandle(self, elemsBinder.uiBtn, self.OnClickUI)
    end

    if elemsBinder.ruleBtn then
        UITools.AddSelfClickHandle(self, elemsBinder.ruleBtn, self.OnClickRule)
    end

    if elemsBinder.drLogBtn then
        UITools.AddSelfClickHandle(self, elemsBinder.drLogBtn, self.OnClickDrLog)
    end

    if elemsBinder.akLogBtn then
        UITools.AddSelfClickHandle(self, elemsBinder.akLogBtn, self.OnClickAkLog)
    end

end

function M:OnClickSkip()
    --埋点
    if self.director.skip_runing_block ~= nil and self.director.skip_runing_block ~= "" and self.director.skip_runing_block ~= "none" then
        self.director:RunCommendsToSkipEnd()
    else
        CommonHelper.GameFlowLog("story_btn_skip_click",nil,self.chapter_id)
        local story_cfg = self.director:GetStoryCfg()
        UIHelper.ShowView(UIViewDef.StorySkip,story_cfg,function ()
            CommonHelper.GameFlowLog("story_skip_yes_click",nil,self.chapter_id)
            self.parent.is_skip = true
            self.parent:OnCloseSelf()
        end)
    end   
end

function M:OnClickMenu()
    local elemsBinder = self.elemsBinder
    if elemsBinder.extensionBox then
        local state = elemsBinder.extensionBox.activeSelf
        elemsBinder.extensionBox:SetActive(not state) 
    end
end

function M:OnClickLog()
    local elemsBinder = self.elemsBinder
    local played_list = self.director:GetAldStoryList()
    UIHelper.ShowView(UIViewDef.StoryLog,played_list)
    self.director:SetAutoPlay(false)
    if elemsBinder.extensionBox then
        elemsBinder.extensionBox:SetActive(false)
    end
    --埋点
    CommonHelper.GameFlowLog("story_btn_log_click",nil,self.chapter_id)
    self:RefreshAutoDisplay()
end

function M:OnClickDrLog()
    local elemsBinder = self.elemsBinder
    local played_list = self.director:GetAldStoryList()
    --创建
    UIHelper.ShowView(UIViewDef.DrStoryLog,played_list)
    --创建
    self.director:SetAutoPlay(false)
    if elemsBinder.extensionBox then
        elemsBinder.extensionBox:SetActive(false)
    end
    --埋点
    CommonHelper.GameFlowLog("story_btn_log_click",nil,self.chapter_id)
    self:RefreshAutoDisplay()
end

function M:OnClickAkLog()
    local elemsBinder = self.elemsBinder
    local played_list = self.director:GetAldStoryList()
    --创建
    UIHelper.ShowView(UIViewDef.AkStoryLog,played_list)
    --创建
    self.director:SetAutoPlay(false)
    if elemsBinder.extensionBox then
        elemsBinder.extensionBox:SetActive(false)
    end
    --埋点
    CommonHelper.GameFlowLog("story_btn_log_click",nil,self.chapter_id)
    self:RefreshAutoDisplay()
end

function M:OnClickAutoPlay()
    
    if self.is_end then
        return 
    end
    local elemsBinder = self.elemsBinder
    local is_auto_play = self.director:GetIsAutoPlay()
    is_auto_play = not is_auto_play
    self.director:SetAutoPlay(is_auto_play)
    if elemsBinder.extensionBox then
        elemsBinder.extensionBox:SetActive(false)
    end
    --埋点
    if is_auto_play then
        CommonHelper.GameFlowLog("story_btn_auto_click",nil,self.chapter_id)
    end
end

function M:OnClickUI(go)
    local elemsBinder = self.elemsBinder
    if elemsBinder.extensionBox then
        elemsBinder.extensionBox:SetActive(false)
    end
    --埋点
    if go then
        CommonHelper.GameFlowLog("story_btn_ui_click",nil,self.chapter_id)
    end
    if self.go then
        local state = self.go.activeSelf
        self.go:SetActive(not state)
        self.director:SetSayDialogDisplay(not state)
    end
end

function M:OnClickRule()
    UIHelper.ShowView(UIViewDef.DRDiscussionAbout,true)
end

function M:RefreshAutoDisplay()
    local elemsBinder = self.elemsBinder
    local is_auto_play = self.director:GetIsAutoPlay()
    if is_auto_play then
    
        if elemsBinder.autoTag then
            elemsBinder.autoTag:SetActive(true)
        end
        if elemsBinder.unAutoTag then
            elemsBinder.unAutoTag:SetActive(false)
        end
    else
        if elemsBinder.autoTag then
            elemsBinder.autoTag:SetActive(false)
        end
        if elemsBinder.unAutoTag then
            elemsBinder.unAutoTag:SetActive(true)
        end
    end
end

function M:DisPlayExMenu()
    local elemsBinder = self.elemsBinder
    if elemsBinder.extensionBox then
        elemsBinder.extensionBox:SetActive(false)
    end
end

function M:UIDisplay(flag)
    local elemsBinder = self.elemsBinder
    self.go:SetActive(flag)
    self.set_ui_display = flag
end

function M:CanActiveUI()
    if self.set_ui_display == false then
        return false
    end
    local state = self.go.activeSelf
    return state == false
end

function M:CallEnd()
    self.is_end = true
    self.parent:OnCloseSelf()
end

function M:Destroy()

end

function M:UpdateLanguage()
    local elemsBinder = self.elemsBinder
    LocalizationUtil.UpdateUILanguage(elemsBinder)
end


return M