--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/11/12 17:08:05
    Comment: 胡打牌必杀技界面
]]
local TimerTable = require "Common/TimerTable"
local PrefabLoader = require "Modules/Resource/PrefabLoader"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

local skill_cfg = {
    [10014] = {
        all = false,
        [1001402] = {
            sound = "se_skin_skill_1001402",
            anim = "SkillSpinePanel_vfx_Anima10014",
            time = 2.6,
        }
    },
}

local AnimNameRenameConfig = {
    ["LV/IDLE2"] = "LV/IDLE",
    ["LAN/IDLE2"] = "LAN/IDLE",
}

local ImgConfig = {
    ["LV/IDLE"] = {
        res_name = "20008_1_nobg",
        size   = { x = 1272, y = 2048, z = 0},
        pos    = { x = -248, y = -95.00002, z = 0},
        scale  = { x = 1, y = 1, z = 1},
        rot    = { x = 0, y = 0, z = 0},
    },

    ["LAN/IDLE"] = {
        res_name = "20008_1",
        size   = { x = 2048, y = 1884, z = 0},
        pos    = { x = 199, y = 181, z = 0},
        scale  = { x = 1, y = 1, z = 1},
        rot    = { x = 0, y = 0, z = 0},
    },
}

local cache_vec2 = Vector2.New(0, 0)
local cache_vec3 = Vector3.New(0, 0, 0)

function M:ctor()
end

function M:OnInit(viewGo)
    self.user_id = GameModules.ModelMgr:GetModel(EModelType.Login):GetUserID()
    self.interactiveModel = GameModules.ModelMgr:GetModel(EModelType.InteractiveModel)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    if CommonHelper.IsWatchingWindow() then
        self:SetUILayer(UILAYER.MIDLE)
        self:SetSortOrder(self.viewOrder + 1)
    else
        self:SetUILayer(UIViewDef.SkillSpineChiMuJueXing.viewLayer)
    end
    Event.Brocast(InternalEvt.room_load_finish,viewGo)
    self.role_spine_gos = {}
end

function M:OnShow(role_id, skin_id,model,preview)


    


    self.timerTable = TimerTable.new()
    self.prefabLoader = PrefabLoader.new()
    self:UpdateRole(role_id, skin_id,model,preview)
end

function M:OnRefresh(role_id, skin_id,model)
    self:UpdateRole(role_id, skin_id,model)
end

function M:UpdateRole(role_id, skin_id,model,preview)
    local uiElemsBinder = self.uiElemsBinder
    local time = 4 
    local audio_name = EnumDefine.SoundName.SkillEff 
    local anim_name = "SkillSpinePanel_VFX_New"
    local spine_root = uiElemsBinder.roleSpine
    if skill_cfg[role_id] and (skill_cfg[role_id].all or skill_cfg[role_id][skin_id]) then
        local get_idx = skill_cfg[role_id].all and 0 or skin_id
        local cfg = skill_cfg[role_id][get_idx]
        audio_name = cfg.sound or audio_name
        anim_name = cfg.anim or anim_name
        time = cfg.time or time
        if cfg.spineRoot then
            spine_root = uiElemsBinder[cfg.spineRoot]
        end
    end

    if not preview then
        self.timerTable:StopAll()
    end

    local idle_name = self.interactiveModel:GetIdleAnim(self.user_id,role_id,skin_id,model,"skeleton")
    if idle_name and idle_name ~= "" then
        idle_name = AnimNameRenameConfig[idle_name] or idle_name
    else
        idle_name = nil
    end

    --UIHelper.LoadRoleImg(role_id, skin_id,model, self.uiResLoaderCmptCache, uiElemsBinder.roleImg, EnumDefine.ShowRolePanel.SkillSpine)

    local img_config = ImgConfig[idle_name] or ImgConfig["LV/IDLE"]
    if img_config then
        local role_sprite = self.uiResLoaderCmptCache:LoadSingleSprite(EResType.RoleImg, img_config.res_name)
        uiElemsBinder.roleImg.sprite = role_sprite
        local transform = uiElemsBinder.roleImg.transform
        transform.anchoredPosition = cache_vec2:Set(img_config.pos.x, img_config.pos.y)
        transform.sizeDelta = cache_vec2:Set(img_config.size.x, img_config.size.y)
        transform.localEulerAngles = cache_vec3:Set(img_config.rot.x, img_config.rot.y, img_config.rot.z)
    end

    local skill_spine_res_name = CommonHelper.GetSkillSpineResName(role_id,skin_id,model)
    if CommonHelper.CheckRoleSpineExist(skill_spine_res_name) == true then
        uiElemsBinder.live2D:SetActive(false)
        local spineComponent = nil
        if self.role_spine_gos[skill_spine_res_name] then
            local go = self.role_spine_gos[skill_spine_res_name]
            spineComponent = go:GetComponent("Spine.Unity.SkeletonGraphic")
            if spineComponent then
                spineComponent:Initialize(true)
            end
        else
            local role_spine_prefab = self.prefabLoader:Load(EResType.Spine, skill_spine_res_name,role_id,skin_id,model,self.uiResLoaderCmptCache,spine_root)
            local go = FunctionUtil.newObject(role_spine_prefab,spine_root)
            self.role_spine_gos[skill_spine_res_name] = go
            spineComponent = go:GetComponent("Spine.Unity.SkeletonGraphic")
        end

        if spineComponent then
            local animationState = spineComponent.AnimationState
            if idle_name then
                local len = FunctionUtil.GetSpineAnimationDuration2(animationState,idle_name)
                if len ~= nil then
                    animationState:SetAnimation(0,idle_name,false)
                end
            end
        end

    else
        uiElemsBinder.live2D:SetActive(true)
        UIHelper.LoadRoleImg(role_id, skin_id,model, self.uiResLoaderCmptCache, uiElemsBinder.live2DImg, EnumDefine.ShowRolePanel.SkillSpine)
    end

    self.timerTable:Append(function()
        if preview then
            self.ViewGo:SetActive(false)
            self.ViewGo:SetActive(true)
            self:UpdateRole(role_id, skin_id,model,preview)
        else
            UIHelper.HideView(UIViewDef.SkillSpineChiMuJueXing)
        end
    end, time, 1)
    SoundManager.Play(audio_name, SoundType.UIBg)
    uiElemsBinder.animator:Play("")
    uiElemsBinder.animator:Play(anim_name)
    uiElemsBinder.animator:Update(0)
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
    if self.prefabLoader ~= nil then
        self.prefabLoader:UnLoadAll()
        self.prefabLoader = nil
    end
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
end

--界面销毁
function M:OnDestroy()
end

return M
