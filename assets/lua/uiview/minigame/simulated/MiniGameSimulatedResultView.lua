--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2023/11/17 10:28:38
    Comment:    
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)
local TimerTable = require "Common/TimerTable"
local EventType = nil

local name_gold_fm = "<color=#EE8F9E>%s</color>"

function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.normalBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.resultNormal)
    self.failBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.resultFail)
    self.winBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.resultWin)
    self.challengeBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.resultChallenge)
    self.simulatedModel = GameModules.ModelMgr:GetModel(EModelType.SimulatedModel)
    EventType = self.simulatedModel:GetEventType()
    self.stage = nil
    self.event_data = nil
    self.req_data = nil
    self.timerTable = nil
    self.fightResult = nil
    self.is_play_result = false
    self.cur_time = 0
end

function M:OnShow(stage,event_data,req_data,fightResult)
    self.timerTable = TimerTable.new()
    self.cur_time = os.time()
    self.req_data = req_data
    self.stage = stage
    self.event_data = event_data
    self.fightResult = fightResult
    self.timerTable:Append(function()
        self:RefreshDisplay()
    end,0,1)
end

--订阅事件
function M:OnInitEvent()

    local normalBinder = self.normalBinder 
    UITools.AddSelfClickHandle(self, normalBinder.okBtn, self.OnClickOk)

    local failBinder = self.failBinder 
    UITools.AddSelfClickHandle(self, failBinder.okBtn, self.OnClickFailOk)

    local winBinder = self.winBinder 
    UITools.AddSelfClickHandle(self, winBinder.okBtn, self.OnClickOk)

    local challengeBinder = self.challengeBinder 
    UITools.AddSelfClickHandle(self, challengeBinder.okBtn, self.OnClickNext)

    Event.AddSelfListener(self, InternalEvt.gameSimsStartCareer, self.OnGameSimsStartCareer)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()

end

--界面销毁
function M:OnDestroy()

    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
end

function M:RefreshDisplay()

    local event_type = self.event_data.eventType
    if event_type == EventType.WinMatch or event_type == EventType.LoseMatch then
        local fightResult = self.fightResult[1]
        local challengeBinder = self.challengeBinder
        challengeBinder.go:SetActive(true)
        challengeBinder.curVal.text = fightResult.myPower
        self.challengeBinder.aimVal.text = fightResult.oppPower
        challengeBinder.winNode:SetActive(fightResult.isWin)
        challengeBinder.failNode:SetActive(not fightResult.isWin)
        if fightResult.effectAttrId and fightResult.effectAttrId > 0 then
            local attr_name = self.simulatedModel:GetAttrName(fightResult.effectAttrId) or ""
            attr_name = string.format(name_gold_fm,attr_name)
            local content_key = "act_xmas2023_game_race5_tips_002"
            local content_str = i18NStr[content_key]
            local show_str = string.format(content_str,attr_name)
            challengeBinder.contentBg:SetActive(true)
            self.simulatedModel:CalFontSize(challengeBinder.content,show_str)
            challengeBinder.content.text = show_str
        else
            challengeBinder.contentBg:SetActive(false)
            challengeBinder.content.text = ""
        end

        --延迟
        self.timerTable:Append(function ()
            if fightResult.isWin then
                SoundManager.PlayWithPath(EResType.Audios_minigame,"win",SoundType.UIBg)
            else
                SoundManager.PlayWithPath(EResType.Audios_minigame,"error",SoundType.UIBg)
            end
        end,2,1)
       
        if fightResult.myPowerChange and fightResult.myPowerChange > 0 then
            challengeBinder.arrowUp:SetActive(true)
        else
            challengeBinder.arrowUp:SetActive(false)
        end
        if  fightResult.oppPowerChange and fightResult.oppPowerChange < 0 then
            challengeBinder.arrowDown:SetActive(true)
        else
            challengeBinder.arrowDown:SetActive(false)
        end

        local role_id = fightResult.roleId
        if role_id then
            UIHelper.LoadRoleImg(role_id, 0,0, self.uiResLoaderCmptCache, challengeBinder.rolePoster,EnumDefine.ShowRolePanel.Role) 
        end
        -- 5 require long oppPowerChange; // 对手的雀力变更
        return
    end

    local normal_res = true
    if normal_res then
        local normalBinder = self.normalBinder
        local content_key = "act_xmas2023_game_"..self.event_data.eventId
        local content_str = i18NStr[content_key]
        local attr_add_str = self.simulatedModel:GetAttrDescStr(self.event_data.attrChanges)
        local show_str = content_str.." "..attr_add_str
        self.simulatedModel:CalFontSize(normalBinder.content,show_str)
        normalBinder.content.text = show_str
        normalBinder.go:SetActive(true)
        normalBinder.okTxt.text = i18NStr.COMMON_NAME_OK
        SoundManager.PlayWithPath(EResType.Audios_minigame,"success",SoundType.UIBg)
        --表情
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

function M:OnClickOk()
    local now = os.time()
    if now - self.cur_time < 2 then
        return
    end
    if self.stage == 2 then
        Event.Brocast(InternalEvt.simulated_result_close,self.stage,self.event_data.eventId,self.req_data)
        self.cur_time = os.time()
    else
        self:Close()
    end

end

function M:OnClickNext()
    local now = os.time()
    if now - self.cur_time < 2 then
        return
    end
    if self.event_data.eventType == EventType.LoseMatch then
        self:RefreshMatchResultFail()
    elseif self.event_data.eventType == EventType.WinMatch then
        --赢了
        self:RefreshMatchResultWin()
    end 
end

function M:OnGameSimsStartCareer()
    self:Close()
end

function M:OnClickFailOk()

    local now = os.time()
    if now - self.cur_time < 2 then
        return
    end
    self.simulatedModel:gameSimsStartCareer(4)
    self.cur_time = os.time()
end

function M:RefreshMatchResultFail()
    local challengeBinder = self.challengeBinder
    local failBinder = self.failBinder
    challengeBinder.go:SetActive(false)
    failBinder.go:SetActive(true)
    local content_key = "act_xmas2023_game_"..self.event_data.eventId
    local content_str = i18NStr[content_key]
    self.simulatedModel:CalFontSize(failBinder.content,content_str)
    failBinder.content.text = content_str
end

function M:RefreshMatchResultWin()
    local challengeBinder = self.challengeBinder
    local winBinder = self.winBinder
    challengeBinder.go:SetActive(false)
    winBinder.go:SetActive(true)
    local content_key = "act_xmas2023_game_"..self.event_data.eventId
    local content_str = i18NStr[content_key]
    self.simulatedModel:CalFontSize(winBinder.content,content_str)
    winBinder.content.text = content_str
end

----------------------------------------------------------------------

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)

    local challengeBinder = self.challengeBinder
    challengeBinder.aimTxt.text = i18NStr.act_xmas2023_game_race5_tips_003
    challengeBinder.curTxt.text = i18NStr.act_xmas2023_game_race5_tips_004

    local failBinder = self.failBinder
    failBinder.okTxt.text = i18NStr.COMMON_NAME_OK
    
    local normalBinder = self.normalBinder
    normalBinder.okTxt.text = i18NStr.COMMON_NAME_OK

    local winBinder = self.winBinder
    winBinder.okTxt.text = i18NStr.COMMON_NAME_OK
end

return M
