local UIViewBase = require "Modules/UIView/UIViewBase"
local SimpleListView = require "UIView/Common/SimpleListView"

local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type TransformerCardModel
    self.transformerCardModel = GameModules.ModelMgr:GetModel(EModelType.TransformerCardModel)

    self.tipsItemInfo = {
        [EnumDefine.TransformerCardTipsType.Event] = {
            itemGo = self.uiElemsBinder.eventDescTips,
            initFunc = self.InitEventDescTips,
            updateFunc = self.UpdateEventDescTips,
        },
        [EnumDefine.TransformerCardTipsType.Card] = {
            itemGo = self.uiElemsBinder.cardEffectTips,
            initFunc = self.InitCardEffectTips,
            updateFunc = self.UpdateCardEffectTips,
        },
        [EnumDefine.TransformerCardTipsType.Yi] = {
            itemGo = self.uiElemsBinder.yiDescTips,
            initFunc = self.InitYiDescTips,
            updateFunc = self.UpdateYiDescTips,
        },
    }

    for k, v in pairs(self.tipsItemInfo) do
        v.elemsBinder = CommonHelper.GetUIElemBinder(v.itemGo)
        if v.initFunc then
            v.initFunc(self, v)
        end
    end
end

function M:InitEventDescTips(itemInfo)
    local elemsBinder = itemInfo.elemsBinder
    itemInfo.cardEventListView = SimpleListView.new(elemsBinder.cardEventListView, elemsBinder.cardEventItem, nil, self.OnUpdateCardEffectItem, self)
end

function M:InitCardEffectTips(itemInfo)
    local elemsBinder = itemInfo.elemsBinder
    itemInfo.cardEffectListView = SimpleListView.new(elemsBinder.cardEffectListView, elemsBinder.cardEffectItem, nil, self.OnUpdateCardEffectItem, self)
end

function M:OnUpdateCardEffectItem(itemInfo, data, index)
    local elemsBinder = itemInfo.elemsBinder
    elemsBinder.cardTitleText.text = self.transformerCardModel:GetLanguage("t_tile_name_" .. data)
    elemsBinder.cardDescText.text = self.transformerCardModel:GetLanguage("t_tile_des_" .. data)
end

function M:InitYiDescTips(itemInfo)
end

function M:OnShow(go, tipsType, args, offset)
    self.tipsType = tipsType

    for k, v in pairs(self.tipsItemInfo) do
        v.itemGo:SetActive(k == tipsType)
    end

    local itemInfo = self.tipsItemInfo[tipsType]
    if not itemInfo then
        return
    end

    local tipsTransform = itemInfo.itemGo.transform
    tipsTransform.position = go.transform.position
    if offset then
        tipsTransform.localPosition = tipsTransform.localPosition + Vector3(offset.x, offset.y, 0)
    end

    if itemInfo.updateFunc then
        itemInfo.updateFunc(self, itemInfo, args)
    end
end

function M:UpdateEventDescTips(itemInfo, args)
    local elemsBinder = itemInfo.elemsBinder
    local idList = {}
    for v in string.gmatch(args.desc, "<effect=%d+>") do
        table.insert(idList, string.match(v, "%d+"))
    end
    local tarDesc = args.desc
    if #idList > 0 then
        for i, v in pairs(idList) do
            local key = "t_tile_name_" .. v
            tarDesc = string.gsub(tarDesc, string.format("<effect=%s>", v), string.format("<color=#C052D6>%s</color>", self.transformerCardModel:GetLanguage(key)))
        end
    end
    elemsBinder.eventTitleText.text = args.title
    elemsBinder.eventDescText.text = tarDesc
    itemInfo.cardEventListView:UpdateListData(idList)
end

function M:UpdateCardEffectTips(itemInfo, args)
    local cardInfo = args.cardInfo
    local effects = {}
    if cardInfo.singleEffect > 0 then
        table.insert(effects, cardInfo.singleEffect)
    end
    if #cardInfo.multiEffect > 1 then
        table.insert(effects, 103)
    else
        table.insert(effects, cardInfo.multiEffect[1])
    end
    itemInfo.cardEffectListView:UpdateListData(effects)
end

function M:UpdateYiDescTips(itemInfo, args)
    local elemsBinder = itemInfo.elemsBinder
    elemsBinder.lvText.text = "Lv." .. args.level
    elemsBinder.scoreText.text = args.score
    elemsBinder.yiDescText.text = args.desc
end

--订阅事件
function M:OnInitEvent()
    if not self.transformerCardModel.isPcPlatform then
        self.uiElemsBinder.eventReaycastFilter.onPointEvent = function()
            self:Close()
        end
    end
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M
