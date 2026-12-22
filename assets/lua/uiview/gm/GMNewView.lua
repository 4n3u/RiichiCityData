local SimpleListView = require "UIView/Common/SimpleListView"

local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

--------------------------------------------------------------------
-- GM Function -----------------------------------------------------

local GMFunc = {}

function GMFunc:OpenOVFlappyBird(text)
    UIHelper.ShowView(UIViewDef.OVFlappyBirdGame)
end

function GMFunc:OpenBleedMatch(text)
    GameModules.ModelMgr:GetModel(EModelType.Broadcast):ClearOfficeMatchingChangeData()
    local bleedMahjongModel = GameModules.ModelMgr:GetModel(EModelType.BleedMahjongModel)
    bleedMahjongModel:bleedingGameSign("bvgn113gm5c5il7c48bg1")
end


function GMFunc:RedTreeDebug()
    local inputText = self.uiElemsBinder.gmInput.text
    if inputText == nil or inputText == "" then
        print("请输入红点具体名称")
        return
    end
    ---@type RedTreeModel
    local redTreeModel = GameModules.ModelMgr:GetModel(EModelType.RedTreeModel)
    local redNode = redTreeModel:FindNodeByName(inputText)
    if redNode then
        redTreeModel:PrintTree(redNode)
    else
        print("没有找到该路径的红点，或该路径的红点还未注册！")
    end
end

function GMFunc:ClearClientKey()
    local inputText = self.uiElemsBinder.gmInput.text
    if inputText == nil or inputText == "" then
        print("请输入key")
        return
    end
    local conentStrs = string.split(inputText,",")
    local num = conentStrs[2]
    if num then
        num = tonumber(num)
        if type(num) ~= "number" then
            print("请输入正确格式")
            return
        end
        csharp.CryptoPrefs.SetInt(conentStrs[1],num)
        CommonHelper.ShowTips("修改成功，key:"..conentStrs[1].."  value:"..num)
    else
        print("请输入正确格式")
    end
end

function GMFunc:TrySetMingpaiId()
    local inputText = self.uiElemsBinder.gmInput.text
    if inputText == nil or inputText == "" then
        print("请输入鸣牌特效的itemID")
        return
    end
    local mingpaiEffId = tonumber(inputText)
    if type(mingpaiEffId) == "number" then
        local mingpaiEffItemCfg = Configuration.item_config[mingpaiEffId]
        if mingpaiEffItemCfg then
            local resoureNames = mingpaiEffItemCfg.res_name
            local effNames = string.split(resoureNames,"/")
            local effName1 = effNames[1]
            local effName2 = effNames[2]
            ---@type BagpackModel
            local bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
            bagpackModel.gmTestMingpaiEffName1 = effName1
            bagpackModel.gmTestMingpaiEffName2 = effName2
            CommonHelper.ShowTips("更改成功！effName1:"..effName1.." effName2:"..effName2)
        end
    else
        logError("请输入正确数字格式")
    end
end

function GMFunc:OpenStoryCity()
    
    -- UIHelper.ShowView(UIViewDef.)
end

function GMFunc:OpenBuPoGame()
    UIHelper.ShowView(UIViewDef.BuPoURGame)
end

function GMFunc:OpenSuShiOutSide()
    local sushiGameModel = GameModules.ModelMgr:GetModel(EModelType.SuShiGameModel)
    sushiGameModel:InitCfg(true)
    UIHelper.ShowView(UIViewDef.SuShiGameEnter)
end

function GMFunc:OpenSuShi()
    local sushiGameModel = GameModules.ModelMgr:GetModel(EModelType.SuShiGameModel)
    sushiGameModel:InitCfg(false)
    UIHelper.ShowView(UIViewDef.SuShiGameEnter)
end

function GMFunc:OpenRogueLikeMahjong()
    UIHelper.ShowView(UIViewDef.SkillMahjongSearchBox)
    self:OnBtnShowOrCloseClick()
end

local function InnerSeventeenGameSign(idx)
    ---@type SeventeenModel
    local seventeenModel = GameModules.ModelMgr:GetModel(EModelType.SeventeenModel)

    local event = {}
    Event.AddSelfListener(event, NetEvt.seventeenGameConfig, function(self, data)
        seventeenModel:seventeenGameSign(data[idx].id, idx)
        Event.RemoveSelfListener(event)
    end)

    seventeenModel:seventeenGameConfig()
end

function GMFunc:SeventeenGameSign2P(text)
    InnerSeventeenGameSign(1)
end

function GMFunc:SeventeenGameSign3P(text)
    InnerSeventeenGameSign(2)
end

function GMFunc:OpenRogueLike(text)
    local args = string.split(text, ",")
    local level = 1
    if args[1] ~= "" then
        level = tonumber(args[1])
    end
    UIHelper.ShowView(UIViewDef.RogueLikeGameReady,level)
end

function GMFunc:OpenRogueLikeSet()
    RogueLikeHelper.SetGM()
end

function GMFunc:RoguePlayerDie()
    local gameview = UIHelper.FindView(UIViewDef.RogueLikeGameMain)
    if gameview then
        gameview:PlayerDie() 
    end
end

function GMFunc:RoguePlayerNexTime(text)
    local gameview = UIHelper.FindView(UIViewDef.RogueLikeGameMain)
    if gameview then
        local args = string.split(text, ",")
        local game_time = tonumber(args[1])
        gameview:NextTime(game_time) 
    end
end

function GMFunc:RoguePlayerAddAttr(text)
    local gameview = UIHelper.FindView(UIViewDef.RogueLikeGameMain)
    if gameview then
        local attr = string.split(text, ",")
        local attr_id = tonumber(attr[1])
        gameview:AddAttr(attr_id) 
    end
end

function GMFunc:AddRogueLikeArm(text)
    local args = string.split(text, ",")
    local id = 1
    if args[1] ~= "" then
        id = tonumber(args[1])
    end

    local gameview = UIHelper.FindView(UIViewDef.RogueLikeGameMain)
    if gameview then
        gameview:AddArm(id) 
    end
end

function GMFunc:OpenAK2P(text)
    UIHelper.ShowView(UIViewDef.AK2PActivityMain)
end

function GMFunc:OpenPacMan(text)
    UIHelper.ShowView(UIViewDef.PacManGame)
end

function GMFunc:SwitchMap(text)
    local pacManGameView = UIHelper.FindView(UIViewDef.PacManGame)
    local args = string.split(text, ",")
    local mapId = tonumber(args[1])
    local level = tonumber(args[2])
    if not mapId or not level then
        return
    end
    pacManGameView:LoadMap(mapId, level)
end

function GMFunc:PacManSetHp(text)
    local hp = tonumber(text)
    if not hp then
        return
    end

    local pacManGameView = UIHelper.FindView(UIViewDef.PacManGame)
    pacManGameView:SetHp(hp)

    if pacManGameView:IsGameOver() then
        pacManGameView:GameOver()
    end
end

function GMFunc:OpenUUMajhong4()
    GameModules.ModelMgr:GetModel(EModelType.Broadcast):ClearOfficeMatchingChangeData()
    local youyouMahjongModel = GameModules.ModelMgr:GetModel(EModelType.YouYouMahjongModel)
    youyouMahjongModel:unoGameSign("bvgn113gm5c5il7c48uno1")
    UIHelper.ShowView(UIViewDef.YouYouMahjongMatching,{rule = {playerCount = 4}})
end

function GMFunc:OpenUUMajhong3()
    GameModules.ModelMgr:GetModel(EModelType.Broadcast):ClearOfficeMatchingChangeData()
    local youyouMahjongModel = GameModules.ModelMgr:GetModel(EModelType.YouYouMahjongModel)
    youyouMahjongModel:unoGameSign("bvgn113gm5c5il7c48uno31")
    UIHelper.ShowView(UIViewDef.YouYouMahjongMatching,{rule = {playerCount = 3}})
end

function GMFunc:OpenUUMajhong2()
    GameModules.ModelMgr:GetModel(EModelType.Broadcast):ClearOfficeMatchingChangeData()
    local youyouMahjongModel = GameModules.ModelMgr:GetModel(EModelType.YouYouMahjongModel)
    youyouMahjongModel:unoGameSign("bvgn113gm5c5il7c48uno22")
    UIHelper.ShowView(UIViewDef.YouYouMahjongMatching,{rule = {playerCount = 2}})
end

function GMFunc.OpenMahjongStudy()
    UIHelper.ShowView(UIViewDef.MahjongStudyQA)
end

function GMFunc:PacManSetCruel(text)
    local cnt = tonumber(text)
    if not cnt then
        return
    end

    local pacManGameView = UIHelper.FindView(UIViewDef.PacManGame)
    pacManGameView.cruelCnt = cnt
    pacManGameView:RefreshCruelCnt()
end

function GMFunc:PacManDebug(text)
    local pacManGameView = UIHelper.FindView(UIViewDef.PacManGame)
    pacManGameView:SetDebug(not pacManGameView.isDebug)
end

function GMFunc:DropMjGameShowNextCnt(text)
    local dropMjGameView = UIHelper.FindView(UIViewDef.DropMjGame)

    dropMjGameView:SetShowNextCnt(tonumber(text))
end

function GMFunc:DropMjGameRestart(text)
    local dropMjGameView = UIHelper.FindView(UIViewDef.DropMjGame)

    dropMjGameView:GameRestart()
end

function GMFunc:DropMjGameRoundStart(text)
    local dropMjGameView = UIHelper.FindView(UIViewDef.DropMjGame)

    dropMjGameView:RoundWin()
end

function GMFunc:OpenDropMjGame(text)
    UIHelper.ShowView(UIViewDef.DropMjGameMain)
end

function GMFunc:SwitchCurCard(text)
    local dropMjGameView = UIHelper.FindView(UIViewDef.DropMjGame)

    local readyDropMjItem = dropMjGameView.readyDropMjItem
    if not readyDropMjItem then
        return
    end

    local flag = tonumber(text)
    for i, v in ipairs(dropMjGameView.randomCards) do
        if v == flag then
            dropMjGameView.randomCards[i] = readyDropMjItem:GetFlag(1)
            local flagData = readyDropMjItem:GetFlagData(1)
            flagData.flag = flag
            readyDropMjItem:UpdateMjItems({flagData})
            dropMjGameView:CheckKan()
            break
        end
    end

    dropMjGameView:UpdateMjItemKyuushuKyuuhaiState()
end

function GMFunc:SwitchNextCard(text)
    local dropMjGameView = UIHelper.FindView(UIViewDef.DropMjGame)

    local flag = tonumber(text)

    for i, v in ipairs(dropMjGameView.randomCards) do
        if v == flag then
            dropMjGameView.randomCards[i] = dropMjGameView.nextCards[1]
            dropMjGameView.nextCards[1] = flag
            dropMjGameView:UpdateNextGroup()
            break
        end
    end
end

function GMFunc:AddProp(text)
    local dropMjGameView = UIHelper.FindView(UIViewDef.DropMjGame)

    local prop = Configuration.drop_mj_game_prop_config[tonumber(text)]
    if prop then
        dropMjGameView:AddProps({prop})
    end
end

function GMFunc:CheckFull(text)
    ---@type DropMjGameView
    local dropMjGameView = UIHelper.FindView(UIViewDef.DropMjGame)

    local orgCardCntDict = {}
    for i, v in ipairs(DropMjGameHelper.All_Cards) do
        if orgCardCntDict[v] then
            orgCardCntDict[v] = orgCardCntDict[v] + 1
        else
            orgCardCntDict[v] = 1
        end
    end

    local gameCardCntDict = {}

    local addCardCnt = function (flag)
        if gameCardCntDict[flag] then
            gameCardCntDict[flag] = gameCardCntDict[flag] + 1
        else
            gameCardCntDict[flag] = 1
        end
    end

    -- 随机池
    for i, flag in ipairs(dropMjGameView.randomCards) do
        addCardCnt(flag)
    end

    -- 备牌
    for i, substitute in ipairs(dropMjGameView.substitutes) do
        addCardCnt(substitute.flag)
    end

    -- 宝牌
    for i, flag in ipairs(dropMjGameView.baoPaiFlags) do
        addCardCnt(flag)
    end

    -- 预备池
    for i, meldData in ipairs(dropMjGameView.meldDatas) do
        for j, flagData in ipairs(meldData.flagDatas) do
            addCardCnt(flagData.flag)
        end
    end

    -- 后面会出现的牌
    for i, flag in ipairs(dropMjGameView.nextCards) do
        addCardCnt(flag)
    end

    -- 准备下落的牌
    if dropMjGameView.readyDropMjItem then
        for i, flagData in ipairs(dropMjGameView.readyDropMjItem.flagDatas) do
            addCardCnt(flagData.flag)
        end
    end

    -- 游戏区的牌
    for i, dropMjItem in pairs(dropMjGameView.dropMjItemDict) do
        for i, flagData in ipairs(dropMjItem.flagDatas) do
            addCardCnt(flagData.flag)
        end
    end

    local error = ""
    for k, v in pairs(orgCardCntDict) do
        if gameCardCntDict[k] ~= v then
            error = error .. string.format("数量错误麻将:%s 数量:%s\n", k, gameCardCntDict[k])
        end
    end

    if error ~= "" then
        logError(error)
    else
        CommonHelper.ShowTips("麻将完整")
    end
end

function GMFunc:PrintCollisionFlag(text)
    local dropMjGameView = UIHelper.FindView(UIViewDef.DropMjGame)

    for k, v in pairs(dropMjGameView.collisionDict) do
        for kk, vv in pairs(v) do
            print(k.name, kk.name)
        end
    end
end

function GMFunc:OpenTransformCard()
    UIHelper.ShowView(UIViewDef.TransformerCardGM);
end

function GMFunc:StartTransformCard()
    ---@type TransformerCardModel
    local transformerCardModel = GameModules.ModelMgr:GetModel(EModelType.TransformerCardModel)
    transformerCardModel:EnterGame()
end

function GMFunc:CopyTransformCardRoomId()
    ---@type TransformerCardModel
    local transformerCardModel = GameModules.ModelMgr:GetModel(EModelType.TransformerCardModel)

    local roomInfo = transformerCardModel:GetRoomInfo()

    if roomInfo ~= nil then
        csharp.NativeBridge.CopyTextToClipboard(roomInfo.roomId)
        CommonHelper.ShowTips(string.format("复制完成: %s", roomInfo.roomId))
    else
        CommonHelper.ShowTips("无房间信息")
    end
end

function GMFunc:OpenTransformCardLog()
    UIHelper.ShowView(UIViewDef.TransformerCardLog)
end

function GMFunc:OpenSgGMTestPanel()
    UIHelper.ShowView(UIViewDef.SgGameGMTest)
end

function GMFunc:OpenSgGameMainPanel()
    UIHelper.ShowView(UIViewDef.SgGameMain)
end


function GMFunc:OpenResultPanel()
    local data = {
        [0] = {
            oldLevel = 9,
            newLevel = 10,
            oldPt = 33995,
            newPt = 34015,
            maxExp = 0,
            minExp = 34000,
            preMaxExp = 34000,
            preMinExp = 24000,
        },
        [1005] = {
            oldLevel = 5,
            newLevel = 6,
            oldPt = 8995,
            newPt = 9000,
            maxExp = 0,
            minExp = 9000,
            preMaxExp = 9000,
            preMinExp = 5500,
        },
        --[[[0] = {
            oldLevel = 10,
            newLevel = 10,
            oldPt = 1100,
            newPt = 1200,
            maxExp = 1000,
            minExp = 1000,
            preMaxExp = 1000,
            preMinExp = 1000,
        },
        [1005] = {
            oldLevel = 6,
            newLevel = 6,
            oldPt = 1000,
            newPt = 1200,
            maxExp = 1000,
            minExp = 1000,
            preMaxExp = 1000,
            preMinExp = 1000,
        },]]
    }


    UIHelper.ShowView(UIViewDef.LeisureStageUpgrade, data)
end

function GMFunc:OnRedDataTset1()
    ---@type RedTreeModel
    local redTreeModel = GameModules.ModelMgr:GetModel(EModelType.RedTreeModel)
    redTreeModel:UpdateRedAllTest()
end

function GMFunc:OnRedDataTset2()
    ---@type RedTreeModel
    local redTreeModel = GameModules.ModelMgr:GetModel(EModelType.RedTreeModel)
    redTreeModel:UpdateRedAllTest2()
end

function GMFunc:OnRedDataTset3()
    ---@type RedTreeModel
    local redTreeModel = GameModules.ModelMgr:GetModel(EModelType.RedTreeModel)
    redTreeModel:UpdateRedAllTest3()
end

function GMFunc:OnCrossDay()
    ---@type ActivityModel
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    activityModel.is_nextday_popup = true
end

function GMFunc:OnNewGetXiaoCangZou()
    UIHelper.ShowView(UIViewDef.SkinUnLock,10021,1002107)
end

function GMFunc:OnNewGetYuandaoxue()
    UIHelper.ShowView(UIViewDef.SkinUnLock,10014,1001405)
end

function GMFunc:OnNewGetXiaHai()
    UIHelper.ShowView(UIViewDef.SkinUnLock,10009,1000905)
end

function GMFunc:OpenMuseDash()
    UIHelper.ShowView(UIViewDef.MuseDashMain);
end

function GMFunc:OpenStarChatDebug(text)

    local eventId = string.match(text, "%d+")
    eventId = tonumber(eventId)
    local data = {
        accountId = 0,
        currentEventID = eventId,
        currentNodeID = 1,
        events = {
            {
                accountId = 0,
                eventId = eventId,
                nodes = {}
            }           
        },
        isTop = false ,
        time = os.time()
    }
    UIHelper.HideView(UIViewDef.StarChatMain)
    UIHelper.ShowView(UIViewDef.StarChatMain)
    Event.Brocast(InternalEvt.star_chat_debug_play,data)
end

function GMFunc:OpenMiniGame()
    UIHelper.ShowView(UIViewDef.AierXiRhythmGameMain)
end

function GMFunc:OpenHiddenGame()
    UIHelper.ShowView(UIViewDef.HiddenWarGameEnter)
end

function GMFunc:OnStageUpTest()
    --[[local data = {}
    data.oldLevel = 20
    data.newLevel = 22
    data.playerCount = 4
    data.oldPt = 7580
    data.newPt = 60
    data.updatePt = 80
    data.oldUpgradePt = 7600
    data.newUpgradePt = 100
    data.isProtection = true]]

   --[[ local data = {}
    data.oldLevel = 21
    data.newLevel = 22
    data.playerCount = 3
    data.oldPt = 1994
    data.newPt = 50
    data.updatePt = 6
    data.oldUpgradePt = 2000
    data.newUpgradePt = 100
    data.isProtection = true]]

    local data = {}
    data.oldLevel = 22
    data.newLevel = 23
    data.playerCount = 3
    data.oldPt = 1998
    data.newPt = 54
    data.updatePt = 6
    data.oldUpgradePt = 2000
    data.newUpgradePt = 100
    data.isProtection = false

--[[    local data = {}
    data.oldLevel = 11
    data.newLevel = 12
    data.playerCount = 3
    data.oldPt = 300
    data.newPt = 500
    data.updatePt = 200
    data.oldUpgradePt = 400
    data.newUpgradePt = 800
    data.isProtection = false]]

    --显示段位晋级界面
    UIHelper.ShowView(UIViewDef.StageUpgrade, data)

end



--- END ------------------------------------------------------------
--------------------------------------------------------------------


--------------------------------------------------------------------
-- GM Conf ---------------------------------------------------------

---@class GMGroupData
---@field typeName string
---@field gmList GMData[]

---@class GMData
---@field gmName string
---@field desc string
---@field func function

---@type GMGroupData[]
local ClienGMConf = {
    {
        typeName = "合成麻将",
        gmList = {
            {
                gmName = "打开小游戏",
                desc = "",
                func = GMFunc.OpenDropMjGame,
            },
            {
                gmName = "换当前牌",
                desc = "",
                func = GMFunc.SwitchCurCard,
            },
            {
                gmName = "换下一张牌",
                desc = "",
                func = GMFunc.SwitchNextCard,
            },
            {
                gmName = "设置下一张显示数量",
                desc = "",
                func = GMFunc.DropMjGameShowNextCnt,
            },
            {
                gmName = "下一小局",
                desc = "",
                func = GMFunc.DropMjGameRoundStart,
            },
            {
                gmName = "重新开始",
                desc = "",
                func = GMFunc.DropMjGameRestart,
            },
            {
                gmName = "添加道具",
                desc = "",
                func = GMFunc.AddProp,
            },
            {
                gmName = "测试麻将完整性",
                desc = "",
                func = GMFunc.CheckFull,
            },
            {
                gmName = "打印碰撞记录",
                desc = "",
                func = GMFunc.PrintCollisionFlag,
            },
        }
    },
    {
        typeName = "小丑牌",
        gmList = {
            {
                gmName = "打开小丑牌配置",
                desc = "",
                func = GMFunc.OpenTransformCard,
            },
            {
                gmName = "打开小丑牌",
                desc = "",
                func = GMFunc.StartTransformCard,
            },
            {
                gmName = "复制房间号",
                desc = "",
                func = GMFunc.CopyTransformCardRoomId,
            },
            {
                gmName = "打开日志",
                desc = "",
                func = GMFunc.OpenTransformCardLog,
            },
        }
    },
    {
        typeName = "SG黄金矿工",
        gmList = {
            {
                gmName = "打开SG游戏GM",
                desc = "",
                func = GMFunc.OpenSgGMTestPanel,
            },
            {
                gmName = "打开SG游戏主界面",
                desc = "",
                func = GMFunc.OpenSgGameMainPanel,
            },
            {
                gmName = "升段动画GM",
                desc = "",
                func = GMFunc.OnStageUpTest,
            },
            {
                gmName = "下发红点数据",
                desc = "",
                func = GMFunc.OnRedDataTset1,
            },
            {
                gmName = "红点变化1",
                desc = "",
                func = GMFunc.OnRedDataTset2,
            },
            {
                gmName = "红点变化2",
                desc = "",
                func = GMFunc.OnRedDataTset3,
            },
            {
                gmName = "跨天标识",
                desc = "",
                func = GMFunc.OnCrossDay,
            },
            {
                gmName = "获得小仓奏",
                desc = "",
                func = GMFunc.OnNewGetXiaoCangZou,
            },
            {
                gmName = "获得原道雪",
                desc = "",
                func = GMFunc.OnNewGetYuandaoxue,
            },
            {
                gmName = "获得夏海",
                desc = "",
                func = GMFunc.OnNewGetXiaHai,
            },
        }
    },
    {
        typeName = "红点DEBUG",
        gmList = {
            {
                gmName = "红点打印",
                desc = "在输入框输入需要打印的红点结点名称",
                func = GMFunc.RedTreeDebug,
            },
            {
                gmName = "清除某个客户端key",
                desc = "在输入框输入(客户端key,值)",
                func = GMFunc.ClearClientKey,
            },
        }
    },
    {
        typeName = "常用测试",
        gmList = {
            {
                gmName = "打开结算界面",
                desc = "",
                func = GMFunc.OpenResultPanel,
            },
            {
                gmName = "更改鸣牌特效",
                desc = "",
                func = GMFunc.TrySetMingpaiId,
            },
        },
    },
    {
        typeName = "吃豆人",
        gmList = {
            {
                gmName = "打开小游戏",
                desc = "",
                func = GMFunc.OpenPacMan,
            },
            {
                gmName = "切换关卡",
                desc = "",
                func = GMFunc.SwitchMap,
            },
            {
                gmName = "设置血量",
                desc = "",
                func = GMFunc.PacManSetHp,
            },
            {
                gmName = "设置道具数",
                desc = "",
                func = GMFunc.PacManSetCruel,
            },
            {
                gmName = "Debug",
                desc = "",
                func = GMFunc.PacManDebug,
            },
        },
    },
    {
        typeName = "AK二人麻将",
        gmList = {
            {
                gmName = "打开活动页面",
                desc = "",
                func = GMFunc.OpenAK2P,
            }
        },
    },
    {
        typeName = "肉鴿",
        gmList = {
            {
                gmName = "打開",
                desc = "",
                func = GMFunc.OpenRogueLike,
            },
            {
                gmName = "外部配置",
                desc = "",
                func = GMFunc.OpenRogueLikeSet,
            },
            {
                gmName = "添加武器",
                desc = "",
                func = GMFunc.AddRogueLikeArm,
            },
            {
                gmName = "角色死亡",
                desc = "",
                func = GMFunc.RoguePlayerDie,
            },
            {
                gmName = "設置時間",
                desc = "",
                func = GMFunc.RoguePlayerNexTime,
            },
            {
                gmName = "添加屬性",
                desc = "",
                func = GMFunc.RoguePlayerAddAttr,
            }
        },
    },
    {
        typeName = "UU麻将",
        gmList = {
            {
                gmName = "4人匹配",
                desc = "",
                func = GMFunc.OpenUUMajhong4,
            },
            {
                gmName = "3人匹配",
                desc = "",
                func = GMFunc.OpenUUMajhong3,
            },
            {
                gmName = "2人匹配",
                desc = "",
                func = GMFunc.OpenUUMajhong2,
            },
        },
    },
    {
        typeName = "雀道修行",
        gmList = {
            {
                gmName = "答题",
                desc = "",
                func = GMFunc.OpenMahjongStudy,
            },
        },
    },
    {
        typeName = "十七步",
        gmList = {
            {
                gmName = "二人匹配",
                desc = "",
                func = GMFunc.SeventeenGameSign2P,
            },
            {
                gmName = "三人匹配",
                desc = "",
                func = GMFunc.SeventeenGameSign3P,
            },
        },
    },
    {
        typeName = "Flappy Bird",
        gmList = {
            {
                gmName = "打开",
                desc = "",
                func = GMFunc.OpenOVFlappyBird,
            },
        },
    },
    {
        typeName = "血流玩法",
        gmList = {
            {
                gmName = "匹配",
                desc = "",
                func = GMFunc.OpenBleedMatch,
            },
        },
    },
    {
        typeName = "3.5周年活动",
        gmList = {
            {
                gmName = "剧情",
                desc = "",
                func = GMFunc.OpenStoryCity,
            },
        },
    },
    {
        typeName = "寿司",
        gmList = {
            {
                gmName = "寿司：外部配置",
                desc = "",
                func = GMFunc.OpenSuShiOutSide,
            },
            {
                gmName = "寿司",
                desc = "",
                func = GMFunc.OpenSuShi,
            },
        },
    },
    {
        typeName = "肉鸽麻将",
        gmList = {
            {
                gmName = "入口",
                desc = "",
                func = GMFunc.OpenRogueLikeMahjong,
            },
        },
    },
    {
        typeName = "MuseDash",
        gmList = {
            {
                gmName = "玩法体验",
                desc = "",
                func = GMFunc.OpenMuseDash,
            },
        },
    },
    {
        typeName = "星辰群聊",
        gmList = {
            {
                gmName = "Debug",
                desc = "",
                func = GMFunc.OpenStarChatDebug,
            },
        },
    },
    {
        typeName = "艾尔茜",
        gmList = {
            {
                gmName = "艾尔茜",
                desc = "",
                func = GMFunc.OpenMiniGame,
            },
        },
    },
    {
        typeName = "隐牌战",
        gmList = {
            {
                gmName = "入口",
                desc = "",
                func = GMFunc.OpenHiddenGame,
            },
        },
    },
}

--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder

    --uiElemsBinder.viewRoot:SetActive(false)
    uiElemsBinder.console:SetActive(false)
    self:OnBtnShowOrCloseClick()

    self.gmFilterListView = SimpleListView.new(uiElemsBinder.gmFilterListContent, uiElemsBinder.gmFilterItem, self.OnGMFilterItemInit, self.OnGMFilterItemUpdate, self)
    self.gmListView = SimpleListView.new(uiElemsBinder.gmListContent, uiElemsBinder.gmItem, self.OnGMItemInit, self.OnGMItemUpdate, self)
end

function M:OnShow()
    self:OnBtnClientClick()
end

function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.btnClient, self.OnBtnClientClick)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.btnServer, self.OnBtnServerClick)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.btnShowOrClose, self.OnBtnShowOrCloseClick)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.btnConsole, self.OnBtnConsoleClick)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.btnSend, self.OnBtnSendClick)
    UITools.AddSelfSliderListener(self, uiElemsBinder.alphaSlider.gameObject, self.OnAlphaSliderChange)
end

function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnBtnSendClick()
    local inputText = self.uiElemsBinder.gmInput.text

    if FormatUtil.Trim(inputText) == "" then
        return
    end

    if inputText:sub(1, 1) == "#" then
        local logicStr = inputText:sub(2)

        local func = loadstring(logicStr)
        local res, msg = pcall(func)
        if not res then
            logError(msg)
        end
    else
        -- TODO 发送指令到服务器
    end
end

function M:OnBtnClientClick()
    self.curGMConf = ClienGMConf
    self.uiElemsBinder.onClientSelect:SetActive(true)
    self.uiElemsBinder.onServerSelect:SetActive(false)
    self:UpdateFilterListView()
end

function M:OnBtnServerClick()
    -- TODO 接入服务器GM
    self.curGMConf = {}
    self.uiElemsBinder.onClientSelect:SetActive(false)
    self.uiElemsBinder.onServerSelect:SetActive(true)
    self:UpdateFilterListView()
end

function M:UpdateFilterListView()
    self.gmFilterListView:UpdateListData(self.curGMConf)
    self:OnChangeFilter(1)
end

function M:OnGMItemInit(itemInfo)
    UITools.AddSelfClickHandle(self, itemInfo.itemGo, self.OnGMItemClick, itemInfo)
end

---@param data GMData
function M:OnGMItemUpdate(itemInfo, data, index)
    ---@class GMItem
    ---@field text UnityEngine.UI.Text
    local elemsBinder = itemInfo.elemsBinder

    elemsBinder.text.text = data.gmName
end

function M:OnGMItemClick(go, itemInfo)
    local inputText = self.uiElemsBinder.gmInput.text
    itemInfo.data.func(self, inputText)
end

function M:OnGMFilterItemInit(itemInfo)
    UITools.AddSelfClickHandle(self, itemInfo.itemGo, self.OnGMFilterItemClick, itemInfo)
end

---@param data GMGroupData
function M:OnGMFilterItemUpdate(itemInfo, data, index)
    ---@class GMFilterItem
    ---@field onSelect UnityEngine.GameObject
    ---@field text UnityEngine.UI.Text
    local elemsBinder = itemInfo.elemsBinder

    elemsBinder.text.text = data.typeName
    elemsBinder.onSelect:SetActive(index == self.gmFilterSelectedIdx)
end

function M:OnGMFilterItemClick(go, itemInfo)
    self:OnChangeFilter(itemInfo.data_idx)
end

function M:OnChangeFilter(index)
    self.gmFilterSelectedIdx = index
    self.gmFilterListView:ReloadDatas()

    local conf = self.curGMConf[index]
    self.gmListView:UpdateListData(conf ~= nil and conf.gmList or {})
end

function M:OnBtnShowOrCloseClick()
    local uiElemsBinder = self.uiElemsBinder

    local viewRoot = uiElemsBinder.viewRoot
    viewRoot:SetActive(not viewRoot.activeSelf)
    uiElemsBinder.showOrCloseText.text = viewRoot.activeSelf and "<<" or ">>"
end

function M:OnBtnConsoleClick()
    -- TODO 接入Log界面
    --local console = self.uiElemsBinder.console
    --console:SetActive(not console.activeSelf)
end

function M:OnAlphaSliderChange(go, value)
    FunctionUtil.SetCanvasGroupAlpha(self.uiElemsBinder.content, value)
end

return M