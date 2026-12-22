
--- END ------------------------------------------------------------
--------------------------------------------------------------------
--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2022/5/30 17:12:35
    Comment:
]]

local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)
local TaskStatus = EnumDefine.TaskStatus
local cache_vec3 = Vector3.New(0, 0, 0)

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class CommActivityGiftTipViewBinder
---@field eventMask UnityEngine.GameObject
---@field tipsBg UnityEngine.UI.Image
---@field center UnityEngine.RectTransform
---@field rewardAnim UnityEngine.Animator
function M:OnBindVariable()
    ---@type CommActivityGiftTipViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
end

function M:OnShow(awards,pos,isGeted)

    local uiElemsBinder = self.uiElemsBinder

    --跳转位置
    local parent_tran = uiElemsBinder.reward_list[1].transform.parent
    local rect = parent_tran:GetComponent("RectTransform")
    rect.anchoredPosition = Vector3.New(0,0, 0)

    for idx,go in ipairs(uiElemsBinder.reward_list or {}) do
        if idx > #awards then
            go:SetActive(false)
        else
            go:SetActive(true)
            local item_info = awards[idx]
            local elemsBinder = CommonHelper.GetUIElemBinder(go)
            local cfg_item = Configuration.item_config[item_info.itemId]
            if isGeted then
                elemsBinder.maskFlag:SetActive(true)
            else
                elemsBinder.maskFlag:SetActive(false)
            end
            if cfg_item.type == EnumDefine.ItemType.AvatarFrame then
                if elemsBinder.avatarFrame ~= nil then
                    local scale = Vector3.New(0.7,0.7, 0.7)
                    CommonHelper.SetAvatarFrame(item_info.itemId,elemsBinder.avatarFrame.transform,nil,scale)
                end
                elemsBinder.icon.gameObject:SetActive(false)
            else
                elemsBinder.icon.sprite = UIHelper.LoadItemIcon(cfg_item, 0, self.uiResLoaderCmptCache)
                elemsBinder.icon:SetNativeSize()
            end

            elemsBinder.numTxt.text = item_info.count
            if cfg_item.frame == nil or cfg_item.frame == "" then
                elemsBinder.frame.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.CommonWidget, "common_frame_items")
            else
                elemsBinder.frame.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.CommonWidget, cfg_item.frame)
            end
            -- uiElemsBinder.itemName.text = cfg_item.name

            --处理大小
            local item_type = cfg_item.type
            if item_type == EnumDefine.ItemType.Tablecloth then
                elemsBinder.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
            elseif item_type == EnumDefine.ItemType.SpecialEffect or item_type == EnumDefine.ItemType.LiZhiEffect then
                elemsBinder.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
            elseif item_type == EnumDefine.ItemType.SceneEffect or item_type == EnumDefine.ItemType.HallBg then
                elemsBinder.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
            else
                elemsBinder.icon.transform.localScale = cache_vec3:Set(0.7, 0.7, 0.7)
            end
        end
    end

    uiElemsBinder.center.position = pos
end

--订阅事件
function M:OnInitEvent()
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.eventMask, self.OnClickClose)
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
    self:Close()
    --[[self.uiElemsBinder.rewardAnim:Play("RewardPackagePreviewPanel_close_Anima")
    self:DelayClose(0.2)]]
end

return M
