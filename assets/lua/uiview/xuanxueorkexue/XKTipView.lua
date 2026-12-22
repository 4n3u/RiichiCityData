--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2024/08/06 18:20:11
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local M          = class(UIViewBase)

function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder  = self.uiElemsBinder
    self.paramObj        = nil
    self.select_tab_idx  = 1
    self.select_color    = Color.New(88 / 255,140 / 255,191 / 255,1)
    self.default_color   = Color.New(1,1,1,1)
    self.select_callback = nil
    self.title_tmp_go    = uiElemsBinder.titleTmp
    self.content_tmp_go  = uiElemsBinder.contentTmp
    self.content_tmp_go2 = uiElemsBinder.contentTmp2
    self.container       = uiElemsBinder.content
    self.title_list      = {}
    self.content_list    = {}
    self.header_list     = {}
    self.rank_list       = {}
    self.award_list      = {}
    self.content_list2   = {}
end

function M:OnShow(paramObj,select_callback)
    self.paramObj = paramObj
    self.select_callback = select_callback
    self:RefreshDisplay()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
end

--取消订阅时间
function M:OnUnInitEvent()

end

function M:OnClose()

end

--界面销毁
function M:OnDestroy()
end

function M:RefreshDisplay()
    local data = self.paramObj
    local uiElemsBinder = self.uiElemsBinder
    if data.title then
        uiElemsBinder.titleTxt.text = data.title
    end
    self:RefreshContent()
end

function M:RefreshContent()

    for k,v in pairs(self.title_list or {}) do
        v.transform.parent = self.uiElemsBinder.free
        v:SetActive(false)
    end

    for k,v in pairs(self.content_list or {}) do
        v.transform.parent = self.uiElemsBinder.free
        v:SetActive(false)
    end

    for k,v in pairs(self.content_list2 or {}) do
        v.transform.parent = self.uiElemsBinder.free
        v:SetActive(false)
    end

    local idx = self.select_tab_idx
    local contents = self.paramObj.contents
    if contents == nil then
        return
    end
    local data = contents[idx]
    if data == nil then
        return
    end
    --显示
    local title_idx = 0
    local content_idx = 0
    local content_idx2 = 0
    local header_idx = 0
    local award_idx = 0
    local rank_idx = 0
    for k,item in ipairs(data or {}) do
        if item.title then
           title_idx = title_idx + 1
           local go = self:GetOrCreateTitle(title_idx)
           local ele = CommonHelper.GetUIElemBinder(go)
           ele.content.text = item.title
           go.transform.parent = self.container
           go:SetActive(true)
        end
        if item.content then
            content_idx = content_idx + 1
            local go = self:GetOrCreateContent(content_idx)
            local ele = CommonHelper.GetUIElemBinder(go)
            ele.content.text = item.content
            go.transform.parent = self.container
            go:SetActive(true)
        end

        if item.content2 then
            content_idx2 = content_idx2 + 1
            local go = self:GetOrCreateContent2(content_idx2)
            local ele = CommonHelper.GetUIElemBinder(go)
            ele.content.text = item.content2
            go.transform.parent = self.container
            local pos_names = {i18NStr.PROTECTION_DESCRIPTION_6,i18NStr.PROTECTION_DESCRIPTION_7,i18NStr.PROTECTION_DESCRIPTION_8,i18NStr.PROTECTION_DESCRIPTION_9}
            for k,txt in ipairs(ele.pos_list or {}) do
               txt.text = pos_names[k]
            end
            local game_names = {"",i18NStr.ai_study_4p_east,i18NStr.ai_study_4p_hanchan,i18NStr.ai_study_3p_east,i18NStr.ai_study_3p_hanchan,i18NStr.PLAY_NAME_7}
            for k,txt in ipairs(ele.game_names or {}) do
                txt.text = game_names[k]
             end
            go:SetActive(true)
        end
    end
end


function M:GetOrCreateTitle(idx)
    local uiElemsBinder = self.uiElemsBinder
    local aim_go = self.title_list[idx]
    if aim_go == nil then
        local uiElemsBinder = self.uiElemsBinder
        aim_go = FunctionUtil.newObject(self.title_tmp_go, self.container)
        table.insert(self.title_list,aim_go)
    end
    return aim_go
end


function M:GetOrCreateContent(idx)
    local uiElemBinder = self.uiElemsBinder
    local aim_go = self.content_list[idx]
    if aim_go == nil then
        local uiElemsBinder = self.uiElemsBinder
        aim_go = FunctionUtil.newObject(self.content_tmp_go, self.container)
        table.insert(self.content_list,aim_go)
    end
    return aim_go
end

function M:GetOrCreateContent2(idx)
    local uiElemBinder = self.uiElemsBinder
    local aim_go = self.content_list2[idx]
    if aim_go == nil then
        local uiElemsBinder = self.uiElemsBinder
        aim_go = FunctionUtil.newObject(self.content_tmp_go2, self.container)
        table.insert(self.content_list2,aim_go)
    end
    return aim_go
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
    CommonHelper.GameFlowLog("activity_sg_cpm_info_close")
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
end

return M