local UIViewBase = require "Modules/UIView/UIViewBase"
local HallViewCC = class(UIViewBase)


function HallViewCC:OnInit(go)
    local tmpUIElemsBinder = self.uiElemsBinder
    
    UIHelper.InitAnimBtn(self, tmpUIElemsBinder.ratioModeGo, self.OnClickRatioModeBtn)
    UIHelper.InitAnimBtn(self, tmpUIElemsBinder.smallGameGo, self.OnClickSmallGameBtn)
    UIHelper.InitAnimBtn(self, tmpUIElemsBinder.matchGo, self.OnClickMatchBtn)
    UIHelper.InitAnimBtn(self, tmpUIElemsBinder.soulModeGo, self.OnClickSoulModeBtn)
end

function HallViewCC:OnInitChildView()
end

function HallViewCC:OnInitEvent()
end

function HallViewCC:OnShow()
end

function HallViewCC:OnClose()
end

function HallViewCC:OnUnInitEvent()
end

function HallViewCC:OnDestroy()
end



function HallViewCC:OnClickSmallGameBtn()
    --CommonHelper.ShowTips(i18NStr.HALL_FUNC_NO_OPEN)
    UIHelper.ShowView(UIViewDef.Shop)
end

function HallViewCC:OnClickGuildBtn()
    CommonHelper.ShowTips(i18NStr.HALL_FUNC_NO_OPEN)
end

function HallViewCC:OnClickMatchBtn()
    --CommonHelper.ShowTips(i18NStr.HALL_FUNC_NO_OPEN)
    --进入boss房
    local roomListMode = GameModules.ModelMgr:GetModel(EModelType.RoomList)
    local roomID = 6
    local tmpRoomData = roomListMode:GetRoomInfoByID(roomID)

    if not tmpRoomData or not tmpRoomData.unlocked then
        CommonHelper.ShowTips("未解锁")
        return
    end

    local tmpSucceed = CommonHelper.CheckEnterRoomCondition(roomID)
    if tmpSucceed then
        GameModules.ModelMgr:GetModel(EModelType.GameRoom):ReqRoomSignUp(roomID)
    end
end

function HallViewCC:OnClickSoulModeBtn()
    UIHelper.ShowView(UIViewDef.SoulRoomList)
end

function HallViewCC:OnClickRatioModeBtn()
    UIHelper.ShowView(UIViewDef.NormalRoomList)
end

return HallViewCC