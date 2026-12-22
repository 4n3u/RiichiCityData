--[[
    %@des
]]
--local TimerTable = require "Common/TimerTable"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

local reward_progress = {
    [1] = "25%",
    [2] = "50%",
    [3] = "75%",
    [4] = "100%"
}
function M:ctor()

end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class MusicGameRewardProgressViewBinder
---@field selectButton UnityEngine.GameObject
---@field select_text UnityEngine.UI.Text
---@field title UnityEngine.UI.Image
---@field allProgressDec UnityEngine.UI.Text
---@field close UnityEngine.GameObject
---@field tips UnityEngine.GameObject
---@field progressValTxt UnityEngine.UI.Text
---@field slider UnityEngine.UI.Image
---@field rewards UnityEngine.GameObject[]

---@class MusicGameRewardProgressRewardBinder
---@field icon UnityEngine.UI.Image
---@field text UnityEngine.UI.Text
---@field redPoint UnityEngine.GameObject

function M:OnBindVariable()
    ---@type MusicGameRewardProgressViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    ---@type MusicGameModel
    self.MusicModel =  GameModules.ModelMgr:GetModel(EModelType.MusicGameModel)
    ---@type MusicGameRewardProgressRewardBinder[]
    self.rewardsBinder = {};
    for i, v in pairs(self.uiElemsBinder.rewards) do
        self.rewardsBinder[i] = CommonHelper.GetUIElemBinder(v);
        UITools.AddSelfClickHandle(self,v, self.OnClickReward,i);
    end
    local canvas = self.uiElemsBinder.selectButton:GetComponent("Canvas");
    if canvas ~= nil then
        FunctionUtil.destroy(canvas);
        self.uiElemsBinder.selectButton:SetActive(false);
    end
end

function M:OnShow()
    --self.timerTable = TimerTable.new()
    self.MusicModel:anniversary2Interface()
end

--订阅事件
function M:OnInitEvent()
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.close, self.OnClickClose)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.tips, self.OnTips)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.selectButton, self.OnSelectButton)
    Event.AddSelfListener(self, NetEvt.anniversary2Interface, self.OnAnniversary2Interface)
    Event.AddSelfListener(self, NetEvt.musicGameInfo, self.OnMusicGameInfo)
    Event.AddSelfListener(self, NetEvt.musicGameReceiveTaskAward, self.OnMusicGameReceiveTaskAward)
end

function M:OnClickReward(go,index)
    local game_enter_data = self.MusicModel.musicProgressData;
    if game_enter_data then
        local data = game_enter_data.progressList[index];
        if data.status == EnumDefine.TaskStatus.Finish then
            self.MusicModel:musicGameReceiveTaskAward(0,data.id,0)
            return;
        end
        local progress = reward_progress[index]
        UIHelper.ShowView(UIViewDef.RewardPackagePreview,data,progress,go.transform.position)
    end
end

function M:RefreshView()
    local game_enter_data = self.MusicModel.musicProgressData;
    for i, v in pairs(self.rewardsBinder) do
        local data = game_enter_data.progressList[i];
        v.redPoint:SetActive(false);
        local icon = "center_jiangli_icon";
        if data.status == EnumDefine.TaskStatus.Finish then
            v.redPoint:SetActive(true);
            icon = "center_jiangli_icon_liang";
        elseif data.status == EnumDefine.TaskStatus.Received then
            icon = "center_jiangli_icon_hui";
        end
        v.icon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("MusicGameRewardProgress", icon);
        v.icon:SetNativeSize();
    end

    --修改进度显示
    local precent = math.min(game_enter_data.allTimes / game_enter_data.progressList[4].awardTimes,1)
    precent = math.min(precent,1)
    if precent > 0 and precent < 0.0001 then
        precent = 0.0001
    end
    --if precent > 0 then
    --    uiElemsBinder.progressVal.sizeDelta = cache_vec2:Set(math.max(precent,0.01) * 909,28)
    --else
    --    uiElemsBinder.progressVal.sizeDelta = cache_vec2:Set(0,28)
    --end
    self.uiElemsBinder.slider.fillAmount = precent;

    local show_precent = precent * 100
    if  show_precent > 0 and show_precent <= 0.01 then
        show_precent = 0.01
    else
        show_precent = CommonHelper.keepDecimalTest(precent * 100)
    end
    self.uiElemsBinder.progressValTxt.text = show_precent.."%"
end

---@param data musicGameInfo
function M:OnMusicGameInfo(data,req_data)
    self.uiElemsBinder.selectButton:SetActive(true);
    self:RefreshView();
end

function M:OnAnniversary2Interface()
    self.uiElemsBinder.selectButton:SetActive(true);
    self.MusicModel:musicGameInfo();
end

function M:OnMusicGameReceiveTaskAward(data,ret_data)
    local game_enter_data = self.MusicModel.musicProgressData;
    local data = game_enter_data.progressList[index];
    for i, v in pairs(game_enter_data.progressList) do
        if v.id == ret_data.id then
            CommonHelper.ShowReward(v.award);
            break;
        end
    end
    self.MusicModel:musicGameInfo();
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnTips()
    UIHelper.ShowView(UIViewDef.MusicGameHelper)
end

function M:OnSelectButton()
    UIHelper.ShowView(UIViewDef.MusicGameChooseMusic)
end

function M:OnClickClose()
    self:Close()
end

function M:OnClose()
    self.MusicModel:anniversary2Interface()
    self.MusicModel:Reset();
end

--界面销毁
function M:OnDestroy()

end

function M:UpdateLanguage()
    self.super.UpdateLanguage(self)
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
end

return M
