
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

local SoundCfg = {

    [1] = {
        [1] = "se_event_musciBox_c4_1",
        [2] = "se_event_musciBox_c4_2",
        [3] = "se_event_musciBox_c4_3",
        [4] = "se_event_musciBox_c4_4",
        [5] = "se_event_musciBox_c4_5",
        [6] = "se_event_musciBox_c4_6",
        [7] = "se_event_musciBox_c4_7",
    },
    [2] = {
        [1] = "se_event_musciBox_c3_1",
        [2] = "se_event_musciBox_c3_2",
        [3] = "se_event_musciBox_c3_3",
        [4] = "se_event_musciBox_c3_4",
        [5] = "se_event_musciBox_c3_5",
        [6] = "se_event_musciBox_c3_6",
        [7] = "se_event_musciBox_c3_7",
    }
}


function M:ctor()
end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.is_pc = not csharp.Application.isMobilePlatform
    self.anniversary35rdModel = GameModules.ModelMgr:GetModel(EModelType.Anniversary35rdModel)
    uiElemsBinder.pcTip:SetActive(self.is_pc)
    self.award_clicks = {}
    self.activity_id = nil
    self.is_reward = self.anniversary35rdModel:GetStorySpDone()
    self.effects = {[1] = {},[2] = {}}
end

function M:OnShow(activity_id)
    self.activity_id = activity_id
    if self.is_pc then  
        UpdateBeat:Add(self.OnUpdate, self)
    end
    SoundManager.PauseAudioByType(SoundType.back,true)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)

    for k,go in pairs(uiElemsBinder.mlist or {}) do
        UITools.AddSelfClickHandle(self,go, self.OnClickNote,1,k)
        local trans = go.transform
        local child = trans:GetChild(0)
        self.effects[1][k] = child.gameObject
    end

    for k,go in pairs(uiElemsBinder.klist or {}) do
        UITools.AddSelfClickHandle(self,go, self.OnClickNote,2,k)
        local trans = go.transform
        local child = trans:GetChild(0)
        self.effects[2][k] = child.gameObject
    end
    
    Event.AddSelfListener(self, NetEvt.anniversary35ReceiveTaskAward, self.OnAnniversary35ReceiveTaskAward)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnClickNote(go,ntype,idx)
    local cfgs = SoundCfg[ntype]
    local sound_name = cfgs[idx]
    SoundManager.PlayWithPath("anni35",sound_name, SoundType.UIBg)
    if not self.is_reward then
        local save_idx = idx
        if ntype == 2 then
            save_idx = idx + 7
        end
        table.insert(self.award_clicks,save_idx)
        self:CheckAwards()
    end

    local eff_go = self.effects[ntype][idx]
    eff_go:SetActive(false)
    eff_go:SetActive(true)
end

function M:CheckAwards()
    
    local args = {
        9,13,14,13,9,9
    }

    if #self.award_clicks < #args then
        return
    end

    local get_reward = true
    for i = 1,#args do
        local aim = args[i]
        local save = self.award_clicks[i]
        if aim ~= save then
            get_reward = false
            break
        end
    end

    if get_reward then
       self.award_clicks = {}
       CommonHelper.GameFlowLog("activity_35rd_music_click")
       self.anniversary35rdModel:anniversary35ReceiveTaskAward(self.activity_id,nil,2)
    end
end

function M:OnAnniversary35ReceiveTaskAward(_,_,rewards)
    self.is_reward = self.anniversary35rdModel:GetStorySpDone()
    if rewards then
        CommonHelper.ShowReward(rewards)
    end
end

function M:OnUpdate()

    if csharp.Input.GetKeyDown(csharp.KeyCode.Q) then
        self:OnClickNote(nil,1,1)
    end

    if csharp.Input.GetKeyDown(csharp.KeyCode.W) then
        self:OnClickNote(nil,1,2)
    end

    if csharp.Input.GetKeyDown(csharp.KeyCode.E) then
        self:OnClickNote(nil,1,3)
    end

    if csharp.Input.GetKeyDown(csharp.KeyCode.R) then
        self:OnClickNote(nil,1,4)
    end

    if csharp.Input.GetKeyDown(csharp.KeyCode.T) then
        self:OnClickNote(nil,1,5)
    end

    if csharp.Input.GetKeyDown(csharp.KeyCode.Y) then
        self:OnClickNote(nil,1,6)
    end

    if csharp.Input.GetKeyDown(csharp.KeyCode.U) then
        self:OnClickNote(nil,1,7)
    end

    -------------------

    if csharp.Input.GetKeyDown(csharp.KeyCode.A) then
        self:OnClickNote(nil,2,1)
    end

    if csharp.Input.GetKeyDown(csharp.KeyCode.S) then
        self:OnClickNote(nil,2,2)
    end

    if csharp.Input.GetKeyDown(csharp.KeyCode.D) then
        self:OnClickNote(nil,2,3)
    end

    if csharp.Input.GetKeyDown(csharp.KeyCode.F) then
        self:OnClickNote(nil,2,4)
    end

    if csharp.Input.GetKeyDown(csharp.KeyCode.G) then
        self:OnClickNote(nil,2,5)
    end

    if csharp.Input.GetKeyDown(csharp.KeyCode.H) then
        self:OnClickNote(nil,2,6)
    end

    if csharp.Input.GetKeyDown(csharp.KeyCode.J) then
        self:OnClickNote(nil,2,7)
    end
end


function M:OnClose()
    if self.is_pc then  
        UpdateBeat:Remove(self.OnUpdate, self)
    end
    SoundManager.PauseAudioByType(SoundType.back,false)
end

--界面销毁
function M:OnDestroy()

end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
end

return M
