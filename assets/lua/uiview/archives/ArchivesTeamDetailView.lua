--[[
    %@des
]]
local TimerTable = require "Common/TimerTable"
local SimpleListView = require "UIView.Common.SimpleListView"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local UIViewBase = require "Modules/UIView/UIViewBase"
local DOTween = csharp.DOTween

local M = class(UIViewBase)

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class ArchivesTeamDetailBinder
---@field btn_hall UnityEngine.GameObject
---@field backBtn UnityEngine.GameObject
---@field backMainBtn UnityEngine.GameObject
---@field progressTxt UnityEngine.UI.Text
---@field btn_Check UnityEngine.GameObject
---@field teamName UnityEngine.UI.Text
---@field solderBtn UnityEngine.GameObject
---@field roleItem UnityEngine.GameObject
---@field content UnityEngine.RectTransform
---@field teamLogo UnityEngine.UI.Image
---@field roleList UnityEngine.GameObject
---@field teamMsg UnityEngine.GameObject
---@field teamName2 UnityEngine.UI.Text
---@field teamDes UnityEngine.UI.Text
---@field scrollbar UnityEngine.GameObject
---@field teamDesObj UnityEngine.GameObject
---@field animRoot UnityEngine.GameObject
---@field redPoint UnityEngine.GameObject
---@field animRoot UnityEngine.Animator
---@field btnTitle UnityEngine.UI.Text

---@class RoleItem
---@field roleItem UnityEngine.GameObject
---@field avatar UnityEngine.UI.Image
---@field roleName UnityEngine.UI.Text
---@field lvObj UnityEngine.GameObject
---@field lvTxt UnityEngine.GameObject
---@field lvFullObj UnityEngine.GameObject
---@field frame_role UnityEngine.UI.Image
---@field mask UnityEngine.GameObject
function M:OnBindVariable()
    ---@type ArchivesTeamDetailBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

local role_config = Configuration.role_config

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    self.uiElemsBinder.roleItem:SetActive(false)
    ---@type PlayerModel
    self.playerModel=GameModules.ModelMgr:GetModel(EModelType.Player)
    ---@type ArchivesModel
    self.archivesModel=GameModules.ModelMgr:GetModel(EModelType.ArchivesModel)
end

function M:OnShow(teamCfg)
    self.timerTable = TimerTable.new()
    self.isClosing = false
    self.teamCfg=teamCfg
    self.uiElemsBinder.teamLogo.sprite=self.uiResLoaderCmptCache:LoadSprite(EResType.camplogo, self.teamCfg.camp_logo);
    self.uiElemsBinder.teamLogo:SetNativeSize()
    self.archivesModel:userRoleCombineInfo(teamCfg.camp_id)
    local nowProgress=0
    for k,v in pairs(self.teamCfg.camp_role) do
        if self.playerModel:CheckRoleIsOwn(v) then
            nowProgress=nowProgress+1
        end
    end

    self.uiElemsBinder.progressTxt.text=string.format(i18NStr["dossier_outfit_text_get"],nowProgress,#self.teamCfg.camp_role)
    self.uiElemsBinder.teamName.text=i18NStr[self.teamCfg.camp_name]
    self.uiElemsBinder.teamName2.text=i18NStr[self.teamCfg.camp_name]
    self.uiElemsBinder.teamDes.text=i18NStr[self.teamCfg.camp_desc]

    self.roleList=SimpleListView.new(self.uiElemsBinder.content,self.uiElemsBinder.roleItem,self.OnRoleItemInit,self.OnRoleItemUpdate,self)
    self.roleList:UpdateListData(self.teamCfg.camp_role)

    --self.uiElemsBinder.teamDesObj:SetActive(false)
    --1 战队成员  2战队详情
    self.showTyp=1
    self.changeAnimIng=false
    self.uiElemsBinder.btnTitle.text=i18NStr.dossier_team_btn_view_archive
    self:CheckRedPoint()
end

--订阅事件
function M:OnInitEvent()
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.backBtn,self.OnClickClose)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.backMainBtn,self.OnClickBackMain)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.btn_Check,self.OnClickCheck)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.solderBtn,self.OnClickSolder)
    Event.AddSelfListener(self, NetEvt.userRoleCombineInfo, self.CheckRedPoint)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    self.isClosing = false;
    self.changeAnimIng=false
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end
function M:OnRoleItemInit(item_info)
    ---@type RoleItem
    local itemBinder=item_info.elemsBinder;
    UITools.RemoveSelfClickHandle(self,itemBinder.roleItem);
    UITools.AddSelfClickHandle(self,itemBinder.roleItem,self.OnRoleItemClick,item_info);

end


function M:OnRoleItemUpdate(item_info,data,index)
    local cur_idx=item_info.data_idx;
    ---@type RoleItem
    local elemsBinder=item_info.elemsBinder;
    local roleId=item_info.data;
    local role_cfg =self:GetRoleCfg(roleId)
    elemsBinder.roleName.text=i18NStr["role_name_" .. roleId]
    --logError(string.format("222 role :%s ",role_cfg))
    local roleData = self.playerModel:GetRoleInfoById(roleId)
    local skinid=roleData.recentSkinId
    if roleData.roleID == EnumDefine.SpecialRole.LongGirl then
        skinid = 1002401
    end

    if roleData.roleID == 10057 then
        skinid = 1005701
        elemsBinder.roleName.text = i18NStr.ROLE_YAYOI_NAME_3
        elemsBinder.avatar.sprite = self.uiResLoaderCmptCache:LoadBigHeadByName("10057_robot")
    else
        elemsBinder.avatar.sprite = UIHelper.LoadBigHead(roleData.roleID, skinid,roleData.model, self.uiResLoaderCmptCache)
    end
    
 
    elemsBinder.mask:SetActive(not roleData.isOwn)
end



--------------------------------------------事件----------------------------------------------------
function M:OnClickClose()
    if self.isClosing or self.changeAnimIng then
        return;
    end
    self.isClosing=true

    if self.showTyp == 1 then
        self.uiElemsBinder.animRoot:Play("ArchivesTeamDetailPanel_LeftExit",0,0);
    else
        self.uiElemsBinder.animRoot:Play("ArchivesTeamDetailPanel_RightExit",0,0);
    end



    self:DelayClose(0.4)
    CommonHelper.GameFlowLog("files_camp_detail_btn_back_click",nil,nil,self.teamCfg.camp_id)
end

function M:OnClickBackMain()
    if self.isClosing or self.changeAnimIng then
        return;
    end
    self:Close()
    UIHelper.HideView(UIViewDef.ArchivesTeamMain)
    UIHelper.HideView(UIViewDef.ArchivesMain)
    UIHelper.HideView(UIViewDef.GameMenu)
    Event.Brocast(InternalEvt.playHallAnimator)
    CommonHelper.GameFlowLog("files_camp_detail_btn_home_click",nil,nil,self.teamCfg.camp_id)
end
function M:OnClickCheck()
    if self.changeAnimIng then
        return
    end
    local changeType=1
    if self.showTyp==1 then
        self.uiElemsBinder.animRoot:Play("ArchivesTeamDetailPanel_Right",0,0);
        changeType=2
        CommonHelper.GameFlowLog("files_camp_detail_btn_desc_click",nil,nil,self.teamCfg.camp_id)
        self.timerTable:Append(function()
            self.uiElemsBinder.roleList:SetActive(false)
        end,0.45,1)
    else
        self.uiElemsBinder.roleList:SetActive(true)
        self.uiElemsBinder.animRoot:Play("ArchivesTeamDetailPanel_Left",0,0);
        changeType=1
        CommonHelper.GameFlowLog("files_camp_detail_btn_fetters_click",nil,nil,self.teamCfg.camp_id)
    end

    self.changeAnimIng=true
    self.timerTable:Append(function()
        self.showTyp=changeType
        self.changeAnimIng=false
        if changeType ==1 then
            self.uiElemsBinder.btnTitle.text=i18NStr.dossier_team_btn_view_archive
        else
            self.uiElemsBinder.btnTitle.text=i18NStr.dossier_team_btn_view_desc
        end

    end,0.44,1)

    --[[
    local moveDis=1013
   -- local seq = DOTween.Sequence()
    if self.uiElemsBinder.roleList.activeSelf then
        self.uiElemsBinder.teamDesObj:SetActive(true)
        self.uiElemsBinder.animRoot .transform:DOLocalMoveX(moveDis,1):OnComplete(function()
            self.uiElemsBinder.roleList:SetActive(false)
        end)
    else
        self.uiElemsBinder.roleList:SetActive(true)
        self.uiElemsBinder.animRoot .transform:DOLocalMoveX(0,1):OnComplete(function()
            self.uiElemsBinder.teamDesObj:SetActive(false)
        end)
    end
    --]]

end

function M:OnClickSolder()
    if self.isClosing then
        return;
    end
    UIHelper.ShowView(UIViewDef.ArchivesTeamSolderPop,self.teamCfg)
end

function M:OnRoleItemClick(go,item_info)
    if self.isClosing then
        return;
    end
    local idx=item_info.data_idx;
    local roleId=item_info.data;
    --local role_cfg =self:GetRoleCfg(roleId)
   UIHelper.ShowView(UIViewDef.ArchivesRoleRelation,roleId)
    CommonHelper.GameFlowLog("files_camp_detail_list_role_click",roleId,nil,self.teamCfg.camp_id)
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

function M:CheckRedPoint()
--[[
    local show=self.archivesModel:checkCombineRedDotByCamp(self.teamCfg.camp_id)
    self.uiElemsBinder.redPoint:SetActive(show)
]]

    local redPath = CommonHelper.GetRedFullName({RedEnumDefine.RedName.ArchivesTeam,self.teamCfg.camp_id,RedEnumDefine.RedName.ArchivesRoleBtn})
    self:RegisterRed(redPath,self.uiElemsBinder.redPoint)
end

return M
