--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2024/01/02 10:48:42
    Comment: 
]]

local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)
local cache_vec3 = Vector3.New(0, 0, 0)

local NormalColor = Color.New(33 / 255,79 / 255,143 / 255,1)
local ActiveColor = Color.New(128 / 255,76 / 255,26 / 255,1)
local DisableColor = Color.New(72 / 255,72 / 255,72 / 255,1)

function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.moGameModel = GameModules.ModelMgr:GetModel(EModelType.MOGameModel)
    self.story_eles = {}
    for k,go in pairs(uiElemsBinder.storys or {}) do
        local ele = CommonHelper.GetUIElemBinder(go)
        table.insert(self.story_eles,ele)
    end
    self.select_story_idx = 1
    self.select_role_idx = 1
end

function M:OnShow(role_id)
    local _,select_idx = self.moGameModel:GetRoleCfgByRoleId(role_id)
    self.select_role_idx = select_idx
    self:RefreshStoryList()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.closeBtn,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.homeBtn,self.OnClickHome)
    UITools.AddSelfClickHandle(self,uiElemsBinder.readBtn,self.OnClickRead)
    UITools.AddSelfClickHandle(self,uiElemsBinder.switchBtn,self.OnClickSwitch)
    for idx,ele in pairs(self.story_eles or {}) do
        UITools.AddSelfClickHandle(self,ele.go,self.OnClickStoryItem,idx)
    end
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

function M:RefreshRolePoster()
    
end

function M:RefreshStoryList()
    local game_data = self.moGameModel:GetGameData()
    if game_data == nil then
        return
    end
    local target_cfg = self.moGameModel:GetRoleCfgByIdx(self.select_role_idx)
    local open_num = self.moGameModel:GetRoleMemoryNum(target_cfg.roleId)
    local story_cfg = {}
    for idx, ele in pairs(self.story_eles or {}) do
        local name = target_cfg.story[idx]
        local show_cfg = Configuration.GetStoryConfig(name)
        if show_cfg then
            ele.name.text = i18NStr[show_cfg.title]
        end
        --是否解锁
        ele.select:SetActive(idx == self.select_story_idx)
        ele.bgOpen:SetActive(open_num >= idx)
        ele.bgLock:SetActive(open_num < idx)
        ele.iconOpen:SetActive(open_num >= idx)
        ele.iconLock:SetActive(open_num < idx)
    
        if idx == self.select_story_idx then
            ele.name.color = ActiveColor
        elseif open_num >= idx then
            ele.name.color = NormalColor
        elseif open_num < idx then
            ele.name.color = DisableColor
        end
        local spr = self.uiResLoaderCmptCache:LoadAtlasSpr("MiniGameMemoriesOfRain",target_cfg.fragment)
        ele.iconLock:GetComponent("Image").sprite = spr
        ele.iconOpen:GetComponent("Image").sprite = spr
    end

    -- 刷新立绘显示
    local role_sprite = self.uiResLoaderCmptCache:LoadSingleSprite(EResType.RoleImg, target_cfg.roleId.."_0")
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.role.sprite = role_sprite
    local rtf = uiElemsBinder.role.gameObject:GetComponent("RectTransform")
    if rtf then
        rtf.anchoredPosition = cache_vec3:Set(target_cfg.pos.x,target_cfg.pos.y,target_cfg.pos.z)
        rtf.sizeDelta = cache_vec3:Set(target_cfg.size.x,target_cfg.size.y,target_cfg.size.z)
    end
end

function M:OnClickClose()
    SoundManager.PlayWithPath(EResType.Audios_mo, "mo_common", SoundType.UI)
    self.uiElemsBinder.animator:Play("MemoriesOfRainStoryPanel_out")
    self:DelayClose(1)
end

function M:OnClickHome()
    SoundManager.PlayWithPath(EResType.Audios_mo, "mo_common", SoundType.UI)
    self.moGameModel:ComeHome()
end

function M:OnClickRead()
    CommonHelper.GameFlowLog("activity_mo_replay_read_click")
    SoundManager.PlayWithPath(EResType.Audios_mo, "mo_common", SoundType.UI)
    --是否锁定
    local cfg = self.moGameModel:GetRoleCfgByIdx(self.select_role_idx)
    local open_num = self.moGameModel:GetRoleMemoryNum(cfg.roleId)
    if open_num < self.select_story_idx then
        CommonHelper.ShowTips(i18NStr.act_mor_sugoroku_story_text6)
        return
    end
    local story_name = cfg.story[self.select_story_idx]
    CommonHelper.PlayStoryByFileName(story_name,function ()
        --播放回act bgm
        local game_view = UIHelper.FindView(UIViewDef.MemoriesOfRainGame)
        if game_view then
            local use_role_id = self.moGameModel:GetUseRoleId()
            game_view:PlayRoleBGM(use_role_id)
        end
    end)
end

function M:OnClickSwitch()
    SoundManager.PlayWithPath(EResType.Audios_mo, "mo_common", SoundType.UI)
    self.select_role_idx = self.select_role_idx + 1
    self.select_role_idx = self.select_role_idx > 4 and 1 or self.select_role_idx
    self.select_story_idx = 1
    self:RefreshRolePoster()
    self:RefreshStoryList()
end

function M:OnClickStoryItem(go,idx)
    SoundManager.PlayWithPath(EResType.Audios_mo, "mo_common", SoundType.UI)
    self.select_story_idx = idx
    self:RefreshStoryList()
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.title.text = i18NStr.act_mor_sugoroku_story_text5
    uiElemsBinder.readTxt.text = i18NStr.act_mor_sugoroku_story_text7
end

return M
