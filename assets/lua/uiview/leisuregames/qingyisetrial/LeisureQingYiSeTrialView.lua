local UIViewBase = require "Modules/UIView/UIViewBase"
local PrefabLoader = require "Modules/Resource/PrefabLoader"
local json = require "cjson"

local M = class(UIViewBase)

local PlayerCount = 2

function M:ctor()
end

function M:OnInit(viewGo)
    self.lobbyModel = GameModules.ModelMgr:GetModel(EModelType.Lobby)
    self.prefabLoader = PrefabLoader.new()
    self:LoadRole()
end

function M:OnShow(data)
    self:GetRule()
end

function M:LoadRole()
    local resName = CommonHelper.GetSpineResName(10001, 0, nil)
    local role_prfab = self.prefabLoader:Load(EResType.Spine, resName)
    self.roleGo = FunctionUtil.newObject(role_prfab, self.uiElemsBinder.roleNode)
end

function M:UnloadRole()
    if self.roleGo ~= nil then
        FunctionUtil.destroy(self.roleGo)
        self.roleGo = nil
    end
end

function M:GetRule()
    self.lobbyModel:getRobotMatchRule(EnumDefine.GameModeType.QingYiSeTrial, PlayerCount)
end

--订阅事件
function M:OnInitEvent()
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.lobbyBtn, self.OnLobbyBtnClick)
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.ruleTipsBtn, self.OnRuleTipsBtnClick)

    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.playBtn, self.OnPlayBtnClick)
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.settingBtn, self.OnSettingBtnClick)

    Event.AddSelfListener(self, NetEvt.getRobotMatchRule, self.OnGetRobotMatchRule)
    Event.AddSelfListener(self, NetEvt.updateRobotMatchRule, self.OnUpdateRobotMatchRule)
end

function M:OnClickClose()
    UIHelper.ShowView(UIViewDef.LeisureGames)
    self:Close()
end

function M:OnLobbyBtnClick()
    self:Close()
    UIHelper.HideView(UIViewDef.LeisureGames)
end

function M:OnRuleTipsBtnClick()
    UIHelper.ShowView(UIViewDef.TwoPlayerGameTip)
end

function M:OnPlayBtnClick()
    if not self.rule then
        return
    end

    self.lobbyModel:createAndStartRobotMatch(EnumDefine.GameModeType.QingYiSeTrial, self.rule)
end

function M:OnSettingBtnClick()
    UIHelper.ShowView(UIViewDef.LeisureQingYiSeTrialSetting, self.rule)
end

function M:OnGetRobotMatchRule(data, req_data)
    -- 处理服务器收到为空字典的问题
    if #data.orderPoints == 0 then
        data.orderPoints = json.EMPTY_ARRAY
    end
    self.rule = data
end

function M:OnUpdateRobotMatchRule()
    self:GetRule()
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
end

--界面销毁
function M:OnDestroy()
    self:UnloadRole()

    if self.prefabLoader ~= nil then
        self.prefabLoader:UnLoadAll()
        self.prefabLoader = nil
    end
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M
