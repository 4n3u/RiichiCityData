local item_config = Configuration.item_config
ItemHelper = {}
local EnumDefine = EnumDefine
local M = ItemHelper
local cache_vec3 = Vector3.New(0, 0, 0)

local function GetItemID(data)
    local itemID = data.itemID
    if itemID == nil then
        --某些接口命名不统一
        itemID = data.itemId
    end
    return itemID
end

local function GetItemNum(data)
    local num = data.num
    if num == nil then
        num = data.count
    end
    return num
end

local function AddAwardNum(a, b)
    local num = GetItemNum(b)
    if a.num ~= nil then
        a.num = a.num + num
    end
    if a.count ~= nil then
        a.count = a.count + num
    end
end

function M.UpdateItemData(elemsBinder, data, uiResLoaderCmptCache, use_skill_frame, skill_icon_scale)
    local isNotShowNum
    local category = data.category
    if elemsBinder.titleRoot ~= nil then
        elemsBinder.titleRoot.gameObject:SetActive(false)
    end
    if category == nil or category == EnumDefine.Category.Item then
        local itemID = data.itemID
        if itemID == nil then
            --某些接口命名不统一
            itemID = data.itemId
        end
        local cfg_item = item_config[itemID]
        if cfg_item == nil then
            logError("cfg_item not exist %s", itemID)
            return
        end
        local item_type = cfg_item.type
        if item_type == EnumDefine.ItemType.AvatarFrame then
            elemsBinder.icon.gameObject:SetActive(false)
            if elemsBinder.avatarFrame ~= nil then
                elemsBinder.avatarFrame:SetActive(true)
                local frame_id = itemID
                CommonHelper.SetAvatarFrame(frame_id, elemsBinder.avatarFrame.transform)
            end
        elseif item_type == EnumDefine.ItemType.PersonalHead then
            elemsBinder.icon.gameObject:SetActive(true)
            elemsBinder.icon.sprite = UIHelper.LoadCustomHead(itemID,nil,nil,nil,uiResLoaderCmptCache)
        else
            elemsBinder.icon.gameObject:SetActive(true)
            if elemsBinder.avatarFrame ~= nil then
                elemsBinder.avatarFrame:SetActive(false)
            end
            elemsBinder.icon.sprite = uiResLoaderCmptCache:LoadItem(cfg_item.icon)
        end
        if elemsBinder.lockRoot ~= nil then
            elemsBinder.lockRoot:SetActive(cfg_item.is_lock == 1)
        end
        --特效类 使用特殊背景和大小处理
        if item_type == EnumDefine.ItemType.Tablecloth or item_type == EnumDefine.ItemType.SpecialEffect or item_type == EnumDefine.ItemType.LiZhiEffect or item_type == EnumDefine.ItemType.SceneEffect or item_type == EnumDefine.ItemType.HallBg then
            if skill_icon_scale ~= nil then
                elemsBinder.icon.transform.localScale = cache_vec3:Set(skill_icon_scale, skill_icon_scale, skill_icon_scale)
            else
                elemsBinder.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
            end
            if elemsBinder.frame ~= nil then
                if use_skill_frame ~= nil then
                    elemsBinder.frame.sprite = uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.CommonWidget, use_skill_frame)
                else
                    elemsBinder.frame.sprite = uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.CommonWidget, cfg_item.frame)
                end
            end
        else
            elemsBinder.icon.transform.localScale = cache_vec3:Set(0.7, 0.7, 0.7)
            if elemsBinder.frame ~= nil then
                elemsBinder.frame.sprite = uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.CommonWidget, cfg_item.frame)
            end
        end
        
        if elemsBinder.nameTxt ~= nil then
            elemsBinder.nameTxt.text = cfg_item.name
        end
    elseif category == EnumDefine.Category.Skin then
        elemsBinder.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
        elemsBinder.icon.sprite = uiResLoaderCmptCache:LoadSprite(EResType.Icon_Skin, data.itemID)
        if elemsBinder.frame ~= nil then
            elemsBinder.frame.sprite = uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.CommonWidget, "common_frame_prop")
        end
    elseif category == EnumDefine.Category.Emotion then
        elemsBinder.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
        elemsBinder.icon.sprite = uiResLoaderCmptCache:LoadSprite(EResType.Icon_Emoji, data.itemID)
        if elemsBinder.frame ~= nil then
            elemsBinder.frame.sprite = uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.CommonWidget, "common_frame_prop")
        end
    elseif category == EnumDefine.Category.Title then
        --elemsBinder.icon.transform.localScale = cache_vec3:Set(0.55, 0.55, 0.55)
        local titleId = data.itemID or data.itemId
        --通用方法的称号借用头像框结点的，头像框和称号加载均有清除旧结点逻辑，防止item复用清理不及时，若有问题逐个修改
        local titleRoot = elemsBinder.titleRoot or elemsBinder.avatarFrame
        if titleRoot then
            elemsBinder.icon.gameObject:SetActive(false)
            titleRoot.gameObject:SetActive(true)
            CommonHelper.LoadTitle(titleRoot, titleId, uiResLoaderCmptCache)
        else
            --若是没有，那么走静态称号原逻辑
            elemsBinder.icon.transform.localScale = cache_vec3:Set(0.55, 0.55, 0.55)
            elemsBinder.icon.sprite = uiResLoaderCmptCache:LoadTitle(titleId)
        end
        if elemsBinder.frame ~= nil then
            elemsBinder.frame.sprite = uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.CommonWidget, "common_frame_light_new")
        end
        isNotShowNum = true
    end
    
    if elemsBinder.numTxt ~= nil then
        local num = data.num
        if num == nil then
            num = data.count
        end
        elemsBinder.numTxt.text = num
        if isNotShowNum then
            elemsBinder.numTxt.text = ""
        end
    end
    elemsBinder.icon:SetNativeSize()
end

function M.MergeAwardList(awards, add_awards, is_clone)
    if not awards or not add_awards then
        return
    end

    local tmp_awards = awards
    if is_clone then
        tmp_awards = TableUtil.CloneTable(awards)
    end
    for _, award in ipairs(add_awards) do
        local find_award
        for k, v in iparis(tmp_awards) do
            if v.category == award.category and GetItemID(v) == GetItemID(award) then
                find_award = v
                break
            end
        end
        if find_award ~= nil then
            AddAwardNum(find_award, award)
        else
            table.insert(tmp_awards, TableUtil.CloneTable(award))
        end
    end

    return tmp_awards
end

function M.MergeAward(awards, single_award, is_clone)
    if not awards or not single_award then
        return
    end

    local tmp_awards = awards
    if is_clone then
        tmp_awards = TableUtil.CloneTable(awards)
    end
    local find_award
    for k, v in ipairs(tmp_awards) do
        if v.category == single_award.category and GetItemID(v) == GetItemID(single_award) then
            find_award = v
            break
        end
    end
    if find_award ~= nil then
        AddAwardNum(find_award, single_award)
    else
        table.insert(tmp_awards, TableUtil.CloneTable(single_award))
    end
    
    return tmp_awards
end

--这里后面会改掉，没有实现就不跳。或者返回false，nil 就不跳
local not_can_jump = {
    [1] = true,
    [2] = true,
    [3] = true,
    [7] = true,
    [8] = true,
    [9] = true,
    [11] = true,
    [13] = true,
    [21] = true,
    [23] = true,
    [26] = true,
    [46] = true,
    [54] = true,
    [55] = true,
    [60] = true,
}

----跳转定义
-- 1            = [[月間團隊戰鬥獲得]],
-- 2            = [[限定大會獲得]],
-- 3            = [[比賽獲得]],
-- router_4     = [[商店裝飾品購買]],
-- router_5     = [[儲值福利]],
-- router_6     = [[抽卡獲得]],
-- 7            = [[官方大使認證]],
-- 8            = [[官方合作者＆實況主認證]],
-- 9            = [[官方工作人員認證]],
-- router_10    = [[一番街實況主]],
-- 11           = [[三人麻將測試限定]],
-- 12           = [[一番商店兌換]],
-- 13           = [[炎陽桌活動獲得]],
-- router_14    = [[商店內「雜貨」分區購買]],
-- router_15    = [[每日任務]],
-- router_16    = [[每日登入簽到]],
-- router_17    = [[一番街集章卡兌換]],
-- router_18    = [[商店禮包購買]],
-- router_19    = [[商店裝飾品購買]],
-- router_20    = [[印章兌換]],
-- 21           = [[Cab Fansub 活動]],
-- router_22    = [[积分商城]],
-- router_26    = [[大会战积分]],
-- router_27    = [[专属头像跳转]],
-- 14001        = [[泳裝活動獲得]],
-- 16001        = [[2022年盂蘭盆節活動獲得]],
-- router_17001 = [[Steam上線活動獲得]],
-- router_18001 = [[燃魂擂臺活動獲得]],
-- router_23001 = [[《南瓜大作戰》活動獲得]],

-- router_25002 = 圣诞活动
-- router_55001 = 樱花祭活动

function M.ItemGetWayJump(jump_way,itemId,param1)
    if M["router_"..jump_way] then
        M["router_"..jump_way](itemId,param1)
    else
        logError("JumpWay not exist router_%s", jump_way)
    end
end

function M.ItemUse(item_id)
    if M["item_use_"..item_id] then
        M["item_use_"..item_id]()
    else
        logWarn("ItemUse not exist item_use_%s", item_id)
    end
end

--判断是否需要显示获取按钮（有些不需要跳转的）
function M.CheckItemGetWay(get_ways,item_id)
    local has = false
    for k,get_way in pairs(get_ways or {}) do
        if not_can_jump[get_way] then
            has = false
        else
            has = true
        end
        ---判断是活动
        if get_way >= 1000 then
            --判断活动在不在
            local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
            local activity_data = activityModel:GetAimActivity(get_way)
            has = activity_data ~= nil
            if get_way == 230001 then
                local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
                local special_pack = activityModel:GetSpecialPackByType(EnumDefine.SpecialPackType.SeasidePractice)
                has = special_pack ~= nil
            end
            if get_way == 230002 then
                local activity_data = activityModel:GetAimActivity(230001)
                has = activity_data ~= nil
            end
            if get_way == 57001 then
                local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
                local special_pack = activityModel:GetSpecialPackByType(EnumDefine.SpecialPackType.CherryTime)
                has = special_pack ~= nil
            end
            if get_way == 447002 then
                local activity_data = activityModel:GetAimActivity(447001)
                has = activity_data ~= nil
            end
            if get_way == 514002 then--雀习手记S6 配的514002 映射 514001
                local activity_data = activityModel:GetAimActivity(514001)
                has = activity_data ~= nil
            end
            --[[if get_way == 57001 or get_way == 63001 then
                local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
                local special_pack = activityModel:GetSpecialPackByType(EnumDefine.SpecialPackType.MichiyukiAndShiotsukiIntegrate)
                has = special_pack ~= nil
            end]]
            --[[if get_way == 93001 or get_way == 94001 or get_way == 95001 then
                local specialType
                if get_way == 93001 then
                    specialType = EnumDefine.SpecialPackType.HeartJump
                elseif get_way == 94001 then
                    specialType = EnumDefine.SpecialPackType.HeartHot
                elseif get_way == 95001 then
                    specialType = EnumDefine.SpecialPackType.SprintFlowers
                end
                local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
                local special_pack = activityModel:GetSpecialPackByType(specialType)
                has = special_pack ~= nil
            end]]

            local urDrawActivityType = math.floor(get_way / 1000)
            if urDrawActivityType == EnumDefine.ActivityType.YdxClothDraw or urDrawActivityType == EnumDefine.ActivityType.ClothDraw
                or urDrawActivityType == EnumDefine.ActivityType.BuPoDraw or urDrawActivityType == EnumDefine.ActivityType.XczDraw
                    or urDrawActivityType == EnumDefine.ActivityType.ArxDraw or urDrawActivityType == EnumDefine.ActivityType.CxlUrDraw
                 then
                local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
                local activity_data =  activityModel:GetAimActivityByType(urDrawActivityType)
                has = activity_data ~= nil
            end
        end

        --某个卡池获取
        if get_way == 6 then
            local shopModel = GameModules.ModelMgr:GetModel(EModelType.Shop)
            local pool_type = shopModel:GetDrawPoolTypeByItemId(item_id)
            has = pool_type ~= nil
        end

        --专项引荐
        if get_way == 100 then
            local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
            local special_pack = activityModel:GetSpecialPackByType(EnumDefine.SpecialPackType.NewPoolGift)
            has = special_pack ~= nil
        end

        --强制跳休闲场
        if get_way == 18007 then
            has = true
        end

        if has then
           break
        end
    end
    return has
end

--写一个跳转的router

---商店裝飾品購買
function M.router_4()
    UIHelper.ShowView(UIViewDef.Shop,EnumDefine.storeFirst.fangCouponExchange)
end

--儲值福利
function M.router_5(item_id,ami_lv)
    if nil == ami_lv then
        --区分跳转到哪个等级
        local params_cfg = {
            [30201] = 3,
            [30202] = 4,
            [30203] = 5,
            [30204] = 6,
            [30205] = 7,
            [15006] = 7,
            [13005] = 6,
            [16015] = 8,
            [30207] = 8,
        }
        ami_lv = params_cfg[item_id]
    end
    UIHelper.ShowView(UIViewDef.MoneyBanking, EnumDefine.storeFirst.welfare,ami_lv)
end

--月卡福利
function M.router_24(item_id,param1)
    UIHelper.ShowView(UIViewDef.SpecialPack, true,EnumDefine.SpecialPackType.VipPay);
end

--抽卡獲得
function M.router_6(item_id)
    --如果在up池，优先跳转up池，
    local shopModel = GameModules.ModelMgr:GetModel(EModelType.Shop)
    local jump_pool = shopModel:GetDrawPoolTypeByItemIdPriorityUp(item_id)
    if jump_pool == nil then    
        jump_pool = shopModel:CheckItemInDrawPool(EnumDefine.CardPoolType.CommonGril,item_id)
        if not jump_pool then
            jump_pool = shopModel:CheckItemInDrawPool(EnumDefine.CardPoolType.CommonMale,item_id)
        end
        if not jump_pool then
            jump_pool = shopModel:GetDrawPoolTypeByItemId(item_id)
        end
    end
    UIHelper.ShowView(UIViewDef.Draw,nil,nil,jump_pool)
end

--一番街實況主
function M.router_10()
    UIHelper.ShowView(UIViewDef.Notice)
end

--商店內「雜貨」分區購買
function M.router_14()
    UIHelper.ShowView(UIViewDef.Shop,EnumDefine.storeFirst.owlCoinExchange)
end

--每日任務
function M.router_15()
    UIHelper.ShowView(UIViewDef.Task,1)
end

--每日登入簽到
function M.router_16()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetAimActivityByType(EnumDefine.ActivityType.Sing)
    UIHelper.ShowView(UIViewDef.Activity,activity_data)
end

--一番街集章卡兌換
function M.router_17()
    UIHelper.ShowView(UIViewDef.Shop,EnumDefine.storeFirst.draw)
end

--商店禮包購買
function M.router_18(itemId)
    if CommonHelper.CheckRoleChargingItemNoLimit(itemId) then
        UIHelper.ShowView(UIViewDef.Shop,EnumDefine.storeFirst.giftBag,nil,nil,nil,3)
    else
        UIHelper.ShowView(UIViewDef.Shop,EnumDefine.storeFirst.giftBag)
    end
end

--场景页签-点击特效跳转
function M.router_58()
    UIHelper.ShowView(UIViewDef.Shop,EnumDefine.storeFirst.clickEff)
end

--场景页签-鸣牌特效跳转
function M.router_59()
    UIHelper.ShowView(UIViewDef.Shop,EnumDefine.storeFirst.mingPaiEff)
end

-- 商店裝飾品購買
function M.router_19()
    UIHelper.ShowView(UIViewDef.Shop,EnumDefine.storeFirst.fangCouponExchange)
end

-- 印章兑换
function M.router_20()
    UIHelper.ShowView(UIViewDef.Shop,EnumDefine.storeFirst.stampExchange)
end

-- 积分商店
function M.router_22(itemId,param)
    UIHelper.ShowView(UIViewDef.Shop,EnumDefine.storeFirst.pointsShopExchange,param)
end

-- 杂货铺
function M.router_25()
    UIHelper.ShowView(UIViewDef.Shop,EnumDefine.storeFirst.sundryExchange)
end

function M.router_26()
    --如果是积分商店打开，需要先关闭(积分商店层级比较高)
    UIHelper.HideView(UIViewDef.TournamentShop)
    UIHelper.ShowView(UIViewDef.TournamentOffice)
end

--专属头像，跳转到对应的角色培养界面
function M.router_27(itemID,getwayParam)
    ---@type PlayerModel
    local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    local jumpRoleId = getwayParam
    if nil == jumpRoleId then
        local config = Configuration.item_config[itemID]
        jumpRoleId = config.getwayParam
    end
    local role_info = playerModel:GetRoleInfoById(jumpRoleId)
    --UIHelper.ShowView(UIViewDef.Role,role_info.roleID)
    UIHelper.ShowView(UIViewDef.RoleCharging, role_info.roleID,role_info.skinId,role_info.model,true)
end

--自选*特殊礼物盒（如果有这个礼盒，打开，没有，跳商城礼包）
function M.router_28(itemId)
    local bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    local item_data = bagpackModel:GetItem(EnumDefine.ItemID.GiftOptionalGift)
    if item_data and item_data.num > 0 then
        UIHelper.ShowView(UIViewDef.GiftSelect,item_data)
        return 
    end
    if CommonHelper.CheckRoleChargingItemNoLimit(itemId) then
        UIHelper.ShowView(UIViewDef.Shop,EnumDefine.storeFirst.giftBag,nil,nil,nil,3)
    else
        UIHelper.ShowView(UIViewDef.Shop,EnumDefine.storeFirst.giftBag)
    end
    --UIHelper.ShowView(UIViewDef.Shop,EnumDefine.storeFirst.giftBag)
end

-- 打开自选·觉醒之书礼盒
function M.router_29(itemId)
    local bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    local item_data =  bagpackModel:GetItem(EnumDefine.ItemID.AwkenOptionalGift)
    if item_data and item_data.num > 0 then
        UIHelper.ShowView(UIViewDef.GiftSelect,item_data)
        return 
    end
    UIHelper.ShowView(UIViewDef.Shop,EnumDefine.storeFirst.giftBag)
end

-- 打开自选·觉醒之书礼盒
function M.router_88(itemId)
    local bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    local item_data =  bagpackModel:GetItem(32004)
    if item_data and item_data.num > 0 then
        UIHelper.ShowView(UIViewDef.TitleGiftSelect,item_data)
        return
    end
end



function M:router_31()
    --UIHelper.ShowView(UIViewDef.AchievementMain)
    UIHelper.ShowView(UIViewDef.NewCaptainTask)
    UIHelper.HideView(UIViewDef.Bagpack)
end

-- 一番券商店
function M.router_32()
    UIHelper.ShowView(UIViewDef.MoneyBanking, EnumDefine.storeFirst.fangCouponRecharge)
end

-- 猫头鹰币购买
function M.router_33()
    UIHelper.ShowView(UIViewDef.MoneyBanking, EnumDefine.storeFirst.owlCoin)
end


-- 礼包购买
function M.router_34()
    UIHelper.ShowView(UIViewDef.Shop,EnumDefine.storeFirst.giftBag)
end

-- 杂货铺礼物碎片兑换获得
function M.router_35()
    UIHelper.ShowView(UIViewDef.Shop,EnumDefine.storeFirst.sundryExchange)
end

-- 服饰券购买可得
function M.router_36()
    UIHelper.ShowView(UIViewDef.MoneyBanking, EnumDefine.storeFirst.costumeCouponRecharge)
end

-- 购买月卡获得
function M.router_37()
    UIHelper.ShowView(UIViewDef.SpecialPack, true,EnumDefine.SpecialPackType.VipPay)
end

-- 大会战 - 大奖赛可得
function M.router_38()
    UIHelper.ShowView(UIViewDef.TournamentOffice)
end

--大会战 - 每日赛可得
function M.router_39()
    UIHelper.ShowView(UIViewDef.TournamentOffice,nil, EnumDefine.MatchType.None)
end

--一局战 - 一番券场可得
function M.router_40()
    UIHelper.ShowView(UIViewDef.ActivityOneRoundFight)
end

--一局战-猫头鹰币场可得
function M.router_41()
    UIHelper.ShowView(UIViewDef.ActivityOneRoundFight)
end

--段位战可得
function M.router_42()
    UIHelper.ShowView(UIViewDef.Matching, false, 4)
end

--完成每日目标&本周计划任务可得
function M.router_43()
    UIHelper.ShowView(UIViewDef.Task,1)
end

--回收礼物可得
function M.router_44()
    UIHelper.ShowView(UIViewDef.Bagpack,2)
end

--排行榜 - 一番周榜获得排名可得
function M.router_45()
    UIHelper.ShowView(UIViewDef.Matching, false, 4)
end

--清美牌背47
--环奈牌背48
--清美桌布47
--环奈桌布48
function M.router_47()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local data = activityModel:GetSpecialPackByType(EnumDefine.SpecialPackType.NewGiftQM)
    if data then
        UIHelper.ShowView(UIViewDef.SpecialPack, true,EnumDefine.SpecialPackType.NewGiftQM)
    end
end

function M.router_48()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local data = activityModel:GetSpecialPackByType(EnumDefine.SpecialPackType.NewGiftHN)
    if data then
        UIHelper.ShowView(UIViewDef.SpecialPack, true,EnumDefine.SpecialPackType.NewGiftHN)
    end
end

--商城-背景获取
function M.router_49()
    UIHelper.ShowView(UIViewDef.Shop,EnumDefine.storeFirst.lobbyBackGround)
end

--风林火山-跳转商店
function M.router_50()
    ---@type StarActivityModel
    local starActivityModel = GameModules.ModelMgr:GetModel(EModelType.StarActivityModel)
    local isEnd = starActivityModel:CheckIsActivityEnd(2,true,true)
    if isEnd then
        return
    end
    UIHelper.ShowView(UIViewDef.StarActivity)
    UIHelper.ShowView(UIViewDef.StarActivityShop)
end

--商城BGM获取
function M.router_51()
    UIHelper.ShowView(UIViewDef.Shop,EnumDefine.storeFirst.bgmExchange)
end

--养成材料礼包：跳转商城 - 特惠礼包 - 雀士养成TAB
function M.router_52()
    UIHelper.ShowView(UIViewDef.Shop,EnumDefine.storeFirst.giftBag, nil, nil, nil, 3)
end

--信誉系统
function M.router_53()
    UIHelper.ShowView(UIViewDef.CreditSystemMain)
end

function M:router_56(aim_type)
    --UIHelper.ShowView(UIViewDef.AchievementMain)
    UIHelper.ShowView(UIViewDef.AchievementContent,aim_type)
end

function M:router_57(aim_type)
    UIHelper.ShowView(UIViewDef.Shop,EnumDefine.storeFirst.mahjongStudyExchange)
end

-- 福利商城兑换
function M.router_61()
    UIHelper.ShowView(UIViewDef.MoneyBanking, EnumDefine.storeFirst.tianShenShop)
end


--专项引荐
function M.router_100(itemId)
    --春酒微醺
    local shopModel = GameModules.ModelMgr:GetModel(EModelType.Shop)
    if  itemId == 15058 or itemId == 14090 then
        shopModel:SetJumpToPack(3,1)
    elseif itemId == 15008 or itemId == 14088 then
        shopModel:SetJumpToPack(3,2)
    elseif itemId == 15010 or itemId == 14087 then
        shopModel:SetJumpToPack(3,3)
    elseif itemId == 15059 or itemId == 14089 then
        shopModel:SetJumpToPack(3,4)
    end
    UIHelper.ShowView(UIViewDef.SpecialPack,false,EnumDefine.SpecialPackType.NewPoolGift)
end

---Steam 活动
function M.router_17001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetAimActivity(17001)
    if activity_data then
        UIHelper.ShowView(UIViewDef.Activity,activity_data)
    end
end

---燃魂擂台
function M.router_18001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetAimActivity(18001)
    if activity_data then
        UIHelper.ShowView(UIViewDef.ActivityChallengeMain,activity_data)
    end
end

--万圣节活动
function M.router_23001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetAimActivity(23001)
    if activity_data then
        UIHelper.ShowView(UIViewDef.ActivityHalloweenMain,activity_data)
    end
end

--[[
    圣诞活动
]]
function M.router_25001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.Xmas)
    if activity_data then
        UIHelper.ShowView(UIViewDef.ActivityChristmasMain,activity_data)
    end
end

--[[
    元旦活动
]]
function M.router_19000()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.NewYear)
    if activity_data then
        UIHelper.ShowView(UIViewDef.ActivityNewYear,activity_data)
    end
end

--二周年活动-音律华章
function M.router_212001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.Anniversary2Melody)
    if activity_data then
        UIHelper.ShowView(UIViewDef.MelodyMain, activity_data)
    end
end

function M.router_30002()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.NewYear)
    if activity_data then
        UIHelper.ShowView(UIViewDef.ActivityNewYear,activity_data)
    end
end

--周年庆活动
function M.router_32001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.Anniversary)
    if activity_data then
        UIHelper.ShowView(UIViewDef.ActivityAnniversaryMain,activity_data)
    end
end

--周年庆活动
function M.router_33001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.AnniversarySign)
    if activity_data then
        UIHelper.ShowView(UIViewDef.AnniversarySign,activity_data)
    end
end

--白色情人节
function M.router_43001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.WhiteLover)
    if activity_data then
        UIHelper.ShowView(UIViewDef.ActivityWhiteLoverMain,activity_data)
    end
end

--跳转到情人节礼包 结缘之狐
function M.router_47001()
    UIHelper.ShowView(UIViewDef.SpecialPack,false,EnumDefine.SpecialPackType.LovelyFox)
end

--跳转到情人节礼包 纯白恋歌
function M.router_48001()
    UIHelper.ShowView(UIViewDef.SpecialPack,false,EnumDefine.SpecialPackType.LovelySong)
end

--邮箱绑定活动
function M.router_53001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.BindMail)
    if activity_data then
        UIHelper.ShowView(UIViewDef.Activity,activity_data)
    end
end

--樱花祭活动
function M.router_55001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.CherryFestival)
    if activity_data then
        UIHelper.ShowView(UIViewDef.Activity,activity_data)
    end
end

--礼包 CherryTime
function M.router_57001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local special_pack = activityModel:GetSpecialPackByType(EnumDefine.SpecialPackType.CherryTime)
    if special_pack then
        UIHelper.ShowView(UIViewDef.SpecialPack,false,EnumDefine.SpecialPackType.CherryTime)
    end
end

function M.router_230001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local special_pack = activityModel:GetSpecialPackByType(EnumDefine.SpecialPackType.SeasidePractice)
    if special_pack then
        UIHelper.ShowView(UIViewDef.SpecialPack,false,EnumDefine.SpecialPackType.SeasidePractice)
    end
end

--礼包 CherryNight
function M.router_58001()
    UIHelper.ShowView(UIViewDef.SpecialPack,false,EnumDefine.SpecialPackType.CherryNight)
end

function M.router_269001()
    UIHelper.ShowView(UIViewDef.SpecialPack,false,EnumDefine.SpecialPackType.SaiBoBgm)
end

function M.router_270001()
    UIHelper.ShowView(UIViewDef.SpecialPack,false,EnumDefine.SpecialPackType.SenLiuGeGift)
end

function M.router_271001()
    UIHelper.ShowView(UIViewDef.SpecialPack,false,EnumDefine.SpecialPackType.LengQuanGift)
end

function M.router_272001()
    UIHelper.ShowView(UIViewDef.SpecialPack,false,EnumDefine.SpecialPackType.YinWuGift)
end

--新夏活
function M.router_62001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.SummerLive2023)
    if activity_data then
        UIHelper.ShowView(UIViewDef.ActivitySummerLiveMain,activity_data)
    end
end

--逐浪 and 海边修行
function M.router_63001(itemId,arg1)

    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    if itemId == 14058 or itemId == 15037 then
        local special_pack =  activityModel:GetSpecialPackByType(EnumDefine.SpecialPackType.ChasingWaves)
        if special_pack then
            UIHelper.ShowView(UIViewDef.SpecialPack,false,EnumDefine.SpecialPackType.ChasingWaves)
        end
    else
        local special_pack = activityModel:GetSpecialPackByType(EnumDefine.SpecialPackType.MichiyukiAndShiotsukiIntegrate)
        if special_pack then
            UIHelper.ShowView(UIViewDef.SpecialPack,false,EnumDefine.SpecialPackType.MichiyukiAndShiotsukiIntegrate,1001402)
        end
    end
end

--特別直播
function M.router_143001(itemId,arg1)
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.SpecialLive)
    if activity_data then
        UIHelper.ShowView(UIViewDef.SpecialPack,false,EnumDefine.SpecialPackType.SpecialLive)
    end
end

--海边修行
function M.router_231001(itemId,arg1)
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.SummerFuke)
    if activity_data then
        UIHelper.ShowView(UIViewDef.SpecialPack,false,EnumDefine.SpecialPackType.SeasidePractice)
    end
end

--逐浪
function M.router_142001(itemId,arg1)
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.ChasingWavesAndSeasidePractice)
    if activity_data then
        UIHelper.ShowView(UIViewDef.SpecialPack,false,EnumDefine.SpecialPackType.ChasingWaves)
    end
end

--如月璃纱
function M.router_178001(itemId,arg1)
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.RuYueLishaSea)
    if activity_data then
        UIHelper.ShowView(UIViewDef.SpecialPack,false,EnumDefine.SpecialPackType.RuYueLishaSea)
    end
end

--艾尔茜
function M.router_179001(itemId,arg1)
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.ArxSea)
    if activity_data then
        UIHelper.ShowView(UIViewDef.SpecialPack,false,EnumDefine.SpecialPackType.ArxSea)
    end
end

--小仓奏
function M.router_180001(itemId,arg1)
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.XczSea)
    if activity_data then
        UIHelper.ShowView(UIViewDef.SpecialPack,false,EnumDefine.SpecialPackType.XczSea)
    end
end

--不破真昼
function M.router_181001(itemId,arg1)
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.BuPoSea)
    if activity_data then
        UIHelper.ShowView(UIViewDef.SpecialPack,false,EnumDefine.SpecialPackType.BuPoSea)
    end
end

--芽子礼包
function M.router_259001(itemId,arg1)
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local special_pack = activityModel:GetSpecialPackByType(EnumDefine.SpecialPackType.YaZiGift)
    if special_pack then
        UIHelper.ShowView(UIViewDef.SpecialPack,false,EnumDefine.SpecialPackType.YaZiGift)
    end
end

--芽子礼包
function M.router_260001(itemId,arg1)
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local special_pack = activityModel:GetSpecialPackByType(EnumDefine.SpecialPackType.SummerLakeBgm)
    if special_pack then
        UIHelper.ShowView(UIViewDef.SpecialPack,false,EnumDefine.SpecialPackType.SummerLakeBgm)
    end
end

--小仓奏
function M.router_93001(itemId,arg1)
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local special_pack = activityModel:GetSpecialPackByType(EnumDefine.SpecialPackType.HeartJump)
    if special_pack then
        UIHelper.ShowView(UIViewDef.SpecialPack,false,EnumDefine.SpecialPackType.HeartJump)
    end
    --[[local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data = activityModel:GetActivityData(EnumDefine.ActivityType.SpeedFastIntegrate)
    if activity_data then
        UIHelper.ShowView(UIViewDef.SpecialPack,false,EnumDefine.SpecialPackType.HeartJump,1002102)
    end]]
end

--九鬼礼包
function M.router_94001(itemId,arg1)
    -- local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    -- local special_pack = activityModel:GetSpecialPackByType(EnumDefine.SpecialPackType.SpeedFastIntegrate)
    -- if special_pack then
    --     UIHelper.ShowView(UIViewDef.SpecialPack,false,EnumDefine.SpecialPackType.SpeedFastIntegrate,1000403)
    -- end
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.HeartHot)
    if activity_data then
        UIHelper.ShowView(UIViewDef.SpecialPack,false,EnumDefine.SpecialPackType.HeartHot)
    end
end

--五十岚造型礼包
function M.router_95001(itemId,arg1)
    -- local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    -- local special_pack = activityModel:GetSpecialPackByType(EnumDefine.SpecialPackType.SpeedFastIntegrate)
    -- if special_pack then
    --     UIHelper.ShowView(UIViewDef.SpecialPack,false,EnumDefine.SpecialPackType.SpeedFastIntegrate,1000503)
    -- end

   local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.SprintFlowers)
    if activity_data then
        log("googogogogo1111333")
        UIHelper.ShowView(UIViewDef.SpecialPack,false,EnumDefine.SpecialPackType.SprintFlowers)
    end
end

function M.router_74001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.CruiseShip)
    if activity_data then
        UIHelper.ShowView(UIViewDef.ActivityCruiseShipMain,activity_data)
    end
end

--邀请活动
function M.router_110001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.InviteUser)
    if activity_data then
        UIHelper.ShowView(UIViewDef.Activity,activity_data)
    end
end

function M.router_76001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data = activityModel:GetActivityData(EnumDefine.ActivityType.DrinkAndBullet)
    if activity_data then
        UIHelper.ShowView(UIViewDef.SpecialPack,false,EnumDefine.SpecialPackType.DrinkAndBullet)
    end
end

function M.router_253001()
    local starActivityModel = GameModules.ModelMgr:GetModel(EModelType.StarActivityModel)
    local isEnd = starActivityModel:CheckIsActivityEnd(2,true,true)
    if isEnd then
        return
    end
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.StarActivity)
    if activity_data then
        UIHelper.ShowView(UIViewDef.StarActivity)
        UIHelper.ShowView(UIViewDef.StarActivityRule,1)
    end
end

function M.router_282001()
    ---@type ActivityModel
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local isEnd = activityModel:CheckIsActivityEnd(EnumDefine.ActivityType.DreamFox,2,true,true)
    if isEnd then
        return
    end
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.DreamFox)
    if activity_data then
        UIHelper.ShowView(UIViewDef.DreamFoxMain)
    end
end

function M.router_477001()
    local DRLinkageModel = GameModules.ModelMgr:GetModel(EModelType.DRLinkageModel)
    local isEnd = DRLinkageModel:CheckIsActivityEnd(2,true,true)
    if isEnd then
        return
    end
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.DRLinkage)
    if activity_data then
        UIHelper.ShowView(UIViewDef.DRLinkageMain)
    end
end

--莉可丽丝联动活动跳转
function M.router_86001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.LycorisRecoil)
    if activity_data and activityModel:CheckActIsStart(activity_data) then
        UIHelper.ShowView(UIViewDef.ActivityLycorisRecoilMain,activity_data)
    end
end

--放课后活动跳转
function M.router_221001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.AfterSchool)
    if activity_data and activityModel:CheckActIsStart(activity_data) then
        UIHelper.ShowView(UIViewDef.ActivityAfterSchoolMain,activity_data,3)
    end
end

--四周年活动跳转
function M.router_401001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.Anniversary4)
    if activity_data and activityModel:CheckActIsStart(activity_data) then
        UIHelper.ShowView(UIViewDef.Anniversary4Main,activity_data)
    end
end

function M.router_208001()
    UIHelper.ShowView(UIViewDef.ShiningLadderMain,UIViewDef.ShiningLadderFansLevelReward);
end

--千束礼包
function M.router_98001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data = activityModel:GetActivityData(EnumDefine.ActivityType.LycoriQianShu)
    if activity_data then
        UIHelper.ShowView(UIViewDef.SpecialPack,false,EnumDefine.SpecialPackType.LycoriQianShu)
    end
end

--泷奈礼包
function M.router_99001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data = activityModel:GetActivityData(EnumDefine.ActivityType.LycoriLongNai)
    if activity_data then
        UIHelper.ShowView(UIViewDef.SpecialPack,false,EnumDefine.SpecialPackType.LycoriLongNai)
    end
end

--瑞希礼包
function M.router_100001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data = activityModel:GetActivityData(EnumDefine.ActivityType.LycoriRuiXi)
    if activity_data then
        UIHelper.ShowView(UIViewDef.SpecialPack,false,EnumDefine.SpecialPackType.LycoriRuiXi)
    end
end

--胡桃
function M.router_101001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data = activityModel:GetActivityData(EnumDefine.ActivityType.LycoriHuTao)
    if activity_data then
        UIHelper.ShowView(UIViewDef.SpecialPack,false,EnumDefine.SpecialPackType.LycoriHuTao)
    end
end

--BGM大厅
function M.router_105001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local pack_data = activityModel:GetSpecialPackByType(EnumDefine.SpecialPackType.ThoughtsBgm)
    if pack_data then
        UIHelper.ShowView(UIViewDef.SpecialPack,false,EnumDefine.SpecialPackType.ThoughtsBgm)
    end
end

function M.router_109001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.Halloween2023)
    if activity_data then
        UIHelper.ShowView(UIViewDef.ActivityHalloweenMain,activity_data)
    end
end

--不破真昼专属造型礼包
function M.router_201()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local pack_data = activityModel:GetSpecialPackByType(EnumDefine.SpecialPackType.DreamLand)
    if pack_data then
        UIHelper.ShowView(UIViewDef.SpecialPack,false,EnumDefine.SpecialPackType.DreamLand)
    end
end

--小仓奏专属造型礼包
function M.router_202001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local pack_data = activityModel:GetSpecialPackByType(EnumDefine.SpecialPackType.Purity)
    if pack_data then
        UIHelper.ShowView(UIViewDef.SpecialPack,false,EnumDefine.SpecialPackType.Purity)
    end
end

-- 三宅环奈专属造型礼包
function M.router_203001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local pack_data = activityModel:GetSpecialPackByType(EnumDefine.SpecialPackType.Charm)
    if pack_data then
        UIHelper.ShowView(UIViewDef.SpecialPack,false,EnumDefine.SpecialPackType.Charm)
    end
end

--2023圣诞节活动
function M.router_112001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local act_data = activityModel:GetAimActivityByType(EnumDefine.ActivityType.MagicRealm)
    if act_data then
        UIHelper.ShowView(UIViewDef.ActivityMagicRealmMain,act_data)
    end
end

--雪魔女的怜爱
function M.router_118001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local pack_data = activityModel:GetSpecialPackByType(EnumDefine.SpecialPackType.MagicGril)
    if pack_data then
        UIHelper.ShowView(UIViewDef.SpecialPack,false,EnumDefine.SpecialPackType.MagicGril)
    end
end

function M.router_119001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local pack_data = activityModel:GetSpecialPackByType(EnumDefine.SpecialPackType.WinSoldier)
    if pack_data then
        UIHelper.ShowView(UIViewDef.SpecialPack,false,EnumDefine.SpecialPackType.WinSoldier)
    end
end

--圣夜礼包
function M.router_120001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local pack_data = activityModel:GetSpecialPackByType(EnumDefine.SpecialPackType.ChristmasEve)
    if pack_data then
        UIHelper.ShowView(UIViewDef.SpecialPack,false,EnumDefine.SpecialPackType.ChristmasEve)
    end
end

--澄澈之境
function M.router_209001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local pack_data = activityModel:GetSpecialPackByType(EnumDefine.SpecialPackType.CrystalClear)
    if pack_data then
        UIHelper.ShowView(UIViewDef.SpecialPack,false,EnumDefine.SpecialPackType.CrystalClear)
    end
end

--花火映流年
function M.router_210001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local pack_data = activityModel:GetSpecialPackByType(EnumDefine.SpecialPackType.Bliss)
    if pack_data then
        UIHelper.ShowView(UIViewDef.SpecialPack,false,EnumDefine.SpecialPackType.Bliss)
    end
end

function M.router_235001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data = activityModel:GetActivityData(EnumDefine.ActivityType.KoKuraWed)
    if activity_data then
        UIHelper.ShowView(UIViewDef.SpecialPack,false,EnumDefine.SpecialPackType.KoKuraWed)
    end
end

function M.router_237001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data = activityModel:GetActivityData(EnumDefine.ActivityType.SpaToho)
    if activity_data then
        UIHelper.ShowView(UIViewDef.SpecialPack,false,EnumDefine.SpecialPackType.SpaToho)
    end
end

function M.router_472001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data = activityModel:GetActivityData(EnumDefine.ActivityType.FarewelGarden)
    if activity_data then
        UIHelper.ShowView(UIViewDef.FarewelGardenMain)
    end
end


function M.router_236001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data = activityModel:GetActivityData(EnumDefine.ActivityType.YangCaiGift)
    if activity_data then
        UIHelper.ShowView(UIViewDef.SpecialPack,false,EnumDefine.SpecialPackType.YangCai)
    end
end

---一色清美造型配套礼包
function M.router_152001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local pack_data = activityModel:GetSpecialPackByType(EnumDefine.SpecialPackType.WeddingDress)
    if pack_data then
        UIHelper.ShowView(UIViewDef.SpecialPack,false,EnumDefine.SpecialPackType.WeddingDress)
    end
end

--雪魔女的怜爱
function M.router_118001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local pack_data = activityModel:GetSpecialPackByType(EnumDefine.SpecialPackType.MagicGril)
    if pack_data then
        UIHelper.ShowView(UIViewDef.SpecialPack,false,EnumDefine.SpecialPackType.MagicGril)
    end
end

--风间礼包
function M.router_440001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local pack_data = activityModel:GetSpecialPackByType(EnumDefine.SpecialPackType.FengJian)
    if pack_data then
        UIHelper.ShowView(UIViewDef.SpecialPack,false,EnumDefine.SpecialPackType.FengJian)
    end
end

--两人教师礼包
function M.router_450001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local pack_data = activityModel:GetSpecialPackByType(EnumDefine.SpecialPackType.WuYueNew)
    if pack_data then
        UIHelper.ShowView(UIViewDef.SpecialPack,false,EnumDefine.SpecialPackType.WuYueNew)
    end
end

function M.router_215001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local pack_data = activityModel:GetSpecialPackByType(EnumDefine.SpecialPackType.OldTimes)
    if pack_data then
        UIHelper.ShowView(UIViewDef.SpecialPack,false,EnumDefine.SpecialPackType.OldTimes)
    end
end

function M.router_216001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local pack_data = activityModel:GetSpecialPackByType(EnumDefine.SpecialPackType.YearRoundBuPo)
    if pack_data then
        UIHelper.ShowView(UIViewDef.SpecialPack,false,EnumDefine.SpecialPackType.YearRoundBuPo)
    end
end

function M.router_217001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local pack_data = activityModel:GetSpecialPackByType(EnumDefine.SpecialPackType.YearRoundAlice)
    if pack_data then
        UIHelper.ShowView(UIViewDef.SpecialPack,false,EnumDefine.SpecialPackType.YearRoundAlice)
    end
end

function M.router_218001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local pack_data = activityModel:GetSpecialPackByType(EnumDefine.SpecialPackType.YearRoundXiaoCangZou)
    if pack_data then
        UIHelper.ShowView(UIViewDef.SpecialPack,false,EnumDefine.SpecialPackType.YearRoundXiaoCangZou)
    end
end

--MO联动活动路由
function M.router_213001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local act_data = activityModel:GetAimActivityByType(EnumDefine.ActivityType.RainMem)
    if act_data then
        if activityModel:CheckActIsStart(act_data) then
            UIHelper.ShowView(UIViewDef.MemoryRainMain,act_data)
        end
    end
end

function M.router_117001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local pack_data = activityModel:GetSpecialPackByType(EnumDefine.SpecialPackType.MoPackBaiHe)
    if pack_data then
        UIHelper.ShowView(UIViewDef.SpecialPack,false,EnumDefine.SpecialPackType.MoPackBaiHe)
    end
end

function M.router_132001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local pack_data = activityModel:GetSpecialPackByType(EnumDefine.SpecialPackType.MoPackLinQi)
    if pack_data then
        UIHelper.ShowView(UIViewDef.SpecialPack,false,EnumDefine.SpecialPackType.MoPackLinQi)
    end
end

function M.router_133001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local pack_data = activityModel:GetSpecialPackByType(EnumDefine.SpecialPackType.MoPackKeLuoAi)
    if pack_data then
        UIHelper.ShowView(UIViewDef.SpecialPack,false,EnumDefine.SpecialPackType.MoPackKeLuoAi)
    end
end

function M.router_134001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local pack_data = activityModel:GetSpecialPackByType(EnumDefine.SpecialPackType.MoPackNuoAiEr)
    if pack_data then
        UIHelper.ShowView(UIViewDef.SpecialPack,false,EnumDefine.SpecialPackType.MoPackNuoAiEr)
    end
end

--梅花
function M.router_222001(itemId,arg1)
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.WarmthSpring)
    if activity_data then
        UIHelper.ShowView(UIViewDef.SpecialPack,false,EnumDefine.SpecialPackType.WarmthSpring)
    end
end

function M.router_225001(itemId,arg1)
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.MengMuGift)
    if activity_data then
        UIHelper.ShowView(UIViewDef.SpecialPack,false,EnumDefine.SpecialPackType.RainStorehouse)
    end
end

function M.router_226001(itemId,arg1)
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.FengjianGift)
    if activity_data then
        UIHelper.ShowView(UIViewDef.SpecialPack,false,EnumDefine.SpecialPackType.FengJian)
    end
end

function M.router_227001(itemId,arg1)
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.WuYueGift)
    if activity_data then
        UIHelper.ShowView(UIViewDef.SpecialPack,false,EnumDefine.SpecialPackType.WuYueNew)
    end
end

function M.router_228001(itemId,arg1)
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.SpringBgmGift)
    if activity_data then
        UIHelper.ShowView(UIViewDef.SpecialPack,false,EnumDefine.SpecialPackType.HappySpring)
    end
end

function M.router_294001(itemId,arg1)
    ---@type PassRewardModel
    local PassRewardModel = GameModules.ModelMgr:GetModel(EModelType.PassRewardModel)
    if PassRewardModel:CheckSelfActivityEnd() then
        return
    end
    UIHelper.ShowView(UIViewDef.PassRewardMain,nil,false)
end

function M.router_447001(itemId,arg1)
    ---@type PassRewardModel
    local PassRewardModel = GameModules.ModelMgr:GetModel(EModelType.PassRewardModel)
    if PassRewardModel:CheckSelfActivityEnd() then
        return
    end
    UIHelper.ShowView(UIViewDef.PassRewardMain,nil,false)
end

function M.router_447002(itemId,arg1)
    ---@type PassRewardModel
    local PassRewardModel = GameModules.ModelMgr:GetModel(EModelType.PassRewardModel)
    if PassRewardModel:CheckSelfActivityEnd() then
        return
    end
    UIHelper.ShowView(UIViewDef.PassRewardMain,nil,false)
end

--雾切响子-宁静的浅滩礼包
function M.router_172001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local pack_data = activityModel:GetSpecialPackByType(EnumDefine.SpecialPackType.DrGiftWuQie)
    if pack_data then
        UIHelper.ShowView(UIViewDef.SpecialPack,false,EnumDefine.SpecialPackType.DrGiftWuQie)
    end
end

--瑟蕾丝-沙之城的女王礼包
function M.router_173001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local pack_data = activityModel:GetSpecialPackByType(EnumDefine.SpecialPackType.DrGiftSailei)
    if pack_data then
        UIHelper.ShowView(UIViewDef.SpecialPack,false,EnumDefine.SpecialPackType.DrGiftSailei)
    end
end

--江之岛盾子-派对时光礼包
function M.router_174001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local pack_data = activityModel:GetSpecialPackByType(EnumDefine.SpecialPackType.DrGiftJiangDao)
    if pack_data then
        UIHelper.ShowView(UIViewDef.SpecialPack,false,EnumDefine.SpecialPackType.DrGiftJiangDao)
    end
end

--苗木诚-海底世界礼包
function M.router_175001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local pack_data = activityModel:GetSpecialPackByType(EnumDefine.SpecialPackType.DrGiftMiaoMu)
    if pack_data then
        UIHelper.ShowView(UIViewDef.SpecialPack,false,EnumDefine.SpecialPackType.DrGiftMiaoMu)
    end
end

--吸血鬼SP
function M.router_300001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local pack_data = activityModel:GetSpecialPackByType(EnumDefine.SpecialPackType.AuroSp)
    if pack_data then
        UIHelper.ShowView(UIViewDef.SpecialPack,false,EnumDefine.SpecialPackType.AuroSp)
    end
end


--闪耀天梯
function M.router_243001(itemId,arg1)
    ---@type ShiningLadderModel
    local shiningModel = GameModules.ModelMgr:GetModel(EModelType.ShiningLadderModel)
    if shiningModel:HasEnd() then
        self.activityModel:activityList();
        CommonHelper.ShowTips(i18NStr.ACTIVITY_ARD_END)
        return;
    end
    local lastShowTime = shiningModel:GetLastShowTime();
    if lastShowTime == "0" then
        UIHelper.ShowView(UIViewDef.ShiningLadderWelcome)
    else
        lastShowTime = tonumber(lastShowTime);
        if lastShowTime + 86400 < os.time() then
            UIHelper.ShowView(UIViewDef.ShiningLadderWelcome)
        else
            UIHelper.ShowView(UIViewDef.ShiningLadderMain,true)
        end
    end
end

function M.router_446001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.DiscordBind)
    if activity_data then
        UIHelper.ShowView(UIViewDef.Activity,activity_data)
    end
end

function M.router_137001(itemId,arg1)
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.AlxGift)
    if activity_data then
        UIHelper.ShowView(UIViewDef.SpecialPack,false,EnumDefine.SpecialPackType.AlxGift)
    end
end

function M.router_138001(itemId,arg1)
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.ByfnGift)
    if activity_data then
        UIHelper.ShowView(UIViewDef.SpecialPack,false,EnumDefine.SpecialPackType.ByfnGift)
    end
end

function M.router_141001(itemId,arg1)
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.ThxyGift)
    if activity_data then
        UIHelper.ShowView(UIViewDef.SpecialPack,false,EnumDefine.SpecialPackType.ThxyGift)
    end
end

function M.router_201001(itemId,arg1)
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.SaleHWDreamLand)
    if activity_data then
        UIHelper.ShowView(UIViewDef.SpecialPack,false,EnumDefine.SpecialPackType.DreamLand)
    end
end

--西方幻想活动
function M.router_244001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.FantasyAdv2)
    if activity_data then
        UIHelper.ShowView(UIViewDef.ActivityWhiteLoverMain,activity_data)
    end
end

function M.router_241001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.DRCampusDiagnosis)
    if activity_data then
        UIHelper.ShowView(UIViewDef.Activity,activity_data)
    end
end

--盛夏礼包
function M.router_176001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.SpecialPackSummer)
    if activity_data then
        UIHelper.ShowView(UIViewDef.SpecialPack,false,EnumDefine.SpecialPackType.SummerBgm)
    end
end

--抽卡獲得
function M.router_170001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.DrFemale)
    if activity_data then
        UIHelper.ShowView(UIViewDef.Draw,nil,nil,EnumDefine.CardPoolType.DrFemalePool)
    end
end

--抽卡獲得
function M.router_186001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.SgFemale)
    if activity_data then
        UIHelper.ShowView(UIViewDef.Draw,nil,nil,EnumDefine.CardPoolType.SgFemale)
    end
end

--抽卡獲得
function M.router_319001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.OV)
    if activity_data then
        UIHelper.ShowView(UIViewDef.Draw,nil,nil,EnumDefine.CardPoolType.OVFemalePool)
    end
end

--抽卡獲得
function M.router_286001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.AKFemalePool)
    if activity_data then
        UIHelper.ShowView(UIViewDef.Draw,nil,nil,EnumDefine.CardPoolType.AKFemalePool)
    end
end

--钰烛抽卡獲得
function M.router_126001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.Yuzhu)
    if activity_data then
        UIHelper.ShowView(UIViewDef.Draw,nil,nil,EnumDefine.CardPoolType.YuZhu)
    end
end

--夏宫抽卡獲得
function M.router_126001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.EnomiyaMioPool)
    if activity_data then
        UIHelper.ShowView(UIViewDef.Draw,nil,nil,EnumDefine.CardPoolType.Enomiya)
    end
end

function M.router_330001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.BupoAndmeiniya)
    if activity_data then
        UIHelper.ShowView(UIViewDef.Draw,nil,nil,EnumDefine.CardPoolType.BupoAndmeiniya)
    end
end

function M.router_333001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.YdxAndHx)
    if activity_data then
        UIHelper.ShowView(UIViewDef.Draw,nil,nil,EnumDefine.CardPoolType.YdxAndHx)
    end
end

function M.router_248001()
    ---@type AnnualSummerModel
    local annualSummerModel = GameModules.ModelMgr:GetModel(EModelType.AnnualSummer)
    local isAimActivtyEnd = annualSummerModel:CheckIsActivityEnd(2,true,true)
    if not isAimActivtyEnd then
        UIHelper.ShowView(UIViewDef.AnnualSummerMain)
    end
end

-- 赛车季复刻
function M.router_252001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data = activityModel:GetActivityData(EnumDefine.ActivityType.FuriousSprintReprint)
    if activity_data then
        UIHelper.ShowView(UIViewDef.ActivityFuriousSprint, activity_data)
    end
end

-- SG活动
function M.router_250001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data = activityModel:GetActivityData(EnumDefine.ActivityType.ActSg)
    if activity_data then
        UIHelper.ShowView(UIViewDef.ActivitySgMain,activity_data)
    end
end

-- Labmen测试
function M.router_262001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data = activityModel:GetActivityData(EnumDefine.ActivityType.SGLabMem)
    if activity_data then
        UIHelper.ShowView(UIViewDef.Activity,activity_data)
    end
end

function M.router_182001()
    CommonHelper.JumpSpecialPackGift(EnumDefine.SpecialPackType.SgXZGift)
end

function M.router_183001()
    CommonHelper.JumpSpecialPackGift(EnumDefine.SpecialPackType.SgHLXGift)
end

function M.router_184001()
    CommonHelper.JumpSpecialPackGift(EnumDefine.SpecialPackType.SgZYLGift)
end

function M.router_185001()
    CommonHelper.JumpSpecialPackGift(EnumDefine.SpecialPackType.SgLYGift)
end

function M.router_280001()
    CommonHelper.JumpSpecialPackGift(EnumDefine.SpecialPackType.NewYearBattle)
end

function M.router_281001()
    CommonHelper.JumpSpecialPackGift(EnumDefine.SpecialPackType.SnakeMeiny)
end

function M.router_153001()
    CommonHelper.JumpSpecialPackGift(EnumDefine.SpecialPackType.RuYueXiaYingGift)
end

function M.router_154001()
    CommonHelper.JumpSpecialPackGift(EnumDefine.SpecialPackType.ShuangZiYePangGift)
end

function M.router_155001()
    CommonHelper.JumpSpecialPackGift(EnumDefine.SpecialPackType.AiErQian)
end

function M.router_156001()
    CommonHelper.JumpSpecialPackGift(EnumDefine.SpecialPackType.MengMuXiuJingHuaGift)
end

function M.router_157001()
    CommonHelper.JumpSpecialPackGift(EnumDefine.SpecialPackType.HuWuYuBgmGift)
end

function M.router_158001()
    CommonHelper.JumpSpecialPackGift(EnumDefine.SpecialPackType.LotusGift)
end


--AK
function M.router_297001()
    CommonHelper.JumpSpecialPackGift(EnumDefine.SpecialPackType.AKScence)
end

function M.router_289001()
    CommonHelper.JumpSpecialPackGift(EnumDefine.SpecialPackType.ChiMuGift)
end

function M.router_290001()
    CommonHelper.JumpSpecialPackGift(EnumDefine.SpecialPackType.JiuSiGift)
end

function M.router_291001()
    CommonHelper.JumpSpecialPackGift(EnumDefine.SpecialPackType.TianGuiGift)
end

function M.router_292001()
    CommonHelper.JumpSpecialPackGift(EnumDefine.SpecialPackType.YuanTianGift)
end

function M.router_295001()
    CommonHelper.JumpSpecialPackGift(EnumDefine.SpecialPackType.BuPoSpGift)
end

function M.router_302001()
    CommonHelper.JumpSpecialPackGift(EnumDefine.SpecialPackType.AlsSpGift)
end

function M.router_303001()
    CommonHelper.JumpSpecialPackGift(EnumDefine.SpecialPackType.YinGift)
end

function M.router_304001()
    CommonHelper.JumpSpecialPackGift(EnumDefine.SpecialPackType.FeiYueGift)
end

function M.router_275002(itemId,arg1)
    ItemHelper.router_275001(itemId,arg1)
end

function M.router_234004(itemId,arg1)
    ItemHelper.router_234002(itemId,arg1)
end

function M.router_406001()
    CommonHelper.JumpSpecialPackGift(EnumDefine.SpecialPackType.SpaBgm)
end

function M.router_408001()
    CommonHelper.JumpSpecialPackGift(EnumDefine.SpecialPackType.AiLaSpGift)
end

function M.router_409001()
    CommonHelper.JumpSpecialPackGift(EnumDefine.SpecialPackType.HyzSpGift)
end

function M.router_410001()
    CommonHelper.JumpSpecialPackGift(EnumDefine.SpecialPackType.BpmxGift)
end

function M.router_411001()
    CommonHelper.JumpSpecialPackGift(EnumDefine.SpecialPackType.KhycGift)
end

function M.router_425001()
    CommonHelper.JumpSpecialPackGift(EnumDefine.SpecialPackType.DalKs)
end

function M.router_426001()
    CommonHelper.JumpSpecialPackGift(EnumDefine.SpecialPackType.DalSsx)
end

function M.router_427001()
    CommonHelper.JumpSpecialPackGift(EnumDefine.SpecialPackType.DalZz)
end

function M.router_428001()
    CommonHelper.JumpSpecialPackGift(EnumDefine.SpecialPackType.DalQl)
end

function M.router_429001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.DalFemale)
    if activity_data then
        UIHelper.ShowView(UIViewDef.Draw,nil,nil,EnumDefine.CardPoolType.DalFemale)
    end
end

function M.router_430001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.DalMale)
    if activity_data then
        UIHelper.ShowView(UIViewDef.Draw,nil,nil,EnumDefine.CardPoolType.DalMale)
    end
end

--独珍服饰店 小倉奏 UR
function M.router_311001(itemId,arg1)
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.XczDraw)
    if activity_data then
        UIHelper.ShowView(UIViewDef.ActivityURDrawMain,EnumDefine.ActivityType.XczDraw)
    end
end

--独珍服饰店 小倉奏 UR
function M.router_311002(itemId,arg1)
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.XczDraw)
    if activity_data then
        UIHelper.ShowView(UIViewDef.ActivityURDrawMain,EnumDefine.ActivityType.XczDraw)
    end
end

--独珍服饰店 元道雪 UR
function M.router_275001(itemId,arg1)
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.YdxClothDraw)
    if activity_data then
        UIHelper.ShowView(UIViewDef.ActivityURDrawMain,EnumDefine.ActivityType.YdxClothDraw)
    end

    --[[
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.YdxClothDraw)
    if activity_data then
        UIHelper.ShowView(UIViewDef.ActivityYdxDrawMain,activity_data)
    end]]
end

--独珍服饰店
function M.router_234002(itemId,arg1)
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.ClothDraw)
    if activity_data then
        UIHelper.ShowView(UIViewDef.ActivityURDrawMain,EnumDefine.ActivityType.ClothDraw)
    end

   --[[ local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.ClothDraw)
    if activity_data then
        UIHelper.ShowView(UIViewDef.ActivityClothDrawMain,activity_data)
    end]]
end

--独珍服饰店 不破真昼 UR
function M.router_361001(itemId,arg1)
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.BuPoDraw)
    if activity_data then
        UIHelper.ShowView(UIViewDef.ActivityURDrawMain,EnumDefine.ActivityType.BuPoDraw)
    end

    --[[
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.YdxClothDraw)
    if activity_data then
        UIHelper.ShowView(UIViewDef.ActivityYdxDrawMain,activity_data)
    end]]
end

--独珍服饰店 艾尔茜 UR
function M.router_448001(itemId,arg1)
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.ArxDraw)
    if activity_data then
        UIHelper.ShowView(UIViewDef.ActivityURDrawMain,EnumDefine.ActivityType.ArxDraw)
    end
end

function M.router_396001(itemId,arg1)
    UIHelper.HideView(UIViewDef.Bagpack)
    UIHelper.ShowView(UIViewDef.NewbieAreaMajhongUpgrageMain);
end

--AI 突围挑战赛
function M.router_276002(itemId,arg1)
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data=activityModel:GetActivityData(EnumDefine.ActivityType.AIChallenge)
    if activity_data then
        UIHelper.ShowView(UIViewDef.ActivityAIChallengeMain, activity_data)
    end
end

-- AK 东西大战
function M.router_284001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.AKBattle)
    if activity_data then
        UIHelper.ShowView(UIViewDef.AKBattleMain, activity_data)
    end
end

--吸血鬼头像框活动
function M.router_298001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.VamAvatar)
    if activity_data then
        UIHelper.ShowView(UIViewDef.Activity,activity_data)
    end
end

function M.router_507001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.KJLycorisH5)
    if activity_data then
        UIHelper.ShowView(UIViewDef.Activity,activity_data)
    end
end

function M.router_397001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.DALLycorisH5)
    if activity_data then
        UIHelper.ShowView(UIViewDef.Activity,activity_data)
    end
end

function M.router_310001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.OVH5)
    if activity_data then
        UIHelper.ShowView(UIViewDef.Activity,activity_data)
    end
end

--护士月活动
function M.router_488001(itemId,arg1)
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data=activityModel:GetActivityData(EnumDefine.ActivityType.LoveCare)
    if activity_data then
        UIHelper.ShowView(UIViewDef.LoveCareMain, activity_data)
    end
end

---------------------------道具使用
function M.item_use_9000()
    UIHelper.ShowView(UIViewDef.Shop,EnumDefine.storeFirst.skin)
end

function M.item_use_10004()
    UIHelper.ShowView(UIViewDef.Shop,EnumDefine.storeFirst.sundryExchange)
end

function M.item_use_10006()
    UIHelper.ShowView(UIViewDef.Shop,EnumDefine.storeFirst.draw)
end

function M.item_use_10007()
    UIHelper.ShowView(UIViewDef.Draw)
end

function M.item_use_10011()
    UIHelper.ShowView(UIViewDef.Shop,EnumDefine.storeFirst.stampExchange)
end

function M.item_use_10021()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data = activityModel:GetAimActivity(18001)
    if activity_data then
        UIHelper.ShowView(UIViewDef.ActivityChallengeMain,activity_data,4,1)
    end
end

function M.item_use_10022()
    M.item_use_10021()
end

function M.item_use_21001()
    UIHelper.ShowView(UIViewDef.PersonalCenter,4,true)
end

function M.item_use_21002()
    ---@type NewCaptainTaskModel
    local newCaptainTaskModel = GameModules.ModelMgr:GetModel(EModelType.NewCaptainTaskModel)
    if newCaptainTaskModel:HasSign() then
        UIHelper.ShowView(UIViewDef.PersonalCenter,4,false,nil,true)
    else
        UIHelper.ShowView(UIViewDef.PersonalCenter,4,false,nil,false)
    end
end

--万圣节南瓜灯
function M.item_use_10024()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetAimActivity(23001)
    if activity_data then
       UIHelper.ShowView(UIViewDef.ActivityHalloweenMain,activity_data,2)
    else
        CommonHelper.ShowTips(i18NStr.ACTIVITY_ARD_END)
    end
end

--比赛积分
function M.item_use_10025()
    UIHelper.ShowView(UIViewDef.Shop,EnumDefine.storeFirst.pointsShopExchange)
end


--智雀学院积分
function M.item_use_10096()
    UIHelper.ShowView(UIViewDef.Shop,EnumDefine.storeFirst.mahjongStudyExchange)
end

--福利商店
function M.item_use_10105()
    UIHelper.ShowView(UIViewDef.MoneyBanking, EnumDefine.storeFirst.tianShenShop)
end


--画廊
function M.router_30()
    UIHelper.ShowView(UIViewDef.Shop,EnumDefine.storeFirst.galleryBackGround)
end

--赛博月
function M:router_267001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.Cyberpunk)
    if activity_data then
        UIHelper.ShowView(UIViewDef.ActivityCyberpunkMain,activity_data)
    end
end

--异世界神域决战（AK二麻）
function M:router_283001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.AK)
    if activity_data then
        UIHelper.ShowView(UIViewDef.AK2PActivityMain,activity_data)
    end
end

function M.router_312001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.WorkPlace)
    if activity_data then
        UIHelper.ShowView(UIViewDef.ActivityWorkPlaceMain,activity_data)
    end
end

function M.router_301001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.SpringSport)
    if activity_data then
        UIHelper.ShowView(UIViewDef.SpringSportMain,activity_data)
    end
end

function M.router_322001()
    CommonHelper.JumpSpecialPackGift(EnumDefine.SpecialPackType.OLLuoleilai)
end

function M.router_323001()
    CommonHelper.JumpSpecialPackGift(EnumDefine.SpecialPackType.OLSenliuge)
end

function M.router_324001()
    CommonHelper.JumpSpecialPackGift(EnumDefine.SpecialPackType.OLFengjian)
end

--OV联动
function M.router_314001()
    CommonHelper.JumpSpecialPackGift(EnumDefine.SpecialPackType.OvYaber)
end

function M.router_315001()
    CommonHelper.JumpSpecialPackGift(EnumDefine.SpecialPackType.OvXatier)
end

function M.router_316001()
    CommonHelper.JumpSpecialPackGift(EnumDefine.SpecialPackType.OvNablaer)
end

function M.router_317001()
    CommonHelper.JumpSpecialPackGift(EnumDefine.SpecialPackType.OvAnzi)
end

function M.router_318001()
    CommonHelper.JumpSpecialPackGift(EnumDefine.SpecialPackType.OvBgm)
end

function M.router_338001()
    CommonHelper.JumpSpecialPackGift(EnumDefine.SpecialPackType.YinSwimGift)
end

function M.router_339001()
    CommonHelper.JumpSpecialPackGift(EnumDefine.SpecialPackType.YangCaiSwimGift)
end

function M.router_340001()
    CommonHelper.JumpSpecialPackGift(EnumDefine.SpecialPackType.WeiLeSwimGift)
end

function M.router_342001()
    CommonHelper.JumpSpecialPackGift(EnumDefine.SpecialPackType.SummerBeach)
end

function M.router_403001()
    CommonHelper.JumpSpecialPackGift(EnumDefine.SpecialPackType.JgNewYear)
end

function M.router_404001()
    CommonHelper.JumpSpecialPackGift(EnumDefine.SpecialPackType.FyNewYear)
end

function M.router_455001()
    CommonHelper.JumpSpecialPackGift(EnumDefine.SpecialPackType.CxlShining)
end


function M.router_30004()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.NewYear)
    if activity_data then
        UIHelper.ShowView(UIViewDef.Activity,activity_data)
    end
end

function M.router_309001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data = activityModel:GetActivityData(EnumDefine.ActivityType.OV)
    if activity_data then
        UIHelper.ShowView(UIViewDef.OVActivityMain, activity_data)
    end
end

function M.router_326001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data = activityModel:GetActivityData(EnumDefine.ActivityType.YouYouMahjong)
    if activity_data then
        UIHelper.ShowView(UIViewDef.YouYouMahjongMain, activity_data)
    end
end

function M.router_335001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data = activityModel:GetActivityData(EnumDefine.ActivityType.Anniversary35rd)
    if activity_data then
        UIHelper.ShowView(UIViewDef.Anniversary35rdMain,activity_data) 
    end
end

function M.router_344001()

    UIHelper.ShowView(UIViewDef.MahjongStudyMain,3) 
end

--
function M.router_345001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.StarFjAndByfn)
    if activity_data then
        UIHelper.ShowView(UIViewDef.Draw,nil,nil,EnumDefine.CardPoolType.StarFjAndByfn)
    end
end

function M.router_346001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.StarLqAndJg)
    if activity_data then
        UIHelper.ShowView(UIViewDef.Draw,nil,nil,EnumDefine.CardPoolType.StarLqAndJg)
    end
end

function M.router_354001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.StarFyAndMm)
    if activity_data then
        UIHelper.ShowView(UIViewDef.Draw,nil,nil,EnumDefine.CardPoolType.StarFyAndMm)
    end
end

function M.router_359001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.MnyAndTH)
    if activity_data then
        UIHelper.ShowView(UIViewDef.Draw,nil,nil,EnumDefine.CardPoolType.MnyAndTH)
    end
end

function M.router_364001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.SlgAndWsl)
    if activity_data then
        UIHelper.ShowView(UIViewDef.Draw,nil,nil,EnumDefine.CardPoolType.SlgAndWsl)
    end
end

function M.router_358001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.DrawCxl)
    if activity_data then
        UIHelper.ShowView(UIViewDef.Draw,nil,nil,EnumDefine.CardPoolType.DrawCxl)
    end
end

function M.router_347001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.AiLaPool)
    if activity_data then
        UIHelper.ShowView(UIViewDef.Draw,nil,nil,EnumDefine.CardPoolType.AiLaPool)
    end
end

function M.router_348001()
    CommonHelper.JumpSpecialPackGift(EnumDefine.SpecialPackType.ExoticBYFN)
end

function M.router_349001()
    CommonHelper.JumpSpecialPackGift(EnumDefine.SpecialPackType.ExoticXGL)
end

function M.router_350001()
    CommonHelper.JumpSpecialPackGift(EnumDefine.SpecialPackType.ExoticAL)
end

function M.router_343001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.FantasyNight)
    if activity_data then
        UIHelper.ShowView(UIViewDef.FantasyNightMain)
    end
end

function M.router_352001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.Bartending)
    if activity_data then
        UIHelper.ShowView(UIViewDef.BartendingMain)
    end
end

function M.router_353001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.AIAnalyze)
    if activity_data then
        UIHelper.ShowView(UIViewDef.Activity,activity_data)
    end
end


function M.router_355001()
    CommonHelper.JumpSpecialPackGift(EnumDefine.SpecialPackType.BunnyArx)
end

function M.router_356001()
    CommonHelper.JumpSpecialPackGift(EnumDefine.SpecialPackType.BunnyCxl)
end

function M.router_357001()
    CommonHelper.JumpSpecialPackGift(EnumDefine.SpecialPackType.BunnyBgm)
end

function M.router_368001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.GHLycorisH5)
    if activity_data then
        UIHelper.ShowView(UIViewDef.Activity,activity_data)
    end
end

function M.router_369001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.BleedMahjong)
    if activity_data then
        UIHelper.ShowView(UIViewDef.Activity,activity_data)
    end
end

function M.router_363001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.RhymesNight)
    if activity_data then
        UIHelper.ShowView(UIViewDef.RhymesNightMain)
    end
end

function M.router_365001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.JDSign)
    if activity_data then
        UIHelper.ShowView(UIViewDef.ActivityJDSign,activity_data)
    end
end


function M.router_375001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.SlfnPool)
    if activity_data then
        UIHelper.ShowView(UIViewDef.Draw,nil,nil,EnumDefine.CardPoolType.SlfnPool)
    end
end

function M.router_376001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.StarLllAndXh)
    if activity_data then
        UIHelper.ShowView(UIViewDef.Draw,nil,nil,EnumDefine.CardPoolType.StarLllAndXh)
    end
end

function M.router_377001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.StarBupoAndYdx)
    if activity_data then
        UIHelper.ShowView(UIViewDef.Draw,nil,nil,EnumDefine.CardPoolType.StarBupoAndYdx)
    end
end

function M.router_386001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.StarYinAndAls)
    if activity_data then
        UIHelper.ShowView(UIViewDef.Draw,nil,nil,EnumDefine.CardPoolType.StarYinAndAls)
    end
end

function M.router_366001()
    CommonHelper.JumpSpecialPackGift(EnumDefine.SpecialPackType.HalloweenSlfn)
end

function M.router_367001()
    CommonHelper.JumpSpecialPackGift(EnumDefine.SpecialPackType.HalloweenLll)
end

function M.router_373001()
    CommonHelper.JumpSpecialPackGift(EnumDefine.SpecialPackType.JdPack)
end

function M.router_381001()
    CommonHelper.JumpSpecialPackGift(EnumDefine.SpecialPackType.SpecialPackYH)
end

function M.router_382001()
    CommonHelper.JumpSpecialPackGift(EnumDefine.SpecialPackType.SpecialPackEN)
end

function M.router_383001()
    CommonHelper.JumpSpecialPackGift(EnumDefine.SpecialPackType.SpecialPackSJ)
end

function M.router_384001()
    CommonHelper.JumpSpecialPackGift(EnumDefine.SpecialPackType.SpecialPackSY)
end

function M.router_385001()
    CommonHelper.JumpSpecialPackGift(EnumDefine.SpecialPackType.SpecialPackWY)
end

function M.router_386001()
    
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.GHGameMatch)
    if activity_data then
        UIHelper.ShowView(UIViewDef.Activity,activity_data)
    end
end

function M.router_391001()
    CommonHelper.JumpSpecialPackGift(EnumDefine.SpecialPackType.YinWuSp)
end

function M.router_395001()
    CommonHelper.JumpSpecialPackGift(EnumDefine.SpecialPackType.LoveBgm)
end

function M.router_392001()
    CommonHelper.JumpSpecialPackGift(EnumDefine.SpecialPackType.YuZhuSp)
end

function M.router_351001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.GHLycoris)
    if activity_data then
        UIHelper.ShowView(UIViewDef.GHLycorisMain)
    end
end

function M.router_399001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.NewbieRoleGiveAway)
    if activity_data then
        UIHelper.ShowView(UIViewDef.NewbieRoleGiveAwayMain)
    end
end


function M.router_431001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.DalSign)
    if activity_data then
        UIHelper.ShowView(UIViewDef.ActivityDalSign,activity_data)
    end
end


function M.router_372001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.DALLycoris)
    if activity_data then
        UIHelper.ShowView(UIViewDef.DALLinkageMain)
    end
end

function M.router_18007()
    UIHelper.ShowView(UIViewDef.LeisureGames)
end

function M.router_432001()
    CommonHelper.JumpSpecialPackGift(EnumDefine.SpecialPackType.RylsSpGift)
end

function M.router_433001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.Prison)
    if activity_data then
        UIHelper.ShowView(UIViewDef.PrisonMain)
    end
end

function M.router_438001()
    CommonHelper.JumpSpecialPackGift(EnumDefine.SpecialPackType.PrisonBgm)
end

function M.router_440001()
    CommonHelper.JumpSpecialPackGift(EnumDefine.SpecialPackType.PrisonMny)
end

function M.router_441001()
    CommonHelper.JumpSpecialPackGift(EnumDefine.SpecialPackType.PrisonXwn)
end

function M.router_442001()
    CommonHelper.JumpSpecialPackGift(EnumDefine.SpecialPackType.PrisonMly)
end

function M.router_434001()
    CommonHelper.JumpSpecialPackGift(EnumDefine.SpecialPackType.XczSpGift)
end

function M.router_437001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.PPSign)
    if activity_data then
        UIHelper.ShowView(UIViewDef.ActivityPPSign,activity_data)
    end
end

--莉可丽丝联动活动跳转
function M.router_450001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.LycorisRecoil)
    if activity_data and activityModel:CheckActIsStart(activity_data) then
        UIHelper.ShowView(UIViewDef.ActivityLycorisRecoilMain,activity_data)
    end
end

--跳转到pp礼包
function M.router_436001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.PPPack)
    if activity_data then
         UIHelper.ShowView(UIViewDef.SpecialPack,false,EnumDefine.SpecialPackType.PPGift)
    end
end


function M.router_451001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.PPXcz)
    if activity_data then
         UIHelper.ShowView(UIViewDef.SpecialPack,false,EnumDefine.SpecialPackType.PPGXcz)
    end
end

function M.router_452001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.PPHyz)
    if activity_data then
         UIHelper.ShowView(UIViewDef.SpecialPack,false,EnumDefine.SpecialPackType.PPGHyz)
    end
end


function M.router_461001()
    CommonHelper.JumpSpecialPackGift(EnumDefine.SpecialPackType.QxSpGift)
end


function M.router_463001()
    CommonHelper.JumpSpecialPackGift(EnumDefine.SpecialPackType.YhzGift)
end


function M.router_462001()
    CommonHelper.JumpSpecialPackGift(EnumDefine.SpecialPackType.SlfnSpGift)
end


function M.router_464001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.LySign)
    if activity_data then
         UIHelper.ShowView(UIViewDef.ActivityLRSign,activity_data)
    end
end


function M.router_457001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.WenDaoAct)
    if activity_data and activityModel:CheckActIsStart(activity_data) then
        UIHelper.ShowView(UIViewDef.WendaoActMain,activity_data)
    end
end

function M.router_475001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.DRH5Poster)
    if activity_data and activityModel:CheckActIsStart(activity_data) then
        UIHelper.ShowView(UIViewDef.Activity,activity_data)
    end
end

function M.router_470001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local data = activityModel:GetSpecialPackByType(EnumDefine.SpecialPackType.PackStar)
    if data then
        UIHelper.ShowView(UIViewDef.SpecialPack, true,EnumDefine.SpecialPackType.PackStar)
    end
end


function M.router_478001()
    CommonHelper.JumpSpecialPackGift(EnumDefine.SpecialPackType.AnniLqy)
end


function M.router_479001()
    CommonHelper.JumpSpecialPackGift(EnumDefine.SpecialPackType.AnniLll)
end


function M.router_480001()
    CommonHelper.JumpSpecialPackGift(EnumDefine.SpecialPackType.AnniXwn)
end

function M.router_481001()
    CommonHelper.JumpSpecialPackGift(EnumDefine.SpecialPackType.QiangWei)   
end

function M.router_482001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.ActXuanXueOrKeXue)
    if activity_data and activityModel:CheckActIsStart(activity_data) then
        UIHelper.ShowView(UIViewDef.Activity,activity_data)
    end  
end


--kd联动
function M.router_485001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.MemoryMahjong)
    if activity_data and activityModel:CheckActIsStart(activity_data) then
        UIHelper.ShowView(UIViewDef.KdActMain,activity_data)
    end  
end


function M.router_489001()
    CommonHelper.JumpSpecialPackGift(EnumDefine.SpecialPackType.NurseYxn)
end


function M.router_491001()
    CommonHelper.JumpSpecialPackGift(EnumDefine.SpecialPackType.NurseCxl)
end


function M.router_490001()
    CommonHelper.JumpSpecialPackGift(EnumDefine.SpecialPackType.NurseBjly)
end

--KJ联动（麻雀破戒录）
function M.router_495001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data = activityModel:GetActivityData(EnumDefine.ActivityType.KJ)
    if activity_data and activityModel:CheckActIsStart(activity_data) then
        UIHelper.ShowView(UIViewDef.KJActMain, activity_data)
    end
end

function M.router_496001()
    CommonHelper.JumpSpecialPackGift(EnumDefine.SpecialPackType.GiftSzSp)
end

function M.router_497001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.MpWishGift)
    if activity_data then
        UIHelper.ShowView(UIViewDef.Activity,activity_data)
    end
end


function M.router_498001()
    CommonHelper.JumpSpecialPackGift(EnumDefine.SpecialPackType.KDGiftMz)
end


function M.router_499001()
    CommonHelper.JumpSpecialPackGift(EnumDefine.SpecialPackType.KDGiftYn)
end


function M.router_500001()
    CommonHelper.JumpSpecialPackGift(EnumDefine.SpecialPackType.KDGiftQll)
end


function M.router_501001()
    CommonHelper.JumpSpecialPackGift(EnumDefine.SpecialPackType.KDGiftLlx)
end

function M.router_504001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.ResplendentLadder)
    if activity_data then
        UIHelper.ShowView(UIViewDef.ResplendentLadderMain)
    end
end

function M.router_505001()
    CommonHelper.JumpSpecialPackGift(EnumDefine.SpecialPackType.DkshEff)
end

function M.router_503001()
    CommonHelper.JumpSpecialPackGift(EnumDefine.SpecialPackType.Casino)
end


function M.router_512001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.KJFemale)
    if activity_data then
        UIHelper.ShowView(UIViewDef.Draw,nil,nil,EnumDefine.CardPoolType.KJFemale)
    end
end

function M.router_513001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.KJMale)
    if activity_data then
        UIHelper.ShowView(UIViewDef.Draw,nil,nil,EnumDefine.CardPoolType.KJMale)
    end
end

function M.router_514001()
    local PassRewardModel = GameModules.ModelMgr:GetModel(EModelType.PassRewardModel)
    if PassRewardModel:CheckSelfActivityEnd() then
        return
    end
    UIHelper.ShowView(UIViewDef.PassRewardMain,nil,false)
end

function M.router_514002()
    local PassRewardModel = GameModules.ModelMgr:GetModel(EModelType.PassRewardModel)
    if PassRewardModel:CheckSelfActivityEnd() then
        return
    end
    UIHelper.ShowView(UIViewDef.PassRewardMain,nil,false)
end


function M.router_516001()
    CommonHelper.JumpSpecialPackGift(EnumDefine.SpecialPackType.HyzSpS5)
end

function M.router_515001()
    CommonHelper.JumpSpecialPackGift(EnumDefine.SpecialPackType.KaijiGift)
end

function M.router_517001()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.CxlUrDraw)
    if activity_data then
        UIHelper.ShowView(UIViewDef.ActivityURDrawMain,EnumDefine.ActivityType.CxlUrDraw)
    end
end

function M.router_518001()
    CommonHelper.JumpSpecialPackGift(EnumDefine.SpecialPackType.LiveCl)
end

return ItemHelper