--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2022/2/17 19:48:20
    Comment: 角色音效
]]
--local TimerTable = require "Common/TimerTable"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local SimpleListView = require "UIView.Common.SimpleListView"
local UIToggleComp =  require "UIView.Common.UIToggleComp"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    local uiElemsBinder = self.uiElemsBinder
    self.sound_list_view = SimpleListView.new(uiElemsBinder.roleSounds, uiElemsBinder.roleSoundItem, self.OnInitSoundItem, self.OnUpdateSoundItem, self)

    local role_config = Configuration.role_config
    if self.role_config_data == nil then
        self.role_config_data = {}
        for roleID, role_cfg_item in pairs(role_config) do
            table.insert(self.role_config_data, role_cfg_item)
        end
    end

    --排序
    table.sort(self.role_config_data,function(a,b)
        if a and b then
            return a.id < b.id
        end
        return false
    end)
end

function M:OnShow()
    --self.timerTable = TimerTable.new()
    self.sound_list_view:UpdateListData(self.role_config_data)
end


--订阅事件
function M:OnInitEvent()
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
end

--取消订阅时间
function M:OnUnInitEvent()
    --Event.RemoveSelfListener(self)
end

function M:OnClose()
end

--界面销毁
function M:OnDestroy()
    
end

function M:OnSoundToggle(is_select, item_info)

    log("the elemsBinder is not nil %s",TableUtil.TOsS)

    local elem = item_info.elemsBinder
    elem.slider.interactable = is_select
    SoundManager.UpdateRoleVolumeToggle(item_info.data.id, is_select)
    if is_select == false then
        local eventStr = UIHelper.CreateEventKey("close_"..item_info.data.id);
        CommonHelper.GameFlowLog(eventStr);
    end
end

function M:OnSliderChange(go, value, item_info)
    SoundManager.UpdateRoleVolume(item_info.data.id, value)
end

function M:OnSliderLongPress(go,item_info)
    local eventStr = UIHelper.CreateEventKey("adjust_"..item_info.data.id);
    CommonHelper.GameFlowLog(eventStr);
end

function M:OnInitSoundItem(item_info)
    local elemsBinder = item_info.elemsBinder
    elemsBinder.toggle_comp = UIToggleComp.new(elemsBinder.toggle, true, nil, function(is_select, item_info)
        self:OnSoundToggle(is_select, item_info)
     end, item_info)
     UITools.AddSelfSliderListener(self, elemsBinder.slider.gameObject, self.OnSliderChange, item_info)
     UITools.AddSelfLongPressHandle(self, elemsBinder.slider.gameObject, self.OnSliderLongPress, item_info)
     return item_info
end

function M:OnUpdateSoundItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    elemsBinder.headImg.sprite = UIHelper.LoadHeadSimple(data.id, 0,0, self.uiResLoaderCmptCache)
    local all_volume_cfg_item = SoundManager.GetVolumeCfgItem(SoundCtrlType.AllSound)
    local volume_cfg_item = SoundManager.GetRoleVolumeCfgItem(data.id)
    elemsBinder.toggle_comp:SetSelect(volume_cfg_item.toggle and all_volume_cfg_item.toggle)
    elemsBinder.slider.value = volume_cfg_item.volume
    elemsBinder.slider.interactable = volume_cfg_item.toggle and all_volume_cfg_item.toggle
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.titleName.text = i18NStr.SET_ROLE_SOUND_TITLE
end

return M
