--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2024/12/11 10:48:42
    Comment: 
]]
local UIViewBase     = require "Modules/UIView/UIViewBase"
local SimpleListView = require "UIView.Common.SimpleListView"
local M              = class(UIViewBase)


function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.shop_list_view = SimpleListView.new(uiElemsBinder.content, uiElemsBinder.item, self.InitItem, self.OnUpdateItem, self)  
    self.dreamFoxModel = GameModules.ModelMgr:GetModel(EModelType.DreamFoxModel)
    self.buy_attr_list = {}
    self.call_back = nil
    self.datas = {}
    self.select_idx = 1
    self.total_num = 0
end

function M:OnShow(shop_addition_list,call_back)
    self.call_back = call_back
    local cfgs = RogueLikeHelper.GetShopAttrClassFly()
    for k,v in pairs(cfgs or {}) do
        self.buy_attr_list[v.id] = { level = 0 ,addition = 0 ,id = v.id}
    end
    --覆蓋
    for k,v in pairs(shop_addition_list or {}) do
        self.buy_attr_list[v.id].level = v.level
        self.buy_attr_list[v.id].addition = v.addition
    end
    --游戏数据
    local gameinfo_data = self.dreamFoxModel:GetGameInfoData()
    if gameinfo_data == nil then
        return
    end
    --货币数量
    self.total_num = gameinfo_data.coins or 0
    self.datas = cfgs
    self.shop_list_view:UpdateListData(cfgs)
    self:RefreshInfoDisplay()
    self:RefreshCurrency()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.resetBtn, self.OnClickReset)
    UITools.AddSelfClickHandle(self, uiElemsBinder.currencyBg, self.OnClickCurrencyBg)
    
    Event.AddSelfListener(self, NetEvt.anniversary3GameBuyAttr, self.OnAnniversary3GameBuyAttr)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:InitItem(item_info)

    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.go, self.OnClickItemInfo, item_info)
    UITools.AddSelfClickHandle(self, elemsBinder.priceBg, self.OnClickBuyItem, item_info)
end

function M:OnUpdateItem(item_info, data, data_idx)

    local elemsBinder = item_info.elemsBinder
    local sm = RogueLikeHelper.GetAttrSm(data.id)
    if sm then
        elemsBinder.name.text = i18NStr[sm.name]
        elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadRogueLikeAttrIcon(data.id)
        local max_lv = #data.list

        for i = 1,#elemsBinder.lvs do
            local go = elemsBinder.lvs[i]
            if i > max_lv then
                go:SetActive(false)
            else
                go:SetActive(true)
            end
        end

        local cur_lv = self.buy_attr_list[data.id].level or 0
        if max_lv >= 15 then
            elemsBinder.layout:SetActive(false)
            elemsBinder.curLevel.text = string.format("Level %s",cur_lv)
  
        else
            elemsBinder.layout:SetActive(true)
            elemsBinder.curLevel.text = ""
            for i = 1,max_lv do
                local inner = elemsBinder.ats[i]
                if cur_lv >= i then
                    inner:SetActive(true)
                else
                    inner:SetActive(false)
                end
            end
        end

        if cur_lv >= max_lv then
            elemsBinder.priceBg:SetActive(false)
            elemsBinder.maxLevel.text = "MAX"
        else
            local cfg = data.list[cur_lv + 1]
            elemsBinder.priceBg:SetActive(true)
            elemsBinder.price.text = cfg.cost
            if self.total_num >= cfg.cost then
                elemsBinder.price.color = Color.New(155 / 255,163 / 255,200 / 255,1)
            else
                elemsBinder.price.color = Color.New(187 / 255,87 / 255,139 / 255,1)
            end
            elemsBinder.maxLevel.text = ""
        end

        if self.select_idx == data_idx then
            elemsBinder.select:SetActive(true)
        else
            elemsBinder.select:SetActive(false)
        end
    end
end

function M:RefreshInfoDisplay()
    local uiElemsBinder = self.uiElemsBinder
    local data = self.datas[self.select_idx]
    local cur_lv = self.buy_attr_list[data.id].level or 0
    local check_lv = math.min(cur_lv + 1,#data.list)
    local cfg = data.list[check_lv]
    local sm = RogueLikeHelper.GetAttrSm(data.id)
    local cur_cfg = data.list[cur_lv]
    local max_level = #data.list
    if cur_lv >= max_level then
        uiElemsBinder.nextIcon:SetActive(false)
        uiElemsBinder.newVal.text = ""
    else
        if cfg then
            uiElemsBinder.nextIcon:SetActive(true)

            if data.id == 4  then
                uiElemsBinder.newVal.text =string.format("+%s", (cfg.addition))
            elseif data.id == 2 or data.id == 9  or data.id == 14 then
                uiElemsBinder.newVal.text =string.format("+%s", math.floor(cfg.addition))
            else
                uiElemsBinder.newVal.text =string.format("+%s",cfg.addition * 100).."%"
            end
        else
            uiElemsBinder.nextIcon:SetActive(false)
            uiElemsBinder.newVal.text = ""
        end
    end

    if sm then
        uiElemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadRogueLikeAttrIcon(data.id)
        uiElemsBinder.addIcon.sprite = self.uiResLoaderCmptCache:LoadRogueLikeAttrIcon(data.id)
        uiElemsBinder.name.text = i18NStr[sm.name]
        uiElemsBinder.desc.text = i18NStr[sm.desc]
        if cur_cfg then

            if data.id == 4 then
                uiElemsBinder.addVal.text = string.format("+%s",(cur_cfg.addition))
            elseif  data.id == 2 or data.id == 9  or data.id == 14  then
                uiElemsBinder.addVal.text = string.format("+%s",math.floor(cur_cfg.addition))
            else
                uiElemsBinder.addVal.text = string.format("+%s",cur_cfg.addition * 100).."%"
            end
        else
            if data.id == 2 or data.id == 4 or data.id == 9  or data.id == 14 then
                uiElemsBinder.addVal.text = "0"
            else
                uiElemsBinder.addVal.text = "0%"
            end
          
        end
    end
end

function M:RefreshCurrency()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.currencyNum.text = self.total_num
    self.shop_list_view:ReloadDatas()
end

function M:OnClickBuyItem(go,item_info)

    if self.select_idx ~= item_info.data_idx then
        self.select_idx = item_info.data_idx
        self.shop_list_view:ReloadDatas()
        self:RefreshInfoDisplay()
    end

    local data = item_info.data
    CommonHelper.GameFlowLog("activity_3rd_game_attribute_click",data.id)
    local orgin = self.buy_attr_list[data.id].level
    local next_lv = orgin + 1
    local cfg = data.list[next_lv]
    if self.total_num >= cfg.cost then
        self.buy_attr_list[data.id].level = next_lv
        self.buy_attr_list[data.id].addition = cfg.addition
        self:RefreshInfoDisplay()
        self.total_num = self.total_num - cfg.cost
    end
    self:RefreshCurrency()
end

function M:OnAnniversary3GameBuyAttr()

    local game_info_data = self.dreamFoxModel:GetGameInfoData()
    if game_info_data == nil then
        return
    end
    self.total_num = game_info_data.coins
    self:RefreshCurrency()
end

function M:OnClickItemInfo(go,item_info)
    local data = item_info.data
    self.select_idx = item_info.data_idx
    self.shop_list_view:ReloadDatas()
    self:RefreshInfoDisplay()
end

function M:OnClickClose()
    if self.call_back then
        local send_net = {}
        for k,v in pairs(self.buy_attr_list or {}) do
            if v.level > 0 then
                local item = {id =  v.id,level = v.level}
                table.insert(send_net,item)
            end
        end
        if #send_net > 0 then
            self.dreamFoxModel:anniversary3GameBuyAttr(false,send_net)  
        end
        self.call_back(self.buy_attr_list)
    end
    self:Close()
end

function M:OnClickReset()
    for k,v in pairs(self.buy_attr_list or {}) do
        v.level = 0
        v.addition = 0
    end
    self.dreamFoxModel:anniversary3GameBuyAttr(true,nil)  
    self:RefreshInfoDisplay()
    self:RefreshCurrency()
end

function M:OnClickCurrencyBg(go)
    local pos = go.transform.position
    pos.y = pos.y - 0.05
    UIHelper.ShowView(UIViewDef.RTDirectTips, i18NStr.activity_3anniv_game_item_explain_002, pos)
end

function M:OnClose()

end

--界面销毁
function M:OnDestroy()

end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.title.text = i18NStr.act_3anniv_game_tips_045
    uiElemsBinder.resetTxt.text = i18NStr.act_3anniv_game_btn_011
end

return M
