--[[
    %@des
]]
--local TimerTable = require "Common/TimerTable"
--local SimpleListView = require "UIView.Common.SimpleListView"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local MultiToggleComp = require "UIView.Common.MultiToggleComp"
local UIViewBase = require "Modules/UIView/UIViewBase"
---@class teamBattleQuizInfoList
---@field teamData teamBattleQuizInfo[]

---@class teamBattleUserQuizRsp
---@field teamData teamBattleUserQuizRspInfo[]

local pageConfig = {
    {3,8,7,6},
    {4,2,5,1}
}

local M = class(UIViewBase)

function M:ctor()

end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class ActivityCampMeleeQuizViewBinder
---@field guess UnityEngine.GameObject
---@field guessText UnityEngine.UI.Text
---@field guessDesc UnityEngine.GameObject
---@field myGuess UnityEngine.GameObject
---@field activityStatus UnityEngine.GameObject
---@field activityStatusTxt UnityEngine.UI.Text
---@field activityTime UnityEngine.UI.Text
---@field myGuessTxt UnityEngine.UI.Text
---@field guessDescTxt UnityEngine.UI.Text

------@class CampMelleroleItem
-----@field campName UnityEngine.UI.Text
-----@field logo UnityEngine.UI.Image
-----@field avatar UnityEngine.UI.Image
-----@field playerName UnityEngine.UI.Text
-----@field rateVal UnityEngine.UI.Text
-----@field winner UnityEngine.GameObject
-----@field rate UnityEngine.GameObject

------@class ActivityCampMelleSelectBinder
-----@field lBtnGo UnityEngine.GameObject
-----@field rBtnGo UnityEngine.GameObject
-----@field lBtnText UnityEngine.UI.Text
-----@field rBtnText UnityEngine.UI.Text
-----@field contentText UnityEngine.UI.Text
-----@field titleTxt UnityEngine.UI.Text
-----@field animator UnityEngine.Animator
-----@field mask UnityEngine.GameObject
function M:OnBindVariable()
    ---@type ActivityCampMeleeQuizViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type ActivityModel
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)

    -----@type teamBattleUserQuizRspInfo[]
    self.teamBattleUserQuizData = nil
    ---@type teamBattleQuizInfo[]
    self.teamBattleQuizInfoData = nil
    self.curShowTabIndex =1;
    self.tab_toggle = MultiToggleComp.new(self.uiElemsBinder.tabList, 1, nil, self.OnChangeTab, self)
    self.tab_toggle:UpdateName({i18NStr.ACTIVITY_RIVALRY_PREDICT_TAB_1, i18NStr.ACTIVITY_RIVALRY_PREDICT_TAB_2})
    ---@type CampMelleroleItem[]
    self.roleListBinders = {};
    local count = #self.uiElemsBinder.itemList;
    for i = 1, count do
        self.roleListBinders[i] = CommonHelper.GetUIElemBinder(self.uiElemsBinder.itemList[i]);
        UITools.AddSelfClickHandle(self, self.uiElemsBinder.itemList[i], self.OnSelectRole, i);
    end
    self.curSelectRoleIdx = 1;
    ---@type ActivityCampMelleSelectBinder
    self.activityCampMelleSelectBinder = CommonHelper.GetUIElemBinder(self.uiElemsBinder.activityCampMelleSelectPanel);

    self.options_toggle = MultiToggleComp.new(self.activityCampMelleSelectBinder.toggles, 1, nil, self.OnChangeOptions, self)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
end

function M:ShowCampOptions()
    self.uiElemsBinder.activityCampMelleSelectPanel:SetActive(true);
    local pageList = self.teamBattleQuizInfoData[self.curShowTabIndex];
    local teamList = pageList.teams;
    local names = {}
    for i, v in pairs(teamList) do
        table.insert(names,i18NStr["TEAM_NAME_" .. v.teamId]);
    end
    self.options_toggle:UpdateName(names);
end

function M:CloseCampOptions()
    self.uiElemsBinder.activityCampMelleSelectPanel:SetActive(false);
end

function M:OnSelectRole(go, idx)

end

function M:OnShow()
    self.curShowTabIndex = 1;
    self.uiElemsBinder.roleList:SetActive(false);
    self.activityModel:teamBattleQuizInfo()
end

function M:OnChangeTab(idx, pre_select_idx)
    if self.teamBattleQuizInfoData == nil then
        return;
    end
    self.curShowTabIndex = idx;
    self:RefreshRoleList();
end

function M:OnChangeOptions(idx, pre_select_idx)
    self.curSelectRoleIdx = idx;
end

function M:RefreshRoleList()
    self.uiElemsBinder.roleList:SetActive(true);
    local pageList = self.teamBattleQuizInfoData[self.curShowTabIndex];
    local teamList = pageList.teams;
    local winnerTeamId = 0;
    for i, v in pairs(self.roleListBinders) do
        local data = teamList[i];
        local teamId = data.teamId;
        v.avatar.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("CampMelee", "center_avatar_" .. teamId);
        v.logo.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("CampMelee", "center_selecttoggle_logo_" .. teamId);
        v.logo:SetNativeSize();
        v.campName.text = i18NStr["TEAM_NAME_" .. teamId];
        v.playerName.text = i18NStr["TEAM_INTRODUCE_" .. teamId.."_1"];
        v.rateVal.text = data.quizPercent .. "%";
        v.winner:SetActive(data.isWin);
        if data.isWin then
            winnerTeamId = teamId;
        end
        v.rate:SetActive(pageList.userQuizTeam > 0);
    end
    self.uiElemsBinder.activityTime.text = DateUtil.TransLocalTimeByStr(i18NStr["ACTIVITY_RIVALRY_PREDICT_TIME_"..self.curShowTabIndex]);
    if pageList.status == 0 then--竞猜期
        self.uiElemsBinder.activityStatus:SetActive(false)
        if pageList.userQuizTeam > 0 then
            self.uiElemsBinder.guess:SetActive(false);
            self.uiElemsBinder.myGuess:SetActive(true);
            self.uiElemsBinder.guessDesc:SetActive(true);
            self.uiElemsBinder.myGuessTxt.text = i18NStr["ACTIVITY_RIVALRY_PREDICT_MY"].."<color=#FFF558>"..i18NStr["TEAM_NAME_" .. pageList.userQuizTeam].."</color>";
            self.uiElemsBinder.guessDescTxt.text = i18NStr["ACTIVITY_RIVALRY_PREDICT_RESULT"].."<color=#FFF558>"..i18NStr["ACTIVITY_RIVALRY_PREDICT_NO_RESULT"].."</color>";
        else
            self.uiElemsBinder.guess:SetActive(true);
            self.uiElemsBinder.myGuess:SetActive(false);
            self.uiElemsBinder.guessDesc:SetActive(false);
        end
    elseif pageList.status == 1 then--竞猜结束
        self.uiElemsBinder.guess:SetActive(false);
        if pageList.userQuizTeam > 0 then
            self.uiElemsBinder.activityStatus:SetActive(false)
            self.uiElemsBinder.myGuess:SetActive(true);
            self.uiElemsBinder.guessDesc:SetActive(true);
            self.uiElemsBinder.myGuessTxt.text = i18NStr["ACTIVITY_RIVALRY_PREDICT_MY"].."<color=#FFF558>"..i18NStr["TEAM_NAME_" .. pageList.userQuizTeam].."</color>";
            self.uiElemsBinder.guessDescTxt.text = i18NStr["ACTIVITY_RIVALRY_PREDICT_RESULT"].."<color=#FFF558>"..i18NStr["ACTIVITY_RIVALRY_PREDICT_NO_RESULT"].."</color>";
        else
            self.uiElemsBinder.activityStatus:SetActive(true)
            self.uiElemsBinder.activityStatusTxt.text = i18NStr.ACTIVITY_RIVALRY_PREDICT_END;
            self.uiElemsBinder.myGuess:SetActive(false);
            self.uiElemsBinder.guessDesc:SetActive(false);
        end
    elseif  pageList.status == 2 then--比赛结束
        self.uiElemsBinder.guess:SetActive(false);
        if pageList.userQuizTeam > 0 then
            self.uiElemsBinder.activityStatus:SetActive(false)
            self.uiElemsBinder.myGuess:SetActive(true);
            self.uiElemsBinder.guessDesc:SetActive(true);
            self.uiElemsBinder.myGuessTxt.text = i18NStr["ACTIVITY_RIVALRY_PREDICT_MY"].."<color=#FFF558>"..i18NStr["TEAM_NAME_" .. pageList.userQuizTeam].."</color>";
            if winnerTeamId == pageList.userQuizTeam then
                self.uiElemsBinder.guessDescTxt.text = i18NStr["ACTIVITY_RIVALRY_PREDICT_RESULT"].."<color=#FFF558>"..i18NStr["ACTIVITY_RIVALRY_PREDICT_SUCCESS"].."</color>";
            else
                self.uiElemsBinder.guessDescTxt.text = i18NStr["ACTIVITY_RIVALRY_PREDICT_RESULT"].."<color=#FFF558>"..i18NStr["ACTIVITY_RIVALRY_PREDICT_FAILURE"].."</color>";
            end
        else
            self.uiElemsBinder.activityStatus:SetActive(true)
            self.uiElemsBinder.activityStatusTxt.text = i18NStr.ACTIVITY_RIVALRY_PREDICT_END;
            self.uiElemsBinder.myGuess:SetActive(false);
            self.uiElemsBinder.guessDesc:SetActive(false);
        end
    end
end

--订阅事件
function M:OnInitEvent()
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
    Event.AddSelfListener(self, NetEvt.teamBattleUserQuiz, self.OnTeamBattleUserQuiz)
    Event.AddSelfListener(self, NetEvt.teamBattleQuizInfo, self.OnTeamBattleQuizInfo)

    UITools.AddSelfClickHandle(self, self.uiElemsBinder.guess, self.ShowCampOptions)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.giftBtn, self.OnClickGiftBtn)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.ruleTipsBtn, self.OnClickRuleTipsBtn)

    UITools.AddSelfClickHandle(self, self.activityCampMelleSelectBinder.lBtnGo, self.OnGuess)
    UITools.AddSelfClickHandle(self, self.activityCampMelleSelectBinder.rBtnGo, self.CloseCampOptions)
    UITools.AddSelfClickHandle(self, self.activityCampMelleSelectBinder.mask, self.CloseCampOptions)

end

function M:OnClickGiftBtn()
    UIHelper.ShowView(UIViewDef.ActivityCampMeleeReward)
end

function M:OnClickRuleTipsBtn()
    UIHelper.ShowView(UIViewDef.ActivityCampMeleeRule)
end

function M:OnGuess()
    local pageList = self.teamBattleQuizInfoData[self.curShowTabIndex];
    local team = pageList.teams[self.curSelectRoleIdx];
    self.activityModel:teamBattleUserQuiz(pageList.quizId,team.teamId);
    self:CloseCampOptions();
end

function M:GetQuizItemData(teamId)
    local teamData = self.teamBattleQuizInfoData[1].teams;
    for i, v in ipairs(teamData) do
        if v.teamId == teamId then
            return v;
        end
    end
end

function M:OnTeamBattleUserQuiz(data)
    self.teamBattleUserQuizData = data
    self.activityModel:teamBattleQuizInfo()
end

function M:OnTeamBattleQuizInfo(data)
    self.teamBattleQuizInfoData = data
    self:OnChangeTab(self.curShowTabIndex);
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
    LocalizationUtil.UpdateUILanguage(self.activityCampMelleSelectBinder)
end

return M
