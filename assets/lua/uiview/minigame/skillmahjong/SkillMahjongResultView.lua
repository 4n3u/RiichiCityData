--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2025/9/23 17:27:18
    Comment: ...
]]
local TimerTable = require "Common/TimerTable"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M          = class(UIViewBase)

local ColorWhite   = Color.New(250 / 255,248 / 255,237 / 255,1)
local ColorGold    = Color.New(255 / 255,238 / 255,147 / 255,1)
local ColorGrey    = Color.New(140 / 255,139 / 255,135 / 255,1)
local ColorBlack   = Color.New(78 / 255,78 / 255, 78 / 255, 1)
local ColorNight   = Color.New(51 / 255,51 / 255, 51 / 255, 1)
local ColorBlight  = Color.New(169 / 255,169 / 255, 162 / 255, 1)
local ColorBlight2 = Color.New(140 / 255,138 / 255, 131 / 255, 1)

function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder       = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.skillMahjongModel    = GameModules.ModelMgr:GetModel(EModelType.SkillMahjongModel)
    self.container            = uiElemsBinder.layout
    self.tempGo               = uiElemsBinder.gridItem
    self.my_user_id           = GameModules.ModelMgr:GetModel(EModelType.Login):GetUserID()
    self.action_data          = nil
    self.is_me                = true
    self.speed                = 1
    self.timerTable           = nil
end

function M:OnShow(action_data,speed)
    self.timerTable = TimerTable.new()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.contentBg.gameObject:SetActive(false)
    self.speed = speed or 1
    self.action_data = action_data
    self.is_me = action_data.actionUid == self.my_user_id
    self:RefreshBaseInfo()
    local count = self:ShowWinInfo(action_data.settleInfo)
    self:SetResultData(action_data.settleInfo,true)

    self.uiElemsBinder.animator.speed =  self.speed
    self.skillMahjongModel:PlayAudioEffect("sound_mark")

    local tigger_count = #action_data.triggerSkillList
    local delay_time = math.max(1 / self.speed,0.5 * (1 / self.speed) * tigger_count) 
    if self.speed and self.speed >= 4 then
        self.timerTable:Append(function ()
            self:OnClickClose()
        end,math.max(delay_time,1),1)
    end

    self.timerTable:Append(function ()
        uiElemsBinder.contentBg.gameObject:SetActive(true)
        FunctionUtil.SetCanvasGroupAlpha(uiElemsBinder.canvas,1)
        uiElemsBinder.animator2.speed =  self.speed
        self.timerTable:Append(function ()
            self:SetResultData(action_data.settleInfo,false)
        end,delay_time,1)
    end,count * 0.1 + 0.15 * (1 / self.speed),1)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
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
    Event.Brocast(InternalEvt.on_skillmahjong_result_close)
end

function M:OnClickClose()
    self:Close()
end

function M:RefreshBaseInfo()
    local uiElemsBinder = self.uiElemsBinder
    local bg_name = "center_diban_di"
    local content_name = "center_diban_di2"
    if not self.is_me then
        bg_name = "center_diban_di_black"
        content_name = "center_diban_di2_black"
        uiElemsBinder.diTxt.color = ColorBlight
        uiElemsBinder.fanTxt.color = ColorBlight
        uiElemsBinder.beiTxt.color = ColorBlight
        uiElemsBinder.x1.color = ColorBlight2
        uiElemsBinder.x2.color = ColorBlight2
    else
        uiElemsBinder.diTxt.color = ColorBlack
        uiElemsBinder.fanTxt.color = ColorBlack
        uiElemsBinder.beiTxt.color = ColorBlack
        uiElemsBinder.x1.color = ColorNight
        uiElemsBinder.x2.color = ColorNight
    end
    uiElemsBinder.bg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("SkillMahjongResult",bg_name)
    uiElemsBinder.contentBg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("SkillMahjongResult",content_name)
end

function M:ShowWinInfo(data)
    local uiElemsBinder = self.uiElemsBinder
    local list = {}
    for k,v in pairs(data.fangInfo  or {}) do
        local item = {type = k,num = v}
        table.insert(list,item)
    end

    table.sort(list,function (a,b)
        return a.num > b.num
    end)

    for k,v in pairs(list or {}) do
        local go = FunctionUtil.newObject(self.tempGo, self.container)
        go:SetActive(true)
        local ele = CommonHelper.GetUIElemBinder(go)
        ele.fanName.text = i18NStr["GAME_FANG_NAME_"..v.type]
        ele.fanNum.text = string.format(i18NStr.ai_study_mahjong_learning_mahjong_fan,v.num)
        local spr,color_name,color_fan = self:GetFrameSpriteAndColorsByFanNum(v.num)
        ele.frame.sprite = spr
        ele.fanName.color = color_name
        ele.fanNum.color = color_fan
        ele.animator.speed = self.speed
        ele.animator:Update(-0.1 * k)
    end
    return #list
end

function M:SetResultData(data,use_old_data)
    local uiElemsBinder = self.uiElemsBinder
    if use_old_data then
        uiElemsBinder.totalScore.text = data.oriTotalPoint
        uiElemsBinder.diScore.text = data.oriCardBasePoint
        uiElemsBinder.fanScore.text = data.oriTotalFangNum
        uiElemsBinder.beiScore.text = data.oriFactor
    else
        uiElemsBinder.totalScore.text = data.totalPoint
        uiElemsBinder.diScore.text = data.cardBasePoint
        uiElemsBinder.fanScore.text = data.totalFangNum
        uiElemsBinder.beiScore.text = data.factor

        uiElemsBinder.at1.speed = self.speed
        uiElemsBinder.at1:Play("")
        uiElemsBinder.at1:Play("DiScore")
        uiElemsBinder.at2.speed = self.speed
        uiElemsBinder.at2:Play("")
        uiElemsBinder.at2:Play("DiScore")
        uiElemsBinder.at3.speed = self.speed
        uiElemsBinder.at3:Play("")
        uiElemsBinder.at3:Play("DiScore")
    end
end

function M:GetFrameSpriteAndColorsByFanNum(fan_num)

    local color_name = ColorWhite
    local color_fan  = ColorGold
    local frame_name = " "
    if fan_num <= 1 then
        frame_name = self.is_me and "center_fan_di5" or "center_fan_di5_black"
        color_name = self.is_me and ColorGrey or ColorBlight2
        color_fan =  self.is_me and ColorGrey or ColorBlight2
    end
    
    if 1 < fan_num and fan_num <= 2 then
        frame_name = "center_fan_di4"
    end

    if 2 < fan_num and fan_num <= 6 then
        frame_name = "center_fan_di3"
    end

    if 6 < fan_num and fan_num <= 12 then
        frame_name = "center_fan_di2"
    end

    if fan_num >= 13 then
        frame_name = "center_fan_di1"
    end
    local spr = self.uiResLoaderCmptCache:LoadAtlasSpr("SkillMahjongResult",frame_name)
    return spr,color_name,color_fan
end

--界面销毁
function M:OnDestroy()

end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder, self.uiResLoaderCmptCache)
    uiElemsBinder.diTxt.text = i18NStr.act_4anniv_game_title_007
    uiElemsBinder.fanTxt.text = i18NStr.act_4anniv_game_title_008
    uiElemsBinder.beiTxt.text = i18NStr.act_4anniv_game_title_009
end



return M
