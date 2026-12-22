-- 私人桌子组件
local PrivateTableComponent = class()

function PrivateTableComponent:Init(owner)
    self.componentOwner = owner
end

function PrivateTableComponent:OnInitEvent()
    Event.AddSelfListener(self, NetEvt.s2c_sync_private_table_expire_time, self.OnNetEvtS2CSyncExpireTime)
end

function PrivateTableComponent:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function PrivateTableComponent:Release()
    self.componentOwner = nil
end

-- 续租弹框时间条件配置
local rerent_msgbox_config = {
    {min = 30, max = 90},
    {min = 270, max = 330}
}

function PrivateTableComponent:OnNetEvtS2CSyncExpireTime(left_time)
    local tmpPlayerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    local tmpCreatorUID = GameModules.ModelMgr:GetModel(EModelType.GameRoom):GetPrivateTableCreatorUID()

    if tmpPlayerModel:GetUserID() ~= tmpCreatorUID then
        return
    end

    local tmpIsTips = false

    for i, v in ipairs(rerent_msgbox_config) do
        if v.min <= left_time and left_time <= v.max then
            tmpIsTips = true
            break
        end
    end

    if tmpIsTips then
        UIHelper.ShowView(UIViewDef.PrivateRoomRenew)
    end
end

return PrivateTableComponent