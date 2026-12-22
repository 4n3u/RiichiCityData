--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2023/11/17 10:28:38
    Comment:    
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local SimpleListView = require "UIView.Common.SimpleListView"
local M = class(UIViewBase)

--成就配置
local achievement_config = {
    {
        times = 1,
        des = "act_xmas2023_game_tip_008",
    },
    {
        times = 3,
        des = "act_xmas2023_game_tip_009",
    },
    {
        times = 5,
        des = "act_xmas2023_game_tip_010", 
    }
}

function M:ctor()
    
end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.simulatedModel = GameModules.ModelMgr:GetModel(EModelType.SimulatedModel)
    self.achievement_list_view =  SimpleListView.new(uiElemsBinder.content, uiElemsBinder.achievementItem, self.OnInitAchievementItem, self.OnUpdateAchievementItem, self)
    self.normal_material = nil
    self.gray_material = uiElemsBinder.grayImg.material
end

function M:OnShow()
    --请求成就列表
    self:OnGameSimsUserInfo()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.closeBtn,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.mask,self.OnClickClose)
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

----------------------------------------------------------------------

function M:OnInitAchievementItem(item_info)

end

function M:OnUpdateAchievementItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    local is_open = data.cur_time >= data.times
    if is_open then
        elemsBinder.icon.material = self.normal_material
    else
        elemsBinder.icon.material = self.gray_material
    end
    elemsBinder.achievementName.text = i18NStr[data.des]
    elemsBinder.achievementGet.text = string.format(i18NStr.act_xmas2023_game_tip_007,math.min(data.cur_time,data.times),data.times)
end

function M:OnClickClose()
    self:Close()
end

function M:OnGameSimsUserInfo()
    local user_info_data = self.simulatedModel:GetUserInfoDate()
    if user_info_data == nil then
        return 
    end
    --构造成就列表
    local show_cfg = {}
    for _,v in pairs(achievement_config or {}) do
        local cfg = {
            times = v.times,
            cur_time = user_info_data.times,
            des = v.des
        }
        table.insert(show_cfg,cfg)
    end
    self.achievement_list_view:UpdateListData(show_cfg)
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.titleTxt.text = i18NStr.act_xmas2023_game_tip_006
end

return M
