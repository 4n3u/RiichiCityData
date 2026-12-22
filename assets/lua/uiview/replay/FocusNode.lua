
local M = class()

function M:ctor(go,parent)
    self.go = go
    self.parent = parent
    self.elemsBinder = CommonHelper.GetUIElemBinder(self.go)
    self.mainCamera = nil
    self.lockCamera = nil
    self.uiCamera = nil
    self.gameTable = nil
    self.enter_room_data = nil
    self.is_active = false
    self.name_key = nil
    self.fouce_info = nil
end

function M:Init(mainCamera,lockCamera,uiCamera,gameTable,enter_room_data)
    self.mainCamera = mainCamera
    self.lockCamera = lockCamera
    self.uiCamera = uiCamera
    self.gameTable = gameTable
    self.enter_room_data = enter_room_data
    self:UpdateLanguage()
end

function M:SetName(name)
    self.name_key = name
    local elemsBinder = self.elemsBinder
    if elemsBinder.name then
        elemsBinder.name.text = self.name_key
    end
end

--获取player
function M:GetPlayer(user_id)
    if self.enter_room_data == nil then
        return
    end
    local game = self.game
    local gameTable = self.gameTable
    local room_data = self.enter_room_data
    local pos_at = 1
    for k,v in pairs(room_data.players) do
        if v.user.user_id == user_id then
            pos_at = v.position_at
            break
        end
    end
    local player = gameTable:GetPlayer(pos_at + 1)
    return player
end

--获取玩家的手牌坐标
function M:GetPlayerHandCardPos(user_id,card_flag,card_pos)
    local player = self:GetPlayer(user_id)
    if player == nil then
        return
    end
    local pos = player:GetRealCardPos(card_flag,card_pos)
    if pos == nil then
        return
    end
    local lockCamera = self.lockCamera
    local uiCamera = self.uiCamera
    local size = lockCamera.rect
    local screenPos = lockCamera:WorldToScreenPoint(pos)
    local worldPos = uiCamera:ScreenToWorldPoint(screenPos)
    return worldPos
end

function M:SetActive(flag)
    self.go:SetActive(flag)
    self.is_active = flag
    if not flag then
        self.fouce_info = nil
    end
end

function M:SetScale(scale)

    self.go.transform.localScale = Vector3.New(scale,scale,scale)
end

function M:FocusHandCard(user_id,card_flag,card_pos)
    local w_pos = self:GetPlayerHandCardPos(user_id,card_flag,card_pos)
    if w_pos then
        w_pos.y = w_pos.y  --offset
        self.go.transform.position = w_pos
        self:SetActive(true)
        self.fouce_info = {card_flag = card_flag,user_id = user_id,card_pos = card_pos}
        return true
    end
    self:SetActive(false)
    return false
end

function M:SetRcValue(val)
    local elemsBinder = self.elemsBinder
    elemsBinder.recVal.text = val
end

function M:GetIsActive()
    return self.is_active
end

function M:Refresh()
    if self.is_active == false then
        return
    end
    if self.fouce_info then
        local info = self.fouce_info
        self:FocusHandCard(info.user_id,info.card_flag,info.card_pos)
    end
end

function M:UpdateLanguage()

end

function M:Destroy()

end



return M