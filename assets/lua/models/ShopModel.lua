--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/11/9 15:18:48
    Comment: 商店
]]

---@class drawProduct
---@field itemId number
---@field type number 1:角色 2:道具 3:装备



---@class award
---@field itemId number
---@field count number
---@field category Category
---@field expireTime number


---@class optionalPoolStartInfo
---@field isEnd boolean
---@field isCompensate boolean
---@field compensateAward award[]
---@field poolInfo PoolInfo

---@class PoolInfo
---@field pool number --2000 自选UP卡池
---@field leftTime number
---@field drawProductList drawProduct[]
---@field limits drawProduct[]
---@field ups drawProduct[]
---@field poolSkinId number
---@field exchangeNum number
---@field isStart boolean  自选卡池-是否已经开始
---@field canCompensate boolean 自选卡池-是否可以领取补偿奖励
---@field canGiveUp boolean 自选卡池-是否可以放弃开启卡池
---@field availableUpList drawProduct[] 自选卡池-可up列表

---@class optionalPoolUpInfo
---@field itemId number
---@field type number
---@field isOwn boolean
---@field parentPool number  4：男池 5:女池
---@field dualAllowChange boolean

---@class optionalSkinStartInfo
---@field isCompensate boolean
---@field compensateAward award[]

---@class OptionalSkinGetChooseListRsp
---@field code number
---@field message string
---@field data optionalSkinChooseInfo[]

---@class optionalSkinChooseInfo
---@field roleId number
---@field skinId number
---@field currencyId number
---@field currencyNum number
---@field isOwn boolean //  是否拥有
---@field roleOwned  boolean//角色是否拥有
---@field isSelling boolean // 是否在售卖中
---@field sellEndAt number // 售卖结束时间

---@class buyOptionalSkinRsp
---@field code number
---@field message string
---@field data ItemInfo[]

---@class ItemInfo
---@field itemType number
---@field itemID number
---@field name string
---@field num number
---@field isEquip boolean
---@field recycleNum number
---@field isExpired boolean
---@field expiredAt number
---@field label number
---@field source number
---@field giftContent ItemBriefInfo[]
---@field feelValue number
---@field isCanEquip boolean
---@field isLock boolean
---@field createTime number
---@field limitedStartTime number
---@field limitedEndTime number






---@class ShopModel
local M = class()

--网络消息
local RSP = {}

--此模块使用到的事件定义
NetEvt.getProductList = "getProductList"
NetEvt.payCallback = "payCallback"
NetEvt.buyProduct = "buyProduct"
NetEvt.getProductInfo = "getProductInfo"
NetEvt.refreshSundry = "refreshSundry"
NetEvt.getWelfareInfo = "getWelfareInfo"
NetEvt.receiveWelfareAward = "receiveWelfareAward"
NetEvt.storeRed = "storeRed"
NetEvt.drawRed = "drawRed"
--抽卡
NetEvt.getDraw = "getDraw"
NetEvt.userDraw = "userDraw"
NetEvt.newerPoolShop = "newerPoolShop"
NetEvt.drawPoolChooseUp = "drawPoolChooseUp"
InternalEvt.closeDrawPreviewView = "closeDrawPreviewView"

--自选卡池
NetEvt.optionalPoolStart = "optionalPoolStart"
NetEvt.optionalPoolGetUpList = "optionalPoolGetUpList"
NetEvt.optionalPoolChooseUp = "optionalPoolChooseUp"

NetEvt.optionalSkinStart = "optionalSkinStart"
NetEvt.optionalSkinGetChooseList = "optionalSkinGetChooseList"
NetEvt.optionalSkinChoose = "optionalSkinChoose"
NetEvt.buyOptionalSkin = "buyOptionalSkin"

--周年自选卡池
NetEvt.dualUpPoolStart = "dualUpPoolStart"
NetEvt.dualUpPoolGetUpList = "dualUpPoolGetUpList"
NetEvt.dualUpPoolChooseUp = "dualUpPoolChooseUp"

NetEvt.dualSkinStart = "dualSkinStart"
NetEvt.dualSkinGetChooseList = "dualSkinGetChooseList"
NetEvt.dualSkinChoose = "dualSkinChoose"
NetEvt.buyDualSkin = "buyDualSkin"

NetEvt.welfareShopList  = "welfareShopList"
NetEvt.welfareShopExchange = "welfareShopExchange"

--支付回调
NetEvt.payCallback="payCallback"
NetEvt.dmmPayCallback="dmmPayCallback"

--跳转到福利界面
InternalEvt.jump_welfare_view = "jump_welfare_view"
InternalEvt.receive_new_skin = "receive_new_skin"


local _instance
--初始化
function M:Init()
    _instance = self
    self.is_exit_skin = nil
    self.is_daily_not = false
    self.isWelfareRed = false
    self.pool_list = nil
    self.pre_pool_table = nil
    self.pool_table = nil
    self.last_draw_pool = nil
    self.ach_can_pop = true
    self.is_replay_emo = true
    self.is_replay_yuzhu = true
    self.is_replay_mo = true
    self.is_replay_asukaNew = true
    self.is_replay_bupo = true
    self.is_tachPool = true
    self.is_yangCaiPool = true
    self.replay_states = {}
    self.jump_to_pack = nil
    self.isNotPlayRoleVideo = false
    self.skin_classfly = {} --皮肤的分类（用于记录有没有分类）
    ---@type optionalPoolUpInfo[]
    self.optionPoolsRoles = nil;--up的角色列表    ---@type optionalSkinChooseInfo[]
    self.dualUpPoolsRoles = nil;
    self.dualUpRoleOwnMap = {};
    self.optionsPoolRolesSkins = nil;--up角色所对应的所有皮肤列表
    ---@type optionalSkinChooseInfo[]
    self.optionSkins = nil--所有可以自选的皮肤
    ---@type optionalSkinChooseInfo[]
    self.optionSkinRoles = nil;--可自选皮肤的角色列表
    ---@type optionalSkinChooseInfo[]
    self.optionListSkins = nil;
    --鑷€夊崱姹犳槸鍚﹀畬鎴?
    self.optionalPoolFinish = false;
    self.dualUpPoolFinish = false;
    self.dualUpPoolGotRoles = {};
    self.welfare_shop_list = nil
    self.welfare_data = nil
end

--娓呯悊
function M:Release()
    _instance = nil
end

function M:SetPrePoolData()
    self.pre_pool_table = self.pool_table
end

--鍏敤鏂规硶
--%@modle_public_fun
function M:SetJumpToPack(val,meet_idx)
    if val ==nil then
        self.jump_to_pack =nil
    else
        self.jump_to_pack = {tab = val,meet_idx = meet_idx}
    end

end

function M:GetJumpToPack()
    return self.jump_to_pack
end

function M:SetIsNotPlayRoleVideo(flag)
    self.isNotPlayRoleVideo = flag
end

---@return optionalPoolUpInfo[]
function M:GetOptionUpList(poolId)
    return self.optionPoolsRoles;
end

---@return optionalPoolUpInfo[]
function M:GetDualUpList()
    return self.dualUpPoolsRoles
end

function M:CheckOptionUpListAllOwn(poolId)
    if self.optionPoolsRoles == nil then
        return false
    end
    for k, list in pairs(self.optionPoolsRoles) do
        for i, v in pairs(list) do
            if v.isOwn == false then
                return false;
            end
        end
    end
    return true
end

function M:CheckOptionSkinAllOwn(excludeSkin)
    if self.optionListSkins == nil then
        return false
    end
    for i, v in pairs(self.optionListSkins) do
        if v.isOwn == false and v.skinId ~= excludeSkin then
            return false;
        end
    end
    return true
end

function M:CheckDualSkinAllOwn()
    if self.dualListSkins == nil then
        return false
    end
    local canSelectSkinNum = 0
    local notOwnDatas = {}
    for i, v in pairs(self.dualListSkins or {}) do
        if v.isOwn == false then
            table.insert(notOwnDatas,v)
        end
        --未拥有且未在售卖中的皮肤才是真正有效可选的皮肤
        if not v.isOwn and not v.isSelling then
            canSelectSkinNum = canSelectSkinNum + 1
        end
    end
    if #notOwnDatas <= 0 then
        return true
    end
    local state = 0
    local onlyOneRoleId,onlyOneSkinId
    if canSelectSkinNum <= 1 then
        state = 1
        for i,v in pairs(notOwnDatas) do
            if not v.isSelling then
                onlyOneRoleId = v.roleId
                onlyOneSkinId = v.skinId
            end
        end
    end
    local isAllSell = true
    for i,v in pairs(notOwnDatas) do
        if not v.isSelling then
            isAllSell = false
        end
    end
    if isAllSell then
        state = 2
    end
    return false,state,onlyOneRoleId,onlyOneSkinId
end

--鐨偆鏄惁鍏ㄩ儴鎷ユ湁
function M:CheckOptionSkinCanChange(excludeSkin)
    if self.optionListSkins == nil then
        return false
    end
    for i, v in pairs(self.optionListSkins) do
        if v.isSelling == false and v.isOwn == false and v.skinId ~= excludeSkin then
            return false;
        end
    end
    return true
end

function M:CheckDualSkinCanChange(excludeSkins)
    if self.dualListSkins == nil then
        return false
    end
    local curSelectSkinMap = {}
    for i,skinId in pairs(excludeSkins or {}) do
        curSelectSkinMap[skinId] = true
    end
    for i, v in pairs(self.dualListSkins) do
        if v.isSelling == false and v.isOwn == false and not curSelectSkinMap[v.skinId] then
            return false
        end
    end
    return true
end

---@return optionalSkinChooseInfo[]
function M:GetOptionSkins()
    return self.optionSkins
end

---@return optionalSkinChooseInfo[]
function M:GetDualSkins()
    return self.dualSkins
end

function M:GetDualListSkins()
    return self.dualListSkins
end

function M:GetOptionListSkins()
    return self.optionListSkins
end

---@return optionalSkinChooseInfo[]
function M:GetOptionSkinRoles()
    return self.optionSkinRoles
end

---@return optionalSkinChooseInfo[]
function M:GetDualSkinRoles()
    return self.dualSkinRoles
end

function M:GetIsNotPlayRoleVideo()
    return self.isNotPlayRoleVideo
end

function M:SetIsReplay(pool_type,flag)
    self.replay_states[pool_type] = flag
end

function M:GetIsRelay(pool_type)

    return  self.replay_states[pool_type]
end

function M:CleanAllReplayState()
    
  self.replay_states = {}
end

function M:SetIsReplayEmo(flag)
    self.is_replay_emo = flag
end

function M:GetIsReplayEmo()
    return self.is_replay_emo
end

function M:SetIsYuzhu(flag)
    self.is_replay_yuzhu = flag
end

function M:GetIsYuzhu()
    return self.is_replay_yuzhu
end

function M:SetIsMo(flag)
    self.is_replay_mo = flag
end

function M:GetIsMo()
    return self.is_replay_mo
end

function M:SetIsReplayAsukaNew(flag)
    self.is_replay_asukaNew = flag
end

function M:GetIsReplayAsukaNew()
    return self.is_replay_asukaNew
end

function M:SetIsReplayBuPo(flag)
    self.is_replay_bupo = flag
end

function M:GetIsReplayBuPo()
    return self.is_replay_bupo
end

function M:SetIsYangCaiPool(flag)
    self.is_yangCaiPool = flag
end

function M:GetIsYangCaiPool()
    return self.is_yangCaiPool
end

function M:SetIsTachPool(flag)
    self.is_tachPool = flag
end

function M:GetIsTachPool()
    return self.is_tachPool
end

function M:GetIsPopDrawTipToDay()
    local time_str = csharp.PlayerPrefs.GetString(PrefsKey.draw_comfirm_tip_time,"0")
    local time = tonumber(time_str)
    if time == 0 then
        return true
    else
        local now = CommonHelper.GetCurrSrvTime()
        local now_time = os.date("%Y/%m/%d",now)
        local save_time = os.date("%Y/%m/%d", time)
        local hour_m_4 = tonumber(os.date("%H", now))
        if now_time ~= save_time and hour_m_4 >= 4 then
            return true
        else
            return false
        end
    end
end

function M:SetTodayDrawTipUnPop(flag,time)
    if flag == false then
        csharp.PlayerPrefs.SetString(PrefsKey.draw_comfirm_tip_time,"0")
    else
        local time_str = tostring(time)
        csharp.PlayerPrefs.SetString(PrefsKey.draw_comfirm_tip_time,time_str)
    end
end

function M:GetLocalEnterShopRed()
    if Configuration.shop_menu_configs == nil  then
        require "UIView.Shop.ShopNewView"
    end
    for _,v in pairs(Configuration.shop_menu_configs or {}) do
        if v.children then
            for _,child in pairs(v.children or {}) do
                if child.redpoint then
                    local val = CommonHelper.GetLocalNewTagShow(child.local_key,child.local_val)
                    if val then
                        return true
                    end
                end
            end
        else
            if v.redpoint then
                local val = CommonHelper.GetLocalNewTagShow(v.local_key,v.local_val)
                if val then
                    return true
                end
            end
        end
    end
    return false
end

function M:SetIsDailyNot(flag)
    self.is_daily_not = flag
end

function M:GetIsDailyNot()
    return self.is_daily_not
end

function M:HasRedByType(tabType)
    return self.hasRedLabels and TableUtil.hadValue(self.hasRedLabels, tabType)
end

function M:ClearRedByType(tabType)
    if self.hasRedLabels then
        TableUtil.removeValue(self.hasRedLabels, tabType)
    end
end

function M:SetIsWelfareRed(flag)
    self.isWelfareRed = flag
end

function M:GetIsWelfareRed()
    return self.isWelfareRed
end

function M:SetIsExitSkinTab(flag)
    self.is_exit_skin = flag
end

function M:GetIsExitSkinTab()
    return self.is_exit_skin
end

--鐨偆鍒嗙被
function M:SetSkinClassFly(skin_classfly)
    self.skin_classfly = skin_classfly
end

--鑾峰彇鐨偆鍒嗙被
function M:GetSkinClassFly()
    return self.skin_classfly
end

function M:CheckHasSuchSkinType(skin_type)
    for _,v in pairs(self.skin_classfly or {}) do
        if v == skin_type then
            return true
        end
    end
end

function M:CheckSkinTypeDiff(skins)
    local check_num = 0
    local aim_num = 0
    for k,v in pairs(skins or {}) do
        check_num = check_num + v
    end
    for k,v in pairs(self.skin_classfly or {}) do
        aim_num = aim_num + v
    end
    return aim_num ~= check_num
end

function M:GetUserDrawResult()
    return self.user_draw_data, self.user_draw_req_data
end

function M:GetFilterUserDrawResult()
    local list = {}
    if self:GetSkipThisRound() then
        for _, item in ipairs(self.user_draw_data) do
            if item.type ~= EnumDefine.DrawItemType.prop and not item.exist then
                table.insert(list, item)
            end
        end
    elseif self:GetSkipCardEffect() then
        for _, item in ipairs(self.user_draw_data) do
            if item.type ~= EnumDefine.DrawItemType.prop then
                table.insert(list, item)
            end
        end
    else
        list = self.user_draw_data
    end
    return list
end

function M:GetDrawInfo()
    return self.draw_info_data
end

--鑾峰彇鏈€鍚庝竴娆℃娊鐨勫崱姹?
function M:GetLastDrawPool()
    return self.last_draw_pool
end

function M:CleanLastDrawPool()
    self.last_draw_pool = nil
end

function M:GetSkipCardEffect()
    local skip_type =  csharp.PlayerPrefs.GetInt(PrefsKey.SKIP_CARD_EFFECT, 0)
    return skip_type == 1
end

function M:SetSkipCardEffectType(skip_type)
    csharp.PlayerPrefs.SetInt(PrefsKey.SKIP_CARD_EFFECT,skip_type)
end

function M:GetSkipThisRound()
    return self.skipThisRound
end

function M:SetSkipThisRound(val)
    self.skipThisRound = val
end

function M:SetNewPoolDrawed(newPoolDrawed)
    csharp.PlayerPrefs.SetInt(PrefsKey.newpool_flag_drawed, newPoolDrawed and 1 or 0)
end

function M:IsNewPoolSkinOpened()
    local redClicked =  csharp.PlayerPrefs.GetInt(PrefsKey.newpool_flag_skinopened, 0)
    return redClicked == 1
end

function M:SetNewPoolSkinOpended(value)
    csharp.PlayerPrefs.SetInt(PrefsKey.newpool_flag_skinopened,value)
end

function M:GetPrePooList()
    return self.pre_pool_table
end

function M:CheckNewAddPool()
    local pools = {};
    if self.pre_pool_table and self.pool_list then
        for k, v in pairs(self.pool_list) do
            if self.pre_pool_table[v.pool] == nil then
                table.insert(pools, v)
            end
        end
    end
    return pools
end

function M:GetPoolList(isCheckResExsit)
    local list = {}
    if isCheckResExsit and self.pre_pool_table and self.pre_pool_table ~= self.pool_table then
        for k,v in pairs(self.pool_list or {}) do
            if self.pre_pool_table[v.pool] ~= nil then
                table.insert(list, v)
            end
            --if v.leftTime and v.leftTime > 0 then
            --    if not v.recv_time then
            --        v.recv_time = Time.realtimeSinceStartup
            --    end
            --
            --    if v.leftTime - (Time.realtimeSinceStartup - v.recv_time) > 0 then
            --        table.insert(list,v)
            --    end
            --else
            --    table.insert(list,v)
            --end
        end
    else
        list = self.pool_list
    end
    return list
end

---@return  PoolInfo
function M:GetAimPool(aim_pool)

    local list = self:GetPoolList()
    for k,v in pairs(list or {}) do
        if v.pool == aim_pool then
            return v
        end
    end
    return nil
end

function M:UpdatePoolData(aim_pool,data)
    local list = self:GetPoolList()
    for k,v in pairs(list or {}) do
        if v.pool == aim_pool then
            list[k] = data;
            break;
        end
    end
end

--鏂版墜寮曞妯℃嫙鏁版嵁
function M:SetGuideDrawData()
    self.draw_info_data = {equipRate = 1500, exchangeCurrency = 275, oneDrawItemID = 10001, oneDrawNum = 200,propRate = 8000,roleSkinRate = 500,tenDrawItemID = 10001,tenDrawNum = 1800}
    self.user_draw_data = {{ItemID = 10002, type = EnumDefine.DrawItemType.role}}
    self.user_draw_req_data = {type = 1}
end

function M:IsNewPoolDrawed()
    local pool_list = self:GetPoolList()
    for k,v in pairs(pool_list or {}) do
        if v and v.pool == EnumDefine.CardPoolType.NewbePool then
            if v.leftTime and v.leftTime > 0 then
                self:SetNewPoolDrawed(true)
                return true
            else
                return false
            end
        end
    end
    return true
end

function M:IsNewPoolCanOpen()
    local pool_list = self:GetPoolList()
    for k,v in pairs(pool_list or {}) do
        if v and v.pool == EnumDefine.CardPoolType.NewbePool then
            return true
        end
    end
    return false
end

function M:IsNewPoolCheckRed()
    if not self:IsNewPoolCanOpen() then
        return true
    end
    ---@type PlayerModel
    local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    if playerModel:GetGuideState() == 0 then
        return true
    end
    if self:IsNewPoolSkinOpened() then
        return true
    end
    return false
end

--杩斿洖绗竴涓ソ鍖呭惈杩欎釜鐗╁搧鐨勫崱姹?
function M:GetDrawPoolTypeByItemId(item_id)
    local pool_list = self:GetPoolList()
    for k,data in pairs(pool_list or {}) do
        for k,v in pairs(data.drawProductList or {}) do
            if (v.type == 2 or v.type == 3)  and v.itemId == item_id  then
                return data.pool
            end
        end
    end
end

--杩斿洖绗竴涓寘鍚繖涓墿鍝佺殑up姹?
function M:GetDrawPoolTypeByItemIdPriorityUp(item_id)
    local pool_list = self:GetPoolList()
    for k,data in pairs(pool_list or {}) do
        for k,v in pairs(data.ups or {}) do
            if (v.type == 2 or v.type == 3) and v.itemId == item_id then
                return data.pool
            end
        end
    end
end

--鏌愪釜姹犳槸鍚﹀寘鍚煇涓墿鍝?
function M:CheckItemInDrawPool(pool_type,item_id)
    local pool_list = self:GetPoolList()
    for k,data in pairs(pool_list or {}) do
        if data.pool == pool_type then
            for k,v in pairs(data.drawProductList or {}) do
                if (v.type == 2 or v.type == 3) and v.itemId == item_id then
                    return data.pool
                end
            end
        end
    end
    return nil
end

function M:GetIsAchCanPop()
    return self.ach_can_pop
end

function M:SetAchCanPop(flag)
    self.ach_can_pop = flag
end

function M:JumpToHaveRolePool(roleID)
    --1.璇ヨ鑹叉槸鍚︽槸鏂版墜鍗℃睜鍐呯殑瑙掕壊锛屽鏋滄槸鍒ゆ柇鏂版墜鎶藉崱鏈轰細鏄惁杩樺瓨鍦紝涓嶅瓨鍦ㄨ繘琛岀浜岄儴
    if roleID == 10003 or roleID == 10004 or roleID == 10005 or roleID == 10006 then
        local isDrawed = self:IsNewPoolDrawed()
        if not isDrawed then
            UIHelper.ShowView(UIViewDef.Draw,nil,nil,EnumDefine.CardPoolType.NewbePool)
            return
        end
    end
    --GH鑱斿姩寮哄埗璺?
    if roleID == 10052 or roleID == 10053 or roleID == 10054 or roleID == 10055 or roleID == 10056 then
        UIHelper.ShowView(UIViewDef.Draw,nil,nil,EnumDefine.CardPoolType.GHFemalePool)
        return
    end
    --绌鸿潐鏈堟捣璧犻€?
    if roleID == 10058 then
        ---@type ActivityModel
        local activity = GameModules.ModelMgr:GetModel(EModelType.Activity)
        if activity:GetAimActivityByType(EnumDefine.ActivityType.NewbieRoleGiveAway) then
            UIHelper.ShowView(UIViewDef.NewbieRoleGiveAwayMain,true);
        else
            CommonHelper.ShowTips(i18NStr.ACTIVITY_ARD_END);
            ---@type PlayerModel
            local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
            playerModel:getRoleInfo(roleID);
        end
        return;
    end
    --2.鐩墠寮€鏀剧殑鍗℃睜绉嶆槸鍚﹀寘鍚瑙掕壊鐨剈p鍗℃睜锛屽鏋滄湁璺冲埌璇p鍗℃睜
    local pool_list = self:GetPoolList()
    for k,poolData in pairs(pool_list or {}) do
        for i,upData in pairs(poolData.ups) do
            if upData.type == 1 and upData.itemId == roleID then
                UIHelper.ShowView(UIViewDef.Draw,nil,nil,poolData.pool)
                return
            end
        end
    end
    --3.璺冲埌榛樿鐢?濂虫睜
    local role_cfg = Configuration.role_config[roleID]
    if role_cfg.gender == 1 then
        UIHelper.ShowView(UIViewDef.Draw,nil,nil,EnumDefine.CardPoolType.CommonGril)
    else
        UIHelper.ShowView(UIViewDef.Draw,nil,nil,EnumDefine.CardPoolType.CommonMale)
    end
end

function M:FindRoleInUpPool(roleID)
    local pool_list = self:GetPoolList()
    for k,poolData in pairs(pool_list or {}) do
        for i,upData in pairs(poolData.ups) do
            if upData.type == 1 and upData.itemId == roleID then
                return poolData.pool
            end
        end
    end
    return nil
end

function M:GetDualUpPoolListInfo()
    local data = {}
    if self.dualUpPoolsRoles then
        for k, list in pairs(self.dualUpPoolsRoles) do
            if data[k] == nil then
                data[k] = {total = 0, owned = 0}
            end
            for i, role in pairs(list) do
                data[k].total = data[k].total + 1
                if role.isOwn then
                    data[k].owned = data[k].owned + 1
                end
            end
        end
    end
    return data
end
function M:GetOptionPoolListInfo()
    local data = {};
    if self.optionPoolsRoles then
        for k, list in pairs(self.optionPoolsRoles) do
            if data[k] == nil then
                data[k] = {total = 0, owned=0};
            end
            for i, role in pairs(list) do
                data[k].total = data[k].total + 1;
                if role.isOwn then
                    data[k].owned = data[k].owned + 1;
                end
            end
        end
    end
    return data;
end

function M:CheckOptionRoleAllOwn(excludeRole)
    if self.optionPoolsRoles then
        for k, list in pairs(self.optionPoolsRoles) do
            for i, role in pairs(list) do
                if role.isOwn == false and role.itemId ~= excludeRole then
                    return false
                end
            end
        end
        return true
    end
    return false
end

function M:CheckDualRoleAllOwn(excludeRoles)
    local curUpRoleMap = {}
    for i,roleId in pairs(excludeRoles or {}) do
        curUpRoleMap[roleId] = true
    end
    if self.dualUpPoolsRoles then
        for k, list in pairs(self.dualUpPoolsRoles) do
            for i, role in pairs(list) do
                local roleId = role.itemId or role.roleId
                if role.isOwn == false and not curUpRoleMap[roleId] then
                    return false
                end
            end
        end
        return true
    end
    return false
end

function M:DrawGetFirstUp(data)
    self.curGhPoolDrawData = data
end

function M:GetWelfareShopList()
    return self.welfare_shop_list
end

function M:GetCurWelfareData()
    return self.welfare_data
end

--region-----------------------------------------REQ----------------------------

function M:storeRed()

    HttpUtil.MjGamePost("store/storeRed", {}, RSP.storeRed)
end

function M:getProductList(firstLabel, secondLabel,isCheckSkin)
    local data = {firstLabel = firstLabel, secondLabel = secondLabel,isCheckSkin = isCheckSkin}
    HttpUtil.MjGamePost("store/getProductList", data, RSP.getProductList, data)
end

function M:payCallback(productSKU, receiveToken, transactionID,optionalItemID,tid)
    local data = {productSKU = productSKU, receiveToken = receiveToken,optionalItemID = optionalItemID, transactionID, tid = tid}
    HttpUtil.MjGamePost("store/payCallback", data, RSP.payCallback, data)
end

function M:oneStoreCallback(productId, purchaseToken, optionalItemId)
    local data = {
        productId = productId,
        purchaseToken = purchaseToken,
        optionalItemID = optionalItemId,
    }
    HttpUtil.MjGamePost("store/oneStoreCallBack", data, RSP.oneStorePayCallback, data)
end

function M:dmmPayCallback(inAppPurchaseData, inAppDataSignature, productId, optionalItemId)
     local data = {
        inAppPurchaseData = inAppPurchaseData,
        inAppDataSignature = inAppDataSignature,
        productId = productId,
        optionalItemID = optionalItemId,
    }
    log("DMM dmmPayCallback REQ productId=%s optionalItemID=%s hasPurchaseData=%s hasSignature=%s",
        tostring(productId),
        tostring(optionalItemId),
        tostring(inAppPurchaseData ~= nil and inAppPurchaseData ~= ""),
        tostring(inAppDataSignature ~= nil and inAppDataSignature ~= ""))
    HttpUtil.MjGamePost("store/dmmPayCallback", data, RSP.dmmPayCallback, data)
end
function M:buyProduct(productID, num,couponId,isFromPack)
    local data = {productID = productID, num = num,couponId = couponId,isFromPack = isFromPack}
    HttpUtil.MjGamePost("store/buyProduct", data, RSP.buyProduct, data,false,true);
end

function M:buyPoolProduct(productId, pool,itemID)
    local data = {productId = productId, pool = pool,itemID = itemID}
    HttpUtil.MjGamePost("store/buyPoolProduct", data, RSP.buyPoolProduct, data)
end

function M:getProductInfo(productID)
    if productID == nil or productID == 0 then
        return
    end
    local data = {productID = productID}
    HttpUtil.MjGamePost("store/getProductInfo", data, RSP.getProductInfo, data)
end

function M:refreshSundry()
    HttpUtil.MjGamePost("store/refreshSundry", nil, RSP.refreshSundry)
end

function M:getWelfareInfo(rank,isFirst)
    local data = {rank = rank}
    local data2 = {rank = rank,isFirst = isFirst}
    HttpUtil.MjGamePost("store/getWelfareInfo", data, RSP.getWelfareInfo, data2)
end

function M:receiveWelfareAward(rank)
    local data = {rank = rank}
    HttpUtil.MjGamePost("store/receiveWelfareAward", data, RSP.receiveWelfareAward, data)
end

function M:getDraw()
    HttpUtil.MjGamePost("store/getDraw", nil, RSP.getDraw, nil)
end

--// 鑷€夊崱姹?寮€鍚?鏀惧純/棰嗗彇琛ュ伩
---@param type 0:寮€鍚?1:鏀惧純 2:琛ュ伩
function M:optionalPoolStart(poolId,type,parentPool,upRoleId)
    local data = {poolId = poolId,type = type,parentPool = parentPool,upRoleId = upRoleId}
    HttpUtil.MjGamePost("store/optionalPoolStart", data, RSP.optionalPoolStart,data)
end

---// 鑷€夊崱姹?鑾峰彇鍙互up鐨勫垪琛?
function M:optionalPoolGetUpList(poolId,parentPoolId)
    local data = {poolId = poolId,parentPoolId = parentPoolId}
    HttpUtil.MjGamePost("store/optionalPoolGetUpList", data, RSP.optionalPoolGetUpList)
end

---// 鑷€夊崱姹?鏇存崲up
function M:optionalPoolChooseUp(poolId,upRoleId)
    local data = {poolId = poolId,upRoleId = upRoleId}
    HttpUtil.MjGamePost("store/optionalPoolChooseUp", data, RSP.optionalPoolChooseUp,data)
end

---@param activityId number
---@param type number   0 寮€鍚?1 琛ュ伩
---@param skinId number
function M:dualUpPoolStart(poolId,type,parentPool,upRoleIds)
    local data = {poolId = poolId,type = type,parentPool = parentPool,upRoleIds = upRoleIds}
    HttpUtil.MjGamePost("store/dualUpPoolStart", data, RSP.dualUpPoolStart,data)
end

function M:dualUpPoolGetUpList(poolId,parentPoolId)
    local data = {poolId = poolId,parentPoolId = parentPoolId}
    HttpUtil.MjGamePost("store/dualUpPoolGetUpList", data, RSP.dualUpPoolGetUpList,data)
end

function M:dualUpPoolChooseUp(poolId,upRoleIds)
    local data = {poolId = poolId,upRoleIds = upRoleIds}
    HttpUtil.MjGamePost("store/dualUpPoolChooseUp", data, RSP.dualUpPoolChooseUp,data)
end

function M:optionalSkinStart(activityId,type,skinId)
    local data = {id=activityId,type=type,skinId = skinId}
    HttpUtil.MjGamePost("store/optionalSkinStart", data, RSP.optionalSkinStart,data)
end

function M:optionalSkinChoose(activityId,skinId)
    local data = {id=activityId,skinId = skinId}
    HttpUtil.MjGamePost("store/optionalSkinChoose", data, RSP.optionalSkinChoose,data)
end

function M:optionalSkinGetChooseList(activityId)
    local data = {id=activityId}
    HttpUtil.MjGamePost("store/optionalSkinGetChooseList", data, RSP.optionalSkinGetChooseList)
end

function M:buyOptionalSkin(itemId,productId)
    local data = {itemId=itemId}
    HttpUtil.MjGamePost("store/buyOptionalSkin", data, RSP.buyOptionalSkin,{itemId=itemId,productID=productId})
end

--双选皮肤
function M:dualSkinStart(activityId,type,skinIds)
    local data = {id=activityId,type=type,skinIds = skinIds}
    HttpUtil.MjGamePost("store/dualSkinStart", data, RSP.dualSkinStart,data)
end

function M:dualSkinGetChooseList(activityId)
    local data = {id=activityId}
    HttpUtil.MjGamePost("store/dualSkinGetChooseList", data, RSP.dualSkinGetChooseList)
end

function M:dualSkinChoose(activityId,skinIds)
    local data = {id=activityId,skinIds = skinIds}
    HttpUtil.MjGamePost("store/dualSkinChoose", data, RSP.dualSkinChoose,data)
end

function M:buyDualSkin(itemId,productId)
    local data = {itemId=itemId}
    HttpUtil.MjGamePost("store/buyDualSkin", data, RSP.buyDualSkin,{itemId=itemId,productID=productId})
end

function M:GetUserDraw()
    return self.isToDraw
end

function M:SetUserDraw(flag)
    self.isToDraw = flag
end

---@param poolData PoolInfo
function M:CheckOptionPoolResult(poolData,item)
    if poolData and poolData.pool == EnumDefine.CardPoolType.optionPool then
        if #poolData.ups > 0 then
            if poolData.ups[1].itemId == item.ItemID then
                self.optionalPoolFinish = true;
                return;
            end
        end
    end
end

function M:GetOptionPoolResult()
    return self.optionalPoolFinish
end

function M:ClearOptionPoolResultFinish()
    self.optionalPoolFinish = false
end


function M:IsDualUpRoleOwned(roleId)
    return self.dualUpRoleOwnMap ~= nil and self.dualUpRoleOwnMap[roleId] == true
end
---@param poolData PoolInfo
function M:CheckDualUpPoolResult(poolData, item)
    if poolData == nil or poolData.pool ~= EnumDefine.CardPoolType.FourFivethDoubleUP or poolData.ups == nil then
        return
    end

    local itemId = item and item.ItemID
    if itemId == nil then
        return
    end

    local isTarget = false
    for _, upData in ipairs(poolData.ups) do
        if upData.itemId == itemId then
            isTarget = true
            break
        end
    end
    if isTarget == false then
        return
    end

    -- 抽卡结果页会逐个结果回调，这里记录本轮命中的UP目标，最后判断两个目标是否都已获得。
    self.dualUpPoolGotRoles[itemId] = true
    for _, upData in ipairs(poolData.ups) do
        local roleId = upData.itemId
        if self.dualUpPoolGotRoles[roleId] ~= true and self:IsDualUpRoleOwned(roleId) == false then
            return
        end
    end
    self.dualUpPoolFinish = true
end

function M:SetDualUpPoolResult(flag)
    self.dualUpPoolFinish = flag
end

function M:GetDualUpPoolResult()
    return self.dualUpPoolFinish
end

function M:ClearDualUpPoolResultFinish()
    self.dualUpPoolFinish = false
    self.dualUpPoolGotRoles = {}
end
function M:userDraw(type,pool,isNewDraw)
    SoundManager.StopAudioByType(SoundType.RoleAuto)
    self:SetUserDraw(true)
    self.ach_can_pop = false
    self:SetSkipThisRound(false)
    local data = {type = type,pool = pool}
    HttpUtil.MjGamePost("store/userDraw", data, RSP.userDraw, data, false, true)
end

function M:newerPoolShop()
    self:SetUserDraw(true)
    local data = {pool = EnumDefine.CardPoolType.NewbePool}
    HttpUtil.MjGamePost("store/newerPoolShop", data, RSP.newerPoolShop, nil)
end

function M:drawPoolChooseUp(poolType,upRoleIds,isRefershDraw)
    local data = {poolId = poolType, upRoleIds = upRoleIds}
    local req_data = {isRefershDraw = isRefershDraw}
    HttpUtil.MjGamePost("store/drawPoolChooseUp", data, RSP.drawPoolChooseUp, req_data)
end

function M:welfareShopList()
    local data = nil
    HttpUtil.MjGamePost("store/welfareShopList", data, RSP.welfareShopList,data)
end

function M:welfareShopExchange(id,num)
    local data = {id = id, num = num}
    HttpUtil.MjGamePost("store/welfareShopExchange", data, RSP.welfareShopExchange,data)
end

--endregion--------------------------------------REQ----------------------------

--region-----------------------------------------RSP----------------------------
--杩囨护涓嶅瓨鍦ㄧ殑鐗╁搧
local function filter_product(productList)
    local item_config = Configuration.item_config
    local role_config = Configuration.role_config
    local role_skin_config = Configuration.role_skin_config
    local EnumDefine = EnumDefine
    if productList ~= nil then
        for idx = #productList, 1, -1 do
            local product = productList[idx]
            local storeSecond = product.storeSecond
            local secondLabel = product.secondLabel
            local is_role = storeSecond ~= nil and (storeSecond == EnumDefine.storeSecond.role)
            local is_skin = storeSecond ~= nil and (storeSecond == EnumDefine.storeSecond.skin)
            is_role = is_role or (secondLabel ~= nil and secondLabel == EnumDefine.storeSecond.role)
            is_skin = is_skin or (secondLabel ~= nil and secondLabel == EnumDefine.storeSecond.skin)
            if is_role or is_skin then
                if is_role then
                    if role_config[product.itemID] == nil then
                        table.remove(productList, idx)
                        logError("Shop not exist role %s, %s", product.itemID, AppInfo.GetFullVersion())
                    end
                elseif is_skin then
                    if role_skin_config[product.itemID] == nil then
                        table.remove(productList, idx)
                        logError("Shop not exist skin %s, %s", product.itemID, AppInfo.GetFullVersion())
                    elseif SkinReviewFilter.IsHidden(product.itemID) then
                        -- 送审期屏蔽。不是配置缺失, 不要走上面那条 logError。
                        table.remove(productList, idx)
                    end
                end
            else
                if item_config[product.itemID] == nil then
                    table.remove(productList, idx)
                    logError("Shop not exist item %s, %s", product.itemID, AppInfo.GetFullVersion())
                end
            end
            if product.productID == 689 and AppInfo.Channel == ChannelName.epic and AppInfo.Channel == ChannelName.qooapp then
                table.remove(productList, idx)
            end
        end
    end
end

function RSP.optionalPoolStart(data,req_data)
    _instance:UpdatePoolData(EnumDefine.CardPoolType.optionPool, data.data.poolInfo)
    Event.Brocast(NetEvt.optionalPoolStart, data.data, req_data)
end

function RSP.optionalPoolGetUpList(data,req_data)
    local self = _instance
    self.optionPoolsRoles = {}
    table.sort(data.data, function(a, b)
        if a.isOwn ~= b.isOwn then
            if a.isOwn then
                return false
            else
                return true
            end
        else
            return a.itemId < b.itemId
        end
    end )
    for i, v in pairs(data.data) do
        ---@type optionalPoolUpInfo
        local poolInfo = v;
        if self.optionPoolsRoles[poolInfo.parentPool] == nil then
            self.optionPoolsRoles[poolInfo.parentPool] = {};
        end
        table.insert(self.optionPoolsRoles[poolInfo.parentPool], poolInfo)
    end
    Event.Brocast(NetEvt.optionalPoolGetUpList, self.optionPoolsRoles, req_data)
end

function RSP.optionalPoolChooseUp(data,req_data)
    _instance:UpdatePoolData(EnumDefine.CardPoolType.optionPool,data.data);
    Event.Brocast(NetEvt.optionalPoolChooseUp, data.data, req_data)
end

function RSP.dualUpPoolStart(data,req_data)
    local poolId = req_data and req_data.poolId or EnumDefine.CardPoolType.FourFivethDoubleUP
    if data and data.data and data.data.poolInfo then
        data.data.poolInfo.parentPool = req_data and req_data.parentPool or data.data.poolInfo.parentPool
        _instance:UpdatePoolData(poolId, data.data.poolInfo)
    end
    Event.Brocast(NetEvt.dualUpPoolStart, data.data.poolInfo, req_data)
end

function RSP.dualUpPoolGetUpList(data,req_data)
    -- 后端返回的是平铺列表，这里按parentPool分组，供招募类型页和选角页复用。
    local self = _instance
    self.dualUpPoolsRoles = {}
    self.dualUpRoleOwnMap = {} --这个字段废弃
    local list = data and data.data or {}
    table.sort(list, function(a, b)
        if a.isOwn ~= b.isOwn then
            return a.isOwn ~= true
        end
        return (a.itemId or a.roleId or 0) < (b.itemId or b.roleId or 0)
    end)
    for i, v in pairs(list) do
        local parentPool = v.parentPool or v.parentPoolId or 0
        if self.dualUpPoolsRoles[parentPool] == nil then
            self.dualUpPoolsRoles[parentPool] = {}
        end
        table.insert(self.dualUpPoolsRoles[parentPool], v)
        local roleId = v.itemId or v.roleId
        if roleId ~= nil then
            self.dualUpRoleOwnMap[roleId] = v.isOwn == true
        end
    end
    Event.Brocast(NetEvt.dualUpPoolGetUpList, self.dualUpPoolsRoles, req_data)
end

function RSP.dualUpPoolChooseUp(data,req_data)
    local poolId = req_data and req_data.poolId or EnumDefine.CardPoolType.FourFivethDoubleUP
    if data and data.data then
        local oldPoolData = _instance:GetAimPool(poolId)
        -- chooseUp回包可能不带parentPool，保留旧值以保证后续更换仍锁定原招募类型。
        if data.data.parentPool == nil and oldPoolData then
            data.data.parentPool = oldPoolData.parentPool
            if data.data.parentPool == nil and oldPoolData.ups then
                for _, upData in ipairs(oldPoolData.ups) do
                    if upData.parentPool ~= nil then
                        data.data.parentPool = upData.parentPool
                        break
                    end
                end
            end
        end
        _instance:UpdatePoolData(poolId, data.data)
    end
    Event.Brocast(NetEvt.dualUpPoolChooseUp, data.data, req_data)
end

function RSP.optionalSkinStart(data,req_data)
    Event.Brocast(NetEvt.optionalSkinStart, data.data, req_data)
end

function RSP.optionalSkinChoose(data,req_data)
    Event.Brocast(NetEvt.optionalSkinChoose, self.optionSkins, req_data)
end

function RSP.optionalSkinGetChooseList(data,req_data)
    local self = _instance
    self.optionSkins = {}
    self.optionSkinRoles = {};
    self.optionListSkins = {};
    -- 送审期屏蔽: 先剔除源数据再分组, 分组表与 optionListSkins 一并生效。
    SkinReviewFilter.FilterList(data.data, "skinId")
    ---@type PlayerModel
    local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    for i, v in pairs(data.data) do
        ---@type optionalSkinChooseInfo
        local skinInfo = v;
        if self.optionSkins[skinInfo.roleId] == nil then
            self.optionSkins[skinInfo.roleId] = {};
            skinInfo.roleOwned = playerModel:CheckRoleIsOwn(skinInfo.roleId)
            table.insert(self.optionSkinRoles, skinInfo)
        end
        table.insert(self.optionSkins[skinInfo.roleId], skinInfo)
    end
    table.sort(self.optionSkinRoles, function(a, b)
        if a.roleOwned and b.roleOwned == false then
            return true
        end
        if a.roleOwned == false and b.roleOwned == true then
            return false
        end
        return #self.optionSkins[a.roleId] > #self.optionSkins[b.roleId]
    end )
    self.optionListSkins = data.data;
    table.sort(self.optionListSkins, function(a, b)
        if a.roleId == b.roleId then
            return a.skinId < b.skinId
        else
            return a.roleId < b.roleId
        end
    end )
    Event.Brocast(NetEvt.optionalSkinGetChooseList, data.data, req_data)
end

function RSP.buyOptionalSkin(data,req_data)
    Event.Brocast(NetEvt.buyOptionalSkin, data.data, req_data)
    Event.Brocast(NetEvt.RefreshArchivesSkin1, data.data, req_data)
end

--双选皮肤
function RSP.dualSkinStart(data,req_data)
    Event.Brocast(NetEvt.dualSkinStart, data.data, req_data)
end

function RSP.dualSkinChoose(data,req_data)
    Event.Brocast(NetEvt.dualSkinChoose, self.dualSkins, req_data)
end


function RSP.dualSkinGetChooseList(data,req_data)
    local self = _instance
    self.dualSkins = {}
    self.dualSkinRoles = {};
    self.dualListSkins = {};
    -- 送审期屏蔽: 先剔除源数据再分组, 分组表与 dualListSkins 一并生效。
    SkinReviewFilter.FilterList(data.data, "skinId")
    ---@type PlayerModel
    local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    for i, v in pairs(data.data) do
        ---@type optionalSkinChooseInfo
        local skinInfo = v;
        if self.dualSkins[skinInfo.roleId] == nil then
            self.dualSkins[skinInfo.roleId] = {};
            skinInfo.roleOwned = playerModel:CheckRoleIsOwn(skinInfo.roleId)
            table.insert(self.dualSkinRoles, skinInfo)
        end
        table.insert(self.dualSkins[skinInfo.roleId], skinInfo)
    end
    table.sort(self.dualSkinRoles, function(a, b)
        if a.roleOwned and b.roleOwned == false then
            return true
        end
        if a.roleOwned == false and b.roleOwned == true then
            return false
        end
        return #self.dualSkins[a.roleId] > #self.dualSkins[b.roleId]
    end )
    self.dualListSkins = data.data;
    table.sort(self.dualListSkins, function(a, b)
        if a.roleId == b.roleId then
            return a.skinId < b.skinId
        else
            return a.roleId < b.roleId
        end
    end )
    Event.Brocast(NetEvt.dualSkinGetChooseList, data.data, req_data)
end

function RSP.buyDualSkin(data,req_data)
    Event.Brocast(NetEvt.buyDualSkin, data.data, req_data)
    Event.Brocast(NetEvt.RefreshArchivesSkin1, data.data, req_data)
end
--双选卡池

function RSP.storeRed(data,req_data)
    if data.data  then
        _instance.is_daily_not = data.data.isDailyNot
        _instance.isWelfareRed = data.data.welfareRed
        _instance.hasRedLabels = data.data.label
    end
    Event.Brocast(NetEvt.storeRed, data.data, req_data)
end
function RSP.getProductList(data, req_data)
    filter_product(data.data.productList)
    Event.Brocast(NetEvt.getProductList, data.data, req_data)
end

function RSP.payCallback(data, req_data)
    GameModules.ModelMgr:GetModel(EModelType.Pay):OnPayCallback(data.data, req_data)
    
    Event.Brocast(NetEvt.payCallback, data.data, req_data)
    log("payCallback successful")
    --鍒锋柊涓嬭揣甯佹爮
    --GameModules.ModelMgr:GetModel(EModelType.Bagpack):ReqCurrency()
end

function RSP.oneStorePayCallback(data, req_data)
    Event.Brocast(NetEvt.payCallback, data.data, req_data)
    local oneStoreSdk = GameModules.ModelMgr:GetModel(EModelType.OneStoreSDK)
    oneStoreSdk:ConfirmConsumable(req_data.purchaseToken,req_data.productId)
    log("payCallback successful")
    --鍒锋柊涓嬭揣甯佹爮
    --GameModules.ModelMgr:GetModel(EModelType.Bagpack):ReqCurrency()
end

function RSP.dmmPayCallback(data, req_data)

    if data.code ~= ErrorCode.OK then
        logError("dmmPayCallback failed code=%s msg=%s", tostring(data.code), tostring(data.message))
        return
    end

    if req_data.productId ~= nil and req_data.productId ~= "" then
        local dmmModel = GameModules.ModelMgr:GetModel(EModelType.DMMGamesSDK)
        log("DMM dmmPayCallback confirm pending productId=%s", tostring(req_data.productId))
        dmmModel:ConfirmPendingPurchase(req_data.productId)
    end

    GameModules.ModelMgr:GetModel(EModelType.Pay):OnPayCallback(data.data or {}, req_data)
    Event.Brocast(NetEvt.payCallback, data.data or {}, req_data)

    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    if activityModel ~= nil then
        activityModel:specialBag()
    end

    local self = _instance
    if self ~= nil then
        self:getDraw()
    end

    Event.Brocast(NetEvt.dmmPayCallback, data.data, req_data)
end

function RSP.buyProduct(data, req_data)
    if data.data ~= nil and #data.data > 0 then
        --娣诲姞鍒拌儗鍖?        --UIHelper.ShowReward(data.data)
        --鐩存帴璐拱鎴愬姛鎻愮ず
        --CommonHelper.ShowTips(i18NStr.SHOP_BUY_PRODUCT_SUCCESS)
    end
    Event.Brocast(NetEvt.buyProduct, data.data, req_data)
    Event.Brocast(NetEvt.RefreshArchivesSkin1, data.data, req_data)
end

function RSP.buyPoolProduct(data, req_data)
    UIHelper.HideView(UIViewDef.ActivityBuySkin)
    ---@type ShopModel
    local self = _instance
    self:newerPoolShop()
    self:getDraw()
    CommonHelper.ShowReward({[1] = {category = EnumDefine.Category.Skin, itemID = req_data.itemID, num = 1}})
    Event.Brocast(NetEvt.RefreshArchivesSkin1, data.data, req_data)
end

function RSP.getProductInfo(data, req_data)
    Event.Brocast(NetEvt.getProductInfo, data.data, req_data)
end

function RSP.refreshSundry(data)
    filter_product(data.data.productList)
    Event.Brocast(NetEvt.refreshSundry, data.data)
end

function RSP.getWelfareInfo(data, req_data)
    Configuration.filter_item_list(data.data.awardItem)
    if req_data.rank == nil then
        _instance.welfare_data = data.data
    end
    Event.Brocast(NetEvt.getWelfareInfo, data.data, req_data)
end

function RSP.receiveWelfareAward(data, req_data)
    Event.Brocast(NetEvt.receiveWelfareAward, data.data, req_data)
end

function RSP.getDraw(data, req_data)

   ---@type ShopModel
    local self = _instance
    if self ~= nil then
        self.draw_info_data = data.data
        --鍏煎鍗℃睜
        local show_pool_list = {}
        local show_pool_table = {}
        local draw_pool_config = Configuration.draw_pool_config

        log("the data.data.poolList is %s",TableUtil.ToString(data.data.poolList))

        for k,v in pairs(data.data.poolList or {}) do
            --print("draw_pool_config ", draw_pool_config[v.pool],v.pool)
            if draw_pool_config[v.pool] then
                v.recv_time = Time.realtimeSinceStartup
                table.insert(show_pool_list,v)
                show_pool_table[v.pool] = v;
            end
        end
        if self.pre_pool_table == nil then
            self.pre_pool_table = self.pool_table;
        end
        self.pool_list = show_pool_list
        self.pool_table = show_pool_table
        data.data.poolList = show_pool_list

        local isHaveNewPool = false
        --鍏煎閬撳叿锛岃鑹?   --fixversion
        for k, v in pairs( self.pool_list or {}) do
            local drawProductList = v.drawProductList
            if drawProductList ~= nil then
                for i = #drawProductList, 1, -1 do
                    local product = drawProductList[i]
                    if product.type == 1 then
                        --role
                        if Configuration.role_config[product.itemId] == nil then
                            table.remove(drawProductList, i)
                            logWarn("fixversion getDraw drawProductList role %s", TableUtil.ToStr(product))
                        end
                    else
                        --item
                        if Configuration.item_config[product.itemId] == nil then
                            table.remove(drawProductList, i)
                            logWarn("fixversion getDraw drawProductList item %s", TableUtil.ToStr(product))
                        end
                    end
                end
            end
            if v.pool == EnumDefine.CardPoolType.NewbePool then
                isHaveNewPool = true
            end
        end
        if not isHaveNewPool then
            self:SetNewPoolSkinOpended(1)
        end
        Event.Brocast(NetEvt.drawRed)
    end
    Event.Brocast(NetEvt.getDraw, data.data, req_data)
end

function RSP.userDraw(data, req_data)
    ---@type ShopModel
    local self = _instance
    if self ~= nil then
        self.user_draw_data = data.data
        self.user_draw_req_data = req_data
        self.last_draw_pool = req_data.pool
    end
    self:SetIsNotPlayRoleVideo(true)
    ---鏂版墜鍗℃睜鎶藉崱瀹屾瘯鍚庨渶瑕佸埛鏂版柊鎵嬪崱姹犵孩鐐?
    if req_data.pool == EnumDefine.CardPoolType.NewbePool then
        self:SetNewPoolSkinOpended(0)
        Event.Brocast(NetEvt.drawRed)
        for k,v in pairs(data.data or {}) do
            --鎶藉埌鐨勬槸瑙掕壊
            if v.type==1 then
                local newerPoolDrawRoleId=v.ItemID
                self.newerPoolDrawRoleId=newerPoolDrawRoleId
                --logError("22222 newerPoolDrawRoleId:"..tostring(newerPoolDrawRoleId))
                local playerModel=GameModules.ModelMgr:GetModel(EModelType.Player);
                local state = csharp.PlayerPrefs.GetInt(tostring(playerModel:GetUserID()).."_"..PrefsKey.special_newPoolGift_first_show_panel,0)
                if state ==0 then
                    --娌℃湁鎵撳紑杩囩晫闈?灏辫璁剧疆绾㈢偣
                    csharp.PlayerPrefs.SetInt(tostring(playerModel:GetUserID()).."_"..PrefsKey.special_newPoolGift_first_show_red_point, 1)
                end
                Event.Brocast(InternalEvt.specialBagRedpoint);
                break
            end
        end
    end

    
    Event.Brocast(NetEvt.userDraw, data.data, req_data)
end

function RSP.newerPoolShop(data, req_data)
    Event.Brocast(NetEvt.newerPoolShop, data.shop, req_data)
end

function RSP.drawPoolChooseUp(data, req_data)
    ---@type ShopModel
    local self = _instance
    if req_data and req_data.isRefershDraw then
        self:getDraw()
    end
    Event.Brocast(NetEvt.drawPoolChooseUp, data.data, req_data)
end

function RSP.welfareShopList(data,req_data)

    _instance.welfare_shop_list = data.data
    Event.Brocast(NetEvt.welfareShopList, data.data, req_data)
end

function RSP.welfareShopExchange(data,req_data)
    Event.Brocast(NetEvt.welfareShopExchange, data.data, req_data)
end

--endregion--------------------------------------RSP----------------------------
return M



