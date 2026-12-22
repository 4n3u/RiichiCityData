--台麻 花的表现
local M = class()

local feng_2_spr = {
    [1] = "bao_changfeng_dong",
    [2] = "bao_changfeng_nan",
    [3] = "bao_changfeng_xi",
    [4] = "bao_changfeng_bei"
}


function M:ctor(go,uiResLoaderCmptCache,parent)
    self.go                   = go
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.parent               = parent
    self.elemsBinder          = CommonHelper.GetUIElemBinder(self.go)
    self.display_data         = nil
    self.cards                = nil
    self:Init()
    self:InitEvent()
    self:UpdateLanguage()
end

function M:Init()

end

function M:InitEvent()

end

function M:SetDisplay(feng_idx,datas)
    local elemsBinder = self.elemsBinder
    self.display_data = datas
    --做表现
    for idx, go in pairs(elemsBinder.cards or {}) do
        local flag = datas[idx]
        if flag then
            go:SetActive(true)
            UIHelper.ShowCardFlag(go, flag, self.uiResLoaderCmptCache)
        else
            go:SetActive(false)
        end
    end
    local feng_spr = LocalizationUtil.GetLanSprite(feng_2_spr[feng_idx], "TaiwanTable", self.uiResLoaderCmptCache)
    elemsBinder.feng.sprite = feng_spr
end

function M:SetActive(flag)
    self.go:SetActive(flag)
end

function M:UpdateLanguage()

    local elemsBinder = self.elemsBinder
    elemsBinder.name.text = i18NStr.TAI_MAHJONG_END_FLOWER
end

function M:Destroy()
  
end

return M