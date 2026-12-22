--[[
--  File Name: FishDialogComponent:lua
--  Description:  鱼对话框
--  Revisions:
--  ---------------------------------------
--    Date      Author    Description
--  ---------------------------------------
--  2020-10-27  lgb    Initial version
--
--
--]]
local PrefabLoader = require "Modules/Resource/PrefabLoader"
local Time = Time
local fishbubble_config = Configuration.fishbubble
local FishDialogComponent = class()
local dialogIntervalMin -- 最小间隔时间
local dialogIntervalMax -- 最大间隔时间
local dialogDuration -- 持续时间
local check_show_dialog_interval = 0.1

function FishDialogComponent:Init(owner)
    dialogIntervalMin = Configuration.param.FishBubbleMin.value
    dialogIntervalMax = Configuration.param.FishBubbleMax.value
    dialogDuration = Configuration.param.FishBubbleLast.value

    self.fishCtrlCache = GameModules.CtrlMgr:GetCtrl(ECtrlType.Fish)
    local tmpRootNodeCmpt = owner:GetComponent(EFishingGameCmptType.RootNode)
    self.dialogParentTrans = tmpRootNodeCmpt:GetCombatTop2DRootTrans()
    self.prefabLoader = PrefabLoader.new()

    self.isShowing = false
    self.battleCtrl = GameModules.CtrlMgr:GetCtrl(ECtrlType.Battle)
end

function FishDialogComponent:OnInitEvent()
end

function FishDialogComponent:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function FishDialogComponent:Release()
    self.fishCtrlCache = nil
    self.prefabLoader:UnLoadAll()
    self.prefabLoader = nil
    self.dialogUIBinder = nil
end

function FishDialogComponent:LateUpdate()
    local tmpCurrTime = Time.realtimeSinceStartup

    if self.isShowing then
        -- 持续时间到了或是鱼死了都隐藏对话框
        if tmpCurrTime - self.showTime > dialogDuration or
            not self.fishCtrlCache:IsFishExist(self.fishTagID) then
            self:HideDialog()
        else
            self:UpdatePos()
        end
    else
        -- 大于配置的对话框间隔才检测
        if not self.lastShowDialogTime or tmpCurrTime - self.lastShowDialogTime > self.waitTime then
            -- 因为要轮询所有鱼 0.1s才检测一次
            if not self.lastCheckTime or tmpCurrTime - self.lastCheckTime > check_show_dialog_interval then
                self:CheckFishAndShowDialog()
                self.lastCheckTime = tmpCurrTime
            end
        end
    end
end

function FishDialogComponent:HideDialog()
    self.isShowing = false
    self.dialogUIBinder.rootTrans.gameObject:SetActive(false)
    self.lastShowDialogTime = Time.realtimeSinceStartup
    self.waitTime = math.random(dialogIntervalMin, dialogIntervalMax)
end

function FishDialogComponent:CheckFishAndShowDialog()
    local tmpTargetFish
    local tmpMaxPriority = -1

    self.fishCtrlCache:LoopFishes(function(fishBehaviour)
        local tmpFishID = fishBehaviour:GetFishID()
        local tmpFishBubbleCfg = fishbubble_config[tmpFishID]

        if not tmpFishBubbleCfg then
            return
        end

        if tmpFishBubbleCfg.Priority <= tmpMaxPriority then
            return
        end

        tmpMaxPriority = tmpFishBubbleCfg.Priority
        tmpTargetFish = fishBehaviour
    end)

    if not tmpTargetFish then
        return
    end

    local tmpFishDialogPrefab = self.prefabLoader:Load(EResType.Room, "fish_dialog")

    if not tmpFishDialogPrefab then
        return
    end

    if not self.dialogUIBinder then
        local tmpFishDialogGo = newObject(tmpFishDialogPrefab, self.dialogParentTrans)
        self.dialogUIBinder = CommonHelper.GetUIElemBinder(tmpFishDialogGo)
    end
    
    local tmpFishID = tmpTargetFish:GetFishID()
    local tmpFishBubbleCfg = fishbubble_config[tmpFishID]
    local tmpContentIdx = math.random(1, #tmpFishBubbleCfg.Des)
    local tmpPlayerName = GameModules.ModelMgr:GetModel(EModelType.Player):GetNickName()
    self.dialogUIBinder.contentText.text = string.format(tmpFishBubbleCfg.Des[tmpContentIdx], tmpPlayerName)
    self.showTime = Time.realtimeSinceStartup
    self.fishTagID = tmpTargetFish:GetFishTagID()
    self.dialogUIBinder.rootTrans.gameObject:SetActive(true)
    self.dialogUIBinder.offsetTrans.localPosition = Vector3(tmpFishBubbleCfg.X, tmpFishBubbleCfg.Y, 0)
    self.isShowing = true
    self:UpdatePos()
end

function FishDialogComponent:UpdatePos()
    if not self.isShowing then
        return
    end

    if not self.dialogUIBinder.rootTrans then
        return
    end

    local tmpFishBehaviour = self.fishCtrlCache:GetFishBehaviour(self.fishTagID)

    if not tmpFishBehaviour then
        return
    end

    local tmpPos = self.battleCtrl:Pos3DTo2D(tmpFishBehaviour:GetRealPosition())
    self.dialogUIBinder.rootTrans.position = tmpPos
    -- local tmpPos = Pos3DTo2D(tmpFishBehaviour:GetPosition())
    -- self.dialogUIBinder.rootTrans.position = tmpPos
end

return FishDialogComponent