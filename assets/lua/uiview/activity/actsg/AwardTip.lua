local TimerTable   = require "Common/TimerTable"
local M            = class()
local cache_vec3   = Vector3.New(0, 0, 0)

local TipType = {
    Role = 1,
    Msg = 2,
    Goods = 3,
}

function M:ctor(go,uiResLoaderCmptCache,parent)
    self.go                   = go
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.parent               = parent
    self.elemsBinder          = CommonHelper.GetUIElemBinder(go)
    self.roleBinder           = nil
    self.msgBinder            = nil
    self.goodsBinder          = nil
    self.data                 = nil
    self.cur_tip_type         = nil
    self.cur_go               = nil
    self.timerTable           = nil
    self.showTimer            = nil
    self.lastBinder           = nil
    self:Init()
end

function M:Init()
    self.timerTable = TimerTable.new()
    local elemsBinder = self.elemsBinder
    self.roleBinder = CommonHelper.GetUIElemBinder(elemsBinder.tipNode1)
    self.msgBinder = CommonHelper.GetUIElemBinder(elemsBinder.tipNode2)
    self.goodsBinder = CommonHelper.GetUIElemBinder(elemsBinder.tipNode3)
end

function M:Trigger(tip_type,data)
    local item = {tip_type = tip_type,data = data}
    self:PopMsg(item)
end

function M:PopMsg(item)

    local PopTime = 3

    self.roleBinder.go:SetActive(false)
    self.msgBinder.go:SetActive(false)
    self.goodsBinder.go:SetActive(false)

    if item == nil then
        return
    end
    local tip_type = item.tip_type
    local data = item.data
    self.data = data
    self.cur_tip_type = tip_type

    if tip_type == TipType.Role then
        self.roleBinder.go:SetActive(true)
        self.roleBinder.content.text = i18NStr[data.content]
        self.roleBinder.head.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ActivitySgWalking",data.icon)
        PopTime = data.time 
        self.lastBinder = self.roleBinder
    end

    if tip_type == TipType.Msg then
        self.msgBinder.go:SetActive(true)
        self.msgBinder.content.text = i18NStr[data.content]
        PopTime = data.time
        self.lastBinder = self.msgBinder
    end

    if tip_type == TipType.Goods then
        self.goodsBinder.go:SetActive(true)
        local goodsBinder = self.goodsBinder
        local item_cfg = Configuration.item_config[data.itemId]
        if item_cfg then
            goodsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
            local item_type = item_cfg.type
            if item_type == EnumDefine.ItemType.Tablecloth then
                goodsBinder.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
            elseif item_type == EnumDefine.ItemType.SpecialEffect then
                goodsBinder.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
            elseif item_type == EnumDefine.ItemType.SceneEffect or item_type == EnumDefine.ItemType.HallBg then
                goodsBinder.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
            elseif item_type == EnumDefine.ItemType.AvatarFrame then
                --头像框
                goodsBinder.avatar:SetActive(true)
                goodsBinder.icon.gameObject:SetActive(false)
                CommonHelper.SetAvatarFrame(data.itemId,goodsBinder.avatar.transform)
            else
                goodsBinder.icon.transform.localScale = cache_vec3:Set(0.7, 0.7, 0.7)
            end
            goodsBinder.iconFrame.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.CommonWidget, item_cfg.frame)
            goodsBinder.icon:SetNativeSize()
            goodsBinder.num.text = data.num or 1
            goodsBinder.content.text = string.format("%s x %s",item_cfg.name,data.num or 1)
            goodsBinder.locked:SetActive(item_cfg.is_lock == 1)
            self.lastBinder = self.goodsBinder
        end
    end

    self:StopShowTimer()
    if self.lastBinder then
        self.lastBinder.aniamtor:Play("")
        self.lastBinder.aniamtor:Play("TipNode1_open")
    end

    self.showTimer = self.timerTable:Append(function ()
        if self.lastBinder then
            self.lastBinder.aniamtor:Play("")
            self.lastBinder.aniamtor:Play("TipNode1_close")
        end
        self:PopMsg(nil)
    end,PopTime,1)
end

function M:SetActive(flag)
    self.go:SetActive(flag)
end

function M:Destroy() 
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    self:StopShowTimer()
end

function M:StopShowTimer()
    if self.showTimer then
        self.showTimer:Stop()
        self.showTimer = nil
    end
end


function M:UpdateLanguage()

end

return M