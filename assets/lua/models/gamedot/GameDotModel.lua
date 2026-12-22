--[[
--  File Name: GameDotModel.lua
--  Description: 游戏打点(点击某个功能进行打点上报)
--  Revisions:
--  ---------------------------------------
--    Date      Author    Description
--  ---------------------------------------
--  2019-10-30  lgb    Initial version
--
--]]
GameDotModel = {}
local this = GameDotModel

local Util = csharp.Util

--礼包类型
local click_event_type = const.click_event_type
--点击类型
local pay_click_type = const.pay_click_type
local quit_type = const.click_quit_room

--interface类型时的位置
this.interface_pop_type = {
    pos_Active = 1, --活动
    pos_Shop = 2, --商城
    pos_Match = 3, --比赛中心
    pos_RatioModel = 4, --倍率模式
    pos_Recreation = 5, --魂石神殿
    pos_Guild = 6, --公会
    pos_Rank = 7, --名人榜
    pos_Turret = 8, --锻造升炮
    pos_Notice = 9, --公告
    pos_Task = 10, --任务
    pos_Bag = 11, --背包
    pos_HuntFish = 12, --猎鱼争霸
    pos_Gifts = 13, --礼包大全
    pos_Luckybuy = 14, --幸运购
    pos_Award = 15, --有奖问卷
    pos_Email = 16, --邮件
    pos_Vip = 17, --VIP贵族
    pos_Head = 18, --点击头像
    pos_More = 19, --更多
    pos_Play = 20, --马上玩
    pos_Exchange = 21, --兑换商城
    pos_Gold = 22, --金币
    pos_Ticket = 23, --话费券兑换
    pos_Diamond = 24, --钻石
    pos_Setting = 25 --系统设置
}

function GameDotModel.Init()
end

--清理
function GameDotModel.Clear()
end

------------------------------------
------------- 月卡上报 -------------
function GameDotModel.ReportMonthCard(id)
    local nType = click_event_type.yueka
    local nClickType = pay_click_type.click
    local nPos = 0
    local nId = id or 0
    this.ClickEventType(nType, nClickType, nPos, nId)
end

------------------------------------
------------- 白送50 -------------
function GameDotModel.ReportFreeGiveWushi(id)
    local nType = click_event_type.wushi
    local nClickType = pay_click_type.click
    local nPos = 0
    local nId = id or 0
    this.ClickEventType(nType, nClickType, nPos, nId)
end

------------------------------------
------------- 暗黑朱雀 -------------
function GameDotModel.ReportBlackGift(id)
    local nType = click_event_type.world_boss_invite
    local nClickType = pay_click_type.click
    local nPos = id
    local nId = 0
    this.ClickEventType(nType, nClickType, nPos, nId)
end

------------------------------------
------------- 礼包 -------------
--礼包打点
function GameDotModel.ReportGiftData(nGid, nPos, nClickType)
    local nType = click_event_type.gift
    local nId = nGid
    this.ClickEventType(nType, nClickType, nPos, nId)
end

------------- 超值连充 -------------

--超值连充打点 客户端主动点击 还是 服务端推下来
function GameDotModel.ReportSuperRechargeData(nGid, nClickType)
    local nType = click_event_type.gos
    local nPos = 0
    local nId = nGid
    this.ClickEventType(nType, nClickType, nPos, nId)
end

--活动页面的打点
function GameDotModel.ReportDotInActiveView(nGid)
    local nType = click_event_type.activity
    local nClickType = pay_click_type.click
    local nPos = 0
    local nId = nGid
    this.ClickEventType(nType, nClickType, nPos, nId)
end

--界面打点
function GameDotModel.ReportDotInPlatformView(nGid)
    local nType = click_event_type.interface
    local nClickType = pay_click_type.click
    local CurScene = GameModules.CtrlMgr:GetCtrl(ECtrlType.Scene):GetCurScene()
    local nPos = CurScene == SceneType.Hall and 1 or 2
    local nId = nGid
    this.ClickEventType(nType, nClickType, nPos, nId)
end

--砸金蛋活动打点
function GameDotModel.ReportDotInGoldEggView(nGid)
    local nType = click_event_type.activity
    local nClickType = pay_click_type.click
    local nPos = 1
    local nId = nGid
    this.ClickEventType(nType, nClickType, nPos, nId)
end

function GameDotModel.ReportQuitRoom(nGid)
    local nType = click_event_type.quit_room
    local nClickType = pay_click_type.click
    local CurRoomId = GameModules.ModelMgr:GetModel(EModelType.GameRoom):GetCurrentRoomID()
    local nPos = CurRoomId or 0
    local nId = nGid
    this.ClickEventType(nType, nClickType, nPos, nId)
end

--后台打点
--在GM后台 -- 数据字典 -- 登录前打点类型， 添加新字段
function GameDotModel.GMGameDot(nType)
    Util.GameDot(nType)
end

-----------------------------C2S--------------------
--点击上报事件
--nType：礼包类型（月卡，白送50，礼包，超值连充）
--nClickType：点击类型（1：客户端点击   2：服务端下发）
--nPos：点击位置（只适用礼包，且取值GiftMode.type）
--nId：礼包id（只适用礼包，超值连充）
function GameDotModel.ClickEventType(nType, nClickType, nPos, nId)
    log("ClickEventType ===nType:%s,%s,%s,%s", (nType or "nil"), (nClickType or "nil"), (nPos or "nil"), (nId or "nil"))
    if not nType or not nClickType or not nPos or not nId then
        return
    end
    MessageManager.SendData("req_click_event", {event_type = nType, click_type = nClickType, pos = nPos, id = nId})
end

return GameDotModel
