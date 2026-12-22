--[[
    Copyright(c) LanwuGame
    Creator     : zhuoyin
    Date        : 2020/10/7 20:18:52
    Comment: 通用的物品选择界面
]]
--local TimerTable = require "Common/TimerTable"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
local SpriteLoader = require "Modules/Resource/SpriteLoader"
local SimpleListView = require "UIView/Common/SimpleListView"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

function M:ctor()
    -- self.ObjName = "ChooseItemPanel"
    -- self.ViewLayer = UILAYER.MIDLE
end

function M:OnInit(viewGo)
    --self.uiElems = {}
end

function M:OnShow(datas, cb_fun, handler)
    --self.uiDatas = {}
    --self.timerTable = TimerTable.new()
    self.spriteLoader = SpriteLoader.new()
    self.datas = datas
    self.cb_fun = cb_fun
    self.handler = handler
    local uiElemsBinder = self.uiElemsBinder
    self.itemListView = SimpleListView.new(uiElemsBinder.itemGo.transform.parent, uiElemsBinder.itemGo, self.OnInitItems, self.OnUpdateItems, self)
    self.itemListView:UpdateListData(self.datas)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.Close)
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
end

--取消订阅时间
function M:OnUnInitEvent()
end

function M:OnClose()
    --self.uiDatas = nil
    if self.spriteLoader ~= nil then
        self.spriteLoader:UnLoadAll()
        self.spriteLoader = nil
    end
end

--界面销毁
function M:OnDestroy()
end

function M:OnInitItems(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.iconImg.gameObject, self.OnClickItem, item_info)
end

function M:OnUpdateItems(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    item_info.data = data
    if string.find(data.icon, "http") then
        CommonHelper.SetSpriteByURL(elemsBinder.iconImg, data.icon)
    else
        elemsBinder.iconImg.sprite = self.spriteLoader:Load(EResType.Icon_Item, data.icon)
    end
    
    elemsBinder.nameTxt.text = data.name
end

function M:OnClickItem(go, item_info)
    --二次确认
    if self.cb_fun ~= nil then
        self.cb_fun(self.handler, item_info.data)
    end
    
end

return M
