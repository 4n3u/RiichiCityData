--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2026/11/26
    Comment     : 周报分享界面
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local SummaryConfig = require "UIView/ReportWeekly/ReportWeeklySummaryConfig"
local KeywordStyle = require "UIView/ReportWeekly/ReportWeeklyKeywordStyle"
local HighlightConfig = require "UIView/ReportWeekly/ReportWeeklyHighLightConfig"
local MisfortuneConfig = require "UIView/ReportWeekly/ReportWeeklyMassacreConfig"
local HandUtil = require "UIView/ReportWeekly/ReportWeeklyHandUtil"
local UGUICapture = require "UIView/Common/UGUICapture"
local M          = class(UIViewBase)
local Save_Index = 0 --跨界面实例递增，关闭重开也不复用同秒文件名。
local Share_Urls = {
    line = "https://www.line.me",
    x = "https://x.com",
    fb = "https://www.facebook.com/login",
    ds = "https://discord.com",
}
local Rank_Modes = {4,3,16}
local Rank_Keys = {[4] = 3,[3] = 2,[16] = 4}
local Skin_Tags = {[1] = "center_item2_icon_skin_sp",[2] = "center_item2_icon_skin_ur"}
local Score_Names = {"manguan","tiaoman","beiman","sanbeiman","yiman","leijiyiman",
    "erbeiyiman","sanbeiyiman","sibeiyiman","wubeiyiman","liubeiyiman"}
local Hide_Paths = {
    "RoleBgNode/NameBg/EyeOpen","RoleBgNode/NameBg/EyeClose",
    "RankBox/NotEmpty/EyeOpen","RankBox/NotEmpty/EyeClose","RankBox/NotEmpty/RefreshHlBtn",
    "XiuXianNode/NotEmpty/RankRoot/EyeOpen","XiuXianNode/NotEmpty/RankRoot/EyeClose","XiuXianNode/NotEmpty/RefreshXXBtn",
    "HightLightNode/NotEmpty/RefreshHlBtn","CaseNode/NotEmpty/RefreshHlBtn","GroupNode/NotEmpty/RefreshHlBtn",
}
local function Int(value)
    return string.format("%.0f",value)
end
local function NoData()
    return i18NStr.weekly_report_share_pic_22
end
local function SetDataState(ele,has_data)
    ele.notEmpty:SetActive(has_data)
    ele.emptyTxt.gameObject:SetActive(not has_data)
    ele.emptyTxt.text = NoData()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.reportWeeklyModel = GameModules.ModelMgr:GetModel(EModelType.ReportWeeklyModel)
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    local ele = self.uiElemsBinder
    self.role_ele = CommonHelper.GetUIElemBinder(ele.roleBgNode)
    self.keyword_ele = CommonHelper.GetUIElemBinder(ele.keyWordNode)
    self.rank_ele = CommonHelper.GetUIElemBinder(ele.rankNode)
    self.casual_ele = CommonHelper.GetUIElemBinder(ele.xiuXianNode)
    self.study_ele = CommonHelper.GetUIElemBinder(ele.studyNode)
    self.highlight_ele = CommonHelper.GetUIElemBinder(ele.hightLightNode)
    self.case_ele = CommonHelper.GetUIElemBinder(ele.caseNode)
    self.growth_ele = CommonHelper.GetUIElemBinder(ele.groupNode)
    self.growth_head_ele = CommonHelper.GetUIElemBinder(self.growth_ele.headItem)
    self.card_eles = {}
    self.highlight_ele.cardTmp:SetActive(false)
    self.is_show,self.is_destroyed = false,false
end

function M:OnShow()
    self.is_show = true
    self.hide_name,self.hide_rank,self.hide_casual_rank = false,false,false
    self.rank_idx,self.casual_idx,self.highlight_idx,self.case_idx,self.growth_idx = 1,1,1,1,1
    self.user_data = self.playerModel:GetHomeUserBaseData(4)
    self:RefreshData()
    self.uiElemsBinder.scrollView:StopMovement()
    self.uiElemsBinder.scrollView.verticalNormalizedPosition = 1
    if not self.reportWeeklyModel:GetWeeklyReportData() then
        self.reportWeeklyModel:weeklyReport()
    end
end

function M:OnRefresh()
    self:RefreshData()
end

function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.mask,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.closeBtn,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.downLoadBtn,self.OnClickDownLoad)
    UITools.AddSelfClickHandle(self,uiElemsBinder.lineBtn,self.OnClickLine)
    UITools.AddSelfClickHandle(self,uiElemsBinder.xBtn,self.OnClickX)
    UITools.AddSelfClickHandle(self,uiElemsBinder.fBBtn,self.OnClickFb)
    UITools.AddSelfClickHandle(self,uiElemsBinder.dsBtn,self.OnClickDs)
    for _,go in ipairs({self.role_ele.eyeOpen,self.role_ele.eyeClose}) do
        UITools.AddSelfClickHandle(self,go,self.OnClickHideName)
    end
    for _,go in ipairs({self.rank_ele.eyeOpen,self.rank_ele.eyeClose}) do
        UITools.AddSelfClickHandle(self,go,self.OnClickHideRank)
    end
    for _,go in ipairs({self.casual_ele.eyeOpen,self.casual_ele.eyeClose}) do
        UITools.AddSelfClickHandle(self,go,self.OnClickHideCasualRank)
    end
    UITools.AddSelfClickHandle(self,self.rank_ele.refreshBtn,self.OnClickSwitch,"rank")
    UITools.AddSelfClickHandle(self,self.casual_ele.refreshXXBtn,self.OnClickSwitch,"casual")
    UITools.AddSelfClickHandle(self,self.highlight_ele.refreshHlBtn,self.OnClickSwitch,"highlight")
    UITools.AddSelfClickHandle(self,self.case_ele.refreshHlBtn,self.OnClickSwitch,"case")
    UITools.AddSelfClickHandle(self,self.growth_ele.refreshBtn,self.OnClickSwitch,"growth")
    Event.AddSelfListener(self,NetEvt.weeklyReport,self.OnWeeklyReport)
end

function M:OnWeeklyReport()
    if self.is_show then
        self:RefreshData()
    end
end

function M:RefreshData()
    local model = self.reportWeeklyModel
    local report = model:GetWeeklyReportData()
    local first,last = model:GetWeekDateRange()
    self.uiElemsBinder.time.text = first ~= "" and string.format("%d.%s - %s",math.floor(report.weekStart / 10000),first,last) or ""
    self.keyword_ele.title1.text = i18NStr.weekly_report_share_pic_1
    local keyword = report and report.hasReport and SummaryConfig.Keyword[report.keyword]

    local lan = LocalizationUtil.GetLanguage()
    local font_size = lan == LanguageType.English and 34 or 44
    if  keyword and i18NStr[keyword.titleKey] and lan == LanguageType.English then
        if utf8.len(i18NStr[keyword.titleKey]) >= 15 then
            font_size = 24
        end
    end
    self.keyword_ele.keyWord.text = keyword and i18NStr[keyword.titleKey] or ""
    self.keyword_ele.keyWord.fontSize = font_size
    KeywordStyle.Apply(self.keyword_ele.keyWord,self.keyword_ele.keywordGradient,keyword)
    self.rank_choices = {}
    for _,mode in ipairs(Rank_Modes) do
        local data = model:GetRankModeData(mode)
        if data and data.panel.roomCnt > 0 then
            self.rank_choices[#self.rank_choices + 1] = mode
        end
    end
    self.rank_idx = math.min(self.rank_idx or 1,math.max(1,#self.rank_choices))
    self.casual_data = model:HasCasualReportData() and model:GetCasualReportData() or nil
    self.casual_choices = {}
    local stats = self.casual_data and self.casual_data.stats
    if stats and (stats.couponIncome > 0 or stats.coinIncome > 0) then
        self.casual_choices[#self.casual_choices + 1] = "income"
    end
    if self.casual_data and #self.casual_data.ptCurve > 0 then
        self.casual_choices[#self.casual_choices + 1] = "rank"
    end
    self.casual_idx = math.min(self.casual_idx or 1,math.max(1,#self.casual_choices))
    self.highlight_data = model:HasHighlightReportData() and model:GetHighlightReportData() or nil
    self.highlight_choices = {}
    if self.highlight_data then
        local hs = self.highlight_data.stats
        self.highlight_choices[1] = "hand"
        if HighlightConfig.Room[hs.roomRuleId] then
            self.highlight_choices[#self.highlight_choices + 1] = "room"
        end
        if HighlightConfig.Week[hs.weekRuleId] then
            self.highlight_choices[#self.highlight_choices + 1] = "week"
        end
    end
    self.highlight_idx = math.min(self.highlight_idx or 1,math.max(1,#self.highlight_choices))
    local misfortune = model:GetMisfortuneReportData()
    self.case_choices = misfortune and misfortune.items or {}
    self.case_idx = math.min(self.case_idx or 1,math.max(1,#self.case_choices))
    self.growth_data = model:GetGrowthReportData()
    self.growth_choices = {}
    if self.growth_data then
        --与内页使用同一份板块选择及顺序，最多切换前两种。
        for idx = 1,math.min(2,#self.growth_data.blocks) do
            self.growth_choices[idx] = self.growth_data.blocks[idx]
        end
    end
    self.growth_idx = math.min(self.growth_idx or 1,math.max(1,#self.growth_choices))
    self.rank_ele.refreshBtn:SetActive(#self.rank_choices > 1)
    self.casual_ele.refreshXXBtn:SetActive(#self.casual_choices > 1)
    self.highlight_ele.refreshHlBtn:SetActive(#self.highlight_choices > 1)
    self.case_ele.refreshHlBtn:SetActive(#self.case_choices > 1)
    self.growth_ele.refreshBtn:SetActive(#self.growth_choices > 1)
    self:RefreshProfile()
    self:RefreshRank()
    self:RefreshCasual()
    self:RefreshStudy()
    self:RefreshHighlight()
    self:RefreshCase()
    self:RefreshGrowth()
end

function M:RefreshProfile()
    local ele,data = self.role_ele,self.user_data
    ele.name.text = self.hide_name and "*****" or (data and data.nickname or "")
    ele.eyeOpen:SetActive(not self.hide_name)
    ele.eyeClose:SetActive(self.hide_name)
    if data then
        ele.head.sprite = UIHelper.LoadCustomHead(data.headID or 0,data.roleID,data.skinID,data.model,self.uiResLoaderCmptCache)
        CommonHelper.SetAvatarFrame(data.profileFrameID,ele.avatar,Vector3.New(0,0,0),Vector3.New(1,1,1))
        CommonHelper.LoadTitle(ele.title,data.titleID,self.uiResLoaderCmptCache)
    end
end

function M:RefreshRank()
    local ele = self.rank_ele
    local mode = self.rank_choices[self.rank_idx]
    SetDataState(ele,mode ~= nil)
    ele.title1.text = i18NStr["weekly_report_share_pic_" .. (Rank_Keys[mode] or 3)]
    ele.rankedIcon:SetActive(mode ~= nil and not self.hide_rank)
    ele.ptVal.gameObject:SetActive(mode ~= nil and not self.hide_rank)
    ele.ptBg:SetActive(mode ~= nil and not self.hide_rank)
    ele.privateTxt.gameObject:SetActive(mode ~= nil and self.hide_rank)
    ele.privateTxt.text = i18NStr.namecard_module_name_201_secrecy
    ele.eyeOpen:SetActive(mode ~= nil and not self.hide_rank)
    ele.eyeClose:SetActive(mode ~= nil and self.hide_rank)
    ele.ptVal.text,ele.hLContent.text = "",""
    if not mode then
        return
    end
    local data = self.reportWeeklyModel:GetRankModeData(mode).panel
    local current = self.playerModel:GetHomeUserBaseData(mode == 16 and 4 or mode,mode == 16)
    if current then
        UIHelper.LoadRankedIcon(ele.rankedIcon,current.stageLevel,mode == 16 and 4 or mode,self.uiResLoaderCmptCache,mode == 16)
    end
    ele.ptVal.text = current and Int(current.stagePt) or ""
    local average = mode == 16 and string.format(i18NStr.weekly_report_share_pic_8,Int(data.avgEndPoints)) or string.format(i18NStr.weekly_report_share_pic_27,string.format("%.2f",data.avgRankDisplay))
    ele.hLContent.text = string.format(i18NStr.weekly_report_share_pic_5,Int(data.roomCnt)) .. "\n" .. average .. "\n" ..
        string.format(i18NStr["weekly_report_share_pic_" .. (data.ptChange > 0 and 6 or 7)],Int(data.ptChange))
end

function M:RefreshCasual()
    local ele,data = self.casual_ele,self.casual_data
    local selected = self.casual_choices[self.casual_idx]
    SetDataState(ele,selected ~= nil)
    ele.title1.text = i18NStr.weekly_report_casual_title_1
    ele.incomeTitle.text = i18NStr.weekly_report_casual_des_2
    ele.incomeRoot:SetActive(selected == "income")
    ele.rankRoot:SetActive(selected == "rank")
    local show_rank = selected == "rank" and not self.hide_casual_rank
    ele.rankIcon.gameObject:SetActive(show_rank)
    ele.rankPt.gameObject:SetActive(show_rank)
    ele.rankPt.transform.parent.gameObject:SetActive(show_rank)
    ele.privateTxt.gameObject:SetActive(selected == "rank" and self.hide_casual_rank)
    ele.privateTxt.text = i18NStr.namecard_module_name_201_secrecy
    ele.eyeOpen:SetActive(show_rank)
    ele.eyeClose:SetActive(selected == "rank" and self.hide_casual_rank)
    if selected == "income" then
        ele.currency1.text = string.format(i18NStr.weekly_report_casual_data_7,Int(data.stats.couponIncome))
        ele.currency2.text = string.format(i18NStr.weekly_report_casual_data_8,Int(data.stats.coinIncome))
    elseif selected == "rank" then
        local day = data.ptCurve[#data.ptCurve]
        ele.rankIcon.sprite = self.uiResLoaderCmptCache:LoadSprite("Icon/LeisureRankedIcon","ranked_" .. day.totalLevel)
        ele.rankPt.text = Int(day.totalPt)
        local pt = data.stats.weekPtChange
        ele.rankContent.text = string.format(i18NStr["weekly_report_share_pic_" .. (pt > 0 and 6 or 7)],Int(pt))
        if pt > 0 then
            ele.rankContent.text = ele.rankContent.text .. "\n" .. string.format(i18NStr.weekly_report_share_pic_9,Int(data.stats.surpassPct) .. "%")
        end
    end
end

function M:RefreshStudy()
    local ele = self.study_ele
    local data = self.reportWeeklyModel:GetAcademyReportData()
    local has_data = data ~= nil and data.signDays > 0
    SetDataState(ele,has_data)
    ele.title1.text = i18NStr.weekly_report_share_pic_11
    ele.content1.text = has_data and string.format(i18NStr.weekly_report_share_pic_25,Int(data.signDays)) or ""
    ele.content2.text = has_data and string.format(i18NStr.weekly_report_share_pic_26,Int(data.totalSignDays)) or ""
end

function M:RefreshHighlight()
    local ele,data = self.highlight_ele,self.highlight_data
    local selected = self.highlight_choices[self.highlight_idx]
    SetDataState(ele,selected ~= nil)
    ele.title1.text = i18NStr.weekly_report_share_pic_14
    ele.handRoot.gameObject:SetActive(selected == "hand")
    ele.handScore.gameObject:SetActive(selected == "hand")
    ele.handTags.gameObject:SetActive(selected == "hand")
    ele.resultImg.gameObject:SetActive(false)
    ele.fanRoot:SetActive(false)
    ele.icon:SetActive(selected ~= nil and selected ~= "hand")
    ele.content.gameObject:SetActive(selected ~= nil and selected ~= "hand")
    ele.subTitle.text,ele.content.text = "",""
    if not selected then
        return
    end
    local stats = data.stats
    if selected == "hand" then
        local title = i18NStr[HighlightConfig.Hand[stats.word1]]
        if stats.word1 == 48 and stats.handMode == 16 then
            title = i18NStr.weekly_report_highlight_danju_title_48_16tile
        elseif stats.word1 == 49 and stats.handMode == 16 then
            title = i18NStr.weekly_report_highlight_danju_title_49_16tile
        elseif stats.word1 == 68 and stats.handMode == 16 then
            title = i18NStr.weekly_report_highlight_danju_title_70_16tile
        end
        ele.subTitle.text = title or ""
        local tags = {}
        for idx,word in ipairs(stats.subWords) do
            if idx > 3 then
                break
            end
            if HighlightConfig.Hand[word] then
                local str = i18NStr[HighlightConfig.Hand[word]]
                if word == 48 and stats.handMode == 16 then
                    str  = i18NStr.weekly_report_highlight_danju_title_48_16tile
                elseif word == 49 and stats.handMode == 16 then
                    str = i18NStr.weekly_report_highlight_danju_title_49_16tile
                elseif word == 68 and stats.handMode == 16 then
                    str = i18NStr.weekly_report_highlight_danju_title_70_16tile
                end
                tags[#tags + 1] = str
            end
        end
        ele.handTags.text = table.concat(tags," · ")
        ele.handScore.text = string.format(i18NStr.Fury_Waves_Result_Log_Text_3,stats.handWinPoints)
        self:RefreshHand(data)
        local sprite
        if stats.handMode ~= 16 then
            sprite = Score_Names[stats.handScoreType]
        end
        ele.resultImg.gameObject:SetActive(sprite ~= nil)
        ele.fanRoot:SetActive(sprite == nil)
        if sprite then
            ele.resultImg.sprite = LocalizationUtil.GetLanSprite("settlement_text_" .. sprite,"RoomResultSingleNew",self.uiResLoaderCmptCache)
        else
            ele.fanNumTxt.text = Int(stats.handHuFang)
            ele.fanUnit.sprite = LocalizationUtil.GetLanSprite(stats.handMode == 16 and "settlement_text_tai" or "settlement_text_fan","RoomResultSingleNew",self.uiResLoaderCmptCache)
            ele.fanUnit:SetNativeSize()
        end
    elseif selected == "room" then
        local rule = HighlightConfig.Room[stats.roomRuleId]
        ele.subTitle.text = string.format(i18NStr[rule.titleKey],stats.roomValue)
        ele.content.text = string.format(i18NStr[rule.contentKey],stats.roomValue)
    else
        local rule = HighlightConfig.Week[stats.weekRuleId]
        ele.subTitle.text = i18NStr[rule.titleKey]
        if stats.weekRuleId == 4 then
            local keys = {[3] = "weekly_report_rank_tab_3",[4] = "weekly_report_rank_tab_2",[16] = "weekly_report_rank_bnt_1"}
            ele.content.text = HighlightConfig.FormatPromotion(i18NStr[keys[stats.weekPromoteMode]],stats.weekPromoteLevel)
        else
            ele.content.text = string.format(i18NStr[rule.contentKey],stats.weekValue)
        end
    end
end

function M:RefreshHand(data)
    local root = self.highlight_ele.handRoot
    local cards = HandUtil.BuildCards(data)
    local width = 0
    for _,card in ipairs(cards) do
        width = width + (card.is_win and 110 or 100) + (card.gap or 0)
    end
    local scale = math.min(0.85,root.rect.width / math.max(1,width),root.rect.height / 165)
    local x = -width * scale / 2
    for idx,card in ipairs(cards) do
        local item = self.card_eles[idx]
        if not item then
            local go = FunctionUtil.newObject(self.highlight_ele.cardTmp,root)
            item = {go = go,rtf = go:GetComponent("RectTransform")};
            self.card_eles[idx] = item
        end
        item.go:SetActive(true)
        UIHelper.ShowCardFlag(item.go,card.flag,self.uiResLoaderCmptCache)
        if card.covered then
            UIHelper.ShowCardBack(item.go,self.uiResLoaderCmptCache)
        end
        local size = card.is_win and scale * 1.1 or scale
        x = x + (card.gap or 0) * scale
        item.rtf.anchorMin,item.rtf.anchorMax = Vector2.New(0.5,0.5),Vector2.New(0.5,0.5)
        item.rtf.sizeDelta = Vector2.New(100,150)
        item.rtf.localScale = Vector3.New(size,size,1)
        item.rtf.anchoredPosition = Vector2.New(x + 50 * size,0)
        x = x + 100 * size
    end
    for idx = #cards + 1,#self.card_eles do
        self.card_eles[idx].go:SetActive(false)
    end
end

function M:RefreshCase()
    local ele = self.case_ele
    local item = self.case_choices[self.case_idx]
    local rule = item and MisfortuneConfig[item.misfortuneId]
    SetDataState(ele,rule ~= nil)
    ele.title1.text = i18NStr.weekly_report_share_pic_15
    ele.icon:SetActive(rule ~= nil)
    ele.subTitle.text = rule and i18NStr[rule.titleKey] or ""
    ele.content.text = rule and string.format(i18NStr[rule.contentKey],item.value) or ""
end

function M:RefreshGrowth()
    local ele,head = self.growth_ele,self.growth_head_ele
    local selected = self.growth_choices[self.growth_idx]
    SetDataState(ele,selected ~= nil)
    ele.title1.text = i18NStr.weekly_report_share_pic_16
    ele.headItem:SetActive(selected ~= nil)
    head.levelTag.gameObject:SetActive(false)
    ele.content.text = ""
    if not selected then
        return
    end
    local data = self.growth_data
    local role_id,skin_id = 0,0
    if selected == 1 then
        local item = data.usageTop[1];
        role_id = item.roleId
        ele.content.text = string.format(i18NStr.weekly_report_share_pic_17,CommonHelper.GetRoleDefaultNickName(role_id,0,0)) .. "\n" ..
            string.format(i18NStr.weekly_report_share_pic_18,string.format("%.2f%%",item.appearancePct),string.format("%.2f%%",item.winPct))
    elseif selected == 2 then
        role_id = data.newRoles[1].roleId
        ele.content.text = string.format(i18NStr.weekly_report_share_pic_19,CommonHelper.GetRoleDefaultNickName(role_id,0,0))
    elseif selected == 3 then
        skin_id = data.newSkins[1].skinId
        local config = Configuration.role_skin_config[skin_id];
        role_id = config.role_id
        ele.content.text = string.format(i18NStr.weekly_report_share_pic_20,CommonHelper.GetRoleDefaultNickName(role_id,0,0),CommonHelper.GetRealSkinName(skin_id))
        local tag = Skin_Tags[config.skin_level]
        head.levelTag.gameObject:SetActive(tag ~= nil)
        if tag then
            head.levelTag.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ReportWeeklyCultivateP2",tag)
        end
    else
        role_id = data.cultivation[1].roleId
        ele.content.text = string.format(i18NStr.weekly_report_share_pic_21,CommonHelper.GetRoleDefaultNickName(role_id,0,0))
    end
    head.head.sprite = UIHelper.LoadBigHead(role_id,skin_id,0,self.uiResLoaderCmptCache)
end

function M:OnClickSwitch(go,kind)
    if not self.is_show or self.is_destroyed then
        return
    end
    local choices = self[kind .. "_choices"]
    if #choices < 2 then
        return
    end
    local key = kind .. "_idx"
    self[key] = self[key] % #choices + 1
    local refresh = {rank = self.RefreshRank,casual = self.RefreshCasual,highlight = self.RefreshHighlight,
        case = self.RefreshCase,growth = self.RefreshGrowth}
    refresh[kind](self)
end

function M:OnClickHideName()
    if not self.is_show then
        return
    end
    self.hide_name = not self.hide_name
    self:RefreshProfile()
end

function M:OnClickHideRank()
    if not self.is_show then
        return
    end
    self.hide_rank = not self.hide_rank
    self:RefreshRank()
end

function M:OnClickHideCasualRank()
    if not self.is_show then
        return
    end
    self.hide_casual_rank = not self.hide_casual_rank
    self:RefreshCasual()
end

function M:GenerateTexture()
    if not self.is_show or self.is_destroyed then
        return nil
    end
    local report = self.reportWeeklyModel:GetWeeklyReportData()
    if not report or not report.hasReport then
        return nil
    end
    local texture = UGUICapture.Capture(self.uiElemsBinder.captureRoot,Hide_Paths)
    if not texture then
        return nil
    end
    FunctionUtil.destroy(self.share_texture)
    self.share_texture = texture
    return texture
end

function M:SavePhoto(texture)
    Save_Index = Save_Index + 1
    local name = string.format("riichicity_weekly_%s_%d.png",DateUtil.PrintCurDate(),Save_Index)
    csharp.Util.SaveTexture2D(texture,name)
    local path = csharp.Util.DataPath .. "/" .. name
    CommonHelper.MoveTSaveTexture(path,name)
end

function M:Share(channel)
    local texture = self:GenerateTexture()
    if not texture then
        return
    end
    if channel == "local" then
        self:SavePhoto(texture)
        CommonHelper.ShowTips((not csharp.Application.isMobilePlatform or csharp.Application.isEditor) and i18NStr.SAVE_PHOTO_SUCCESS_PC_TIP or i18NStr.SAVE_PHOTO_SUCCESS_TIPS)
    elseif not csharp.Application.isMobilePlatform or csharp.Application.isEditor then
        if Share_Urls[channel] then
            CommonHelper.OpenURL(Share_Urls[channel])
        end
    elseif channel == "line" then
        CommonHelper.LineShareTexture(texture)
    elseif channel == "fb" then
        CommonHelper.FacebookShareTexture(texture)
    elseif channel == "x" then
        CommonHelper.TwitterShareTexture(texture,i18NStr.weekly_report_share_des_shemei)
    else
        CommonHelper.DiscordShareTexture(texture,i18NStr.weekly_report_share_des_shemei)
    end
    --保存本地与渠道分享统一上报，不等待原生分享完成回调。
    self.reportWeeklyModel:ShareReport(function(rewards)
        if #rewards > 0 then
            CommonHelper.ShowReward(rewards)
        end
    end)
end

function M:OnUnInitEvent()
    UITools.RemoveSelfClickHandle(self)
    Event.RemoveSelfListener(self)
end

function M:OnClickClose()
    if not self.is_show or self.is_destroyed then
        return
    end
    self.is_show = false
    self:Close()
end

function M:OnClickDownLoad()
    self:Share("local")
end

function M:OnClickLine()
    self:Share("line")
end

function M:OnClickX()
    self:Share("x")
end

function M:OnClickFb()
    self:Share("fb")
end

function M:OnClickDs()
    self:Share("ds")
end

function M:OnClose()
    self.is_show = false
    FunctionUtil.destroy(self.share_texture)
    self.share_texture = nil
end

function M:OnDestroy()
    self.is_destroyed = true
    self:OnClose()
    for _,item in ipairs(self.card_eles) do
        FunctionUtil.destroy(item.go)
    end
    self.card_eles = {}
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder,self.uiResLoaderCmptCache)
    if self.is_show then    
        self:RefreshData()
    end
    uiElemsBinder.qRCodeTxt.text = i18NStr.weekly_report_check_report_des
end

return M
