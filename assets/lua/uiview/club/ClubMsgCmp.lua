
local SimpleListView   = require "UIView.Common.SimpleListView"
local TimerTable       = require "Common/TimerTable"
local M           = class()

function M:ctor(go,uiResLoaderCmptCache,parent)
    self.go                   = go
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.parent               = parent
    self.elemsBinder          = CommonHelper.GetUIElemBinder(self.go)
    self.playerModel          = GameModules.ModelMgr:GetModel(EModelType.Player)
    self.bagpackModel         =  GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    self.msg_list_view      = nil
    self.role_id              = 0
    self.role_data            = nil
    self.grayMaterial         = self.elemsBinder.gray.material
    self.normalMaterial       = nil
    self.last_send_time       = 0
    self.timerTable           = nil
    self.msg_list_data        = 0
    self.clean_cd             = false
    self.use_skin_id          = 0
    self.use_model            = 0
    self:Init()
    self:InitEvent()
    self:UpdateLanguage()
    self:InitData()
end

function M:Init()
    local elemsBinder = self.elemsBinder
    self.msg_list_view = SimpleListView.new(elemsBinder.content,elemsBinder.msgItem, self.OnInitMsgItem, self.OnUpdateMsgItem, self)
    self.timerTable = TimerTable.new()
end

function M:InitEvent()
    local elemsBinder = self.elemsBinder
    elemsBinder.mask.onPointEvent = function()
        self:SetActive(false)
    end
end

function M:InitData()
    self.role_id = self.playerModel:GetHallRoleID()
    self.use_skin_id = self.playerModel:GetHallSkinID()
    self.use_model = self.playerModel:GetHallModel()
    self.msg_list_data = Configuration.chat_txt_config[self.role_id]
    self.msg_list_view:UpdateListData(self.msg_list_data)
end

function M:SetActive(flag)
    self.go:SetActive(flag)  
end

function M:IsActive()
    return self.go.activeSelf
end


function M:OnInitMsgItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.go, self.OnClickMsgItem,item_info)
end

function M:OnUpdateMsgItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    local txt_key = CommonHelper.GetSoundContentName(data.role_id,self.use_skin_id,self.use_model,data.sound)
    elemsBinder.txt.text = i18NStr[txt_key]

    if self:IsCD() then
        elemsBinder.bg.material = self.grayMaterial
        elemsBinder.txt.material = self.grayMaterial
    else
        elemsBinder.bg.material = self.normalMaterial
        elemsBinder.txt.material = self.normalMaterial
    end
end

function M:IsCD()
    return os.time() - self.last_send_time < 2
end

function M:StartCD(last_send_time)
    if os.time() - self.last_send_time < 2 then
        return
    end
    self.clean_cd = false
    self.last_send_time = last_send_time
    self.timerTable:Append(function ()
        if self:IsActive() then
            self.clean_cd = true
        end
    end,2,1)
end

function M:OnClickMsgItem(go,item_info)
    if self:IsCD() then
        CommonHelper.ShowTips(i18NStr.Club_Info_Chat_Error_2)
        return
    end
    local data = item_info.data
    Event.Brocast(InternalEvt.club_msg_send_text,data.sound,self.role_id,self.use_skin_id,self.use_model)
    self:SetActive(false)
end

function M:UpdateLanguage()

end

function M:Destroy()

    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    Event.RemoveSelfListener(self)
end

return M