---
--- 通用红点组件
--- Created by dylan.shou.
--- DateTime: 2025/7/8 14:30
---
---@class CommonRedPoint
local M          = class()


function M:ctor(path,go,parent,uiResLoaderCmptCache)
    self.go                      = go
    self.parent                  = parent
    self.uiResLoaderCmptCache    = uiResLoaderCmptCache
    self.path                    = path
    self.elemsBinder             = CommonHelper.GetUIElemBinder(self.go)
    ---@type RedTreeModel
    self.redTreeModel = GameModules.ModelMgr:GetModel(EModelType.RedTreeModel)
    self:InitEvent()
    self:OnRedChange()
end

function M:InitEvent()
    Event.AddSelfListener(self, InternalEvt.ON_RED_CHANGE, self.OnRedChange)
end

function M:IsSameGameObject(go)
    return go == self.go
end

function M:UpdateRedGo(go)
    if go ~= self.go then
        self.go = go
        self.elemsBinder             = CommonHelper.GetUIElemBinder(self.go)
        self:OnRedChange()
    end
end

--绑定点击事件
function M:OnRedChange()
    if self.go == nil or self.elemsBinder == nil then
        return
    end
    local redNode = self.redTreeModel:FindNodeByName(self.path)
    if redNode and redNode:GetRedNum() > 0 then
        self.elemsBinder.redSelfGo:SetActive(true)
        local redType = redNode:GetRedType()
        if redType then
            self.elemsBinder.redGo:SetActive(true)
            self.elemsBinder.redIcon:SetActive(redType == RedEnumDefine.RedType.Red)
            self.elemsBinder.yellowicon:SetActive(redType == RedEnumDefine.RedType.Yellow)
            self.elemsBinder.newIcon:SetActive(redType == RedEnumDefine.RedType.New)
        else
            self.elemsBinder.redGo:SetActive(false)
        end
    else
        self.elemsBinder.redGo:SetActive(false)
    end
end

function M:Destroy()
    Event.RemoveSelfListener(self)
    self.go                      = nil
    self.parent                  = nil
    self.uiResLoaderCmptCache    = nil
    self.path                    = nil
    self.elemsBinder             = nil
end

return M