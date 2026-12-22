--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2022/6/15 11:15:03
    Comment: 排行榜排序字段選擇
]]
--local TimerTable = require "Common/TimerTable"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local MultiToggleComp = require "UIView/Common/MultiToggleComp"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

local multi_toggle_colors = {
    [1] = Color.New(64 / 255, 180 / 255, 1),
    [2] = Color.New(132 / 255, 156 / 255, 222 / 255)
}

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    local uiElemsBinder = self.uiElemsBinder
    self.tab_comp = MultiToggleComp.new(uiElemsBinder.tabs, 1, multi_toggle_colors)
end

function M:OnShow(select_idx, num, cb_fun)
    local matchModel = GameModules.ModelMgr:GetModel(EModelType.Match)
    self.matchModel = matchModel
    self.cb_fun = cb_fun
    self.tab_comp:SetSelect(select_idx)
    self:UpdateNumLimit(nil, num)
    --self.timerTable = TimerTable.new()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder

    UITools.AddSelfButtonClick(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfButtonClick(self, uiElemsBinder.subBtn, self.OnClickSub)
    UITools.AddSelfButtonClick(self, uiElemsBinder.addBtn, self.OnClickAdd)
    UITools.AddSelfButtonClick(self, uiElemsBinder.okBtn, self.OnClickOk)
end

--取消订阅时间
function M:OnUnInitEvent()
    --Event.RemoveSelfListener(self)
end

function M:OnClose()

end

--界面销毁
function M:OnDestroy()

end

function M:OnClickClose()
    self:Close()
end

function M:OnClickSub()
    self:UpdateNumLimit(-1)
end

function M:OnClickAdd()
    self:UpdateNumLimit(1)
end

function M:OnClickOk()
    local cur_enter_build_data = self.matchModel:GetCurBuildData()
    local my_user_id = GameModules.ModelMgr:GetModel(EModelType.Login):GetUserID()
    local is_owner = my_user_id == cur_enter_build_data.ownerID
    local isAdmin = cur_enter_build_data.isAdmin or is_owner
    if isAdmin or is_owner then
        CommonHelper.ShowConfirm(i18NStr.BUILD_RANK_SORT_TYPE_TIPS, function()
            local score_type = self.tab_comp:GetSelectIdx()
            local limit_num = math.floor(tonumber(self.uiElemsBinder.limit_num.text))
            if self.cb_fun ~= nil then
                self.cb_fun(score_type, limit_num)
            end
            --保存到服务器
            self.matchModel:setRankType(cur_enter_build_data.matchID, score_type, limit_num)
            self:Close()
        end)
    else
        if self.cb_fun ~= nil then
            self.cb_fun(self.tab_comp:GetSelectIdx(), math.floor(tonumber(self.uiElemsBinder.limit_num.text)))
        end
        self:Close()
    end
   
end

function M:UpdateNumLimit(num, set_num)
    local uiElemsBinder = self.uiElemsBinder
    local cur_num
    if num ~= nil then
        cur_num = math.floor(tonumber(uiElemsBinder.limit_num.text))
        cur_num = cur_num + num
        if cur_num < 1 then
            cur_num = 1
        elseif cur_num > 10 then
            cur_num = 10
        end
        uiElemsBinder.limit_num.text = cur_num
    else
        --默认值
        cur_num = set_num
        uiElemsBinder.limit_num.text = cur_num
    end

    if cur_num <= 1 then
        --
        uiElemsBinder.subBtnImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.Tournament, "tournament_frame_add10_uan_9")
        uiElemsBinder.subBtnImg.raycastTarget = false
    else
        uiElemsBinder.subBtnImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.Tournament, "tournament_btn_sel_9")
        uiElemsBinder.subBtnImg.raycastTarget = true
    end

    if cur_num >= 10 then
        uiElemsBinder.addBtnImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.Tournament, "tournament_frame_add10_uan_9")
        uiElemsBinder.addBtnImg.raycastTarget = false
    else
        uiElemsBinder.addBtnImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.Tournament, "tournament_btn_sel_9")
        uiElemsBinder.addBtnImg.raycastTarget = true
    end
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    self.tab_comp:UpdateName({i18NStr.TOURNAMENT_RANK_EDIT_1, i18NStr.TOURNAMENT_RANK_EDIT_2, i18NStr.TOURNAMENT_RANK_EDIT_3,i18NStr.TOURNAMENT_RANK_EDIT_4})
end

return M
