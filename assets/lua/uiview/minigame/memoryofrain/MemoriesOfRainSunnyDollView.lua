--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2024/01/02 10:48:42
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)
function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.bagPackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    self.moGameModel = GameModules.ModelMgr:GetModel(EModelType.MOGameModel)
    self.activityId = nil
    self.call_back = nil
end

function M:OnShow(activityId,call_back)
    self.activityId = activityId
    self.call_back = call_back
    SoundManager.PlayWithPath(EResType.Audios_mo, "mo_popwin", SoundType.UIBg)
    self:RefreshInfo()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.closeBtn,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.mask,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.icon.gameObject,self.OnClickGoods,1)
    UITools.AddSelfClickHandle(self,uiElemsBinder.getIcon.gameObject,self.OnClickGoods,2)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    if self.call_back then
        self.call_back()
    end
end

--界面销毁
function M:OnDestroy()

end

function M:RefreshInfo()
    local game_data = self.moGameModel:GetGameData()
    if game_data == nil then
        return
    end
    --当前的总数/数量
    local max_num = game_data.sunnyDollMaxCount
    local cur_num = game_data.sunnyDollCount
    local uiElemsBinder = self.uiElemsBinder
    local effect_id = nil
    local award = game_data.sunnyDollAward[1]
    if award then
        effect_id = award.itemId
    end
    local cfg = Configuration.item_config[effect_id]
    if cfg then
        uiElemsBinder.getIcon.sprite = self.uiResLoaderCmptCache:LoadItem(cfg.icon)
        uiElemsBinder.rewardName.text = cfg.name
    end
    
    uiElemsBinder.haveCount.text = string.format(i18NStr.act_mor_sugoroku_e2_text2,cur_num,max_num)
    if cur_num >= max_num then
        --获得了
        uiElemsBinder.getTip.text = i18NStr.act_mor_sugoroku_e2_text5
        uiElemsBinder.needCount.text = ""
        -- if effect_id then
        --     self.bagPackModel:equipItem(effect_id)  
        -- end
    else
        uiElemsBinder.getTip.text = i18NStr.act_mor_sugoroku_e2_text4
        local color_txt = string.format("<color=#F76B95>%s</color>",max_num - cur_num)
        uiElemsBinder.needCount.text = string.format(i18NStr.act_mor_sugoroku_e2_text3,color_txt)
    end
end

function M:OnClickClose()
    SoundManager.PlayWithPath(EResType.Audios_mo, "mo_common", SoundType.UI)
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnClickGoods(go,show_id)
    SoundManager.PlayWithPath(EResType.Audios_mo, "mo_common", SoundType.UI)
    local id = 0
    if show_id == 1 then
        id = 10054
    else
        local game_data = self.moGameModel:GetGameData()
        if game_data == nil then
            return
        end
        local award = game_data.sunnyDollAward[1]
        if award then
            id = award.itemId
        end
    end 
    local num = 1
    UIHelper.ShowView(UIViewDef.ItemTips, {itemID = id, num = num == nil and 1 or num}, go.transform.position)
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.title.text = i18NStr.act_mor_sugoroku_e2_text1

end

return M
