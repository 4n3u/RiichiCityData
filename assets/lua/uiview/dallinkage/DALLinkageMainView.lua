--[[
    %@des
]]
local TimerTable = require "Common/TimerTable"
--local SimpleListView = require "UIView.Common.SimpleListView"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local UIViewBase = require "Modules/UIView/UIViewBase"
local RuntimePlatform = UnityEngine.RuntimePlatform
local Application = UnityEngine.Application
local UIConfig = {
    offsetScale = 0.2,       -- 偏移比例（UI偏移量 = 鼠标偏移量 × 该值，越小UI移动越平缓）
    moveSmoothSpeed = 5,     -- 平滑移动速度（越大跟随越灵敏）
    maxOffsetLeftX = 35,        -- X轴(左)最大偏移幅度（像素），超出则限制
    maxOffsetRightX = 65,        -- X轴(右)最大偏移幅度（像素），超出则限制
    maxOffsetUpY = 15,        -- Y轴(上)最大偏移幅度（像素），超出则限制
    maxOffsetDownY = 15,        -- Y轴(下)最大偏移幅度（像素），超出则限制
    maxOffsetLeftRoleX = 15,        -- X轴(左)最大偏移幅度（像素），超出则限制
    maxOffsetRightRoleX = 20,        -- X轴(右)最大偏移幅度（像素），超出则限制
    maxOffsetUpRoleY = 10,        -- Y轴(上)最大偏移幅度（像素），超出则限制
    maxOffsetDownRoleY = 10,        -- Y轴(下)最大偏移幅度（像素），超出则限制
    minDiff = 0.1,
}

local UIAndroidConfig = {
    speed = 2,
    max_move_left_x = 15,
    max_move_right_x = 15,
    max_move_up_x = 65,
    max_move_down_x = 35,
    max_move_role_left_x = 10,
    max_move_role_right_x = 10,
    max_move_role_up_x = 20,
    max_move_role_down_x = 15,
    minDiff = 0.1,
}

-- ======================================
-- 全局变量（初始化时赋值）
-- ======================================
local Time = Time
local Input = csharp.Input
local cache_vec2 = Vector2.New(0, 0)
local cache_vec3 = Vector2.New(0, 0, 0)
local M = class(UIViewBase)

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class DALLinkageMainViewBinder
---@field closeBtn UnityEngine.GameObject
---@field tipBtn UnityEngine.GameObject
---@field ruleBtn UnityEngine.GameObject
---@field taskBtn UnityEngine.GameObject
---@field boxBtn UnityEngine.GameObject
---@field gameBtn UnityEngine.GameObject
---@field tips UnityEngine.GameObject
---@field currencyBtn UnityEngine.GameObject
---@field msgBg UnityEngine.GameObject
---@field taskBtnRed UnityEngine.GameObject
---@field boxBtnRed UnityEngine.GameObject
---@field gameBtnRed UnityEngine.GameObject
---@field msgContent UnityEngine.UI.Text
---@field tipsText UnityEngine.UI.Text
---@field currencyNum UnityEngine.UI.Text
---@field activityTimeText UnityEngine.UI.Text
---@field logoImg UnityEngine.UI.Image
---@field disscountBtnImg UnityEngine.UI.Image
---@field shopBtnImg UnityEngine.UI.Image
---@field taskBtnImg UnityEngine.UI.Image
---@field flag UnityEngine.UI.Image
function M:OnBindVariable()
    ---@type DALLinkageMainViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.isPcPlatform = Application.platform == RuntimePlatform.WindowsPlayer or Application.isEditor or Application.platform == RuntimePlatform.OSXPlayer or Application.platform == RuntimePlatform.LinuxPlayer
    ---@type UIResLoaderComponent
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type DALLycorisModel
    self.DALLycorisModel = GameModules.ModelMgr:GetModel(EModelType.DALLycorisModel)
    ---@type ActivityModel
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    ---@type BagpackModel
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    self.UICmera = GameModules.UIMgr:GetCamera()

    if Channel.current.ostype == const.os_type.android or Channel.current.ostype == const.os_type.ios then
        self.spine_bg_pos = Vector3.New(0, 0, 0)
        self.spine_bg_pos_role = Vector3.New(0, 0, 0)
        FixedUpdateBeat:Add(self.OnAcceleration, self)
       --[[ self.acceleration = {}
        self.acceleration.x = -1
        self.acceleration.y = -1
        UpdateBeat:Add(self.OnAcceleration, self)]]
    elseif self.isPcPlatform then
        UpdateBeat:Add(self.OnMouseMove, self)
    end

    self.uiOriginalLocalPos = Vector2.New(self.uiElemsBinder.moveLayout.anchoredPosition.x,self.uiElemsBinder.moveLayout.anchoredPosition.y)
    -- 3. 初始化目标位置为原始位置
    self.targetLocalPos = Vector2.New(self.uiElemsBinder.moveLayout.anchoredPosition.x,self.uiElemsBinder.moveLayout.anchoredPosition.y)
end

function M:OnShow()
    self.timerTable = TimerTable.new()
    self.DALLycorisModel:dalActivityInfo()
    self:RefreshCurrency()
    self.DALLycorisModel:PlayActBgMusic()
end

function M:OnRefresh()
    self.DALLycorisModel:PlayActBgMusic()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.ruleBtn, self.OnClickRuleBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.tipBtn, self.OnClickTipBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.currencyBtn, self.OnClickCurrencyBtn)

    UITools.AddSelfClickHandle(self, uiElemsBinder.gameBtn, self.OnClickGameBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.shopBtn, self.OnClickShopBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.taskBtn, self.OnClickTaskBtn)

    Event.AddSelfListener(self, InternalEvt.dalActivityRefershRed, self.RefershRed)
    Event.AddSelfListener(self, NetEvt.dalActivityInfo, self.OnMainInfo)
    Event.AddSelfListener(self, NetEvt.cmd_refresh_currency, self.RefreshCurrency)
end

function M:RefershRed()
    self.timerTable:Append(function()
        self.DALLycorisModel:dalActivityInfo()
    end,1,1)
end

function M:OnClickShopBtn()
    CommonHelper.GameFlowLog("activity_dal_home_btn_shop_click")
    UIHelper.ShowView(UIViewDef.DALLinkageShop)
end

function M:OnClickTaskBtn()
    CommonHelper.GameFlowLog("activity_dal_home_btn_task_click")
    UIHelper.ShowView(UIViewDef.DALLinkageTask)
end

function M:OnClickGameBtn()
    CommonHelper.GameFlowLog("activity_dal_home_btn_game_click")
    UIHelper.ShowView(UIViewDef.MuseDashMain)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:RefreshCurrency()
    local currNum=self.bagpackModel:GetItemNum(EnumDefine.ItemID.DALLycorisCoin)
    self.uiElemsBinder.currencyNum.text=FormatUtil.FormatAmout7(currNum)
end

function M:OnMainInfo()
    self.mainInfo = self.DALLycorisModel:GetMainInfo()
    --[[if self.mainInfo.isFirstView then
        self.mainInfo.isFirstView = false
        local storyListDatas = self.mainInfo.levelList
        local data = storyListDatas[1]
        local storyName = self.DALLycorisModel:GetStroyNameById(data.id)
        if storyName then
            CommonHelper.PlayStoryByFileName(storyName,function()
                --4.重新打开界面
                --self.uiElemsBinder.animator:Play("打开动效", 0, 0)
            end,true)
        end
    end]]

    self:RefreshRed()
end

function M:RefreshRed()
    self.mainInfo = self.DALLycorisModel:GetMainInfo()
    self.uiElemsBinder.gameBtnRed:SetActive(self.mainInfo.redPointGame)
    self.uiElemsBinder.shopBtnRed:SetActive(self.mainInfo.redPointExchange)
    self.uiElemsBinder.taskBtnRed:SetActive(self.mainInfo.redPointTask)
end


function M:OnClickCurrencyBtn(go)
    CommonHelper.GameFlowLog("activity_dal_home_btn_token_info_click")
    local pos = go.transform.position
    pos.y = pos.y - 0.05
    UIHelper.ShowView(UIViewDef.RTDirectTips, i18NStr["item_des_"..EnumDefine.ItemID.DALLycorisCoin], pos)
end


function M:OnClickTipBtn()
    UIHelper.ShowView(UIViewDef.DALLinkageGuide)
end

function M:OnClickRuleBtn()
    UIHelper.ShowView(UIViewDef.DALLinkageRule)
end

function M:OnClickClose()
    CommonHelper.GameFlowLog("activity_dal_home_btn_back_click")
    self:Close()
end

function M:OnClose()
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    self.uiOriginalLocalPos = nil
    self.targetLocalPos = nil
    if Channel.current.ostype == const.os_type.android or Channel.current.ostype == const.os_type.ios then
        FixedUpdateBeat:Remove(self.OnAcceleration, self)
    else
        UpdateBeat:Remove(self.OnMouseMove, self)
    end
   --UpdateBeat:Remove(self.OnAcceleration, self)
    GameHelper.PlayDefaultBGM()
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
    self.uiElemsBinder.activityTimeText.text = DateUtil.TransLocalTimeByStr(i18NStr.act_dal_time)
end

function M:OnAcceleration()
    --移动平台下动力感应
    local acceleration = csharp.Input.acceleration
   --[[ self.acceleration.x = self.acceleration.x + 0.005
    self.acceleration.y = self.acceleration.y + 0.005
    if self.acceleration.x >= 1 then
        self.acceleration.x = -1
    end
    if self.acceleration.y >= 1 then
        self.acceleration.y = -1
    end
    local acceleration = self.acceleration]]
    self:MoveUIAndroid(1,acceleration)
    self:MoveUIAndroid(2,acceleration)
end

function M:MoveUIAndroid(type,acceleration)
    local moveLayout,maxLeft,maxRight,maxUp,maxDown,spine_bg_pos
    if type == 1 then
        moveLayout = self.uiElemsBinder.moveLayout
        maxLeft = UIAndroidConfig.max_move_left_x
        maxRight = UIAndroidConfig.max_move_right_x
        maxUp = UIAndroidConfig.max_move_up_x
        maxDown = UIAndroidConfig.max_move_down_x
        spine_bg_pos = self.spine_bg_pos
    elseif type == 2 then
        moveLayout = self.uiElemsBinder.roleMoveLayout
        maxLeft = UIAndroidConfig.max_move_role_left_x
        maxRight = UIAndroidConfig.max_move_role_right_x
        maxUp = UIAndroidConfig.max_move_role_up_x
        maxDown = UIAndroidConfig.max_move_role_down_x
        spine_bg_pos = self.spine_bg_pos_role
    end
    spine_bg_pos.x = spine_bg_pos.x + acceleration.x * UIAndroidConfig.speed
    spine_bg_pos.y = spine_bg_pos.y + acceleration.y * UIAndroidConfig.speed
    if spine_bg_pos.x > maxUp then
        spine_bg_pos.x = maxUp
    elseif spine_bg_pos.x < -maxDown then
        spine_bg_pos.x = -maxDown
    end
    if spine_bg_pos.y > maxRight then
        spine_bg_pos.y = maxRight
    elseif spine_bg_pos.y < -maxLeft then
        spine_bg_pos.y = -maxLeft
    end
    moveLayout.localPosition = spine_bg_pos
end


function M:OnMouseMove()
    if self.targetLocalPos == nil or self.uiOriginalLocalPos == nil then
        return
    end
    -- -------------------------- 步骤1：计算屏幕中心点（像素坐标） --------------------------
    local screenWidth = UnityEngine.Screen.width
    local screenHeight = UnityEngine.Screen.height
    local screenCenter = cache_vec2:Set(screenWidth / 2, screenHeight / 2)

    -- -------------------------- 步骤2：获取鼠标位置并计算相对中心的偏移 --------------------------
    -- 获取鼠标当前位置（Unity屏幕坐标：左下角原点，Y轴向上）
    local mousePos = Input.mousePosition
    local curMousePos = self.UICmera:ScreenToWorldPoint(cache_vec3:Set(mousePos.x, mousePos.y, 0)) --mousePos
    local mouseSreenPos = self.uiElemsBinder.needMoveUI.transform:InverseTransformPoint(curMousePos)
    --local b, mouseSreenPos = FunctionUtil.ScreenPointToLocalPointInRectangle(self.uiElemsBinder.needMoveUI.transform,curMousePos)
    --print( "原始 mouseSreenPos.x:"..mouseSreenPos.x .."       mouseSreenPos.y:"..mouseSreenPos.y)
    mouseSreenPos.x = mouseSreenPos.x + screenWidth / 2
    mouseSreenPos.y = mouseSreenPos.y + screenHeight / 2
    -- 计算鼠标相对屏幕中心的原始偏移量（X：右正左负；Y：上正下负）
    local mouseOffsetX = screenCenter.x - mouseSreenPos.x
    local mouseOffsetY = screenCenter.y -mouseSreenPos.y
    -- -------------------------- 步骤3：按比例缩放偏移量 + 限制最大幅度 --------------------------
    -- 按比例缩放（核心：控制UI移动幅度）
    local uiOffsetX = mouseOffsetX * UIConfig.offsetScale
    local uiOffsetY = mouseOffsetY * UIConfig.offsetScale
    --print( "变化 uiOffsetX:"..uiOffsetX .."     uiOffsetY:"..uiOffsetY)
    --角色与UI移动要不一样的效果
    self:MoveUI(1,uiOffsetX,uiOffsetY)
    self:MoveUI(2,uiOffsetX,uiOffsetY)
end

function M:MoveUI(type,uiOffsetX,uiOffsetY)
    local moveLayout = type == 1 and self.uiElemsBinder.moveLayout or self.uiElemsBinder.roleMoveLayout
    -- 限制最大偏移幅度（避免UI移出屏幕）
    if type == 1 then
        uiOffsetX = Mathf.Clamp(uiOffsetX, -UIConfig.maxOffsetLeftX, UIConfig.maxOffsetRightX)
        uiOffsetY = Mathf.Clamp(uiOffsetY, -UIConfig.maxOffsetUpY, UIConfig.maxOffsetDownY)
    elseif type == 2 then
        uiOffsetX = Mathf.Clamp(uiOffsetX, -UIConfig.maxOffsetLeftRoleX, UIConfig.maxOffsetRightRoleX)
        uiOffsetY = Mathf.Clamp(uiOffsetY, -UIConfig.maxOffsetUpRoleY, UIConfig.maxOffsetDownRoleY)
    end

    -- -------------------------- 步骤4：计算UI的目标本地位置 --------------------------
    -- 目标位置 = 原始位置 + 缩放后的偏移量
    self.targetLocalPos.x = self.uiOriginalLocalPos.x + uiOffsetX
    self.targetLocalPos.y = self.uiOriginalLocalPos.y + uiOffsetY

    -- -------------------------- 步骤5：平滑插值到目标位置（速度控制） --------------------------
    -- 用Lerp实现平滑移动：当前位置 = 插值(当前位置, 目标位置, 速度×帧时间)
    --平滑插值（弱化回弹）
    local currentPos = moveLayout.anchoredPosition
    local smoothDeltaTime = Time.smoothDeltaTime  -- 平滑帧时间
    local t = UIConfig.moveSmoothSpeed * smoothDeltaTime

    local smoothX, smoothY
    -- 差值过小时直接到位
    if math.abs(self.targetLocalPos.x - currentPos.x) < UIConfig.minDiff then
        smoothX = self.targetLocalPos.x
    else
        smoothX = Mathf.Lerp(currentPos.x, self.targetLocalPos.x, t)
    end
    if math.abs(self.targetLocalPos.y - currentPos.y) < UIConfig.minDiff then
        smoothY = self.targetLocalPos.y
    else
        smoothY = Mathf.Lerp(currentPos.y, self.targetLocalPos.y, t)
    end
    -- -------------------------- 步骤6：更新UI位置--------------------------
    --self.uiElemsBinder.moveLayout.anchoredPosition = self.targetLocalPos
    moveLayout.anchoredPosition = cache_vec2:Set(smoothX, smoothY)
end


return M
