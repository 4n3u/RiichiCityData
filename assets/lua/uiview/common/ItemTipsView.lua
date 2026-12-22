--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/11/15 19:40:33
    Comment: 道具提示框
]]
local TimerTable = require "Common/TimerTable"
local UIViewBase = require "Modules/UIView/UIViewBase"
local VamAvatar  = require "UIView/Avatar/VamAvatar"

local M = class(UIViewBase)
local cache_vec3 = Vector3.New(0, 0, 0)
local offset = 200



function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    self.aim_id = nil
    self.preview = true
    self.hp_present = 0
    self.avatar_ins = nil
    --bg/bg2/bg3三张背景的位置和尺寸是一样的，取一张算出tips相对center的半宽和顶边高度
    local bg_rtf = self.uiElemsBinder.bg.gameObject:GetComponent("RectTransform")
    self.half_width = bg_rtf.rect.width / 2
    self.top_height = bg_rtf.anchoredPosition.y + bg_rtf.rect.height / 2
end

function M:OnShow(item_info, pos,preview,hp_present)
    self.timerTable = TimerTable.new()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.center.position = pos
    self.hp_present = hp_present
    local origin_pos = uiElemsBinder.center.anchoredPosition
    local total_width = uiElemsBinder.eventMaskRtf.rect.width / 2
    local total_height = uiElemsBinder.eventMaskRtf.rect.height / 2

    local flip_y = false
    --y轴位置够不够
    if origin_pos.y + self.top_height > total_height then
        flip_y = true
    end

    uiElemsBinder.bg:SetActive(false)
    uiElemsBinder.bg2:SetActive(false)
    uiElemsBinder.bg3:SetActive(false)
    --自动切换位置
    local aim_bg = nil
    if origin_pos.x > 0 and  origin_pos.x >  total_width - self.half_width  then
        uiElemsBinder.bg2:SetActive(true)
        aim_bg = uiElemsBinder.bg2
        origin_pos.x = origin_pos.x - offset
        origin_pos.y = origin_pos.y - (flip_y and 330 or 0 )
        uiElemsBinder.center.anchoredPosition = origin_pos
    elseif origin_pos.x < 0 and  math.abs(origin_pos.x) >  total_width - self.half_width then
        uiElemsBinder.bg3:SetActive(true)
        aim_bg =  uiElemsBinder.bg3
        origin_pos.x = origin_pos.x + offset
        origin_pos.y = origin_pos.y - (flip_y and 330 or 0 )
        uiElemsBinder.center.anchoredPosition = origin_pos
    else
        uiElemsBinder.bg:SetActive(true)
        aim_bg =  uiElemsBinder.bg
        origin_pos.y = origin_pos.y - (flip_y and 330 or 0 )
        uiElemsBinder.center.anchoredPosition = origin_pos
    end

    if flip_y then
        local trans = aim_bg.gameObject:GetComponent("RectTransform")
        trans.localScale = cache_vec3:Set(1,-1,1)
        trans.anchoredPosition = cache_vec3:Set(0,200,0)
    end

    local elemsBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.goodsItem)
    ---如果是称号，那么特殊处理
    if item_info.category == 4 then
        local titleCfg = Configuration.title_config[item_info.itemID]
        elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadItem(titleCfg.icon)
        elemsBinder.icon:SetNativeSize()
        elemsBinder.frame.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.CommonWidget,titleCfg.frame)
        elemsBinder.icon.transform.localScale = cache_vec3:Set(0.7, 0.7, 0.7)
        uiElemsBinder.itemName.text = titleCfg.name
        uiElemsBinder.itemDes.text = i18NStr.title_source_common..(titleCfg.source or "")
        uiElemsBinder.previewBtn:SetActive(false)
        uiElemsBinder.playBtn:SetActive(false)
        uiElemsBinder.stopBtn:SetActive(false)
        return
    end

    if preview == false then
        self.preview = false
    end
    local itemID = item_info.itemID
    if itemID == nil then
        itemID = item_info.itemId
    end
    
    self.aim_id = itemID
    local cfg_item = Configuration.item_config[itemID]
    if cfg_item == nil then
        logError("cfg_item not exist %s", itemID)
        return
    end
    if elemsBinder.lockRoot ~= nil then
        elemsBinder.lockRoot:SetActive(cfg_item.is_lock == 1)
    end
    if cfg_item.type == EnumDefine.ItemType.AvatarFrame then
        if elemsBinder.avatarFrame ~= nil then
            local scale = Vector3.New(0.7,0.7, 0.7)
            local go = CommonHelper.SetAvatarFrame(itemID,elemsBinder.avatarFrame.transform,nil,scale)
            if itemID == 30428 and self.hp_present then
                self.avatar_ins = VamAvatar.new(go,itemID)
                self.avatar_ins:RefreshDisplay(self.hp_present)
            end
        end
        elemsBinder.icon.gameObject:SetActive(false)
    elseif cfg_item.type == EnumDefine.ItemType.PersonalHead then
        elemsBinder.icon.sprite = UIHelper.LoadCustomHead(itemID,nil,nil,nil,self.uiResLoaderCmptCache)
        elemsBinder.icon:SetNativeSize()
    else
        elemsBinder.icon.sprite = UIHelper.LoadItemIcon(cfg_item, 0, self.uiResLoaderCmptCache)
        elemsBinder.icon:SetNativeSize()
    end
    local num = item_info.num
    if num == nil then
        num = item_info.count
    end
    elemsBinder.numTxt.text = num
    if cfg_item.frame == nil or cfg_item.frame == "" then
        elemsBinder.frame.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.CommonWidget, "common_frame_items")
    else
        elemsBinder.frame.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.CommonWidget, cfg_item.frame)
    end
    uiElemsBinder.itemName.text = cfg_item.name

    --处理大小
    local item_type = cfg_item.type
    if item_type == EnumDefine.ItemType.Tablecloth then
        elemsBinder.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
    elseif item_type == EnumDefine.ItemType.SpecialEffect or item_type == EnumDefine.ItemType.LiZhiEffect or item_type == EnumDefine.ItemType.Emoji then
        elemsBinder.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
    elseif item_type == EnumDefine.ItemType.SceneEffect or item_type == EnumDefine.ItemType.HallBg or item_type == EnumDefine.ItemType.ClickEff or item_type == EnumDefine.ItemType.MingpaiEff then
        elemsBinder.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
    elseif item_type == EnumDefine.ItemType.PersonalHead then
        elemsBinder.icon.transform.localScale = cache_vec3:Set(1, 1, 1)
    else
        elemsBinder.icon.transform.localScale = cache_vec3:Set(0.7, 0.7, 0.7)
    end

    --特殊处理---
    if itemID == 9000 and item_info.expiredAt == nil then
        item_info.expiredAt = 1667228400
    end

    local desc = ""
    if item_info.expiredAt and item_info.expiredAt > 0 then
        desc = string.format(cfg_item.des,os.date("%Y/%m/%d", item_info.expiredAt))
    else
        desc = cfg_item.des
    end
    --重新计算合适的text size (暂时调用不了c#,先这样处理)
    if  LocalizationUtil.GetLanguage() == LanguageType.English then
        uiElemsBinder.itemDes.text = ""
        uiElemsBinder.itemDesEn.text = desc
    else
        if desc == nil then
            desc = ""
        end
        local max_len = (4 * 7 + 2)
        local len = utf8.len(desc)
        if len > max_len then
            local mod = math.floor((len - max_len)  / 7)
            mod = math.max(mod,1)
            local font_size = 25 - mod
            local next_lines = string.split(desc,"\n") or {}
            if #next_lines - 1 > 0 then
                font_size = font_size - 1 * (#next_lines) - 1
            end
            uiElemsBinder.itemDes.fontSize = math.max(12,math.floor(font_size))
        else
            uiElemsBinder.itemDes.fontSize = 25
        end
        uiElemsBinder.itemDes.text = desc
        uiElemsBinder.itemDesEn.text = ""
    end
    local preview_type = CommonHelper.CheckPreviewType(cfg_item.type)
    uiElemsBinder.previewBtn:SetActive(preview_type == 2 and self.preview)
    uiElemsBinder.playBtn:SetActive(preview_type == 1 and self.preview)
    uiElemsBinder.stopBtn:SetActive(false)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.eventReaycastFilter.onPointEvent = function()
        self:Close()
    end
    UITools.AddSelfClickHandle(self, uiElemsBinder.eventMask, self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.playBtn,self.OnClickPlay)
    UITools.AddSelfClickHandle(self,uiElemsBinder.stopBtn,self.OnClickStop)
    UITools.AddSelfClickHandle(self,uiElemsBinder.previewBtn,self.OnClickPreview)    
end

--取消订阅时间
function M:OnUnInitEvent()
    --Event.RemoveSelfListener(self)
end

function M:OnClose()

    if self.avatar_ins then
        self.avatar_ins:Destroy()
    end
end

--界面销毁
function M:OnDestroy()

    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
end

function M:OnClickClose()
    self:Close()
end

function M:OnClickPlay()
    local id = self.aim_id 
    local item_cfg = Configuration.item_config[id]
    if CommonHelper.IsAnyBGM(item_cfg.type) then
        self:Close()
        CommonHelper.ShowEquiPreview(id, nil);
        --UIHelper.ShowView(UIViewDef.BgmPreview,id,nil)
    else
      self:OnClickPreview()
    end
end

function M:OnClickPreview()
    self:Close()
    CommonHelper.ShowEquiPreview(self.aim_id,nil,nil,nil,self.hp_present)
end

return M
