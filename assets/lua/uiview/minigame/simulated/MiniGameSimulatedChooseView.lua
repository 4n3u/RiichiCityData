--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2023/11/17 10:28:38
    Comment:    
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)
local TimerTable = require "Common/TimerTable"

function M:ctor()
    
end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.simulatedModel = GameModules.ModelMgr:GetModel(EModelType.SimulatedModel)
    self.normalBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.normalSelect)
    self.teamBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.teamSelect)
    self.challengeBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.challengeSelect)
    self.inviteBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.inviteSelect)
    self.stage = nil
    self.event_data = nil
    self.req_data = nil
    self.gray_mat = nil
    if uiElemsBinder.grayImg then
        self.gray_mat = uiElemsBinder.grayImg.material
    end
    self.can_visit = true
    self.cur_time = 0
end

function M:OnShow(stage,event_data,req_data)
    self.timerTable = TimerTable.new()
    self.stage = stage
    self.event_data = event_data
    self.req_data = req_data
    self.cur_time = os.time()
    self.timerTable:Append(function()
        self:RefreshDisplay()
    end,0,1)

end

--订阅事件
function M:OnInitEvent()

    local normalBinder = self.normalBinder
    UITools.AddSelfClickHandle(self, normalBinder.leftBtn, self.OnClickAnswerLeft)
    UITools.AddSelfClickHandle(self, normalBinder.rightBtn, self.OnClickAnswerRight)

    local teamBinder = self.teamBinder
    UITools.AddSelfClickHandle(self, teamBinder.leftBtn, self.OnClickAnswerLeft)
    UITools.AddSelfClickHandle(self, teamBinder.rightBtn, self.OnClickAnswerRight)
    local challengeBinder = self.challengeBinder
    UITools.AddSelfClickHandle(self, challengeBinder.leftBtn, self.OnClickAnswerLeft)
    UITools.AddSelfClickHandle(self, challengeBinder.rightBtn, self.OnClickAnswerRight)

    local inviteBinder = self.inviteBinder
    UITools.AddSelfClickHandle(self, inviteBinder.leftBtn, self.OnClickAnswerLeft)
    UITools.AddSelfClickHandle(self, inviteBinder.rightBtn, self.OnClickAnswerRight)
    Event.AddSelfListener(self, InternalEvt.gameSimsTeenageSelect, self.OnGameSimsTeenageSelect)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    -- Event.Brocast(InternalEvt.simulated_choose_close,self.event_data.eventId)
end

--界面销毁
function M:OnDestroy()
   
end

function M:RefreshDisplay()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.normalSelect:SetActive(false)
    uiElemsBinder.teamSelect:SetActive(false)
    uiElemsBinder.challengeSelect:SetActive(false)
    local choose_cfg = self.simulatedModel:GetChooseCfgByEventId(self.event_data.eventId)
    if choose_cfg == nil then
        return
    end
    SoundManager.PlayWithPath(EResType.Audios_minigame,"success",SoundType.UIBg)
    --追梦选择
    if choose_cfg.infomation == true then
        local inviteBinder = self.inviteBinder
        inviteBinder.leftTxt.text = i18NStr[choose_cfg.left_btn]
        inviteBinder.rightTxt.text =  i18NStr[choose_cfg.right_btn]
        local content_key = "act_xmas2023_game_"..self.event_data.eventId
        inviteBinder.content.text = i18NStr[content_key]
        inviteBinder.go:SetActive(true)
        return
    end

    --战队选择
    if choose_cfg.team_select == true then
        local teamBinder = self.teamBinder
        local options = self.event_data.optionList
        --左边
        local team_left = choose_cfg.teams[options[1]]
        teamBinder.logoLeft.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("MiniGameSimulatedIcon",team_left.icon)
        teamBinder.logoLeft.transform:GetComponent("RectTransform").sizeDelta = Vector2.New(678 *0.8,678 *0.8)
        -- teamBinder.logoLeft:SetNativeSize()
        teamBinder.leftTxt.text = i18NStr[team_left.name]
        --右边
        local team_right = choose_cfg.teams[options[2]]
        teamBinder.logoRight.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("MiniGameSimulatedIcon",team_right.icon)
        teamBinder.logoRight.transform:GetComponent("RectTransform").sizeDelta = Vector2.New(678 * 0.8,678 *0.8)
        -- teamBinder.logoRight:SetNativeSize()
        teamBinder.rightTxt.text = i18NStr[team_right.name]
        local content_key = "act_xmas2023_game_"..self.event_data.eventId
        local content_str =  i18NStr[content_key]
        self.simulatedModel:CalFontSize(teamBinder.content,content_str)
        teamBinder.content.text = content_str
        teamBinder.go:SetActive(true)
        return
     end

     --挑战选择
    if choose_cfg.challenge == true then
        local options = self.event_data.optionList
        local challengeBinder = self.challengeBinder
        challengeBinder.roleHead.sprite = UIHelper.LoadBigHead(choose_cfg.roleId,0,0,self.uiResLoaderCmptCache)
        challengeBinder.roleHead:SetNativeSize()
        challengeBinder.leftTxt.text = i18NStr[choose_cfg.left_btn]
        challengeBinder.rightTxt.text = i18NStr[choose_cfg.right_btn]
        challengeBinder.rightTip.text = i18NStr.act_xmas2023_game_race5_tips_001
        local content_key = "act_xmas2023_game_"..self.event_data.eventId
        local content_str = i18NStr[content_key]
        self.simulatedModel:CalFontSize(challengeBinder.content,content_str)
        challengeBinder.content.text = content_str
        challengeBinder.go:SetActive(true)

        local visit_id = options[2]
        local disable_right = false
        if self.event_data.disabledOpts and #self.event_data.disabledOpts then
            for k,id in pairs(self.event_data.disabledOpts or {}) do
                if id == visit_id then
                    disable_right = true
                    break
                end
            end
        end
        if disable_right then
            --不可拜訪
            if challengeBinder.rightbg then
                challengeBinder.rightbg.material = self.gray_mat
            end
            self.can_visit = false
        else
            if challengeBinder.rightbg then
                challengeBinder.rightbg.material = nil
            end
        end
        return
    end

    --一般选择
    if choose_cfg.team_select == nil then
        local normalBinder = self.normalBinder
        local content_key = "act_xmas2023_game_"..self.event_data.eventId
        local content_str = i18NStr[content_key]
        normalBinder.leftTxt.text = i18NStr[choose_cfg.left_btn]
        normalBinder.rightTxt.text = i18NStr[choose_cfg.right_btn]
        self.simulatedModel:CalFontSize(normalBinder.content,content_str)
        normalBinder.content.text = content_str
        normalBinder.go:SetActive(true)
        if normalBinder.gifImg then
            normalBinder.gifImg.color = Color.New(1,1,1,0) 
        end
        local display_cfg = self.simulatedModel:GetDisplayByEventId(self.event_data.eventId)
        if display_cfg then
            if display_cfg.type == 1 then
                normalBinder.emojiIcon.gameObject:SetActive(true)
                normalBinder.emojiIcon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("MiniGameSimulatedIcon",display_cfg.src)
                normalBinder.emojiIcon:SetNativeSize()
                if normalBinder.gifImg then
                    normalBinder.gifImg.color = Color.New(1,1,1,0) 
                end
            elseif display_cfg.type == 2 then
                --gif
                if normalBinder.gifAnimation == nil then
                    return
                end

                local aim_data = nil
                local emojo_datas = Configuration.GetRoleEmojo(display_cfg.role_id)
                for _, v in ipairs(emojo_datas) do
                    if v.anim_info.res_name == display_cfg.src then
                        aim_data = v
                        break
                    end
                end
                if aim_data then    
                    local sprites = {}
                    local times = {}
                    local t = 0
                    for i, frame in ipairs(aim_data.anim_info.frames) do
                        local spriteName = aim_data.name .. "_" .. frame[2]
                        sprites[i] = self.uiResLoaderCmptCache:LoadAtlasSpr("Gif/" .. aim_data.atlas_name, spriteName)
                        t = t + frame[1]
                        times[i] = t
                    end
                    normalBinder.emojiIcon.gameObject:SetActive(false)
                    normalBinder.gifImg.color = Color.New(1,1,1,1)
                    normalBinder.gifAnimation:ReAddSprites(sprites, times)
                end
            end
        end 
    end

end

function M:OnClickAnswerLeft()

    local now = os.time()
    if now - self.cur_time < 2 then
        return
    end
    local event_data = self.event_data
    local optionList = event_data.optionList
    Event.Brocast(InternalEvt.simulated_choose_call,self.stage,event_data,optionList[1],self.req_data)
    self.cur_time = os.time()
    -- self:Close()
end

function M:OnClickAnswerRight()

    local now = os.time()
    if now - self.cur_time < 2 then
        return
    end
    if not self.can_visit then
        return
    end
    local event_data = self.event_data
    local optionList = event_data.optionList
    Event.Brocast(InternalEvt.simulated_choose_call,self.stage,event_data,optionList[2],self.req_data)
    self.cur_time = os.time()
    -- self:Close()
end

function M:OnGameSimsTeenageSelect(data,req_data)
    self:Close()
end

----------------------------------------------------------------------

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
end

return M
