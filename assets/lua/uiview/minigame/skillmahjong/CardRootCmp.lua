--ins CardRootCmp
local SimpleListView = require "UIView.Common.SimpleListView"
local M              = class()

function M:ctor(go,uiResLoaderCmptCache,parent)
    self.go                   = go
    self.parent               = parent
    self.transform            = go.transform
    self.elemsBinder          = CommonHelper.GetUIElemBinder(self.go)
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.skillMahjongModel    = GameModules.ModelMgr:GetModel(EModelType.SkillMahjongModel)
    self.list_view            = nil
    self:Init()
    self:InitEvent()
    self:UpdateLanguage()
end

function M:Init()
    local elemsBinder = self.elemsBinder
    self.list_view = SimpleListView.new(elemsBinder.content, elemsBinder.cardItem, self.OnInitCardItem, self.OnUpdateCardItem, self)
end

function M:InitEvent()
    local elemsBinder = self.elemsBinder

end

function M:SetActive(flag)
    self.go:SetActive(flag)
end

function M:OnInitCardItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.go, self.OnClickCardItem, item_info)
end

function M:OnUpdateCardItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder

end

function M:OnClickCardItem(go,item_info)
    
end

function M:Destroy() 

end

function M:UpdateLanguage()
    local elemsBinder = self.elemsBinder

end

return M
