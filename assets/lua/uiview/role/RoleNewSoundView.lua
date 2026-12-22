--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/10/27 17:11:21
    Comment: 角色音效
]]
local TimerTable      = require "Common/TimerTable"
local UIListView      = require "UIView/Common/UIListView"
local UIViewBase      = require "Modules/UIView/UIViewBase"
local SimpleListView  = require "UIView/Common/SimpleListView"
local MultiToggleComp = require "UIView.Common.MultiToggleComp"
local MechanismBox    = require "UIView/Role/MechanismBox"
local M = class(UIViewBase)
local cache_vec3 = Vector3.New(0, 0, 0)

local SoundEnumType = {
    Hall       = 1,
    FriendShip = 2,
    Play       = 3,
    FanXing    = 4
}
local SoundOrder = {SoundEnumType.Hall,SoundEnumType.FriendShip,SoundEnumType.Play,SoundEnumType.FanXing}

function M:ctor()

end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    local uiElemsBinder = self.uiElemsBinder
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    self.mechanismBox = MechanismBox.new(uiElemsBinder,self,2)
    self.sound_list_view = SimpleListView.new(uiElemsBinder.listView, uiElemsBinder.soundTypeItem, self.OnInitSoundType, self.OnUpdateSoundType, self)
    self.soundTypeList = {};
    self.before_playing_info = nil
    self.role_info = nil
    self.cur_model = nil
    self.cur_tag = 1;

end

function M:OnShow(role_info)
    self.role_info = role_info
    self.cur_model = role_info.model
    self.timerTable = TimerTable.new()
    self.is_reloads = {}
    --一色清美没有5001
    self:UpdateRoleInfo(role_info)
    self.mechanismBox:Refresh(role_info)
    self:RefreshList(role_info)

    local role_voice_list = self.playerModel:GetRoleVoicesList()
    if role_voice_list == nil then
        self.playerModel:getRoleVoices()
    end
end

function M:OnRefresh(role_info)
    self.role_info = role_info
    local old_role_id = self.role_info.roleID
    self.role_info = role_info
    self.cur_model = self.cur_model
    self:UpdateRoleInfo(role_info)
    self.mechanismBox:Refresh(role_info)
    self:RefreshList(role_info,true)
    if not self.playerModel:CheckRoleSkin(old_role_id) then
        self.playerModel:getSkinInfo(old_role_id)
    end
   
end

--订阅事件
function M:OnInitEvent()
    Event.AddSelfListener(self, InternalEvt.local_change_role_model, self.OnLocalChangeRoleModel)
    Event.AddSelfListener(self, InternalEvt.sysn_role_model, self.OnLocalChangeRoleModel)
    Event.AddSelfListener(self, NetEvt.updateRoleInfo, self.OnUpdateRoleInfo)
    Event.AddSelfListener(self, NetEvt.getRoleVoices,self.OnGetRoleVoices)
    Event.AddSelfListener(self, InternalEvt.changeRoleVoiceModel, self.RefreshCallDisplay)
    Event.AddSelfListener(self, NetEvt.getSkinInfo, self.OnGetSkinInfo)
end

function M:RefreshCallDisplay()
    self.mechanismBox:Refresh(self.role_info,true)
end

function M:OnGetSkinInfo()
    if self.role_info then
        self.mechanismBox:Refresh(self.role_info)
    end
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

function M:OnToggleTag(go,item_info)
    local list = self.sound_list_view.list_data
    for k,v in pairs(list) do
        if v.type ~= item_info.data.type then
            v.isFold = true
        end
    end
    item_info.data.isFold = not item_info.data.isFold;
    self.sound_list_view:ReloadDatas();
    if item_info.data.isFold == false then
        self.timerTable:Append(function()
            local totalHeight = self.uiElemsBinder.listView.rect.height
            local percent = (90*item_info.data_idx)/totalHeight
            self.sound_list_view:ScrollToPercent(1-percent)
        end, 0.1, 1)
    end
end

function M:OnInitSoundType( item_info )
    UITools.AddSelfClickHandle(self, item_info.itemGo, self.OnToggleTag, item_info)
    
end

function M:OnUpdateSoundType(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    elemsBinder.bg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("RoleNewInfo", "chess_material_title_voice_"..data.type)
    elemsBinder.audioType.text = data.desc
    if data.isFold == true or #data.soundList <= 0 then
        if elemsBinder.list.gameObject.activeSelf == true then
            elemsBinder.list.gameObject:SetActive(false)
        else
            elemsBinder.list.gameObject:SetActive(false)
        end
        elemsBinder.up:SetActive(true)
        elemsBinder.down:SetActive(false)
        elemsBinder.spacing:SetActive(true)
        elemsBinder.list.localScale = Vector3(1, 0, 1)
        elemsBinder.shadow:SetActive(false)
    else
        self.timerTable:Append(function ( ... )
            FunctionUtil.SetCanvasGroupAlpha(item_info.elemsBinder.listGroup,1)
        end,0.2,1)
        if elemsBinder.list.gameObject.activeSelf == false then
            elemsBinder.list.gameObject:SetActive(true)
            elemsBinder.list.localScale = Vector3(1, 0, 1)
            elemsBinder.list:DOScaleY(1,0.2);
        else
            elemsBinder.list.gameObject:SetActive(true)
        end
        elemsBinder.spacing:SetActive(false)
        elemsBinder.up:SetActive(false)
        elemsBinder.down:SetActive(true)
        elemsBinder.shadow:SetActive(true)
    end
    if data.type == 2 then
        elemsBinder.count.text = "<color=#ec7da7>"..data.unlockCount.."</color>/"..#data.soundList
    else
        elemsBinder.count.text = ""
    end
    if (self.is_reloads[data.type] == true or elemsBinder.listView == nil) and data.isFold == false  then
        self.is_reloads[data.type] = false
        local onInitSound = function (_self,child_item_info )
           UITools.AddSelfClickHandle(self, child_item_info.itemGo, self.OnClickPlayBtn, child_item_info)

           --child_item_info.itemGo.transform:DOScaleY(1,1)
        end
        local onUpdateSound = function (_self,child_item_info, child_data, child_data_idx )
            local elemsBinder = child_item_info.elemsBinder
            local is_has_other_model = SoundManager.GetRoleAudioHasOtherExtension(self.role_info.roleID,EnumDefine.RoleModel.Black,child_data.id)
            if is_has_other_model then
                if self.cur_model == nil or self.cur_model == 0 then
                    elemsBinder.name.text = i18NStr["new_sound_name_" .. child_data.id]
                elseif self.cur_model == 1 then
                    local key = "new_sound_name_" .. child_data.id.."_"..self.cur_model
                    elemsBinder.name.text = i18NStr[key]
                end
            else
                elemsBinder.name.text = i18NStr["sound_name_" .. child_data.id]
            end
            local is_unlock = self:IsUnlock(child_data)
            elemsBinder.playBtn:SetActive(is_unlock)
            elemsBinder.lock:SetActive(not is_unlock)
            if is_unlock then
                FunctionUtil.SetCanvasGroupAlpha(elemsBinder.canvasGroup, 1)
                elemsBinder.unlockDesc.text = "";
            else
                FunctionUtil.SetCanvasGroupAlpha(elemsBinder.canvasGroup, 0.7)
                if child_data.extra ~= nil and child_data.extra.lv ~= nil then
                    elemsBinder.unlockDesc.text = i18NStr["CHARACTER_PROFILE_VOICE_UNLOCK_lV"..child_data.extra.lv];
                elseif child_data.extra ~= nil and child_data.extra.awake ~= nil then
                    elemsBinder.unlockDesc.text = i18NStr.CHARACTER_PROFILE_VOICE_UNLOCK_AWAKE;
                elseif child_data.unlock == 2 then
                    elemsBinder.unlockDesc.text = i18NStr.CHARACTER_PROFILE_VOICE_UNLOCK_COMINGSOON;
                elseif child_data.unlock == 3 then
                    elemsBinder.unlockDesc.text = i18NStr.CHARACTER_PROFILE_VOICE_UNLOCK_LOGIN
                end
            end
            if child_data.id == self.cur_play_idx then
                elemsBinder.play:SetActive(true)
                elemsBinder.stop:SetActive(false)
            else
                elemsBinder.stop:SetActive(true)
                elemsBinder.play:SetActive(false)
            end
        end
        if elemsBinder.listView == nil then
            elemsBinder.listView = SimpleListView.new(elemsBinder.list, elemsBinder.soundItem, onInitSound, onUpdateSound, nil)
        end
        elemsBinder.listView:UpdateListData(data.soundList)
    end
end

--界面销毁
function M:OnDestroy()
    self.mechanismBox:Destroy()
end

function M:RefreshList(role_info,reload)
    local soundList = {};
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
        soundList = role_sound_config_10001
    elseif role_info.roleID == 10012 then
        local sound_list = {}
        for k,v in pairs(Configuration.role_sound_config or {} ) do
             local only_one = SoundManager.IsNotSuchSound(10012,v.id)
             if not only_one then
                table.insert(sound_list,v)
             end
        end
        soundList = sound_list
    else
        soundList = {}
        --联动角色去掉 unlock3的语音
        local cfgs =  Configuration.role_sound_config
        local role_cfg = Configuration.role_config[role_info.roleID]
        if role_cfg and role_cfg.camp == EnumDefine.CampMeleeTabType.Camp8 then
            for k,v in ipairs(cfgs or {} ) do
                if v.unlock ~= 3 then
                    table.insert(soundList,v)
                end
            end
        else
            soundList = cfgs
        end
    end


    self.soundTypeList = {};
    self.is_reloads = {}
    for k,v in pairs(soundList) do
        if self.soundTypeList[v.type] == nil then
            self.soundTypeList[v.type] = {};
        end
        if reload == true then
            self.is_reloads[v.type] = true
        end
        table.insert(self.soundTypeList[v.type],v);
    end

    local data = {};
    for k,v in pairs(SoundOrder) do
        local _list = self.soundTypeList[v];
        if _list == nil then
            _list = {};
        end
        local _IsFold = true;
        if self.cur_tag == k then
            _IsFold = false;
        end
        local item = {type=v,desc=i18NStr["CHARACTER_PROFILE_VOICE_TYPE"..v],isFold=_IsFold,soundList=_list,unlockCount=self:CheckUnlockCount(_list)};
        table.insert(data,item);
    end
    
    self.sound_list_view:UpdateListData(data);
    csharp.Util.ForceRebuildLayoutImmediate(self.uiElemsBinder.listView)
    self.is_reload = false
end


function M:CheckUnlockCount( list )
    local total = 0;
    for k,v in pairs(list) do
        if self:IsUnlock(v) then
            total = total + 1;
        end
    end
    return total;
end

function M:SetPlaySoundFun(func)
    self.on_play_sound_fun = func
end

function M:OnClickPlayBtn(go, item_info)

    local is_unlock = self:IsUnlock(item_info.data)
    if not is_unlock then
        item_info.elemsBinder.lockAnimator:Play("Lock_anim1",0,0)
        SoundManager.Play("role_charging_lock", SoundType.UI)
        return
    end

    if self.before_playing_info then
        local ele = self.before_playing_info.elemsBinder
        ele.stop:SetActive(true)
        ele.play:SetActive(false)   
        if self.cur_play_idx == item_info.data.id then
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
    local model = self.cur_model
    if self.role_info.roleID == playerModel:GetCurRoleID() then
        skin_id = playerModel:GetUseSkinID()
    end

    skin_id, model = self.mechanismBox:GetPlaySoundSkinId(self.role_info.roleID,skin_id,self.cur_model)

    local len = self.on_play_sound_fun(self.role_info.roleID,skin_id,model,item_info.data.id, function()
        self.cur_play_idx = nil
        elemsBinder.stop:SetActive(true)
        elemsBinder.play:SetActive(false)
    end)
    if len ~= nil then
        elemsBinder.play:SetActive(true)
        elemsBinder.stop:SetActive(false)

        self.cur_play_idx = item_info.data.id
        if self.txt_print_timer ~= nil then
            self.txt_print_timer:Stop()
            self.txt_print_timer = nil
        end
    end  
end

function M:IsUnlock(data)
    local is_unlock = data.unlock == 0 or data.unlock == 2
    local curDateTime = csharp.DateTime.Now
    if data.unlock == 3 then
        --节日当天解锁
        local flag = false
        if curDateTime.Year == 2025 then
            if data.id == "6002" then
                flag = DateUtil.IsInDay(1, 1)
            end
            if data.id == "6003" then
                flag = DateUtil.IsInDay(2, 14)
            end
            if data.id == "6004" then
                flag = DateUtil.IsInDay(4, 1)
            end
            if data.id == "6005" then
                flag = DateUtil.IsInDay(8, 29)
            end
            if data.id == "6006" then
                flag = DateUtil.IsInDay(10, 6)
            end
            if data.id == "6007" then
                flag = DateUtil.IsInDay(10, 31)
            end
            if data.id == "6008" then
                flag = DateUtil.IsInDay(12, 25)
            end
        else
            if data.id == "6002" then
                flag = DateUtil.IsInDay(1, 1)
            end
            if data.id == "6003" then
                flag = DateUtil.IsInDay(2, 14)
            end
            if data.id == "6004" then
                flag = DateUtil.IsInDay(4, 1)
            end
            if data.id == "6005" then
                flag = DateUtil.IsInLunarDay(7, 7)
            end
            if data.id == "6006" then
                flag = DateUtil.IsInLunarDay(8, 15) 
            end
            if data.id == "6007" then
                flag = DateUtil.IsInDay(10, 31)
            end
            if data.id == "6008" then
                flag = DateUtil.IsInDay(12, 25)
            end
        end
        if flag == false then
            local voices_list = self.playerModel:GetRoleVoicesList()
            if voices_list then
                for k,v in pairs(voices_list or {}) do
                    if v == tonumber(data.id) then
                        flag = true
                        break
                    end
                end
            end
        end
        return flag
    end

    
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
        local cmp = self.mechanismBox:GetComponent(EnumDefine.SpecialRole.LongGirl)
        if cmp then
            cmp:RefreshChangeModel(self.cur_model)
        end
    end
end  

function M:OnGetRoleVoices(data,req_data)
    self:RefreshList(self.role_info,true)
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

function M:UpdateLanguage()
    self.mechanismBox:UpdateLanguage()
end

return M
