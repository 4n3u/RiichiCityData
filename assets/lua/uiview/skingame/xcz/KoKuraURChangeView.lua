--[[
    Copyright(c) HappyWoods
    Creator     : dylan
    Date        : 2024/11/13 14:47:37
    Comment     : 小仓奏UR皮肤游戏
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.origin_local_pos = nil
    self.origin_local_scale = nil
    self.go = nil

    self.tieBtnBinder = CommonHelper.GetUIElemBinder(self.uiElemsBinder.tieShowBtn)
    self.collarBtnBinder = CommonHelper.GetUIElemBinder(self.uiElemsBinder.collarShowBtn)
    self.shoeBtnBinder = CommonHelper.GetUIElemBinder(self.uiElemsBinder.shoeShowBtn)
    self.standby1BtnBinder = CommonHelper.GetUIElemBinder(self.uiElemsBinder.standbyBtn1)
    self.standby2BtnBinder = CommonHelper.GetUIElemBinder(self.uiElemsBinder.standbyBtn2)
    self.standby3BtnBinder = CommonHelper.GetUIElemBinder(self.uiElemsBinder.standbyBtn3)
end

function M:OnShow(roleGo)
    local go = roleGo
    self.go = go
    if self.go then
        self.spineBinder = CommonHelper.GetUIElemBinder(self.go)
    end
    self.origin_local_pos = go.transform.localPosition
    self.origin_local_scale = go.transform.localScale
    go.transform.localPosition = Vector3.New(-705.6,-496.3,0)
    go.transform.localScale = Vector3.New(0.33,0.33,1)


    self:RefershBtns()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)

    UITools.AddSelfClickHandle(self, uiElemsBinder.tieShowBtn, self.OnClickParts, 1)
    UITools.AddSelfClickHandle(self, uiElemsBinder.collarShowBtn, self.OnClickParts, 2)
    UITools.AddSelfClickHandle(self, uiElemsBinder.shoeShowBtn, self.OnClickParts, 3)
    UITools.AddSelfClickHandle(self, uiElemsBinder.standbyBtn1, self.OnClickStandby, 1)
    UITools.AddSelfClickHandle(self, uiElemsBinder.standbyBtn2, self.OnClickStandby, 2)
    UITools.AddSelfClickHandle(self, uiElemsBinder.standbyBtn3, self.OnClickStandby, 3)

    UITools.AddSelfSliderListener(self, uiElemsBinder.siwaSlider.gameObject, self.OnSliderChange)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end


function M:OnSliderChange(go, value)
    --设置待机状态
    csharp.PlayerPrefs.SetString(PrefsKey.siwaSlider, tostring(value))
    local animation_name = "siwa"
    self.spineBinder.skeleton.AnimationState:SetAnimation(1,animation_name,true)
    local track = self.spineBinder.skeleton.AnimationState:SetAnimation(1,animation_name, false)
    local total_time = FunctionUtil.GetSpineAnimationDuration2(self.spineBinder.skeleton.AnimationState,animation_name)
    track.TimeScale = 0
    track.AnimationStart = total_time * value
end


function M:RefershBtns()
    local siwaSliderValue = tonumber(csharp.PlayerPrefs.GetString(PrefsKey.siwaSlider, "1"))
    self.uiElemsBinder.siwaSlider.value = siwaSliderValue
    self:RefershClothesBtns()
    self:RefershStandbyBtns()
end

function M:RefershClothesBtns()
    local tieShowValue = csharp.PlayerPrefs.GetInt(PrefsKey.tieShow, 1)
    local collarShowValue = csharp.PlayerPrefs.GetInt(PrefsKey.collarShow, 1)
    local shoeShowValue = csharp.PlayerPrefs.GetInt(PrefsKey.shoeShow, 1)
    self.tieBtnBinder.selectBg.gameObject:SetActive(tieShowValue == 1)
    self.collarBtnBinder.selectBg.gameObject:SetActive(collarShowValue == 1)
    self.shoeBtnBinder.selectBg.gameObject:SetActive(shoeShowValue == 1)
end

function M:RefershStandbyBtns()
    local biaoqingValue = csharp.PlayerPrefs.GetInt(PrefsKey.biaoqing, 1)
    self.standby1BtnBinder.selectBg.gameObject:SetActive(biaoqingValue == 1)
    self.standby2BtnBinder.selectBg.gameObject:SetActive(biaoqingValue == 2)
    self.standby3BtnBinder.selectBg.gameObject:SetActive(biaoqingValue == 3)
end

function M:OnClickParts(go,index)
    local partName = ""
    local EnBtnTypeName = ""
    if index == 1 then
        partName = "ZHUANGSHI/YIFU"
        EnBtnTypeName = PrefsKey.tieShow
    elseif index == 2 then
        partName = "ZHUANGSHI/WAZI"
        EnBtnTypeName = PrefsKey.collarShow
    elseif index == 3 then
        partName = "ZHUANGSHI/XIEZI"
        EnBtnTypeName = PrefsKey.shoeShow
    end
    local enBtnTypeValue = csharp.PlayerPrefs.GetInt(EnBtnTypeName, 1)
    if enBtnTypeValue == 1 then
        csharp.PlayerPrefs.SetInt(EnBtnTypeName, 0)
    else
        --self.spineBinder.skeleton.AnimationState:SetAnimation(index,partName,true)
        csharp.PlayerPrefs.SetInt(EnBtnTypeName, 1)
    end
    self:UseClothesSkins()
    self:RefershClothesBtns()
end

function M:UseClothesSkins()
    local tieShowValue = csharp.PlayerPrefs.GetInt(PrefsKey.tieShow, 1)
    local collarShowValue = csharp.PlayerPrefs.GetInt(PrefsKey.collarShow, 1)
    local shoeShowValue = csharp.PlayerPrefs.GetInt(PrefsKey.shoeShow, 1)
    --skeletonGraphic.Initialize(true)
    --self.spineBinder.skeleton:Initialize(true)

    local skinList = {}
    table.insert(skinList,"Normal")
    if tieShowValue == 1 then
        table.insert(skinList,"ZHUANGSHI/YIFU")
    end
    if collarShowValue == 1 then
        table.insert(skinList,"ZHUANGSHI/WAZI")
    end
    if shoeShowValue == 1 then
        table.insert(skinList,"ZHUANGSHI/XIEZI")
    end

    local skeletonGraphic = self.spineBinder.skeleton
    local skins = FunctionUtil.GetSpineSkins(skeletonGraphic.SkeletonData,skinList)
    local mult_skin = FunctionUtil.CreateMultSkins("mult_skin",skins)
    skeletonGraphic.Skeleton:SetSkin(mult_skin)
    skeletonGraphic.Skeleton:SetToSetupPose()


    --[[local siwaValue = csharp.PlayerPrefs.GetString(PrefsKey.siwaSlider, "1")
    local track = self.spineBinder.skeleton.AnimationState:GetCurrent(1)
    if track then
        track.TimeScale = 0
        track.AnimationStart = tonumber(siwaValue)
    end]]
    --[[

    self.spineBinder.skeleton.Skeleton:SetSkin(skinData)
    self.spineBinder.skeleton.Skeleton:SetSlotsToSetupPose() -- 刷新插槽状态
    self.spineBinder.skeleton.AnimationState:Apply(self.spineBinder.skeleton.Skeleton) -- 应用合并后的皮肤]]
end

function M:OnClickStandby(go,index)
    --设置待机状态
    csharp.PlayerPrefs.SetInt(PrefsKey.biaoqing, index)
    local biaoqingName = "BIAOQING"..index.."/IDLE"
    self.spineBinder.skeleton.AnimationState:SetAnimation(0,biaoqingName,true)
    self:RefershStandbyBtns()
end

function M:OnClose()
    self.go = nil
    self.spineBinder = nil
end

--界面销毁
function M:OnDestroy()

end

function M:OnClickClose()
    Event.Brocast(InternalEvt.skin_game_trigger,false,1002107)
    --还原坐标
    local go = self.go
    go.transform.localPosition = self.origin_local_pos
    go.transform.localScale = self.origin_local_scale
    self:Close()
end

function M:PlayQteSuccess()

end

function M:Stop()

end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
end

return M
