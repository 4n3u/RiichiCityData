--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/12/20 11:33:21
    Comment: 抽中任务后展示界面
]]
local TimerTable = require "Common/TimerTable"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.shopModel = GameModules.ModelMgr:GetModel(EModelType.Shop)
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    self.propAndEquipElemsBinder = CommonHelper.GetUIElemBinder(self.uiElemsBinder.propAndEquipView)
    self.roleElemsBinder = CommonHelper.GetUIElemBinder(self.uiElemsBinder.roleView)
    self.last_id   = nil
    self.show_id   = nil
    self.call_back = nil
    self.args      = nil
    self.play_idx  = 0
    self.use_model = nil  --多抽10024这个角色的时候使用
end

function M:OnShow(args,call_back)
    self.args = args
    self.call_back = call_back
    if self.args == nil or #self.args <= 0 then
        self:OnCloseSelf()
        return
    end
    self.gotRoles = {}
    self.skip = self.shopModel:GetSkipThisRound()
    self.timerTable = TimerTable.new()
    self:PlayOneByOne()
end

--订阅事件
function M:OnInitEvent()
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.mask, self.OnClickMask)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.skipBtn, self.OnClickSkip)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnCloseSelf()
    self:Close()
    if self.call_back then
        self.call_back()
    end
end

function M:OnClose()
    self.skip = nil
    SoundManager.StopAudioByType(SoundType.Voice)
    if self.printCor then
        coroutine.stop(self.printCor)
        self.printCor = nil
    end
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    if self.last_id == nil or self.last_id == self.show_id then
        self.shopModel:SetAchCanPop(true)
        local achievementModel = GameModules.ModelMgr:GetModel(EModelType.AchievementModel)
        achievementModel:TryPopAchNotice()
    end
end

--界面销毁
function M:OnDestroy()
end

function M:PlayOneByOne()
    if self.isShowLongGirl then
        self.timerTable:Clear()
        self:ShowLongGirlPopup()
        return
    end
    self.roleElemsBinder.msgBox:SetActive(false)
    self.play_idx = self.play_idx + 1
    if self.skip then
        local idx
        for i = self.play_idx, #self.args do
            if self.args[i].type ~= EnumDefine.DrawItemType.prop and not self.args[i].exist then
                idx = i
                break
            end
        end        
        self.play_idx = idx or #self.args + 1
    end
    local cur_data = self.args[self.play_idx]
    if cur_data == nil then
        self:OnCloseSelf()
        return
    end
    local isPropAndEquip = cur_data.type ~= nil and cur_data.type ~= EnumDefine.DrawItemType.role
    local isShowSkip = self.play_idx ~= #self.args
    self.timerTable:Clear()
    SoundManager.StopAudioByType(SoundType.Voice)
    SoundManager.StopAudioByType(SoundType.UIBg)
    if self.gotRoles[cur_data.role_id or cur_data.ItemID] then
        cur_data.exist = true
    end
    if isPropAndEquip then
        self.uiElemsBinder.skipBtn:SetActive(isShowSkip)
        self.uiElemsBinder.propAndEquipView:SetActive(isPropAndEquip)
        self.uiElemsBinder.roleView:SetActive(not isPropAndEquip)
        self:DisplayPropAndEquip(cur_data)
    else
        local role_id = cur_data.role_id or cur_data.ItemID        
        local role_cfg = Configuration.role_config[role_id]
        if role_cfg == nil then
            logError("role_cfg is nil role_id %s", role_id)
            self:PlayOneByOne()
            return
        end
        SoundManager.Play('camp_'..role_cfg.camp, SoundType.UIBg)
        --UIHelper.ShowView(UIViewDef.PlayVideo, 'logo_'..role_cfg.camp, function()
        self:PlayVideo(role_cfg.camp, function()
            self.uiElemsBinder.skipBtn:SetActive(isShowSkip)
            self.uiElemsBinder.propAndEquipView:SetActive(false)
            self.uiElemsBinder.roleView:SetActive(true)
            self:DisplayRole(cur_data, role_id)
            self.timerTable:Append(function()
                --UIHelper.HideView(UIViewDef.PlayVideo)
                
                self.roleElemsBinder.animator.enabled = true
                self.roleElemsBinder.animator:Play('RoleView', 0, 0)
                --uiElemsBinder.animator:Update(-1)
                if self.logoGo then
                    FunctionUtil.destroy(self.logoGo)
                    self.logoGo = nil
                end
            end, 0.5, 1)
        end)
    end
    self.gotRoles[cur_data.role_id or cur_data.ItemID] = true
end

function M:PlayVideo(camp, func)
    if self.logoGo then
        FunctionUtil.destroy(self.logoGo)
        self.logoGo = nil
    end  
    local logoPrefab =self.uiResLoaderCmptCache:LoadPrefab(EResType.Effect, 'Video_Logo_'..camp)
    self.logoGo = FunctionUtil.newObject(logoPrefab, self.ViewGo.transform)
    local videoPlayer = self.logoGo:GetComponent(typeof(UnityEngine.Video.VideoPlayer))
    local rawImag = self.logoGo:GetComponent(typeof(UnityEngine.UI.RawImage))
    self.timerTable:Append(func, videoPlayer.length, 1);
    videoPlayer.started = videoPlayer.started + function()
        rawImag.texture = videoPlayer.targetTexture
    end
end

function M:DisplayPropAndEquip(data)
    local uiElemsBinder = self.propAndEquipElemsBinder
    uiElemsBinder.newFlagObj:SetActive(data.type == EnumDefine.DrawItemType.equip and not data.exist)
    uiElemsBinder.itemBg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr('DrawCardNew', 'drawcard_item_bg_'..data.type)
    local item_cfg = Configuration.item_config[data.ItemID]
    uiElemsBinder.itemIcon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
    uiElemsBinder.itemIcon:SetNativeSize()
    uiElemsBinder.itemBgObj:SetActive(true)
    if item_cfg.type == EnumDefine.ItemType.Tablecloth then
        --uiElemsBinder.itemIcon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
    elseif item_cfg.type == EnumDefine.ItemType.SpecialEffect or item_cfg.type == EnumDefine.ItemType.LiZhiEffect or item_cfg.type == EnumDefine.ItemType.MingpaiEff then
        --uiElemsBinder.itemIcon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
    else
        uiElemsBinder.itemBgObj:SetActive(false)
        --uiElemsBinder.itemIcon.transform.localScale = cache_vec3:Set(0.7, 0.7, 0.7)
    end
    uiElemsBinder.animator:Play('PropAndEquipView', 0, 0)
    uiElemsBinder['fx'..data.type]:SetActive(true)
    uiElemsBinder['fx'..(5-data.type)]:SetActive(false)
    SoundManager.Play('draw_card_drop', SoundType.UIBg)
end

function M:DisplayRole(data, role_id)
    local uiElemsBinder = self.roleElemsBinder
    local skin_id = data.skin_id or 0
    local model   = data.model or 0    
    local role_cfg = Configuration.role_config[role_id]
    --梅妮亞 有个字体没有 妮 字
    if role_cfg.id == 10011 then
        uiElemsBinder.roleName2.text = i18NStr["role_name_" .. role_cfg.id]
        uiElemsBinder.roleName2.gameObject:SetActive(true)
        uiElemsBinder.roleName.gameObject:SetActive(false)
    else
        uiElemsBinder.roleName2.gameObject:SetActive(false)
        uiElemsBinder.roleName.gameObject:SetActive(true)
        uiElemsBinder.roleName.text = i18NStr["role_name_" .. role_cfg.id]
    end
    
    uiElemsBinder.campLogo.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr('DrawCardNew', 'center_role_display_camp_logo_'..role_cfg.camp)
    uiElemsBinder.campLogo:SetNativeSize()
    uiElemsBinder.newFlagObj:SetActive(not data.exist)
    
    if self.roleGo then
        FunctionUtil.destroy(self.roleGo)
        self.roleGo = nil
    end
    local resName = CommonHelper.GetSpineResName(role_id,skin_id,model)
    local role_prfab =self.uiResLoaderCmptCache:LoadPrefab(EResType.Spine, resName)
    self.roleGo = FunctionUtil.newObject(role_prfab, uiElemsBinder.roleRTran)
    local skeleton = self.roleGo:GetComponent("Spine.Unity.SkeletonGraphic")
    skeleton.raycastTarget = false
    
    --获得播放5001 觉醒播放5014
    local soundId = "5001"
    if role_id == EnumDefine.SpecialRole.LongGirl then
        --这个角色有不一样的音效资源
        if not data.exist then
            soundId = "100001"
        else
            local role_data = self.playerModel:GetRoleInfoById(EnumDefine.SpecialRole.LongGirl)
            if role_data and self.use_model == nil then
                self.use_model = role_data.model or EnumDefine.RoleModel.Father
            end
        end
    end
    --首次获得角色播放音乐
    local len = 0
    if role_id ~= 10001 then
        --一色清美没有10001音效
        if role_id == EnumDefine.SpecialRole.LongGirl and self.use_model then
            len = SoundManager.PlayWithRole(role_id,skin_id,self.use_model, soundId, SoundType.Voice)
        else
            len = SoundManager.PlayWithRole(role_id,skin_id,model, soundId, SoundType.Voice)
        end
    end    
    local key = ""
    if role_id == EnumDefine.SpecialRole.LongGirl and self.use_model then
        key = CommonHelper.GetSoundContentName(role_id,skin_id,self.use_model,soundId)
    else
        key = CommonHelper.GetSoundContentName(role_id,skin_id,model,soundId)
    end
    if role_id == 10023 then --这个雀士的台词过长特殊处理
        local cur_language =  LocalizationUtil.GetLanguage()
        if cur_language == LanguageType.Japanese then
            uiElemsBinder.word.fontSize = 35
        elseif cur_language == LanguageType.English then
            uiElemsBinder.word.fontSize = 30
        else
            uiElemsBinder.word.fontSize = 40
        end
    end
    self.msg_content = i18NStr[key]
    if self.printCor then
        coroutine.stop(self.printCor)
    end
    self.printCor = coroutine.start(self.PrintContent, self, self.msg_content, len)
    --UIHelper.LoadRoleImg(role_id, skin_id,model,self.uiResLoaderCmptCache, uiElemsBinder.roleImg, EnumDefine.ShowRolePanel.ShowRole)
    local isEnglish = LocalizationUtil.GetLanguage() == LanguageType.English
    local isKorean = LocalizationUtil.GetLanguage() == LanguageType.Korean
    local str = (isEnglish or isKorean) and "CV: %s" or "CV：%s"
    uiElemsBinder.cVName.text = string.format(str, i18NStr["role_cv_name_" .. role_cfg.id])
    if role_id == EnumDefine.SpecialRole.LongGirl and not data.exist then
        self.isShowLongGirl = true
        self.timerTable:Append(self.ShowLongGirlPopup, len,1, self)
    end
end

function M:PrintContent(content, len)
    if content == nil  then
        return
    end
    local tb = {}
    for char in string.gmatch(content,"[%z\1-\127\194-\244][\128-\191]*") do
        table.insert(tb,char)
    end
    local str = ""
    --local interval = len / #tb
    for _,v in pairs(tb) do
        str = str..v
        self.roleElemsBinder.word.text = str
        coroutine.wait(0.02)
    end
    self.printCor = nil
end

function M:ShowLongGirlPopup()
    self.isShowLongGirl = false
    if self.printCor then
        coroutine.stop(self.printCor)        
        self.roleElemsBinder.word.text = self.msg_content
    end
    local role_id = EnumDefine.SpecialRole.LongGirl
    UIHelper.ShowView(UIViewDef.RoleCallConfirm,role_id,function(model)
        SoundManager.StopAudioByType(SoundType.Voice)
        self.use_model = model
        local key = CommonHelper.GetSoundContentName(role_id,0,model,5001)
        local len = SoundManager.PlayWithRole(role_id,0,model,5001,SoundType.Voice)
        self.playerModel:changeRoleModel(role_id,model)
        self.roleElemsBinder.msgBox:SetActive(true)
        self.roleElemsBinder.msgContent.text = i18NStr[key]
        self.timerTable:Append(function ()
            self.roleElemsBinder.msgBox:SetActive(false)
        end,len + 1,1)
    end)
end

function M:OnClickMask()
    self:PlayOneByOne()
end

function M:OnClickSkip()
    self.skip = true
    self:PlayOneByOne()
end

return M
