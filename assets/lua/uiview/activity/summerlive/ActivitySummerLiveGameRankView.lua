--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2023/4/25 10:27:23
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local UIListView = require "UIView/Common/UIListView"
local M = class(UIViewBase)

local keepDecimalTest = function(num, n)
    if type(num) ~= "number" then
        return num    
    end
    --如果是一个整数了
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
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    self.rank_list_view =  UIListView.new(uiElemsBinder.rankList, self.OnInitRankItem, self.OnUpdateRankItem, self)
    self.activity_id = nil
end

function M:OnShow(activity_id)
    self.activity_id = activity_id
    self.summerLiveModel:liveGameRank(self.activity_id)
    local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    self.my_id = playerModel:GetUserID()
    self:RefreshMyInfo()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.mask,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.closeBtn,self.OnClickClose)
    Event.AddSelfListener(self, InternalEvt.liveGameRank, self.OnLiveGameRank)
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
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnLiveGameRank(data,req_data)
    local data = self.summerLiveModel:GetGameRankData()
    if data then
        self.rank_list_view:UpdateListData(data.ranks or {})
        self:RefreshMyInfo()
    end
end

function M:RefreshMyInfo()
    local data = self.summerLiveModel:GetGameRankData()
    local uiElemsBinder = self.uiElemsBinder
    if data then
        local color_str = string.format(i18NStr.STAR_GAME_STAT,"<color=#00c3fb>%s</color>")
        uiElemsBinder.myScore.text = data.point
        if data.point > 0 then
            if  data.total > 0 then
                local precent =  keepDecimalTest( (1 - data.rank / data.total) * 100) 
                uiElemsBinder.myRank.text = string.format(color_str, precent.."%")
            else
                uiElemsBinder.myRank.text = string.format(color_str, "0.00%")
            end
        else
            uiElemsBinder.myRank.text = string.format(color_str, "0.00%")
        end
     
    end
    
    local user_base_data = self.playerModel:GetHomeUserBaseData(4)
    local skin_id = self.playerModel:GetHallSkinID()
    local role_id = self.playerModel:GetHallRoleID()
    local model = self.playerModel:GetHallModel()
    local nick_name = self.playerModel:GetNickName()
    local frame_id = user_base_data.profileFrameID
    uiElemsBinder.myHead.sprite = UIHelper.LoadHeadSimple(role_id,skin_id,model, self.uiResLoaderCmptCache)
    uiElemsBinder.myName.text = nick_name or ""
    CommonHelper.SetAvatarFrame(frame_id,uiElemsBinder.myAvatar.transform)
end

function M:OnInitRankItem(itemGo)
    local item_info = {}
    local elemsBinder = CommonHelper.GetUIElemBinder(itemGo)
    item_info.elemsBinder = elemsBinder
    return item_info
end

function M:OnUpdateRankItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder

    local color_format = data.userId == self.my_id and "%s" or "<color=#223561>%s</color>"

    elemsBinder.name.text = string.format(color_format,data.name) 
    elemsBinder.score.text = string.format(color_format,data.point)
    elemsBinder.no1:SetActive(data.rank == 1)
    elemsBinder.no2:SetActive(data.rank == 2)
    elemsBinder.no3:SetActive(data.rank == 3)
    elemsBinder.rank.text = string.format(color_format,data.rank <= 3 and "" or data.rank)
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.title.text = i18NStr.STAR_ACT_THE_RANK
    uiElemsBinder.rankTitle.text = i18NStr.STAR_GAME_FRIENDS
    uiElemsBinder.myTitle.text = i18NStr.STAR_GAME_RESULT
    uiElemsBinder.scoreTxt.text = i18NStr.STAR_ACT_THE_SCORE
end

return M
