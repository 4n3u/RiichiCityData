local M = class()

local white_color = Color.New(1,1,1,1)
local green_color = Color.New(196 / 255,247 / 255,60 / 255,1)
local red_color = Color.New(244 / 255,98 / 255,98 / 255,1)
--属性配置
local AttrTypeCfg = nil
local AttrType = nil

function M:ctor(go, parent)
    --各种属性
    self.go = go
    self.parent = parent
    self.elemsBinder = CommonHelper.GetUIElemBinder(go)
    self.attrs = nil
    self.attr_eles = {}
    AttrType = parent:GetAttrType()
    AttrTypeCfg = parent:GetAttrTypeConfig()
    for _, v in pairs(AttrTypeCfg or {}) do
        local go = self.elemsBinder[v.node]
        if go then
           self.attr_eles[v.node] = CommonHelper.GetUIElemBinder(go)
        end
    end
    self:InitEvent()
    self:UpdateLanguage()
end

function M:InitEvent()
    local elemsBinder = self.elemsBinder
    if elemsBinder.endDayBtn then
        UITools.AddSelfClickHandle(self,elemsBinder.endDayBtn, self.OnClickEndDay)
    end
end

function M:Reset()
    --各个属性恢复到初始状态
    for _, v in pairs(AttrTypeCfg or {}) do
        if self.attr_eles[v.node] then
            local ele = self.attr_eles[v.node]
            ele.attrVal.text = "--"
        end
    end
end

function M:Refresh(attrs)
    self.attrs = attrs
    local get_attr_val_by_id = function (id)
        for _,v in pairs(attrs or {}) do
            if v.attrId == id then
                return v.count
            end
        end
        return 0
    end
    --设置值
    local attr_eles = self.attr_eles
    for _,v in pairs(AttrTypeCfg or {}) do
        if attr_eles[v.node] then
            local count = get_attr_val_by_id(v.id)
            if v.id == AttrType.Money then
                local show_count = self:GetKCount(count)
                attr_eles[v.node].attrVal.text = show_count
            else
                attr_eles[v.node].attrVal.text = count
            end
        end
    end
    --体力值有其他的表现
    if self.elemsBinder.iconFill then
        local precent = get_attr_val_by_id(AttrTypeCfg[AttrType.ActPower].id) / 100
        self.elemsBinder.iconFill.fillAmount = precent
    end

    if self.elemsBinder.friend then
        local friend_num = self.parent:GetFriendNum()
        self.elemsBinder.friendName.text = i18NStr.act_xmas2023_game_task_tips_004
        self.elemsBinder.friendNum.text = friend_num
    end
end


function M:GetKCount(count)
    if count > 10000000000 then
        return math.floor(count / 1000).."K"
    end
    return count
end

function M:OnClickEndDay()
    --結束今天
    self.parent:DoEndDayCtrl()
end

function M:RefreshDay()
    local elemsBinder = self.elemsBinder
    if elemsBinder.dayNum then
        local less_day = self.parent:GetLessDay()
        elemsBinder.dayNum.text = less_day
    end
end

function M:RefreshAttrColor(attrs)
    --这里牌判断颜色的变化
    for _,ele in pairs(self.attr_eles or {}) do
        ele.attrVal.color = white_color
    end
    for _,v in pairs(attrs or {}) do
        local cfg = AttrTypeCfg[v.attrId]
        if cfg then
            local ele = self.attr_eles[cfg.node]
            if ele then
                if v.count > 0  or v.changeRate > 0 then
                    --green
                    ele.attrVal.color = green_color
                end
                if v.count < 0 or v.changeRate < 0 then
                   --red  
                   ele.attrVal.color = red_color
                end
            end
        end
    end
end

function M:RefreshAnim()
    for k,ele in pairs( self.attr_eles or {}) do
        ele.anim:Play("")
        ele.anim:Play("AttrVal")
    end
end


function M:UpdateLanguage()
    for _, v in pairs(AttrTypeCfg or {}) do
        if self.attr_eles[v.node] then
            local ele = self.attr_eles[v.node]
            ele.attrName.text = i18NStr[v.name]
        end
    end
    if self.elemsBinder.endDayTxt then
        self.elemsBinder.endDayTxt.text = i18NStr.act_xmas2023_game_day_002
    end
    if self.elemsBinder.dayTxt then
        self.elemsBinder.dayTxt.text = i18NStr.act_xmas2023_game_day_word
    end
    if self.elemsBinder.lessTxt then
        self.elemsBinder.lessTxt.text = i18NStr.act_xmas2023_game_day_less
    end
end


return M