--[[
    %@des
]]
--local TimerTable = require "Common/TimerTable"
local SimpleListView = require "UIView.Common.SimpleListView"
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

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class ArchivesTeamMainBinder
---@field mask UnityEngine.GameObject
---@field backBtn UnityEngine.GameObject
---@field backMainBtn UnityEngine.GameObject
---@field teamContent UnityEngine.RectTransform
---@field campList UnityEngine.UI.ScrollRect


---@class CampItem
---@field campItem UnityEngine.GameObject
---@field frame_bg UnityEngine.UI.Image
---@field titleTxt UnityEngine.UI.Text
---@field progressTxt UnityEngine.UI.Text
---@field redPonit UnityEngine.GameObject

function M:OnBindVariable()
    ---@type ArchivesTeamMainBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    ---@type UIResLoaderComponent
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type PlayerModel
    self.playerModel=GameModules.ModelMgr:GetModel(EModelType.Player)
    ---@type ArchivesModel
    self.archiveModel=GameModules.ModelMgr:GetModel(EModelType.ArchivesModel)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    local campItems=self.uiElemsBinder.campItems
    for k,v in pairs(campItems) do
        v:SetActive(false)
    end
end

function M:OnShow()
    --self.timerTable = TimerTable.new()
    self.isClosing = false
    self:UpdateTeamItems()
    CommonHelper.GameFlowLog("aciton_dossier_team_display")
end

--订阅事件
function M:OnInitEvent()
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.backBtn,self.OnClickClose)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.backMainBtn,self.OnClickBackMain)
    Event.AddSelfListener(self, NetEvt.userRoleCombineInfo, self.UpdateTeamItems)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    self.isClosing = false;
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end


function M:UpdateTeamItems()
    local campItems=self.uiElemsBinder.campItems
    for k,v in pairs(campItems) do
        v:SetActive(false)
    end

    local teamCfg=Configuration.aossier_team_config

    for k,v in pairs(teamCfg) do
        if k<=#campItems then
            local data =v
            local item=campItems[k]
            item:SetActive(true)
            ---@type CampItem
            local elemsBinder=CommonHelper.GetUIElemBinder(item)
            elemsBinder.frame_bg.sprite=self.uiResLoaderCmptCache:LoadSprite(EResType.campbg, data.camp_bg_1);
            local nowProgress=0
            for p,q in pairs(data.camp_role) do
                if self.playerModel:CheckRoleIsOwn(q) then
                    nowProgress=nowProgress+1
                end
            end
            elemsBinder.progressTxt.text=string.format(i18NStr["dossier_outfit_text_get"],nowProgress,#data.camp_role)
            elemsBinder.titleTxt.text=i18NStr[data.camp_name]
            --local show=self.archiveModel:checkCombineRedDotByCamp(data.camp_id)
            --elemsBinder.redPonit:SetActive(show)
            UITools.RemoveSelfClickHandle(self,elemsBinder.campItem);
            UITools.AddSelfClickHandle(self,elemsBinder.campItem,self.OnTeamItemClick,data);

            local redPath = CommonHelper.GetRedFullName({RedEnumDefine.RedName.ArchivesTeam,data.camp_id})
            self:RegisterRed(redPath,elemsBinder.redPonit)
        end

    end

end


-----------------------------------------------事件------------------------------------------------------------------------

function M:OnTeamItemClick(go,curTeam)
    if self.isClosing then
        return;
    end
    UIHelper.ShowView(UIViewDef.ArchivesTeamDetail,curTeam)
    CommonHelper.GameFlowLog("files_camp_home_list_camp_click",curTeam.camp_id)
end

function M:OnClickClose()
    if self.isClosing then
        return;
    end
    self.isClosing=true
    --self.uiElemsBinder.teamContent:GetComponent("HorizontalLayoutGroup").enable=false
    self.uiElemsBinder.animRoot:Play("ArchivesTeamMainPanel_Exit",0,0);
    self:DelayClose(0.7)
    CommonHelper.GameFlowLog("files_camp_home_btn_back_click")
end

function M:OnClickBackMain()
    if self.isClosing then
        return;
    end
    self:Close()
    UIHelper.HideView(UIViewDef.ArchivesTeamMain)
    UIHelper.HideView(UIViewDef.ArchivesMain)
    UIHelper.HideView(UIViewDef.GameMenu)
    Event.Brocast(InternalEvt.playHallAnimator)
    CommonHelper.GameFlowLog("files_camp_home_btn_home_click")
end


return M
