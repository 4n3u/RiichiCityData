--ins ItemRootCmp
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
    self.select_id            = nil
    self:Init()
    self:InitEvent()
    self:UpdateLanguage()
end

function M:Init()
    local elemsBinder = self.elemsBinder
    self.list_view = SimpleListView.new(elemsBinder.content, elemsBinder.gridItem, self.OnInitGridItem, self.OnUpdateGridItem, self)
end

function M:InitEvent()
    local elemsBinder = self.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.shopBtn, self.OnClickShop)
end

function M:SetActive(flag)
    self.go:SetActive(flag)
end

function M:OnInitGridItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.go, self.OnClickGridItem, item_info)
end

function M:OnUpdateGridItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    local is_empty = false
    if is_empty then
        elemsBinder.notEmpty:SetActive(false)
        elemsBinder.empty:SetActive(true)
    else
        elemsBinder.notEmpty:SetActive(true)
        elemsBinder.empty:SetActive(false)
        elemsBinder.frame.sprite = nil
        elemsBinder.icon.sprite = nil
        elemsBinder.name.text = ""
        elemsBinder.select:SetActive(false)
    end
end

function M:OnClickGridItem(go,item_info)

end

function M:OnClickShop()
    log("do something")
end

function M:Destroy() 

end

function M:UpdateLanguage()
    local elemsBinder = self.elemsBinder
    elemsBinder.shopName.text = i18NStr.act_4anniv_game_shop_btn_002
end

return M
