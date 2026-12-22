--[[
    %@des
]]
local UIViewBase     = require "Modules/UIView/UIViewBase"
local M              = class(UIViewBase)
local cache_vec3     = Vector3.New(0, 0, 0)

local M = class(UIViewBase)

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class ActivityBuPoDrawProbabilityViewBinder
---@field mask UnityEngine.GameObject
---@field closeBtn UnityEngine.GameObject
---@field leftBtn UnityEngine.GameObject
---@field rightBtn UnityEngine.GameObject
---@field animator UnityEngine.Animator
---@field tagLayout UnityEngine.RectTransform
---@field iconLayout UnityEngine.RectTransform
---@field nameLayout UnityEngine.RectTransform
---@field probLayout UnityEngine.RectTransform
---@field title UnityEngine.UI.Text
---@field subTltle1 UnityEngine.UI.Text
---@field ctrlNum UnityEngine.UI.Text
---@field contentTemp1 UnityEngine.UI.Text
function M:OnBindVariable()
    ---@type ActivityBuPoDrawProbabilityViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    local uiElemsBinder       = self.uiElemsBinder
    self.clothDrawModel       = GameModules.ModelMgr:GetModel(EModelType.ClothDrawModel)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.draw_info_data       = nil
    self.ele_list = {}
    self.cur_round = 1
    self.show_pro_state = 1
    self.is_draw_over = false
    local childCount = uiElemsBinder.tagLayout.childCount
    for i = 1,childCount do
        local tag_go = uiElemsBinder.tagLayout:GetChild(i - 1)
        local icon_go = uiElemsBinder.iconLayout:GetChild(i - 1)
        local name_go = uiElemsBinder.nameLayout:GetChild(i - 1)
        local pro_go  = uiElemsBinder.probLayout:GetChild(i - 1)
        local tag_img = tag_go:GetComponent("Image")
        local icon_img = icon_go:GetComponent("Image")
        local name_txt = name_go:GetComponent("Text")
        local pro_txt = pro_go:GetComponent("Text")
        local item = {
            tag = tag_img,
            icon = icon_img,
            name = name_txt,
            prob = pro_txt
        }
        table.insert(self.ele_list,item)
    end
end

function M:OnShow(draw_info_data)
    self.draw_info_data = TableUtil.CloneTable(draw_info_data)
    self.cur_round = self.draw_info_data.drawTimes + 1
    self.is_draw_over = self:GetIsDrawOver()
    self:SortTable(self.draw_info_data.drawPool)
    self.show_pro_state = 1
    self:RefreshInfo()
end

function M:SortTable(list)
    table.sort(list,function (a,b)
        local p_a = a.deafultProbability
        local p_b = b.deafultProbability
        return p_a < p_b
    end)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.rightBtn, self.OnClickRight)
    UITools.AddSelfClickHandle(self, uiElemsBinder.leftBtn, self.OnClickLeft)
    for idx,ele in pairs(self.ele_list or {} ) do
        UITools.AddSelfClickHandle(self, ele.icon.gameObject, self.OnClickGoods,idx)
    end
end

function M:GetIsDrawOver()
    local is_draw_all = true
    for k,item in pairs(self.draw_info_data.drawPool or {}) do
        if item.drawTimes <= 0 then
            is_draw_all = false
            break
        end
    end
    return is_draw_all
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

function M:OnClickRight()
    self.show_pro_state = 2
    self:RefreshInfo()
end

function M:OnClickLeft()
    self.show_pro_state = 1
    self:RefreshInfo()
end

function M:OnClickGoods(go,idx)
    local data = self.draw_info_data
    if data == nil then
        return
    end
    local pool_data = data.drawPool[idx]
    local award = pool_data.awards[1]
    if award == nil then
        return
    end
    if award.category == EnumDefine.Category.Item then
        UIHelper.ShowView(UIViewDef.ItemTips, {itemID = award.itemId, num = 1}, go.transform.position)
    end
end

function M:RefreshInfo()
    local data = self.draw_info_data
    if data == nil then
        return
    end
    local pool_data = data.drawPool
    for idx,v in ipairs(pool_data or {}) do
        local ele = self.ele_list[idx]
        local award = v.awards[1]
        ele.tag.sprite = self:GetStartSpr(v.rarity)
        if award then
            local show_pro = v.probability
            if self.show_pro_state == 2 then
                show_pro = v.deafultProbability
            end

            show_pro = string.format("%.2f",show_pro)

            if award.category == EnumDefine.Category.Item then
                local cfg = Configuration.item_config[award.itemId]
                if cfg then
                    ele.icon.sprite = self.uiResLoaderCmptCache:LoadItem(cfg.icon)
                    ele.icon:SetNativeSize()
                    ele.icon.transform.localScale = cache_vec3:Set(0.4,0.4,0.4)
                    ele.name.text = cfg.name.." x"..award.count
                end

                if self.show_pro_state == 2 then
                    ele.prob.text = show_pro.."%"
                else
                    if v.drawTimes > 0 then
                        ele.prob.text = string.format("<color=#CE3D8C>%s</color>",i18NStr.activity_urstyling4_tips_005)
                    else
                        if self.cur_round >= v.minDrawTimes then
                            ele.prob.text = show_pro.."%"
                        else
                            ele.prob.text = string.format(i18NStr.activity_urstyling4_tips_004,v.minDrawTimes)
                        end
                    end
                end

            elseif award.category == EnumDefine.Category.Skin then
                ele.icon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("BuPoDraw","qizhen_pop_icon_1")
                ele.icon:SetNativeSize()
                ele.name.text = i18NStr["skin_name_"..award.itemId].." x"..award.count
                if self.show_pro_state == 2 then
                    ele.prob.text = show_pro.."%"
                else
                    if v.drawTimes > 0 then
                        ele.prob.text = string.format("<color=#CE3D8C>%s</color>",i18NStr.activity_urstyling4_tips_005)
                    else
                        if self.cur_round >= v.minDrawTimes then
                            ele.prob.text = show_pro.."%"
                        else
                            ele.prob.text = string.format(i18NStr.activity_urstyling4_tips_004,v.minDrawTimes)
                        end
                    end
                end
            end
        end
    end

    local uiElemsBinder = self.uiElemsBinder
    if self.show_pro_state == 1 then
        uiElemsBinder.leftBtn:SetActive(false)
        uiElemsBinder.rightBtn:SetActive(true)
        if self.is_draw_over then
            uiElemsBinder.ctrlNum.text = i18NStr.activity_urstyling4_tips_008
        else
            uiElemsBinder.ctrlNum.text = string.format(i18NStr.activity_urstyling4_tips_007,self.cur_round)
        end
    else
        uiElemsBinder.leftBtn:SetActive(true)
        uiElemsBinder.rightBtn:SetActive(false)
        uiElemsBinder.ctrlNum.text = i18NStr.activity_urstyling4_tips_006
    end
end

function M:GetStartSpr(lv)
    local spr_name = ""
    if lv == 1 then
        spr_name = "qizhen_pop_icon_yellow"
    end
    if lv == 2 then
        spr_name = "qizhen_pop_icon_purple"
    end

    if lv == 3 then
        spr_name = "qizhen_pop_icon_blue"
    end
    local sp = self.uiResLoaderCmptCache:LoadAtlasSpr("ActivityClothDraw",spr_name)
    return sp
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.title.text = i18NStr.activity_urstyling4_title_001
    uiElemsBinder.subTltle1.text = i18NStr.activity_urstyling4_rule_001
    uiElemsBinder.contentTemp1.text = i18NStr.activity_urstyling4_rule_002
end

return M
