--[[
    %@des
]]
local TimerTable = require "Common/TimerTable"
--local SimpleListView = require "UIView.Common.SimpleListView"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class ArchivesRoleRelationViewBinder
---@field backBtn UnityEngine.GameObject
---@field backMainBtn UnityEngine.GameObject
---@field checkButton UnityEngine.GameObject
---@field curRole UnityEngine.GameObject
---@field mask UnityEngine.GameObject

---@class roleItem
---@field curRole UnityEngine.GameObject
---@field avatar UnityEngine.UI.Image
---@field roleName UnityEngine.UI.Text
---@field frame_role UnityEngine.UI.Image
---@field mask UnityEngine.GameObject

---@class relationRole
---@field role UnityEngine.GameObject
---@field outLine UnityEngine.GameObject
---@field relationTxt UnityEngine.UI.Text

---@class roleRelationsRole
---@field roleId number
---@field relationStr string


function M:OnBindVariable()
    ---@type ArchivesRoleRelationViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

local relations={
    Dossier_role_relation_1="Dossier_role_relation_1",
    Dossier_role_relation_2="Dossier_role_relation_2",
    Dossier_role_relation_3="Dossier_role_relation_3",
    Dossier_role_relation_4="Dossier_role_relation_4",
    Dossier_role_relation_5="Dossier_role_relation_5",
    Dossier_role_relation_6="Dossier_role_relation_6",
    Dossier_role_relation_7="Dossier_role_relation_7",
    Dossier_role_relation_8="Dossier_role_relation_8",
    Dossier_role_relation_9="Dossier_role_relation_9",
    Dossier_role_relation_10="Dossier_role_relation_10",
    Dossier_role_relation_11="Dossier_role_relation_11",
    Dossier_role_relation_12="Dossier_role_relation_12",
    Dossier_role_relation_13="Dossier_role_relation_13",
    Dossier_role_relation_14="Dossier_role_relation_14",
    Dossier_role_relation_15="Dossier_role_relation_15",
    Dossier_role_relation_16="Dossier_role_relation_16",
    Dossier_role_relation_17="Dossier_role_relation_17",
    Dossier_role_relation_18="Dossier_role_relation_18",
}



local aossier_team_relation=Configuration.aossier_team_relation

local role_config = Configuration.role_config

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    --self.curRoleElemsBinder=CommonHelper.GetUIElemBinder(self.uiElemsBinder.curRole)
    ---@type PlayerModel
    self.playerModel=GameModules.ModelMgr:GetModel(EModelType.Player)
end

function M:OnShow(roleId)
    self.timerTable = TimerTable.new()
    self.isClosing = false;
    self:SwitchRole(roleId)
end

--订阅事件
function M:OnInitEvent()
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.backBtn,self.OnClickClose)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.backMainBtn,self.OnClickBackMain)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.checkButton,self.OnClickCheckBtn)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    self.isClosing = false;
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end
function M:SwitchRole(roleId,clickChange)
    self.curRoleId=roleId
    self.curRoleCfg=self:GetRoleCfg(roleId)
    local lroles=self.uiElemsBinder.lroles
    local rroles=self.uiElemsBinder.rroles

    for k,v in pairs(lroles) do
        v:SetActive(false)
    end

    for k,v in pairs(rroles) do
        v:SetActive(false)
    end

    self:ShowRoleItem(self.uiElemsBinder.curRole,roleId)

    self.relationCfg=self:GetRelationcCfg(roleId)
    if self.relationCfg == nil then
        logError("role relation cfg is nil !!! roleid:"..tostring(roleId))
        return
    end
    self.roleRelationsRole=self:GetRelationRole(self.relationCfg)

    --赋值角色关系网
    local relationsRoleItems=self:GetRelationItems(#self.roleRelationsRole)

    for k,v in pairs(self.roleRelationsRole) do
        local curRelationItem=relationsRoleItems[k]
        curRelationItem:SetActive(true)
        self:ShowRelationRoleItem(curRelationItem,v)
    end
    if clickChange then
        self.uiElemsBinder.animRoot:Play("ArchivesRoleRelationPanel_Expand",0,0.2);
    else
        self.uiElemsBinder.animRoot:Play("ArchivesRoleRelationPanel_Expand",0,0);
    end

    CommonHelper.GameFlowLog("files_camp_connect_dispaly",roleId)
end

function M:GetRoleCfg(roleId)
    for k,v in pairs(role_config) do
        --print("role id %s   %s",v.id,roleId)
        if tonumber(v.id) == tonumber(roleId) then
            return v
        end
    end
    return nil
end
function M:GetRelationcCfg(roleId)
    for k,v in pairs(aossier_team_relation) do
        if v.ID == roleId then
            return v
        end
    end
    return nil
end

---@return roleRelationsRole
function M:GetRelationRole(relationCfg)

    local roleRelationsRole={}
    for k,v in pairs(relations) do
        local relationValue=relationCfg[k]
        --logError(string.format("relation key:%s value:%s",k,#relationValue))
        if #relationValue > 0 then
            for _,_v in pairs(relationValue) do
                local relation={roleId=_v,relationStr=v}
                table.insert(roleRelationsRole,relation)
            end
        end
    end
    return roleRelationsRole

end

function M:GetRelationItems(num)
    --logError("num:"..tostring(num))
    local lroles=self.uiElemsBinder.lroles
    local rroles=self.uiElemsBinder.rroles
    local relationItems={
        [1]={rroles[2]},
        [2]={lroles[2],rroles[2]},
        [3]={lroles[3],rroles[1],rroles[3]},
        [4]={lroles[1],lroles[3],rroles[1],rroles[3]},
        [5]={lroles[1],lroles[3],rroles[1],rroles[2],rroles[3]},
        [6]={lroles[1],lroles[2],lroles[3],rroles[1],rroles[2],rroles[3]},
    }
    return relationItems[num]
end
---@param relationCfg roleRelationsRole
function M:ShowRelationRoleItem(relationItem,relationCfg)

    local roleId=relationCfg.roleId
    local relationStr=relationCfg.relationStr
    ---@type relationRole
    local elemBiner=CommonHelper.GetUIElemBinder(relationItem)
    self:ShowRoleItem(elemBiner.role,roleId)
    --设置关系线
    local relationCfg=self:GetRelationcCfg(roleId)
    local roleRelationsRoles=self:GetRelationRole(relationCfg)


    elemBiner.outLine:SetActive(#roleRelationsRoles>1)
    --设置与当前角色的关系
    elemBiner.relationTxt.text=i18NStr[relationStr]
    csharp.Util.ForceRebuildLayoutImmediate(elemBiner.relationTxt:GetComponent("RectTransform"))
    --elemBiner.relationTxt:GetComponent("RectTransform"):ForceRebuildLayoutImmediate();

end
function M:ShowRoleItem(roleItem,roleId)
    ---@type roleItem
    local elementsBinder=CommonHelper.GetUIElemBinder(roleItem)
    elementsBinder.roleName.text=i18NStr["role_name_" .. roleId]
    local roleData=self.playerModel:GetRoleInfoById(roleId)
    if roleData ==nil then
        logError("role is nil !! roleId:"..tostring(roleId))
        return
    end
    local skinid=roleData.recentSkinId
    if roleId == EnumDefine.SpecialRole.LongGirl then
        skinid=1002401
    end

    if roleId == 10057 then
        elementsBinder.roleName.text = i18NStr.ROLE_YAYOI_NAME_3
        elementsBinder.avatar.sprite = self.uiResLoaderCmptCache:LoadBigHeadByName("10057_robot")
    else
        elementsBinder.avatar.sprite=UIHelper.LoadBigHead(roleData.roleID, skinid,roleData.model, self.uiResLoaderCmptCache)
    end

    elementsBinder.mask:SetActive(not self.playerModel:CheckRoleIsOwn(roleId))

    UITools.RemoveSelfClickHandle(self,elementsBinder.curRole)
    UITools.AddSelfClickHandle(self,elementsBinder.curRole,self.OnClickRoleItem,roleId)
end


--------------------------------------------事件----------------------------------------------------
function M:OnClickClose()
    if self.isClosing then
        return;
    end
    self.isClosing=true
    self.uiElemsBinder.animRoot:Play("ArchivesRoleRelationPanel_Exit",0,0);
    self:DelayClose(0.7)
    CommonHelper.GameFlowLog("files_camp_connect_btn_back_click")
end

function M:OnClickBackMain()
    if self.isClosing then
        return;
    end
    self:Close()
    UIHelper.HideView(UIViewDef.ArchivesMain)
    UIHelper.HideView(UIViewDef.ArchivesTeamDetail)
    UIHelper.HideView(UIViewDef.ArchivesTeamMain)
    UIHelper.HideView(UIViewDef.GameMenu)
    Event.Brocast(InternalEvt.playHallAnimator)
    CommonHelper.GameFlowLog("files_camp_connect_btn_home_click")
end

function M:OnClickCheckBtn()
    if self.isClosing then
        return;
    end
    UIHelper.ShowView(UIViewDef.RoleDes, nil,nil,self.curRoleId)
    CommonHelper.GameFlowLog("files_camp_connect_btn_detail_click",self.curRoleId)
end

function M:OnClickRoleItem(go,roleId)
    if self.isClosing then
        return;
    end
    if self.curRoleId == roleId then
        return
    end
    CommonHelper.GameFlowLog("files_camp_connect_link_role_click",roleId,self.curRoleId)

    local parentName=go.transform.parent.parent.name
    local goName=go.transform.parent.name
    local animaName=nil
    if parentName =="CL"then
        if goName =="role1"  then
            animaName="Expand_LT"
        elseif goName =="role2" then
            animaName="Expand_L"
        elseif goName=="role3" then
            animaName="Expand_LB"
        end
    else
        if goName =="role1"  then
            animaName="Expand_RT"
        elseif goName =="role2" then
            animaName="Expand_R"
        elseif goName=="role3" then
            animaName="Expand_RB"

        end

    end
    if animaName ~=nil then
        self.uiElemsBinder.animRoot:Play(animaName,0,0);
        self.timerTable:Append(function()
            self:SwitchRole(roleId,true)
        end,0.7,1)
    end

end

return M
