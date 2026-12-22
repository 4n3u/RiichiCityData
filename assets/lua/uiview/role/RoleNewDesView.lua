--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/10/26 17:51:27
    Comment: 角色简介
]]
local TimerTable = require "Common/TimerTable"
local MultiToggleComp =  require "UIView.Common.MultiToggleComp"
local SimpleListView = require "UIView/Common/SimpleListView"
local UIViewBase = require "Modules/UIView/UIViewBase"
local MechanismBox    = require "UIView/Role/MechanismBox"
local EmoticonsPlayCmp = require "UIView/Role/EmoticonsPlayCmp"
local M = class(UIViewBase)

function M:ctor()

end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    local uiElemsBinder = self.uiElemsBinder
    self.mechanismBox = MechanismBox.new(uiElemsBinder,self,1)
    self.emoji_list_view = SimpleListView.new(uiElemsBinder.emojiRoot, uiElemsBinder.emojiItem, self.OnInitEmojiItem, self.OnUpdateEmojiItem, self)
end

function M:OnShow(role_info,params,preivew_skin)
    self.timerTable = TimerTable.new()
    local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    self.playerModel = playerModel
    self.preivew_skin = preivew_skin
    self.mechanismBox:Refresh(role_info,nil,role_info and role_info.recentSkinId)
    self:UpdateRoleInfo(role_info)
    if params ~= nil and params.isShowEmoji then
        self.uiElemsBinder.roleScrollViewRect.verticalNormalizedPosition = 0.8;
    end
end

function M:OnRefresh(role_info,preivew_skin)
    self.mechanismBox:Refresh(role_info)
    self:UpdateRoleInfo(role_info)
    self.preivew_skin = preivew_skin
end
--订阅事件
function M:OnInitEvent()
    Event.AddSelfListener(self, NetEvt.getSkinInfo, self.OnGetSkinInfo)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.emojiHelpTips, self.OnEmojiTips)
end

function M:OnEmojiTips( ... )
    UIHelper.ShowView(UIViewDef.LeftDirectTips, i18NStr.CHARACTER_PROFILE_INTRODUCTION_EMOTES_TIPS, self.uiElemsBinder.emojiHelpTips.transform.position)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    self.uiElemsBinder.roleDesRootAnimator:Play("empty",0,0)
    self.skin_info_list = nil
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
end

--界面销毁
function M:OnDestroy()
    if self.emoticonsPlayCmp then
        self.emoticonsPlayCmp:Destroy()
        self.emoticonsPlayCmp = nil
    end
    self.mechanismBox:Destroy()
end

function M:UpdateRoleInfo(role_info)
    self.role_info = role_info
    self.skin_info_list = nil
    local uiElemsBinder = self.uiElemsBinder
    local role_cfg = nil
    local cfg_id = self.mechanismBox:GetDesCfgId(role_info.roleID)
    role_cfg = Configuration.role_config[cfg_id]
    if role_cfg == nil then
        logError("role_cfg i snil role_info %s", TableUtil.ToString(role_info))
        return
    end

    local format_str = "                        %s"

    if self:IsUnknownInfo(role_cfg.height) then
        uiElemsBinder.height.text = string.format(format_str,i18NStr.role_birthday_unknown)
    else
        uiElemsBinder.height.text = string.format(format_str,string.format("%scm", role_cfg.height))
    end

    if self:IsUnknownInfo(role_cfg.weight) then
        uiElemsBinder.weight.text = string.format(format_str,i18NStr.role_birthday_unknown)
    else
        local roleId = role_info.roleID
        if roleId == 10052 or roleId == 10053 or roleId == 10054 or roleId == 10055 or roleId == 10056 then
            format_str = "                     %s"
            uiElemsBinder.weight.text = string.format(format_str,string.format("%skg", i18NStr.role_weight_gh))
        else
            uiElemsBinder.weight.text = string.format(format_str,string.format("%skg", role_cfg.weight))
        end
    end

    if self:IsUnknownInfo(role_cfg.birthday) then
        uiElemsBinder.birthday.text = string.format(format_str,i18NStr.role_birthday_unknown)
    else
        uiElemsBinder.birthday.text = string.format(format_str,role_cfg.birthday)
    end

    if self:IsUnknownInfo(role_cfg.blood_type) then
        uiElemsBinder.blood.text = string.format(format_str,i18NStr.role_birthday_unknown)
    else
        uiElemsBinder.blood.text = string.format(format_str,role_cfg.blood_type)
    end

    uiElemsBinder.desTxt.text = self.mechanismBox:GetIntro(role_info.roleID);--string.format("<color=#6363AA>%s</color>\u{00A0}\u{00A0}%s", i18NStr.ROLE_DES_NAME, i18NStr["role_intro_" .. role_info.roleID])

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

    local cfg_id = self.mechanismBox:GetDesCfgId(role_info.roleID)
    uiElemsBinder.quefen.text = string.format(format_str,i18NStr["role_paifeng_" ..cfg_id])
    uiElemsBinder.yizhong.text = string.format(format_str, i18NStr["role_lovefan_" ..cfg_id])

    csharp.Util.ForceRebuildLayoutImmediate(uiElemsBinder.desRtf)
    self.playerModel:getSkinInfo(role_info.roleID)
end

function M:IsUnknownInfo(infoStr)
    return not infoStr or infoStr == "" or infoStr == "0" or infoStr == 0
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
    local data = item_info.data
    if data.isSpine then
        uiElemsBinder.emojiSpineTips.position = item_info.elemsBinder.emojiTipsPos.position
        if self.emoticonsPlayCmp then
            self.emoticonsPlayCmp:OnActionEnd()
            self.emoticonsPlayCmp = nil
        end
        self.emoticonsPlayCmp = EmoticonsPlayCmp.new(data,uiElemsBinder.emojiSpineTips,self.uiResLoaderCmptCache,EnumDefine.EmoticonType.RoleInfo)
        self.emoticonsPlayCmp:Paly()
        return
    end

    uiElemsBinder.emojiTips.gameObject:SetActive(true)
    uiElemsBinder.emojiTips.position = item_info.elemsBinder.emojiTipsPos.position
    local data = item_info.data
    local sprites = {}
    local times = {}
    local t = 0
    for i, frame in ipairs(data.anim_info.frames) do
        local spriteName = data.name .. "_" .. frame[2]
        sprites[i] = self.uiResLoaderCmptCache:LoadAtlasSpr("Gif/" .. data.atlas_name, spriteName,true,function(success)
            if success then
                self:OnClickEmoji(go, item_info);
            end
        end)
        if sprites[i] == nil then
            uiElemsBinder.emojiTips.gameObject:SetActive(false)
            return;
        end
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
--[[    local sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("GifPoster/" .. data.atlas_name, data.name.."_"..data.show_idx)
    elemsBinder.emojiImg.sprite = sprite]]
    UIHelper.LoadEmoticonIcon(self.uiResLoaderCmptCache,elemsBinder.emojiImg,data.atlas_name, data.name, data.show_idx,data.isSpine)

    local is_lock = data.anim_info.is_awake and self.role_info.cultivateStatus < EnumDefine.CultivateStatus.FinishedAwaken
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
        elemsBinder.unlock_root:SetActive(is_lock)
        if is_lock then
            elemsBinder.unlock_tips:SetActive(true)
            elemsBinder.unlock_dec.text = i18NStr.CHARACTER_PROFILE_INTRODUCTION_EMOTES_AWAKE
        end
    end
end


function M:OnGetSkinInfo(data, req_data)
    if req_data.roleID == self.role_info.roleID then
        self.skin_info_list = data
        if self.skin_info_list ~= nil then
            Configuration.SortEmojiList(self.emoji_list_data, self.skin_info_list, self.role_info.cultivateStatus >= EnumDefine.CultivateStatus.FinishedAwaken)
        end
        self.emoji_list_view:ReloadDatas()
        self.mechanismBox:Refresh(self.role_info,true)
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
    uiElemsBinder.des_name.text = i18NStr.CHARACTER_PROFILE_INTRODUCTION_3
    uiElemsBinder.emoji_name.text = i18NStr.CHARACTER_PROFILE_INTRODUCTION_2
    uiElemsBinder.des_title.text = i18NStr.CHARACTER_PROFILE_INTRODUCTION_1
    uiElemsBinder.quefen_name.text = i18NStr.ROLE_QUEFENG_NAME
    uiElemsBinder.yizhong_name.text = i18NStr.ROLE_YIZHONG_NAME
    self.mechanismBox:UpdateLanguage()
end

return M
