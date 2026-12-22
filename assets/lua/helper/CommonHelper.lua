CommonHelper = {}
local M = CommonHelper
local cjson = require "cjson"
local first_init_time_key = "first_init_time_key"
local first_init_time
local notShowRewards = {}--{[33001]=1};
local currnet_load_spine = {};
local eff_active_states = {}

local specialGiftNoLimitCount =
{
    [11033] = 1, -- 草莓蛋糕
    [11034] = 1, -- 猫咪抱枕
    [11035] = 1, -- 口红
    [11036] = 1, -- 宇治抹茶布丁
    [11037] = 1, -- 樱花扇子
    [11038] = 1, -- 天妇罗
    [11039] = 1, -- 洛丽塔裙子
    [11040] = 1, -- 水手服套装
    [11041] = 1, -- 蛋包饭
    [11042] = 1, -- 挚爱礼盒
    [11043] = 1, --古典麻将秘籍
    [11044] = 1, --幸运星
}

local function init()
    local str = csharp.PlayerPrefs.GetString(first_init_time_key, "")
    if str == nil or str == "" then
        first_init_time = os.time()
        str = csharp.PlayerPrefs.SetString(first_init_time_key, tostring(first_init_time))
        first_init_time = tonumber(str)
        if first_init_time == nil then
            first_init_time = 0
        end
    else
        first_init_time = 0
    end
end
init()

function M.GetElapseTimeFromStartUp()
    return os.time() - first_init_time
end

function M.ActiveWaiting(enable, time)
    if enable then
        --UIHelper.ShowView(UIViewDef.Waiting, time)
        GameModules.UIMgr:ShowMask(true)
    else
        --UIHelper.HideView(UIViewDef.Waiting)
        GameModules.UIMgr:ShowMask(false)
    end
end

-- 获取当前时间
function M.GetCurrSrvTime()
    local tmpSrvTimeModel = GameModules.ModelMgr:GetModel(EModelType.SrvTime)
    local tmpCurrTime = tmpSrvTimeModel:GetCurrentTime()

    return math.ceil(tmpCurrTime)
end

-- 获取当前服务器时间的精确值（带小数秒，不做 math.ceil 取整）。
-- GetCurrSrvTime 为了兼容既有的整秒显示逻辑会 ceil 成整秒，这会带来最多接近 1 秒的系统性偏差
-- （只要当前真实时间刚过整秒边界，ceil 就直接跳到下一整秒）；需要跟毫秒级 end_time 对齐、
-- 精确计算剩余时间的场景（例如记忆麻将倒计时）应该用这个，不要用 GetCurrSrvTime。
function M.GetCurrSrvTimePrecise()
    local tmpSrvTimeModel = GameModules.ModelMgr:GetModel(EModelType.SrvTime)
    return tmpSrvTimeModel:GetCurrentTime()
end

-- 获取剩余时间
function M.GetRemainTime(expireTime)
    local tmpRemainTime = expireTime - M.GetCurrSrvTime()
    if tmpRemainTime < 0 then
        tmpRemainTime = 0;
    end
    return tmpRemainTime
end

-- 设置URL精灵
function M.SetSpriteByURL(uiWidget, url, isSetNativeSize)
    local tmpDownloadImgModel = GameModules.ModelMgr:GetModel(EModelType.DownloadImg)
    tmpDownloadImgModel:SetSpriteByUrl(uiWidget, url, isSetNativeSize)
end

-- content, lBtnCB, rBtnCB, lBtnName, rBtnName
function M.ShowMessageBoxBtn1(content, callback, btnName, title,showClose)
    callback = callback or function() end
    UIHelper.ShowView(UIViewDef.Prompt, content, nil, callback, nil, btnName, showClose==true, title)
end

function M.ShowMessageBoxBtn2(content, callback1, callback2, btnName1, btnName2, title,showClose)
    callback1 = callback1 or function() end
    callback2 = callback2 or function() end
    UIHelper.ShowView(UIViewDef.Prompt, content, callback1, callback2, btnName1, btnName2, showClose==true, title)
end

function M.ShowConfirm(content, callback)
    UIHelper.ShowView(UIViewDef.CommonConfirm, content, callback)
end

--ok_cb, cancle_cb, close_cb, ok_txt, cancle_txt, hide_close_btn,hide_cancel)
function M.ShowConfirm1(content, callback)
    UIHelper.ShowView(UIViewDef.CommonConfirm, content, callback,nil,nil,nil,nil,true,true);
end

function M.IsShowKoreanBuyRule()
    if LocalizationUtil.GetLanguage() == LanguageType.Korean and not csharp.Application.isMobilePlatform  then
        return true;
    end
end

function M.ShowStoveRuleAlert(callback)
    ---@type RedDotModel
    local redDotModel = GameModules.ModelMgr:GetModel(EModelType.RedDotModel)
    if redDotModel:GetRedDotState(EnumDefine.RedPointEnum.PayRefundHint) then
        UIHelper.ShowView(UIViewDef.PromptBig, i18NStr.STOVE_REFUND_STATEMENT_TEXT, function()  end, function()
            redDotModel:SetRedDot(EnumDefine.RedPointEnum.PayRefundHint,false)
            redDotModel:clearUserRedDot({EnumDefine.RedPointEnum.PayRefundHint})
            if callback ~= nil then
                callback()
            end
        end,i18NStr.STOVE_REFUND_STATEMENT_CANCEL, i18NStr.STOVE_REFUND_STATEMENT_AGREE, false, i18NStr.STOVE_REFUND_STATEMENT_TITLE)
    else
        UIHelper.ShowView(UIViewDef.PromptBig, i18NStr.STOVE_REFUND_STATEMENT_TEXT, nil,nil, i18NStr.STOVE_REFUND_STATEMENT_AGREE,i18NStr.STOVE_REFUND_STATEMENT_CANCEL,  true, i18NStr.STOVE_REFUND_STATEMENT_TITLE)
    end

end

---@param title string 弹窗标题
---@param contentTxt string 提示文本
---@param toggleTxt string toggle文本
---@param toggleKey string 本地储存的key
---@param ok_cb function 确定按钮回调
---@param cancle_cb function 取消按钮回调
---@param close_cb function 关闭按钮回调
---@param okBtn_txt string 确定按钮文本
---@param cancleBtn_txt string 取消按钮文本
function M.ShowMessageBoxWithTodayNotTips(title,contentTxt,toggleTxt,toggleKey,ok_cb,cancle_cb,close_cb,okBtn_txt,cancleBtn_txt)
    UIHelper.ShowView(UIViewDef.CommonConfirmWithTodayNotTips,title,contentTxt,toggleTxt,toggleKey,ok_cb,cancle_cb,close_cb,okBtn_txt,cancleBtn_txt)
end

-- 提示
function M.ShowTips(content, t)
    UIHelper.ShowView(UIViewDef.TxtTips, content, t)
end

--显示文本tips
function M.ShowTxtTips(content, worldpos)
    UIHelper.ShowView(UIViewDef.TxtTips, content, worldpos)
end

--显示文本tips 带一个按钮
function M.ShowNormalTips(content,title)
    UIHelper.ShowView(UIViewDef.NormalTip,content,title)
end

function M.HideTxtTips()
    UIHelper.HideView(UIViewDef.TxtTips)
end

function M.CheckRoleChargingItemNoLimit(itemId)
    if itemId then
        return specialGiftNoLimitCount[itemId]==1;
    end
    return false
end

--[[
    ItemInfo
      struct ItemInfo {
        0 require int itemType;         // 物品类型  参考common模块ItemType定义
        1 require int itemID;           // 物品ID
        2 require string name;          // 物品名称
        3 require int num;              // 物品数量
    };
]]
function M.ShowReward(item_infos, call_back, title_res,isConvertTitle)
    --去掉货币为负数的
    for i = #item_infos, 1, -1 do
        local itemData = item_infos[i];
        local num = item_infos[i].num
        if num == nil then
            num = item_infos[i].count
        end
        if num ~= nil and num <= 0 then
            table.remove(item_infos, i)
        else
            if notShowRewards[itemData.itemID] ~= nil then
                table.remove(item_infos, i)
            end
        end
    end
    --fix version, 版本兼容数据删除后
    if #item_infos <= 0 then
        if call_back ~= nil then
            call_back()
        end
    else

        ---@type LobbyModel
        local lobbyModel = GameModules.ModelMgr:GetModel(EModelType.Lobby);
        local next = lobbyModel:GetNextRewardsList();
        if next == nil or UIHelper.IsViewShow(UIViewDef.Reward) ~= true then
            lobbyModel:AddRewardsList(item_infos,call_back,title_res,isConvertTitle)
            UIHelper.ShowView(UIViewDef.Reward, item_infos, call_back, title_res)
        else
            if isConvertTitle then
                lobbyModel:AddRewardsList(item_infos,call_back,title_res,isConvertTitle)
            else
                if next and next.isConvertTitle then
                    lobbyModel:AddRewardsList(item_infos,call_back,title_res,isConvertTitle)
                else
                    if next then--有些地方 相同的奖励会不同地方发两次过来
                        if #next.rewards ~= #item_infos then
                            lobbyModel:AddRewardsList(item_infos,call_back,title_res,isConvertTitle)
                        else
                            for k, v in pairs(next.rewards) do
                                local hasSame = false
                                for i, iv in ipairs(item_infos) do
                                    if v.itemID == iv.itemID then
                                        hasSame = true;
                                    end
                                end
                                if hasSame == false then
                                    lobbyModel:AddRewardsList(item_infos,call_back,title_res,isConvertTitle)
                                    return
                                end
                            end
                            UIHelper.ShowView(UIViewDef.Reward, item_infos, call_back, title_res)
                        end
                    else
                        UIHelper.ShowView(UIViewDef.Reward, item_infos, call_back, title_res)
                    end

                end
            end
        end
    end
end

local variablebinder_type = typeof(Variables.VariableBinder)
local get_component_func = UnityEngine.GameObject.GetComponent

-- 获取UI绑定表
function M.GetUIElemBinder(go)
    local tmpVarBinderCmpt = get_component_func(go, variablebinder_type)
    
    if tmpVarBinderCmpt ~= nil then
        local tmpUIElemsBinder = tmpVarBinderCmpt:GetLuaTable()
        return tmpUIElemsBinder
    end
end

function M.SetEffectQuality(effect_go)
    -- if FunctionUtil.IsNil(effect_go) then
    --     return false
    -- end

    -- local elems_binder = M.GetUIElemBinder(effect_go)
    -- if elems_binder == nil or type(elems_binder.medium) ~= "table" or type(elems_binder.lower) ~= "table" then
    --     return false
    -- end

    -- local quality_lv = DeviceManager.GetGameQualityLv()
    -- if quality_lv ~= EnumDefine.GameQuality.Low
    --         and quality_lv ~= EnumDefine.GameQuality.Medium
    --         and quality_lv ~= EnumDefine.GameQuality.High then
    --     quality_lv = EnumDefine.GameQuality.High
    -- end

    -- if quality_lv == EnumDefine.GameQuality.High then
    --     --高配要还原一下预制体的默认情况。特效默认高配输出
    --     if eff_active_states[effect_go.name] then
    --         --被处理过，还原默认值
    --         for _,node in ipairs(elems_binder.medium) do
    --             if not FunctionUtil.IsNil(node) then
    --                 local flag = eff_active_states[effect_go.name].medium[_]
    --                 if flag ~= nil then
    --                     node:SetActive(flag)
    --                 end
    --             end
    --         end

    --         for _,node in ipairs(elems_binder.lower) do
    --             if not FunctionUtil.IsNil(node) then
    --                 local flag = eff_active_states[effect_go.name].lower[_] 
    --                 if flag ~= nil then
    --                     node:SetActive(flag)
    --                 end
                  
    --             end
    --         end
    --     end
    -- else
    --     if  eff_active_states[effect_go.name] == nil then
    --         eff_active_states[effect_go.name] = {
    --             medium = {},
    --             lower = {}
    --         }

    --         for _,node in ipairs(elems_binder.medium) do
    --             if not FunctionUtil.IsNil(node) then
    --                 local flag = node.activeSelf
    --                 eff_active_states[effect_go.name].medium[_] = flag
    --             end
    --         end

    --         for _,node in ipairs(elems_binder.lower) do
    --             if not FunctionUtil.IsNil(node) then
    --                 local flag = node.activeSelf
    --                 eff_active_states[effect_go.name].lower[_] = flag
    --             end
    --         end
    --     end

    --     for _,node in pairs(elems_binder.medium) do
    --         if not FunctionUtil.IsNil(node) then
    --             node:SetActive(quality_lv ~= EnumDefine.GameQuality.Low)
    --         end
    --     end
    
    --     for _,node in pairs(elems_binder.lower) do
    --         if not FunctionUtil.IsNil(node) then
    --             node:SetActive(true)
    --         end
    --     end
    -- end
    return true
end

local null_color = Color.New(1, 1, 1, 0)
function M.LoadTitle(titleRoot, titleId, uiResLoaderCmptCache)
    if titleRoot == nil then
        return
    end

    if titleId == nil then
        titleId = 0
    end

    --兼容传img的写法
    local titleRootImg = titleRoot:GetComponent("Image")
    if titleRootImg ~= nil then
        titleRootImg.color = null_color
    end

    local titleRootTrans = titleRoot.transform
    local commTitleGo
    local titleBinder
    if titleRootTrans.childCount >= 1 then
        for i = titleRootTrans.childCount - 1,0,-1 do
            local old = titleRootTrans:GetChild(i)
            local oldBinder = M.GetUIElemBinder(old.gameObject)
            if oldBinder ~= nil and oldBinder.titleImg ~= nil and oldBinder.spineRoot ~= nil then
                if commTitleGo == nil then
                    commTitleGo = old.gameObject
                    titleBinder = oldBinder
                else
                    csharp.GameObject.DestroyImmediate(old.gameObject)
                end
            else
                csharp.GameObject.DestroyImmediate(old.gameObject)
            end
        end
    end

    if commTitleGo == nil then
        local prefab
        if uiResLoaderCmptCache ~= nil then
            prefab = uiResLoaderCmptCache:LoadPrefab(EResType.UI, "CommPrefab/CommTitleGo")
        else
            prefab = GameModules.ResMgr:LoadPrefab(EResType.UI, "CommPrefab/CommTitleGo")
        end
        if prefab == nil then
           return
        end
        commTitleGo = FunctionUtil.newObject(prefab,titleRootTrans)
        titleBinder = M.GetUIElemBinder(commTitleGo)
    end

    commTitleGo:SetActive(true)
    commTitleGo.transform.anchoredPosition = Vector2.New(0,0)
    commTitleGo.transform.localScale = Vector3.New(1,1,1)
    if titleBinder == nil then
        return commTitleGo
    end

    local titleCfg = Configuration.title_config[titleId]
    local resourceStatus = titleCfg and titleCfg.resourceStatus or 0
    local spineRoot = titleBinder.spineRoot
    if spineRoot ~= nil and spineRoot.childCount >= 1 then
        for i = spineRoot.childCount - 1,0,-1 do
            local old = spineRoot:GetChild(i)
            csharp.GameObject.DestroyImmediate(old.gameObject)
        end
    end

    if resourceStatus == 1 then
        if titleBinder.titleImg ~= nil then
            titleBinder.titleImg.gameObject:SetActive(false)
        end
        local spineResName = tostring(titleId)
        local spinePrefab
        if uiResLoaderCmptCache ~= nil then
            spinePrefab = uiResLoaderCmptCache:LoadPrefab(EResType.Title, spineResName)
        else
            spinePrefab = GameModules.ResMgr:LoadPrefab(EResType.Title, spineResName)
        end

        if spinePrefab ~= nil and spineRoot ~= nil then
            local spine = FunctionUtil.newObject(spinePrefab,spineRoot)
            spine:SetActive(true)
            spine.transform.anchoredPosition = Vector2.New(0,0)
            spine.transform.localScale = Vector3.New(1,1,1)
        end
    else
        if titleBinder.titleImg ~= nil then
            titleBinder.titleImg.gameObject:SetActive(true)
            if uiResLoaderCmptCache ~= nil then
                titleBinder.titleImg.sprite = uiResLoaderCmptCache:LoadTitle(titleId)
            else
                titleBinder.titleImg.sprite = GameModules.ResMgr:LoadSprite(EResType.Icon_Title, "title_" .. titleId)
            end
            titleBinder.titleImg:SetNativeSize()
        end
    end

    return commTitleGo
end

-- 检查物品是否足够
function M.CheckItemEnough(itemID, itemCount)
    local tmpPlayerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    local tmpItemIDDef = EnumDefine.EItemIDDef
    local tmpHaveCount = 0

    if itemID == tmpItemIDDef.Diamond then
        tmpHaveCount = tmpPlayerModel:GetDiamond()
    elseif itemID == tmpItemIDDef.FreeGold or itemID == tmpItemIDDef.PayGold then
        tmpHaveCount = tmpPlayerModel:GetGoldCoin()
    elseif itemID == tmpItemIDDef.Lottery then
        tmpHaveCount = tmpPlayerModel:GetLottery()
    else
        tmpHaveCount = GameModules.ModelMgr:GetModel(EModelType.Bag):GetItemQuantity(itemID)
    end

    return tmpHaveCount > itemCount
end

function M.CheckConsumeEnough(consume_type, consume_lottery)
    local tmpPlayerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    local virtual_item = const.virtual_item

    local tmpHaveCount = 0
    if consume_type == virtual_item.lottery then
        tmpHaveCount = tmpPlayerModel:GetLottery()
    elseif consume_type == virtual_item.free_gold or consume_type == virtual_item.pay_gold then
        tmpHaveCount = tmpPlayerModel:GetGoldCoin()
    elseif consume_type == virtual_item.diamond then
        tmpHaveCount = tmpPlayerModel:GetDiamond()
    else
        tmpHaveCount = GameModules.ModelMgr:GetModel(EModelType.Bag):GetItemQuantity(consume_type)
    end

    return tmpHaveCount > tmpHaveCount
end

-- 获取当前流程类型
function M.GetCurrProceType()
    return GameModules.ProceMgr:GetCurrProceType()
end

-- 是否在某流程
function M.IsInProce(proceType)
    local tmpCurrProceType = GameModules.ProceMgr:GetCurrProceType()

    return tmpCurrProceType == proceType
end

local VirtualItemIDS
function M.IsVirtualItem(item_id)
    if VirtualItemIDS == nil then
        VirtualItemIDS = {}
        for key, id in pairs(EnumDefine.VirtualItemID) do
            VirtualItemIDS[id] = true
        end
    end

    return VirtualItemIDS[item_id] == true
end

--[[
    是否是装扮类道具
]]
local equip_item_types = {
    [EnumDefine.ItemType.RiichiStick] = true,
    [EnumDefine.ItemType.CardBack] = true,
    [EnumDefine.ItemType.Tablecloth] = true,
    [EnumDefine.ItemType.SpecialEffect] = true,
    [EnumDefine.ItemType.LiZhiEffect] = true,
    [EnumDefine.ItemType.AvatarFrame] = true,
    [EnumDefine.ItemType.PersonalHead] = true,
    [EnumDefine.ItemType.HallBGM] = true,
    [EnumDefine.ItemType.LZBGM] = true,
    [EnumDefine.ItemType.MatchBGM] = true,
    [EnumDefine.ItemType.RankBGM] = true,
    [EnumDefine.ItemType.SceneEffect]  =true,
    [EnumDefine.ItemType.HallBg] = true,
    [EnumDefine.ItemType.CardFace] = true,
    [EnumDefine.ItemType.TableEdge] = true,
    [EnumDefine.ItemType.Gallery] = true,
    [EnumDefine.ItemType.TableHand] = true,
    [EnumDefine.ItemType.TableButtonStyle] = true,
    [EnumDefine.ItemType.ClickEff] = true,
    [EnumDefine.ItemType.Emoji] = true,
    [EnumDefine.ItemType.MingpaiEff] = true,
}

function M.IsEquip(item_type)
    return equip_item_types[item_type]
end


function M.CaptureScreenshot(_type)
    local save_file_name = string.format("riichicity_screenshot-%s.png", DateUtil.PrintCurDate())
    --csharp.ScreenCapture.CaptureScreenshot(save_file_name)
    --local file_path = csharp.Application.persistentDataPath .. "/" .. save_file_name
    csharp.ScreenCaptureComp.CaptureScreen(save_file_name, 1, function(tex)
        if csharp.Application.platform == csharp.RuntimePlatform.WindowsPlayer
         or csharp.Application.isEditor  
         or csharp.Application.platform == csharp.RuntimePlatform.OSXPlayer
         or csharp.Application.platform == csharp.RuntimePlatform.LinuxPlayer then
            CommonHelper.ShowTips(i18NStr.SAVE_PHOTO_SUCCESS_PC_TIP)
        else
            CommonHelper.ShowTips(i18NStr.SAVE_PHOTO_SUCCESS_TIPS)
        end 
        
        --删除截图
        local Directory = System.IO.Directory
        local file_path = csharp.Application.persistentDataPath .. "/" .. save_file_name
        if csharp.Application.platform == csharp.RuntimePlatform.WindowsPlayer
         or csharp.Application.isEditor  
         or csharp.Application.platform == csharp.RuntimePlatform.OSXPlayer
         or csharp.Application.platform == csharp.RuntimePlatform.LinuxPlayer
         then
            --pc保存到一个新的路径
            local streamingAssetsPath = csharp.Application.streamingAssetsPath
            log("streamingAssetsPath %s", streamingAssetsPath)
            local screencapture_dir = string.gsub(streamingAssetsPath, "-", "")
            screencapture_dir = string.gsub(screencapture_dir, "/MahjongJP_Data/StreamingAssets", "")
            screencapture_dir = string.gsub(screencapture_dir, "MahjongJP_Data\\StreamingAssets", "")
            screencapture_dir = screencapture_dir .. "/" .. "ScreenCapture"
            if not Directory.Exists(screencapture_dir) then
                Directory.CreateDirectory(screencapture_dir)
            end
            local new_file_path = screencapture_dir .. "/" .. save_file_name
            csharp.File.Move(file_path, new_file_path)
        else
            if csharp.File.Exists(file_path) then
               csharp.File.Delete(file_path)
            else
                logError("file not exist %s", file_path)
            end
        end
    end)
end

local tag_id_to_res_name = {
    [1] = "icon_crown",
    [2] = "icon_sakura",
    [3] = "icon_sword",
}
function M.SetHeadTag(img, tag, resLoad, is_big)
    if img ~= nil then
        if tag == nil or tag == 0 then
            img.gameObject:SetActive(false)
        else
            img.gameObject:SetActive(true)
            local res_name = tag_id_to_res_name[tag]
            if res_name ~= nil then
                if is_big then
                    res_name = res_name .. "_medium"
                end
                img.sprite = resLoad:LoadSprite(EResType.Icon_HeadTag, res_name)
            end
        end
    end
end

function M.IsHeadTagExist(tag)
    return tag_id_to_res_name[tag] ~= nil
end

function M.GameFlowLog(eventId, param5, param4, param3, param2, param1)
    GameModules.ModelMgr:GetModel(EModelType.GameLog):flowLog(eventId, param5, param4, param3, param2, param1)
end

function M.GameLogEvent(eventId, param)
    GameModules.ModelMgr:GetModel(EModelType.GameLog):logEvent(eventId, param)
end

function M.LogPurchaseEvent()
    local days = GameModules.ModelMgr:GetModel(EModelType.SDK):GetRegisterDays()
    if days <= 1 then
        CommonHelper.AdjustTrackEvent("hkhv8g");
        CommonHelper.FirebaseLogEvent(EnumDefine.LogEventID.in_app_purchase_user_day1);
    end
    if days <= 3 then
        CommonHelper.AdjustTrackEvent("v2msln");
        CommonHelper.FirebaseLogEvent(EnumDefine.LogEventID.in_app_purchase_user_day3);
    end
    if days <= 7 then
        CommonHelper.AdjustTrackEvent("w4ahli");
        CommonHelper.FirebaseLogEvent(EnumDefine.LogEventID.in_app_purchase_user_day7);
    end
end

function M.FirebaseLogEvent( eventId,param,val )
    if Channel.current.ostype == const.os_type.android or Channel.current.ostype == const.os_type.ios then
        csharp.FirebaseAnalytics.LogEvent(eventId, param, val);
    end
end

function M.GameLogShowView(id, is_first)
    GameModules.ModelMgr:GetModel(EModelType.GameLog):logEvent(EnumDefine.LogEventID.ShowView, {id = id, is_first = is_first})
end

function M.GameLogClickBtn(id, position)
    GameModules.ModelMgr:GetModel(EModelType.GameLog):logEvent(EnumDefine.LogEventID.ClickBtn, {id = id, position = position})
end

--需求換了新的邏輯
function M.IsDisplayGrac()
    if AppInfo.Channel == ChannelName.onestore and LocalizationUtil.GetLanguage() == LanguageType.Korean then
        return true;
    end
    if LocalizationUtil.GetLanguage() == LanguageType.Korean and csharp.Application.isMobilePlatform == false then
        return false
    else
        return false
    end
end

function M.IsStoveOrDisplayGrac()
    if AppInfo.Channel == ChannelName.onestore and LocalizationUtil.GetLanguage() == LanguageType.Korean then
        return true;
    end
    if LocalizationUtil.GetLanguage() == LanguageType.Korean and csharp.Application.isMobilePlatform == false then
        return true;
    else
        return false
    end
end


--[[
    检测剪切的信息
]]
function M.CheckClipborad()
    --检测是否有copy友人房信息
    if csharp.Application.isMobilePlatform then
        --安卓平台 java参数有错误， 必须整包更新才能使用
        return
    end
    local clipboard_text = csharp.NativeBridge.GetTextFromClipborad()
    if clipboard_text ~= nil and clipboard_text ~= "" and string.find(clipboard_text, "?room_id=") ~= nil then
        local friend_room_id = string.sub(clipboard_text, -6)
        log("friend_room_id %s", friend_room_id)
        if friend_room_id ~= nil then
            GameModules.ModelMgr:GetModel(EModelType.FriendRoom):enterFriendMatch(friend_room_id)
            --已经消耗掉
            csharp.NativeBridge.CopyTextToClipboard("")
            return true
        end
    end
end

function M.CheckDeepLink()
    if not FunctionUtil.IsLuaNil(Game.absoluteURL) then
        local deep_link_url = Game.absoluteURL
        log("CheckDeepLink deep_link_url %s", deep_link_url)
        if string.find(deep_link_url, "?room_id=") ~= nil then
            local friend_room_id = string.sub(deep_link_url, -6)
            log("CheckDeepLink friend_room_id %s", friend_room_id)
            if friend_room_id ~= nil then
                GameModules.ModelMgr:GetModel(EModelType.FriendRoom):enterFriendMatch(friend_room_id)
                --消耗掉
                Game.absoluteURL = nil
                return true
            end
        end
    end
end

---根据id设置头像框
function M.SetAvatarFrame(frame_id,parent,position,scale)
    --clean
    if frame_id == nil or frame_id == 0 then
        local default_frame_id = 30000 --默认头像框
        frame_id = default_frame_id
    end
    --fix version 版本兼容
    if Configuration.item_config[frame_id] == nil then
        frame_id = 30000
    end
    if parent == nil then
        return
    end

    if parent.childCount >= 1 then
        for i = 0,parent.childCount - 1 do
            local old = parent:GetChild(i)
            csharp.GameObject.DestroyImmediate(old.gameObject)
        end
    end
    local position = position or Vector3.New(0,0,0)
    local scale = scale or Vector3.New(1,1,1)
    local prefab = GameModules.ResMgr:LoadPrefab(EResType.AvatarFrame, tostring(frame_id))
    if prefab == nil then
       return
    end
    local frame = FunctionUtil.newObject(prefab,parent)
    frame:SetActive(true)
    frame.transform.anchoredPosition = position
    frame.transform.localScale = scale
--[[
    if frame_id == 30428 then   ---吸血鬼头像框额外加载状态   此功能太繁琐 砍了，可能会再提起
        if not CommonHelper.IsInGameScene() then
            local VamAvatar   = require "UIView/Avatar/VamAvatar"
            local vamAvatarOutValue = CommonHelper.GetVamAvatarState()
            local ins = VamAvatar.new(frame,30428)
            local frameState
            if frameData and frameData.frameState then
                frameState = frameData.frameState
            else
                frameState = (vamAvatarOutValue-1) * 0.5
            end
            ins:RefreshDisplay(frameState)
            ins:Destroy()
        end
    end]]
    return frame
end

function M.GetVamAvatarState()
    local vamAvatarOutValue = csharp.CryptoPrefs.GetInt("vamavatar_frame_outvalue",2)
    return vamAvatarOutValue
end

--[[
    RECORD_AUDIO
]]
function M.CheckMicroPhonePermission()
    if Channel.current.ostype == const.os_type.android then
        log("CheckMicroPhonePermission")
        return csharp.NativeBridge.CheckPermission("android.permission.RECORD_AUDIO")
    elseif Channel.current.ostype == const.os_type.ios then
        return csharp.NativeBridge.CheckPermission("record")
    else
        return true
    end
end

--[[
    PERMISSION_GRANTED = 0
]]
function M.RequestMicroPhonePermission(cb_fun)
    if Channel.current.ostype == const.os_type.android then
        -- local is_refuse = csharp.NativeBridge.ShouldShowRequestPermissionRationale("android.permission.RECORD_AUDIO")
        -- if is_refuse then
        --     log("RequestMicroPhonePermission is_refuse %s", is_refuse)
        --     CommonHelper.ShowConfirm("打开麦克风，其他玩家才能听到您的发言", function()
        --         csharp.NativeBridge.PhoneJumpToSetting()
        --     end)
        -- else
            
        -- end
        csharp.NativeBridge.RequestPermissions({"android.permission.RECORD_AUDIO"}, const.android_request_code.micro_phone_permission, function(str)
            local data = Json.decode(str)
            if data.requestCode == const.android_request_code.micro_phone_permission then
                if #data.grantResults > 0 and data.grantResults[1] == 0 then
                    if cb_fun ~= nil then
                        cb_fun()
                    end
                end
            end
        end)
        
    elseif Channel.current.ostype == const.os_type.ios then
        --0:未决定， 1:已授权 2:拒绝 3:受约束
        local result = csharp.NativeBridge.IOSCheckPermission("record")
        log("RequestMicroPhonePermission result %s", result)
        if result == 2 then
             CommonHelper.ShowConfirm(i18NStr.MICROPHONE_DEVICE_NON_EXIST, function()
                csharp.NativeBridge.PhoneJumpToSetting()
            end)
        else
            csharp.NativeBridge.RequestPermissions({"record"}, 0, function(str)
                local data = Json.decode(str)
                if data.name == "record" then
                    if data.result == 1 then
                        if cb_fun ~= nil then
                            cb_fun()
                        end
                    end
                end
            end)
        end
        
    end
end

--获取各种BGM
--scene_type 场合
function M.GetBgmRes(item_type,id)
    local default_res = {
        [EnumDefine.ItemType.RankBGM] = EnumDefine.SoundName.BGGame,
        [EnumDefine.ItemType.MatchBGM] = EnumDefine.SoundName.BGMatch,
        [EnumDefine.ItemType.LZBGM] = EnumDefine.SoundName.BGGameLiZhi,
        [EnumDefine.ItemType.HallBGM] = EnumDefine.SoundName.BGLobby
    }
    if id == nil or id == 0 then
        return default_res[item_type]
    end
    local item_cfg = Configuration.item_config[id]
    if item_cfg and item_cfg.res_name ~= "" then
        return item_cfg.res_name
    end
    return default_res[item_type]
end

--[[
    对spine或者某些ui节点 动画进行缩放适配
]]
function M.StrenchUIPlane(obj, scalex, scaley)
    if scalex == nil then
        scalex = 1
    end
    if scaley == nil then
        scaley = 1
    end
    if obj and obj.transform then
        local screenRatio = DeviceManager.GetScreenRatio()
        if screenRatio.x > screenRatio.y then
            obj.transform.localScale = Vector3(screenRatio.x * scalex, screenRatio.x * scalex, 1)
        else
            obj.transform.localScale = Vector3(screenRatio.y * scaley, screenRatio.y * scaley, 1)
        end
    end
end

--是否是各种BGM
function M.IsAnyBGM(item_type)
    local bgm_types = {
        EnumDefine.ItemType.HallBGM,
        EnumDefine.ItemType.RankBGM,
        EnumDefine.ItemType.MatchBGM,
        EnumDefine.ItemType.LZBGM
    }
    for k,v in pairs(bgm_types) do
        if v == item_type then
            return true
        end
    end
    return false
end

--是否是各种BGM
function M.IsAnyGiftBag(item_type)
    local bag_types = {
        EnumDefine.ItemType.GiftBag,
        EnumDefine.ItemType.OptionalGift,
        EnumDefine.ItemType.ProbGiftBag,
    }
    for k,v in pairs(bag_types) do
        if v == item_type then
            return true
        end
    end
    return false
end

function M.OpenReview(logId)
    log("引导弹窗打印： 弹出引导弹窗----")
    local ostype = Channel.current.ostype
    if ostype == const.os_type.android then
        if AppInfo.Channel == "default" then
            --前三天不弹
            if M.GetElapseTimeFromStartUp() > (24 * 3600 * 3) then
                local pingtai = ostype == const.os_type.android and 1 or 0
                CommonHelper.GameFlowLog("rating_popup",logId,pingtai)
                csharp.NativeBridge.OpenReview()
            end
        end
    end
end

--获取开山玩家idx
function M.GetOpenMount(dice1,dice2,player_count)

    local dice = dice1 + dice2
    dice = dice % player_count
    if dice == 0 then
        dice = player_count
    end
    return dice
end

function M.ActivityTaskJump(action)
    return M.TaskJump(action, Configuration.activity_task_jump_config)
end

function M.TaskJump(action, jump_config)
    local is_jump = false
    local isCloseSelf = true
    local task_jump_config = jump_config or Configuration.task_jump_config
    local cfg_item = task_jump_config[action]
    if cfg_item ~= nil and cfg_item.jump ~= "" then
        local player_count
        if cfg_item.jump == "Matching" then
            if cfg_item.jump_param ~= "" then
                player_count = tonumber(cfg_item.jump_param)
            else
                local last_join_stage = GameModules.ModelMgr:GetModel(EModelType.NormalGame):GetLastJoinStageInfo()
                if last_join_stage == nil then
                    player_count = 4
                else
                    player_count = last_join_stage.player_count
                end
            end
            UIHelper.ShowView(UIViewDef[cfg_item.jump], false, player_count)
            is_jump = true
        elseif cfg_item.jump == "Role" then
            local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
            local role_list = playerModel:GetRoleListData()
            local cur_use_role_id = playerModel:GetCurRoleID()
            --第一个可以养成的id
            local first_cultivate_role_id
            local is_use_role_cultivate = false
            if role_list ~= nil and cur_use_role_id ~= nil then
                for k, v in ipairs(role_list) do
                    if v.isOwn and v.cultivateStatus == EnumDefine.CultivateStatus.AbleCultivate then
                        if first_cultivate_role_id == nil then
                            first_cultivate_role_id = v.roleID
                        end
                        if v.roleID == cur_use_role_id then
                            is_use_role_cultivate = true
                            break
                        end
                    end
                end
            end
            if is_use_role_cultivate then
                first_cultivate_role_id = cur_use_role_id
            end
            UIHelper.ShowView(UIViewDef[cfg_item.jump], first_cultivate_role_id)
            is_jump = true
        elseif cfg_item.jump == "Activity" then
            local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
            local param
            if cfg_item.jump_param ~= nil and cfg_item.jump_param ~= "" then
                param = tonumber(cfg_item.jump_param)
                local aim_act = activityModel:GetActivityData(param)
                if aim_act then
                    UIHelper.ShowView(UIViewDef[cfg_item.jump], aim_act)
                    is_jump = true
                end
            end
        elseif cfg_item.jump == "OVTaskPage" then
            local view = UIHelper.FindView(UIViewDef.OVTask)
            local page = 1
            if cfg_item.jump_param ~= nil and cfg_item.jump_param ~= "" then
                page = tonumber(cfg_item.jump_param)
            end
            if view then
                view:SwitchPage(page)
            end
        elseif cfg_item.jump == "MahjongStudyMain" then
            local page = 1
            if cfg_item.jump_param ~= nil and cfg_item.jump_param ~= "" then
                page = tonumber(cfg_item.jump_param)
            end
            if UIHelper.IsViewShow(UIViewDef.MahjongStudyMain) then
                local view = UIHelper.FindView(UIViewDef.MahjongStudyMain)
                view:SwitchPage(page)
            else
                UIHelper.ShowView(UIViewDef.MahjongStudyMain, page)
            end
        else
            local param
            if cfg_item.jump_param ~= nil and cfg_item.jump_param ~= "" then
                param = tonumber(cfg_item.jump_param)
            end
            UIHelper.ShowView(UIViewDef[cfg_item.jump], param)
            is_jump = true
        end
        isCloseSelf = (cfg_item.jumpReturnParam or 0) == 0
    else
        if action == 2011 then
            --活动界面与角色互动，需要各自活动在自己的任务界面处理跳转到当前活动的角色界面
            logError("need process by self,需要自己处理次跳转")
        end
    end

    return is_jump, isCloseSelf
end

function M.JumpBuyItem(item_id, jump_cb)
    if item_id == EnumDefine.ItemID.FangCoupon then
        --一番券
        local title_str = i18NStr.JUMP_BUY_TIP_10001
        CommonHelper.ShowConfirm(title_str, function()
             UIHelper.ShowView(UIViewDef.MoneyBanking, EnumDefine.storeFirst.fangCouponRecharge) 
             if jump_cb ~= nil then
                jump_cb()
             end
        end)
    elseif item_id == EnumDefine.ItemID.OwlCoin then
        local title_str = i18NStr.JUMP_BUY_TIP_10002
        CommonHelper.ShowConfirm(title_str, function()
            UIHelper.ShowView(UIViewDef.MoneyBanking, EnumDefine.storeFirst.owlCoin) 
            if jump_cb ~= nil then
                jump_cb()
             end
        end)
    elseif item_id == EnumDefine.ItemID.RecycleRole then
        local title_str = i18NStr.JUMP_BUY_TIP_10003
        CommonHelper.ShowConfirm(title_str, function()
            UIHelper.ShowView(UIViewDef.Draw) 
            if jump_cb ~= nil then
                jump_cb()
             end
        end)
    elseif item_id == EnumDefine.ItemID.RecycleGift then
        local title_str = i18NStr.JUMP_BUY_TIP_10004
        CommonHelper.ShowConfirm(title_str, function()
            UIHelper.ShowView(UIViewDef.Bagpack, 2) 
            if jump_cb ~= nil then
                jump_cb()
             end
        end)
    elseif item_id == EnumDefine.ItemID.RecycleProp then
        --道具碎片
        local title_str = i18NStr.JUMP_BUY_TIP_10005
        CommonHelper.ShowConfirm(title_str, function()
            UIHelper.ShowView(UIViewDef.Bagpack, 2)
            if jump_cb ~= nil then
                jump_cb()
             end
        end)
    elseif item_id == EnumDefine.ItemID.DrawExchange then
        --丑开兑换币
        local title_str = i18NStr.JUMP_BUY_TIP_10006
        CommonHelper.ShowConfirm(title_str, function()
            UIHelper.ShowView(UIViewDef.Draw)
            if jump_cb ~= nil then
                jump_cb()
             end
        end)
    elseif item_id == EnumDefine.ItemID.Stamp then
        local title_str = i18NStr.JUMP_BUY_TIP_10011
        CommonHelper.ShowConfirm(title_str, function()
            UIHelper.HideView(UIViewDef.Shop)
            UIHelper.HideView(UIViewDef.DrawExchange)
            UIHelper.HideView(UIViewDef.PersonalCenter)
            UIHelper.HideView(UIViewDef.AvatarAndTitle)
            UIHelper.HideView(UIViewDef.Bagpack)
            UIHelper.ShowView(UIViewDef.LeaderBoard, EnumDefine.LeaderBoardMainType.OneFan) 
            if jump_cb ~= nil then
                jump_cb()
             end
        end)
    elseif item_id == EnumDefine.ItemID.TournamentScore then
        local title_str = i18NStr.JUMP_BUY_TIP_10025
        CommonHelper.ShowConfirm(title_str, function()
            --如果是积分商店打开，需要先关闭(积分商店层级比较高)
            UIHelper.HideView(UIViewDef.TournamentShop)
            UIHelper.ShowView(UIViewDef.TournamentOffice) 
            if jump_cb ~= nil then
                jump_cb()
             end
        end)
    elseif item_id == EnumDefine.ItemID.OutfitTokens then
        local title_str = i18NStr.JUMP_BUY_TIP_10026
        CommonHelper.ShowConfirm(title_str, function()
            --如果是积分商店打开，需要先关闭(积分商店层级比较高)
            UIHelper.ShowView(UIViewDef.MoneyBanking, EnumDefine.storeFirst.costumeCouponRecharge) 
            if jump_cb ~= nil then
                jump_cb()
             end
        end)
    elseif item_id == EnumDefine.ItemID.MahjongStudyCoin then
        local title_str = i18NStr.ai_study_credit_earn
        CommonHelper.ShowConfirm(title_str, function()
            UIHelper.ShowView(UIViewDef.MahjongStudyMain)
            if jump_cb ~= nil then
                jump_cb()
             end
        end)
    elseif TableUtil.hadValue(EnumDefine.AwkenOptionalGiftItem, item_id) then
        local title_str = i18NStr.JUMP_BUY_TIP_10028
        CommonHelper.ShowConfirm(title_str, function()
            local bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
            local item_data =  bagpackModel:GetItem(EnumDefine.ItemID.AwkenOptionalGift)
            if item_data and item_data.num > 0 then 
                UIHelper.ShowView(UIViewDef.GiftSelect,item_data)
            else
                if UIHelper.IsViewShow(UIViewDef.Shop) then
                    Event.Brocast(NetEvt.setShopMenu, EnumDefine.storeFirst.exchangeShop, EnumDefine.storeFirst.draw)
                else
                    UIHelper.ShowView(UIViewDef.Shop,EnumDefine.storeFirst.draw)
                end
            end
            if jump_cb ~= nil then
                jump_cb()
            end
        end)
    end
end


--replay (是否循环播放)只对特效有作用
function M.ShowEquiPreview(id,product_info,replay,titleId,avatar_hp_present)

    if id == nil then
        return 
    end
    ---@type ResourceLoadModel
    local resourceLoaderModel = GameModules.ModelMgr:GetModel(EModelType.ResourceLoadModel)
    local TYPE = EnumDefine.ItemType
    local item_config = Configuration.item_config[id]
    if item_config then
        local item_type = item_config.type
        if M.IsAnyBGM(item_type) then
            if resourceLoaderModel:CheckResNeedLoadByItemConfig(item_config,function(success)
                if success then
                    UIHelper.ShowView(UIViewDef.BgmPreview,id,product_info)
                end
            end,true) then
                return;
            end
            UIHelper.ShowView(UIViewDef.BgmPreview,id,product_info)
        elseif item_type == TYPE.HallBg then
            if resourceLoaderModel:CheckResNeedLoadByItemConfig(item_config,function(success)
                if success then
                    UIHelper.ShowView(UIViewDef.HallBgPreview,id,product_info)
                end
            end,true) then
                return;
            end
            UIHelper.ShowView(UIViewDef.HallBgPreview,id,product_info)
        elseif item_type == TYPE.Gallery then
            if resourceLoaderModel:CheckResNeedLoadByItemConfig(item_config,function(success)
                if success then
                    UIHelper.ShowView(UIViewDef.GalleryBgPreview,id,product_info)
                end
            end,true) then
                return;
            end
            UIHelper.ShowView(UIViewDef.GalleryBgPreview,id,product_info)
        elseif item_type == TYPE.TableButtonStyle or item_type == TYPE.CardFace or item_type == TYPE.TableEdge or item_type == TYPE.RiichiStick or item_type == TYPE.SpecialEffect or item_type == TYPE.CardBack or item_type == TYPE.Tablecloth or item_type == TYPE.AvatarFrame or  item_type == TYPE.LiZhiEffect or  item_type == TYPE.TableHand then
            if resourceLoaderModel:CheckResNeedLoadByItemConfig(item_config,function(success)
                if success then
                    UIHelper.ShowView(UIViewDef.TableEquipPreview,id,replay,titleId,avatar_hp_present)
                end
            end,true) then
                return;
            end
            UIHelper.ShowView(UIViewDef.TableEquipPreview,id,replay,titleId,avatar_hp_present)
        elseif item_type == TYPE.SceneEffect then
            UIHelper.ShowView(UIViewDef.HallEffectPreview,id)
        elseif item_type == TYPE.ClickEff then
            UIHelper.ShowView(UIViewDef.ClickEffectPreview,id)
        elseif item_type == TYPE.Emoji then
            UIHelper.ShowView(UIViewDef.TableEquipPreview,id,replay,titleId,avatar_hp_present)
        elseif item_type == TYPE.MingpaiEff then
            UIHelper.ShowView(UIViewDef.TableEquipPreview,id,replay,titleId,avatar_hp_present)
        end
    end
end

--预览类型，主要是用来区分按钮（播放or查看）
function M.CheckPreviewType(item_type)
    if M.IsAnyBGM(item_type) or item_type == EnumDefine.ItemType.SpecialEffect  or item_type == EnumDefine.ItemType.LiZhiEffect or item_type == EnumDefine.ItemType.TableHand or item_type == EnumDefine.ItemType.MingpaiEff then
        return 1
    end
    if item_type == EnumDefine.ItemType.HallBg or item_type == EnumDefine.ItemType.CardFace or item_type == EnumDefine.ItemType.ClickEff
            or item_type == EnumDefine.ItemType.TableEdge or item_type == EnumDefine.ItemType.RiichiStick 
            or item_type == EnumDefine.ItemType.CardBack or item_type == EnumDefine.ItemType.Tablecloth 
            or item_type == EnumDefine.ItemType.Emoji
            or item_type == EnumDefine.ItemType.AvatarFrame or item_type == EnumDefine.ItemType.Gallery or item_type == EnumDefine.ItemType.SceneEffect or item_type == EnumDefine.ItemType.TableButtonStyle
    then
        return 2
    end
    return nil
end

--必杀技预览
function M.ShowSkillPreview(role_id,skin_id,model,logId,isPlayOnce)
    if role_id == nil or skin_id == nil then
        return
    end
    if skin_id == 1001202 or skin_id == 1001203 then
        model = 0
    end
    local spine_res = CommonHelper.GetSkillSpineResName(role_id,skin_id,model)
    if CommonHelper.CheckRoleSpineExist(spine_res,false) then
        UIHelper.ShowView(UIViewDef.SkillPreview,role_id,skin_id,model,logId,isPlayOnce)
    else
        if currnet_load_spine[spine_res] == nil then
            --CommonHelper.ShowTips(i18NStr.Resource_download_state_4);
            ---@type ResourceLoadModel
            local resourceLoadModel = GameModules.ModelMgr:GetModel(EModelType.ResourceLoadModel)
            resourceLoadModel:LoadSpineRes({spine_res},function(state)
                currnet_load_spine[spine_res] = nil;
                if state == true then
                    CommonHelper.ShowSkillPreview(role_id,skin_id,model,logId,isPlayOnce);
                end
            end,true)
            currnet_load_spine[spine_res] = true
        else
            CommonHelper.ShowTips(i18NStr.Resource_download_state_4);
        end
    end
end

--是否是引导中
function M.IsInGuide()
    local proce = GameModules.ProceMgr:GetCurrProce()
    local game = proce and proce.GetGame and proce:GetGame()
    if game then
        local is_guide = game.game_type == EGameType.PlayGuide
        return is_guide
    end
    return false
end

--是否是普通对局
function M.IsInNormalGame()
    local proce = GameModules.ProceMgr:GetCurrProce()
    local game = proce and proce.GetGame and proce:GetGame()
    if game then
        local isInNormalGame = game.game_type == EGameType.Normal
        return isInNormalGame
    end
    return false
end

function M.IsFilter0_99UsdProduct()
    return (CommonHelper.IsOtherPay() and AppInfo.Channel ~= ChannelName.steam) or AppInfo.Channel == ChannelName.stove or AppInfo.Channel == ChannelName.epic
end

--是否有95折扣优惠
function M.Is95Discount( ... )
    local payModel = GameModules.ModelMgr:GetModel(EModelType.Pay);
    if payModel:GetStore92DiscountState() ~= true then
        return false;
    end
    local os_type = Channel.current.ostype
    if AppInfo.Channel == "office" then
        return true;
    end
    
    if os_type ~= const.os_type.android and os_type ~= const.os_type.ios and AppInfo.Channel ~= ChannelName.steam and AppInfo.Channel ~= ChannelName.stove and AppInfo.Channel ~= ChannelName.epic then
        return true
    end
    return false;
end

function M.IsOtherPay()
    local os_type = Channel.current.ostype
    --非google play 
    if os_type == const.os_type.android and AppInfo.Channel ~= ChannelName.default and AppInfo.Channel ~= ChannelName.qooapp and AppInfo.Channel ~= ChannelName.dmm and AppInfo.Channel ~= ChannelName.onestore then
        return true
    end
    --pc的
    if os_type ~= const.os_type.android and os_type ~= const.os_type.ios and AppInfo.Channel ~= ChannelName.stove and AppInfo.Channel ~= ChannelName.epic and AppInfo.Channel ~= ChannelName.dmm then
        return true
    end
    return false
end

function M.AdjustTrackEvent(eventToken)
    local os_type = Channel.current.ostype
    if os_type ~= const.os_type.android and os_type ~= const.os_type.ios then
        return
    end
    log("adjust track event %s", eventToken)
    AdjustAdapter.TrackEvent(eventToken)
end
function M.AdjustTrackEventAddRevenue(eventToken,amount,currency)
    local os_type = Channel.current.ostype
    if os_type ~= const.os_type.android and os_type ~= const.os_type.ios then
        return
    end
    log("adjust track event %s", eventToken)
    AdjustAdapter.TrackEventWithRevenue(eventToken, amount, currency)
end

function M.GetProductPriceInfo( productSKU )
    local payModel = GameModules.ModelMgr:GetModel(EModelType.Pay)
    local product = payModel:GetProductWithID(productSKU)
    local data = {};
    if product ~= nil and CommonHelper.IsOtherPay() == false then
        data.currency = product.metadata.isoCurrencyCode;
        data.amount = LuaUtil.NumToStr(product.metadata.localizedPrice)
    else
        local currency, price = payModel:GetCurCurrency(productSKU)
        local amount = price;
        if currency == EnumDefine.PayCurrency.USD then
            amount = string.format("%.2f", price)
        else
            amount = math.floor(price)
        end
        data.currency = currency;
        data.amount = amount;
    end
    return data;
end

function M.GetCPUName(role_id,empty)
    local name = i18NStr["role_name_" .. role_id];
    if name == nil then
        return "";
    end
    if empty then
        name = name.." ";
    end
    return string.format(i18NStr.FRIEND_ROOM_CPU_NAME, name)
end

function M.GetAIName(mortalModule)

    local aiName=""
    if mortalModule =="a" then
        aiName= "ai_study_challenge_AI_defensive"
    elseif mortalModule =="b" then
        aiName ="ai_study_challenge_AI_balanced"
    elseif mortalModule =="c" then
        aiName ="ai_study_challenge_AI_offensive"
    elseif mortalModule == "4P" or mortalModule == "copilot_3P_half" or  mortalModule == "copilot_3P_east" then
        aiName ="ai_study_challenge_AI_normal"
    end
    local name = i18NStr[aiName];
    if name == nil then
        return "";
    end
    return name;
end

function M.GetPaiPuNickName(player_data)
    if player_data.identity == 1 then
        return CommonHelper.GetCPUName(player_data.roleID)
    else
        return player_data.nickname
    end
end

function M.SetQualitySprite(imgComp,item_cfg,resLoad)

    if imgComp == nil or item_cfg == nil or resLoad == nil then
        return 
    end

    local is_show = item_cfg.type == EnumDefine.ItemType.Gift 
    imgComp.gameObject:SetActive(is_show)
    if is_show then
        imgComp.sprite = resLoad:LoadAtlasSpr("CommonWidget2",item_cfg.frame.."_02")
    end
end

function M.GetLocalNewTagShow(local_key,local_val)
    if local_key == nil or local_key == "" then
        return false
    end
    local state = csharp.PlayerPrefs.GetInt(local_key,0)
    return state ~= local_val
end

function M.SetLocalNewTagState(local_key,local_val)
    if local_key == nil or local_key == "" then
        return
    end
    csharp.PlayerPrefs.SetInt(local_key, local_val)
end

function M.IsBelongExchange(type)
    
    local cfg = {
        EnumDefine.storeFirst.owlCoinExchange,
        EnumDefine.storeFirst.fangCouponExchange,
        EnumDefine.storeFirst.pointsShopExchange,
        EnumDefine.storeFirst.sundryExchange,
        EnumDefine.storeFirst.stampExchange,
    }

    for k,v in pairs(cfg) do
        if v == type then
            return true
        end
    end
    return false
end

--[[
    PC下默认移动到ScreenCapture目录
]]
function M.MoveToScreenCapture(file_path, save_file_name)
    if csharp.Application.platform == csharp.RuntimePlatform.WindowsPlayer
     or csharp.Application.isEditor  
     or csharp.Application.platform == csharp.RuntimePlatform.OSXPlayer
     or csharp.Application.platform == csharp.RuntimePlatform.LinuxPlayer
     then
        local Directory = System.IO.Directory
        --pc保存到一个新的路径
        local streamingAssetsPath = csharp.Application.streamingAssetsPath
        log("streamingAssetsPath %s", streamingAssetsPath)
        local screencapture_dir = string.gsub(streamingAssetsPath, "-", "")
        screencapture_dir = string.gsub(screencapture_dir, "/MahjongJP_Data/StreamingAssets", "")
        screencapture_dir = string.gsub(screencapture_dir, "MahjongJP_Data\\StreamingAssets", "")
        screencapture_dir = screencapture_dir .. "/" .. "ScreenCapture"
        if not Directory.Exists(screencapture_dir) then
            Directory.CreateDirectory(screencapture_dir)
        end
        local new_file_path = screencapture_dir .. "/" .. save_file_name
        csharp.File.Move(file_path, new_file_path)
    end
end

--[[
    移动平台下 保存到相册
]]
function M.MoveToAlubm(file_path)
    if csharp.Application.isMobilePlatform then
        csharp.NativeBridge.SaveToPhotoAlubm(file_path)
    end
end

function M.SaveTexture(texture)
    local save_file_name = string.format("riichicity_screenshot-%s.png", DateUtil.PrintCurDate())
    csharp.Util.SaveTexture2D(texture, save_file_name)
    local save_file_path = csharp.Util.DataPath .. "/" .. save_file_name
    return save_file_path, save_file_name
end

function M.MoveTSaveTexture(file_path, save_file_name)
    if csharp.Application.isMobilePlatform and not csharp.isEditor then
        M.MoveToAlubm(file_path)
    else
        M.MoveToScreenCapture(file_path, save_file_name)
    end
end

--分享文字
function M.LineShareText( content )
    local url = string.format("line://msg/%s/%s", "text", content);
    csharp.Application.OpenURL(url);
end

--[[
--分享图片
imgPath: Application.persistentDataPath + "/demo.png"
]]
function M.LineShareImg( imgPath )
     local url = string.format("line://msg/%s/%s", "image", imgPath);
     csharp.Application.OpenURL(url);--换成自己要分享的图片路径
end

function M.LineShareTexture(texture,callback)
    -- local save_file_path, save_file_name = M.SaveTexture(texture)--Line 新版本 去掉了此功能
    -- local url = string.format("line://msg/%s/%s", "image", save_file_path)
    -- csharp.Application.OpenURL(url)
    NativeShare.Instace:Clear()
    local save_file_name = string.format("riichicity_screenshot-%s.png", DateUtil.PrintCurDate())
    NativeShare.Instace:AddFile(texture, save_file_name)
    if callback ~= nil then
        NativeShare.Instace:SetCallback(callback);
    end
    NativeShare.Instace:Share()
end

function M.TwitterShareTexture(texture, text, callback)
    local useNative = true;
    if csharp.Application.platform == csharp.RuntimePlatform.IPhonePlayer then
        local method = tolua.getmethod(typeof(csharp.Twitter), "ComposeNoSession")
        if method then
            useNative = false;
        end
    end
    print("twitter login useNative", useNative);
    if csharp.Application.platform == csharp.RuntimePlatform.Android or useNative then
        NativeShare.Instace:Clear()
        local save_file_name = string.format("riichicity_screenshot-%s.png", DateUtil.PrintCurDate())
        if csharp.Application.platform == csharp.RuntimePlatform.Android then
            NativeShare.Instace:AddTarget("com.twitter.android");
        end
        NativeShare.Instace:AddFile(texture, save_file_name)
        if callback ~= nil then
            NativeShare.Instace:SetCallback(callback);
        end
        NativeShare.Instace:Share()
    else
        local save_file_path, save_file_name = M.SaveTexture(texture)
        local uri = save_file_path
        csharp.Twitter.Init()
        local session = csharp.Twitter.Session
        if session == nil then
            csharp.Twitter.LogIn(function ( _session )
                csharp.Twitter.Compose(_session, uri, text, nil, callback, nil, nil)
            end,function(error)
                print("twitter login error", error);
                local method = tolua.getmethod(typeof(csharp.Twitter), "ComposeNoSession")
                if method then
                    csharp.Twitter.ComposeNoSession( uri, text, callback, nil, nil)
                end
            end);
        else
            csharp.Twitter.Compose(session, uri, text, nil, callback, nil, nil)
        end
        --M.OpenURL("twitter://post?message=" .. 'test')
    end
end

function M.FacebookShareImg(callback)
    NativeShare.Instace:Clear();
    local save_file_name = string.format("riichicity_screenshot-%s.png", DateUtil.PrintCurDate())
    csharp.ScreenCaptureComp.CaptureScreen(save_file_name, 1, function(texture2D)
        if texture2D ~= nil then
            NativeShare.Instace:AddFile(texture2D,save_file_name);
        end
        -- if content ~= nil then
        --     NativeShare.Instace:SetText(content);
        --     NativeShare.Instace:SetTitle(content);
        -- end
        if callback ~= nil then
            NativeShare.Instace:SetCallback(callback);
        end
        NativeShare.Instace:Share();
    end);
end

function M.FacebookShareTexture(texture, callback)
    NativeShare.Instace:Clear()
    local save_file_name = string.format("riichicity_screenshot-%s.png", DateUtil.PrintCurDate())
    NativeShare.Instace:AddFile(texture, save_file_name)
    if callback ~= nil then
        NativeShare.Instace:SetCallback(callback);
    end
    NativeShare.Instace:Share()
end

--------------------------------------------------------------------
-- Discord 分享
--
-- 调起系统分享面板并优先定位到 Discord App，由玩家在 Discord 自己的界面里
-- 选服务器 / 频道 / 私信。所有玩家可用，不需要授权和服务器权限。
--------------------------------------------------------------------

local DISCORD_ANDROID_PACKAGE = "com.discord"

--- 直接用 NativeShare 走系统分享面板，Android 上尽量 AddTarget 优先跳 Discord。
--- 和 TwitterShareTexture / FacebookShareTexture 是同一套用法。
local function NativeShareToDiscord(texture, text, callback)
    NativeShare.Instace:Clear()
    if text ~= nil and text ~= "" then
        NativeShare.Instace:SetText(text)
    end
    if texture ~= nil then
        local save_file_name = string.format("riichicity_screenshot-%s.png", DateUtil.PrintCurDate())
        NativeShare.Instace:AddFile(texture, save_file_name)
    end
    if csharp.Application.platform == csharp.RuntimePlatform.Android then
        if NativeShare.TargetExists(DISCORD_ANDROID_PACKAGE) then
            NativeShare.Instace:AddTarget(DISCORD_ANDROID_PACKAGE)
        else
            log("NativeShareToDiscord: Discord app not found, falling back to system share sheet.")
        end
    end
    if callback ~= nil then
        NativeShare.Instace:SetCallback(function(result, shareTarget)
            local success = result == NativeShare.ShareResult.Shared
            local message = (shareTarget == nil or shareTarget == "") and tostring(result) or shareTarget
            callback(success, message)
        end)
    end
    NativeShare.Instace:Share()
end

--- Discord App 是否已安装。Android 上用包名探测，其他平台恒为 true（走系统分享面板即可）。
--- callback(installed)
function M.IsDiscordAppAvailable(callback)
    if callback == nil then return end
    local installed = true
    if csharp.Application.platform == csharp.RuntimePlatform.Android then
        installed = NativeShare.TargetExists(DISCORD_ANDROID_PACKAGE)
    end
    callback(installed)
end

--- 把一张贴图分享到 Discord App。texture 传 nil 则只分享文字。
--- callback(success, message)
function M.DiscordShareTexture(texture, text, callback)
    NativeShareToDiscord(texture, text, callback)
end

--- 截当前屏幕后分享到 Discord App。
function M.DiscordShareScreenshot(text, callback)
    local save_file_name = string.format("riichicity_screenshot-%s.png", DateUtil.PrintCurDate())
    csharp.ScreenCaptureComp.CaptureScreen(save_file_name, 1, function(texture2D)
        if texture2D == nil then
            if callback ~= nil then callback(false, "Capture screenshot failed.") end
            return
        end
        NativeShareToDiscord(texture2D, text, callback)
    end)
end

function M.GetResolutions( ... )
    local resolutions = csharp.Screen.resolutions;
    local len = resolutions.Length;
    require 'tolua.reflection';
    tolua.loadassembly('UnityEngine.CoreModule');
    local t = typeof("UnityEngine.Resolution");
    local result = {};
    local firter = {};
    for i=len-1,0,-1 do
        local resolution = resolutions[i];
        local wid_property = tolua.getproperty(t, 'width')
        local hei_property = tolua.getproperty(t, 'height')
        if wid_property ~= nil then
            local wid = wid_property:Get(resolution, nil)
            local hei = hei_property:Get(resolution, nil)
            if firter[wid.."_"..hei] == nil then
                table.insert(result,{width=wid,height=hei});
                firter[wid.."_"..hei] = 1;
            end
        end
    end
    return result;
end

function M.ResizeBuffers(scale)
    local call = function()
        require 'tolua.reflection';
        local t = typeof("UnityEngine.ScalableBufferManager");
        local field = tolua.getmethod(t, 'ResizeBuffers',typeof('System.Single'),typeof('System.Single'))
        field:Call(scale,scale);
        print("ResizeBuffers",scale);
    end
    xpcall_w(call, logError)
end

function M.GetUniqueDeviceId()
    local uid = "";
    if not System.IO.File.Exists(csharp.Application.persistentDataPath .. "/riichi_key.txt") then
        require 'tolua.reflection';
        local t = typeof("System.Guid");
        local field = tolua.getmethod(t, 'NewGuid')
        local _guid = field:Call();
        local _field = tolua.getmethod(t, 'ToString',typeof('System.String'))
        uid = _field:Call(_guid,"N");
        System.IO.File.WriteAllText(csharp.Application.persistentDataPath .. "/riichi_key.txt", uid)
    else
        uid = System.IO.File.ReadAllText(csharp.Application.persistentDataPath .. "/riichi_key.txt")
    end
    return uid
end

function M.GetAndroidUniqueDeviceId()
    local uid = csharp.PlayerPrefs.GetString("tokenID", "");
    if uid == "" then
        local tokenId =  AdjustAdapter.GetAdid();
        if tokenId ~= nil and tokenId ~= "" then
            return tokenId;
        else
            return NativeHelper.GetDeviceId();
        end
    else
        return uid;
    end
    return uid
end

function M.SetUniqueDeviceId(device_id)
    System.IO.File.WriteAllText(csharp.Application.persistentDataPath .. "/riichi_key.txt", device_id)
end

--[[
    MoreMountains.NiceVibrations.HapticTypes.{Selection, Success, Warning, Failure, LightImpact, MediumImpact, HeavyImpact}
]]
-- local vibrations = {
--     MoreMountains.NiceVibrations.HapticTypes.Selection,
--     MoreMountains.NiceVibrations.HapticTypes.Success,
--     MoreMountains.NiceVibrations.HapticTypes.Warning,
--     MoreMountains.NiceVibrations.HapticTypes.Failure,
--     MoreMountains.NiceVibrations.HapticTypes.LightImpact,
--     MoreMountains.NiceVibrations.HapticTypes.MediumImpact,
--     MoreMountains.NiceVibrations.HapticTypes.HeavyImpact,
-- }
function M.VibrateHaptic(_type)
    if _type == nil then
        return
    end
    if csharp.Application.isMobilePlatform and not csharp.isEditor and DeviceManager.IsIpad() ~= true then
       -- MoreMountains.NiceVibrations.MMVibrationManager.Haptic(_type);
    end
end

function M.CheckHasActTypeConfig(activity_type)
    for k,v in pairs(EnumDefine.ActivityType or {}) do
        if v == activity_type then
            return true
        end
    end
    return false
end

--获取spine res name 
function M.GetSpineResName(role_id,skin_id,model)
    local resName = role_id
    if skin_id ~= nil and skin_id ~= 0 then
        resName = skin_id
    end
    --能进行切换形态的角色
    if role_id == EnumDefine.SpecialRole.AURORA then
        if model ~= nil and model ~= 0  then    
            resName = resName.."_"..model
        end
    end
    return resName
end


--获取skill spine res name
function M.GetSkillSpineResName(role_id,skin_id,model)
    local skill_spine_res_name
    if skin_id == 0 then
        skill_spine_res_name = "skill_" .. role_id .. "_0"
    else
        skill_spine_res_name = "skill_" .. skin_id
    end
    --能进行切换形态的角色
    if role_id == EnumDefine.SpecialRole.AURORA then
        if model ~= nil and model ~= 0  then
            skill_spine_res_name = skill_spine_res_name.."_"..model
        end
    end
    return skill_spine_res_name
end

--获取spine 坐标配置文件
function M.GetSpinePosCfgByPanelName(role_id,skin_id,model,panel_name)
    local res_name = M.GetSpineResName(role_id,skin_id,model)
    if res_name then
        local role_show_cfg_item = Configuration.role_show_config["spine_"..res_name]
        if role_show_cfg_item then
            local panel_cfg_item = role_show_cfg_item[panel_name]
            return panel_cfg_item
        end
    end
    return nil
end

function M.GetEmojiUnlockTips(skinId)
    if skinId == 1002403 then
        return i18NStr.ROLE_YUZO_EMOTES_TIPS
    elseif skinId == 1003502 then
        return i18NStr.skin_source_mask
    elseif skinId == 1004102 then
        return i18NStr.ROLE_TWINS_EMOTES_TIPS
    elseif skinId == 1004802 then
        return i18NStr.ROLE_Vielle_EMOTES_TIPS
    elseif skinId == 1005702 then
        return i18NStr.ROLE_YAYOI_EMOTES_TIPS
    elseif skinId == 1006602 then
        return i18NStr.ROLE_Rukia_EMOTES_LOCK_TIPS
    elseif skinId == 2001402 then
        return i18NStr.ROLE_Kaiji_EMOTES_LOCK_TIPS
    else
        return i18NStr.CHARACTER_PROFILE_INTRODUCTION_EMOTES_LIMITED
    end
end

function M.GetSoundContentName(role_id,skin_id,model,audio_name)
    ---由于装饰品改动雀士区分了对局内外，但是现要求龙女的称呼不区分对局内外，故在此多做一层判断
    if role_id == EnumDefine.SpecialRole.LongGirl then
        ---@type PlayerModel
        local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
        local curLongGirlInfo = playerModel:GetRoleInfoById(role_id)
        if curLongGirlInfo and curLongGirlInfo.model and curLongGirlInfo.isOwn then
            model = curLongGirlInfo.model
        end
    end
    skin_id = skin_id or 0
    audio_name = tostring(audio_name)
    local sound_cfg = Configuration.special_sound_config
    local str = ""
    if role_id == EnumDefine.SpecialRole.AURORA and model == EnumDefine.RoleModel.Black then  --吸血鬼
        local role_sound_cfg = sound_cfg[role_id].modelDef
        if role_sound_cfg[audio_name] then
            str = string.format("sound_content_%s_%s", role_id, audio_name).."_1"
        else
            str = string.format("sound_content_%s_%s", role_id, audio_name)
        end
    elseif role_id == EnumDefine.SpecialRole.LongGirl then  --龙女
        local suffix = "_normal"
        local role_sound_cfg = sound_cfg[role_id].callDef or {}
        local skin_sound_cfg = role_sound_cfg[skin_id]
        if skin_sound_cfg[audio_name] then
            suffix = model == EnumDefine.RoleModel.Father and "_father" or "_mother"
        end
        if skin_id == 0 then
            str = string.format("sound_content_%s_%s_loli", role_id, audio_name)
        elseif skin_id == 1002401 or skin_id == 1002402 then
            str = string.format("sound_content_%s_%s_girl", role_id, audio_name)
        elseif skin_id == 1002404 then
            str = string.format("sound_content_%s_%s_loli", role_id, audio_name)
        else
            str = string.format("sound_content_%s_%s_lady", role_id, audio_name)
        end
        str = str..suffix

    elseif role_id == EnumDefine.SpecialRole.RuYueLiSha then
        local suffix = ""
        local role_sound_cfg = sound_cfg[role_id].skinDef or {}
        local skin_sound_cfg = role_sound_cfg[skin_id]
        if skin_sound_cfg and skin_sound_cfg[audio_name] then
            suffix = "_limbo"
        end
        str = string.format("sound_content_%s_%s%s", role_id, audio_name,suffix)
    elseif role_id == EnumDefine.SpecialRole.Gemini then
        if skin_id == 1004102 then
            str = string.format("sound_content_%s_%s", skin_id, audio_name)
        else
            str = string.format("sound_content_%s_%s", role_id, audio_name)
        end
    elseif role_id == EnumDefine.SpecialRole.WeiLe then
        if skin_id == 1004802 then
            str = string.format("sound_content_%s_%s", skin_id, audio_name)
        else
            str = string.format("sound_content_%s_%s", role_id, audio_name)
        end
    elseif role_id == EnumDefine.SpecialRole.LuoQiYa then
        if skin_id == 1006602 then
            str = string.format("sound_content_%s_%s", skin_id, audio_name)
        else
            str = string.format("sound_content_%s_%s", role_id, audio_name)
        end
    elseif role_id == EnumDefine.SpecialRole.MiXiao then
        if skin_id == 1005702 then
            str = string.format("sound_content_%s_%s", skin_id, audio_name)
        else
            local contentStr = model == 0 and "sound_content_%s_%s_Yayoi" or "sound_content_%s_%s_Hatsubaki"
            str = string.format(contentStr, role_id, audio_name)
        end
    else --一般角色
        str = string.format("sound_content_%s_%s", role_id, audio_name)
    end
    return str
end

---使用分割符分割数字
---ex: SplitNumberByChar(1234567.101,3,",") => 1,234,567.101
function M.SplitNumberByChar(num,space,split_char)
    if split_char == "." then
        return
    end
    local strs = string.split(tostring(num), ".")
    local new_str = strs[1]
    local tb = {}
    for char in string.gmatch(new_str,"[%z\1-\127\194-\244][\128-\191]*") do
        table.insert(tb,char)
    end
    local idx = 0
    local res = ""
    for i = #tb, 1,-1 do
        if idx >= space then
            res = res..split_char..tb[i]
            idx = 1
        else
            res = res..tb[i]
            idx = idx + 1 
        end
    end
    res = string.reverse(res)
    res = res .. (#strs > 1 and ("."..strs[2]) or "")
    return res
end

---是否在对局中
function M.IsInGameScene()
    local curProceType = GameModules.ProceMgr.readyProce;
    if curProceType == nil or curProceType == EProceStateType.Login
            or curProceType == EProceStateType.Hall or curProceType == EProceStateType.Lottery or curProceType == EProceStateType.Guide then--局外
        return false
    end
    return true
end


--获取游戏名（exp: 三人-东风.....）
function M.GetGameName(data)
    if data == nil then
        return 
    end
    if data.gameMode == EnumDefine.GameModeType.Bleed then
        return  string.format("%s-%s",i18NStr.MATCHING_VIEW_PLYAER_4,i18NStr.Casual_Game_Fury_Waves or "")
    elseif data.gameMode == EnumDefine.GameModeType.Hidden then
        return string.format("%s-%s-%s",i18NStr.RANK_3Players2,i18NStr.Tiles_12_name,i18NStr.TOURNAMENT_CREATE_ROUND_2)
    elseif data.gameMode == EnumDefine.GameModeType.AK2P then
        return string.format("%s-%s",i18NStr.MATCHING_VIEW_PLYAER_2,i18NStr.act_ak_2p_gamename)
    elseif data.gamePlay == EnumDefine.GamePlayType.TaiWanRank then
        local gameName = string.format("%s-%s (%s)",i18NStr.MATCHING_VIEW_PLYAER_4, i18NStr.TAI_MAHJONG_NAME, i18NStr.LOG_VIEW_TAB_NAME_2)     
        return gameName
    elseif data.gameMode == EnumDefine.GameModeType.Seventeen then
        local playerCountName
        if data.playerCount == 3 then
            playerCountName = i18NStr["MATCHING_VIEW_PLYAER_" .. data.playerCount]
        else
            playerCountName = i18NStr["MATCHING_VIEW_PLYAER_" .. data.playerCount]
        end
        local lan = LocalizationUtil.GetLanguage()
        local str = lan == LanguageType.English and "%s- %s" or "%s-%s"
        return string.format(str, playerCountName, i18NStr.Casual_Game_Seventeen_Steps)
    elseif  data.gamePlay == EnumDefine.GamePlayType.YouYou then
        local playerCountName = i18NStr["MATCHING_VIEW_PLYAER_" .. data.playerCount]
        local game_name = i18NStr.CHILL_MAHJONG_PLAY_MODE or ""
        local round_name = i18NStr["RULE_ROUND_" .. data.round]
        return  string.format("%s-%s-%s",playerCountName,round_name,game_name) 
    elseif data.playerCount == 2 then
        local lan = LocalizationUtil.GetLanguage()
        local str = lan == LanguageType.English and "%s- %s" or "%s-%s"
        return string.format(str,i18NStr.MATCHING_VIEW_PLYAER_2,i18NStr.FRIEND_ROOM_CREATE_CHINITSU)
    elseif data.gamePlay == EnumDefine.GamePlayType.Match then
        if data.period == 2 then--大奖赛
            if data.matchStage == data.stageNum then--决赛
                return i18NStr.GRAND_PRIX_SCHEDULE_STATE_3;
            elseif data.matchStage == data.stageNum - 1 then--半决赛
                return i18NStr.GRAND_PRIX_SCHEDULE_STATE_2;
            else
                return string.format(i18NStr.GRAND_PRIX_SCHEDULE_STATE_1,data.matchStage)
            end
        else
            local roundName = i18NStr["MATCHING_VIEW_ROUND_" .. data.round]
            local playerCountName
            if data.playerCount == 3 then
                playerCountName = i18NStr["MATCHING_VIEW_PLYAER_" .. data.playerCount]
            else
                playerCountName = i18NStr["MATCHING_VIEW_PLYAER_" .. data.playerCount]
            end
            return string.format("%s-%s",playerCountName, roundName)
        end
    elseif data.gamePlay == EnumDefine.GamePlayType.DirectiveWar or data.gameMode == EnumDefine.GameModeType.DirectiveWar then
        --指令战
        local name_str = string.format("%s-%s",i18NStr.MATCHING_VIEW_PLYAER_4,i18NStr.activity_afterschool_title_002)
        return name_str

    elseif data.gameMode == EnumDefine.GameModeType.TaiWan then
        --台麻
        local name_str =i18NStr.TAI_MAHJONG_FRIEND_1
        return name_str
    elseif data.gamePlay ==EnumDefine.GamePlayType.AIChallenge then
        return i18NStr["ai_study_challenge"]
    elseif data.gamePlay == EnumDefine.GamePlayType.MahjongStudy then
        
        local count = i18NStr["MATCHING_VIEW_PLYAER_"..data.playerCount]

        local diff_level = {
            [1] = i18NStr.ai_study_academy_training_easy,
            [2] = i18NStr.ai_study_academy_training_normal,
            [3] = i18NStr.ai_study_academy_training_hard
        }
        local diff = diff_level[data.practiceLevel]
        local game_name = i18NStr.ai_study_academy_training_short
        local round_name = i18NStr["RULE_ROUND_" .. data.round]
        local lan = LocalizationUtil.GetLanguage()
        local str = lan == LanguageType.English and "%s- %s %s - %s" or "%s-%s%s-%s"
        local name_str = string.format(str,count,round_name,game_name,diff)
        return name_str
    else
        local stageName
        if data.stageType == 0 then
            stageName = ""
        else
            stageName = i18NStr["MATCHING_VIEW_STATE_TYPE_" .. data.stageType]
        end
        local roundName = i18NStr["MATCHING_VIEW_ROUND_" .. data.round]
        local playerCountName
        if data.playerCount == 3 then
            playerCountName = i18NStr["MATCHING_VIEW_PLYAER_" .. data.playerCount]
        else
            playerCountName = i18NStr["MATCHING_VIEW_PLYAER_" .. data.playerCount]
        end

        local format_str = "%s-%s-%s"
        if stageName == "" then
            format_str = "%s-%s%s"
        end
        return string.format(format_str,playerCountName, stageName, roundName)
    end
end

function M.FormatNumber(number)
    if number == nil then
        return 0;
    end
    local isNegative = false
    local number = tonumber(number)
    if number < 0 then
        isNegative = true
        number = math.abs(number)
    end
    number = tostring(number);
    local format = 3;
    local len = string.len(number);
    local startIndex = len;
    local curIndex = startIndex;
    local res = "";
    while startIndex > 0 do
        curIndex = startIndex - format;
        startIndex = curIndex;
        local val = "";
        if curIndex > 0 then
            val = string.sub(number,startIndex+1,startIndex+format);
            val = ","..val;
        else
            val = string.sub(number,1,format+curIndex);
        end
        res = val..res;
    end
    if isNegative then
        res = "-"..res
    end
    return res;
end

--是否处于观战窗口
function M.IsWatchingWindow( ... )
    local proce = GameModules.ProceMgr:GetCurrProce()
    if proce ~= nil and proce.options ~= nil then
        return proce.options.isTinyWatch
    end
    return false
end

--完成某个查看任务
function M.SetTaskViewAction(action)
    GameModules.ModelMgr:GetModel(EModelType.Task):viewAction(action)
end

function M.GetEncryptStr(str)
    local len = string.len(str)
    if (len % 2) ~= 0 then
        len = len + 1
    end
    local new_str = ""
    for i = 1, len, 2 do
        new_str = new_str .. string.sub(str, i, i)
    end
    local md5str = csharp.Util.md5(new_str)
    return str .. string.sub(md5str, 1, 6)
end

function M.GetEncrypAlltStr(str)
    local content = str.."_dal%2026%";
    local md5str = csharp.Util.md5(content)
    return str .. "_"..md5str
end

function M.IsOneRoundFight(room_data)
    if room_data ~= nil then
        return
    end
    return false
end

function M.ShowNewItemTips(itemID,pos,num,expiredAt,fromId)
    local itemCfg = Configuration.item_config[itemID]
    if itemCfg and itemCfg.isNewTips == 2 then
        UIHelper.ShowView(UIViewDef.NewItemDetail, {itemID = itemID},fromId)
    else
        UIHelper.ShowView(UIViewDef.ItemTips, {itemID = itemID, num = num == nil and 1 or num, expiredAt = expiredAt}, pos)
    end
end

function M.GetRoleDefaultNickName(roleId, skinId, model)
    if skinId == 1004102 or skinId == 1005702 then
        return i18NStr["role_name_" .. skinId]
    else
        return i18NStr["role_name_" .. roleId]
    end
end

--主界面对话框用的接口
function M.GetRoleDefaultNickNameHallMain(roleId, skinId, model)
    if skinId == 1004102 or skinId == 1005702 then
        return i18NStr["role_name_" .. skinId]
    else
        if roleId == EnumDefine.SpecialRole.MiXiao then
            if model == 1 then
                return i18NStr["role_name_" .. roleId.."001"]
            else
                return i18NStr["role_name_" .. roleId]
            end
        else
            return i18NStr["role_name_" .. roleId]
        end
    end
end

--根据主播模式设置，返回玩家昵称
function M.GetPlayerNickName(live_type,uid,origin_nick_name,role_id,identity,mortalModule,skin_id,robot_level,model)
    if live_type == nil or uid == nil or origin_nick_name == nil or role_id == nil then
        logError("some params is nill!!!")
        return ""
    end
    --CPU?
    if identity == 1 then
        if robot_level == nil or robot_level == 0 then
            return CommonHelper.GetCPUName(role_id)
        else
            local level_names = {
                [1] = i18NStr.ai_study_academy_training_easy,
                [2] = i18NStr.ai_study_academy_training_normal,
                [3] = i18NStr.ai_study_academy_training_hard
            }
            return string.format("CPU (%s)",level_names[robot_level])
        end
    end

    --AI 机器人
    if identity ==2 then
        return CommonHelper.GetAIName(mortalModule)
    end
    --自己?
    local my_user_id = GameModules.ModelMgr:GetModel(EModelType.Login):GetUserID()
    if uid == my_user_id then
        return origin_nick_name
    end
    --开启主播模式?
    local settingModel = GameModules.ModelMgr:GetModel(EModelType.SettingModel)
    local is_open_live_model = settingModel:GetIsOpenLiveModel()
    if not is_open_live_model then
        return origin_nick_name
    end
    --当前设置开启?
    local cur_set_open = settingModel:GetLiveModelSettingState(live_type)
    if not cur_set_open then
        return origin_nick_name
    end
    return CommonHelper.GetRoleDefaultNickName(role_id, skin_id,model)
end

--根据主播模式设置，返回玩家昵称Ex
function M.GetPlayerNickNameEx(live_type,player_data,identity,mortalModule,robotlevel)
    if player_data == nil then
        logError("params: player_data is nill!!!")
        return ""
    end

    local user_id = player_data.userID or player_data.userId or player_data.user_id or player_data.leaderId
    local nick_name = player_data.nickname or player_data.nickName or player_data.nick_name
    local role_id = player_data.roleID or player_data.roleId or player_data.role_id
    local identity = player_data.identity or identity
    local skin_id = player_data.skinID or player_data.skinId or player_data.skin_id
    local model = player_data.model or 0
    local mortal_module = mortalModule
    local robot_level = robotlevel or player_data.robot_level or player_data.robotLevel
    if mortal_module ==nil then
        if player_data.mortal_module ~= nil then
            mortal_module=player_data.mortal_module
        else
            mortal_module=player_data.mortalModule
        end
    end
    local res = CommonHelper.GetPlayerNickName(live_type,user_id,nick_name,role_id,identity,mortal_module,skin_id,robot_level,model)
    return res
end

--购买造型增加未拥有雀士二次确认弹窗
function M.BuySkinCheck(skinID, buyCallback, param)    
    local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    if playerModel:IsOwnRoleBySkinID(skinID) then --已拥有雀士
        buyCallback(param)
        return
    end
    --二次确认弹窗
    local content = string.format(i18NStr.CHARATER_BUY_DOUBLECHECK_POPUP_1, i18NStr["skin_name_"..skinID])
    content = content .. "\n" .. i18NStr.CHARATER_BUY_DOUBLECHECK_POPUP_2
    CommonHelper.GameFlowLog("shop2_outfit_notown_popup_display",skinID)
    CommonHelper.ShowConfirm(content, function()
        CommonHelper.GameFlowLog("shop2_outfit_notown_popup_yes_click",skinID)
        buyCallback(param)
    end)
end

--播放剧情by配置
function M.PlayStoryByConfig(story_cfg,call_back,replay_hall_bgm,delay_close_and_call,showLoading)
    if story_cfg then

        local needLoad,spines,bases = M.CheckStoryResNeedLoad(story_cfg)
        if needLoad then
            UIHelper.ShowView(UIViewDef.CommonStoryResourceLoading,spines,bases,function()
                UIHelper.ShowView(UIViewDef.StoryInterpretation,story_cfg,call_back,replay_hall_bgm,delay_close_and_call)
            end,showLoading)
        else
            UIHelper.ShowView(UIViewDef.StoryInterpretation,story_cfg,call_back,replay_hall_bgm,delay_close_and_call)
        end
    end
end

function M.GetStoryNameByFileName(file_name)
    local story_cfg = Configuration.GetStoryConfig(file_name)
    if story_cfg then
        local lan_code = "null"
        local lan = LocalizationUtil.GetLanguage()
        if lan == LanguageType.English then
            lan_code = "en"
        end
        if lan == LanguageType.ChineseSimplified then
            lan_code = "chs"
        end

        if lan == LanguageType.ChineseTraditional then
            lan_code = "cn"
        end

        if lan == LanguageType.Korean then
            lan_code = "ko"
        end
        if story_cfg.lan_set and story_cfg.lan_set[lan_code] then
            file_name = file_name.."_"..lan_code
        end
    end
    return file_name;
end

--播放剧情by文件名
function M.PlayStoryByFileName(file_name,call_back,replay_hall_bgm,delay_close_and_call,showLoading)
    local story_cfg = Configuration.GetStoryConfig(file_name)
    if story_cfg then

        local lan_code = "null"
        local lan = LocalizationUtil.GetLanguage()
        if lan == LanguageType.English then
            lan_code = "en"
        end
        if lan == LanguageType.ChineseSimplified then
            lan_code = "chs"
        end

        if lan == LanguageType.ChineseTraditional then
            lan_code = "cn"
        end

        if lan == LanguageType.Korean then
            lan_code = "ko"
        end
        if story_cfg.lan_set and story_cfg.lan_set[lan_code] then
            local lan_file_name = file_name.."_"..lan_code
            story_cfg = Configuration.GetStoryConfig(lan_file_name)
        end

        local needLoad,spines,bases = M.CheckStoryResNeedLoad(story_cfg)
        if needLoad then
            UIHelper.ShowView(UIViewDef.CommonStoryResourceLoading,spines,bases,function()
                UIHelper.ShowView(UIViewDef.StoryInterpretation,story_cfg,call_back,replay_hall_bgm,delay_close_and_call)
            end,showLoading)
        else
            UIHelper.ShowView(UIViewDef.StoryInterpretation,story_cfg,call_back,replay_hall_bgm,delay_close_and_call)
        end
    end
end

function M.GetRealResNameOnRoom(resType,resName)
    ---@type ResourceLoadModel
    local resourceLoadModel = GameModules.ModelMgr:GetModel(EModelType.ResourceLoadModel)
    if resType == EnumDefine.ItemType.RiichiStick then
        if not resourceLoadModel:IsExistRes(EResType.Room,resName) then
            logError("riichi_bang not exist %s ",resName)
            resName = 13001;
        end
    end
    return resName;
end

function M.CheckStoryResNeedLoadAtList(storyFiles)
    local cfgs = {};
    local needLoad=false;
    local spines = {};
    local bases = {};
    for i, v in pairs(storyFiles) do
        local story_name = CommonHelper.GetStoryNameByFileName(v);
        local story_cfg = Configuration.GetStoryConfig(story_name);
        if story_cfg then
            local _needLoad,_spines,_bases = M.CheckStoryResNeedLoad(story_cfg)
            if _needLoad then
                needLoad = true;
                if #_spines > 0 then
                    table.move(_spines,1,#_spines,#spines+1,spines)
                end
                if #_bases > 0 then
                    table.move(_bases,1,#_bases,#bases+1,bases)
                end
            end
        end
    end
    return needLoad,spines,bases;
end

function M.CheckStoryResNeedLoad(story_cfg)
    if M.CanPreloadSpine() == false then
        return false;
    end
    ---@type ResourceLoadModel
    local resourceLoadModel = GameModules.ModelMgr:GetModel(EModelType.ResourceLoadModel)
    local ids = M.GetStoryUsedSpineIds(story_cfg)
    local baseRess = M.GetStoryResList(story_cfg)
    local loadSpine = false;
    if resourceLoadModel:CheckNeedLoadSpines(ids) then
        loadSpine = true;
    end
    local baseResList = {};
    local bundleName;
    for i, v in pairs(baseRess) do
        for _, role in pairs(v.list) do
            bundleName = string.lower(v.folder.."_"..role);
            if v.folder == EResType.StoryRole then
                if resourceLoadModel:CheckResNeedLoad(bundleName) then
                    table.insert(baseResList,bundleName)
                end
                local res_list = FunctionUtil.GetSortedDependencies(bundleName)
                local count = res_list.Length;
                for j = 0, count-1 do
                    local sub_res = res_list[j];
                    local patternRes = string.match(sub_res,"^storyroleposter_(.+)$")
                    if patternRes and resourceLoadModel:CheckResNeedLoad(sub_res) then
                        table.insert(baseResList,sub_res)
                    end
                end
            elseif v.folder == EResType.StoryImg then
                if resourceLoadModel:CheckResNeedLoad(bundleName) then
                    table.insert(baseResList,bundleName)
                end
            end
        end
    end
    if #ids > 0 then--角色的音效也需要
        for i, v in pairs(ids) do
            local roleId = tonumber(v);
            if Configuration.role_config[roleId] then
                local audioName = SoundManager.GetRoleAudioPathAndName(roleId,0,0,v);
                bundleName = string.lower(EResType.Audios.."_"..audioName);
                if resourceLoadModel:CheckResNeedLoad(bundleName) then
                    table.insert(baseResList,bundleName)
                end
            end
        end
    end
    return (loadSpine or #baseResList>0),(loadSpine and ids or {}),baseResList;
end

--获取剧情使用到的spine资源 ids
function M.GetStoryUsedSpineIds(story_cfg)
    local ids = {}
    local dis_include = {}

    if story_cfg then
        for k,v in pairs(story_cfg or {}) do
            if type(v) == "table" then
                for _, item in pairs(v or {}) do
                    if type(item) == "table" then
                        if item.skin_id then
                            if Configuration.role_skin_config[item.skin_id] then
                                ids[item.skin_id] = true
                                ids[item.role_id] = true
                            end
                        end
                        if item.role then
                            if Configuration.role_config[item.role] then
                                ids[item.role] = true
                            end
                        end
                        if item.role_id and (item.skin_id == nil or item.skin_id == 0) then
                            if Configuration.role_config[item.role_id] then
                                ids[item.role_id] = true
                            end
                        end
                    end
                end
            end
        end
    end
    
    local res = {}
    for k,v in pairs(ids or {}) do
        if not dis_include[k] then
            table.insert(res,tostring(k))
        end
    end

    return res
end

function M.keepDecimalTest(num, n)
    if type(num) ~= "number" then
        return num
    end
    if num - math.ceil(num) == 0 then
        return math.ceil(num)
    end
    n = n or 2
    if num < 0 then
        return -(math.abs(num) - math.abs(num) % 0.1 ^ n)
    else
        return num - num % 0.1 ^ n
    end
end

function M.IsSpecialPackOpen(specialPackType)
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local special_pack = activityModel:GetSpecialPackByType(EnumDefine.SpecialPackType.NewPoolGift)
    local has = special_pack ~= nil
    return has
end

function M.IsSpecialPackBuy(specialPackType)
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local special_pack = activityModel:GetSpecialPackByType(EnumDefine.SpecialPackType.NewPoolGift)
    local has = special_pack ~= nil
    local isBuy = special_pack and special_pack.state == 2
    return isBuy
end

function M.SortFanList(list)
    table.sort(list,function(a,b)
        local fang_typea = EMjFangSort[a.fang_type] or 1000
        local fang_typeb = EMjFangSort[b.fang_type] or 1000

        if fang_typea == fang_typeb then
            return false
        else
            return fang_typea < fang_typeb
        end
    end)
end

function M.RendertextureToTexture2D(renderTexture)
    require 'tolua.reflection'
    tolua.loadassembly('UnityEngine.CoreModule');
    local t = typeof("UnityEngine.TextureFormat");
    local instance = tolua.createinstance( t )
    local enumField = tolua.getfield(t,"RGBA32")
    local enum = enumField:Get(instance)

    local width = renderTexture.width;
    local height = renderTexture.height;
    local texture2D = UnityEngine.Texture2D.New(width, height, enum, false);

    UnityEngine.RenderTexture.active = renderTexture;
    texture2D:ReadPixels(UnityEngine.Rect.New(0, 0, width, height), 0, 0);
    texture2D:Apply();
    return texture2D;
end


function M.RendertextureToTexture2D2(texture)
    require 'tolua.reflection'
    tolua.loadassembly('UnityEngine.CoreModule');
    local t = typeof("UnityEngine.TextureFormat");
    local instance = tolua.createinstance( t )
    local enumField = tolua.getfield(t,"RGBA32")
    local enum = enumField:Get(instance)

    local width = texture.width;
    local height = texture.height;
    local texture2D = UnityEngine.Texture2D.New(width, height, enum, false);

    local currentRT = UnityEngine.RenderTexture.active;
    local renderTexture = UnityEngine.RenderTexture.GetTemporary(texture.width, texture.height, 32)

    tolua.loadassembly('Assembly-CSharp');
    local Graphics = typeof('UnityEngine.Graphics')
    local Blit = tolua.getmethod(Graphics, 'Blit',typeof('UnityEngine.Texture'),typeof('UnityEngine.RenderTexture'));
    Blit:Call(texture, renderTexture)

    UnityEngine.RenderTexture.active = renderTexture;
    texture2D:ReadPixels(UnityEngine.Rect.New(0, 0, renderTexture.width, renderTexture.height), 0, 0);
    texture2D:Apply();

    UnityEngine.RenderTexture.active = currentRT;
    UnityEngine.RenderTexture.ReleaseTemporary(renderTexture);

    return texture2D;
end

function M.JumpSpecialPackGift(specialPackType)
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local pack_data = activityModel:GetSpecialPackByType(specialPackType)
    if pack_data then
        UIHelper.ShowView(UIViewDef.SpecialPack,false,specialPackType)
    end
end

function M.ActivityIdToActivityType(activityId)
    return activityId and math.floor(activityId / 1000)
end

function M.CheckRoleSpineExist(resName,nowLoad)
    if CommonHelper.CanPreloadSpine() == false then
        return true;
    end
    ---@type ResourceLoadModel
    local resourceLoadModel = GameModules.ModelMgr:GetModel(EModelType.ResourceLoadModel)
    local needLoad = resourceLoadModel:CheckRoleSpineExist(resName,nowLoad);
    return needLoad;
end

function M.CanPreloadSpine()
    if not AppInfo.UpdateMode or not AppInfo.UpdateCheck then
        return false;
    end
    return true;
end

function M.CaptureWithUICamera()
    GameModules.UIMgr:HideClickEffect()
    local uiCamera = GameModules.UIMgr:GetCamera()
    return csharp.ScreenCaptureComp.CaptureWithCamera(uiCamera, DeviceManager.GetScreenWidth(), DeviceManager.GetScreenHeight())
end

function M.ShowItemTips(go, itemId, category, num)
    if category == EnumDefine.Category.Title then
        UIHelper.ShowView(UIViewDef.TitleTipsPanel, itemId, go.transform.position)
    else
        UIHelper.ShowView(UIViewDef.ItemTips, {itemID = itemId, num = num or 1}, go.transform.position)
    end
end

function M.OpenURL(URL)
    local method = tolua.getmethod(typeof(csharp.NativeBridge), "OpenUrl")
    if method then
        csharp.NativeBridge.OpenUrl(URL);
    else
        if csharp.Application.platform == csharp.RuntimePlatform.IPhonePlayer then
            local version = UnityEngine.SystemInfo.operatingSystem
            local major, minor, patch = string.match(version, "(%d+)%.(%d+)%.(%d+)")
            if major ~= nil and tonumber(major) >= 18 then
                CommonHelper.ShowTips(i18NStr.Contact_Join_Group_Tips)
                csharp.NativeBridge.CopyTextToClipboard(URL)
                csharp.Application.OpenURL(URL);
            else
                csharp.Application.OpenURL(URL);
            end
        else
            csharp.Application.OpenURL(URL);
        end
    end
end

function M.PlayTiPaiAudio()
    local tag = GameParam.TiPaiAudioTag;
    local audioName = "se_click_pai_"..tag;
    SoundManager.Play(audioName, SoundType.UI)
end

--是否是特別的形態
function M.IsNotMultModel(skin_id)
    if skin_id == 1001202 or skin_id == 1001203 then
        return true
    end
    return false
end


function M.OnActivityEnd(params)
    if params == nil then
        return
    end
    --活动已经结束
    Event.Brocast(InternalEvt.err_code_activity_end, params)
    is_process_error_code = true
    local activityId = params and params.activityId
    local activityType = CommonHelper.ActivityIdToActivityType(activityId)
    if activityId == 267001 then
        ---@type CyberpunkModel
        local cyberpunkModel = GameModules.ModelMgr:GetModel(EModelType.CyberpunkModel)
        cyberpunkModel:OnActivityEnd()
    elseif activityId == 233001 then
        ---@type DRLinkageModel
        local DRLinkageModel = GameModules.ModelMgr:GetModel(EModelType.DRLinkageModel)
        DRLinkageModel:OnActivityEnd()
    elseif activityId == 248001 then
        ---@type AnnualSummerModel
        local AnnualSummerModel = GameModules.ModelMgr:GetModel(EModelType.AnnualSummer)
        AnnualSummerModel:OnActivityEnd()
    elseif activityId == 252001 then
        ---@type FuriousSprintModel
        local furiousSprintModel = GameModules.ModelMgr:GetModel(EModelType.FuriousSprintModel)
        furiousSprintModel:OnActivityEnd()
    elseif activityId == 250001 then
        ---@type SgProwlerModel
        local SgProwlerModel = GameModules.ModelMgr:GetModel(EModelType.SgProwlerModel)
        SgProwlerModel:OnActivityEnd()
    elseif activityId ==276002 then
        ---@type AIChallengeModel
        local aiChallengeModel = GameModules.ModelMgr:GetModel(EModelType.AIChallengeModel)
        aiChallengeModel:OnActivityEnd()
    elseif activityType == EnumDefine.ActivityType.NormalSign then
        ---@type NormalSignModel
        local normalSignModel = GameModules.ModelMgr:GetModel(EModelType.NormalSignModel)
        normalSignModel:OnActivityEnd()
    elseif activityType == EnumDefine.ActivityType.NormalSign then
        ---@type DreamFoxModel
        local dreamFoxModel = GameModules.ModelMgr:GetModel(EModelType.DreamFoxModel)
        dreamFoxModel:OnActivityEnd()
    elseif activityType == EnumDefine.ActivityType.AK then
        ---@type AK2PModel
        local ak2PModel = GameModules.ModelMgr:GetModel(EModelType.AK2PModel)
        ak2PModel:OnActivityEnd()
    elseif activityType == EnumDefine.ActivityType.AKBattle then
        ---@type AKBattleModel
        local akBattleModel = GameModules.ModelMgr:GetModel(EModelType.AKBattleModel)
        akBattleModel:OnActivityEnd()
    elseif activityType == EnumDefine.ActivityType.ShiningLadder then
        ---@type ShiningLadderModel
        local shiningLadderModel = GameModules.ModelMgr:GetModel(EModelType.ShiningLadderModel)
        shiningLadderModel:OnActivityEnd()
    elseif activityType == EnumDefine.ActivityType.ResplendentLadder then
        ---@type ResplendentLadderModel
        local resplendentLadderModel = GameModules.ModelMgr:GetModel(EModelType.ResplendentLadderModel)
        resplendentLadderModel:OnActivityEnd()
    elseif activityType == EnumDefine.ActivityType.ActivityLantern then
        ---@type ActivityLanternModel
        local activityLanternModel = GameModules.ModelMgr:GetModel(EModelType.ActivityLanternModel)
        activityLanternModel:OnActivityEnd()
    elseif activityType == EnumDefine.ActivityType.OV or activityType == EnumDefine.ActivityType.OVH5 or activityType == EnumDefine.ActivityType.OVLoginAward then
        ---@type OVModel
        local ovModel = GameModules.ModelMgr:GetModel(EModelType.OVModel)
        ovModel:OnActivityEnd()
    end
end

function M.PopTitleNewGet(titleDatas)
    local ids = titleDatas or {}
    local newIds = {}
    for i,titleId in pairs(ids) do
        if titleId > 0 then
            local titleCfg = Configuration.title_config[titleId]
            if titleCfg then
                table.insert(newIds,titleId)
            end
        end
    end
    if #newIds > 0 then
        UIHelper.ShowView(UIViewDef.TitlePopup,newIds)
    end
end

function M.IsLizhiBangAnimatorNeedBack(lizhiBangId)
    if lizhiBangId == nil or type(lizhiBangId) ~= "number" then
        return
    end
    lizhiBangId = tonumber(lizhiBangId)
    return lizhiBangId == 13049 or lizhiBangId == 13054
end

--是否显示对局统计按钮
function M.IsShowSummarizeBtn(game_play,match_type,game_mode)
    if game_play == EnumDefine.GamePlayType.Rank or
            (game_play == EnumDefine.GamePlayType.Match and match_type == EnumDefine.MatchType.SelfBuild and game_mode == EnumDefine.GameModeType.Normal)
            or (game_play == EnumDefine.GamePlayType.Friend and game_mode == EnumDefine.GameModeType.Normal) then
        return true
    end
    return false
end

function M.CheckNewUser24()
    --isBan为true代表新用户（注册24小时内）不执行此弹出逻辑
    local loginData = GameModules.ModelMgr:GetModel(EModelType.SDK):GetLoginData()
    if loginData == nil then
        return false
    end
    local registerTimeAfterDay = loginData.user.registerAt + 24 * 60 * 60
    local srvTime = CommonHelper.GetCurrSrvTime()
    --是否是注册24小时内的新号
    local isAfterDayNewUser = registerTimeAfterDay >= srvTime
    return isAfterDayNewUser
end

function M.GetRedFullName(names)
    if names and type(names) == "table" and #names > 0 then
        return table.concat(names, "/")
    end
end

function M.RecordFPSEvent()
    local refreshRate = csharp.Screen.currentResolution.refreshRate;
    local frameRate = csharp.Application.targetFrameRate;
    local isInGame = CommonHelper.IsInGameScene() and 1 or 0;
    CommonHelper.GameFlowLog("event_fps",frameRate,refreshRate,isInGame);
end

function M.GetLeftTime(leftTime,showSecond)
    local d, h, m, s
    d = math.floor(leftTime / 3600 / 24)
    leftTime = leftTime - 3600 * 24 * d
    h = math.floor(leftTime / 3600)
    leftTime = leftTime - 3600 * h
    m = math.floor(leftTime / 60)
    s = leftTime - 60 * m

    local time_str = ""
    if showSecond then
        time_str = string.format(i18NStr.freechar_time,d,h,m,s)
    else
        if d > 0  then
            --显示天数
            time_str = string.format(i18NStr.SHOP_LESS_TIME_1,d,h,m)
        else
            --显示小时
            if m > 0 then
                time_str = string.format(i18NStr.SHOP_LESS_TIME_2,h,m)
            else
                --不足一分钟
                time_str = string.format(i18NStr.SHOP_LESS_TIME_2,h,m)
            end
        end
    end
    return time_str
end


function M.CheckPassRewardFlagBySkinId(skinId,passRewardFlag,passRewardLevelImg,passFlagImg,uiResLoaderCmptCache)
    if passRewardFlag == nil or passRewardLevelImg == nil or uiResLoaderCmptCache == nil then
        return
    end
    local passRewardFlagStr
    if skinId == 1001404 then
        passRewardFlagStr = "right_you_biaoji_1"
    elseif skinId == 1001305 then
        passRewardFlagStr = "right_you_biaoji_2"
    elseif skinId == 1000504 then
        passRewardFlagStr = "right_you_biaoji_3"
    elseif skinId == 1002904 then
        passRewardFlagStr = "right_you_biaoji_4"
    elseif skinId == 1000305 then
        passRewardFlagStr = "right_you_biaoji_5"
    elseif skinId == 1000706 then
        passRewardFlagStr = "right_you_biaoji_6"
    end
    if passRewardFlagStr then
        passRewardFlag:SetActive(true)
        passRewardLevelImg.sprite = uiResLoaderCmptCache:LoadAtlasSpr("PassRewardBackSkin", passRewardFlagStr)
        passFlagImg.sprite = LocalizationUtil.GetLanSprite("right_you_shoujiicon", "PassRewardBackSkin", uiResLoaderCmptCache)
    else
        passRewardFlag:SetActive(false)
    end
end

function M.GetRealSkinName(skinId)
    local skin_name = i18NStr["skin_name_special_" .. skinId]
    if skin_name then
        skin_name = skin_name
    else
        skin_name = i18NStr["skin_name_" .. skinId]
    end
    return skin_name
end

--根据视频解码能力加载对应资源
function M.GetVideoResName(res_name)
    if DeviceManager.GetCodecLevel() ~= 1 then
        return res_name.."1080";
    end
    return res_name;
end

function M.GalleryForceSet(gallery_id)
    if gallery_id then
        csharp.PlayerPrefs.SetInt(PrefsKey.gallery_force_show_bg,gallery_id);
    end
end

--检测当前玩家是否已装备强制显示的画廊
function M.CheckForceGalleryValid(equip_list)
    local force_gallery_id = csharp.PlayerPrefs.GetInt(PrefsKey.gallery_force_show_bg,0);
    if force_gallery_id ~= 0 then
        local isForce = csharp.PlayerPrefs.GetInt(PrefsKey.gallery_force_isshow..force_gallery_id,0);
        if isForce == 1 then
            return;
        end
        for i, v in pairs(equip_list or {}) do
            if v==force_gallery_id then
                return true;
            end
        end
        csharp.PlayerPrefs.SetInt(PrefsKey.gallery_force_isshow..force_gallery_id,1);
    end
end

function M.GetRandomGalleryId(defaultGalleryId)
    local isNeedForce = false
    local force_gallery_id = csharp.PlayerPrefs.GetInt(PrefsKey.gallery_force_show_bg,0);
    if force_gallery_id ~= 0 then
        local isForce = csharp.PlayerPrefs.GetInt(PrefsKey.gallery_force_isshow..force_gallery_id,0);
        if isForce == 0 then
            isNeedForce = true;
        end
    end
    local gallerys = csharp.PlayerPrefs.GetString(PrefsKey.gallery_selects_bg)
    if isNeedForce == false and gallerys and gallerys ~= "" then
        local galleryBgIds = cjson.decode(gallerys);
        if #galleryBgIds > 0 then
            local index = math.random(1,#galleryBgIds);
            defaultGalleryId = galleryBgIds[index]
        end
    end
    if isNeedForce then
        defaultGalleryId = force_gallery_id
    end
    return defaultGalleryId;
end

---去掉物品前缀
function M.GetShortItemName(origin_name)
    local split_char = LocalizationUtil.GetLanguage() == LanguageType.English and "-" or "・"
    if origin_name == nil then
        return
    end
    local names = string.split(origin_name, split_char)
    if #names > 1 then
        local res = names[2]
        for i = 3, #names do
            res = res .. split_char .. names[i]
        end
        return FormatUtil.Trim(res)
    end
    return names[1]
end


--获取剧情列表
function M.GetStoryResList(story_cfg)

    local npc_node = {
        tag    = "npc",        --剧情tag
        folder = "StoryRole",  --文件夹
        list = {}              --资源名s
    }

    local object_node = {
        tag = "object",
        folder = "StoryRole",
        list = {}
    }

    local scene_node = {
        tag = "scene",
        folder = "StoryImg",
        list = {}
    }

    local filter_node = {
        tag = "filter",
        folder = "StoryImg",
        list = {}
    }

    local bgm_node = {
        tag = "bgm",
        folder = "storyBgm",
        list = {}
    }

    local sound_node = {

        tag = "sound",
        folder = "storyBgm",
        list = {}
    }

    local particle_node = {

        tag = "particle",
        folder = "Effect",
        list = {}
    }

    local video_node = {
        tag = "video",
        folder = "Effect",
        list = {}
    }


    if story_cfg then
        --npc
        if story_cfg.Actors then
            for k, v in pairs(story_cfg.Actors or {}) do
                if v.custom ~= "" then
                    table.insert(npc_node.list,v.custom)
                end
            end
        end

        --物体
        if story_cfg.Objects then
            for k,v in pairs(story_cfg.Objects or {}) do
                if v.name ~= "" then
                    local object_name = "object_"..v.name
                    table.insert(object_node.list,object_name)
                end
            end
        end

        --图片 / bgm / soundEffect 
        local scene_kv    = {}
        local bgm_kv      = {}
        local sound_kv    = {}
        local particle_kv = {}
        local filter_kv   = {}
        local video_kv    = {}

        for k,tb_root in pairs(story_cfg or {}) do
            if type(tb_root) == "table" then
                for _, tb_1 in pairs(tb_root or {}) do
                    if type(tb_1) == "table" then
                        for _,tb_2 in pairs(tb_1 or {}) do
                            if type(tb_2) == "table" then
                                for _,tb_3 in pairs(tb_2 or {}) do
                                    if type(tb_3) == "table" then
                                        if tb_3.scene and tb_3.scene ~= "" and tb_3.scene ~= "black" then
                                            if scene_kv[tb_3.scene] == nil then
                                                table.insert(scene_node.list,tb_3.scene)
                                                scene_kv[tb_3.scene] = true
                                            end
                                        end
                                        if tb_3.filter and tb_3.filter ~= "" then
                                            if filter_kv[tb_3.filter] == nil then
                                                table.insert(filter_node.list,tb_3.filter)
                                                filter_kv[tb_3.filter] = true
                                            end
                                        end
            
                                        if tb_3.bgm then
                                            if bgm_kv[tb_3.bgm] == nil then
                                                table.insert(bgm_node.list,tb_3.bgm)
                                                bgm_kv[tb_3.bgm] = true
                                            end
                                        end
            
                                        if tb_3.soundEffect then
                                            if sound_kv[tb_3.soundEffect] == nil then
                                                table.insert(sound_node.list,tb_3.soundEffect)
                                                sound_kv[tb_3.soundEffect] = true
                                            end
                                        end
            
                                        if tb_3.particle then
                                            if particle_kv[tb_3.particle] == nil then
                                                table.insert(particle_node.list,tb_3.particle)
                                                particle_kv[tb_3.particle] = true
                                            end
                                        end
            
                                        if tb_3.video then
                                            if video_kv[tb_3.video] == nil then
                                                table.insert(video_node.list,tb_3.video)
                                                video_kv[tb_3.video] = true
                                            end
                                        end
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end

        --过滤空的
        local filter_list = {
            npc_node,
            object_node,
            scene_node,
            filter_node,
            -- bgm_node,
            -- sound_node,
            -- particle_node,
            -- video_node
        }

        local back_list = {}
        for _,node in pairs(filter_list) do
            if #node.list > 0 then
                table.insert(back_list,node)
            end
        end
        
        return back_list
    end
end

--是否是休闲场（有小段位）
function M.IsLeisureGamePlay(gamePlay)
    if gamePlay == EnumDefine.LeisureGameModeType.Bleed
    or gamePlay == EnumDefine.LeisureGameModeType.Seventeen
    or gamePlay == EnumDefine.LeisureGameModeType.TaiWan
    or gamePlay == EnumDefine.LeisureGameModeType.OneRoundFight
    or gamePlay == EnumDefine.LeisureGameModeType.SelfBuild
    --or gamePlay == EnumDefine.LeisureGameModeType.DirectiveWar
    then
        return true
    end
    return false
end

function M.UpdateDiscordState(game_play,game_mode,player_count,stage_type,round,match_type)
    ---@type DiscordSDKModel
    local discordSDK = GameModules.ModelMgr:GetModel(EModelType.DiscordSDKModel)
    discordSDK:UpdateRichPresence(game_play,game_mode,player_count,stage_type,round,match_type);
end

function M.IsCanUpgrade(skinID)
    if skinID == 1002108 then
        return true
    end
    return false
end

function M.GetCurMingpaiEffResName(mingpai_eff_id)
    ---@type BagpackModel
    local bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    return bagpackModel:GetCurMingpaiEffInfo(mingpai_eff_id)
end

function M.GetCurMingpaiEffPlayTime(mingpai_eff_id)
    ---@type BagpackModel
    local bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    return bagpackModel:GetCurMingpaiEffPlayTime(mingpai_eff_id)
end

function M.RefreshGameTag(open_game_tag)

    if open_game_tag then
        UIHelper.HideView(UIViewDef.LiveModelTag)
        UIHelper.ShowView(UIViewDef.GameLogoTag)
        return
    end

    local show_subway = false
    local show_live = false
    local settingModel = GameModules.ModelMgr:GetModel(EModelType.SettingModel)
    if settingModel:GetIsShowSubWayTag() then
        show_subway = true
    end
    if settingModel:GetIsShowLiveTag() then
        show_live = true
    end

    if UIHelper.IsViewShow(UIViewDef.GameLogoTag) then
       return
    end

    if show_live or show_subway then
        UIHelper.ShowView(UIViewDef.LiveModelTag,show_subway,show_live)
    else
        UIHelper.HideView(UIViewDef.LiveModelTag)
    end
end


function M.TrySetSubWaySkinId(user_id,skinId)
    local settingModel = GameModules.ModelMgr:GetModel(EModelType.SettingModel)
    local subway_set = settingModel:GetSubWayDisplaySetting()
    if subway_set.state then --开启了地铁模式
        local my_user_id = GameModules.ModelMgr:GetModel(EModelType.Login):GetUserID()
        if my_user_id == user_id  then
            if subway_set.mine then
                return 0
            else
                return skinId
            end
        else
            return 0
        end
    end
    return skinId
end


function M.GetResNameByItemConfig(item_config)
    if item_config == nil then
        return 
    end
    local res_name = item_config.res_name
    if item_config.type == EnumDefine.ItemType.RiichiStick then
        res_name = item_config.id
    end

    res_name = res_name..M.GetQualitySuffix(item_config)
    return res_name
end

--根据当前画质和道具配置的quality_medium/quality_low获取资源名后缀
function M.GetQualitySuffix(item_config)
    local suffix = ""
    if item_config == nil then
        return suffix
    end
    local quality_lv = DeviceManager.GetGameQualityLv()
    if quality_lv == EnumDefine.GameQuality.Low and item_config.quality_low == 1 then
        suffix = "_low"
    end
    if quality_lv == EnumDefine.GameQuality.Medium and item_config.quality_medium == 1 then
        suffix = "_medium"
    end
    return suffix
end

function M.GetClubMedalName(id)
    local key_2_name = {
        [10]   = "Club_Season1_Top_10",
        [30]   = "Club_Season1_Top_30",
        [100]  = "Club_Season1_Top_100",
        [300] = "Club_Season1_Elite",
    }
    local key = key_2_name[id] or ""
    return i18NStr[key]
end


return CommonHelper
