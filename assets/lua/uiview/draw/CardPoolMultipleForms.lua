local CardPoolBase = require "UIView/Draw/CardPoolBase"
local TimerTable = require "Common/TimerTable"
local M = class(CardPoolBase)

function M:Init()
    self.multipleFormsLimit = EnumDefine.MultipleFormsMap[self.config.pool_type] or 2
    self.multipleFormsCount = 1
    self.roleAudioTable = TimerTable.new()
    ---@type ShopModel
    self.shopModel = GameModules.ModelMgr:GetModel(EModelType.Shop)
    self:SetModel()
end

function M:OnInitEvent()
    local elemsBinder = self.elemsBinder
    for i=1,self.multipleFormsLimit do
        local btnGo = elemsBinder["modelSwitchBtn"..i]
        if btnGo then
            UITools.AddSelfClickHandle(self, btnGo, self.OnSwitchBtnClick)
        end
    end
end

function M:SetActive(flag)
    self.super.SetActive(self,flag)
    if flag then
        local awaken_switch_animation = self.config.awaken_switch_animation
        if awaken_switch_animation and awaken_switch_animation ~= "" then
            self.elemsBinder.rootAnim:Play("")
            self.elemsBinder.rootAnim:Play(awaken_switch_animation .. self.multipleFormsCount, 0, 0)
        end
    end
end

function M:OnSwitchBtnClick()
    self.multipleFormsCount = self.multipleFormsCount + 1
    if self.multipleFormsCount > self.multipleFormsLimit then
        self.multipleFormsCount = 1
    end
    self:SetModel()
    local awaken_switch_animation = self.config.awaken_switch_animation
    if awaken_switch_animation and awaken_switch_animation ~= "" then
        self.elemsBinder.rootAnim:Play("")
        self.elemsBinder.rootAnim:Play(awaken_switch_animation .. self.multipleFormsCount, 0, 0)
    end
    self:PlayRoleRadio()
end


function M:PlayRoleRadio()
    if self.roleAudioTable then
        self.roleAudioTable:Clear()
    end
    local skinId,model,audioName,roleId,audioClipDelayTime
    local poolRoleId = tonumber(self.config.roles[1])
    if poolRoleId == EnumDefine.SpecialRole.WeiLe then  --音效播放暂时不在配置
        audioClipDelayTime = 0.8
        roleId = poolRoleId
        if self.multipleFormsCount == 1 then
            skinId = 0
            audioName = 5002
        elseif self.multipleFormsCount == 2 then
            skinId = 1004801
            audioName = 5003
        elseif self.multipleFormsCount == 3 then
            skinId = 1004802
            audioName = 5003
        end
    else
        return
    end

    local isNotPlayRoleVideo = self.shopModel:GetIsNotPlayRoleVideo()
    SoundManager.StopAudioByType(SoundType.RoleAuto)
    if not isNotPlayRoleVideo then
        self.roleAudioTable:Append(function()
            SoundManager.StopAudioByType(SoundType.RoleAuto)
            SoundManager.PlayWithRole(roleId,skinId or 0,model or 0, audioName, SoundType.RoleAuto)
        end,audioClipDelayTime,1)
    else
        self.shopModel:SetIsNotPlayRoleVideo(false)
    end
end

function M:SetModel(isAwaken)
    self.isAwaken = isAwaken
    local elemsBinder = self.elemsBinder
    --[[for i=1,self.multipleFormsLimit do
        local rootGo = elemsBinder["modelRoot"..i]
        if rootGo then
            rootGo:SetActive(self.multipleFormsCount == i)
        end
    end]]
    if elemsBinder.btnTagAwake then
        elemsBinder.btnTagAwake:SetActive(self.multipleFormsCount==2)
    end
    if elemsBinder.btnTagNiwei then
        elemsBinder.btnTagNiwei:SetActive(self.multipleFormsCount==3)
    end
end

function M:AimationDone()
    local rootBinder = self.parent.uiElemsBinder
    if rootBinder and rootBinder.drawAnimRoot then
        rootBinder.drawAnimRoot:Play("")
        rootBinder.drawAnimRoot:Play("DrawPanel_vfx_Anima")
    end
end

return M