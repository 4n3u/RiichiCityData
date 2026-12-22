local TimerTable = require "Common/TimerTable"
local M = class()

function M:ctor(behindBgGoTrans,frontBgGoTrans,parent,isPreview)
    ---@type HallDiyDesignModel
    self.hallDiyDesignModel = GameModules.ModelMgr:GetModel(EModelType.HallDiyDesignModel)
    ---@type PlayerModel
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)

    --_instance = self
    self.behindBgGoTrans = behindBgGoTrans
    self.frontBgGoTrans = frontBgGoTrans
    self.parent = parent
    self.isPreview = isPreview

    self.behindBgGo = nil
    self.behindBgBinder =  nil
    self.behindBgSpineSkeleton = nil
    self.frontBgGo = nil
    self.frontBgBinder = nil
    self.frontBgSpineSkeleton = nil

    self.spineInteractive = nil
    self.timerTable = TimerTable.new()
    self:InitSpine()
    self:OnInitEvent()
end

function M:InitSpine()
    local radio = DeviceManager.GetScaleAtScreenSize(3843,1440)
    --后景
    local prefab = GameModules.ResMgr:LoadPrefab(EResType.HallBgPrefabs,"SwimHallBg")
    local go = FunctionUtil.newObject(prefab,self.behindBgGoTrans)
    self.behindBgGo = go
    self.behindBgGo.transform.localScale = Vector3.New(radio,radio,1)
    self.behindBgBinder =  CommonHelper.GetUIElemBinder(self.behindBgGo)
    self.behindBgSpineSkeleton = self.behindBgBinder.skeleton
    if not self.isPreview then
        if self.behindBgBinder.changeClick and self.behindBgBinder.seasonClick then
            UITools.AddSelfClickHandle(self, self.behindBgBinder.changeClick, self.OnClickSwimChanege)
            UITools.AddSelfClickHandle(self, self.behindBgBinder.seasonClick, self.OnClickSeasonClick)
        end
        --前景
        local prefab = GameModules.ResMgr:LoadPrefab(EResType.HallBgPrefabs,"SwimHallBgFront")
        local go = FunctionUtil.newObject(prefab,self.frontBgGoTrans)
        self.frontBgGo = go
        self.frontBgGo.transform.localScale = Vector3.New(radio,radio,1)
        self.frontBgBinder =  CommonHelper.GetUIElemBinder(self.frontBgGo)
        self.frontBgSpineSkeleton = self.frontBgBinder.skeleton
        if self.frontBgBinder.changeClick then
            UITools.AddSelfClickHandle(self, self.frontBgBinder.changeClick, self.OnClickSwimChanege)
        end
    end
    if self.isPreview then
        --专门给背景预览做的接口
        --self:SetBgState(true,false)
    else
        self:RefershBgState()
    end
end

function M:SetBgActive(flag)
    if self.behindBgGo then
        self.behindBgGo:SetActive(flag)
    end
    if self.frontBgGo then
        self.frontBgGo:SetActive(flag)
    end
end


function M:SetMatchingFrontPos()
    if self.frontBgGo then
        self.frontBgGo.transform.localPosition = Vector3.New(-1234,0,0)
    end
end

--商店预览是没有前景的  后景设置单独一个接口
function M:SetBgState(isSpring,isNight)
    local bgSkin,bgAnimatorName
    bgSkin = "GUAN"
    if isNight then
        bgAnimatorName = isSpring and "CHUN_HEI" or "DONG-HEI"
    else
        bgAnimatorName = isSpring and "CHUN_BAI" or "DONG-BAI"
    end
    self.behindBgSpineSkeleton.AnimationState:ClearTracks()
    self.behindBgSpineSkeleton.AnimationState:SetAnimation(0,bgAnimatorName,true)
    self.behindBgSpineSkeleton.Skeleton:SetSkin(bgSkin)
    self.behindBgSpineSkeleton.Skeleton:SetToSetupPose()
    self.behindBgSpineSkeleton:Update(0);

end

--大厅方案预览是有前景的
function M:SetBgStateHall(isSpring,isNight)
    local curRippleValue = csharp.PlayerPrefs.GetInt(PrefsKey.hall_bg_state_25017_ripple, 0)
    local isShowRipple = curRippleValue == 0
    local bgSkin,bgAnimatorName
    bgSkin = isShowRipple and "KAI" or "GUAN"
    if isNight then
        bgAnimatorName = isSpring and "CHUN_HEI" or "DONG-HEI"
    else
        bgAnimatorName = isSpring and "CHUN_BAI" or "DONG-BAI"
    end
    self.behindBgSpineSkeleton.AnimationState:ClearTrack(0)
    self.behindBgSpineSkeleton.AnimationState:SetAnimation(0,bgAnimatorName,true)
    self.behindBgSpineSkeleton.Skeleton:SetSkin(bgSkin)
    self.behindBgSpineSkeleton.Skeleton:SetToSetupPose()
    self.behindBgSpineSkeleton:Update(0);
    self.frontBgSpineSkeleton.AnimationState:ClearTrack(0)
    self.frontBgSpineSkeleton.AnimationState:SetAnimation(0,bgAnimatorName,true)
    self.frontBgSpineSkeleton.Skeleton:SetSkin(bgSkin)
    self.frontBgSpineSkeleton.Skeleton:SetToSetupPose()
    self.frontBgSpineSkeleton:Update(0);
end

function M:RefershBgState(aimIsNight,aimIsSpring,aimIsRipple,bgTimeState)
    if self.behindBgSpineSkeleton == nil or self.behindBgSpineSkeleton.AnimationState == nil then
        return
    end
    local curSeasonValue = csharp.PlayerPrefs.GetInt(PrefsKey.hall_bg_state_25017_season, 0)
    local curRippleValue = csharp.PlayerPrefs.GetInt(PrefsKey.hall_bg_state_25017_ripple, 0)
    --判断是否春天
    local isSpring = curSeasonValue == 0
    local isShowRipple = curRippleValue == 0
    --判断是否晚上
    local homeData = self.hallDiyDesignModel:GetCurHallDiyDesignData()
    local curTimeSetValue = self.hallDiyDesignModel:GetTimeSetValue(homeData)
    local isNight = false
    local curDateTime = csharp.DateTime.Now
    local Hour = curDateTime.Hour
    if bgTimeState ~= nil then
        curTimeSetValue = bgTimeState
    end
    if curTimeSetValue == 0 then
        if Hour <= 7 or Hour >= 19 then
            isNight = true
        end
    elseif curTimeSetValue == 1 then
        isNight = false
    elseif curTimeSetValue == 2 then
        isNight = true
    end

    if aimIsNight ~= nil then
        isNight = aimIsNight
    end
    if aimIsSpring ~= nil then
        isSpring = aimIsSpring
    end
    if aimIsRipple ~= nil then
        isShowRipple = aimIsRipple
    end

    local bgSkin,bgAnimatorName
    bgSkin = isShowRipple and "KAI" or "GUAN"
    if isNight then
        bgAnimatorName = isSpring and "CHUN_HEI" or "DONG-HEI"
    else
        bgAnimatorName = isSpring and "CHUN_BAI" or "DONG-BAI"
    end
    self.behindBgSpineSkeleton.AnimationState:ClearTrack(0)
    self.behindBgSpineSkeleton.AnimationState:SetAnimation(0,bgAnimatorName,true)
    self.behindBgSpineSkeleton.Skeleton:SetSkin(bgSkin)
    self.behindBgSpineSkeleton.Skeleton:SetToSetupPose()
    self.behindBgSpineSkeleton:Update(0);

    if not self.isPreview then
        self.frontBgSpineSkeleton.AnimationState:ClearTrack(0)
        self.frontBgSpineSkeleton.AnimationState:SetAnimation(0,bgAnimatorName,true)
        self.frontBgSpineSkeleton.Skeleton:SetSkin(bgSkin)
        self.frontBgSpineSkeleton.Skeleton:SetToSetupPose()
        self.frontBgSpineSkeleton:Update(0);
    end
end

function M:RefershBgRippleState()
    local curSeasonValue = csharp.PlayerPrefs.GetInt(PrefsKey.hall_bg_state_25017_season, 0)
    local curRippleValue = csharp.PlayerPrefs.GetInt(PrefsKey.hall_bg_state_25017_ripple, 0)
    --判断是否春天
    local isSpring = curSeasonValue == 0
    local isShowRipple = curRippleValue == 0
    --判断是否晚上
    local homeData = self.hallDiyDesignModel:GetCurHallDiyDesignData()
    local curTimeSetValue = self.hallDiyDesignModel:GetTimeSetValue(homeData)
    local isNight = false
    local curDateTime = csharp.DateTime.Now
    local Hour = curDateTime.Hour
    if curTimeSetValue == 0 then
        if Hour <= 7 or Hour >= 19 then
            isNight = true
        end
    elseif curTimeSetValue == 1 then
        isNight = false
    elseif curTimeSetValue == 2 then
        isNight = true
    end

    local bgSkin,bgAnimatorName
    bgSkin = isShowRipple and "KAI" or "GUAN"
    if isNight then
        bgAnimatorName = isSpring and "CHUN_HEI" or "DONG-HEI"
    else
        bgAnimatorName = isSpring and "CHUN_BAI" or "DONG-BAI"
    end
    self.frontBgSpineSkeleton.AnimationState:ClearTrack(0)
    self.frontBgSpineSkeleton.AnimationState:SetAnimation(0,bgAnimatorName,true)
    self.frontBgSpineSkeleton.Skeleton:SetSkin(bgSkin)
    self.frontBgSpineSkeleton.Skeleton:SetToSetupPose()
    self.frontBgSpineSkeleton:Update(0);
end

function M:SetSpineInteractive(ins)
    self.spineInteractive = ins
end

function M:OnInitEvent()
    --Event.AddSelfListener(self, InternalEvt.skin_game_trigger_bupomixiao,self.OnMiXiaoSpineTrigger)
end

function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClickSwimChanege(go)
    if self.changeIng or UIHelper.IsViewShow(UIViewDef.HallDiyDoubleDesign) or UIHelper.IsViewShow(UIViewDef.HallDiyDesign) or UIHelper.IsViewShow(UIViewDef.Matching) then
        return
    end
    local curRippleValue = csharp.PlayerPrefs.GetInt(PrefsKey.hall_bg_state_25017_ripple, 0)
    local newRippleValue = curRippleValue == 0 and 1 or 0
    csharp.PlayerPrefs.SetInt(PrefsKey.hall_bg_state_25017_ripple, newRippleValue)
    self.changeIng = true
    if newRippleValue == 0 then
        self.frontBgBinder.animator:Play("SwimHallBgFront_Open",0,0)
        self:RefershBgState()
        self.timerTable:Append(function()
            self.changeIng = false
        end,0.5,1)
    else
        self.frontBgBinder.animator:Play("SwimHallBgFront_Close",0,0)
        self.timerTable:Append(function()
            self.changeIng = false
            self:RefershBgState()
        end,0.35,1)
    end
end

function M:OnClickSeasonClick(go)
    if self.changeIng or UIHelper.IsViewShow(UIViewDef.HallDiyDoubleDesign) or UIHelper.IsViewShow(UIViewDef.HallDiyDesign) or UIHelper.IsViewShow(UIViewDef.Matching) then
        return
    end
    local curSeasonValue = csharp.PlayerPrefs.GetInt(PrefsKey.hall_bg_state_25017_season, 0)
    local curSeasonValue = curSeasonValue == 0 and 1 or 0
    csharp.PlayerPrefs.SetInt(PrefsKey.hall_bg_state_25017_season, curSeasonValue)

    self.changeIng = true
    if curSeasonValue == 0 then
        self.frontBgBinder.animator:Play("SwimHallBg_SpringTFX",0,0)
    elseif curSeasonValue == 1 then
        self.frontBgBinder.animator:Play("SwimHallBg_WinterTFX",0,0)
    end
    self:RefershBgState()
    self.timerTable:Append(function()
        self.changeIng = false
    end,2.2,1)
end

function M:Destroy()
    if self.frontBgGo then
        UITools.RemoveSelfClickHandle(self, self.frontBgGo)
        FunctionUtil.destroy(self.frontBgGo)
    end
    if self.behindBgGo then
        UITools.RemoveSelfClickHandle(self, self.behindBgGo)
        FunctionUtil.destroy(self.behindBgGo)
    end
    self.frontBgGo = nil
    self.frontBgBinder =  nil
    self.frontBgSpineSkeleton = nil
    self.behindBgGo = nil
    self.behindBgBinder =  nil
    self.behindBgSpineSkeleton = nil

    self:OnUnInitEvent()
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
end

return M