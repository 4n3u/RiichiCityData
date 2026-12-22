--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2023/4/25 10:53:36
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local UIListView = require "UIView/Common/UIListView"
local M = class(UIViewBase)


local keepDecimalTest = function(num, n)
    if type(num) ~= "number" then
        return num    
    end
    if num - math.ceil(num) == 0 then
        return math.ceil(num)..".00"
    end
    n = n or 2
    if num < 0 then
        return -(math.abs(num) - math.abs(num) % 0.1 ^ n)
    else
        return num - num % 0.1 ^ n
    end
end

function M:ctor()
end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.summerLiveModel = GameModules.ModelMgr:GetModel(EModelType.SummerLiveModel)
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    self.rank_list_view = UIListView.new(uiElemsBinder.rankList, self.OnInitRankItem, self.OnUpdateRankItem, self)
    self.activity_id = nil
    self.final_score = nil
    self.my_id = nil
end

function M:OnShow(activity_id,final_score)
    local uiElemsBinder = self.uiElemsBinder
    self.activity_id = activity_id
    self.final_score = final_score
    local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    self.my_id = playerModel:GetUserID()
    self.summerLiveModel:updateLiveGame(self.activity_id,final_score)
    uiElemsBinder.myScore.text = final_score
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.closeBtn,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.tryAgainBtn,self.OnClickTryAgain)
    Event.AddSelfListener(self, InternalEvt.updateLiveGame, self.OnUpdateLiveGame)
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

function M:OnClickClose()

    self.uiElemsBinder.animator:Play("close_common")
    Event.Brocast(InternalEvt.summerLiveGameReSet)
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnClickTryAgain()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
    Event.Brocast(InternalEvt.summerLiveGameStart)
end

function M:OnUpdateLiveGame(data,req_data)
    if data then
        local uiElemsBinder = self.uiElemsBinder
        local color_str = string.format(i18NStr.STAR_GAME_STAT,"<color=#39ffc5>%s</color>")
        local precent  = "0.00"
        if self.final_score and self.final_score > 0 then
            if data.total ~= 0 then
                precent = keepDecimalTest((1 - data.rank / data.total) * 100) 
                uiElemsBinder.myRank.text = string.format(color_str,precent.."%")
            else
                uiElemsBinder.myRank.text = string.format(color_str,precent.."%")
            end
        else
            uiElemsBinder.myRank.text = string.format(color_str,precent.."%")
        end
    
        self.rank_list_view:UpdateListData(data.ranks or {})
    end
end

function M:OnLiveGameRank(data,req_data)
    local data = self.summerLiveModel:GetGameRankData()
    if data then
        self.rank_list_view:UpdateListData(data.ranks or {})
    end
end

function M:OnInitRankItem(itemGo)
    local item_info = {}
    local elemsBinder = CommonHelper.GetUIElemBinder(itemGo)
    item_info.elemsBinder = elemsBinder
    return item_info
end

function M:OnUpdateRankItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    local color_format = self.my_id == data.userId  and  "%s" or "<color=#2f2e2e>%s</color>"
    elemsBinder.name.text = string.format(color_format,data.name) 
    elemsBinder.score.text = string.format(color_format, data.point)
    elemsBinder.no1:SetActive(data.rank == 1)
    elemsBinder.no2:SetActive(data.rank == 2)
    elemsBinder.no3:SetActive(data.rank == 3)
    elemsBinder.rank.text = string.format(color_format,data.rank <= 3 and "" or data.rank)  
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.title.text = i18NStr.STAR_GAME_SCORE
    uiElemsBinder.tryAgainTxt.text = i18NStr.STAR_GAME_BEGIN2
    uiElemsBinder.backTxt.text = i18NStr.RESET_PASSWORD_BTN_RET
end

return M
