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
local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class ArchivesMainBinder
---@field mask UnityEngine.GameObject
---@field backBtn UnityEngine.GameObject
---@field teamBtn UnityEngine.GameObject
---@field noBtn UnityEngine.GameObject
---@field plotBtn UnityEngine.GameObject
---@field redPoint UnityEngine.GameObject
---@field bg UnityEngine.UI.Image
---@field teamLogo UnityEngine.UI.Image
---@field modellingBtn UnityEngine.GameObject
---@field animRoot UnityEngine.Animator
function M:OnBindVariable()
    ---@type ArchivesMainBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    ---@type UIResLoaderComponent
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    ---@type ArchivesModel
    self.archiveModel=GameModules.ModelMgr:GetModel(EModelType.ArchivesModel)
    self.playerModel=GameModules.ModelMgr:GetModel(EModelType.Player)
    ---@type RedTreeModel
    self.redTreeModel = GameModules.ModelMgr:GetModel(EModelType.RedTreeModel)
end

function M:OnShow()
    --self.timerTable = TimerTable.new()
    self.isClosing = false;
    local teamCfg= Configuration.aossier_team_config
    local index = math.random(1,#teamCfg)
    self.curShowTeam=teamCfg[index]
    self.uiElemsBinder.teamLogo.sprite=self.uiResLoaderCmptCache:LoadAtlasSpr("ArchivesMain", "center_archives_logo_logo_"..self.curShowTeam.camp_id);
    self.uiElemsBinder.teamLogo:SetNativeSize()
    self:OnUpdateRedPoint()
    GameModules.ModelMgr:GetModel(EModelType.Task):viewAction(EnumDefine.TaskActionServer.DangAnShiView)
    CommonHelper.GameFlowLog("aciton_dossier_display")

    --这里主动刷新一下这个角色，如果是引导获取的
    local roleData = self.playerModel:GetRoleInfoById(10002)
    if roleData == nil or roleData.isOwn == false then
        self.playerModel:getRoleInfo(10002)
    end
    self.redTreeModel:TryUpdateTypeRed(RedEnumDefine.RedName.ArchivesEnter)
end

--订阅事件
function M:OnInitEvent()
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.backBtn,self.OnClickClose)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.plotBtn,self.OnClickPlot)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.modellingBtn,self.OnClickModelling)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.teamBtn,self.OnClickTeam)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.noBtn,self.OnClickNoBtn)
    Event.AddSelfListener(self, NetEvt.userRoleCombineInfo, self.OnUpdateRedPoint)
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


-----------------------------事件----------------------------------
function M:OnClickClose()
    if self.isClosing then
        return;
    end
    self.isClosing=true
    self.uiElemsBinder.animRoot:Play("ArchivesMainPanel_Exit",0,0);
    self:DelayClose(0.35)
    CommonHelper.GameFlowLog("files_home_btn_back_click")
end
function M:OnClickPlot()
    if self.isClosing then
        return;
    end
    UIHelper.ShowView(UIViewDef.ArchivesPlotMain)
    CommonHelper.GameFlowLog("files_home_btn_story_click")
end
function M:OnClickModelling()
    if self.isClosing then
        return;
    end
    UIHelper.ShowView(UIViewDef.ArchivesModelingMain)
    CommonHelper.GameFlowLog("files_home_btn_theme_click")
end
function M:OnClickTeam()
    if self.isClosing then
        return;
    end
    UIHelper.ShowView(UIViewDef.ArchivesTeamMain,self.curShowTeam)
    CommonHelper.GameFlowLog("files_home_btn_camp_click")
end
function M:OnClickNoBtn()
    if self.isClosing then
        return;
    end
    print("OnClickNoBtn")
end
function M:OnUpdateRedPoint()
    --[[local isShow=self.archiveModel:checkCombineRedDot()
    self.uiElemsBinder.redPoint:SetActive(isShow)]]

    self:RegisterRed(RedEnumDefine.RedName.ArchivesEnter,self.uiElemsBinder.redPoint)
end


return M
