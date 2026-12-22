--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/11/9 15:18:48
    Comment: 麻将术语库
]]
---@class MahjongGlossaryModel
local M = class()

--网络消息
local RSP = {}

--此模块使用到的事件定义
InternalEvt.jumpToGlossaryId = "jumpToGlossaryId"

local _instance
--初始化
function M:Init()
    _instance = self
    self:InitGlossaryLibrary()
end

--清理
function M:Release()
    _instance = nil
end

function M:InitGlossaryLibrary()
    self.glossaryLibraryTypeCfg = {}
    self.glossaryLibraryTypeData = {}
    self.glossaryLibraryAllCfg = {}
    for i,glossaryLibraryCfg in pairs(Configuration.glossary_config) do
        table.insert(self.glossaryLibraryAllCfg,glossaryLibraryCfg)
        for _,type in pairs(glossaryLibraryCfg.type) do
            if self.glossaryLibraryTypeCfg[type] == nil then
                self.glossaryLibraryTypeCfg[type] = {}
            end
            table.insert(self.glossaryLibraryTypeCfg[type],glossaryLibraryCfg)

            if self.glossaryLibraryTypeData[type] == nil then
                self.glossaryLibraryTypeData[type] = {}
            end
            local glossaryStr = i18NStr["study_lexicon_title_dictionary_"..glossaryLibraryCfg.id]
            local data = {}
            data.cfgId = glossaryLibraryCfg.id
            data.glossaryName = glossaryStr
            table.insert(self.glossaryLibraryTypeData[type],data)
        end
    end
    self.allCfgData = {}
    for i,glossaryLibraryCfg in pairs(self.glossaryLibraryAllCfg) do
        local glossaryStr = i18NStr["study_lexicon_title_dictionary_"..glossaryLibraryCfg.id]
        local data = {}
        data.cfgId = glossaryLibraryCfg.id
        data.glossaryName = glossaryStr
        table.insert(self.allCfgData,data)
    end
end

--检测一些不安全的特殊字符串，加上转义字符
function M:CheckSafeMatchStr(matchStr)
   --[[ local startIndex,endIndex = string.find(matchStr,"%%*%.*%(*%)*%[*%+*%-*%**%?*%^*%$")
    if startIndex and endIndex then

    end]]
    --为了防止用户输入特殊字符，需要在所有特殊字符下强制加上转义字符 "%"
    matchStr =  string.gsub(matchStr, "%%", "%%%%")
    matchStr =  string.gsub(matchStr, "%.", "%%.")
    matchStr =  string.gsub(matchStr, "%(", "%%(")
    matchStr =  string.gsub(matchStr, "%)", "%%)")
    matchStr =  string.gsub(matchStr, "%[", "%%[")
    matchStr =  string.gsub(matchStr, "%+", "%%+")
    matchStr =  string.gsub(matchStr, "%-", "%%-")
    matchStr =  string.gsub(matchStr, "%*", "%%*")
    matchStr =  string.gsub(matchStr, "%?", "%%?")
    matchStr =  string.gsub(matchStr, "%^", "%%^")
    matchStr =  string.gsub(matchStr, "%$", "%%$")
    return matchStr
end

local gisub = function(s, pat, repl, n)
    pat = string.gsub(pat, '(%a)', function (v) return '['..string.upper(v)..string.lower(v)..']' end)
    if n then
        return string.gsub(s, pat, repl, n)
    else
        return string.gsub(s, pat, repl)
    end
end

--[[str = "sample abc Ab"
str2 = gisub(str, "ab", "**")
-- "sample **c **"]]

function M:NoCaseStr(str)
    local noCaseMatchStr = string.gsub(str, '(%a)', function (v) return '['..string.upper(v)..string.lower(v)..']' end)
    return noCaseMatchStr
end

function M:CheckMatchStr(matchStr,glossaryLibraryType)
    if self:IsNull(matchStr) then
        return self.allCfgData
    end
    matchStr = self:CheckSafeMatchStr(matchStr)
    if LocalizationUtil.GetLanguage() == LanguageType.English then
        matchStr = self:NoCaseStr(matchStr)
    end
    glossaryLibraryType = glossaryLibraryType or EnumDefine.GlossaryType.All
    local libraryLists = self.glossaryLibraryTypeCfg[glossaryLibraryType]
    --1-全部、2-新手常见、3-麻将牌、4-对局相关、5-成绩计算、6-其他
    self.curSearchList = {}
    for i,glossaryLibraryCfg in pairs(libraryLists) do
        local glossaryStr = i18NStr["study_lexicon_title_dictionary_"..glossaryLibraryCfg.id]
        local startIndex,endIndex = string.find(glossaryStr,matchStr)
        if startIndex and endIndex then
            local hightLightStr = string.sub(glossaryStr, startIndex, endIndex)
            local safeMatchStr = self:CheckSafeMatchStr(hightLightStr)
            local serchStr = string.gsub(glossaryStr,safeMatchStr,string.format("<color=#FFF43E>%s</color>",hightLightStr))
            local data = {}
            data.cfgId = glossaryLibraryCfg.id
            data.glossaryName = serchStr
            table.insert(self.curSearchList,data)
        end
    end

    return self.curSearchList
end

function M:GetCurMatchData()
    return self.curSearchList
end

function M:GetCfgDataByType(glossaryType)
    return self.glossaryLibraryTypeData[glossaryType]
end

function M:IsNull(text)
    if text == nil then
        return true
    end
    local input = text
    if string.match(input, "^%s*$") then
        return true
    else
        return false
    end
end


---@class GlossaryConentData
---@field type number 1:普通文本  2:图片 3:标题
---@field conentText string 普通文本
---@field pictureType number 图片类型 0
---@field picturePath string 图片名
---@field jumpType number 跳转类型
---@field jumpId number 跳转id
---@field titleStr string 标题

--<#Picture@图片多语言类型-图片名#> (注意，分割符合是减号-，因为图片名字带_)
--图片多语言类型1 （无需多语言，独立一张图） 图片多语言类型2 （需多语言，无需填后缀 _jp/_chs/_cn..这些）
--图片插入例子 <#Picture@1-picturepath#> <#Picture@2-picturepath#>

--<#Jump@跳转类型_跳转id@跳转文本#> 如果跳转类型为1（内部），那么跳转id就是词条id，如果跳转类型为2（外部），那么跳转id是程序跟策划约定的跳转
--（如 外部跳转id为1：帮助列表-番型役种 外部跳转id为2：帮助列表-点数计算表 外部跳转id为3：个人主页-生涯概览-数据 ）
--跳转例子<#Jump@1_90@woshitiaozhuan#> <#Jump@2_3@woshitiaozhuan#>
function M:TransGlossaryStr(str)
    if str == nil or str == "" then
        return str
    end
    local glossaryConentDatas = {}
    while string.find(str,"<#.-#>") do
        local x,y = string.find(str, "<#.-#>")
        local conentDatas = self:TransGlossary(str,x,y)
        if type(conentDatas) == "string" then
            str = conentDatas
        else
            if conentDatas and #conentDatas > 0 then
                for i,conentData in pairs(conentDatas) do
                    table.insert(glossaryConentDatas,conentData)
                end
            end
            str = string.sub(str, y+1)
        end
    end
    if str ~= "" then
        ---@type GlossaryConentData
        local conentTextData
        conentTextData ={}
        conentTextData.type = 1
        conentTextData.conentText = str
        table.insert(glossaryConentDatas,conentTextData)
    end
    return glossaryConentDatas
end

--格式的数据
function M:TransGlossary(str,x,y)
    --字符串前半部分纯文本数据生成
    ---@type GlossaryConentData[]
    local conentDatas = {}
    ---@type GlossaryConentData
    local conentTextData
    local plainTextStr = string.sub(str, 1, x-1)
    if plainTextStr and plainTextStr ~= "" then
        conentTextData ={}
        conentTextData.type = 1
        conentTextData.conentText = plainTextStr
    end

    --字符串后半部分额外数据生成
    local specialpackStr = string.sub(str,x+2,y-2)
    ---@type GlossaryConentData
    local conentData = {}
    local splitStr = string.split(specialpackStr, '@')
    local specialTypeStr = splitStr[1]
    local specialStr = splitStr[2]
    if specialTypeStr == "Picture" then
        local splitStr2 = string.split(specialStr, '-')
        local pictureType = splitStr2[1]
        local picturePath = splitStr2[2]
        conentData.type = 2
        conentData.pictureType = pictureType
        conentData.picturePath = picturePath
    elseif specialTypeStr == "Jump" then
        local jumpStr = splitStr[3]
        local splitStr2 = string.split(specialStr, '_')
        local jumpType = splitStr2[1]
        local jumpId = splitStr2[2]
        --<link=funname,paramsStr</link> fnOnHrefClick
        local jumpFunNameStr,jumpParamStr
        if jumpType == "1" then
            jumpFunNameStr = "JumpGlossaryFun"
        elseif jumpType == "2" then
            jumpFunNameStr = "JumpExFun"
        end
        local linkStr = string.format("<color=#2B91FF><link=%s,%s>%s</link></color>",jumpFunNameStr,jumpId,jumpStr)
        if conentTextData == nil then
            conentTextData = {}
            conentTextData.type = 1
            conentTextData.conentText = ""
        end
        conentTextData.conentText = conentTextData.conentText .. linkStr
        local lastStr = string.sub(str, y+1)
        str = conentTextData.conentText .. lastStr
        return str
    end
    if conentTextData then
        table.insert(conentDatas,conentTextData)
    end
    if conentData then
        table.insert(conentDatas,conentData)
    end
    return conentDatas
end

function M:JumpToFun(funName,paramStr)
    local jumpId = tonumber(paramStr)
    if funName == "JumpGlossaryFun" then
        Event.Brocast(InternalEvt.jumpToGlossaryId,jumpId)
    elseif funName == "JumpExFun" then
        if jumpId == 1 then
            UIHelper.ShowView(UIViewDef.GameHelpDetail,EnumDefine.GameHelpType.FanType)
        elseif jumpId == 2 then
            UIHelper.ShowView(UIViewDef.GameHelpDetail,EnumDefine.GameHelpType.PointCalculate)
        elseif jumpId == 3 then
            --UIHelper.ShowView(UIViewDef.PersonalPopup, 4,nil,nil,nil,3)
            ---@type PlayerModel
            local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
            local playerId = playerModel:GetUserID()
            UIHelper.ShowView(UIViewDef.PersonalPopup, playerId,4,nil,nil,nil,nil,3)
        elseif jumpId == 4 then
            UIHelper.ShowView(UIViewDef.GameHelpDetail,EnumDefine.GameHelpType.Segment,2,3)
        end
    end
end

--region-----------------------------------------REQ----------------------------

--[[function M:newerPoolShop()
    self:SetUserDraw(true)
    local data = {pool = EnumDefine.CardPoolType.NewbePool}
    HttpUtil.MjGamePost("store/newerPoolShop", data, RSP.newerPoolShop, nil)
end]]
--endregion--------------------------------------REQ----------------------------

--region-----------------------------------------RSP----------------------------
--[[function RSP.newerPoolShop(data, req_data)
    Event.Brocast(NetEvt.newerPoolShop, data.shop, req_data)
end]]
--endregion--------------------------------------RSP----------------------------
return M
