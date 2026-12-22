--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2023/8/1 10:28:38
    Comment:    
]]
local TimerTable = require "Common/TimerTable"
local UIViewBase = require "Modules/UIView/UIViewBase"
local UIListView = require "UIView/Common/UIListView"

local M = class(UIViewBase)

function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    self.lycorisRecoilModel = GameModules.ModelMgr:GetModel(EModelType.LycorisRecoilModel)
    self.rank_list_view =  UIListView.new(uiElemsBinder.rankList, self.OnInitRankItem, self.OnUpdateRankItem, self)
    self.activity_id = nil
    self.my_id = self.playerModel:GetUserID()
end

function M:OnShow(activity_data)
    if activity_data == nil then
       self:Close()
       return
    end
    self.uiElemsBinder.progress.text = ""
    self.activity_id = activity_data.activityId
    self.lycorisRecoilModel:tenHouGameRank(self.activity_id)
    self:OnTenHouGameRank()
    self:RefreshbaseInfo()
end

--订阅事件
function M:OnInitEvent()

    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    Event.AddSelfListener(self, InternalEvt.tenHouGameRank, self.OnTenHouGameRank)    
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
---------------------------------------------------------------------

function M:RefreshbaseInfo()
    local uiElemsBinder = self.uiElemsBinder
    local user_base_data = self.playerModel:GetHomeUserBaseData(4)
    local skin_id = self.playerModel:GetUseSkinID()
    local role_id = self.playerModel:GetCurRoleID()
    local model = self.playerModel:GetUseModel()
    local nick_name = self.playerModel:GetNickName()
    local frame_id = user_base_data.profileFrameID
    uiElemsBinder.head.sprite = UIHelper.LoadHeadSimple(role_id,skin_id,model, self.uiResLoaderCmptCache)
    uiElemsBinder.name.text = nick_name or ""
    CommonHelper.SetAvatarFrame(frame_id,uiElemsBinder.avatar.transform)
end

function M:OnTenHouGameRank(data,req_data)
    local rank_data = self.lycorisRecoilModel:GetFriendRankData()
    if rank_data == nil then
        return
    end
    local uiElemsBinder = self.uiElemsBinder
    if rank_data.itemList then
        self.rank_list_view:UpdateListData(rank_data.itemList)
        uiElemsBinder.passTime.text = DateUtil.FormatTime2HMS(rank_data.playSecs)
        local radio = string.format("<color=#FF6D6B>%s</color>",rank_data.beyondRatio.."%")
        uiElemsBinder.progress.text = ""-- string.format(i18NStr.act_lycoris_game_tip_003,radio)
        uiElemsBinder.emptyNode:SetActive(#rank_data.itemList <= 0)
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
    local color_format = "%s"
    if data.userId == self.my_id then
        color_format = "<color=#dd4b82>%s</color>"
    end
    elemsBinder.name.text = string.format(color_format,data.nickname) 
    elemsBinder.time.text = string.format(color_format,DateUtil.FormatTime2HMS(data.playSecs))
    elemsBinder.no1:SetActive(data.rank == 1)
    elemsBinder.no2:SetActive(data.rank == 2)
    elemsBinder.no3:SetActive(data.rank == 3)
    elemsBinder.bg:SetActive(data.rank == 1)
    elemsBinder.bg2:SetActive(data.rank == 2 or data.rank == 3)
    elemsBinder.bg3:SetActive(data.rank >= 4)
    local rank =  data.rank >= 4 and data.rank or ""
    elemsBinder.num.text = string.format(color_format,rank)
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.scoreTxt.text = i18NStr.act_lycoris_game_title_002
    uiElemsBinder.text_title.text = i18NStr.act_lycoris_game_title_003
    uiElemsBinder.emptyTxt.text = i18NStr.RANK_EMPTY
end

return M
