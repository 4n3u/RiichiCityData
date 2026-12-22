--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/10/29 11:21:22
    Comment: 角色觉醒界面
]]
--local TimerTable = require "Common/TimerTable"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local PrefabLoader = require "Modules/Resource/PrefabLoader"
local SimpleListView = require "UIView/Common/SimpleListView"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)
local ITEM_BG = {
    "chess_develop_material_frame_1",
    "chess_develop_material_frame_2",
    "chess_develop_material_frame_3"
}
function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    local uiElemsBinder = self.uiElemsBinder
    self.awake_list_view = SimpleListView.new(uiElemsBinder.content, uiElemsBinder.item, self.OnInitChargingItem, self.OnUpdateChargingItem, self)
    self.prefabLoader = PrefabLoader.new()
end

function M:OnShow(role_id,skin_id,model)


    local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    ---@type PlayerModel
    self.playerModel = playerModel
    local roleID = self.playerModel:GetCurRoleID()
    if role_id == nil then
        self.role_info = self.playerModel:GetRoleInfoById(roleID)
        self.cur_skin_id = 0
        self.cur_select_model = 0
        if self.role_info then
            self.cur_select_model = self.role_info.model
        end
    else
        self.role_info = self.playerModel:GetRoleInfoById(role_id)
        roleID = self.role_info.roleID
        self.cur_skin_id = skin_id
        self.cur_select_model = model or 0
    end
    if self.role_info.cultivateStatus == EnumDefine.CultivateStatus.FinishedAwaken then
        UIHelper.ShowView(UIViewDef.RoleCharging, self.role_info.roleID,self.cur_skin_id,self.cur_select_model)
        self:Close();
        return
    end
    self.is_item_enouth = true
    playerModel:getAwakenInfo(roleID)
    self:RefreshRoleInfo();
    self.uiElemsBinder.changeNameBtn:SetActive(self.role_info and self.role_info.isOwn or false)
end

function M:OnRefreshItems(type,type1)
    if self.role_info and self.role_info.roleID then
        self.playerModel:getAwakenInfo(self.role_info.roleID)
    end
end

--刷新角色信息
function M:RefreshRoleInfo( ... )
    local skin_id = self.cur_skin_id == nil and 0 or self.cur_skin_id 
    local model = self.cur_select_model == nil and 0 or self.cur_select_model --使用的形态
    UIHelper.LoadRoleImg(self.role_info.roleID, skin_id,model, self.uiResLoaderCmptCache, self.uiElemsBinder.roleImg, EnumDefine.ShowRolePanel.Role)
    local role_cfg = Configuration.role_config[self.role_info.roleID]
    self.uiElemsBinder.roleName.text = self.playerModel:GetRoleRealName(self.role_info)
    self.uiElemsBinder.roleCV.text = string.format("CV: %s", i18NStr["role_cv_name_" .. role_cfg.id])

    self:OnChangeRoleTimer()
    local role_cfg = Configuration.role_config[self.role_info.roleID]
    local isDisable = role_cfg.isOpenArchives == 0
    if isDisable then
        self.uiElemsBinder.rewardDesc.text = i18NStr.CHARACTER_BOND_REWARDS_WAKE_2
    else
        self.uiElemsBinder.rewardDesc.text = i18NStr.CHARACTER_BOND_REWARDS_WAKE_2_ARCHIVE
    end
end

function M:OnChangeRoleTimer()
    if self.roleGo ~= nil then
        UITools.RemoveSelfClickHandle(self, self.roleGo)
        FunctionUtil.destroy(self.roleGo)
        self.roleGo = nil
    end

    local role_id = self.role_info.roleID
    local skin_id = self.cur_skin_id == nil and 0 or self.cur_skin_id
    local model = self.cur_select_model == nil and 0 or self.cur_select_model --使用的形态
    local resName = CommonHelper.GetSpineResName(role_id,skin_id,model)
    
    if self.role_info.isOwn and CommonHelper.CheckRoleSpineExist(resName) then
        self.uiElemsBinder.roleImg.gameObject:SetActive(false)
        self.uiElemsBinder.lockBtn:SetActive(false)

        local role_prfab = self.prefabLoader:Load(EResType.Spine, resName)
        self.roleGo = FunctionUtil.newObject(role_prfab, self.uiElemsBinder.roleNode)
    else
        self.uiElemsBinder.roleImg.gameObject:SetActive(true)
        UIHelper.LoadRoleImg(self.role_info.roleID, skin_id,model, self.uiResLoaderCmptCache, self.uiElemsBinder.roleImg, EnumDefine.ShowRolePanel.Role)
        if self.role_info.isOwn == false then
            self.uiElemsBinder.roleImg.color = Color.New(180/255, 180/255, 180/255)
            self.uiElemsBinder.lockBtn:SetActive(true)
            self.uiElemsBinder.getState.gameObject:SetActive(false)
            self.uiElemsBinder.goToCollect:SetActive(false)
            -- --显示立即获取
            if self.role_info.source == EnumDefine.RoleSource.Draw or self.role_info.isCanGet then
                self.uiElemsBinder.goGet.text = i18NStr.CHARACTER_TIPS_BTN_OBTAINNOW--["role_source_" .. self.role_info.source].." >>"
                self.uiElemsBinder.goToCollect:SetActive(true)
            else
                self.uiElemsBinder.getState.text = i18NStr["role_source_" .. self.role_info.source]
                self.uiElemsBinder.getState.gameObject:SetActive(true)
            end
        end
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.changeNameBtn, self.OnClickChangeNameBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.okBtn, self.OnClickOk)
    UITools.AddSelfClickHandle(self, uiElemsBinder.backHall, self.OnBackHall)
    UITools.AddSelfClickHandle(self,uiElemsBinder.help,self.OnClickRuleTipsBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.lockBtn, self.OnGotoUnlock)
    UITools.AddSelfClickHandle(self, uiElemsBinder.goToCollect, self.OnGotoUnlock)
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
    Event.AddSelfListener(self, NetEvt.buyProduct, self.OnRefreshItems,1)
    Event.AddSelfListener(self, NetEvt.cmd_refresh_currency, self.OnRefreshItems,2)
    Event.AddSelfListener(self, NetEvt.getAwakenInfo, self.OnGetAwakeInfo)

    Event.AddSelfListener(self, NetEvt.userAwaken, self.OnUserAwaken)
    Event.AddSelfListener(self, NetEvt.getRoleInfo, self.OnGetRoleInfo)
    Event.AddSelfListener(self, InternalEvt.updateRoleName, self.UpdateRoleName)
end

--去解锁
function M:OnGotoUnlock( ... )
    if self.role_info ~= nil then
        if self.role_info.source == EnumDefine.RoleSource.Draw or self.role_info.isCanGet then
            CommonHelper.GameFlowLog("character_no_character_go_btn",self.role_info.roleID)
            ---@type ShopModel
            local shopModel = GameModules.ModelMgr:GetModel(EModelType.Shop)
            shopModel:JumpToHaveRolePool(self.role_info.roleID)
        end
    end
end

function M:OnClickRuleTipsBtn()
    UIHelper.ShowView(UIViewDef.GameHelpDetail,EnumDefine.GameHelpType.RoleCharging,2)
end

function M:OnBackHall( ... )
    UIHelper.HideView(UIViewDef.Role)
    UIHelper.HideView(UIViewDef.RoleCharging)
    self:Close()
end

function M:OnClickClose()
    self:Close()
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
    --UITools.RemoveSelfClickHandle(self)
end

function M:OnClose()
    self.select_charing_idx = nil
    self.role_info = nil
    if self.roleGo ~= nil then
        UITools.RemoveSelfClickHandle(self, self.roleGo)
        FunctionUtil.destroy(self.roleGo)
        self.roleGo = nil
    end
    if self.isAwake then
        self.isAwake = false
        Event.Brocast(InternalEvt.chargingRewardTips)
    end
end

--界面销毁
function M:OnDestroy()
    if self.prefabLoader ~= nil then
        self.prefabLoader:UnLoadAll()
        self.prefabLoader = nil
    end
end

function M:OnClickChangeNameBtn()
    UIHelper.ShowView(UIViewDef.RoleNewChangeName,self.role_info.roleID, self.cur_skin_id, self.role_info.model)
end

function M:OnClickOk()
    if self.role_info == nil then
        return
    end
    local cultivateStatus = self.role_info.cultivateStatus
    if cultivateStatus == EnumDefine.CultivateStatus.FinishedAwaken then
       
    else       
        if cultivateStatus ~= EnumDefine.CultivateStatus.AbleAwaken then
            if self.role_info.isOwn == false then--角色未拥有
                CommonHelper.ShowTips(i18NStr.CHARACTER_BOND_AWAKE_REWARDS_TOAST1, 3)
            else--好感度等级不够
                CommonHelper.ShowTips(i18NStr.CHARACTER_BOND_AWAKE_REWARDS_TOAST2, 3)
            end
        else
            if not self.is_item_enouth then --觉醒道具不足
                CommonHelper.ShowTips(i18NStr.CHARACTER_BOND_AWAKE_REWARDS_TOAST3, 3)
            else
                self.playerModel:userAwaken(self.role_info.roleID,self.role_info.remark)
            end
        end
    end
end

function M:OnClickAwakeItem(go, item_info)
    local pos = go.transform.position
    CommonHelper.ShowNewItemTips(item_info.data.itemID,pos,nil,nil,EnumDefine.UserClickFromType.RoleAwake)
end

function M:OnInitChargingItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, item_info.itemGo, self.OnClickAwakeItem, item_info)
end

--[[
       struct ItemInfo {
        0 require int itemType;         // 物品类型  参考common模块ItemType定义
        1 require int itemID;           // 物品ID
        2 require string name;          // 物品名称
        3 require int num;              // 物品数量
    };
]]
function M:OnUpdateChargingItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    local item_cfg = Configuration.item_config[data.itemID]
    --elemsBinder.name.text = i18NStr["item_name_" .. data.itemID]
    local bgRes = ITEM_BG[1]
    if data.ownNum >= data.NeedNum then
        elemsBinder.num.text = data.ownNum.."/"..data.NeedNum;
    else
        elemsBinder.num.text = "<color=#ff5c86>"..data.ownNum.."</color>/"..data.NeedNum;
        bgRes = ITEM_BG[3]
    end
    if data.itemID == EnumDefine.ItemID.OwlCoin then
        bgRes = ITEM_BG[2]
    end 
    elemsBinder.bg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("RoleNewCharging", bgRes)
    elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
end

function M:OnGetAwakeInfo(data)
    local uiElemsBinder = self.uiElemsBinder
    local cultivateStatus = self.role_info.cultivateStatus
    --重新获取一遍
    local new_state = self.playerModel:GetRoleCultivateStatus(self.role_info.roleID)
    if new_state then
        cultivateStatus = new_state
    end
    -- if cultivateStatus == EnumDefine.CultivateStatus.AbleAwaken then
    --     --显示觉醒
    --     --uiElemsBinder.okTxt.text = i18NStr.ROLE_AWAKE
    --     -- uiElemsBinder.noGiftNode:SetActive(false)
    --     -- uiElemsBinder.normalRoot:SetActive(true)
    --     local is_item_enouth = true
    --     for _, item_data in ipairs(data) do
    --         if item_data.ownNum < item_data.NeedNum then
    --             is_item_enouth = false
    --             break
    --         end
    --     end
    --     --觉醒道具不足
    --     if not is_item_enouth then
    --         --uiElemsBinder.okBtn:SetActive(false)
    --         uiElemsBinder.awakeTips.gameObject:SetActive(true)
    --         -- uiElemsBinder.diableTxt.text = i18NStr.ROLE_AWAKE
    --     else
    --         --uiElemsBinder.okBtn:SetActive(true)
    --         uiElemsBinder.awakeTips.gameObject:SetActive(false)
    --         -- uiElemsBinder.okTxt.text = i18NStr.ROLE_AWAKE
    --     end
    --     self.awake_list_view:UpdateListData(data)
    local bgRes = "chess_develop_btn_wake_1"
    if cultivateStatus == EnumDefine.CultivateStatus.FinishedAwaken then
        
    else
        self.is_item_enouth = true
        for _, item_data in ipairs(data) do
            if item_data.ownNum < item_data.NeedNum then
                self.is_item_enouth = false
                break
            end
        end
        --觉醒道具不足
        if cultivateStatus ~= EnumDefine.CultivateStatus.AbleAwaken then
            if self.role_info.isOwn == false then
                self.uiElemsBinder.awakeTips.text = i18NStr.CHARACTER_BOND_AWAKE_REWARDS_TIPS1
            else
                self.uiElemsBinder.awakeTips.text = i18NStr.CHARACTER_BOND_AWAKE_REWARDS_TIPS2
            end
        else
            if not self.is_item_enouth then
                self.uiElemsBinder.awakeTips.text = i18NStr.CHARACTER_BOND_AWAKE_REWARDS_TIPS3
            else
                bgRes = "chess_develop_btn_wake_2"
            end
        end
    end
    self.uiElemsBinder.awakeIcon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("RoleNewCharging", bgRes)
    self.awake_list_view:UpdateListData(data)
end

function M:OnUserAwaken(data, req_data)
    --使用角色觉醒的皮肤
    local skinID = 0
    for _, skin_cfg_item in pairs(Configuration.role_skin_config) do
        if skin_cfg_item.role_id == req_data.roleID and skin_cfg_item.source == EnumDefine.SkinSource.Awaken then
            skinID = skin_cfg_item.skin_id
            break
        end
    end

    local model = self.cur_select_model
    if skinID == 1001202 or skinID == 1001203 then
        model = EnumDefine.RoleModel.Normal
    end
 
    if req_data.roleID == 10012 and model == EnumDefine.RoleModel.Black and  self.role_info.exp < self.role_info.maxExp then
        model = EnumDefine.RoleModel.Normal
    end

    local useRoleId = self.playerModel:GetCurRoleID()
    if useRoleId ~= req_data.roleID then
        self.playerModel:roleWearSkin(req_data.roleID,skinID,model) --NetEvt.roleWearSkin
    else
        self.playerModel:updateRoleInfo(req_data.roleID, skinID,model)
    end
    --播放觉醒特效，跟抽卡一致  1000201
    UIHelper.ShowView(UIViewDef.RoleAwakeAnimator, req_data.roleID,req_data.remark, skinID,model,function()
        --觉醒完弹出引导弹窗
        CommonHelper.OpenReview(EnumDefine.GreatEvaluateType.Awaken)
    end)
    ---@type ArchivesModel
    local archivesModel=GameModules.ModelMgr:GetModel(EModelType.ArchivesModel)
    archivesModel:userRoleCombineInfoAll()
    self:Close();
end

function M:OnGetRoleInfo(data, req_data)
    
end

function M:UpdateRoleName(roleID,remark)
    if roleID == self.role_info.roleID then
        self.uiElemsBinder.roleName.text = remark
    end
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    self.uiElemsBinder.unGet.text = i18NStr.CHARACTER_TEXT_NOTOWNED
   -- uiElemsBinder.empty_tips.text = i18NStr.ROLE_GIFT_EMPTY 
end

return M
