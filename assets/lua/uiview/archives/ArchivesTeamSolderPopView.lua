--[[
    %@des
]]
--local TimerTable = require "Common/TimerTable"
local SimpleListView = require "UIView.Common.SimpleListView"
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
---@class ArchivesTeamSolderPopBinder
---@field mask UnityEngine.GameObject
---@field btn_close UnityEngine.GameObject
---@field title UnityEngine.UI.Text
---@field teamSolderItem UnityEngine.GameObject
---@field content UnityEngine.RectTransform
---@field viewList UnityEngine.GameObject


---@class TeamSolderItem
---@field normalStatus UnityEngine.GameObject
---@field highlightStatus UnityEngine.GameObject
---@field rewardCountTxt UnityEngine.UI.Text
---@field normalRewardIcon UnityEngine.UI.Image
---@field hasRewardStatus UnityEngine.GameObject
---@field red_Dot UnityEngine.GameObject
---@field solderConditionTxt UnityEngine.UI.Text
---@field solderNameTxt UnityEngine.UI.Text
---@field roleList UnityEngine.Component
---@field logo UnityEngine.UI.Image
---@field logo2 UnityEngine.UI.Image
---@field getRewardBtn UnityEngine.GameObject
---@field roleList UnityEngine.GameObject
---@field roleItem UnityEngine.GameObject

---@class roleItemBinder
---@field avatar UnityEngine.UI.Image
---@field roleName UnityEngine.UI.Text
---@field lvTxt UnityEngine.UI.Text
---@field frame_role UnityEngine.UI.Image
---@field doneMask UnityEngine.GameObject
---@field nohasMask UnityEngine.GameObject
---@field specialLvBg UnityEngine.GameObject
---@field normalLvBg UnityEngine.GameObject
function M:OnBindVariable()
    ---@type ArchivesTeamSolderPopBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------
-- 定义状态优先级
local statusPriority = {
    [2] = 1,  -- 可领取
    [1] = 2,  -- 未完成
    [3] = 3   -- 已领取
}

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    ---@type PlayerModel
    self.playerModel=GameModules.ModelMgr:GetModel(EModelType.Player)
    ---@type ArchivesModel
    self.archivesModel=GameModules.ModelMgr:GetModel(EModelType.ArchivesModel)
end

function M:OnShow(teamCfg)
    --self.timerTable = TimerTable.new()
    self.teamCfg=teamCfg
    self.solderRoleList={}
    self.uiElemsBinder.teamSolderItem:SetActive(false)
    self.uiElemsBinder.title.text=i18NStr[teamCfg.camp_name].."・"..i18NStr["dossier_title_combo"]

    self.comboList=SimpleListView.new(self.uiElemsBinder.content,self.uiElemsBinder.teamSolderItem,self.OnSolderItemInit,self.OnSolderItemUpdate,self)

    self:RefreshRoleList()
    CommonHelper.GameFlowLog("files_camp_fetters_display",teamCfg.camp_id)
end

--订阅事件
function M:OnInitEvent()
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.btn_close,self.OnClickClose)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.mask,self.OnClickClose)
    Event.AddSelfListener(self,NetEvt.userRoleCombineInfo,self.userRoleCombineInfo)
    Event.AddSelfListener(self,NetEvt.userRoleCombineReceive,self.userRoleCombineReceive)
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

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

function M:RefreshRoleList()
    local campCombines=self.archivesModel:GetCamRoleCombines(self.teamCfg.camp_id)
    self.campCombineData={}
    for k,v in pairs(campCombines) do
        self.campCombineData[k]=v
    end

    table.sort(self.campCombineData, function(a, b)
        --return statusPriority[a.status] < statusPriority[b.status]
        -- 首先比较状态优先级
        local statusComparison = statusPriority[a.status] - statusPriority[b.status]
        if statusComparison == 0 then
            -- 如果状态相同，则比较id
            return a.combineId < b.combineId
        else
            return statusComparison < 0
        end
    end)
    self.comboList:UpdateListData(self.campCombineData)
end

function M:SetRoleComboCfg(roleId)
    local comboCfg=Configuration.aossier_role_combo
    for k,v in pairs(comboCfg) do
        for p,q in pairs(v.role) do
            if q ==roleId then
                local inster=true
                for x,y in pairs(self.teamAllComboCfg) do
                    if y.ID == v.ID then
                        inster=false
                        break
                    end
                end
                if inster then
                    table.insert(self.teamAllComboCfg,v)
                   -- logError("11111:"..tostring(v.ID).."   count:"..tostring(#self.teamAllComboCfg))
                end
            end
        end
    end
end

function M:OnSolderItemInit(item_info)
    local cur_idx=item_info.data_idx;
    ---@type TeamSolderItem
    local elemsBinder=item_info.elemsBinder;
    UITools.AddSelfClickHandle(self,elemsBinder.getRewardBtn,self.OnRewardClick,item_info)

end
---@param data UserRoleCombineInfo
function M:OnSolderItemUpdate(item_info,data,index)
    local cur_idx=item_info.data_idx;
    ---@type TeamSolderItem
    local elemsBinder=item_info.elemsBinder;
    local comboCfg= Configuration.aossier_role_combo[data.combineId]
    if comboCfg ==nil then
        item_info.itemGo:SetActive(false)
        log(string.format("combine id is nill ！！ id：%s",data.combineId))
        return
    end
    local redPath = CommonHelper.GetRedFullName({RedEnumDefine.RedName.ArchivesTeam,self.teamCfg.camp_id,RedEnumDefine.RedName.ArchivesRoleBtn,data.combineId})
    self:RegisterRed(redPath,elemsBinder.red_Dot)

    --羁绊状态 1未完成  2可领取  3已领取
    local curStatus=data.status
    elemsBinder.normalStatus:SetActive(curStatus==1 or curStatus==3)
    elemsBinder.highlightStatus:SetActive(curStatus==2)
    elemsBinder.hasRewardStatus:SetActive(curStatus==3)
    --elemsBinder.red_Dot:SetActive(curStatus==2)
    elemsBinder.solderNameTxt.text=i18NStr[comboCfg.name]

    if data.taskType == 1 then
        elemsBinder.solderConditionTxt.text=string.format(i18NStr["dossier_team_text_friendship"],data.taskNum)
    elseif data.taskType==2 then
        elemsBinder.solderConditionTxt.text=string.format(i18NStr["dossier_team_text_friendship_affection"],data.taskNum)
    end

    local award=data.awards[1]
    if award.category == EnumDefine.Category.Title then
        local item_cfg=Configuration.title_config[award.itemId]
        elemsBinder.normalRewardIcon.sprite = self.uiResLoaderCmptCache:LoadTitle(item_cfg.id)
    else
        local item_cfg = Configuration.item_config[award.itemId]
        elemsBinder.normalRewardIcon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
    end
    elemsBinder.rewardCountTxt.text="x"..tostring(award.count)
    elemsBinder.normalRewardIcon:SetNativeSize()

    elemsBinder.logo.sprite=self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.ArchivesTeamSolderPop, "center_frame_unchecked_frame_logo_"..tostring(self.teamCfg.camp_id))
    elemsBinder.logo2.sprite=self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.ArchivesTeamSolderPop, "center_frame_checked-_frame_checked-_logo_"..tostring(self.teamCfg.camp_id))

    elemsBinder.roleItem:SetActive(false)
    local  roleList= SimpleListView.new(elemsBinder.roleList,elemsBinder.roleItem,self.OnRoleItemInit,self.OnRoleItemUpdate,self)
    local comboRoles={}
    for k,v in pairs(data.roleIds) do
        local role={roleId= v, data=data}
        table.insert(comboRoles,role)
    end
    roleList:UpdateListData(comboRoles)
end

function M:OnRoleItemInit(item_info)
    local cur_idx=item_info.data_idx;
    ---@type roleItemBinder
    local elemsBinder=item_info.elemsBinder;

end
function M:OnRoleItemUpdate(item_info,data,index)
    local cur_idx=item_info.data_idx;
    ---@type roleItemBinder
    local elemsBinder=item_info.elemsBinder;
    local roleId=data.roleId
    ---@type UserRoleCombineInfo
    local combineData=data.data
    elemsBinder.roleName.text=i18NStr["role_name_" .. tostring(roleId)]
    local roleData=self.playerModel:GetRoleInfoById(roleId)
    if roleData ==nil then
        logError("role is nil !! roleId:"..tostring(roleId))
        return
    end
    local skinid=roleData.recentSkinId
    if roleData.roleID == EnumDefine.SpecialRole.LongGirl then
        skinid=1002401
    end
    elemsBinder.avatar.sprite = UIHelper.LoadBigHead(roleData.roleID, skinid,roleData.model, self.uiResLoaderCmptCache)
    if self.playerModel:CheckRoleIsOwn(roleId) then
        elemsBinder.nohasMask:SetActive(false)
        local cur_level,need_exp,remain_exp = self.playerModel:GetFeelLvData(roleData.cultivateStatus,roleData.FeelValue or roleData.feelValue,roleData.oathValue)
        elemsBinder.lvTxt.text=tostring(cur_level)
        if roleData.cultivateStatus <= EnumDefine.CultivateStatus.AbleAwaken then
            elemsBinder.normalLvBg:SetActive(true)
            elemsBinder.specialLvBg:SetActive(false)
        elseif roleData.cultivateStatus <= EnumDefine.CultivateStatus.FinishedOath then
            elemsBinder.normalLvBg:SetActive(false)
            elemsBinder.specialLvBg:SetActive(true)
        end
        local isOk=false
        if combineData.taskType==1 then
            --logError(string.format("cultivateStatus:%s    cur_level:%s",roleData.cultivateStatus,cur_level))
            if roleData.cultivateStatus >= EnumDefine.CultivateStatus.FinishedAwaken then
                isOk=cur_level+5>=combineData.taskNum
                --logError("leve：%s   taskNum:%s",cur_level,combineData.taskNum)
            else
                isOk=cur_level>=combineData.taskNum
            end

        elseif combineData.taskType==2 then
            isOk =cur_level>=combineData.taskNum and roleData.cultivateStatus >= EnumDefine.CultivateStatus.FinishedAwaken
        end


        elemsBinder.doneMask:SetActive(isOk)

    else
        elemsBinder.doneMask:SetActive(false)
        elemsBinder.nohasMask:SetActive(true)
        elemsBinder.lvTxt.text=""
        elemsBinder.normalLvBg:SetActive(false)
        elemsBinder.specialLvBg:SetActive(false)
    end
end

---------------------------------------事件------------------------------------------------------------

function M:OnClickClose()
    self:Close()
    CommonHelper.GameFlowLog("files_camp_fetters_close",self.teamCfg.camp_id)
end

function M:OnRewardClick(go,item_info)
    --羁绊状态 1未完成  2可领取  3已领取
    local data=item_info.data
    local curStatus=data.status
    if curStatus ~= 2 then
        local pos = go.transform.position
        pos.y = pos.y - 0.05
        local award=data.awards[1]
        UIHelper.ShowView(UIViewDef.ItemTips, { itemID = award.itemId, num = award.count }, pos)
        CommonHelper.GameFlowLog("files_camp_fetters_list_item_click",data.combineId)
        return
    end
    self.archivesModel:userRoleCombineReceive(data.combineId)
    CommonHelper.GameFlowLog("files_camp_fetters_list_item_get",data.combineId)
end

function M:userRoleCombineInfo(data,req_data)
    if req_data.camp == self.teamCfg.camp_id then
        self:RefreshRoleList()
        Event.Brocast(InternalEvt.ON_RED_CHANGE)
    end
end

function M:userRoleCombineReceive(data,req_data)
    ---@type Award
    local awards=data[1]
    --CommonHelper.ShowReward(awards)
    CommonHelper.ShowReward({[1] = {itemID = awards.itemId, num = awards.count}})
    --self.archivesModel:userRoleCombineInfo(self.teamCfg.camp_id)

    local combineId=req_data.combineId
    local comboCfg= Configuration.aossier_role_combo[combineId]
    local compIds={}
    compIds[self.teamCfg.camp_id]=self.teamCfg.camp_id
    for k,v in pairs(comboCfg.role) do
        local roleCfg=Configuration.role_config[v]
        compIds[roleCfg.camp]=roleCfg.camp
    end
    for k,v in pairs(compIds) do
        self.archivesModel:userRoleCombineInfo(v)
    end

end


return M
