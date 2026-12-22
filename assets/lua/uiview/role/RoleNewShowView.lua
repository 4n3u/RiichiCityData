--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/10/27 16:39:07
    Comment: 显示立绘
]]
local TimerTable             = require "Common/TimerTable"
local UIToggleComp           = require "UIView.Common.UIToggleComp"
local UIViewBase             = require "Modules/UIView/UIViewBase"
local PrefabLoader           = require "Modules/Resource/PrefabLoader"
local DropDownListComp       = require "UIView/Common/DropDownListComp"
local SpineInteractive       = require "UIView/Common/SpineInteractive"
local YinWuInteractive       = require "UIView/Common/YinWuInteractive"
local RySpInteractive        = require "UIView/Common/RySpInteractive"
local MnySpInteractive       = require "UIView/Common/MnySpInteractive"
local CxlTTInteractive       = require "UIView/Common/CxlTTInteractive"
local SlfnSpInteractive      = require "UIView/Common/SlfnSpInteractive"
local QiongxianSpInteractive = require "UIView/Common/QiongxianSpInteractive"
local AierXiSpineInteractive = require "UIView/Common/AierXiSpineInteractive"
local LuoLeiLaiSpInteractive = require "UIView/Common/LuoLeiLaiSpInteractive"
local LuoQiYaSpInteractive = require "UIView/Common/LuoQiYaSpInteractive"


local M = class(UIViewBase)
local Ease = csharp.Ease
local cache_vec3 = Vector3.New(0, 0, 0)
local MAXY = 2048
local RUN_TIME = 0.4
local csharp = csharp
local Application = csharp.Application
local RuntimePlatform = csharp.RuntimePlatform
local isPcPlatform = Application.platform == RuntimePlatform.WindowsPlayer or Application.isEditor or Application.platform == RuntimePlatform.OSXPlayer or Application.platform == RuntimePlatform.LinuxPlayer
local limit_offset = 0.0001
local sizeInit = {
    100,
    200
}
function M:ctor()


end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.prefabLoader = PrefabLoader.new()
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    self.xyRadio = 0 --宽高比
    self.maxScaleY = 1 --最大的高度比
    self.scaleOffset = 1 -- 每次的缩放比
    self.originScale = Vector3.New(1,1,1)
    self.curScale = Vector3.New(1,1,1)

    self.curScale3D = Vector3.New(1,1,1)

    self.is3DToggle = nil
    ---@type PlayerModel
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)

    self.classFlyBinder = CommonHelper.GetUIElemBinder(self.uiElemsBinder.dropNavItem)
    self.classfly_nav = DropDownListComp.new(self.uiElemsBinder.dropNavItem, 1, nil, self.OnClassFlySelect, self)

    self.spineInteractive = SpineInteractive.new(self)
    self.yinWuInteractive = nil
    self.mnySpInteractive = nil
    self.cxlttSpInteractive = nil
    self.slfnSpInteractive = nil
    self.qiongxianSpInteractive = nil
    self.aierXiSpineInteractive = nil
    self.luoQiYaSpInteractive = nil
    self.luoleilaiSpInteractive = nil
    self.BodyNames = self.spineInteractive:GetBodyNames()
    self.SPSkinIds = {}
    local interact_config = Configuration.interact_config
    for k,config_list in pairs(interact_config or {}) do
        for _,cfg in pairs(config_list or {}) do
            if cfg.previewable == 1 then
                local id = cfg.id
                self.SPSkinIds[id] = true
            end
        end
    end

    self.tab_idx_tab_name = {
        i18NStr.CHARACTER_CG_Standby,
    }
end


function M:OnClassFlySelect(idx)
    self.select_nav_idx = idx
    self.uiElemsBinder.playBtn:SetActive(idx ~= 1)
    self:OnClickPlayBtn()
    CommonHelper.GameFlowLog("aciton_outfit_interaction_click",idx,self.skinId)
end

function M:OnShow(role_id, skin_id,model,remark)
    self.timerTable = TimerTable.new()
    self.uiElemsBinder.live2DToggle:SetActive(true)
    local uiElemsBinder = self.uiElemsBinder
    local role_cfg = Configuration.role_config[role_id]
    if role_cfg == nil then
        logError("role_cfg is nil role_id %s", role_id)
        return
    end
    self.roleId = role_id
    self.skinId = skin_id
    self.model = model
    uiElemsBinder.camp.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("RoleNew", "chess_logo_"..role_cfg.camp)
    uiElemsBinder.camp:SetNativeSize()


    -- if self.SPSkinIds[skin_id] then
    --     self:OnToggleClick(self.is3DToggle)
    -- else
    --     self:OnToggleClick(false,true)
    -- end


    --罗列交互列表
    local inter_cfg = self.spineInteractive:GetInterCfg(role_id,skin_id)
    if inter_cfg and inter_cfg.previewable == 1 then

        local idx = 0
        for k,cfg in pairs(inter_cfg or {}) do
            if cfg.binder == "skeleton" then
                for k,part in pairs(self.BodyNames or {}) do
                    if cfg[part] and cfg[part].anim then
                        idx = idx + 1
                        if idx <= 3 then
                            local key = "CHARACTER_CG_Action_"..idx
                            local item_name = i18NStr[key]
                            table.insert(self.tab_idx_tab_name,item_name)
                        end
                    end
                end            
            end
        end
    
        if self.skinId == 1001505 then
            table.insert(self.tab_idx_tab_name,i18NStr["CHARACTER_CG_Action_1"])
            table.insert(self.tab_idx_tab_name,i18NStr["CHARACTER_CG_Action_2"])
            table.insert(self.tab_idx_tab_name,i18NStr["CHARACTER_CG_Action_3"])
        end
    
        --补充一些
        if self.skinId == 1003505 then
            table.insert(self.tab_idx_tab_name,i18NStr["CHARACTER_CG_Action_1"])
            table.insert(self.tab_idx_tab_name,i18NStr["CHARACTER_CG_Action_2"])
        end
       
        if self.skinId == 1001105 then
            table.insert(self.tab_idx_tab_name,i18NStr["CHARACTER_CG_Action_1"])
            table.insert(self.tab_idx_tab_name,i18NStr["CHARACTER_CG_Action_2"])
        end
    
        if self.skinId == 1005003 then
            self.tab_idx_tab_name = { i18NStr.CHARACTER_CG_Standby}
            table.insert(self.tab_idx_tab_name,i18NStr["CHARACTER_CG_Action_1"])
            table.insert(self.tab_idx_tab_name,i18NStr["CHARACTER_CG_Action_2"])
        end
    
        if self.skinId == 1005103 then
            self.tab_idx_tab_name = { i18NStr.CHARACTER_CG_Standby}
            table.insert(self.tab_idx_tab_name,i18NStr["CHARACTER_CG_Action_1"])
            table.insert(self.tab_idx_tab_name,i18NStr["CHARACTER_CG_Action_2"])
        end
    
        if self.skinId == 1006502 then
            self.tab_idx_tab_name = { i18NStr.CHARACTER_CG_Standby}
            table.insert(self.tab_idx_tab_name,i18NStr["CHARACTER_CG_Action_1"])
            table.insert(self.tab_idx_tab_name,i18NStr["CHARACTER_CG_Action_2"])
        end
    
        if self.skinId == 1003406 then
            table.insert(self.tab_idx_tab_name,i18NStr["CHARACTER_CG_Action_1"])
            table.insert(self.tab_idx_tab_name,i18NStr["CHARACTER_CG_Action_2"])
            table.insert(self.tab_idx_tab_name,i18NStr["CHARACTER_CG_Action_3"])
        end
    
        if self.skinId == 1001703 then
            table.insert(self.tab_idx_tab_name,i18NStr["CHARACTER_CG_Action_1"])
            table.insert(self.tab_idx_tab_name,i18NStr["CHARACTER_CG_Action_2"])
            table.insert(self.tab_idx_tab_name,i18NStr["CHARACTER_CG_Action_3"])
        end
    
        if self.skinId == 1001803 then
            table.insert(self.tab_idx_tab_name,i18NStr["CHARACTER_CG_Action_1"])
            table.insert(self.tab_idx_tab_name,i18NStr["CHARACTER_CG_Action_2"])
            table.insert(self.tab_idx_tab_name,i18NStr["CHARACTER_CG_Action_3"])
        end
    
        if self.skinId == 1006603 then
            table.insert(self.tab_idx_tab_name,i18NStr["CHARACTER_CG_Action_1"])
            table.insert(self.tab_idx_tab_name,i18NStr["CHARACTER_CG_Action_2"])
        end
    
        if self.skinId == 1004404 then
            table.insert(self.tab_idx_tab_name,i18NStr["CHARACTER_CG_Action_1"])
            table.insert(self.tab_idx_tab_name,i18NStr["CHARACTER_CG_Action_2"])
            table.insert(self.tab_idx_tab_name,i18NStr["CHARACTER_CG_Action_3"])
        end
    end

    self.select_nav_idx = 1
    self.classfly_nav:UpdateItemNum(#self.tab_idx_tab_name)
    self.classfly_nav:UpdateNames(self.tab_idx_tab_name)
    self.classfly_nav:SetSelect(self.select_nav_idx)
  

    local data = {}
    data.remark = remark
    data.roleID = role_id

    local roleInfo = self.playerModel:GetRoleInfoById(role_id)
    if roleInfo then
        data.remarkMap = roleInfo.remarkMap
    end

    uiElemsBinder.roleName.text = self.playerModel:GetRoleRealName(data, skin_id)
    uiElemsBinder.cVName.text = string.format("CV: %s", i18NStr["role_cv_name_" .. role_cfg.id])


    -- if isPcPlatform then
    --     self:ListenPcInput()
    -- end
    self.uiElemsBinder.eventMask:SetActive(false)
    if not DeviceManager.IsSupperSavePhone() then
        uiElemsBinder.screenshotBtn:SetActive(false)
    end
    self.role_info = self.playerModel:GetRoleInfoById(role_id)
    if self.role_info == nil then
       self.playerModel:getRoleInfo(role_id)
    else
        self:OnCheckUI()
    end
    self.uiElemsBinder.changeNameBtn:SetActive(self.role_info and self.role_info.isOwn or false)
    CommonHelper.SetTaskViewAction(EnumDefine.TaskAction.ViewRoleVertical)
    if self.skinId == 1002402 then
        self.classfly_nav:SetGreyIndexs({3,4})
    end

    if self.is3DToggle then
        self:OnToggleClick(self.is3DToggle)
    else
        self:OnToggleClick(false,true)
    end

    -- self:OnSliderChange(self.uiElemsBinder.slider.gameObject,0.4);
end


function M:OnCheckUI( ... )
    if self.role_info ~= nil then
        if self.role_info.isOwn == true then
            local rencentId = self.playerModel:GetRecentlyWearSkin(self.role_info.roleID)
            if self.skinId == 0 or rencentId == self.skinId or self.playerModel:IsOwnSkin(self.role_info.roleID,self.skinId) then
                self.uiElemsBinder.hideUI:SetActive(true)
            else
                self.uiElemsBinder.hideUI:SetActive(false)
            end
        else
            self.uiElemsBinder.hideUI:SetActive(false)
        end
        
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.changeNameBtn, self.OnClickChangeNameBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfButtonClick(self, uiElemsBinder.magnifyBtn, self.OnClickMagnify)
    UITools.AddSelfButtonClick(self, uiElemsBinder.shrinkBtn, self.OnClickShrink)
    UITools.AddSelfSliderListener(self, self.uiElemsBinder.slider.gameObject, self.OnSliderChange)
    UITools.AddSelfClickHandle(self,uiElemsBinder.screenshotBtn,self.OnClickScreenShot)
    UITools.AddSelfClickHandle(self,uiElemsBinder.hideUI,self.OnHideUI)
    UITools.AddSelfClickHandle(self,uiElemsBinder.eventMask,self.OnShowUI)
    UITools.AddSelfClickHandle(self,uiElemsBinder.playBtn,self.OnClickPlayBtn)
    UITools.AddSelfOnDrag(self, self.uiElemsBinder.roleImg.gameObject, self.OnDrag,self.OnBeginDrag,self.OnEndDrag)
    Event.AddSelfListener(self, NetEvt.getRoleInfo, self.OnGetRoleInfo)
    Event.AddSelfListener(self, InternalEvt.updateRoleName, self.UpdateRoleName)

    self.is3DToggle = csharp.CryptoPrefs.GetInt("isShow3D", 0) == 1
    self.toggle_comp = UIToggleComp.new(self.uiElemsBinder.live2DToggle,self.is3DToggle, nil, function(is_select, item_info)
        self:OnToggleClick(is_select)
    end)
end


function M:OnClickPlayBtn()
    if self.select_nav_idx == 1 then
        return
    end

    if self.skinId == 1001505 then
        local args = {
            [2] = EnumDefine.BodyPartType.Chest,
            [3] = EnumDefine.BodyPartType.Buttocks,
            [4] = EnumDefine.BodyPartType.Mechanism,
        }
        self.yinWuInteractive:Trigger(args[self.select_nav_idx])

    elseif self.skinId == 1003505 then

        local args = {
            [2] = EnumDefine.BodyPartType.Chest,
            [3] = EnumDefine.BodyPartType.Buttocks,
        }
        self.rySpInteractive:Trigger(args[self.select_nav_idx])

    elseif self.skinId == 1001105 then
        local args = {
            [2] = EnumDefine.BodyPartType.Head,
            [3] = EnumDefine.BodyPartType.Buttocks,
        }
        self.mnySpInteractive:Trigger(args[self.select_nav_idx])

    elseif self.skinId == 1005003 then
        local args = {
            [2] = EnumDefine.BodyPartType.Head,
            [3] = EnumDefine.BodyPartType.Expand,
        }
        self.cxlttSpInteractive:Trigger(args[self.select_nav_idx])
    elseif self.skinId == 1005103 then
        local args = {
            [2] = EnumDefine.BodyPartType.Head,
            [3] = EnumDefine.BodyPartType.Chest,
        }
        self.slfnSpInteractive:Trigger(args[self.select_nav_idx])
    elseif self.skinId == 1006502 then
        local args = {
            [2] = EnumDefine.BodyPartType.Head,
            [3] = EnumDefine.BodyPartType.Chest,
        }
        self.qiongxianSpInteractive:Trigger(args[self.select_nav_idx])
    elseif self.skinId == 1003406 then
        local args = {
            [2] = EnumDefine.BodyPartType.Head,
            [3] = EnumDefine.BodyPartType.Chest,
            [4] = EnumDefine.BodyPartType.Buttocks,
        }
        self.aierXiSpineInteractive:Trigger(args[self.select_nav_idx])
    elseif self.skinId == 1006603 then
        local args = {
            [2] = EnumDefine.BodyPartType.Chest,
            [3] = EnumDefine.BodyPartType.Buttocks,
        }
        self.luoQiYaSpInteractive:Trigger(args[self.select_nav_idx],nil,true)
    elseif self.skinId == 1004404 then
        local args = {
            [2] = EnumDefine.BodyPartType.Head,
            [3] = EnumDefine.BodyPartType.Chest,
            [4] = EnumDefine.BodyPartType.Ext1,
        }
        self.luoleilaiSpInteractive:Trigger(args[self.select_nav_idx],nil,true)
    else
        local animatorCfgs = self:GetTriggerAnimatorNames()
        if self.roleGo and animatorCfgs[self.select_nav_idx - 1] then
            local part_name = animatorCfgs[self.select_nav_idx - 1]
            self.spineInteractive:TriggerAimAnimation(self.roleGo,part_name,self.roleId,self.skinId,self.moddel)
        end
    end
end


--这里扩展了一个角色多个skeleton的情况，一个部位的效果，可能对应多个skeletonGriphic的动作
--所以这里需要返回part_name 
function M:GetTriggerAnimatorNames()
    local cfg = self:GetInterCfg(self.roleId,self.skinId)
    local animatorCfgs = {}
    for k,v in pairs(cfg or {}) do
        if v.binder == "skeleton" then  --主骨架
            for i,name in pairs(self.BodyNames) do
                if v[name] and v[name].anim then
                    table.insert(animatorCfgs,name)
                end
            end
        end
    end
    return animatorCfgs
end

function M:GetInterCfg(role_id,skin_id)
   

    local interact_config = Configuration.interact_config
    local skin_inter_cfg = interact_config[skin_id]
    local role_inter_cfg = interact_config[role_id]
    if skin_inter_cfg then
        return skin_inter_cfg
    else
        return role_inter_cfg
    end
end


function M:OnGetRoleInfo(req_role_info, req_data)
    self.role_info = req_role_info.roleList[1]
    self:OnCheckUI()
end

function M:UpdateRoleName(roleID,remark)
    if roleID == self.role_info.roleID then
        self.uiElemsBinder.roleName.text = remark
    end
end

function M:OnDrag(eventData)
    local b,startPos = FunctionUtil.ScreenPointToLocalPointInRectangle(self.uiElemsBinder.obj, eventData.pressPosition)
    local a,nowPos = FunctionUtil.ScreenPointToLocalPointInRectangle(self.uiElemsBinder.obj, eventData.position)
    local offset = nowPos - startPos;
    offset.z = 0;
    local pos = self.curTouchPos + offset;
    self.uiElemsBinder.roleImg.transform.localPosition = pos;
    self.curLocalPos = pos;
end

function M:OnBeginDrag( eventData )
    self.curTouchPos = self.uiElemsBinder.roleImg.transform.localPosition;
end

function M:OnEndDrag( eventData )
    
end

function M:OnSliderChange(go, value)
    --self.uiElemsBinder.sizeVal.text = value
    if self.is3DToggle then
        self:CalScale3D()
        self:UpdateRoleScale3D()
    else
        self:CalScale()
        self:UpdateRoleScale()
    end
end

function M:UpdateRoleScale( ... )
    if self.uiElemsBinder.roleImg ~= nil then
        local nowScale = self.initScale*self.curScale;
        self.uiElemsBinder.roleImg.transform.localScale = nowScale;
    end
end

function M:CalScale( ... )
    local value = self.uiElemsBinder.slider.value
    self.curScale = value*1.8+0.8
end

function M:CalScale3D( ... )
    local value = self.uiElemsBinder.slider.value
    self.curScale3D = value*1.8+0.8
end

function M:UpdateRoleScale3D( ... )
    if self.roleGo ~= nil then
        local nowScale = self.initScale3D*self.curScale3D
        self.roleGo.transform.localScale = nowScale
    end
end

--放大
function M:OnClickMagnify()

    local s = self.scaleOffset
    if self.curScale.y + s > self.maxScaleY then
        return
    end
    self.curScale = self.curScale + Vector3.New(s,s,s)
    self.uiElemsBinder.roleImg.transform:DOScale(self.curScale,RUN_TIME):SetEase(Ease.InOutSine)
    self:UpdateBtnState()
end

--缩小
function M:OnClickShrink()
    local s = self.scaleOffset
    if (self.curScale.y - s + limit_offset) < self.originScale.y + limit_offset then
        return 
    end
    self.curScale = self.curScale - Vector3.New(s,s,s)
    self.uiElemsBinder.roleImg.transform:DOScale(self.curScale,RUN_TIME):SetEase(Ease.InOutSine)
    self:UpdateBtnState()
end

--截图
function M:OnClickScreenShot()
    self:OnHideUI()
    GameModules.UIMgr:HideClickEffect()
    CommonHelper.CaptureScreenshot()
    self.timerTable:Append(function()
        self:OnShowUI()
    end,0.02,1)
end

function M:OnHideUI( ... )
    self.isHideUI = true
    self.uiElemsBinder.closeBtn:SetActive(false)
    self.uiElemsBinder.right:SetActive(false)
    self.uiElemsBinder.lB:SetActive(false)
    self.uiElemsBinder.eventMask:SetActive(true)
end

function M:OnShowUI( ... )
    self.isHideUI = false
    self.uiElemsBinder.eventMask:SetActive(false)
    self.uiElemsBinder.closeBtn:SetActive(true)
    self.uiElemsBinder.right:SetActive(true)
    self.uiElemsBinder.lB:SetActive(true)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

--监听鼠标输入
function M:ListenPcInput()

    if self.inputTimer ~= nil then
        self.inputTimer:Stop()
        self.inputTimer = nil
    end
    local boundary = 0.2
    self.inputTimer = self.timerTable:Append(function()
        local offset = csharp.Input.GetAxis("Mouse ScrollWheel")
            if offset > boundary then
                self:OnClickMagnify()
            elseif offset < - boundary then
                self:OnClickShrink()
            end
    end,0,-1)
end

function M:InitScaleInfo()
    local uiElemBinder = self.uiElemsBinder
    self.initScale = Vector3(1,1,1);--uiElemBinder.roleImg.transform.localScale
    self.uiElemsBinder.slider.value = 0.15
    self.curScale = 1
end


--获取小数点后两位
function M:GetNumDot3(num)

    local n = 3
    if type(num) ~= "number" then
        return num    
    end
    n = n or 2
    if num < 0 then
        return -(math.abs(num) - math.abs(num) % 0.1 ^ n)
    else
        return num - num % 0.1 ^ n
    end
end

function M:UpdateBtnState()

    local gray = EnumDefine.ButtonState.Gray
    local normal = EnumDefine.ButtonState.Normal

    if self.curScale.y + self.scaleOffset > self.maxScaleY then
        self.uiElemsBinder.magnifyBtn:SetState(gray)
        self.uiElemsBinder.shrinkBtn:SetState(normal)
    else
        self.uiElemsBinder.magnifyBtn:SetState(normal)
    end

    if ((self.curScale.y - self.scaleOffset) + limit_offset) < (self.originScale.y + limit_offset)  then
        self.uiElemsBinder.magnifyBtn:SetState(normal)
        self.uiElemsBinder.shrinkBtn:SetState(gray)
    else
        self.uiElemsBinder.shrinkBtn:SetState(normal)
    end
end


function M:OnClose()
    self.curLocalPos3D = nil
    self.initPos3D = nil
    if self.roleGo ~= nil then
        FunctionUtil.destroy(self.roleGo)
        self.roleGo = nil
    end
    if self.yinWuInteractive then
        self.yinWuInteractive:Destroy()
        self.yinWuInteractive = nil
    end

    if self.rySpInteractive then
        self.rySpInteractive:Destroy()
        self.rySpInteractive = nil
    end

    if self.mnySpInteractive then
        self.mnySpInteractive:Destroy()
        self.mnySpInteractive = nil
    end

    if self.cxlttSpInteractive then
        self.cxlttSpInteractive:Destroy()
        self.cxlttSpInteractive = nil
    end

    if self.slfnSpInteractive then
        self.slfnSpInteractive:Destroy()
        self.slfnSpInteractive = nil
    end

    if self.qiongxianSpInteractive then
        self.qiongxianSpInteractive:Destroy()
        self.qiongxianSpInteractive = nil
    end

    if self.aierXiSpineInteractive then
        self.aierXiSpineInteractive:Destroy()
        self.aierXiSpineInteractive = nil
    end

    if self.luoQiYaSpInteractive then
        self.luoQiYaSpInteractive:Destroy()
        self.luoQiYaSpInteractive = nil
    end

    if self.luoleilaiSpInteractive then
        self.luoleilaiSpInteractive:Destroy()
        self.luoleilaiSpInteractive = nil
    end
    Event.Brocast(InternalEvt.Play_Role_Anim)
end

--界面销毁
function M:OnDestroy()

    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
end

function M:OnClickClose()
    if self.isHideUI then
        self:OnShowUI()
        return
    end
    self:Close()
end

function M:OnClickChangeNameBtn()
    UIHelper.ShowView(UIViewDef.RoleNewChangeName,self.role_info.roleID, self.skinId,self.role_info.model)
end

function M:OnToggleClick(is_select,isOnlyInit)
    self.is3DToggle = is_select
    if not isOnlyInit then
        csharp.CryptoPrefs.SetInt("isShow3D", is_select and 1 or 0)
    end
    self.uiElemsBinder.nameRoot:SetActive(not self.is3DToggle)
    self.uiElemsBinder.dropNavItem:SetActive(false)
    self.uiElemsBinder.roleNode.gameObject:SetActive(self.is3DToggle)
    if not self.is3DToggle then
        if self.spineInteractive then
            self.spineInteractive:DisableAimAnimation()
        end
    end
    self:ShowRoleImg()
end

function M:InitScaleInfo3D()
    self.curLocalPos3D = self.initPos3D
    local uiElemBinder = self.uiElemsBinder
    self.initScale3D = Vector3(1,1,1);--uiElemBinder.roleImg.transform.localScale
    self.uiElemsBinder.slider.value = 0.15
    self.curScale3D = 1
end

function M:InitPosData()
    if self.is3DToggle then
        self:InitScaleInfo3D()
    else
        self:InitScaleInfo()
    end
end

function M:ShowRoleImg()
    self:InitPosData()
    if self.is3DToggle then
        self:Show3DRoleImg()
    else
        self:Show2DRoleImg()
        self:UpdateRoleScale()
    end
end


function M:Show2DRoleImg()
    self:InitScaleInfo()
    local uiElemsBinder = self.uiElemsBinder
    UIHelper.LoadRoleImg(self.roleId, self.skinId,self.model, self.uiResLoaderCmptCache, uiElemsBinder.roleImg, EnumDefine.ShowRolePanel.ShowRole)
    uiElemsBinder.roleImg.gameObject:SetActive(true)
end

function M:Show3DRoleImg()
    if self.roleGo ~= nil then
        UITools.RemoveSelfClickHandle(self, self.roleGo)
        FunctionUtil.destroy(self.roleGo)
        self.roleGo = nil
    end
    self.uiElemsBinder.roleImg.gameObject:SetActive(false)
    local role_id = self.roleId
    local skin_id = self.skinId
    local model = self.model
    local resName = CommonHelper.GetSpineResName(role_id,skin_id,model)
    local role_prfab = self.prefabLoader:Load(EResType.Spine, resName)
    self.roleGo = FunctionUtil.newObject(role_prfab, self.uiElemsBinder.roleNode)
    self.initScale3D = self.roleGo.transform.localScale
    self.initPos3D = self.roleGo.transform.localPosition
    if self.curLocalPos3D ~= nil then
        self.roleGo.transform.localScale = self.initScale3D*self.curScale3D;
        self.roleGo.transform.localPosition = self.curLocalPos3D;
    else
        self.curScale3D = 1
        self.curLocalPos3D = self.initPos3D;
    end

    UITools.AddSelfOnDrag(self, self.roleGo, self.OnDrag3D,self.OnBeginDrag3D,self.OnEndDrag3D)

    if self.skinId == 1002107 and self.roleGo then
        self.spineInteractive:InitAnim(self.roleGo,self.roleId,self.skinId,self.model)
    end

    if self.yinWuInteractive ~= nil then
        self.yinWuInteractive:Destroy()
        self.yinWuInteractive = nil
    end
    
    if self.skinId == 1001505 and self.roleGo then
        --特殊
        self.yinWuInteractive = YinWuInteractive.new(self.roleGo,self,true)
        self.yinWuInteractive:SetSpineInteractive(self.spineInteractive)
    end

    if self.skinId == 1003505 and self.roleGo then
    
        self.rySpInteractive = RySpInteractive.new(self.roleGo,self)
        self.rySpInteractive:SetSpineInteractive(self.spineInteractive)
    end


    if self.skinId == 1001105 and self.roleGo then
        self.mnySpInteractive = MnySpInteractive.new(self.roleGo,self)
        self.mnySpInteractive:SetSpineInteractive(self.spineInteractive)
    end
    
    if self.skinId == 1005003  and self.roleGo then
        self.cxlttSpInteractive = CxlTTInteractive.new(self.roleGo,self,true)
        self.cxlttSpInteractive:SetSpineInteractive(self.spineInteractive)
    end

    if skin_id == 1003604 and self.roleGo then
        local elemsBinder = CommonHelper.GetUIElemBinder(self.roleGo)
        self.spineInteractive:SetRobotSkinState(elemsBinder)
    end

    if skin_id == 1005103 and self.roleGo then
        self.slfnSpInteractive = SlfnSpInteractive.new(self.roleGo,self,true)
        self.slfnSpInteractive:SetSpineInteractive(self.spineInteractive)
    end

    if skin_id == 1006502 and self.roleGo then
        self.qiongxianSpInteractive = QiongxianSpInteractive.new(self.roleGo,self,true)
        self.qiongxianSpInteractive:SetSpineInteractive(self.spineInteractive)
    end

    if skin_id == 1003406 and self.roleGo then
        self.aierXiSpineInteractive = AierXiSpineInteractive.new(self.roleGo,self,true)
        self.aierXiSpineInteractive:SetSpineInteractive(self.spineInteractive)
    end


    if skin_id == 1006603 and self.roleGo then
        self.luoQiYaSpInteractive = LuoQiYaSpInteractive.new(self.roleGo,self,true)
        self.luoQiYaSpInteractive:SetSpineInteractive(self.spineInteractive)
    end

    if skin_id == 1004404 and self.roleGo then
        self.luoleilaiSpInteractive = LuoLeiLaiSpInteractive.new(self.roleGo,self,true)
        self.luoleilaiSpInteractive:SetSpineInteractive(self.spineInteractive)
    end

    if skin_id == 1003606 and self.roleGo then
        self.spineInteractive:InitAnim(self.roleGo,10036,1003606,0)
    end

end


function M:OnDrag3D(eventData)
    local b,startPos = FunctionUtil.ScreenPointToLocalPointInRectangle(self.uiElemsBinder.roleNode, eventData.pressPosition)
    local a,nowPos = FunctionUtil.ScreenPointToLocalPointInRectangle(self.uiElemsBinder.roleNode, eventData.position)
    local offset = nowPos - startPos;
    offset.z = 0;
    local pos = self.curTouchPos3D + offset;
    self.roleGo.transform.localPosition = pos;
    self.curLocalPos3D = pos;
end

function M:OnBeginDrag3D( eventData )
    self.curTouchPos3D = self.roleGo.transform.localPosition;
end

function M:OnEndDrag3D( eventData )

end


function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.descText.text = i18NStr.CHARACTER_CG_View
end


return M
