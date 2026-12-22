--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/10/26 17:51:27
    Comment: 角色简介
]]
local TimerTable = require "Common/TimerTable"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local SimpleListView = require "UIView/Common/SimpleListView"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    local uiElemsBinder = self.uiElemsBinder
    self.emoji_list_view = SimpleListView.new(uiElemsBinder.emojiRoot, uiElemsBinder.emojiItem, self.OnInitEmojiItem, self.OnUpdateEmojiItem, self)
end

function M:OnShow(role_info,params,preivew_skin)
    self.timerTable = TimerTable.new()
    local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    self.playerModel = playerModel
    self.preivew_skin = preivew_skin
    self:UpdateRoleInfo(role_info)
    if params ~= nil and params.isShowEmoji then
        self.uiElemsBinder.roleScrollViewRect.verticalNormalizedPosition = 0;
    end
end

function M:OnRefresh(role_info,preivew_skin)
    self:UpdateRoleInfo(role_info)
    self.preivew_skin = preivew_skin
end
--订阅事件
function M:OnInitEvent()
    Event.AddSelfListener(self, NetEvt.getSkinInfo, self.OnGetSkinInfo)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    self.skin_info_list = nil
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateRoleInfo(role_info)
    self.role_info = role_info
    self.skin_info_list = nil
    local uiElemsBinder = self.uiElemsBinder
    local role_cfg = Configuration.role_config[role_info.roleID]
    if role_cfg == nil then
        logError("role_cfg i snil role_info %s", TableUtil.ToString(role_info))
        return
    end
    
    local format_str = "                        %s"
    uiElemsBinder.height.text = string.format(format_str,string.format("%scm", role_cfg.height))  
    uiElemsBinder.weight.text = string.format(format_str,string.format("%skg", role_cfg.weight))  
    if role_cfg.birthday == "0" then
        uiElemsBinder.birthday.text = string.format(format_str,i18NStr.role_birthday_unknown) 
    else
        uiElemsBinder.birthday.text = string.format(format_str,role_cfg.birthday) 
    end
    
    uiElemsBinder.blood.text = string.format(format_str,role_cfg.blood_type) 
    uiElemsBinder.desTxt.text = string.format("<color=#6363AA>%s</color>\u{00A0}\u{00A0}%s", i18NStr.ROLE_DES_NAME, i18NStr["role_intro_" .. role_info.roleID])

    local curUseRoleID = self.playerModel:GetCurRoleID()
    local curUseSkinID = self.playerModel:GetUseSkinID()
    local curUseModel = self.playerModel:GetUseModel()
    if curUseRoleID == role_info.roleID then
        uiElemsBinder.roleImg.sprite = UIHelper.LoadHeadSimple(role_info.roleID, curUseSkinID,curUseModel, self.uiResLoaderCmptCache)
    elseif self.preivew_skin then
        uiElemsBinder.roleImg.sprite = UIHelper.LoadHeadSimple(role_info.roleID, self.preivew_skin,0, self.uiResLoaderCmptCache)
        self.preivew_skin = nil
    else
        local old_skin_id = self.playerModel:GetRecentlyWearSkin(role_info.roleID) or 0
        uiElemsBinder.roleImg.sprite = UIHelper.LoadHeadSimple(role_info.roleID, old_skin_id,0, self.uiResLoaderCmptCache)
    end
    --emoji
    self.emoji_list_data = Configuration.GetRoleEmojo(role_info.roleID) or {}
    if self.skin_info_list ~= nil then
        Configuration.SortEmojiList(self.emoji_list_data, self.skin_info_list, self.role_info.cultivateStatus >= EnumDefine.CultivateStatus.FinishedAwaken)
    end
    self.emoji_list_view:UpdateListData(self.emoji_list_data)
    self.timerTable:StopAll()
    uiElemsBinder.emojiTips.gameObject:SetActive(false)
    uiElemsBinder.quefen.text =  string.format(format_str,i18NStr["role_paifeng_" .. role_info.roleID])  
    uiElemsBinder.yizhong.text = string.format(format_str, i18NStr["role_lovefan_" .. role_info.roleID])
    csharp.Util.ForceRebuildLayoutImmediate(uiElemsBinder.desRtf)
    local total = uiElemsBinder.desRtf.rect.height
    if total >= 470 then
        self:ShowSpaceLine(true,true,true,true)
    elseif total >= 430 then
        self:ShowSpaceLine(true,true,true,false)
    elseif total >= 380 then
        self:ShowSpaceLine(true,true,false,false)
    elseif total >= 320 then
        self:ShowSpaceLine(true,false,false,false)
    end
    self.playerModel:getSkinInfo(role_info.roleID)
end

function M:ShowSpaceLine(flag6,flag7,flag8,flag9)
   local uiElemsBinder = self.uiElemsBinder 
    uiElemsBinder.space_6:SetActive(flag6)
    uiElemsBinder.space_7:SetActive(flag7)
    uiElemsBinder.space_8:SetActive(flag8)
    uiElemsBinder.space_9:SetActive(flag9)
end

--[[
    外部调用 父UIRoleView调用
]]
function M:OnSelectSkin(skin_id)
    -- body
    self.uiElemsBinder.roleImg.sprite = UIHelper.LoadHeadSimple(self.role_info.roleID, skin_id,self.role_info.model, self.uiResLoaderCmptCache)
end

function M:OnClickEmoji(go, item_info)
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.emojiTips.gameObject:SetActive(true)
    uiElemsBinder.emojiTips.position = item_info.elemsBinder.emojiTipsPos.position
    local data = item_info.data
    local sprites = {}
    local times = {}
    local t = 0
    for i, frame in ipairs(data.anim_info.frames) do
        local spriteName = data.name .. "_" .. frame[2]
        sprites[i] = self.uiResLoaderCmptCache:LoadAtlasSpr("Gif/" .. data.atlas_name, spriteName)
        t = t + frame[1]
        times[i] = t
    end
    uiElemsBinder.imageAnimation:ReAddSprites(sprites, times)
    --零为固定时间2s
    local total_time = 0
    if data.anim_info.loop == 0 then
        total_time = 2
    else
        total_time = t * data.anim_info.loop
    end
    self.timerTable:StopAll()
    self.timerTable:Append(function()
        uiElemsBinder.emojiTips.gameObject:SetActive(false)
    end, total_time, 1, false)
end

function M:OnInitEmojiItem(item_info)
    local elemsBinder = item_info.elemsBinder
    --LocalizationUtil.UpdateUILanguage(elemsBinder)
    UITools.AddSelfClickHandle(self, item_info.itemGo, self.OnClickEmoji, item_info)
end

function M:OnUpdateEmojiItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    local sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("GifPoster/" .. data.atlas_name, data.name.."_"..data.show_idx)
    elemsBinder.emojiImg.sprite = sprite
    local is_lock = data.anim_info.is_awake and self.role_info.cultivateStatus < EnumDefine.CultivateStatus.FinishedAwaken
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
    end
    local sprite = LocalizationUtil.GetLanSprite(unlock_tips_res, EnumDefine.AtlasName.PersonalInfo, self.uiResLoaderCmptCache)
    elemsBinder.unlock_tips_img.sprite = sprite
end


function M:OnGetSkinInfo(data, req_data)
    if req_data.roleID == self.role_info.roleID then
        self.skin_info_list = data
        if self.skin_info_list ~= nil then
            Configuration.SortEmojiList(self.emoji_list_data, self.skin_info_list, self.role_info.cultivateStatus >= EnumDefine.CultivateStatus.FinishedAwaken)
        end
        self.emoji_list_view:ReloadDatas()
    end
end

function M:UpdateLanguage()
    self.super.UpdateLanguage(self)
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.height_name.text = i18NStr.ROLE_HEIGHT_NAME
    uiElemsBinder.weight_name.text = i18NStr.ROLE_WEIGHT_NAME
    uiElemsBinder.birthday_name.text = i18NStr.ROLE_BIRTHDAY_NAME
    uiElemsBinder.blood_name.text = i18NStr.ROLE_BLOOD_NAME
    --uiElemsBinder.des_name.text = i18NStr.ROLE_DES_NAME
    uiElemsBinder.emoji_name.text = i18NStr.ROLE_EMOJI_NAME
    uiElemsBinder.des_title.text = i18NStr.ROLE_DES_TITLE
    uiElemsBinder.quefen_name.text = i18NStr.ROLE_QUEFENG_NAME
    uiElemsBinder.yizhong_name.text = i18NStr.ROLE_YIZHONG_NAME
end

return M
