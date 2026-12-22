--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2026/11/25
    Comment     : 雀士成长，养成排行与新增造型
]]
local ReportWeeklyPageBase = require "UIView/ReportWeekly/ReportWeeklyPageBase"
local M                    = class(ReportWeeklyPageBase)
local Skin_Tags = {[1] = "center_item2_icon_skin_sp",[2] = "center_item2_icon_skin_ur"}

function M:Init()
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    self.item_eles,self.head_eles = {},{}
    for idx,go in ipairs(self.elemsBinder.items) do
        self.item_eles[idx] = CommonHelper.GetUIElemBinder(go)
    end
    self.elemsBinder.headItem:SetActive(false)
    self:UpdateLanguage()
end

function M:RefreshData()
    if self.is_destroyed then
        return
    end
    local data = self.reportWeeklyModel:GetGrowthReportData()
    local ele = self.elemsBinder
    ele.content1.text = data and string.format(i18NStr.weekly_report_role_17,#data.newSkins) or ""
    ele.content2.text = data and string.format(i18NStr.weekly_report_role_18,string.format("%d",data.awakenSkinCnt)) or ""
    self:RefreshCultivationData(data and data.cultivation or {})
    self:RefreshSkinData(data and data.newSkins or {})
end

function M:RefreshCultivationData(datas)
    --使用周报生成时的快照与服务端名次，不读取当前角色账户或重新排序。
    for idx,ele in ipairs(self.item_eles) do
        local data = datas[idx]
        ele.notEmpty:SetActive(data ~= nil)
        ele.headMask:SetActive(data ~= nil)
        ele.headEmpty:SetActive(data == nil)
        ele.empty.gameObject:SetActive(data == nil)
        ele.empty.text = i18NStr.RANK_EMPTY
        if data then
            ele.head.sprite = UIHelper.LoadHeadSimple(data.roleId,0,0,self.uiResLoaderCmptCache)
            ele.name.text = CommonHelper.GetRoleDefaultNickName(data.roleId,0,0)
            local status = data.isAwaken and EnumDefine.CultivateStatus.FinishedAwaken or EnumDefine.CultivateStatus.AbleCultivate
            local level,need_exp,remain_exp = self.playerModel:GetFeelLvData(status,data.feelValue,data.oathValue)
            local key = level > 0 and ("weekly_report_role_" .. (level + (data.isAwaken and 14 or 9)))
            local str = ""
            if data.isAwaken and level == 0 then
                --复用完整誓约名称及养成界面的Lv.显示方式。
                ele.level.text = i18NStr.CHARACTER_BOND_AFFECTION_1 .. "Lv.0"
            else
                ele.level.text = key and i18NStr[key] or "--"
                str = key and i18NStr[key] or "--"
            end

            if str == "--" then
                ele.level.text = i18NStr.weekly_report_role_10_lv0
            end

            ele.pgSlider.value = need_exp > 0 and math.min(1,remain_exp / need_exp) or 1
            --单个Text显示完整两行多语言，数量颜色由模板控制。
            ele.giftGet.text = i18NStr.weekly_report_role_9
            ele.giftNum.text = string.format(i18NStr.weekly_report_role_9_num,data.giftCnt)
        end
    end
end

function M:RefreshSkinData(datas)
    local ele = self.elemsBinder
    for idx,data in ipairs(datas) do
        local item = self.head_eles[idx]
        if not item then
            local go = FunctionUtil.newObject(ele.headItem,ele.content)
            item = CommonHelper.GetUIElemBinder(go)
            self.head_eles[idx] = item
        end
        item.go:SetActive(true)
        local config = Configuration.role_skin_config[data.skinId]
        item.head.sprite = UIHelper.LoadBigHead(config.role_id,data.skinId,0,self.uiResLoaderCmptCache)
        local tag = Skin_Tags[config.skin_level]
        item.levelTag.gameObject:SetActive(tag ~= nil)
        if tag then
            item.levelTag.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ReportWeeklyCultivateP2",tag)
            item.levelTag:SetNativeSize()
        end
    end
    for idx = #datas + 1,#self.head_eles do
        self.head_eles[idx].go:SetActive(false)
    end
    ele.skinsEmptyTxt.text = i18NStr.weekly_report_role_21
    ele.skinsEmptyTxt.gameObject:SetActive(#datas == 0)
    ele.skinScroll.gameObject:SetActive(#datas > 0)
    ele.skinScroll:StopMovement()
    local rows = math.ceil(#datas / 3)
    local height = rows * ele.headGrid.cellSize.y + math.max(0,rows - 1) * ele.headGrid.spacing.y
    ele.content.sizeDelta = Vector2.New(ele.content.sizeDelta.x,math.max(ele.skinScroll.viewport.rect.height,height))
    csharp.Util.ForceRebuildLayoutImmediate(ele.content)
    ele.skinScroll.verticalNormalizedPosition = 1
end

function M:OnShow()
    self:RefreshData()
end

function M:OnDestroy()
    for _,ele in ipairs(self.head_eles) do
        FunctionUtil.destroy(ele.go)
    end
    self.item_eles,self.head_eles,self.playerModel = nil,nil,nil
end

function M:UpdateLanguage()
    local ele = self.elemsBinder
    ele.title1.text = i18NStr.weekly_report_role_7
    ele.title2.text = i18NStr.weekly_report_role_8
    ele.getTitle.text = i18NStr.weekly_report_role_20
    self:RefreshData()
end

return M
