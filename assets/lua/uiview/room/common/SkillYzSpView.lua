--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/11/12 17:08:05
    Comment: 胡打牌必杀技界面 1002404角色
]]

local TimerTable   = require "Common/TimerTable"
local UIViewBase   = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)
local PoolName  = "YzSpEffectGo"


function M:ctor()
end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    if CommonHelper.IsWatchingWindow() then
        self:SetUILayer(UILAYER.MIDLE)
    else
        self:SetUILayer(UIViewDef.SkillYzSp.viewLayer)
    end
    Event.Brocast(InternalEvt.room_load_finish,viewGo)
    self.rt_table = UnityEngine.RenderTexture.GetTemporary(2338, 1080, 24)
    self.hu_effect_go = nil
    self.videoPlayer = nil
    self.aniamtor = nil
    self.rawImg = nil
end

function M:OnShow(role_id, skin_id,model,preview,reload)

    local uiElemsBinder = self.uiElemsBinder
    self.showTable = TimerTable.new()
    self.timerTable = TimerTable.new()

    local pool = csharp.ObjPoolMgr:GetPool(PoolName)
    if pool == nil then
        local prefab = GameModules.ResMgr:LoadPrefab(EResType.Effect, CommonHelper.GetVideoResName("YzSpEffectGo"))
        pool = csharp.ObjPoolMgr:CreatePool(PoolName, 1, prefab)
    end

    local hu_effect_go = csharp.ObjPoolMgr:Get("YzSpEffectGo")
    local ele = CommonHelper.GetUIElemBinder(hu_effect_go)
    self.hu_effect_go = hu_effect_go
    self.videoPlayer = ele.videoPlayer
    self.rawImg = ele.videoRewImg
    self.aniamtor = ele.aniamtor
    ele.videoPlayer.targetTexture = self.rt_table
    ele.videoRewImg.texture = self.rt_table

    if reload then
        hu_effect_go.transform.parent = uiElemsBinder.reloadNode
        self.videoPlayer:Prepare()
        self.ViewGo.transform.localScale = Vector3.New(0,0,0)
        ele.rtf.anchorMin = Vector2.New(0, 0)
        ele.rtf.anchorMax = Vector2.New(1, 1)
        ele.rtf.sizeDelta = Vector2.New(0, 0)
        ele.rtf.anchoredPosition = Vector3.New(0, 0,0)
        hu_effect_go.transform.localPosition = Vector3.New(0,0,0)
        hu_effect_go.transform.localScale = Vector3.New(1,1,1)
    else
       
        self.aniamtor:Play("")
        self.aniamtor:Play("SkillYzSpPanel")
        self.videoPlayer:Play()
        hu_effect_go.transform.parent = uiElemsBinder.root
        ele.rtf.anchorMin = Vector2.New(0, 0)
        ele.rtf.anchorMax = Vector2.New(1, 1)
        ele.rtf.sizeDelta = Vector2.New(0, 0)
        ele.rtf.anchoredPosition = Vector3.New(0,0,0)
        hu_effect_go.transform.localScale = Vector3.New(1,1,1)
        hu_effect_go.transform.localPosition = Vector3.New(0,0,0)
        self:UpdateRole(role_id, skin_id,model,preview)
    end
end

function M:OnRefresh(role_id, skin_id,model,preview)
    local uiElemsBinder = self.uiElemsBinder
    self.ViewGo.transform.localScale = Vector3.New(1,1,1)
    self.videoPlayer:Play()
    self.aniamtor:Play("")
    self.aniamtor:Play("SkillYzSpPanel")
    self.hu_effect_go.transform.parent = uiElemsBinder.root
    self:UpdateRole(role_id, skin_id,model,preview)
end

function M:UpdateRole(role_id, skin_id,model,preview)
    local uiElemsBinder = self.uiElemsBinder
    self.showTable:Append(function()
        local time = 6.5
        local audio_name = "se_skin_skill_1002404"
        if not preview then
            self.timerTable:StopAll()
        end
        self.timerTable:Append(function()
            if preview then
                self.aniamtor:Play("")
                self.aniamtor:Play("SkillYzSpPanel")
                self.videoPlayer:Stop()
                self.videoPlayer:Play()
                self:UpdateRole(role_id, skin_id,model,preview)
            else
               self:Close()
            end
        end, time, 1)
        SoundManager.PlayWithRole(role_id,skin_id,model, audio_name, SoundType.RoleAct)
    end,0,1)
end

--订阅事件
function M:OnInitEvent()
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
end

--取消订阅时间
function M:OnUnInitEvent()
    --Event.RemoveSelfListener(self)
end

function M:OnClose()
    self.videoPlayer:Stop()
    
    csharp.ObjPoolMgr:Release(PoolName, self.hu_effect_go)
    self.hu_effect_go:SetActive(true)
    self.videoPlayer:Prepare()

    if self.rt_table then
        UnityEngine.RenderTexture.ReleaseTemporary(self.rt_table)
        self.rt_table = nil
        self.rawImg.texture = nil
        self.videoPlayer.targetTexture = nil
    end

    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end

    if self.showTable ~= nil then
        self.showTable:Clear()
        self.showTable = nil
    end
end

--界面销毁
function M:OnDestroy()
end

return M
