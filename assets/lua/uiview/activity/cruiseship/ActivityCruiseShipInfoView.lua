--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2023/6/26 10:28:37
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local SimpleListView = require "UIView.Common.SimpleListView"
local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.cruiseShipModel = GameModules.ModelMgr:GetModel(EModelType.CruiseShipModel)
    self.bingo_list_view = SimpleListView.new(uiElemsBinder.content, uiElemsBinder.item, self.OnInitItem, self.OnUpdateItem, self)
    self.show_list = {}
end

function M:OnShow(reward_list)
    --轉換
    local show_list = {}
    local page_idx = 1
    for idx,v in pairs(reward_list or {}) do
        if show_list[page_idx] == nil then
            show_list[page_idx] = {}
        end
        if idx <= page_idx * 8 then
            table.insert(show_list[page_idx],v)
            if idx == page_idx * 8 then
                page_idx = page_idx + 1
            end
        end
    end
    self.show_list = show_list 
    self.bingo_list_view:UpdateListData(show_list)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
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

---------------------------------------------------------------------
function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnInitItem(item_info)
    local elemsBinder = item_info.elemsBinder
    item_info.goodsEle = {}
    for idx,go in pairs(elemsBinder.reward_list or {}) do
        local ele = CommonHelper.GetUIElemBinder(go)
        table.insert(item_info.goodsEle,ele)
        UITools.AddSelfClickHandle(self, go, self.OnClickGoods,item_info,idx)
    end
end

function M:OnUpdateItem(item_info, data, data_idx)
    local goodsEle = item_info.goodsEle
    for idx,item in pairs(data or {}) do
        local award = item.award
        if award then
            local id = award.itemId
            local cfg = Configuration.item_config[id]
            if cfg then
                local ele = goodsEle[idx]
                local is_avatar = cfg.type == EnumDefine.ItemType.AvatarFrame
                ele.icon.gameObject:SetActive(not is_avatar)
                ele.avatarFrame:SetActive(is_avatar)
                if is_avatar then    
                    CommonHelper.SetAvatarFrame(id,ele.avatarFrame)
                else
                    ele.icon.sprite =  self.uiResLoaderCmptCache:LoadItem(cfg.icon)
                end
                ele.numTxt.text = award.count
                ele.done:SetActive(item.received)
            end
        end
    end
end

function M:OnClickGoods(go,item_info,idx)
    local data = item_info.data[idx]
    if data == nil then
        return 
    end
    local id = data.award.itemId
    local num = data.award.count
    UIHelper.ShowView(UIViewDef.ItemTips, {itemID = id, num = num == nil and 1 or num}, go.transform.position)
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.title.text = i18NStr.act_goldship_btn_rewards
    uiElemsBinder.subTitle.text = ""
    for idx, page in pairs(uiElemsBinder.pages or {}) do
        page.text = string.format(i18NStr.act_goldship_title_cards,idx)
    end

end

return M
