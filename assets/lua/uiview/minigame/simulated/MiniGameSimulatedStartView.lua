--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2023/11/17 10:28:38
    Comment:    
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local AttrStatusToolbar = require "UIView/MiniGame/Simulated/AttrStatusToolbar"
local M = class(UIViewBase)
local TimerTable = require "Common/TimerTable"

local talent_cfg = {
    [1001] = {
        lv = 1,
        name = "act_xmas2023_game_talent_002",
        format = "act_xmas2023_game_talent_all_red"
    },
    [1002] = {
        lv = 1,
        name = "act_xmas2023_game_talent_003",
        format = "act_xmas2023_game_talent_all_add",
    },
    [1003] = {
        lv = 1,
        name = "act_xmas2023_game_talent_004"
    },
    [1004] = {
        lv = 1,
        name = "act_xmas2023_game_talent_005"
    },
    [1005] = {
        lv = 1,
        name = "act_xmas2023_game_talent_006"
    },
    [1006] = {
        lv = 1,
        name = "act_xmas2023_game_talent_007"
    },
    [1007] = {
        lv = 1,
        name = "act_xmas2023_game_talent_008"
    },
    [1008] = {
        lv = 1,
        name = "act_xmas2023_game_talent_009",
        des = "act_xmas2023_game_talent_009_exp"
    },
    [1009] = {
        lv = 1,
        name = "act_xmas2023_game_talent_010"
    },
    [1010] = {
        lv = 1,
        name = "act_xmas2023_game_talent_011"
    },

    [2001] = {
        lv = 2,
        name = "act_xmas2023_game_talent_012",
        des = "act_xmas2023_game_talent_012_exp"
    },
    [2002] = {
        lv = 2,
        name = "act_xmas2023_game_talent_013",
        format = "act_xmas2023_game_talent_all_add"
    },
    [2003] = {
        lv = 2,
        name = "act_xmas2023_game_talent_014"
    },
    [2004] = {
        lv = 2,
        name = "act_xmas2023_game_talent_015"
    },
    [2005] = {
        lv = 2,
        name = "act_xmas2023_game_talent_016"
    },
    [2006] = {
        lv = 2,
        name = "act_xmas2023_game_talent_017"
    },
    [2007] = {
        lv = 2,
        name = "act_xmas2023_game_talent_018"
    },
    [2008] = {
        lv = 2,
        name = "act_xmas2023_game_talent_019"
    },
    [2009] = {
        lv = 2,
        name = "act_xmas2023_game_talent_020"
    },
    [2010] = {
        lv = 2,
        name = "act_xmas2023_game_talent_021",
        des = "act_xmas2023_game_talent_021_exp"
    },
    [2011] = {
        lv = 2,
        name = "act_xmas2023_game_talent_022",
        des = "act_xmas2023_game_talent_022_exp"
    },
    [2012] = {
        lv = 2,
        name = "act_xmas2023_game_talent_023",
        des = "act_xmas2023_game_talent_023_exp"
    },

    [3001] = {
        lv = 3,
        name = "act_xmas2023_game_talent_024",
        des = "act_xmas2023_game_talent_024_exp"
    },
    [3002] = {
        lv = 3,
        name = "act_xmas2023_game_talent_025",
        format = "act_xmas2023_game_talent_all_add"
    },
    [3003] = {
        lv = 3,
        name = "act_xmas2023_game_talent_026"
    },
    [3004] = {
        lv = 3,
        name = "act_xmas2023_game_talent_027"
    },
    [3005] = {
        lv = 3,
        name = "act_xmas2023_game_talent_028"
    },
    [3006] = {
        lv = 3,
        name = "act_xmas2023_game_talent_029",
    },
    [3007] = {
        lv = 3,
        name = "act_xmas2023_game_talent_030",
    },
    [3008] = {
        lv = 3,
        name = "act_xmas2023_game_talent_031",
        des = "act_xmas2023_game_talent_031_exp",
    },
    [3009] = {
        lv = 3,
        name = "act_xmas2023_game_talent_032",
        des = "act_xmas2023_game_talent_032_exp",
    },
}

local Lv2Color = {
    [1] = Color.New(180 / 255,234 / 255,87 / 255,1),
    [2] = Color.New(217 / 255,164 / 255,255 / 255,1),
    [3] = Color.New(255 / 255,226 / 255,115 / 255,1),
}

local act_bgm_music = "mini_game_main"
local act_bgm_music2 = "magic_realm_bgm"
function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.simulatedModel = GameModules.ModelMgr:GetModel(EModelType.SimulatedModel)
    self.magicRealmModel = GameModules.ModelMgr:GetModel(EModelType.MagicRealmModel)
    self.attrStatusToolbar = AttrStatusToolbar.new(uiElemsBinder.attributes,self)
    self.timerTable = nil
    self.is_play_aim  = false
end

function M:OnShow()
    self.attrStatusToolbar:Reset()
    self.simulatedModel:gameSimsUserInfo()
    self.timerTable = TimerTable.new()
    self:OnGameSimsUserInfo()
    self:PlayActBGM()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.closeBtn,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.homeBtn,self.OnClickHome)
    UITools.AddSelfClickHandle(self,uiElemsBinder.tipBtn,self.OnClickTip)
    
    UITools.AddSelfClickHandle(self,uiElemsBinder.startBtn,self.OnClickStart)
    UITools.AddSelfClickHandle(self,uiElemsBinder.achievementBtn,self.OnClickAchievement)
    UITools.AddSelfClickHandle(self,uiElemsBinder.randomBtn,self.OnClickRandom)
    --网络事件
    Event.AddSelfListener(self, InternalEvt.gameSimsUserInfo, self.OnGameSimsUserInfo)
    Event.AddSelfListener(self, InternalEvt.gameSimsStartCareer, self.OnGameSimsStartCareer)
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
end

--界面销毁
function M:OnDestroy()
   
end

----------------------------------------------------------------------

function M:PlayDefaultBGM()
    --播放正常bgm
    local bg_name = act_bgm_music2
    if not SoundManager.IsPlayActBgMusic(bg_name) then
        SoundManager.PlayWithPath(EResType.Audios_minigame, bg_name, SoundType.back, true)
    end      
end

function M:PlayActBGM()
    local bg_name = act_bgm_music
    if not SoundManager.IsPlayActBgMusic(bg_name) then
        SoundManager.PlayWithPath(EResType.Audios_minigame, bg_name, SoundType.back, true)
    end     
end


function M:GetAttrTypeConfig()
    local cfg = self.simulatedModel:GetAttrTypeConfig()
    return cfg
end

function M:GetAttrType()
    local cfg = self.simulatedModel:GetAttrType()
    return cfg
end

function M:OnClickClose()
    self:PlayDefaultBGM()
    self:Close()
end

function M:OnClickHome()
    self.magicRealmModel:ComeHome()
end

function M:OnClickTip()
    UIHelper.ShowView(UIViewDef.ActivityMagicRealmTip,4)
end

function M:OnClickAchievement()
    UIHelper.ShowView(UIViewDef.MiniGameSimulatedAchievement)
end

function M:OnClickStart()
    local user_info_data = self.simulatedModel:GetUserInfoDate()
    if user_info_data == nil then
        return
    end
    self.simulatedModel:gameSimsStartCareer(1)
end

function M:OnClickRandom()
    local user_info_data = self.simulatedModel:GetUserInfoDate()
    if user_info_data == nil then
        return
    end
    if user_info_data.refreshLimit ~= -1 and user_info_data.refreshLimit <= 0 then
        return 
    end
    if self.is_play_aim then
        return
    end
    --开始
    SoundManager.PlayWithPath(EResType.Audios_minigame,"shuaxin",SoundType.UIBg)
    self.simulatedModel:gameSimsUserInfo(true)
end

function M:OnGameSimsUserInfo(data,req_data)

    if req_data and req_data.isRefresh then
        self.is_play_aim = true
        self.attrStatusToolbar:RefreshAnim()
        for idx,go in pairs(self.uiElemsBinder.talents or {}) do
            local ele = CommonHelper.GetUIElemBinder(go)
            ele.anim:Play("")
            ele.anim:Play("TalentItem")
        end
        self.timerTable:Append(function ()
            self:RefreshInfo(req_data)
            self.is_play_aim = false
        end,0.5,1)
    else
        self:RefreshInfo(req_data)
    end
end

function M:RefreshInfo(req_data)

    local user_info_data = self.simulatedModel:GetUserInfoDate()
    if user_info_data == nil then
        return
    end
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.randomNum.text = user_info_data.refreshLimit == - 1 and "∞" or user_info_data.refreshLimit 
    self.attrStatusToolbar:Refresh(user_info_data.attrs)
    --天赋列表
    for idx,go in pairs(uiElemsBinder.talents or {}) do
        local talent_data = user_info_data.talentList[idx]
        if talent_data then
            go:SetActive(true)
            local ele = CommonHelper.GetUIElemBinder(go)
            local cfg = talent_cfg[talent_data.talentId]
            if cfg then 
                local color = Lv2Color[cfg.lv]
                ele.talentName.color = color
                ele.talentName.text = i18NStr[cfg.name]
            end
            if cfg.des then
                ele.talentVal.text = i18NStr[cfg.des]
            elseif cfg.format then
                local one_data = talent_data.attrChanges[1]
                if one_data then
                    local one_val = math.abs(one_data.count)
                    local fmct =i18NStr[cfg.format]
                    local des = string.format(fmct,tostring(one_val))
                    ele.talentVal.text = des
                else
                    local fmct =i18NStr[cfg.format]
                    local des = string.format(fmct,0)
                    ele.talentVal.text = des
                end
            else
                local des = self.simulatedModel:GetAttrDescStr(talent_data.attrChanges,true)
                ele.talentVal.text = des --计算各个属性的加成
            end
        else
            go:SetActive(false)
        end
    end
    --刷新属性的颜色变化
    local attr_eff = {}
    for _,v in pairs(user_info_data.talentList or {}) do
        for _,data in pairs(v.attrChanges or {}) do
            local item = {
                attrId = data.attrId,
                count = data.count,
                changeRate = data.changeRate
            }
            attr_eff[data.attrId] = item
        end
    end
    self.attrStatusToolbar:RefreshAttrColor(attr_eff)
end

function M:OnGameSimsStartCareer(data,req_data)
    UIHelper.HideView(UIViewDef.MiniGameSimulatedStart)
    UIHelper.ShowView(UIViewDef.MiniGameSimulatedStory,1)
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.achievementTxt.text = i18NStr.act_xmas2023_game_tip_006
    uiElemsBinder.attrTxt.text = i18NStr.act_xmas2023_game_att_001
    uiElemsBinder.startTxt.text = i18NStr.act_xmas2023_game_btn_002
    uiElemsBinder.talentTxt.text = i18NStr.act_xmas2023_game_talent_001
    self.attrStatusToolbar:UpdateLanguage()
end

return M
