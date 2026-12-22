local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    self.mormalGameModel = GameModules.ModelMgr:GetModel(EModelType.NormalGame)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
end

function M:OnShow(data)
    SoundManager.Play(EnumDefine.SoundName.AK2P_StageChange, SoundType.GameAct)

    local attackPlayer, guardPlayer

    local game = GameModules.ProceMgr:GetCurrProce():GetGame()
    local gameTable = game:GetGameTable()

    for chairID, player in pairs(gameTable.playerChairList) do
        if player:GetIsXuanGaoTing() then
            attackPlayer = game:GetPlayerDataByChairID(chairID)
        else
            guardPlayer = game:GetPlayerDataByChairID(chairID)
        end
    end

    self:UpdatePlayerInfo(attackPlayer, self.uiElemsBinder.attackRole, self.uiElemsBinder.attackNameShow, EnumDefine.NameTagLayoutType.Left)
    self:UpdatePlayerInfo(guardPlayer, self.uiElemsBinder.guardRole, self.uiElemsBinder.guardNameShow, EnumDefine.NameTagLayoutType.Right)
end

function M:UpdatePlayerInfo(playerData, roleImage, commNameShow, nameTagLayoutType)
    local user = playerData.user
    UIHelper.LoadRoleImg(user.role_id, user.skin_id, user.model, self.uiResLoaderCmptCache, roleImage, EnumDefine.ShowRolePanel.MatchingLoading)
    local nickName = CommonHelper.GetPlayerNickNameEx(EnumDefine.LiveType.Game, user, playerData.identity)
    UIHelper.SetCommNameTagShow(commNameShow, self.uiResLoaderCmptCache, nickName, user.user_tag, nameTagLayoutType)
end

--订阅事件
function M:OnInitEvent()
    self.uiElemsBinder.eventHelper.onNotArgEvent = function()
        self:Close()
    end
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    self.mormalGameModel:ReqAkStageBPrepare()
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M