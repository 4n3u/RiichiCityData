--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/8/19 16:07:10
    Comment: 選擇日期界面
]]
--local TimerTable = require "Common/TimerTable"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
local DateSelectMemu = require "UIView/Common/DateSelectMemu"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)
local select_day_color = Color.New(1, 1, 1, 1)
local normal_day_color = Color.New(60 / 255, 108 / 255, 162 / 255, 1)
local cur_day_color = Color.New(147 / 255, 181 / 255, 1, 1)
--[[
    start_or_end:2：start, 1:中间， 3：end
]]
local select_dir_type = {
    left = 2,
    middle = 1,
    right = 3,
    none = 0,
}

function M:ctor()
end

function M:OnInit(viewGo)
    --self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    local uiElemsBinder = self.uiElemsBinder
    self.one_month_binder = CommonHelper.GetUIElemBinder(uiElemsBinder.one_month)
    self.two_month_binder = CommonHelper.GetUIElemBinder(uiElemsBinder.two_month)

    self.select_start_date = nil
    self.select_end_date = nil
    self.startTimeStr = "00:00"
    self.endTimeStr = "00:00"

    local min_date = {year = 2021, month = 1,day = 1,hour = 0,min = 0}
    local max_date = {year = 2050, month = 1,day = 1,hour = 0,min = 0}
    self.start_date = min_date
    self.end_date = max_date


    self.startDateMumu = DateSelectMemu.new(self,uiElemsBinder.startNavItem)
    self.endDateMumu = DateSelectMemu.new(self,uiElemsBinder.endNavItem)
end

function M:OnShow(select_cb,select_start,select_end)
    --todo:检测时间的合法性， 开始时间必须小与结束时间
    if select_start then
        local s_date = os.date("*t", select_start)
        self.select_start_date = {year = s_date.year,month = s_date.month,day = s_date.day,hour = 0,min = 0}
        self.cur_date = {year = s_date.year,month = s_date.month,day = s_date.day,hour = 0,min = 0}
    else
        self.select_start_date = nil
        self.cur_date = nil
    end

    if select_end then
        local e_date = os.date("*t", select_end)
        self.select_end_date = {year = e_date.year,month = e_date.month,day = e_date.day,hour = 0,min = 0}
    else
        self.select_end_date = nil
    end

    self.select_cb = select_cb
    --self.start_date = start_date
    --self.end_date = end_date
   --[[ local cur_date = os.date("*t",  os.time())
    local max_date = {year = cur_date.year + 1, month = cur_date.month + 1,hour = 0,min = 0}]]

    self.today = os.date("*t",  os.time())
    self:UpdateCurDate()
    self.startHour = 0
    self.startMin = 0
    self.endHour = 0
    self.endMin = 0

    self.startDateMumu:SetData(function(timeStr,hour,min)
        self.startTimeStr = timeStr
        self.startHour = hour
        self.startMin = min
        if self.select_start_date then
            self.select_start_date.hour = hour
            self.select_start_date.min = min
        end
        self:UpdateSelectDate()
    end)
    self.endDateMumu:SetData(function(timeStr,hour,min)
        self.endTimeStr = timeStr
        self.endHour = hour
        self.endMin = min
        if self.select_end_date then
            self.select_end_date.hour = hour
            self.select_end_date.min = min
        end
        self:UpdateSelectDate()
    end)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.eventMask, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.yearLeft, self.OnClickYearLeft)
    UITools.AddSelfClickHandle(self, uiElemsBinder.yearRight, self.OnClickYearRight)
    UITools.AddSelfClickHandle(self, uiElemsBinder.leftArrow, self.OnClickLeftArrow)
    UITools.AddSelfClickHandle(self, uiElemsBinder.rightArrow, self.OnCLickRightArrow)
    UITools.AddSelfClickHandle(self, uiElemsBinder.confirmBtn, self.OnClickConfirmBtn)
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
end

--取消订阅时间
function M:OnUnInitEvent()
    --Event.RemoveSelfListener(self)
end

function M:OnClose()
    self.select_cb = nil
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

--界面销毁
function M:OnDestroy()

end

function M:OnClickYearLeft()
    if self.cur_date.year <= self.start_date.year then
        return
    end
    self.cur_date.year = self.cur_date.year - 1
    self:UpdateCurDate()
end

function M:OnClickYearRight()
    if  self.cur_date.year >= self.end_date.year then
        return
    end
    self.cur_date.year = self.cur_date.year + 1
    self:UpdateCurDate()
end

function M:OnClickLeftArrow()
    local cur_month = self.cur_date.month
    if self.cur_date.year == self.start_date.year then
        if cur_month <= self.start_date.month then
            --不能再往后了
            return
        else
            self.cur_date.month = cur_month - 1
        end
    else
        if cur_month == 1 then
            self.cur_date.year = self.cur_date.year - 1
            self.cur_date.month = 12
        else
            self.cur_date.month = cur_month - 1
        end
    end

    self:UpdateCurDate()
end

function M:OnCLickRightArrow()
    local cur_month = self.cur_date.month
    if self.cur_date.year == self.end_date.year then
        if self.cur_date.month >= self.end_date.month then
            --不能再往前了
            return
        else
            self.cur_date.month = cur_month + 1
        end
    else
        if cur_month == 12 then
            self.cur_date.year = self.cur_date.year + 1
            self.cur_date.month = 1
        else
            self.cur_date.month = cur_month + 1
        end
    end

    self:UpdateCurDate()
end

function M:OnClickConfirmBtn()
    if self.select_start_date == nil or self.select_end_date == nil then
        CommonHelper.ShowTips(i18NStr.TOURNAMENT_CREATE_TIPS_DATE_ERR)
        return
    end
    local startTime = os.time(self.select_start_date)
    local endTime = os.time(self.select_end_date)
    if startTime >= endTime then
        CommonHelper.ShowTips(i18NStr.TOURNAMENT_CREATE_TIPS_DATE_ERR)
        return
    end
   --[[ if self.select_end_date == nil and  self.select_start_date ~= nil then
        self.select_end_date = {year = self.select_start_date.year, month = self.select_start_date.month,day = self.select_start_date.day
        , hour = self.select_start_date.hour,min = self.select_start_date.min}
    end]]
    if self.select_cb ~= nil then
        self.select_start_date.hour = self.startHour
        self.select_start_date.min = self.startMin
        self.select_end_date.hour = self.endHour
        self.select_end_date.min = self.endMin
        self.select_cb(self.select_start_date,self.select_end_date)
    end
    self:OnClickClose()
end


function M:UpdateCurDate()
    local cur_date = self.cur_date
    local next_month
    local next_year
    if cur_date.month == 12 then
        next_month = 1
        next_year = cur_date.year + 1
    else
        next_year = cur_date.year
        next_month = cur_date.month + 1
    end
    if self.next_date == nil then
        self.next_date = { year = next_year, month = next_month }
    else
        self.next_date.year = next_year
        self.next_date.month = next_month
    end

    local one_month_days_tab = self:UpdateMonthDate(self.one_month_binder, cur_date.year, cur_date.month)
    self.one_month_days_tab = one_month_days_tab

    self.two_month_binders = {}
    local two_month_days_tab = self:UpdateMonthDate(self.two_month_binder, self.next_date.year, self.next_date.month, self.two_month_binders)
    self.two_month_days_tab = two_month_days_tab

    self:UpdateSelectDate()
end

function M:UpdateMonthDate(elemsBinder, year, month)
    local month_days_tab = {}
    elemsBinder.date_txt.text = string.format("%s/%02d", year, month)
    local day_num = DateUtil.GetMonthDayNum(year, month)
    --0-6 星期天-六
    local start_week_num = math.tointeger(os.date("%w", os.time({year = year, month = month, day = 1, hour = 0, min = 0, sec = 0})))

    --第一列周一前的用空填充
    local fill_num = 0
    if start_week_num == 0 then
        fill_num = 6
    else
        fill_num = start_week_num - 1
    end
    local total_num = day_num + fill_num

    for idx = 1, total_num do
        local go = UIHelper.GetChildObj(elemsBinder.days, elemsBinder.day, idx)
        local elemsBinder = CommonHelper.GetUIElemBinder(go)
        elemsBinder.select_bg:SetActive(false)
        for _, mask in ipairs(elemsBinder.select_masks) do
            mask:SetActive(false)
        end
        elemsBinder.day_txt.color = normal_day_color

        local cur_day = idx - fill_num
        if cur_day <= 0 then
            elemsBinder.day_txt.text = ""
        else
            elemsBinder.day_txt.text = math.floor(cur_day)
        end
        if year == self.today.year and month == self.today.month and cur_day == self.today.day then

            local today_select = elemsBinder.select_bg.activeSelf
            elemsBinder.day_txt.color = today_select and select_day_color or cur_day_color
        end
        UITools.RemoveSelfClickHandle(self, go)
        if cur_day > 0 then
            UITools.AddSelfClickHandle(self, go, self.OnClickDay, elemsBinder, cur_day, year, month)
            table.insert(month_days_tab, elemsBinder)
        end
    end
    UIHelper.HideLeftObj(elemsBinder.days, total_num)
    return month_days_tab
end

function M:GetSelectDayDir(day, cur_date)
    if self.select_start_date == nil then
        return select_dir_type.none
    else
        if self.select_end_date == nil then
            if self.select_start_date.year == cur_date.year and self.select_start_date.month == cur_date.month then
                if day == self.select_start_date.day then
                    return select_dir_type.right
                end
            end
            return select_dir_type.none
        else
            local start_result = DateUtil.CompareYearAndMonth(self.select_start_date, cur_date)
            if start_result == 0 then
                if self.select_start_date.day == day then
                    return select_dir_type.right
                elseif self.select_start_date.day > day then
                    return select_dir_type.none
                else
                    local end_result = DateUtil.CompareYearAndMonth(self.select_end_date, cur_date)
                    if end_result == 0 then
                        if self.select_end_date.day == day then
                            return select_dir_type.left
                        elseif self.select_end_date.day < day then
                            return select_dir_type.none
                        else
                            return select_dir_type.middle
                        end
                    elseif end_result == 1 then
                        return select_dir_type.middle
                    else
                        return select_dir_type.none
                    end
                end
            elseif start_result == 1 then
                --小于开始时间
                return select_dir_type.none
            else
                --大于开始时间
                local end_result = DateUtil.CompareYearAndMonth(self.select_end_date, cur_date)
                if end_result == 0 then
                    if self.select_end_date.day == day then
                        return select_dir_type.left
                    elseif self.select_end_date.day < day then
                        return select_dir_type.none
                    else
                        return select_dir_type.middle
                    end
                elseif end_result == 1 then
                    --小于结束时间
                    return select_dir_type.middle
                else
                    return select_dir_type.none
                end
            end
        end
    end
end

function M:UpdateMonthSelects(month_days_tab, cur_date)
    for day, elemsBinder in ipairs(month_days_tab) do
        local select_dir = self:GetSelectDayDir(day, cur_date)
        if select_dir == select_dir_type.none then
            self:SelectDayItem(elemsBinder, false)
        else
            self:SelectDayItem(elemsBinder, true, select_dir)
        end
        if cur_date.year == self.today.year and cur_date.month == self.today.month and day == self.today.day then
            local select_today = elemsBinder.select_bg.activeSelf
            elemsBinder.day_txt.color = select_today and select_day_color or cur_day_color
        end
    end
end

function M:SelectDayItem(elemsBinder, is_select, select_dir)
    for _, mask in ipairs(elemsBinder.select_masks) do
        mask:SetActive(false)
    end
    if is_select then
        if self.select_start_date ~= nil and self.select_end_date ~= nil then
            elemsBinder.select_masks[select_dir]:SetActive(true)
        end
        if select_dir == select_dir_type.middle then
            elemsBinder.select_bg:SetActive(false)
            elemsBinder.day_txt.color = normal_day_color
        else
            elemsBinder.select_bg:SetActive(true)
            elemsBinder.day_txt.color = select_day_color
        end
    else
        elemsBinder.select_bg:SetActive(false)
        elemsBinder.day_txt.color = normal_day_color
    end
end

function M:OnClickDay(go, elemsBinder, cur_day, year, month)
    if self.select_start_date == nil then
        self.select_start_date = {year = year, month = month, day = cur_day,hour = 0,min = 0}
    else
        if self.select_end_date == nil then
            local is_front_day = false
            if self.select_start_date.year < year then
                is_front_day = true
            elseif self.select_start_date.year > year then
                is_front_day = false
            else
                if self.select_start_date.month < month then
                    is_front_day = true
                elseif self.select_start_date.month > month then
                    is_front_day = false
                else
                    if self.select_start_date.day < cur_day then
                        is_front_day = true
                    elseif self.select_start_date.day > cur_day then
                        is_front_day = false
                    else
                        --可以选择同一天
                        is_front_day = true
                    end
                end
            end

            if is_front_day then
                self.select_end_date = {year = year, month = month, day = cur_day,hour = 0,min = 0}
            else
                self.select_start_date = {year = year, month = month, day = cur_day,hour = 0,min = 0}
                self.select_end_date = nil
            end
        else
            --已经选了 把之前的清理掉
            self.select_start_date = {year = year, month = month, day = cur_day,hour = 0,min = 0}
            self.select_end_date = nil
        end
    end

    self:UpdateSelectDate()
end

function M:UpdateSelectDate()
    local uiElemsBinder = self.uiElemsBinder
    if self.select_start_date ~= nil then
        uiElemsBinder.start_date_txt.text = string.format("%s/%02d/%02d %s", self.select_start_date.year, self.select_start_date.month, self.select_start_date.day,self.startTimeStr)
    else
        uiElemsBinder.start_date_txt.text = ""
    end

    if self.select_end_date ~= nil then
        uiElemsBinder.end_date_txt.text = string.format("%s/%02d/%02d %s", self.select_end_date.year, self.select_end_date.month, self.select_end_date.day,self.endTimeStr)
    else
        uiElemsBinder.end_date_txt.text = ""
    end

    self:UpdateMonthSelects(self.two_month_days_tab, self.next_date)
    self:UpdateMonthSelects(self.one_month_days_tab, self.cur_date)
end

function M:UpdateLanguage()
    self.super.UpdateLanguage(self)
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.confirm_txt.text = i18NStr.COMMON_NAME_OK
    uiElemsBinder.reSetTxt.text = i18NStr.LOG_VIEW_RETSET_NAME

    for idx, txt in ipairs(self.one_month_binder.day_names) do
        local tmp_idx = idx + 1
        if idx == 7 then
            tmp_idx = 1
        end
        local str = i18NStr["SELECT_DATE_VIEW_WEEK_" .. tmp_idx]
        txt.text = str
        self.two_month_binder.day_names[idx].text = str
    end
end

return M
