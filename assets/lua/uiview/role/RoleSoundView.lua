--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/10/27 17:11:21
    Comment: 角色音效
]]
local TimerTable = require "Common/TimerTable"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    --self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    local uiElemsBinder = self.uiElemsBinder
   -- self.sound_list_view = UIListView.new(uiElemsBinder.listView, self.OnInitSoundItem, self.OnUpdateSoundItem, self)
    self.before_playing_info = nil
    self.role_info = nil
    self.cur_model = nil
end

function M:OnShow(role_info)
    self.role_info = role_info
    self.cur_model = role_info.model
    self.timerTable = TimerTable.new()
    --一色清美没有5001
   
    self:RefreshList(role_info)
    self:UpdateRoleInfo(role_info)
end

function M:OnRefresh(role_info)
    local old_role_id = self.role_info.roleID
    local is_reload = true
    self.role_info = role_info
    self.cur_model = role_info.model
    self:UpdateRoleInfo(role_info)
    if old_role_id == 10012 or  role_info.roleID == 10012 then
        self:RefreshList(role_info)
        is_reload = false
    end

    if is_reload then
       self.sound_list_view:ReloadDatas()
    end
end

--订阅事件
function M:OnInitEvent()
    Event.AddSelfListener(self, InternalEvt.local_change_role_model, self.OnLocalChangeRoleModel)
    Event.AddSelfListener(self, NetEvt.updateRoleInfo, self.OnUpdateRoleInfo)
end


--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    self.cur_play_idx = nil
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    self.on_play_sound_fun = nil
end

--界面销毁
function M:OnDestroy()
end

function M:RefreshList(role_info)
    if role_info.roleID == 10001 then
        local role_sound_config_10001 = Configuration.role_sound_config_10001
        if role_sound_config_10001 == nil then
            role_sound_config_10001 = {}
            Configuration.role_sound_config_10001 = role_sound_config_10001
            for _, cfg_item in ipairs(Configuration.role_sound_config) do
                if cfg_item.id ~= "5001" then
                    table.insert(role_sound_config_10001, cfg_item)
                end
            end
        end
        self.sound_list_view:UpdateListData(role_sound_config_10001)
    elseif role_info.roleID == 10012 then
        local sound_list = {}
        for k,v in pairs(Configuration.role_sound_config or {} ) do
             local only_one = SoundManager.IsNotSuchSound(10012,v.id) 
          
             if not only_one then
                table.insert(sound_list,v)
             end
        end
        self.sound_list_view:UpdateListData(sound_list)
    else
        self.sound_list_view:UpdateListData(Configuration.role_sound_config)
    end
end

function M:SetPlaySoundFun(func)
    self.on_play_sound_fun = func
end

function M:OnClickPlayBtn(go, item_info)

    local is_unlock = self:IsUnlock(item_info.data)
    if not is_unlock then
        return
    end

    if self.before_playing_info then
        local ele = self.before_playing_info.elemsBinder
        ele.stop:SetActive(false)
        ele.play:SetActive(true)   
        if self.cur_play_idx == item_info.data_idx then
           SoundManager.StopAudioByType(SoundType.RoleAuto)
           self.before_playing_info = nil
           self.cur_play_idx = nil
           return 
        end 
    end

    --play
    local elemsBinder = item_info.elemsBinder
    self.before_playing_info = item_info
    local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    local skin_id = 0
    if self.role_info.roleID == playerModel:GetCurRoleID() then
        skin_id = playerModel:GetUseSkinID()
    end
    local len = self.on_play_sound_fun(self.role_info.roleID,skin_id,self.cur_model, item_info.data.id, function()
        self.cur_play_idx = nil
        elemsBinder.stop:SetActive(false)
        elemsBinder.play:SetActive(true)
    end)
    if len ~= nil then
        elemsBinder.play:SetActive(false)
        elemsBinder.stop:SetActive(true)

        self.cur_play_idx = item_info.data_idx
        if self.txt_print_timer ~= nil then
            self.txt_print_timer:Stop()
            self.txt_print_timer = nil
        end
    end  
end

function M:OnInitSoundItem(itemGo)
    local item_info = {}
    local elemsBinder = CommonHelper.GetUIElemBinder(itemGo)
    item_info.elemsBinder = elemsBinder
    UITools.AddSelfClickHandle(self, itemGo, self.OnClickPlayBtn, item_info)
    return item_info
end

function M:IsUnlock(data)
    local is_unlock = data.unlock == 0
    if not is_unlock then
        if data.unlock == EnumDefine.RoleSoundUnlockType.Awake then
            if self.role_info.cultivateStatus >= EnumDefine.CultivateStatus.FinishedAwaken then
                is_unlock = true
            else
                if data.extra ~= nil and data.extra.lv ~= nil then
                    if self.cur_role_level >= data.extra.lv then
                        is_unlock = true
                    end
                end
            end
        end
    end
    return is_unlock
end

function M:OnUpdateSoundItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    local is_has_other_model = SoundManager.GetRoleSoundByModelExtension(self.role_info.roleID, EnumDefine.RoleModel.Black,data.id)
    if is_has_other_model then
        
        if self.cur_model == nil or self.cur_model == 0 then
            elemsBinder.name.text = i18NStr["new_sound_name_" .. data.id]
        elseif self.cur_model == 1 then
            local key = "new_sound_name_" .. data.id.."_"..self.cur_model
            elemsBinder.name.text = i18NStr[key]
        end
    else
        elemsBinder.name.text = i18NStr["sound_name_" .. data.id]
    end
    local is_unlock = self:IsUnlock(data)
    elemsBinder.playBtn:SetActive(is_unlock)
    elemsBinder.lock:SetActive(not is_unlock)
    if data_idx == self.cur_play_idx then
        elemsBinder.play:SetActive(false)
        elemsBinder.stop:SetActive(true)
    else
        elemsBinder.stop:SetActive(false)
        elemsBinder.play:SetActive(true)
    end
end

function M:OnLocalChangeRoleModel(new_model)
    self.cur_model = new_model
    self.cur_play_idx = nil
    self.sound_list_view:ReloadDatas()
end

function M:OnUpdateRoleInfo(data,req_data)

    if req_data.roleID == self.role_info.roleID then
        if self.role_info.roleID == 10012 or  req_data.roleID == 10012 then
            self.cur_play_idx = nil 
            self:RefreshList(self.role_info)
        end
   
        self.cur_model = req_data.model
        self.sound_list_view:ReloadDatas()
    end
end  

function M:UpdateRoleInfo(role_info)
    
    self.role_info = role_info
    local charging_config = Configuration.charging_config
    local cultivateStatus = role_info.cultivateStatus
    self.cur_role_level = 0
    if cultivateStatus == EnumDefine.CultivateStatus.AbleCultivate then
        for _, charging_item_cfg in ipairs(charging_config) do
            if charging_item_cfg.exp <= role_info.FeelValue then
                self.cur_role_level = charging_item_cfg.level
            end
        end
    elseif cultivateStatus == EnumDefine.CultivateStatus.AbleAwaken then
        self.cur_role_level = 5
    elseif cultivateStatus >= EnumDefine.CultivateStatus.FinishedAwaken then
        self.cur_role_level = 5
    end
    self.cur_play_idx = nil

end

return M
