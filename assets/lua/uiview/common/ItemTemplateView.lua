local variablebinder_type = typeof(Variables.VariableBinder)
local get_component_func = UnityEngine.GameObject.GetComponent
local SpriteLoader = require "Modules/Resource/SpriteLoader"
local item_config = Configuration.item
local ItemTemplateView = class()

function ItemTemplateView:Init(itemGo)
    local tmpVarBinder = get_component_func(itemGo, variablebinder_type)

    if tmpVarBinder ~= nil then
        self.uiElemsBinder = tmpVarBinder:GetLuaTable()
    end

    self.sprLoader = SpriteLoader.new()
end

function ItemTemplateView:Refresh(prop)
    if not prop then
        return
    end

    self:RefreshEx(prop.id, prop.quantity)
end

function ItemTemplateView:RefreshEx(id, quantity)
    local tmpUIElems = self.uiElemsBinder

    if tmpUIElems.countText then
        tmpUIElems.countText.text = FormatUtil.NumberFormat(quantity)
    end
    
    local tmpCfg = item_config[id]
    if tmpCfg == nil then
        logError("item_cfg is nil id = %s", id)
    end

    if tmpUIElems.nameText then
        tmpUIElems.nameText.text = tmpCfg.name
    end
    
    if tmpUIElems.iconImg then
        CommonHelper.SetSpriteByURL(tmpUIElems.iconImg, nil)
    
        if ItemHelper.IsLocalIcon(tmpCfg) then
            tmpUIElems.iconImg.sprite = self.sprLoader:Load(EResType.Icon_Item, tmpCfg.icon)
        else
            CommonHelper.SetSpriteByURL(tmpUIElems.iconImg, tmpCfg.icon)
        end
    end

    if tmpUIElems.bindGo then
        tmpUIElems.bindGo:SetActive(tmpCfg.bindState == 1)
    end

    if tmpUIElems.nameXcountText then
        tmpUIElems.nameXcountText.text = string.format("%s x%d", tmpCfg.name, quantity)
    end

    if tmpUIElems.timeGo then
        tmpUIElems.timeGo:SetActive(false)
    end

    if tmpUIElems.time2Go then
        tmpUIElems.time2Go:SetActive(false)
    end

    if tmpUIElems.selectedGo then
        tmpUIElems.selectedGo:SetActive(false)
    end
end

function ItemTemplateView:SetTime(sec)
    local day = math.max(0, math.floor(sec / (3600 * 24)))
    local hour = math.max(0, math.floor(sec / 3600) % 24)
    local min = math.max(0, math.floor(sec / 60) % 60)
    local sec = math.max(0, math.floor(sec % 60))
    local tmpTimeStr

    if day > 30 then
        tmpTimeStr = "限时"
    elseif day > 0 then
        tmpTimeStr = day .. "日"
    elseif hour > 0 then
        tmpTimeStr = hour .. "时"
    elseif min > 0 then
        tmpTimeStr = "1时"
    elseif sec > 0 then
        tmpTimeStr = "1时"
    end

    local tmpIsShowTime1 = false
    local tmpIsShowTime2 = false

    if tmpTimeStr then
        self.uiElemsBinder.timeText.text = tmpTimeStr
        self.uiElemsBinder.time2Text.text = tmpTimeStr
        tmpIsShowTime1 = not self.uiElemsBinder.bindGo.activeSelf
        tmpIsShowTime2 = self.uiElemsBinder.bindGo.activeSelf
    end

    self.uiElemsBinder.timeGo:SetActive(tmpIsShowTime1)
    self.uiElemsBinder.time2Go:SetActive(tmpIsShowTime2)
end

function ItemTemplateView:Release()
    self.sprLoader:UnLoadAll()
end

function ItemTemplateView:SetActive(active)
    self.uiElemsBinder.itemGo:SetActive(active)
end

function ItemTemplateView:GetItemGo()
    return self.uiElemsBinder.itemGo
end

return ItemTemplateView