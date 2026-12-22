--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/11/12 10:22:51
    Comment: 背包
]]
---@class BagpackModel
local M = class()
local json = require "cjson"
--网络消息
local RSP = {}

--此模块使用到的事件定义
NetEvt.userItemList = "userItemList"
NetEvt.equipItem = "equipItem"
NetEvt.userEquip = "userEquip"
NetEvt.batchItemEquip = "batchItemEquip"
NetEvt.recycleGift = "recycleGift"
NetEvt.userProfileFrame = "userProfileFrame"
NetEvt.openGiftBag = "openGiftBag"
NetEvt.unloadEquip = "unloadEquip"
NetEvt.openItem = "openItem"
NetEvt.updateGameSuit = "updateGameSuit"
InternalEvt.on_bagpack_view_close = "on_bagpack_view_close"
local _instance
--初始化
function M:Init()
    _instance = self
    self.all_items        = {}
    self.show_items       = {}
    self.not_show_items   = {}
    self.item_id_to_info  = {}
    self.lizhi_items      = nil
    self.cannot_get_goods = {}   --不可获取的道具（由服务器配置）
    self.all_show_items   = {}   --show_items可能会下发某一种类的数据，不纯粹
    self.check_item_list  = nil
    self.galleryList =  nil
end
--清理
function M:Release()
    _instance = nil
end

--公用方法
--%@modle_public_fun
--过滤游戏物品（从配置表中找出同一类型的所有物品）
function M:GetAllItemByType(aim_type)
    if aim_type == nil then
        return
    end
    if self.all_items[aim_type] then
        return self.all_items[aim_type]
    end

    --bag_show_type： 背包显示类型
    local res = {}
    for k,item in pairs(Configuration.item_config or {}) do
        if item and item.type == aim_type and item.bag_show_type == EnumDefine.BagShowType.None then
            --礼物不需要展示 锁定的这里过滤掉
            if aim_type == EnumDefine.ItemType.Gift then
                if item.is_lock == 0 then
                    table.insert(res,item)
                elseif EnumDefine.ItemQualitySample[item.frame] == 5 then --特殊礼物
                    table.insert(res,item)
                end
            else
                table.insert(res,item)
            end
        end
        if item.bag_show_type == EnumDefine.BagShowType.None and (item.id == 10003 or item.id == 10005) and aim_type == EnumDefine.ItemType.Awaken then
            table.insert(res,item)
        end
    end
    local res_copy = TableUtil.CloneTable(res)
    self.all_items[aim_type] = res_copy
    if CommonHelper.IsEquip(aim_type) then
        table.sort(self.all_items[aim_type],function(a,b)
            return a.id > b.id
        end)
    end
    return res_copy
end

--取得某个种类的物品（包括未拥有的）
function M:GetItemListByType(itemType)
    if self.all_item_type_map and self.all_item_type_map[itemType] then
        return self.all_item_type_map[itemType]
    end
    local aim_list = {}
    local aim_map = {}
    for _, item_info in ipairs(self.all_show_items or {}) do
        local item_cfg = Configuration.item_config[item_info.itemID]
        if item_cfg and item_cfg.bag_show_type ~= EnumDefine.BagShowType.Never and item_cfg.type == itemType then
            table.insert(aim_list, item_info)
            aim_map[item_info.itemID] = true
        end
    end

    local type_items_cfg = self:GetAllItemByType(itemType)
    for _, itemsCfg in pairs(type_items_cfg or {}) do
        if not aim_map[itemsCfg.id] and self:CanItemShow(itemsCfg.id) then
            local item_temp = self:CreateNotHaveItemTemp(itemsCfg)
            table.insert(aim_list, item_temp)
        end
    end
    return aim_list
end

function M:CreateNotHaveItemTemp(item_cfg)
    local item = {}
    item.recycleNum = item_cfg.recycle_num
    item.isExpired = false
    item.num = 0
    item.isEquip = false
    item.label = 0
    item.giftContent = {}
    item.itemType = item_cfg.type
    item.name = item_cfg.name
    item.itemID = item_cfg.id
    item.limitedEndTime = 0
    return item
end

function M:GetHaveItemByType(itemType)
    self.itemTypeMap = self.itemTypeMap or {}
    if self.itemTypeMap[itemType] == nil then
        local item_list_data = {}
        for _, item_info in ipairs(self.show_items or {}) do
            local item_cfg = Configuration.item_config[item_info.itemID]
            if item_cfg and item_cfg.bag_show_type ~= EnumDefine.BagShowType.Never and item_info.num > 0 and item_cfg.type == itemType then
                table.insert(item_list_data, item_info)
            end
        end
        self.itemTypeMap[itemType] = item_list_data
    end
    return self.itemTypeMap[itemType]
end

function M:ResetHaveItemByType()
    self.itemTypeMap = {}
    local curItemMap = TableUtil.DeepCopy(self.item_id_to_info or {})
    for _, item_info in pairs(curItemMap or {}) do
        local item_cfg = Configuration.item_config[item_info.itemID]
        if item_cfg then
            self.itemTypeMap[item_cfg.type] = self.itemTypeMap[item_cfg.type] or {}
            if item_cfg and item_cfg.bag_show_type ~= EnumDefine.BagShowType.Never and item_info.num > 0 then
                table.insert(self.itemTypeMap[item_cfg.type], item_info)
            end
        end
    end
end

function M:CheckIsLizhiBgm(audio_name)

    if self.lizhi_items == nil then
        self.lizhi_items = {}
        for k,item in pairs(Configuration.item_config or {}) do
            if item.type == EnumDefine.ItemType.LZBGM then
                local new_item = {
                    id = item.id,
                    res_name = item.res_name
                }
                table.insert(self.lizhi_items,new_item)
            end
        end
    end
    
    for k,v in pairs(self.lizhi_items or {}) do
        if v.res_name == audio_name then
            return true
        end
    end 
    return false
end

--[[
    一番券
]]
function M:GetTicketNum()
    return self:GetItemNum(EnumDefine.VirtualItemID.Ticket)
end

--[[
    coin 猫头鹰币
]]
function M:GetCoinNum()
    return self:GetItemNum(EnumDefine.VirtualItemID.Coin)
end

--[[
    官方赛积分
]]
function M:GetTournamentScore()
    return  self:GetItemNum(EnumDefine.VirtualItemID.TournamentScore)
end


function M:GetItemNumDir(item_id)
    local item_info = self.item_id_to_info[item_id]
    if item_info == nil then
        return nil
    end
    return item_info.num
end

function M:GetItemNum(item_id)
    local item_info = self.item_id_to_info[item_id]
    if item_info == nil then
        return 0
    end

    return item_info.num
end

function M:GetItem(item_id)
    local item_info = self.item_id_to_info[item_id]
    if item_info == nil then
        return nil
    end
    return item_info
end

function M:GetEquipHandID()
    local handItemId = self:GetEquipID(EnumDefine.ItemType.TableHand)
    local handItemCfg = Configuration.item_config[handItemId]
    if handItemCfg then
        return handItemCfg.hand_id
    end
end

--[[function M:GetCurMingpaiEffInfo(mingpai_eff_id)
    local itemID = mingpai_eff_id or self:GetEquipID(EnumDefine.ItemType.MingpaiEff)
    local mingpaiEffItemCfg = Configuration.item_config[itemID]
    if itemID and mingpaiEffItemCfg then
        local resoureNames = mingpaiEffItemCfg.res_name
        local effNames = string.split(resoureNames,"/")
        local effName1 = effNames[1]
        local effName2 = effNames[2]
        if effName1 and effName2 and effName2 ~= "" and effName1 ~= "" then
            return effName1,effName2
        else
            return nil,"e3d_mjtile_pon"
        end
    else
        return "MP_Chun_01","MP_Chun_02"
    end
end]]

function M:GetCurMingpaiEffInfo(mingpai_eff_id)
   --[[ if self.gmTestMingpaiEffName1 and self.gmTestMingpaiEffName2 then
        return self.gmTestMingpaiEffName1,self.gmTestMingpaiEffName2 or "e3d_mjtile_pon"
    end]]
    local itemID = mingpai_eff_id or self:GetEquipID(EnumDefine.ItemType.MingpaiEff)
    local mingpaiEffItemCfg = Configuration.item_config[itemID]
    if itemID and mingpaiEffItemCfg then
        local resoureNames = mingpaiEffItemCfg.res_name
        local effNames = string.split(resoureNames,"/")
        local effName1 = effNames[1]
        local effName2 = effNames[2]
        if effName1 and effName2 and effName2 ~= "" and effName1 ~= "" then
            local suffix = CommonHelper.GetQualitySuffix(mingpaiEffItemCfg)
            return effName1..suffix,effName2..suffix
        else
            return nil,"e3d_mjtile_pon"
        end
    else
        return "MP_Chun_01","MP_Chun_02"
    end
end


function M:GetCurMingpaiEffPlayTime(mingpai_eff_id)
    if mingpai_eff_id == 28009 then
        return 0.7
    else
        return 0.4
    end
end

function M:GetEquipID(item_type)
    if self.user_equip_data ~= nil then
        for _, equip_info in ipairs(self.user_equip_data) do
            if equip_info.ItemType == item_type then
                return equip_info.ItemID
            end
        end
    end
end

---@return DecoratData
function M:GetEquipInfo(item_type)
    if self.user_equip_data ~= nil then
        for _, equip_info in ipairs(self.user_equip_data) do
            if equip_info.ItemType == item_type then
                return equip_info
            end
        end
    end
end

---@return DecoratData[]
function M:GetEquipsInfo(item_types)
    if self.user_equip_data ~= nil then
        for _, equip_info in ipairs(self.user_equip_data) do
            if item_types[equip_info.ItemType] then
                item_types[equip_info.ItemType] = equip_info;
            end
        end
    end
end

--传一个头像框id,返回该头像框种类
function M:GetAvatarFrameType(itemID)
    if not self.frameRedMap then
        return
    end
    return self.frameRedMap[itemID]
end

--获取头像框列表
function M:GetAvatarFrameDatas()

    return self.avatar_frame_datas
end

--获取所有需要展示的物品
function M:GetShowItems()

    return  self.show_items
end

function M:UpdateCheckTable(data)
    if self.check_item_list == nil then
        self.check_item_list = {}
    end
    if self.resourceLoadModel == nil then
        ---@type ResourceLoadModel
        self.resourceLoadModel = GameModules.ModelMgr:GetModel(EModelType.ResourceLoadModel)
    end
    local loadTypes = {};
    for _, item_info in ipairs(data.currencyList) do
        if self.check_item_list[item_info.itemID] ~= nil then
            self.check_item_list[item_info.itemID].num = item_info.num
        else
            self.check_item_list[item_info.itemID] = item_info
        end
        if self.resourceLoadModel:NeedLoadByType(item_info.itemType) then
            table.insert(loadTypes, item_info)
        end
    end
    if #loadTypes > 0 then
        self.resourceLoadModel:OnAddItemLoad(loadTypes);
    end
end


--判断是否可以获得（根据服务器数据,鸡肋）
function M:CheckNotGetFromNetData(itemId)
    if itemId == nil then
        return true
    end
    local cannot_get = self.cannot_get_goods[itemId]
    return cannot_get
end

--[[
    Broadcast 服务器主动下发  一番券、猫头鹰币 和所有的物品更新
]]
function M:OnRefreshCurrency(data)
    if data.currencyList ~= nil then
        for _, item_info in ipairs(data.currencyList) do
            if self.item_id_to_info[item_info.itemID] ~= nil then
                self.item_id_to_info[item_info.itemID].num = item_info.num
            else
                self.item_id_to_info[item_info.itemID] = item_info
            end
            if self.rewardGetItemMap == nil then
                self.rewardGetItemMap = {}
            end

            self.rewardGetItemMap[item_info.itemID] = self.item_id_to_info[item_info.itemID]
        end
    end
end

function M:PlayHallBGM()
    GameHelper.PlayDefaultBGM()
    --[[local use_bgm_id = self:GetEquipID(EnumDefine.ItemType.HallBGM)
    local bgm_res = EnumDefine.SoundName.BGLobby
    if use_bgm_id then
        local item_config = Configuration.item_config[use_bgm_id]
        if item_config and item_config.res_name ~= "" then
            bgm_res = item_config.res_name
        end
    end

    if not SoundManager.IsPlayBgMusic(bgm_res) then
        SoundManager.PlayBgMusic(bgm_res)
    end]]
end


function M:TransServerType(type)
    if type == 0 then
        return 1
    elseif type == 1 then
        return 5
    elseif type == 2 then
        return 2
    elseif type == 3 then
        return 3
    elseif type == 4 then
        return 6
    elseif type == 5 then
        return 4
    end
end

function M:CanItemShow(itemId)
    return self.not_show_items[itemId] == nil
end

--region-----------------------------------------REQ----------------------------
local Currency_IDS2 = {
    EnumDefine.ItemID.GoldenTicket,
    EnumDefine.ItemID.DrawExchange,
    EnumDefine.VirtualItemID.Ticket,
    EnumDefine.VirtualItemID.Coin,
    EnumDefine.VirtualItemID.TournamentScore,
    EnumDefine.VirtualItemID.OutfitTokens,
    EnumDefine.ItemID.Stamp,
    EnumDefine.ItemID.RecycleGift,
    EnumDefine.ItemID.DrawCoupon,
    EnumDefine.ItemID.TianShenCoin,
}

function M:ReqCurrency()
    self:userItemList(EnumDefine.ItemType.Currency, Currency_IDS2)
end

function M:ReqAllItems()
    self:userItemList()
end


local Equip_ItemTypes = {
    [EnumDefine.ItemType.RiichiStick] = true,
    [EnumDefine.ItemType.CardBack] = true,
    [EnumDefine.ItemType.Tablecloth] = true,
    [EnumDefine.ItemType.SpecialEffect] = true,
    [EnumDefine.ItemType.LiZhiEffect] = true,
}

function M:ReqItemData(itemID)
    local item_cfg = Configuration.item_config[itemID]
    if item_cfg == nil then
        logError("ReqItemData item not exist itemID %s", itemID)
        return
    end
    local isUserEquip = false
    if Equip_ItemTypes[item_cfg.type] then
        isUserEquip = true
    end
    self:userItemList(item_cfg.type, {itemID}, isUserEquip)
end
--[[
    
]]
function M:userItemList(itemType, itemsID, isUserEquip)

    if isUserEquip == nil then
        isUserEquip = true
    end
    local data = {itemType = itemType, itemsID = itemsID, isUserEquip = isUserEquip}
    HttpUtil.MjGamePost("backpack/userItemList", data, RSP.userItemList, data)
end

function M:equipItem(itemID)
    local data = {itemID = itemID}
    HttpUtil.MjGamePost("backpack/equipItem", data, RSP.equipItem, data)
end

function M:batchItemEquip(itemType, itemIDs, isEquip,isAll)
    if not itemIDs or #itemIDs == 0 then
        return
    end
    local data = {itemType = itemType,itemIDs=itemIDs,isEquip=isEquip,itemID=itemIDs[1]}
    local req_data = {itemType = itemType,itemIDs=itemIDs,isEquip=isEquip,itemID=itemIDs[1],isAll=isAll}
    HttpUtil.MjGamePost("backpack/batchItemEquip", data, RSP.batchItemEquip, req_data)
end

function M:unloadEquip(itemID)
    local data = {itemID = itemID}
    HttpUtil.MjGamePost("backpack/unloadEquip", data, RSP.unloadEquip, data)
end

function M:userEquip()
    HttpUtil.MjGamePost("backpack/userEquip", nil, RSP.userEquip, nil)
end



function M:recycleGift(items, isAll)
    local data = {items = items, isAll = isAll}
    HttpUtil.MjGamePost("backpack/recycleGift", data, RSP.recycleGift, data)
end

--获取头像框信息
function M:userProfileFrame()
    HttpUtil.MjGamePost("backpack/userProfileFrame", nil, RSP.userProfileFrame, nil)
end

function M:openGiftBag(selectIDs, itemNum, giftBagID)
    local data = {selectIDs = selectIDs, itemNum = itemNum, giftBagID = giftBagID}
    HttpUtil.MjGamePost("backpack/openGiftBag", data, RSP.openGiftBag, data)
end

function M:openItem(itemID,num)
    local data = {itemID = itemID,num = num}
    HttpUtil.MjGamePost("backpack/openItem", data, RSP.openItem, data)
end

function M:updateGameSuit(category,titleId,profileFrameId,isSync)
    local data = {category = category,titleId = titleId,profileFrameId = profileFrameId,isSync = isSync}
    HttpUtil.MjGamePost("backpack/updateGameSuit", data, RSP.updateGameSuit, data)
end


function M:UpdateEquipItem(req_data)
    ---@type PlayerModel
    local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    playerModel:ClickNurturanceRed(EnumDefine.NurturanceRedStatus.HeadFarme,req_data.itemID)
    if self.user_equip_data ~= nil then
        local cfg_item = Configuration.item_config[req_data.itemID]
        local is_find = false
        for _, equip_info in ipairs(self.user_equip_data) do
            if equip_info.ItemType == cfg_item.type then
                if equip_info.ItemType == EnumDefine.ItemType.Gallery then
                    csharp.PlayerPrefs.SetInt(PrefsKey.GALLERY_BG_ITEM_ID,req_data.itemID)
                    for i, id in pairs(req_data.itemIDs) do
                        local isExist = false;
                        for j, v in pairs(equip_info.RandItemIDs) do
                            if v == id then
                                isExist = true;
                                break
                            end
                        end
                        if not isExist then
                            table.insert(equip_info.RandItemIDs,id);
                        end
                    end
                    if not req_data.isAll then
                        equip_info.ItemID = req_data.itemID
                    end
                    local saveStr = json.encode(equip_info.RandItemIDs);
                    csharp.PlayerPrefs.SetString(PrefsKey.gallery_selects_bg,saveStr)
                elseif  equip_info.ItemType == EnumDefine.ItemType.Emoji then

                    for i, id in pairs(req_data.itemIDs) do
                        local isExist = false;
                        for j, v in pairs(equip_info.RandItemIDs) do
                            if v == id then
                                isExist = true;
                                break
                            end
                        end
                        if not isExist then
                            table.insert(equip_info.RandItemIDs,id);
                        end
                    end

                    if not req_data.isAll then
                        equip_info.ItemID = req_data.itemID
                    end
                else
                    equip_info.ItemID = req_data.itemID
                end
                is_find = true
                break
            end
        end
        if not is_find then
            logWarn("equipItem not find %s", TableUtil.ToString(req_data))
            local equipInfo = {ItemID = req_data.itemID, ItemType = cfg_item.type}
            table.insert(self.user_equip_data, equipInfo)
        end
    end

end

--endregion--------------------------------------REQ----------------------------

--region-----------------------------------------RSP----------------------------
--[[
     struct ItemInfo {
        0 require int itemType;         // 物品类型  参考common模块ItemType定义
        1 require int itemID;           // 物品ID
        2 require string name;          // 物品名称
        3 require int num;              // 物品数量
    }
]]
function RSP.userItemList(data, req_data)
    ---@type BagpackModel
    local self = _instance
    if req_data.itemType == nil and req_data.itemsID == nil then
        --清理数据
        self.item_id_to_info = {}
    end
    local item_id_to_info = self.item_id_to_info
    --先清空一下，服务器数量为0 不会返回
    if req_data.itemsID ~= nil then
        for _, itemID in ipairs(req_data.itemsID) do
            local item_info = item_id_to_info[itemID]
            if item_info ~= nil then
                item_info.num = 0
            end
        end
    end

    Configuration.filter_item_list(data.data)
    for _, item_info in ipairs(data.data) do
        item_id_to_info[item_info.itemID] = item_info
    end
    local un_show_in_bag = {
        --[EnumDefine.ItemID.OutfitTokens] = true,
        --[EnumDefine.ItemID.GoldenTicket] = true,
    }
    local show_datas = {}
    --过滤掉头像框 ，ai
    for k,v in ipairs(data.data) do
        --黄金卷不进背包显示
        if v and v.itemType ~= EnumDefine.ItemType.PersonalHead and v.itemType ~= EnumDefine.ItemType.AvatarFrame and (not un_show_in_bag[v.itemID]) then
            table.insert(show_datas,v)
        end
    end
    
    self.show_items = show_datas
    if req_data.itemType == nil and req_data.itemsID == nil then
        self.all_show_items = show_datas
        --顺便清理下
        self.all_item_type_map = {}
    end
    self:ResetHaveItemByType()
    self.rewardGetItemMap = TableUtil.DeepCopy(self.item_id_to_info)

    ---用来
    self.cannot_get_goods = {}
    local otherData = data.otherData or {}
    for _,id in pairs(otherData.canNotGetItems or {}) do
        self.cannot_get_goods[id] = true
    end

    --fix bug
    if req_data.itemType == nil or req_data.itemType == EnumDefine.ItemType.Gallery then
        self.not_show_items = {}
        for _,id in pairs(otherData.backgroundNotShowItems or {}) do
            self.not_show_items[id] = true
        end
    end
    Event.Brocast(NetEvt.userItemList,show_datas, req_data)
end

function M:GetItemOwnTimes(itemID)
    --this is magic !!
    if self.check_item_list then
        --本次更新上来的,不算
        local check_item = self.check_item_list[itemID]
        if check_item and check_item.num > 0  then
            return false
        end
    end

    local item = self.rewardGetItemMap[itemID]
    if item then
        if item.limitedEndTime and item.limitedEndTime <= 0 then
            return true
        end
    end
    return false
end

function M:CleanCheckList()
    self.check_item_list = nil 
end


function M:ChangeEquipBaseDatas(items)
    if self.user_equip_data ~= nil then
        local itemTypeMap = {}
        for i,data in pairs(items) do
            itemTypeMap[data.ItemType] = data
        end
        for _, equip_info in ipairs(self.user_equip_data) do
            ---@type DecoratData
            local decoratData = itemTypeMap[equip_info.ItemType]
            if decoratData ~= nil and decoratData.Category ~= EnumDefine.Category.Skin then
                if not decoratData.IsRand then
                    equip_info.ItemID = decoratData.ItemID
                end
                equip_info.IsRand = decoratData.IsRand
                equip_info.RandItemIDs = decoratData.RandItemIDs
            end
        end
        Event.Brocast(NetEvt.userEquip, self.user_equip_data)
    end
end

function RSP.batchItemEquip(data,req_data)
    local self = _instance
    if not GameModules.CheckHttpCode(data, true) then
        return
    end
    if req_data.isEquip == false then

        if self.user_equip_data ~= nil then
            for _, equip_info in ipairs(self.user_equip_data) do
                if equip_info.ItemType == EnumDefine.ItemType.Gallery then
                    if equip_info.RandItemIDs and #equip_info.RandItemIDs > 1 then
                        for i, id in pairs(req_data.itemIDs) do
                            for j, v in pairs(equip_info.RandItemIDs) do
                                if v == id then
                                    table.remove(equip_info.RandItemIDs, j)
                                    break
                                end
                            end
                        end
                        equip_info.ItemID = equip_info.RandItemIDs[#equip_info.RandItemIDs];
                        csharp.PlayerPrefs.SetInt(PrefsKey.GALLERY_BG_ITEM_ID,equip_info.ItemID)
                        Event.Brocast(NetEvt.unloadEquip, data.data, req_data)
                        CommonHelper.CheckForceGalleryValid(equip_info.RandItemIDs);
                    end
                    local saveStr = json.encode(equip_info.RandItemIDs);
                    csharp.PlayerPrefs.SetString(PrefsKey.gallery_selects_bg,saveStr)
                end
                if equip_info.ItemType == EnumDefine.ItemType.Emoji then

                    if equip_info.RandItemIDs and #equip_info.RandItemIDs > 0 then
                        for i, id in pairs(req_data.itemIDs) do
                            for j, v in pairs(equip_info.RandItemIDs) do
                                if v == id then
                         
                                    table.remove(equip_info.RandItemIDs, j)
                                    break
                                end
                            end
                        end
                        equip_info.ItemID = equip_info.RandItemIDs[#equip_info.RandItemIDs];
                        Event.Brocast(NetEvt.unloadEquip, data.data, req_data)
                    end
                end
            end
        end
    else
        --点掉头像框红点
        self:UpdateEquipItem(req_data)
        Event.Brocast(NetEvt.batchItemEquip, data.data, req_data)
        Event.Brocast(NetEvt.equipItem, data.data, req_data)
    end

end

function RSP.equipItem(data,req_data)
    local self = _instance
    if not GameModules.CheckHttpCode(data, true) then
        return
    end
    --点掉头像框红点
    self:UpdateEquipItem(req_data)
    if req_data.itemID then
        local itemCfg = Configuration.item_config[req_data.itemID]
        if itemCfg and itemCfg.type == EnumDefine.ItemType.RankBGM then
            ---@type HallDiyDesignModel
            local hallDiyDesignModel = GameModules.ModelMgr:GetModel(EModelType.HallDiyDesignModel)
            hallDiyDesignModel:ChangeMatchRandomRankBgm(req_data.itemID)
        elseif itemCfg and itemCfg.type == EnumDefine.ItemType.TableButtonStyle then
            CommonHelper.GameFlowLog("bag_button_style_use",req_data.itemID)
        end
    end
    Event.Brocast(NetEvt.equipItem, data.data, req_data)
end

function RSP.unloadEquip(data,req_data)

    local self = _instance
    if self.user_equip_data ~= nil then
        local cfg_item = Configuration.item_config[req_data.itemID]
        local is_find = false
        local pos = 0
        for _, equip_info in ipairs(self.user_equip_data) do
            if equip_info.ItemType == cfg_item.type then
                equip_info.ItemID = req_data.itemID
                is_find = true
                pos = _
                break
            end
        end
        if  is_find then
            table.remove(self.user_equip_data,pos)
        end
    end    
    Event.Brocast(NetEvt.unloadEquip, data.data, req_data)
end

function RSP.userEquip(data, req_data)

    _instance.user_equip_data = data.data
    for _, equip_info in ipairs(data.data) do
        if equip_info.ItemType == EnumDefine.ItemType.Gallery then
            csharp.PlayerPrefs.SetInt(PrefsKey.GALLERY_BG_ITEM_ID,equip_info.ItemID)
            local saveStr = json.encode(equip_info.RandItemIDs);
            csharp.PlayerPrefs.SetString(PrefsKey.gallery_selects_bg,saveStr)
            CommonHelper.CheckForceGalleryValid(equip_info.RandItemIDs);
        end
    end
    Event.Brocast(NetEvt.userEquip, data.data, req_data)
end

function RSP.recycleGift(data, req_data)
    Event.Brocast(NetEvt.recycleGift, data.data, req_data)
end

function RSP.userProfileFrame(data,req_data)
    self = _instance
    self.frameRedMap = {}
    local item_config = Configuration.item_config
    for idx = #data.data, 1, -1 do
        local item_data = data.data[idx]
        local itemID = item_data.itemID
        local filterIdx = nil
        if item_config[itemID] == nil then
            filterIdx = idx
        end
        if filterIdx then
            table.remove(data.data, filterIdx)
        end
    end

    for i,v in pairs(data.data) do
        self.frameRedMap[v.itemID] = self:TransServerType(v.label)
    end
    Event.Brocast(InternalEvt.nurturanceRedUpdate)
    self.avatar_frame_datas = data.data
    Event.Brocast(NetEvt.userProfileFrame, data.data, req_data)
end

function RSP.openGiftBag(ret_data, req_data)
    -- ret_data.itemData 概率礼包开出的物品
    Event.Brocast(NetEvt.openGiftBag, ret_data.data, req_data,ret_data.itemData)
end

function RSP.openItem(ret_data, req_data)

    Event.Brocast(NetEvt.openItem, ret_data.items, req_data)
end

function RSP.updateGameSuit(ret_data, req_data)
    ---@type HallDiyDesignModel
    local hallDiyDesignModel = GameModules.ModelMgr:GetModel(EModelType.HallDiyDesignModel)
    hallDiyDesignModel:ChangePageGmaeData(req_data)
    Event.Brocast(NetEvt.updateGameSuit,req_data)
    if req_data.isSync then
        hallDiyDesignModel:userHomePage()
    end
end

--endregion--------------------------------------RSP----------------------------
return M
