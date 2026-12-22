--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2024/01/02 10:48:42
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local GoodsTrack = require "UIView/MiniGame/MemoryOfRain/GoodsTrack"

local M = class(UIViewBase)

function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.moGameModel = GameModules.ModelMgr:GetModel(EModelType.MOGameModel)
    self.can_click = true
    self.goods_track1 = GoodsTrack.new(uiElemsBinder.item1,self.uiResLoaderCmptCache,self)
    self.goods_track2 = GoodsTrack.new(uiElemsBinder.item2,self.uiResLoaderCmptCache,self)
    self.goods_track3 = GoodsTrack.new(uiElemsBinder.item3,self.uiResLoaderCmptCache,self)
    self.can_close = false
    self.activityId = nil
    self.draw_result = nil
    self.call_back = nil
end

function M:OnShow(activityId,draw_result,call_back)
    self.activityId = activityId
    self.draw_result = draw_result
    self.call_back = call_back
    self.trigger_call = false
    self:RefreshInfo()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.startBtn, self.OnClickStart)
    Event.AddSelfListener(self, InternalEvt.rainMemGameDoneGrid,self.OnRainMemGameDoneGrid)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    if self.call_back and self.trigger_call then
        self.call_back() 
    end
end

--界面销毁
function M:OnDestroy()
    self.goods_track1:Destroy()
    self.goods_track2:Destroy()
    self.goods_track3:Destroy()
end

function M:OnClickClose()
    SoundManager.PlayWithPath(EResType.Audios_mo, "mo_common", SoundType.UI)
    if not self.can_close then
        return
    end
    self:Close()
end

function M:RefreshInfo()
    local game_data = self.moGameModel:GetGameData()
    if game_data == nil then
        return
    end
    local drawItems = game_data.drawItems
    self.goods_track1:SetDatas(drawItems)
    self.goods_track2:SetDatas(drawItems)
    self.goods_track3:SetDatas(drawItems)
    --特别奖励
    local uiElemsBinder = self.uiElemsBinder
    local item_cfg = Configuration.item_config[game_data.drawSplItemId]
    if item_cfg then
        uiElemsBinder.giftIcon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
        uiElemsBinder.giftIcon:SetNativeSize()
    end
end

function M:OnClickStart()
    SoundManager.PlayWithPath(EResType.Audios_mo, "mo_common", SoundType.UI)
    if not self.can_click then
        return
    end
    self.can_click = false
    self.moGameModel:rainMemGameDoneGrid(self.activityId)
end

function M:GetDrawResult()
    local game_data = self.moGameModel:GetGameData()
    if game_data == nil then
        return
    end
    local drawItems = game_data.drawItems
    local id_1 = self.draw_result.items[1]
    local id_2 = self.draw_result.items[2]
    local id_3 = self.draw_result.items[3]
    local get_idx = function (id)
        for k,v in pairs(drawItems or {}) do
            if v == id then
                return k
            end
        end
        return 0
    end
    local idx_1 = get_idx(id_1)
    local idx_2 = get_idx(id_2)
    local idx_3 = get_idx(id_3)
    local rewards = {}
    for k,v in pairs(self.draw_result.awardList or {}) do
        local item = {itemID = v.itemId,num = v.count,category = v.category}
        table.insert(rewards,item)
    end
    return idx_1,idx_2,idx_3,rewards
end

function M:OnRainMemGameDoneGrid(data,req_data)
    local res_1,res_2,res_3,rewards = self:GetDrawResult()
  --  log("res1 = %s;res2 = %s;res3 = %s",res_1,res_2,res_3)
    self.goods_track1:Stop(res_1,function ()
        self.goods_track2:Stop(res_2,function ()
            self.goods_track3:Stop(res_3,function ()
                if #rewards > 0 then
                    CommonHelper.ShowReward(rewards,function ()
                        self.uiElemsBinder.animator:Play("close_common")
                        self:DelayClose(GameParam.NormalPopDelayTime)
                        self.trigger_call = true
                    end)
                end
            end)
        end)
    end)
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.giftName.text = i18NStr.act_mor_sugoroku_e6_bonus
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
end

return M
