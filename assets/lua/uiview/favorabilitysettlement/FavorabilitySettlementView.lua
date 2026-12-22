--[[
    %@des
]]
local AutoMsgBox = require "UIView/Common/AutoMsgBox"
local TimerTable = require "Common/TimerTable"
--local SimpleListView = require "UIView.Common.SimpleListView"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local UIViewBase = require "Modules/UIView/UIViewBase"

local ViewState = {}
ViewState.NormalChange = 1
ViewState.AuRoChange = 2
ViewState.MaxChange = 3

local sliderAnimatorWait = 0.6
local sliderAnimatorSpeed = 0.02
local sliderAnimatorSpeed2 = 0.004

local sliderAnimatorSpeedScore = 0.02
local sliderAnimatorSpeedScore2 = 0.01

--雀感提升 播放的语音
local feel_value_sound_cfg = {
    [1] = {8011,8012}
}

local M = class(UIViewBase)

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class FavorabilitySettlementViewBinder
---@field cameraBtn UnityEngine.GameObject
---@field oneMoreBtn UnityEngine.GameObject
---@field sureBtn UnityEngine.GameObject
---@field oathValueBubble UnityEngine.GameObject
---@field auRoRaBubble UnityEngine.GameObject
---@field favorateBubble UnityEngine.GameObject
---@field auRoRaShow UnityEngine.GameObject
---@field maxLvShow UnityEngine.GameObject
---@field favorateShow UnityEngine.GameObject
---@field giftAddFlag UnityEngine.GameObject
---@field normalFavorateImgGo UnityEngine.GameObject
---@field oathFavorateImgGo UnityEngine.GameObject
---@field favorateText UnityEngine.UI.Text
---@field auRoRaValueText UnityEngine.UI.Text
---@field oathValueText UnityEngine.UI.Text
---@field auRoRaNeedValueText UnityEngine.UI.Text
---@field auRoRaNameText UnityEngine.UI.Text
---@field nextLvGiftNeedValueText UnityEngine.UI.Text
---@field giftAddText UnityEngine.UI.Text
---@field roleNameText UnityEngine.UI.Text
---@field nextLvText UnityEngine.UI.Text
---@field nextLvNeedValueText UnityEngine.UI.Text
---@field maxLvGiftValueImg UnityEngine.UI.Image
---@field auRoRaValueImg UnityEngine.UI.Image
---@field favoriteValueImg UnityEngine.UI.Image

function M:OnBindVariable()
    ---@type FavorabilitySettlementViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    ---@type PlayerModel
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    self.autoMsgBox = AutoMsgBox.new(self.uiElemsBinder.msgBg,self)
    ---@type FavorabilitySettlementModel
    self.favorabilitySettlementModel = GameModules.ModelMgr:GetModel(EModelType.FavorabilitySettlement)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type FavorabilityData
    self.favorabilityData = nil
    ---是否是吸血鬼
    self.isBooldRole = false
    ---是否是誓约值变化
    self.isOathChange = false
    ---是否是满级状态 （比赛前）
    self.isMaxLv = false
end

---@class FavorabilityData
---@field roleId number 角色ID
---@field skinId number 皮肤ID
---@field model number modelID
---@field preValue number 角色之前好感度
---@field nowValue number 角色当前好感度
---@field changeValue number 角色好感度增加值
---@field preOathValue number 角色之前誓约值
---@field nowOathValue number 角色当前誓约值
---@field changeOathValue number 角色誓约值变化
---@field preExpValue number 吸血鬼之前鲜血值
---@field nowExpValue number 吸血鬼当前鲜血值
---@field maxExpValue number 吸血鬼鲜血值上限
---@field changeExpValue number 吸血鬼变化鲜血值
---@field preCultivateStatus number 之前的养成状态
---@field nowCultivateStatus number 当前的养成状态
---@field nowGiftScore number 当前礼物上限积分
---@field preGiftScore number 之前的礼物上限积分
---@field changeGiftScore number 此次礼物积分增加的数量
---@field curGiftScoreMax number 当前礼物上限积分Max
---@field giftNum number 此次获得礼物数量
---@field isBlood boolean 是否是吸血鬼
---@field isShowOneMore boolean 是否展示再来一次
---@field oneMoreHandler function 再来一次的点击回调
---@field againPrice number 再来一次的价格


---@param favorabilityData FavorabilityData
function M:OnShow(favorabilityData,back_handler)
    self.back_handler = back_handler
    self.timerTable = TimerTable.new()
    self.sureCloseTimerTable = TimerTable.new()
    self.sliderScroolTimeTable = TimerTable.new()
    self.favorabilityData = favorabilityData
    local my_user_id = GameModules.ModelMgr:GetModel(EModelType.Login):GetUserID()
    --地铁模式skin——id为0(这有个坑)
    self.favorabilityData.skinId = CommonHelper.TrySetSubWaySkinId( my_user_id,self.favorabilityData.skinId)
    self:RefershView()
    self.sureCloseTimerTable:Append(function()
        self:ShowButtomBtns(true)
    end,3.5,1)
end


--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.cameraBtn, self.ClickPhoto)
    UITools.AddSelfClickHandle(self, uiElemsBinder.oneMoreBtn, self.OnClickOneMoreBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.sureBtn, self.OnClickSureBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.giftIcon, self.OnClickGiftIcon)
    --giftIcon
    Event.AddSelfListener(self, InternalEvt.Force_Update_FeelValue, self.ForceUpdateFeelValue)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:ForceUpdateFeelValue(param)
    self:SetFavorateButtomShow(param.nowLv,param.nowNeedExp,param.nowRemainExp,param.nowCultivateStatus)
end

function M:RefershView()
    self.isBooldRole = self.favorabilityData.roleId == 10012
    self.isOathChange = self.favorabilityData.nowCultivateStatus >= EnumDefine.CultivateStatus.FinishedAwaken
    UIHelper.LoadRoleImg(self.favorabilityData.roleId,self.favorabilityData.skinId,self.favorabilityData.model, self.uiResLoaderCmptCache, self.uiElemsBinder.roleImg, EnumDefine.ShowRolePanel.UpStage)
    self:ShowButtomBtns(false)
    if self.isBooldRole then
        self:ShowBooldRole()
        return
    end
    self:ShowNormalChange()
end

function M:ShowBooldRole()
    local uiElemsBinder = self.uiElemsBinder
    if self.favorabilityData.roleId == 10012 and self.favorabilityData.changeExpValue and self.favorabilityData.changeExpValue > 0 then
        self:SetViewGoShow(ViewState.AuRoChange)
        --如果只是普通的积分增长，播放动画，如果解锁了黑夜形态，那么播放解锁动画，回来就是最终值
        local orignGiftValue = self.favorabilityData.preExpValue / self.favorabilityData.maxExpValue
        local finalGiftValue = self.favorabilityData.nowExpValue / self.favorabilityData.maxExpValue
        if self.favorabilityData.nowExpValue >= self.favorabilityData.maxExpValue then
            uiElemsBinder.auRoRaCanLvUpRoot:SetActive(false)
            uiElemsBinder.auRoRaMaxRoot:SetActive(true)
        else
            uiElemsBinder.auRoRaCanLvUpRoot:SetActive(true)
            uiElemsBinder.auRoRaMaxRoot:SetActive(false)
            local formatStr = ""
            if self.favorabilityData.nowExpValue < self.favorabilityData.maxExpValue then
                formatStr = "(<color=#fd83a8>%s</color>/%s)"
            else
                formatStr = "(%s/%s)"
            end
            uiElemsBinder.auRoRaNeedValueText.text = string.format(formatStr,self.favorabilityData.nowExpValue,self.favorabilityData.maxExpValue)
        end
               local roleInfo = self:GetCurRoleInfo()
        uiElemsBinder.auRoRaNameText.text = self.playerModel:GetRoleRealName(roleInfo)

        if self.sliderScroolTimeTable then
            self.sliderScroolTimeTable:Clear()
        end
        uiElemsBinder.auRoRaValueImg.fillAmount = orignGiftValue
        self.timerTable:Append(function()
            self.sliderScroolTimeTable:Append(function()
                orignGiftValue = orignGiftValue + sliderAnimatorSpeed2
                uiElemsBinder.auRoRaValueImg.fillAmount = orignGiftValue
                if orignGiftValue >= finalGiftValue then
                    uiElemsBinder.auRoRaValueImg.fillAmount = finalGiftValue
                    if orignGiftValue - finalGiftValue >= 0.3 then
                        self.sliderScroolTimeTable:Stop()
                        self.sliderScroolTimeTable:Clear()
                        if self.favorabilityData.nowExpValue >= self.favorabilityData.maxExpValue then
                            uiElemsBinder.maxLvGiftValueImg.fillAmount = finalGiftValue
                            self.timerTable:Append(function()
                                local skinId = self.favorabilityData.skinId
                                if skinId == 1001202 or skinId == 1001203 then
                                    skinId = 0
                                end
                                UIHelper.ShowView(UIViewDef.RoleAwakeAnimator,self.favorabilityData.roleId,nil,skinId,1,function ()
                                    self:ShowNormalChange()
                                end)
                                --穿戴上角色形态RoleModel
                                self.playerModel:updateRoleInfo(self.favorabilityData.roleId,skinId,EnumDefine.RoleModel.Black)
                            end,0.5,1)
                        else
                            self:ShowNormalChange()
                        end
                    end
                end
            end,sliderAnimatorSpeed,-1)
        end,sliderAnimatorWait,1)

    else
        self:ShowNormalChange()
    end
end

function M:SetViewGoShow(curViewShow)
    SoundManager.Play(EnumDefine.SoundName.FeelBubble, SoundType.UI)
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.auRoRaBubble:SetActive(curViewShow == ViewState.AuRoChange)
    uiElemsBinder.auRoRaShow:SetActive(curViewShow == ViewState.AuRoChange)
    uiElemsBinder.auRoRaValueText.text =  string.format(i18NStr.GAME_END_BONDING_BLOOD,self.favorabilityData.changeExpValue)
    uiElemsBinder.maxText.text = self.isOathChange and i18NStr.GAME_END_BONDING_MAX_AFFECTION or i18NStr.GAME_END_BONDING_MAX_FRIENDSHIP
    if curViewShow == ViewState.NormalChange then
        uiElemsBinder.favorateShow:SetActive(true)
        uiElemsBinder.favorateBubble:SetActive(not self.isOathChange)
        uiElemsBinder.oathValueBubble:SetActive(self.isOathChange)
    else
        uiElemsBinder.favorateBubble:SetActive(false)
        uiElemsBinder.favorateShow:SetActive(false)
        uiElemsBinder.oathValueBubble:SetActive(false)
    end
    if self.isOathChange then
        uiElemsBinder.oathValueText.text = string.format(i18NStr.GAME_END_BONDING_AFFECTION_POINT,self.favorabilityData.changeOathValue)
        uiElemsBinder.nextLvNeedText.text = i18NStr.GAME_END_BONDING_AFFECTION_LEVE
    else
        uiElemsBinder.favorateText.text = string.format(i18NStr.GAME_END_BONDING_FRIENDSHIP_POINT,self.favorabilityData.changeValue)
        uiElemsBinder.nextLvNeedText.text = i18NStr.GAME_END_BONDING_FRIENDSHIP_LEVEL
    end
    uiElemsBinder.maxLvShow:SetActive(curViewShow == ViewState.MaxChange)
    if curViewShow ~= ViewState.AuRoChange then
        --随机一句语音
        local sound_list = feel_value_sound_cfg[1]
        if feel_value_sound_cfg[self.favorabilityData.roleId] then
            sound_list = feel_value_sound_cfg[self.favorabilityData.roleId]
        end
        local random_idx = math.random(1,#sound_list)
        SoundManager.PlayWithRole(self.favorabilityData.roleId,self.favorabilityData.skinId,self.favorabilityData.model, sound_list[random_idx], SoundType.Voice)
        local key = CommonHelper.GetSoundContentName(self.favorabilityData.roleId,self.favorabilityData.skinId,self.favorabilityData.model,sound_list[random_idx])
        self.autoMsgBox:SetContent(i18NStr[key])
        self.autoMsgBox:SetActive(true)
    end
end

function M:ShowNormalMax()
    local uiElemsBinder = self.uiElemsBinder
    self:SetViewGoShow(ViewState.MaxChange)
    --如果只是普通的积分增长，播放动画，如果获得了奖励，直接弹出奖励框,然后显示最终数据
    local orignGiftValue = (self.favorabilityData.preGiftScore % 100) / self.favorabilityData.curGiftScoreMax
    local finalGiftValue = (self.favorabilityData.nowGiftScore % 100) / self.favorabilityData.curGiftScoreMax
    local preValue = (self.favorabilityData.nowGiftScore % 100)
    local formatStr = ""
    if preValue < self.favorabilityData.curGiftScoreMax then
        formatStr = "(<color=#64ecfd>%s</color>/%s)"
    else
        formatStr = "(%s/%s)"
    end
    uiElemsBinder.nextLvGiftNeedValueText.text = string.format(formatStr,preValue,self.favorabilityData.curGiftScoreMax)
    uiElemsBinder.giftAddText.text = "+" .. self.favorabilityData.changeGiftScore

    if self.favorabilityData.giftNum and self.favorabilityData.giftNum >= 1 then
        uiElemsBinder.maxLvGiftValueImg.fillAmount = finalGiftValue
        CommonHelper.ShowReward({[1] = {itemID = 34011, num = self.favorabilityData.giftNum}})
        self:ShowButtomBtns(true)
    else
        if self.sliderScroolTimeTable then
            self.sliderScroolTimeTable:Clear()
        end
        uiElemsBinder.maxLvGiftValueImg.fillAmount = orignGiftValue
        self.timerTable:Append(function()
            self.sliderScroolTimeTable:Append(function()
                orignGiftValue = orignGiftValue + sliderAnimatorSpeedScore2
                uiElemsBinder.maxLvGiftValueImg.fillAmount = orignGiftValue
                if orignGiftValue >= finalGiftValue then
                    uiElemsBinder.maxLvGiftValueImg.fillAmount = finalGiftValue
                    self.sliderScroolTimeTable:Stop()
                    self.sliderScroolTimeTable:Clear()
                    self:ShowButtomBtns(true)
                end
            end,sliderAnimatorSpeedScore,-1)
        end,sliderAnimatorWait,1)
    end
end

function M:SetFavorateButtomShow(lv,remainExp,needExp,cultivateStatus,isWaitAnimator)
    local uiElemsBinder = self.uiElemsBinder
    local isMaxLv = cultivateStatus == EnumDefine.CultivateStatus.AbleAwaken or cultivateStatus == EnumDefine.CultivateStatus.FinishedOath
    uiElemsBinder.favorateLvText.text = string.format("Lv.%s",lv)
    if isMaxLv then
        uiElemsBinder.canLvUpRoot:SetActive(false)
        uiElemsBinder.maxRoot:SetActive(true)
        uiElemsBinder.favoriteValueImg.fillAmount = 1
        if self.favorabilityData.changeGiftScore and self.favorabilityData.changeGiftScore > 0 then
            if isWaitAnimator then
                self.timerTable:Append(function()
                    self:ShowNormalMax()
                end,1,1)
            else
                self:ShowNormalMax()
            end
        end
        return
    else
        uiElemsBinder.canLvUpRoot:SetActive(true)
        uiElemsBinder.maxRoot:SetActive(false)
    end
    if needExp > remainExp then
        needExp = remainExp
    end
    local formatStr = ""
    if needExp < remainExp then
        formatStr = "(<color=#fd83a8>%s</color>/%s)"
    else
        formatStr = "(%s/%s)"
    end
    uiElemsBinder.nextLvNeedValueText.text = string.format(formatStr,needExp,remainExp)
    uiElemsBinder.favorateLvText.text = string.format("Lv.%s",lv)
    if lv == 4 or (self.favorabilityData.preCultivateStatus == EnumDefine.CultivateStatus.Finished3Awaken and lv == 1) then
        uiElemsBinder.nextLvText.text = "MAX"
    else
        uiElemsBinder.nextLvText.text = string.format("Lv.%s",lv+1)
    end
    uiElemsBinder.favoriteValueImg.fillAmount = needExp / remainExp
end

function M:ShowNormalChange()
    local uiElemsBinder = self.uiElemsBinder
    self.isMaxLv = self.favorabilityData.preCultivateStatus == EnumDefine.CultivateStatus.AbleAwaken or self.favorabilityData.preCultivateStatus == EnumDefine.CultivateStatus.FinishedOath
    uiElemsBinder.canLvUpRoot:SetActive(not self.isMaxLv)
    uiElemsBinder.maxRoot:SetActive(self.isMaxLv)
    if self.isMaxLv then
        self:ShowNormalMax()
        return
    end
    local roleInfo = self:GetCurRoleInfo()
    uiElemsBinder.roleNameText.text = self.playerModel:GetRoleRealName(roleInfo)
    uiElemsBinder.normalFavorateImgGo:SetActive(not self.isOathChange)
    uiElemsBinder.oathFavorateImgGo:SetActive(self.isOathChange)
    self:SetViewGoShow(ViewState.NormalChange)

    local preLv,preNeedExp,preRemainExp = self.playerModel:GetFeelLvData(self.favorabilityData.preCultivateStatus,self.favorabilityData.preValue,self.favorabilityData.preOathValue)
    local nowLv,nowNeedExp,nowRemainExp = self.playerModel:GetFeelLvData(self.favorabilityData.nowCultivateStatus,self.favorabilityData.nowValue,self.favorabilityData.nowOathValue)
    --没升级  正常播放进度条滚动  升级了 播放升级动画 进度条直接最终值
    if self.timerTable then
        self.timerTable:Clear()
    end
    if self.sliderScroolTimeTable then
        self.sliderScroolTimeTable:Clear()
    end
    self:SetFavorateButtomShow(preLv,preNeedExp,preRemainExp,self.favorabilityData.preCultivateStatus)
    if preLv < nowLv then
        self.timerTable:Append(function()
            SoundManager.StopAudioByType(SoundType.Voice)
            self.autoMsgBox:SetActive(false)
            local isMatchUpFlag = false
            if self.favorabilityData.nowCultivateStatus < EnumDefine.CultivateStatus.FinishedOath then
                isMatchUpFlag = true
            end
            local roleInfo = {roleID = self.favorabilityData.roleId,skinID = self.favorabilityData.skinId,cultivateStatus = self.favorabilityData.nowCultivateStatus,
                              remark = self:GetCurRoleInfo().remark,feelValue = self.favorabilityData.nowValue,oathValue = self.favorabilityData.nowOathValue}
            UIHelper.ShowView(UIViewDef.RoleFriendShipUp,{role_info = roleInfo,skin_id = self.favorabilityData.skinId,model = self.favorabilityData.model or 0,lv = nowLv,sound_id = nil,isOath = self.isOathChange,returnClickHandler = function()
                self:SetFavorateButtomShow(nowLv,nowNeedExp,nowRemainExp,self.favorabilityData.nowCultivateStatus,true)
                self:ShowButtomBtns(true)
            end,isMatchUp = isMatchUpFlag})
        end,0.01,1,nil,nil,true)
    else
        if nowRemainExp > nowNeedExp then
            nowRemainExp = nowNeedExp
        end
        local formatStr = ""
        if nowRemainExp < nowNeedExp then
            formatStr = "(<color=#fd83a8>%s</color>/%s)"
        else
            formatStr = "(%s/%s)"
        end
        uiElemsBinder.nextLvNeedValueText.text = string.format(formatStr,nowRemainExp,nowNeedExp)
        local orignGiftValue = preRemainExp / preNeedExp
        local finalGiftValue = nowRemainExp / nowNeedExp
        self.timerTable:Append(function()
            self.sliderScroolTimeTable:Append(function()
                orignGiftValue = orignGiftValue + sliderAnimatorSpeed2
                uiElemsBinder.favoriteValueImg.fillAmount = orignGiftValue
                if orignGiftValue >= finalGiftValue then
                    uiElemsBinder.favoriteValueImg.fillAmount = finalGiftValue
                    self.sliderScroolTimeTable:Stop()
                    self.sliderScroolTimeTable:Clear()
                    self:ShowButtomBtns(true)
                end
            end,sliderAnimatorSpeed,-1)
        end,sliderAnimatorWait,1)

    end


end

function M:GetCurRoleInfo()
    local role_list = self.playerModel:GetRoleListData()
    local cur_role_id = self.favorabilityData.roleId
    local role_data = {}
    for k,v in pairs(role_list or {}) do
        if v and v.roleID == cur_role_id then
            role_data = v
            break
        end
    end
    return role_data
end

function M:ShowButtomBtns(isShow)
    self.uiElemsBinder.rightBottom:SetActive(isShow)
    self.uiElemsBinder.oneMoreBtn:SetActive(self.favorabilityData.isShowOneMore)
    if self.favorabilityData.againPrice and self.favorabilityData.againPrice > 0 then
        self.uiElemsBinder.againTicketText.text = "x".. self.favorabilityData.againPrice
        self.uiElemsBinder.rewardAgainLayout:SetActive(true)
        self.uiElemsBinder.againLayout:SetActive(false)
    else
        self.uiElemsBinder.rewardAgainLayout:SetActive(false)
        self.uiElemsBinder.againLayout:SetActive(true)
    end
end

function M:OnClickGiftIcon(go)
    local pos = go.transform.position
    pos.y = pos.y + 0.05
    UIHelper.ShowView(UIViewDef.ItemTips, {itemID = 34011}, pos)
end


function M:OnClickSureBtn()
    if self.back_handler then
        self.back_handler()
        self.back_handler = nil
    else
        self:Close()
    end
end

function M:OnClickOneMoreBtn()
    if self.favorabilityData.oneMoreHandler then
        self.favorabilityData.oneMoreHandler()
        self:Close()
    end
end

function M:ClickPhoto()
    CommonHelper.CaptureScreenshot()
end

function M:OnClose()
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    if self.sureCloseTimerTable then
        self.sureCloseTimerTable:Clear()
        self.sureCloseTimerTable = nil
    end
    if self.sliderScroolTimeTable then
        self.sliderScroolTimeTable:Clear()
        self.sliderScroolTimeTable = nil
    end
    SoundManager.StopAudioByType(SoundType.Voice)
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M
