local BaseCmp = require "UIView/MiniGame/Simulated/BaseCmp"
local TimerTable = require "Common/TimerTable"
local M = class(BaseCmp)

local AttrType = nil

local ActivityCfg = {
    [90001] = {
        name = "act_xmas2023_game_task_btn_90001",
        id = 90001,
        icon = "logo_7"
    },
    [90002] = {
        name = "act_xmas2023_game_task_btn_90002",
        id = 90002,
        icon = "logo_4"
    },
    [90003] = {
        name = "act_xmas2023_game_task_btn_90003",
        id = 90003,
        icon = "logo_6"
    },
    [90004] = {
        name = "act_xmas2023_game_task_btn_90004",
        id = 90004,
        icon = "logo_1"
    },
}

local LvCfg = {
    [0] = "act_xmas2023_game_task_tips_001",
    [1] = "act_xmas2023_game_task_tips_002",
    [2] = "act_xmas2023_game_task_tips_003",
    [3] = "act_xmas2023_game_task_tips_004"
}

local LvColor = {
    [0] = "<color=#7CA2B2>%s</color>",
    [1] =  "<color=#96D17E>%s</color>",
    [2] =  "<color=#E5B646>%s</color>",
    [3] = "<color=#F35C81>%s</color>",
}

local RoleCfg = {
    [10001] = "act_xmas2023_game_9000101",
    [10002] = "act_xmas2023_game_9000102",
    [10003] = "act_xmas2023_game_9000103",
    [10015] = "act_xmas2023_game_9000104",
    [20004] = "act_xmas2023_game_9000105",
    [20001] = "act_xmas2023_game_9000106",
    [10023] = "act_xmas2023_game_9000107",
    [10009] = "act_xmas2023_game_9000201",
    [10021] = "act_xmas2023_game_9000202",
    [20005] = "act_xmas2023_game_9000203",
    [10006] = "act_xmas2023_game_9000301",
    [10014] = "act_xmas2023_game_9000302",
    [20003] = "act_xmas2023_game_9000303",
    [10022] = "act_xmas2023_game_9000401"
}


local sound_cfg = {
    [10001] = 1028,
    [10002] = 4006,
    [10003] = 4007,
    [10015] = 4007,
    [20001] = 4006,
    [10023 ] = 3003,
    [10009 ] = 3001,
    [10021 ] = 4009,
    [20005 ] = 4004,
    [10006 ] = 5006,
    [10014 ] = 5002,
    [20003] = 4007,
    [10022] = 5012,
    [20004] = 5005,
}

--活动
function M:Create(go,parent,ins_type)
    self.super.Create(self,go,parent,ins_type)
    AttrType = self.parent:GetAttrType()
    self.datas = nil
    self.activity_eles = {}
    self.role_eles = {}
    self.timerTable = TimerTable.new()
    self.count_timer = nil
    self.place_id = nil
    self:InitEvent()
end

function M:InitEvent()
    local elemsBinder = self.elemsBinder
    for idx,go in pairs(elemsBinder.activitys or {}) do
        local ele = CommonHelper.GetUIElemBinder(go)
        table.insert(self.activity_eles,ele)
        UITools.AddSelfClickHandle(self,ele.go,self.OnClickItem,idx)
    end

    for idx,go in pairs(elemsBinder.roles or {}) do
        local ele = CommonHelper.GetUIElemBinder(go)
        table.insert(self.role_eles,ele)
        UITools.AddSelfClickHandle(self,ele.go,self.OnClickRole,idx)
    end
    UITools.AddSelfClickHandle(self,elemsBinder.backBtn,self.OnClickBack)
end

function M:Init(datas)
    self.super.Init(self)
    self:Refresh(datas)
end

function M:Refresh(datas)
    if datas == nil then
        return
    end
    self.datas = datas
    --刷新各种状态了
    for idx, ele in pairs(self.activity_eles or {} ) do
        local data = datas[idx]
        if data then
            ele.go:SetActive(true)
            local cfg = ActivityCfg[data.placeId]
            if cfg then
                ele.name.text = i18NStr[cfg.name]
                ele.icon.sprite = self.parent:LoadSimulatedIcon(cfg.icon)
                ele.icon.transform.localScale = Vector3.New(0.58,0.58,0.58)
                ele.icon.transform.localPosition = Vector3.New(0,-37,0)
                ele.icon:SetNativeSize()
            end
        else
            ele.go:SetActive(false)
        end
    end

    if self.place_id then
        local aim_data = nil
        for _,v in pairs(self.datas or {}) do
            if v.placeId == self.place_id then
                aim_data = v
                break
            end
        end
        self:RefreshRoles(aim_data)
    end

    self:RefreshTimes()
end

function M:RefreshTimes()
   --刷新剩余次数
   local elemsBinder = self.elemsBinder
   local less_count = self.parent:GetLessVisitTimes()
   local max_count = self.parent:GetMaxVisitTimes()
   elemsBinder.usageCount.text = string.format("%s/%s",less_count,max_count)    
end

function M:OnClickItem(go,idx)
    local data = self.datas[idx]
    if data == nil then
        return
    end
    local elemsBinder = self.elemsBinder
    elemsBinder.rootNode:SetActive(false)
    elemsBinder.roleNode:SetActive(true)
    self.place_id = data.placeId
    self:RefreshRoles(data)
end

function M:RefreshRoles(data)
    local role_list = data.roleList
    for idx,ele in pairs(self.role_eles or {}) do
        local role_data = role_list[idx]
        if role_data then
            ele.go:SetActive(true)
            ele.icon.sprite = self.parent:GetRoleHeadSprite(role_data.roleId,0,0)
            ele.icon:SetNativeSize()
            for _,go in pairs(ele.loves or {}) do
                if role_data.level >= _ then
                    go:SetActive(true)
                else
                    go:SetActive(false)
                end
            end
            for _,go in pairs(ele.levels or {}) do
                if role_data.level >= _ - 1 then
                    go:SetActive(true)
                else
                    go:SetActive(false)
                end
            end
            ele.levelName.text = i18NStr[LvCfg[role_data.level]]
        else
            ele.go:SetActive(false)
        end
    end
end

function M:Destroy()
    self:StopCountDownTimer()
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
end

function M:StopCountDownTimer()
    if self.count_timer then
        self.count_timer:Stop()
        self.count_timer = nil
    end
end

function M:OnClickRole(go,idx)
    local has_times = self.parent:GetLessVisitTimes() > 0 
    if not has_times then
        CommonHelper.ShowTips(i18NStr.act_xmas2023_game_task_tips_005)
        return 
    end
    local aim_data = self.place_data
    for _,v in pairs(self.datas or {}) do
        if v.placeId == self.place_id then
            aim_data = v
            break
        end
    end
    if aim_data == nil then
        return
    end
    local role_data = aim_data.roleList[idx]
    self.parent:DoVisitCtrl(self.place_id,role_data.roleId)
end

function M:OnClickBack()   
    local elemsBinder = self.elemsBinder
    elemsBinder.rootNode:SetActive(true)
    elemsBinder.roleNode:SetActive(false)
end

function M:ShowSuccessTip(req_data)
    if req_data == nil then
        return 
    end

    local aim_data = nil
    for k,v in pairs(self.datas or {}) do
        if v.placeId == req_data.placeId then
            for _,role in pairs(v.roleList or {}) do
                if role.roleId == req_data.roleId then
                    aim_data = role
                    break
                end
            end
        end
        if aim_data then
            break
        end
    end
    if aim_data == nil then
        return
    end

    local is_play_sound = self.parent:GetRoleAldPlaySound(aim_data.roleId)
    if not is_play_sound then
        local auido_name = sound_cfg[aim_data.roleId]
        if auido_name then 
            SoundManager.StopAudioByType(SoundType.Voice)
            SoundManager.PlayWithRole(aim_data.roleId,0,0,auido_name,SoundType.Voice)
            self.parent:SetRoleSoundAldPlay(aim_data.roleId)
        end
    end

    local name = i18NStr[LvCfg[aim_data.level]]
    local des = i18NStr[RoleCfg[aim_data.roleId]]
    local color = LvColor[aim_data.level]
    local xiname = string.format(color,name)
    local gaunxi = string.format(i18NStr.act_xmas2023_game_fl_change,xiname)
    local attr_name = self.parent:GetAttrName(AttrType.Social)
    local str = string.format("%s,%s (%s+5)",des,gaunxi,attr_name)
    local elemsBinder = self.elemsBinder
    elemsBinder.activityNoticeNode:SetActive(false)
    elemsBinder.activityNoticeNode:SetActive(true)
    elemsBinder.actNoticeContent.text = str
    self:StopCountDownTimer()
    self.count_timer = self.timerTable:Append(function ()
        elemsBinder.actNoticeContent.text = ""
        elemsBinder.activityNoticeNode:SetActive(false)
    end,2,1)
end

function M:UpdateLanguage()

end

return M