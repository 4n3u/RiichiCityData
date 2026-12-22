--[[
    Copyright(c) HappyWoods
    Creator     : unknown
    Date        : 2023/5/31 15:38:03
    Comment: 
]]
local TimerTable = require "Common/TimerTable"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.startDragPos = nil;
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
end

function M:OnShow(isPlayAnimation, role_info,index)
    --若有误传，默认不播放动画
    if isPlayAnimation == nil then
        isPlayAnimation = false
    end
    self.textMaskRectHeight = -160--150
    self.uiElemsBinder.textEffect:SetActive(isPlayAnimation and true or false)
    ---@type PlayerModel
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    self.timerTable = TimerTable.new()
    self.textAnimatorTable = TimerTable.new()
    self.textTimerTable = TimerTable.new()
    self.role_info = role_info
    self.isShowRecording = false
    self.isLetterShowing = false
    self.index = index
    --首先判断这个角色有没有查看过动画，如果没有先播放动画
    --如果没有播放过动画，则直接打开
    if isPlayAnimation then
        self:ShowRecordAnimationView()
    else
        self:ShowRecordTextView()
    end

    local role_cfg = Configuration.role_config[role_info.roleID]
    if EnumDefine.RoleCampDesc[role_cfg.camp] ~= nil then
        self.uiElemsBinder.campDesc1.text = role_info.roleID.."0"..role_cfg.camp..EnumDefine.RoleCampDesc[role_cfg.camp]
        self.uiElemsBinder.campDesc2.text = role_info.roleID.."0"..role_cfg.camp..EnumDefine.RoleCampDesc[role_cfg.camp]
    end
end

function M:ShowRecordTextView()
    self.uiElemsBinder.firstRecordShow:SetActive(false)
    self.uiElemsBinder.recordTextShow:SetActive(true)
    self.isLetterShowing = false
    self.isShowRecording = true
    self.uiElemsBinder.headImg.sprite = UIHelper.LoadBigHead(self.role_info.roleID, 0,0, self.uiResLoaderCmptCache)
    self.uiElemsBinder.roleNameText.text = i18NStr["role_name_" .. self.role_info.roleID].."#"..self.index
    local strs
    if LocalizationUtil.GetLanguage() == LanguageType.English then
        strs = self:GetRoleRecordText(self.role_info.roleID)
    else
        strs = string.gsub(self:GetRoleRecordText(self.role_info.roleID)," ", "\u{00A0}")
    end
    self.uiElemsBinder.roleRecordText.text = strs
    self.uiElemsBinder.closeText.text = i18NStr.CHARACTER_ARCHIVE_CLOSE
    self.textAnimatorTable:Append(function()
        if self.textMaskRectHeight >= 800 then
            self.textAnimatorTable:Clear()
            return
        end
        self.textMaskRectHeight = self.textMaskRectHeight + 20
        self.uiElemsBinder.textMaskRect.sizeDelta = Vector2(self.uiElemsBinder.textMaskRect.rect.width,self.textMaskRectHeight)
    end,0.04,-1)
end

function M:ShowRecordAnimationView()
    self.playerModel:ClickNurturanceRed(EnumDefine.NurturanceRedStatus.Record,self.role_info.roleID * 100 + self.index)
    self.uiElemsBinder.firstRecordShow:SetActive(true)
    self.uiElemsBinder.recordTextShow:SetActive(false)
    --第一步进行假的加载
    self.uiElemsBinder.firstStepShow:SetActive(true)
    self.uiElemsBinder.secondStepShow:SetActive(false)
    --播放加载动效
    --显示第一步的等待图标
    self:SetRoleWaitInfo(self.role_info.roleID)
    --3s后展示第二步
    self.timerTable:Append(function()
        self.textTimerTable:Clear()
        self.isLetterShowing = true
        self.uiElemsBinder.firstStepShow:SetActive(false)
        self.uiElemsBinder.secondStepShow:SetActive(true)
        self.uiElemsBinder.secondStepHeadImg.sprite = UIHelper.LoadBigHead(self.role_info.roleID, 0,0, self.uiResLoaderCmptCache)
        self.uiElemsBinder.secondStepRoleNameText.text = i18NStr["role_name_" .. self.role_info.roleID].."#"..self.index
        --可能播放什么动画
        --TODO
    end,2,1)
end

function M:GetRoleRecordText(roleID)
    return i18NStr["role_archive_" .. roleID.."_"..self.index]
end

function M:GetWaitRecordText(campId)
    return i18NStr["CHARACTER_ARCHIVE_LOADING_TEXT" .. campId]
end

function M:SetRoleWaitInfo(roleID)
    local role_cfg = Configuration.role_config[roleID]
    if role_cfg == nil then
        logError("role_cfg is nil role_id %s", roleID)
        return
    end
    self.uiElemsBinder.waitImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("RoleNewInfo", "logo_solid_"..role_cfg.camp)
    --i18NStr["recordXXXXX_" .. role_cfg.camp]
    self.showPointNum = 3
    self.uiElemsBinder.waitText.text = self:GetWaitRecordText(role_cfg.camp).."..."
    self.textTimerTable:Append(function()
        self.showPointNum = self.showPointNum + 1
        if self.showPointNum > 3 then
            self.showPointNum = 1
        end
        local pointStr = ""
        for i=1,self.showPointNum do
            pointStr = pointStr .. "."
        end
        self.uiElemsBinder.waitText.text = self:GetWaitRecordText(role_cfg.camp)..pointStr
    end,0.5,-1)
end

--订阅事件
function M:OnInitEvent()
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfOnDrag(self, self.uiElemsBinder.envelope, self.OnDrag,self.OnBeginDrag,self.OnEndDrag)
end

function M:OnClickClose()
    if not self.isShowRecording then
        return
    end
    self.uiElemsBinder.recordTextShowAnimator:Play("RecordTextShow_Close")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnBeginDrag(eventData)
    if self.isLetterShowing then
        local b, localPos = FunctionUtil.ScreenPointToLocalPointInRectangle(self.uiElemsBinder.envelope.transform, eventData.position)
        self.startDragPos = localPos
    end
end

function M:OnDrag(eventData)
    local b, localPos = FunctionUtil.ScreenPointToLocalPointInRectangle(self.uiElemsBinder.envelope.transform, eventData.position)
    if self.startDragPos ~= nil then
        if localPos.y - self.startDragPos.y > 20 then--打开信封
            self.startDragPos = nil
            self.isLetterShowing = false
            self.timerTable:Append(function()
                SoundManager.Play("role_charging_openrecord", SoundType.UIBg)
                self:ShowRecordTextView()
            end,0.5,1)
        end
    end
end

function M:OnEndDrag(eventData)
    local b, localPos = FunctionUtil.ScreenPointToLocalPointInRectangle(self.uiElemsBinder.envelope.transform, eventData.position)
    self.startDragPos = nil
end


--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    if self.textTimerTable ~= nil then
        self.textTimerTable:Clear()
        self.textTimerTable = nil
    end
    if self.textAnimatorTable ~= nil then
        self.textAnimatorTable:Clear()
        self.textAnimatorTable = nil
    end
end

--界面销毁
function M:OnDestroy()
end

return M
