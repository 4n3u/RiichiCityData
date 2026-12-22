
local SimpleListView   = require "UIView.Common.SimpleListView"
local MultiToggleComp  = require "UIView.Common.MultiToggleComp"
local TimerTable       = require "Common/TimerTable"
local M           = class()

function M:ctor(go,uiResLoaderCmptCache,parent)
    self.go                   = go
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.parent               = parent
    self.elemsBinder          = CommonHelper.GetUIElemBinder(self.go)
    self.playerModel          = GameModules.ModelMgr:GetModel(EModelType.Player)
    self.bagpackModel         = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    self.clubModel            = GameModules.ModelMgr:GetModel(EModelType.ClubModel)
    self.emoji_list_view      = nil
    self.tabs                 = nil
    self.role_id              = 0
    self.emojo_datas          = nil
    self.role_data            = nil
    self.skin_info_list       = nil
    self.grayMaterial         = self.elemsBinder.gray.material
    self.normalMaterial       = nil
    self.select_tab_idx       = 1
    self.customer_emoji_list  = {}
    self.last_send_time       = 0
    self.timerTable           = nil
    self.clean_cd             = false
    self:Init()
    self:InitEvent()
    self:UpdateLanguage()
    self:InitData()
end

function M:Init()
    local elemsBinder = self.elemsBinder
    self.emoji_list_view = SimpleListView.new(elemsBinder.content,elemsBinder.imgItem, self.OnInitEmjItem, self.OnUpdateEmjItem, self)
    self.tabs  = MultiToggleComp.new(elemsBinder.tabs, 1, nil, self.OnTabChange, self)
    self.timerTable = TimerTable.new()
end

function M:InitEvent()
    local elemsBinder = self.elemsBinder
    Event.AddSelfListener(self, NetEvt.getSkinInfo, self.OnGetSkinInfo)
    elemsBinder.mask.onPointEvent = function()
        self:SetActive(false)
    end
end

function M:InitData()

    local catch_skin_data = self.playerModel:GetRoleSkinListData()
    self.role_id = self.playerModel:GetHallRoleID()
    if catch_skin_data == nil or (not self.clubModel.is_init_emoji_info) then
        self.playerModel:getSkinInfo(self.role_id)
        return
    end
    local catch_role_data = self.playerModel:GetRoleListData()
    self.emojo_datas = Configuration.GetRoleEmojo(self.role_id)
    self.skin_info_list = catch_skin_data[self.role_id]
    for _, role_data in ipairs(catch_role_data) do
        if role_data.roleID == self.role_id then
            self.role_data = role_data
            break
        end  
    end

    if self.skin_info_list ~= nil and self.role_data ~= nil then
        Configuration.SortEmojiList(self.emojo_datas, self.skin_info_list, self.role_data.cultivateStatus >= EnumDefine.CultivateStatus.FinishedAwaken)
    end

    --背包装备的表情包
    local equipInfo = self.bagpackModel:GetEquipInfo(EnumDefine.ItemType.Emoji)
    if equipInfo then
       --自定义的表情包资源
       self.customer_emoji_list = {}
       for k,id in pairs(equipInfo.RandItemIDs or {}) do
           local item_cfg = Configuration.item_config[id]
           if item_cfg then
               local _id = tonumber(item_cfg.poster_folder)
               local emojo_datas = Configuration.GetRoleEmojo(_id)
               for _,v in pairs(emojo_datas or {}) do
                   if v.name == item_cfg.anim_name then  
                       local copy_data = TableUtil.CloneTable(v)
                       copy_data.id = id
                       table.insert(self.customer_emoji_list,copy_data)
                       break
                   end
               end 
           end
       end
    end

    --普遍表情包
    self.emoji_list_view:UpdateListData(self.emojo_datas or {})
end

function M:OnGetSkinInfo(data,req_data)
    self.clubModel.is_init_emoji_info = true
    self:InitData()
end


function M:SetActive(flag)
    self.go:SetActive(flag)  
    if self.clean_cd then
       self:OnTabChange(self.select_tab_idx)
    end
end

function M:IsActive()
    return self.go.activeSelf
end

function M:OnTabChange(idx,pre_idx)
    local elemsBinder = self.elemsBinder
    self.select_tab_idx  = idx
    if idx == 1 then
        self.emoji_list_view:UpdateListData(self.emojo_datas)
        elemsBinder.customerTipTxt.gameObject:SetActive(false)
    else
        self.emoji_list_view:UpdateListData(self.customer_emoji_list)
        elemsBinder.customerTipTxt.gameObject:SetActive(#self.customer_emoji_list <= 0)
    end
end

function M:OnInitEmjItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.go, self.OnClickEmjItem,item_info)
end

function M:OnUpdateEmjItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    item_info.data = data
    UIHelper.LoadEmoticonIcon(self.uiResLoaderCmptCache,elemsBinder.image,data.atlas_name, data.name, data.show_idx,data.isSpine)
    local finish_awake = false
    if self.role_data ~= nil then
        finish_awake = self.role_data.cultivateStatus >= EnumDefine.CultivateStatus.FinishedAwaken
    end
    local is_lock = data.anim_info.is_awake and not finish_awake
    elemsBinder.unlock_root:SetActive(is_lock)
    local unlock_tips_res = "personal_icon_tips"
    if data.anim_info.skin_id ~= nil then
        local is_get = false
        if self.skin_info_list ~= nil then
            for _, skin_data in ipairs(self.skin_info_list) do
                if skin_data.skinID == data.anim_info.skin_id then
                    is_get = skin_data.ownemoticon
                    break
                end
            end
        end
        elemsBinder.unlock_root:SetActive(not is_get)
        unlock_tips_res = "personal_icon_tips2"
        if not is_get then
            elemsBinder.unlock_tips:SetActive(true)
            elemsBinder.unlock_dec.text = CommonHelper.GetEmojiUnlockTips(data.anim_info.skin_id)
        end
    else
        if is_lock then
            elemsBinder.unlock_tips:SetActive(true)
            elemsBinder.unlock_dec.text = i18NStr.CHARACTER_PROFILE_INTRODUCTION_EMOTES_AWAKE
        end
    end
    if self:IsCD() then
        elemsBinder.image.material = self.grayMaterial
    else
        elemsBinder.image.material = self.normalMaterial
    end
end

function M:IsCD()
    return os.time() - self.last_send_time < 2
end

function M:StartCD(last_send_time)
    if os.time() - self.last_send_time < 2 then
        --cd 中
        return
    end
    self.clean_cd = false
    self.last_send_time = last_send_time
    self.timerTable:Append(function ()
        if self:IsActive() then
            self:OnTabChange(self.select_tab_idx)
            self.clean_cd = true
        end
    end,2,1)
end

function M:OnClickEmjItem(go,item_info)
    if self:IsCD() then
        CommonHelper.ShowTips(i18NStr.Club_Info_Chat_Error_2)
        return
    end
    local finish_awake = false
    if self.role_data ~= nil then
        finish_awake = self.role_data.cultivateStatus >= EnumDefine.CultivateStatus.FinishedAwaken
    end
    local is_lock = item_info.data.anim_info.is_awake and (not finish_awake)
    if is_lock then
        return
    end
    if item_info.data.anim_info.skin_id ~= nil then
        local is_get = false
        if self.skin_info_list ~= nil then
            for _, skin_data in ipairs(self.skin_info_list) do
                if skin_data.skinID == item_info.data.anim_info.skin_id then
                    is_get = skin_data.ownemoticon
                    break
                end
            end
        end
        if not is_get then
            return
        end
    end
    self:SetActive(false)
    local idx = item_info.data.anim_info.idx
    if item_info.data.id ~= nil then
        Event.Brocast(InternalEvt.club_msg_send_emoji,item_info.data.id,self.role_id)
    else
        Event.Brocast(InternalEvt.club_msg_send_emoji,idx,self.role_id)
    end  
end

function M:UpdateLanguage()
    local elemsBinder = self.elemsBinder
    elemsBinder.customerTipTxt.text = i18NStr.Sp_Emotes_Error_1
end

function M:Destroy()

    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    self.clubModel.is_init_emoji_info = false
    Event.RemoveSelfListener(self)
end

return M