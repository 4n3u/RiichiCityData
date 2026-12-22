--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2026/8/24 16:25:47
    Comment     : 
]]
local UIViewBase   = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)

local ClubLogType = {
    Join       = 1, -- 加入社团
    Exit       = 2, -- 退出社团
    RoleChange = 3, -- 调整职位
    StageUP    = 4, -- 段位提升
    ObtainSkin = 5, -- 获得造型
}

local ClubRole = {
    President     = 1, -- 社长
    VicePresident = 2, -- 副社长
    Admin         = 3, -- 管理
    Member        = 4, -- 普通社员
}

local Role2Key = {
    [ClubRole.President]     = "Club_Position_1",
    [ClubRole.VicePresident] = "Club_Position_2",
    [ClubRole.Admin]         = "Club_Position_3",
    [ClubRole.Member]        = "Club_Position_4"
}



function M:ctor()
end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.clubModel            = GameModules.ModelMgr:GetModel(EModelType.ClubModel)
    self.contentGo = uiElemsBinder.contentText
    self.titleGo = uiElemsBinder.titleGo
    self.container = uiElemsBinder.content
end

function M:OnShow()
    
    self.clubModel:clubActionLog()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)

    Event.AddSelfListener(self, NetEvt.clubActionLog, self.OnClubActionLog)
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

function M:GetTitleGo()
    local go = FunctionUtil.newObject(self.titleGo,self.container)
    return go
end

function M:GetContentGo()
    local go = FunctionUtil.newObject(self.contentGo,self.container)
    return go
end


function M:OnClubActionLog(list,req_data)
    
    local lan = LocalizationUtil.GetLanguage()
    log("the data is %s",TableUtil.ToString(list))
    local kv_list = {}
    for k,v in pairs(list or {}) do
        local time_str =  DateUtil.FormatServerTime7(v.createTime)
        if kv_list[time_str] == nil then
            kv_list[time_str] = {time = v.createTime,list = {}}
        end
        table.insert(kv_list[time_str].list,v)
    end

    local log_list = {}
    for k,v in pairs(kv_list or {}) do
        table.insert(log_list,v)
    end

    table.sort(log_list,function (a,b)
        return a.time > b.time
    end)

    for k,item in pairs(log_list or {}) do
        local titleGo = self:GetTitleGo()
        local ele1 = CommonHelper.GetUIElemBinder(titleGo)
        ele1.header.text = DateUtil.FormatServerTime7(item.time)
        for _,v in pairs(item.list or {}) do
            local time_str = DateUtil.FormatServerTime8(v.createTime)
            time_str = string.format("<color=#3FA8DE>%s</color>   ",time_str) 
            local contentGo = self:GetContentGo()
            local ele2 = CommonHelper.GetUIElemBinder(contentGo)
            if v.type == ClubLogType.Exit then
                ele2.contentText.text = time_str..string.format(i18NStr.Club_Invite_Log_Type_2,v.nickName)
            end
    
            if v.type == ClubLogType.Join then
                ele2.contentText.text = time_str..string.format(i18NStr.Club_Invite_Log_Type_1,v.nickName)
            end
    
            if v.type == ClubLogType.RoleChange then
                local key = Role2Key[v.newRole]
                local newRoleName = i18NStr[key]
                if lan == LanguageType.English then
                    ele2.contentText.text = time_str.. string.format(i18NStr.Club_Invite_Log_Type_3,v.nickName,newRoleName,v.changeRoleUserName or "")
                else
                    ele2.contentText.text = time_str.. string.format(i18NStr.Club_Invite_Log_Type_3,v.changeRoleUserName or "",v.nickName,newRoleName)
                end

            end
    
            if v.type == ClubLogType.ObtainSkin then
                local skinName = i18NStr["skin_name_"..v.skinId]
                ele2.contentText.text = time_str .. string.format(i18NStr.Club_Invite_Log_Type_5,v.nickName,skinName)
            end
    
            if v.type == ClubLogType.StageUP then
                local game_name = i18NStr.Club_Member_List_3
                local newLv = v.newLevel
                if v.playerCount == 3 then
                    game_name = i18NStr.Club_Member_List_4
                end
                if v.twNewLevel > 0 then
                    game_name = i18NStr.TAI_MAHJONG_RANK_2
                    newLv = v.twNewLevel
                end
                if lan == LanguageType.English then
                    ele2.contentText.text = time_str .. string.format(i18NStr.Club_Invite_Log_Type_4,v.nickName,i18NStr["STAGE_NAME_"..newLv],game_name)
                else
                    ele2.contentText.text = time_str .. string.format(i18NStr.Club_Invite_Log_Type_4,v.nickName,game_name,i18NStr["STAGE_NAME_"..newLv])     
                end
            end
        end
    end
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.titleTxt.text = i18NStr.Club_Log

end

return M

