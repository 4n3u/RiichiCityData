--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/10/27 16:39:07
    Comment: 显示立绘
]]
local TimerTable = require "Common/TimerTable"
-- local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)
local Ease = csharp.Ease
local cache_vec3 = Vector3.New(0, 0, 0)
local MAXY = 2048
local RUN_TIME = 0.4
local csharp = csharp
local Application = csharp.Application
local RuntimePlatform = csharp.RuntimePlatform
local isPcPlatform = Application.platform == RuntimePlatform.WindowsPlayer or Application.isEditor or Application.platform == RuntimePlatform.OSXPlayer or Application.platform == RuntimePlatform.LinuxPlayer
local limit_offset = 0.0001
function M:ctor()


end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    self.xyRadio = 0 --宽高比
    self.maxScaleY = 1 --最大的高度比
    self.scaleOffset = 1 -- 每次的缩放比
    self.originScale = Vector3.New(1,1,1)
    self.curScale = Vector3.New(1,1,1)


end

function M:OnShow(role_id, skin_id,model)
    self.timerTable = TimerTable.new()
    local uiElemsBinder = self.uiElemsBinder
    local role_cfg = Configuration.role_config[role_id]
    if role_cfg == nil then
        logError("role_cfg is nil role_id %s", role_id)
        return
    end
    
    UIHelper.LoadRoleImg(role_id, skin_id,model, self.uiResLoaderCmptCache, uiElemsBinder.roleImg, EnumDefine.ShowRolePanel.ShowRole)
    --uiElemsBinder.roleImg.sprite = 
    --uiElemsBinder.roleImg:SetNativeSize()
    if role_cfg.id == 10011 and LocalizationUtil.GetLanguage() == LanguageType.ChineseTraditional then
        uiElemsBinder.roleName2.gameObject:SetActive(true)
        uiElemsBinder.roleName.gameObject:SetActive(false)
        uiElemsBinder.roleName2.text = i18NStr["role_name_" .. role_cfg.id]
    else
        uiElemsBinder.roleName.gameObject:SetActive(true)
        uiElemsBinder.roleName2.gameObject:SetActive(false)
        uiElemsBinder.roleName.text = i18NStr["role_name_" .. role_cfg.id]

    end
    uiElemsBinder.cVName.text = string.format("CV:%s", i18NStr["role_cv_name_" .. role_cfg.id])
    self:InitScaleInfo()
    
    if isPcPlatform then
        self:ListenPcInput()
    end

    if not DeviceManager.IsSupperSavePhone() then
        uiElemsBinder.screenshotBtn:SetActive(false)
    end


    

    
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfButtonClick(self, uiElemsBinder.magnifyBtn, self.OnClickMagnify)
    UITools.AddSelfButtonClick(self, uiElemsBinder.shrinkBtn, self.OnClickShrink)
    UITools.AddSelfClickHandle(self,uiElemsBinder.screenshotBtn,self.OnClickScreenShot)
    UITools.AddDrags(uiElemsBinder.roleImg.gameObject, nil, nil)
end

--放大
function M:OnClickMagnify()

    local s = self.scaleOffset
    if self.curScale.y + s > self.maxScaleY then
        return
    end
    self.curScale = self.curScale + Vector3.New(s,s,s)
    self.uiElemsBinder.roleImg.transform:DOScale(self.curScale,RUN_TIME):SetEase(Ease.InOutSine)
    self:UpdateBtnState()
end

--缩小
function M:OnClickShrink()
    local s = self.scaleOffset
    if (self.curScale.y - s + limit_offset) < self.originScale.y + limit_offset then
        return 
    end
    self.curScale = self.curScale - Vector3.New(s,s,s)
    self.uiElemsBinder.roleImg.transform:DOScale(self.curScale,RUN_TIME):SetEase(Ease.InOutSine)
    self:UpdateBtnState()
end

--截图
function M:OnClickScreenShot()

    CommonHelper.CaptureScreenshot()
end

--取消订阅时间
function M:OnUnInitEvent()
    --Event.RemoveSelfListener(self)
end

--监听鼠标输入
function M:ListenPcInput()

    if self.inputTimer ~= nil then
        self.inputTimer:Stop()
        self.inputTimer = nil
    end
    local boundary = 0.2
    self.inputTimer = self.timerTable:Append(function()
        local offset = csharp.Input.GetAxis("Mouse ScrollWheel")
            if offset > boundary then
                self:OnClickMagnify()
            elseif offset < - boundary then
                self:OnClickShrink()
            end
    end,0,-1)
end

function M:InitScaleInfo()

    local uiElemBinder = self.uiElemsBinder
    local size = uiElemBinder.roleImg.rectTransform.sizeDelta
    self.originScale = uiElemBinder.roleImg.transform.localScale
    self.xyRadio = size.x / size.y --宽高比
    self.maxScaleY = self:GetNumDot3(MAXY / size.y) 
    self.scaleOffset = self:GetNumDot3((self.maxScaleY - self.originScale.y)  / 3) 
end


--获取小数点后两位
function M:GetNumDot3(num)

    local n = 3
    if type(num) ~= "number" then
        return num    
    end
    n = n or 2
    if num < 0 then
        return -(math.abs(num) - math.abs(num) % 0.1 ^ n)
    else
        return num - num % 0.1 ^ n
    end
end

function M:UpdateBtnState()

    local gray = EnumDefine.ButtonState.Gray
    local normal = EnumDefine.ButtonState.Normal

    if self.curScale.y + self.scaleOffset > self.maxScaleY then
        self.uiElemsBinder.magnifyBtn:SetState(gray)
        self.uiElemsBinder.shrinkBtn:SetState(normal)
    else
        self.uiElemsBinder.magnifyBtn:SetState(normal)
    end

    if ((self.curScale.y - self.scaleOffset) + limit_offset) < (self.originScale.y + limit_offset)  then
        self.uiElemsBinder.magnifyBtn:SetState(normal)
        self.uiElemsBinder.shrinkBtn:SetState(gray)
    else
        self.uiElemsBinder.shrinkBtn:SetState(normal)
    end
end


function M:OnClose()

end

--界面销毁
function M:OnDestroy()

    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
end

function M:OnClickClose()
    self:Close()
end

return M
