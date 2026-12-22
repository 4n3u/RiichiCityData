--[[
    Copyright(c) HappyWoods
    Creator     : Jack
    Date        : 2024/2/18 11:41:51
    Comment: 段位提升动画界面
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local final_level= 21

local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.is_tw = false
end

function M:OnShow(data, call_back)
    self.is_tw = data.is_tw
    self.call_back = call_back

    local uiElemsBinder = self.uiElemsBinder
    if not DeviceManager.IsSupperSavePhone() then
        uiElemsBinder.photoBtn:SetActive(false)
    end
    
    if self.is_tw then
        UIHelper.LoadRankedBigIcon(uiElemsBinder.commRankIconStarLast,data.oldLevel,self.uiResLoaderCmptCache)
    else
        UIHelper.LoadRankedIcon(uiElemsBinder.commRankIconStarLast,data.oldLevel, data.playerCount,self.uiResLoaderCmptCache,self.is_tw)
    end
   

    if data.newLevel >= final_level then    --天下一番
        self:SetActive(false,false,true)
        if data.newLevel > final_level then
            uiElemsBinder.starLayout:SetActive(true)
            uiElemsBinder.starNumText.text = data.newLevel - final_level
        else
            uiElemsBinder.starLayout:SetActive(false)
        end
    elseif data.newLevel > 16 then --7-10段显示艺术图片(对应的值为：17-20)
        self:SetActive(false,true,false)
        uiElemsBinder.levelDesImg.sprite = LocalizationUtil.GetLanSprite("common_reputation_"..(data.newLevel-10), "StageUpgradeAnim", self.uiResLoaderCmptCache)
        uiElemsBinder.levelDesImg:SetNativeSize()
    else
        self:SetActive(true,false,false)
        uiElemsBinder.levelDesTxt.text = string.format(i18NStr.reputation_text_rank, i18NStr["STAGE_NAME_"..data.newLevel])
    end
    --uiElemsBinder.personNumTxt.text = i18NStr["MATCHING_VIEW_PLYAER_"..data.playerCount]
    if self.is_tw then
        UIHelper.LoadRankedBigIcon(uiElemsBinder.commRankIconStar,data.newLevel,self.uiResLoaderCmptCache)
    else
        UIHelper.LoadRankedIcon(uiElemsBinder.commRankIconStar,data.newLevel, data.playerCount,self.uiResLoaderCmptCache,self.is_tw)
    end

end

function M:SetActive(showLvlTxtObj, showLvlImgObj, showLegendFlagObj)
    self.uiElemsBinder.levelDesTxt.gameObject:SetActive(showLvlTxtObj)
    self.uiElemsBinder.levelDesImg.gameObject:SetActive(showLvlImgObj)
    self.uiElemsBinder.legendLayout.gameObject:SetActive(showLegendFlagObj)
end

--订阅事件
function M:OnInitEvent()
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.maskObj, self.OnClickClose)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.photoBtn, self.ClickPhoto)
end

--取消订阅时间
function M:OnUnInitEvent()
    --Event.RemoveSelfListener(self)
end

function M:OnClose()
    Event.Brocast(InternalEvt.on_game_resule_upgrade_close)
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

function M:ClickPhoto()
    CommonHelper.CaptureScreenshot()
end

function M:OnClickClose()
    self:Close()
    if self.call_back then
        self.call_back()
    end
end

return M
