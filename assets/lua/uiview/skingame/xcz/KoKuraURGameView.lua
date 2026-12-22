--[[
    Copyright(c) HappyWoods
    Creator     : dylan
    Date        : 2024/11/13 14:47:37
    Comment     : 小仓奏UR皮肤游戏
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local TimerTable = require "Common/TimerTable"
---@class KoKuraURGameView
local M = class(UIViewBase)
local _instance = nil
local cache_vec3 = Vector3.New(0, 0, 0)
local bullet_init_pos = Vector3.New(-50, 120, 0)
local cache_vec3 = Vector3.New(0, 0, 0)
local DemonMovePosMap = {Vector3.New(-321, 271, 0),Vector3.New(321, -271, 0),Vector3.New(321,271, 0),Vector3.New(-321,-271, 0)}
local AngleMovePosMap = {Vector3.New(-332, 270, 0),Vector3.New(332, -270, 0),Vector3.New(332,270, 0),Vector3.New(-332,-270, 0)}

function M:OnInit(viewGo)
    _instance = self
    self.uiCamera = GameModules.UIMgr:GetCamera()
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.demonGoBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.demonGoTrans.gameObject)
    self.angleGoBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.angleGoTrans.gameObject)
    local roleSpineBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.roleSpine)
    self.roleSpineSkeleton = roleSpineBinder.skeleton

    self.hpIconBinderList = {}
    for i,hpIconGo in pairs(self.uiElemsBinder.hpIconList) do
        self.hpIconBinderList[i] = CommonHelper.GetUIElemBinder(hpIconGo)
    end
    local demonSpineBinder = CommonHelper.GetUIElemBinder(self.demonGoBinder.spine)
    self.demonSpineSkeleton = demonSpineBinder.skeleton
    local angleSpineBinder = CommonHelper.GetUIElemBinder(self.angleGoBinder.spine)
    self.angleSpineSkeleton = angleSpineBinder.skeleton

    self.delegates = {
        ["ReadyToShootCompleteFun"] =  function(trarck)
            self:ReadyToShootCompleteFun(trarck) end,
        ["ReadyToReloadCompleteFun"] =  function(trarck)
            self:ReadyToReloadCompleteFun(trarck) end,
        ["ReadyToIdleCompleteFun"] =  function(trarck)
            self:ReadyToIdleCompleteFun(trarck) end,
        ["ReadyToReloadCompleteFun2"] =  function(trarck)
            self:ReadyToReloadCompleteFun2(trarck) end,
        ["ReadyToWinCompleteFun"]=  function(trarck)
            self:ReadyToWinCompleteFun(trarck) end,
        ["ReadyToWinCompleteFun2"]=  function(trarck)
            self:ReadyToWinCompleteFun2(trarck) end,
     }
    self.bulletsList = {}
    --local shootAreaSize = uiElemsBinder.enemyArea.sizeDelta

    self.shootAreaX = 342
    self.shootAreaY = 272
    self.offsetPos = Vector3.zero

    self.demonTimer = TimerTable.new()
    self.angleTimer = TimerTable.new()
    self.angleMPAddTimer = TimerTable.new()
    self.hpTimer = TimerTable.new()
    self.timerTable = TimerTable.new()
    self.speicialTable = TimerTable.new()
    UpdateBeat:Add(self.OnUpdate, self)
end

function M:OnShow(elemsBinder)
    self:InitSpine()
    self:InitGameParams()
    self.timerTable:Append(function()
        self:CreatMoveAim()
    end,1.2,1)

    self:PlayGameBgMusic()
end

function M:PlayGameBgMusic()
    local bg_name = "kokura_ur_bgm"
    if not SoundManager.IsPlayActBgMusic(bg_name) then
        SoundManager.PlayBgMusic(bg_name)
    end
end


function M:InitGameParams()
    self.isAimAtTarget = false
    self.isReloading = false
    self.isAngleDeath = false
    self.isDemonDeath = false
    self.isReadyDemonDeath = false
    self.isReadyAngleDeath = false
    self.isFire = false
    self.isOnMouseDown = false
    self.isGameOver = false
    self.bulletsList = {}

    self.bulletLmitCount = 100 --子弹数量上限
    self.curRemainBullt = 100   --当前子弹数量
    self.attack = 15  --每发子弹伤害
    self.attackSpeed = 10 --射速

    self.demonHpLimt = 800 --恶魔血量上限
    self.curDemonHp = 800 --当前恶魔血量
    self.demonBaseSpeed = 200 --恶魔基础移动速度
    self.demonSpeed = 200 --恶魔移动速度，随血量减少递增
    self.angelMpLimt = 500 --天使能量上限
    self.curAngelMp = 150   --当前天使能量
    self.angelAddSpeed = 10 --天使充能速度
    self.angelMoveSpeedRound1 = 250 --天使移动速度第一轮
    self.angelMoveSpeedRound2 = 400 --天使移动速度第二轮
    self.angelMoveSpeedRound3 = 500 --天使移动速度第三轮
    self.bulletSpeed = 3000

    self.curKillCount = 0 --当前击杀数量
    self.oldKillCount = 0

    self.uiElemsBinder.bulletLimitValue.text = self.bulletLmitCount
    self.uiElemsBinder.curBulletValue.text = self.curRemainBullt
    self.uiElemsBinder.koFlag:SetActive(false)
    self.uiElemsBinder.starFX:SetActive(false)
    self:SetAimAchieveCount(self.curKillCount)
    self.uiElemsBinder.aimIconAnimator:Play("aimIcon_default")
end

function M:InitSpine()
    local skinList = {"Normal","ZHUANGSHI/YIFU","ZHUANGSHI/WAZI","ZHUANGSHI/XIEZI"}
    local skeletonGraphic = self.roleSpineSkeleton
    local skins = FunctionUtil.GetSpineSkins(skeletonGraphic.SkeletonData,skinList)
    local mult_skin = FunctionUtil.CreateMultSkins("mult_skin",skins)
    skeletonGraphic.Skeleton:SetSkin(mult_skin)
    skeletonGraphic.Skeleton:SetToSetupPose()

    local animation_name = "BEIZHAN-ZHENG/beizhan_IDLE"
    local track = self.roleSpineSkeleton.AnimationState:SetAnimation(0,animation_name,true)
    --[[local total_time = FunctionUtil.GetSpineAnimationDuration2(self.roleSpineSkeleton.AnimationState,animation_name)
    track.TimeScale = 0
    track.AnimationStart = total_time]]
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    --UITools.AddSelfClickHandle(self, uiElemsBinder.clickGoTrans.gameObject, self.OnClickClickGoTrans)
    UITools.AddSelfOnDrag(self, uiElemsBinder.clickGoTrans.gameObject, self.OnDrag,self.OnBeginDrag,self.OnEndDrag)
    self.buttonPointDown = uiElemsBinder.clickGoTrans.gameObject:GetComponent("ButtonPointDown")
    self.buttonPointDown.onPressDown = function(elapseTime)
        self:OnClickClickGoDown(elapseTime)
    end
    self.buttonPointDown.onPressUp = function(elapseTime)
        self:OnClickClickGoUp(elapseTime)
    end
end

--隐藏火花
function M:ResetFire()
    local track4 = self.roleSpineSkeleton.AnimationState:GetCurrent(4)
    if track4 then
        track4.AnimationStart = 0
        track4.TimeScale = 0
    end
    self.roleSpineSkeleton.AnimationState:ClearTrack(5)
    self.roleSpineSkeleton.AnimationState:SetAnimation(5,"BEIZHAN-BEI/kaiqiang_pigu", true)
    local track5 = self.roleSpineSkeleton.AnimationState:GetCurrent(5)
    if track5 then
        track5.AnimationStart = 0
        track5.TimeScale = 0
        self:SetFireSoltAlpha(0)
    end
    self.roleSpineSkeleton.AnimationState:Apply(self.roleSpineSkeleton.Skeleton)
    self.roleSpineSkeleton.Skeleton:UpdateWorldTransform()
    self.roleSpineSkeleton:LateUpdate()
end

--准备开枪
function M:ReadyToShoot()
    --从当前状态变为开枪自身
    --1.当前状态为普通待机
    --2.当前状态正在换弹
    --3.当前状态正在从开枪转身
    self.uiElemsBinder.panelAnimator:Play("KoKura_Zoom_In",0,0)
    self.speicialTable:Clear()
    self.roleSpineSkeleton.Skeleton:UpdateWorldTransform()
    --self.roleSpineSkeleton.Skeleton:SetToSetupPose()
    self.roleSpineSkeleton.AnimationState:ClearTracks()
    self.roleSpineSkeleton.AnimationState:SetAnimation(0,"BEIZHAN-ZHENG/zhuanshen1",false)
    self.roleSpineSkeleton.AnimationState:SetAnimation(1,"BEIZHAN-ZHENG/zhuanshen1_gensui",false)
    local Complete = self.roleSpineSkeleton.AnimationState.Complete
    Complete = Complete - self.delegates["ReadyToIdleCompleteFun"]
    self.roleSpineSkeleton.AnimationState.Complete = Complete
    Complete = Complete + self.delegates["ReadyToShootCompleteFun"]
    self.roleSpineSkeleton.AnimationState.Complete = Complete
end


--停止开枪，变回待机
function M:ReadyToIdle()
    --停止开枪，变回待机
    --1.当前状态为正在开枪
    --2.当前状态为背面待机
    self.uiElemsBinder.panelAnimator:Play("KoKura_Zoom_Out",0,0)
    self:ResetFire()
    self.isAimAtTarget = false
    self.roleSpineSkeleton.Skeleton:UpdateWorldTransform()
    --self.roleSpineSkeleton.Skeleton:SetToSetupPose()
    self.roleSpineSkeleton.AnimationState:ClearTracks()
    self.roleSpineSkeleton.AnimationState:SetAnimation(0,"BEIZHAN-BEI/zhuanshen2",false)
    self.roleSpineSkeleton.AnimationState:SetAnimation(1,"BEIZHAN-BEI/zhuanshen2_gensui",false)
    local Complete = self.roleSpineSkeleton.AnimationState.Complete
    Complete = Complete - self.delegates["ReadyToShootCompleteFun"]
    self.roleSpineSkeleton.AnimationState.Complete = Complete
    Complete = Complete + self.delegates["ReadyToIdleCompleteFun"]
    self.roleSpineSkeleton.AnimationState.Complete = Complete
    self.roleSpineSkeleton.Skeleton:UpdateWorldTransform()
    self.roleSpineSkeleton.Skeleton:SetToSetupPose()

    --[[self.speicialTable:Clear()
    self.speicialTable:Append(function()

    end,0.02,1)]]
end

function M:ReadyToShootCompleteFun(trarck)
    -- self.roleSpineSkeleton.AnimationState.ClearTrack(trarck.);
    --local self = _instance
    self.isAimAtTarget = true
    self.roleSpineSkeleton.AnimationState:SetAnimation(0,"BEIZHAN-BEI/IDLE",true)
    self.roleSpineSkeleton.AnimationState:SetAnimation(2,"BEIZHAN-BEI/X", false)
    self.roleSpineSkeleton.AnimationState:SetAnimation(3,"BEIZHAN-BEI/Y", false)
    if self.aim_x_total_time == nil or self.aim_x_total_time == nil then
        self.aim_x_total_time = FunctionUtil.GetSpineAnimationDuration2(self.roleSpineSkeleton.AnimationState,"BEIZHAN-BEI/X")
        self.aim_y_total_time = FunctionUtil.GetSpineAnimationDuration2(self.roleSpineSkeleton.AnimationState,"BEIZHAN-BEI/Y")
    end
    self.roleSpineSkeleton.AnimationState:SetAnimation(4,"BEIZHAN-BEI/kaiqiang", true)
    self.roleSpineSkeleton.AnimationState:SetAnimation(5,"BEIZHAN-BEI/kaiqiang_pigu", true)
    local track4 = self.roleSpineSkeleton.AnimationState:GetCurrent(4)
    track4.TimeScale = 0
    local track5 = self.roleSpineSkeleton.AnimationState:GetCurrent(5)
    track5.TimeScale = 0
    self:SetFireSoltAlpha(0)
 
    local Complete = self.roleSpineSkeleton.AnimationState.Complete
    Complete = Complete -  self.delegates["ReadyToShootCompleteFun"]
    self.roleSpineSkeleton.AnimationState.Complete = Complete
end

function M:SetFireSoltAlpha(alpha)
    
    local args = {"BEI77","BEI76","BEI75","BEI74","BEI73","BEI69","BEI24","BEI72"}
    for k,v in pairs(args or {}) do
        local obj = self.roleSpineSkeleton.Skeleton:FindSlot(v)
        if obj then
            FunctionUtil.SetSoltAlpha(obj,alpha)
        end
    end
end

--停止开枪，播放胜利姿势
function M:ReadyToWin()
    SoundManager.Play(PrefsKey.kokura_ur_shoot_winAct, SoundType.UI)
    self.uiElemsBinder.panelAnimator:Play("KoKuraURGamePanel_Retune",0,0)
    self:ResetFire()
    self.roleSpineSkeleton.Skeleton:UpdateWorldTransform()
    local track2 = self.roleSpineSkeleton.AnimationState:GetCurrent(2)
    if track2 then
        track2.AnimationStart = 0.5
        track2.TimeScale = 0
    end
    local track3 = self.roleSpineSkeleton.AnimationState:GetCurrent(3)
    if track3 then
        track3.AnimationStart = 0.5
        track3.TimeScale = 0
    end
    --清除可能存在的回调
    local Complete = self.roleSpineSkeleton.AnimationState.Complete
    Complete = Complete - self.delegates["ReadyToShootCompleteFun"]
    self.roleSpineSkeleton.AnimationState.Complete = Complete
    local Complete = self.roleSpineSkeleton.AnimationState.Complete
    Complete = Complete - self.delegates["ReadyToIdleCompleteFun"]
    self.roleSpineSkeleton.AnimationState.Complete = Complete
    Complete = Complete - self.delegates["ReadyToReloadCompleteFun2"]
    self.roleSpineSkeleton.AnimationState.Complete = Complete
    Complete = Complete - self.delegates["ReadyToReloadCompleteFun"]
    self.roleSpineSkeleton.AnimationState.Complete = Complete

    self.speicialTable:Append(function()
        --停止开枪，变回待机
        local track = self.roleSpineSkeleton.AnimationState:GetCurrent(0)
        if track then
            local name = FunctionUtil.GetSpineAnimationName(track.Animation)
            if name ~= "BEIZHAN-BEI/IDLE" then
                self.roleSpineSkeleton.Skeleton:UpdateWorldTransform()
                self.roleSpineSkeleton.AnimationState:ClearTracks()
                self.roleSpineSkeleton.AnimationState:SetAnimation(0,"BEIZHAN-ZHENG/zhuanshen1",false)
                self.roleSpineSkeleton.AnimationState:SetAnimation(1,"BEIZHAN-ZHENG/zhuanshen1_gensui",false)
                local Complete = self.roleSpineSkeleton.AnimationState.Complete
                Complete = Complete + self.delegates["ReadyToWinCompleteFun"]
                self.roleSpineSkeleton.AnimationState.Complete = Complete
                return
            end
        end
        self.roleSpineSkeleton.AnimationState:ClearTracks()
        self.roleSpineSkeleton.AnimationState:SetAnimation(0,"BEIZHAN-BEI/shengli",false)
        self.roleSpineSkeleton.Skeleton:UpdateWorldTransform()
    end,0.02,1)
end

function M:ReadyToWinCompleteFun()
    self.roleSpineSkeleton.AnimationState:ClearTracks()
    self.roleSpineSkeleton.AnimationState:SetAnimation(0,"BEIZHAN-BEI/shengli",false)
   --[[ self.roleSpineSkeleton.AnimationState:SetAnimation(0,"BEIZHAN-BEI/IDLE",true)
    local Complete = self.roleSpineSkeleton.AnimationState.Complete
    Complete = Complete - self.delegates["ReadyToWinCompleteFun"]
    self.roleSpineSkeleton.AnimationState.Complete = Complete
    Complete = Complete + self.delegates["ReadyToWinCompleteFun2"]
    self.roleSpineSkeleton.AnimationState.Complete = Complete]]
end

function M:ReadyToWinCompleteFun2()
    self.roleSpineSkeleton.AnimationState:SetAnimation(0,"BEIZHAN-BEI/shengli",false)
    local Complete = self.roleSpineSkeleton.AnimationState.Complete
    Complete = Complete - self.delegates["ReadyToWinCompleteFun2"]
    self.roleSpineSkeleton.AnimationState.Complete = Complete
end


function M:ReadyToReload()
    SoundManager.Play(PrefsKey.kokura_ur_role_reload, SoundType.UI)
    --停止开枪，换弹
    self.isReloading = true
    self.isAimAtTarget = false
    if self.hpTimer then
        self.hpTimer:Clear()
    end
   --[[ self.roleSpineSkeleton.AnimationState:SetAnimation(5,"BEIZHAN-BEI/kaiqiang_pigu", true)
    local track5 = self.roleSpineSkeleton.AnimationState:GetCurrent(5)
    track5.TimeScale = 0
    track5.AnimationStart = 0]]
    self:PlayStopFire()
    self.roleSpineSkeleton.Skeleton:UpdateWorldTransform()
    self.uiElemsBinder.panelAnimator:Play("KoKura_Zoom_Out",0,0)
    self.speicialTable:Append(function()
        self.roleSpineSkeleton.AnimationState:ClearTracks()
        self.roleSpineSkeleton.AnimationState:SetAnimation(0,"BEIZHAN-BEI/zhuanshen2",false)
        self.roleSpineSkeleton.AnimationState:SetAnimation(1,"BEIZHAN-BEI/zhuanshen2_gensui",false)
        local Complete = self.roleSpineSkeleton.AnimationState.Complete
        Complete = Complete + self.delegates["ReadyToReloadCompleteFun"]
        self.roleSpineSkeleton.AnimationState.Complete = Complete
    end,0.03,1)

end

function M:ReadyToReloadCompleteFun(trarck)
    self.roleSpineSkeleton.AnimationState:SetAnimation(0,"BEIZHAN-ZHENG/beizhan_huandan",false)
    local Complete = self.roleSpineSkeleton.AnimationState.Complete
    Complete = Complete - self.delegates["ReadyToReloadCompleteFun"]
    self.roleSpineSkeleton.AnimationState.Complete = Complete
    Complete = Complete + self.delegates["ReadyToReloadCompleteFun2"]
    self.roleSpineSkeleton.AnimationState.Complete = Complete
end

function M:ReadyToReloadCompleteFun2(trarck)
    self.curRemainBullt = self.bulletLmitCount
    self.uiElemsBinder.curBulletValue.text = self.curRemainBullt
    if self.isOnMouseDown then
        self:ReadyToShoot()
    else
        --self.roleSpineSkeleton.AnimationState:ClearTracks()
        self.roleSpineSkeleton.AnimationState:SetAnimation(0,"BEIZHAN-ZHENG/beizhan_IDLE",true)
    end
    self.isReloading = false
    local Complete = self.roleSpineSkeleton.AnimationState.Complete
    Complete = Complete - self.delegates["ReadyToReloadCompleteFun2"]
    self.roleSpineSkeleton.AnimationState.Complete = Complete
end

function M:ReadyToIdleCompleteFun(trarck)
    local self = _instance
    self.roleSpineSkeleton.AnimationState:SetAnimation(0,"BEIZHAN-ZHENG/beizhan_IDLE",true)
    local Complete = self.roleSpineSkeleton.AnimationState.Complete
    Complete = Complete - self.delegates["ReadyToIdleCompleteFun"]
    self.roleSpineSkeleton.AnimationState.Complete = Complete
end

function M:CreatMoveAim()
    if self.isGameOver then
        return
    end
    self.isDemonDeath = false
    self.isAngleDeath = false
    self.isReadyDemonDeath = false
    self.isReadyAngleDeath = false
    self.curAngelMp = self.angelMpLimt * 0.3
    self.curDemonHp = self.demonHpLimt
    self.demonSpeed = self.demonBaseSpeed
    LuaUtil.UpdateRandomSeed()
    local bigIndex = math.random(1,2)
    self.curDemonMoveIndex = math.random(1,4)
    self.curAngleMoveIndex = self.curDemonMoveIndex + math.random(1,3)
    if self.curAngleMoveIndex > 4 then
        self.curAngleMoveIndex = self.curAngleMoveIndex - 4
    end
    self.uiElemsBinder.demonGoTrans.localPosition = DemonMovePosMap[self.curDemonMoveIndex]
    self.uiElemsBinder.angleGoTrans.localPosition = AngleMovePosMap[self.curAngleMoveIndex]

    self.uiElemsBinder.demonGoTrans.localScale = bigIndex == 1 and cache_vec3:Set(1, 1, 1) or cache_vec3:Set(0.85, 0.85, 0.85)
    self.uiElemsBinder.angleGoTrans.localScale = bigIndex == 2 and cache_vec3:Set(1, 1, 1) or cache_vec3:Set(0.85, 0.85, 0.85)
    self.uiElemsBinder.demonGoTrans.gameObject:SetActive(true)
    self.uiElemsBinder.angleGoTrans.gameObject:SetActive(true)

    self.demonGoBinder.breakFlag.gameObject:SetActive(false)
    self.angleGoBinder.breakFlag.gameObject:SetActive(false)
    self.demonGoBinder.hpBg.fillAmount = 1
    self.angleGoBinder.hpBg.fillAmount = 0.3
    self.demonGoBinder.aimHitEff:SetActive(false)
    self.demonGoBinder.bloomEff:SetActive(false)
    self.angleGoBinder.aimHitEff:SetActive(false)
    self.angleGoBinder.bloomEff:SetActive(false)
    self.angleGoBinder.angleWinEff:SetActive(false)
    self.demonGoBinder.spineRoot.gameObject:SetActive(true)
    self.angleGoBinder.spineRoot.gameObject:SetActive(true)
    self.demonGoBinder.hPShow:SetActive(true)
    self.angleGoBinder.hPShow:SetActive(true)
    self:SetLightHPLightBg(0.3,self.angleGoBinder)
    self:SetLightHPLightBg(1,self.demonGoBinder)

    self.demonSpineSkeleton.AnimationState:SetAnimation(0,"IDLE",true)
    self.angleSpineSkeleton.AnimationState:SetAnimation(0,"IDLE",true)

    self:StartDemonMove()
    self:StartAngleMove()
end

function M:StartDemonMove()
    if self.demonTimer then
        self.demonTimer:Clear()
        local nextIndex = self.curDemonMoveIndex + 1
        if nextIndex > 4 then nextIndex = 1 end
        local dist = Vector3.Distance(DemonMovePosMap[self.curDemonMoveIndex], DemonMovePosMap[nextIndex])
        local moveTime = dist / self.demonSpeed
        self.uiElemsBinder.demonGoTrans.transform:DOLocalMove(DemonMovePosMap[nextIndex],moveTime)
        self.demonTimer:Append(function()
            self.curDemonMoveIndex = nextIndex
            self:StartDemonMove()
        end,moveTime,-1)
    end
end

function M:StartAngleMove()
    if self.angleTimer then
        self.angleTimer:Clear()
        local nextIndex = self.curAngleMoveIndex + math.random(1,3)
        if nextIndex > 4 then nextIndex = 1 end
        local dist = Vector3.Distance(AngleMovePosMap[self.curAngleMoveIndex], AngleMovePosMap[nextIndex])
        local curAngleSpeed = self.angelMoveSpeedRound1
        if self.curKillCount < 2 then
            curAngleSpeed = self.angelMoveSpeedRound1
        elseif self.curKillCount < 4 then
            curAngleSpeed = self.angelMoveSpeedRound2
        elseif self.curKillCount <= 6 then
            curAngleSpeed = self.angelMoveSpeedRound3
        end
        local moveTime = dist / curAngleSpeed
        self.uiElemsBinder.angleGoTrans.transform:DOLocalMove(AngleMovePosMap[nextIndex],moveTime)
        self.angleTimer:Append(function()
            self.curAngleMoveIndex = nextIndex
            self:StartAngleMove()
        end,moveTime,-1)
    end
    if self.angleMPAddTimer then
        self.angleMPAddTimer:Clear()
        self.angleMPAddTimer:Append(function()
            self.curAngelMp = self.curAngelMp + self.angelAddSpeed
            if self.curAngelMp >= self.angelMpLimt then
                SoundManager.Play(PrefsKey.kokura_ur_angle_win, SoundType.UI)
                self.curAngelMp = self.angelMpLimt
                self.angleMPAddTimer:Clear()
                self.angleGoBinder.hpBg.fillAmount = 1
                self:SetLightHPLightBg(1,self.angleGoBinder)
                self.angleTimer:Clear()
                self.angleGoBinder.breakFlag.sprite = LocalizationUtil.GetLanSprite("center_zi_angle", "KoKuraURGame", self.uiResLoaderCmptCache)
                self.angleGoBinder.breakFlag.gameObject:SetActive(true)
                self.uiElemsBinder.angleGoTrans:DOKill()
                self.angleGoBinder.aimHitEff:SetActive(false)
                self.angleGoBinder.hPShow:SetActive(false)
                self.angleGoBinder.angleWinEff:SetActive(true)
                self.timerTable:Append(function()
                    self.uiElemsBinder.angleGoTrans.gameObject:SetActive(false)
                    self.isAngleDeath = true
                    self.oldKillCount = self.curKillCount
                    self.curKillCount = self.curKillCount - 1
                    self:SetAimAchieveCount(self.curKillCount)
                end,1.7,1)
            else
                local fillValue = self.curAngelMp == 0 and 0 or self.curAngelMp / self.angelMpLimt
                self.angleGoBinder.hpBg.fillAmount = fillValue
                self:SetLightHPLightBg(self.angleGoBinder.hpBg.fillAmount,self.angleGoBinder)
            end
        end,0.2,-1)
    end
end

function M:SetLightHPLightBg(fillAmount,aimGoBinder)
    local addValue = fillAmount > 0.5 and 0.1 or 0.15
    local lightValue = fillAmount + addValue
    if fillAmount <= 0 then
        lightValue = 0
    end
    if lightValue > 1 then lightValue = 1 end
    aimGoBinder.hpLightBgRect.sizeDelta = cache_vec3:Set(190 * lightValue ,52,0)
end

function M:OnClickClickGoDown()
    if self.isGameOver then
        self.isOnMouseDown = false
        return
    end
    if self.isReloading then
        self.isOnMouseDown = true
        return
    end
    self.isOnMouseDown = true
    local track = self.roleSpineSkeleton.AnimationState:GetCurrent(0)
    if track then
        local name = FunctionUtil.GetSpineAnimationName(track.Animation)
        if name == "BEIZHAN-BEI/IDLE" then
            return
        end
    end
    self:ReadyToShoot()
end

function M:OnClickClickGoUp()
    if self.isGameOver or self.isReloading then
        self.isOnMouseDown = false
        return
    end
    self.isOnMouseDown = false
    if self.curRemainBullt <= self.bulletLmitCount / 2 then
        self.isAimAtTarget = false
        self.isOnMouseDown = false
        self.isFire = false
        self:ReadyToReload()
        return
    else
        self:PlayStopFire()
    end
    self:ReadyToIdle()
end

function M:OnBeginDrag(eventData)
    if self.isReloading or self.isGameOver then
        return
    end
    self.isOnMouseDown = true
    local b, w_pos = FunctionUtil.ScreenPointToLocalPointInRectangle(self.uiElemsBinder.enemyArea.transform,eventData.position)
    self.curPos = w_pos

    --[[local track = self.roleSpineSkeleton.AnimationState:GetCurrent(0)
    if track then
        local name = FunctionUtil.GetSpineAnimationName(track.Animation)
        if name == "BEIZHAN-BEI/IDLE" then
            return
        end
    end
    self:ReadyToShoot()]]
end

function M:OnDrag(eventData)
    if self.isGameOver then
        return
    end
    if self.isOnMouseDown == false then
        self.isOnMouseDown = true
        --self:ReadyToShoot()
    end
    local elemsBinder = self.uiElemsBinder
    local b, w_pos = FunctionUtil.ScreenPointToLocalPointInRectangle(self.uiElemsBinder.enemyArea.transform,eventData.position)
    local offsetPos = w_pos - self.curPos
    self.curPos = w_pos
    local aimIconTranPosition = elemsBinder.aimIcon.transform.anchoredPosition
    local pos = cache_vec3:Set(aimIconTranPosition.x + offsetPos.x, aimIconTranPosition.y + offsetPos.y, 0)
    --local b, pos = FunctionUtil.ScreenPointToLocalPointInRectangle(elemsBinder.enemyArea, eventData.position)
    if pos.x < -self.shootAreaX or pos.x > self.shootAreaX or pos.y < -self.shootAreaY or pos.y > self.shootAreaY then
        pos.x = Mathf.Clamp(pos.x, -self.shootAreaX, self.shootAreaX)
        pos.y = Mathf.Clamp(pos.y, -self.shootAreaY, self.shootAreaY)
    end
    --local worldPos = elemsBinder.enemyArea:TransformPoint(pos)
    --local offsetWPos = worldPos + self.offsetPos
    elemsBinder.aimIcon.transform.anchoredPosition = pos
end

function M:OnEndDrag(eventData)
    if self.isReloading or self.isGameOver then
        return
    end
    self.isOnMouseDown = false
    --[[self:PlayStopFire()
    if self.curRemainBullt <= self.bulletLmitCount / 2 then
        self.isAimAtTarget = false
        self.isOnDrag = false
        self.isFire = false
        self:ReadyToReload()
        return
    end
    self:ReadyToIdle()]]
    self.uiElemsBinder.clickGoTrans.localPosition = Vector3.New(0, 0, 0)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:CheckFireUpdate()
    if self.angleSpineSkeleton.AnimationState == nil or self.demonSpineSkeleton.AnimationState == nil then
        return
    end
    --检测是否打中了目标
    if self.isAimAtTarget then
        local pos = self.uiElemsBinder.aimIcon.transform.localPosition
        local demonPos = self.uiElemsBinder.demonGoTrans.localPosition
        local limitValueX = self.uiElemsBinder.demonGoTrans.sizeDelta.x * self.uiElemsBinder.demonGoTrans.localScale.x / 2
        local limitValueY = self.uiElemsBinder.demonGoTrans.sizeDelta.y * self.uiElemsBinder.demonGoTrans.localScale.y / 2
        if not self.isDemonDeath and not self.isReadyDemonDeath and math.abs(pos.x - demonPos.x) <= limitValueX and math.abs(pos.y - demonPos.y) <= limitValueY then
            if not self.isFire or self.curAimIndex ~= 1 then
                if self.curAimIndex == 2 then
                    self.angleSpineSkeleton.AnimationState:SetAnimation(0,"IDLE",true)
                end
                self:PlayOpenFire(1)
            end
            return
        end
        local anglePos = self.uiElemsBinder.angleGoTrans.localPosition
        local limitValueX = self.uiElemsBinder.angleGoTrans.sizeDelta.x * self.uiElemsBinder.angleGoTrans.localScale.x / 2
        local limitValueY = self.uiElemsBinder.angleGoTrans.sizeDelta.y * self.uiElemsBinder.angleGoTrans.localScale.y / 2
        if not self.isAngleDeath and not self.isReadyAngleDeath and math.abs(pos.x - anglePos.x) <= limitValueX and math.abs(pos.y - anglePos.y) <= limitValueY then
            if not self.isFire or self.curAimIndex ~= 2 then
                if self.curAimIndex == 1 then
                    self.demonSpineSkeleton.AnimationState:SetAnimation(0,"IDLE",true)
                end
                self:PlayOpenFire(2)
            end
            return
        end
        if self.isFire then
            self:PlayStopFireAnimator()
            self:PlayStopFire()
        end
    else
        if self.isFire then
            self:PlayStopFireAnimator()
            self:PlayStopFire()
        end
    end
end

function M:PlayReload()
    self:ReadyToReload()
end

function M:PlayOpenFire(aimIndex)
    self.uiElemsBinder.starFX:SetActive(true)
    self:PlayHitEff2()
    self.uiElemsBinder.aimIconAnimator:Play("aimIcon_shoot")
    self.uiElemsBinder.panelAnimator:Play("KoKuraURGamePanel_Shake",0,0)
    self.isFire = true
    local track4 = self.roleSpineSkeleton.AnimationState:GetCurrent(4)
    local track5 = self.roleSpineSkeleton.AnimationState:GetCurrent(5)
    if track4 then
        track4.TimeScale = 1
    end
    if track5 then
        track5.TimeScale = 1
        self:SetFireSoltAlpha(1)
    end
    --开启掉血
    self.curAimIndex = aimIndex
    self.hpTimer:Clear()
    self.hpTimer:Append(function()
        if self.curRemainBullt <= 0 then
            self:PlayReload()
            return
        end
        if self.curAimIndex == 1 and self.curDemonHp > 0 then --击中恶魔
            self:ShootBullet()
            self.curRemainBullt = self.curRemainBullt - 1
            self.uiElemsBinder.curBulletValue.text = self.curRemainBullt
            self.demonSpineSkeleton.AnimationState:SetAnimation(0,"SHOUJI",true)
            self.curDemonHp = self.curDemonHp - self.attack
            self.demonSpeed = (1 + (self.demonHpLimt - self.curDemonHp) / self.demonHpLimt)  * self.demonBaseSpeed * 1.5
            self.demonGoBinder.aimHitEff:SetActive(false)
            if self.curDemonHp <= 0 then
                self.demonGoBinder.hPShow:SetActive(false)
                self.demonGoBinder.spineRoot.gameObject:SetActive(false)
                self.demonGoBinder.bloomEff:SetActive(true)
                SoundManager.Play(PrefsKey.kokura_ur_monster_boom, SoundType.UI)
                self.curDemonHp = 0
                self.demonGoBinder.hpBg.fillAmount = 0
                self.demonTimer:Clear()
                self.demonGoBinder.breakFlag.sprite = LocalizationUtil.GetLanSprite("center_zi_demon", "KoKuraURGame", self.uiResLoaderCmptCache)
                self.demonGoBinder.breakFlag.gameObject:SetActive(true)
                self.uiElemsBinder.demonGoTrans:DOKill()
                self.isReadyDemonDeath = true
                self.timerTable:Append(function()
                    self.isDemonDeath = true
                    self.uiElemsBinder.demonGoTrans.gameObject:SetActive(false)
                    self.oldKillCount = self.curKillCount
                    self.curKillCount = self.curKillCount + 1
                    self:SetAimAchieveCount(self.curKillCount)
                end,1,1)
            else
                self.demonGoBinder.aimHitEff:SetActive(true)
                self.demonGoBinder.hpBg.fillAmount = self.curDemonHp / self.demonHpLimt
            end
            self:SetLightHPLightBg(self.demonGoBinder.hpBg.fillAmount,self.demonGoBinder)
        elseif self.curAimIndex == 2 and self.curAngelMp > 0 and self.curAngelMp < self.angelMpLimt then --击中天使
            self:ShootBullet()
            self.curRemainBullt = self.curRemainBullt - 1
            self.uiElemsBinder.curBulletValue.text = self.curRemainBullt
            self.angleSpineSkeleton.AnimationState:SetAnimation(0,"SHOUJI",true)
            self.curAngelMp = self.curAngelMp - self.attack
            self.angleGoBinder.aimHitEff:SetActive(false)
            if self.curAngelMp <= 0 then
                self.angleGoBinder.hPShow:SetActive(false)
                self.angleGoBinder.spineRoot.gameObject:SetActive(false)
                self.angleGoBinder.bloomEff:SetActive(true)
                SoundManager.Play(PrefsKey.kokura_ur_monster_boom, SoundType.UI)
                self.curAngelMp = 0
                self.angleGoBinder.hpBg.fillAmount = 0
                self.angleTimer:Clear()
                self.angleMPAddTimer:Clear()
                self.angleGoBinder.breakFlag.sprite = LocalizationUtil.GetLanSprite("center_zi_demon", "KoKuraURGame", self.uiResLoaderCmptCache)
                self.angleGoBinder.breakFlag.gameObject:SetActive(true)
                self.uiElemsBinder.angleGoTrans:DOKill()
                self.isReadyAngleDeath = true
                self.timerTable:Append(function()
                    self.isAngleDeath = true
                    self.uiElemsBinder.angleGoTrans.gameObject:SetActive(false)
                    self.oldKillCount = self.curKillCount
                    self.curKillCount = self.curKillCount + 1
                    self:SetAimAchieveCount(self.curKillCount)
                end,1,1)
            else
                self.angleGoBinder.aimHitEff:SetActive(true)
                self.angleGoBinder.hpBg.fillAmount = self.curAngelMp / self.angelMpLimt
            end
            self:SetLightHPLightBg(self.angleGoBinder.hpBg.fillAmount,self.angleGoBinder)
        end
    end,1/self.attackSpeed,-1)
end

function M:ShootBullet()
    SoundManager.Play(PrefsKey.kokura_ur_shoot_single, SoundType.UI)
    local bullet = UIHelper.GetChildObj(self.uiElemsBinder.bulletPool, self.uiElemsBinder.bullet, 1)
    bullet.gameObject:SetActive(true)
    bullet.transform.parent = self.uiElemsBinder.bulletArea.transform
    local aimIconPosition = self.uiElemsBinder.aimIcon.localPosition
    local posXvalue = ((aimIconPosition.x + 342) / 684) * 45
    local posYvalue = (1- (aimIconPosition.y + 272) / 544) * 160
    local initPos = cache_vec3:Set(bullet_init_pos.x + posXvalue, bullet_init_pos.y - posYvalue, bullet_init_pos.z)
    bullet.transform.anchoredPosition = initPos
    --计算初始角度
    local aimLocalPosition = self.uiElemsBinder.aimIcon.transform.localPosition
    local direction = aimLocalPosition - bullet.transform.localPosition
    local dir = direction.normalized
    local angle = Mathf.Atan2(dir.y, dir.x) * Mathf.Rad2Deg
    bullet.transform.rotation = Quaternion.Euler(0, 0, angle)
    local dist = Vector3.Distance(bullet.transform.localPosition, aimLocalPosition)
    local bulletInfo = {}
    bulletInfo.bullet = bullet
    bulletInfo.dir = dir
    bulletInfo.aimLocalPosition = aimLocalPosition
    bulletInfo.dist = dist
    table.insert(self.bulletsList,bulletInfo)
end

function M:Recycle(bulletInfo)
    bulletInfo.bullet.transform.parent = self.uiElemsBinder.bulletPool.transform
    bulletInfo.bullet.gameObject:SetActive(false)
end

function M:CheckBulletFly()
    local needRemoveMap = {}
    for i,bulletInfo in pairs(self.bulletsList or {}) do
        local next_pos = bulletInfo.dir * self.bulletSpeed * Time.deltaTime
        local new_pos = bulletInfo.bullet.transform.localPosition + next_pos
        bulletInfo.bullet.transform.localPosition = new_pos
        local curDist = Vector3.Distance(bulletInfo.aimLocalPosition, bulletInfo.bullet.transform.localPosition)
        local distanceAbs = math.abs(curDist)
        if distanceAbs <= 200 or distanceAbs > 1500 then
            self:Recycle(bulletInfo)
            table.insert(needRemoveMap,i)
        end
    end
    if #needRemoveMap > 0 then
        table.sort(needRemoveMap, function(a,b) return a > b end)
        for _, index in ipairs(needRemoveMap) do
            table.remove(self.bulletsList, index)
        end
    end
end

function M:PlayStopFireAnimator()
    local animatorIndex  = math.random(1,2)
    self.roleSpineSkeleton.AnimationState:ClearTrack(6)
    self.roleSpineSkeleton.AnimationState:SetAnimation(6,"BEIZHAN-BEI/kaiqiang_gensui"..animatorIndex, false)
end

function M:PlayStopFire()
    self.uiElemsBinder.starFX:SetActive(false)
    self:PlayHitEff2(true)
    self.isFire = false
    if self.hpTimer then
        self.hpTimer:Clear()
    end
    if self.demonSpineSkeleton.AnimationState then
        self.demonSpineSkeleton.AnimationState:SetAnimation(0,"IDLE",true)
    end
    if self.angleSpineSkeleton.AnimationState then
        self.angleSpineSkeleton.AnimationState:SetAnimation(0,"IDLE",true)
    end
    self.uiElemsBinder.aimIconAnimator:Play("aimIcon_default")
    self.uiElemsBinder.panelAnimator:Play("KoKuraURGamePanel_Retune",0,0)
    self:ResetFire()
end

function M:AimAtTarget()
    local aimIconPosition = self.uiElemsBinder.aimIcon.localPosition
    local track2 = self.roleSpineSkeleton.AnimationState:GetCurrent(2)
    if track2 then
        local posXvalue = (aimIconPosition.x + 342) / 684
        track2.TimeScale = 0
        track2.AnimationStart = self.aim_x_total_time * posXvalue
    end
    local track3 = self.roleSpineSkeleton.AnimationState:GetCurrent(3)
    if track3 then
        local posYvalue = (aimIconPosition.y + 272) / 544
        track3.TimeScale = 0
        track3.AnimationStart = self.aim_x_total_time * (1-posYvalue)
    end
end

function M:OnUpdate()
    if self.isAimAtTarget then
        self:AimAtTarget()
    end
    self:CheckFireUpdate()

    self:CheckBulletFly()
end

function M:SetAimAchieveCount(count)
    if count >= 6 then
        self:GameOver()
    else
        if self.isDemonDeath and self.isAngleDeath then
            self:CreatMoveAim()
        end
    end
    if count == nil then
        return
    end
    if count < 0 then count = 0 end
    if count > 6 then count = 6 end
    self.curKillCount = count
    if count <= 2 then
        self:SetAimAchieveItemState(3,0)
        self:SetAimAchieveItemState(2,0)
        self:SetAimAchieveItemState(1,count)
    elseif count <= 4 then
        self:SetAimAchieveItemState(3,0)
        self:SetAimAchieveItemState(2,count - 2)
        self:SetAimAchieveItemState(1,2,true)
    elseif count <= 6 then
        self:SetAimAchieveItemState(3,count - 4)
        self:SetAimAchieveItemState(2,2,true)
        self:SetAimAchieveItemState(1,2,true)
    end
    if self.oldKillCount == 2 and count == 1 then
        self.uiElemsBinder.bgAnimator:Play("XczBg_Stage1")
        SoundManager.Play(PrefsKey.kokura_ur_shoot_lightchange, SoundType.UI)
    elseif (self.oldKillCount == 1 and count == 2) or (self.oldKillCount == 4 and count == 3) then
        self.uiElemsBinder.bgAnimator:Play("XczBg_Stage2")
        SoundManager.Play(PrefsKey.kokura_ur_shoot_lightchange, SoundType.UI)
    elseif self.oldKillCount == 3 and count == 4 then
        self.uiElemsBinder.bgAnimator:Play("XczBg_Stage3")
        SoundManager.Play(PrefsKey.kokura_ur_shoot_lightchange, SoundType.UI)
    end
end

function M:PlayHitEff2(isCanleAllEff)

    self.uiElemsBinder.hitFXstageList[1]:SetActive(false)
    self.uiElemsBinder.hitFXstageList[2]:SetActive(false)
    self.uiElemsBinder.hitFXstageList[3]:SetActive(false)
    if isCanleAllEff then
        return
    end
    local count =  self.curKillCount
    if count < 2 then
        self.uiElemsBinder.hitFXstageList[1]:SetActive(true)
    elseif count < 4 then
        self.uiElemsBinder.hitFXstageList[2]:SetActive(true)
    elseif count < 6 then
        self.uiElemsBinder.hitFXstageList[3]:SetActive(true)
    end
end


function M:SetAimAchieveItemState(index,state,isAnimatorEnd)
    local animatorTime = isAnimatorEnd and 1 or 0
    if state == 0 then
        self.hpIconBinderList[index].animator:Play("iconInto_default",0,animatorTime)
    elseif state == 1 then
        self.hpIconBinderList[index].animator:Play("iconInto_half",0,animatorTime)
    elseif state == 2 then
        self.hpIconBinderList[index].animator:Play("iconInto_full",0,animatorTime)
    end
end

function M:OnClose()
    if self.demonTimer then
        self.demonTimer:Clear()
        self.demonTimer = nil
    end
    if self.angleTimer then
        self.angleTimer:Clear()
        self.angleTimer = nil
    end
    if self.hpTimer then
        self.hpTimer:Clear()
        self.hpTimer = nil
    end
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    if self.speicialTable then
        self.speicialTable:Clear()
        self.speicialTable = nil
    end
    if self.angleMPAddTimer then
        self.angleMPAddTimer:Clear()
        self.angleMPAddTimer = nil
    end

    Event.Brocast(InternalEvt.skin_game_trigger,false,1002107)
    UpdateBeat:Remove(self.OnUpdate, self)
    GameHelper.PlayDefaultBGM()
end

function M:GameOver()

    SoundManager.Play(PrefsKey.kokura_ur_shoot_win, SoundType.UI)
    self.uiElemsBinder.demonGoTrans.gameObject:SetActive(false)
    self.uiElemsBinder.angleGoTrans.gameObject:SetActive(false)
    self.uiElemsBinder.aimIcon.gameObject:SetActive(false)
    self.uiElemsBinder.koFlag:SetActive(true)
    self.uiElemsBinder.starFX:SetActive(false)
    self.isOnMouseDown = false
    self.isFire = false
    self.isAimAtTarget = false
    self.isReloading = false
    self.isGameOver = true
    self.hpTimer:Clear()
    self.angleTimer:Clear()
    self.demonTimer:Clear()
    self.angleMPAddTimer:Clear()
    self:ReadyToWin()
    self.timerTable:Append(function()
        self:OnClickClose()
    end,7,1)
end

--界面销毁
function M:OnDestroy()

end

function M:OnClickClose()
    self:Close()
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
end

return M
