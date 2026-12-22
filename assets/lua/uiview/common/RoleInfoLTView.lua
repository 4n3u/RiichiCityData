--[[
    Copyright(c) LanwuGame
    Creator     : liaoguobiao
    Date        : 3/25/2020
    Comment:  角色信息部分 公用UI
]]

local UIViewBase = require "Modules/UIView/UIViewBase"
local RoleInfoLTView = class(UIViewBase)

function RoleInfoLTView:ctor()
end

function RoleInfoLTView:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    local tmpUIElemsBinder = self.uiElemsBinder

    UITools.AddSelfClickHandle(self, tmpUIElemsBinder.roleBtnGo, self.OnClickRoleInfoBtn)
end

function RoleInfoLTView:OnInitEvent()
    Event.AddSelfListener(self, NetEvt.c2s_modify_nickname, self.OnNetEvtModifyNickName)
    Event.AddSelfListener(self, InternalEvt.CMD_UPDATE_SELF_VIP, self.OnEventSetVIP)
    Event.AddSelfListener(self, InternalEvt.CMD_UPDATE_USERLEVEL, self.OnEventUpadateUserLevel)
end

function RoleInfoLTView:OnShow()
    self:Refresh()
end

function RoleInfoLTView:OnClose()
end

function RoleInfoLTView:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function RoleInfoLTView:OnDestroy()
    UITools.RemoveSelfClickHandle(self)
end

function RoleInfoLTView:Refresh()
    local tmpPlayerModle = GameModules.ModelMgr:GetModel(EModelType.Player)
    local url = tmpPlayerModle:GetIcon()

    if url then
        CommonHelper.SetSpriteByURL(self.uiElemsBinder.roleIconImg, url)
    else
        self.uiElemsBinder.roleIconImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.EAtlasName.Common, "default_head")
    end

    self:RefreshNickName()
    self:RefreshLevel()
    self:RefreshExp()
    self:RefreshVIP()
end

function RoleInfoLTView:RefreshNickName()
    local tmpPlayerModle = GameModules.ModelMgr:GetModel(EModelType.Player)
    self.uiElemsBinder.nameText.text = tmpPlayerModle:GetNickName()
end

function RoleInfoLTView:RefreshLevel()
    local tmpPlayerModle = GameModules.ModelMgr:GetModel(EModelType.Player)
    self.uiElemsBinder.levelText.text = string.format("Lv.%s", tmpPlayerModle:GetUserLevel() or 1)
end

function RoleInfoLTView:RefreshExp()
    local tmpPlayerModle = GameModules.ModelMgr:GetModel(EModelType.Player)
    self.uiElemsBinder.expImg.fillAmount = (tonumber(tmpPlayerModle:GetExp()) / Configuration.level[tmpPlayerModle:GetUserLevel() + 1].needExp)
    -- self.uiElemsBinder.expText.text = tostring(tmpPlayerModle:GetExp()) .. "/" .. Configuration.level[tmpPlayerModle:GetUserLevel() + 1].needExp
end

function RoleInfoLTView:RefreshVIP()
    local tmpPlayerModle = GameModules.ModelMgr:GetModel(EModelType.Player)
    
    if tmpPlayerModle:GetVip() == 0 then
        self.uiElemsBinder.vipText.text = ""
    else
        self.uiElemsBinder.vipText.text = tostring(tmpPlayerModle:GetVip())
    end
end

function RoleInfoLTView:OnNetEvtModifyNickName(name)
    self:RefreshNickName()
end

function RoleInfoLTView:OnEventSetVIP()
    self:RefreshVIP()
end

--更新玩家等级
function RoleInfoLTView:OnEventUpadateUserLevel()
    self:RefreshLevel()
    self:RefreshExp()
end

function RoleInfoLTView:OnClickRoleInfoBtn(go)
    UIHelper.ShowView(UIViewDef.PersonalInfo)
end

return RoleInfoLTView